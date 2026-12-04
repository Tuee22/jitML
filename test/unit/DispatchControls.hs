{-# LANGUAGE OverloadedStrings #-}

-- | Controls for resource-aware generic dispatch (Phase 298.1). The group and
-- case names are the independently listed identities of the planned routes.
module DispatchControls
  ( dispatchIdentity'
  , applePlans
  , nativeDispatch
  , nativeBudget
  )
where

import Control.Exception (bracket)
import Control.Monad (forM_, void)
import Data.Either (isLeft)
import Data.Maybe (fromMaybe)
import Data.Text (Text)
import Data.Text qualified as Text
import Data.Text.IO qualified as Text.IO
import System.Directory (doesFileExist)
import System.IO.Temp (withSystemTempDirectory)
import Test.Tasty (TestTree, testGroup)
import Test.Tasty.HUnit (assertBool, assertFailure, testCase, (@?=))

import JitML.Plan.NativeDispatch
import JitML.Plan.Plan (RunPlacement (..))
import JitML.Resources.Admission (Observation (..), Policy (..), PolicyProblem (..), mkPolicy)
import JitML.Sub.OwnedFamily
import JitML.Sub.Subprocess (subprocess)
import JitML.Substrate (Substrate (..))

policyFor :: Policy
policyFor = either (error . show) id (mkPolicy 4096 1000 64 512)

requestFor :: Text -> DispatchRequest
requestFor name = DispatchRequest name "train" LinuxCPU ClusterRun "token-1" policyFor "source-1"

identityOf :: Int -> FamilyIdentity
identityOf pid = FamilyIdentity pid "ticks" "launch-token"

dispatchIdentity' :: TestTree
dispatchIdentity' =
  testGroup
    "Phase 298.1 64.2.v1.identity"
    [ testCase "retained assertion control" $ do
        let registry = emptyRegistry ["token-1"]
        bound <-
          either (assertFailure . show) pure (bindDispatch registry (requestFor "r1") (identityOf 10) 3)
        -- The correct handle resolves to exactly the identity it was issued for.
        fmap dispatchIdentity (resolveHandle bound "r1" (identityOf 10) 3) @?= Right (identityOf 10)
        -- A wrong handle (unknown request, or another process identity) is refused.
        resolveHandle bound "other" (identityOf 10) 3 @?= Left (WrongHandle "other")
        resolveHandle bound "r1" (identityOf 11) 3 @?= Left (WrongHandle "r1")
        -- Only the issued generation resolves, including against invented future handles.
        resolveHandle bound "r1" (identityOf 10) 2 @?= Left (StaleHandle 2 3)
        resolveHandle bound "r1" (identityOf 10) 4 @?= Left (StaleHandle 4 3)
        -- A duplicate request and an unadmitted token are refused.
        bindDispatch bound (requestFor "r1") (identityOf 12) 4 @?= Left (DuplicateRequest "r1")
        bindDispatch registry (requestFor "r2") {requestToken = "forged"} (identityOf 13) 1
          @?= Left (UnadmittedToken "forged")
        forM_
          [ ("request", (requestFor "r2") {requestId = ""})
          , ("workload", (requestFor "r2") {requestWorkload = " \t "})
          , ("source", (requestFor "r2") {requestSource = ""})
          , ("token", (requestFor "r2") {requestToken = ""})
          ]
          $ \(field, invalid) ->
            bindDispatch (emptyRegistry ["token-1", ""]) invalid (identityOf 13) 1
              @?= Left (MissingDispatchField field)
        forM_
          [ (policyFor {policyMemoryBytes = 0}, NonPositivePolicyField "memory")
          , (policyFor {policyCpuMillis = 0}, NonPositivePolicyField "cpu")
          , (policyFor {policyPids = 0}, NonPositivePolicyField "pids")
          , (policyFor {policyReserveBytes = -1}, NonPositivePolicyField "reserve")
          , (policyFor {policyReserveBytes = 4096}, ReserveNotBelowMemory)
          ]
          $ \(invalid, problem) ->
            bindDispatch registry (requestFor "r2") {requestPolicy = invalid} (identityOf 13) 1
              @?= Left (InvalidDispatchPolicy problem)
    ]

applePlans :: TestTree
applePlans =
  testGroup
    "Phase 298.1 64.2.v2.plan"
    [ testCase "retained assertion control" $ do
        -- Apple plans are host commands, never Linux training Jobs.
        dispatchKindFor AppleSilicon HostRun @?= Right HostCommand
        dispatchKindFor AppleSilicon ClusterRun @?= Left ApplePlanNeedsHost
        dispatchKindFor AppleSilicon InProcessRun @?= Left ApplePlanNeedsHost
        dispatchKindFor LinuxCPU ClusterRun @?= Right ClusterJob
        dispatchKindFor LinuxCUDA ClusterRun @?= Right ClusterJob
        -- And the registry refuses to bind an Apple request placed on the cluster.
        let apple = (requestFor "a1") {requestDevice = AppleSilicon, requestPlacement = ClusterRun}
        bindDispatch (emptyRegistry ["token-1"]) apple (identityOf 1) 1 @?= Left ApplePlanNeedsHost
    ]

residentBytes :: Int -> IO (Maybe Integer)
residentBytes pid = do
  let path = "/proc/" <> show pid <> "/status"
  exists <- doesFileExist path
  if not exists
    then pure Nothing
    else do
      content <- Text.IO.readFile path
      pure $ case [Text.words line | line <- Text.lines content, "VmRSS:" `Text.isPrefixOf` line] of
        (_ : kb : _) : _ | [(n, "")] <- reads (Text.unpack kb) -> Just (n * 1024)
        _ -> Nothing

nativeDispatch :: TestTree
nativeDispatch =
  testGroup
    "Phase 298.1 64.2.d1.dispatch"
    [ testCase "retained assertion control" $
        withSystemTempDirectory "jitml-dispatch" $ \directory -> do
          let limits = either (error . show) id (mkOperationalLimits 1000000 1000000 4000000 500000)
              launch at = launchOwned limits at (subprocess "sh" ["-c", "sleep 30"])
              close family = retireOwned family >> void (waitOwned family)
          bracket (launch directory) close $ \family ->
            withSystemTempDirectory "jitml-dispatch-other" $ \otherDirectory ->
              bracket (launch otherDirectory) close $ \other -> do
                let identity = ownedIdentity family
                rss <- fromMaybe 0 <$> residentBytes (familyPid identity)
                assertBool "a real resident size is observed" (rss > 0)
                let tight = either (error . show) id (mkPolicy (max 1 (rss `div` 2)) 1000 64 0)
                    loose = either (error . show) id (mkPolicy (rss * 4) 1000 64 0)
                    request = (requestFor "native-1") {requestPlacement = HostRun, requestPolicy = loose}
                registry <-
                  either (assertFailure . show) pure (bindDispatch (emptyRegistry ["token-1"]) request identity 1)
                dispatch <- either (assertFailure . show) pure (resolveHandle registry "native-1" identity 1)
                requestPolicy (dispatchRequest dispatch) @?= loose
                requestWorkload (dispatchRequest dispatch) @?= "train"
                requestDevice (dispatchRequest dispatch) @?= LinuxCPU
                requestSource (dispatchRequest dispatch) @?= "source-1"
                dispatchKind dispatch @?= HostCommand
                dispatchIdentity dispatch @?= identity
                verifyOwnership identity (dispatchIdentity dispatch) >>= (@?= Right ())
                -- Apply the policy to the actual owned family, not just the
                -- pure decision. A zero CPU-idle diagnostic cannot stop it.
                guardDispatch registry "native-1" identity 1 family (Just (Observation rss 0))
                  >>= (@?= Right DispatchContinues)
                boundTight <-
                  either
                    (assertFailure . show)
                    pure
                    (bindDispatch registry request {requestId = "tight", requestPolicy = tight} identity 1)
                guardDispatch boundTight "tight" identity 1 other (Just (Observation rss 0))
                  >>= (@?= Left (WrongHandle "tight"))
                cancelDispatch boundTight "tight" identity 1 other
                  >>= (@?= Left (WrongHandle "tight"))
                guardDispatch registry "native-1" identity 2 family (Just (Observation rss 0))
                  >>= (@?= Left (StaleHandle 2 1))
                processIsAlive (familyPid identity) >>= (@?= True)
                processIsAlive (familyPid (ownedIdentity other)) >>= (@?= True)
                stopped <- guardDispatch boundTight "tight" identity 1 family (Just (Observation rss 0))
                case stopped of
                  Right (DispatchStopped result) -> remainingMembers result @?= []
                  result -> assertFailure ("the quota must retire the actual family: " <> show result)
                processIsAlive (familyPid identity) >>= (@?= False)
                processIsAlive (familyPid (ownedIdentity other)) >>= (@?= True)
                boundOther <-
                  either
                    (assertFailure . show)
                    pure
                    (bindDispatch registry request {requestId = "reader"} (ownedIdentity other) 1)
                refused <- guardDispatch boundOther "reader" (ownedIdentity other) 1 other Nothing
                case refused of
                  Right (DispatchReaderRefused "missing resource observation" result) -> remainingMembers result @?= []
                  result -> assertFailure ("reader loss must retire the selected family: " <> show result)
                processIsAlive (familyPid (ownedIdentity other)) >>= (@?= False)
                withSystemTempDirectory "jitml-dispatch-malformed" $ \malformedDirectory ->
                  bracket (launch malformedDirectory) close $ \malformed -> do
                    boundMalformed <-
                      either
                        (assertFailure . show)
                        pure
                        (bindDispatch registry request {requestId = "malformed"} (ownedIdentity malformed) 1)
                    invalid <-
                      guardDispatch
                        boundMalformed
                        "malformed"
                        (ownedIdentity malformed)
                        1
                        malformed
                        (Just (Observation (-1) 100))
                    case invalid of
                      Right (DispatchReaderRefused "malformed resource observation" result) -> remainingMembers result @?= []
                      result -> assertFailure ("malformed observations must retire the selected family: " <> show result)
                    processIsAlive (familyPid (ownedIdentity malformed)) >>= (@?= False)
    ]

nativeBudget :: TestTree
nativeBudget =
  testGroup
    "Phase 298.1 64.2.d3.budget"
    [ testCase "retained assertion control" $ do
        let budget =
              NativeBudget
                { nativeHeapBytes = 400
                , nativeFootprintBytes = 200
                , nativeOutputBytes = 100
                , nativeVmBytes = 150
                , nativeObserverBytes = 50
                , nativeHeadroomBytes = 100
                , nativeCpuMillis = 2000
                , nativeDeadlineMicros = 60000000
                }
        -- Everything counts together: 1000 fits exactly, 999 does not.
        admitNativeBudget 1000 80 budget @?= Right ()
        admitNativeBudget 999 80 budget @?= Left [OverNativeBudget 1000 999]
        -- Headroom below the measured retirement need refuses.
        admitNativeBudget 1000 101 budget @?= Left [HeadroomShort 100 101]
        -- CPU and the deadline have to be positive.
        admitNativeBudget 1000 80 budget {nativeCpuMillis = 0} @?= Left [NonPositiveBudget "cpu"]
        admitNativeBudget 1000 80 budget {nativeDeadlineMicros = 0} @?= Left [NonPositiveBudget "deadline"]
        -- Dropping the observers from the count would hide capacity: the observer
        -- bytes are part of the 1000, so removing them admits a smaller total.
        admitNativeBudget 950 80 budget {nativeObserverBytes = 0} @?= Right ()
        -- Negative allocations cannot manufacture capacity. Zero observer/VM
        -- bytes remain valid when no such allocation is part of this dispatch.
        forM_
          [ ("heap", budget {nativeHeapBytes = -1})
          , ("footprint", budget {nativeFootprintBytes = -1})
          , ("output", budget {nativeOutputBytes = -1})
          , ("vm", budget {nativeVmBytes = -1})
          , ("observer", budget {nativeObserverBytes = -1})
          , ("headroom", budget {nativeHeadroomBytes = -1})
          ]
          $ \(label, invalid) -> case admitNativeBudget 1000 0 invalid of
            Left problems -> assertBool "negative byte count is explicitly refused" (NegativeBudget label `elem` problems)
            Right () -> assertFailure "negative byte count manufactured capacity"
        assertBool "negative capacity refuses" (isLeft (admitNativeBudget (-1) 0 budget))
        admitNativeBudget 1000 (-1) budget @?= Left [NegativeBudget "retirement"]
    ]
