{-# LANGUAGE OverloadedStrings #-}

-- | Typed terminal outcomes for owned process families. Every way a run can end
-- has its own constructor, nothing success-shaped is a default, a body failure
-- stays primary beside every secondary failure and stop result, an unobserved
-- termination is never a success, and a terminal receipt is published atomically
-- and refused on reopening unless complete, readable and for the same invocation.
module JitML.Sub.TerminalOutcome
  ( TerminalOutcome (..)
  , isCompletedSuccess
  , outcomeLabel
  , classifyExit
  , classifyObservedExit
  , classifyResult
  , classifyRendered
  , Observed (..)
  , observeWithDeadline
  , SecondaryFailure (..)
  , TerminalReport (..)
  , mkTerminalReport
  , reportIsSuccess
  , StreamState (..)
  , streamStateOf
  , ObservationFailureKind (..)
  , FailedObservation (..)
  , mkFailedObservation
  , TerminalRecord (..)
  , ReceiptError (..)
  , renderReceipt
  , parseReceipt
  , publishReceipt
  , reopenReceipt
  )
where

import Control.Exception (IOException, try)
import Crypto.Hash.SHA256 qualified as SHA256
import Data.ByteString qualified as ByteString
import Data.Char (intToDigit)
import Data.Text (Text)
import Data.Text qualified as Text
import Data.Text.Encoding qualified as Text.Encoding
import GHC.Clock (getMonotonicTimeNSec)
import System.Directory (doesFileExist, renameFile)
import System.Exit (ExitCode (..))
import System.Timeout (timeout)

import JitML.Sub.OwnedFamily
  ( FamilyIdentity (..)
  , FamilyResult (..)
  , OwnedFamily
  , ReaderState (..)
  , RetireResult
  , retireOwned
  , waitOwned
  )

-- | Every terminal outcome is distinct; only 'CompletedSuccess' is a success.
data TerminalOutcome
  = CompletedSuccess
  | ScientificRefusal Text
  | ResourceRefusal Text
  | OperationalTimeout
  | IncompleteMeasurement Text
  | CaptureFailure Text
  | Cancelled
  | UnobservedTermination
  | SignalExit Int
  | ChildFailure Int
  | RendererFailure Int
  deriving stock (Eq, Show)

isCompletedSuccess :: TerminalOutcome -> Bool
isCompletedSuccess CompletedSuccess = True
isCompletedSuccess _ = False

outcomeLabel :: TerminalOutcome -> Text
outcomeLabel outcome = case outcome of
  CompletedSuccess -> "success"
  ScientificRefusal _ -> "scientific-refusal"
  ResourceRefusal _ -> "resource-refusal"
  OperationalTimeout -> "timeout"
  IncompleteMeasurement _ -> "incomplete-measurement"
  CaptureFailure _ -> "capture-failure"
  Cancelled -> "cancelled"
  UnobservedTermination -> "unobserved"
  SignalExit _ -> "signal"
  ChildFailure _ -> "child-failure"
  RendererFailure _ -> "renderer-failure"

-- | A negative exit status is the terminating signal.
classifyExit :: ExitCode -> TerminalOutcome
classifyExit ExitSuccess = CompletedSuccess
classifyExit (ExitFailure code)
  | code < 0 = SignalExit (negate code)
  | otherwise = ChildFailure code

-- | An exit that was never observed is not a success.
classifyObservedExit :: Maybe ExitCode -> TerminalOutcome
classifyObservedExit = maybe UnobservedTermination classifyExit

-- | A truncated, exhausted or failed capture cannot turn a clean exit into a
-- complete success; a child failure stays the primary outcome.
classifyResult :: FamilyResult -> TerminalOutcome
classifyResult result = case (classifyExit (resultExit result), captureProblem) of
  (CompletedSuccess, Just problem) -> CaptureFailure problem
  (outcome, _) -> outcome
 where
  captureProblem =
    case [ text
         | text <-
             [stateText "stdout" (resultStdoutState result), stateText "stderr" (resultStderrState result)]
         , not (Text.null text)
         ] of
      [] -> Nothing
      problems -> Just (Text.intercalate "; " problems)
  stateText name state = case state of
    ReaderComplete -> ""
    ReaderTruncated -> name <> " truncated"
    ReaderDiskExhausted -> name <> " disk exhausted"
    ReaderFailed reason -> name <> " reader failed: " <> reason

-- | A failing child behind a successful renderer is still a child failure.
classifyRendered :: ExitCode -> ExitCode -> TerminalOutcome
classifyRendered child renderer = case (classifyExit child, renderer) of
  (CompletedSuccess, ExitFailure code) -> RendererFailure code
  (outcome, _) -> outcome

data Observed = Observed
  { observedOutcome :: !TerminalOutcome
  , observedElapsedMicros :: !Int
  , observedStop :: !(Maybe RetireResult)
  }
  deriving stock (Eq, Show)

-- | Wait for the child up to the deadline. A result that arrives late but in
-- time is the child's own outcome; only a missed deadline is a timeout, and it
-- carries the bounded stop result.
observeWithDeadline :: Int -> OwnedFamily -> IO Observed
observeWithDeadline deadlineMicros family = do
  started <- getMonotonicTimeNSec
  finished <- timeout deadlineMicros (waitOwned family)
  stopped <- getMonotonicTimeNSec
  let elapsed = fromIntegral ((stopped - started) `div` 1000)
  case finished of
    Just result -> pure (Observed (classifyResult result) elapsed Nothing)
    Nothing -> do
      stop <- retireOwned family
      _ <- waitOwned family
      pure (Observed OperationalTimeout elapsed (Just stop))

data SecondaryFailure
  = DiagnosticFailure Text
  | CaptureSecondary Text
  | PreservationFailure Text
  | CleanupFailure Text
  | StopFailure Text
  deriving stock (Eq, Show)

-- | The primary outcome with every secondary failure and the stop result.
data TerminalReport = TerminalReport
  { reportPrimary :: !TerminalOutcome
  , reportSecondary :: ![SecondaryFailure]
  , reportStop :: !(Maybe RetireResult)
  }
  deriving stock (Eq, Show)

mkTerminalReport :: TerminalOutcome -> [SecondaryFailure] -> Maybe RetireResult -> TerminalReport
mkTerminalReport = TerminalReport

-- | A successful body with any secondary failure is not a success.
reportIsSuccess :: TerminalReport -> Bool
reportIsSuccess report = isCompletedSuccess (reportPrimary report) && null (reportSecondary report)

-- | A stream that was never observed is not a failed reader and not a
-- complete stream.
data StreamState
  = StreamComplete
  | StreamTruncated
  | StreamDiskExhausted
  | StreamFailed Text
  | StreamMissing
  deriving stock (Eq, Show)

streamStateOf :: Maybe ReaderState -> StreamState
streamStateOf Nothing = StreamMissing
streamStateOf (Just state) = case state of
  ReaderComplete -> StreamComplete
  ReaderTruncated -> StreamTruncated
  ReaderDiskExhausted -> StreamDiskExhausted
  ReaderFailed reason -> StreamFailed reason

data ObservationFailureKind
  = ReaderIncomplete Text
  | ReserveFailure Text
  | DeadlineExceeded
  deriving stock (Eq, Show)

-- | A failed observation keeps only a sample that was actually observed at the
-- failure; there is no field for a last passing sample to stand in for it.
data FailedObservation = FailedObservation
  { failedSample :: !(Maybe Text)
  , failedKind :: !ObservationFailureKind
  , failedAgeMicros :: !Int
  , failedStop :: !(Maybe RetireResult)
  , failedInvocation :: !Text
  , failedElapsedMicros :: !Int
  }
  deriving stock (Eq, Show)

mkFailedObservation
  :: Maybe Text
  -> ObservationFailureKind
  -> Int
  -> Maybe RetireResult
  -> Text
  -> Int
  -> FailedObservation
mkFailedObservation = FailedObservation

data TerminalRecord = TerminalRecord
  { recordInvocation :: !Text
  , recordIdentity :: !FamilyIdentity
  , recordOutcome :: !TerminalOutcome
  , recordElapsedMicros :: !Int
  }
  deriving stock (Eq, Show)

data ReceiptError
  = ReceiptMissing
  | ReceiptPartial
  | ReceiptUnreadable Text
  | ReceiptForeign
  deriving stock (Eq, Show)

renderOutcome :: TerminalOutcome -> Text
renderOutcome outcome = case outcome of
  ScientificRefusal reason -> outcomeLabel outcome <> " " <> reason
  ResourceRefusal reason -> outcomeLabel outcome <> " " <> reason
  IncompleteMeasurement reason -> outcomeLabel outcome <> " " <> reason
  CaptureFailure reason -> outcomeLabel outcome <> " " <> reason
  SignalExit code -> outcomeLabel outcome <> " " <> Text.pack (show code)
  ChildFailure code -> outcomeLabel outcome <> " " <> Text.pack (show code)
  RendererFailure code -> outcomeLabel outcome <> " " <> Text.pack (show code)
  _ -> outcomeLabel outcome

parseOutcome :: Text -> Maybe TerminalOutcome
parseOutcome text = case Text.breakOn " " text of
  ("success", "") -> Just CompletedSuccess
  ("timeout", "") -> Just OperationalTimeout
  ("cancelled", "") -> Just Cancelled
  ("unobserved", "") -> Just UnobservedTermination
  (label, rest)
    | not (Text.null rest) ->
        let payload = Text.drop 1 rest
         in case label of
              "scientific-refusal" -> Just (ScientificRefusal payload)
              "resource-refusal" -> Just (ResourceRefusal payload)
              "incomplete-measurement" -> Just (IncompleteMeasurement payload)
              "capture-failure" -> Just (CaptureFailure payload)
              "signal" -> SignalExit <$> readInt payload
              "child-failure" -> ChildFailure <$> readInt payload
              "renderer-failure" -> RendererFailure <$> readInt payload
              _ -> Nothing
  _ -> Nothing

readInt :: Text -> Maybe Int
readInt value = case reads (Text.unpack value) of
  [(number, "")] -> Just number
  _ -> Nothing

-- | The receipt body followed by a digest line over exactly that body.
renderReceipt :: TerminalRecord -> Text
renderReceipt record = body <> "end " <> digestOf body <> "\n"
 where
  identity = recordIdentity record
  body =
    Text.unlines
      [ "jitml-terminal-receipt-v1"
      , "invocation " <> recordInvocation record
      , "pid " <> Text.pack (show (familyPid identity))
      , "ticks " <> familyStartTicks identity
      , "token " <> familyToken identity
      , "outcome " <> renderOutcome (recordOutcome record)
      , "elapsed " <> Text.pack (show (recordElapsedMicros record))
      ]

digestOf :: Text -> Text
digestOf body = Text.pack (concatMap hex (ByteString.unpack (SHA256.hash (Text.Encoding.encodeUtf8 body))))
 where
  hex byte = [intToDigit (fromIntegral byte `div` 16), intToDigit (fromIntegral byte `mod` 16)]

-- | Parse a receipt for the expected invocation: a missing digest line is a
-- partial receipt, a digest that does not match the body is unreadable, and a
-- receipt for another invocation is foreign.
parseReceipt :: Text -> Text -> Either ReceiptError TerminalRecord
parseReceipt expectedInvocation content = case reverse (Text.lines content) of
  [] -> Left ReceiptPartial
  lastLine : restReversed
    | Just digest <- Text.stripPrefix "end " lastLine
    , "\n" `Text.isSuffixOf` content ->
        let body = Text.unlines (reverse restReversed)
         in if digestOf body /= digest
              then Left (ReceiptUnreadable "digest does not match the receipt body")
              else fromBody body
    | otherwise -> Left ReceiptPartial
 where
  fromBody body = case Text.lines body of
    [ "jitml-terminal-receipt-v1"
      , invocationLine
      , pidLine
      , ticksLine
      , tokenLine
      , outcomeLine
      , elapsedLine
      ]
        | Just invocation <- Text.stripPrefix "invocation " invocationLine
        , Just pid <- Text.stripPrefix "pid " pidLine >>= readInt
        , Just ticks <- Text.stripPrefix "ticks " ticksLine
        , Just token <- Text.stripPrefix "token " tokenLine
        , Just outcome <- Text.stripPrefix "outcome " outcomeLine >>= parseOutcome
        , Just elapsed <- Text.stripPrefix "elapsed " elapsedLine >>= readInt ->
            if invocation /= expectedInvocation
              then Left ReceiptForeign
              else Right (TerminalRecord invocation (FamilyIdentity pid ticks token) outcome elapsed)
    _ -> Left (ReceiptUnreadable "receipt body is malformed")

-- | Write then rename, so a reader never observes a partial receipt.
publishReceipt :: FilePath -> TerminalRecord -> IO ()
publishReceipt path record = do
  let temporary = path <> ".tmp"
  ByteString.writeFile temporary (Text.Encoding.encodeUtf8 (renderReceipt record))
  renameFile temporary path

reopenReceipt :: FilePath -> Text -> IO (Either ReceiptError TerminalRecord)
reopenReceipt path expectedInvocation = do
  exists <- doesFileExist path
  if not exists
    then pure (Left ReceiptMissing)
    else do
      read' <- try (ByteString.readFile path) :: IO (Either IOException ByteString.ByteString)
      pure $ case read' of
        Left failure -> Left (ReceiptUnreadable (Text.pack (take 120 (show failure))))
        Right bytes -> case Text.Encoding.decodeUtf8' bytes of
          Left _ -> Left (ReceiptUnreadable "receipt is not valid text")
          Right content -> parseReceipt expectedInvocation content
