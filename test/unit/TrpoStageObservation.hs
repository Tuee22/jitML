{-# LANGUAGE OverloadedStrings #-}

-- | Phase 304.3 hermetic controls. Stage observation of a TRPO update and of
-- the native child execution is timing diagnosis only: it must never change the
-- numerical result, and missing or non-monotonic observations are refused. An
-- operational duration is not a learning result and none of these controls
-- fabricates one.
module TrpoStageObservation (trpoStageObservationTests) where

import Test.Tasty (TestTree, testGroup)
import Test.Tasty.HUnit (assertBool, testCase, (@?=))

import JitML.Numerics.Mlp qualified as Mlp
import JitML.Product.NativeRlExecution qualified as Execution
import JitML.RL.Algorithms.PpoTrainer qualified as PpoTrainer
import TrpoFisherControls (mkTrpoStep, smallTrpoConfig)

trpoConfig :: PpoTrainer.PpoTrainConfig
trpoConfig = smallTrpoConfig

trpoParams :: Mlp.MlpParams
trpoParams = PpoTrainer.initialPpoParams trpoConfig

trpoBatch :: [(PpoTrainer.RolloutStep, Double, Double)]
trpoBatch =
  fmap
    (mkTrpoStep trpoConfig trpoParams)
    [ ([0.0, 0.0, 0.0, 0.0], 0, 1.0)
    , ([0.2, -0.1, 0.3, -0.2], 1, -0.5)
    , ([-0.4, 0.1, -0.2, 0.5], 0, 0.75)
    , ([0.6, -0.3, 0.2, -0.1], 1, -1.25)
    ]

trpoAdam :: Mlp.AdamState
trpoAdam = Mlp.adamInit (Mlp.paramShape trpoParams)

trpoStageObservationTests :: TestTree
trpoStageObservationTests =
  testGroup
    "Phase 304.3 TRPO stage observation"
    [ testCase "an observed TRPO update returns exactly the unobserved update result" $ do
        (_, observed) <- PpoTrainer.observeTrpoUpdate trpoConfig trpoParams trpoAdam trpoBatch
        observed @?= PpoTrainer.ppoUpdate trpoConfig trpoParams trpoAdam trpoBatch
    , testCase "an admitted TRPO update observes the policy gradient and critic stages" $ do
        (times, _) <- PpoTrainer.observeTrpoUpdate trpoConfig trpoParams trpoAdam trpoBatch
        assertBool "policy-gradient stage was not observed" (PpoTrainer.trpoStagePolicyGradientNs times > 0)
        assertBool "critic stage was not observed" (PpoTrainer.trpoStageCriticNs times > 0)
    , testCase "an inadmissible TRPO update observes no stage and keeps its parameters" $ do
        (times, result) <- PpoTrainer.observeTrpoUpdate trpoConfig trpoParams trpoAdam []
        times @?= PpoTrainer.TrpoStageTimes 0 0 0 0
        result @?= (trpoParams, trpoAdam)
    , testCase "a non-TRPO variant is returned through the unobserved update" $ do
        let ppoConfig = trpoConfig {PpoTrainer.ppoVariant = PpoTrainer.VariantPPO}
        (times, result) <- PpoTrainer.observeTrpoUpdate ppoConfig trpoParams trpoAdam trpoBatch
        times @?= PpoTrainer.TrpoStageTimes 0 0 0 0
        result @?= PpoTrainer.ppoUpdate ppoConfig trpoParams trpoAdam trpoBatch
    ]
