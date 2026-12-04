{-# LANGUAGE OverloadedStrings #-}

-- | Controls for controlled interruption and original-data readback (Phase
-- 296.2). Group and case names are the independently listed identities of the
-- planned routes. The "real" cases read the receipts written by an actual run of
-- @bootstrap/vm-lifecycle-probe.sh@ against a dedicated throwaway Colima profile:
-- without them the lane fails by design, it does not vacuously pass.
module VmLifecycleControls
  ( preservationRefusals
  , restoreReadback
  , publicationInvalidated
  , failureRetention
  , stateAcrossTeardown
  , originalProof
  , recoveryReadback
  )
where

import Data.Text (Text)
import Data.Text qualified as Text
import Data.Text.IO qualified as Text.IO
import System.Directory (doesFileExist)
import Test.Tasty (TestTree, testGroup)
import Test.Tasty.HUnit (assertBool, assertFailure, testCase, (@?=))

import JitML.Product.SourceDigest qualified as ProbeSource

import JitML.Cluster.VmLifecycleReceipt

receiptPath :: FilePath
receiptPath = ".build/runtime/vm-lifecycle/receipt.txt"

failurePath :: FilePath
failurePath = ".build/runtime/vm-lifecycle/receipt.failure.txt"

readReceipt :: FilePath -> IO Text
readReceipt path = do
  exists <- doesFileExist path
  if exists
    then Text.IO.readFile path
    else
      assertFailure
        ("missing " <> path <> ": run bootstrap/vm-lifecycle-probe.sh as an explicit operator step")
        >> pure ""

realReceipt :: IO LifecycleReceipt
realReceipt = do
  content <- readReceipt receiptPath
  case parseLifecycleReceipt content of
    Right receipt -> do
      expected <- ProbeSource.computeVmProbeCodeStampIn "." >>= either (fail . Text.unpack) pure
      judgeProducer (ProbeSource.vmProbeCodeSha256 expected) (helperProducer (receiptHelper receipt))
        @?= Right ()
      judgeResources receipt @?= Right ()
      pure receipt
    Left problem -> assertFailure ("the lifecycle receipt is not accepted: " <> show problem) >> fail "unreachable"

preservationRefusals :: TestTree
preservationRefusals =
  testGroup
    "Phase 296.2 43.2.v1.preservation"
    [ testCase "retained assertion control" $ do
        -- Independent fixtures: every unsafe shape is refused, the sound one is not.
        content <- readReceipt receiptPath
        case parseLifecycleReceipt content of
          Right receipt -> do
            judgeRestore receipt {receiptRestored = Text.replicate 64 "f"} @?= Left OriginalNotRestored
            judgeRestore receipt {receiptOriginal = "", receiptRestored = ""} @?= Left OriginalNotRestored
            judgePublication receipt {receiptPublicationInvalidated = False}
              @?= Left PublicationNotInvalidated
            judgeRetirement receipt {receiptVmDeleted = False} @?= Left (VmNotRetired "not deleted")
            judgeProtected receipt {receiptProtectedRunning = False} @?= Left ProtectedProfileTouched
            judgeRestore receipt @?= Right ()
            judgeResources receipt @?= Right ()
            judgeResources receipt {receiptAutoActivation = True} @?= Left VmBudgetMismatch
            judgeResources receipt {receiptVmCpus = 1} @?= Left VmBudgetMismatch
            judgeResources receipt {receiptContextEndpoint = "unix:///default/docker.sock"}
              @?= Left VmBudgetMismatch
            judgeResources receipt {receiptHelper = (receiptHelper receipt) {helperMemory = 1}}
              @?= Left HelperLimitsMismatch
            judgeRetirement receipt {receiptStopExit = 1} @?= Left (VmNotRetired "stop or delete failed")
          Left problem -> assertFailure (show problem)
        parseLifecycleReceipt "" @?= Left ReceiptPartial
        parseLifecycleReceipt (Text.take 80 content) @?= Left ReceiptPartial
        parseLifecycleReceipt (Text.replace "snapshot-generation 1" "snapshot-generation 9" content)
          @?= Left DigestMismatch
    ]

restoreReadback :: TestTree
restoreReadback =
  testGroup
    "Phase 296.2 43.2.v2.restore"
    [ testCase "retained assertion control" $ do
        receipt <- realReceipt
        judgeRestore receipt @?= Right ()
        receiptGeneration receipt @?= 1
        assertBool "the original digest is a SHA-256" (Text.length (receiptOriginal receipt) == 64)
        receiptRestored receipt @?= receiptOriginal receipt
    ]

publicationInvalidated :: TestTree
publicationInvalidated =
  testGroup
    "Phase 296.2 43.2.v2.invalidate"
    [ testCase "retained assertion control" $ do
        receipt <- realReceipt
        judgePublication receipt @?= Right ()
        judgeRetirement receipt @?= Right ()
        receiptProfile receipt @?= "jitml-probe"
        assertBool
          "the VM was up for a finite, bounded time"
          (receiptFinished receipt - receiptStarted receipt < 600)
    ]

failureRetention :: TestTree
failureRetention =
  testGroup
    "Phase 296.2 43.2.v3.failure"
    [ testCase "retained assertion control" $ do
        content <- readReceipt failurePath
        case parseFailureReceipt content of
          Right failed -> do
            failureStep failed @?= "injected"
            assertBool "the command exit status is retained" (failureExit failed /= 0)
            assertBool "the command error text is retained" (not (Text.null (failureError failed)))
            failureProfileAbsent failed @?= True
            judgeFailureRetirement failed @?= Right ()
            judgeFailureRetirement failed {failureCleanup = "stop incomplete"}
              @?= Left (VmNotRetired "failure cleanup incomplete")
            expected <- ProbeSource.computeVmProbeCodeStampIn "." >>= either (fail . Text.unpack) pure
            judgeProducer (ProbeSource.vmProbeCodeSha256 expected) (failureProducer failed) @?= Right ()
          Left problem -> assertFailure (show problem)
        parseFailureReceipt (Text.replace "injected" "start" content) @?= Left DigestMismatch
    ]

stateAcrossTeardown :: TestTree
stateAcrossTeardown =
  testGroup
    "Phase 296.2 43.2.d1.state"
    [ testCase "retained assertion control" $ do
        receipt <- realReceipt
        assertBool "readiness was actually observed" (not (Text.null (receiptVmReady receipt)))
        judgeRestore receipt @?= Right ()
        judgePublication receipt @?= Right ()
        judgeRetirement receipt @?= Right ()
    ]

originalProof :: TestTree
originalProof =
  testGroup
    "Phase 296.2 43.2.d4.proof"
    [ testCase "retained assertion control" $ do
        receipt <- realReceipt
        assertBool "the original summary is retained" (not (Text.null (receiptOriginal receipt)))
        assertBool "the after summary is retained" (not (Text.null (receiptRestored receipt)))
        -- A later readback cannot repair a missing original: with the original
        -- summary absent the proof is refused even though a restored digest exists.
        judgeRestore receipt {receiptOriginal = ""} @?= Left OriginalNotRestored
    ]

recoveryReadback :: TestTree
recoveryReadback =
  testGroup
    "Phase 296.2 278.1.rem.recovery-readback"
    [ testCase "retained assertion control" $ do
        receipt <- realReceipt
        judgeRestore receipt @?= Right ()
        -- Protected state: the operator-owned profile kept running throughout.
        judgeProtected receipt @?= Right ()
    ]
