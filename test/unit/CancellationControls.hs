{-# LANGUAGE OverloadedStrings #-}

-- | Controls for portable cancellation integration (Phase 298.2). The group and
-- case names are the independently listed identities of the planned routes. Every
-- case runs real owned children; the daemon path is the in-process dispatch
-- registry, and the live cluster daemon is not exercised here.
module CancellationControls
  ( observerLoss
  , stopEscalation
  , exactCancellation
  , daemonIdentity
  )
where

import Control.Concurrent (forkIO, killThread, threadDelay)
import Control.Exception (finally)
import Control.Monad (void)
import Data.Text (Text)
import System.IO.Temp (withSystemTempDirectory)
import Test.Tasty (TestTree, testGroup)
import Test.Tasty.HUnit (assertBool, assertFailure, testCase, (@?=))

import JitML.Plan.NativeDispatch
import JitML.Plan.Plan (RunPlacement (..))
import JitML.Resources.Admission (mkPolicy)
import JitML.Sub.OwnedFamily
import JitML.Sub.Subprocess (subprocess)
import JitML.Sub.TerminalOutcome (TerminalOutcome (..), TerminalRecord (..), classifyResult)
import JitML.Substrate (Substrate (..))

limits :: Int -> Int -> OperationalLimits
limits out disk = either (error . show) id (mkOperationalLimits out out disk 400000)

request :: Text -> DispatchRequest
request name =
  DispatchRequest
    name
    "train"
    LinuxCPU
    ClusterRun
    "token"
    (either (error . show) id (mkPolicy 4096 1000 64 512))
    "source"

withDispatch :: OperationalLimits -> Text -> Text -> (Registry -> OwnedFamily -> IO a) -> IO a
withDispatch ops name script action =
  withSystemTempDirectory "jitml-cancel" $ \directory -> do
    family <- launchOwned ops directory (subprocess "sh" ["-c", script])
    registry <-
      either
        (\problem -> assertFailure (show problem) >> fail "unreachable")
        pure
        (bindDispatch (emptyRegistry ["token"]) (request name) (ownedIdentity family) 1)
    action registry family `finally` (retireOwned family >> void (waitOwned family))

observerLoss :: TestTree
observerLoss =
  testGroup
    "Phase 298.2 64.2.v1.cancel"
    [ testCase "retained assertion control" $
        withDispatch (limits 100000 400000) "obs" "sleep 30" $ \registry family -> do
          -- Observer loss: the observer goes away and the owned child keeps running.
          observer <- forkIO (void (waitOwned family))
          threadDelay 100000
          killThread observer
          processIsAlive (familyPid (ownedIdentity family)) >>= (@?= True)
          -- Owned-family cancellation then retains the actual dispatch result.
          cancelled <- cancelDispatch registry "obs" (ownedIdentity family) 1 family
          fmap remainingMembers cancelled @?= Right []
          result <- waitOwned family
          let record =
                terminalRecordFor
                  (either (error . show) id (resolveHandle registry "obs" (ownedIdentity family) 1))
                  result
                  1
          recordIdentity record @?= ownedIdentity family
          recordOutcome record @?= SignalExit 15
          processIsAlive (familyPid (ownedIdentity family)) >>= (@?= False)
    ]

stopEscalation :: TestTree
stopEscalation =
  testGroup
    "Phase 298.2 64.2.v3.failure"
    [ testCase "retained assertion control"
        $ withDispatch
          (limits 1000 100000)
          "fail"
          "trap '' TERM; yes o | head -c 100000; while :; do sleep 1; done"
        $ \registry family -> do
          -- An unrelated workload that must be untouched throughout.
          withDispatch (limits 100000 400000) "other" "sleep 30" $ \_ unrelated -> do
            threadDelay 300000
            cancelled <- cancelDispatch registry "fail" (ownedIdentity family) 1 family
            case cancelled of
              Right retired -> do
                assertBool "the TERM-ignoring child needed KILL" (escalatedToKill retired)
                remainingMembers retired @?= []
              Left problem -> assertFailure (show problem)
            result <- waitOwned family
            -- The capture bound hit while the child was running is retained.
            resultStdoutState result @?= ReaderTruncated
            case classifyResult result of
              SignalExit 9 -> pure ()
              other -> assertFailure ("the KILL outcome is retained: " <> show other)
            processIsAlive (familyPid (ownedIdentity unrelated)) >>= (@?= True)
    ]

exactCancellation :: TestTree
exactCancellation =
  testGroup
    "Phase 298.2 64.2.d2.cancel"
    [ testCase "retained assertion control" $
        withDispatch (limits 100000 400000) "a" "sleep 30" $ \registryA familyA ->
          withDispatch (limits 100000 400000) "b" "sleep 30" $ \_ familyB -> do
            -- Cancellation is bound to the exact handle: B's identity cannot cancel A,
            -- a stale generation cannot cancel anything, and nothing was signaled.
            wrongHandle <- cancelDispatch registryA "a" (ownedIdentity familyB) 1 familyA
            wrongHandle @?= Left (WrongHandle "a")
            stale <- cancelDispatch registryA "a" (ownedIdentity familyA) 0 familyA
            stale @?= Left (StaleHandle 0 1)
            processIsAlive (familyPid (ownedIdentity familyA)) >>= (@?= True)
            -- The exact handle drains only its own work.
            exact <- cancelDispatch registryA "a" (ownedIdentity familyA) 1 familyA
            fmap remainingMembers exact @?= Right []
            processIsAlive (familyPid (ownedIdentity familyA)) >>= (@?= False)
            processIsAlive (familyPid (ownedIdentity familyB)) >>= (@?= True)
    ]

daemonIdentity :: TestTree
daemonIdentity =
  testGroup
    "Phase 298.2 64.2.rem.daemon"
    [ testCase "retained assertion control" $
        withDispatch (limits 100000 400000) "daemon" "echo done; exit 3" $ \registry family -> do
          result <- waitOwned family
          dispatch <-
            either (assertFailure . show) pure (resolveHandle registry "daemon" (ownedIdentity family) 1)
          let record = terminalRecordFor dispatch result 7
          -- The admitted native process identity and the actual terminal outcome
          -- propagate through the dispatch record.
          recordInvocation record @?= "daemon"
          recordIdentity record @?= ownedIdentity family
          recordOutcome record @?= ChildFailure 3
          recordElapsedMicros record @?= 7
          -- The child has exited, so it is no longer owned: verification is a stale-process refusal.
          verifyOwnership (ownedIdentity family) (recordIdentity record) >>= (@?= Left StalePid)
    ]
