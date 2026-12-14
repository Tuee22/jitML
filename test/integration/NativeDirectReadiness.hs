{-# LANGUAGE OverloadedStrings #-}

-- | Independently reads a direct Linux CPU readiness publication from its
-- original owned cache. Campaign and scenario authority remain separate.
module NativeDirectReadiness (readDirectReadiness) where

import Control.Monad (forM_, unless)
import Control.Monad.Except (ExceptT (..), runExceptT, throwError)
import Control.Monad.IO.Class (liftIO)
import Data.Bifunctor (first)
import Data.ByteString (ByteString)
import Data.List (find)
import Data.Maybe (isNothing)
import Data.Text (Text)
import Data.Text qualified as Text

import JitML.Checkpoint.NativeAcquisitionData qualified as Acquisition
import JitML.Checkpoint.NativeParentPhysicalRead qualified as Physical
import JitML.Checkpoint.NativePhase.Context qualified as Context
import JitML.Checkpoint.NativeQualificationReceiptData qualified as Metadata
import JitML.Checkpoint.NativeReplayObjectData qualified as Replay
import JitML.Checkpoint.NativeRetention qualified as Retain
import JitML.Checkpoint.Store qualified as Store
import JitML.Env.Env (App)
import JitML.Plan.NativeSingletonPlan qualified as Singleton
import JitML.Plan.Plan qualified as Plan
import JitML.Product.Matrix qualified as Matrix
import JitML.Product.NativeQualificationReference qualified as Reference
import JitML.Product.NativeRlCohortPlan qualified as Cohort
import JitML.Product.SourceDigest qualified as Source
import JitML.Service.WorkerPublication qualified as Worker
import JitML.Substrate (Substrate (LinuxCPU))
import JitML.Training.Budget qualified as Training

-- The caller binds the captured stdout to its real command and process outcome.
-- This reader checks the exact publication, checkpoint and whole acquisition.
readDirectReadiness
  :: FilePath
  -> Source.SourceStamp
  -> Text
  -> Text
  -> Reference.NativeQualificationReference
  -> App (Either Text ())
readDirectReadiness workspace source expectedExecutable row reference = runExceptT $ do
  let raw = Reference.nativeQualificationReferenceData reference
      experiment = Reference.nativeReferenceExperiment raw
  require
    ( Reference.nativeReferenceBinding raw == Reference.NativeReferenceDirect
        && Reference.nativeReferenceRow raw == row
        && Reference.nativeReferenceLane raw == LinuxCPU
        && Reference.nativeReferenceSource raw == source
        && Reference.nativeReferenceExecutable raw == expectedExecutable
    )
    "direct readiness producer row, lane, source or executable differs"
  current <- checked =<< liftIO (Source.computeSourceStampIn workspace)
  require (current == source) "direct readiness observed source is stale"
  canonicalBatch <- checked (Cohort.mkCanonicalNativeRlCohorts LinuxCPU)
  canonical <-
    maybe
      (throwError "direct readiness row is absent from the canonical Linux CPU batch")
      pure
      ( find
          ((== row) . Matrix.rowId . Cohort.nativeRlCohortPlanRow)
          (Cohort.nativeRlCohortBatchPlans canonicalBatch)
      )
  let serving = Cohort.nativeRlSeedPlanSingleton (Cohort.nativeRlCohortServingChild canonical)
  require
    ( Singleton.nativeSingletonExperiment serving == experiment
        && Plan.planIdText (Singleton.nativeSingletonPlanId serving) == Reference.nativeReferencePlan raw
        && Plan.planIdText (Cohort.nativeRlCohortPlanId canonical) == Reference.nativeReferenceCohort raw
    )
    "direct readiness canonical serving experiment, plan or cohort differs"
  session <- capture
  let before = Retain.nativeRetentionPublication session
  original <- checked (Physical.nativeParentDefaultPublicationViewData before)
  require
    (Retain.nativePublicationDigest original == Reference.nativeReferencePublication raw)
    "direct readiness publication differs from its exact local cache"
  let receiptObject =
        Retain.NativeRetainedObjectData
          (Reference.nativeReferenceObjectKey raw)
          (Reference.nativeReferenceArtifact raw)
          (Reference.nativeReferenceObjectBytes raw)
          original
  receiptBytes <- detached session original Retain.NativeQualificationArtifact receiptObject
  metadata <-
    Metadata.nativeQualificationReceiptFields
      <$> checked (Metadata.decodeNativeQualificationReceiptData receiptBytes)
  plan <- checked (Context.digestFromCanonicalText (Reference.nativeReferencePlan raw))
  cohort <- checked (Context.digestFromCanonicalText (Reference.nativeReferenceCohort raw))
  manifest <- checked (Context.digestFromCanonicalText (Reference.nativeReferenceManifest raw))
  invocation <- checked (Context.digestFromCanonicalText (Reference.nativeReferenceInvocation raw))
  require
    ( Metadata.nativeReceiptRow metadata == row
        && Metadata.nativeReceiptLane metadata == LinuxCPU
        && Metadata.nativeReceiptExperiment metadata == experiment
        && Metadata.nativeReceiptWholePlan metadata == plan
        && Metadata.nativeReceiptCohortId metadata == cohort
        && Metadata.nativeReceiptCohortTransport metadata == Cohort.nativeRlCohortPlanTransport canonical
        && Metadata.nativeReceiptManifest metadata == manifest
        && Metadata.nativeReceiptAssociation metadata == Metadata.NativeReceiptDirectData invocation
        && Metadata.nativeReceiptObservedSource metadata == Just source
        && isNothing (Metadata.nativeReceiptSuppliedSource metadata)
        && Metadata.nativeReceiptPublication metadata == original
    )
    "direct readiness retained metadata differs from the original producer reference"
  let claim = Metadata.nativeReceiptAllocation metadata
      phases = Metadata.nativeReceiptPhases metadata
      replays = Metadata.nativeReceiptReplays metadata
      expectedClaim =
        Retain.NativeRetainedObjectData
          (Reference.nativeReferenceAllocationKey raw)
          (Reference.nativeReferenceAllocationSha raw)
          (Reference.nativeReferenceAllocationBytes raw)
          original
  require (claim == expectedClaim) "direct readiness exact allocation differs"
  _ <-
    checked
      ( Physical.nativeParentReadReservationData
          ( map
              Retain.nativeRetainedObjectBytes
              (claim : phases <> map Metadata.nativeReceiptReplayObject replays)
          )
      )
  claimBytes <- phase session original claim
  phaseBytes <- traverse (\object -> (object,) <$> phase session original object) phases
  acquisition <-
    checked
      ( Acquisition.checkNativeAcquisitionData
          canonicalBatch
          row
          (Context.DirectLocalContext invocation)
          (Context.NativeContextSources (Just source) Nothing)
          claim
          claimBytes
          phaseBytes
      )
  allocationObject <-
    checked
      ( Context.digestFromCanonicalText
          (Retain.nativeRetainedObjectSha256 (Metadata.nativeReceiptAllocation metadata))
      )
  let children = Acquisition.acquisitionChildren acquisition
  require
    (map Acquisition.acquisitionChildIndex children == [0 .. 4])
    "direct readiness child inventory differs"
  forM_ replays $ \replay -> do
    let stage = Metadata.nativeReceiptReplayStage replay
        kind = case stage of
          Replay.StoredFinalModelReplay -> Retain.NativeStoreLoadedReplayArtifact
          _ -> Retain.NativeEvaluationReplayArtifact
    child <-
      maybe
        (throwError "direct readiness replay has no allocated child")
        pure
        ( find
            ((== fromIntegral (Metadata.nativeReceiptReplayIndex replay)) . Acquisition.acquisitionChildIndex)
            children
        )
    bytes <- detached session original kind (Metadata.nativeReceiptReplayObject replay)
    decoded <- checked (Replay.decodeNativeReplayObjectData bytes)
    require
      (Replay.nativeReplayObjectStage decoded == stage)
      "direct readiness replay stage differs from receipt"
    require
      (Replay.nativeReplayObjectIndex decoded == Metadata.nativeReceiptReplayIndex replay)
      "direct readiness replay index differs from receipt"
    require
      (Replay.nativeReplayObjectAttempt decoded == Metadata.nativeReceiptReplayAttempt replay)
      "direct readiness replay attempt differs from receipt"
    require
      (Replay.nativeReplayObjectAttempt decoded == Acquisition.acquisitionChildAttempt child)
      "direct readiness replay attempt differs from the allocated child"
    require
      (Replay.nativeReplayObjectAllocation decoded == allocationObject)
      "direct readiness replay allocation object digest differs"
  observed <-
    checked
      =<< liftIO
        (Retain.readNativeExecutionCheckpoint session experiment (Reference.nativeReferenceManifest raw))
  let effective = Retain.nativeReadCheckpointEffective observed
  require
    ( Retain.nativeReadCheckpointPublication observed == before
        && Training.encodeCompletedTraining (Store.admittedExecutionCompletedTraining effective)
          == Metadata.nativeReceiptCompletedTrainingBytes metadata
    )
    "direct readiness stored checkpoint differs from the same served completion"
  after <- capture
  require
    (Retain.nativeRetentionPublication after == before)
    "direct readiness publication changed during the physical read"
  finalSource <- checked =<< liftIO (Source.computeSourceStampIn workspace)
  require (finalSource == source) "direct readiness source changed during the physical read"
 where
  capture =
    ExceptT $
      first (Text.pack . show)
        <$> Retain.captureNativeRetentionSessionAt
          Retain.AllowLocalNativeRetention
          Worker.workerServiceBootConfigPath
          workspace

phase
  :: Retain.NativeRetentionSession
  -> Retain.NativePublicationData
  -> Retain.NativeRetainedObjectData
  -> ExceptT Text App ByteString
phase session original object = do
  resolved <- rebound session original object
  result <- checked =<< liftIO (Retain.readNativeRetainedObject session resolved)
  pure (Retain.nativeReadObjectBytes result)

detached
  :: Retain.NativeRetentionSession
  -> Retain.NativePublicationData
  -> Retain.NativeDetachedArtifactKind
  -> Retain.NativeRetainedObjectData
  -> ExceptT Text App ByteString
detached session original kind object = do
  resolved <- rebound session original object
  result <- checked =<< liftIO (Retain.readNativeDetachedArtifact session kind resolved)
  pure (Retain.nativeReadDetachedArtifactBytes result)

rebound
  :: Retain.NativeRetentionSession
  -> Retain.NativePublicationData
  -> Retain.NativeRetainedObjectData
  -> ExceptT Text App Retain.NativeRetainedObjectData
rebound session original object = do
  require
    (Retain.nativeRetainedObjectPublication object == original)
    "direct readiness object publication differs"
  pure object {Retain.nativeRetainedObjectPublication = Retain.nativeRetentionPublication session}

checked :: (Show error) => Either error value -> ExceptT Text App value
checked = either (throwError . Text.pack . show) pure

require :: Bool -> Text -> ExceptT Text App ()
require condition reason = unless condition (throwError reason)
