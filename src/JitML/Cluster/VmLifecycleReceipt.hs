{-# LANGUAGE OverloadedStrings #-}

-- | The digest-checked receipt of a finite VM lifecycle (written by
-- @bootstrap/vm-lifecycle-probe.sh@) and the judgements the preservation
-- controls make from it. A receipt is accepted only when complete, its digest
-- matches its body, the original data was restored byte-for-byte, publication was
-- invalidated, the named VM was stopped, deleted and is absent, and the protected
-- profile was left running. A failed lifecycle's receipt retains the failing step,
-- its exit status and error text, and whether the probe profile is gone.
module JitML.Cluster.VmLifecycleReceipt
  ( HelperReceipt (..)
  , parseHelperReceipt
  , judgeHelperReceipt
  , judgeProducer
  , judgeResources
  , judgeFailureRetirement
  , LifecycleReceipt (..)
  , LifecycleFailure (..)
  , ReceiptProblem (..)
  , parseLifecycleReceipt
  , parseFailureReceipt
  , judgeRestore
  , judgePublication
  , judgeRetirement
  , judgeProtected
  , verifiedBody
  , fieldOf
  , boolField
  , intField
  )
where

import Crypto.Hash.SHA256 qualified as SHA256
import Data.ByteString qualified as ByteString
import Data.Char (intToDigit)
import Data.Text (Text)
import Data.Text qualified as Text
import Data.Text.Encoding qualified as Text.Encoding

data LifecycleReceipt = LifecycleReceipt
  { receiptProfile :: !Text
  , receiptVmReady :: !Text
  , receiptOriginal :: !Text
  , receiptRestored :: !Text
  , receiptGeneration :: !Int
  , receiptPublicationInvalidated :: !Bool
  , receiptVmStopped :: !Bool
  , receiptVmDeleted :: !Bool
  , receiptProfileAbsent :: !Bool
  , receiptProtectedRunning :: !Bool
  , receiptStarted :: !Int
  , receiptFinished :: !Int
  , receiptHelper :: !HelperReceipt
  , receiptVmCpus :: !Int
  , receiptVmMemory :: !Int
  , receiptVmRootDisk :: !Int
  , receiptVmDataDisk :: !Int
  , receiptContextEndpoint :: !Text
  , receiptAutoActivation :: !Bool
  , receiptEmbeddedKubernetes :: !Bool
  , receiptMountInotify :: !Bool
  , receiptStopExit :: !Int
  , receiptDeleteExit :: !Int
  }
  deriving stock (Eq, Show)

data LifecycleFailure = LifecycleFailure
  { failureProfile :: !Text
  , failureStep :: !Text
  , failureExit :: !Int
  , failureError :: !Text
  , failureProfileAbsent :: !Bool
  , failureProducer :: !Text
  , failureCleanup :: !Text
  }
  deriving stock (Eq, Show)

data HelperReceipt = HelperReceipt
  { helperProducer :: !Text
  , helperImage :: !Text
  , helperCpuNano :: !Int
  , helperMemory :: !Int
  , helperMemorySwap :: !Int
  , helperPids :: !Int
  , helperTmpfs :: !Int
  , helperPrestartVerified :: !Bool
  , helperKernelVerified :: !Bool
  , helperCount :: !Int
  , helperRetired :: !Bool
  }
  deriving stock (Eq, Show)

data ReceiptProblem
  = ReceiptPartial
  | DigestMismatch
  | MissingField Text
  | MalformedField Text
  | OriginalNotRestored
  | PublicationNotInvalidated
  | VmNotRetired Text
  | ProtectedProfileTouched
  | HelperLimitsMismatch
  | VmBudgetMismatch
  | ProducerMismatch
  deriving stock (Eq, Show)

digestOf :: Text -> Text
digestOf body = Text.pack (concatMap hex (ByteString.unpack (SHA256.hash (Text.Encoding.encodeUtf8 body))))
 where
  hex byte = [intToDigit (fromIntegral byte `div` 16), intToDigit (fromIntegral byte `mod` 16)]

-- | Split a receipt into its body and verify the trailing digest line.
verifiedBody :: Text -> Either ReceiptProblem [Text]
verifiedBody content = case reverse (Text.lines content) of
  lastLine : restReversed
    | Just digest <- Text.stripPrefix "end " lastLine
    , "\n" `Text.isSuffixOf` content ->
        let body = Text.unlines (reverse restReversed)
         in if digestOf body == digest then Right (reverse restReversed) else Left DigestMismatch
  _ -> Left ReceiptPartial

fieldOf :: [Text] -> Text -> Either ReceiptProblem Text
fieldOf body key = case [Text.drop (Text.length key + 1) l | l <- body, (key <> " ") `Text.isPrefixOf` l] of
  [value] | not (Text.null value) -> Right value
  _ -> Left (MissingField key)

boolField :: [Text] -> Text -> Either ReceiptProblem Bool
boolField body key = do
  value <- fieldOf body key
  case value of
    "true" -> Right True
    "false" -> Right False
    _ -> Left (MalformedField key)

intField :: [Text] -> Text -> Either ReceiptProblem Int
intField body key = do
  value <- fieldOf body key
  case reads (Text.unpack value) of
    [(number, "")] -> Right number
    _ -> Left (MalformedField key)

parseLifecycleReceipt :: Text -> Either ReceiptProblem LifecycleReceipt
parseLifecycleReceipt content = do
  body <- verifiedBody content
  case body of
    "jitml-vm-lifecycle-v2" : _ -> pure ()
    _ -> Left (MalformedField "header")
  LifecycleReceipt
    <$> fieldOf body "profile"
    <*> fieldOf body "vm-ready"
    <*> fieldOf body "original-sha256"
    <*> fieldOf body "restored-sha256"
    <*> intField body "snapshot-generation"
    <*> boolField body "publication-invalidated"
    <*> boolField body "vm-stopped"
    <*> boolField body "vm-deleted"
    <*> boolField body "profile-absent-after"
    <*> boolField body "jitml-profile-running-after"
    <*> intField body "started"
    <*> intField body "finished"
    <*> parseHelperFields body
    <*> intField body "vm-cpus"
    <*> intField body "vm-memory-bytes"
    <*> intField body "vm-root-disk-bytes"
    <*> intField body "vm-data-disk-bytes"
    <*> fieldOf body "context-endpoint"
    <*> boolField body "automatic-context-activation"
    <*> boolField body "embedded-kubernetes"
    <*> boolField body "mount-inotify"
    <*> intField body "vm-stop-exit"
    <*> intField body "vm-delete-exit"

parseFailureReceipt :: Text -> Either ReceiptProblem LifecycleFailure
parseFailureReceipt content = do
  body <- verifiedBody content
  case body of
    "jitml-vm-lifecycle-failure-v2" : _ -> pure ()
    _ -> Left (MalformedField "header")
  LifecycleFailure
    <$> fieldOf body "profile"
    <*> fieldOf body "step"
    <*> intField body "exit"
    <*> fieldOf body "error"
    <*> boolField body "profile-absent-after"
    <*> fieldOf body "producer-sha256"
    <*> fieldOf body "cleanup"

-- | The original data is restored only when the digests are present, equal and
-- non-empty: a later readback cannot stand in for a missing original.
judgeRestore :: LifecycleReceipt -> Either ReceiptProblem ()
judgeRestore receipt
  | Text.null (receiptOriginal receipt) || receiptOriginal receipt /= receiptRestored receipt =
      Left OriginalNotRestored
  | receiptGeneration receipt < 1 = Left (MalformedField "snapshot-generation")
  | otherwise = Right ()

judgePublication :: LifecycleReceipt -> Either ReceiptProblem ()
judgePublication receipt
  | receiptPublicationInvalidated receipt = Right ()
  | otherwise = Left PublicationNotInvalidated

judgeRetirement :: LifecycleReceipt -> Either ReceiptProblem ()
judgeRetirement receipt
  | not (receiptVmStopped receipt) = Left (VmNotRetired "not stopped")
  | not (receiptVmDeleted receipt) = Left (VmNotRetired "not deleted")
  | not (receiptProfileAbsent receipt) = Left (VmNotRetired "profile still listed")
  | receiptStopExit receipt /= 0 || receiptDeleteExit receipt /= 0 =
      Left (VmNotRetired "stop or delete failed")
  | otherwise = Right ()

judgeProtected :: LifecycleReceipt -> Either ReceiptProblem ()
judgeProtected receipt
  | receiptProtectedRunning receipt = Right ()
  | otherwise = Left ProtectedProfileTouched

parseHelperFields :: [Text] -> Either ReceiptProblem HelperReceipt
parseHelperFields body =
  HelperReceipt
    <$> fieldOf body "producer-sha256"
    <*> fieldOf body "helper-image"
    <*> intField body "helper-cpu-nano"
    <*> intField body "helper-memory-bytes"
    <*> intField body "helper-memory-swap-bytes"
    <*> intField body "helper-pids"
    <*> intField body "helper-tmpfs-bytes"
    <*> boolField body "helper-prestart-verified"
    <*> boolField body "helper-kernel-verified"
    <*> intField body "helper-count"
    <*> boolField body "helper-retired"

parseHelperReceipt :: Text -> Either ReceiptProblem HelperReceipt
parseHelperReceipt content = do
  body <- verifiedBody content
  case body of
    "jitml-vm-helper-v1" : _ -> parseHelperFields body
    _ -> Left (MalformedField "header")

judgeProducer :: Text -> Text -> Either ReceiptProblem ()
judgeProducer expected observed
  | canonicalDigest expected && expected == observed = Right ()
  | otherwise = Left ProducerMismatch

canonicalDigest :: Text -> Bool
canonicalDigest value =
  Text.length value == 64
    && Text.all (\character -> character `elem` ("0123456789abcdef" :: String)) value

judgeHelperReceipt :: HelperReceipt -> Either ReceiptProblem ()
judgeHelperReceipt receipt
  | not (canonicalDigest (helperProducer receipt)) = Left ProducerMismatch
  | not (maybe False canonicalDigest (Text.stripPrefix "sha256:" (helperImage receipt))) =
      Left HelperLimitsMismatch
  | helperCpuNano receipt /= 500000000
      || helperMemory receipt /= 536870912
      || helperMemorySwap receipt /= 536870912 =
      Left HelperLimitsMismatch
  | helperPids receipt /= 64 || helperTmpfs receipt /= 67108864 = Left HelperLimitsMismatch
  | not (helperPrestartVerified receipt && helperKernelVerified receipt && helperRetired receipt)
      || helperCount receipt < 1 =
      Left HelperLimitsMismatch
  | otherwise = Right ()

judgeResources :: LifecycleReceipt -> Either ReceiptProblem ()
judgeResources receipt = do
  judgeHelperReceipt (receiptHelper receipt)
  if receiptVmCpus receipt == 2
    && receiptVmMemory receipt >= 7 * gib `div` 2
    && receiptVmMemory receipt <= 17 * gib `div` 4
    && all
      (\size -> size >= 15 * gib && size <= 21 * gib)
      [receiptVmRootDisk receipt, receiptVmDataDisk receipt]
    && not
      (receiptAutoActivation receipt || receiptEmbeddedKubernetes receipt || receiptMountInotify receipt)
    && "unix://" `Text.isPrefixOf` receiptContextEndpoint receipt
    && "/jitml-probe/docker.sock" `Text.isSuffixOf` receiptContextEndpoint receipt
    then Right ()
    else Left VmBudgetMismatch
 where
  gib = 1024 * 1024 * 1024

judgeFailureRetirement :: LifecycleFailure -> Either ReceiptProblem ()
judgeFailureRetirement failed
  | not (failureProfileAbsent failed) || failureCleanup failed /= "complete" =
      Left (VmNotRetired "failure cleanup incomplete")
  | otherwise = Right ()
