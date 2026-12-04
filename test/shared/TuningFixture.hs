{-# LANGUAGE OverloadedStrings #-}

-- | The real exact-spec tuning fixture shared by the unit and integration stanzas:
-- a small labeled dataset, the classifier configuration and the tuning execution
-- spec the exact sweep runs on the pure reference device.
module TuningFixture
  ( fixtureSpec
  , fixtureProblem
  , fixtureConfig
  , fixtureTrainSet
  , fixtureValidationSet
  )
where

import Data.Vector.Unboxed qualified as VU

import JitML.SL.Canonicals qualified as Canonicals
import JitML.SL.Classifier qualified as Classifier
import JitML.Tune.Catalog qualified as Tune

fixtureProblem :: Canonicals.CanonicalProblem
fixtureProblem = Canonicals.CanonicalProblem "tuning-memory" "MNIST" "DeepDense" Canonicals.DeepDenseFamily 31

fixtureConfig :: Classifier.ClassifierConfig
fixtureConfig =
  Classifier.defaultClassifierConfig
    { Classifier.clfSeed = 31
    , Classifier.clfInputs = 16
    , Classifier.clfHidden = 32
    , Classifier.clfClasses = 3
    , Classifier.clfEpochs = 1
    , Classifier.clfBatchSize = 32
    , Classifier.clfLearningRate = 1.0e-3
    }

example :: Int -> Int -> Classifier.LabeledExample
example index =
  Classifier.LabeledExample
    (VU.generate 16 (\feature -> fromIntegral ((index * 7 + feature * 3) `mod` 11) / 11))

fixtureTrainSet :: Classifier.Dataset
fixtureTrainSet = [example index (index `mod` 3) | index <- [0 .. 7999]]

-- | The held-out set; a different offset shifts every label.
fixtureValidationSet :: Int -> Classifier.Dataset
fixtureValidationSet offset = [example index ((index + offset) `mod` 3) | index <- [0 .. 1999]]

-- | A FIFO exact spec with the given trial budget and parallelism.
fixtureSpec :: Int -> Int -> Tune.TuningExecutionSpec
fixtureSpec trials parallelism =
  Tune.TuningExecutionSpec
    { Tune.tuningExecutionName = "tuning-memory"
    , Tune.tuningExecutionDataset = "MNIST"
    , Tune.tuningExecutionModel = "DeepDense"
    , Tune.tuningExecutionSampler = Tune.TuningSampler Tune.Grid 31 0
    , Tune.tuningExecutionScheduler = Tune.TuningScheduler Tune.Fifo 1 4 (fromIntegral parallelism)
    , Tune.tuningExecutionPruner = Tune.TuningPruner Tune.NoPruner 1 50
    , Tune.tuningExecutionSearchSpace =
        Tune.TuningSearchSpace
          { Tune.tuningSearchLearningRate = Tune.FloatSearchSpace 1.0e-4 1.0e-1 Tune.LinearScale
          , Tune.tuningSearchBatchSize = Tune.NaturalCategoricalSearchSpace [32]
          , Tune.tuningSearchDropout = Tune.FloatSearchSpace 0.0 0.0 Tune.LinearScale
          , Tune.tuningSearchOptimizer = Tune.TextCategoricalSearchSpace ["Adam"]
          }
    , Tune.tuningExecutionTrials = fromIntegral trials
    , Tune.tuningExecutionParallelism = fromIntegral parallelism
    , Tune.tuningExecutionObjectives = [Tune.TuningObjective "valLoss" "Minimise"]
    }
