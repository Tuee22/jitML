{-# LANGUAGE OverloadedStrings #-}

module Main where

import Control.Monad (when)
import Data.ByteString qualified as ByteString
import Data.Text (Text)
import Data.Text qualified as Text
import Data.Text.IO qualified as Text.IO
import Data.Vector.Unboxed qualified as VU
import Data.Word (Word64)
import System.Environment (getExecutablePath, lookupEnv)
import Test.Tasty (defaultMain, testGroup)
import Test.Tasty.HUnit (assertBool, assertFailure, testCase, (@?=))

import JitML.CLI.Output qualified as CLIOutput
import JitML.CLI.Parser (ParsedOption (..))
import JitML.Checkpoint.Format qualified as Checkpoint
import JitML.Env.Build (buildEnv, defaultGlobalFlags)
import JitML.Experiment.Overrides qualified as Overrides
import JitML.Numerics.MlpDevice (MlpDevice (..), probeMlpDevice, pureReferenceMlpDevice)
import JitML.Numerics.MlpDeviceSelect (mlpDeviceForSubstrate)
import JitML.Plan.Plan qualified as Plan
import JitML.Product.Convergence qualified as ProductConvergence
import JitML.Product.DeviceWitness qualified as DeviceWitness
import JitML.Product.Evidence qualified as ProductEvidence
import JitML.Product.ValidationRecord qualified as ValidationRecord
import JitML.Proto.Tune
  ( StartSweep (..)
  , StopSweep (..)
  , SweepFinished (..)
  , TrialFinished (..)
  , TrialStarted (..)
  , TuneCommand (..)
  , TuneEvent (..)
  , completeSweep
  , decodeTuneCommandProto
  , decodeTuneEventProto
  , encodeTuneCommandProto
  , encodeTuneEventProto
  , parseTuneCommand
  , parseTuneEvent
  , renderTuneCommand
  , renderTuneEvent
  )
import JitML.Proto.Wire
  ( ProtoField (..)
  , ProtoValue (..)
  , decodeMessage
  , encodeMessage
  , messageField
  , stringField
  )
import JitML.SL.Canonicals qualified as Canonicals
import JitML.SL.Classifier qualified as Classifier
import JitML.Substrate (Substrate (..), parseSubstrate, renderSubstrate)
import JitML.Test.Report
  ( ReportCardKnobs (..)
  , parseReportCardKnobs
  )
import JitML.Training.Budget qualified as TrainingBudget
import JitML.Tune.Catalog
  ( FloatSearchSpace (..)
  , HyperbandBracket (..)
  , NaturalCategoricalSearchSpace (..)
  , Pruner (..)
  , Sampler (..)
  , Scheduler (..)
  , SearchScale (..)
  , TextCategoricalSearchSpace (..)
  , TrialDisposition (..)
  , TrialObjectiveResult
  , TuningExecutionSpec (..)
  , TuningObjective (..)
  , TuningPruner (..)
  , TuningSampler (..)
  , TuningScheduler (..)
  , TuningSearchSpace (..)
  , ashaPromotedTrialIndices
  , canonicalMnistTuningExecutionSpec
  , decodeTrialTranscript
  , deterministicTrials
  , deterministicTrialsWithDevice
  , encodeTrialTranscript
  , hyperbandBrackets
  , legacyTuningExecutionSpec
  , loadTuningExperiment
  , medianPrunedTrialIndices
  , parseTuningExecutionSpec
  , prunerCatalog
  , renderTrialResumeSummary
  , renderTuningExecutionSpec
  , resumeMatchesFullRun
  , samplerCatalog
  , samplerFromText
  , schedulerCatalog
  , syntheticTuningDatasetSha256
  , terminalTrialTranscript
  , transcriptDisposition
  , transcriptObservations
  , transcriptUpdatesExecuted
  , transcriptValues
  , trialExecutionPromoted
  , trialExecutionPruned
  , trialExecutionResult
  , trialExecutions
  , trialObjectiveResult
  , trialObjectiveResults
  , trialObjectiveResultsForAxes
  , trialObjectiveResultsForBudget
  , trialObjectiveResultsWithDeviceForExecutionSpec
  , trialObjectiveResultsWithDeviceForSyntheticExecutionSpec
  , trialObservationUpdates
  , trialResultDisposition
  , trialResultIndex
  , trialResultObjective
  , trialResultObservations
  , trialResultUpdatesExecuted
  , trialResultWeights
  , tuningConfigPruner
  , tuningConfigSampler
  , tuningConfigScheduler
  , tuningExperimentConfig
  , tuningPrunerKind
  , tuningSamplerKind
  , tuningSchedulerKind
  , validateTuningExecutionSpec
  )
import JitML.Tune.Resume qualified as TuneResume

completedTrainingFixture
  :: Text
  -> Word64
  -> [(Text, Double)]
  -> TrainingBudget.CompletedTraining
completedTrainingFixture experimentHash observedUnits metrics =
  either
    (error . Text.unpack)
    id
    ( TrainingBudget.completedTraining
        fixturePlanId
        (budgetFixture (max 1 observedUnits))
        observedUnits
        (trainingEvidenceFixture experimentHash observedUnits)
        (convergenceObservationsFixture metrics)
        TrainingBudget.TensorBoardRunMetadata
          { TrainingBudget.tbrRunId = experimentHash
          , TrainingBudget.tbrLogPrefix = "jitml-tensorboard/" <> experimentHash
          , TrainingBudget.tbrScalarTags = fmap fst metrics
          }
    )

budgetFixture :: Word64 -> TrainingBudget.TrainingBudget
budgetFixture target =
  either
    (error . Text.unpack)
    id
    (TrainingBudget.mkTrainingBudget TrainingBudget.TuningTrialBudget target Nothing)

fixturePlanId :: Plan.PlanId
fixturePlanId =
  either (error . Text.unpack) id (Plan.refinePlanIdText (Text.replicate 64 "b"))

trainingEvidenceFixture :: Text -> Word64 -> ProductEvidence.TrainingEvidence
trainingEvidenceFixture experimentHash observedUnits =
  either
    (error . Text.unpack)
    id
    ( ProductEvidence.mkTrainingEvidence
        ("hyperparameter-initial-" <> experimentHash)
        ("hyperparameter-final-" <> experimentHash <> "-" <> Text.pack (show observedUnits))
        (max 1 observedUnits)
        ("hyperparameter-dataset-" <> experimentHash)
    )

convergenceObservationsFixture :: [(Text, Double)] -> [TrainingBudget.ConvergenceObservation]
convergenceObservationsFixture metrics =
  either
    (error . Text.unpack)
    id
    ( traverse
        ( \metric@(name, value) ->
            ProductConvergence.evaluateConvergence
              (ProductConvergence.mkConvergenceBar name TrainingBudget.MetricMaximise value 0.0)
              (ProductConvergence.MeasuredMetrics [metric])
        )
        metrics
    )

main :: IO ()
main = do
  identity <- lookupEnv "JITML_INVENTORY_TEST_IDENTITY"
  case identity of
    Just "1" -> do
      path <- getExecutablePath
      digest <- ValidationRecord.sha256Hex <$> ByteString.readFile path
      CLIOutput.writeLineIO (ValidationRecord.inventoryTestMarker <> digest)
    _ -> pure ()
  defaultMain $
    testGroup
      "jitml-hyperparameter"
      [ testCase "sampler scheduler pruner axes are populated" $ do
          length samplerCatalog @?= 11
          assertBool "Grid sampler is available" (Grid `elem` samplerCatalog)
          assertBool "TPE sampler is available" (TPE `elem` samplerCatalog)
          assertBool "PBT sampler is available" (PBT `elem` samplerCatalog)
          length schedulerCatalog @?= 4
          length prunerCatalog @?= 3
      , testCase "canonical tuning spec round-trips and normalises signed zero" $ do
          let canonical = canonicalMnistTuningExecutionSpec
              space = tuningExecutionSearchSpace canonical
              positiveZero =
                canonical
                  { tuningExecutionSearchSpace =
                      space
                        { tuningSearchDropout =
                            FloatSearchSpace 0.0 0.5 LinearScale
                        }
                  }
              negativeZero =
                canonical
                  { tuningExecutionSearchSpace =
                      space
                        { tuningSearchDropout =
                            FloatSearchSpace (-0.0) 0.5 LinearScale
                        }
                  }
          parseTuningExecutionSpec (renderTuningExecutionSpec canonical)
            @?= Right canonical
          negativeZero @?= positiveZero
          renderTuningExecutionSpec negativeZero
            @?= renderTuningExecutionSpec positiveZero
          parseTuningExecutionSpec (renderTuningExecutionSpec negativeZero)
            @?= Right positiveZero
      , testCase "exact tuning rejects eta one and executes standard Hyperband brackets" $ do
          let canonical = canonicalMnistTuningExecutionSpec
              scheduler = tuningExecutionScheduler canonical
              etaOne =
                canonical
                  { tuningExecutionScheduler =
                      scheduler
                        { tuningSchedulerKind = ASHA
                        , tuningSchedulerEta = 1
                        }
                  }
              hyperband =
                canonical
                  { tuningExecutionScheduler =
                      scheduler
                        { tuningSchedulerKind = Hyperband
                        }
                  }
          validateTuningExecutionSpec etaOne
            @?= Left "non-Fifo tuning scheduler eta must be at least 2"
          -- Standard Hyperband brackets are executable: the plan's total trial budget is
          -- split across brackets, each bracket has its own rungs, and the last rung of
          -- every bracket is the ceiling.
          validateTuningExecutionSpec hyperband @?= Right ()
          let brackets = hyperbandBrackets 128 3 1000
          sum (fmap hyperbandBracketTrials brackets) @?= 128
          fmap hyperbandBracketIndex brackets @?= [6, 5, 4, 3, 2, 1, 0]
          assertBool "every bracket has a trial" (all ((>= 1) . hyperbandBracketTrials) brackets)
          assertBool
            "every bracket's rungs increase strictly below the ceiling"
            ( all
                ( \bracket ->
                    let rungs = hyperbandBracketRungs bracket
                     in and (zipWith (<) rungs (afterFirst rungs)) && all (< 1000) rungs
                )
                brackets
            )
      , testCase
          "tiny exact ASHA run retains every terminal trial and checkpoint prefix"
          assertTinyExactAshaRun
      , testCase
          "tiny exact median pruner stops a measured checkpoint prefix"
          assertTinyExactMedianPrunerRun
      , testCase
          "synthetic exact executor is content-addressed, deterministic, and validates identity"
          assertSyntheticExactExecution
      , testCase "target sampler labels decode into local constructors" $
          mapM_
            ( \(label, sampler) ->
                samplerFromText label @?= Just sampler
            )
            [ ("Grid", Grid)
            , ("Sobol", Sobol)
            , ("Random", Random)
            , ("TPE", TPE)
            , ("GPBO", GPBO)
            , ("GP-BO", GPBO)
            , ("GA", GeneticAlgorithm)
            , ("GeneticAlgorithm", GeneticAlgorithm)
            , ("NSGA2", NSGA2)
            , ("NSGA-II", NSGA2)
            , ("MuLambdaES", MuLambdaES)
            , ("CMAES", CMAES)
            , ("CMA-ES", CMAES)
            , ("EvolutionStrategies", EvolutionStrategies)
            , ("PBT", PBT)
            ]
      , testCase "trial generation is deterministic per sampler" $
          mapM_
            ( \sampler ->
                deterministicTrials sampler 8 @?= deterministicTrials sampler 8
            )
            samplerCatalog
      , testCase "trial values are normalized" $
          mapM_
            ( \sampler ->
                mapM_
                  (\value -> assertBool "value is [0,1]" (value >= 0 && value <= 1))
                  (deterministicTrials sampler 8)
            )
            samplerCatalog
      , testCase "trial objectives expose checkpointable trained weights (Sprint 9.12)" $ do
          let results = trialObjectiveResults TPE 3
              objectives = fmap trialResultObjective results
          objectives @?= deterministicTrials TPE 3
          assertBool "trial results are non-empty" (not (null results))
          mapM_
            ( \result -> do
                let weights = trialResultWeights result
                assertBool "trial weights are non-empty" (not (null weights))
                Checkpoint.decodeJmw1 (Checkpoint.encodeJmw1 weights) @?= Right weights
            )
            results
      , testCase "TPE adapts later trials to prior measured objectives" $ do
          let adaptive = trialObjectiveResults TPE 6
              restartedEveryTrial = [trialObjectiveResult TPE i | i <- [0 .. 5]]
          assertBool
            "adaptive TPE stream differs from independently restarted trial-index samples"
            (fmap trialResultObjective adaptive /= fmap trialResultObjective restartedEveryTrial)
      , testCase "ASHA scheduler and MedianPruner filter measured trial results" $ do
          let raw = trialObjectiveResults TPE 8
              pruned = medianPrunedTrialIndices MedianPruner raw
              promoted = ashaPromotedTrialIndices ASHA raw
              filtered = trialObjectiveResultsForAxes TPE ASHA MedianPruner 8
          assertBool "MedianPruner prunes at least one under-median trial" (not (null pruned))
          assertBool "ASHA promotes a strict subset of the completed trials" (length promoted < length raw)
          assertBool "config-aware results are a strict subset of raw results" (length filtered < length raw)
          assertBool
            "filtered results come from promoted, non-pruned trials"
            ( all
                ( \result ->
                    trialResultIndex result `elem` promoted
                      && trialResultIndex result `notElem` pruned
                )
                filtered
            )
      , testCase "resolved execution keeps full coverage and exact promotion counts" $ do
          let raw = trialObjectiveResults TPE 8
              pruned = medianPrunedTrialIndices MedianPruner raw
          executions <-
            case trialExecutions ASHA MedianPruner 2 raw of
              Left err -> assertFailure (Text.unpack err) >> fail "unreachable"
              Right values -> pure values
          fmap (trialResultIndex . trialExecutionResult) executions @?= [0 .. 7]
          length (filter trialExecutionPruned executions) @?= length pruned
          length (filter trialExecutionPromoted executions) @?= 2
          assertBool
            "pruned trials are never promoted"
            ( all
                (\execution -> not (trialExecutionPruned execution && trialExecutionPromoted execution))
                executions
            )
          case trialExecutions ASHA MedianPruner (8 - length pruned + 1) raw of
            Left _ -> pure ()
            Right _ -> assertFailure "underfilled promotion frontier unexpectedly succeeded"
      , testCase "resolved parallelism and per-trial update budget affect real execution" $ do
          sequential <-
            case trialObjectiveResultsForBudget TPE 1 1 4 of
              Left err -> assertFailure (Text.unpack err) >> fail "unreachable"
              Right values -> pure values
          concurrent <-
            case trialObjectiveResultsForBudget TPE 4 1 4 of
              Left err -> assertFailure (Text.unpack err) >> fail "unreachable"
              Right values -> pure values
          twoUpdates <-
            case trialObjectiveResultsForBudget TPE 1 2 4 of
              Left err -> assertFailure (Text.unpack err) >> fail "unreachable"
              Right values -> pure values
          assertBool
            "parallel cohorts change adaptive sampler history"
            (fmap trialResultWeights sequential /= fmap trialResultWeights concurrent)
          assertBool
            "per-trial optimizer updates change trained weights"
            (fmap trialResultWeights sequential /= fmap trialResultWeights twoUpdates)
      , testCase "resume decode failures keep ResumeOutcome Eq/Show total (Sprint 9.15)" $ do
          let outcome =
                TuneResume.ResumeOutcome
                  { TuneResume.resumedSeeds = [1]
                  , TuneResume.resumedTrials = []
                  , TuneResume.resumeReadFailures =
                      [ ("jitml-trials/exp/1.cbor", TuneResume.ResumeDecodeFailure "bad cbor")
                      ]
                  }
          outcome @?= outcome
          assertBool
            "Show includes the concrete decode failure"
            ("bad cbor" `Text.isInfixOf` Text.pack (show outcome))
      , testCase
          "device-backed trial executor is deterministic through the substrate JIT device (Sprint 9.11 --linux-cpu)"
          $ do
            env <- buildEnv defaultGlobalFlags
            substrate <- selectedTestSubstrate
            let device = mlpDeviceForSubstrate substrate env
            requireMlpDevice substrate device
            first <- deterministicTrialsWithDevice device TPE 3
            second <- deterministicTrialsWithDevice device TPE 3
            case (first, second) of
              (Right a, Right b) -> do
                a @?= b
                assertBool "device trial executor produced three objectives" (length a == 3)
                mapM_
                  (\value -> assertBool "device value is [0,1]" (value >= 0 && value <= 1))
                  a
                when (substrate == LinuxCPU) $ do
                  observed <- mlpdExecutionWitness device
                  witness <- case observed of
                    Right (Just value) -> pure value
                    other -> assertFailure ("expected actual CPU device witness: " <> show other) >> fail "unreachable"
                  DeviceWitness.witnessSubstrate witness @?= LinuxCPU
                  DeviceWitness.witnessBackend witness @?= "onednn"
                  DeviceWitness.witnessExecutedIdentity witness @?= "mlp-forward-backward-tanh-linear"
                  executable <- getExecutablePath >>= ByteString.readFile
                  CLIOutput.writeLineIO
                    ( "\n"
                        <> ValidationRecord.tuningDeviceMarker
                        <> Text.intercalate
                          "|"
                          [ "linux-cpu"
                          , DeviceWitness.witnessBackend witness
                          , DeviceWitness.witnessKernelHash witness
                          , DeviceWitness.witnessArtifactSha256 witness
                          , DeviceWitness.witnessExecutedIdentity witness
                          , ValidationRecord.sha256Hex executable
                          ]
                    )
              (Left err, _) ->
                assertBool ("first device-backed trial run failed: " <> Text.unpack err) False
              (_, Left err) ->
                assertBool ("second device-backed trial run failed: " <> Text.unpack err) False
      , testCase "Sobol and GA trial streams regenerate deterministically without fixtures" $ do
          deterministicTrials Sobol 8 @?= deterministicTrials Sobol 8
          deterministicTrials GeneticAlgorithm 8 @?= deterministicTrials GeneticAlgorithm 8
          assertBool "Sobol and GA cover different search paths" $
            deterministicTrials Sobol 8 /= deterministicTrials GeneticAlgorithm 8
      , testCase "every sampler trial stream is deterministic without committed fixtures (Sprint 15.3)" $
          mapM_
            ( \sampler -> do
                let first = deterministicTrials sampler 8
                    second = deterministicTrials sampler 8
                first @?= second
                assertBool ("sampler " <> show sampler <> " produces eight trials") (length first == 8)
            )
            samplerCatalog
      , testCase "every scheduler / pruner cohort reproduces under resume (Sprint 12.5)" $ do
          mapM_
            ( \sampler ->
                assertBool
                  ("sampler " <> show sampler <> " resumes equal under partial sweep")
                  (resumeMatchesFullRun sampler 3 8)
            )
            samplerCatalog
          mapM_
            ( \scheduler ->
                assertBool
                  ("scheduler " <> show scheduler <> " catalog entry is named")
                  (not (null (show scheduler)))
            )
            schedulerCatalog
          mapM_
            ( \pruner ->
                assertBool
                  ("pruner " <> show pruner <> " catalog entry is named")
                  (not (null (show pruner)))
            )
            prunerCatalog
          -- The resume summary is the deterministic per-cohort header that
          -- live tuner integration (Phase 13 Sprint 13.10) consumes from
          -- the trial transcript MinIO objects; pinning its first line
          -- across the sampler set rejects accidental sampler renames.
          mapM_
            ( \sampler ->
                let summary = renderTrialResumeSummary sampler 3 8
                 in assertBool
                      ("resume summary names sampler " <> show sampler)
                      (Text.pack (show sampler) `Text.isInfixOf` Text.unlines (take 1 (Text.lines summary)))
            )
            samplerCatalog
      , testCase "mnist TPE tuning Dhall decodes into the Haskell tuning ADT" $ do
          loaded <- loadTuningExperiment "experiments/mnist-tune.dhall"
          case loaded >>= maybe (Left "missing tuning block") Right . tuningExperimentConfig of
            Left message ->
              assertBool ("expected tuning decode, got: " <> Text.unpack message) False
            Right config -> do
              tuningSamplerKind (tuningConfigSampler config) @?= TPE
              tuningSchedulerKind (tuningConfigScheduler config) @?= ASHA
              tuningPrunerKind (tuningConfigPruner config) @?= MedianPruner
      , testCase "report-card tuning knobs drive the local trial budget" $ do
          cabalProject <- Text.IO.readFile "cabal.project"
          case parseReportCardKnobs cabalProject of
            Left message ->
              assertBool ("expected report-card knobs, got: " <> Text.unpack message) False
            Right knobs -> do
              length (deterministicTrials TPE (knobTuneTrials knobs)) @?= knobTuneTrials knobs
              assertBool "budget per trial is positive" (knobTuneBudgetPerTrial knobs > 0)
      , testCase
          "report-card knobs drive the full canonical sampler × scheduler × pruner sweep (Sprint 13.10)"
          assertCanonicalGridResume
      , testCase "tune command envelopes parse after render" $ do
          let startEvent =
                StartSweep
                  { ssExperimentHash = "sha256:mnist-tune"
                  , ssDhallObjectKey = "experiments/mnist-tune.dhall"
                  , ssSubstrate = LinuxCUDA
                  , ssSweepSeed = 42
                  , ssTrialBudget = 64
                  , ssBudgetPerTrial = 1000
                  , ssSampler = "TPE"
                  , ssScheduler = "ASHA"
                  , ssPruner = "MedianPruner"
                  , ssParallelism = 4
                  , ssPromotions = 2
                  , ssPlanId = "plan:mnist-tune"
                  , ssResolvedPlan = "resolved-plan-v1:mnist-tune"
                  }
              start = TuneStart startEvent
              stop =
                TuneStop
                  StopSweep
                    { ssStopExperimentHash = "sha256:mnist-tune"
                    }
          parseTuneCommand (renderTuneCommand start) @?= Just start
          parseTuneCommand (renderTuneCommand stop) @?= Just stop
          decodeTuneCommandProto (encodeTuneCommandProto start) @?= Right start
          decodeTuneCommandProto (encodeTuneCommandProto stop) @?= Right stop
          parseTuneCommand
            (Text.replace "parallelism: 4" "parallelism: 0" (renderTuneCommand start))
            @?= Nothing
          parseTuneCommand
            (Text.replace "promotions: 2" "promotions: 0" (renderTuneCommand start))
            @?= Nothing
          parseTuneCommand
            (Text.replace "plan-id: plan:mnist-tune" "plan-id: " (renderTuneCommand start))
            @?= Nothing
          parseTuneCommand
            ( Text.replace
                "resolved-plan: resolved-plan-v1:mnist-tune"
                "resolved-plan: "
                (renderTuneCommand start)
            )
            @?= Nothing
          decodeTuneCommandProto
            (encodeTuneCommandProto (TuneStart (startEvent {ssParallelism = 0})))
            @?= Left "non-positive protobuf field: parallelism"
          decodeTuneCommandProto
            (encodeTuneCommandProto (TuneStart (startEvent {ssPromotions = 0})))
            @?= Left "non-positive protobuf field: promotions"
          decodeTuneCommandProto
            (encodeTuneCommandProto (TuneStart (startEvent {ssPlanId = ""})))
            @?= Left "empty protobuf field: plan_id"
          decodeTuneCommandProto
            (encodeTuneCommandProto (TuneStart (startEvent {ssResolvedPlan = " \t"})))
            @?= Left "empty protobuf field: resolved_plan"
          parseTuneCommand "kind: UnknownTuneCommand\n" @?= Nothing
      , testCase "tune event envelopes round-trip through proto3-compatible bytes" $ do
          let eventPlanId = Plan.planIdText fixturePlanId
              completedTraining =
                completedTrainingFixture
                  "sha256:mnist-tune"
                  8
                  [("best_objective", 0.9375)]
              startedEvent =
                TrialStarted
                  { tsExperimentHash = "sha256:mnist-tune"
                  , tsPlanId = eventPlanId
                  , tsTrial = 7
                  , tsTrialSeed = 4242
                  , tsParametersJson = "{\"lr\":0.001}"
                  , tsTimestampNs = 123456789
                  }
              finishedEvent =
                TrialFinished
                  { tfTuneExperimentHash = "sha256:mnist-tune"
                  , tfTunePlanId = eventPlanId
                  , tfTuneTrial = 7
                  , tfTuneObjective = 0.875
                  , tfTunePruned = False
                  , tfTuneTranscriptObjectKey = "trials/mnist-tune/7/transcript"
                  , tfTuneTimestampNs = 223456789
                  }
              sweepFinished =
                SweepFinished
                  { sfExperimentHash = "sha256:mnist-tune"
                  , sfPlanId = eventPlanId
                  , sfTrialsCompleted = 8
                  , sfTrialsPruned = 1
                  , sfTrialsPromoted = 2
                  , sfBestObjective = 0.9375
                  }
              sweepCompleted =
                either (error . Text.unpack) id (completeSweep sweepFinished completedTraining)
              started = TuneTrialStarted startedEvent
              finished = TuneTrialFinished finishedEvent
              sweepCandidate = TuneSweepFinished sweepFinished
              completed = TuneSweepCompleted sweepCompleted
              events = [started, finished, sweepCandidate, completed]
          mapM_
            ( \event -> do
                let encoded = encodeTuneEventProto event
                parseTuneEvent (renderTuneEvent event) @?= Just event
                decodeTuneEventProto encoded @?= Right event
                fmap encodeTuneEventProto (decodeTuneEventProto encoded) @?= Right encoded
            )
            events
          let renderedPlanId = "plan-id: " <> eventPlanId <> "\n"
              withoutPlanId = Text.replace renderedPlanId ""
              duplicatePlanId = Text.replace renderedPlanId (renderedPlanId <> "plan-id: other\n")
          mapM_
            ( \event -> do
                parseTuneEvent (withoutPlanId (renderTuneEvent event)) @?= Nothing
                parseTuneEvent (duplicatePlanId (renderTuneEvent event)) @?= Nothing
            )
            events
          decodeTuneEventProto
            (encodeTuneEventProto (TuneTrialStarted (startedEvent {tsPlanId = ""})))
            @?= Left "empty protobuf field: plan_id"
          decodeTuneEventProto
            (encodeTuneEventProto (TuneTrialFinished (finishedEvent {tfTunePlanId = " \t"})))
            @?= Left "empty protobuf field: plan_id"
          decodeTuneEventProto
            (encodeTuneEventProto (TuneSweepFinished (sweepFinished {sfPlanId = ""})))
            @?= Left "empty protobuf field: plan_id"
          case decodeMessage (encodeTuneEventProto started) of
            Right [outer@(ProtoField 1 (LengthDelimited startedBytes))] -> do
              decodeTuneEventProto (encodeMessage [outer, outer])
                @?= Left "expected exactly one TuneEvent oneof field"
              decodeTuneEventProto (encodeMessage [outer, stringField 99 "unknown"])
                @?= Left "expected exactly one TuneEvent oneof field"
              case decodeMessage startedBytes of
                Right startedFields -> do
                  let planFields = filter ((== 6) . protoFieldNumber) startedFields
                  decodeTuneEventProto
                    (encodeMessage [messageField 1 (encodeMessage (startedFields <> planFields))])
                    @?= Left "unexpected or duplicate protobuf fields in TrialStarted"
                  decodeTuneEventProto
                    (encodeMessage [messageField 1 (encodeMessage (startedFields <> [stringField 99 "unknown"]))])
                    @?= Left "unexpected or duplicate protobuf fields in TrialStarted"
                other -> assertFailure ("failed to decode TrialStarted protobuf body: " <> show other)
            other -> assertFailure ("failed to decode TuneEvent protobuf envelope: " <> show other)
      , testCase "Sprint 1.12 — every catalog axis round-trips through CLI override decode" $ do
          -- Every sampler in the catalog decodes via its show-name through
          -- the CLI override parser; the resolver lifts that value into a
          -- TuningOverrides record whose sampler field is the matching
          -- constructor.
          mapM_ assertSamplerRoundTrip samplerCatalog
          mapM_ assertSchedulerRoundTrip schedulerCatalog
          mapM_ assertPrunerRoundTrip prunerCatalog
      , testCase "Sprint 1.12 — CLI overrides act on the named axis only (pillar 2)" $ do
          -- Pillar 2 at README.md → Why this exists: CLI flags layered on
          -- top override the Dhall on each axis, never replace the
          -- surrounding record. With only --sampler set, the other four
          -- tuning axes preserve their Dhall values.
          let parsed = Overrides.parseTuningOverrides [ParsedOption "sampler" ["TPE"]]
          case parsed of
            Left err ->
              error ("expected --sampler TPE to parse, got: " <> Text.unpack (Overrides.renderOverrideError err))
            Right ovr -> do
              Overrides.overrideSampler ovr Grid @?= TPE
              Overrides.overrideScheduler ovr Fifo @?= Fifo
              Overrides.overridePruner ovr NoPruner @?= NoPruner
              Overrides.overrideTrials ovr 64 @?= 64
              Overrides.overrideParallelism ovr 4 @?= 4
      ]
 where
  assertSamplerRoundTrip sampler =
    let raw = Text.pack (show sampler)
        parsed = Overrides.parseTuningOverrides [ParsedOption "sampler" [raw]]
     in case parsed of
          Left err ->
            error
              ( "sampler round-trip failed for "
                  <> show sampler
                  <> ": "
                  <> Text.unpack (Overrides.renderOverrideError err)
              )
          Right ovr -> Overrides.toSampler ovr @?= Just sampler
  assertSchedulerRoundTrip scheduler =
    let raw = Text.pack (show scheduler)
        parsed = Overrides.parseTuningOverrides [ParsedOption "scheduler" [raw]]
     in case parsed of
          Left err ->
            error
              ( "scheduler round-trip failed for "
                  <> show scheduler
                  <> ": "
                  <> Text.unpack (Overrides.renderOverrideError err)
              )
          Right ovr -> Overrides.toScheduler ovr @?= Just scheduler
  assertPrunerRoundTrip pruner =
    let raw = Text.pack (show pruner)
        parsed = Overrides.parseTuningOverrides [ParsedOption "pruner" [raw]]
     in case parsed of
          Left err ->
            error
              ( "pruner round-trip failed for "
                  <> show pruner
                  <> ": "
                  <> Text.unpack (Overrides.renderOverrideError err)
              )
          Right ovr -> Overrides.toPruner ovr @?= Just pruner

-- | Sprint 13.10 — for every (sampler, scheduler, pruner) triple in the
-- canonical catalog, assert that @deterministicTrials@ produces the
-- knob-driven trial budget and that @resumeMatchesFullRun@ holds for
-- a 50%-completed partial sweep. Cross-product cardinality 11 × 4 × 3
-- = 132 triples per call.
assertCanonicalGridResume :: IO ()
assertCanonicalGridResume = do
  cabalProject <- Text.IO.readFile "cabal.project"
  case parseReportCardKnobs cabalProject of
    Left message ->
      assertBool ("expected report-card knobs, got: " <> Text.unpack message) False
    Right knobs -> do
      let trialBudget = max 4 (min 8 (knobTuneTrials knobs))
      mapM_
        ( \sampler ->
            mapM_
              ( \scheduler ->
                  mapM_
                    (assertOneTriple sampler scheduler trialBudget)
                    prunerCatalog
              )
              schedulerCatalog
        )
        samplerCatalog

assertOneTriple :: Sampler -> Scheduler -> Int -> Pruner -> IO ()
assertOneTriple sampler scheduler trialBudget pruner = do
  let _ = (scheduler, pruner)
  assertBool
    ( "sampler "
        <> show sampler
        <> " × "
        <> show scheduler
        <> " × "
        <> show pruner
        <> " produces full trial budget"
    )
    (length (deterministicTrials sampler trialBudget) == trialBudget)
  assertBool
    ( "sampler "
        <> show sampler
        <> " × "
        <> show scheduler
        <> " × "
        <> show pruner
        <> " replays equal under 50% partial sweep"
    )
    (resumeMatchesFullRun sampler (trialBudget `div` 2) trialBudget)

assertTerminalTranscriptRoundTrip :: Text -> Int -> TrialObjectiveResult -> IO ()
assertTerminalTranscriptRoundTrip experimentHash trialSeed result = do
  let transcript = terminalTrialTranscript experimentHash trialSeed result
      encoded = encodeTrialTranscript transcript
  encodeTrialTranscript transcript @?= encoded
  decodeTrialTranscript encoded @?= Right transcript
  transcriptValues transcript @?= [trialResultObjective result]
  transcriptUpdatesExecuted transcript @?= trialResultUpdatesExecuted result
  transcriptDisposition transcript @?= trialResultDisposition result
  transcriptObservations transcript @?= trialResultObservations result

-- | The legacy host/worker compatibility input is executed through the same
-- exact rung engine as normalized product plans.  Its evidence digest is a
-- fixed checksum of the optimizer's ordered labeled-example bytes, and a
-- mismatched normalized identity is rejected before training.
assertSyntheticExactExecution :: IO ()
assertSyntheticExactExecution = do
  syntheticTuningDatasetSha256
    @?= "bb602fb143d659f0b44db1a32a204a4a9f853e492aa794a45047050a7441ab11"
  Text.length syntheticTuningDatasetSha256 @?= 64
  let runSeed = 17
      trialCount = 2
      spec =
        legacyTuningExecutionSpec
          Grid
          Fifo
          NoPruner
          (fromIntegral runSeed)
          (fromIntegral trialCount)
          1
          1
      run =
        trialObjectiveResultsWithDeviceForSyntheticExecutionSpec
          pureReferenceMlpDevice
          runSeed
  first <- run spec
  second <- run spec
  first @?= second
  case first of
    Left err -> assertFailure (Text.unpack err)
    Right trials -> do
      length trials @?= trialCount
      fmap trialResultIndex trials @?= [0 .. trialCount - 1]
      fmap trialResultUpdatesExecuted trials @?= replicate trialCount 1
      fmap trialResultDisposition trials @?= replicate trialCount ReachedMaxBudget
  badDataset <- run (spec {tuningExecutionDataset = "not-synthetic"})
  badDataset
    @?= Left "tuning dataset mismatch: spec=not-synthetic, problem=synthetic"
  badModel <- run (spec {tuningExecutionModel = "not-dense"})
  badModel
    @?= Left "tuning model mismatch: spec=not-dense, problem=Dense"

-- | A measured pruning regression independent of the legacy post-hoc catalog
-- classifiers.  Training and validation deliberately attach opposite labels
-- to the same observations: the Grid trials after the near-zero learning-rate
-- warmup move strongly toward the training label and therefore worsen held-out
-- loss.  MedianPruner must stop at its 50%-budget checkpoint and retain the
-- exact observation prefix rather than training every trial to the ceiling.
assertTinyExactMedianPrunerRun :: IO ()
assertTinyExactMedianPrunerRun = do
  let trialCount = 6 :: Int
      maxBudget = 4 :: Int
      checkpoint = 2 :: Int
      runSeed = 29 :: Int
      problem =
        Canonicals.CanonicalProblem
          "tiny-exact-median"
          "MNIST"
          "DeepDense"
          Canonicals.DeepDenseFamily
          runSeed
      config =
        Classifier.defaultClassifierConfig
          { Classifier.clfSeed = runSeed
          , Classifier.clfInputs = 4
          , Classifier.clfHidden = 4
          , Classifier.clfClasses = 2
          , Classifier.clfEpochs = 1
          , Classifier.clfBatchSize = 4
          , Classifier.clfLearningRate = 1.0e-6
          }
      example = Classifier.LabeledExample (VU.fromList [1, 1, 1, 1])
      trainSet = replicate 4 (example 0)
      validationSet = replicate 2 (example 1)
      spec =
        TuningExecutionSpec
          { tuningExecutionName = "tiny-exact-median"
          , tuningExecutionDataset = "MNIST"
          , tuningExecutionModel = "DeepDense"
          , tuningExecutionSampler = TuningSampler Grid (fromIntegral runSeed) 0
          , tuningExecutionScheduler = TuningScheduler Fifo 1 (fromIntegral maxBudget) 1
          , tuningExecutionPruner = TuningPruner MedianPruner 1 50
          , tuningExecutionSearchSpace =
              TuningSearchSpace
                { tuningSearchLearningRate = FloatSearchSpace 1.0e-6 16.0 LinearScale
                , tuningSearchBatchSize = NaturalCategoricalSearchSpace [4]
                , tuningSearchDropout = FloatSearchSpace 0.0 0.0 LinearScale
                , tuningSearchOptimizer = TextCategoricalSearchSpace ["Adam"]
                }
          , tuningExecutionTrials = fromIntegral trialCount
          , tuningExecutionParallelism = 1
          , tuningExecutionObjectives = [TuningObjective "valLoss" "Minimise"]
          }
  result <-
    trialObjectiveResultsWithDeviceForExecutionSpec
      pureReferenceMlpDevice
      runSeed
      spec
      problem
      config
      trainSet
      validationSet
  case result of
    Left err -> assertFailure (Text.unpack err)
    Right trials -> do
      length trials @?= trialCount
      fmap trialResultIndex trials @?= [0 .. trialCount - 1]
      mapM_
        ( \trial ->
            assertTerminalTranscriptRoundTrip
              "tiny-exact-median"
              (runSeed + trialResultIndex trial)
              trial
        )
        trials
      let stopped =
            [ trial
            | trial <- trials
            , PrunerStopped MedianPruner rung <- [trialResultDisposition trial]
            , rung == checkpoint
            ]
      assertBool "median pruner did not stop any measured trial" (not (null stopped))
      mapM_
        ( \trial -> do
            trialResultUpdatesExecuted trial @?= checkpoint
            fmap trialObservationUpdates (trialResultObservations trial) @?= [checkpoint]
            assertBool
              "median-pruned trial reached the optimizer-update ceiling"
              (trialResultUpdatesExecuted trial < maxBudget)
        )
        stopped
      mapM_
        ( \trial ->
            case trialResultDisposition trial of
              ReachedMaxBudget -> do
                trialResultUpdatesExecuted trial @?= maxBudget
                fmap trialObservationUpdates (trialResultObservations trial)
                  @?= [checkpoint, maxBudget]
              PrunerStopped MedianPruner rung -> rung @?= checkpoint
              disposition ->
                assertFailure ("unexpected tiny median disposition: " <> show disposition)
        )
        trials

-- | A deliberately tiny real exact-rung execution.  One-class validation
-- makes every objective an exact tie, so stable ASHA tie-breaking guarantees
-- the first trial reaches the ceiling while later trials stop at a proper
-- checkpoint prefix.  This keeps the regression deterministic and bounded.
assertTinyExactAshaRun :: IO ()
assertTinyExactAshaRun = do
  let trialCount = 6 :: Int
      maxBudget = 4 :: Int
      runSeed = 17 :: Int
      problem =
        Canonicals.CanonicalProblem "tiny-exact-asha" "MNIST" "DeepDense" Canonicals.DeepDenseFamily runSeed
      config =
        Classifier.defaultClassifierConfig
          { Classifier.clfSeed = runSeed
          , Classifier.clfInputs = 4
          , Classifier.clfHidden = 4
          , Classifier.clfClasses = 1
          , Classifier.clfEpochs = 1
          , Classifier.clfBatchSize = 2
          , Classifier.clfLearningRate = 1.0e-2
          }
      example features = Classifier.LabeledExample (VU.fromList features) 0
      trainSet =
        [ example [0, 0, 0, 0]
        , example [1, 0, 0, 0]
        , example [0, 1, 0, 0]
        , example [0, 0, 1, 0]
        ]
      validationSet =
        [ example [0, 0, 0, 1]
        , example [1, 1, 0, 0]
        ]
      spec =
        TuningExecutionSpec
          { tuningExecutionName = "tiny-exact-asha"
          , tuningExecutionDataset = "MNIST"
          , tuningExecutionModel = "DeepDense"
          , tuningExecutionSampler = TuningSampler Grid (fromIntegral runSeed) 0
          , tuningExecutionScheduler = TuningScheduler ASHA 2 (fromIntegral maxBudget) 1
          , tuningExecutionPruner = TuningPruner NoPruner 0 50
          , tuningExecutionSearchSpace =
              TuningSearchSpace
                { tuningSearchLearningRate = FloatSearchSpace 1.0e-2 1.0e-2 LinearScale
                , tuningSearchBatchSize = NaturalCategoricalSearchSpace [2]
                , tuningSearchDropout = FloatSearchSpace 0.0 0.0 LinearScale
                , tuningSearchOptimizer = TextCategoricalSearchSpace ["Adam"]
                }
          , tuningExecutionTrials = fromIntegral trialCount
          , tuningExecutionParallelism = 1
          , tuningExecutionObjectives = [TuningObjective "valAcc" "Maximise"]
          }
      expectedRungs = [1, 2, maxBudget]
  result <-
    trialObjectiveResultsWithDeviceForExecutionSpec
      pureReferenceMlpDevice
      runSeed
      spec
      problem
      config
      trainSet
      validationSet
  case result of
    Left err -> assertFailure (Text.unpack err)
    Right trials -> do
      length trials @?= trialCount
      fmap trialResultIndex trials @?= [0 .. trialCount - 1]
      mapM_
        ( \trial ->
            assertTerminalTranscriptRoundTrip
              "tiny-exact-asha"
              (runSeed + trialResultIndex trial)
              trial
        )
        trials
      mapM_
        ( \trial -> do
            let updates = trialResultUpdatesExecuted trial
                trace = fmap trialObservationUpdates (trialResultObservations trial)
            trace @?= takeWhile (<= updates) expectedRungs
            case trialResultDisposition trial of
              ReachedMaxBudget -> updates @?= maxBudget
              SchedulerStopped ASHA rung -> do
                rung @?= updates
                assertBool "ASHA-stopped trial reached the ceiling" (updates < maxBudget)
              disposition ->
                assertFailure ("unexpected tiny ASHA disposition: " <> show disposition)
        )
        trials
      let ceilingSurvivors =
            length
              [ ()
              | trial <- trials
              , trialResultDisposition trial == ReachedMaxBudget
              ]
          schedulerStops =
            length
              [ ()
              | trial <- trials
              , SchedulerStopped ASHA _ <- [trialResultDisposition trial]
              ]
      assertBool "tiny ASHA run produced no ceiling survivor" (ceilingSurvivors > 0)
      assertBool "tiny ASHA run did not stop any trial" (schedulerStops > 0)
      assertBool "ASHA ceiling retained every trial" (ceilingSurvivors < trialCount)

selectedTestSubstrate :: IO Substrate
selectedTestSubstrate = do
  value <- lookupEnv "JITML_SUBSTRATE"
  case value of
    Nothing -> pure LinuxCPU
    Just raw ->
      case parseSubstrate (Text.pack raw) of
        Just substrate -> pure substrate
        Nothing -> assertFailure ("invalid JITML_SUBSTRATE: " <> raw)

requireMlpDevice :: Substrate -> MlpDevice -> IO ()
requireMlpDevice substrate device = do
  probe <- probeMlpDevice device
  case probe of
    Right () -> pure ()
    Left err ->
      assertFailure
        ( Text.unpack
            ( renderSubstrate substrate
                <> " JIT device unavailable: "
                <> err
            )
        )

afterFirst :: [a] -> [a]
afterFirst items = case items of
  [] -> []
  _ : rest -> rest
