{-# LANGUAGE OverloadedStrings #-}

-- | Local controls for resuming the exact (device-path) tuning sweep from persisted
-- cohort checkpoints. The store is the production checkpoint persistence over a
-- real directory-backed object store, the sweep is the real exact-spec tuning run,
-- and a lost worker is simulated by a store that fails after a chosen cohort. These
-- are local-store results; the live cluster restart is a separate, live control.
module TuningExactResumeControls
  ( exactResume
  )
where

import Control.Monad (forM_)
import Data.Bifunctor (first)
import Data.ByteString qualified as ByteString
import Data.IORef (modifyIORef', newIORef, readIORef)
import Data.Text (Text)
import Data.Text qualified as Text
import System.Directory (listDirectory, removeFile)
import System.FilePath ((</>))
import System.IO.Temp (withSystemTempDirectory)
import Test.Tasty (TestTree, testGroup)
import Test.Tasty.HUnit (assertBool, assertFailure, testCase, (@?=))

import JitML.Numerics.MlpDevice (pureReferenceMlpDevice)
import JitML.Service.FilesystemMinIO (runFilesystemMinIO)
import JitML.Tune.Catalog
import JitML.Tune.Resume
  ( persistCohortCheckpoint
  , renderCheckpointRestoreFailure
  , restoreCohortCheckpoints
  )
import TuningFixture
  ( fixtureConfig
  , fixtureProblem
  , fixtureSpec
  , fixtureTrainSet
  , fixtureValidationSet
  )

-- | A plain FIFO sweep and an ASHA + median-pruner sweep (the registered shape).
specs :: [(Text, TuningExecutionSpec)]
specs =
  [ ("fifo", fixtureSpec 6 1)
  ,
    ( "asha-median"
    , (fixtureSpec 7 1)
        { tuningExecutionScheduler = TuningScheduler ASHA 3 9 1
        , tuningExecutionPruner = TuningPruner MedianPruner 2 50
        }
    )
  ,
    ( "hyperband"
    , (fixtureSpec 7 1)
        { tuningExecutionScheduler = TuningScheduler Hyperband 3 9 1
        }
    )
  ]

run :: ExactSweepStore -> TuningExecutionSpec -> IO [TrialObjectiveResult]
run store spec =
  trialObjectiveResultsWithDeviceForExecutionSpecStored
    store
    noTrialObserver
    pureReferenceMlpDevice
    31
    spec
    fixtureProblem
    fixtureConfig
    fixtureTrainSet
    (fixtureValidationSet 0)
    >>= either (assertFailure . Text.unpack) pure

-- | The production checkpoint persistence over a directory-backed object store.
directoryStore :: FilePath -> Text -> ExactSweepStore
directoryStore root experimentHash =
  ExactSweepStore
    { sweepRestore =
        first renderCheckpointRestoreFailure
          <$> runFilesystemMinIO root (restoreCohortCheckpoints experimentHash)
    , sweepPersist = \checkpoint ->
        first (Text.pack . show)
          <$> runFilesystemMinIO root (persistCohortCheckpoint experimentHash checkpoint)
    }

-- | A store whose worker is lost after it has persisted the given number of cohorts.
losingWorker :: Int -> ExactSweepStore -> ExactSweepStore
losingWorker survive store =
  store
    { sweepPersist = \checkpoint ->
        if checkpointCohort checkpoint >= survive
          then pure (Left "worker lost")
          else sweepPersist store checkpoint
    }

-- | What a sweep outcome is compared on: every trial's index, objective, executed
-- updates, observations, disposition and hyperparameters.
fingerprint
  :: TrialObjectiveResult
  -> (Int, Double, Int, [(Int, Double)], TrialDisposition, Double, Int, Double, Text)
fingerprint r =
  ( trialResultIndex r
  , trialResultObjective r
  , trialResultUpdatesExecuted r
  , [(trialObservationUpdates o, trialObservationObjective o) | o <- trialResultObservations r]
  , trialResultDisposition r
  , trialLearningRate (trialResultHyperparameters r)
  , trialBatchSize (trialResultHyperparameters r)
  , trialDropout (trialResultHyperparameters r)
  , trialOptimizer (trialResultHyperparameters r)
  )

exactResume :: TestTree
exactResume =
  testGroup
    "Phase 302.4 exact sweep resume"
    [ testCase "retained assertion control" $ do
        forM_ specs restartEqualsUninterrupted
        syntheticRestart
        refusals
        nonLeadingCheckpoints
    ]

-- | Losing the worker after any number of cohorts and restarting reproduces the
-- uninterrupted sweep exactly, including the weights of ceiling-reaching trials
-- and the promoted trial the worker publishes.
restartEqualsUninterrupted :: (Text, TuningExecutionSpec) -> IO ()
restartEqualsUninterrupted (label, spec) = do
  baseline <- run noExactSweepStore spec
  withSystemTempDirectory "jitml-exact-resume" $ \root -> do
    let hash = "exp-" <> label
    -- Persisting never changes the sweep's results.
    uninterrupted <- run (directoryStore root hash) spec
    fmap fingerprint uninterrupted @?= fmap fingerprint baseline
    names <- listDirectory (cohortDirectory root hash)
    let cohorts = length names
    assertBool (Text.unpack label <> " persisted several cohorts") (cohorts >= 3)
    forM_ [1 .. cohorts - 1] $ \survive ->
      withSystemTempDirectory "jitml-exact-restart" $ \restartRoot -> do
        let store = directoryStore restartRoot ("exp-restart-" <> Text.pack (show survive))
        crashed <-
          trialObjectiveResultsWithDeviceForExecutionSpecStored
            (losingWorker survive store)
            noTrialObserver
            pureReferenceMlpDevice
            31
            spec
            fixtureProblem
            fixtureConfig
            fixtureTrainSet
            (fixtureValidationSet 0)
        crashed @?= Left "worker lost"
        restored <- sweepRestore store >>= either (assertFailure . Text.unpack) pure
        length restored @?= survive
        resumed <- run store spec
        fmap fingerprint resumed @?= fmap fingerprint baseline
        ceilingWeights resumed @?= ceilingWeights baseline
        fmap fingerprint (bestOf spec resumed) @?= fmap fingerprint (bestOf spec baseline)
 where
  ceilingWeights results = [trialResultWeights r | r <- results, trialResultDisposition r == ReachedMaxBudget]

cohortDirectory :: FilePath -> Text -> FilePath
cohortDirectory root hash = root </> "jitml-trials" </> "jitml-trials" </> Text.unpack hash </> "cohorts"

-- | A corrupt checkpoint, a missing leading cohort and a conflicting rewrite.
refusals :: IO ()
refusals = withSystemTempDirectory "jitml-exact-refusals" $ \root -> do
  spec <- firstSpec
  let hash = "exp-refusals"
      store = directoryStore root hash
      directory = cohortDirectory root hash
  _ <- run store spec
  names <- listDirectory directory
  firstPath <- case [directory </> name | name <- names, "00000000" `isInfixOfString` name] of
    path : _ -> pure path
    [] -> assertFailure "no cohort 0 checkpoint was persisted"
  original <- ByteString.readFile firstPath
  ByteString.writeFile firstPath (ByteString.take (ByteString.length original `div` 2) original)
  corrupt <- sweepRestore store
  assertBool
    "a truncated checkpoint is a restore failure, not an absence"
    (either (Text.isInfixOf "corrupt") (const False) corrupt)
  ByteString.writeFile firstPath original
  -- With cohort 0 absent nothing is restored; the rerun recomputes it, and the
  -- identical later checkpoints that already exist are accepted idempotently.
  removeFile firstPath
  absent <- sweepRestore store >>= either (assertFailure . Text.unpack) pure
  length absent @?= 0
  rerun <- run store spec
  baseline <- run noExactSweepStore spec
  fmap fingerprint rerun @?= fmap fingerprint baseline
  restoredAll <- sweepRestore store >>= either (assertFailure . Text.unpack) pure
  case restoredAll of
    checkpoint : _ -> do
      conflict <- sweepPersist store checkpoint {checkpointPrunerHistory = [(1, [0.5])]}
      assertBool
        "a different checkpoint for an existing cohort conflicts"
        (either (Text.isInfixOf "different checkpoint") (const False) conflict)
      identical <- sweepPersist store checkpoint
      identical @?= Right ()
    [] -> assertFailure "expected persisted checkpoints"
 where
  isInfixOfString needle haystack = Text.pack needle `Text.isInfixOf` Text.pack haystack

-- | Restored checkpoints must be exactly the plan's leading cohorts.
nonLeadingCheckpoints :: IO ()
nonLeadingCheckpoints = do
  spec <- firstSpec
  captured <- newIORef []
  _ <-
    run
      ExactSweepStore
        { sweepRestore = pure (Right [])
        , sweepPersist = \checkpoint -> modifyIORef' captured (checkpoint :) >> pure (Right ())
        }
      spec
  checkpoints <- reverse <$> readIORef captured
  assertBool "several cohorts were captured" (length checkpoints >= 3)
  let withRestored restored =
        trialObjectiveResultsWithDeviceForExecutionSpecStored
          ExactSweepStore {sweepRestore = pure (Right restored), sweepPersist = const (pure (Right ()))}
          noTrialObserver
          pureReferenceMlpDevice
          31
          spec
          fixtureProblem
          fixtureConfig
          fixtureTrainSet
          (fixtureValidationSet 0)
  gap <- withRestored (take 1 checkpoints <> drop 2 checkpoints)
  gap @?= Left "restored cohort checkpoints are not the contiguous leading cohorts of the plan"
  case checkpoints of
    firstCheckpoint : secondCheckpoint : _ -> do
      wrongSlice <-
        withRestored [firstCheckpoint {checkpointResults = checkpointResults secondCheckpoint}]
      wrongSlice @?= Left "restored cohort checkpoint trials do not match the plan's cohort slices"
    _ -> assertFailure "expected two captured checkpoints"

bestOf :: TuningExecutionSpec -> [TrialObjectiveResult] -> Maybe TrialObjectiveResult
bestOf spec results =
  selectBestTrialResultForExecutionSpec
    spec
    [r | r <- results, trialResultDisposition r == ReachedMaxBudget]

-- | The synthetic-dataset sweep (the live grid's dataset) checkpoints and resumes
-- exactly like the dataset-backed one: a lost worker plus a restart reproduces the
-- uninterrupted sweep, results and promoted trial included.
syntheticRestart :: IO ()
syntheticRestart = do
  let spec = legacyTuningExecutionSpec TPE ASHA MedianPruner 1729 12 1 9
      runSynthetic store =
        trialObjectiveResultsWithDeviceForSyntheticExecutionSpecStored
          store
          pureReferenceMlpDevice
          1729
          spec
          >>= either (assertFailure . Text.unpack) pure
  baseline <- runSynthetic noExactSweepStore
  withSystemTempDirectory "jitml-synthetic-resume" $ \root -> do
    uninterrupted <- runSynthetic (directoryStore root "exp-synthetic")
    fmap fingerprint uninterrupted @?= fmap fingerprint baseline
    cohorts <- length <$> listDirectory (cohortDirectory root "exp-synthetic")
    assertBool "the synthetic sweep persisted several cohorts" (cohorts >= 3)
    forM_ [1 .. cohorts - 1] $ \survive ->
      withSystemTempDirectory "jitml-synthetic-restart" $ \restartRoot -> do
        let store = directoryStore restartRoot ("exp-synthetic-" <> Text.pack (show survive))
        crashed <-
          trialObjectiveResultsWithDeviceForSyntheticExecutionSpecStored
            (losingWorker survive store)
            pureReferenceMlpDevice
            1729
            spec
        crashed @?= Left "worker lost"
        resumed <- runSynthetic store
        fmap fingerprint resumed @?= fmap fingerprint baseline

firstSpec :: IO TuningExecutionSpec
firstSpec = case specs of
  (_, spec) : _ -> pure spec
  [] -> assertFailure "expected a tuning specification fixture" >> fail "unreachable"
