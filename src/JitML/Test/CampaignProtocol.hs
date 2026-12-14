{-# LANGUAGE OverloadedStrings #-}

-- | Campaign protocol (Phase 306): immutable manifest identity, private
-- credential authority, atomic sealed row commits, durable retention pins with
-- finite retries, and crash recovery that imports only whole verified rows.
--
-- Everything here is a typed protocol over a local directory. A credential is
-- never a capability by itself: issuance and commit re-read the retained
-- credential, so lost or replaced authority refuses further work. A sealed row
-- is authenticated by the retained secret; a row that cannot be verified is an
-- explicitly incomplete attempt and is rerun in full, never resumed per seed.
module JitML.Test.CampaignProtocol
  ( -- * 306.1 manifest and credential authority
    CampaignManifest (..)
  , campaignIdentity
  , AuthorityRefusal (..)
  , CampaignAuthority
  , authorityIdentity
  , authorityManifest
  , acquireCampaignAuthority
  , releaseCampaignAuthority
  , verifyCampaignAuthority
  , generateCredentialSecret
  , RowRequest (..)
  , RowAuthority (..)
  , issueRowAuthority

    -- * 306.2 atomic sealed row commits
  , SeedOutcome (..)
  , RowSeal (..)
  , prescribedOutcomeCount
  , CommitBoundary (..)
  , CommitResult (..)
  , commitSealedRow
  , RowState (..)
  , inspectRow

    -- * 306.3 retention pins and finite retries
  , pinObject
  , isPinned
  , collectGarbage
  , reserveDisk
  , FailureKind (..)
  , admitAttemptBefore
  , recordFailure

    -- * 306.4 crash recovery without seed splicing
  , AttemptState (..)
  , AttemptRecord (..)
  , RecoveryAction (..)
  , planRecovery
  ) where

import Control.Exception (bracket, throwIO, try)
import Control.Monad (forM, unless, when)
import Crypto.Hash.SHA256 qualified as SHA256
import Data.ByteString (ByteString)
import Data.ByteString qualified as ByteString
import Data.ByteString.Char8 qualified as Char8
import Data.Char (isDigit)
import Data.List (isPrefixOf, isSuffixOf, nub, sort)
import Data.Maybe (catMaybes, fromMaybe, mapMaybe)
import Data.Text (Text)
import Data.Text qualified as Text
import Data.Text.Encoding qualified as Text.Encoding
import Numeric (showHex)
import System.Directory
  ( canonicalizePath
  , createDirectoryIfMissing
  , doesFileExist
  , listDirectory
  , removeFile
  , renameFile
  )
import System.FilePath (addTrailingPathSeparator, (</>))
import System.IO (IOMode (ReadMode), withBinaryFile)
import System.IO.Error (catchIOError, isAlreadyExistsError, isDoesNotExistError)
import System.Posix.Files (getSymbolicLinkStatus, isRegularFile, isSymbolicLink)
import System.Posix.IO
  ( OpenFileFlags (cloexec, creat, exclusive)
  , OpenMode (ReadOnly, WriteOnly)
  , closeFd
  , defaultFileFlags
  , fdWrite
  , openFd
  )
import System.Posix.Unistd (fileSynchronise)

-- ---------------------------------------------------------------------------
-- 306.1 manifest and credential authority

-- | The immutable campaign manifest. Every field participates in the identity.
data CampaignManifest = CampaignManifest
  { manifestSource :: !Text
  , manifestExecutable :: !Text
  , manifestImage :: !Text
  , manifestToolchain :: !Text
  , manifestRows :: ![Text]
  , manifestDatasets :: ![Text]
  , manifestDevice :: !Text
  , manifestCriteria :: !Text
  , manifestPolicy :: !Text
  }
  deriving stock (Eq, Show)

-- | Length-prefixed canonical bytes; no field boundary can be shifted.
encodeManifest :: CampaignManifest -> ByteString
encodeManifest manifest =
  ByteString.concat
    ( fmap
        field
        ( [ manifestSource manifest
          , manifestExecutable manifest
          , manifestImage manifest
          , manifestToolchain manifest
          , manifestDevice manifest
          , manifestCriteria manifest
          , manifestPolicy manifest
          ]
            <> [Text.pack (show (length (manifestRows manifest)))]
            <> manifestRows manifest
            <> [Text.pack (show (length (manifestDatasets manifest)))]
            <> manifestDatasets manifest
        )
    )
 where
  field value =
    let bytes = Text.Encoding.encodeUtf8 value
     in Char8.pack (show (ByteString.length bytes) <> ":") <> bytes

campaignIdentity :: CampaignManifest -> Text
campaignIdentity = sha256Hex . encodeManifest

data AuthorityRefusal
  = AuthorityInsideForbiddenMount !FilePath
  | AuthorityConcurrentOwner
  | AuthorityCredentialLinked
  | AuthorityLost !Text
  | AuthorityForeignIssuer
  | AuthorityMismatch !Text
  | AuthorityRowNotInManifest !Text
  | AuthorityExpired
  | SealIncomplete !Text
  | SeedSplice
  | DiskExhausted
  | RetriesExhausted
  | ScientificRefusalBlocks
  | RecoveryHistoryInvalid !Text
  | RecoveryForeignManifest
  deriving stock (Eq, Show)

-- | Opaque proof that this process exclusively created the campaign's private
-- credential. Possession is not enough: every use re-reads the credential.
data CampaignAuthority = CampaignAuthority
  { authorityManifest :: !CampaignManifest
  , authorityIdentity :: !Text
  , authorityCredentialPath :: !FilePath
  , authoritySecretDigest :: !Text
  }

-- | Read 32 fresh bytes from the operating system.
generateCredentialSecret :: IO ByteString
generateCredentialSecret =
  withBinaryFile "/dev/urandom" ReadMode (`ByteString.hGet` 32)

-- | Create the private credential exclusively under the authority root, which
-- must lie outside every forbidden (row-child or diagnostic) mount. A second
-- owner of the same campaign is refused rather than shared.
acquireCampaignAuthority
  :: FilePath
  -> [FilePath]
  -> CampaignManifest
  -> ByteString
  -> IO (Either AuthorityRefusal CampaignAuthority)
acquireCampaignAuthority root forbidden manifest secret = do
  createDirectoryIfMissing True root
  canonicalRoot <- canonicalizePath root
  mounts <- forM forbidden $ \mount -> do
    createDirectoryIfMissing True mount
    canonicalizePath mount
  case [mount | mount <- mounts, inside canonicalRoot mount] of
    (mount : _) -> pure (Left (AuthorityInsideForbiddenMount mount))
    [] -> do
      let identity = campaignIdentity manifest
          path = canonicalRoot </> Text.unpack identity <> ".credential"
      created <- try (writeExclusive path (encodeHex secret))
      case created of
        Left exception
          | isAlreadyExistsError exception -> pure (Left AuthorityConcurrentOwner)
          | otherwise -> throwIO exception
        Right () ->
          pure
            ( Right
                CampaignAuthority
                  { authorityManifest = manifest
                  , authorityIdentity = identity
                  , authorityCredentialPath = path
                  , authoritySecretDigest = sha256Hex secret
                  }
            )
 where
  inside child parent =
    addTrailingPathSeparator parent `isPrefixOf` addTrailingPathSeparator child

-- | Remove the credential at orderly retirement so a later owner can start.
releaseCampaignAuthority :: CampaignAuthority -> IO ()
releaseCampaignAuthority authority =
  catchIOError
    (removeFile (authorityCredentialPath authority))
    (\exception -> unless (isDoesNotExistError exception) (throwIO exception))

-- | Re-read the retained credential. A link, a non-regular file, a missing file
-- or a changed secret is lost authority.
verifyCampaignAuthority :: CampaignAuthority -> IO (Either AuthorityRefusal ByteString)
verifyCampaignAuthority authority = do
  status <- try (getSymbolicLinkStatus (authorityCredentialPath authority))
  case status of
    Left exception
      | isDoesNotExistError exception -> pure (Left (AuthorityLost "credential missing"))
      | otherwise -> throwIO exception
    Right found
      | isSymbolicLink found -> pure (Left AuthorityCredentialLinked)
      | not (isRegularFile found) -> pure (Left (AuthorityLost "credential is not a regular file"))
      | otherwise -> do
          contents <- ByteString.readFile (authorityCredentialPath authority)
          pure $ case decodeHex contents of
            Just secret
              | sha256Hex secret == authoritySecretDigest authority -> Right secret
            _ -> Left (AuthorityLost "credential changed")

-- | What a row asks to run: its identity and the campaign facts it claims.
data RowRequest = RowRequest
  { requestRow :: !Text
  , requestSource :: !Text
  , requestDevice :: !Text
  , requestCriteria :: !Text
  , requestPolicy :: !Text
  , requestSecret :: !ByteString
  }
  deriving stock (Eq, Show)

-- | Authority for exactly one row of exactly one campaign.
data RowAuthority = RowAuthority
  { rowAuthorityCampaign :: !Text
  , rowAuthorityRow :: !Text
  , rowAuthorityToken :: !Text
  }
  deriving stock (Eq, Show)

issueRowAuthority :: CampaignAuthority -> RowRequest -> IO (Either AuthorityRefusal RowAuthority)
issueRowAuthority authority request = do
  verified <- verifyCampaignAuthority authority
  pure $ do
    secret <- verified
    when (sha256Hex (requestSecret request) /= sha256Hex secret) (Left AuthorityForeignIssuer)
    let manifest = authorityManifest authority
    mismatch "source" (requestSource request) (manifestSource manifest)
    mismatch "device" (requestDevice request) (manifestDevice manifest)
    mismatch "criteria" (requestCriteria request) (manifestCriteria manifest)
    mismatch "policy" (requestPolicy request) (manifestPolicy manifest)
    unless
      (requestRow request `elem` manifestRows manifest)
      (Left (AuthorityRowNotInManifest (requestRow request)))
    pure
      RowAuthority
        { rowAuthorityCampaign = authorityIdentity authority
        , rowAuthorityRow = requestRow request
        , rowAuthorityToken =
            encodeHexText
              ( SHA256.hmac
                  secret
                  (Text.Encoding.encodeUtf8 (authorityIdentity authority <> "|" <> requestRow request))
              )
        }
 where
  mismatch name actual expected =
    when (actual /= expected) (Left (AuthorityMismatch name))

-- ---------------------------------------------------------------------------
-- 306.2 atomic sealed row commits

-- | One prescribed cohort seed outcome and the attempt that produced it.
data SeedOutcome = SeedOutcome
  { outcomeSeed :: !Int
  , outcomeAttempt :: !Int
  , outcomeDigest :: !Text
  }
  deriving stock (Eq, Show)

-- | Everything a complete row seals: all prescribed outcomes, the exact
-- Store/replay artifacts, and the preservation digests before and after.
data RowSeal = RowSeal
  { sealRow :: !Text
  , sealAttempt :: !Int
  , sealOutcomes :: ![SeedOutcome]
  , sealArtifacts :: ![Text]
  , sealPreservationBefore :: !Text
  , sealPreservationAfter :: !Text
  }
  deriving stock (Eq, Show)

prescribedOutcomeCount :: Int
prescribedOutcomeCount = 5

-- | Where an injected crash lands in the write/fsync/rename sequence.
data CommitBoundary
  = CrashBeforeWrite
  | CrashAfterTempWrite
  | CrashAfterTempFsync
  | CrashAfterRename
  | CrashAfterDirectoryFsync
  deriving stock (Eq, Ord, Show, Enum, Bounded)

data CommitResult
  = Committed
  | CrashedAt !CommitBoundary
  deriving stock (Eq, Show)

committedPath :: FilePath -> Text -> FilePath
committedPath root row = root </> Text.unpack row <> ".sealed"

temporaryPath :: FilePath -> Text -> FilePath
temporaryPath root row = committedPath root row <> ".tmp"

validateSeal :: RowSeal -> Either AuthorityRefusal ()
validateSeal seal = do
  unless
    (length outcomes == prescribedOutcomeCount)
    (Left (SealIncomplete "the prescribed cohort outcomes are not all sealed"))
  unless
    (length (nub (fmap outcomeSeed outcomes)) == prescribedOutcomeCount)
    (Left (SealIncomplete "cohort outcome seeds are not distinct"))
  unless (all ((== sealAttempt seal) . outcomeAttempt) outcomes) (Left SeedSplice)
  when (null (sealArtifacts seal)) (Left (SealIncomplete "no Store or replay artifact is sealed"))
 where
  outcomes = sealOutcomes seal

sealBody :: Text -> RowSeal -> ByteString
sealBody campaign seal =
  Text.Encoding.encodeUtf8
    ( Text.unlines
        ( [ "campaign=" <> campaign
          , "row=" <> sealRow seal
          , "attempt=" <> Text.pack (show (sealAttempt seal))
          ]
            <> [ "outcome="
                   <> Text.intercalate
                     ","
                     [Text.pack (show (outcomeSeed o)), Text.pack (show (outcomeAttempt o)), outcomeDigest o]
               | o <- sealOutcomes seal
               ]
            <> ["artifact=" <> artifact | artifact <- sealArtifacts seal]
            <> [ "before=" <> sealPreservationBefore seal
               , "after=" <> sealPreservationAfter seal
               ]
        )
    )

-- | Seal, write a temporary file, fsync it, rename it over the committed name
-- and fsync the directory. A crash at any boundary leaves either no committed
-- file or one whole authenticated file; the temporary name is never a commit.
commitSealedRow
  :: Maybe CommitBoundary
  -> FilePath
  -> CampaignAuthority
  -> RowSeal
  -> IO (Either AuthorityRefusal CommitResult)
commitSealedRow crash root authority seal =
  case validateSeal seal of
    Left refusal -> pure (Left refusal)
    Right () -> do
      verified <- verifyCampaignAuthority authority
      case verified of
        Left refusal -> pure (Left refusal)
        Right secret -> do
          createDirectoryIfMissing True root
          let body = sealBody (authorityIdentity authority) seal
              mac = encodeHex (SHA256.hmac secret body)
              contents = body <> "mac=" <> mac <> "\n"
              temporary = temporaryPath root (sealRow seal)
              final = committedPath root (sealRow seal)
              at boundary action
                | crash == Just boundary = pure (Just (CrashedAt boundary))
                | otherwise = action >> pure Nothing
          first <- at CrashBeforeWrite (pure ())
          case first of
            Just stopped -> pure (Right stopped)
            Nothing -> do
              catchIOError (removeFile temporary) (\_ -> pure ())
              writeExclusive temporary contents
              second <- at CrashAfterTempWrite (pure ())
              case second of
                Just stopped -> pure (Right stopped)
                Nothing -> do
                  synchronisePath temporary
                  third <- at CrashAfterTempFsync (pure ())
                  case third of
                    Just stopped -> pure (Right stopped)
                    Nothing -> do
                      renameFile temporary final
                      fourth <- at CrashAfterRename (pure ())
                      case fourth of
                        Just stopped -> pure (Right stopped)
                        Nothing -> do
                          synchronisePath root
                          fifth <- at CrashAfterDirectoryFsync (pure ())
                          pure (Right (fromMaybe Committed fifth))

data RowState
  = RowComplete !RowSeal
  | RowIncomplete !Text
  deriving stock (Eq, Show)

-- | Independently verify a committed row: the campaign and row names, every
-- prescribed outcome, and the authenticated digest over the exact bytes.
inspectRow :: FilePath -> CampaignAuthority -> Text -> IO RowState
inspectRow root authority row = do
  present <- doesFileExist final
  if not present
    then pure (RowIncomplete "no committed row")
    else do
      verified <- verifyCampaignAuthority authority
      case verified of
        Left refusal -> pure (RowIncomplete (Text.pack (show refusal)))
        Right secret -> do
          contents <- ByteString.readFile final
          pure (parseSeal secret contents)
 where
  final = committedPath root row
  campaign = authorityIdentity authority
  parseSeal secret contents =
    case splitMac contents of
      Nothing -> RowIncomplete "committed row has no authenticator"
      Just (body, mac)
        | encodeHex (SHA256.hmac secret body) /= mac -> RowIncomplete "committed row failed authentication"
        | otherwise -> fromBody body
  fromBody body =
    let fields =
          [ (key, Text.drop 1 rest)
          | line <- Text.lines (Text.Encoding.decodeUtf8 body)
          , let (key, rest) = Text.breakOn "=" line
          ]
        values key = [value | (name, value) <- fields, name == key]
        outcomes = mapMaybe parseOutcome (values "outcome")
     in case ( values "campaign"
             , values "row"
             , mapMaybe readInt (values "attempt")
             , values "before"
             , values "after"
             ) of
          ([c], [r], [attempt], [before], [after])
            | c /= campaign -> RowIncomplete "committed row belongs to a foreign campaign"
            | r /= row -> RowIncomplete "committed row names a different row"
            | otherwise ->
                let seal =
                      RowSeal
                        { sealRow = r
                        , sealAttempt = attempt
                        , sealOutcomes = outcomes
                        , sealArtifacts = values "artifact"
                        , sealPreservationBefore = before
                        , sealPreservationAfter = after
                        }
                 in case validateSeal seal of
                      Left refusal -> RowIncomplete (Text.pack (show refusal))
                      Right () -> RowComplete seal
          _ -> RowIncomplete "committed row fields are malformed"
  splitMac contents =
    let (bodyBytes, macLine) = ByteString.breakSubstring "mac=" contents
     in if ByteString.null macLine
          then Nothing
          else Just (bodyBytes, Char8.takeWhile (/= '\n') (ByteString.drop 4 macLine))
  parseOutcome value = case Text.splitOn "," value of
    [seed, attempt, digest] -> SeedOutcome <$> readInt seed <*> readInt attempt <*> pure digest
    _ -> Nothing

-- ---------------------------------------------------------------------------
-- 306.3 retention pins and finite retries

pinPath :: FilePath -> Text -> Text -> FilePath
pinPath root row digest = root </> Text.unpack row <> "." <> Text.unpack digest <> ".pin"

-- | Durably pin an object for a row; the pin is written whole or not at all.
pinObject :: FilePath -> Text -> Text -> IO ()
pinObject root row digest = do
  createDirectoryIfMissing True root
  let final = pinPath root row digest
      temporary = final <> ".tmp"
  catchIOError (removeFile temporary) (\_ -> pure ())
  writeExclusive temporary (Text.Encoding.encodeUtf8 digest)
  synchronisePath temporary
  renameFile temporary final
  synchronisePath root

-- | Whether any row still pins the object.
isPinned :: FilePath -> Text -> IO Bool
isPinned root digest = do
  names <- listDirectory root `catchIOError` (\_ -> pure [])
  pure (any (("." <> Text.unpack digest <> ".pin") `isSuffixOf`) names)

-- | Remove every unpinned object (a file named by its digest). Pinned evidence
-- is never removed, whatever the disk pressure.
collectGarbage :: FilePath -> FilePath -> IO [Text]
collectGarbage pinRoot objectRoot = do
  names <- listDirectory objectRoot
  removed <- forM (sort names) $ \name -> do
    pinned <- isPinned pinRoot (Text.pack name)
    if pinned
      then pure Nothing
      else removeFile (objectRoot </> name) >> pure (Just (Text.pack name))
  pure (catMaybes removed)

-- | Reserve aggregate disk for a row against a fixed capacity. A reservation
-- that would exceed the capacity (or is not positive) blocks admission.
reserveDisk
  :: Integer -> [(Text, Integer)] -> (Text, Integer) -> Either AuthorityRefusal [(Text, Integer)]
reserveDisk capacity existing (row, bytes)
  | bytes <= 0 = Left DiskExhausted
  | sum (fmap snd existing) + bytes > capacity = Left DiskExhausted
  | otherwise = Right (existing <> [(row, bytes)])

data FailureKind
  = InfrastructureFailure
  | ScientificRefusal
  deriving stock (Eq, Show)

-- | Admission is refused once the absolute expiry has passed; reconnecting or
-- presenting a new identifier cannot extend it.
admitAttemptBefore :: Integer -> Integer -> Either AuthorityRefusal ()
admitAttemptBefore now expiry
  | now >= expiry = Left AuthorityExpired
  | otherwise = Right ()

-- | Record a failure in a durable per-row counter keyed by campaign and row,
-- never by connection. Infrastructure failures retry up to the bound; a
-- scientific refusal blocks admission and is never retried.
recordFailure :: FilePath -> Text -> Text -> Int -> FailureKind -> IO (Either AuthorityRefusal Int)
recordFailure root campaign row bound kind =
  case kind of
    ScientificRefusal -> pure (Left ScientificRefusalBlocks)
    InfrastructureFailure -> do
      createDirectoryIfMissing True root
      let path =
            root </> Text.unpack (sha256Hex (Text.Encoding.encodeUtf8 (campaign <> "|" <> row))) <> ".retries"
      existing <- catchIOError (ByteString.readFile path) (\_ -> pure ByteString.empty)
      let used = fromMaybe 0 (readInt (Text.Encoding.decodeUtf8 existing))
          next = used + 1
      if next > bound
        then pure (Left RetriesExhausted)
        else do
          let temporary = path <> ".tmp"
          catchIOError (removeFile temporary) (\_ -> pure ())
          writeExclusive temporary (Char8.pack (show next))
          synchronisePath temporary
          renameFile temporary path
          pure (Right next)

-- ---------------------------------------------------------------------------
-- 306.4 crash recovery without seed splicing

data AttemptState
  = AttemptStarted
  | AttemptSealed
  | AttemptAbandoned
  deriving stock (Eq, Show)

data AttemptRecord = AttemptRecord
  { attemptRow :: !Text
  , attemptNumber :: !Int
  , attemptState :: !AttemptState
  }
  deriving stock (Eq, Show)

data RecoveryAction
  = ImportSealedRow !RowSeal
  | RerunRowInFull !Text
  deriving stock (Eq, Show)

-- | Plan recovery for every manifest row in order. A row is imported only when
-- its committed seal authenticates, its attempt history is contiguous and ends
-- in that sealed attempt, and every retained object matches its digest; any
-- other row is rerun in full from its own seeds.
planRecovery
  :: FilePath
  -> FilePath
  -> CampaignAuthority
  -> CampaignManifest
  -> [AttemptRecord]
  -> IO (Either AuthorityRefusal [RecoveryAction])
planRecovery rowsRoot objectRoot authority manifest history
  | campaignIdentity manifest /= authorityIdentity authority = pure (Left RecoveryForeignManifest)
  | otherwise =
      case mapM checkHistory (manifestRows manifest) of
        Left refusal -> pure (Left refusal)
        Right attempts -> do
          actions <- forM (zip (manifestRows manifest) attempts) $ \(row, attempted) -> do
            state <- inspectRow rowsRoot authority row
            case state of
              RowIncomplete _ -> pure (RerunRowInFull row)
              RowComplete seal
                | attempted /= Just (sealAttempt seal) -> pure (RerunRowInFull row)
                | otherwise -> do
                    intact <- mapM (objectIntact objectRoot) (sealArtifacts seal)
                    pure (if and intact then ImportSealedRow seal else RerunRowInFull row)
          pure (Right actions)
 where
  checkHistory row =
    let own = [record | record <- history, attemptRow record == row]
        numbers = fmap attemptNumber own
        sealedNumbers = [attemptNumber record | record <- own, attemptState record == AttemptSealed]
     in if numbers /= take (length numbers) [1 ..]
          then Left (RecoveryHistoryInvalid ("attempt history for " <> row <> " is not contiguous from one"))
          else case sealedNumbers of
            [] -> Right Nothing
            [sealed]
              | sealed == last numbers -> Right (Just sealed)
              | otherwise ->
                  Left (RecoveryHistoryInvalid ("a later attempt follows the sealed attempt for " <> row))
            _ -> Left (RecoveryHistoryInvalid ("more than one sealed attempt for " <> row))

-- | An object is intact when a file named by its digest exists and hashes to
-- exactly that digest.
objectIntact :: FilePath -> Text -> IO Bool
objectIntact objectRoot digest = do
  let path = objectRoot </> Text.unpack digest
  present <- doesFileExist path
  if not present
    then pure False
    else do
      contents <- ByteString.readFile path
      pure (sha256Hex contents == digest)

-- ---------------------------------------------------------------------------
-- shared helpers

readInt :: Text -> Maybe Int
readInt value = case reads (Text.unpack (Text.strip value)) of
  [(number, "")] -> Just number
  _ -> Nothing

writeExclusive :: FilePath -> ByteString -> IO ()
writeExclusive path contents =
  bracket
    (openFd path WriteOnly defaultFileFlags {creat = Just 0o600, exclusive = True, cloexec = True})
    closeFd
    (`writeAll` Char8.unpack contents)
 where
  writeAll _ [] = pure ()
  writeAll descriptor remaining = do
    written <- fdWrite descriptor remaining
    if written <= 0
      then ioError (userError "campaign file write made no progress")
      else writeAll descriptor (drop (fromIntegral written) remaining)

-- | Flush a file or directory to stable storage.
synchronisePath :: FilePath -> IO ()
synchronisePath path =
  bracket
    (openFd path ReadOnly defaultFileFlags {cloexec = True})
    closeFd
    fileSynchronise

sha256Hex :: ByteString -> Text
sha256Hex = encodeHexText . SHA256.hash

encodeHexText :: ByteString -> Text
encodeHexText = Text.Encoding.decodeUtf8 . encodeHex

encodeHex :: ByteString -> ByteString
encodeHex = Char8.pack . concatMap byteHex . ByteString.unpack
 where
  byteHex byte =
    let digits = showHex byte ""
     in if length digits == 1 then '0' : digits else digits

decodeHex :: ByteString -> Maybe ByteString
decodeHex text = ByteString.pack <$> pairs (Char8.unpack (Char8.takeWhile (/= '\n') text))
 where
  pairs [] = Just []
  pairs (high : low : rest) = (:) <$> ((\h l -> fromIntegral (h * 16 + l)) <$> digit high <*> digit low) <*> pairs rest
  pairs _ = Nothing
  digit character
    | isDigit character = Just (fromEnum character - fromEnum '0')
    | character >= 'a' && character <= 'f' = Just (fromEnum character - fromEnum 'a' + 10)
    | otherwise = Nothing
