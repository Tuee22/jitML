{-# LANGUAGE OverloadedStrings #-}

-- | The A2C product optimizers. The default state is RMSProp's actual squared
-- average, not an Adam state or a resumable checkpoint credential. One product
-- row steps an Adam state instead, under its own contract identity.
module JitML.RL.Algorithms.A2cOptimizer
  ( A2cOptimizerState
  , a2cOptimizerContract
  , a2cAdamOptimizerContract
  , stepA2cAdam
  , initialA2cOptimizer
  , a2cOptimizerSteps
  , a2cOptimizerSquareAverage
  , clipA2cGradient
  , stepA2cOptimizer
  ) where

import Control.Monad (unless)
import Data.Text (Text)
import Data.Vector.Unboxed qualified as VU

import JitML.Numerics.Mlp qualified as Mlp

data A2cOptimizerState = A2cOptimizerState !Int !Mlp.MlpGradient
  deriving stock (Eq, Show)

a2cOptimizerContract :: Text
a2cOptimizerContract = "a2c-rmsprop-alpha0.99-eps1e-5-mean-gradient-norm0.5-v1"

a2cAdamOptimizerContract :: Text
a2cAdamOptimizerContract = "a2c-adam-beta0.9-0.999-eps1e-8-mean-gradient-unclipped-v1"

-- | Adam on the caller's mean gradient, without a norm bound. Refuse
-- malformed or nonfinite arithmetic like the RMSProp step.
stepA2cAdam
  :: Double
  -> Mlp.MlpParams
  -> Mlp.AdamState
  -> Mlp.MlpGradient
  -> Either Text (Mlp.MlpParams, Mlp.AdamState)
stepA2cAdam rate params state supplied = do
  unless (finite rate && rate >= 0) (Left "A2C learning rate is invalid")
  unless (validShape params && matching params supplied) (Left "A2C optimizer shape differs")
  unless (all (VU.all finite) (groups supplied)) (Left "A2C gradient is non-finite")
  unless (all (VU.all finite) (parameterGroups params)) (Left "A2C parameters are non-finite")
  let (next, nextState) =
        Mlp.adamStep Mlp.defaultAdamConfig {Mlp.adamLearningRate = rate} state params supplied
  unless
    (all (VU.all finite) (parameterGroups next))
    (Left "A2C update produced non-finite parameters")
  pure (next, nextState)

initialA2cOptimizer :: Mlp.MlpShape -> A2cOptimizerState
initialA2cOptimizer shape = A2cOptimizerState 0 (Mlp.mlpZeroGradient shape)

a2cOptimizerSteps :: A2cOptimizerState -> Int
a2cOptimizerSteps (A2cOptimizerState count _) = count

a2cOptimizerSquareAverage :: A2cOptimizerState -> Mlp.MlpGradient
a2cOptimizerSquareAverage (A2cOptimizerState _ squared) = squared

-- | The caller supplies the mean parameter gradient. Clip its joint norm,
-- preserving direction and all parameter groups. Refuse nonfinite arithmetic.
clipA2cGradient :: Mlp.MlpGradient -> Either Text Mlp.MlpGradient
clipA2cGradient gradient = do
  unless (all (VU.all finite) (groups gradient)) (Left "A2C gradient is non-finite")
  let norm = sqrt (sum [VU.sum (VU.map (\x -> x * x) vector) | vector <- groups gradient])
  unless (finite norm) (Left "A2C gradient norm is non-finite")
  pure $
    if norm <= 0.5
      then gradient
      else mapGradient (VU.map (* (0.5 / norm))) gradient

-- | Uncentered RMSProp, without momentum or bias correction. Epsilon is
-- outside the square root. Exactly one successful call advances the counter.
stepA2cOptimizer
  :: Double
  -> Mlp.MlpParams
  -> A2cOptimizerState
  -> Mlp.MlpGradient
  -> Either Text (Mlp.MlpParams, A2cOptimizerState)
stepA2cOptimizer rate params (A2cOptimizerState count squared) supplied = do
  unless (finite rate && rate >= 0) (Left "A2C learning rate is invalid")
  unless (count >= 0 && count < maxBound) (Left "A2C optimizer counter is invalid")
  unless
    (validShape params && matching params squared && matching params supplied)
    (Left "A2C optimizer shape differs")
  unless
    (all (VU.all (\x -> finite x && x >= 0)) (groups squared))
    (Left "A2C squared average is invalid")
  unless (all (VU.all finite) (parameterGroups params)) (Left "A2C parameters are non-finite")
  gradient <- clipA2cGradient supplied
  let nextSquared = zipGradient (\v g -> 0.99 * v + 0.01 * g * g) squared gradient
      updates = zipGradient (\g v -> rate * g / (sqrt v + 1.0e-5)) gradient nextSquared
      next =
        params
          { Mlp.paramW1 = VU.zipWith (-) (Mlp.paramW1 params) (Mlp.gradW1 updates)
          , Mlp.paramB1 = VU.zipWith (-) (Mlp.paramB1 params) (Mlp.gradB1 updates)
          , Mlp.paramW2 = VU.zipWith (-) (Mlp.paramW2 params) (Mlp.gradW2 updates)
          , Mlp.paramB2 = VU.zipWith (-) (Mlp.paramB2 params) (Mlp.gradB2 updates)
          }
  unless
    (all (VU.all finite) (parameterGroups next))
    (Left "A2C update produced non-finite parameters")
  pure (next, A2cOptimizerState (count + 1) nextSquared)

finite :: Double -> Bool
finite x = not (isNaN x || isInfinite x)

groups :: Mlp.MlpGradient -> [VU.Vector Double]
groups gradient = [Mlp.gradW1 gradient, Mlp.gradB1 gradient, Mlp.gradW2 gradient, Mlp.gradB2 gradient]

parameterGroups :: Mlp.MlpParams -> [VU.Vector Double]
parameterGroups params = [Mlp.paramW1 params, Mlp.paramB1 params, Mlp.paramW2 params, Mlp.paramB2 params]

matching :: Mlp.MlpParams -> Mlp.MlpGradient -> Bool
matching params gradient = fmap VU.length (parameterGroups params) == fmap VU.length (groups gradient)

validShape :: Mlp.MlpParams -> Bool
validShape params =
  let shape = Mlp.paramShape params
      inputs = toInteger (Mlp.mlpInputs shape)
      hidden = toInteger (Mlp.mlpHidden shape)
      outputs = toInteger (Mlp.mlpOutputs shape)
   in inputs > 0
        && hidden > 0
        && outputs > 0
        && fmap (toInteger . VU.length) (parameterGroups params)
          == [hidden * inputs, hidden, outputs * hidden, outputs]

mapGradient :: (VU.Vector Double -> VU.Vector Double) -> Mlp.MlpGradient -> Mlp.MlpGradient
mapGradient f gradient =
  Mlp.MlpGradient
    (f (Mlp.gradW1 gradient))
    (f (Mlp.gradB1 gradient))
    (f (Mlp.gradW2 gradient))
    (f (Mlp.gradB2 gradient))

zipGradient
  :: (Double -> Double -> Double) -> Mlp.MlpGradient -> Mlp.MlpGradient -> Mlp.MlpGradient
zipGradient f a b =
  Mlp.MlpGradient
    (VU.zipWith f (Mlp.gradW1 a) (Mlp.gradW1 b))
    (VU.zipWith f (Mlp.gradB1 a) (Mlp.gradB1 b))
    (VU.zipWith f (Mlp.gradW2 a) (Mlp.gradW2 b))
    (VU.zipWith f (Mlp.gradB2 a) (Mlp.gradB2 b))
