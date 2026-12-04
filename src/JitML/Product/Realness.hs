{-# LANGUAGE OverloadedStrings #-}

-- | Behavioral realness. A candidate is judged by what it does, never by what it
-- is called: it is run with several weight sets and several inputs, and a
-- constant, weight-independent or input-independent implementation is rejected
-- whatever it is named and however it is aliased, wrapped or imported. Weight
-- dependence is necessary evidence, not proof of correct learning, so a genuine
-- verdict yields only that claim. Measured and declared values stay distinct: a
-- declaration, a fabricated measurement, an approximation claiming a real
-- architecture or a substituted execution witness cannot mint qualification.
module JitML.Product.Realness
  ( Behavior
  , Verdict (..)
  , judgeBehavior
  , Claim (..)
  , behavioralClaim
  , GroupResult (..)
  , judgeGroup
  , MetricValue (..)
  , measuredMetric
  , ObservedMetric
  , observeAdmittedMetric
  , observedMetricName
  , observedMetricValue
  , observedCheckpointSha
  , observedArchitecture
  , observedWitness
  , admitObservedRow
  , qualificationCheckpointSha
  , Architecture (..)
  , RowEvidence (..)
  , AdmissionProblem (..)
  , Qualification
  , qualificationMetric
  , admitRow
  , Witness (..)
  , WitnessProblem (..)
  , bindWitness
  )
where

import Crypto.Hash.SHA256 qualified as SHA256
import Data.ByteString qualified as ByteString
import Data.Char (intToDigit, isControl)
import Data.Either.Combinators (mapLeft)
import Data.List (nub)
import Data.Text (Text)
import Data.Text qualified as Text
import Data.Text.Encoding qualified as Text.Encoding
import System.FilePath (isAbsolute, normalise, splitDirectories)

import JitML.Checkpoint.Format qualified as Checkpoint
import JitML.Checkpoint.Store qualified as Store
import JitML.Product.DeviceWitness qualified as Device
import JitML.Product.ServedMetric qualified as Served
import JitML.Substrate (renderSubstrate)

-- | A candidate maps weights and an input to an output.
type Behavior = [Double] -> [Double] -> [Double]

data Verdict
  = Genuine
  | ConstantOutput
  | WeightIndependent
  | InputIndependent
  | NonFiniteOutput
  | NotJudgeable
  deriving stock (Eq, Show)

-- | Needs at least two distinct weight sets and two distinct inputs; every output
-- must be finite. Constant over both axes, or constant over one, is rejected.
judgeBehavior :: [[Double]] -> [[Double]] -> Behavior -> Verdict
judgeBehavior weightSets inputs behavior
  | length (nub weightSets) < 2 || length (nub inputs) < 2 = NotJudgeable
  | any (any isBad) allOutputs = NonFiniteOutput
  | length (nub allOutputs) == 1 = ConstantOutput
  | all (\row -> length (nub row) == 1) byInput = WeightIndependent
  | all (\row -> length (nub row) == 1) byWeights = InputIndependent
  | otherwise = Genuine
 where
  isBad value = isNaN value || isInfinite value
  grid = [[behavior w x | w <- weightSets] | x <- inputs]
  allOutputs = concat grid
  byInput = grid
  byWeights = [[behavior w x | x <- inputs] | w <- weightSets]

-- | What a verdict may claim: weight dependence only, never learning correctness.
data Claim = NoClaim | WeightDependenceOnly
  deriving stock (Eq, Show)

behavioralClaim :: Verdict -> Claim
behavioralClaim Genuine = WeightDependenceOnly
behavioralClaim _ = NoClaim

data GroupResult = GroupResult
  { groupRejectedFakes :: ![Text]
  , groupAcceptedFakes :: ![Text]
  , groupAcceptedPositives :: ![Text]
  , groupRejectedPositives :: ![Text]
  }
  deriving stock (Eq, Show)

-- | The independently enumerated group passes only when every fake is rejected
-- and every positive accepted.
judgeGroup
  :: [[Double]] -> [[Double]] -> [(Text, Behavior)] -> [(Text, Behavior)] -> (GroupResult, Bool)
judgeGroup weightSets inputs fakes positives = (result, ok)
 where
  verdict = judgeBehavior weightSets inputs
  result =
    GroupResult
      [name | (name, b) <- fakes, verdict b /= Genuine]
      [name | (name, b) <- fakes, verdict b == Genuine]
      [name | (name, b) <- positives, verdict b == Genuine]
      [name | (name, b) <- positives, verdict b /= Genuine]
  ok = null (groupAcceptedFakes result) && null (groupRejectedPositives result)

-- | Deliberately forgeable report DTOs. A checksum detects substitution, but
-- neither a checksum nor this constructor establishes measurement authority.
data MetricValue = Measured Text Double Text | Declared Double
  deriving stock (Eq, Show)

hex :: ByteString.ByteString -> Text
hex bytes = Text.pack (concatMap byte (ByteString.unpack (SHA256.hash bytes)))
 where
  byte b = [intToDigit (fromIntegral b `div` 16), intToDigit (fromIntegral b `mod` 16)]

-- | Encode a reported measurement. This is not a measurement producer and
-- cannot mint qualification, even when its checksum is internally consistent.
measuredMetric :: Text -> Double -> MetricValue
measuredMetric name value = Measured name value (metricDigest name value)

metricDigest :: Text -> Double -> Text
metricDigest name value = hex (Text.Encoding.encodeUtf8 (name <> "=" <> Text.pack (show value)))

data Architecture = RealArchitecture Text | MlpApproximation Text
  deriving stock (Eq, Show)

data RowEvidence = RowEvidence
  { rowMetric :: !MetricValue
  , rowArchitecture :: !Architecture
  , rowClaimsReal :: !Bool
  }
  deriving stock (Eq, Show)

data AdmissionProblem
  = DeclaredNotMeasured
  | FabricatedMeasurement Text
  | ApproximationClaimsReal Text
  | NonFiniteMetric
  | EmptyMetricName
  | MissingProductionObservation
  | ProductionObservationRejected Text
  | MeasurementSubstituted Text
  | CheckpointSubstituted Text
  | ArchitectureSubstituted Text
  | ExecutionWitnessRejected WitnessProblem
  deriving stock (Eq, Show)

-- | An opaque observation produced by executing the admitted checkpoint's
-- actual serving graph and physical weights. No scalar/callback/DTO factory
-- or decoder can construct this authority.
data ObservedMetric = ObservedMetric !Text !Double !Text !Text !Device.DeviceExecutionWitness
  deriving stock (Eq, Show)

observedMetricName :: ObservedMetric -> Text
observedMetricName (ObservedMetric name _ _ _ _) = name

observedMetricValue :: ObservedMetric -> Double
observedMetricValue (ObservedMetric _ value _ _ _) = value

observedCheckpointSha :: ObservedMetric -> Text
observedCheckpointSha (ObservedMetric _ _ sha _ _) = sha

observedArchitecture :: ObservedMetric -> Text
observedArchitecture (ObservedMetric _ _ _ architecture _) = architecture

observedWitness :: ObservedMetric -> Witness
observedWitness (ObservedMetric _ _ _ _ device) =
  Witness (Device.witnessArtifactPath device) (deviceIdentities device)

-- | The production Store admission is opaque and has already read the
-- addressed checkpoint. Serving recomputes the value rather than accepting a
-- reported scalar; metric units and the six-field device witness stay bound
-- to that exact checkpoint. This is provenance, not scientific convergence.
observeAdmittedMetric
  :: Store.AdmittedCompletedCheckpoint
  -> Text
  -> Served.HeldOutExamples
  -> IO (Either AdmissionProblem ObservedMetric)
observeAdmittedMetric admitted name examples = do
  computed <- Served.recomputeAdmittedHeldOutMetric admitted examples
  pure $ do
    value <- mapLeft ProductionObservationRejected computed
    reported <- case [metric | (key, metric) <- Checkpoint.manifestMetrics manifest, key == name] of
      [metric] -> Right metric
      _ ->
        Left (ProductionObservationRejected "admitted checkpoint must carry exactly one requested metric")
    mapLeft
      ProductionObservationRejected
      (Served.assertServedMetricProvenance sha name reported examples value)
    let device = Store.admittedCompletedDeviceWitness admitted
        observation = ObservedMetric name value sha architecture device
    _ <- mapLeft ExecutionWitnessRejected (bindWitness device (observedWitness observation))
    pure observation
 where
  checkpoint = Store.admittedCompletedCheckpoint admitted
  manifest = Store.admittedCheckpointManifest checkpoint
  sha = Store.admittedCheckpointManifestSha checkpoint
  architecture = Checkpoint.architectureName (Checkpoint.manifestArchitecture manifest)

-- | Qualification retains its physical checkpoint origin, not just a number.
data Qualification = Qualification !Double !Text
  deriving stock (Eq, Show)

qualificationMetric :: Qualification -> Double
qualificationMetric (Qualification value _) = value

qualificationCheckpointSha :: Qualification -> Text
qualificationCheckpointSha (Qualification _ sha) = sha

validateRow :: RowEvidence -> Either AdmissionProblem (Text, Double)
validateRow evidence = case rowMetric evidence of
  Declared _ -> Left DeclaredNotMeasured
  Measured name value witness
    | Text.null (Text.strip name) -> Left EmptyMetricName
    | isNaN value || isInfinite value -> Left NonFiniteMetric
    | witness /= metricDigest name value -> Left (FabricatedMeasurement name)
    | otherwise -> case rowArchitecture evidence of
        MlpApproximation label | rowClaimsReal evidence -> Left (ApproximationClaimsReal label)
        _ -> Right (name, value)

-- | Raw report admission always refuses authority. In particular, computing
-- a correct hash of a scripted value does not make it an observation.
admitRow :: RowEvidence -> Either AdmissionProblem Qualification
admitRow evidence = validateRow evidence >> Left MissingProductionObservation

-- | Admit only against an independently produced observation, the exact
-- requested checkpoint and every physical device-witness field. A report
-- cannot rename or transplant a valid measurement to another artifact.
admitObservedRow
  :: ObservedMetric
  -> Text
  -> Witness
  -> RowEvidence
  -> Either AdmissionProblem Qualification
admitObservedRow observation@(ObservedMetric _ _ _ _ device) expectedCheckpoint witness evidence = do
  (name, value) <- validateRow evidence
  if expectedCheckpoint /= observedCheckpointSha observation
    then Left (CheckpointSubstituted expectedCheckpoint)
    else Right ()
  _ <- mapLeft ExecutionWitnessRejected (bindWitness device witness)
  if name /= observedMetricName observation || value /= observedMetricValue observation
    then Left (MeasurementSubstituted name)
    else Right ()
  let label = case rowArchitecture evidence of
        RealArchitecture actual -> actual
        MlpApproximation actual -> actual
  if label /= observedArchitecture observation
    then Left (ArchitectureSubstituted label)
    else Right (Qualification (observedMetricValue observation) (observedCheckpointSha observation))

-- | A deliberately forgeable wire report. Its coordinate is the canonical
-- physical artifact path; its six fields are the production device witness's
-- substrate, backend, kernel hash, artifact path, artifact hash and executed
-- identity. Equality/shape alone never mints qualification.
data Witness = Witness
  { witnessCoordinate :: !Text
  , witnessIdentities :: ![Text]
  }
  deriving stock (Eq, Show)

data WitnessProblem
  = MalformedCoordinate Text
  | WrongIdentityCount Int
  | CoordinateSubstituted Text
  | WitnessIdentitySubstituted Int
  deriving stock (Eq, Show)

deviceIdentities :: Device.DeviceExecutionWitness -> [Text]
deviceIdentities witness =
  [ renderSubstrate (Device.witnessSubstrate witness)
  , Device.witnessBackend witness
  , Device.witnessKernelHash witness
  , Device.witnessArtifactPath witness
  , Device.witnessArtifactSha256 witness
  , Device.witnessExecutedIdentity witness
  ]

bindWitness :: Device.DeviceExecutionWitness -> Witness -> Either WitnessProblem Witness
bindWitness expected witness
  | not (canonical (witnessCoordinate witness)) =
      Left (MalformedCoordinate (witnessCoordinate witness))
  | length identities /= 6 = Left (WrongIdentityCount (length identities))
  | witnessCoordinate witness /= Device.witnessArtifactPath expected =
      Left (CoordinateSubstituted (witnessCoordinate witness))
  | (index, _, _) : _ <-
      [ (index, actual, wanted)
      | (index, (actual, wanted)) <- zip [0 ..] (zip identities (deviceIdentities expected))
      , actual /= wanted
      ] =
      Left (WitnessIdentitySubstituted index)
  | otherwise = Right witness
 where
  identities = witnessIdentities witness
  canonical coordinate =
    let path = Text.unpack coordinate
     in not (Text.null coordinate)
          && not (Text.any isControl coordinate)
          && isAbsolute path
          && normalise path == path
          && all (`notElem` [".", ".."]) (splitDirectories path)
