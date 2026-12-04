{-# LANGUAGE OverloadedStrings #-}

-- | Sprint 13.8 — real continuous-action actor-critic training loop that
-- closes the off-policy continuous-control half of the 14-algorithm
-- catalog: DDPG, TD3, SAC, CrossQ, and TQC. All five share one
-- actor-critic + replay loop on the pure-Haskell differentiable MLP seam
-- in "JitML.Numerics.Mlp" and the continuous 'JitML.RL.Simulator'
-- Pendulum-v1 environment; the variant selects the per-algorithm
-- differences:
--
--   * 'VariantDDPG' — single critic, target nets, deterministic-policy
--     gradient (Lillicrap et al. 2016).
--   * 'VariantTD3' — twin critics + clipped-double-Q target + target-
--     policy smoothing + delayed actor updates (Fujimoto et al. 2018).
--   * 'VariantSAC' — twin critics + entropy-regularised soft Bellman
--     target (Haarnoja et al. 2018).
--   * 'VariantCrossQ' — twin critics, /no/ target networks, batch-
--     normalised online Q target (Bhatt et al. 2024).
--   * 'VariantTQC' — twin critics treated as a pooled quantile mixture
--     with top-atom truncation (Kuznetsov et al. 2020).
--
-- The per-variant Bellman target is routed through the canonical
-- @*Loss@ module for that algorithm, so the math is the published one;
-- this module supplies the network seam + replay + optimisation loop the
-- losses plug into.
--
-- The actor's deterministic-policy gradient @dQ/da@ comes from
-- 'JitML.Numerics.Mlp.mlpInputGradient' (the action-slice of the
-- critic's input gradient). The SAC/CrossQ/TQC entropy term uses a
-- fixed-std Gaussian-policy log-prob; a learned-std squashed-Gaussian
-- head is a follow-on refinement that does not change the loop shape.
--
-- Same-substrate / same-seed runs are bit-deterministic (seeded
-- 'StdGen', pure-Haskell chain-rule backprop).
module JitML.RL.Algorithms.ContinuousTrainer
  ( ContinuousVariant (..)
  , ContinuousTrainConfig (..)
  , defaultContinuousTrainConfig
  , productContinuousHiddenUnits
  , ContinuousTrainResult (..)
  , ContinuousIterationStat (..)
  , ContTransition (..)
  , initialContinuousActor
  , sacTemperatureUpdate
  , trainContinuousOnPendulum
  , trainContinuousOnPendulumCuda
  , trainContinuousOnPendulumOneDnn
  , trainContinuousOnPendulumMetal
  , trainContinuousOnDevice
  , trainContinuousOnDeviceWithEnvironment
  , evaluateContinuousPolicyWithEnvironment
  , continuousEvaluationContract
  , evaluateContinuousPolicyOnDeviceWithEnvironment
  , ContinuousTrainObservation
  , refineContinuousTrainObservation
  , trainContinuousOnPendulumRaw
  , trainContinuousOnDeviceWithEnvironmentRaw
  , PreparedContinuousCold
  , PreparedContinuous
  , ContinuousPreparedSnapshot
  , ContinuousPreparationStage (..)
  , prepareContinuousOnPendulum
  , prepareContinuousWithEnvironment
  , prepareContinuousOnDeviceWithEnvironment
  , preparedContinuousColdSnapshot
  , preparedContinuousSnapshot
  , continuePreparedContinuousInitialization
  , continuePreparedContinuousRaw
  , continuousPreparedStage
  , continuousPreparedConfig
  , continuousPreparedColdActor
  , continuousPreparedActor
  , continuousPreparedCriticA
  , continuousPreparedCriticB
  , continuousPreparedTargetActor
  , continuousPreparedTargetCriticA
  , continuousPreparedTargetCriticB
  , continuousPreparedLogAlpha
  , continuousPreparedActorAdam
  , continuousPreparedCriticAAdam
  , continuousPreparedCriticBAdam
  , continuousPreparedWarmAdam
  , continuousPreparedGenerator
  , continuousPreparedReplay
  , continuousPreparedStep
  , continuousPreparedState
  , continuousPreparedEpisodeLength
  , continuousPreparedEpisodeReturn
  , continuousPreparedRecentReturns
  , continuousPreparedStatistics
  , continuousPreparedEnvironmentName
  , continuousPreparedObservation
  , continuousPreparedCountEntries
  , continuousPreparedWarmUpdateCount
  , continuousPreparedLogStd
  , squashedLogProb
  , sacActorTerms
  , policyNoise
  )
where

import Control.Exception (evaluate)
import Control.Monad (when)
import Control.Monad.Except (ExceptT (..), runExceptT)
import Data.List qualified
import Data.Text (Text)
import Data.Text qualified as Text
import Data.Vector qualified as VB
import Data.Vector.Unboxed (Vector)
import Data.Vector.Unboxed qualified as VU
import System.Random qualified as Random

import JitML.Env.Env (Env)
import JitML.Execution.SingleUse qualified as SingleUse
import JitML.Numerics.Mlp
  ( AdamConfig (..)
  , AdamState (..)
  , MlpForward (..)
  , MlpGradient (..)
  , MlpParams (..)
  , MlpShape (..)
  , adamInit
  , adamStep
  , defaultAdamConfig
  , mlpBackward
  , mlpForward
  , mlpInit
  , mlpInputGradient
  )
import JitML.Numerics.MlpCuda (cudaMlpDevice)
import JitML.Numerics.MlpDevice (MlpDevice (..))
import JitML.Numerics.MlpMetal (metalMlpDevice)
import JitML.Numerics.MlpOneDnn (oneDnnMlpDevice)
import JitML.RL.Algorithms.Common qualified as Common
import JitML.RL.Algorithms.CrossQLoss (crossQTarget)
import JitML.RL.Algorithms.DdpgLoss (ddpgCriticTarget)
import JitML.RL.Algorithms.SacLoss (sacCriticTarget, sacTemperatureLoss)
import JitML.RL.Algorithms.Td3Loss (td3ClippedDoubleTarget, td3SmoothTargetActions)
import JitML.RL.Algorithms.TqcLoss (tqcTarget)
import JitML.RL.CountExploration qualified as CountExploration
import JitML.RL.Simulator
  ( ContinuousEnvironment (..)
  , ContinuousSimStep (..)
  , PendulumState
  , SomeContinuousEnvironment (..)
  , pendulumEnvironment
  )

-- | The five continuous-control off-policy algorithms.
data ContinuousVariant
  = VariantDDPG
  | VariantTD3
  | VariantSAC
  | VariantCrossQ
  | VariantTQC
  deriving stock (Eq, Show)

data ContinuousTrainConfig = ContinuousTrainConfig
  { ctVariant :: !ContinuousVariant
  , ctSeed :: !Int
  , ctHidden :: !Int
  , ctNumSteps :: !Int
  , ctReplayCapacity :: !Int
  , ctBatchSize :: !Int
  , ctActorLr :: !Double
  , ctCriticLr :: !Double
  , ctGamma :: !Double
  , ctTau :: !Double
  , ctPolicyDelay :: !Int
  , ctExplNoise :: !Double
  , ctTargetNoise :: !Double
  , ctNoiseClip :: !Double
  , ctSacAlpha :: !Double
  , ctAlphaLr :: !Double
  , ctTargetEntropy :: !Double
  , ctPolicyStd :: !Double
  , ctTqcDropPerCritic :: !Int
  , ctStartSteps :: !Int
  , ctTrainStart :: !Int
  , ctMaxEpisodeSteps :: !Int
  , ctObsSize :: !Int
  , ctActionLow :: !Double
  , ctActionHigh :: !Double
  , ctStatInterval :: !Int
  , ctEnvName :: !Text
  -- ^ Environment name, used to key the count-based exploration binning.
  , ctCountBeta :: !Double
  -- ^ Count-based intrinsic-exploration scale (@0@ disables). Only pendulum has
  --   a defined binning, so it is a no-op elsewhere regardless.
  }
  deriving stock (Eq, Show)

productContinuousHiddenUnits :: Int
productContinuousHiddenUnits = 256

defaultContinuousTrainConfig :: ContinuousVariant -> ContinuousTrainConfig
defaultContinuousTrainConfig variant =
  ContinuousTrainConfig
    { ctVariant = variant
    , ctSeed = 42
    , ctHidden = 64
    , ctNumSteps = 6000
    , ctReplayCapacity = 20000
    , ctBatchSize = 64
    , ctActorLr = 1.0e-3
    , ctCriticLr = 1.0e-3
    , ctGamma = 0.99 -- ~100-step effective horizon (was 0.98/~50) so the delayed lunar landing bonus and pendulum swing-up investment are credited
    , ctTau = 0.01
    , ctPolicyDelay = if variant `elem` [VariantTD3, VariantTQC] then 2 else 1
    , ctExplNoise = 0.3
    , ctTargetNoise = 0.2
    , ctNoiseClip = 0.5
    , ctSacAlpha = 0.2
    , ctAlphaLr = 5.0e-4
    , ctTargetEntropy = -1.0
    , ctPolicyStd = 0.3
    , ctTqcDropPerCritic = if variant == VariantTQC then 1 else 0
    , ctStartSteps = 500
    , ctTrainStart = 500
    , ctMaxEpisodeSteps = 200
    , ctObsSize = 3
    , ctActionLow = -2.0
    , ctActionHigh = 2.0
    , ctStatInterval = 1000
    , ctEnvName = ""
    , ctCountBeta = 0.0
    }

data ContTransition = ContTransition
  { contObs :: !(Vector Double)
  , contAction :: !Double
  , contReward :: !Double
  , contNextObs :: !(Vector Double)
  , contDone :: !Bool
  }
  deriving stock (Eq, Show)

data ContinuousIterationStat = ContinuousIterationStat
  { contIterStep :: !Int
  , contIterEpisodes :: !Int
  , contIterMeanReward :: !Double
  , contIterLastEpisodeReward :: !Double
  }
  deriving stock (Eq, Show)

data ContinuousTrainResult = ContinuousTrainResult
  { contResultStats :: ![ContinuousIterationStat]
  , contResultInitialActor :: !MlpParams
  , contResultFinalActor :: !MlpParams
  , contResultMeasuredCounters :: !Common.MeasuredTrainerCounters
  -- ^ Exact physical environment transitions and Adam applications executed
  -- against 'contResultFinalActor'. Critic and entropy-temperature updates are
  -- deliberately excluded because neither is part of the flattened
  -- learned-state tensor returned for evidence.
  , contResultConfig :: !ContinuousTrainConfig
  }
  deriving stock (Eq, Show)

-- | Uncensored numerical return; no producer/device/learning authority.
type ContinuousTrainObservation =
  Common.RawTrainerResult MlpParams ContinuousIterationStat ContinuousTrainConfig

refineContinuousTrainObservation :: ContinuousTrainObservation -> Either Text ContinuousTrainResult
refineContinuousTrainObservation observed = do
  counters <- Common.refineObservedTrainerCounters (Common.rawTrainerCounters observed)
  pure
    ContinuousTrainResult
      { contResultStats = Common.rawTrainerStats observed
      , contResultInitialActor = Common.rawTrainerInitialParams observed
      , contResultFinalActor = Common.rawTrainerFinalParams observed
      , contResultMeasuredCounters = counters
      , contResultConfig = Common.rawTrainerConfig observed
      }

-- | Actor + critic networks plus their (soft-updated) target copies.
data ACNets = ACNets
  { acActor :: !MlpParams
  , acCriticA :: !MlpParams
  , acCriticB :: !MlpParams
  , acTargetActor :: !MlpParams
  , acTargetCriticA :: !MlpParams
  , acTargetCriticB :: !MlpParams
  , acLogAlpha :: !Double
  , acLogStd :: !Double
  }

data ACOpt = ACOpt
  { acActorAdam :: !AdamState
  , acCriticAAdam :: !AdamState
  , acCriticBAdam :: !AdamState
  }

-- | Read-only initialization data. It is neither an origin capability nor a
-- durable/resumable checkpoint. The explicit cold-to-effective continuation
-- forces the actual completed warm fold; legacy wrappers preserve old laziness.
data ContinuousPreparationStage = ContinuousCold | ContinuousEffective
  deriving stock (Eq, Show)

data ContinuousPreparedSnapshot state = ContinuousPreparedSnapshot
  { internalContinuousStage :: ContinuousPreparationStage
  , internalContinuousConfig :: ContinuousTrainConfig
  , internalContinuousColdActor :: MlpParams
  , internalContinuousActor :: MlpParams
  , internalContinuousCriticA :: MlpParams
  , internalContinuousCriticB :: MlpParams
  , internalContinuousTargetActor :: Maybe MlpParams
  , internalContinuousTargetCriticA :: Maybe MlpParams
  , internalContinuousTargetCriticB :: Maybe MlpParams
  , internalContinuousLogAlpha :: Double
  , internalContinuousLogStd :: Double
  -- ^ Learned state-independent log-std of the squashed-Gaussian policy used by
  -- the entropy-regularised variants (SAC, CrossQ, TQC).
  , internalContinuousActorAdam :: AdamState
  , internalContinuousCriticAAdam :: AdamState
  , internalContinuousCriticBAdam :: AdamState
  , internalContinuousWarmAdam :: Maybe AdamState
  , internalContinuousGenerator :: Random.StdGen
  , internalContinuousReplay :: [ContTransition]
  , internalContinuousStep :: Int
  , internalContinuousState :: state
  , internalContinuousEpisodeLength :: Int
  , internalContinuousEpisodeReturn :: Double
  , internalContinuousRecentReturns :: [Double]
  , internalContinuousStatistics :: [ContinuousIterationStat]
  , internalContinuousEnvironmentName :: Text
  , internalContinuousObservation :: [Double]
  , internalContinuousCountEntries :: [((Int, Int), Int)]
  }
  deriving stock (Eq, Show)

data PreparedContinuousCold state
  = PreparedContinuousCold
      (ContinuousPreparedSnapshot state)
      SingleUse.SingleUse
      (Bool -> IO (PreparedContinuous state))

data PreparedContinuous state
  = PreparedContinuous
      (ContinuousPreparedSnapshot state)
      SingleUse.SingleUse
      (IO (Either Text ContinuousTrainObservation))

preparedContinuousColdSnapshot :: PreparedContinuousCold state -> ContinuousPreparedSnapshot state
preparedContinuousColdSnapshot (PreparedContinuousCold snapshot _ _) = snapshot

preparedContinuousSnapshot :: PreparedContinuous state -> ContinuousPreparedSnapshot state
preparedContinuousSnapshot (PreparedContinuous snapshot _ _) = snapshot

continuePreparedContinuousInitialization
  :: PreparedContinuousCold state -> IO (Either Text (PreparedContinuous state))
continuePreparedContinuousInitialization = continueContinuousInitialization True

continueContinuousInitialization
  :: Bool -> PreparedContinuousCold state -> IO (Either Text (PreparedContinuous state))
continueContinuousInitialization forceWarm (PreparedContinuousCold _ guard action) = do
  consumed <- SingleUse.tryConsumeSingleUse guard
  if consumed
    then Right <$> action forceWarm
    else pure (Left "prepared Continuous initialization has already been consumed")

continuePreparedContinuousRaw
  :: PreparedContinuous state -> IO (Either Text ContinuousTrainObservation)
continuePreparedContinuousRaw (PreparedContinuous _ guard action) = do
  consumed <- SingleUse.tryConsumeSingleUse guard
  if consumed
    then action
    else pure (Left "prepared Continuous continuation has already been consumed")

continuousPreparedStage :: ContinuousPreparedSnapshot state -> ContinuousPreparationStage
continuousPreparedStage = internalContinuousStage

continuousPreparedConfig :: ContinuousPreparedSnapshot state -> ContinuousTrainConfig
continuousPreparedConfig = internalContinuousConfig

continuousPreparedColdActor :: ContinuousPreparedSnapshot state -> MlpParams
continuousPreparedColdActor = internalContinuousColdActor

continuousPreparedActor :: ContinuousPreparedSnapshot state -> MlpParams
continuousPreparedActor = internalContinuousActor

continuousPreparedCriticA :: ContinuousPreparedSnapshot state -> MlpParams
continuousPreparedCriticA = internalContinuousCriticA

continuousPreparedCriticB :: ContinuousPreparedSnapshot state -> MlpParams
continuousPreparedCriticB = internalContinuousCriticB

continuousPreparedTargetActor :: ContinuousPreparedSnapshot state -> Maybe MlpParams
continuousPreparedTargetActor = internalContinuousTargetActor

continuousPreparedTargetCriticA :: ContinuousPreparedSnapshot state -> Maybe MlpParams
continuousPreparedTargetCriticA = internalContinuousTargetCriticA

continuousPreparedTargetCriticB :: ContinuousPreparedSnapshot state -> Maybe MlpParams
continuousPreparedTargetCriticB = internalContinuousTargetCriticB

continuousPreparedLogAlpha :: ContinuousPreparedSnapshot state -> Double
continuousPreparedLogAlpha = internalContinuousLogAlpha

continuousPreparedLogStd :: ContinuousPreparedSnapshot state -> Double
continuousPreparedLogStd = internalContinuousLogStd

continuousPreparedActorAdam :: ContinuousPreparedSnapshot state -> AdamState
continuousPreparedActorAdam = internalContinuousActorAdam

continuousPreparedCriticAAdam :: ContinuousPreparedSnapshot state -> AdamState
continuousPreparedCriticAAdam = internalContinuousCriticAAdam

continuousPreparedCriticBAdam :: ContinuousPreparedSnapshot state -> AdamState
continuousPreparedCriticBAdam = internalContinuousCriticBAdam

continuousPreparedWarmAdam :: ContinuousPreparedSnapshot state -> Maybe AdamState
continuousPreparedWarmAdam = internalContinuousWarmAdam

continuousPreparedGenerator :: ContinuousPreparedSnapshot state -> Random.StdGen
continuousPreparedGenerator = internalContinuousGenerator

continuousPreparedReplay :: ContinuousPreparedSnapshot state -> [ContTransition]
continuousPreparedReplay = internalContinuousReplay

continuousPreparedStep :: ContinuousPreparedSnapshot state -> Int
continuousPreparedStep = internalContinuousStep

continuousPreparedState :: ContinuousPreparedSnapshot state -> state
continuousPreparedState = internalContinuousState

continuousPreparedEpisodeLength :: ContinuousPreparedSnapshot state -> Int
continuousPreparedEpisodeLength = internalContinuousEpisodeLength

continuousPreparedEpisodeReturn :: ContinuousPreparedSnapshot state -> Double
continuousPreparedEpisodeReturn = internalContinuousEpisodeReturn

continuousPreparedRecentReturns :: ContinuousPreparedSnapshot state -> [Double]
continuousPreparedRecentReturns = internalContinuousRecentReturns

continuousPreparedStatistics :: ContinuousPreparedSnapshot state -> [ContinuousIterationStat]
continuousPreparedStatistics = internalContinuousStatistics

continuousPreparedEnvironmentName :: ContinuousPreparedSnapshot state -> Text
continuousPreparedEnvironmentName = internalContinuousEnvironmentName

continuousPreparedObservation :: ContinuousPreparedSnapshot state -> [Double]
continuousPreparedObservation = internalContinuousObservation

continuousPreparedCountEntries :: ContinuousPreparedSnapshot state -> [((Int, Int), Int)]
continuousPreparedCountEntries = internalContinuousCountEntries

-- | Actual warm optimizer count: zero on the cold actual warmAdam0, final
-- count on the effective stage. Nothing means no warm recipe applies. The
-- independent scheduled optimizer state remains fresh zero.
continuousPreparedWarmUpdateCount :: ContinuousPreparedSnapshot state -> Int
continuousPreparedWarmUpdateCount = maybe 0 adamStep_ . continuousPreparedWarmAdam

prepareContinuousOnPendulum :: ContinuousTrainConfig -> IO (PreparedContinuousCold PendulumState)
prepareContinuousOnPendulum = prepareContinuousWithEnvironment pendulumEnvironment

prepareContinuousWithEnvironment
  :: ContinuousEnvironment state -> ContinuousTrainConfig -> IO (PreparedContinuousCold state)
prepareContinuousWithEnvironment environment config =
  prepareContinuousWith environment config $ \actor0 countTable nets0 opt0 gen0 ->
    Right
      <$> loop
        actor0
        environment
        config
        countTable
        (\nets opt batch doActor -> pure (updateStep config nets opt batch doActor))
        nets0
        opt0
        gen0
        []
        0
        (cEnvInitial environment)
        0
        0.0
        []
        []

prepareContinuousOnDeviceWithEnvironment
  :: MlpDevice
  -> ContinuousEnvironment state
  -> ContinuousTrainConfig
  -> IO (PreparedContinuousCold state)
prepareContinuousOnDeviceWithEnvironment device environment config =
  prepareContinuousWith environment config $ \actor0 countTable nets0 opt0 gen0 ->
    loopEither
      actor0
      environment
      config
      countTable
      (updateStepDevice device config)
      nets0
      opt0
      gen0
      []
      0
      (cEnvInitial environment)
      0
      0.0
      []
      []

prepareContinuousWith
  :: ContinuousEnvironment state
  -> ContinuousTrainConfig
  -> ( MlpParams
       -> CountExploration.CountTable
       -> ACNets
       -> ACOpt
       -> Random.StdGen
       -> IO (Either Text ContinuousTrainObservation)
     )
  -> IO (PreparedContinuousCold state)
prepareContinuousWith environment config run = do
  let actorShape = continuousActorShape config
      criticShape = MlpShape {mlpInputs = ctObsSize config + 1, mlpHidden = ctHidden config, mlpOutputs = 1}
      coldActor = mlpInit actorShape (ctSeed config)
      criticA0 = mlpInit criticShape (ctSeed config + 101)
      criticB0 = mlpInit criticShape (ctSeed config + 202)
      opt0 = ACOpt (adamInit actorShape) (adamInit criticShape) (adamInit criticShape)
      gen0 = Random.mkStdGen (ctSeed config + 1)
      warmAdam0 = Nothing :: Maybe AdamState
      initialLogStd = log (max 1.0e-3 (ctPolicyStd config))
      snapshot initialCountEntries stage actor warm targets =
        ContinuousPreparedSnapshot
          stage
          config
          coldActor
          actor
          criticA0
          criticB0
          (fmap acTargetActor targets)
          (fmap acTargetCriticA targets)
          (fmap acTargetCriticB targets)
          (log (max 1.0e-6 (ctSacAlpha config)))
          initialLogStd
          (acActorAdam opt0)
          (acCriticAAdam opt0)
          (acCriticBAdam opt0)
          warm
          gen0
          []
          0
          (cEnvInitial environment)
          0
          0.0
          []
          []
          (cEnvName environment)
          (cEnvObservation environment (cEnvInitial environment))
          initialCountEntries
  -- This allocation retains its original position before any loop demand of
  -- the lazy numeric initializers. No device callback/probe/witness runs here.
  countTable <- CountExploration.newCountTable
  initialCountEntries <- CountExploration.countTableEntries countTable
  coldGuard <- SingleUse.newSingleUse
  let initialize forceWarm = do
        let actor0 = coldActor
            warmAdam = Nothing :: Maybe AdamState
            nets0 =
              ACNets
                actor0
                criticA0
                criticB0
                actor0
                criticA0
                criticB0
                (log (max 1.0e-6 (ctSacAlpha config)))
                initialLogStd
        -- Explicit users get a completed pure preparation boundary. The old
        -- wrappers use False and retain their original demand/error timing.
        when forceWarm (evaluate (forceContinuousInitialization actor0 warmAdam))
        effectiveGuard <- SingleUse.newSingleUse
        pure
          ( PreparedContinuous
              (snapshot initialCountEntries ContinuousEffective actor0 warmAdam (Just nets0))
              effectiveGuard
              (run actor0 countTable nets0 opt0 gen0)
          )
  pure
    ( PreparedContinuousCold
        (snapshot initialCountEntries ContinuousCold coldActor warmAdam0 Nothing)
        coldGuard
        initialize
    )

forceContinuousInitialization :: MlpParams -> Maybe AdamState -> ()
forceContinuousInitialization actor warm =
  forceParams actor `seq` maybe () forceAdam warm
 where
  forceVector = VU.foldl' (\() value -> value `seq` ()) ()
  forceParams params =
    forceVector (paramW1 params) `seq`
      forceVector (paramB1 params) `seq`
        forceVector (paramW2 params) `seq`
          forceVector (paramB2 params)
  forceGradient gradient =
    forceVector (gradW1 gradient) `seq`
      forceVector (gradB1 gradient) `seq`
        forceVector (gradW2 gradient) `seq`
          forceVector (gradB2 gradient)
  forceAdam adam = adamStep_ adam `seq` forceGradient (adamM adam) `seq` forceGradient (adamV adam)

usesTargetNets :: ContinuousVariant -> Bool
-- CrossQ's real stabilizer is BatchRenorm on the critic activations, which the
-- MLP seam does not implement; without it, target-network-free TD bootstraps off
-- a moving online target and diverges (CrossQ/lunar = -0.14). Until BatchRenorm
-- lands, give CrossQ a target network as a pragmatic stabilizer (makes it
-- SAC-like). See NOTE in the module contract.
usesTargetNets _ = True

usesTargetSmoothing :: ContinuousVariant -> Bool
usesTargetSmoothing v = v `elem` [VariantTD3, VariantSAC, VariantTQC]

trainContinuousOnPendulum :: ContinuousTrainConfig -> IO ContinuousTrainResult
trainContinuousOnPendulum =
  trainContinuousInEnvironment pendulumEnvironment

trainContinuousInEnvironment
  :: ContinuousEnvironment state -> ContinuousTrainConfig -> IO ContinuousTrainResult
trainContinuousInEnvironment environment config = do
  observed <- trainContinuousInEnvironmentRaw environment config
  either (fail . Text.unpack) pure (refineContinuousTrainObservation observed)

trainContinuousInEnvironmentRaw
  :: ContinuousEnvironment state -> ContinuousTrainConfig -> IO ContinuousTrainObservation
trainContinuousInEnvironmentRaw environment config = do
  prepared <- prepareContinuousWithEnvironment environment config
  initialized <- continueContinuousInitialization False prepared
  case initialized of
    Left err -> fail (Text.unpack err)
    Right effective -> do
      result <- continuePreparedContinuousRaw effective
      either (fail . Text.unpack) pure result

loop
  :: MlpParams
  -> ContinuousEnvironment state
  -> ContinuousTrainConfig
  -> CountExploration.CountTable
  -> (ACNets -> ACOpt -> [ContTransition] -> Bool -> IO (ACNets, ACOpt))
  -- ^ minibatch update: nets → opt → batch → doActor → (nets', opt')
  -> ACNets
  -> ACOpt
  -> Random.StdGen
  -> [ContTransition]
  -> Int
  -> state
  -> Int
  -> Double
  -> [Double]
  -> [ContinuousIterationStat]
  -> IO ContinuousTrainObservation
loop initialSnapshot environment config countTable update nets opt gen buffer step state episodeLen episodeReturn episodes stats = do
  result <-
    loopEither
      initialSnapshot
      environment
      config
      countTable
      (\ns op batch doActor -> Right <$> update ns op batch doActor)
      nets
      opt
      gen
      buffer
      step
      state
      episodeLen
      episodeReturn
      episodes
      stats
  either (fail . Text.unpack) pure result

loopEither
  :: MlpParams
  -> ContinuousEnvironment state
  -> ContinuousTrainConfig
  -> CountExploration.CountTable
  -> (ACNets -> ACOpt -> [ContTransition] -> Bool -> IO (Either Text (ACNets, ACOpt)))
  -- ^ minibatch update: nets → opt → batch → doActor → either fault or (nets', opt')
  -> ACNets
  -> ACOpt
  -> Random.StdGen
  -> [ContTransition]
  -> Int
  -> state
  -> Int
  -> Double
  -> [Double]
  -> [ContinuousIterationStat]
  -> IO (Either Text ContinuousTrainObservation)
loopEither initialSnapshot environment config countTable update nets opt gen buffer step state episodeLen episodeReturn episodes stats
  | step >= ctNumSteps config =
      pure $ do
        measuredCounters <-
          Common.mkObservedTrainerCounters
            (toInteger step)
            (toInteger (adamStep_ (acActorAdam opt)))
        Right
          Common.RawTrainerResult
            { Common.rawTrainerInitialParams = initialSnapshot
            , Common.rawTrainerFinalParams = acActor nets
            , Common.rawTrainerStats = reverse stats
            , Common.rawTrainerCounters = measuredCounters
            , Common.rawTrainerConfig = config
            }
  | otherwise = do
      let obs = obsVector environment state
          -- Action selection: random during warmup, else actor + Gaussian noise.
          (rawNoise, gen1) = gaussian gen
          (rawUniform, gen2) = Random.uniformR (ctActionLow config, ctActionHigh config) gen1
          baseAction = actorAction config (acActor nets) obs
          noisy
            | variantUsesEntropy (ctVariant config) =
                -- Squashed-Gaussian policy sample: a = high * tanh(mu + sigma * eps).
                clampAction
                  config
                  (squash config (rawActorOutput (acActor nets) obs + exp (acLogStd nets) * rawNoise))
            | otherwise =
                clampAction config (baseAction + ctExplNoise config * rawNoise)
          action =
            if step < ctStartSteps config
              then rawUniform
              else noisy
          stepResult = cEnvStep environment state action
          -- True environment termination only stops Bellman bootstrapping. A
          -- time-limit truncation resets the episode but is NOT a terminal
          -- state; storing it as `contDone` (as before) zeroed the gamma*Q
          -- bootstrap on every horizon-capped step — and Pendulum never
          -- self-terminates, so every 200-step episode was wrongly terminal,
          -- biasing the critic. Store true termination; reset on `terminal`.
          envDone = cStepDone stepResult
          timeLimit = episodeLen + 1 >= ctMaxEpisodeSteps config
          terminal = envDone || timeLimit
          nextObs = obsVector environment (cStepState stepResult)
      -- Count-based novelty bonus for the successor state (stored in the replay
      -- reward only; the episode return below uses the raw reward). No-op unless
      -- ctCountBeta > 0 and the env has a binning (pendulum).
      countBonus <-
        CountExploration.countExplorationBonus countTable (ctCountBeta config) (ctEnvName config) nextObs
      let transition =
            ContTransition
              { contObs = obs
              , contAction = action
              , contReward = cStepReward stepResult + countBonus
              , contNextObs = nextObs
              , contDone = envDone
              }
          newBuffer = take (ctReplayCapacity config) (transition : buffer)
          nextReturn = episodeReturn + cStepReward stepResult
          (nextState, nextLen, finalReturn, newEpisodes) =
            if terminal
              then (cEnvInitial environment, 0, 0.0, nextReturn : episodes)
              else (cStepState stepResult, episodeLen + 1, nextReturn, episodes)
      updateResult <-
        if step + 1 >= ctTrainStart config && length newBuffer >= ctBatchSize config
          then do
            let (batch, genB) = sampleBatch (ctBatchSize config) newBuffer gen2
                doActor = (step + 1) `mod` ctPolicyDelay config == 0
            fmap (\(netsU, optU) -> (netsU, optU, genB)) <$> update nets opt batch doActor
          else pure (Right (nets, opt, gen2))
      case updateResult of
        Left err -> pure (Left err)
        Right (netsNext, optNext, gen3) -> do
          let statsNext =
                if (step + 1) `mod` ctStatInterval config == 0
                  then
                    let recent = take 20 newEpisodes
                        meanR =
                          if null recent
                            then 0.0
                            else sum recent / fromIntegral (length recent)
                        lastR = case newEpisodes of
                          (r : _) -> r
                          [] -> 0.0
                     in ContinuousIterationStat
                          { contIterStep = step + 1
                          , contIterEpisodes = length newEpisodes
                          , contIterMeanReward = meanR
                          , contIterLastEpisodeReward = lastR
                          }
                          : stats
                  else stats
          loopEither
            initialSnapshot
            environment
            config
            countTable
            update
            netsNext
            optNext
            gen3
            newBuffer
            (step + 1)
            nextState
            nextLen
            finalReturn
            newEpisodes
            statsNext

-- | One gradient update: critic(s) against the variant's Bellman target,
-- then (optionally) the actor via the deterministic-policy gradient.
updateStep
  :: ContinuousTrainConfig
  -> ACNets
  -> ACOpt
  -> [ContTransition]
  -> Bool
  -> (ACNets, ACOpt)
updateStep config nets opt batch doActor =
  let variant = ctVariant config
      -- Per-transition Bellman targets (shared with the CUDA path).
      salt = fromIntegral (adamStep_ (acCriticAAdam opt)) :: Double
      targets = bellmanTargets config salt nets batch
      -- Critic gradient step for one critic param block.
      updateCritic params adam =
        let adamCfg = defaultAdamConfig {adamLearningRate = ctCriticLr config}
            stepC (p, a) (trans, target) =
              let inp = criticInput (contObs trans) (contAction trans)
                  fwd = mlpForward p inp
                  q = VU.head (forwardOutput fwd)
                  residual = q - target
                  grad = mlpBackward p fwd (VU.singleton residual)
               in adamStep adamCfg a p grad
         in Data.List.foldl' stepC (params, adam) (zip batch targets)
      (criticANext, criticAAdamNext) = updateCritic (acCriticA nets) (acCriticAAdam opt)
      (criticBNext, criticBAdamNext) =
        if variant == VariantDDPG
          then (acCriticB nets, acCriticBAdam opt)
          else updateCritic (acCriticB nets) (acCriticBAdam opt)
      -- Actor update via deterministic-policy gradient through criticA.
      (detActorNext, detActorAdamNext) =
        if doActor
          then
            let adamCfg = defaultAdamConfig {adamLearningRate = ctActorLr config}
                stepA (p, a) trans =
                  let obs = contObs trans
                      fwd = mlpForward p obs
                      raw = VU.head (forwardOutput fwd)
                      action = squash config raw
                      -- dQ/da: action-slice of the critic input gradient.
                      cInp = criticInput obs action
                      cFwd = mlpForward criticANext cInp
                      dQdInput = mlpInputGradient criticANext cFwd (VU.singleton 1.0)
                      dQdAction = dQdInput VU.! ctObsSize config
                      -- action = high * tanh(raw); da/draw = high * (1 - tanh^2).
                      dActionDRaw =
                        ctActionHigh config * (1.0 - tanhRaw raw * tanhRaw raw)
                      -- Maximise Q => minimise -Q. SAC-family rows add the
                      -- entropy-temperature actor term.
                      dLdRaw =
                        negate (dQdAction * dActionDRaw)
                          + entropyActorGradient config (acLogAlpha nets) raw
                      grad = mlpBackward p fwd (VU.singleton dLdRaw)
                   in adamStep adamCfg a p grad
             in Data.List.foldl' stepA (acActor nets, acActorAdam opt) batch
          else (acActor nets, acActorAdam opt)
      (actorNext, actorAdamNext, logStdNext)
        | variantUsesEntropy variant && doActor =
            entropyActorUpdateHost
              config
              (exp (acLogAlpha nets))
              (acLogStd nets)
              salt
              criticANext
              criticBNext
              (acActor nets)
              (acActorAdam opt)
              batch
        | variantUsesEntropy variant = (acActor nets, acActorAdam opt, acLogStd nets)
        | otherwise = (detActorNext, detActorAdamNext, acLogStd nets)
      logAlphaNext =
        if variantUsesEntropy variant
          then
            sacTemperatureUpdate
              config
              (acLogAlpha nets)
              (entropyBatchLogProbs config logStdNext salt actorNext batch)
          else acLogAlpha nets
      -- Soft target updates (skipped for CrossQ).
      tau = ctTau config
      (tActor, tCriticA, tCriticB)
        | usesTargetNets variant && doActor =
            ( softUpdate tau actorNext (acTargetActor nets)
            , softUpdate tau criticANext (acTargetCriticA nets)
            , softUpdate tau criticBNext (acTargetCriticB nets)
            )
        | usesTargetNets variant =
            ( acTargetActor nets
            , softUpdate tau criticANext (acTargetCriticA nets)
            , softUpdate tau criticBNext (acTargetCriticB nets)
            )
        | otherwise = (acTargetActor nets, acTargetCriticA nets, acTargetCriticB nets)
   in ( ACNets
          { acActor = actorNext
          , acCriticA = criticANext
          , acCriticB = criticBNext
          , acTargetActor = tActor
          , acTargetCriticA = tCriticA
          , acTargetCriticB = tCriticB
          , acLogAlpha = logAlphaNext
          , acLogStd = logStdNext
          }
      , ACOpt
          { acActorAdam = actorAdamNext
          , acCriticAAdam = criticAAdamNext
          , acCriticBAdam = criticBAdamNext
          }
      )

-- | Per-transition Bellman target for the critic loss. Computed from the
-- (target) actor + (target) critics with the variant-specific target
-- formula (DDPG / TD3 / SAC / CrossQ / TQC). Factored out of 'updateStep'
-- so the pure CPU path and the batched device path ('updateStepDevice') share
-- the identical target math.
bellmanTargets :: ContinuousTrainConfig -> Double -> ACNets -> [ContTransition] -> [Double]
bellmanTargets config salt nets = fmap (bellmanTarget config salt nets)

bellmanTarget
  :: ContinuousTrainConfig -> Double -> ACNets -> ContTransition -> Double
bellmanTarget config salt nets trans
  | variantUsesEntropy (ctVariant config) = entropyBellmanTarget config salt nets trans
  | otherwise = deterministicBellmanTarget config nets trans

-- | Soft Bellman target of the entropy-regularised variants: the next action is
-- a fresh sample of the CURRENT squashed-Gaussian policy and the target carries
-- its true tanh-corrected log-probability (Haarnoja et al. 2018).
entropyBellmanTarget
  :: ContinuousTrainConfig -> Double -> ACNets -> ContTransition -> Double
entropyBellmanTarget config salt nets trans =
  let variant = ctVariant config
      gamma = ctGamma config
      nObs = contNextObs trans
      r = contReward trans
      d = contDone trans
      eps = policyNoise (salt + 0.5) nObs (contReward trans)
      mu = rawActorOutput (acActor nets) nObs
      u = mu + exp (acLogStd nets) * eps
      a = squash config u
      logPi = squashedLogProb config (acLogStd nets) eps u
      q1' = criticQ (acTargetCriticA nets) nObs a
      q2' = criticQ (acTargetCriticB nets) nObs a
      alpha = exp (acLogAlpha nets)
   in case variant of
        VariantCrossQ -> firstOr r (crossQTarget gamma alpha [r] [d] [min q1' q2'] [logPi])
        VariantTQC ->
          let atoms =
                tqcTarget
                  gamma
                  (ctTqcDropPerCritic config)
                  r
                  d
                  (tqcCriticAtoms config logPi q1' q2')
                  (alpha * logPi)
           in if null atoms then r else sum atoms / fromIntegral (length atoms)
        _ -> firstOr r (sacCriticTarget gamma alpha [r] [d] [q1'] [q2'] [logPi])

deterministicBellmanTarget
  :: ContinuousTrainConfig -> ACNets -> ContTransition -> Double
deterministicBellmanTarget config nets trans =
  let variant = ctVariant config
      gamma = ctGamma config
      nObs = contNextObs trans
      r = contReward trans
      d = contDone trans
      targetActorParams =
        if usesTargetNets variant then acTargetActor nets else acActor nets
      rawTargetAction = actorAction config targetActorParams nObs
      smoothedAction =
        if usesTargetSmoothing variant
          then
            firstOr
              rawTargetAction
              ( td3SmoothTargetActions
                  (ctNoiseClip config)
                  (ctActionLow config)
                  (ctActionHigh config)
                  [rawTargetAction]
                  [ctTargetNoise config * smoothingNoise trans]
              )
          else rawTargetAction
      (tcA, tcB) =
        if usesTargetNets variant
          then (acTargetCriticA nets, acTargetCriticB nets)
          else (acCriticA nets, acCriticB nets)
      q1' = criticQ tcA nObs smoothedAction
      q2' = criticQ tcB nObs smoothedAction
      logProb' = gaussianLogProb (ctPolicyStd config) smoothedAction rawTargetAction
      alpha = exp (acLogAlpha nets)
   in case variant of
        VariantDDPG ->
          firstOr r (ddpgCriticTarget gamma [r] [d] [q1'])
        VariantTD3 ->
          firstOr r (td3ClippedDoubleTarget gamma [r] [d] [q1'] [q2'])
        VariantSAC ->
          firstOr r (sacCriticTarget gamma alpha [r] [d] [q1'] [q2'] [logProb'])
        VariantCrossQ ->
          -- CrossQ's contribution is BatchNorm on the critic's internal
          -- activations, NOT standardizing the scalar TD target — z-scoring the
          -- bootstrap (as before) stripped all value scale so the critic
          -- regressed to ~r and the actor gradient was noise. Use the raw min of
          -- the online critics (CrossQ uses no target nets), like SAC.
          firstOr r (crossQTarget gamma alpha [r] [d] [min q1' q2'] [logProb'])
        VariantTQC ->
          let atoms =
                tqcTarget
                  gamma
                  (ctTqcDropPerCritic config)
                  r
                  d
                  (tqcCriticAtoms config logProb' q1' q2')
                  (alpha * logProb')
           in if null atoms then r else sum atoms / fromIntegral (length atoms)

tqcCriticAtoms :: ContinuousTrainConfig -> Double -> Double -> Double -> [[Double]]
tqcCriticAtoms config logProb q1 q2 =
  let spread = max 1.0e-3 (ctPolicyStd config * (1.0 + abs logProb))
   in [[q1 - spread, q1, q1 + spread], [q2 - spread, q2, q2 + spread]]

variantUsesEntropy :: ContinuousVariant -> Bool
variantUsesEntropy v =
  v `elem` [VariantSAC, VariantCrossQ, VariantTQC]

-- | Raw (pre-squash) actor output: the policy mean @mu(s)@.
rawActorOutput :: MlpParams -> Vector Double -> Double
rawActorOutput params obs = VU.head (forwardOutput (mlpForward params obs))

-- | Deterministic standard-normal noise from a salted observation hash. The
-- batch update stays a pure function of @(nets, opt, batch)@; the salt (the
-- critic optimiser's update count) makes the draw differ on every update.
policyNoise :: Double -> Vector Double -> Double -> Double
policyNoise salt obs extra =
  let s = VU.sum obs + extra + salt * 0.7548776662466927
      fract x = x - fromIntegral (floor x :: Int)
      u1 = max 1.0e-6 (fract (abs (sin (s * 12.9898) * 43758.5453)))
      u2 = fract (abs (sin (s * 78.233 + 1.0) * 12345.6789))
   in sqrt (negate 2.0 * log u1) * cos (2.0 * pi * u2)

-- | Reparameterisation noise for the actor update / temperature statistics of
-- one replay transition.
actorEps :: Double -> ContTransition -> Double
actorEps salt trans = policyNoise (salt + 0.25) (contObs trans) (contAction trans)

-- | Log-probability of @a = high * tanh u@ for @u ~ N(mu, sigma^2)@, with the
-- change-of-variables correction for the tanh squash and the action scale.
squashedLogProb :: ContinuousTrainConfig -> Double -> Double -> Double -> Double
squashedLogProb config logStd eps u =
  let t = tanhRaw u
      jacobian = max 1.0e-6 (ctActionHigh config * (1.0 - t * t))
   in (-0.5) * eps * eps - logStd - 0.5 * log (2.0 * pi) - log jacobian

-- | Log-std is clamped to the standard SAC range.
clampLogStd :: Double -> Double
clampLogStd = max (-5.0) . min 2.0

-- | Reparameterised actor-loss gradients for one sample, loss
-- @alpha * log_pi(a|s) - min Q(s, a)@ with @a = high * tanh(mu + sigma * eps)@:
-- returns @(dL/dmu, dL/dlogsigma)@.
sacActorTerms
  :: ContinuousTrainConfig -> Double -> Double -> Double -> Double -> Double -> (Double, Double)
sacActorTerms config logStd alpha eps dQda raw =
  let sigma = exp logStd
      t = tanhRaw (raw + sigma * eps)
      dActionDu = ctActionHigh config * (1.0 - t * t)
      dLdRaw = alpha * 2.0 * t - dQda * dActionDu
      dLdLogStd = alpha * (negate 1.0 + 2.0 * t * sigma * eps) - dQda * dActionDu * sigma * eps
   in (dLdRaw, dLdLogStd)

addMlpGradient :: MlpGradient -> MlpGradient -> MlpGradient
addMlpGradient a b =
  MlpGradient
    { gradW1 = VU.zipWith (+) (gradW1 a) (gradW1 b)
    , gradB1 = VU.zipWith (+) (gradB1 a) (gradB1 b)
    , gradW2 = VU.zipWith (+) (gradW2 a) (gradW2 b)
    , gradB2 = VU.zipWith (+) (gradB2 a) (gradB2 b)
    }

scaleMlpGradient :: Double -> MlpGradient -> MlpGradient
scaleMlpGradient sc g =
  MlpGradient
    { gradW1 = VU.map (* sc) (gradW1 g)
    , gradB1 = VU.map (* sc) (gradB1 g)
    , gradW2 = VU.map (* sc) (gradW2 g)
    , gradB2 = VU.map (* sc) (gradB2 g)
    }

-- | Log-probabilities of fresh policy samples at the batch states (the same
-- reparameterisation noise as the actor update), for the temperature update.
entropyBatchLogProbs
  :: ContinuousTrainConfig -> Double -> Double -> MlpParams -> [ContTransition] -> [Double]
entropyBatchLogProbs config logStd salt actor batch =
  [ squashedLogProb config logStd eps (rawActorOutput actor (contObs trans) + exp logStd * eps)
  | trans <- batch
  , let eps = actorEps salt trans
  ]

-- | Gradient of the smaller critic's Q with respect to the action input.
minCriticActionGradient
  :: ContinuousTrainConfig -> MlpParams -> MlpParams -> Vector Double -> Double -> Double
minCriticActionGradient config criticA criticB obs action =
  let chosen = if criticQ criticA obs action <= criticQ criticB obs action then criticA else criticB
      input = criticInput obs action
      forwarded = mlpForward chosen input
   in mlpInputGradient chosen forwarded (VU.singleton 1.0) VU.! ctObsSize config

-- | Host (oracle) entropy-regularised actor update: one Adam step on the batch
-- mean gradient plus an SGD step on the learned log-std.
entropyActorUpdateHost
  :: ContinuousTrainConfig
  -> Double
  -> Double
  -> Double
  -> MlpParams
  -> MlpParams
  -> MlpParams
  -> AdamState
  -> [ContTransition]
  -> (MlpParams, AdamState, Double)
entropyActorUpdateHost config alpha logStd salt criticA criticB actor adam batch =
  let perSample trans =
        let obs = contObs trans
            forwarded = mlpForward actor obs
            raw = VU.head (forwardOutput forwarded)
            eps = actorEps salt trans
            action = squash config (raw + exp logStd * eps)
            dQda = minCriticActionGradient config criticA criticB obs action
            (dRaw, dStd) = sacActorTerms config logStd alpha eps dQda raw
         in (mlpBackward actor forwarded (VU.singleton dRaw), dStd)
      results = fmap perSample batch
      n = fromIntegral (max 1 (length batch)) :: Double
      stdGradient = sum (fmap snd results) / n
      logStdNext = clampLogStd (logStd - ctActorLr config * stdGradient)
   in case fmap fst results of
        [] -> (actor, adam, logStd)
        (g : gs) ->
          let mean = scaleMlpGradient (1.0 / n) (Data.List.foldl' addMlpGradient g gs)
              (actorNext, adamNext) =
                adamStep (defaultAdamConfig {adamLearningRate = ctActorLr config}) adam actor mean
           in (actorNext, adamNext, logStdNext)

-- | Device entropy-regularised actor update (batched kernels).
entropyActorUpdateDevice
  :: MlpDevice
  -> ContinuousTrainConfig
  -> Double
  -> Double
  -> Double
  -> MlpParams
  -> MlpParams
  -> MlpParams
  -> AdamState
  -> [ContTransition]
  -> ExceptT Text IO (MlpParams, AdamState, Double)
entropyActorUpdateDevice device config alpha logStd salt criticA criticB actor adam batch = do
  let obsList = fmap contObs batch
      n = fromIntegral (max 1 (length batch)) :: Double
      epsList = fmap (actorEps salt) batch
      deviceOp label action =
        ExceptT $ do
          result <- action
          pure $ case result of
            Left err -> Left ("continuous device " <> label <> " failed mid-run: " <> err)
            Right value -> Right value
  actorRaws <- deviceOp "forward kernel (actor)" (mlpdForwardBatch device actor obsList)
  let raws = fmap VU.head actorRaws
      actions = zipWith (\raw eps -> squash config (raw + exp logStd * eps)) raws epsList
      criticInputs = zipWith criticInput obsList actions
      ones = [(ci, VU.singleton 1.0) | ci <- criticInputs]
  qA <- deviceOp "forward kernel (critic A)" (mlpdForwardBatch device criticA criticInputs)
  qB <- deviceOp "forward kernel (critic B)" (mlpdForwardBatch device criticB criticInputs)
  gA <- deviceOp "input-gradient kernel (critic A)" (mlpdInputGradientBatch device criticA ones)
  gB <- deviceOp "input-gradient kernel (critic B)" (mlpdInputGradientBatch device criticB ones)
  let dQdAs =
        [ (if VU.head a <= VU.head b then ga else gb) VU.! ctObsSize config
        | (a, b, ga, gb) <- Data.List.zip4 qA qB gA gB
        ]
      terms = zipWith3 (sacActorTerms config logStd alpha) epsList dQdAs raws
      dLdRaws = fmap fst terms
      stdGradient = sum (fmap snd terms) / n
      logStdNext = clampLogStd (logStd - ctActorLr config * stdGradient)
  summed <-
    deviceOp
      "batch-gradient kernel (actor)"
      (mlpdBatchGradient device actor (zip obsList (fmap VU.singleton dLdRaws)))
  let (actorNext, adamNext) =
        adamStep
          (defaultAdamConfig {adamLearningRate = ctActorLr config})
          adam
          actor
          (scaleMlpGradient (1.0 / n) summed)
  pure (actorNext, adamNext, logStdNext)

entropyActorGradient :: ContinuousTrainConfig -> Double -> Double -> Double
entropyActorGradient _config _logAlpha _raw =
  -- The differential entropy of a fixed-std Gaussian, 0.5*log(2*pi*e*std^2), is
  -- independent of its mean, so the correct actor-side entropy gradient is 0.
  -- The old `alpha*raw/std^2` was actually the gradient of an L2 regularizer
  -- 0.5*alpha*(raw/std)^2 that dragged the action mean toward zero-torque —
  -- benign on lunar (a=0 is half-thrust) but fatal on pendulum (a=0 leaves it
  -- hanging, trapping SAC/CrossQ/TQC near the random return).
  0.0

sacTemperatureUpdate :: ContinuousTrainConfig -> Double -> [Double] -> Double
sacTemperatureUpdate config logAlpha logProbs
  | null logProbs = logAlpha
  | otherwise =
      let alpha = exp logAlpha
          _loss = sacTemperatureLoss alpha (ctTargetEntropy config) logProbs
          meanConstraint =
            sum (fmap (+ ctTargetEntropy config) logProbs)
              / fromIntegral (length logProbs)
          gradLogAlpha = negate alpha * meanConstraint
       in -- The policy entropy is now genuinely learned (state-independent
          -- log-std), so the target-entropy constraint is a real, self-correcting
          -- feedback loop and needs no artificial alpha floor.
          log (max 1.0e-6 (alpha - ctAlphaLr config * gradLogAlpha))

-- | Deterministic per-transition smoothing noise (no extra RNG state):
-- a bounded pseudo-Gaussian from the transition's own observation hash,
-- so the batch update stays a pure function of @(nets, batch)@.
smoothingNoise :: ContTransition -> Double
smoothingNoise trans =
  let s = VU.sum (contObs trans) + contAction trans
   in sin (s * 12.9898) -- deterministic, bounded in [-1, 1]

actorAction :: ContinuousTrainConfig -> MlpParams -> Vector Double -> Double
actorAction config params obs =
  squash config (VU.head (forwardOutput (mlpForward params obs)))

-- | Squash the actor's raw output to the action range via tanh.
squash :: ContinuousTrainConfig -> Double -> Double
squash config raw = ctActionHigh config * tanhRaw raw

tanhRaw :: Double -> Double
tanhRaw = tanh

clampAction :: ContinuousTrainConfig -> Double -> Double
clampAction config x = max (ctActionLow config) (min (ctActionHigh config) x)

criticQ :: MlpParams -> Vector Double -> Double -> Double
criticQ params obs action =
  VU.head (forwardOutput (mlpForward params (criticInput obs action)))

criticInput :: Vector Double -> Double -> Vector Double
criticInput obs action = obs VU.++ VU.singleton action

-- | Total-safe head with a default; the lists fed in are single-element
-- by construction (each @*Loss@ target function maps one transition to
-- one scalar), so the default is never taken in practice.
firstOr :: a -> [a] -> a
firstOr def [] = def
firstOr _ (x : _) = x

obsVector :: ContinuousEnvironment state -> state -> Vector Double
obsVector environment =
  VU.fromList . cEnvObservation environment

-- | Gaussian log-density of @x@ under @N(mean, std^2)@.
gaussianLogProb :: Double -> Double -> Double -> Double
gaussianLogProb std mean x =
  let s = max 1.0e-6 std
      z = (x - mean) / s
   in (-0.5) * z * z - log s - 0.5 * log (2.0 * pi)

-- | Soft (Polyak) target update: @target <- tau*online + (1-tau)*target@.
softUpdate :: Double -> MlpParams -> MlpParams -> MlpParams
softUpdate tau online target =
  target
    { paramW1 = lerp (paramW1 online) (paramW1 target)
    , paramB1 = lerp (paramB1 online) (paramB1 target)
    , paramW2 = lerp (paramW2 online) (paramW2 target)
    , paramB2 = lerp (paramB2 online) (paramB2 target)
    }
 where
  lerp = VU.zipWith (\o t -> tau * o + (1.0 - tau) * t)

-- | One standard-normal sample via Box–Muller from a 'StdGen'.
gaussian :: Random.StdGen -> (Double, Random.StdGen)
gaussian g0 =
  let (u1, g1) = Random.uniformR (1.0e-12, 1.0 :: Double) g0
      (u2, g2) = Random.uniformR (0.0, 1.0 :: Double) g1
   in (sqrt (-(2.0 * log u1)) * cos (2.0 * pi * u2), g2)

sampleBatch :: Int -> [ContTransition] -> Random.StdGen -> ([ContTransition], Random.StdGen)
sampleBatch n buffer gen =
  -- O(1) replay indexing via a boxed-Vector snapshot (see DqnTrainer.sampleBatch).
  let bufArr = VB.fromList buffer
      bufLen = VB.length bufArr
      pickN k g acc
        | k <= 0 || bufLen <= 0 = (acc, g)
        | otherwise =
            let (idx, g') = Random.uniformR (0 :: Int, bufLen - 1) g
             in pickN (k - 1) g' (bufArr VB.! idx : acc)
   in pickN n gen []

-- | Sprint 13.8 — train any continuous actor-critic variant
-- (DDPG/TD3/SAC/CrossQ/TQC) on Pendulum with the critic + actor minibatch
-- gradients running on the GPU through the batched device primitives. The
-- env loop / replay / exploration are shared with the pure
-- 'trainContinuousOnPendulum' via the parameterised 'loop'; only the
-- gradient step ('updateStepDevice') runs on the device.
trainContinuousOnPendulumCuda
  :: Env -> ContinuousTrainConfig -> IO (Either Text ContinuousTrainResult)
trainContinuousOnPendulumCuda env = trainContinuousOnDevice (cudaMlpDevice env)

-- | Continuous actor-critic training through the oneDNN (linux-cpu) MLP device.
trainContinuousOnPendulumOneDnn
  :: Env -> ContinuousTrainConfig -> IO (Either Text ContinuousTrainResult)
trainContinuousOnPendulumOneDnn env = trainContinuousOnDevice (oneDnnMlpDevice env)

-- | Continuous actor-critic training through the Metal (apple-silicon) MLP device.
trainContinuousOnPendulumMetal
  :: Env -> ContinuousTrainConfig -> IO (Either Text ContinuousTrainResult)
trainContinuousOnPendulumMetal env = trainContinuousOnDevice (metalMlpDevice env)

-- | Continuous actor-critic training through an injected MLP device backend.
-- The env loop / replay / exploration are shared with the pure
-- 'trainContinuousOnPendulum' via the parameterised 'loop'; only the
-- gradient step ('updateStepDevice') runs on the device.
trainContinuousOnDevice
  :: MlpDevice -> ContinuousTrainConfig -> IO (Either Text ContinuousTrainResult)
trainContinuousOnDevice device =
  trainContinuousOnDeviceWithContinuousEnvironment device pendulumEnvironment

trainContinuousOnDeviceWithEnvironment
  :: MlpDevice
  -> SomeContinuousEnvironment
  -> ContinuousTrainConfig
  -> IO (Either Text ContinuousTrainResult)
trainContinuousOnDeviceWithEnvironment device (SomeContinuousEnvironment environment) =
  trainContinuousOnDeviceWithContinuousEnvironment device environment

trainContinuousOnDeviceWithContinuousEnvironment
  :: MlpDevice
  -> ContinuousEnvironment state
  -> ContinuousTrainConfig
  -> IO (Either Text ContinuousTrainResult)
trainContinuousOnDeviceWithContinuousEnvironment device environment config = do
  observed <- trainContinuousOnDeviceWithContinuousEnvironmentRaw device environment config
  pure (observed >>= refineContinuousTrainObservation)

trainContinuousOnDeviceWithContinuousEnvironmentRaw
  :: MlpDevice
  -> ContinuousEnvironment state
  -> ContinuousTrainConfig
  -> IO (Either Text ContinuousTrainObservation)
trainContinuousOnDeviceWithContinuousEnvironmentRaw device environment config = do
  prepared <- prepareContinuousOnDeviceWithEnvironment device environment config
  initialized <- continueContinuousInitialization False prepared
  case initialized of
    Left err -> pure (Left err)
    Right effective -> continuePreparedContinuousRaw effective

continuousActorShape :: ContinuousTrainConfig -> MlpShape
continuousActorShape config =
  MlpShape {mlpInputs = ctObsSize config, mlpHidden = ctHidden config, mlpOutputs = 1}

initialContinuousActor :: ContinuousTrainConfig -> MlpParams
initialContinuousActor config = mlpInit (continuousActorShape config) (ctSeed config)

evaluateContinuousPolicyWithEnvironment
  :: SomeContinuousEnvironment
  -> ContinuousTrainConfig
  -> MlpParams
  -> Int
  -> [Common.EvaluationEpisodeResult]
evaluateContinuousPolicyWithEnvironment (SomeContinuousEnvironment environment) config actor episodeCount =
  replicate (max 1 episodeCount) (evaluateEpisode environment config actor)

evaluateEpisode
  :: ContinuousEnvironment state
  -> ContinuousTrainConfig
  -> MlpParams
  -> Common.EvaluationEpisodeResult
evaluateEpisode environment config actor = go (cEnvInitial environment) 0 0.0
 where
  go state episodeLen episodeReturn
    | episodeLen >= ctMaxEpisodeSteps config =
        Common.EvaluationEpisodeResult episodeReturn episodeLen False
    | otherwise =
        let obs = obsVector environment state
            action = actorAction config actor obs
            stepResult = cEnvStep environment state action
            nextReturn = episodeReturn + cStepReward stepResult
            nextLen = episodeLen + 1
         in if cStepDone stepResult
              then Common.EvaluationEpisodeResult nextReturn nextLen True
              else go (cStepState stepResult) nextLen nextReturn

-- | Device-backed minibatch actor-critic update. The critic param
-- gradient, the actor's @dQ/da@ (the critic's input gradient), and the
-- actor param gradient all run on the device through the batched primitives
-- (`mlpdForwardBatch` / `mlpdBatchGradient` / `mlpdInputGradientBatch`); the
-- Bellman targets ('bellmanTargets'), the squash/chain-rule scalars, and the
-- soft target updates are the shared pure helpers. Minibatch GD (one Adam
-- step per batch) vs. the pure path's per-sample SGD — standard for a
-- batched actor-critic. Fails closed on a device `Left` (Sprint 8.11); the
-- dispatch `probeMlpDevice` gate already confirmed the kernel runs.
updateStepDevice
  :: MlpDevice
  -> ContinuousTrainConfig
  -> ACNets
  -> ACOpt
  -> [ContTransition]
  -> Bool
  -> IO (Either Text (ACNets, ACOpt))
updateStepDevice device config nets opt batch doActor =
  let variant = ctVariant config
      salt = fromIntegral (adamStep_ (acCriticAAdam opt)) :: Double
      targets = bellmanTargets config salt nets batch
      criticInputs = [criticInput (contObs t) (contAction t) | t <- batch]
      obsList = [contObs t | t <- batch]
      n = fromIntegral (max 1 (length batch)) :: Double
      criticAdamCfg = defaultAdamConfig {adamLearningRate = ctCriticLr config}
      actorAdamCfg = defaultAdamConfig {adamLearningRate = ctActorLr config}
      deviceOp label action =
        ExceptT $ do
          result <- action
          pure $ case result of
            Left err -> Left ("continuous device " <> label <> " failed mid-run: " <> err)
            Right value -> Right value
      scaleGradient sc g =
        MlpGradient
          { gradW1 = VU.map (* sc) (gradW1 g)
          , gradB1 = VU.map (* sc) (gradB1 g)
          , gradW2 = VU.map (* sc) (gradW2 g)
          , gradB2 = VU.map (* sc) (gradB2 g)
          }
      criticGrad critic targetVals = do
        qs <- deviceOp "forward kernel (critic)" (mlpdForwardBatch device critic criticInputs)
        let residuals = zipWith (\q tgt -> VU.head q - tgt) qs targetVals
        summed <-
          deviceOp
            "batch-gradient kernel (critic)"
            (mlpdBatchGradient device critic (zip criticInputs (map VU.singleton residuals)))
        pure (scaleGradient (1.0 / n) summed)
   in runExceptT $ do
        gradA <- criticGrad (acCriticA nets) targets
        let (criticANext, criticAAdamNext) =
              adamStep criticAdamCfg (acCriticAAdam opt) (acCriticA nets) gradA
        (criticBNext, criticBAdamNext) <-
          if variant == VariantDDPG
            then pure (acCriticB nets, acCriticBAdam opt)
            else do
              gradB <- criticGrad (acCriticB nets) targets
              pure (adamStep criticAdamCfg (acCriticBAdam opt) (acCriticB nets) gradB)
        (detActorNext, detActorAdamNext) <-
          if not doActor || variantUsesEntropy variant
            then pure (acActor nets, acActorAdam opt)
            else do
              actorRaws <- deviceOp "forward kernel (actor)" (mlpdForwardBatch device (acActor nets) obsList)
              let raws = map VU.head actorRaws
                  actions = map (squash config) raws
                  actorCriticInputs = zipWith (criticInput . contObs) batch actions
              -- dQ/da = action-slice of criticANext's input gradient (dL/dQ = 1).
              dQdInputs <-
                deviceOp
                  "input-gradient kernel (critic action slice)"
                  ( mlpdInputGradientBatch
                      device
                      criticANext
                      [(ci, VU.singleton 1.0) | ci <- actorCriticInputs]
                  )
              let dQdActions = map (VU.! ctObsSize config) dQdInputs
                  dLdRaws =
                    zipWith
                      ( \dQda raw ->
                          negate (dQda * (ctActionHigh config * (1.0 - tanhRaw raw * tanhRaw raw)))
                            + entropyActorGradient config (acLogAlpha nets) raw
                      )
                      dQdActions
                      raws
              summed <-
                deviceOp
                  "batch-gradient kernel (actor)"
                  (mlpdBatchGradient device (acActor nets) (zip obsList (map VU.singleton dLdRaws)))
              pure (adamStep actorAdamCfg (acActorAdam opt) (acActor nets) (scaleGradient (1.0 / n) summed))
        (actorNext, actorAdamNext, logStdNext) <-
          if variantUsesEntropy variant
            then
              if doActor
                then
                  entropyActorUpdateDevice
                    device
                    config
                    (exp (acLogAlpha nets))
                    (acLogStd nets)
                    salt
                    criticANext
                    criticBNext
                    (acActor nets)
                    (acActorAdam opt)
                    batch
                else pure (acActor nets, acActorAdam opt, acLogStd nets)
            else pure (detActorNext, detActorAdamNext, acLogStd nets)
        let logAlphaNext =
              if variantUsesEntropy variant
                then
                  sacTemperatureUpdate
                    config
                    (acLogAlpha nets)
                    (entropyBatchLogProbs config logStdNext salt actorNext batch)
                else acLogAlpha nets
            tau = ctTau config
            (tActor, tCriticA, tCriticB)
              | usesTargetNets variant && doActor =
                  ( softUpdate tau actorNext (acTargetActor nets)
                  , softUpdate tau criticANext (acTargetCriticA nets)
                  , softUpdate tau criticBNext (acTargetCriticB nets)
                  )
              | usesTargetNets variant =
                  ( acTargetActor nets
                  , softUpdate tau criticANext (acTargetCriticA nets)
                  , softUpdate tau criticBNext (acTargetCriticB nets)
                  )
              | otherwise = (acTargetActor nets, acTargetCriticA nets, acTargetCriticB nets)
        pure
          ( ACNets
              { acActor = actorNext
              , acCriticA = criticANext
              , acCriticB = criticBNext
              , acTargetActor = tActor
              , acTargetCriticA = tCriticA
              , acTargetCriticB = tCriticB
              , acLogAlpha = logAlphaNext
              , acLogStd = logStdNext
              }
          , ACOpt
              { acActorAdam = actorAdamNext
              , acCriticAAdam = criticAAdamNext
              , acCriticBAdam = criticBAdamNext
              }
          )

continuousEvaluationContract :: Text
continuousEvaluationContract = "continuous-selected-device-final-evaluation-v1"

-- | Device-backed scoring of the frozen actor. The host action squash and
-- continuous environment are unchanged; pure scoring remains an explicit oracle.
evaluateContinuousPolicyOnDeviceWithEnvironment
  :: MlpDevice
  -> SomeContinuousEnvironment
  -> ContinuousTrainConfig
  -> MlpParams
  -> Int
  -> IO (Either Text [Common.EvaluationEpisodeResult])
evaluateContinuousPolicyOnDeviceWithEnvironment device (SomeContinuousEnvironment environment) config actor episodeCount
  | episodeCount <= 0
      || ctMaxEpisodeSteps config <= 0
      || ctObsSize config <= 0
      || ctHidden config <= 0
      || cEnvObservationSize environment /= ctObsSize config
      || not
        ( all
            continuousEvaluationFinite
            [ctActionLow config, ctActionHigh config, cEnvActionLow environment, cEnvActionHigh environment]
        )
      || ctActionLow config >= ctActionHigh config
      || ctActionLow config /= cEnvActionLow environment
      || ctActionHigh config /= cEnvActionHigh environment =
      pure (Left "continuous device evaluation configuration does not match the environment")
  | not (continuousEvaluationParams (continuousActorShape config) actor) =
      pure (Left "continuous device evaluation parameters are malformed or overflow the Float32 ABI")
  | otherwise = collect episodeCount []
 where
  collect remaining episodes
    | remaining <= 0 = pure (Right (reverse episodes))
    | otherwise = do
        evaluated <- go (cEnvInitial environment) 0 0.0
        case evaluated of
          Left err -> pure (Left err)
          Right episode -> collect (remaining - 1) (episode : episodes)
  go state episodeLen episodeReturn
    | episodeLen >= ctMaxEpisodeSteps config =
        pure (Right (Common.EvaluationEpisodeResult episodeReturn episodeLen False))
    | VU.length observation /= ctObsSize config || not (continuousEvaluationVector observation) =
        pure (Left "continuous device evaluation observation is malformed or overflows the Float32 ABI")
    | otherwise = do
        forwarded <- mlpdForward device actor observation
        case forwarded of
          Left err -> pure (Left ("continuous device forward failed during evaluation: " <> err))
          Right forward
            | VU.length (forwardOutput forward) /= 1 || not (continuousEvaluationVector (forwardOutput forward)) ->
                pure (Left "continuous device evaluation output has the wrong shape or is not finite Float32")
            | otherwise -> do
                let action = squash config (VU.head (forwardOutput forward))
                    stepResult = cEnvStep environment state action
                    nextReturn = episodeReturn + cStepReward stepResult
                    nextLen = episodeLen + 1
                if not (all continuousEvaluationFinite [action, cStepReward stepResult, nextReturn])
                  then pure (Left "continuous device evaluation produced a non-finite action or reward")
                  else
                    if cStepDone stepResult
                      then pure (Right (Common.EvaluationEpisodeResult nextReturn nextLen True))
                      else go (cStepState stepResult) nextLen nextReturn
   where
    observation = obsVector environment state

-- Float32 is the selected MLP ABI. Finite binary64 values are accepted when
-- conversion remains finite; underflow/rounding is allowed, exact Float32
-- representability is not required. Environment rewards stay finite Double.
continuousEvaluationFinite :: Double -> Bool
continuousEvaluationFinite value = not (isNaN value || isInfinite value)

continuousEvaluationVector :: Vector Double -> Bool
continuousEvaluationVector =
  VU.all
    ( \value ->
        continuousEvaluationFinite value
          && let encoded = realToFrac value :: Float in not (isNaN encoded || isInfinite encoded)
    )

continuousEvaluationParams :: MlpShape -> MlpParams -> Bool
continuousEvaluationParams shape params =
  paramShape params == shape
    && toInteger (VU.length (paramW1 params)) == toInteger (mlpHidden shape) * toInteger (mlpInputs shape)
    && VU.length (paramB1 params) == mlpHidden shape
    && toInteger (VU.length (paramW2 params)) == toInteger (mlpOutputs shape) * toInteger (mlpHidden shape)
    && VU.length (paramB2 params) == mlpOutputs shape
    && all continuousEvaluationVector [paramW1 params, paramB1 params, paramW2 params, paramB2 params]

trainContinuousOnPendulumRaw :: ContinuousTrainConfig -> IO ContinuousTrainObservation
trainContinuousOnPendulumRaw = trainContinuousInEnvironmentRaw pendulumEnvironment

trainContinuousOnDeviceWithEnvironmentRaw
  :: MlpDevice
  -> SomeContinuousEnvironment
  -> ContinuousTrainConfig
  -> IO (Either Text ContinuousTrainObservation)
trainContinuousOnDeviceWithEnvironmentRaw device (SomeContinuousEnvironment environment) =
  trainContinuousOnDeviceWithContinuousEnvironmentRaw device environment
