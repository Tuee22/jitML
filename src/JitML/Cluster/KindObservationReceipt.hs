{-# LANGUAGE OverloadedStrings #-}

-- | The digest-checked receipt of a real Kind cluster observation (written by
-- @bootstrap/vm-cluster-probe.sh@) and the judgements the node/pod-fit controls
-- make from it: the actual hard caps match the admitted policy, readiness and
-- client/helper coexistence were observed, an over-limit pod was really killed
-- for memory (a resource refusal, not a scientific result), the finite window
-- closed by deadline and not by CPU idleness, and the helpers, cluster and named
-- VM were retired with the protected profile left running.
module JitML.Cluster.KindObservationReceipt
  ( KindObservation (..)
  , ObservationProblem (..)
  , parseKindObservation
  , judgeCaps
  , judgeReadiness
  , judgeOomRefusal
  , judgeWindow
  , judgeKindRetirement
  , judgeEffectiveLimits
  , judgeProducer
  )
where

import Data.Bifunctor (first)
import Data.Text (Text)
import Data.Text qualified as Text

import JitML.Cluster.ResourceBudget (parseCpuMilli, parseMemoryBytes)
import JitML.Cluster.VmLifecycleReceipt
  ( ReceiptProblem (..)
  , boolField
  , fieldOf
  , intField
  , verifiedBody
  )

data KindObservation = KindObservation
  { obsProfile :: !Text
  , obsNodeMemoryCap :: !Integer
  , obsNodeMemorySwap :: !Integer
  , obsNodeCpuNano :: !Integer
  , obsNodeReady :: !Bool
  , obsAllocatableMemory :: !Text
  , obsAllocatableCpu :: !Text
  , obsClientReady :: !Bool
  , obsHelperReady :: !Bool
  , obsOomLimit :: !Text
  , obsOomReason :: !Text
  , obsOomExitCode :: !Int
  , obsWindowClosedBy :: !Text
  , obsHelpersDeleted :: !Bool
  , obsClusterDeleted :: !Bool
  , obsVmStopped :: !Bool
  , obsVmDeleted :: !Bool
  , obsProfileAbsent :: !Bool
  , obsProtectedRunning :: !Bool
  , obsStarted :: !Int
  , obsFinished :: !Int
  , obsProducer :: !Text
  , obsNodePids :: !Integer
  , obsKernelMemory :: !Integer
  , obsKernelSwap :: !Integer
  , obsKernelCpuMilli :: !Integer
  , obsKernelPids :: !Integer
  , obsClientMemory :: !Integer
  , obsClientSwap :: !Integer
  , obsClientCpuMilli :: !Integer
  , obsClientPids :: !Integer
  , obsHelperMemory :: !Integer
  , obsHelperSwap :: !Integer
  , obsHelperCpuMilli :: !Integer
  , obsHelperPids :: !Integer
  , obsAncestryVerified :: !Bool
  , obsPrestartVerified :: !Bool
  , obsAllocatableVerified :: !Bool
  , obsOomKillsBefore :: !Integer
  , obsOomKillsAfter :: !Integer
  , obsContextUnchanged :: !Bool
  , obsControlsPassed :: !Bool
  }
  deriving stock (Eq, Show)

data ObservationProblem
  = Receipt ReceiptProblem
  | CapMismatch Integer Integer
  | UnboundedSwap
  | NotReady Text
  | WrongOomEvidence Text
  | WindowNotDeadline Text
  | NotRetired Text
  deriving stock (Eq, Show)

integerField :: [Text] -> Text -> Either ReceiptProblem Integer
integerField body key = toInteger <$> intField body key

parseKindObservation :: Text -> Either ObservationProblem KindObservation
parseKindObservation content = first Receipt $ do
  body <- verifiedBody content
  case body of
    "jitml-vm-cluster-v2" : _ -> pure ()
    _ -> Left (MalformedField "header")
  KindObservation
    <$> fieldOf body "profile"
    <*> integerField body "node-memory-cap-bytes"
    <*> integerField body "node-memory-swap-bytes"
    <*> integerField body "node-cpu-nano"
    <*> boolField body "node-ready"
    <*> fieldOf body "allocatable-memory"
    <*> fieldOf body "allocatable-cpu"
    <*> boolField body "client-ready"
    <*> boolField body "helper-ready"
    <*> fieldOf body "oom-limit"
    <*> fieldOf body "oom-reason"
    <*> intField body "oom-exit-code"
    <*> fieldOf body "window-closed-by"
    <*> boolField body "helpers-deleted"
    <*> boolField body "cluster-deleted"
    <*> boolField body "vm-stopped"
    <*> boolField body "vm-deleted"
    <*> boolField body "profile-absent-after"
    <*> boolField body "jitml-profile-running-after"
    <*> intField body "started"
    <*> intField body "finished"
    <*> fieldOf body "producer-sha256"
    <*> integerField body "node-pids"
    <*> integerField body "node-kernel-memory-bytes"
    <*> integerField body "node-kernel-swap-bytes"
    <*> integerField body "node-kernel-cpu-milli"
    <*> integerField body "node-kernel-pids"
    <*> integerField body "client-effective-memory-bytes"
    <*> integerField body "client-effective-swap-bytes"
    <*> integerField body "client-effective-cpu-milli"
    <*> integerField body "client-effective-pids"
    <*> integerField body "helper-effective-memory-bytes"
    <*> integerField body "helper-effective-swap-bytes"
    <*> integerField body "helper-effective-cpu-milli"
    <*> integerField body "helper-effective-pids"
    <*> boolField body "cgroup-ancestry-verified"
    <*> boolField body "node-prestart-verified"
    <*> boolField body "allocatable-within-node-budget"
    <*> integerField body "node-oom-kills-before"
    <*> integerField body "node-oom-kills-after"
    <*> boolField body "context-unchanged"
    <*> boolField body "controls-passed"

-- | The node's hard memory cap equals the admitted policy and swap is bounded by
-- the same cap (no unbounded swap). The kubelet inside a Kind node advertises the
-- VM's memory, not the container cap, so the hard cap (not the advertisement) is
-- the bound; the advertisement is recorded and required to be present.
judgeCaps :: Integer -> KindObservation -> Either ObservationProblem ()
judgeCaps expected observation
  | obsNodeMemoryCap observation /= expected =
      Left (CapMismatch (obsNodeMemoryCap observation) expected)
  | obsNodeMemorySwap observation /= expected = Left UnboundedSwap
  | obsNodeCpuNano observation /= 2000000000 = Left (NotReady "node CPU cap")
  | obsNodePids observation /= 2048 = Left (NotReady "node PID cap")
  | Text.null (obsAllocatableMemory observation) || Text.null (obsAllocatableCpu observation) =
      Left (NotReady "allocatable")
  | not (advertisementFits observation) =
      Left (NotReady "allocatable exceeds node application budget")
  | otherwise = Right ()

advertisementFits :: KindObservation -> Bool
advertisementFits observation =
  case (parseMemoryBytes (obsAllocatableMemory observation), parseCpuMilli (obsAllocatableCpu observation)) of
    (Right memory, Right cpu) -> memory <= 2147483648 && cpu <= 1500
    _ -> False

-- | Effective limits are reduced over the actual cgroup ancestry, including
-- unlimited inner swap/PID controls and their finite node/pod parents.
judgeEffectiveLimits :: KindObservation -> Either ObservationProblem ()
judgeEffectiveLimits observation
  | obsKernelMemory observation /= obsNodeMemoryCap observation = Left (NotReady "kernel memory")
  | obsKernelSwap observation /= 0 = Left UnboundedSwap
  | obsKernelCpuMilli observation /= 2000 = Left (NotReady "kernel CPU")
  | obsKernelPids observation /= 2048 = Left (NotReady "kernel PIDs")
  | ( obsClientMemory observation
    , obsClientSwap observation
    , obsClientCpuMilli observation
    , obsClientPids observation
    )
      /= (67108864, 0, 100, 64) =
      Left (NotReady "client effective limits")
  | ( obsHelperMemory observation
    , obsHelperSwap observation
    , obsHelperCpuMilli observation
    , obsHelperPids observation
    )
      /= (67108864, 0, 100, 64) =
      Left (NotReady "helper effective limits")
  | not
      ( obsAncestryVerified observation
          && obsPrestartVerified observation
          && obsAllocatableVerified observation
          && obsControlsPassed observation
      ) =
      Left (NotReady "complete runtime observation")
  | otherwise = Right ()

judgeProducer :: Text -> KindObservation -> Either ObservationProblem ()
judgeProducer expected observation
  | obsProducer observation == expected = Right ()
  | otherwise = Left (NotReady "stale cluster producer")

judgeReadiness :: KindObservation -> Either ObservationProblem ()
judgeReadiness observation
  | not (obsNodeReady observation) = Left (NotReady "node")
  | not (obsClientReady observation) = Left (NotReady "client")
  | not (obsHelperReady observation) = Left (NotReady "helper")
  | otherwise = Right ()

-- | An over-limit pod was really killed for memory (exit 137): a resource
-- refusal with its own evidence, never reported as a scientific outcome.
judgeOomRefusal :: KindObservation -> Either ObservationProblem ()
judgeOomRefusal observation
  | obsOomReason observation /= "OOMKilled" = Left (WrongOomEvidence (obsOomReason observation))
  | obsOomExitCode observation /= 137 =
      Left (WrongOomEvidence (Text.pack (show (obsOomExitCode observation))))
  | obsOomLimit observation /= "32Mi" = Left (WrongOomEvidence "wrong limit")
  | obsOomKillsBefore observation < 0 || obsOomKillsAfter observation <= obsOomKillsBefore observation =
      Left (WrongOomEvidence "missing OOM counter increment")
  | otherwise = Right ()

-- | The finite window closes by its deadline; CPU idleness alone never stops it.
judgeWindow :: KindObservation -> Either ObservationProblem ()
judgeWindow observation
  | obsFinished observation <= obsStarted observation
      || obsFinished observation - obsStarted observation >= 1800 =
      Left (WindowNotDeadline "invalid finite interval")
  | obsWindowClosedBy observation == "deadline" = Right ()
  | otherwise = Left (WindowNotDeadline (obsWindowClosedBy observation))

judgeKindRetirement :: KindObservation -> Either ObservationProblem ()
judgeKindRetirement observation
  | obsProfile observation /= "jitml-kind-probe" = Left (NotRetired "wrong owned profile")
  | not (obsContextUnchanged observation) = Left (NotRetired "global context changed")
  | not (obsHelpersDeleted observation) = Left (NotRetired "helpers")
  | not (obsClusterDeleted observation) = Left (NotRetired "cluster")
  | not (obsVmStopped observation) = Left (NotRetired "vm stop")
  | not (obsVmDeleted observation) = Left (NotRetired "vm delete")
  | not (obsProfileAbsent observation) = Left (NotRetired "profile still listed")
  | not (obsProtectedRunning observation) = Left (NotRetired "protected profile stopped")
  | otherwise = Right ()
