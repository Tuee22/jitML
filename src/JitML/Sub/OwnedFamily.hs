{-# LANGUAGE OverloadedStrings #-}

-- | Owned process families: a launched child leads its own session and process
-- group, which is the only set the owner may signal. Ownership is proven by a
-- private launch token carried by the live process (never by a bare PID, which
-- can be reused), output is captured to bounded files by separate reader threads with
-- their own terminal state, and the terminal result is persisted so a
-- reconnecting observer sees the same identity and outcome.
--
-- Linux only at runtime: membership and start times are read from @/proc@.
module JitML.Sub.OwnedFamily
  ( OperationalLimits (..)
  , LimitsError (..)
  , mkOperationalLimits
  , FamilyIdentity (..)
  , OwnershipError (..)
  , ReaderState (..)
  , FamilyResult (..)
  , RetireResult (..)
  , OwnedFamily
  , launchOwned
  , ownedIdentity
  , ownedDirectory
  , waitOwned
  , verifyOwnership
  , retireOwned
  , familyMembers
  , processIsAlive
  , readPersistedIdentity
  , readPersistedResult
  )
where

import Control.Concurrent (forkIO, threadDelay)
import Control.Concurrent.MVar (MVar, newEmptyMVar, putMVar, readMVar)
import Control.Exception (IOException, SomeException, try)
import Control.Monad (unless, void)
import Data.ByteString qualified as ByteString
import Data.IORef (IORef, atomicModifyIORef', newIORef)
import Data.Maybe (catMaybes, fromMaybe)
import Data.Text (Text)
import Data.Text qualified as Text
import Data.Text.Encoding qualified as Text.Encoding
import Data.Text.Encoding.Error (lenientDecode)
import Data.Word (Word64)
import GHC.Clock (getMonotonicTimeNSec)
import System.Directory (doesFileExist, listDirectory, renameFile)
import System.Environment (getEnvironment)
import System.Exit (ExitCode (..))
import System.FilePath ((</>))
import System.IO (Handle, IOMode (WriteMode), hClose, withBinaryFile)
import System.Posix.Signals
  ( Signal
  , nullSignal
  , sigKILL
  , sigTERM
  , signalProcess
  , signalProcessGroup
  )
import System.Posix.Types (ProcessGroupID)
import System.Process.Typed qualified as Typed
import System.Random (randomIO)

import JitML.Sub.Subprocess (Subprocess (..))

-- | Operational bounds for one family. They bound capture, disk use and the
-- stop grace; they carry no numerical budget and never enter a plan identity.
data OperationalLimits = OperationalLimits
  { limitStdoutBytes :: !Int
  , limitStderrBytes :: !Int
  , limitDiskBytes :: !Int
  , limitGraceMicros :: !Int
  }
  deriving stock (Eq, Show)

newtype LimitsError = NonPositiveLimit Text
  deriving stock (Eq, Show)

mkOperationalLimits :: Int -> Int -> Int -> Int -> Either LimitsError OperationalLimits
mkOperationalLimits stdoutBytes stderrBytes diskBytes graceMicros
  | stdoutBytes <= 0 = Left (NonPositiveLimit "stdout bytes")
  | stderrBytes <= 0 = Left (NonPositiveLimit "stderr bytes")
  | diskBytes <= 0 = Left (NonPositiveLimit "disk bytes")
  | graceMicros <= 0 = Left (NonPositiveLimit "grace microseconds")
  | otherwise = Right (OperationalLimits stdoutBytes stderrBytes diskBytes graceMicros)

-- | The launch token is private to the owner; start time is diagnostic only.
data FamilyIdentity = FamilyIdentity
  { familyPid :: !Int
  , familyStartTicks :: !Text
  , familyToken :: !Text
  }
  deriving stock (Eq, Show)

data OwnershipError
  = WrongIdentity
  | StalePid
  deriving stock (Eq, Show)

-- | Each stream's reader keeps its own terminal state, so a reader failure never
-- masks the child's exit status.
data ReaderState
  = ReaderComplete
  | ReaderTruncated
  | ReaderDiskExhausted
  | ReaderFailed !Text
  deriving stock (Eq, Show)

data FamilyResult = FamilyResult
  { resultExit :: !ExitCode
  , resultStdout :: !Text
  , resultStderr :: !Text
  , resultStdoutState :: !ReaderState
  , resultStderrState :: !ReaderState
  }
  deriving stock (Eq, Show)

data RetireResult = RetireResult
  { retiredByTerm :: !Bool
  , escalatedToKill :: !Bool
  , remainingMembers :: ![Int]
  }
  deriving stock (Eq, Show)

data OwnedFamily = OwnedFamily
  { familyIdentity :: !FamilyIdentity
  , familyDirectory :: !FilePath
  , familyLimits :: !OperationalLimits
  , familyResult :: !(MVar FamilyResult)
  }

ownedIdentity :: OwnedFamily -> FamilyIdentity
ownedIdentity = familyIdentity

ownedDirectory :: OwnedFamily -> FilePath
ownedDirectory = familyDirectory

-- | Launch the child as the leader of a new session and process group, capture
-- its output into the directory, and persist its identity and terminal result.
launchOwned :: OperationalLimits -> FilePath -> Subprocess -> IO OwnedFamily
launchOwned limits directory subprocessValue = do
  started <- getMonotonicTimeNSec
  salt <- randomIO :: IO Word64
  inherited <- getEnvironment
  let pidFile = directory </> "pid.txt"
      token = Text.pack (show started <> "-" <> show salt)
      -- The shell records its own pid and then becomes the target, so the
      -- identity is known even when the child exits before the owner looks.
      wrapper = "echo $$ > \"$1\"; shift; exec \"$@\""
      config =
        Typed.setNewSession True
          . Typed.setStdin Typed.nullStream
          . Typed.setStdout Typed.createPipe
          . Typed.setStderr Typed.createPipe
          . Typed.setEnv ((ownerTokenVariable, Text.unpack token) : inherited)
          $ Typed.proc
            "sh"
            ( ["-c", wrapper, "owned-launch", pidFile, subprocessPath subprocessValue]
                <> fmap Text.unpack (subprocessArguments subprocessValue)
            )
  process <- Typed.startProcess config
  pid <- awaitPid pidFile
  ticks <- fromMaybe "exited" <$> startTicksOf pid
  let identity = FamilyIdentity pid ticks token
  writeAtomic (directory </> "identity.txt") (renderIdentity identity)
  disk <- newIORef (limitDiskBytes limits)
  stdoutDone <- newEmptyMVar
  stderrDone <- newEmptyMVar
  void . forkIO $
    readBounded (Typed.getStdout process) (directory </> "stdout.bin") (limitStdoutBytes limits) disk
      >>= putMVar stdoutDone
  void . forkIO $
    readBounded (Typed.getStderr process) (directory </> "stderr.bin") (limitStderrBytes limits) disk
      >>= putMVar stderrDone
  resultVar <- newEmptyMVar
  void . forkIO $ do
    code <- Typed.waitExitCode process
    outState <- readMVar stdoutDone
    errState <- readMVar stderrDone
    out <- readCapture (directory </> "stdout.bin")
    err <- readCapture (directory </> "stderr.bin")
    let result = FamilyResult code out err outState errState
    -- Persistence is best effort: a removed directory must not lose the
    -- in-memory result or crash the watcher.
    _ <-
      try (writeAtomic (directory </> "result.txt") (renderResult result)) :: IO (Either IOException ())
    putMVar resultVar result
  pure (OwnedFamily identity directory limits resultVar)

-- | The child's own recorded pid; polled because the shell writes it
-- asynchronously before it execs the target.
awaitPid :: FilePath -> IO Int
awaitPid path = go (500 :: Int)
 where
  go 0 = fail "owned child never recorded its process id"
  go remaining = do
    content <- try (ByteString.readFile path) :: IO (Either IOException ByteString.ByteString)
    case fmap (Text.strip . Text.Encoding.decodeUtf8With lenientDecode) content of
      Right text | [(pid, "")] <- reads (Text.unpack text) -> pure pid
      _ -> threadDelay 10000 >> go (remaining - 1)

-- | Wait for the child's terminal result with both readers finished.
waitOwned :: OwnedFamily -> IO FamilyResult
waitOwned = readMVar . familyResult

-- | Ownership requires the exact private launch token and proof that the live
-- process carries it: the token is injected into the child's environment at
-- launch and read back from @/proc/<pid>/environ@. A bare, stale or reused PID
-- has no such environment and is refused. (The kernel start time is recorded for
-- diagnostics only: in a VM it was observed to be quantized and unstable.)
verifyOwnership :: FamilyIdentity -> FamilyIdentity -> IO (Either OwnershipError ())
verifyOwnership expected claimed
  | familyToken expected /= familyToken claimed = pure (Left WrongIdentity)
  | familyPid expected /= familyPid claimed = pure (Left WrongIdentity)
  | otherwise = do
      carried <- processCarriesToken (familyPid claimed) (familyToken claimed)
      pure (if carried then Right () else Left StalePid)

ownerTokenVariable :: String
ownerTokenVariable = "JITML_OWNED_TOKEN"

processCarriesToken :: Int -> Text -> IO Bool
processCarriesToken pid token = readToken (10 :: Int)
 where
  readToken remaining = do
    content <-
      try (ByteString.readFile ("/proc" </> show pid </> "environ"))
        :: IO (Either IOException ByteString.ByteString)
    case content of
      -- A live process can expose an empty environ during exec. Retry only
      -- that observation, at most ten reads with nine one-millisecond waits.
      -- A later nonempty read must still contain the exact private token.
      Right bytes
        | ByteString.null bytes && remaining > 1 ->
            threadDelay 1000 >> readToken (remaining - 1)
      Left _ -> pure False
      Right bytes ->
        pure $
          (Text.pack ownerTokenVariable <> "=" <> token)
            `elem` Text.splitOn "\0" (Text.Encoding.decodeUtf8With lenientDecode bytes)

-- | Signal only the owned process group: TERM first, then KILL after the
-- bounded grace, and report what remained. Unrelated processes are never in the
-- group and never receive a signal.
retireOwned :: OwnedFamily -> IO RetireResult
retireOwned family = do
  let pgid = fromIntegral (familyPid (familyIdentity family)) :: ProcessGroupID
  signalGroup sigTERM pgid
  gone <-
    waitForGroupExit (familyPid (familyIdentity family)) (limitGraceMicros (familyLimits family))
  if gone
    then pure (RetireResult True False [])
    else do
      signalGroup sigKILL pgid
      killed <-
        waitForGroupExit (familyPid (familyIdentity family)) (limitGraceMicros (familyLimits family))
      remaining <- if killed then pure [] else familyMembers (familyPid (familyIdentity family))
      pure (RetireResult False True remaining)

signalGroup :: Signal -> ProcessGroupID -> IO ()
signalGroup signal pgid = void (try (signalProcessGroup signal pgid) :: IO (Either IOException ()))

waitForGroupExit :: Int -> Int -> IO Bool
waitForGroupExit pgid = go
 where
  go remaining = do
    members <- familyMembers pgid
    if null members
      then pure True
      else
        if remaining <= 0
          then pure False
          else threadDelay 20000 >> go (remaining - 20000)

-- | Live (non-zombie) processes in the process group, read from @/proc@.
familyMembers :: Int -> IO [Int]
familyMembers pgid = do
  entries <- try (listDirectory "/proc") :: IO (Either IOException [FilePath])
  case entries of
    Left _ -> pure []
    Right names -> do
      found <- traverse inspect [name | name <- names, all (`elem` ['0' .. '9']) name, not (null name)]
      pure (catMaybes found)
 where
  inspect name = do
    stat <- readStat name
    pure $ case stat of
      Just fields
        | statGroup fields == Just pgid && statState fields /= Just 'Z' -> Just (read name)
      _ -> Nothing

processIsAlive :: Int -> IO Bool
processIsAlive pid = do
  stat <- readStat (show pid)
  case stat of
    Nothing -> pure False
    Just fields -> do
      reachable <- try (signalProcess nullSignal (fromIntegral pid)) :: IO (Either IOException ())
      pure (statState fields /= Just 'Z' && either (const False) (const True) reachable)

data StatFields = StatFields
  { statState :: Maybe Char
  , statGroup :: Maybe Int
  , statStart :: Maybe Text
  }

-- | Fields after the command name; the name may itself contain spaces or
-- parentheses, so parse from the last closing parenthesis.
readStat :: String -> IO (Maybe StatFields)
readStat name = do
  content <-
    try (ByteString.readFile ("/proc" </> name </> "stat"))
      :: IO (Either IOException ByteString.ByteString)
  pure $ case content of
    Left _ -> Nothing
    Right bytes ->
      let text = Text.Encoding.decodeUtf8With lenientDecode bytes
          afterName = Text.drop 2 (snd (Text.breakOnEnd ")" text))
          fields = Text.words afterName
       in case fields of
            state : _parent : group : rest ->
              Just
                StatFields
                  { statState = fst <$> Text.uncons state
                  , statGroup = readInt group
                  , statStart = case drop 16 rest of
                      value : _ -> Just value
                      [] -> Nothing
                  }
            _ -> Nothing
 where
  readInt value = case reads (Text.unpack value) of
    [(number, "")] -> Just number
    _ -> Nothing

-- | The kernel start time of a live process. A single read can fail while the
-- process is mid-exec, so retry briefly before concluding it is gone.
startTicksOf :: Int -> IO (Maybe Text)
startTicksOf pid = go (10 :: Int)
 where
  go attempts = do
    ticks <- (>>= statStart) <$> readStat (show pid)
    case ticks of
      Just _ -> pure ticks
      Nothing
        | attempts <= 0 -> pure Nothing
        | otherwise -> threadDelay 5000 >> go (attempts - 1)

-- | Copy a pipe into a bounded file. Past the stream bound the reader keeps
-- draining so the child never blocks on a full pipe; past the shared disk budget
-- it records the exhaustion; a write or open failure is the reader's own state.
readBounded :: Handle -> FilePath -> Int -> IORef Int -> IO ReaderState
readBounded pipe path streamLimit disk = do
  outcome <-
    try (withBinaryFile path WriteMode (loop 0 ReaderComplete)) :: IO (Either SomeException ReaderState)
  case outcome of
    Right state -> pure state
    Left failure -> do
      drain
      pure (ReaderFailed (Text.pack (take 200 (show failure))))
 where
  loop written state sink = do
    chunk <- ByteString.hGetSome pipe 65536
    if ByteString.null chunk
      then pure state
      else do
        let room = max 0 (streamLimit - written)
            wanted = ByteString.take room chunk
        granted <-
          atomicModifyIORef'
            disk
            (\budget -> let g = min budget (ByteString.length wanted) in (budget - g, g))
        let kept = ByteString.take granted wanted
        unless (ByteString.null kept) (ByteString.hPut sink kept)
        let nextState
              | state /= ReaderComplete = state
              | ByteString.length wanted < ByteString.length chunk = ReaderTruncated
              | granted < ByteString.length wanted = ReaderDiskExhausted
              | otherwise = ReaderComplete
        loop (written + ByteString.length kept) nextState sink
  drain = do
    chunk <- try (ByteString.hGetSome pipe 65536) :: IO (Either IOException ByteString.ByteString)
    case chunk of
      Right bytes | not (ByteString.null bytes) -> drain
      _ -> hClose pipe

readCapture :: FilePath -> IO Text
readCapture path = do
  content <- try (ByteString.readFile path) :: IO (Either IOException ByteString.ByteString)
  pure (either (const "") (Text.Encoding.decodeUtf8With lenientDecode) content)

renderIdentity :: FamilyIdentity -> Text
renderIdentity identity =
  Text.unlines
    [Text.pack (show (familyPid identity)), familyStartTicks identity, familyToken identity]

readPersistedIdentity :: FilePath -> IO (Maybe FamilyIdentity)
readPersistedIdentity directory = do
  exists <- doesFileExist (directory </> "identity.txt")
  if not exists
    then pure Nothing
    else do
      content <- readCapture (directory </> "identity.txt")
      pure $ case Text.lines content of
        [pid, ticks, token]
          | [(number, "")] <- reads (Text.unpack pid) -> Just (FamilyIdentity number ticks token)
        _ -> Nothing

renderResult :: FamilyResult -> Text
renderResult result =
  Text.unlines
    [ case resultExit result of
        ExitSuccess -> "exit 0"
        ExitFailure code -> "exit " <> Text.pack (show code)
    , "stdout-state " <> renderState (resultStdoutState result)
    , "stderr-state " <> renderState (resultStderrState result)
    ]
 where
  renderState state = case state of
    ReaderComplete -> "complete"
    ReaderTruncated -> "truncated"
    ReaderDiskExhausted -> "disk-exhausted"
    ReaderFailed reason -> "failed " <> reason

-- | The persisted terminal record a reconnecting observer reads, once the child
-- has finished; 'Nothing' while it is still running.
readPersistedResult :: FilePath -> IO (Maybe (ExitCode, Text))
readPersistedResult directory = do
  exists <- doesFileExist (directory </> "result.txt")
  if not exists
    then pure Nothing
    else do
      content <- readCapture (directory </> "result.txt")
      out <- readCapture (directory </> "stdout.bin")
      pure $ case Text.lines content of
        first : _
          | Just code <- Text.stripPrefix "exit " first
          , [(number, "")] <- reads (Text.unpack code) ->
              Just (if number == (0 :: Int) then ExitSuccess else ExitFailure number, out)
        _ -> Nothing

-- | Write then rename so a reader never observes a partial record.
writeAtomic :: FilePath -> Text -> IO ()
writeAtomic path content = do
  let temporary = path <> ".tmp"
  ByteString.writeFile temporary (Text.Encoding.encodeUtf8 content)
  renameFile temporary path
