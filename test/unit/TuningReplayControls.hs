{-# LANGUAGE OverloadedStrings #-}

-- | Controls for canonical tuning event replay (Phase 302.3). The producer is the
-- real deterministic sweep, the store is a real directory of durable event files,
-- and the reader is the production reader. Every sampler x scheduler x pruner
-- combination of the canonical grid is resumed from a partial sweep and compared
-- with the uninterrupted sweep.
module TuningReplayControls
  ( replayOrder
  , replayEquality
  )
where

import Control.Monad (forM, forM_)
import Data.Text qualified as Text
import Data.Text.IO qualified as Text.IO
import System.Directory (createDirectory, listDirectory, removeFile)
import System.FilePath ((</>))
import System.IO.Temp (withSystemTempDirectory)
import Test.Tasty (TestTree, testGroup)
import Test.Tasty.HUnit (assertBool, assertFailure, testCase, (@?=))

import JitML.Tune.Catalog
import JitML.Tune.EventLog

planFor :: Sampler -> TuningPlanIdentity
planFor sampler = TuningPlanIdentity sampler Fifo NoPruner (samplerSeed sampler) 6 2 3

fullRun :: TuningPlanIdentity -> IO [TrialObjectiveResult]
fullRun plan =
  either (assertFailure . Text.unpack) pure $
    trialObjectiveResultsForSeededBudget
      (planSeed plan)
      (planSampler plan)
      (planParallelism plan)
      (planUpdates plan)
      (planTrials plan)

-- | A fixed, order-destroying permutation: reverse, then rotate by two.
scramble :: [a] -> [a]
scramble items = let reversed = reverse items in drop 2 reversed <> take 2 reversed

writeAll :: FilePath -> [TrialEvent] -> IO ()
writeAll directory = mapM_ (writeEvent directory)

withLog :: (FilePath -> IO a) -> IO a
withLog action = withSystemTempDirectory "jitml-tuning-events" $ \root -> do
  let directory = root </> "events"
  createDirectory directory
  action directory

summary :: TrialObjectiveResult -> (Int, Double, Int)
summary r = (trialResultIndex r, trialResultObjective r, trialResultUpdatesExecuted r)

replayOrder :: TestTree
replayOrder =
  testGroup
    "Phase 302.3 177.1.replay.order"
    [ testCase "retained assertion control" $ do
        let plan = planFor Grid
        results <- fullRun plan
        let events = eventsFromResults plan 1000000 results
        -- Events written in a destroyed order, with scrambled wall-clock times, come
        -- back in strategy-step and intra-step-rank order.
        withLog $ \directory -> do
          writeAll directory (scramble [e {evCreatedAtNs = 9000000 - evCreatedAtNs e} | e <- events])
          readEventLog directory plan >>= \case
            Right ordered -> do
              fmap (\e -> (evStep e, evRank e)) ordered @?= [(0, 0), (0, 1), (1, 0), (1, 1), (2, 0), (2, 1)]
              fmap evIndex ordered @?= [0 .. 5]
            Left problem -> assertFailure (show problem)
        -- A missing slot in the middle is refused; a missing tail is only an unfinished sweep.
        withLog $ \directory -> do
          writeAll directory events
          names <- listDirectory directory
          forM_
            [n | n <- names, "step-00000001-rank-00000000" `Text.isPrefixOf` Text.pack n]
            (removeFile . (directory </>))
          readEventLog directory plan >>= (@?= Left (EventMissing (1, 0)))
        withLog $ \directory -> do
          writeAll directory (take 3 events)
          readEventLog directory plan >>= (@?= Right 3) . fmap length
        -- A corrupt event (truncated), a tampered one (content edited, hash kept) and a
        -- forged hash are each refused.
        withLog $ \directory -> do
          writeAll directory events
          names <- listDirectory directory
          name <- case names of
            value : _ -> pure value
            [] -> assertFailure "expected a persisted event file" >> fail "unreachable"
          let target = directory </> name
          whole <- Text.IO.readFile target
          Text.IO.writeFile target (Text.take (Text.length whole `div` 2) whole)
          readEventLog directory plan >>= \outcome -> assertBool "truncated event refused" (isCorrupt outcome)
          Text.IO.writeFile target (Text.replace "objective " "objective 9" whole)
          readEventLog directory plan >>= \outcome -> assertBool "tampered event refused" (isCorrupt outcome)
        withLog $ \directory -> do
          writeAll directory events
          names <- listDirectory directory
          name <- case names of
            value : _ -> pure value
            [] -> assertFailure "expected a persisted event file" >> fail "unreachable"
          let target = directory </> name
          whole <- Text.IO.readFile target
          let forged =
                Text.unlines
                  [ if "hash " `Text.isPrefixOf` l then "hash " <> Text.replicate 64 "0" else l
                  | l <- Text.lines whole
                  , not ("end " `Text.isPrefixOf` l)
                  ]
          Text.IO.writeFile target forged
          readEventLog directory plan >>= \outcome -> assertBool "forged hash refused" (isCorrupt outcome)
        -- An event of another plan is refused; so is one whose slot disagrees with its index.
        withLog $ \directory -> do
          writeAll directory (take 4 events)
          writeEvent directory ((events !! 4) {evPlan = planIdentityText (planFor TPE)})
          readEventLog directory plan >>= \outcome -> assertBool "wrong-plan event refused" (isWrongPlan outcome)
        withLog $ \directory -> do
          writeAll directory (take 3 events)
          writeEvent directory ((events !! 3) {evRank = 0, evStep = 2})
          readEventLog directory plan >>= (@?= Left (EventSlotMismatch 3))
        -- Two different contents for one slot conflict; identical redelivery is idempotent.
        withLog $ \directory -> do
          writeAll directory events
          writeEvent directory ((events !! 2) {evObjective = evObjective (events !! 2) + 0.5})
          readEventLog directory plan >>= (@?= Left (EventConflict (1, 0)))
        withLog $ \directory -> do
          writeAll directory events
          writeEvent directory ((events !! 2) {evCreatedAtNs = 77})
          readEventLog directory plan >>= (@?= Right 6) . fmap length
        -- More events than the plan's budget is refused.
        withLog $ \directory -> do
          writeAll directory events
          let extra = TrialEvent (planIdentityText plan) 3 0 6 0.1 3 1
          writeEvent directory extra
          readEventLog directory plan >>= (@?= Left (EventBeyondBudget 7))
    ]
 where
  isCorrupt outcome = case outcome of Left (EventCorrupt _) -> True; _ -> False
  isWrongPlan outcome = case outcome of Left (EventWrongPlan _) -> True; _ -> False

replayEquality :: TestTree
replayEquality =
  testGroup
    "Phase 302.3 177.1.replay.equality"
    [ testCase "retained assertion control" $ do
        coverage <- forM samplerCatalog $ \sampler -> do
          let plan = planFor sampler
          full <- fullRun plan
          forM_ [1, 3, 4] $ \cut -> do
            let events = take cut (eventsFromResults plan 5000 full)
                changedClock = [e {evCreatedAtNs = 123456789 - evCreatedAtNs e * 13} | e <- events]
            resumed <- withLog $ \directory -> do
              -- Persisted in a scrambled order with different wall-clock times.
              writeAll directory (scramble changedClock)
              log' <- readEventLog directory plan >>= either (assertFailure . show) pure
              fmap summaryOfEvent log' @?= fmap summaryOfEvent events
              either (assertFailure . Text.unpack) pure (resumeFromEvents plan log')
            -- The strategy state and continuation equal the uninterrupted sweep exactly,
            -- including the hyperparameters the sampler chose for every trial.
            fmap summary resumed @?= fmap summary full
            fmap trialResultHyperparameters resumed @?= fmap trialResultHyperparameters full
            -- And so does every scheduler x pruner ranking over it.
            forM_ [(s, p) | s <- schedulerCatalog, p <- prunerCatalog] $ \(scheduler, pruner) ->
              fmap summary (applySchedulerAndPruner scheduler pruner resumed)
                @?= fmap summary (applySchedulerAndPruner scheduler pruner full)
          pure (length schedulerCatalog * length prunerCatalog)
        sum coverage @?= length samplerCatalog * length schedulerCatalog * length prunerCatalog
        -- A different strategy step order would change an adaptive sampler's choices, so the
        -- canonical order is load-bearing: feeding the events reversed into the fold is refused.
        let plan = planFor TPE
        full <- fullRun plan
        let reversedEvents = reverse (take 4 (eventsFromResults plan 0 full))
        case resumeTrialObjectiveResultsForSeededBudget
          (planSeed plan)
          (planSampler plan)
          (planParallelism plan)
          (planUpdates plan)
          (planTrials plan)
          [CompletedTrial (evIndex e) (evObjective e) (evUpdates e) | e <- reversedEvents] of
          Left message ->
            assertBool "non-canonical order refused" ("contiguous canonical prefix" `Text.isInfixOf` message)
          Right _ -> assertFailure "a reversed event log must not be accepted"
        -- The persisted state is load-bearing: perturbing the completed objectives changes
        -- what an adaptive sampler chooses for the remaining trials, so the equality above
        -- is not vacuous.
        let completedOf scale =
              [ CompletedTrial (evIndex e) (evObjective e * scale) (evUpdates e)
              | e <- take 4 (eventsFromResults plan 0 full)
              ]
            continued scale =
              either
                (const [])
                (fmap trialResultHyperparameters . drop 4)
                ( resumeTrialObjectiveResultsForSeededBudget
                    (planSeed plan)
                    (planSampler plan)
                    (planParallelism plan)
                    (planUpdates plan)
                    (planTrials plan)
                    (completedOf scale)
                )
        assertBool "the continuation was produced" (not (null (continued 1)))
        assertBool
          "a different completed history changes the continuation"
          (any (\scale -> continued scale /= continued 1) [0.05, 0.3, 2, -1])
        -- Wrong update counts are refused rather than absorbed.
        resumeTrialObjectiveResultsForSeededBudget
          (planSeed plan)
          (planSampler plan)
          2
          3
          6
          [CompletedTrial 0 0.5 9]
          @?= Left "completed trial update count disagrees with the plan"
    ]
 where
  summaryOfEvent e = (evStep e, evRank e, evIndex e, evObjective e, evUpdates e)
