{-# LANGUAGE OverloadedStrings #-}

-- | Phase 304.1 hermetic controls for the on-policy failure cohort. They pin
-- the unchanged published bars for the retained PPO-family failures and prove
-- that a below-floor whole-five median is refused whatever any single seed
-- scored. They fabricate no training, producer result or publication.
module OnPolicyFailureCohort (onPolicyFailureCohortTests) where

import Control.Monad (forM_)
import Data.IORef (modifyIORef', newIORef, readIORef, writeIORef)
import Data.List (sort)
import Data.Text (Text)
import Data.Vector.Unboxed qualified as VU
import Test.Tasty (TestTree, testGroup)
import Test.Tasty.HUnit (assertBool, assertEqual, assertFailure, testCase, (@?=))

import System.Random qualified as Random

import JitML.Numerics.Mlp qualified as Mlp
import JitML.Numerics.MlpDevice (MlpDevice (..), pureReferenceMlpDevice)
import JitML.RL.Algorithms.A2cLoss (a2cPolicyGradientLoss)
import JitML.RL.Algorithms.A2cOptimizer qualified as A2c
import JitML.RL.Algorithms.Common qualified as Common
import JitML.RL.Algorithms.PpoTrainer qualified as Ppo
import JitML.RL.ConvergenceThresholds
  ( ConvergenceThreshold (..)
  , cohortThreshold
  , passesConvergence
  )
import JitML.RL.CountExploration qualified as CountExploration
import JitML.RL.Simulator
  ( MountainCarState (..)
  , keyDoorGridEnvironment
  , mountainCarEnvironment
  , mountainCarInitial
  )
import JitML.RL.Simulator qualified as Sim
import JitML.RL.VecEnv (VecEnv (..), VecEnvSlot (..), mkVecEnv, vecEnvObservations)

-- | Lower median of an odd-length cohort (the five prescribed seeds).
median5 :: [Double] -> Double
median5 xs = sort xs !! (length xs `div` 2)

onPolicyFailureCohortTests :: TestTree
onPolicyFailureCohortTests =
  testGroup
    "Phase 304.1 on-policy failure cohort"
    [ testCase "retained on-policy mountain-car bars are the unchanged published values" $
        mapM_
          ( \(algorithm, slackValue) -> case cohortThreshold algorithm "mountain-car" of
              Nothing -> assertFailure (show algorithm <> " lost its mountain-car bar")
              Just bar -> do
                assertEqual (show algorithm <> " target") (-110.0) (literatureTarget bar)
                assertEqual (show algorithm <> " slack") slackValue (slack bar)
          )
          [("PPO", 45.0), ("A2C", 45.0), ("MaskablePPO", 45.0), ("RecurrentPPO", 50.0), ("TRPO", 35.0)]
    , testCase "the recorded PPO/mountain-car whole-five median of -163 is refused" $
        case cohortThreshold "PPO" "mountain-car" of
          Nothing -> assertFailure "PPO/mountain-car bar missing"
          Just bar -> do
            let observed = [-154.0, -168.0, -158.0, -164.0, -163.0]
            assertEqual "recorded median" (-163.0) (median5 observed)
            assertBool "below the floor, so refused" (not (passesConvergence bar (median5 observed)))
    , testCase "one passing seed cannot substitute for a failing whole-five median" $
        case cohortThreshold "PPO" "mountain-car" of
          Nothing -> assertFailure "PPO/mountain-car bar missing"
          Just bar -> do
            let observed = [-100.0, -168.0, -158.0, -164.0, -163.0]
            assertBool "the best seed alone clears the bar" (passesConvergence bar (-100.0))
            assertBool "the whole-five median still fails" (not (passesConvergence bar (median5 observed)))
    , testCase "the floor boundary is inclusive and one step worse is refused" $
        case cohortThreshold "PPO" "mountain-car" of
          Nothing -> assertFailure "PPO/mountain-car bar missing"
          Just bar -> do
            assertBool "exactly at the floor passes" (passesConvergence bar (-155.0))
            assertBool "just below the floor fails" (not (passesConvergence bar (-155.0001)))
    , testCase "a fixed share of mountain-car training resets begin at the standard start" $ do
        let (vec, _) = mkVecEnv mountainCarEnvironment 4000 (Random.mkStdGen 304)
            states = fmap vecSlotState (vecEnvSlots vec)
            atStandard = length (filter (== mountainCarInitial) states)
        -- 25% of 4000 is 1000; a binomial spread of about 27 makes this window
        -- more than six standard deviations wide on each side.
        assertBool
          ("standard-start share out of range: " <> show atStandard)
          (atStandard >= 830 && atStandard <= 1170)
    , testCase "the remaining mountain-car training resets keep the valley exploring starts" $ do
        let (vec, _) = mkVecEnv mountainCarEnvironment 4000 (Random.mkStdGen 304)
            others = filter (/= mountainCarInitial) (fmap vecSlotState (vecEnvSlots vec))
        assertBool "most resets are exploring starts" (length others > 2500)
        assertBool
          "exploring starts stay in the valley position range"
          (all (\st -> mountainCarPosition st >= -1.2 && mountainCarPosition st <= -0.35) others)
        assertBool
          "exploring starts carry varied velocity"
          (length (filter (\st -> mountainCarVelocity st /= 0.0) others) > 2500)
    , testCase "environments without exploring starts always reset to their own start" $ do
        let (vec, _) = mkVecEnv keyDoorGridEnvironment 512 (Random.mkStdGen 304)
            observations = vecEnvObservations vec
        case observations of
          [] -> assertFailure "no slots were created"
          first : _ -> assertBool "every slot observes the same start" (all (== first) observations)
    , testCase "KeyDoorGrid PPO novelty only pays first visits in each physical episode" $ do
        let environment = Sim.keyDoorGridEnvironment
            initial = Sim.envInitial environment
            south = Sim.simStepState (Sim.envStep environment initial 1)
            observation = VU.fromList . Sim.renderObservation . Sim.envRenderFrame environment
            startObs = observation initial
            southObs = observation south
        counts <- CountExploration.newCountTable
        let visit = CountExploration.keyDoorExplorationReward counts 6.0 0.0
        visit 0 False startObs southObs >>= (@?= 6.0)
        visit 0 False southObs startObs >>= (@?= 0.0)
        visit 0 True startObs southObs >>= (@?= 0.0)
        visit 1 False startObs southObs >>= (@?= (6.0 / sqrt 3.0))
        visit 0 False startObs southObs >>= (@?= 3.0)
        CountExploration.countTableEntries counts >>= (@?= [((0, 0), 1), ((5, 0), 4)])
        let seed = Random.mkStdGen 42
            config =
              Ppo.defaultPpoTrainConfig
                { Ppo.ppoHiddenUnits = 1
                , Ppo.ppoObsSize = Sim.envObservationSize environment
                , Ppo.ppoActionCount = Sim.envActionCount environment
                , Ppo.ppoRolloutSteps = 4
                }
            weights = Ppo.initialPpoParams config
            biased =
              weights
                { Mlp.paramW2 = VU.map (const 0) (Mlp.paramW2 weights)
                , Mlp.paramB2 = VU.fromList [100, 0, 0, 0, 0, 0, 0]
                }
            (vector, nextSeed) = mkVecEnv environment 2 seed
            collect device variant beta = do
              table <- CountExploration.newCountTable
              result <-
                Ppo.collectRolloutVectorizedOnDevice
                  device
                  table
                  environment
                  config {Ppo.ppoVariant = variant, Ppo.ppoCountBeta = beta}
                  biased
                  vector
                  nextSeed
              case result of
                Left reason -> assertFailure (show reason) >> fail "unreachable"
                Right (value, _, _) -> pure (Ppo.rolloutSteps (Ppo.vectorizedRollout value), table)
        (base, _) <- collect pureReferenceMlpDevice Ppo.VariantPPO 0.0
        (observed, visited) <- collect pureReferenceMlpDevice Ppo.VariantPPO 6.0
        fmap Ppo.rsAction observed @?= replicate 8 0
        fmap Ppo.rsReward observed @?= fmap Ppo.rsReward base
        CountExploration.countTableEntries visited >>= (@?= [((0, 0), 8)])
        let loopScores input
              | input VU.! 4 == 1 = VU.fromList [0, 100, 0, 0, 0, 0, 0]
              | otherwise = VU.fromList [100, 0, 0, 0, 0, 0, 0]
            loopDevice =
              pureReferenceMlpDevice {mlpdForwardBatch = \_ inputs -> pure (Right (fmap loopScores inputs))}
        (taskLoop, _) <- collect loopDevice Ppo.VariantPPO 0.0
        (revisitLoop, _) <- collect loopDevice Ppo.VariantMaskablePPO 0.0
        (maskedLoop, maskedVisits) <- collect loopDevice Ppo.VariantMaskablePPO 8.0
        fmap Ppo.rsAction maskedLoop @?= [1, 0, 1, 0, 1, 0, 1, 0]
        fmap Ppo.rsAction revisitLoop @?= fmap Ppo.rsAction taskLoop
        let bonus = zipWith (-) (fmap Ppo.rsReward maskedLoop) (fmap Ppo.rsReward revisitLoop)
            expected = [8, 0, 0, 0, 8 / sqrt 2.0, 0, 0, 0]
            revisitCharges = zipWith (-) (fmap Ppo.rsReward revisitLoop) (fmap Ppo.rsReward taskLoop)
            cost = negate Sim.keyDoorGridMoveCost
            expectedCharges = [0, cost, cost, cost, 0, cost, cost, cost]
        assertBool
          "only the first legal south action of each slot earns novelty"
          (and (zipWith (\actual target -> abs (actual - target) < 1.0e-12) bonus expected))
        assertBool
          "MaskablePPO pays a move charge only on the following three repeat visits in each slot"
          (and (zipWith (\actual target -> abs (actual - target) < 1.0e-12) revisitCharges expectedCharges))
        CountExploration.countTableEntries maskedVisits >>= (@?= [((0, 0), 4), ((5, 0), 4)])
    , testCase "A2C and RecurrentPPO collectors suppress novelty on repeated KeyDoorGrid visits" $ do
        let environment = Sim.keyDoorGridEnvironment
        forM_ [Ppo.VariantA2C, Ppo.VariantRecurrentPPO] $ \variant -> do
          let config =
                Ppo.defaultPpoTrainConfig
                  { Ppo.ppoVariant = variant
                  , Ppo.ppoHiddenUnits = 1
                  , Ppo.ppoRecurrentStateSize = 1
                  , Ppo.ppoObsSize = Sim.envObservationSize environment
                  , Ppo.ppoActionCount = Sim.envActionCount environment
                  , Ppo.ppoRolloutSteps = 4
                  }
              deviceFor actual =
                let (_, _, width) = Ppo.ppoMlpDimensions config {Ppo.ppoVariant = actual}
                    loopScores input =
                      VU.generate
                        (fromIntegral width)
                        ( \index ->
                            if index == (if input VU.! 4 == 1 then 1 else 0) then 100 else 0
                        )
                 in pureReferenceMlpDevice
                      { mlpdForwardBatch = \_ inputs -> pure (Right (fmap loopScores inputs))
                      }
              (vector, seed) = mkVecEnv environment 2 (Random.mkStdGen 42)
              collectAs actual beta = do
                table <- CountExploration.newCountTable
                result <-
                  Ppo.collectRolloutVectorizedOnDevice
                    (deviceFor actual)
                    table
                    environment
                    config {Ppo.ppoVariant = actual, Ppo.ppoCountBeta = beta}
                    (Ppo.initialPpoParams config {Ppo.ppoVariant = actual})
                    vector
                    seed
                case result of
                  Left reason -> assertFailure (show reason) >> fail "unreachable"
                  Right (value, _, _) -> pure (Ppo.rolloutSteps (Ppo.vectorizedRollout value))
              collect = collectAs variant
          task <- collect 0
          plain <- collectAs Ppo.VariantPPO 0
          let charges = zipWith (-) (fmap Ppo.rsReward task) (fmap Ppo.rsReward plain)
              cost = negate Sim.keyDoorGridMoveCost
          assertBool
            "A2C and RecurrentPPO pay the move charge only on the three repeat visits in each slot"
            ( and
                ( zipWith
                    (\actual target -> abs (actual - target) < 1.0e-12)
                    charges
                    [0, cost, cost, cost, 0, cost, cost, cost]
                )
            )
          novel <- collect 6
          fmap Ppo.rsAction novel @?= [1, 0, 1, 0, 1, 0, 1, 0]
          fmap Ppo.rsAction task @?= fmap Ppo.rsAction novel
          let differences = zipWith (-) (fmap Ppo.rsReward novel) (fmap Ppo.rsReward task)
              expected = [6, 0, 0, 0, 6 / sqrt 2.0, 0, 0, 0]
          assertBool
            "each slot earns novelty once, without a repeat-visit payment"
            (and (zipWith (\actual target -> abs (actual - target) < 1.0e-12) differences expected))
    , testCase "KeyDoorGrid PPO fades first-visit novelty within the prescribed rollout schedule" $ do
        let config = Ppo.defaultPpoTrainConfig {Ppo.ppoCountBeta = 6.0, Ppo.ppoNumIterations = 9}
            iterations = [0 .. 8]
        fmap (Ppo.ppoCountBetaForIteration config "key-door-grid") iterations
          @?= [6, 6, 6, 6, 6, 3, 0, 0, 0]
        fmap (Ppo.ppoCountBetaForIteration config "mountain-car") iterations @?= replicate 9 6
        let a2c = config {Ppo.ppoVariant = Ppo.VariantA2C}
            maskable = config {Ppo.ppoVariant = Ppo.VariantMaskablePPO}
        fmap (Ppo.ppoCountBetaForIteration a2c "key-door-grid") iterations
          @?= [6, 6, 6, 6, 6, 3, 0, 0, 0]
        fmap
          (Ppo.ppoCountBetaForIteration (config {Ppo.ppoVariant = Ppo.VariantRecurrentPPO}) "key-door-grid")
          iterations
          @?= [6, 6, 6, 6, 6, 3, 0, 0, 0]
        fmap
          (Ppo.ppoCountBetaForIteration (config {Ppo.ppoVariant = Ppo.VariantTRPO}) "key-door-grid")
          iterations
          @?= replicate 9 6
        fmap (Ppo.ppoCountBetaForIteration maskable "key-door-grid") iterations
          @?= [6, 6, 6, 6, 6, 3, 0, 0, 0]
        Ppo.ppoCountBetaForIteration (config {Ppo.ppoNumIterations = 1}) "key-door-grid" 0 @?= 6.0
    , testCase "the unmasked mountain-car PPO pair fades entropy without changing work or other recipes" $ do
        let config =
              Ppo.defaultPpoTrainConfig
                { Ppo.ppoEntropyCoef = 0.05
                , Ppo.ppoCountBeta = 10
                , Ppo.ppoNumIterations = 9
                }
            iterations = [0 .. 8]
            expected = [0.05, 0.05, 0.05, 0.05, 0.05, 0.025, 0, 0, 0]
        forM_ [Ppo.VariantPPO, Ppo.VariantMaskablePPO] $ \variant -> do
          let original = config {Ppo.ppoVariant = variant}
              observed = fmap (Ppo.onPolicyConfigForIteration original "mountain-car") iterations
          fmap Ppo.ppoEntropyCoef observed @?= expected
          fmap (\value -> value {Ppo.ppoEntropyCoef = 0.05}) observed @?= replicate 9 original
          Ppo.onPolicyConfigForIteration (original {Ppo.ppoNumIterations = 1}) "mountain-car" 0
            @?= original {Ppo.ppoNumIterations = 1}
        forM_ [Ppo.VariantA2C, Ppo.VariantTRPO, Ppo.VariantRecurrentPPO] $ \variant -> do
          let original = config {Ppo.ppoVariant = variant}
          fmap (Ppo.onPolicyConfigForIteration original "mountain-car") iterations @?= replicate 9 original
        fmap (Ppo.ppoEntropyCoef . Ppo.onPolicyConfigForIteration config "key-door-grid") iterations
          @?= replicate 9 0.05
    , testCase "A2C device update differentiates log policy independently of rollout likelihood" $ do
        observed <- newIORef []
        let config =
              Ppo.defaultPpoTrainConfig
                { Ppo.ppoVariant = Ppo.VariantA2C
                , Ppo.ppoEpochsPerUpdate = 1
                , Ppo.ppoHiddenUnits = 1
                , Ppo.ppoObsSize = 1
                , Ppo.ppoActionCount = 2
                }
            weights = Ppo.initialPpoParams config
            optim = A2c.initialA2cOptimizer (Mlp.paramShape weights)
            logits = VU.fromList [0.4, -0.2]
            value = 0.3
            advantage = 1.25
            target = 0.8
            sample behavior =
              Ppo.RolloutStep
                { Ppo.rsObs = VU.singleton 0.0
                , Ppo.rsAction = 1
                , Ppo.rsLogProb = log behavior
                , Ppo.rsValue = value
                , Ppo.rsReward = 0.0
                , Ppo.rsBoundary = Ppo.RolloutContinues
                , Ppo.rsPolicy = VU.fromList [1.0 - behavior, behavior]
                , Ppo.rsActionMask = Nothing
                , Ppo.rsRecurrentState = VU.empty
                }
            device =
              pureReferenceMlpDevice
                { mlpdForwardBatch = \_ observations -> pure (Right (fmap (const (VU.snoc logits value)) observations))
                , mlpdBatchGradient = \params pairs -> do
                    modifyIORef' observed (<> fmap snd pairs)
                    mlpdBatchGradient pureReferenceMlpDevice params pairs
                }
            lossAt scores = a2cPolicyGradientLoss [log (Mlp.softmax scores VU.! 1)] [advantage]
            delta = 1.0e-5
            centralDifference index =
              let shift offset = logits VU.// [(index, logits VU.! index + offset)]
               in (lossAt (shift delta) - lossAt (shift (-delta))) / (2 * delta)
            expected weighted behavior =
              let ratio = if weighted then Mlp.softmax logits VU.! 1 / behavior else 1.0
               in VU.fromList
                    [ ratio * centralDifference 0
                    , ratio * centralDifference 1
                    , Ppo.ppoValueCoef config * (value - target)
                    ]
        forM_ [False, True] $ \weighted -> do
          writeIORef observed []
          forM_ [0.1, 0.8] $ \behavior -> do
            result <-
              Ppo.a2cUpdateDevice
                device
                config {Ppo.ppoClipEps = if weighted then Ppo.a2cUnboundedRatioWidth else 0.0}
                weights
                optim
                [(sample behavior, advantage, target)]
            case result of
              Left reason -> assertFailure (show reason)
              Right (_, updated) -> A2c.a2cOptimizerSteps updated @?= 1
          actual <- readIORef observed
          length actual @?= 2
          forM_ (zip [0.1, 0.8] actual) $ \(behavior, gradient) -> do
            VU.length gradient @?= 3
            assertBool
              "expected the configured A2C actor and unweighted critic derivatives"
              ( VU.and
                  (VU.zipWith (\lhs rhs -> abs (lhs - rhs) < 1.0e-9) gradient (expected weighted behavior))
              )
        Ppo.productA2cRatioWidthFor "mountain-car" @?= Ppo.a2cUnboundedRatioWidth
        Ppo.productA2cRatioWidthFor "lunar-lander" @?= 0.0
        Ppo.productA2cRatioWidthFor "key-door-grid" @?= Ppo.a2cUnboundedRatioWidth
    , testCase "MaskablePPO preserves the device policy and update when every action is legal" $ do
        let config =
              Ppo.defaultPpoTrainConfig
                { Ppo.ppoObsSize = 2
                , Ppo.ppoActionCount = 3
                , Ppo.ppoHiddenUnits = 4
                , Ppo.ppoEpochsPerUpdate = 1
                , Ppo.ppoRolloutSteps = 2
                }
            maskable = config {Ppo.ppoVariant = Ppo.VariantMaskablePPO}
            weights = Ppo.initialPpoParams config
            adam = Mlp.adamInit (Mlp.paramShape weights)
            scores = VU.fromList [0, 1, 2]
            probabilities = Mlp.softmax scores
            device =
              pureReferenceMlpDevice
                { mlpdForwardBatch = \_ observations -> pure (Right (fmap (const (VU.snoc scores 0.25)) observations))
                }
            collect settings = do
              counts <- CountExploration.newCountTable
              let (vec, gen) = mkVecEnv mountainCarEnvironment 2 (Random.mkStdGen 304)
              result <-
                Ppo.collectRolloutVectorizedOnDevice device counts mountainCarEnvironment settings weights vec gen
              pure (fmap (\(rollout, _, _) -> Ppo.rolloutSteps (Ppo.vectorizedRollout rollout)) result)
            update settings steps =
              Ppo.ppoUpdateDevice device settings weights adam [(step, 1.0, 0.75) | step <- steps]
        -- These logits expose the second normalization at binary64 precision.
        assertBool
          "fixture probabilities change under redundant normalization"
          (VU.sum probabilities /= 1.0)
        ordinarySteps <- collect config
        maskedSteps <- collect maskable
        case (ordinarySteps, maskedSteps) of
          (Right ordinary, Right masked) -> do
            length ordinary @?= 4
            forM_ masked $ \step -> do
              Ppo.rsPolicy step @?= probabilities
              Ppo.rsActionMask step @?= Just [True, True, True]
            (\step -> step {Ppo.rsActionMask = Nothing}) <$> masked @?= ordinary
            ordinaryUpdate <- update config ordinary
            maskedUpdate <- update maskable masked
            case ordinaryUpdate of
              Left reason -> assertFailure (show reason)
              Right (_, updated) -> do
                Mlp.adamStep_ updated @?= 1
                maskedUpdate @?= ordinaryUpdate
          (Left reason, _) -> assertFailure (show reason)
          (_, Left reason) -> assertFailure (show reason)
    , testCase "RecurrentPPO backpropagates a later value loss through the previous LSTM gates" $ do
        captured <- newIORef []
        inputBatches <- newIORef []
        let config = recurrentConfig
            weights =
              (Ppo.initialPpoParams config)
                { Mlp.paramW1 = VU.fromList [0.7, 1.0]
                , Mlp.paramB1 = VU.singleton 0.1
                , Mlp.paramW2 = VU.fromList [0.2, -0.5, 0.8, 0.4, 0.1, -0.4, 0.6]
                , Mlp.paramB2 = VU.fromList [-0.2, 0.0, 0.3, 0.4, -0.7, 0.2, 0.5]
                }
            adam = Mlp.adamInit (Mlp.paramShape weights)
            first = recurrentSample 0.3
            second = recurrentSample 0.05
            device =
              pureReferenceMlpDevice
                { mlpdInputGradientBatch = \params pairs -> do
                    modifyIORef' inputBatches (<> [length pairs])
                    mlpdInputGradientBatch pureReferenceMlpDevice params pairs
                , mlpdBatchGradient = \params pairs -> do
                    result <- mlpdBatchGradient pureReferenceMlpDevice params pairs
                    forM_ result (\gradient -> modifyIORef' captured (<> [Mlp.gradB2 gradient]))
                    pure result
                }
            firstTarget = 0.5
            secondTarget = 0.85
            candidateIndex = 6
            sigmoid x = 1.0 / (1.0 + exp (-x))
            loss offset =
              let biases = Mlp.paramB2 weights
                  shifted = weights {Mlp.paramB2 = biases VU.// [(candidateIndex, biases VU.! candidateIndex + offset)]}
                  output0 = Mlp.forwardOutput (Mlp.mlpForward shifted (VU.fromList [0.3, 0.0]))
                  hidden0 = sigmoid (output0 VU.! 5) * tanh (sigmoid (output0 VU.! 3) * tanh (output0 VU.! candidateIndex))
                  output1 = Mlp.forwardOutput (Mlp.mlpForward shifted (VU.fromList [0.05, hidden0]))
                  losses = [(output0 VU.! 2 - firstTarget) ^ (2 :: Int), (output1 VU.! 2 - secondTarget) ^ (2 :: Int)]
               in 0.25 * Ppo.ppoValueCoef config * sum losses
            delta = 1.0e-5
            expected = (loss delta - loss (-delta)) / (2 * delta)
            update step =
              Ppo.ppoUpdateDevice device config weights adam [(step, 0, firstTarget), (second, 0, secondTarget)]
        update first >>= checkAdamSteps 1
        readIORef inputBatches >>= (@?= [1])
        observed <- readIORef captured
        case observed of
          [gradient] -> do
            assertBool "the later value loss reaches an earlier gate" (abs expected > 1.0e-5)
            assertBool
              "the recurrent gradient agrees with finite differences"
              (abs (gradient VU.! candidateIndex / 2 - expected) < 1.0e-8)
          _ -> assertFailure "one window must apply one gradient"
        writeIORef captured []
        update (first {Ppo.rsBoundary = Ppo.RolloutTerminated}) >>= checkAdamSteps 1
        readIORef inputBatches >>= (@?= [1])
        detached <- readIORef captured
        fmap (VU.! candidateIndex) detached @?= [0.0]
        let acrossSlots =
              config
                { Ppo.ppoVectorEnvCount = 2
                , Ppo.ppoNumIterations = 1
                , Ppo.ppoRolloutSteps = 2
                }
        prepared <- Ppo.preparePpoOnDeviceWithEnvironment device recurrentEnvironment acrossSlots
        returned <- Ppo.continuePreparedPpoRaw prepared
        case returned of
          Left reason -> assertFailure (show reason)
          Right raw -> do
            let counters = Common.rawTrainerCounters raw
            Common.observedEnvironmentTransitionCount counters @?= 4
            Common.observedOptimizerUpdateCount counters @?= 1
        readIORef inputBatches >>= (@?= [1, 2])
    , testCase
        "RecurrentPPO selected-device evaluation uses carried history and resets it between episodes"
        $ do
          calls <- newIORef []
          let config = recurrentConfig
              weights = recurrentEvalWeights
              wrapped = Sim.SomeSimulatedEnvironment recurrentEnvironment
              device =
                pureReferenceMlpDevice
                  { mlpdForward = \params input -> do
                      modifyIORef' calls (<> [VU.toList input])
                      mlpdForward pureReferenceMlpDevice params input
                  }
              expected = replicate 2 (Common.EvaluationEpisodeResult 1.0 2 True)
          actual <- Ppo.evaluateOnPolicyOnDeviceWithEnvironment device wrapped config weights 2
          actual @?= Right expected
          Ppo.evaluateOnPolicyWithEnvironment wrapped config weights 2 @?= expected
          inputs <- readIORef calls
          case inputs of
            [[0.0, 0.0], [0.0, carried], [0.0, 0.0], [0.0, replayed]] -> do
              assertBool "the second decision sees nonzero memory" (carried > 0.0)
              carried @?= replayed
            _ -> assertFailure ("expected two identical two-step histories: " <> show inputs)
    , testCase "RecurrentPPO time limits value the pre-reset successor with its carried state" $ do
        calls <- newIORef []
        counts <- CountExploration.newCountTable
        let config = recurrentConfig {Ppo.ppoRolloutSteps = 2, Ppo.ppoMaxEpisodeSteps = 1}
            weights = recurrentEvalWeights
            environment = recurrentEnvironment
            (vec, gen) = mkVecEnv environment 1 (Random.mkStdGen 304)
            device =
              pureReferenceMlpDevice
                { mlpdForwardBatch = \params inputs -> do
                    modifyIORef' calls (<> fmap VU.toList inputs)
                    mlpdForwardBatch pureReferenceMlpDevice params inputs
                }
        result <- Ppo.collectRolloutVectorizedOnDevice device counts environment config weights vec gen
        observed <- readIORef calls
        case (result, observed) of
          (Right (collected, _, _), [[0.0, 0.0], [0.0, carried], [0.0, 0.0], [0.0, resumed]]) -> do
            assertBool "the bootstrap retains the current episode history" (carried > 0.0)
            resumed @?= carried
            let expected = Mlp.forwardOutput (Mlp.mlpForward weights (VU.fromList [0.0, carried])) VU.! 2
                steps = Ppo.rolloutSteps (Ppo.vectorizedRollout collected)
            fmap Ppo.rsBoundary steps @?= replicate 2 (Ppo.RolloutTruncated expected)
          _ -> assertFailure "expected two isolated truncated episodes with their real successor forwards"
    , testCase "A2C RMSProp clips the joint mean gradient and matches an independent scalar update" $ do
        let params = Ppo.initialPpoParams a2cFixtureConfig
            state = A2c.initialA2cOptimizer (Mlp.paramShape params)
            supplied =
              (Mlp.mlpZeroGradient (Mlp.paramShape params))
                { Mlp.gradW1 = VU.fromList [3, 0, 0, 0]
                , Mlp.gradB1 = VU.fromList [4, 0]
                }
        clipped <- optimizerRight (A2c.clipA2cGradient supplied)
        VU.fromList [Mlp.gradW1 clipped VU.! 0, Mlp.gradB1 clipped VU.! 0]
          @?= VU.fromList [0.30000000000000004, 0.4]
        (updated, next) <- optimizerRight (A2c.stepA2cOptimizer 0.0005 params state supplied)
        A2c.a2cOptimizerSteps next @?= 1
        let delta =
              VU.fromList
                [ Mlp.paramW1 params VU.! 0 - Mlp.paramW1 updated VU.! 0
                , Mlp.paramB1 params VU.! 0 - Mlp.paramB1 updated VU.! 0
                ]
            average = A2c.a2cOptimizerSquareAverage next
            squared = VU.fromList [Mlp.gradW1 average VU.! 0, Mlp.gradB1 average VU.! 0]
        assertBool
          "first coordinate follows RMSProp, without Adam bias correction"
          (abs (delta VU.! 0 - 0.004998333888703766) < 1.0e-12)
        assertBool
          "the same joint scale reaches the second coordinate"
          (abs (delta VU.! 1 - 0.004998750312421895) < 1.0e-12)
        assertBool
          "actual squared averages are retained"
          (abs (squared VU.! 0 - 0.0009) < 1.0e-15 && abs (squared VU.! 1 - 0.0016) < 1.0e-15)
        let secondGradient = supplied {Mlp.gradW1 = VU.fromList [-3, 0, 0, 0]}
        (twiceUpdated, twice) <- optimizerRight (A2c.stepA2cOptimizer 0.0005 updated next secondGradient)
        A2c.a2cOptimizerSteps twice @?= 2
        let twiceAverage = A2c.a2cOptimizerSquareAverage twice
            retained = VU.fromList [Mlp.gradW1 twiceAverage VU.! 0, Mlp.gradB1 twiceAverage VU.! 0]
            secondDelta =
              VU.fromList
                [ Mlp.paramW1 updated VU.! 0 - Mlp.paramW1 twiceUpdated VU.! 0
                , Mlp.paramB1 updated VU.! 0 - Mlp.paramB1 twiceUpdated VU.! 0
                ]
        assertBool
          "the second update retains 0.99 of each previous squared average"
          (abs (retained VU.! 0 - 0.001791) < 1.0e-15 && abs (retained VU.! 1 - 0.003184) < 1.0e-15)
        assertBool
          "the second parameter update uses the accumulated RMS denominator"
          ( abs (secondDelta VU.! 0 - ((-0.00015) / (sqrt 0.001791 + 0.00001))) < 1.0e-12
              && abs (secondDelta VU.! 1 - 0.0002 / (sqrt 0.003184 + 0.00001)) < 1.0e-12
          )
    , testCase "A2C RMSProp refuses malformed and nonfinite inputs before an update" $ do
        let params = Ppo.initialPpoParams a2cFixtureConfig
            state = A2c.initialA2cOptimizer (Mlp.paramShape params)
            zero = Mlp.mlpZeroGradient (Mlp.paramShape params)
            invalid =
              [ zero {Mlp.gradW1 = VU.singleton 0}
              , zero {Mlp.gradB1 = VU.replicate 2 (0 / 0)}
              , zero {Mlp.gradW1 = VU.replicate 4 1.0e308}
              ]
        forM_ invalid $ \gradient ->
          case A2c.stepA2cOptimizer 0.0005 params state gradient of
            Left _ -> pure ()
            Right _ -> assertFailure "malformed or nonfinite update was accepted"
        case A2c.stepA2cOptimizer (1 / 0) params state zero of
          Left _ -> pure ()
          Right _ -> assertFailure "nonfinite learning rate was accepted"
    , testCase "A2C device update averages before clipping and consumes a minibatch once" $ do
        let config = a2cFixtureConfig {Ppo.ppoEpochsPerUpdate = 17, Ppo.ppoMiniBatchSize = 4}
            params = Ppo.initialPpoParams config
            state = A2c.initialA2cOptimizer (Mlp.paramShape params)
            summed = (Mlp.mlpZeroGradient (Mlp.paramShape params)) {Mlp.gradW1 = VU.fromList [0.6, 0.8, 0, 0]}
            mean = summed {Mlp.gradW1 = VU.fromList [0.15, 0.2, 0, 0]}
        calls <- newIORef (0 :: Int)
        let device =
              pureReferenceMlpDevice
                { mlpdBatchGradient = \_ pairs -> do
                    length pairs @?= 4
                    modifyIORef' calls (+ 1)
                    pure (Right summed)
                }
        actual <- Ppo.a2cUpdateDevice device config params state (replicate 4 (a2cFixtureSample, 1, 0.5))
        actual @?= A2c.stepA2cOptimizer (Ppo.ppoLearningRate config) params state mean
        readIORef calls >>= (@?= 1)
    , testCase "A2C cannot execute through the obsolete Adam update route" $ do
        let params = Ppo.initialPpoParams a2cFixtureConfig
            adam = Mlp.adamInit (Mlp.paramShape params)
            batch = [(a2cFixtureSample, 1, 0.5)]
        Ppo.ppoUpdate a2cFixtureConfig params adam batch @?= (params, adam)
        actual <- Ppo.ppoUpdateDevice pureReferenceMlpDevice a2cFixtureConfig params adam batch
        case actual of
          Left _ -> pure ()
          Right _ -> assertFailure "A2C was silently executed as Adam"
    , testCase "A2C prepared state is distinct RMSProp and raw counters retain exact minibatch work" $ do
        let config =
              a2cFixtureConfig
                { Ppo.ppoVectorEnvCount = 2
                , Ppo.ppoRolloutSteps = 2
                , Ppo.ppoNumIterations = 1
                , Ppo.ppoObsSize = 4
                }
        prepared <-
          Ppo.preparePpoOnDeviceWithEnvironment pureReferenceMlpDevice Sim.cartPoleEnvironment config
        let snapshot = Ppo.preparedPpoSnapshot prepared
        case Ppo.foldPpoPreparedOptimizer (const Nothing) Just snapshot of
          Nothing -> assertFailure "RMSProp state was relabelled as Adam"
          Just state -> A2c.a2cOptimizerSteps state @?= 0
        raw <- Ppo.continuePreparedPpoRaw prepared >>= optimizerRight
        Common.observedEnvironmentTransitionCount (Common.rawTrainerCounters raw) @?= 4
        Common.observedOptimizerUpdateCount (Common.rawTrainerCounters raw) @?= 2
        -- KeyDoorGrid alone carries Adam, and still runs one pass of A2C.
        let gridConfig =
              config
                { Ppo.ppoObsSize = Sim.envObservationSize Sim.keyDoorGridEnvironment
                , Ppo.ppoActionCount = Sim.envActionCount Sim.keyDoorGridEnvironment
                , Ppo.ppoEpochsPerUpdate = 17
                }
        grid <-
          Ppo.preparePpoOnDeviceWithEnvironment pureReferenceMlpDevice Sim.keyDoorGridEnvironment gridConfig
        case Ppo.foldPpoPreparedOptimizer Just (const Nothing) (Ppo.preparedPpoSnapshot grid) of
          Nothing -> assertFailure "KeyDoorGrid A2C did not prepare an Adam state"
          Just state -> Mlp.adamStep_ state @?= 0
        gridRaw <- Ppo.continuePreparedPpoRaw grid >>= optimizerRight
        Common.observedOptimizerUpdateCount (Common.rawTrainerCounters gridRaw) @?= 2
    ]

optimizerRight :: (Show error) => Either error value -> IO value
optimizerRight = either (\reason -> assertFailure (show reason) >> fail "unreachable") pure

a2cFixtureConfig :: Ppo.PpoTrainConfig
a2cFixtureConfig =
  Ppo.defaultPpoTrainConfig
    { Ppo.ppoVariant = Ppo.VariantA2C
    , Ppo.ppoObsSize = 2
    , Ppo.ppoActionCount = 2
    , Ppo.ppoHiddenUnits = 2
    , Ppo.ppoMiniBatchSize = 2
    , Ppo.ppoEpochsPerUpdate = 1
    }

a2cFixtureSample :: Ppo.RolloutStep
a2cFixtureSample = (recurrentSample 0) {Ppo.rsObs = VU.fromList [0, 0], Ppo.rsRecurrentState = VU.empty}

recurrentConfig :: Ppo.PpoTrainConfig
recurrentConfig =
  Ppo.defaultPpoTrainConfig
    { Ppo.ppoVariant = Ppo.VariantRecurrentPPO
    , Ppo.ppoObsSize = 1
    , Ppo.ppoActionCount = 2
    , Ppo.ppoHiddenUnits = 1
    , Ppo.ppoRecurrentStateSize = 1
    , Ppo.ppoEpochsPerUpdate = 1
    , Ppo.ppoEntropyCoef = 0.0
    , Ppo.ppoMaxEpisodeSteps = 2
    }

recurrentEnvironment :: Sim.SimulatedEnvironment Int
recurrentEnvironment =
  Sim.SimulatedEnvironment
    { Sim.envName = "constant-observation"
    , Sim.envInitial = 0
    , Sim.envStep = \state action -> Sim.SimStep (state + 1) (fromIntegral action) (state == 1)
    , Sim.envRenderFrame = const (Sim.RenderFrame [0.0] "")
    , Sim.envActionCount = 2
    , Sim.envObservationSize = 1
    , Sim.envMaxEpisodeSteps = 2
    , Sim.envActionMask = Nothing
    , Sim.envTrainingStart = Nothing
    }

recurrentEvalWeights :: Mlp.MlpParams
recurrentEvalWeights =
  (Ppo.initialPpoParams recurrentConfig)
    { Mlp.paramW1 = VU.fromList [0.0, 1.0]
    , Mlp.paramB1 = VU.singleton 0.0
    , Mlp.paramW2 = VU.fromList [0.0, 3.0, 0.5, 0.0, 0.0, 0.0, 0.0]
    , Mlp.paramB2 = VU.fromList [0.15, 0.0, 0.0, 0.0, 0.0, 0.0, 1.0]
    }

recurrentSample :: Double -> Ppo.RolloutStep
recurrentSample observation =
  Ppo.RolloutStep
    { Ppo.rsObs = VU.singleton observation
    , Ppo.rsAction = 0
    , Ppo.rsLogProb = log 0.5
    , Ppo.rsValue = 0.0
    , Ppo.rsReward = 0.0
    , Ppo.rsBoundary = Ppo.RolloutContinues
    , Ppo.rsPolicy = VU.fromList [0.5, 0.5]
    , Ppo.rsActionMask = Nothing
    , Ppo.rsRecurrentState = VU.replicate 2 0.0
    }

checkAdamSteps :: Int -> Either Text (Mlp.MlpParams, Mlp.AdamState) -> IO ()
checkAdamSteps expected result = case result of
  Left reason -> assertFailure (show reason)
  Right (_, updated) -> Mlp.adamStep_ updated @?= expected
