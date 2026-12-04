{-# LANGUAGE OverloadedStrings #-}

-- | Phase 304.2 hermetic controls for the entropy-regularised actor of SAC,
-- CrossQ and TQC. The policy is a squashed Gaussian @a = high * tanh(mu +
-- sigma * eps)@ with a learned, state-independent @log sigma@. These controls
-- check the closed-form reparameterised gradients against central finite
-- differences of the actual loss and pin the density's change of variables;
-- they fabricate no training result.
module SacPolicyGradient (sacPolicyGradientTests) where

import Test.Tasty (TestTree, testGroup)
import Test.Tasty.HUnit (assertBool, testCase)

import Data.Vector.Unboxed qualified as VU

import JitML.RL.Algorithms.ContinuousTrainer
  ( ContinuousTrainConfig (..)
  , ContinuousVariant (..)
  , defaultContinuousTrainConfig
  , policyNoise
  , sacActorTerms
  , squashedLogProb
  )

config :: ContinuousTrainConfig
config = (defaultContinuousTrainConfig VariantSAC) {ctActionLow = -2.0, ctActionHigh = 2.0}

-- | The scalar actor loss @alpha * log_pi(a|s) - dQda * a@ whose gradient the
-- closed form claims, for a critic whose action slope @dQ/da@ is constant.
loss :: Double -> Double -> Double -> Double -> Double -> Double
loss alpha dQda eps raw logStd =
  let u = raw + exp logStd * eps
      action = ctActionHigh config * tanh u
   in alpha * squashedLogProb config logStd eps u - dQda * action

central :: (Double -> Double) -> Double -> Double
central f x = let h = 1.0e-6 in (f (x + h) - f (x - h)) / (2.0 * h)

closeTo :: Double -> Double -> Double -> Bool
closeTo tolerance a b = abs (a - b) <= tolerance * max 1.0 (max (abs a) (abs b))

sacPolicyGradientTests :: TestTree
sacPolicyGradientTests =
  testGroup
    "Phase 304.2 SAC policy gradient"
    [ testCase "analytic reparameterised gradients match finite differences of the loss" $
        mapM_
          ( \(alpha, dQda, eps, raw, logStd) -> do
              let (dRaw, dStd) = sacActorTerms config logStd alpha eps dQda raw
                  numericRaw = central (\r -> loss alpha dQda eps r logStd) raw
                  numericStd = central (loss alpha dQda eps raw) logStd
              assertBool
                ("dL/dmu " <> show (dRaw, numericRaw) <> " at " <> show (alpha, dQda, eps, raw, logStd))
                (closeTo 1.0e-5 dRaw numericRaw)
              assertBool
                ("dL/dlogstd " <> show (dStd, numericStd) <> " at " <> show (alpha, dQda, eps, raw, logStd))
                (closeTo 1.0e-5 dStd numericStd)
          )
          [ (alpha, dQda, eps, raw, logStd)
          | alpha <- [0.05, 0.2, 1.0]
          , dQda <- [-3.0, 0.0, 1.5]
          , eps <- [-1.7, 0.0, 0.8]
          , raw <- [-1.2, 0.3, 2.0]
          , logStd <- [-1.0, log 0.3, 0.5]
          ]
    , testCase "the log density is the Gaussian log density minus the tanh/scale Jacobian" $ do
        let logStd = log 0.3
            eps = 0.7
            u = 0.4 + exp logStd * eps
            t = tanh u
            expected =
              (-0.5) * eps * eps - logStd - 0.5 * log (2.0 * pi) - log (2.0 * (1.0 - t * t))
        assertBool "closed-form density" (closeTo 1.0e-12 (squashedLogProb config logStd eps u) expected)
    , testCase "a wider policy has strictly lower log density at the same noise (entropy is learnable)" $ do
        let at logStd = squashedLogProb config logStd 0.0 0.0
        assertBool "log density falls as sigma grows" (at (-1.0) > at 0.0 && at 0.0 > at 1.0)
    , testCase "the entropy gradient on log-std is non-zero (the old fixed-std actor had none)" $ do
        let (_, dStd) = sacActorTerms config (log 0.3) 0.2 0.5 0.0 0.0
        assertBool "dL/dlogstd with dQ/da = 0 is the entropy term" (abs dStd > 1.0e-6)
    , testCase "policy noise is deterministic, finite and varies with the salt" $ do
        let obs = VU.fromList [0.1, -0.2, 0.3]
            draw salt = policyNoise salt obs 0.5
            draws = map draw [0 .. 63]
        assertBool "deterministic" (draw 3.0 == draw 3.0)
        assertBool "finite" (all (\d -> not (isNaN d || isInfinite d)) draws)
        case draws of
          [] -> assertBool "draws exist" False
          (first : _) -> assertBool "salt changes the draw" (length (filter (/= first) draws) > 32)
        let mean = sum draws / 64.0
            variance = sum (map (\d -> (d - mean) * (d - mean)) draws) / 64.0
        assertBool
          ("roughly standard normal moments " <> show (mean, variance))
          (abs mean < 0.6 && variance > 0.3 && variance < 2.5)
    ]
