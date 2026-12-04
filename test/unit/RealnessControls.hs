{-# LANGUAGE OverloadedStrings #-}

-- | Controls for behavioral realness (Phases 300.1 and 300.2). Group and case
-- names are the independently listed identities of the planned routes. Genuine
-- positives are the repository's real MLP forward pass; fakes are renamed,
-- aliased and wrapped constant-output implementations.
module RealnessControls
  ( negative
  , indirection
  , weights
  , cpuFoundation
  , scope
  , renamedFake
  , indirectionFake
  , exemption
  , authority
  , cpuControls
  , indirectionDetect
  , authorityKeys
  , behaviorPair
  , witnessBinding
  , typesMetrics
  , typesArchitecture
  , helperAliasImport
  )
where

import Control.Monad (forM_)
import Data.Either (isLeft)
import Data.List (isInfixOf, isPrefixOf)
import Data.Text (Text)
import Data.Vector.Unboxed qualified as VU
import System.IO.Temp (withSystemTempDirectory)
import Test.Tasty (TestTree, testGroup)
import Test.Tasty.HUnit (assertBool, assertFailure, testCase, (@?=))

import JitML.Checkpoint.Store qualified as Store
import JitML.Checkpoint.WeightCodec qualified as WeightCodec
import JitML.Product.DeviceWitness qualified as Device
import JitML.Product.ServedMetric qualified as Served

import SupervisedCheckpointV2
  ( admitCompletedFixture
  , expectRight
  , makeFixtureForRowAndBytes
  , mnistFixtureRow
  )

import JitML.Numerics.Mlp
import JitML.Product.Realness

shape :: MlpShape
shape = MlpShape 2 3 1

weightSets :: [[Double]]
weightSets = [mlpParamsToFlat (trainedParams seed) | seed <- [1, 2, 3]]

-- Actual bounded CPU training, rather than initialization or hand-edited
-- weights, supplies the behavioral positive. This is no convergence claim.
trainedParams :: Int -> MlpParams
trainedParams seed = fst (foldl update (mlpInit shape seed, adamInit shape) (take 48 (cycle inputs)))
 where
  update (params, state) input =
    let x = VU.fromList input
        target = sum (zipWith (*) [0.3, -0.4] input)
        forward = mlpForward params x
        residual = VU.map (\value -> 2 * (value - target)) (forwardOutput forward)
     in adamStep
          defaultAdamConfig {adamLearningRate = 0.01}
          state
          params
          (mlpBackward params forward residual)

trainingLoss :: MlpParams -> Double
trainingLoss params =
  sum
    [ let target = sum (zipWith (*) [0.3, -0.4] input)
          output = VU.head (forwardOutput (mlpForward params (VU.fromList input)))
       in (output - target) ^ (2 :: Int)
    | input <- inputs
    ]

inputs :: [[Double]]
inputs = [[0.5, -0.25], [1.0, 2.0], [-1.5, 0.75]]

-- | The real MLP forward pass, weights supplied as a flat vector.
genuine :: Behavior
genuine parameters input = case mlpParamsFromFlat shape parameters of
  Left problem -> error problem
  Right params -> VU.toList (forwardOutput (mlpForward params (VU.fromList input)))

-- | A constant-output implementation under a plausible name.
trainedNetwork :: Behavior
trainedNetwork _ _ = [0.5]

-- | Reads the weights but never lets them change the answer.
ignoresWeights :: Behavior
ignoresWeights parameters input = [sum input + 0 * sum parameters]

-- | Reads the input but not the weights, through a helper and an alias.
helperFake :: Behavior
helperFake = aliasOfIgnore
 where
  aliasOfIgnore = viaHelper
  viaHelper w = ignoresWeights (map (* 2) w)

-- | Genuine behaviour reached through an alias, a wrapper and a helper.
aliasedGenuine :: Behavior
aliasedGenuine = wrapper
 where
  wrapper = helper
  helper = genuine

-- | A constant that merely mentions the genuine name.
constantNamedGenuine :: Behavior
constantNamedGenuine _ _ = [1.0]

-- | Depends on the weights only (ignores the input).
weightsOnly :: Behavior
weightsOnly w _ = [sum w]

verdict :: Behavior -> Verdict
verdict = judgeBehavior weightSets inputs

negative :: TestTree
negative =
  testGroup
    "Phase 300.1 225.2.v1.negative"
    [ testCase "retained assertion control" $ do
        verdict trainedNetwork @?= ConstantOutput
        verdict constantNamedGenuine @?= ConstantOutput
        verdict ignoresWeights @?= WeightIndependent
        verdict weightsOnly @?= InputIndependent
        verdict (\_ _ -> [0 / 0]) @?= NonFiniteOutput
        -- Too few weight sets cannot judge anything.
        judgeBehavior (take 1 weightSets) inputs genuine @?= NotJudgeable
        behavioralClaim ConstantOutput @?= NoClaim
    ]

indirection :: TestTree
indirection =
  testGroup
    "Phase 300.1 225.2.v1.indirection"
    [ testCase "retained assertion control" $ do
        verdict genuine @?= Genuine
        verdict aliasedGenuine @?= Genuine
        -- A harmless utility that is not a fake is not rejected for its name.
        verdict (\w x -> [sum w * sum x]) @?= Genuine
        verdict helperFake @?= WeightIndependent
    ]

weights :: TestTree
weights =
  testGroup
    "Phase 300.1 225.2.v2.weights"
    [ testCase "retained assertion control" $ do
        let base = mlpParamsToFlat (trainedParams 7)
            changed = case base of
              first : rest -> first + 1 : rest
              [] -> []
            input = [0.5, -0.25]
        assertBool "actual Adam updates change weights" (base /= mlpParamsToFlat (mlpInit shape 7))
        assertBool
          "the bounded training improves its own loss"
          (trainingLoss (trainedParams 7) < trainingLoss (mlpInit shape 7))
        assertBool
          "changing trained weight bytes changes the genuine result"
          (genuine base input /= genuine changed input)
        genuine base input @?= genuine base input
        assertBool
          "a constant fake is unchanged"
          (trainedNetwork base input == trainedNetwork changed input)
    ]

cpuFoundation :: TestTree
cpuFoundation =
  testGroup
    "Phase 300.1 225.2.d1.cpu"
    [ testCase "retained assertion control" $ do
        -- The detector is CPU-only: it imports no Apple or CUDA module, so no
        -- accelerator journal can be a prerequisite of its verdict.
        source <- readFile "src/JitML/Product/Realness.hs"
        let imports = [line | line <- lines source, "import " `isPrefixOf` line]
        assertBool
          "no Metal/CUDA import in the detector"
          ( not
              ( any
                  (\line -> "Metal" `isInfixOf` line || "Cuda" `isInfixOf` line || "CUDA" `isInfixOf` line)
                  imports
              )
          )
        verdict genuine @?= Genuine
    ]

scope :: TestTree
scope =
  testGroup
    "Phase 300.1 225.2.d3.scope"
    [ testCase "retained assertion control" $ do
        behavioralClaim (verdict genuine) @?= WeightDependenceOnly
        -- Weight dependence alone never certifies learning: an arbitrary
        -- weight-dependent function is as Genuine as a trained network.
        verdict (\w x -> [sum (zipWith (*) w (cycle x))]) @?= Genuine
        behavioralClaim Genuine @?= WeightDependenceOnly
        assertBool "no claim beyond weight dependence exists" (behavioralClaim ConstantOutput == NoClaim)
    ]

renamedFake :: TestTree
renamedFake =
  testGroup
    "Phase 300.1 279.1.behavior.renamed"
    [ testCase "retained assertion control" $ do
        let (result, ok) =
              judgeGroup
                weightSets
                inputs
                [("freshlyNamedModel", trainedNetwork), ("anotherName", ignoresWeights)]
                [("realForward", genuine)]
        groupRejectedFakes result @?= ["freshlyNamedModel", "anotherName"]
        groupAcceptedPositives result @?= ["realForward"]
        ok @?= True
    ]

indirectionFake :: TestTree
indirectionFake =
  testGroup
    "Phase 300.1 279.1.behavior.indirection"
    [ testCase "retained assertion control" $ do
        let (result, ok) =
              judgeGroup
                weightSets
                inputs
                [("viaHelper", helperFake)]
                [("viaAlias", aliasedGenuine), ("unrelatedUtility", \w x -> [sum w - sum x])]
        groupRejectedFakes result @?= ["viaHelper"]
        groupRejectedPositives result @?= []
        ok @?= True
    ]

exemption :: TestTree
exemption =
  testGroup
    "Phase 300.1 279.1.behavior.exemption"
    [ testCase "retained assertion control" $ do
        -- The obsolete FutureOwner exemption stays absent from the detector, and
        -- renaming a fake cannot restore it: only behavior decides.
        source <- readFile "src/JitML/Product/Realness.hs"
        assertBool "no FutureOwner exemption in the detector" (not ("FutureOwner" `isInfixOf` source))
        let (result, ok) =
              judgeGroup
                weightSets
                inputs
                [("FutureOwner", trainedNetwork), ("futureOwnerFake", ignoresWeights)]
                []
        groupRejectedFakes result @?= ["FutureOwner", "futureOwnerFake"]
        ok @?= True
    ]

-- A real local Store admission and independently executed serving graph.
-- The small controlled artifact tests provenance, not a qualified ProductRow.
withObservation
  :: (Store.AdmittedCompletedCheckpoint -> ObservedMetric -> RowEvidence -> IO a) -> IO a
withObservation action = withSystemTempDirectory "jitml-realness" $ \root -> do
  fixture <-
    expectRight =<< makeFixtureForRowAndBytes mnistFixtureRow 1.0 (WeightCodec.encodeJmw1 . weightsFor)
  admitted <- admitCompletedFixture root fixture
  observed <- expectRight =<< observeAdmittedMetric admitted "test_accuracy" examples
  observedMetricValue observed @?= 1.0
  let evidence =
        RowEvidence
          (measuredMetric "test_accuracy" 1.0)
          (RealArchitecture (observedArchitecture observed))
          True
  action admitted observed evidence
 where
  weightsFor count =
    [ if index == 0 || index == 2 * 784 + 1 then 10 else if index == count - 11 + 1 then 5 else 0
    | index <- [0 .. count - 1]
    ]
  examples =
    Served.HeldOutClassification
      [(replicate 784 0, 1), (1 : replicate 783 0, 0), (0 : 1 : replicate 782 0, 2)]

admitObserved :: ObservedMetric -> RowEvidence -> Either AdmissionProblem Qualification
admitObserved observed = admitObservedRow observed (observedCheckpointSha observed) (observedWitness observed)

authority :: TestTree
authority =
  testGroup
    "Phase 300.2 225.2.v2.authority"
    [ testCase "retained assertion control" $
        withObservation $ \_ observed row -> do
          fmap qualificationMetric (admitObserved observed row) @?= Right 1.0
          fmap qualificationCheckpointSha (admitObserved observed row)
            @?= Right (observedCheckpointSha observed)
          admitRow row @?= Left MissingProductionObservation
          admitRow row {rowMetric = Declared 0.99} @?= Left DeclaredNotMeasured
          admitRow row {rowMetric = Measured "test_accuracy" 0.99 "forged"}
            @?= Left (FabricatedMeasurement "test_accuracy")
          -- Recomputing a coherent hash of a scripted metric still grants no authority.
          admitRow row {rowMetric = measuredMetric "test_accuracy" 0.99} @?= Left MissingProductionObservation
          admitObserved observed row {rowMetric = measuredMetric "test_accuracy" 0.99}
            @?= Left (MeasurementSubstituted "test_accuracy")
          case measuredMetric "test_accuracy" 0.5 of
            Measured name _ witness -> admitRow row {rowMetric = Measured name 0.99 witness} @?= Left (FabricatedMeasurement name)
            Declared _ -> assertFailure "measurement report must carry its checksum"
    ]

cpuControls :: TestTree
cpuControls =
  testGroup
    "Phase 300.2 225.2.v3.cpu-controls"
    [ testCase "retained assertion control" $ do
        -- The CPU behavioral/negative group passes after its targeted failure and
        -- needs no Apple/CUDA journal.
        let fakes = [("a", trainedNetwork), ("b", ignoresWeights), ("c", helperFake), ("d", weightsOnly)]
            positives = [("p", genuine), ("q", aliasedGenuine)]
            (result, ok) = judgeGroup weightSets inputs fakes positives
        ok @?= True
        groupRejectedFakes result @?= ["a", "b", "c", "d"]
        -- The targeted failure: a fake smuggled in as a positive is caught.
        let (bad, badOk) = judgeGroup weightSets inputs [] [("smuggled", trainedNetwork)]
        groupRejectedPositives bad @?= ["smuggled"]
        badOk @?= False
        let (leak, leakOk) = judgeGroup weightSets inputs [("leaky", genuine)] []
        groupAcceptedFakes leak @?= ["leaky"]
        leakOk @?= False
    ]

indirectionDetect :: TestTree
indirectionDetect =
  testGroup
    "Phase 300.2 225.2.d2.indirection"
    [ testCase "retained assertion control" $ do
        let direct = trainedNetwork
            viaHelper = trainedNetwork . reverse
            viaAlias = let aliased = trainedNetwork in aliased
            viaImport = mlpForwardConstant
            (result, ok) =
              judgeGroup
                weightSets
                inputs
                [("direct", direct), ("helper", viaHelper), ("alias", viaAlias), ("import", viaImport)]
                [ ("direct", genuine)
                , ("helper", genuineViaHelper)
                , ("alias", let g = genuine in g)
                , ("import", mlpForwardReal)
                ]
        ok @?= True
        length (groupRejectedFakes result) @?= 4
        length (groupAcceptedPositives result) @?= 4
    ]
 where
  mlpForwardConstant :: Behavior
  mlpForwardConstant _ _ = [0.0]
  mlpForwardReal :: Behavior
  mlpForwardReal = genuine
  genuineViaHelper :: Behavior
  genuineViaHelper = aliasedGenuine

authorityKeys :: TestTree
authorityKeys =
  testGroup
    "Phase 300.2 225.2.d4.authority"
    [ testCase "retained assertion control" $
        withObservation $ \admitted observed row -> do
          admitRow row {rowMetric = Declared 1.0} @?= Left DeclaredNotMeasured
          admitRow row {rowArchitecture = MlpApproximation (observedArchitecture observed)}
            @?= Left (ApproximationClaimsReal (observedArchitecture observed))
          admitRow row {rowMetric = Measured "m" (1 / 0) "x"} @?= Left NonFiniteMetric
          admitObservedRow observed "another-checkpoint" (observedWitness observed) row
            @?= Left (CheckpointSubstituted "another-checkpoint")
          admitObserved observed row {rowArchitecture = RealArchitecture "cnn"}
            @?= Left (ArchitectureSubstituted "cnn")
          empty <- observeAdmittedMetric admitted "test_accuracy" (Served.HeldOutClassification [])
          assertBool "no observation from missing inputs" (isLeft empty)
          malformed <-
            observeAdmittedMetric admitted "test_accuracy" (Served.HeldOutClassification [(replicate 784 2, 1)])
          assertBool "malformed ingress cannot mint an observation" (isLeft malformed)
    ]

behaviorPair :: TestTree
behaviorPair =
  testGroup
    "Phase 300.2 277.2.d2.behavior"
    [ testCase "retained assertion control" $ do
        -- A name denylist is insufficient: the same names are on both sides.
        let named n = (n :: Text)
            (result, ok) =
              judgeGroup
                weightSets
                inputs
                [(named "TrainedNetwork", trainedNetwork)]
                [(named "TrainedNetworkReal", genuine)]
        ok @?= True
        groupRejectedFakes result @?= ["TrainedNetwork"]
        groupAcceptedPositives result @?= ["TrainedNetworkReal"]
    ]

witnessBinding :: TestTree
witnessBinding =
  testGroup
    "Phase 300.2 278.1.witness.binding"
    [ testCase "retained assertion control" $
        withObservation $ \admitted observed row -> do
          let device = Store.admittedCompletedDeviceWitness admitted
              good = observedWitness observed
          length (witnessIdentities good) @?= 6
          witnessCoordinate good @?= Device.witnessArtifactPath device
          bindWitness device good @?= Right good
          forM_ ["linux-cpu/row-1/17", "", "/tmp/../alias", "/tmp/./alias"] $ \coordinate ->
            bindWitness device good {witnessCoordinate = coordinate} @?= Left (MalformedCoordinate coordinate)
          bindWitness device good {witnessIdentities = take 3 (witnessIdentities good)}
            @?= Left (WrongIdentityCount 3)
          let other = witnessCoordinate good <> "-other"
          bindWitness device good {witnessCoordinate = other} @?= Left (CoordinateSubstituted other)
          forM_ [0 .. 5] $ \index -> do
            let fields =
                  [ if position == index then value <> "-substituted" else value
                  | (position, value) <- zip [0 ..] (witnessIdentities good)
                  ]
                substituted = good {witnessIdentities = fields}
            bindWitness device substituted @?= Left (WitnessIdentitySubstituted index)
            admitObservedRow observed (observedCheckpointSha observed) substituted row
              @?= Left (ExecutionWitnessRejected (WitnessIdentitySubstituted index))
          -- A well-formed witness DTO alone cannot grant metric authority.
          admitRow row @?= Left MissingProductionObservation
    ]

typesMetrics :: TestTree
typesMetrics =
  testGroup
    "Phase 300.2 279.1.types.metrics"
    [ testCase "retained assertion control" $
        withObservation $ \_ observed row -> do
          assertBool
            "measured report and declaration differ"
            (Declared 1.0 /= measuredMetric "test_accuracy" 1.0)
          admitRow row {rowMetric = Declared 1.0} @?= Left DeclaredNotMeasured
          admitRow row @?= Left MissingProductionObservation
          fmap qualificationMetric (admitObserved observed row) @?= Right 1.0
          admitObserved observed row {rowMetric = measuredMetric "rmse" 1.0}
            @?= Left (MeasurementSubstituted "rmse")
    ]

typesArchitecture :: TestTree
typesArchitecture =
  testGroup
    "Phase 300.2 279.1.types.architecture"
    [ testCase "retained assertion control" $
        withObservation $ \_ observed row -> do
          let model = observedArchitecture observed
          assertBool "distinct constructors" (RealArchitecture model /= MlpApproximation model)
          admitObserved observed row {rowArchitecture = MlpApproximation model}
            @?= Left (ApproximationClaimsReal model)
          assertBool
            "an honest approximation remains a measured observation, not a claim of the real model"
            ( either
                (const False)
                (const True)
                (admitObserved observed row {rowArchitecture = MlpApproximation model, rowClaimsReal = False})
            )
    ]

helperAliasImport :: TestTree
helperAliasImport =
  testGroup
    "Phase 300.2 279.2.v2.behavior"
    [ testCase "retained assertion control" $ do
        verdict helperFake @?= WeightIndependent
        verdict aliasedGenuine @?= Genuine
        verdict (\w x -> trainedNetwork (map (+ 1) w) (map negate x)) @?= ConstantOutput
    ]
