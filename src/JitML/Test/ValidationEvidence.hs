{-# LANGUAGE OverloadedStrings #-}

-- | Phase 288 - turn a @jitml test@ invocation journal into validation records.
--
-- Every planned invocation of a substrate-flagged run becomes one
-- 'ValidationRecord', written next to the lane-journal candidate under
-- 'candidateValidationDirectory'. A person copies the records they want to keep
-- into @DEVELOPMENT_PLAN/attestations/validation/@ and commits them; nothing here
-- stages, commits, or reads that directory back.
--
-- A record is honest only if the tree did not change under the run, so the source
-- stamp is taken before the first invocation and again after the last; when the
-- two differ no record is written, and the reason goes to standard error. Writing
-- records never changes the outcome of the test command itself: the exit status
-- and report card are exactly what they were without it.
--
-- A record is also honest only if its command shows what ran. A @TASTY_*@
-- environment variable that selects a subset of the tests or loosens how they are
-- run is invisible in the recorded command, so no record is written under one
-- ('runAlteringEnvironment').
module JitML.Test.ValidationEvidence
  ( ValidationBaseline (..)
  , captureValidationBaseline
  , ConfigCapture
  , captureConfigBaselineWith
  , writeConfigBindingsWith
  , captureConfigBaseline
  , writeConfigBindings
  , PlanDocumentCapture
  , capturePlanDocumentBaselineWith
  , capturePlanDocumentBaseline
  , writePlanDocumentBindingWith
  , writePlanDocumentBinding
  , captureProjectDhallBaselineWith
  , captureProjectDhallBaseline
  , writeProjectDhallBindingWith
  , writeProjectDhallBinding
  , captureRepositoryScanBaselineWith
  , captureRepositoryScanBaseline
  , writeRepositoryScanBindingWith
  , writeRepositoryScanBinding
  , captureBootstrapBaselineWith
  , captureBootstrapBaseline
  , writeBootstrapBindingWith
  , writeBootstrapBinding
  , invocationRecords
  , bootstrapScopeResultMatches
  , runAlteringEnvironment
  , writeValidationRecords
  , writeValidationRecordsWith
  , observeTuningCpuArtifactIn
  , probeLocalFilesystemIn
  , probeConfiguredFilesystem
  , FilesystemCapture
  , captureFilesystemBaseline
  , captureFilesystemBaselineWith
  , writeFilesystemBindings
  , writeFilesystemBindingsWith
  , captureInventoryFilesystemBaseline
  , writeInventoryFilesystemBinding
  , invalidateOwnerCandidates
  , invalidateSelectionScopeCandidates
  , captureAuthorityReviewBaseline
  , writeAuthorityReviewBinding
  , TestExecutablePreparation
  , TestExecutableCapture
  , prepareTestExecutableCapture
  , prepareTestExecutableCaptureIn
  , captureTestExecutableBaseline
  , captureTestExecutableBaselineWith
  , writeTestExecutableBindings
  , writeTestExecutableBindingsWith
  )
where

import Control.Exception (IOException, evaluate, try)
import Control.Monad (forM_, unless, when)
import Crypto.Hash.SHA256 qualified as SHA256
import Data.ByteString qualified as ByteString
import Data.ByteString.Lazy qualified as LazyByteString
import Data.List (isPrefixOf, nub, sort)
import Data.Text (Text)
import Data.Text qualified as Text
import Data.Text.Encoding qualified as Text.Encoding
import System.Directory
  ( canonicalizePath
  , createFileLink
  , doesFileExist
  , pathIsSymbolicLink
  , removeFile
  , renameFile
  )
import System.Environment (getEnvironment, getExecutablePath, lookupEnv)
import System.Exit (ExitCode (..))
import System.FilePath (isAbsolute, (</>))
import System.IO (IOMode (ReadMode), withBinaryFile)
import System.IO.Error (isDoesNotExistError)
import System.IO.Temp (withTempDirectory)
import System.Info qualified as SystemInfo
import System.Posix.Files (deviceID, fileID, getFileStatus, isDirectory)

import JitML.CLI.Output (writeErrorLineIO)

import JitML.Cache.Key qualified as Cache
import JitML.Engines.Loader (executedArtifactIdentity)
import JitML.Numerics.MlpOneDnn (mlpOneDnnHash)
import JitML.Product.SourceDigest
  ( AuthorityReviewStamp
  , BootstrapStamp
  , ConfigStamp
  , PlanDocumentStamp
  , ProjectDhallStamp
  , RepositoryScanStamp
  , SourceStamp (..)
  , computeAuthorityReviewStampIn
  , computeBootstrapStampIn
  , computeConfigStampIn
  , computePlanDocumentStampIn
  , computeProjectDhallStampIn
  , computeRepositoryScanStampIn
  , computeSourceStamp
  )
import JitML.Product.ValidationRecord
  ( BootstrapScope
  , FailedEvidence (..)
  , RecordEvidence (..)
  , SelectionScope (..)
  , ValidationGate (..)
  , ValidationRecord
  , admitValidationRecord
  , authorityReviewBindingFileName
  , bootstrapBindingFileName
  , bootstrapScopeCommandMatches
  , bootstrapScopeExpectedCount
  , bootstrapScopeFileName
  , bootstrapScopes
  , candidateValidationDirectory
  , configBindingFileName
  , filesystemBindingFileName
  , fullFilesystemReportedDigest
  , fullTestExecutableReportedDigest
  , hexBytes
  , inventoryFilesystemEvidenceBytes
  , inventoryFilesystemFileName
  , inventoryScopeCasePaths
  , inventoryScopeCommandMatches
  , inventoryScopeFileName
  , inventorySelectionEvidenceBytes
  , inventorySelectionFileName
  , mkAuthorityReviewBinding
  , mkBootstrapBinding
  , mkConfigBinding
  , mkFilesystemBinding
  , mkPlanDocumentBinding
  , mkProjectDhallBinding
  , mkRepositoryScanBinding
  , mkTestExecutableBinding
  , mkValidationRecord
  , numericalScopeCommandMatches
  , numericalScopeExpectedCount
  , numericalScopeFileName
  , numericalScopes
  , ownerScopeCasePaths
  , ownerScopeCommandMatches
  , ownerScopeFileName
  , ownerSelectionEvidenceBytes
  , ownerSelectionEvidenceMatches
  , ownerSelectionFileName
  , parseValidationGate
  , planDocumentBindingFileName
  , projectDhallBindingFileName
  , renderValidationGate
  , renderValidationRecordError
  , repositoryScanBindingFileName
  , selectionScopeCommandMatches
  , selectionScopeEvidenceBytes
  , selectionScopes
  , sha256Hex
  , testExecutableBindingFileName
  , tuningDeviceCaptureEligible
  , tuningDeviceEvidenceBytes
  , tuningDeviceFileName
  , validationRecordGate
  , validationRecordSource
  , validationRecordSubstrate
  , writeAuthorityReviewBindingAtomic
  , writeBootstrapBindingAtomic
  , writeBootstrapValidationRecordAtomic
  , writeConfigBindingAtomic
  , writeFilesystemBindingAtomic
  , writeInventoryFilesystemAtomic
  , writeInventorySelectionAtomic
  , writeInventoryValidationRecordAtomic
  , writeNumericalValidationRecordAtomic
  , writeOwnerSelectionAtomic
  , writeOwnerValidationRecordAtomic
  , writePlanDocumentBindingAtomic
  , writeProjectDhallBindingAtomic
  , writeRepositoryScanBindingAtomic
  , writeSelectionScopeReceiptAtomic
  , writeSelectionScopeRecordAtomic
  , writeTestExecutableBindingAtomic
  , writeTuningDeviceEvidenceAtomic
  , writeValidationRecordAtomic
  )
import JitML.Sub.Outcome
  ( ObservedProcessFailure (..)
  , ProcessAttemptFailure (..)
  , ProcessOutcome (..)
  , ProcessTranscript (..)
  , observedProcessFailureCommand
  , observedProcessFailureExitCode
  , observedProcessFailureStderr
  , observedProcessFailureStdout
  )
import JitML.Sub.Stream (capture, defaultSubprocessEnv)
import JitML.Sub.Subprocess (subprocess)
import JitML.Substrate (KernelLaunch (..), Substrate (..))
import JitML.Test.Report
  ( InvocationJournal
  , InvocationRecord
  , InvocationResult (..)
  , blockedByFailure
  , blockedByStanza
  , invocationCommand
  , invocationJournalEntries
  , invocationResult
  , invocationStanza
  , refinementBlockerDetail
  , refinementBlockerName
  , refinementBlockerStanza
  )

-- | Probe actual local temporary-file behavior on Linux and return a digest of
-- the canonical scratch directory, device and inode. This observation is not
-- a record binding and cannot by itself prove an assertion or test run.
-- The caller supplies a bounded existing scratch directory; temporary files
-- are removed by 'withTempDirectory', including on exceptions.
probeLocalFilesystemIn :: FilePath -> IO (Either Text Text)
probeLocalFilesystemIn parent
  | SystemInfo.os /= "linux" = pure (Left "local filesystem probe requires Linux")
  | otherwise = do
      result <- try $ do
        canonical <- canonicalizePath parent
        before <- getFileStatus canonical
        unless (isDirectory before) (ioError (userError "filesystem probe parent is not a directory"))
        withTempDirectory canonical "jitml-fs-probe" $ \root -> do
          let original = root </> "original"
              renamed = root </> "renamed"
              linked = root </> "linked"
              payload = "jitml-local-filesystem-probe\NUL\n"
          ByteString.writeFile original payload
          renameFile original renamed
          createFileLink renamed linked
          isLink <- pathIsSymbolicLink linked
          observed <- ByteString.readFile linked
          when (not isLink || observed /= payload) (ioError (userError "filesystem probe readback differs"))
          removeFile linked
          removeFile renamed
        canonicalAfter <- canonicalizePath parent
        after <- getFileStatus canonicalAfter
        when
          (canonical /= canonicalAfter || deviceID before /= deviceID after || fileID before /= fileID after)
          (ioError (userError "filesystem probe parent changed"))
        pure
          (sha256Hex (Text.Encoding.encodeUtf8 (Text.pack (show (canonical, deviceID before, fileID before)))))
      pure $ case result of
        Left (failure :: IOException) -> Left ("local filesystem probe failed: " <> Text.pack (show failure))
        Right identity -> Right identity

-- | A full Linux CPU unit or negative-control run captures a filesystem
-- identity before execution. Selected runs never acquire or invalidate it.
data FilesystemCapture = FilesystemCapture ![ValidationGate] !Text

-- Invalidate before command setup so a failed launch cannot retain a previous
-- selected pass as the result of the new invocation.
invalidateOwnerCandidates :: Bool -> IO (Either Text ())
invalidateOwnerCandidates False = pure (Right ())
invalidateOwnerCandidates True = do
  result <-
    try
      (forM_ [ownerScopeFileName, ownerSelectionFileName, authorityReviewBindingFileName] removeCandidate)
      :: IO (Either IOException ())
  pure $ case result of
    Left failure -> Left ("could not invalidate owner candidates: " <> Text.pack (show failure))
    Right () -> Right ()
 where
  removeCandidate name = do
    removed <- try (removeFile (candidateValidationDirectory </> name)) :: IO (Either IOException ())
    case removed of
      Left failure | not (isDoesNotExistError failure) -> ioError failure
      _ -> pure ()

-- | Remove only the selected scopes' candidates before their run so a failed
-- launch cannot retain an earlier pass as the new invocation's result; other
-- scopes' candidates are untouched.
invalidateSelectionScopeCandidates :: [SelectionScope] -> IO (Either Text ())
invalidateSelectionScopeCandidates scopes = do
  result <-
    try
      ( forM_
          (concat [[selectionScopeRecordFile scope, selectionScopeReceiptFile scope] | scope <- scopes])
          removeCandidate
      )
      :: IO (Either IOException ())
  pure $ case result of
    Left failure -> Left ("could not invalidate selection candidates: " <> Text.pack (show failure))
    Right () -> Right ()
 where
  removeCandidate name = do
    removed <- try (removeFile (candidateValidationDirectory </> name)) :: IO (Either IOException ())
    case removed of
      Left failure | not (isDoesNotExistError failure) -> ioError failure
      _ -> pure ()

-- | Capture only for the selected owner controls, before their invocation.
captureAuthorityReviewBaseline :: Bool -> IO (Maybe (Either Text AuthorityReviewStamp))
captureAuthorityReviewBaseline False = pure Nothing
captureAuthorityReviewBaseline True = Just <$> computeAuthorityReviewStampIn "."

-- | Bind the stable review inputs to the freshly written selected record. This
-- is a partial scope and cannot establish the full 291.1 transfer acceptance.
writeAuthorityReviewBinding
  :: Maybe (Either Text AuthorityReviewStamp) -> Maybe (Either Text ValidationBaseline) -> IO ()
writeAuthorityReviewBinding Nothing _ = pure ()
writeAuthorityReviewBinding (Just (Left reason)) _ = writeErrorLineIO ("authority review binding not written: " <> reason)
writeAuthorityReviewBinding (Just (Right _)) Nothing = writeErrorLineIO "authority review binding not written: no source baseline"
writeAuthorityReviewBinding (Just (Right _)) (Just (Left reason)) = writeErrorLineIO ("authority review binding not written: " <> reason)
writeAuthorityReviewBinding (Just (Right before)) (Just (Right baseline)) = do
  after <- computeAuthorityReviewStampIn "."
  source <- computeSourceStamp
  recordBytes <-
    try (ByteString.readFile (candidateValidationDirectory </> ownerScopeFileName))
      :: IO (Either IOException ByteString.ByteString)
  selectionBytes <-
    try (ByteString.readFile (candidateValidationDirectory </> ownerSelectionFileName))
      :: IO (Either IOException ByteString.ByteString)
  case (after, source, recordBytes, selectionBytes) of
    (Right current, Right stamp, Right bytes, Right selection)
      | baselineSubstrate baseline == LinuxCPU && stamp == baselineSource baseline ->
          case admitValidationRecord bytes of
            Right record
              | validationRecordSource record == stamp && ownerSelectionEvidenceMatches record selection ->
                  case mkAuthorityReviewBinding before current record of
                    Right binding -> do
                      result <- writeAuthorityReviewBindingAtomic candidateValidationDirectory record binding
                      either (writeErrorLineIO . ("authority review binding not written: " <>)) (const (pure ())) result
                    Left reason -> writeErrorLineIO ("authority review binding not written: " <> reason)
            _ -> writeErrorLineIO "authority review binding not written: owner record or selection is invalid"
    _ ->
      writeErrorLineIO "authority review binding not written: inputs, source or owner receipt unavailable"

-- A selected capture has a separate candidate and never touches full-run
-- bindings. Invalidate before any command setup or observation can fail.
captureInventoryFilesystemBaseline :: Bool -> IO (Maybe (Either Text Text))
captureInventoryFilesystemBaseline False = pure Nothing
captureInventoryFilesystemBaseline True = do
  removed <-
    try (removeFile (candidateValidationDirectory </> inventoryFilesystemFileName))
      :: IO (Either IOException ())
  case removed of
    Left failure
      | not (isDoesNotExistError failure) ->
          pure
            (Just (Left ("could not invalidate inventory filesystem binding: " <> Text.pack (show failure))))
    _ -> Just <$> probeConfiguredFilesystem

writeInventoryFilesystemBinding
  :: Maybe (Either Text Text) -> Maybe (Either Text ValidationBaseline) -> InvocationJournal -> IO ()
writeInventoryFilesystemBinding Nothing _ _ = pure ()
writeInventoryFilesystemBinding (Just (Left reason)) _ _ = writeErrorLineIO ("inventory filesystem binding not written: " <> reason)
writeInventoryFilesystemBinding (Just (Right before)) (Just (Right baseline)) journal = do
  after <- probeConfiguredFilesystem
  source <- computeSourceStamp
  case (after, source) of
    (Right current, Right stamp) | stamp == baselineSource baseline ->
      forM_ (zip gateEntries (invocationRecords baseline journal)) $ \(entry, result) ->
        case (result, invocationResult entry) of
          (Right record, Passed transcript)
            | inventoryResultMatches (invocationResult entry) -> do
                let output = processTranscriptStdout transcript
                case inventorySelectionEvidenceBytes record output >>= \selection ->
                  inventoryFilesystemEvidenceBytes record selection output before current of
                  Nothing -> pure ()
                  Just bytes -> do
                    result' <- writeInventoryFilesystemAtomic candidateValidationDirectory bytes
                    either
                      (writeErrorLineIO . ("inventory filesystem binding not written: " <>))
                      (const (pure ()))
                      result'
          _ -> pure ()
    _ -> writeErrorLineIO "inventory filesystem binding not written: source or filesystem changed"
 where
  gateEntries =
    [ entry
    | entry <- invocationJournalEntries journal
    , Just _ <- [parseValidationGate (invocationStanza entry)]
    ]
writeInventoryFilesystemBinding _ _ _ = writeErrorLineIO "inventory filesystem binding not written: no validation baseline"

probeConfiguredFilesystem :: IO (Either Text Text)
probeConfiguredFilesystem = do
  configured <- lookupEnv "TMPDIR"
  case configured of
    Just directory | isAbsolute directory -> probeLocalFilesystemIn directory
    _ -> pure (Left "filesystem probe requires an absolute TMPDIR")

captureFilesystemBaseline
  :: Maybe Substrate -> [Text] -> Bool -> IO (Maybe (Either Text FilesystemCapture))
captureFilesystemBaseline = captureFilesystemBaselineWith probeConfiguredFilesystem candidateValidationDirectory

captureFilesystemBaselineWith
  :: IO (Either Text Text)
  -> FilePath
  -> Maybe Substrate
  -> [Text]
  -> Bool
  -> IO (Maybe (Either Text FilesystemCapture))
captureFilesystemBaselineWith _ _ _ _ False = pure Nothing
captureFilesystemBaselineWith observe directory (Just LinuxCPU) targets True
  | null gates = pure Nothing
  | otherwise = do
      invalidated <- try (forM_ names removeCandidate) :: IO (Either IOException ())
      case invalidated of
        Left failure -> pure (Just (Left ("could not invalidate filesystem binding: " <> Text.pack (show failure))))
        Right () -> Just . fmap (FilesystemCapture gates) <$> observe
 where
  gates =
    nub
      [ gate
      | target <- targets
      , Just gate <- [parseValidationGate target]
      , gate `elem` [JitmlUnit, JitmlNegativeControls]
      ]
  names = [name | gate <- gates, Just name <- [filesystemBindingFileName gate]]
  removeCandidate name = do
    removed <- try (removeFile (directory </> name)) :: IO (Either IOException ())
    case removed of
      Left failure | not (isDoesNotExistError failure) -> ioError failure
      _ -> pure ()
captureFilesystemBaselineWith _ _ _ _ _ = pure Nothing

writeFilesystemBindings
  :: Maybe (Either Text FilesystemCapture)
  -> Maybe (Either Text ValidationBaseline)
  -> InvocationJournal
  -> IO ()
writeFilesystemBindings =
  writeFilesystemBindingsWith
    writeErrorLineIO
    probeConfiguredFilesystem
    computeSourceStamp
    candidateValidationDirectory

writeFilesystemBindingsWith
  :: (Text -> IO ())
  -> IO (Either Text Text)
  -> IO (Either Text SourceStamp)
  -> FilePath
  -> Maybe (Either Text FilesystemCapture)
  -> Maybe (Either Text ValidationBaseline)
  -> InvocationJournal
  -> IO ()
writeFilesystemBindingsWith _ _ _ _ Nothing _ _ = pure ()
writeFilesystemBindingsWith report _ _ _ (Just (Left reason)) _ _ = report ("filesystem binding not written: " <> reason)
writeFilesystemBindingsWith report _ _ _ (Just (Right _)) Nothing _ = report "filesystem binding not written: no validation baseline"
writeFilesystemBindingsWith report _ _ _ (Just (Right _)) (Just (Left reason)) _ = report ("filesystem binding not written: " <> reason)
writeFilesystemBindingsWith report observe readSource directory (Just (Right (FilesystemCapture gates before))) (Just (Right baseline)) journal = do
  after <- observe
  source <- readSource
  case (after, source) of
    (Left reason, _) -> report ("filesystem binding not written: " <> reason)
    (_, Left reason) -> report ("filesystem binding not written: " <> reason)
    (Right current, Right stamp)
      | baselineSubstrate baseline /= LinuxCPU ->
          report "filesystem binding not written: substrate changed"
      | stamp /= baselineSource baseline -> report "filesystem binding not written: source changed"
      | otherwise -> forM_ (zip gateEntries (invocationRecords baseline journal)) $ \(entry, result) -> case result of
          Left reason -> report ("filesystem binding skipped: " <> reason)
          Right record -> when (validationRecordGate record `elem` gates) $ case invocationResult entry of
            Passed transcript -> case fullFilesystemReportedDigest record (processTranscriptStdout transcript) of
              Just reported | reported == before -> case mkFilesystemBinding before current record of
                Left reason -> report ("filesystem binding skipped: " <> reason)
                Right binding -> do
                  written <- writeFilesystemBindingAtomic directory record binding
                  case written of
                    Left reason -> report ("filesystem binding not written: " <> reason)
                    Right _ -> pure ()
              _ -> report "filesystem binding skipped: test-process filesystem observation differs or is absent"
            _ -> pure ()
 where
  gateEntries =
    [ entry
    | entry <- invocationJournalEntries journal
    , Just _ <- [parseValidationGate (invocationStanza entry)]
    ]

-- | Candidate invalidation precedes all command setup; selected and other
-- substrate invocations do not acquire or disturb full-run evidence.
newtype TestExecutablePreparation = TestExecutablePreparation [ValidationGate]

newtype TestExecutableCapture = TestExecutableCapture [(ValidationGate, Either Text (FilePath, Text))]

prepareTestExecutableCapture
  :: Maybe Substrate -> [Text] -> Bool -> IO (Maybe (Either Text TestExecutablePreparation))
prepareTestExecutableCapture = prepareTestExecutableCaptureIn candidateValidationDirectory

prepareTestExecutableCaptureIn
  :: FilePath -> Maybe Substrate -> [Text] -> Bool -> IO (Maybe (Either Text TestExecutablePreparation))
prepareTestExecutableCaptureIn _ _ _ False = pure Nothing
prepareTestExecutableCaptureIn directory (Just LinuxCPU) targets True
  | null gates = pure Nothing
  | otherwise = do
      removed <- try (forM_ names removeCandidate) :: IO (Either IOException ())
      pure . Just $ case removed of
        Left failure -> Left ("could not invalidate test executable binding: " <> Text.pack (show failure))
        Right () -> Right (TestExecutablePreparation gates)
 where
  gates =
    nub
      [ gate
      | target <- targets
      , Just gate <- [parseValidationGate target]
      , gate
          `elem` [JitmlUnit, JitmlNegativeControls, JitmlHyperparameter, JitmlIntegration, JitmlModelConvergence]
      ]
  names = [name | gate <- gates, Just name <- [testExecutableBindingFileName gate]]
  removeCandidate name = do
    result <- try (removeFile (directory </> name)) :: IO (Either IOException ())
    case result of
      Left failure | not (isDoesNotExistError failure) -> ioError failure
      _ -> pure ()
prepareTestExecutableCaptureIn _ _ _ _ = pure Nothing

captureTestExecutableBaseline
  :: FilePath
  -> Maybe (Either Text TestExecutablePreparation)
  -> IO (Maybe (Either Text TestExecutableCapture))
captureTestExecutableBaseline cabal = captureTestExecutableBaselineWith (observeTestExecutable cabal)

captureTestExecutableBaselineWith
  :: (ValidationGate -> IO (Either Text (FilePath, Text)))
  -> Maybe (Either Text TestExecutablePreparation)
  -> IO (Maybe (Either Text TestExecutableCapture))
captureTestExecutableBaselineWith _ Nothing = pure Nothing
captureTestExecutableBaselineWith _ (Just (Left reason)) = pure (Just (Left reason))
captureTestExecutableBaselineWith observe (Just (Right (TestExecutablePreparation gates))) = do
  observations <- traverse (\gate -> do observed <- observe gate; pure (gate, observed)) gates
  pure (Just (Right (TestExecutableCapture observations)))

observeTestExecutable :: FilePath -> ValidationGate -> IO (Either Text (FilePath, Text))
observeTestExecutable cabal gate = do
  result <- try $ do
    outcome <-
      capture defaultSubprocessEnv (subprocess cabal ["list-bin", "test:" <> renderValidationGate gate])
    path <- case outcome of
      ProcessSucceeded transcript
        | [single] <- Text.lines (processTranscriptStdout transcript)
        , not (Text.null single)
        , not (Text.any (== '\xfffd') single) ->
            canonicalizePath (Text.unpack single)
      _ -> ioError (userError "cabal list-bin did not return one executable path")
    digest <- LazyByteString.readFile path >>= evaluate . SHA256.hashlazy
    pure (path, hexBytes digest)
  pure $ case result of
    Left (failure :: IOException) -> Left ("test executable observation failed: " <> Text.pack (show failure))
    Right observed -> Right observed

writeTestExecutableBindings
  :: FilePath
  -> Maybe (Either Text TestExecutableCapture)
  -> Maybe (Either Text ValidationBaseline)
  -> InvocationJournal
  -> IO ()
writeTestExecutableBindings cabal =
  writeTestExecutableBindingsWith
    writeErrorLineIO
    (observeTestExecutable cabal)
    computeSourceStamp
    candidateValidationDirectory

writeTestExecutableBindingsWith
  :: (Text -> IO ())
  -> (ValidationGate -> IO (Either Text (FilePath, Text)))
  -> IO (Either Text SourceStamp)
  -> FilePath
  -> Maybe (Either Text TestExecutableCapture)
  -> Maybe (Either Text ValidationBaseline)
  -> InvocationJournal
  -> IO ()
writeTestExecutableBindingsWith _ _ _ _ Nothing _ _ = pure ()
writeTestExecutableBindingsWith report _ _ _ (Just (Left reason)) _ _ = report ("test executable binding not written: " <> reason)
writeTestExecutableBindingsWith report _ _ _ (Just (Right _)) Nothing _ = report "test executable binding not written: no validation baseline"
writeTestExecutableBindingsWith report _ _ _ (Just (Right _)) (Just (Left reason)) _ = report ("test executable binding not written: " <> reason)
writeTestExecutableBindingsWith report observe readSource directory (Just (Right (TestExecutableCapture observations))) (Just (Right baseline)) journal = do
  source <- readSource
  case source of
    Left reason -> report ("test executable binding not written: " <> reason)
    Right current
      | current /= baselineSource baseline -> report "test executable binding not written: source changed"
      | baselineSubstrate baseline /= LinuxCPU ->
          report "test executable binding not written: wrong substrate"
      | otherwise -> forM_ (zip gateEntries (invocationRecords baseline journal)) $ \(entry, result) ->
          case result of
            Left reason -> report ("test executable binding skipped: " <> reason)
            Right record -> case lookup (validationRecordGate record) observations of
              Nothing -> pure ()
              Just (Left reason) -> report ("test executable binding skipped: " <> reason)
              Just (Right (beforePath, beforeDigest)) -> case invocationResult entry of
                Passed transcript -> case fullTestExecutableReportedDigest record (processTranscriptStdout transcript) of
                  Nothing -> report "test executable binding skipped: missing or invalid full-run marker"
                  Just reported -> do
                    after <- observe (validationRecordGate record)
                    case after of
                      Left reason -> report ("test executable binding skipped: " <> reason)
                      Right (afterPath, afterDigest)
                        | beforePath /= afterPath -> report "test executable binding skipped: executable path changed"
                        | otherwise -> case mkTestExecutableBinding beforeDigest reported afterDigest record of
                            Left reason -> report ("test executable binding skipped: " <> reason)
                            Right binding -> do
                              written <- writeTestExecutableBindingAtomic directory record binding
                              case written of
                                Left reason -> report ("test executable binding not written: " <> reason)
                                Right _ -> pure ()
                _ -> pure ()
 where
  gateEntries =
    [ entry
    | entry <- invocationJournalEntries journal
    , Just _ <- [parseValidationGate (invocationStanza entry)]
    ]

-- | What is fixed before the first invocation runs.
data ValidationBaseline = ValidationBaseline
  { baselineSubstrate :: !Substrate
  , baselineExecutableSha256 :: !Text
  , baselineSource :: !SourceStamp
  }

-- | Capture the executable digest and source stamp before a run. 'Nothing' when
-- the run selected no substrate: an unflagged run is not a lane run and yields no
-- evidence.
captureValidationBaseline :: Maybe Substrate -> IO (Maybe (Either Text ValidationBaseline))
captureValidationBaseline Nothing = pure Nothing
captureValidationBaseline (Just substrate) = do
  environment <- getEnvironment
  case runAlteringEnvironment environment of
    [] -> do
      executable <- executableSha256
      source <- computeSourceStamp
      pure . Just $ do
        executableSha <- executable
        stamp <- source
        Right
          ValidationBaseline
            { baselineSubstrate = substrate
            , baselineExecutableSha256 = executableSha
            , baselineSource = stamp
            }
    names ->
      pure . Just . Left $
        "the environment sets "
          <> Text.intercalate ", " names
          <> ", which changes which tests run or how they are judged in a way the recorded command does not show"

-- | A pre-invocation observation for full stanzas that read experiment
-- configuration. Selected early scopes deliberately neither read nor remove
-- these later-scope candidates.
data ConfigCapture = ConfigCapture !Substrate ![ValidationGate] !ConfigStamp

captureConfigBaseline
  :: Maybe Substrate -> [Text] -> Bool -> IO (Maybe (Either Text ConfigCapture))
captureConfigBaseline = captureConfigBaselineWith (computeConfigStampIn ".") candidateValidationDirectory

-- | Invalidate older candidates before acquisition, including when a later
-- invocation aborts before it can write any records.
captureConfigBaselineWith
  :: IO (Either Text ConfigStamp)
  -> FilePath
  -> Maybe Substrate
  -> [Text]
  -> Bool
  -> IO (Maybe (Either Text ConfigCapture))
captureConfigBaselineWith _ _ Nothing _ _ = pure Nothing
captureConfigBaselineWith _ _ _ _ False = pure Nothing
captureConfigBaselineWith readConfig directory (Just substrate) targets True
  | null gates = pure Nothing
  | otherwise = do
      invalidated <- try (forM_ gates removeCandidate) :: IO (Either IOException ())
      case invalidated of
        Left exception ->
          pure (Just (Left ("could not invalidate configuration binding: " <> Text.pack (show exception))))
        Right () -> do
          observed <- readConfig
          pure (Just (ConfigCapture substrate gates <$> observed))
 where
  gates = [gate | target <- targets, Just gate <- [parseValidationGate target], gate `elem` configGates]
  removeCandidate gate = do
    removeIfPresent (directory </> configBindingFileName gate substrate)
    when (gate == JitmlHyperparameter && substrate == LinuxCPU) $
      removeIfPresent (directory </> tuningDeviceFileName)
  removeIfPresent path = do
    removed <- try (removeFile path) :: IO (Either IOException ())
    case removed of
      Left exception | not (isDoesNotExistError exception) -> ioError exception
      _ -> pure ()
  configGates = [JitmlUnit, JitmlIntegration, JitmlSlCanonicals, JitmlHyperparameter, JitmlNegativeControls]

-- | Write unsigned candidate sidecars only after both configuration and code
-- are observed unchanged. Their exact record hashes prevent a different record
-- from borrowing them; production admission still needs a trusted acquisition.
writeConfigBindings
  :: Maybe (Either Text ConfigCapture)
  -> Maybe (Either Text ValidationBaseline)
  -> InvocationJournal
  -> IO ()
writeConfigBindings =
  writeConfigBindingsWith
    writeErrorLineIO
    (computeConfigStampIn ".")
    computeSourceStamp
    candidateValidationDirectory

writeConfigBindingsWith
  :: (Text -> IO ())
  -> IO (Either Text ConfigStamp)
  -> IO (Either Text SourceStamp)
  -> FilePath
  -> Maybe (Either Text ConfigCapture)
  -> Maybe (Either Text ValidationBaseline)
  -> InvocationJournal
  -> IO ()
writeConfigBindingsWith _ _ _ _ Nothing _ _ = pure ()
writeConfigBindingsWith report _ _ _ (Just (Left reason)) _ _ = report ("configuration bindings not written: " <> reason)
writeConfigBindingsWith report _ _ _ (Just (Right _)) Nothing _ = report "configuration bindings not written: no validation baseline"
writeConfigBindingsWith report _ _ _ (Just (Right _)) (Just (Left reason)) _ = report ("configuration bindings not written: " <> reason)
writeConfigBindingsWith report readConfig readSource directory (Just (Right (ConfigCapture substrate gates before))) (Just (Right baseline)) journal = do
  after <- readConfig
  source <- readSource
  case (after, source) of
    (Left reason, _) -> report ("configuration bindings not written: " <> reason)
    (_, Left reason) -> report ("configuration bindings not written: " <> reason)
    (Right current, Right stamp)
      | substrate /= baselineSubstrate baseline ->
          report "configuration bindings not written: substrate changed"
      | stamp /= baselineSource baseline -> report "configuration bindings not written: source changed"
      | before /= current -> report "configuration bindings not written: configuration changed"
      | otherwise -> forM_ (invocationRecords baseline journal) $ \case
          Left reason -> report ("configuration binding skipped: " <> reason)
          Right record -> when (validationRecordGate record `elem` gates) $
            case mkConfigBinding before current record of
              Left reason -> report ("configuration binding skipped: " <> reason)
              Right binding -> do
                written <- writeConfigBindingAtomic directory record binding
                case written of
                  Left reason -> report ("configuration binding not written: " <> reason)
                  Right _ -> pure ()

-- | Bind the separately observed plan files only to the full CPU unit run.
newtype PlanDocumentCapture = PlanDocumentCapture PlanDocumentStamp

capturePlanDocumentBaseline
  :: Maybe Substrate -> [Text] -> Bool -> IO (Maybe (Either Text PlanDocumentCapture))
capturePlanDocumentBaseline = capturePlanDocumentBaselineWith (computePlanDocumentStampIn ".") candidateValidationDirectory

capturePlanDocumentBaselineWith
  :: IO (Either Text PlanDocumentStamp)
  -> FilePath
  -> Maybe Substrate
  -> [Text]
  -> Bool
  -> IO (Maybe (Either Text PlanDocumentCapture))
capturePlanDocumentBaselineWith readPlan directory (Just LinuxCPU) targets True
  | JitmlUnit `elem` [gate | target <- targets, Just gate <- [parseValidationGate target]] = do
      removed <-
        try (removeFile (directory </> planDocumentBindingFileName JitmlUnit LinuxCPU))
          :: IO (Either IOException ())
      case removed of
        Left exception
          | not (isDoesNotExistError exception) ->
              pure (Just (Left ("could not invalidate plan binding: " <> Text.pack (show exception))))
        _ -> Just . fmap PlanDocumentCapture <$> readPlan
capturePlanDocumentBaselineWith _ _ _ _ _ = pure Nothing

writePlanDocumentBinding
  :: Maybe (Either Text PlanDocumentCapture)
  -> Maybe (Either Text ValidationBaseline)
  -> InvocationJournal
  -> IO ()
writePlanDocumentBinding =
  writePlanDocumentBindingWith
    writeErrorLineIO
    (computePlanDocumentStampIn ".")
    computeSourceStamp
    candidateValidationDirectory

writePlanDocumentBindingWith
  :: (Text -> IO ())
  -> IO (Either Text PlanDocumentStamp)
  -> IO (Either Text SourceStamp)
  -> FilePath
  -> Maybe (Either Text PlanDocumentCapture)
  -> Maybe (Either Text ValidationBaseline)
  -> InvocationJournal
  -> IO ()
writePlanDocumentBindingWith _ _ _ _ Nothing _ _ = pure ()
writePlanDocumentBindingWith report _ _ _ (Just (Left reason)) _ _ = report ("plan binding not written: " <> reason)
writePlanDocumentBindingWith report _ _ _ (Just (Right _)) Nothing _ = report "plan binding not written: no validation baseline"
writePlanDocumentBindingWith report _ _ _ (Just (Right _)) (Just (Left reason)) _ = report ("plan binding not written: " <> reason)
writePlanDocumentBindingWith report readPlan readSource directory (Just (Right (PlanDocumentCapture before))) (Just (Right baseline)) journal = do
  after <- readPlan
  source <- readSource
  case (after, source) of
    (Left reason, _) -> report ("plan binding not written: " <> reason)
    (_, Left reason) -> report ("plan binding not written: " <> reason)
    (Right current, Right stamp)
      | baselineSubstrate baseline /= LinuxCPU -> report "plan binding not written: wrong substrate"
      | stamp /= baselineSource baseline -> report "plan binding not written: source changed"
      | before /= current -> report "plan binding not written: plan documents changed"
      | otherwise -> forM_ (invocationRecords baseline journal) $ \case
          Left reason -> report ("plan binding skipped: " <> reason)
          Right record -> when (validationRecordGate record == JitmlUnit) $
            case mkPlanDocumentBinding before current record of
              Left reason -> report ("plan binding skipped: " <> reason)
              Right binding -> do
                result <- writePlanDocumentBindingAtomic directory record binding
                case result of
                  Left reason -> report ("plan binding not written: " <> reason)
                  Right _ -> pure ()

-- | Acquire only for the full Linux CPU unit stanza; selected early scopes
-- never touch the separate bootstrap input or its candidate.
captureBootstrapBaseline
  :: Maybe Substrate -> [Text] -> Bool -> IO (Maybe (Either Text BootstrapStamp))
captureBootstrapBaseline = captureBootstrapBaselineWith (computeBootstrapStampIn ".") candidateValidationDirectory

captureBootstrapBaselineWith
  :: IO (Either Text BootstrapStamp)
  -> FilePath
  -> Maybe Substrate
  -> [Text]
  -> Bool
  -> IO (Maybe (Either Text BootstrapStamp))
captureBootstrapBaselineWith _ _ _ _ False = pure Nothing
captureBootstrapBaselineWith readScripts directory (Just LinuxCPU) targets True
  | JitmlUnit `elem` [gate | target <- targets, Just gate <- [parseValidationGate target]] = do
      removed <- try (removeFile (directory </> bootstrapBindingFileName)) :: IO (Either IOException ())
      case removed of
        Left exception
          | not (isDoesNotExistError exception) ->
              pure (Just (Left ("could not invalidate bootstrap binding: " <> Text.pack (show exception))))
        _ -> Just <$> readScripts
captureBootstrapBaselineWith _ _ _ _ _ = pure Nothing

writeBootstrapBinding
  :: Maybe (Either Text BootstrapStamp)
  -> Maybe (Either Text ValidationBaseline)
  -> InvocationJournal
  -> IO ()
writeBootstrapBinding =
  writeBootstrapBindingWith
    writeErrorLineIO
    (computeBootstrapStampIn ".")
    computeSourceStamp
    candidateValidationDirectory

writeBootstrapBindingWith
  :: (Text -> IO ())
  -> IO (Either Text BootstrapStamp)
  -> IO (Either Text SourceStamp)
  -> FilePath
  -> Maybe (Either Text BootstrapStamp)
  -> Maybe (Either Text ValidationBaseline)
  -> InvocationJournal
  -> IO ()
writeBootstrapBindingWith _ _ _ _ Nothing _ _ = pure ()
writeBootstrapBindingWith report _ _ _ (Just (Left reason)) _ _ = report ("bootstrap binding not written: " <> reason)
writeBootstrapBindingWith report _ _ _ (Just (Right _)) Nothing _ = report "bootstrap binding not written: no validation baseline"
writeBootstrapBindingWith report _ _ _ (Just (Right _)) (Just (Left reason)) _ = report ("bootstrap binding not written: " <> reason)
writeBootstrapBindingWith report readScripts readSource directory (Just (Right before)) (Just (Right baseline)) journal = do
  after <- readScripts
  source <- readSource
  case (after, source) of
    (Left reason, _) -> report ("bootstrap binding not written: " <> reason)
    (_, Left reason) -> report ("bootstrap binding not written: " <> reason)
    (Right current, Right stamp)
      | baselineSubstrate baseline /= LinuxCPU -> report "bootstrap binding not written: wrong substrate"
      | stamp /= baselineSource baseline -> report "bootstrap binding not written: source changed"
      | before /= current -> report "bootstrap binding not written: scripts changed"
      | otherwise -> forM_ (invocationRecords baseline journal) $ \case
          Left reason -> report ("bootstrap binding skipped: " <> reason)
          Right record -> when (validationRecordGate record == JitmlUnit) $
            case mkBootstrapBinding before current record of
              Left reason -> report ("bootstrap binding skipped: " <> reason)
              Right binding -> do
                result <- writeBootstrapBindingAtomic directory binding
                case result of
                  Left reason -> report ("bootstrap binding not written: " <> reason)
                  Right _ -> pure ()

-- | Acquire only for the full Linux CPU unit stanza; selected early scopes
-- never touch the separate projectDhall input or its candidate.
captureProjectDhallBaseline
  :: Maybe Substrate -> [Text] -> Bool -> IO (Maybe (Either Text ProjectDhallStamp))
captureProjectDhallBaseline = captureProjectDhallBaselineWith (computeProjectDhallStampIn ".") candidateValidationDirectory

captureProjectDhallBaselineWith
  :: IO (Either Text ProjectDhallStamp)
  -> FilePath
  -> Maybe Substrate
  -> [Text]
  -> Bool
  -> IO (Maybe (Either Text ProjectDhallStamp))
captureProjectDhallBaselineWith _ _ _ _ False = pure Nothing
captureProjectDhallBaselineWith readSchema directory (Just LinuxCPU) targets True
  | JitmlUnit `elem` [gate | target <- targets, Just gate <- [parseValidationGate target]] = do
      removed <-
        try (removeFile (directory </> projectDhallBindingFileName)) :: IO (Either IOException ())
      case removed of
        Left exception
          | not (isDoesNotExistError exception) ->
              pure (Just (Left ("could not invalidate projectDhall binding: " <> Text.pack (show exception))))
        _ -> Just <$> readSchema
captureProjectDhallBaselineWith _ _ _ _ _ = pure Nothing

writeProjectDhallBinding
  :: Maybe (Either Text ProjectDhallStamp)
  -> Maybe (Either Text ValidationBaseline)
  -> InvocationJournal
  -> IO ()
writeProjectDhallBinding =
  writeProjectDhallBindingWith
    writeErrorLineIO
    (computeProjectDhallStampIn ".")
    computeSourceStamp
    candidateValidationDirectory

writeProjectDhallBindingWith
  :: (Text -> IO ())
  -> IO (Either Text ProjectDhallStamp)
  -> IO (Either Text SourceStamp)
  -> FilePath
  -> Maybe (Either Text ProjectDhallStamp)
  -> Maybe (Either Text ValidationBaseline)
  -> InvocationJournal
  -> IO ()
writeProjectDhallBindingWith _ _ _ _ Nothing _ _ = pure ()
writeProjectDhallBindingWith report _ _ _ (Just (Left reason)) _ _ = report ("projectDhall binding not written: " <> reason)
writeProjectDhallBindingWith report _ _ _ (Just (Right _)) Nothing _ = report "projectDhall binding not written: no validation baseline"
writeProjectDhallBindingWith report _ _ _ (Just (Right _)) (Just (Left reason)) _ = report ("projectDhall binding not written: " <> reason)
writeProjectDhallBindingWith report readSchema readSource directory (Just (Right before)) (Just (Right baseline)) journal = do
  after <- readSchema
  source <- readSource
  case (after, source) of
    (Left reason, _) -> report ("projectDhall binding not written: " <> reason)
    (_, Left reason) -> report ("projectDhall binding not written: " <> reason)
    (Right current, Right stamp)
      | baselineSubstrate baseline /= LinuxCPU ->
          report "projectDhall binding not written: wrong substrate"
      | stamp /= baselineSource baseline -> report "projectDhall binding not written: source changed"
      | before /= current -> report "projectDhall binding not written: schema changed"
      | otherwise -> forM_ (invocationRecords baseline journal) $ \case
          Left reason -> report ("projectDhall binding skipped: " <> reason)
          Right record -> when (validationRecordGate record == JitmlUnit) $
            case mkProjectDhallBinding before current record of
              Left reason -> report ("projectDhall binding skipped: " <> reason)
              Right binding -> do
                result <- writeProjectDhallBindingAtomic directory binding
                case result of
                  Left reason -> report ("projectDhall binding not written: " <> reason)
                  Right _ -> pure ()

-- | Only an unfiltered CPU convergence run acquires and invalidates this epoch.
captureRepositoryScanBaseline
  :: Maybe Substrate -> [Text] -> Bool -> IO (Maybe (Either Text RepositoryScanStamp))
captureRepositoryScanBaseline = captureRepositoryScanBaselineWith (computeRepositoryScanStampIn ".") candidateValidationDirectory

captureRepositoryScanBaselineWith
  :: IO (Either Text RepositoryScanStamp)
  -> FilePath
  -> Maybe Substrate
  -> [Text]
  -> Bool
  -> IO (Maybe (Either Text RepositoryScanStamp))
captureRepositoryScanBaselineWith _ _ _ _ False = pure Nothing
captureRepositoryScanBaselineWith readScan directory (Just LinuxCPU) targets True
  | "jitml-model-convergence" `elem` targets = do
      removed <-
        try (removeFile (directory </> repositoryScanBindingFileName)) :: IO (Either IOException ())
      case removed of
        Left exception
          | not (isDoesNotExistError exception) ->
              pure (Just (Left ("could not invalidate repository scan binding: " <> Text.pack (show exception))))
        _ -> Just <$> readScan
captureRepositoryScanBaselineWith _ _ _ _ _ = pure Nothing

writeRepositoryScanBinding
  :: Maybe (Either Text RepositoryScanStamp)
  -> Maybe (Either Text ValidationBaseline)
  -> InvocationJournal
  -> IO ()
writeRepositoryScanBinding =
  writeRepositoryScanBindingWith
    writeErrorLineIO
    (computeRepositoryScanStampIn ".")
    computeSourceStamp
    candidateValidationDirectory

writeRepositoryScanBindingWith
  :: (Text -> IO ())
  -> IO (Either Text RepositoryScanStamp)
  -> IO (Either Text SourceStamp)
  -> FilePath
  -> Maybe (Either Text RepositoryScanStamp)
  -> Maybe (Either Text ValidationBaseline)
  -> InvocationJournal
  -> IO ()
writeRepositoryScanBindingWith _ _ _ _ Nothing _ _ = pure ()
writeRepositoryScanBindingWith report _ _ _ (Just (Left reason)) _ _ = report ("repository scan binding not written: " <> reason)
writeRepositoryScanBindingWith report _ _ _ (Just (Right _)) Nothing _ = report "repository scan binding not written: no validation baseline"
writeRepositoryScanBindingWith report _ _ _ (Just (Right _)) (Just (Left reason)) _ = report ("repository scan binding not written: " <> reason)
writeRepositoryScanBindingWith report readScan readSource directory (Just (Right before)) (Just (Right baseline)) journal = do
  after <- readScan
  source <- readSource
  case (after, source) of
    (Left reason, _) -> report ("repository scan binding not written: " <> reason)
    (_, Left reason) -> report ("repository scan binding not written: " <> reason)
    (Right current, Right stamp)
      | baselineSubstrate baseline /= LinuxCPU ->
          report "repository scan binding not written: wrong substrate"
      | stamp /= baselineSource baseline -> report "repository scan binding not written: source changed"
      | before /= current -> report "repository scan binding not written: scan inputs changed"
      | otherwise -> forM_ (invocationRecords baseline journal) $ \case
          Left reason -> report ("repository scan binding skipped: " <> reason)
          Right record -> when (validationRecordGate record == JitmlModelConvergence) $
            case mkRepositoryScanBinding before current record of
              Left reason -> report ("repository scan binding skipped: " <> reason)
              Right binding -> do
                result <- writeRepositoryScanBindingAtomic directory binding
                case result of
                  Left reason -> report ("repository scan binding not written: " <> reason)
                  Right _ -> pure ()

-- | The names of the environment variables that make a run something other than
-- the standing invocation its recorded command claims: any non-empty @TASTY_*@
-- variable except the presentational ones. @TASTY_PATTERN@ drops tests,
-- @TASTY_TIMEOUT@ and the @TASTY_QUICKCHECK_*@ variables weaken them, and none of
-- that appears in the command. Sorted, so the diagnostic is stable.
runAlteringEnvironment :: [(String, String)] -> [Text]
runAlteringEnvironment environment =
  sort
    [ Text.pack name
    | (name, value) <- environment
    , "TASTY_" `isPrefixOf` name
    , name `notElem` presentationalTastyVariables
    , not (null value)
    ]
 where
  presentationalTastyVariables =
    ["TASTY_ANSI_TRICKS", "TASTY_COLOR", "TASTY_HIDE_SUCCESSES", "TASTY_NUM_THREADS"]

-- | Write one record per journal entry, unless the tree changed during the run.
-- Anything that keeps a record from being written is reported on standard error
-- and never changes the outcome of the test command.
writeValidationRecords :: Maybe (Either Text ValidationBaseline) -> InvocationJournal -> IO ()
writeValidationRecords =
  writeValidationRecordsWith
    writeErrorLineIO
    computeSourceStamp
    candidateValidationDirectory

-- | 'writeValidationRecords' with the diagnostic sink, the post-run source stamp,
-- and the destination directory supplied, so a test can drive the tree-changed
-- refusal and the write without touching the working directory or standard error.
writeValidationRecordsWith
  :: (Text -> IO ())
  -> IO (Either Text SourceStamp)
  -> FilePath
  -> Maybe (Either Text ValidationBaseline)
  -> InvocationJournal
  -> IO ()
writeValidationRecordsWith _ _ _ Nothing _ = pure ()
writeValidationRecordsWith report _ _ (Just (Left reason)) _ =
  report ("validation records not written: " <> reason)
writeValidationRecordsWith report currentStamp directory (Just (Right baseline)) journal = do
  after <- currentStamp
  case after of
    Left reason ->
      report ("validation records not written: " <> reason)
    Right stamp
      | stamp /= baselineSource baseline ->
          report "validation records not written: the source tree changed while the gates ran"
      | otherwise ->
          forM_ (zip gateEntries (invocationRecords baseline journal)) $ \(entry, result) ->
            case result of
              Left reason -> report ("validation record skipped: " <> reason)
              Right record -> do
                written <- writeValidationRecordAtomic directory record
                case written of
                  Left reason -> report ("validation record not written: " <> reason)
                  Right _path -> pure ()
                when
                  (validationRecordGate record == JitmlHyperparameter && validationRecordSubstrate record == LinuxCPU)
                  $ writeTuningDevice entry record
                forM_ bootstrapScopes $ \scope ->
                  when
                    ( bootstrapScopeCommandMatches
                        scope
                        (validationRecordGate record)
                        (validationRecordSubstrate record)
                        (invocationCommand entry)
                    )
                    $ writeScoped scope entry record
                forM_ numericalScopes $ \scope ->
                  when
                    ( numericalScopeCommandMatches
                        scope
                        (validationRecordGate record)
                        (validationRecordSubstrate record)
                        (invocationCommand entry)
                    )
                    $ writeNumerical scope entry record
                when
                  ( inventoryScopeCommandMatches
                      (validationRecordGate record)
                      (validationRecordSubstrate record)
                      (invocationCommand entry)
                  )
                  $ writeInventory entry record
                when
                  ( ownerScopeCommandMatches
                      (validationRecordGate record)
                      (validationRecordSubstrate record)
                      (invocationCommand entry)
                  )
                  $ writeOwner entry record
                forM_ selectionScopes $ \scope ->
                  when
                    ( selectionScopeCommandMatches
                        scope
                        (validationRecordGate record)
                        (validationRecordSubstrate record)
                        (invocationCommand entry)
                    )
                    $ writeSelection scope entry record
 where
  gateEntries =
    [ entry
    | entry <- invocationJournalEntries journal
    , Just _ <- [parseValidationGate (invocationStanza entry)]
    ]
  writeTuningDevice entry record = do
    let path = directory </> tuningDeviceFileName
    removed <- try (removeFile path) :: IO (Either IOException ())
    case removed of
      Left exception
        | not (isDoesNotExistError exception) ->
            report ("tuning device candidate not replaced: " <> Text.pack (show exception))
      _ -> case invocationResult entry of
        Passed transcript
          | tuningDeviceCaptureEligible record (processTranscriptStdout transcript) -> do
              observed <- observeTuningCpuArtifactIn "."
              case observed of
                Left reason -> report ("tuning device artifact not observed: " <> reason)
                Right (bytes, identity) ->
                  case tuningDeviceEvidenceBytes record (processTranscriptStdout transcript) bytes identity of
                    Nothing -> report "tuning device artifact differs from test observation"
                    Just evidence -> do
                      result <- writeTuningDeviceEvidenceAtomic directory evidence
                      case result of
                        Left reason -> report ("tuning device candidate not written: " <> reason)
                        Right _ -> pure ()
        _ -> pure ()

  writeScoped scope entry record = do
    let path = directory </> bootstrapScopeFileName scope
    -- Remove the previous candidate first: a later zero-test or failed capture
    -- must never leave an earlier successful candidate looking like this run.
    removed <-
      try
        ( do
            exists <- doesFileExist path
            when exists (removeFile path)
        )
        :: IO (Either IOException ())
    case removed of
      Left exception -> report ("scoped validation record not replaced: " <> Text.pack (show exception))
      Right () ->
        if bootstrapScopeResultMatches scope (invocationResult entry)
          then do
            result <- writeBootstrapValidationRecordAtomic directory scope record
            case result of
              Left reason -> report ("scoped validation record not written: " <> reason)
              Right _ -> pure ()
          else report "scoped validation record not written: selected test count was not observed"

  writeNumerical scope entry record = do
    let path = directory </> numericalScopeFileName scope
    removed <-
      try
        ( do
            exists <- doesFileExist path
            when exists (removeFile path)
        )
        :: IO (Either IOException ())
    case removed of
      Left exception -> report ("numerical validation record not replaced: " <> Text.pack (show exception))
      Right () ->
        if resultMatchesCount (numericalScopeExpectedCount scope) (invocationResult entry)
          then do
            result <- writeNumericalValidationRecordAtomic directory scope record
            case result of
              Left reason -> report ("numerical validation record not written: " <> reason)
              Right _ -> pure ()
          else report "numerical validation record not written: selected test count was not observed"

  writeInventory entry record = do
    let path = directory </> inventoryScopeFileName
        selectionPath = directory </> inventorySelectionFileName
    removed <-
      try
        ( do
            forM_ [path, selectionPath] $ \candidate -> do
              exists <- doesFileExist candidate
              when exists (removeFile candidate)
        )
        :: IO (Either IOException ())
    case removed of
      Left exception -> report ("inventory validation record not replaced: " <> Text.pack (show exception))
      Right () ->
        if inventoryResultMatches (invocationResult entry)
          then case invocationResult entry of
            Passed transcript -> case inventorySelectionEvidenceBytes record (processTranscriptStdout transcript) of
              Nothing -> report "inventory validation record not written: test executable identity was not observed"
              Just selection -> do
                selectionResult <- writeInventorySelectionAtomic directory selection
                case selectionResult of
                  Left reason -> report ("inventory selection not written: " <> reason)
                  Right _ -> do
                    result <- writeInventoryValidationRecordAtomic directory record
                    case result of
                      Left reason -> report ("inventory validation record not written: " <> reason)
                      Right _ -> pure ()
            _ -> do
              result <- writeInventoryValidationRecordAtomic directory record
              case result of
                Left reason -> report ("inventory validation record not written: " <> reason)
                Right _ -> pure ()
          else report "inventory validation record not written: exact selected test results were not observed"

  writeOwner entry record = do
    removed <-
      try
        ( forM_
            [ownerScopeFileName, ownerSelectionFileName, authorityReviewBindingFileName]
            removeOwnerCandidate
        )
        :: IO (Either IOException ())
    case removed of
      Left exception -> report ("owner selection not replaced: " <> Text.pack (show exception))
      Right () -> case invocationResult entry of
        Passed transcript
          | selectedResultMatches ownerScopeCasePaths (invocationResult entry) ->
              case ownerSelectionEvidenceBytes record (processTranscriptStdout transcript) of
                Nothing -> report "owner selection not written: test executable identity was not observed"
                Just selection -> do
                  selectionResult <- writeOwnerSelectionAtomic directory selection
                  case selectionResult of
                    Left reason -> report ("owner selection not written: " <> reason)
                    Right _ -> do
                      result <- writeOwnerValidationRecordAtomic directory record
                      either (report . ("owner record not written: " <>)) (const (pure ())) result
        _ -> report "owner selection not written: exact passing selected results were not observed"
  writeSelection scope entry record = do
    removed <-
      try
        ( forM_
            [selectionScopeRecordFile scope, selectionScopeReceiptFile scope]
            removeOwnerCandidate
        )
        :: IO (Either IOException ())
    case removed of
      Left exception -> report ("selection scope not replaced: " <> Text.pack (show exception))
      Right () -> case invocationResult entry of
        Passed transcript
          | selectedResultMatches (selectionScopeCases scope) (invocationResult entry) ->
              case selectionScopeEvidenceBytes scope record (processTranscriptStdout transcript) of
                Nothing -> report "selection scope not written: test executable identity was not observed"
                Just selection -> do
                  selectionResult <- writeSelectionScopeReceiptAtomic directory scope selection
                  case selectionResult of
                    Left reason -> report ("selection scope not written: " <> reason)
                    Right _ -> do
                      result <- writeSelectionScopeRecordAtomic directory scope record
                      either (report . ("selection scope record not written: " <>)) (const (pure ())) result
        _ -> report "selection scope not written: exact passing selected results were not observed"
  removeOwnerCandidate name = do
    removed <- try (removeFile (directory </> name)) :: IO (Either IOException ())
    case removed of
      Left exception | not (isDoesNotExistError exception) -> ioError exception
      _ -> pure ()

-- | A passing result must name each registered case exactly once as well as
-- report the exact count. Failure outcomes still replace an earlier pass.
inventoryResultMatches :: InvocationResult -> Bool
inventoryResultMatches = selectedResultMatches inventoryScopeCasePaths

selectedResultMatches :: [[Text]] -> InvocationResult -> Bool
selectedResultMatches expectedPaths result =
  resultMatchesCount (length expectedPaths) result && case result of
    Passed transcript ->
      let (_, _, paths) = foldl' collect (False, [], []) (Text.lines (processTranscriptStdout transcript))
       in sort paths == sort expectedPaths
    _ -> True
 where
  collect (active, parents, found) line
    | not active =
        if Text.strip line == rootName
          then (True, [(indent line, rootName)], found)
          else (False, parents, found)
    | "All " `Text.isPrefixOf` Text.strip line = (False, [], found)
    | Text.null (Text.strip line) = (True, parents, found)
    | otherwise =
        let body = Text.strip line
            current = indent line
            ancestors = takeWhile ((< current) . fst) parents
            (name, suffix) = Text.breakOn ":" body
            status = Text.stripStart (Text.drop 1 suffix)
            passing =
              not (Text.null suffix) && case Text.stripPrefix "OK" status of
                Nothing -> False
                Just trailing -> Text.null trailing || " (" `Text.isPrefixOf` trailing
         in if passing
              then (True, ancestors, found <> [fmap snd ancestors <> [name]])
              else (True, ancestors <> [(current, body)], found)
  indent line = Text.length line - Text.length (Text.stripStart line)
  -- The stanza the selection runs in is the root of its own expected paths.
  rootName = case expectedPaths of
    (root : _) : _ -> root
    _ -> "jitml-unit"

-- | A successful selection must report exactly its independently registered
-- Tasty count. Failure records retain the failure, rather than an older pass.
bootstrapScopeResultMatches :: BootstrapScope -> InvocationResult -> Bool
bootstrapScopeResultMatches scope = resultMatchesCount (bootstrapScopeExpectedCount scope)

resultMatchesCount :: Int -> InvocationResult -> Bool
resultMatchesCount count result = case result of
  Passed transcript ->
    let expected = "All " <> Text.pack (show count) <> " tests passed ("
        summaries = filter (Text.isPrefixOf "All " . Text.strip) (Text.lines (processTranscriptStdout transcript))
     in case summaries of
          [line] -> expected `Text.isPrefixOf` Text.strip line
          _ -> False
  _ -> True

-- | The records a journal yields. An entry whose stanza is not a validation gate
-- is skipped without a record; an entry the record constructor refuses is
-- reported with the reason.
invocationRecords
  :: ValidationBaseline
  -> InvocationJournal
  -> [Either Text ValidationRecord]
invocationRecords baseline journal =
  [ recordFor gate entry
  | entry <- invocationJournalEntries journal
  , Just gate <- [parseValidationGate (invocationStanza entry)]
  ]
 where
  recordFor gate entry =
    case mkValidationRecord
      gate
      (baselineSubstrate baseline)
      (invocationCommand entry)
      (baselineExecutableSha256 baseline)
      (baselineSource baseline)
      (evidenceFor entry) of
      Left err ->
        Left (invocationStanza entry <> ": " <> renderValidationRecordError err)
      Right record -> Right record

evidenceFor :: InvocationRecord -> RecordEvidence
evidenceFor entry =
  case invocationResult entry of
    Passed transcript ->
      EvidencePassed
        (streamDigest (processTranscriptStdout transcript))
        (streamDigest (processTranscriptStderr transcript))
    Failed failure ->
      EvidenceFailed
        FailedEvidence
          { failedExitCode = exitNumber <$> observedProcessFailureExitCode failure
          , failedStdout = observedProcessFailureStdout failure
          , failedStderr = observedProcessFailureStderr failure
          , failedException = attemptException failure
          }
    NotRun blocker ->
      EvidenceNotRun
        (blockedByStanza blocker)
        (observedProcessFailureCommand (blockedByFailure blocker))
    NotRunAfterRefinement blocker ->
      EvidenceNotRun
        (refinementBlockerStanza blocker)
        (refinementBlockerName blocker <> ": " <> refinementBlockerDetail blocker)
 where
  exitNumber ExitSuccess = 0
  exitNumber (ExitFailure code) = code
  attemptException failure =
    case failure of
      ObservedProcessExitFailure _ -> Nothing
      ObservedProcessAttemptFailure attempt ->
        Just
          ( nonEmptyOr
              "the runner raised without exception text"
              (Text.strip (processAttemptFailureException attempt))
          )
  nonEmptyOr fallback text
    | Text.null text = fallback
    | otherwise = text

streamDigest :: Text -> Text
streamDigest = sha256Hex . Text.Encoding.encodeUtf8

-- | The SHA-256 of the running executable, streamed so a large binary is never
-- held in memory.
executableSha256 :: IO (Either Text Text)
executableSha256 = do
  path <- getExecutablePath
  hashed <- try (LazyByteString.readFile path >>= evaluate . SHA256.hashlazy)
  pure $ case hashed of
    Left exception ->
      Left ("could not hash the running executable: " <> Text.pack (show (exception :: IOException)))
    Right digest -> Right (hexBytes digest)

-- | Independently read and load the bounded cache artifact named by the CPU kernel.
observeTuningCpuArtifactIn :: FilePath -> IO (Either Text (ByteString.ByteString, Text))
observeTuningCpuArtifactIn root = do
  let path =
        root </> ".build" </> "jit" </> "linux-cpu" </> Text.unpack (Cache.hashHex mlpOneDnnHash) <> ".so"
      readArtifact = do
        linked <- pathIsSymbolicLink path
        if linked
          then ioError (userError "artifact is a symbolic link")
          else
            withBinaryFile path ReadMode (\handle -> ByteString.hGet handle (64 * 1024 * 1024 + 1))
  first <- try readArtifact :: IO (Either IOException ByteString.ByteString)
  case first of
    Left exception -> pure (Left (Text.pack (show exception)))
    Right bytes
      | ByteString.length bytes > 64 * 1024 * 1024
          || ByteString.take 4 bytes /= ByteString.pack [0x7f, 0x45, 0x4c, 0x46] ->
          pure (Left "artifact is not a bounded ELF library")
      | otherwise -> do
          identity <- executedArtifactIdentity LoadableSymbolLaunch path
          second <- try readArtifact :: IO (Either IOException ByteString.ByteString)
          pure $ case (identity, second) of
            (Right name, Right again)
              | name == "mlp-forward-backward-tanh-linear" && sha256Hex bytes == sha256Hex again ->
                  Right (bytes, name)
            _ -> Left "artifact identity or stability check failed"
