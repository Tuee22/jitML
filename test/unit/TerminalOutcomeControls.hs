{-# LANGUAGE OverloadedStrings #-}

-- | Controls for typed terminal outcomes and receipts (Phases 294.1 and 294.2).
-- The group and case names are the independently listed identities of the
-- planned routes.
module TerminalOutcomeControls
  ( signalOutcomes
  , captureStates
  , partialReceiptFixtures
  , failurePrecedence
  , childRendering
  , typedTerminalOutcomes
  , failedObservation
  , primaryFailureRetention
  , atomicReceiptPublication
  )
where

import Control.Exception (finally)
import Data.Maybe (isJust)
import Data.Text (Text)
import Data.Text qualified as Text
import Data.Text.IO qualified as Text.IO
import System.Directory (createDirectory, doesFileExist)
import System.Exit (ExitCode (..))
import System.FilePath ((</>))
import System.IO.Temp (withSystemTempDirectory)
import Test.Tasty (TestTree, testGroup)
import Test.Tasty.HUnit (assertBool, assertFailure, testCase, (@?=))

import JitML.Sub.OwnedFamily
import JitML.Sub.Subprocess (subprocess)
import JitML.Sub.TerminalOutcome

signalOutcomes :: TestTree
signalOutcomes =
  testGroup
    "Phase 294.1 signal outcomes"
    [ testCase "signal exit retains the actual signal outcome" $
        withChild "kill -9 $$" $ \family -> do
          result <- waitOwned family
          classifyResult result @?= SignalExit 9
    , testCase "delayed child result remains distinct from timeout" $ do
        withChild "sleep 0.3; exit 0" $ \family -> do
          observed <- observeWithDeadline 5000000 family
          observedOutcome observed @?= CompletedSuccess
          assertBool "the delay is observed" (observedElapsedMicros observed >= 250000)
          observedStop observed @?= Nothing
        withChild "trap '' TERM; while :; do sleep 1; done" $ \family -> do
          observed <- observeWithDeadline 200000 family
          observedOutcome observed @?= OperationalTimeout
          assertBool "a timeout carries its stop result" (isJust (observedStop observed))
    ]

captureStates :: TestTree
captureStates =
  testGroup
    "Phase 294.2 capture states"
    [ testCase "failed reader remains distinct from missing stream" $ do
        streamStateOf (Just (ReaderFailed "boom")) @?= StreamFailed "boom"
        streamStateOf Nothing @?= StreamMissing
        assertBool
          "failed and missing differ"
          (streamStateOf (Just (ReaderFailed "x")) /= streamStateOf Nothing)
    , testCase "truncated stream cannot become complete success" $ do
        let result = FamilyResult ExitSuccess "partial" "" ReaderTruncated ReaderComplete
        case classifyResult result of
          CaptureFailure _ -> pure ()
          other -> assertFailure ("a truncated stream must not be success: " <> show other)
        assertBool "not a success" (not (isCompletedSuccess (classifyResult result)))
    , testCase "complete streams retain their exact bytes" $
        withChild "printf 'a\\nb\\n'; printf 'e\\n' >&2" $ \family -> do
          result <- waitOwned family
          (resultStdout result, resultStderr result) @?= ("a\nb\n", "e\n")
          classifyResult result @?= CompletedSuccess
    ]

partialReceiptFixtures :: TestTree
partialReceiptFixtures =
  testGroup
    "Phase 294.2 partial receipt fixtures"
    [ testCase "interrupted receipt fixture refuses reopening" $ do
        let whole = renderReceipt sampleRecord
            interrupted = Text.take (Text.length whole - 20) whole
            noDigest = Text.unlines (init (Text.lines whole))
        parseReceipt "run-1" interrupted @?= Left ReceiptPartial
        parseReceipt "run-1" noDigest @?= Left ReceiptPartial
        parseReceipt "run-1" "" @?= Left ReceiptPartial
    , testCase "complete receipt fixture reopens with exact identity" $
        parseReceipt "run-1" (renderReceipt sampleRecord) @?= Right sampleRecord
    ]

failurePrecedence :: TestTree
failurePrecedence =
  testGroup
    "Phase 294.1 failure precedence"
    [ testCase "body failure remains primary with every secondary failure and stop result" $ do
        let secondaries = [DiagnosticFailure "d", CleanupFailure "c"]
            report = mkTerminalReport (ChildFailure 3) secondaries Nothing
        reportPrimary report @?= ChildFailure 3
        reportSecondary report @?= secondaries
        assertBool "the report is not a success" (not (reportIsSuccess report))
    , testCase "successful body cannot hide diagnostic or cleanup failure" $ do
        assertBool
          "a diagnostic failure is not success"
          (not (reportIsSuccess (mkTerminalReport CompletedSuccess [DiagnosticFailure "d"] Nothing)))
        assertBool
          "a cleanup failure is not success"
          (not (reportIsSuccess (mkTerminalReport CompletedSuccess [CleanupFailure "c"] Nothing)))
        assertBool
          "a clean success is a success"
          (reportIsSuccess (mkTerminalReport CompletedSuccess [] Nothing))
    ]

childRendering :: TestTree
childRendering =
  testGroup
    "Phase 294.1 child rendering"
    [ testCase "failing child behind successful renderer retains child failure" $
        withChild "exit 3" $ \child ->
          withChild "cat" $ \renderer -> do
            childResult <- waitOwned child
            rendererResult <- waitOwned renderer
            classifyRendered (resultExit childResult) (resultExit rendererResult) @?= ChildFailure 3
    ]

typedTerminalOutcomes :: TestTree
typedTerminalOutcomes =
  testGroup
    "Phase 294.1 typed terminal outcomes"
    [ testCase "completed success remains distinct" $ do
        assertBool "success is a success" (isCompletedSuccess CompletedSuccess)
        assertBool "nothing else is" (not (any isCompletedSuccess others))
    , testCase "scientific refusal remains distinct" $ distinct (ScientificRefusal "r")
    , testCase "resource refusal remains distinct" $ distinct (ResourceRefusal "r")
    , testCase "operational timeout remains distinct" $ distinct OperationalTimeout
    , testCase "incomplete measurement remains distinct" $ distinct (IncompleteMeasurement "m")
    , testCase "capture failure remains distinct" $ distinct (CaptureFailure "c")
    , testCase "cancellation remains distinct" $ distinct Cancelled
    , testCase "unobserved termination cannot become success" $ do
        classifyObservedExit Nothing @?= UnobservedTermination
        assertBool "not a success" (not (isCompletedSuccess (classifyObservedExit Nothing)))
        classifyObservedExit (Just ExitSuccess) @?= CompletedSuccess
    , testCase "real signal and delayed child outcomes retain exact identity" $ do
        withChild "kill -9 $$" $ \family -> do
          result <- waitOwned family
          let record = TerminalRecord "run-s" (ownedIdentity family) (classifyResult result) 1
          recordOutcome record @?= SignalExit 9
          recordIdentity record @?= ownedIdentity family
        withChild "sleep 0.2; exit 0" $ \family -> do
          observed <- observeWithDeadline 5000000 family
          let record =
                TerminalRecord
                  "run-d"
                  (ownedIdentity family)
                  (observedOutcome observed)
                  (observedElapsedMicros observed)
          recordOutcome record @?= CompletedSuccess
          recordIdentity record @?= ownedIdentity family
    ]
 where
  others =
    [ ScientificRefusal "r"
    , ResourceRefusal "r"
    , OperationalTimeout
    , IncompleteMeasurement "m"
    , CaptureFailure "c"
    , Cancelled
    , UnobservedTermination
    , SignalExit 9
    , ChildFailure 1
    , RendererFailure 1
    ]
  distinct outcome = do
    assertBool "not a success" (not (isCompletedSuccess outcome))
    length [() | other <- others, outcomeLabel other == outcomeLabel outcome] @?= 1
    assertBool "its label differs from success" (outcomeLabel outcome /= outcomeLabel CompletedSuccess)

failedObservation :: TestTree
failedObservation =
  testGroup
    "Phase 294.2 failed observation"
    [ testCase "actual failed observation and stop result are retained" $
        withChild "trap '' TERM; while :; do sleep 1; done" $ \family -> do
          observed <- observeWithDeadline 200000 family
          let failed =
                mkFailedObservation
                  (Just "rss=900")
                  DeadlineExceeded
                  200000
                  (observedStop observed)
                  "run-f"
                  (observedElapsedMicros observed)
          failedSample failed @?= Just "rss=900"
          failedKind failed @?= DeadlineExceeded
          assertBool "the bounded stop result is retained" (isJust (failedStop failed))
    , testCase "missing failed observation is not replaced by last passing sample" $ do
        let lastHealthy = "rss=100" :: Text
            failed = mkFailedObservation Nothing (ReaderIncomplete "no data") 5000000 Nothing "run-m" 10
        failedSample failed @?= Nothing
        assertBool "the last healthy sample is not substituted" (failedSample failed /= Just lastHealthy)
    , testCase "incomplete reader remains distinct from reserve failure" $
        assertBool
          "kinds differ"
          (ReaderIncomplete "x" /= ReserveFailure "x" && ReserveFailure "x" /= DeadlineExceeded)
    , testCase "invocation identity and timing survive observation failure" $ do
        let failed = mkFailedObservation Nothing (ReserveFailure "low") 42 Nothing "run-i" 99
        failedInvocation failed @?= "run-i"
        failedElapsedMicros failed @?= 99
        failedAgeMicros failed @?= 42
    ]

primaryFailureRetention :: TestTree
primaryFailureRetention =
  testGroup
    "Phase 294.1 primary failure retention"
    [ testCase "body failure retains diagnostic capture preservation cleanup and stop failures" $ do
        let secondaries =
              [ DiagnosticFailure "d"
              , CaptureSecondary "c"
              , PreservationFailure "p"
              , CleanupFailure "k"
              , StopFailure "s"
              ]
            report = mkTerminalReport (ScientificRefusal "bad") secondaries Nothing
        reportPrimary report @?= ScientificRefusal "bad"
        reportSecondary report @?= secondaries
    , testCase "successful renderer cannot replace failing child exit" $ do
        classifyRendered (ExitFailure 3) ExitSuccess @?= ChildFailure 3
        classifyRendered (ExitFailure (-9)) ExitSuccess @?= SignalExit 9
        classifyRendered ExitSuccess (ExitFailure 2) @?= RendererFailure 2
    , testCase "preservation failure remains secondary to body failure" $ do
        let report = mkTerminalReport (ChildFailure 7) [PreservationFailure "p"] Nothing
        reportPrimary report @?= ChildFailure 7
        reportSecondary report @?= [PreservationFailure "p"]
    ]

atomicReceiptPublication :: TestTree
atomicReceiptPublication =
  testGroup
    "Phase 294.2 atomic receipt publication"
    [ testCase "complete terminal receipt is atomically published and reopened" $
        withSystemTempDirectory "jitml-receipt" $ \directory -> do
          let path = directory </> "receipt.txt"
          publishReceipt path sampleRecord
          reopenReceipt path "run-1" >>= (@?= Right sampleRecord)
          doesFileExist (path <> ".tmp") >>= (@?= False)
    , testCase "interrupted partial receipt refuses reopening" $
        withSystemTempDirectory "jitml-receipt" $ \directory -> do
          let path = directory </> "receipt.txt"
              whole = renderReceipt sampleRecord
          Text.IO.writeFile path (Text.take (Text.length whole `div` 2) whole)
          reopenReceipt path "run-1" >>= \outcome ->
            assertBool "a partial receipt is refused" (either (const True) (const False) outcome)
    , testCase "unreadable receipt cannot mint completion" $
        withSystemTempDirectory "jitml-receipt" $ \directory -> do
          let garbage = directory </> "garbage.txt"
              asDirectory = directory </> "directory.txt"
          Text.IO.writeFile garbage "\0not a receipt\0"
          createDirectory asDirectory
          reopenReceipt garbage "run-1" >>= \outcome ->
            assertBool "garbage is refused" (either (const True) (const False) outcome)
          reopenReceipt asDirectory "run-1" >>= \outcome ->
            assertBool "a directory is refused" (either (const True) (const False) outcome)
          reopenReceipt (directory </> "absent.txt") "run-1" >>= (@?= Left ReceiptMissing)
    , testCase "stale or foreign invocation receipt is refused" $
        withSystemTempDirectory "jitml-receipt" $ \directory -> do
          let path = directory </> "receipt.txt"
          publishReceipt path sampleRecord
          reopenReceipt path "run-2" >>= (@?= Left ReceiptForeign)
    ]

sampleRecord :: TerminalRecord
sampleRecord = TerminalRecord "run-1" (FamilyIdentity 4242 "9999" "token-1") (ChildFailure 3) 1234

limitsFor :: OperationalLimits
limitsFor = either (error . show) id (mkOperationalLimits 1000000 1000000 4000000 500000)

withChild :: Text -> (OwnedFamily -> IO a) -> IO a
withChild script action =
  withSystemTempDirectory "jitml-terminal" $ \directory -> do
    family <- launchOwned limitsFor directory (subprocess "sh" ["-c", script])
    action family `finally` (retireOwned family >> waitOwned family)
