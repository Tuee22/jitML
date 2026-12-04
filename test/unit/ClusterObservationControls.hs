{-# LANGUAGE OverloadedStrings #-}

-- | Controls for the admitted-cluster observations (Phase 297.2). The group and
-- case names are the independently listed identities of the planned routes. The
-- cases read the receipt written by an actual run of
-- @bootstrap/vm-cluster-probe.sh@ (a real Kind cluster in a throwaway Colima
-- profile): without it the lane fails by design, it does not vacuously pass.
module ClusterObservationControls
  ( observeCaps
  , retireWindow
  , effectiveLimits
  , resourceRefusal
  )
where

import Control.Monad (forM_)
import Data.Either (isLeft)
import Data.Text (Text)
import Data.Text qualified as Text
import Data.Text.Encoding qualified as Text.Encoding
import Data.Text.IO qualified as Text.IO
import System.Directory (doesFileExist)
import Test.Tasty (TestTree, testGroup)
import Test.Tasty.HUnit (assertBool, assertFailure, testCase, (@?=))

import JitML.Cluster.KindObservationReceipt
import JitML.Cluster.VmLifecycleReceipt qualified as RawReceipt
import JitML.Product.SourceDigest qualified as ProbeSource
import JitML.Product.ValidationRecord qualified as ProbeRecord
import JitML.Sub.Render (renderSubprocess)
import JitML.Sub.Subprocess (subprocess)
import JitML.Sub.TerminalOutcome (TerminalOutcome (..), isCompletedSuccess, outcomeLabel)
import JitML.Substrate (Substrate (LinuxCPU))

receiptPath :: FilePath
receiptPath = ".build/runtime/vm-lifecycle/cluster-receipt.txt"

policyNodeMemory :: Integer
policyNodeMemory = 3221225472

realObservation :: IO KindObservation
realObservation = do
  exists <- doesFileExist receiptPath
  if not exists
    then
      assertFailure
        ("missing " <> receiptPath <> ": run bootstrap/vm-cluster-probe.sh as an explicit operator step")
        >> fail "unreachable"
    else do
      content <- Text.IO.readFile receiptPath
      case parseKindObservation content of
        Right observation -> do
          before <- ProbeSource.computeClusterProbeCodeStampIn "." >>= either (fail . Text.unpack) pure
          judgeProducer (ProbeSource.vmProbeCodeSha256 before) observation @?= Right ()
          judgeProducer (Text.replicate 64 "0") observation @?= Left (NotReady "stale cluster producer")
          judgeEffectiveLimits observation @?= Right ()
          pure observation
        Left problem -> assertFailure ("the cluster receipt is not accepted: " <> show problem) >> fail "unreachable"

content' :: IO Text
content' = Text.IO.readFile receiptPath

observeCaps :: TestTree
observeCaps =
  testGroup
    "Phase 297.2 51.2.v2.observe"
    [ testCase "retained assertion control" $ do
        observation <- realObservation
        judgeCaps policyNodeMemory observation @?= Right ()
        judgeReadiness observation @?= Right ()
        judgeCaps policyNodeMemory observation {obsNodeCpuNano = 1000000000}
          @?= Left (NotReady "node CPU cap")
        judgeCaps policyNodeMemory observation {obsNodePids = 0} @?= Left (NotReady "node PID cap")
        assertBool
          "the client and helper coexisted"
          (obsClientReady observation && obsHelperReady observation)
        -- Independent negatives: a different policy, an unready node, an unready helper.
        judgeCaps (policyNodeMemory * 2) observation
          @?= Left (CapMismatch policyNodeMemory (policyNodeMemory * 2))
        judgeReadiness observation {obsNodeReady = False} @?= Left (NotReady "node")
        judgeReadiness observation {obsHelperReady = False} @?= Left (NotReady "helper")
    ]

retireWindow :: TestTree
retireWindow =
  testGroup
    "Phase 297.2 51.2.v3.retire"
    [ testCase "retained assertion control" $ do
        observation <- realObservation
        judgeWindow observation @?= Right ()
        assertBool
          "reversed interval refuses"
          (isLeft (judgeWindow observation {obsFinished = obsStarted observation}))
        judgeKindRetirement observation {obsContextUnchanged = False}
          @?= Left (NotRetired "global context changed")
        judgeKindRetirement observation @?= Right ()
        failed <- Text.IO.readFile ".build/runtime/vm-lifecycle/cluster-receipt.failure.txt"
        failureBody <- either (fail . show) pure (RawReceipt.verifiedBody failed)
        take 1 failureBody @?= ["jitml-vm-cluster-failure-v2"]
        RawReceipt.fieldOf failureBody "producer-sha256" @?= Right (obsProducer observation)
        RawReceipt.fieldOf failureBody "step" @?= Right "injected-node"
        RawReceipt.fieldOf failureBody "cleanup" @?= Right "complete"
        RawReceipt.boolField failureBody "profile-absent-after" @?= Right True
        assertBool
          "the observation window was finite"
          (obsFinished observation - obsStarted observation < 1800)
        -- CPU idleness alone is not a way to close the window; an unretired VM is refused.
        judgeWindow observation {obsWindowClosedBy = "cpu-idle"} @?= Left (WindowNotDeadline "cpu-idle")
        judgeKindRetirement observation {obsVmStopped = False} @?= Left (NotRetired "vm stop")
        judgeKindRetirement observation {obsHelpersDeleted = False} @?= Left (NotRetired "helpers")
        judgeKindRetirement observation {obsProtectedRunning = False}
          @?= Left (NotRetired "protected profile stopped")
    ]

effectiveLimits :: TestTree
effectiveLimits =
  testGroup
    "Phase 297.2 51.2.d2.effective"
    [ testCase "retained assertion control" $ do
        observation <- realObservation
        -- The actual runtime cap is the policy and swap is bounded by the same cap
        -- (observed, not inferred from a literal); the advertisement is recorded.
        obsNodeMemoryCap observation @?= policyNodeMemory
        obsNodeMemorySwap observation @?= obsNodeMemoryCap observation
        judgeCaps policyNodeMemory observation @?= Right ()
        judgeCaps policyNodeMemory observation {obsNodeMemorySwap = 2 * policyNodeMemory}
          @?= Left UnboundedSwap
        judgeEffectiveLimits observation @?= Right ()
        forM_
          [ observation {obsKernelMemory = 0}
          , observation {obsKernelSwap = 1}
          , observation {obsKernelCpuMilli = 0}
          , observation {obsKernelPids = 0}
          , observation {obsClientMemory = 0}
          , observation {obsClientSwap = 1}
          , observation {obsClientCpuMilli = 0}
          , observation {obsClientPids = 0}
          , observation {obsHelperMemory = 0}
          , observation {obsHelperSwap = 1}
          , observation {obsHelperCpuMilli = 0}
          , observation {obsHelperPids = 0}
          , observation {obsAncestryVerified = False}
          , observation {obsPrestartVerified = False}
          , observation {obsAllocatableVerified = False}
          , observation {obsControlsPassed = False}
          ]
          $ \invalid -> assertBool "resource drift or incomplete reader refuses" (isLeft (judgeEffectiveLimits invalid))
        let marker = ProbeSource.clusterProbeCodeMarker
            digest = Text.replicate 64 "a"
        ProbeSource.clusterProbeCodeFromOutput (marker <> digest)
          @?= Right (ProbeSource.VmProbeCodeStamp digest)
        forM_
          [ ""
          , marker <> "bad"
          , ProbeSource.vmProbeCodeMarker <> digest
          , marker <> digest <> "\n" <> marker <> digest
          ]
          $ \invalid ->
            assertBool
              "producer marker must be unique and canonical"
              (isLeft (ProbeSource.clusterProbeCodeFromOutput invalid))
        assertBool
          "297.2 is a published selection scope"
          (any ((== "297.2") . ProbeRecord.selectionScopeSprint) ProbeRecord.selectionScopes)
        code <- ProbeSource.computeClusterProbeCodeStampIn "." >>= either (fail . Text.unpack) pure
        source <- ProbeSource.computeSourceStampIn "." >>= either (fail . Text.unpack) pure
        forM_ (filter ((== "297.2") . ProbeRecord.selectionScopeSprint) ProbeRecord.selectionScopes) $ \scope -> do
          let output =
                ProbeRecord.inventoryTestMarker
                  <> digest
                  <> "\n"
                  <> marker
                  <> ProbeSource.vmProbeCodeSha256 code
                  <> "\n"
              command =
                renderSubprocess
                  (subprocess "cabal" ["test", "jitml-unit", "--test-options", ProbeRecord.selectionScopeOption scope])
              makeRecord observed =
                either (fail . show) pure $
                  ProbeRecord.mkValidationRecord
                    ProbeRecord.JitmlUnit
                    LinuxCPU
                    command
                    digest
                    source
                    ( ProbeRecord.EvidencePassed
                        (ProbeRecord.sha256Hex (Text.Encoding.encodeUtf8 observed))
                        (ProbeRecord.sha256Hex "")
                    )
          record <- makeRecord output
          selection <-
            maybe
              (fail "missing producer-bound cluster selection")
              pure
              (ProbeRecord.selectionScopeEvidenceBytes scope record output)
          ProbeRecord.selectionScopeEvidenceMatches scope record selection @?= True
          ProbeRecord.selectionScopeProbeCode selection @?= Just code
          let old =
                Text.Encoding.encodeUtf8
                  (Text.replace "\"version\":2" "\"version\":1" (Text.Encoding.decodeUtf8 selection))
          ProbeRecord.selectionScopeEvidenceMatches scope record old @?= False
          forM_
            [ ProbeRecord.inventoryTestMarker <> digest <> "\n"
            , output <> marker <> ProbeSource.vmProbeCodeSha256 code <> "\n"
            ]
            $ \invalid -> do
              invalidRecord <- makeRecord invalid
              ProbeRecord.selectionScopeEvidenceBytes scope invalidRecord invalid @?= Nothing
        assertBool
          "outer VM memory advertisement refuses"
          (isLeft (judgeCaps policyNodeMemory observation {obsAllocatableMemory = "8Gi"}))
        assertBool
          "outer VM CPU advertisement refuses"
          (isLeft (judgeCaps policyNodeMemory observation {obsAllocatableCpu = "4"}))
        -- The advertisement must also fit the admitted node application budget.
        judgeCaps policyNodeMemory observation {obsAllocatableMemory = ""} @?= Left (NotReady "allocatable")
    ]

resourceRefusal :: TestTree
resourceRefusal =
  testGroup
    "Phase 297.2 51.2.d4.refusal"
    [ testCase "retained assertion control" $ do
        observation <- realObservation
        judgeOomRefusal observation @?= Right ()
        -- Resource shortage is its own outcome, never a scientific result or success.
        let refusal = ResourceRefusal "pod exceeded its memory limit"
        assertBool "not a success" (not (isCompletedSuccess refusal))
        assertBool "not a scientific refusal" (outcomeLabel refusal /= outcomeLabel (ScientificRefusal "x"))
        judgeOomRefusal observation {obsOomReason = "Completed"} @?= Left (WrongOomEvidence "Completed")
        judgeOomRefusal observation {obsOomExitCode = 0} @?= Left (WrongOomEvidence "0")
        assertBool
          "missing OOM increment refuses"
          (isLeft (judgeOomRefusal observation {obsOomKillsAfter = obsOomKillsBefore observation}))
        assertBool
          "a different pod limit refuses"
          (isLeft (judgeOomRefusal observation {obsOomLimit = "64Mi"}))
        raw <- content'
        assertBool "tampering refuses" (isLeft (parseKindObservation (raw <> "changed\n")))
        let oldBody = Text.replace "jitml-vm-cluster-v2" "jitml-vm-cluster-v1" (Text.unlines (init (Text.lines raw)))
            oldReceipt = oldBody <> "end " <> ProbeRecord.sha256Hex (Text.Encoding.encodeUtf8 oldBody) <> "\n"
        assertBool
          "old producer receipt format refuses even with a fresh digest"
          (isLeft (parseKindObservation oldReceipt))
        assertBool "the receipt records the kill" ("oom-reason OOMKilled" `elem` linesOf raw)
    ]
 where
  linesOf = Text.lines
