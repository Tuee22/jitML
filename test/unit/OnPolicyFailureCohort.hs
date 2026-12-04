{-# LANGUAGE OverloadedStrings #-}

-- | Phase 304.1 hermetic controls for the on-policy failure cohort. They pin
-- the unchanged published bars for the retained PPO-family failures and prove
-- that a below-floor whole-five median is refused whatever any single seed
-- scored. They fabricate no training, producer result or publication.
module OnPolicyFailureCohort (onPolicyFailureCohortTests) where

import Data.List (sort)
import Test.Tasty (TestTree, testGroup)
import Test.Tasty.HUnit (assertBool, assertEqual, assertFailure, testCase)

import System.Random qualified as Random

import JitML.RL.ConvergenceThresholds
  ( ConvergenceThreshold (..)
  , cohortThreshold
  , passesConvergence
  )
import JitML.RL.Simulator
  ( MountainCarState (..)
  , keyDoorGridEnvironment
  , mountainCarEnvironment
  , mountainCarInitial
  )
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
    ]
