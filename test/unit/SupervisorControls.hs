{-# LANGUAGE OverloadedStrings #-}

-- | Controls for the durable diagnostic supervisor (Phases 299.1 to 299.3). The
-- group and case names are the independently listed identities of the planned
-- routes. Cases run real owned children; cleanup also reads the receipt of the
-- real VM lifecycle written by @bootstrap/vm-lifecycle-probe.sh@.
module SupervisorControls
  ( attemptManifest
  , handoffRecords
  , reconnect
  , observerOwnership
  , finiteCleanup
  , ownerStates
  , captureOutcomes
  , preserveState
  , safetyLoss
  , supervisionDeadline
  )
where

import Control.Concurrent (forkIO, killThread, threadDelay)
import Control.Exception (finally)
import Control.Monad (forM_, void)
import Data.Map.Strict qualified as Map
import Data.Text (Text)
import Data.Text qualified as Text
import Data.Text.IO qualified as Text.IO
import System.Directory (doesDirectoryExist, doesFileExist)
import System.FilePath ((</>))
import System.IO.Temp (withSystemTempDirectory)
import System.Posix.Signals (sigKILL, signalProcessGroup)
import System.Timeout (timeout)
import Test.Tasty (TestTree, testGroup)
import Test.Tasty.HUnit (assertBool, assertFailure, testCase, (@?=))

import JitML.Cluster.VmLifecycleReceipt (judgeRetirement, parseLifecycleReceipt)
import JitML.Resources.Admission
import JitML.Sub.OwnedFamily
import JitML.Sub.Subprocess (subprocess)
import JitML.Sub.Supervisor
import JitML.Sub.TerminalOutcome

fields :: [(Text, Text)]
fields = [(key, "id-" <> key) | key <- manifestKeys]

limits :: Int -> Int -> OperationalLimits
limits out disk = either (error . show) id (mkOperationalLimits out out disk 400000)

withChild :: OperationalLimits -> Text -> (OwnedFamily -> FilePath -> IO a) -> IO a
withChild ops script action =
  withSystemTempDirectory "jitml-supervisor" $ \directory -> do
    family <- launchOwned ops directory (subprocess "sh" ["-c", script])
    action family directory `finally` (retireOwned family >> void (waitOwned family))

withAuthorities :: (OwnedFamily -> OwnedFamily -> IO a) -> IO a
withAuthorities action =
  withChild (limits 100000 400000) "sleep 30" $ \owner _ ->
    withChild (limits 100000 400000) "sleep 30" $ \reader _ -> action owner reader

supervise :: Integer -> OwnedFamily -> OwnedFamily -> OwnedFamily -> IO Supervision
supervise deadline owner reader worker = do
  manifest <- either (assertFailure . show) pure (mkManifest fields)
  config <- either (assertFailure . show) pure (mkSupervisionConfig deadline deadline 10000)
  startSupervision config manifest (ownedIdentity owner) (ownedIdentity reader) worker
    >>= either (assertFailure . show) pure

boundedAwait :: Supervision -> IO SupervisionReceipt
boundedAwait supervisor = do
  result <- timeout 4000000 (awaitSupervision supervisor)
  maybe
    (assertFailure "supervision did not close within its finite test window" >> fail "unreachable")
    pure
    result

attemptManifest :: TestTree
attemptManifest =
  testGroup
    "Phase 299.1 160.2.d1.manifest"
    [ testCase "retained assertion control" $ do
        manifest <- either (assertFailure . show) pure (mkManifest fields)
        let digest = manifestDigest manifest
        assertBool "the digest is a SHA-256" (Text.length digest == 64)
        -- Order does not matter; any identity change changes the attempt identity.
        fmap manifestDigest (mkManifest (reverse fields)) @?= Right digest
        mkManifest (filter ((/= "device") . fst) fields) @?= Left (MissingIdentity "device")
        mkManifest [(k, if k == "image" then " " else v) | (k, v) <- fields]
          @?= Left (EmptyIdentity "image")
        mkManifest (("extra", "x") : fields) @?= Left (UnknownIdentity "extra")
        mkManifest (("source", "other") : fields) @?= Left (DuplicateIdentity "source")
        let replace criterion dat =
              [ (key, if key == "criterion" then criterion else if key == "data" then dat else value)
              | (key, value) <- fields
              ]
        left <- either (assertFailure . show) pure (mkManifest (replace "a\ndata=b" "c"))
        right <- either (assertFailure . show) pure (mkManifest (replace "a" "b\ndata=c"))
        assertBool
          "length framing prevents ambiguous identity boundaries"
          (manifestDigest left /= manifestDigest right)
        fmap manifestDigest (mkManifest [(k, if k == "device" then "other" else v) | (k, v) <- fields])
          `shouldDifferFrom` digest
    ]
 where
  shouldDifferFrom result digest = case result of
    Right other -> assertBool "a changed identity changes the attempt" (other /= digest)
    Left problem -> assertFailure (show problem)

handoffRecords :: TestTree
handoffRecords =
  testGroup
    "Phase 299.1 160.2.d4.handoff"
    [ testCase "retained assertion control" $
        withSystemTempDirectory "jitml-handoff" $ \directory -> do
          let path = directory </> "handoff.txt"
              handoff = Handoff "manifest-digest" "run-1" (FamilyIdentity 42 "" "owner-token")
          readHandoff path "run-1" >>= (@?= Left HandoffMissing)
          publishHandoff path handoff
          readHandoff path "run-1" >>= (@?= Right handoff)
          doesFileExist (path <> ".tmp") >>= (@?= False)
          -- A different invocation is foreign; a guessed session carries no owner token.
          readHandoff path "run-2" >>= (@?= Left HandoffForeign)
          publishHandoff path handoff {handoffOwner = FamilyIdentity 42 "" ""}
          readHandoff path "run-1" >>= (@?= Left HandoffNoOwnerToken)
          publishHandoff path handoff {handoffOwner = FamilyIdentity 42 "" " \t "}
          readHandoff path "run-1" >>= (@?= Left HandoffNoOwnerToken)
          publishHandoff path handoff {handoffOwner = FamilyIdentity (-1) "" "owner-token"}
          readHandoff path "run-1" >>= (@?= Left HandoffPartial)
          -- A partial or tampered record is never authority.
          publishHandoff path handoff
          whole <- Text.IO.readFile path
          Text.IO.writeFile path (Text.take (Text.length whole `div` 2) whole)
          readHandoff path "run-1" >>= \outcome -> assertBool "a partial record is refused" (either (const True) (const False) outcome)
          Text.IO.writeFile path (Text.replace "owner-token" "forged-token" whole)
          readHandoff path "run-1" >>= (@?= Left HandoffDigestMismatch)
    ]

reconnect :: TestTree
reconnect =
  testGroup
    "Phase 299.2 160.2.v1.reconnect"
    [ testCase "retained assertion control" $
        withAuthorities $ \owner reader ->
          withChild (limits 100000 400000) "sleep 0.5; echo done; exit 4" $ \family directory -> do
            supervisor <- supervise 3000000 owner reader family
            publishHandoff (directory </> "handoff.txt") (Handoff "m" "run" (ownedIdentity family))
            -- The launcher and the agent/tool go away; the child is unaffected.
            launcher <- forkIO (void (awaitSupervision supervisor))
            threadDelay 100000
            killThread launcher
            processIsAlive (familyPid (ownedIdentity family)) >>= (@?= True)
            receipt <- boundedAwait supervisor
            supervisionEnd receipt @?= WorkFinished
            supervisionPersistenceError receipt @?= Nothing
            supervisionDeadlineMicros receipt @?= 3000000
            fmap manifestDigest (mkManifest fields) @?= Right (supervisionManifest receipt)
            classifyResult (supervisionResult receipt) @?= ChildFailure 4
            persisted <- Text.IO.readFile (directory </> "supervision.txt")
            assertBool
              "the durable watchdog receipt survives observer loss"
              ("end WorkFinished\n" `Text.isInfixOf` persisted)
            result <- waitOwned family
            -- A reconnecting observer reads the same identity and the same result.
            reconnected <- readHandoff (directory </> "handoff.txt") "run"
            fmap (familyToken . handoffOwner) reconnected @?= Right (familyToken (ownedIdentity family))
            readPersistedIdentity directory >>= (@?= Just (ownedIdentity family))
            readPersistedResult directory >>= (@?= Just (resultExit result, "done\n"))
    ]

observerOwnership :: TestTree
observerOwnership =
  testGroup
    "Phase 299.2 160.2.d2.observer"
    [ testCase "retained assertion control" $
        withSystemTempDirectory "jitml-lock" $ \root -> do
          let lock = root </> "campaign.lock"
          withAuthorities $ \owner reader ->
            withChild (limits 1000 100000) "yes o | head -c 100000; sleep 30" $ \family _ -> do
              -- The supervisor owns the campaign lock for the exact child.
              acquireLock lock (ownedIdentity family) >>= (@?= Right ())
              lockState lock >>= (@?= LockHeld (familyToken (ownedIdentity family)))
              acquireLock lock (ownedIdentity family)
                >>= (@?= Left (LockAlreadyHeld (familyToken (ownedIdentity family))))
              -- An observer may disconnect independently: observer loss only.
              diagnoseLoss True True False @?= ObserverLoss
              processIsAlive (familyPid (ownedIdentity family)) >>= (@?= True)
              -- A finite deadline bounds the work and the stream bound is retained.
              supervisor <- supervise 300000 owner reader family
              observer <- forkIO (void (awaitSupervision supervisor))
              threadDelay 50000
              killThread observer
              receipt <- boundedAwait supervisor
              supervisionEnd receipt @?= SupervisionDeadline
              supervisionDeadlineMicros receipt @?= 300000
              assertBool "the launch deadline was not renewed" (supervisionElapsedMicros receipt < 2000000)
              let result = supervisionResult receipt
              resultStdoutState result @?= ReaderTruncated
              releaseLock lock
              doesDirectoryExist lock >>= (@?= False)
    ]

finiteCleanup :: TestTree
finiteCleanup =
  testGroup
    "Phase 299.3 160.2.v1.cleanup"
    [ testCase "retained assertion control" $
        withSystemTempDirectory "jitml-cleanup" $ \root -> do
          let lock = root </> "campaign.lock"
          withChild (limits 100000 400000) "sleep 30" $ \family _ -> do
            _ <- acquireLock lock (ownedIdentity family)
            retired <- retireOwned family
            remainingMembers retired @?= []
            releaseLock lock
            doesDirectoryExist lock >>= (@?= False)
          -- The finite launch's VM was explicitly stopped: the real lifecycle receipt says so.
          exists <- doesFileExist ".build/runtime/vm-lifecycle/receipt.txt"
          assertBool "run bootstrap/vm-lifecycle-probe.sh as an explicit operator step" exists
          content <- Text.IO.readFile ".build/runtime/vm-lifecycle/receipt.txt"
          case parseLifecycleReceipt content of
            Right receipt -> judgeRetirement receipt @?= Right ()
            Left problem -> assertFailure (show problem)
    ]

ownerStates :: TestTree
ownerStates =
  testGroup
    "Phase 299.3 160.2.v2.owner"
    [ testCase "retained assertion control" $
        withSystemTempDirectory "jitml-owner" $ \root -> do
          let lock = root </> "campaign.lock"
          withChild (limits 100000 400000) "sleep 30" $ \family directory -> do
            _ <- acquireLock lock (ownedIdentity family)
            -- Duplicate ownership refuses.
            second <- acquireLock lock (FamilyIdentity 99 "" "intruder")
            second @?= Left (LockAlreadyHeld (familyToken (ownedIdentity family)))
            -- Wrong identity is refused.
            verifyOwnership (ownedIdentity family) (ownedIdentity family) {familyToken = "forged"}
              >>= (@?= Left WrongIdentity)
            -- A partial handoff is not authority.
            publishHandoff (directory </> "h.txt") (Handoff "m" "run" (ownedIdentity family))
            whole <- Text.IO.readFile (directory </> "h.txt")
            Text.IO.writeFile (directory </> "h.txt") (Text.take 20 whole)
            readHandoff (directory </> "h.txt") "run" >>= \outcome -> assertBool "partial handoff refused" (either (const True) (const False) outcome)
            -- Supervisor death: after the owner is retired its lock is stale, never taken over silently.
            _ <- retireOwned family
            _ <- waitOwned family
            lockState lock >>= (@?= LockStale (familyToken (ownedIdentity family)))
    ]

captureOutcomes :: TestTree
captureOutcomes =
  testGroup
    "Phase 299.3 160.2.v2.capture"
    [ testCase "retained assertion control" $ do
        -- Missing and stale readers refuse.
        let budget = Budget Map.empty (Map.fromList [(MemoryBytes, 10)]) 1000
        admitReadings budget [] @?= Left [MissingMeasurement MemoryBytes Available]
        admitReadings budget [Reading MemoryBytes Available (Just "50") 5000]
          @?= Left [StaleMeasurement MemoryBytes Available]
        -- A silent child has complete, empty streams.
        withChild (limits 100000 400000) "exit 0" $ \family _ -> do
          result <- waitOwned family
          (resultStdout result, resultStderr result, resultStdoutState result) @?= ("", "", ReaderComplete)
        -- A saturated stream is truncated and its exit is retained.
        withChild (limits 1000 100000) "yes o | head -c 100000; exit 5" $ \family _ -> do
          result <- waitOwned family
          resultStdoutState result @?= ReaderTruncated
          resultExit result @?= resultExit result
          classifyResult result @?= ChildFailure 5
        -- TERM then KILL: a TERM-ignoring child ends by KILL within the bound.
        withChild (limits 100000 400000) "trap '' TERM; while :; do sleep 1; done" $ \family _ -> do
          threadDelay 300000
          retired <- retireOwned family
          (escalatedToKill retired, remainingMembers retired) @?= (True, [])
    ]

preserveState :: TestTree
preserveState =
  testGroup
    "Phase 299.3 160.2.v3.preserve"
    [ testCase "retained assertion control" $
        withSystemTempDirectory "jitml-preserve" $ \directory -> do
          Text.IO.writeFile (directory </> "model.bin") "original weights"
          Text.IO.writeFile (directory </> "state.json") "{\"step\":1}"
          before <- summarizeDirectory directory
          after <- summarizeDirectory directory
          compareSummaries (Just before) (Just after) @?= Right ()
          -- A controlled failure alters one file: the original change is named.
          Text.IO.writeFile (directory </> "state.json") "{\"step\":2}"
          changed <- summarizeDirectory directory
          compareSummaries (Just before) (Just changed) @?= Left (OriginalChanged ["state.json"])
          -- A missing before summary is not reconstructed from a later probe.
          compareSummaries Nothing (Just changed) @?= Left MissingBefore
          compareSummaries (Just before) Nothing @?= Left MissingAfter
    ]

safetyLoss :: TestTree
safetyLoss =
  testGroup
    "Phase 299.3 160.2.d3.safety"
    [ testCase "retained assertion control" $ do
        -- Supervisor and safety-reader loss are distinct from observer loss and outrank it.
        diagnoseLoss False True False @?= SupervisorLoss
        diagnoseLoss True False False @?= SafetyReaderLoss
        diagnoseLoss True True False @?= ObserverLoss
        assertBool
          "all three kinds differ"
          (SupervisorLoss /= SafetyReaderLoss && SafetyReaderLoss /= ObserverLoss)
        forM_ [OwnerLost, SafetyReaderLost] $ \expected ->
          withSystemTempDirectory "jitml-app-state" $ \appState ->
            withAuthorities $ \owner reader ->
              withChild (limits 100000 400000) "sleep 30" $ \unrelated _ ->
                withChild (limits 100000 400000) "sleep 30" $ \family directory -> do
                  Text.IO.writeFile (appState </> "app-state.txt") "original"
                  before <- summarizeDirectory appState
                  supervisor <- supervise 2000000 owner reader family
                  let victim = if expected == OwnerLost then owner else reader
                  signalProcessGroup sigKILL (fromIntegral (familyPid (ownedIdentity victim)))
                  waitOwned victim >>= (\result -> classifyResult result @?= SignalExit 9)
                  receipt <- boundedAwait supervisor
                  supervisionEnd receipt @?= expected
                  supervisionPersistenceError receipt @?= Nothing
                  let retired = supervisionRetirement receipt
                      failedReading =
                        if expected == OwnerLost then supervisionOwnerReading receipt else supervisionSafetyReading receipt
                      survivingReading =
                        if expected == OwnerLost then supervisionSafetyReading receipt else supervisionOwnerReading receipt
                  failedReading @?= Left "StalePid"
                  survivingReading @?= Right ()
                  remainingMembers retired @?= []
                  processIsAlive (familyPid (ownedIdentity family)) >>= (@?= False)
                  processIsAlive (familyPid (ownedIdentity unrelated)) >>= (@?= True)
                  persisted <- Text.IO.readFile (directory </> "supervision.txt")
                  assertBool "the failed observation is persisted" ("StalePid" `Text.isInfixOf` persisted)
                  let failed =
                        mkFailedObservation
                          (Just "last-sample")
                          (ReaderIncomplete (Text.pack (show failedReading)))
                          1000
                          (Just retired)
                          "run"
                          10
                  fmap classifyStop' (failedStop failed) @?= Just []
                  after <- summarizeDirectory appState
                  compareSummaries (Just before) (Just after) @?= Right ()
    ]
 where
  classifyStop' = remainingMembers

supervisionDeadline :: TestTree
supervisionDeadline =
  testGroup
    "Phase 299.3 278.1.rem.supervision"
    [ testCase "retained assertion control" $ do
        -- Bound to the full row deadline; a short maintenance watch is insufficient.
        bindDeadline 3600000000 3600000000 @?= Right 3600000000
        bindDeadline 3600000000 60000000 @?= Left (WatchShorterThanDeadline 60000000 3600000000)
        bindDeadline 0 5 @?= Left NonPositiveDeadline
        mkSupervisionConfig 1000000 60000 1000
          @?= Left (InvalidSupervisionDeadline (WatchShorterThanDeadline 60000 1000000))
        mkSupervisionConfig 1000000 1000000 0 @?= Left InvalidSupervisionPoll
        mkSupervisionConfig 1000000 1000000 1000001 @?= Left InvalidSupervisionPoll
        withAuthorities $ \owner reader -> do
          config <- either (assertFailure . show) pure (mkSupervisionConfig 1000000 1000000 1000)
          manifest <- either (assertFailure . show) pure (mkManifest fields)
          refused <- startSupervision config manifest (ownedIdentity owner) (ownedIdentity reader) owner
          case refused of
            Left SharedSupervisionIdentity -> pure ()
            _ -> assertFailure "owner and work must be independent processes"
          processIsAlive (familyPid (ownedIdentity owner)) >>= (@?= True)
          withChild (limits 100000 400000) "exit 0" $ \worker _ -> do
            _ <- waitOwned worker
            started <-
              startSupervision
                config
                manifest
                (ownedIdentity owner) {familyToken = "forged"}
                (ownedIdentity reader)
                worker
            supervisor <- either (assertFailure . show) pure started
            receipt <- boundedAwait supervisor
            supervisionEnd receipt @?= OwnerLost
            supervisionOwnerReading receipt @?= Left "StalePid"
            supervisionSafetyReading receipt @?= Right ()
            processIsAlive (familyPid (ownedIdentity owner)) >>= (@?= True)
            processIsAlive (familyPid (ownedIdentity reader)) >>= (@?= True)
        let original = Preserved [11, 12] "work-1" "bars-1" "index-1"
        verifyPreserved original original @?= Right ()
        verifyPreserved original original {preservedSeeds = [11]} @?= Left (PreservedChanged "seeds")
        verifyPreserved original original {preservedBars = "bars-2"} @?= Left (PreservedChanged "bars")
        verifyPreserved original original {preservedIndex = "index-2"}
          @?= Left (PreservedChanged "served index")
    ]
