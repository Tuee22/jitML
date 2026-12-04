{-# LANGUAGE OverloadedStrings #-}

-- | Controls for the tuning feature-materialization and concurrency regression
-- (Phase 302.1). Every case drives the real exact-spec tuning path
-- ('trialObjectiveResultsWithDeviceForExecutionSpec') on the pure reference MLP
-- device, observes real GC statistics and real in-flight gradient calls, and
-- compares outputs with a run at a different runtime capability width.
module TuningMemoryControls
  ( residency
  , semantics
  , feature
  , concurrency
  , recheck
  )
where

import Control.Concurrent (getNumCapabilities, setNumCapabilities)
import Control.Exception (bracket_, finally)
import Data.IORef (IORef, atomicModifyIORef', newIORef, readIORef)
import Data.Text qualified as Text
import Data.Text.IO qualified as Text.IO
import Data.Word (Word64)
import GHC.Clock (getMonotonicTimeNSec)
import GHC.Stats (GCDetails (..), RTSStats (..), getRTSStats, getRTSStatsEnabled)
import System.Directory (createDirectoryIfMissing)
import System.Mem (performMajorGC)
import Test.Tasty (TestTree, testGroup)
import Test.Tasty.HUnit (assertBool, assertFailure, testCase, (@?=))

import JitML.Numerics.MlpDevice (pureReferenceMlpDevice)
import JitML.Tune.Catalog qualified as Tune
import TuningFixture
  ( fixtureConfig
  , fixtureProblem
  , fixtureSpec
  , fixtureTrainSet
  , fixtureValidationSet
  )

-- | What one observed tuning run measured.
data Observation = Observation
  { obsPeakLive :: !Word64
  , obsBaselineLive :: !Word64
  , obsFragmentation :: !Word64
  , obsPeakInFlight :: !Int
  , obsAllocated :: !Word64
  , obsInsideNanos :: !Word64
  , obsRunNanos :: !Word64
  , obsObjectives :: ![Double]
  , obsUpdates :: ![Int]
  }
  deriving stock (Eq, Show)

-- | Wraps each concurrently launched trial computation: counts the real number
-- in flight, samples live residency after each, and accumulates the wall time
-- spent inside, so deferred (lazy) work outside the region is detectable.
observer :: IORef Int -> IORef Int -> IORef Word64 -> IORef Word64 -> Tune.TrialObserver
observer current peak liveSample insideNanos = Tune.TrialObserver wrap
 where
  wrap :: IO result -> IO result
  wrap action = do
    started <- getMonotonicTimeNSec
    bracket_ enter leave (action >>= \result -> sample >> pure result)
      `finally` ( getMonotonicTimeNSec >>= \ended -> atomicModifyIORef' insideNanos (\total -> (total + (ended - started), ()))
                )
  enter = do
    now <- atomicModifyIORef' current (\count -> (count + 1, count + 1))
    atomicModifyIORef' peak (\best -> (max best now, ()))
  leave = atomicModifyIORef' current (\count -> (count - 1, ()))
  sample = do
    stats <- getRTSStats
    atomicModifyIORef' liveSample (\best -> (max best (gcdetails_live_bytes (gc stats)), ()))

runtimeStatsOrFail :: IO ()
runtimeStatsOrFail = do
  enabled <- getRTSStatsEnabled
  assertBool "RTS statistics must be enabled (-T) for a measured regression" enabled

-- | Run the real tuning path at a runtime capability width and observe it.
observe :: Int -> Int -> Int -> Int -> IO Observation
observe capabilities trials parallelism validationOffset = do
  runtimeStatsOrFail
  original <- getNumCapabilities
  bracket_ (setNumCapabilities capabilities) (setNumCapabilities original) $ do
    current <- newIORef 0
    peak <- newIORef 0
    liveSample <- newIORef 0
    insideNanos <- newIORef 0
    performMajorGC
    before <- getRTSStats
    let baseline = gcdetails_live_bytes (gc before)
    runStarted <- getMonotonicTimeNSec
    result <-
      Tune.trialObjectiveResultsWithDeviceForExecutionSpecObserved
        (observer current peak liveSample insideNanos)
        pureReferenceMlpDevice
        31
        (fixtureSpec trials parallelism)
        fixtureProblem
        fixtureConfig
        fixtureTrainSet
        (fixtureValidationSet validationOffset)
    runEnded <- getMonotonicTimeNSec
    performMajorGC
    after <- getRTSStats
    inside <- readIORef insideNanos
    results <- either (\err -> assertFailure (Text.unpack err) >> pure []) pure result
    sampled <- readIORef liveSample
    inFlight <- readIORef peak
    pure
      Observation
        { obsPeakLive = max sampled (gcdetails_live_bytes (gc after))
        , obsBaselineLive = baseline
        , obsFragmentation = gcdetails_mem_in_use_bytes (gc after) - gcdetails_live_bytes (gc after)
        , obsPeakInFlight = inFlight
        , obsAllocated = allocated_bytes after - allocated_bytes before
        , obsInsideNanos = inside
        , obsRunNanos = runEnded - runStarted
        , obsObjectives = fmap Tune.trialResultObjective results
        , obsUpdates = fmap Tune.trialResultUpdatesExecuted results
        }

growth :: Observation -> Word64
growth o = obsPeakLive o - min (obsPeakLive o) (obsBaselineLive o)

-- | The ceiling for aggregate live growth on this workload (the 10,000-example
-- feature set plus every in-flight trial's weights, optimizer state and
-- per-update arrays). Chosen prospectively from the data size, not fitted.
aggregateCeiling :: Word64
aggregateCeiling = 192 * 1024 * 1024

record :: FilePath -> Observation -> IO ()
record name o = do
  createDirectoryIfMissing True ".build/runtime/tuning-memory"
  Text.IO.writeFile
    (".build/runtime/tuning-memory/" <> name <> ".txt")
    ( Text.unlines
        [ "baseline-live-bytes " <> Text.pack (show (obsBaselineLive o))
        , "peak-live-bytes " <> Text.pack (show (obsPeakLive o))
        , "aggregate-growth-bytes " <> Text.pack (show (growth o))
        , "fragmentation-bytes " <> Text.pack (show (obsFragmentation o))
        , "peak-in-flight " <> Text.pack (show (obsPeakInFlight o))
        , "allocated-bytes " <> Text.pack (show (obsAllocated o))
        , "seconds-inside-trial-work " <> Text.pack (show (fromIntegral (obsInsideNanos o) / 1.0e9 :: Double))
        , "seconds-run " <> Text.pack (show (fromIntegral (obsRunNanos o) / 1.0e9 :: Double))
        ]
    )

residency :: TestTree
residency =
  testGroup
    "Phase 302.1 115.2.v1.memory"
    [ testCase "retained assertion control" $ do
        o <- observe 2 6 2 0
        record "residency" o
        assertBool "a real run allocates" (obsAllocated o > 0)
        assertBool "live residency was sampled during the run" (obsPeakLive o > 0)
        assertBool "in-flight work was observed" (obsPeakInFlight o >= 1)
        -- Before the rung result was evaluated inside the concurrent region, only
        -- about 17% of the run happened there (the rest was forced sequentially
        -- afterwards); now the summed in-region time covers the whole run.
        assertBool
          "the trial compute ran inside its observed region, not deferred past it"
          (obsInsideNanos o * 10 >= obsRunNanos o * 8)
        assertBool "aggregate growth stays under the ceiling" (growth o < aggregateCeiling)
        assertBool "fragmentation is a measured quantity" (obsFragmentation o < 4 * aggregateCeiling)
    ]

semantics :: TestTree
semantics =
  testGroup
    "Phase 302.1 115.2.v1.semantics"
    [ testCase "retained assertion control" $ do
        -- The capability width bounds concurrency only; outputs are unchanged.
        narrow <- observe 1 4 2 0
        wide <- observe 2 4 2 0
        obsObjectives wide @?= obsObjectives narrow
        obsUpdates wide @?= obsUpdates narrow
        again <- observe 2 4 2 0
        obsObjectives again @?= obsObjectives wide
        assertBool "every trial executed updates" (all (> 0) (obsUpdates wide))
        length (obsObjectives wide) @?= 4
    ]

feature :: TestTree
feature =
  testGroup
    "Phase 302.1 115.2.d1.feature"
    [ testCase "retained assertion control" $ do
        -- The objective is measured on the held-out set: the same training with a
        -- validation set whose labels disagree yields a different objective.
        agreeing <- observe 2 2 1 0
        shifted <- observe 2 2 1 1
        assertBool
          "held-out labels influence the objective"
          (obsObjectives agreeing /= obsObjectives shifted)
        obsUpdates agreeing @?= obsUpdates shifted
        assertBool "materialized features were resident" (obsPeakLive agreeing > 0)
    ]

concurrency :: TestTree
concurrency =
  testGroup
    "Phase 302.1 115.2.d2.concurrency"
    [ testCase "retained assertion control" $ do
        -- A plan cohort of four on two capabilities never exceeds two live trials.
        o <- observe 2 8 4 0
        assertBool "in-flight trials never exceed the effective capability" (obsPeakInFlight o <= 2)
        assertBool "in-flight work was observed" (obsPeakInFlight o >= 1)
        -- Pending, training, evaluation and publication memory are counted together,
        -- not one trial heap as an aggregate ceiling: growth does not scale with
        -- trial count past the live width.
        small <- observe 2 2 2 0
        large <- observe 2 8 2 0
        assertBool
          "aggregate growth is bounded by live trials, not total trials"
          (growth large <= 2 * growth small + 32 * 1024 * 1024)
        assertBool "aggregate growth stays under the ceiling" (growth large < aggregateCeiling)
        before <- getNumCapabilities
        _ <- observe 2 2 2 0
        after <- getNumCapabilities
        after @?= before
    ]

recheck :: TestTree
recheck =
  testGroup
    "Phase 302.1 278.1.rem.tuning-memory"
    [ testCase "retained assertion control" $ do
        -- Allocation, concurrency and affected outputs are rechecked on the
        -- current candidate; per-trial allocation is bounded.
        o <- observe 2 6 2 0
        record "recheck" o
        let perTrial = obsAllocated o `div` 6
        assertBool "per-trial allocation is bounded" (perTrial < 4 * 1024 * 1024 * 1024)
        assertBool "concurrency within capability" (obsPeakInFlight o <= 2)
        length (obsObjectives o) @?= 6
        assertBool "objectives are finite" (all (\v -> not (isNaN v || isInfinite v)) (obsObjectives o))
    ]
