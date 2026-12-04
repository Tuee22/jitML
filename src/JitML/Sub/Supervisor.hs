{-# LANGUAGE OverloadedStrings #-}

-- | A durable diagnostic supervisor's pure, filesystem and runtime boundary. An
-- attempt is bound to one immutable manifest of its data, source, executable,
-- image, toolchain, device, criterion and resource identities; a campaign lock is
-- an atomic directory with its owner's token; a handoff record is written then
-- renamed and refused unless complete, digest-checked and carrying an owner token;
-- supervisor or safety-reader loss is distinct from observer loss; original state
-- is preserved by a before summary that a later probe cannot reconstruct; and a
-- supervisor is bound to the full row deadline, never a short maintenance watch.
module JitML.Sub.Supervisor
  ( Manifest
  , ManifestProblem (..)
  , manifestKeys
  , mkManifest
  , manifestDigest
  , manifestFields
  , LockState (..)
  , LockProblem (..)
  , acquireLock
  , releaseLock
  , lockState
  , Handoff (..)
  , HandoffProblem (..)
  , publishHandoff
  , readHandoff
  , LossKind (..)
  , diagnoseLoss
  , SupervisionConfig
  , SupervisionProblem (..)
  , mkSupervisionConfig
  , SupervisionEnd (..)
  , SupervisionReceipt (..)
  , Supervision
  , startSupervision
  , awaitSupervision
  , Summary
  , summarizeDirectory
  , SummaryProblem (..)
  , compareSummaries
  , DeadlineProblem (..)
  , bindDeadline
  , Preserved (..)
  , PreservedProblem (..)
  , verifyPreserved
  )
where

import Control.Concurrent (forkIO, threadDelay)
import Control.Concurrent.MVar (MVar, newEmptyMVar, putMVar, readMVar, tryReadMVar)
import Control.Exception (IOException, SomeException, try)
import Control.Monad (void, when)
import Crypto.Hash.SHA256 qualified as SHA256
import Data.ByteString qualified as ByteString
import Data.Char (intToDigit)
import Data.Either.Combinators (mapLeft)
import Data.List (sort)
import Data.Map.Strict (Map)
import Data.Map.Strict qualified as Map
import Data.Maybe (catMaybes)
import Data.Text (Text)
import Data.Text qualified as Text
import Data.Text.Encoding qualified as Text.Encoding
import GHC.Clock (getMonotonicTimeNSec)
import System.Directory
  ( createDirectory
  , doesDirectoryExist
  , doesFileExist
  , listDirectory
  , removeDirectoryRecursive
  , renameFile
  )
import System.FilePath ((</>))

import JitML.Sub.OwnedFamily
  ( FamilyIdentity (..)
  , FamilyResult (..)
  , OwnedFamily
  , OwnershipError
  , RetireResult
  , ownedDirectory
  , ownedIdentity
  , retireOwned
  , verifyOwnership
  , waitOwned
  )

hexDigest :: ByteString.ByteString -> Text
hexDigest bytes = Text.pack (concatMap hex (ByteString.unpack (SHA256.hash bytes)))
 where
  hex byte = [intToDigit (fromIntegral byte `div` 16), intToDigit (fromIntegral byte `mod` 16)]

-- | The nine identities every attempt is bound to.
manifestKeys :: [Text]
manifestKeys =
  ["data", "source", "executable", "image", "toolchain", "device", "criterion", "resource", "seeds"]

newtype Manifest = Manifest (Map Text Text)
  deriving stock (Eq, Show)

data ManifestProblem
  = MissingIdentity Text
  | EmptyIdentity Text
  | UnknownIdentity Text
  | DuplicateIdentity Text
  deriving stock (Eq, Show)

-- | One reviewed implementation: every identity present, none empty, none extra.
mkManifest :: [(Text, Text)] -> Either ManifestProblem Manifest
mkManifest fields =
  case [MissingIdentity key | key <- manifestKeys, key `notElem` fmap fst fields]
    <> [UnknownIdentity key | (key, _) <- fields, key `notElem` manifestKeys]
    <> [DuplicateIdentity key | key <- manifestKeys, length (filter ((== key) . fst) fields) > 1]
    <> [EmptyIdentity key | (key, value) <- fields, Text.null (Text.strip value)] of
    problem : _ -> Left problem
    [] -> Right (Manifest (Map.fromList fields))

manifestFields :: Manifest -> Map Text Text
manifestFields (Manifest fields) = fields

-- | The immutable attempt identity: a digest over every identity in key order.
manifestDigest :: Manifest -> Text
manifestDigest (Manifest fields) =
  hexDigest
    ( ByteString.concat
        [ frame (Text.Encoding.encodeUtf8 key) <> frame (Text.Encoding.encodeUtf8 value)
        | (key, value) <- Map.toAscList fields
        ]
    )
 where
  frame bytes = Text.Encoding.encodeUtf8 (Text.pack (show (ByteString.length bytes))) <> ":" <> bytes

data LockState = LockFree | LockHeld Text | LockStale Text
  deriving stock (Eq, Show)

newtype LockProblem = LockAlreadyHeld Text
  deriving stock (Eq, Show)

lockFile :: FilePath -> FilePath
lockFile directory = directory </> "owner.txt"

-- | An atomic campaign lock: creating the directory either succeeds or the lock
-- is already held, and the owner's pid and token are recorded inside.
acquireLock :: FilePath -> FamilyIdentity -> IO (Either LockProblem ())
acquireLock directory owner = do
  created <- try (createDirectory directory) :: IO (Either IOException ())
  case created of
    Left _ -> do
      state <- lockState directory
      pure
        ( Left
            (LockAlreadyHeld (case state of LockHeld token -> token; LockStale token -> token; LockFree -> ""))
        )
    Right () -> do
      ByteString.writeFile
        (lockFile directory)
        (Text.Encoding.encodeUtf8 (Text.pack (show (familyPid owner)) <> "\n" <> familyToken owner <> "\n"))
      pure (Right ())

releaseLock :: FilePath -> IO ()
releaseLock directory = do
  exists <- doesDirectoryExist directory
  when exists (removeDirectoryRecursive directory)

-- | A lock whose recorded owner no longer carries its token is stale: it is
-- reported as such and never silently taken over.
lockState :: FilePath -> IO LockState
lockState directory = do
  held <- doesFileExist (lockFile directory)
  if not held
    then pure LockFree
    else do
      content <- ByteString.readFile (lockFile directory)
      case Text.lines (Text.Encoding.decodeUtf8 content) of
        [pidText, token] | [(pid, "")] <- reads (Text.unpack pidText) -> do
          verified <- verifyOwnership (FamilyIdentity pid "" token) (FamilyIdentity pid "" token)
          pure (either (const (LockStale token)) (const (LockHeld token)) verified)
        _ -> pure LockFree

data Handoff = Handoff
  { handoffManifest :: !Text
  , handoffInvocation :: !Text
  , handoffOwner :: !FamilyIdentity
  }
  deriving stock (Eq, Show)

data HandoffProblem
  = HandoffMissing
  | HandoffPartial
  | HandoffDigestMismatch
  | HandoffNoOwnerToken
  | HandoffForeign
  deriving stock (Eq, Show)

renderHandoff :: Handoff -> Text
renderHandoff handoff = body <> "end " <> hexDigest (Text.Encoding.encodeUtf8 body) <> "\n"
 where
  owner = handoffOwner handoff
  body =
    Text.unlines
      [ "manifest " <> handoffManifest handoff
      , "invocation " <> handoffInvocation handoff
      , "pid " <> Text.pack (show (familyPid owner))
      , "token " <> familyToken owner
      ]

-- | Written then renamed, so a reader never sees a partial record.
publishHandoff :: FilePath -> Handoff -> IO ()
publishHandoff path handoff = do
  let temporary = path <> ".tmp"
  ByteString.writeFile temporary (Text.Encoding.encodeUtf8 (renderHandoff handoff))
  renameFile temporary path

-- | A handoff is authority only when complete, its digest matches, it names the
-- expected invocation and it carries an owner token (a guessed session has none).
readHandoff :: FilePath -> Text -> IO (Either HandoffProblem Handoff)
readHandoff path expectedInvocation = do
  exists <- doesFileExist path
  if not exists
    then pure (Left HandoffMissing)
    else do
      bytes <- ByteString.readFile path
      pure $ case Text.Encoding.decodeUtf8' bytes of
        Left _ -> Left HandoffDigestMismatch
        Right content -> case reverse (Text.lines content) of
          lastLine : restReversed
            | Just digest <- Text.stripPrefix "end " lastLine
            , "\n" `Text.isSuffixOf` content ->
                let body = Text.unlines (reverse restReversed)
                 in if hexDigest (Text.Encoding.encodeUtf8 body) /= digest
                      then Left HandoffDigestMismatch
                      else case Text.lines body of
                        [manifestLine, invocationLine, pidLine, tokenLine]
                          | Just manifest <- Text.stripPrefix "manifest " manifestLine
                          , Just invocation <- Text.stripPrefix "invocation " invocationLine
                          , Just [(pid, "")] <- fmap (reads . Text.unpack) (Text.stripPrefix "pid " pidLine)
                          , Just token <- Text.stripPrefix "token " tokenLine ->
                              if Text.null (Text.strip manifest) || Text.null (Text.strip invocation) || pid <= 0
                                then Left HandoffPartial
                                else
                                  if Text.null (Text.strip token)
                                    then Left HandoffNoOwnerToken
                                    else
                                      if invocation /= expectedInvocation
                                        then Left HandoffForeign
                                        else Right (Handoff manifest invocation (FamilyIdentity pid "" token))
                        _ -> Left HandoffPartial
          _ -> Left HandoffPartial

-- | Supervisor or safety-reader loss outranks observer loss: the owned work must
-- be retired for the former, while the latter leaves the child running.
data LossKind = NoLoss | ObserverLoss | SupervisorLoss | SafetyReaderLoss
  deriving stock (Eq, Show)

diagnoseLoss :: Bool -> Bool -> Bool -> LossKind
diagnoseLoss supervisorAlive readerFresh observerConnected
  | not supervisorAlive = SupervisorLoss
  | not readerFresh = SafetyReaderLoss
  | not observerConnected = ObserverLoss
  | otherwise = NoLoss

-- | A finite monitor budget fixed at launch. Observation never resets it.
data SupervisionConfig = SupervisionConfig !Integer !Int
  deriving stock (Eq, Show)

data SupervisionProblem
  = InvalidSupervisionDeadline DeadlineProblem
  | InvalidSupervisionPoll
  | SharedSupervisionIdentity
  deriving stock (Eq, Show)

mkSupervisionConfig :: Integer -> Integer -> Int -> Either SupervisionProblem SupervisionConfig
mkSupervisionConfig rowDeadline watch poll = do
  deadline <- mapLeft InvalidSupervisionDeadline (bindDeadline rowDeadline watch)
  if poll <= 0 || toInteger poll > deadline
    then Left InvalidSupervisionPoll
    else Right (SupervisionConfig deadline poll)

data SupervisionEnd
  = WorkFinished
  | OwnerLost
  | SafetyReaderLost
  | SupervisionDeadline
  | SupervisionWatchFailure Text
  deriving stock (Eq, Show)

-- | The failed kernel observations and actual retirement remain distinct from
-- the child's exit and bounded capture states.
data SupervisionReceipt = SupervisionReceipt
  { supervisionManifest :: !Text
  , supervisionDeadlineMicros :: !Integer
  , supervisionEnd :: !SupervisionEnd
  , supervisionOwnerReading :: !(Either Text ())
  , supervisionSafetyReading :: !(Either Text ())
  , supervisionRetirement :: !RetireResult
  , supervisionResult :: !FamilyResult
  , supervisionElapsedMicros :: !Integer
  , supervisionPersistenceError :: !(Maybe Text)
  }
  deriving stock (Eq, Show)

newtype Supervision = Supervision (MVar SupervisionReceipt)

-- | Start an independent watchdog for a worker and two distinct, real owner
-- and safety-reader processes. Observers only read its result; losing an
-- observing thread cannot cancel the monitor or extend the launch deadline.
-- Loss of either authority retires only the supplied owned worker family.
startSupervision
  :: SupervisionConfig
  -> Manifest
  -> FamilyIdentity
  -> FamilyIdentity
  -> OwnedFamily
  -> IO (Either SupervisionProblem Supervision)
startSupervision (SupervisionConfig deadline poll) manifest owner reader worker
  | let pids = fmap familyPid [owner, reader, ownedIdentity worker]
  , Map.size (Map.fromList [(pid, ()) | pid <- pids]) /= 3 =
      pure (Left SharedSupervisionIdentity)
  | otherwise = do
      started <- getMonotonicTimeNSec
      result <- newEmptyMVar
      childDone <- newEmptyMVar
      void . forkIO $ waitOwned worker >>= putMVar childDone
      void . forkIO $ do
        watched <-
          try (loop started childDone)
            :: IO (Either SomeException (SupervisionEnd, Either Text (), Either Text ()))
        let (reason, ownerReading, readerReading) = case watched of
              Right observed -> observed
              Left problem ->
                (SupervisionWatchFailure (Text.pack (show problem)), Left "watch failed", Left "watch failed")
        retired <- retireOwned worker
        terminal <- waitOwned worker
        elapsed <- elapsedSince started
        let receipt =
              SupervisionReceipt
                (manifestDigest manifest)
                deadline
                reason
                ownerReading
                readerReading
                retired
                terminal
                elapsed
                Nothing
            body =
              Text.unlines
                [ "jitml-diagnostic-supervision-v1"
                , "manifest " <> manifestDigest manifest
                , "deadline-micros " <> Text.pack (show deadline)
                , "worker " <> Text.pack (show (ownedIdentity worker))
                , "owner " <> Text.pack (show owner)
                , "safety-reader " <> Text.pack (show reader)
                , "end " <> Text.pack (show reason)
                , "owner-reading " <> Text.pack (show ownerReading)
                , "safety-reading " <> Text.pack (show readerReading)
                , "retirement " <> Text.pack (show retired)
                , "exit " <> Text.pack (show (resultExit terminal))
                , "stdout-state " <> Text.pack (show (resultStdoutState terminal))
                , "stderr-state " <> Text.pack (show (resultStderrState terminal))
                , "elapsed-micros " <> Text.pack (show elapsed)
                ]
            path = ownedDirectory worker </> "supervision.txt"
        persisted <- try $ do
          ByteString.writeFile (path <> ".tmp") (Text.Encoding.encodeUtf8 body)
          renameFile (path <> ".tmp") path
        putMVar result $ case persisted :: Either IOException () of
          Right () -> receipt
          Left problem -> receipt {supervisionPersistenceError = Just (Text.pack (show problem))}
      pure (Right (Supervision result))
 where
  elapsedSince started = do
    now <- getMonotonicTimeNSec
    pure (toInteger (now - started) `div` 1000)
  kernelReading identity = do
    observed <-
      try (verifyOwnership identity identity) :: IO (Either IOException (Either OwnershipError ()))
    pure $ case observed of
      Left problem -> Left (Text.pack (show problem))
      Right reading -> mapLeft (Text.pack . show) reading
  loop started childDone = do
    finished <- tryReadMVar childDone
    ownerReading <- kernelReading owner
    readerReading <- kernelReading reader
    elapsed <- elapsedSince started
    case (ownerReading, readerReading) of
      (Left _, _) -> pure (OwnerLost, ownerReading, readerReading)
      (_, Left _) -> pure (SafetyReaderLost, ownerReading, readerReading)
      _ -> case finished of
        Just _ -> pure (WorkFinished, ownerReading, readerReading)
        Nothing
          | elapsed >= deadline -> pure (SupervisionDeadline, ownerReading, readerReading)
          | otherwise -> do
              threadDelay (fromInteger (min (toInteger poll) (deadline - elapsed)))
              loop started childDone

awaitSupervision :: Supervision -> IO SupervisionReceipt
awaitSupervision (Supervision result) = readMVar result

-- | The original application state: a digest per file, taken before any action.
newtype Summary = Summary (Map FilePath Text)
  deriving stock (Eq, Show)

summarizeDirectory :: FilePath -> IO Summary
summarizeDirectory directory = do
  names <- sort <$> listDirectory directory
  entries <- mapM entry names
  pure (Summary (Map.fromList (catMaybes entries)))
 where
  entry name = do
    isFile <- doesFileExist (directory </> name)
    if isFile
      then do
        bytes <- ByteString.readFile (directory </> name)
        pure (Just (name, hexDigest bytes))
      else pure Nothing

data SummaryProblem = MissingBefore | MissingAfter | OriginalChanged [FilePath]
  deriving stock (Eq, Show)

-- | A missing before summary is incomplete even when an after summary exists: the
-- original cannot be reconstructed from a later probe.
compareSummaries :: Maybe Summary -> Maybe Summary -> Either SummaryProblem ()
compareSummaries before after = case (before, after) of
  (Nothing, _) -> Left MissingBefore
  (_, Nothing) -> Left MissingAfter
  (Just (Summary original), Just (Summary current)) ->
    let changed = [name | (name, digest) <- Map.toList original, Map.lookup name current /= Just digest]
     in if null changed then Right () else Left (OriginalChanged changed)

data DeadlineProblem = WatchShorterThanDeadline Integer Integer | NonPositiveDeadline
  deriving stock (Eq, Show)

-- | A supervisor is bound to the full row deadline; a maintenance watch shorter
-- than it is insufficient.
bindDeadline :: Integer -> Integer -> Either DeadlineProblem Integer
bindDeadline rowDeadline watch
  | rowDeadline <= 0 = Left NonPositiveDeadline
  | watch < rowDeadline = Left (WatchShorterThanDeadline watch rowDeadline)
  | otherwise = Right rowDeadline

-- | What must survive a supervised run unchanged.
data Preserved = Preserved
  { preservedSeeds :: ![Integer]
  , preservedWork :: !Text
  , preservedBars :: !Text
  , preservedIndex :: !Text
  }
  deriving stock (Eq, Show)

newtype PreservedProblem = PreservedChanged Text
  deriving stock (Eq, Show)

verifyPreserved :: Preserved -> Preserved -> Either PreservedProblem ()
verifyPreserved original current
  | preservedSeeds original /= preservedSeeds current = Left (PreservedChanged "seeds")
  | preservedWork original /= preservedWork current = Left (PreservedChanged "work")
  | preservedBars original /= preservedBars current = Left (PreservedChanged "bars")
  | preservedIndex original /= preservedIndex current = Left (PreservedChanged "served index")
  | otherwise = Right ()
