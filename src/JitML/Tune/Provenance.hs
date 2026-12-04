{-# LANGUAGE OverloadedStrings #-}

-- | The provenance of a tuning run: the objective, the candidate order, each
-- trial's executed budget, the sweep seed, the planned ceiling and a digest of the
-- produced artifacts. Two runs of the same plan must agree on all of it, and a
-- silent change to any one is reported by name rather than absorbed.
module JitML.Tune.Provenance
  ( Provenance (..)
  , ProvenanceDifference (..)
  , provenanceOf
  , compareProvenance
  )
where

import Crypto.Hash.SHA256 qualified as SHA256
import Data.ByteString qualified as ByteString
import Data.Char (intToDigit)
import Data.List (sortOn)
import Data.Text (Text)
import Data.Text qualified as Text
import Data.Text.Encoding qualified as Text.Encoding

import JitML.Tune.Catalog
  ( TrialObjectiveResult
  , TuningExecutionSpec (..)
  , TuningObjective (..)
  , TuningSampler (..)
  , TuningScheduler (..)
  , trialResultIndex
  , trialResultObjective
  , trialResultUpdatesExecuted
  , trialResultWeights
  )

data Provenance = Provenance
  { provObjective :: !Text
  , provTrialOrder :: ![Int]
  , provBudgets :: ![Int]
  , provSeed :: !Integer
  , provCeiling :: !Integer
  , provTrials :: !Integer
  , provArtifactDigest :: !Text
  }
  deriving stock (Eq, Show)

data ProvenanceDifference
  = ObjectiveChanged
  | OrderChanged
  | BudgetChanged
  | SeedChanged
  | CeilingChanged
  | TrialCountChanged
  | ArtifactChanged
  deriving stock (Eq, Show)

hex :: ByteString.ByteString -> Text
hex bytes = Text.pack (concatMap byte (ByteString.unpack (SHA256.hash bytes)))
 where
  byte b = [intToDigit (fromIntegral b `div` 16), intToDigit (fromIntegral b `mod` 16)]

-- | Candidate order is the order the results are reported in; the artifact digest
-- covers each trial's index, objective, executed updates and weights in that order.
provenanceOf :: TuningExecutionSpec -> [TrialObjectiveResult] -> Provenance
provenanceOf spec results =
  Provenance
    { provObjective = Text.intercalate "," (tuningObjectiveMetric <$> tuningExecutionObjectives spec)
    , provTrialOrder = trialResultIndex <$> results
    , provBudgets = trialResultUpdatesExecuted <$> results
    , provSeed = toInteger (tuningSamplerSeed (tuningExecutionSampler spec))
    , provCeiling = toInteger (tuningSchedulerMaxBudget (tuningExecutionScheduler spec))
    , provTrials = toInteger (tuningExecutionTrials spec)
    , provArtifactDigest =
        hex (Text.Encoding.encodeUtf8 (Text.pack (show (artifact (sortOn trialResultIndex results)))))
    }
 where
  artifact ordered =
    [ (trialResultIndex r, trialResultObjective r, trialResultUpdatesExecuted r, trialResultWeights r)
    | r <- ordered
    ]

compareProvenance :: Provenance -> Provenance -> Either ProvenanceDifference ()
compareProvenance expected actual
  | provObjective expected /= provObjective actual = Left ObjectiveChanged
  | provTrials expected /= provTrials actual = Left TrialCountChanged
  | provTrialOrder expected /= provTrialOrder actual = Left OrderChanged
  | provSeed expected /= provSeed actual = Left SeedChanged
  | provCeiling expected /= provCeiling actual = Left CeilingChanged
  | provBudgets expected /= provBudgets actual = Left BudgetChanged
  | provArtifactDigest expected /= provArtifactDigest actual = Left ArtifactChanged
  | otherwise = Right ()
