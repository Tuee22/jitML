{-# LANGUAGE OverloadedStrings #-}

-- | Resource-aware generic dispatch. A dispatch binds the selected workload and
-- device scope, an admission token, the validated resource policy and the exact
-- owned process identity; a handle is resolved only with that identity and a
-- current generation, a request id is used once, an Apple plan is a host command
-- rather than a Linux training Job, and the native budget counts heap,
-- footprint, output, VM and observers together with retirement headroom.
module JitML.Plan.NativeDispatch
  ( DispatchKind (..)
  , DispatchProblem (..)
  , dispatchKindFor
  , DispatchRequest (..)
  , Dispatch (..)
  , Registry (..)
  , emptyRegistry
  , bindDispatch
  , resolveHandle
  , DispatchEnforcement (..)
  , guardDispatch
  , cancelDispatch
  , terminalRecordFor
  , NativeBudget (..)
  , BudgetProblem (..)
  , admitNativeBudget
  )
where

import Data.Map.Strict (Map)
import Data.Map.Strict qualified as Map
import Data.Set (Set)
import Data.Set qualified as Set
import Data.Text (Text)
import Data.Text qualified as Text

import JitML.Plan.Plan (RunPlacement (..))
import JitML.Resources.Admission
  ( Enforcement (..)
  , Observation (..)
  , Policy (..)
  , PolicyProblem
  , enforce
  , mkPolicy
  )
import JitML.Sub.OwnedFamily
  ( FamilyIdentity
  , FamilyResult
  , OwnedFamily
  , OwnershipError
  , RetireResult
  , ownedIdentity
  , retireOwned
  , verifyOwnership
  )
import JitML.Sub.TerminalOutcome (TerminalRecord (..), classifyResult)
import JitML.Substrate (Substrate (..))

data DispatchKind = ClusterJob | HostCommand
  deriving stock (Eq, Show)

data DispatchProblem
  = MissingDispatchField Text
  | InvalidDispatchPolicy PolicyProblem
  | UnadmittedToken Text
  | DuplicateRequest Text
  | ApplePlanNeedsHost
  | WrongHandle Text
  | StaleHandle Int Int
  | DispatchOwnershipProblem OwnershipError
  deriving stock (Eq, Show)

-- | An Apple plan is a host command; Linux plans are cluster Jobs, or host
-- commands only when the plan says so.
dispatchKindFor :: Substrate -> RunPlacement -> Either DispatchProblem DispatchKind
dispatchKindFor substrate placement = case (substrate, placement) of
  (AppleSilicon, HostRun) -> Right HostCommand
  (AppleSilicon, _) -> Left ApplePlanNeedsHost
  (_, ClusterRun) -> Right ClusterJob
  (_, HostRun) -> Right HostCommand
  (_, InProcessRun) -> Right HostCommand

data DispatchRequest = DispatchRequest
  { requestId :: !Text
  , requestWorkload :: !Text
  , requestDevice :: !Substrate
  , requestPlacement :: !RunPlacement
  , requestToken :: !Text
  , requestPolicy :: !Policy
  , requestSource :: !Text
  }
  deriving stock (Eq, Show)

data Dispatch = Dispatch
  { dispatchRequest :: !DispatchRequest
  , dispatchKind :: !DispatchKind
  , dispatchIdentity :: !FamilyIdentity
  , dispatchGeneration :: !Int
  }
  deriving stock (Eq, Show)

data Registry = Registry
  { registryAdmitted :: !(Set Text)
  , registryDispatches :: !(Map Text Dispatch)
  }
  deriving stock (Eq, Show)

emptyRegistry :: [Text] -> Registry
emptyRegistry tokens = Registry (Set.fromList tokens) Map.empty

-- | Bind a request to the identity that was actually launched for it.
bindDispatch
  :: Registry -> DispatchRequest -> FamilyIdentity -> Int -> Either DispatchProblem Registry
bindDispatch registry request identity generation
  | field : _ <-
      [ label
      | (label, value) <-
          [ ("request", requestId request)
          , ("workload", requestWorkload request)
          , ("source", requestSource request)
          , ("token", requestToken request)
          ]
      , Text.null (Text.strip value)
      ] =
      Left (MissingDispatchField field)
  | requestToken request `Set.notMember` registryAdmitted registry =
      Left (UnadmittedToken (requestToken request))
  | requestId request `Map.member` registryDispatches registry =
      Left (DuplicateRequest (requestId request))
  | otherwise = do
      kind <- dispatchKindFor (requestDevice request) (requestPlacement request)
      let policy = requestPolicy request
      validatedPolicy <- case mkPolicy
        (policyMemoryBytes policy)
        (policyCpuMillis policy)
        (policyPids policy)
        (policyReserveBytes policy) of
        Left problem -> Left (InvalidDispatchPolicy problem)
        Right validated -> Right validated
      pure
        registry
          { registryDispatches =
              Map.insert
                (requestId request)
                (Dispatch request {requestPolicy = validatedPolicy} kind identity generation)
                (registryDispatches registry)
          }

-- | A handle names its request, the identity it was issued for and a generation:
-- an unknown request or a different identity is the wrong handle. Only the
-- issued generation resolves; neither an older nor an invented future one does.
resolveHandle :: Registry -> Text -> FamilyIdentity -> Int -> Either DispatchProblem Dispatch
resolveHandle registry request identity generation = case Map.lookup request (registryDispatches registry) of
  Nothing -> Left (WrongHandle request)
  Just dispatch
    | dispatchIdentity dispatch /= identity -> Left (WrongHandle request)
    | generation /= dispatchGeneration dispatch ->
        Left (StaleHandle generation (dispatchGeneration dispatch))
    | otherwise -> Right dispatch

resolveOwnedHandle
  :: Registry -> Text -> FamilyIdentity -> Int -> OwnedFamily -> IO (Either DispatchProblem Dispatch)
resolveOwnedHandle registry request identity generation family = case resolveHandle registry request identity generation of
  Left problem -> pure (Left problem)
  Right dispatch
    | ownedIdentity family /= dispatchIdentity dispatch -> pure (Left (WrongHandle request))
    | otherwise -> do
        verified <- verifyOwnership (dispatchIdentity dispatch) (ownedIdentity family)
        pure $ case verified of
          Left problem -> Left (DispatchOwnershipProblem problem)
          Right () -> Right dispatch

data DispatchEnforcement
  = DispatchContinues
  | DispatchStopped RetireResult
  | DispatchReaderRefused Text RetireResult
  deriving stock (Eq, Show)

-- | Apply the bound policy to the selected owned family, rather than merely
-- returning a quota decision. Reader loss is a refusal with its own retirement
-- result; it is never substituted with a zero-memory observation. A foreign or
-- stale handle cannot signal any family.
guardDispatch
  :: Registry
  -> Text
  -> FamilyIdentity
  -> Int
  -> OwnedFamily
  -> Maybe Observation
  -> IO (Either DispatchProblem DispatchEnforcement)
guardDispatch registry request identity generation family observation = do
  resolved <- resolveOwnedHandle registry request identity generation family
  case resolved of
    Left problem -> pure (Left problem)
    Right dispatch -> case observation of
      Nothing -> Right . DispatchReaderRefused "missing resource observation" <$> retireOwned family
      Just measured
        | observedMemoryBytes measured < 0 ->
            Right . DispatchReaderRefused "malformed resource observation" <$> retireOwned family
        | otherwise -> case enforce (requestPolicy (dispatchRequest dispatch)) measured of
            Continue -> pure (Right DispatchContinues)
            StopForQuota -> Right . DispatchStopped <$> retireOwned family

-- | The native resources one dispatch needs together. CPU and the deadline have
-- to be positive; the headroom must cover the measured retirement need.
data NativeBudget = NativeBudget
  { nativeHeapBytes :: !Integer
  , nativeFootprintBytes :: !Integer
  , nativeOutputBytes :: !Integer
  , nativeVmBytes :: !Integer
  , nativeObserverBytes :: !Integer
  , nativeHeadroomBytes :: !Integer
  , nativeCpuMillis :: !Integer
  , nativeDeadlineMicros :: !Integer
  }
  deriving stock (Eq, Show)

data BudgetProblem
  = NonPositiveBudget Text
  | NegativeBudget Text
  | OverNativeBudget Integer Integer
  | HeadroomShort Integer Integer
  deriving stock (Eq, Show)

-- | Admit against a total and a measured retirement need. Everything counts
-- together, and a headroom below the measured need refuses.
admitNativeBudget :: Integer -> Integer -> NativeBudget -> Either [BudgetProblem] ()
admitNativeBudget total retirementNeed budget
  | null problems = Right ()
  | otherwise = Left problems
 where
  used =
    sum
      [ nativeHeapBytes budget
      , nativeFootprintBytes budget
      , nativeOutputBytes budget
      , nativeVmBytes budget
      , nativeObserverBytes budget
      , nativeHeadroomBytes budget
      ]
  problems =
    [ NegativeBudget label
    | (label, value) <-
        [ ("capacity", total)
        , ("retirement", retirementNeed)
        , ("heap", nativeHeapBytes budget)
        , ("footprint", nativeFootprintBytes budget)
        , ("output", nativeOutputBytes budget)
        , ("vm", nativeVmBytes budget)
        , ("observer", nativeObserverBytes budget)
        , ("headroom", nativeHeadroomBytes budget)
        ]
    , value < 0
    ]
      <> [NonPositiveBudget "cpu" | nativeCpuMillis budget <= 0]
      <> [NonPositiveBudget "deadline" | nativeDeadlineMicros budget <= 0]
      <> [OverNativeBudget used total | used > total]
      <> [ HeadroomShort (nativeHeadroomBytes budget) retirementNeed
         | nativeHeadroomBytes budget < retirementNeed
         ]

-- | Cancel exactly the workload a handle names: the handle must resolve (right
-- request, exact identity, current generation) before any signal is sent, so a
-- wrong or stale handle cancels nothing.
cancelDispatch
  :: Registry -> Text -> FamilyIdentity -> Int -> OwnedFamily -> IO (Either DispatchProblem RetireResult)
cancelDispatch registry request identity generation family = do
  resolved <- resolveOwnedHandle registry request identity generation family
  case resolved of
    Left problem -> pure (Left problem)
    Right _ -> Right <$> retireOwned family

-- | The terminal record of a dispatch carries its request and the exact owned
-- identity, with the outcome classified from the actual result.
terminalRecordFor :: Dispatch -> FamilyResult -> Int -> TerminalRecord
terminalRecordFor dispatch result =
  TerminalRecord
    (requestId (dispatchRequest dispatch))
    (dispatchIdentity dispatch)
    (classifyResult result)
