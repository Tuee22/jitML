{-# LANGUAGE OverloadedStrings #-}

-- | Phase 303.1: measured representation/evaluation probes. Synthetic inputs
-- exercise production reducers; they are never scientific qualification.
module SupervisedMemoryControls (tests, measure, measureWithCeiling) where

import Codec.Serialise (deserialiseOrFail, serialise)
import Control.Concurrent (forkIO, killThread, threadDelay)
import Control.Exception (SomeException, evaluate, finally, throwIO, try)
import Control.Monad (forM_, forever)
import Data.ByteString.Lazy qualified as LBS
import Data.IORef (atomicModifyIORef', newIORef, readIORef)
import Data.Text qualified as Text
import Data.Vector.Unboxed qualified as VU
import Data.Word (Word64)
import GHC.Float (castDoubleToWord64)
import GHC.Stats (GCDetails (..), RTSStats (..), getRTSStats, getRTSStatsEnabled)
import System.Directory (createDirectoryIfMissing)
import System.Mem (performMajorGC)
import Test.Tasty (TestTree, testGroup)
import Test.Tasty.HUnit (assertBool, assertFailure, testCase, (@?=))

import JitML.Numerics.LayerGraph qualified as Graph
import JitML.Product.PlanDoc qualified as PlanDoc
import JitML.Product.ServedMetric qualified as Served
import JitML.Product.StatusEvidence qualified as Evidence
import JitML.Product.StatusLoader qualified as Status
import JitML.Product.SupervisedQualification qualified as Qualification
import JitML.SL.Architecture qualified as Architecture
import JitML.SL.Classifier qualified as Classifier
import TuningFixture (fixtureConfig, fixtureProblem)

expectRight :: Either Text.Text a -> IO a
expectRight = either (\err -> assertFailure (Text.unpack err) >> fail "unreachable") pure

-- The canonical Tiny ImageNet evaluation has 1000 RGB 64x64 examples. This
-- fixture measures that full input size using a small affine graph, separating
-- input/evaluation retention from the later literal ResNet learning gate.
imageWidth :: Int
imageWidth = 3 * 64 * 64

{-# NOINLINE images #-}
images :: Int -> Int -> Classifier.Dataset
images salt count =
  [ Classifier.LabeledExample
      (VU.generate imageWidth (\column -> fromIntegral ((salt + row + column) `mod` 17) / 17))
      (row `mod` 3)
  | row <- [0 .. count - 1]
  ]

-- An IO-derived argument prevents full-laziness from turning measured inputs
-- into global CAFs that remain live across otherwise independent probes.
runtimeImages :: IO Classifier.Dataset
runtimeImages = do
  salt <- newIORef 0 >>= readIORef
  pure (images salt 1000)

measure :: String -> IO a -> IO a
measure = measureWithCeiling (384 * 1024 * 1024)

measureWithCeiling :: Word64 -> String -> IO a -> IO a
measureWithCeiling limitBytes name action = do
  enabled <- getRTSStatsEnabled
  assertBool "measurement requires +RTS -T" enabled
  performMajorGC
  before <- getRTSStats
  peak <- newIORef (gcdetails_live_bytes (gc before))
  let sample = do
        stats <- getRTSStats
        atomicModifyIORef' peak (\value -> (max value (gcdetails_live_bytes (gc stats)), ()))
  sampler <- forkIO (forever (sample >> threadDelay 10000))
  result <- try @SomeException action `finally` killThread sampler
  performMajorGC
  sample
  after <- getRTSStats
  high <- readIORef peak
  createDirectoryIfMissing True ".build/runtime/supervised-memory"
  writeFile
    (".build/runtime/supervised-memory/" <> name <> ".txt")
    ( unlines
        [ "body-result " <> either (const "failed") (const "passed") result
        , "allowed-growth-bytes " <> show limitBytes
        , "sampled-growth-within-budget " <> show (high <= gcdetails_live_bytes (gc before) + limitBytes)
        , "process-peak-growth-within-budget "
            <> show (max_live_bytes after <= max_live_bytes before + limitBytes)
        , "baseline-live-bytes " <> show (gcdetails_live_bytes (gc before))
        , "sampled-peak-live-bytes " <> show high
        , "process-peak-live-bytes " <> show (max_live_bytes after)
        , "allocated-bytes " <> show (allocated_bytes after - allocated_bytes before)
        , "fragmentation-bytes "
            <> show (gcdetails_mem_in_use_bytes (gc after) - gcdetails_live_bytes (gc after))
        ]
    )
  value <- either throwIO pure result
  -- Two packed input copies (~188 MiB), graph and a single tape fit 384 MiB.
  -- This ceiling is prospective and does not change any product resource limit.
  assertBool
    "sampled aggregate growth exceeds the prospective ceiling"
    (high <= gcdetails_live_bytes (gc before) + limitBytes)
  assertBool
    "process peak growth exceeds the prospective ceiling"
    (max_live_bytes after <= max_live_bytes before + limitBytes)
  pure value

tests :: TestTree
tests =
  testGroup
    "Phase 303.1 working-set and allocation"
    [ testCase "full-size evaluation agrees bit-for-bit with independent per-example reductions" $
        measure "evaluation" $ do
          graph <- expectRight (Architecture.correctOpsDeepDenseGraph "memory" imageWidth 4 31 4)
          dataset <- runtimeImages
          actualAccuracy <- expectRight (Architecture.serveClassifierGraphAccuracy 3 graph dataset)
          actualLoss <- expectRight (Architecture.serveClassifierGraphCrossEntropy 3 graph dataset)
          outputs <-
            traverse
              (expectRight . Graph.runLayerGraph graph . Classifier.exampleFeatures)
              dataset
          let logits = fmap (VU.take 3 . Graph.layerTapeOutput) outputs
              predictions = fmap VU.maxIndex logits
              expectedAccuracy =
                fromIntegral (length (filter id (zipWith (==) predictions (fmap Classifier.exampleLabel dataset))))
                  / 1000
              loss output label =
                let top = VU.maximum output
                    exps = VU.map (exp . subtract top) output
                    probability = (exps VU.! label) / VU.sum exps
                 in negate (log (max 1.0e-12 probability))
              expectedLoss = sum (zipWith loss logits (fmap Classifier.exampleLabel dataset)) / 1000
          castDoubleToWord64 actualAccuracy @?= castDoubleToWord64 expectedAccuracy
          castDoubleToWord64 actualLoss @?= castDoubleToWord64 expectedLoss
    , testCase "full-size packed held-out data preserves every feature label and signed-zero bit" $
        measure "held-out" $ do
          dataset <- runtimeImages
          let raw =
                [ (VU.toList (Classifier.exampleFeatures example), Classifier.exampleLabel example)
                | example <- dataset
                ]
          packed <- evaluate (Served.HeldOutClassification raw)
          Served.heldOutExampleCount packed @?= 1000
          case packed of
            Served.HeldOutClassification restored -> do
              fmap snd restored @?= fmap Classifier.exampleLabel dataset
              forM_ (zip restored dataset) $ \((features, label), example) -> do
                label @?= Classifier.exampleLabel example
                VU.map castDoubleToWord64 (VU.fromList features)
                  @?= VU.map castDoubleToWord64 (Classifier.exampleFeatures example)
            _ -> assertFailure "classification channel changed"
          let signed = Served.HeldOutRegression 1 [([negate 0.0, 0.0], negate 0.0)]
          case signed of
            Served.HeldOutRegression scale [([negative, positive], target)] -> do
              scale @?= 1
              fmap castDoubleToWord64 [negative, positive, target]
                @?= [0x8000000000000000, 0, 0x8000000000000000]
            _ -> assertFailure "regression shape changed"
    , testCase "full-size evaluation publication roundtrip preserves physical bytes" $
        measureWithCeiling (1536 * 1024 * 1024) "publication" $ do
          dataset <- runtimeImages
          let raw =
                Qualification.RawClassificationEvaluation
                  [ (VU.toList (Classifier.exampleFeatures example), Classifier.exampleLabel example)
                  | example <- dataset
                  ]
              path = ".build/runtime/supervised-memory/full-evaluation.cbor"
          createDirectoryIfMissing True ".build/runtime/supervised-memory"
          expected <- evaluate (Qualification.qualificationEvaluationSha256 raw)
          LBS.writeFile path (serialise raw)
          physical <- LBS.readFile path
          decoded <- case deserialiseOrFail physical of
            Left err -> assertFailure (show err) >> fail "unreachable"
            Right value -> pure value
          Qualification.qualificationEvaluationSha256 decoded @?= expected
          assertBool "physical evaluation encoding changed" (serialise decoded == physical)
          case decoded of
            Qualification.RawClassificationEvaluation examples -> do
              packed <- evaluate (Served.HeldOutClassification examples)
              Served.heldOutExampleCount packed @?= 1000
            _ -> assertFailure "decoded evaluation changed channel"
    , testCase "initialization materializes full-size features before update transients" $
        measure "materialization" $ do
          dataset <- runtimeImages
          let config = fixtureConfig {Classifier.clfInputs = imageWidth, Classifier.clfHidden = 4}
          spec <- expectRight (Architecture.architectureSpecForProblem config fixtureProblem)
          initial <-
            Architecture.initialiseExactArchitectureTraining
              spec
              config
              Architecture.ArchitectureAdam
              0
              dataset
              dataset
              >>= expectRight
          -- Keeping the opaque training state live across both observations
          -- prevents collection of the actual retained training features.
          performMajorGC
          before <- getRTSStats
          checksum <- evaluate (sum [VU.sum (Classifier.exampleFeatures example) | example <- dataset])
          after <- getRTSStats
          assertBool "feature checksum was not evaluated" (checksum > 0)
          assertBool
            "features were still allocated on demand after initialization"
            (allocated_bytes after - allocated_bytes before < 8 * 1024 * 1024)
          Architecture.exactArchitectureUpdatesExecuted initial @?= 0
    , testCase "empty or malformed evaluation cannot become a metric" $ do
        graph <- expectRight (Architecture.correctOpsDeepDenseGraph "invalid" 2 4 31 4)
        let reject value = case value of
              Left _ -> pure ()
              Right _ -> assertFailure "invalid evaluation accepted"
        reject (Architecture.serveClassifierGraphAccuracy 3 graph [])
        reject (Architecture.serveClassifierGraphCrossEntropy 3 graph [])
        reject
          (Architecture.serveClassifierGraphAccuracy 3 graph [Classifier.LabeledExample (VU.singleton 1) 0])
        reject
          (Architecture.serveClassifierGraphCrossEntropy 3 graph [Classifier.LabeledExample (VU.singleton 1) 0])
    , testCase "registered status projection reaches supervised readers after completed predecessors" $ do
        let completed owner = Evidence.SprintProjection owner owner Evidence.Done (Evidence.BasisEvidence Evidence.Started [])
        Status.advanceProjectionBoundary "302.4" [completed "302.4"] @?= Just "303.1"
        Status.advanceProjectionBoundary "303.1" [completed "303.1"] @?= Just "303.2"
        Status.advanceProjectionBoundary "303.2" [completed "303.2"] @?= Just "304.1"
        Status.advanceProjectionBoundary "304.1" [completed "304.1"] @?= Just "304.2"
        Status.advanceProjectionBoundary "304.2" [completed "304.2"] @?= Just "304.3"
        Status.advanceProjectionBoundary "304.3" [completed "304.3"] @?= Just "305.1"
        Status.advanceProjectionBoundary "305.1" [completed "305.1"] @?= Just "305.2"
        Status.advanceProjectionBoundary "305.2" [completed "305.2"] @?= Just "306.1"
        Status.advanceProjectionBoundary "306.1" [completed "306.1"] @?= Just "306.2"
        Status.advanceProjectionBoundary "306.2" [completed "306.2"] @?= Just "306.3"
        Status.advanceProjectionBoundary "306.3" [completed "306.3"] @?= Just "306.4"
        Status.advanceProjectionBoundary "999.1" [completed "999.1"] @?= Nothing
        forM_
          [ "registered status projection reaches supervised readers after completed predecessors"
          , "registered status projection refuses missing duplicate and unfinished predecessors"
          ]
          $ \name ->
            [ (PlanDoc.assertionOwner entry, PlanDoc.assertionClass entry)
            | entry <- Status.registeredObservedAssertionCatalogue
            , PlanDoc.assertionIdentity entry == "jitml-unit.Phase 303.1 working-set and allocation." <> name
            ]
              @?= [("303.1", PlanDoc.HermeticAssertion)]
    , testCase "registered status projection refuses missing duplicate and unfinished predecessors" $ do
        let projected owner state = Evidence.SprintProjection owner owner state (Evidence.BasisEvidence Evidence.Started [])
        forM_ ["302.4", "303.1"] $ \owner -> do
          Status.advanceProjectionBoundary owner [] @?= Nothing
          Status.advanceProjectionBoundary
            owner
            [projected owner Evidence.Done, projected owner Evidence.Done]
            @?= Nothing
          Status.advanceProjectionBoundary owner [projected "303.2" Evidence.Done] @?= Nothing
          forM_ [Evidence.Planned, Evidence.Blocked, Evidence.Active] $ \state ->
            Status.advanceProjectionBoundary owner [projected owner state] @?= Nothing
    ]
