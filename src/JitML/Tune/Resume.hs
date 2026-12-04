{-# LANGUAGE OverloadedStrings #-}

module JitML.Tune.Resume
  ( ResumeOutcome (..)
  , ResumeReadFailure (..)
  , persistTrialTranscript
  , replaySweep
  , CheckpointRestoreFailure (..)
  , persistCohortCheckpoint
  , restoreCohortCheckpoints
  , renderCheckpointRestoreFailure
  )
where

import Data.Either (rights)
import Data.Text (Text)
import Data.Text qualified as Text

import JitML.Service.Capabilities
  ( BucketName (..)
  , ETag
  , HasMinIO (..)
  , ObjectKey (..)
  , ObjectRef (..)
  )
import JitML.Service.Retry (ServiceError (..))
import JitML.Tune.Catalog
  ( ExactCohortCheckpoint (..)
  , TrialTranscript
  , cohortCheckpointKey
  , decodeCohortCheckpoint
  , decodeTrialTranscript
  , encodeCohortCheckpoint
  , encodeTrialTranscript
  , transcriptExperimentHash
  , transcriptTrialSeed
  , trialStorageKey
  )

data ResumeOutcome = ResumeOutcome
  { resumedSeeds :: [Int]
  , resumedTrials :: [TrialTranscript]
  , resumeReadFailures :: [(Text, ResumeReadFailure)]
  }
  deriving stock (Eq, Show)

data ResumeReadFailure
  = ResumeServiceFailure ServiceError
  | ResumeDecodeFailure Text
  deriving stock (Eq, Show)

-- | Persist a single trial transcript to MinIO under
-- `trialStorageKey experimentHash trialSeed`. Returns the broker-assigned
-- ETag on success or the typed `ServiceError` from the failed PUT.
persistTrialTranscript
  :: (HasMinIO m)
  => TrialTranscript
  -> m (Either ServiceError ETag)
persistTrialTranscript transcript = do
  let bucket = BucketName "jitml-trials"
      key =
        trialStorageKey
          (transcriptExperimentHash transcript)
          (transcriptTrialSeed transcript)
      ref = ObjectRef bucket (ObjectKey key)
      payload = encodeTrialTranscript transcript
  putBlobBytesIfAbsent ref payload

-- | Replay a partial sweep by reading the trial transcripts for the
-- given seed list back from MinIO. The order is preserved (caller is
-- responsible for canonical ordering per
-- [../../README.md → Canonical replay order]). Missing transcripts are
-- recorded as `ResumeServiceFailure`; corrupt transcripts are recorded as
-- `ResumeDecodeFailure`. The caller can decide whether to abort or re-run a
-- trial without forcing a latent bottom.
replaySweep
  :: (HasMinIO m)
  => Text
  -- ^ experiment hash
  -> [Int]
  -- ^ trial seeds, in canonical replay order
  -> m ResumeOutcome
replaySweep experimentHash seeds = do
  results <- traverse readOne seeds
  let trials = rights results
      failures = [(key, err) | (key, Left err) <- zip keys results]
      keys = fmap (trialStorageKey experimentHash) seeds
  pure
    ResumeOutcome
      { resumedSeeds = seeds
      , resumedTrials = trials
      , resumeReadFailures = failures
      }
 where
  readOne seed = do
    let bucket = BucketName "jitml-trials"
        key = trialStorageKey experimentHash seed
        ref = ObjectRef bucket (ObjectKey key)
    payload <- minioReadBytes ref
    case payload of
      Left err -> pure (Left (ResumeServiceFailure err))
      Right bytes ->
        case decodeTrialTranscript bytes of
          Left decodeErr -> pure (Left (ResumeDecodeFailure decodeErr))
          Right transcript -> pure (Right transcript)

-- | Persist one cohort checkpoint under its durable key. Writing identical bytes
-- again is idempotent (a retried or redelivered write); different bytes for the
-- same cohort are a conflict and are refused, never overwritten.
persistCohortCheckpoint
  :: (HasMinIO m)
  => Text
  -> ExactCohortCheckpoint
  -> m (Either ServiceError ())
persistCohortCheckpoint experimentHash checkpoint = do
  let ref =
        ObjectRef
          (BucketName "jitml-trials")
          (ObjectKey (cohortCheckpointKey experimentHash (checkpointCohort checkpoint)))
      payload = encodeCohortCheckpoint checkpoint
  written <- putBlobBytesIfAbsent ref payload
  case written of
    Right _ -> pure (Right ())
    Left (SEConflict _) -> do
      existing <- minioReadBytes ref
      pure $ case existing of
        Right bytes
          | bytes == payload -> Right ()
          | otherwise ->
              Left
                ( SEConflict
                    ( "cohort "
                        <> Text.pack (show (checkpointCohort checkpoint))
                        <> " already holds a different checkpoint"
                    )
                )
        Left err -> Left err
    Left err -> pure (Left err)

data CheckpointRestoreFailure
  = RestoreServiceFailure Int ServiceError
  | RestoreDecodeFailure Int Text
  | RestoreCohortMismatch Int Int
  deriving stock (Eq, Show)

renderCheckpointRestoreFailure :: CheckpointRestoreFailure -> Text
renderCheckpointRestoreFailure failure = case failure of
  RestoreServiceFailure cohort err ->
    "cohort " <> Text.pack (show cohort) <> " checkpoint read failed: " <> Text.pack (show err)
  RestoreDecodeFailure cohort message ->
    "cohort " <> Text.pack (show cohort) <> " checkpoint is corrupt: " <> message
  RestoreCohortMismatch expected found ->
    "checkpoint for cohort " <> Text.pack (show expected) <> " claims cohort " <> Text.pack (show found)

-- | Read the leading cohort checkpoints of a sweep in order, stopping at the first
-- absent one. An unreadable or corrupt checkpoint is a failure, never an absence:
-- a restart must not silently redo (or skip) completed work.
restoreCohortCheckpoints
  :: (HasMinIO m)
  => Text
  -> m (Either CheckpointRestoreFailure [ExactCohortCheckpoint])
restoreCohortCheckpoints experimentHash = go 0 []
 where
  go cohort acc = do
    payload <-
      minioReadBytes
        (ObjectRef (BucketName "jitml-trials") (ObjectKey (cohortCheckpointKey experimentHash cohort)))
    case payload of
      Left (SENotFound _) -> pure (Right (reverse acc))
      Left err -> pure (Left (RestoreServiceFailure cohort err))
      Right bytes -> case decodeCohortCheckpoint bytes of
        Left message -> pure (Left (RestoreDecodeFailure cohort message))
        Right checkpoint
          | checkpointCohort checkpoint /= cohort ->
              pure (Left (RestoreCohortMismatch cohort (checkpointCohort checkpoint)))
          | otherwise -> go (cohort + 1) (checkpoint : acc)
