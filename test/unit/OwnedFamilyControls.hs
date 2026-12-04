{-# LANGUAGE OverloadedStrings #-}

-- | Controls for owned process families (Phases 293.1 and 293.2). The group and
-- case names are the independently listed identities of the planned routes.
module OwnedFamilyControls
  ( finiteExits
  , boundedCapture
  , ownershipIdentity
  , operationalPolicy
  , ownedRetirement
  , observerHandoff
  , captureFailures
  )
where

import Control.Concurrent (forkIO, killThread, threadDelay)
import Control.Exception (IOException, finally, try)
import Control.Monad (replicateM_, void)
import Data.ByteString qualified as ByteString
import Data.Text (Text)
import Data.Text qualified as Text
import Data.Text.IO qualified as Text.IO
import System.Directory (createDirectory, doesFileExist, getFileSize, getSymbolicLinkTarget)
import System.Exit (ExitCode (..))
import System.FilePath (takeFileName, (</>))
import System.IO.Temp (withSystemTempDirectory)
import System.Posix.Process (getProcessID)
import System.Timeout (timeout)
import Test.Tasty (TestTree, testGroup)
import Test.Tasty.HUnit (assertBool, assertFailure, testCase, (@?=))

import JitML.Plan.Plan (planIdText, refinePlanIdText)
import JitML.Sub.OwnedFamily
import JitML.Sub.Subprocess (Subprocess, subprocess)

finiteExits :: TestTree
finiteExits =
  testGroup
    "Phase 293.1 finite exits"
    [ testCase "zero exit retains exact status and complete streams" $
        withFamily generous "echo out; echo err >&2" $ \family -> do
          result <- waitOwned family
          resultExit result @?= ExitSuccess
          resultStdout result @?= "out\n"
          resultStderr result @?= "err\n"
          (resultStdoutState result, resultStderrState result) @?= (ReaderComplete, ReaderComplete)
    , testCase "nonzero exit retains exact status and complete streams" $
        withFamily generous "echo out; echo err >&2; exit 3" $ \family -> do
          result <- waitOwned family
          resultExit result @?= ExitFailure 3
          (resultStdout result, resultStderr result) @?= ("out\n", "err\n")
    , testCase "silent child retains exact status and empty streams" $
        withFamily generous "exit 0" $ \family -> do
          result <- waitOwned family
          resultExit result @?= ExitSuccess
          (resultStdout result, resultStderr result) @?= ("", "")
    , testCase "exit during observation retains the actual terminal result" $
        withFamily generous "sleep 0.2; exit 5" $ \family -> do
          result <- waitOwned family
          resultExit result @?= ExitFailure 5
          persisted <- readPersistedResult (ownedDirectory family)
          fmap fst persisted @?= Just (ExitFailure 5)
    ]

boundedCapture :: TestTree
boundedCapture =
  testGroup
    "Phase 293.1 bounded capture"
    [ testCase "simultaneous stdout and stderr floods complete without deadlock"
        $ withFamily
          generous
          "yes o | head -c 3000000 & yes e | head -c 3000000 >&2; wait"
        $ \family -> do
          completed <- timeout 60000000 (waitOwned family)
          case completed of
            Nothing -> assertFailure "simultaneous floods deadlocked"
            Just result -> do
              Text.length (resultStdout result) @?= 3000000
              Text.length (resultStderr result) @?= 3000000
              resultExit result @?= ExitSuccess
    , testCase "disk backed stream capture respects its configured bounds" $
        withFamilyLimits (limitsOf 1000 1000 100000 500000) "yes o | head -c 100000" $ \family -> do
          result <- waitOwned family
          resultStdoutState result @?= ReaderTruncated
          size <- getFileSize (ownedDirectory family </> "stdout.bin")
          size @?= 1000
          resultExit result @?= ExitSuccess
    ]

ownershipIdentity :: TestTree
ownershipIdentity =
  testGroup
    "Phase 293.1 ownership identity"
    [ testCase "wrong ownership identity is refused" $
        withFamily generous "sleep 30" $ \family -> do
          let identity = ownedIdentity family
          verifyOwnership identity identity >>= (@?= Right ())
          verifyOwnership identity identity {familyToken = "not-the-token"} >>= (@?= Left WrongIdentity)
    , testCase "stale PID is refused as ownership proof" $ do
        withFamily generous "exit 0" $ \family -> do
          _ <- waitOwned family
          let identity = ownedIdentity family
          verifyOwnership identity identity >>= (@?= Left StalePid)
        -- A live process that is not the owned child (here, this test process)
        -- does not carry the launch token and is refused as ownership proof.
        withFamily generous "sleep 30" $ \family -> do
          ownPid <- fromIntegral <$> getProcessID
          let identity = (ownedIdentity family) {familyPid = ownPid}
          verifyOwnership identity identity >>= (@?= Left StalePid)
    , testCase "owned identity survives live exec transitions" $
        withSystemTempDirectory "jitml-owned-exec" $ \directory -> do
          let script = directory </> "reexec.sh"
          writeFile script "exec /bin/sh \"$0\"\n"
          withCommand generous (subprocess "sh" [Text.pack script]) $ \family -> do
            let identity = ownedIdentity family
            checked <-
              timeout 10000000 $
                replicateM_ 5000 (verifyOwnership identity identity >>= (@?= Right ()))
            checked @?= Just ()
            processIsAlive (familyPid identity) >>= (@?= True)
            verifyOwnership identity identity {familyToken = "not-the-token"} >>= (@?= Left WrongIdentity)
    , testCase "empty live environment refuses within a bounded observation" $
        withCommand generous (subprocess "env" ["-i", "sleep", "30"]) $ \family -> do
          let identity = ownedIdentity family
              proc = "/proc" </> show (familyPid identity)
              awaitPayload = do
                target <- try (getSymbolicLinkTarget (proc </> "exe")) :: IO (Either IOException FilePath)
                case target of
                  Right path | takeFileName path == "sleep" -> pure ()
                  _ -> threadDelay 1000 >> awaitPayload
          timeout 1000000 awaitPayload >>= (@?= Just ())
          ByteString.readFile (proc </> "environ") >>= (@?= ByteString.empty)
          timeout 1000000 (verifyOwnership identity identity) >>= (@?= Just (Left StalePid))
          processIsAlive (familyPid identity) >>= (@?= True)
    ]

operationalPolicy :: TestTree
operationalPolicy =
  testGroup
    "Phase 293.1 operational policy"
    [ testCase "operational limits do not alter numerical budget or PlanId" $ do
        plan <- either (assertFailure . Text.unpack) pure (refinePlanIdText (Text.replicate 64 "a"))
        let before = planIdText plan
            first = limitsOf 1000 1000 5000 100000
            second = limitsOf 9000 9000 90000 900000
        assertBool "different limits are different operational records" (first /= second)
        assertBool
          "limits carry no plan identity"
          (not (before `Text.isInfixOf` Text.pack (show first <> show second)))
        planIdText plan @?= before
    , testCase "numerical identity does not authorize process ownership" $ do
        plan <- either (assertFailure . Text.unpack) pure (refinePlanIdText (Text.replicate 64 "b"))
        withFamily generous "sleep 30" $ \family -> do
          let identity = ownedIdentity family
          verifyOwnership identity identity {familyToken = planIdText plan} >>= (@?= Left WrongIdentity)
    , testCase "invalid operational resource limits are refused" $ do
        mkOperationalLimits 0 1 1 1 @?= Left (NonPositiveLimit "stdout bytes")
        mkOperationalLimits 1 0 1 1 @?= Left (NonPositiveLimit "stderr bytes")
        mkOperationalLimits 1 1 (-5) 1 @?= Left (NonPositiveLimit "disk bytes")
        mkOperationalLimits 1 1 1 0 @?= Left (NonPositiveLimit "grace microseconds")
        assertBool
          "valid limits are accepted"
          (either (const False) (const True) (mkOperationalLimits 1 1 1 1))
    ]

ownedRetirement :: TestTree
ownedRetirement =
  testGroup
    "Phase 293.2 owned retirement"
    [ testCase "TERM ignoring owned child receives bounded KILL escalation" $
        withFamilyLimits (limitsOf 100000 100000 1000000 300000) "trap '' TERM; while :; do sleep 1; done" $ \family -> do
          threadDelay 300000
          retired <- retireOwned family
          escalatedToKill retired @?= True
          remainingMembers retired @?= []
    , testCase "owned descendant is retired with its parent" $
        withSystemTempDirectory "jitml-descendant" $ \marker -> do
          let pidFile = marker </> "descendant.pid"
              script = Text.pack ("sleep 60 & echo $! > " <> pidFile <> "; wait")
          withFamilyLimits (limitsOf 100000 100000 1000000 1000000) script $ \family -> do
            descendant <- readPidFile pidFile
            alive <- processIsAlive descendant
            alive @?= True
            retired <- retireOwned family
            remainingMembers retired @?= []
            gone <- processIsAlive descendant
            gone @?= False
    , testCase "independent unrelated process remains alive" $
        -- The unrelated process is its own family in its own session: retiring
        -- one family must never signal the other.
        withFamily generous "sleep 60" $ \unrelated ->
          withFamily generous "sleep 60" $ \owned -> do
            threadDelay 200000
            _ <- retireOwned owned
            survivor <- processIsAlive (familyPid (ownedIdentity unrelated))
            survivor @?= True
    ]

observerHandoff :: TestTree
observerHandoff =
  testGroup
    "Phase 293.2 observer handoff"
    [ testCase "observer disconnect leaves owned child running" $
        withFamily generous "sleep 1; echo done" $ \family -> do
          observer <- forkIO (void (waitOwned family))
          threadDelay 100000
          killThread observer
          alive <- processIsAlive (familyPid (ownedIdentity family))
          alive @?= True
          result <- waitOwned family
          resultExit result @?= ExitSuccess
    , testCase "reconnected observer retrieves the same identity and result" $
        withFamily generous "echo hello; exit 4" $ \family -> do
          _ <- waitOwned family
          identity <- readPersistedIdentity (ownedDirectory family)
          identity @?= Just (ownedIdentity family)
          persisted <- readPersistedResult (ownedDirectory family)
          persisted @?= Just (ExitFailure 4, "hello\n")
    ]

captureFailures :: TestTree
captureFailures =
  testGroup
    "Phase 293.2 capture failures"
    [ testCase "reader failure retains primary child failure and stop result" $
        withSystemTempDirectory "jitml-owned-family" $ \directory -> do
          createDirectory (directory </> "stdout.bin")
          family <- launchOwned generous directory (subprocess "sh" ["-c", "echo x; exit 3"])
          result <- waitOwned family
          resultExit result @?= ExitFailure 3
          assertBool
            "the stdout reader's own failure is retained"
            (case resultStdoutState result of ReaderFailed _ -> True; _ -> False)
          retired <- retireOwned family
          (retiredByTerm retired, remainingMembers retired) @?= (True, [])
    , testCase "bounded output exhaustion retains primary child failure and stop result" $
        withFamilyLimits (limitsOf 1000 1000 100000 500000) "yes o | head -c 100000; exit 7" $ \family -> do
          result <- waitOwned family
          resultExit result @?= ExitFailure 7
          resultStdoutState result @?= ReaderTruncated
          retired <- retireOwned family
          remainingMembers retired @?= []
    , testCase "bounded disk exhaustion retains primary child failure and stop result" $
        withFamilyLimits (limitsOf 200000 200000 500 500000) "yes o | head -c 100000; exit 9" $ \family -> do
          result <- waitOwned family
          resultExit result @?= ExitFailure 9
          resultStdoutState result @?= ReaderDiskExhausted
          retired <- retireOwned family
          remainingMembers retired @?= []
    ]

generous :: OperationalLimits
generous = limitsOf 20000000 20000000 40000000 1000000

limitsOf :: Int -> Int -> Int -> Int -> OperationalLimits
limitsOf stdoutBytes stderrBytes diskBytes graceMicros =
  either (error . show) id (mkOperationalLimits stdoutBytes stderrBytes diskBytes graceMicros)

withFamily :: OperationalLimits -> Text -> (OwnedFamily -> IO a) -> IO a
withFamily = withFamilyLimits

withFamilyLimits :: OperationalLimits -> Text -> (OwnedFamily -> IO a) -> IO a
withFamilyLimits limits script = withCommand limits (subprocess "sh" ["-c", script])

withCommand :: OperationalLimits -> Subprocess -> (OwnedFamily -> IO a) -> IO a
withCommand limits command action =
  withSystemTempDirectory "jitml-owned-family" $ \directory -> do
    family <- launchOwned limits directory command
    action family `finally` (retireOwned family >> waitOwned family)

-- | A pid written by the child, polled until the child has written it.
readPidFile :: FilePath -> IO Int
readPidFile path = go (100 :: Int)
 where
  go 0 = assertFailure "the descendant pid was never written" >> pure 0
  go remaining = do
    exists <- doesFileExist path
    content <- if exists then Text.IO.readFile path else pure ""
    case Text.lines content of
      first : _ | [(pid, "")] <- reads (Text.unpack first) -> pure pid
      _ -> threadDelay 50000 >> go (remaining - 1)
