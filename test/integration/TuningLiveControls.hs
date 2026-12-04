{-# LANGUAGE OverloadedStrings #-}

-- | Sprint 302.4 controls: standard Hyperband brackets, the resumable exact sweep,
-- the grid-evidence refusals, and the two live controls that run the complete
-- canonical sampler x scheduler x pruner grid through the live tuner and restart a
-- partially completed sweep from its persisted checkpoints. The live controls fail
-- when the publication is absent, when any combination is missing, when a record is
-- stale or corrupt, and when the restarted ranking or outcome differs.
module TuningLiveControls
  ( groups
  )
where

import Control.Concurrent (threadDelay)
import Control.Monad (forM, forM_, unless, when)
import Crypto.Hash.SHA256 qualified as SHA256
import Data.ByteString qualified as ByteString
import Data.Char (intToDigit)
import Data.Maybe (isNothing)
import Data.Text (Text)
import Data.Text qualified as Text
import Data.Text.Encoding qualified as Text.Encoding
import Data.Text.IO qualified as Text.IO
import System.Directory (createDirectoryIfMissing, doesFileExist)
import System.FilePath ((</>))
import Test.Tasty (TestTree, testGroup)
import Test.Tasty.HUnit (assertBool, assertFailure, testCase, (@?=))

import GenericRlLiveControls
  ( clusterJobBackend
  , kubectl
  , kubectlJobExists
  , pickRandomSuffix
  , publishThroughCursorOrFail
  , requireCompletedLiveWorkflow
  , requireLivePublication
  , subscriptionFixture
  , topologyTopic
  )
import JitML.Cluster.Publication qualified as Publication
import JitML.Coordinator.Topology (ProtocolRoute (..))
import JitML.Numerics.MlpDevice (pureReferenceMlpDevice)
import JitML.Plan.Command qualified as PlanCommand
import JitML.Plan.Plan (finiteMeasurementValue)
import JitML.Plan.Workload (tuningPlanId)
import JitML.Product.SourceDigest (SourceStamp (..), computeSourceStampIn)
import JitML.Proto.Tune qualified as ProtoTune
import JitML.Run.Contract (finishContract, initialProgress)
import JitML.Run.WorkloadContract
  ( TuningCompletion (..)
  , TuningSweepCompletion (..)
  , ingestTuneEvent
  , tuningCompletionContract
  )
import JitML.Service.Capabilities
  ( SubscriptionOwnership (..)
  , SubscriptionStart (..)
  , pulsarPublish
  )
import JitML.Service.MinIOSubprocess qualified as MinIOSubprocess
import JitML.Service.PulsarWebSocketSubprocess qualified as PulsarWebSocketSubprocess
import JitML.Sub.Outcome (ProcessOutcome (..))
import JitML.Substrate (Substrate (..))
import JitML.Test.LivePulsarTransport (livePulsarTransport)
import JitML.Test.LiveWorkflow qualified as LiveWorkflow
import JitML.Test.Report (ReportCardKnobs (..), loadReportCardKnobs)
import JitML.Tune.Catalog qualified as Tune
import JitML.Tune.GridEvidence
import JitML.Tune.Resume qualified as TuneResume
import TuningExactResumeControls (exactResume)
import TuningFixture
  ( fixtureConfig
  , fixtureProblem
  , fixtureSpec
  , fixtureTrainSet
  , fixtureValidationSet
  )

groups :: [TestTree]
groups = [hyperbandBrackets, exactResume, gridEvidenceRefusals, liveGrid, liveRestart]

-- ---------------------------------------------------------------------------
-- Hyperband

hyperbandBrackets :: TestTree
hyperbandBrackets =
  testGroup
    "Phase 302.4 hyperband brackets"
    [ testCase "retained assertion control" $ do
        -- The declared ceiling of 1000 updates with eta 3 has seven brackets whose rungs are
        -- ceil (R / eta^(s-i)).
        let brackets = Tune.hyperbandBrackets 64 3 1000
        fmap Tune.hyperbandBracketIndex brackets @?= [6, 5, 4, 3, 2, 1, 0]
        sum (fmap Tune.hyperbandBracketTrials brackets) @?= 64
        fmap Tune.hyperbandBracketRungs brackets
          @?= [ [2, 5, 13, 38, 112, 334]
              , [5, 13, 38, 112, 334]
              , [13, 38, 112, 334]
              , [38, 112, 334]
              , [112, 334]
              , [334]
              , []
              ]
        assertBool "every bracket has a trial" (all ((>= 1) . Tune.hyperbandBracketTrials) brackets)
        -- More exploratory brackets start with at least as many configurations.
        let sizes = fmap Tune.hyperbandBracketTrials brackets
        assertBool
          "bracket sizes do not increase as s falls"
          (and (zipWith (>=) sizes (withoutFirst sizes)))
        -- Fewer trials than brackets use the most exploratory brackets, one trial each.
        fmap Tune.hyperbandBracketTrials (Tune.hyperbandBrackets 3 3 1000) @?= [1, 1, 1]
        fmap Tune.hyperbandBracketIndex (Tune.hyperbandBrackets 3 3 1000) @?= [6, 5, 4]
        -- A ceiling that no rung can precede has a single full-budget bracket, and a
        -- degenerate eta never loops.
        fmap Tune.hyperbandBracketRungs (Tune.hyperbandBrackets 5 3 2) @?= [[]]
        fmap Tune.hyperbandBracketTrials (Tune.hyperbandBrackets 5 1 10) @?= [5]
        -- The cohort slices are the brackets, contiguous and in execution order.
        let hyperbandSpec = (fixtureSpec 64 1) {Tune.tuningExecutionScheduler = Tune.TuningScheduler Tune.Hyperband 3 1000 1}
            slices = Tune.exactCohortSlices hyperbandSpec 64 1 3 1000
        concat slices @?= [0 .. 63]
        fmap length slices @?= sizes
    , testCase "exact Hyperband execution honours each bracket's own rungs" $ do
        let spec =
              (fixtureSpec 7 1)
                { Tune.tuningExecutionScheduler = Tune.TuningScheduler Tune.Hyperband 3 9 1
                }
            brackets = Tune.hyperbandBrackets 7 3 9
            slices = Tune.exactCohortSlices spec 7 1 3 9
        fmap length slices @?= fmap Tune.hyperbandBracketTrials brackets
        results <-
          Tune.trialObjectiveResultsWithDeviceForExecutionSpec
            pureReferenceMlpDevice
            31
            spec
            fixtureProblem
            fixtureConfig
            fixtureTrainSet
            (fixtureValidationSet 0)
            >>= either (assertFailure . Text.unpack) pure
        fmap Tune.trialResultIndex results @?= [0 .. 6]
        -- Each bracket's trials follow exactly that bracket's rungs, and every bracket
        -- carries at least one trial to the ceiling.
        forM_ (zip brackets slices) $ \(bracket, slice) -> do
          let ladder = Tune.hyperbandBracketRungs bracket <> [9]
              trialsOf = [r | r <- results, Tune.trialResultIndex r `elem` slice]
          assertBool
            "a bracket reaches the ceiling"
            (any ((== Tune.ReachedMaxBudget) . Tune.trialResultDisposition) trialsOf)
          forM_ trialsOf $ \r ->
            fmap Tune.trialObservationUpdates (Tune.trialResultObservations r)
              @?= takeWhile (<= Tune.trialResultUpdatesExecuted r) ladder
    ]

-- ---------------------------------------------------------------------------
-- Grid evidence refusals

syntheticOutcome :: Int -> Int -> GridCombo -> SweepOutcome
syntheticOutcome trials budget combo =
  SweepOutcome
    { outcomeCombo = combo
    , outcomeExperimentHash = "exp-" <> comboLabel combo
    , outcomeTrialBudget = trials
    , outcomeBudgetPerTrial = budget
    , outcomeTrials =
        [ ( i
          , fromIntegral i / 100
          , if i == 0 then budget else 1
          , if i == 0 then Tune.ReachedMaxBudget else Tune.SchedulerStopped Tune.ASHA 1
          , [(if i == 0 then budget else 1, fromIntegral i / 100)]
          )
        | i <- [0 .. trials - 1]
        ]
    , outcomeBestObjective = 0
    , outcomeCompleted = trials
    , outcomePromoted = 1
    , outcomePruned = 0
    }

gridEvidenceRefusals :: TestTree
gridEvidenceRefusals =
  testGroup
    "Phase 302.4 grid evidence refusals"
    [ testCase "retained assertion control" $ do
        length canonicalGrid @?= 132
        firstCombo <- fixtureFirst canonicalGrid
        let full = fmap (syntheticOutcome 4 9) canonicalGrid
        firstOutcome <- fixtureFirst full
        checkGrid 4 9 full @?= Right ()
        -- A partial grid fails by naming what is missing.
        checkGrid 4 9 (withoutFirst full) @?= Left (GridIncomplete [firstCombo])
        checkGrid 4 9 (take 100 full) @?= Left (GridIncomplete (drop 100 canonicalGrid))
        checkGrid 4 9 (firstOutcome : full) @?= Left (GridDuplicate firstCombo)
        -- Budgets, transcript counts and promotion are each checked.
        checkGrid 5 9 full @?= Left (GridBudgetMismatch firstCombo)
        checkGrid
          4
          9
          (firstOutcome {outcomeTrials = take 3 (outcomeTrials firstOutcome)} : withoutFirst full)
          @?= Left (GridTranscriptCount firstCombo 4 3)
        checkGrid
          4
          9
          ( firstOutcome
              { outcomeTrials =
                  [ (i, v, u, Tune.SchedulerStopped Tune.ASHA 1, obs) | (i, v, u, _, obs) <- outcomeTrials firstOutcome
                  ]
              }
              : withoutFirst full
          )
          @?= Left (GridNoPromotion firstCombo)
        checkGrid 4 9 (firstOutcome {outcomeCompleted = 3} : withoutFirst full)
          @?= Left (GridOutcomeDisagrees firstCombo)
        -- A retained record round-trips and a stale (edited) or truncated one is refused.
        let outcome = syntheticOutcome 4 9 firstCombo
            rendered = renderSweepOutcome outcome
        parseSweepOutcome rendered @?= Just outcome
        assertBool
          "edited record refused"
          (isNothing (parseSweepOutcome (Text.replace "best 0.0" "best 0.9" rendered)))
        assertBool
          "truncated record refused"
          (isNothing (parseSweepOutcome (Text.take (Text.length rendered `div` 2) rendered)))
        assertBool
          "record naming an unknown sampler refused"
          (isNothing (parseSweepOutcome (Text.replace "sampler Grid" "sampler Imaginary" rendered)))
        -- A restart is accepted only from a genuinely partial sweep with an identical outcome.
        compareRestart True 2 5 outcome outcome @?= Right ()
        compareRestart True 0 5 outcome outcome @?= Left (RestartNotPartial 0 5)
        compareRestart True 5 5 outcome outcome @?= Left (RestartNotPartial 5 5)
        compareRestart True 2 5 outcome outcome {outcomeBudgetPerTrial = 8} @?= Left RestartDifferentPlan
        let swapped =
              outcome
                { outcomeTrials =
                    [ (i, 0.99 - v, u, d, [(up, 0.99 - o) | (up, o) <- obs]) | (i, v, u, d, obs) <- outcomeTrials outcome
                    ]
                }
        compareRestart True 2 5 outcome swapped @?= Left RestartRankingMismatch
        let oneTrial =
              outcome
                { outcomeTrials =
                    [ if i == 2 then (i, v, u + 1, d, obs) else (i, v, u, d, obs)
                    | (i, v, u, d, obs) <- outcomeTrials outcome
                    ]
                }
        compareRestart True 2 5 outcome oneTrial @?= Left (RestartTrialMismatch 2)
        compareRestart True 2 5 outcome outcome {outcomeBestObjective = 0.5}
          @?= Left (RestartOutcomeMismatch "best objective")
        compareRestart True 2 5 outcome outcome {outcomePruned = 1}
          @?= Left (RestartOutcomeMismatch "trial counts")
    ]

-- ---------------------------------------------------------------------------
-- Live

gridDirectory :: Text -> FilePath
gridDirectory stamp = ".build/runtime/live-tune-grid" </> Text.unpack (Text.take 16 stamp)

recordPath :: FilePath -> GridCombo -> FilePath
recordPath directory combo = directory </> Text.unpack (comboLabel combo) <> ".record"

currentStamp :: IO Text
currentStamp = do
  stamp <- computeSourceStampIn "."
  either (assertFailure . Text.unpack) (pure . stampSha256) stamp

declaredBudgets :: IO (Int, Int)
declaredBudgets = do
  knobs <- loadReportCardKnobs "cabal.project" >>= either (assertFailure . Text.unpack) pure
  pure (knobTuneTrials knobs, knobTuneBudgetPerTrial knobs)

sweepSeed :: Int
sweepSeed = 1729

-- | The live grid runs the synthetic-dataset exact spec: the worker's numerical Job
-- is limited to 1536 MiB on the Mac-local profile, which cannot hold the real MNIST
-- dataset (the worker is OOM-killed while loading it), so the sweep exercises the
-- real optimizer, scheduler, pruner, store and daemon path on the synthetic dataset.
gridSpec :: GridCombo -> Int -> Int -> Tune.TuningExecutionSpec
gridSpec combo trials budget =
  Tune.legacyTuningExecutionSpec
    (comboSampler combo)
    (comboScheduler combo)
    (comboPruner combo)
    (fromIntegral sweepSeed)
    (fromIntegral trials)
    1
    (fromIntegral budget)

rawSweep :: Substrate -> Text -> GridCombo -> Int -> Int -> ProtoTune.StartSweep
rawSweep substrate hash combo trials budget =
  ProtoTune.StartSweep
    { ProtoTune.ssExperimentHash = hash
    , ProtoTune.ssDhallObjectKey = "experiments/mnist-tune.dhall"
    , ProtoTune.ssSubstrate = substrate
    , ProtoTune.ssSweepSeed = fromIntegral sweepSeed
    , ProtoTune.ssTrialBudget = fromIntegral trials
    , ProtoTune.ssBudgetPerTrial = fromIntegral budget
    , ProtoTune.ssSampler = Text.pack (show (comboSampler combo))
    , ProtoTune.ssScheduler = Text.pack (show (comboScheduler combo))
    , ProtoTune.ssPruner = Text.pack (show (comboPruner combo))
    , ProtoTune.ssParallelism = 1
    , ProtoTune.ssPromotions = 1
    , ProtoTune.ssPlanId = ""
    , ProtoTune.ssResolvedPlan = ""
    }

-- | A unique, Kubernetes-safe (lowercase hex) experiment hash for one live sweep.
sweepHash :: Text -> GridCombo -> Text -> Text
sweepHash stamp combo role =
  Text.take
    16
    ( Text.pack
        ( concatMap
            byteHex
            ( ByteString.unpack
                (SHA256.hash (Text.Encoding.encodeUtf8 (stamp <> "|" <> comboLabel combo <> "|" <> role)))
            )
        )
    )
 where
  byteHex byte = [intToDigit (fromIntegral byte `div` 16), intToDigit (fromIntegral byte `mod` 16)]

-- | Run one sweep to completion through the live daemon and read back what it
-- persisted: one transcript per trial, and the published outcome.
runLiveSweep :: Publication.ClusterPublication -> GridCombo -> Text -> Int -> Int -> IO SweepOutcome
runLiveSweep publication combo hash trials budget = do
  let edgePort = Publication.publicationEdgePort publication
      pulsarSettings = PulsarWebSocketSubprocess.pulsarSettingsForLocalEdge edgePort
      minioSettings = MinIOSubprocess.minioSettingsForLocalEdge edgePort
      substrate = Publication.publicationSubstrate publication
      spec = gridSpec combo trials budget
  (start, plan) <-
    either (assertFailure . ("invalid live sweep plan: " <>) . Text.unpack) pure $
      PlanCommand.prepareStartSweepWithExecutionSpec spec (rawSweep substrate hash combo trials budget)
  suffix <- pickRandomSuffix
  let commandTopic = topologyTopic TuneCommandRoute substrate
      eventTopic = topologyTopic TuneEventRoute substrate
      contract = tuningCompletionContract plan
      subscription = subscriptionFixture eventTopic ("live-grid-" <> hash <> "-" <> suffix) FromLatest Owned
      workflow =
        LiveWorkflow.LiveWorkflow
          { LiveWorkflow.liveWorkflowPlanId = tuningPlanId plan
          , LiveWorkflow.liveWorkflowCommand =
              LiveWorkflow.ProtocolCommand commandTopic (ProtoTune.TuneStart start)
          , LiveWorkflow.liveWorkflowEventSource = LiveWorkflow.pulsarEventSource subscription
          , LiveWorkflow.liveWorkflowInitialProgress = initialProgress contract
          , LiveWorkflow.liveWorkflowIngest = ingestTuneEvent plan
          , LiveWorkflow.liveWorkflowFinish = finishContract contract
          , LiveWorkflow.liveWorkflowRenderViolation = Text.pack . show
          }
      backend = clusterJobBackend (tuningPlanId plan) ("jitml-tune-" <> hash) 21600 21600
  result <- LiveWorkflow.runLiveWorkflow workflow (livePulsarTransport pulsarSettings) backend
  completed <- requireCompletedLiveWorkflow ("live sweep " <> comboLabel combo) result
  let completion = LiveWorkflow.completedRunEvidence completed
      sweep = tuningCompletedSweep completion
  readOutcome
    minioSettings
    combo
    hash
    trials
    budget
    (fromIntegral (tuningSweepTrialsCompleted sweep))
    (fromIntegral (tuningSweepTrialsPromoted sweep))
    (fromIntegral (tuningSweepTrialsPruned sweep))
    (finiteMeasurementValue (tuningSweepBestObjective sweep))

-- | Read every persisted transcript of a sweep from the live store; any absent or
-- undecodable transcript fails the read.
readOutcome
  :: MinIOSubprocess.MinIOSettings
  -> GridCombo
  -> Text
  -> Int
  -> Int
  -> Int
  -> Int
  -> Int
  -> Double
  -> IO SweepOutcome
readOutcome minioSettings combo hash trials budget completed promoted pruned best = do
  let seeds = [sweepSeed + i | i <- [0 .. trials - 1]]
  outcome <- MinIOSubprocess.runMinIOSubprocess minioSettings (TuneResume.replaySweep hash seeds)
  unless (null (TuneResume.resumeReadFailures outcome)) $
    assertFailure ("persisted transcripts unreadable: " <> show (TuneResume.resumeReadFailures outcome))
  let transcripts = TuneResume.resumedTrials outcome
  when (length transcripts /= trials) $
    assertFailure
      ("expected " <> show trials <> " persisted transcripts, found " <> show (length transcripts))
  trialRows <- forM transcripts $ \t -> do
    objective <- fixtureFirst (Tune.transcriptValues t)
    pure
      ( Tune.transcriptTrialSeed t - sweepSeed
      , objective
      , Tune.transcriptUpdatesExecuted t
      , Tune.transcriptDisposition t
      , [ (Tune.trialObservationUpdates o, Tune.trialObservationObjective o)
        | o <- Tune.transcriptObservations t
        ]
      )
  pure
    SweepOutcome
      { outcomeCombo = combo
      , outcomeExperimentHash = hash
      , outcomeTrialBudget = trials
      , outcomeBudgetPerTrial = budget
      , outcomeTrials = trialRows
      , outcomeBestObjective = best
      , outcomeCompleted = completed
      , outcomePromoted = promoted
      , outcomePruned = pruned
      }

liveGrid :: TestTree
liveGrid =
  testGroup
    "Phase 302.4 177.1.live.grid"
    [ testCase "retained assertion control" $ do
        publication <- requireLivePublication
        (trials, budget) <- declaredBudgets
        stamp <- currentStamp
        let directory = gridDirectory stamp
        createDirectoryIfMissing True directory
        -- Every combination runs once for this source; a record from a previous attempt of
        -- the same source is reused only if it parses, names this combination and used the
        -- declared budgets, so a corrupt or stale record is rerun rather than trusted.
        forM_ canonicalGrid $ \combo -> do
          existing <- readRecord directory combo
          let usable = case existing of
                Just o -> outcomeCombo o == combo && outcomeTrialBudget o == trials && outcomeBudgetPerTrial o == budget
                Nothing -> False
          unless usable $ do
            let hash = sweepHash stamp combo "uninterrupted"
            outcome <- runLiveSweep publication combo hash trials budget
            Text.IO.writeFile (recordPath directory combo) (renderSweepOutcome outcome)
        outcomes <- forM canonicalGrid $ \combo ->
          readRecord directory combo
            >>= maybe (assertFailure ("missing or unreadable record for " <> Text.unpack (comboLabel combo))) pure
        either (assertFailure . show) pure (checkGrid trials budget outcomes)
        length outcomes @?= 132
    ]

readRecord :: FilePath -> GridCombo -> IO (Maybe SweepOutcome)
readRecord directory combo = do
  let path = recordPath directory combo
  exists <- doesFileExist path
  if exists then parseSweepOutcome <$> Text.IO.readFile path else pure Nothing

-- | The combinations whose sweep is restarted. A live sweep on the synthetic dataset
-- is compute-bound only for a FIFO scheduler (about two minutes, one persisted cohort
-- every couple of seconds); ASHA, successive-halving and Hyperband sweeps finish in
-- seconds, faster than a Job can be deleted, so only FIFO sweeps can be interrupted
-- mid-way. Samplers and pruners are varied; the ASHA and Hyperband restart equality
-- is covered cohort by cohort by the local resume controls.
restartCombos :: [GridCombo]
restartCombos =
  [ GridCombo Tune.TPE Tune.Fifo Tune.NoPruner
  , GridCombo Tune.GeneticAlgorithm Tune.Fifo Tune.MedianPruner
  , GridCombo Tune.Random Tune.Fifo Tune.PercentilePruner
  ]

liveRestart :: TestTree
liveRestart =
  testGroup
    "Phase 302.4 177.1.live.restart"
    [ testCase "retained assertion control" $ do
        publication <- requireLivePublication
        (trials, budget) <- declaredBudgets
        stamp <- currentStamp
        let directory = gridDirectory stamp
            edgePort = Publication.publicationEdgePort publication
            minioSettings = MinIOSubprocess.minioSettingsForLocalEdge edgePort
        createDirectoryIfMissing True directory
        forM_ restartCombos $ \combo -> do
          -- The uninterrupted outcome is the grid's own record for this combination.
          uninterrupted <-
            readRecord directory combo
              >>= maybe
                (assertFailure ("run the live grid first: no record for " <> Text.unpack (comboLabel combo)))
                pure
          let hash = sweepHash stamp combo "restarted"
              spec = gridSpec combo trials budget
              eta = fromIntegral (Tune.tuningSchedulerEta (Tune.tuningExecutionScheduler spec))
              totalCohorts = length (Tune.exactCohortSlices spec trials 1 eta budget)
          -- Start the sweep, let it persist some cohorts, then kill its worker.
          killedAt <- startAndKillPartial publication combo hash trials budget totalCohorts minioSettings
          assertBool
            "the sweep was interrupted strictly between its first and last cohort"
            (killedAt > 0 && killedAt < totalCohorts)
          -- Restart it from its persisted checkpoints and let it finish.
          restarted <- runLiveSweep publication combo hash trials budget
          either
            (assertFailure . show)
            pure
            (compareRestart (isMaximise spec) killedAt totalCohorts uninterrupted restarted)
          Text.IO.writeFile
            (directory </> Text.unpack (comboLabel combo) <> ".restart")
            (renderSweepOutcome restarted)
    ]
 where
  isMaximise spec = case Tune.tuningExecutionObjectives spec of
    [objective] -> Tune.tuningObjectiveDirection objective == "Maximise"
    _ -> True

-- | Dispatch a sweep, wait until at least one but not all cohort checkpoints are
-- persisted, delete its Job, and report how many checkpoints survived.
startAndKillPartial
  :: Publication.ClusterPublication
  -> GridCombo
  -> Text
  -> Int
  -> Int
  -> Int
  -> MinIOSubprocess.MinIOSettings
  -> IO Int
startAndKillPartial publication combo hash trials budget totalCohorts minioSettings = do
  let edgePort = Publication.publicationEdgePort publication
      pulsarSettings = PulsarWebSocketSubprocess.pulsarSettingsForLocalEdge edgePort
      substrate = Publication.publicationSubstrate publication
      spec = gridSpec combo trials budget
      jobName = "jitml-tune-" <> hash
  (start, plan) <-
    either (assertFailure . Text.unpack) pure $
      PlanCommand.prepareStartSweepWithExecutionSpec spec (rawSweep substrate hash combo trials budget)
  let commandTopic = topologyTopic TuneCommandRoute substrate
  _ <- pure plan
  publishThroughCursorOrFail
    commandTopic
    "StartSweep"
    ( PulsarWebSocketSubprocess.runPulsarWebSocketSubprocess
        pulsarSettings
        (pulsarPublish commandTopic (ProtoTune.TuneStart start))
    )
  -- Poll the store for persisted cohort checkpoints.
  let count = do
        outcome <-
          MinIOSubprocess.runMinIOSubprocess minioSettings (TuneResume.restoreCohortCheckpoints hash)
        pure (either (const 0) length outcome)
      wait attempts
        | attempts <= (0 :: Int) = assertFailure "no cohort checkpoint was persisted before the deadline"
        | otherwise = do
            persisted <- count
            if persisted >= 1 && persisted < totalCohorts
              then pure persisted
              else do
                when (persisted >= totalCohorts) $ assertFailure "the sweep finished before it could be interrupted"
                threadDelaySeconds 1
                wait (attempts - 1)
  _ <- wait 3600
  -- Delete the worker, then read what survived (it may have advanced during the delete).
  _ <- kubectl ["delete", "job", jobName, "-n", "platform", "--wait=true"]
  gone <- not <$> kubectlJobExists jobName
  assertBool "the interrupted sweep's Job is gone" gone
  survived <- count
  -- The daemon deduplicates an identical StartSweep for an hour from memory, so the
  -- restart first restarts the daemon roles, as an operator recovering from the loss
  -- would, and waits for them before publishing the same command again.
  restart <-
    kubectl
      ["rollout", "restart", "deployment/jitml-service", "deployment/jitml-coordinator", "-n", "platform"]
  assertSucceeded "daemon rollout restart" restart
  forM_ ["deployment/jitml-service", "deployment/jitml-coordinator"] $ \deployment -> do
    status <- kubectl ["rollout", "status", deployment, "-n", "platform", "--timeout=600s"]
    assertSucceeded ("rollout status " <> deployment) status
  pure survived
 where
  threadDelaySeconds n = threadDelay (n * 1000000)
  assertSucceeded label outcome = case outcome of
    ProcessSucceeded _ -> pure ()
    ProcessFailed _ -> assertFailure (Text.unpack label <> " failed")

withoutFirst :: [a] -> [a]
withoutFirst items = case items of
  [] -> []
  _ : rest -> rest

fixtureFirst :: [a] -> IO a
fixtureFirst values = case values of
  value : _ -> pure value
  [] -> assertFailure "expected a non-empty tuning grid or transcript" >> fail "unreachable"
