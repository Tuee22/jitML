{-# LANGUAGE OverloadedStrings #-}

-- | Phase 288 - the versioned @jitml-validation-record@ that persists one gate
-- invocation as committed evidence.
--
-- One record describes one @(gate, substrate)@ run: the exact rendered command,
-- whether it @Passed@, @Failed@, or was @NotRun@, digests of the streams it
-- produced, the SHA-256 of the executable that ran it, and the
-- 'JitML.Product.SourceDigest.SourceStamp' of the code roots it ran against.
-- A failed run retains both complete output streams (development-plan standards
-- rule N); a passed run retains only their digests, because the committed record
-- must stay small enough to live in the tree. The record carries no clock and no
-- duration, so the same run always renders the same bytes.
--
-- The wire is one line of canonical JSON followed by a newline. Admission
-- decodes strictly (unknown or missing fields are rejected), re-runs the same
-- cross-field validation the smart constructor applies, and finally requires the
-- decoded value to re-render to the exact input bytes. The record is not signed:
-- its integrity rests on that consistency (a failed run's streams must hash to
-- the recorded digests, a passed run may retain none, and the outcome fixes which
-- other fields may be present) and on the reviewed commit that adds it. Nothing
-- pins a record's digest in @src/@, which would change the very source digest the
-- record is bound to.
module JitML.Product.ValidationRecord
  ( ConfigBinding
  , mkConfigBinding
  , renderConfigBinding
  , admitConfigBinding
  , configBindingFileName
  , writeConfigBindingAtomic
  , PlanDocumentBinding
  , mkPlanDocumentBinding
  , renderPlanDocumentBinding
  , admitPlanDocumentBinding
  , planDocumentBindingFileName
  , writePlanDocumentBindingAtomic
  , FilesystemBinding
  , mkFilesystemBinding
  , renderFilesystemBinding
  , admitFilesystemBinding
  , filesystemBindingFileName
  , writeFilesystemBindingAtomic
  , TestExecutableBinding
  , mkTestExecutableBinding
  , renderTestExecutableBinding
  , admitTestExecutableBinding
  , testExecutableBindingFileName
  , writeTestExecutableBindingAtomic
  , ObservedInventory
  , InventoryEntry (..)
  , observedInventoryFileName
  , mkObservedInventory
  , renderObservedInventory
  , admitObservedInventory
  , observedInventorySource
  , observedInventoryEntries
  , writeObservedInventoryAtomic
  , BootstrapScope (..)
  , NumericalScope (..)
  , numericalScopes
  , numericalScopeGate
  , numericalScopeExpectedCount
  , numericalScopeFileName
  , numericalScopeCommandMatches
  , inventoryScopeCommandMatches
  , inventoryScopeCaseNames
  , inventoryScopeCasePaths
  , inventoryScopeExpectedCount
  , inventoryScopeFileName
  , inventorySelectionFileName
  , inventorySelectionEvidenceBytes
  , inventorySelectionEvidenceMatches
  , SelectionScope (..)
  , selectionScopes
  , selectionScopeCommandMatches
  , selectionScopeOption
  , selectionScopesForTargets
  , selectionScopeLiteralPatterns
  , selectionScopeEvidenceBytes
  , selectionScopeEvidenceMatches
  , selectionScopeProbeCode
  , writeSelectionScopeRecordAtomic
  , writeSelectionScopeReceiptAtomic
  , ownerScopeFileName
  , ownerSelectionFileName
  , ownerScopeCasePaths
  , ownerScopeCommandMatches
  , ownerSelectionEvidenceBytes
  , ownerSelectionEvidenceMatches
  , AuthorityReviewBinding
  , mkAuthorityReviewBinding
  , renderAuthorityReviewBinding
  , admitAuthorityReviewBinding
  , authorityReviewBindingFileName
  , writeAuthorityReviewBindingAtomic
  , writeOwnerValidationRecordAtomic
  , writeOwnerSelectionAtomic
  , inventoryFilesystemFileName
  , inventoryFilesystemEvidenceBytes
  , inventoryFilesystemEvidenceMatches
  , writeInventoryFilesystemAtomic
  , inventoryTestMarker
  , filesystemTestMarker
  , fullFilesystemReportedDigest
  , fullTestExecutableReportedDigest
  , tuningDeviceMarker
  , tuningDeviceFileName
  , ProjectDhallBinding
  , mkProjectDhallBinding
  , renderProjectDhallBinding
  , admitProjectDhallBinding
  , projectDhallBindingFileName
  , writeProjectDhallBindingAtomic
  , RepositoryScanBinding
  , mkRepositoryScanBinding
  , renderRepositoryScanBinding
  , admitRepositoryScanBinding
  , repositoryScanBindingFileName
  , writeRepositoryScanBindingAtomic
  , BootstrapBinding
  , mkBootstrapBinding
  , renderBootstrapBinding
  , admitBootstrapBinding
  , bootstrapBindingFileName
  , writeBootstrapBindingAtomic
  , tuningDeviceEvidenceBytes
  , tuningDeviceCaptureEligible
  , tuningDeviceEvidenceMatches
  , writeTuningDeviceEvidenceAtomic
  , writeInventorySelectionAtomic
  , bootstrapScopeCommandMatches
  , bootstrapScopeFileName
  , bootstrapScopeExpectedCount
  , bootstrapScopeGate
  , bootstrapScopes
  , FailedEvidence (..)
  , RecordEvidence (..)
  , ValidationGate (..)
  , ValidationRecord
  , ValidationRecordError (..)
  , admitValidationRecord
  , allValidationGates
  , candidateValidationDirectory
  , committedValidationDirectory
  , mkValidationRecord
  , parseValidationGate
  , renderValidationGate
  , renderValidationRecord
  , renderValidationRecordError
  , hexBytes
  , sha256Hex
  , validationRecordCommand
  , validationRecordEvidence
  , validationRecordExecutableSha256
  , validationRecordFileName
  , validationRecordFormat
  , validationRecordGate
  , validationRecordSource
  , validationRecordSubstrate
  , validationRecordVersion
  , writeValidationRecordAtomic
  , writeValidationRecordAtomicObserved
  , writeConfigBindingAtomicObserved
  , writeBootstrapValidationRecordAtomic
  , writeNumericalValidationRecordAtomic
  , writeInventoryValidationRecordAtomic
  )
where

import Control.Exception (IOException, onException, try)
import Control.Monad (guard, unless)
import Crypto.Hash.SHA256 qualified as SHA256
import Data.Aeson
  ( FromJSON (..)
  , Value
  , eitherDecodeStrict'
  , encode
  , object
  , withObject
  , (.:)
  , (.=)
  )
import Data.Aeson.Key qualified as AesonKey
import Data.Aeson.KeyMap qualified as AesonKeyMap
import Data.Aeson.Types (Object, Parser)
import Data.Aeson.Types qualified
import Data.ByteString (ByteString)
import Data.ByteString qualified as ByteString
import Data.ByteString.Lazy qualified as LazyByteString
import Data.Char (intToDigit, isControl, isDigit, isSpace)
import Data.Either.Combinators (mapLeft, rightToMaybe)
import Data.List qualified as List
import Data.Maybe (isJust, isNothing)
import Data.Set qualified as Set
import Data.Text (Text)
import Data.Text qualified as Text
import Data.Text.Encoding qualified as Text.Encoding
import Data.Word (Word64, Word8)
import System.Directory (createDirectoryIfMissing, removeFile, renameFile)
import System.FilePath (takeFileName, (</>))
import System.IO (hClose, hFlush, openBinaryTempFile)
import System.Posix.Files (setFileMode)

import JitML.Generated.Producers (OutputObserver, OutputStage (..), ignoreOutput)
import JitML.Product.SourceDigest
  ( AuthorityReviewStamp (..)
  , BootstrapStamp (..)
  , ConfigStamp (..)
  , PlanDocumentStamp (..)
  , ProjectDhallStamp (..)
  , RepositoryScanStamp (..)
  , SourceStamp (..)
  , VmProbeCodeStamp (..)
  , clusterProbeCodeFromOutput
  , sourceDigestAlgorithm
  , vmProbeCodeFromOutput
  )
import JitML.Sub.Render (renderSubprocess)
import JitML.Sub.Subprocess (niceArguments, niceExecutable, subprocess)
import JitML.Substrate (Substrate (..), parseSubstrate, renderSubstrate)

-- | The test stanzas @jitml test@ runs. Each is a gate whose invocation can be
-- retained as a record. @jitml docs check@ and @jitml check-code@ are
-- deliberately absent: they are computed when the closure is evaluated, never
-- attested by a file that itself sits inside the tree they check.
data ValidationGate
  = JitmlUnit
  | JitmlIntegration
  | JitmlSlCanonicals
  | JitmlRlCanonicals
  | JitmlHyperparameter
  | JitmlBackends
  | JitmlDaemonLifecycle
  | JitmlE2e
  | JitmlNegativeControls
  | JitmlModelConvergence
  deriving stock (Bounded, Enum, Eq, Ord, Show)

allValidationGates :: [ValidationGate]
allValidationGates = [minBound .. maxBound]

-- | The stanza name, exactly as @jitml test <stanza>@ spells it.
renderValidationGate :: ValidationGate -> Text
renderValidationGate gate =
  case gate of
    JitmlUnit -> "jitml-unit"
    JitmlIntegration -> "jitml-integration"
    JitmlSlCanonicals -> "jitml-sl-canonicals"
    JitmlRlCanonicals -> "jitml-rl-canonicals"
    JitmlHyperparameter -> "jitml-hyperparameter"
    JitmlBackends -> "jitml-backends"
    JitmlDaemonLifecycle -> "jitml-daemon-lifecycle"
    JitmlE2e -> "jitml-e2e"
    JitmlNegativeControls -> "jitml-negative-controls"
    JitmlModelConvergence -> "jitml-model-convergence"

parseValidationGate :: Text -> Maybe ValidationGate
parseValidationGate name =
  List.find ((== name) . renderValidationGate) allValidationGates

-- | A listing is source-bound structural evidence, never a passing test run.
-- The order and case identities are those of each actual CPU-built executable.
data InventoryEntry = InventoryEntry
  { inventoryEntryGate :: !ValidationGate
  , inventoryEntryExecutableSha256 :: !Text
  , inventoryEntryCases :: ![Text]
  }
  deriving stock (Eq, Show)

data ObservedInventory = ObservedInventory !SourceStamp ![InventoryEntry]
  deriving stock (Eq, Show)

observedInventoryFileName :: FilePath
observedInventoryFileName = "observed-linux-cpu-inventory.json"

observedInventorySource :: ObservedInventory -> SourceStamp
observedInventorySource (ObservedInventory source _) = source

observedInventoryEntries :: ObservedInventory -> [InventoryEntry]
observedInventoryEntries (ObservedInventory _ entries) = entries

mkObservedInventory :: SourceStamp -> [InventoryEntry] -> Either Text ObservedInventory
mkObservedInventory source entries
  | stampAlgorithm source /= sourceDigestAlgorithm || not (isCanonicalSha256 (stampSha256 source)) =
      Left "inventory source stamp is not canonical"
  | fmap inventoryEntryGate entries /= allValidationGates =
      Left "inventory does not contain the exact ordered gates"
  | any badEntry entries = Left "inventory contains malformed, duplicate or empty case identities"
  | otherwise = Right (ObservedInventory source entries)
 where
  badEntry entry =
    let cases = inventoryEntryCases entry
        prefix = renderValidationGate (inventoryEntryGate entry) <> "."
     in not (isCanonicalSha256 (inventoryEntryExecutableSha256 entry))
          || null cases
          || length cases /= Set.size (Set.fromList cases)
          || any
            ( \name ->
                not (prefix `Text.isPrefixOf` name)
                  || Text.null (Text.strip (Text.drop (Text.length prefix) name))
                  || Text.any isControl name
            )
            cases

renderObservedInventory :: ObservedInventory -> ByteString
renderObservedInventory (ObservedInventory source entries) =
  LazyByteString.toStrict (encode value) <> "\n"
 where
  value =
    object
      [ "format" .= ("jitml-observed-test-inventory" :: Text)
      , "version" .= (1 :: Int)
      , "substrate" .= ("linux-cpu" :: Text)
      , "source_digest_algorithm" .= stampAlgorithm source
      , "source_sha256" .= stampSha256 source
      , "stanzas" .= fmap stanza entries
      ]
  stanza entry =
    object
      [ "gate" .= renderValidationGate (inventoryEntryGate entry)
      , "executable_sha256" .= inventoryEntryExecutableSha256 entry
      , "cases" .= inventoryEntryCases entry
      ]

admitObservedInventory :: ByteString -> Either Text ObservedInventory
admitObservedInventory bytes = do
  value <- mapLeft Text.pack (eitherDecodeStrict' bytes)
  (source, entries) <-
    mapLeft Text.pack (Data.Aeson.Types.parseEither inventoryParser value)
  snapshot <- mkObservedInventory source entries
  if renderObservedInventory snapshot == bytes
    then Right snapshot
    else Left "inventory bytes are not canonical"
 where
  inventoryParser = withObject "ObservedInventory" $ \value -> do
    requireExactFields
      "ObservedInventory"
      ["format", "version", "substrate", "source_digest_algorithm", "source_sha256", "stanzas"]
      value
    format <- value .: "format"
    version <- value .: "version"
    substrate <- value .: "substrate"
    unless
      ( format == ("jitml-observed-test-inventory" :: Text)
          && version == (1 :: Int)
          && substrate == ("linux-cpu" :: Text)
      )
      $ fail "unsupported inventory format, version or substrate"
    source <- SourceStamp <$> value .: "source_digest_algorithm" <*> value .: "source_sha256"
    entries <- value .: "stanzas" >>= traverse entryParser
    pure (source, entries)
  entryParser = withObject "InventoryEntry" $ \value -> do
    requireExactFields "InventoryEntry" ["gate", "executable_sha256", "cases"] value
    name <- value .: "gate"
    gate <- maybe (fail "unknown inventory gate") pure (parseValidationGate name)
    InventoryEntry gate <$> value .: "executable_sha256" <*> value .: "cases"

writeObservedInventoryAtomic :: FilePath -> ObservedInventory -> IO (Either Text FilePath)
writeObservedInventoryAtomic directory = writeBytesNamedAtomic directory observedInventoryFileName . renderObservedInventory

-- | The independently named, minimal Phase 290.1 test observations. They are
-- not full-stanza records and cannot satisfy a standing gate.
data BootstrapScope
  = BootstrapFixtures
  | BootstrapMissingIndex
  | BootstrapWriter
  | BootstrapLoader
  | BootstrapBackend
  deriving stock (Bounded, Enum, Eq, Ord, Show)

bootstrapScopes :: [BootstrapScope]
bootstrapScopes = [minBound .. maxBound]

bootstrapScopeGate :: BootstrapScope -> ValidationGate
bootstrapScopeGate BootstrapBackend = JitmlBackends
bootstrapScopeGate _ = JitmlUnit

bootstrapScopeExpectedCount :: BootstrapScope -> Int
bootstrapScopeExpectedCount BootstrapFixtures = 6
bootstrapScopeExpectedCount BootstrapMissingIndex = 1
bootstrapScopeExpectedCount BootstrapWriter = 1
bootstrapScopeExpectedCount BootstrapLoader = 1
bootstrapScopeExpectedCount BootstrapBackend = 1

-- | Scoped records have distinct names inside the canonical validation home.
bootstrapScopeFileName :: BootstrapScope -> FilePath
bootstrapScopeFileName scope = "scoped-290-1-" <> suffix <> ".json"
 where
  suffix = case scope of
    BootstrapFixtures -> "bootstrap"
    BootstrapMissingIndex -> "missing-index"
    BootstrapWriter -> "writer"
    BootstrapLoader -> "loader"
    BootstrapBackend -> "backend"

-- | Match exactly the invocation emitted by the existing test orchestrator,
-- including its selected backend lane and opaque Tasty selector. Only a single
-- genuine cabal executable token may precede the expected argument vector.
bootstrapScopeCommandMatches :: BootstrapScope -> ValidationGate -> Substrate -> Text -> Bool
bootstrapScopeCommandMatches scope gate substrate command =
  gate == bootstrapScopeGate scope
    && substrate == LinuxCPU
    && commandHasCabalTail tailText command
 where
  tailText = Text.drop (Text.length "cabal ") $ renderSubprocess $ subprocess "cabal" args
  args = ["test", renderValidationGate gate, "--test-options", options]
  options = case scope of
    BootstrapFixtures -> "-p \"Phase 290 bootstrap\""
    BootstrapMissingIndex -> "-p \"missing current index is a bootstrap drift\""
    BootstrapWriter -> "-p \"Phase 290 scoped candidates\""
    BootstrapLoader -> "-p \"Phase 290 scoped evidence loader\""
    BootstrapBackend -> "-p linux-cpu -p representative"

-- | A separate 290.2 inventory leaves 290.1's five-record contract fixed.
data NumericalScope = NumericalFixtures | NumericalEvidence | NumericalBackend
  deriving stock (Bounded, Enum, Eq, Ord, Show)

numericalScopes :: [NumericalScope]
numericalScopes = [minBound .. maxBound]

numericalScopeGate :: NumericalScope -> ValidationGate
numericalScopeGate NumericalBackend = JitmlBackends
numericalScopeGate _ = JitmlUnit

numericalScopeExpectedCount :: NumericalScope -> Int
numericalScopeExpectedCount NumericalFixtures = 4
numericalScopeExpectedCount NumericalEvidence = 1
numericalScopeExpectedCount NumericalBackend = 1

numericalScopeFileName :: NumericalScope -> FilePath
numericalScopeFileName scope =
  "scoped-290-2-" <> case scope of
    NumericalFixtures -> "numeric.json"
    NumericalEvidence -> "evidence.json"
    NumericalBackend -> "backend.json"

numericalScopeCommandMatches :: NumericalScope -> ValidationGate -> Substrate -> Text -> Bool
numericalScopeCommandMatches scope gate substrate command =
  gate == numericalScopeGate scope && substrate == LinuxCPU && commandHasCabalTail tailText command
 where
  options = case scope of
    NumericalFixtures -> "-p \"Phase 290 numeric hardware\""
    NumericalEvidence -> "-p \"Phase 290 numerical evidence\""
    NumericalBackend -> "-p linux-cpu -p representative"
  args = ["test", renderValidationGate gate, "--test-options", options]
  tailText = Text.drop (Text.length "cabal ") $ renderSubprocess $ subprocess "cabal" args

-- | The inventory controls are a separate 290.3 scope. Their record proves
-- only the selected controls, not the exhaustive inventory or sprint closure.
inventoryScopeExpectedCount :: Int
inventoryScopeExpectedCount = length inventoryScopeCaseNames

-- | Exact leaf names independently enumerated for the selected inventory
-- controls. A count without these names cannot establish the selection.
inventoryScopeCaseNames :: [Text]
inventoryScopeCaseNames =
  [ "complete fixture, real lane and retained journal assignments are accepted"
  , "missing, duplicated and unknown assertions are rejected"
  , "fixture cannot impersonate hardware or a future journal"
  , "assertion transcript requires its exact scope and source"
  , "assertion prerequisites require separate evidence"
  , "bootstrap prerequisite reader separates fixture and CPU backend records"
  , "registered predecessor assertions consume only their retained scopes"
  , "Phase 290 partial projection does not acquire later scopes"
  , "Phase 290 inventory reader binds registered cases to their own scope"
  , "Phase 290 inventory candidate requires the exact command and ten tests"
  ]

-- | Full Tasty paths distinguish identically named leaves in different groups.
inventoryScopeCasePaths :: [[Text]]
inventoryScopeCasePaths =
  [ [ "jitml-unit"
    , "Journal-derived status registry (Phase 288)"
    , group
    , "Phase 290 assertion inventory"
    , name
    ]
  | (group, names) <-
      [ ("phase documents against the projection", take 7 inventoryScopeCaseNames)
      , ("jitml test writes validation records", drop 7 inventoryScopeCaseNames)
      ]
  , name <- names
  ]

inventoryScopeFileName :: FilePath
inventoryScopeFileName = "scoped-290-3-inventory.json"

-- | A curated selection receipt, bound to the scoped record and containing the
-- identity reported by the test process. It is not a full-stanza transcript.
inventorySelectionFileName :: FilePath
inventorySelectionFileName = "scoped-290-3-selection.json"

ownerScopeFileName :: FilePath
ownerScopeFileName = "scoped-291-1-owner.json"

authorityReviewBindingFileName :: FilePath
authorityReviewBindingFileName = "scoped-291-1-review.json"

-- | Binds stable review inputs to the exact selected owner-control record. It
-- does not by itself prove the complete ownership-transfer acceptance.
data AuthorityReviewBinding = AuthorityReviewBinding !AuthorityReviewStamp !Text
  deriving stock (Eq, Show)

mkAuthorityReviewBinding
  :: AuthorityReviewStamp
  -> AuthorityReviewStamp
  -> ValidationRecord
  -> Either Text AuthorityReviewBinding
mkAuthorityReviewBinding before after record
  | before /= after = Left "authority review inputs changed during invocation"
  | not (isCanonicalSha256 (authorityReviewStampSha256 before)) =
      Left "authority review digest is not canonical"
  | not (ownerScopeCommandMatches (recordGate record) (recordSubstrate record) (recordCommand record)) =
      Left "authority review requires the selected owner controls"
  | EvidencePassed {} <- recordEvidence record =
      Right (AuthorityReviewBinding before (sha256Hex (renderValidationRecord record)))
  | otherwise = Left "authority review requires a passing record"

renderAuthorityReviewBinding :: AuthorityReviewBinding -> ByteString
renderAuthorityReviewBinding (AuthorityReviewBinding stamp recordHash) =
  LazyByteString.toStrict
    ( encode
        ( object
            [ "format" .= ("jitml-authority-review-binding" :: Text)
            , "version" .= (1 :: Int)
            , "review_sha256" .= authorityReviewStampSha256 stamp
            , "record_sha256" .= recordHash
            ]
        )
    )
    <> "\n"

admitAuthorityReviewBinding
  :: ValidationRecord -> AuthorityReviewStamp -> ByteString -> Either Text AuthorityReviewBinding
admitAuthorityReviewBinding record current bytes = do
  value <- mapLeft Text.pack (eitherDecodeStrict' bytes)
  (stamp, recordHash) <- mapLeft Text.pack (Data.Aeson.Types.parseEither parser value)
  expected <- mkAuthorityReviewBinding stamp current record
  let actual = AuthorityReviewBinding stamp recordHash
  if actual == expected && renderAuthorityReviewBinding actual == bytes
    then Right actual
    else Left "authority review binding does not match record or canonical bytes"
 where
  parser = withObject "AuthorityReviewBinding" $ \value -> do
    requireExactFields
      "AuthorityReviewBinding"
      ["format", "version", "review_sha256", "record_sha256"]
      value
    format <- value .: "format"
    version <- value .: "version"
    unless (format == ("jitml-authority-review-binding" :: Text) && version == (1 :: Int)) $
      fail "unsupported authority review binding"
    digest <- value .: "review_sha256"
    recordHash <- value .: "record_sha256"
    pure (AuthorityReviewStamp digest, recordHash)

writeAuthorityReviewBindingAtomic
  :: FilePath -> ValidationRecord -> AuthorityReviewBinding -> IO (Either Text FilePath)
writeAuthorityReviewBindingAtomic directory record binding@(AuthorityReviewBinding stamp _) =
  case mkAuthorityReviewBinding stamp stamp record of
    Right expected
      | binding == expected ->
          writeBytesNamedAtomic
            directory
            authorityReviewBindingFileName
            (renderAuthorityReviewBinding binding)
    _ -> pure (Left "authority review binding does not match record")

ownerSelectionFileName :: FilePath
ownerSelectionFileName = "scoped-291-1-selection.json"

ownerScopeCasePaths :: [[Text]]
ownerScopeCasePaths =
  [ ["jitml-unit", "canonical owner registry detects missing and conflicting owners"]
  , ["jitml-unit", "canonical owner declarations expose conflicting claims"]
  , ["jitml-unit", "canonical owner transfer acceptance passes on the governed documents"]
  ,
    [ "jitml-unit"
    , "canonical owner transfer acceptance refuses unresolved references and doctrine loss"
    ]
  ]

-- | A sprint-scoped selected-control family: an exact Tasty selection of
-- `jitml-unit` cases, its record and its exact-case receipt. The selection is
-- never a full-stanza transcript.
data SelectionScope = SelectionScope
  { selectionScopeGate :: !ValidationGate
  , selectionScopeSprint :: !Text
  , selectionScopeRecordFile :: !FilePath
  , selectionScopeReceiptFile :: !FilePath
  , selectionScopePattern :: !Text
  , selectionScopeCases :: ![[Text]]
  }
  deriving stock (Eq, Show)

selectionScopes :: [SelectionScope]
selectionScopes =
  [ metadataSelectionScope
  , linksSelectionScope
  , producersSelectionScope
  , pathGuardSelectionScope
  , portabilitySelectionScope
  , familyIdentitySelectionScope
  , familyRetirementSelectionScope
  , outcomeTypesSelectionScope
  , outcomeReceiptsSelectionScope
  , admissionManifestSelectionScope
  , admissionReadersSelectionScope
  , admissionRetirementSelectionScope
  , helperSelectionScope
  , vmLifecycleSelectionScope
  , nodePodArithmeticSelectionScope
  , clusterObservationSelectionScope
  , dispatchSelectionScope
  , cancellationSelectionScope
  , supervisorManifestSelectionScope
  , supervisorObserverSelectionScope
  , supervisorSafetySelectionScope
  , realnessDetectorSelectionScope
  , realnessAuthoritySelectionScope
  , prospectiveCriteriaSelectionScope
  , prospectiveReaderSelectionScope
  , prospectiveReviewSelectionScope
  , tuningMemorySelectionScope
  , tuningRowSelectionScope
  , tuningReplaySelectionScope
  , tuningLiveSelectionScope
  , supervisedMemorySelectionScope
  , onPolicyFailureCohortSelectionScope
  , sacPolicyGradientSelectionScope
  , trpoStageObservationSelectionScope
  , connect4SaturationSelectionScope
  , hexUnsaturatedSelectionScope
  , campaignManifestAuthoritySelectionScope
  , atomicRowCommitSelectionScope
  , retentionRetrySelectionScope
  , crashRecoverySelectionScope
  ]
    <> supervisedReadinessSelectionScopes
    <> onPolicyReadinessSelectionScopes

-- | 291.2: metadata and execution-target boundary controls.
metadataSelectionScope :: SelectionScope
metadataSelectionScope =
  SelectionScope
    { selectionScopeGate = JitmlUnit
    , selectionScopeSprint = "291.2"
    , selectionScopeRecordFile = "scoped-291-2-metadata.json"
    , selectionScopeReceiptFile = "scoped-291-2-selection.json"
    , selectionScopePattern =
        "/docs metadata/ || /docs root metadata/ || /execution target boundary/ || /execution boundary registration/"
    , selectionScopeCases =
        [ ["jitml-unit", name]
        | name <-
            [ "docs metadata check accepts complete governed headers"
            , "docs metadata check rejects missing required headers"
            , "docs metadata ignores fenced and nested example headers"
            , "docs metadata rejects empty and duplicate required fields"
            , "docs metadata check reconciles generated-section markers"
            , "docs metadata rejects duplicate and reversed generated markers"
            , "docs metadata check ignores generated markers inside Markdown examples"
            , "docs root metadata check accepts complete root-doc headers"
            , "docs root metadata check rejects missing root header fields"
            , "execution target boundary requires labeled summary and owning phase"
            , "execution boundary registration does not apply to documentation standards"
            , "docs metadata acceptance passes on the governed documents"
            , "docs metadata acceptance refuses missing headers"
            ]
        ]
    }

-- | 291.3: link, anchor and generated-region controls.
linksSelectionScope :: SelectionScope
linksSelectionScope =
  SelectionScope
    { selectionScopeGate = JitmlUnit
    , selectionScopeSprint = "291.3"
    , selectionScopeRecordFile = "scoped-291-3-links.json"
    , selectionScopeReceiptFile = "scoped-291-3-selection.json"
    , selectionScopePattern =
        "/generated sections/ || /pinned generated source/ || /documentation links/ || /documentation anchor/"
    , selectionScopeCases =
        [ ["jitml-unit", name]
        | name <-
            [ "generated sections reject repeated markers before replacement"
            , "generated sections reject nested and crossing regions"
            , "generated sections do not replace fenced examples"
            , "pinned generated source rejects missing and altered bytes"
            , "relative documentation links resolve files directories and encoded names"
            , "relative documentation links reject malformed percent escapes"
            , "relative documentation links include raw HTML destinations"
            , "relative documentation links parse srcset URL candidates"
            , "documentation anchors resolve headings duplicates and explicit HTML"
            , "documentation anchors resolve Unicode and contextual casing"
            , "documentation anchors resolve HTML and SVG IDs"
            , "documentation anchor batches observe shared targets and later changes"
            , "documentation links acceptance passes on the governed documents"
            , "documentation links acceptance refuses broken targets and markers"
            ]
        ]
    }

-- | 292.1: the generated producer and root inventory.
producersSelectionScope :: SelectionScope
producersSelectionScope =
  simpleSelectionScope
    "292.1"
    "scoped-292-1-producers.json"
    "scoped-292-1-selection.json"
    "/generated producer inventory/"
    [ "generated producer inventory covers every build root referenced by source"
    , "generated producer inventory refuses an unregistered root"
    , "generated producer inventory declares exposure, suffixes and boundary for every root"
    , "generated producer inventory matches the documented roots"
    ]

-- | 292.2: the generated-path guard controls and early refusal.
pathGuardSelectionScope :: SelectionScope
pathGuardSelectionScope =
  simpleSelectionScope
    "292.2"
    "scoped-292-2-guard.json"
    "scoped-292-2-selection.json"
    "/generated path guard/"
    [ "generated path guard controls pass on the actual guard"
    , "generated path guard refuses an unsafe fixture tree and accepts a clean one"
    ]

-- | 292.3: the retired host-filesystem proof stays retired.
portabilitySelectionScope :: SelectionScope
portabilitySelectionScope =
  simpleSelectionScope
    "292.3"
    "scoped-292-3-portability.json"
    "scoped-292-3-selection.json"
    "/portability boundary/"
    [ "portability boundary acceptance passes on the governed documents"
    , "portability boundary acceptance refuses a retained WSL2 venue"
    ]

-- | 293.1: owned family identity and bounded capture. Each case path is a
-- group and a leaf directly under the unit stanza.
familyIdentitySelectionScope :: SelectionScope
familyIdentitySelectionScope =
  groupedSelectionScope
    "293.1"
    "scoped-293-1-family.json"
    "scoped-293-1-selection.json"
    "/Phase 293.1/"
    [
      ( "Phase 293.1 finite exits"
      ,
        [ "zero exit retains exact status and complete streams"
        , "nonzero exit retains exact status and complete streams"
        , "silent child retains exact status and empty streams"
        , "exit during observation retains the actual terminal result"
        ]
      )
    ,
      ( "Phase 293.1 bounded capture"
      ,
        [ "simultaneous stdout and stderr floods complete without deadlock"
        , "disk backed stream capture respects its configured bounds"
        ]
      )
    ,
      ( "Phase 293.1 ownership identity"
      ,
        [ "wrong ownership identity is refused"
        , "stale PID is refused as ownership proof"
        , "owned identity survives live exec transitions"
        , "empty live environment refuses within a bounded observation"
        ]
      )
    ,
      ( "Phase 293.1 operational policy"
      ,
        [ "operational limits do not alter numerical budget or PlanId"
        , "numerical identity does not authorize process ownership"
        , "invalid operational resource limits are refused"
        ]
      )
    ]

-- | 293.2: cancellation, observer handoff and capture failures.
familyRetirementSelectionScope :: SelectionScope
familyRetirementSelectionScope =
  groupedSelectionScope
    "293.2"
    "scoped-293-2-retirement.json"
    "scoped-293-2-selection.json"
    "/Phase 293.2/"
    [
      ( "Phase 293.2 owned retirement"
      ,
        [ "TERM ignoring owned child receives bounded KILL escalation"
        , "owned descendant is retired with its parent"
        , "independent unrelated process remains alive"
        ]
      )
    ,
      ( "Phase 293.2 observer handoff"
      ,
        [ "observer disconnect leaves owned child running"
        , "reconnected observer retrieves the same identity and result"
        ]
      )
    ,
      ( "Phase 293.2 capture failures"
      ,
        [ "reader failure retains primary child failure and stop result"
        , "bounded output exhaustion retains primary child failure and stop result"
        , "bounded disk exhaustion retains primary child failure and stop result"
        ]
      )
    ]

-- | 294.1: typed primary and cleanup outcomes.
outcomeTypesSelectionScope :: SelectionScope
outcomeTypesSelectionScope =
  groupedSelectionScope
    "294.1"
    "scoped-294-1-outcomes.json"
    "scoped-294-1-selection.json"
    "/Phase 294.1/"
    [
      ( "Phase 294.1 signal outcomes"
      ,
        [ "signal exit retains the actual signal outcome"
        , "delayed child result remains distinct from timeout"
        ]
      )
    ,
      ( "Phase 294.1 failure precedence"
      ,
        [ "body failure remains primary with every secondary failure and stop result"
        , "successful body cannot hide diagnostic or cleanup failure"
        ]
      )
    ,
      ( "Phase 294.1 child rendering"
      , ["failing child behind successful renderer retains child failure"]
      )
    ,
      ( "Phase 294.1 typed terminal outcomes"
      ,
        [ "completed success remains distinct"
        , "scientific refusal remains distinct"
        , "resource refusal remains distinct"
        , "operational timeout remains distinct"
        , "incomplete measurement remains distinct"
        , "capture failure remains distinct"
        , "cancellation remains distinct"
        , "unobserved termination cannot become success"
        , "real signal and delayed child outcomes retain exact identity"
        ]
      )
    ,
      ( "Phase 294.1 primary failure retention"
      ,
        [ "body failure retains diagnostic capture preservation cleanup and stop failures"
        , "successful renderer cannot replace failing child exit"
        , "preservation failure remains secondary to body failure"
        ]
      )
    ]

-- | 294.2: reader failure and terminal receipt controls.
outcomeReceiptsSelectionScope :: SelectionScope
outcomeReceiptsSelectionScope =
  groupedSelectionScope
    "294.2"
    "scoped-294-2-receipts.json"
    "scoped-294-2-selection.json"
    "/Phase 294.2/"
    [
      ( "Phase 294.2 capture states"
      ,
        [ "failed reader remains distinct from missing stream"
        , "truncated stream cannot become complete success"
        , "complete streams retain their exact bytes"
        ]
      )
    ,
      ( "Phase 294.2 partial receipt fixtures"
      ,
        [ "interrupted receipt fixture refuses reopening"
        , "complete receipt fixture reopens with exact identity"
        ]
      )
    ,
      ( "Phase 294.2 failed observation"
      ,
        [ "actual failed observation and stop result are retained"
        , "missing failed observation is not replaced by last passing sample"
        , "incomplete reader remains distinct from reserve failure"
        , "invocation identity and timing survive observation failure"
        ]
      )
    ,
      ( "Phase 294.2 atomic receipt publication"
      ,
        [ "complete terminal receipt is atomically published and reopened"
        , "interrupted partial receipt refuses reopening"
        , "unreadable receipt cannot mint completion"
        , "stale or foreign invocation receipt is refused"
        ]
      )
    ]

-- | 295.1: the immutable aggregate admission manifest, exclusive ownership and policy.
admissionManifestSelectionScope :: SelectionScope
admissionManifestSelectionScope =
  groupedSelectionScope
    "295.1"
    "scoped-295-1-manifest.json"
    "scoped-295-1-selection.json"
    "/Phase 295.1/"
    [
      ( "Phase 295.1 exclusive ownership"
      ,
        [ "duplicate owner refuses admission"
        , "overlapping helper refuses admission"
        , "compiler and diagnostic work count as heavy owners"
        , "unrelated process name does not establish ownership"
        , "single admitted owner retains its exact identity"
        ]
      )
    ,
      ( "Phase 295.1 policy generation"
      ,
        [ "one typed policy generates launch and guard limits"
        , "invalid or inconsistent policy refuses before launch"
        , "CPU idle remains diagnostic while quotas remain enforced"
        ]
      )
    ,
      ( "Phase 295.1 aggregate admission"
      ,
        [ "VM node pod and client allocations count together"
        , "serial helper and image builder transients count together"
        , "compiler observer and unrelated standing load count together"
        , "double reservation refuses admission"
        , "over-budget aggregate refuses before work"
        , "fitting independent allocations admit without hidden capacity"
        ]
      )
    ]

-- | 295.2: effective limit and reserve readers.
admissionReadersSelectionScope :: SelectionScope
admissionReadersSelectionScope =
  groupedSelectionScope
    "295.2"
    "scoped-295-2-readers.json"
    "scoped-295-2-selection.json"
    "/Phase 295.2/"
    [
      ( "Phase 295.2 measurement fixtures"
      ,
        [ "missing measurement refuses admission"
        , "stale measurement refuses admission"
        , "malformed measurement refuses admission"
        , "reserve breach refuses admission"
        , "wrong observed limits refuse admission"
        , "healthy independent measurements admit within budget"
        ]
      )
    ,
      ( "Phase 295.2 cgroup fixtures"
      ,
        [ "cgroup aggregate memory is read without summing shared RSS"
        , "ancestor quota constrains effective CPU and memory"
        , "unlimited and malformed ancestor limits are distinguished"
        , "swap memory and disk remain distinct observations"
        , "valid bounded cgroup fixture is admitted"
        ]
      )
    ,
      ( "Phase 295.2 effective runtime"
      ,
        [ "actual selected runtime and node limits match admitted policy"
        , "actual client and serial helper limits fit the admitted slot"
        , "actual owned family effective quota matches policy before numerical work"
        , "actual memory swap and disk reserves are observed separately"
        , "missing runtime metadata refuses admission"
        , "observed quota mismatch refuses admission"
        , "CPU idle alone does not stop an admitted workload"
        ]
      )
    ,
      ( "Phase 295.2 Linux readers"
      ,
        [ "fixture cgroup ancestry preserves effective limits and shared memory"
        , "actual cgroup and ancestor readers report effective limits"
        , "actual memory pressure and availability remain distinct"
        , "actual swap and disk readers remain distinct"
        ]
      )
    ]

-- | 295.3: failed observation and bounded retirement.
admissionRetirementSelectionScope :: SelectionScope
admissionRetirementSelectionScope =
  groupedSelectionScope
    "295.3"
    "scoped-295-3-retirement.json"
    "scoped-295-3-selection.json"
    "/Phase 295.3/"
    [
      ( "Phase 295.3 bounded retirement"
      ,
        [ "failed sample and actual owned stop result are retained"
        , "incomplete reader is not reported as reserve failure"
        , "owned process and descendant retire within the bound"
        , "unrelated process remains alive"
        , "failed or incomplete stop remains distinct from success"
        ]
      )
    ]

-- | 296.1: bounded image and snapshot helpers and explicit VM lifecycle.
helperSelectionScope :: SelectionScope
helperSelectionScope =
  groupedSelectionScope
    "296.1"
    "scoped-296-1-helpers.json"
    "scoped-296-1-selection.json"
    "/Phase 296.1/"
    [
      ( "Phase 296.1 helper admission"
      ,
        [ "helper name collision refuses before lifecycle work"
        , "missing helper image refuses before lifecycle work"
        , "excessive unpacked allocation refuses before lifecycle work"
        , "wrong helper limits refuse before lifecycle work"
        ]
      )
    ,
      ( "Phase 296.1 explicit VM lifecycle"
      ,
        [ "tests and builds cannot start a VM implicitly"
        , "login items and fallback profiles cannot start a VM"
        , "reconnecting observers cannot start a VM"
        ]
      )
    ,
      ( "Phase 296.1 helper fit"
      ,
        [ "caller and one serial helper fit the client slot"
        , "actual helper limits are verified before use"
        , "verified cached application image avoids implicit lifecycle builds"
        ]
      )
    ]

-- | 296.2: controlled interruption and original-data readback from a real VM lifecycle.
vmLifecycleSelectionScope :: SelectionScope
vmLifecycleSelectionScope =
  groupedSelectionScope
    "296.2"
    "scoped-296-2-lifecycle.json"
    "scoped-296-2-selection.json"
    "/Phase 296.2/"
    [
      ( "Phase 296.2 43.2.v1.preservation"
      , ["retained assertion control"]
      )
    ,
      ( "Phase 296.2 43.2.v2.restore"
      , ["retained assertion control"]
      )
    ,
      ( "Phase 296.2 43.2.v2.invalidate"
      , ["retained assertion control"]
      )
    ,
      ( "Phase 296.2 43.2.v3.failure"
      , ["retained assertion control"]
      )
    ,
      ( "Phase 296.2 43.2.d1.state"
      , ["retained assertion control"]
      )
    ,
      ( "Phase 296.2 43.2.d4.proof"
      , ["retained assertion control"]
      )
    ,
      ( "Phase 296.2 278.1.rem.recovery-readback"
      , ["retained assertion control"]
      )
    ]

-- | 297.1: generated node and pod arithmetic.
nodePodArithmeticSelectionScope :: SelectionScope
nodePodArithmeticSelectionScope =
  groupedSelectionScope
    "297.1"
    "scoped-297-1-arithmetic.json"
    "scoped-297-1-selection.json"
    "/Phase 297.1/"
    [
      ( "Phase 297.1 51.2.v1.arithmetic"
      , ["retained assertion control"]
      )
    ,
      ( "Phase 297.1 51.2.d1.profile"
      , ["retained assertion control"]
      )
    ,
      ( "Phase 297.1 51.2.d3.peaks"
      , ["retained assertion control"]
      )
    ]

-- | 297.2: observation of a real admitted cluster and its retirement.
clusterObservationSelectionScope :: SelectionScope
clusterObservationSelectionScope =
  groupedSelectionScope
    "297.2"
    "scoped-297-2-observation.json"
    "scoped-297-2-selection.json"
    "/Phase 297.2/"
    [
      ( "Phase 297.2 51.2.v2.observe"
      , ["retained assertion control"]
      )
    ,
      ( "Phase 297.2 51.2.v3.retire"
      , ["retained assertion control"]
      )
    ,
      ( "Phase 297.2 51.2.d2.effective"
      , ["retained assertion control"]
      )
    ,
      ( "Phase 297.2 51.2.d4.refusal"
      , ["retained assertion control"]
      )
    ]

-- | 298.1: resource-aware generic dispatch.
dispatchSelectionScope :: SelectionScope
dispatchSelectionScope =
  groupedSelectionScope
    "298.1"
    "scoped-298-1-dispatch.json"
    "scoped-298-1-selection.json"
    "/Phase 298.1/"
    [
      ( "Phase 298.1 64.2.v1.identity"
      , ["retained assertion control"]
      )
    ,
      ( "Phase 298.1 64.2.v2.plan"
      , ["retained assertion control"]
      )
    ,
      ( "Phase 298.1 64.2.d1.dispatch"
      , ["retained assertion control"]
      )
    ,
      ( "Phase 298.1 64.2.d3.budget"
      , ["retained assertion control"]
      )
    ]

-- | 298.2: portable cancellation integration with real owned children.
cancellationSelectionScope :: SelectionScope
cancellationSelectionScope =
  groupedSelectionScope
    "298.2"
    "scoped-298-2-cancellation.json"
    "scoped-298-2-selection.json"
    "/Phase 298.2/"
    [
      ( "Phase 298.2 64.2.v1.cancel"
      , ["retained assertion control"]
      )
    ,
      ( "Phase 298.2 64.2.v3.failure"
      , ["retained assertion control"]
      )
    ,
      ( "Phase 298.2 64.2.d2.cancel"
      , ["retained assertion control"]
      )
    ,
      ( "Phase 298.2 64.2.rem.daemon"
      , ["retained assertion control"]
      )
    ]

-- | 299.1: immutable attempt manifest and atomic handoff.
supervisorManifestSelectionScope :: SelectionScope
supervisorManifestSelectionScope =
  groupedSelectionScope
    "299.1"
    "scoped-299-1-manifest.json"
    "scoped-299-1-selection.json"
    "/Phase 299.1/"
    [
      ( "Phase 299.1 160.2.d1.manifest"
      , ["retained assertion control"]
      )
    ,
      ( "Phase 299.1 160.2.d4.handoff"
      , ["retained assertion control"]
      )
    ]

-- | 299.2: observer disconnection and campaign ownership.
supervisorObserverSelectionScope :: SelectionScope
supervisorObserverSelectionScope =
  groupedSelectionScope
    "299.2"
    "scoped-299-2-observer.json"
    "scoped-299-2-selection.json"
    "/Phase 299.2/"
    [
      ( "Phase 299.2 160.2.v1.reconnect"
      , ["retained assertion control"]
      )
    ,
      ( "Phase 299.2 160.2.d2.observer"
      , ["retained assertion control"]
      )
    ]

-- | 299.3: safety, preservation, capture outcomes and supervision.
supervisorSafetySelectionScope :: SelectionScope
supervisorSafetySelectionScope =
  groupedSelectionScope
    "299.3"
    "scoped-299-3-safety.json"
    "scoped-299-3-selection.json"
    "/Phase 299.3/"
    [
      ( "Phase 299.3 160.2.v1.cleanup"
      , ["retained assertion control"]
      )
    ,
      ( "Phase 299.3 160.2.v2.owner"
      , ["retained assertion control"]
      )
    ,
      ( "Phase 299.3 160.2.v2.capture"
      , ["retained assertion control"]
      )
    ,
      ( "Phase 299.3 160.2.v3.preserve"
      , ["retained assertion control"]
      )
    ,
      ( "Phase 299.3 160.2.d3.safety"
      , ["retained assertion control"]
      )
    ,
      ( "Phase 299.3 278.1.rem.supervision"
      , ["retained assertion control"]
      )
    ]

-- | 300.1: behavioral realness detector.
realnessDetectorSelectionScope :: SelectionScope
realnessDetectorSelectionScope =
  groupedSelectionScope
    "300.1"
    "scoped-300-1-detector.json"
    "scoped-300-1-selection.json"
    "/Phase 300.1/"
    [
      ( "Phase 300.1 225.2.v1.negative"
      , ["retained assertion control"]
      )
    ,
      ( "Phase 300.1 225.2.v1.indirection"
      , ["retained assertion control"]
      )
    ,
      ( "Phase 300.1 225.2.v2.weights"
      , ["retained assertion control"]
      )
    ,
      ( "Phase 300.1 225.2.d1.cpu"
      , ["retained assertion control"]
      )
    ,
      ( "Phase 300.1 225.2.d3.scope"
      , ["retained assertion control"]
      )
    ,
      ( "Phase 300.1 279.1.behavior.renamed"
      , ["retained assertion control"]
      )
    ,
      ( "Phase 300.1 279.1.behavior.indirection"
      , ["retained assertion control"]
      )
    ,
      ( "Phase 300.1 279.1.behavior.exemption"
      , ["retained assertion control"]
      )
    ]

-- | 300.2: measured/declared authority and witnesses.
realnessAuthoritySelectionScope :: SelectionScope
realnessAuthoritySelectionScope =
  groupedSelectionScope
    "300.2"
    "scoped-300-2-authority.json"
    "scoped-300-2-selection.json"
    "/Phase 300.2/"
    [
      ( "Phase 300.2 225.2.v2.authority"
      , ["retained assertion control"]
      )
    ,
      ( "Phase 300.2 225.2.v3.cpu-controls"
      , ["retained assertion control"]
      )
    ,
      ( "Phase 300.2 225.2.d2.indirection"
      , ["retained assertion control"]
      )
    ,
      ( "Phase 300.2 225.2.d4.authority"
      , ["retained assertion control"]
      )
    ,
      ( "Phase 300.2 277.2.d2.behavior"
      , ["retained assertion control"]
      )
    ,
      ( "Phase 300.2 278.1.witness.binding"
      , ["retained assertion control"]
      )
    ,
      ( "Phase 300.2 279.1.types.metrics"
      , ["retained assertion control"]
      )
    ,
      ( "Phase 300.2 279.1.types.architecture"
      , ["retained assertion control"]
      )
    ,
      ( "Phase 300.2 279.2.v2.behavior"
      , ["retained assertion control"]
      )
    ]

-- | 301.1: independent provenance and prospective policy.
prospectiveCriteriaSelectionScope :: SelectionScope
prospectiveCriteriaSelectionScope =
  groupedSelectionScope
    "301.1"
    "scoped-301-1-criteria.json"
    "scoped-301-1-selection.json"
    "/Phase 301.1/"
    [
      ( "Phase 301.1 245.2.d3.criteria"
      , ["retained assertion control"]
      )
    ,
      ( "Phase 301.1 249.2.d5.criteria"
      , ["retained assertion control"]
      )
    ,
      ( "Phase 301.1 278.1.criteria.provenance"
      , ["retained assertion control"]
      )
    ,
      ( "Phase 301.1 278.1.criteria.self-reference"
      , ["retained assertion control"]
      )
    ,
      ( "Phase 301.1 278.2.v1.policy"
      , ["retained assertion control"]
      )
    ,
      ( "Phase 301.1 278.2.d1.development"
      , ["retained assertion control"]
      )
    ,
      ( "Phase 301.1 283.2.d2.criteria"
      , ["retained assertion control"]
      )
    ]

-- | 301.2: criterion-data readers.
prospectiveReaderSelectionScope :: SelectionScope
prospectiveReaderSelectionScope =
  groupedSelectionScope
    "301.2"
    "scoped-301-2-reader.json"
    "scoped-301-2-selection.json"
    "/Phase 301.2/"
    [
      ( "Phase 301.2 278.2.v2.reader"
      , ["retained assertion control"]
      )
    ,
      ( "Phase 301.2 278.2.d2.criteria"
      , ["retained assertion control"]
      )
    ]

-- | 301.3: review method and tamper negatives.
prospectiveReviewSelectionScope :: SelectionScope
prospectiveReviewSelectionScope =
  groupedSelectionScope
    "301.3"
    "scoped-301-3-review.json"
    "scoped-301-3-selection.json"
    "/Phase 301.3/"
    [
      ( "Phase 301.3 115.2.d4.criteria"
      , ["retained assertion control"]
      )
    ,
      ( "Phase 301.3 278.1.rem.review-keying"
      , ["retained assertion control"]
      )
    ,
      ( "Phase 301.3 278.2.v1.review"
      , ["retained assertion control"]
      )
    ,
      ( "Phase 301.3 278.2.remaining.status"
      , ["retained assertion control"]
      )
    ]

-- | 303.2 requires all three gates. The literal paths preserve group and
-- case boundaries, including periods inside names. Every registered name is
-- independently enumerated; no runtime result supplies its own expected scope.
supervisedReadinessSelectionScopes :: [SelectionScope]
supervisedReadinessSelectionScopes =
  [ named
      JitmlUnit
      "unit"
      "/observation gate/||/checkpoint completion validation/||/Additional supervised learning signal/||/compact supervised qualification policy/||/supervised five-seed cohort plans/||/prescribed supervised cohort execution/||/actual-initial supervised comparison/||/external bar gate rejects non-finite measurements/||/tiny-imagenet-resnet50 ProductRow pins its complete resolved budget/||/Phase 303.2/"
      [
        [ "jitml-unit"
        , "External bar provenance (Phase 278)"
        , "observation gate"
        , "exactly one passing observation of the bar's metric is accepted"
        ]
      ,
        [ "jitml-unit"
        , "External bar provenance (Phase 278)"
        , "observation gate"
        , "observations of other metrics do not disturb the bar's own"
        ]
      ,
        [ "jitml-unit"
        , "External bar provenance (Phase 278)"
        , "observation gate"
        , "a missing observation of the bar's metric is rejected"
        ]
      ,
        [ "jitml-unit"
        , "External bar provenance (Phase 278)"
        , "observation gate"
        , "an identical duplicate observation is rejected"
        ]
      ,
        [ "jitml-unit"
        , "External bar provenance (Phase 278)"
        , "observation gate"
        , "a duplicate carrying a different passing value is rejected for both reasons"
        ]
      ,
        [ "jitml-unit"
        , "External bar provenance (Phase 278)"
        , "observation gate"
        , "the value failure names both the stored value and the evaluated value"
        ]
      ,
        [ "jitml-unit"
        , "External bar provenance (Phase 278)"
        , "observation gate"
        , "a duplicate that would fail the bar is still rejected"
        ]
      ,
        [ "jitml-unit"
        , "External bar provenance (Phase 278)"
        , "observation gate"
        , "a single observation with a substituted threshold is still rejected"
        ]
      ,
        [ "jitml-unit"
        , "External bar provenance (Phase 278)"
        , "observation gate"
        , "a single observation with the opposite goal is rejected on the goal alone"
        ]
      ,
        [ "jitml-unit"
        , "External bar provenance (Phase 278)"
        , "checkpoint completion validation"
        , "a genuine completion is accepted and its repeated observation is a mismatch"
        ]
      ,
        [ "jitml-unit"
        , "Phase 303.2 required scope admission"
        , "the registered readiness contract requires unit ordering and both actual rows"
        ]
      ,
        [ "jitml-unit"
        , "Phase 303.2 required scope admission"
        , "all three independently identified gates are required"
        ]
      ,
        [ "jitml-unit"
        , "Phase 303.2 required scope admission"
        , "a later success cannot overwrite an earlier failed gate"
        ]
      ,
        [ "jitml-unit"
        , "Phase 303.2 required scope admission"
        , "duplicate result identities cannot supply a missing gate"
        ]
      ,
        [ "jitml-unit"
        , "Phase 303.2 required scope admission"
        , "configured scopes cannot share one record identity"
        ]
      ,
        [ "jitml-unit"
        , "Phase 303.2 required scope admission"
        , "unregistered result identities are rejected"
        ]
      ,
        [ "jitml-unit"
        , "Phase 303.2 required scope admission"
        , "success in another sprint cannot replace a required gate"
        ]
      ,
        [ "jitml-unit"
        , "Phase 303.2 required scope admission"
        , "no declared scopes create no completion claim"
        ]
      ,
        [ "jitml-unit"
        , "Phase 303.2 independent bar verdicts"
        , "a borrowed passing criterion cannot change the product bar verdict"
        ]
      ,
        [ "jitml-unit"
        , "Phase 303.2 independent bar verdicts"
        , "a wire passed flag cannot be added to the measurement DTO"
        ]
      ,
        [ "jitml-unit"
        , "Additional supervised learning signal"
        , "classification"
        , "ten-class exact random boundary is 136 correct of 1000"
        ]
      ,
        [ "jitml-unit"
        , "Additional supervised learning signal"
        , "classification"
        , "100-class exact random boundary is 24 correct of 1000"
        ]
      ,
        [ "jitml-unit"
        , "Additional supervised learning signal"
        , "classification"
        , "200-class exact random boundary is 16 correct of 1000"
        ]
      ,
        [ "jitml-unit"
        , "Additional supervised learning signal"
        , "classification"
        , "every constant classifier fails even when it chooses the held-out majority"
        ]
      ,
        [ "jitml-unit"
        , "Additional supervised learning signal"
        , "classification"
        , "a one-class held-out set cannot supply positive signal"
        ]
      ,
        [ "jitml-unit"
        , "Additional supervised learning signal"
        , "classification"
        , "a tiny evaluation cannot bypass the exact random control"
        ]
      ,
        [ "jitml-unit"
        , "Additional supervised learning signal"
        , "classification"
        , "invalid classes, labels, and served counts fail closed"
        ]
      ,
        [ "jitml-unit"
        , "Additional supervised learning signal"
        , "regression"
        , "the held-out mean and every other constant are rejected"
        ]
      ,
        [ "jitml-unit"
        , "Additional supervised learning signal"
        , "regression"
        , "zero-skill equality is rejected for a nonconstant predictor too"
        ]
      ,
        [ "jitml-unit"
        , "Additional supervised learning signal"
        , "regression"
        , "strict improvement and perfect predictions pass"
        ]
      ,
        [ "jitml-unit"
        , "Additional supervised learning signal"
        , "regression"
        , "scale cancels without squared-error overflow or underflow"
        ]
      ,
        [ "jitml-unit"
        , "Additional supervised learning signal"
        , "regression"
        , "opposite largest finite targets do not overflow the mean or deviations"
        ]
      ,
        [ "jitml-unit"
        , "Additional supervised learning signal"
        , "regression"
        , "subnormal target differences retain their variance"
        ]
      ,
        [ "jitml-unit"
        , "Additional supervised learning signal"
        , "regression"
        , "degenerate targets, missing predictions, and nonfinite values fail closed"
        ]
      ,
        [ "jitml-unit"
        , "Additional supervised learning signal"
        , "paired initial-to-final improvement"
        , "classification equality and lower accuracy cannot pass as training improvement"
        ]
      ,
        [ "jitml-unit"
        , "Additional supervised learning signal"
        , "paired initial-to-final improvement"
        , "classification malformed initial counts cannot create an easy baseline"
        ]
      ,
        [ "jitml-unit"
        , "Additional supervised learning signal"
        , "paired initial-to-final improvement"
        , "regression equal errors fail even with different prediction vectors"
        ]
      ,
        [ "jitml-unit"
        , "Additional supervised learning signal"
        , "paired initial-to-final improvement"
        , "exact paired squared error survives subnormal underflow and large-value overflow"
        ]
      ,
        [ "jitml-unit"
        , "Additional supervised learning signal"
        , "paired initial-to-final improvement"
        , "nonfinite or malformed initial predictions do not become infinite-error baselines"
        ]
      ,
        [ "jitml-unit"
        , "compact supervised qualification policy"
        , "fixed seed and work semantics"
        , "only ordered indices zero through four exist and preserve the canonical base seed"
        ]
      ,
        [ "jitml-unit"
        , "compact supervised qualification policy"
        , "fixed seed and work semantics"
        , "seed addition reserves architecture headroom without wrapping Word64 or Int"
        ]
      ,
        [ "jitml-unit"
        , "compact supervised qualification policy"
        , "fixed seed and work semantics"
        , "partial batches preserve the exact unchanged seven-thousand-example budget"
        ]
      ,
        [ "jitml-unit"
        , "compact supervised qualification policy"
        , "fixed seed and work semantics"
        , "zero or overflowing planned work cannot be supplied as an easy target"
        ]
      ,
        [ "jitml-unit"
        , "compact supervised qualification policy"
        , "fixed seed and work semantics"
        , "the contract explicitly binds the new five-seed rule and stricter per-seed alpha"
        ]
      ,
        [ "jitml-unit"
        , "compact supervised qualification policy"
        , "classification whole-cohort and served-run separation"
        , "five improving predictions keep the index-zero metric distinct from their median"
        ]
      ,
        [ "jitml-unit"
        , "compact supervised qualification policy"
        , "classification whole-cohort and served-run separation"
        , "finite below-bar and below-signal outcomes stay in the exact five-member median"
        ]
      ,
        [ "jitml-unit"
        , "compact supervised qualification policy"
        , "classification whole-cohort and served-run separation"
        , "a majority above the historical Tiny floor still fails when only two seeds beat the new random control"
        ]
      ,
        [ "jitml-unit"
        , "compact supervised qualification policy"
        , "classification whole-cohort and served-run separation"
        , "different signal and improvement majorities cannot stand in for three jointly successful runs"
        ]
      ,
        [ "jitml-unit"
        , "compact supervised qualification policy"
        , "classification whole-cohort and served-run separation"
        , "a good median cannot publish index zero below its own unchanged floor"
        ]
      ,
        [ "jitml-unit"
        , "compact supervised qualification policy"
        , "classification whole-cohort and served-run separation"
        , "index zero cannot borrow the other seeds' signal or improvement"
        ]
      ,
        [ "jitml-unit"
        , "compact supervised qualification policy"
        , "classification whole-cohort and served-run separation"
        , "a passing served model does not permit dropping three below-floor members"
        ]
      ,
        [ "jitml-unit"
        , "compact supervised qualification policy"
        , "classification whole-cohort and served-run separation"
        , "all thirty-two improvement patterns obey the three-joint and mandatory-index-zero rule"
        ]
      ,
        [ "jitml-unit"
        , "compact supervised qualification policy"
        , "regression paired exact errors"
        , "finite constant-predictor failures remain alongside three improving positive-skill runs"
        ]
      ,
        [ "jitml-unit"
        , "compact supervised qualification policy"
        , "regression paired exact errors"
        , "the old RMSE ceiling and a good cohort cannot admit a zero-skill index zero"
        ]
      ,
        [ "jitml-unit"
        , "compact supervised qualification policy"
        , "regression paired exact errors"
        , "an unchanged positive-skill regressor cannot claim training improvement"
        ]
      ,
        [ "jitml-unit"
        , "compact supervised qualification policy"
        , "regression paired exact errors"
        , "strict rational skill and improvement remain visible when display RMSE rounds to one"
        ]
      ,
        [ "jitml-unit"
        , "compact supervised qualification policy"
        , "regression paired exact errors"
        , "subnormal target errors cannot vanish into a false paired equality"
        ]
      ,
        [ "jitml-unit"
        , "compact supervised qualification policy"
        , "malformed observations are not finite failing members"
        , "missing, duplicated, reordered or substituted seeds cannot form the cohort"
        ]
      ,
        [ "jitml-unit"
        , "compact supervised qualification policy"
        , "malformed observations are not finite failing members"
        , "every observed budget field must match the original per-run plan"
        ]
      ,
        [ "jitml-unit"
        , "compact supervised qualification policy"
        , "malformed observations are not finite failing members"
        , "wrong prediction kind and impossible initial/final correct counts fail before grading"
        ]
      ,
        [ "jitml-unit"
        , "compact supervised qualification policy"
        , "malformed observations are not finite failing members"
        , "invalid labels, floors, target variance and standardization fail closed"
        ]
      ,
        [ "jitml-unit"
        , "compact supervised qualification policy"
        , "malformed observations are not finite failing members"
        , "nonfinite or missing initial predictions never create an infinitely easy baseline"
        ]
      ,
        [ "jitml-unit"
        , "supervised five-seed cohort plans"
        , "historical field removal and the explicit ten-epoch California counterfactual reconstruct the captured 165 identities"
        ]
      ,
        [ "jitml-unit"
        , "supervised five-seed cohort plans"
        , "regression order stays report-bound and the historical allocation counterfactual reconstructs captured identities"
        ]
      ,
        [ "jitml-unit"
        , "supervised five-seed cohort plans"
        , "regression order field removal rejects missing duplicate and incomplete descriptors"
        ]
      ,
        [ "jitml-unit"
        , "supervised five-seed cohort plans"
        , "California explicitly allocates the default hundred epochs with complete five-seed work and a distinct ten-epoch counterfactual"
        ]
      ,
        [ "jitml-unit"
        , "supervised five-seed cohort plans"
        , "every canonical row and lane has five singleton children with unchanged per-run budgets"
        ]
      ,
        [ "jitml-unit"
        , "supervised five-seed cohort plans"
        , "index zero is exactly the canonical serving plan and other indices have explicit distinct namespaces"
        ]
      ,
        [ "jitml-unit"
        , "supervised five-seed cohort plans"
        , "parent identities are deterministic and injective across every row and lane"
        ]
      ,
        [ "jitml-unit"
        , "supervised five-seed cohort plans"
        , "a modified row with an unchanged semantic PlanId still cannot mint a canonical cohort"
        ]
      ,
        [ "jitml-unit"
        , "supervised five-seed cohort plans"
        , "modified configuration and budget projections cannot mint a canonical cohort"
        ]
      ,
        [ "jitml-unit"
        , "supervised five-seed cohort plans"
        , "a child transport with a substituted lane fails its declared identity"
        ]
      ,
        [ "jitml-unit"
        , "supervised five-seed cohort plans"
        , "every seed plus its architecture offset fits at the combined cohort headroom boundary"
        ]
      ,
        [ "jitml-unit"
        , "supervised five-seed cohort plans"
        , "the length-delimited policy removal rejects missing, duplicate and substituted fields"
        ]
      ,
        [ "jitml-unit"
        , "actual-initial supervised comparison"
        , "canonical raw snapshot refinement"
        , "canonical snapshot roundtrips exact descriptor transforms and initial JMW1"
        ]
      ,
        [ "jitml-unit"
        , "actual-initial supervised comparison"
        , "canonical raw snapshot refinement"
        , "unknown snapshot versions reject before becoming a refined snapshot"
        ]
      ,
        [ "jitml-unit"
        , "actual-initial supervised comparison"
        , "canonical raw snapshot refinement"
        , "wrong counts malformed weights and nonfinite initial payloads reject"
        ]
      ,
        [ "jitml-unit"
        , "actual-initial supervised comparison"
        , "canonical raw snapshot refinement"
        , "invalid runtime transforms and invalid graph geometry reject"
        ]
      ,
        [ "jitml-unit"
        , "actual-initial supervised comparison"
        , "canonical raw snapshot refinement"
        , "valid runtime ingress transforms must still match the actual graph input width"
        ]
      ,
        [ "jitml-unit"
        , "actual-initial supervised comparison"
        , "canonical raw snapshot refinement"
        , "identity and fitted output transforms require exact semantic graph width"
        ]
      ,
        [ "jitml-unit"
        , "actual-initial supervised comparison"
        , "canonical raw snapshot refinement"
        , "semantic prefixes permit an explicit surplus output but reject a narrower graph"
        ]
      ,
        [ "jitml-unit"
        , "actual-initial supervised comparison"
        , "canonical raw snapshot refinement"
        , "trailing and noncanonical CBOR cannot acquire the canonical snapshot identity"
        ]
      ,
        [ "jitml-unit"
        , "actual-initial supervised comparison"
        , "exact initial-final descriptor binding"
        , "different final parameters retain exact descriptor and both snapshot payloads"
        ]
      ,
        [ "jitml-unit"
        , "actual-initial supervised comparison"
        , "exact initial-final descriptor binding"
        , "initial and final identical weights remain raw outcomes but cannot pass paired improvement"
        ]
      ,
        [ "jitml-unit"
        , "actual-initial supervised comparison"
        , "exact initial-final descriptor binding"
        , "any fitted transform substitution rejects even when both runtime DTOs refine"
        ]
      ,
        [ "jitml-unit"
        , "actual-initial supervised comparison"
        , "exact initial-final descriptor binding"
        , "names modes operators activations shapes and tensor layout all participate in descriptor equality"
        ]
      ,
        [ "jitml-unit"
        , "actual-initial supervised comparison"
        , "exact initial-final descriptor binding"
        , "malformed count or nonfinite final payloads cannot hide behind a valid initial snapshot"
        ]
      ,
        [ "jitml-unit"
        , "actual-initial supervised comparison"
        , "exact initial-final descriptor binding"
        , "payload and descriptor substitutions change the canonical snapshot address"
        ]
      ,
        [ "jitml-unit"
        , "actual-initial supervised comparison"
        , "initial and final replay through the serving runtime"
        , "each replay uses its own actual parameters with the identical fitted transforms"
        ]
      ,
        [ "jitml-unit"
        , "actual-initial supervised comparison"
        , "initial and final replay through the serving runtime"
        , "each example is replayed on its own features and fixed targets determine improvement"
        ]
      ,
        [ "jitml-unit"
        , "actual-initial supervised comparison"
        , "initial and final replay through the serving runtime"
        , "wrong input counts and nonfinite inputs fail both initial and final replay"
        ]
      ,
        [ "jitml-unit"
        , "actual-initial supervised comparison"
        , "initial and final replay through the serving runtime"
        , "runtime and graph output mismatch is rejected before snapshot refinement"
        ]
      ,
        [ "jitml-unit"
        , "actual-initial supervised comparison"
        , "trainer-owned initial snapshots"
        , "regression returns the actual first device parameters and exact initial bytes"
        ]
      ,
        [ "jitml-unit"
        , "actual-initial supervised comparison"
        , "trainer-owned initial snapshots"
        , "resumed architecture updates preserve the original graph descriptor and weights"
        ]
      ,
        [ "jitml-unit"
        , "actual-initial supervised comparison"
        , "trainer-owned initial snapshots"
        , "epoch selection retains actual initialization and an explicit seed changes initial weights"
        ]
      ,
        [ "jitml-unit"
        , "actual-initial supervised comparison"
        , "trainer-owned initial snapshots"
        , "literal architecture serving modes survive initial snapshot and training unchanged"
        ]
      ,
        [ "jitml-unit"
        , "actual-initial supervised comparison"
        , "trainer-owned initial snapshots"
        , "all canonical classification descriptors are identical across the five prescribed initialization seeds"
        ]
      ,
        [ "jitml-unit"
        , "prescribed supervised cohort execution"
        , "executes all five exact ordered singleton plans once and never a sixth"
        ]
      ,
        [ "jitml-unit"
        , "prescribed supervised cohort execution"
        , "the actual predetermined index-zero result is returned even when all auxiliaries score higher"
        ]
      ,
        [ "jitml-unit"
        , "prescribed supervised cohort execution"
        , "finite below-floor unchanged children survive both raw records and the assembled artifact"
        ]
      ,
        [ "jitml-unit"
        , "prescribed supervised cohort execution"
        , "records start, every raw return and outcome, one shared evaluation and the exact portable artifact"
        ]
      ,
        [ "jitml-unit"
        , "prescribed supervised cohort execution"
        , "a training infrastructure Left stops before the next child and records its prescribed failed attempt"
        ]
      ,
        [ "jitml-unit"
        , "prescribed supervised cohort execution"
        , "malformed and nonfinite returned observations are retained before refinement rejects them"
        ]
      ,
        [ "jitml-unit"
        , "prescribed supervised cohort execution"
        , "a producer authority failure executes and writes nothing"
        ]
      ,
        [ "jitml-unit"
        , "prescribed supervised cohort execution"
        , "substituting the start ledger digest fails before the first child"
        ]
      ,
        [ "jitml-unit"
        , "prescribed supervised cohort execution"
        , "substituting a raw outcome digest retains the prefix and stops subsequent training"
        ]
      ,
        [ "jitml-unit"
        , "prescribed supervised cohort execution"
        , "a noncanonical final object address retains all raw children and records assembly failure"
        ]
      ,
        [ "jitml-unit"
        , "prescribed supervised cohort execution"
        , "inconsistent child evaluation data is fully retained but cannot assemble a shared-data artifact"
        ]
      ,
        [ "jitml-unit"
        , "prescribed supervised cohort execution"
        , "unexpected trainer IO failure propagates without an eligible result or invented completed outcome"
        ]
      ,
        [ "jitml-unit"
        , "RL convergence threshold table (Sprint 13.6)"
        , "tiny-imagenet-resnet50 ProductRow pins its complete resolved budget"
        ]
      ,
        [ "jitml-unit"
        , "RL convergence threshold table (Sprint 13.6)"
        , "external bar gate rejects non-finite measurements"
        ]
      ,
        [ "jitml-unit"
        , "Phase 303.2 required scope admission"
        , "candidate invalidation uses each gate and its exact selector"
        ]
      ,
        [ "jitml-unit"
        , "Phase 303.2 scoped catalogue selectors"
        , "literal alternatives preserve periods and reject regex widening"
        ]
      ,
        [ "jitml-unit"
        , "Phase 303.2 scoped catalogue selectors"
        , "planned readiness requires the complete exact registered owner gate and selector"
        ]
      ]
  , named
      JitmlSlCanonicals
      "order"
      "/Tiny ImageNet/"
      [
        [ "jitml-sl-canonicals"
        , "Tiny ImageNet archive pin and metadata parsers use real file formats (Sprint 8.12)"
        ]
      ,
        [ "jitml-sl-canonicals"
        , "Tiny ImageNet training interleaves canonical labels and preserves every bounded prefix"
        ]
      ,
        [ "jitml-sl-canonicals"
        , "Tiny ImageNet gradient and selection prefixes both cover all 200 classes"
        ]
      ,
        [ "jitml-sl-canonicals"
        , "Tiny ImageNet selection validates class metadata before bounding image decoding"
        ]
      , ["jitml-sl-canonicals", "Tiny ImageNet held-out decoding retains annotation order"]
      ]
  , named
      JitmlIntegration
      "rows"
      "/Phase 303.2 affected supervised rows/"
      [
        [ "jitml-integration"
        , "Phase 303.2 affected supervised rows"
        , "Tiny ImageNet retains five real prescribed outcomes and exact served index zero"
        ]
      ,
        [ "jitml-integration"
        , "Phase 303.2 affected supervised rows"
        , "CIFAR-100 retains five real prescribed outcomes and exact served index zero"
        ]
      ]
  ]
 where
  named gate suffix patternText names =
    SelectionScope
      { selectionScopeGate = gate
      , selectionScopeSprint = "303.2"
      , selectionScopeRecordFile = "scoped-303-2-" <> suffix <> ".json"
      , selectionScopeReceiptFile = "scoped-303-2-" <> suffix <> "-selection.json"
      , selectionScopePattern = patternText
      , selectionScopeCases = names
      }

-- | 303.1: exact measured supervised representation controls.
supervisedMemorySelectionScope :: SelectionScope
supervisedMemorySelectionScope =
  groupedSelectionScope
    "303.1"
    "scoped-303-1-memory.json"
    "scoped-303-1-selection.json"
    "Phase 303.1"
    [
      ( "Phase 303.1 working-set and allocation"
      ,
        [ "full-size evaluation agrees bit-for-bit with independent per-example reductions"
        , "full-size packed held-out data preserves every feature label and signed-zero bit"
        , "full-size evaluation publication roundtrip preserves physical bytes"
        , "initialization materializes full-size features before update transients"
        , "empty or malformed evaluation cannot become a metric"
        , "registered status projection reaches supervised readers after completed predecessors"
        , "registered status projection refuses missing duplicate and unfinished predecessors"
        ]
      )
    ,
      ( "Phase 303.1 cohort retention"
      ,
        [ "eleven retained cohorts preserve all outcomes through publication and joins"
        , "full-size qualification survives physical encode decode with five exact outcomes"
        , "scalar outcomes release original features and oversized backing allocations"
        ]
      )
    ]

-- | 304.1: hermetic on-policy failure-cohort controls. The real rows remain
-- selected-lane acceptance and are not satisfied by these controls.
onPolicyFailureCohortSelectionScope :: SelectionScope
onPolicyFailureCohortSelectionScope =
  groupedSelectionScope
    "304.1"
    "scoped-304-1-cohort.json"
    "scoped-304-1-selection.json"
    "/Phase 304.1/ || /actual KeyDoorGrid cap stays truncated/ || /native KeyDoorGrid accepts every completed simulator truncation/ || /canonical masked cohort retains all controllers/ || /KeyDoorGrid return termination versions exactly/ || /A2C optimizer recipe/ || /A2C RMSProp appends/ || /On-policy exploration recipes/ || /selected-device on-policy evaluation/ || /on-policy time-limit bootstrap/ || /TRPO Fisher is advantage-independent/ || /device TRPO Fisher/ || /native return five-member mathematical comparison/"
    [
      ( "Phase 304.1 on-policy failure cohort"
      ,
        [ "retained on-policy mountain-car bars are the unchanged published values"
        , "the recorded PPO/mountain-car whole-five median of -163 is refused"
        , "one passing seed cannot substitute for a failing whole-five median"
        , "the floor boundary is inclusive and one step worse is refused"
        , "a fixed share of mountain-car training resets begin at the standard start"
        , "the remaining mountain-car training resets keep the valley exploring starts"
        , "environments without exploring starts always reset to their own start"
        , "KeyDoorGrid PPO novelty only pays first visits in each physical episode"
        , "KeyDoorGrid PPO fades first-visit novelty within the prescribed rollout schedule"
        , "A2C device update differentiates log policy independently of rollout likelihood"
        , "MaskablePPO preserves the device policy and update when every action is legal"
        , "RecurrentPPO backpropagates a later value loss through the previous LSTM gates"
        , "RecurrentPPO selected-device evaluation uses carried history and resets it between episodes"
        , "RecurrentPPO time limits value the pre-reset successor with its carried state"
        , "A2C RMSProp clips the joint mean gradient and matches an independent scalar update"
        , "A2C RMSProp refuses malformed and nonfinite inputs before an update"
        , "A2C device update averages before clipping and consumes a minibatch once"
        , "A2C cannot execute through the obsolete Adam update route"
        , "A2C prepared state is distinct RMSProp and raw counters retain exact minibatch work"
        , "A2C and RecurrentPPO collectors suppress novelty on repeated KeyDoorGrid visits"
        , "the unmasked mountain-car PPO pair fades entropy without changing work or other recipes"
        ]
      )
    ,
      ( "selected-device on-policy evaluation"
      , ["actual KeyDoorGrid cap stays truncated through pure and selected evaluation"]
      )
    ,
      ( "native learned-policy fixed return evaluation"
      , ["native KeyDoorGrid accepts every completed simulator truncation with exact work"]
      )
    ,
      ( "canonical native return task references"
      , ["canonical masked cohort retains all controllers all twenty keys and exact represented work"]
      )
    ,
      ( "canonical ProductRow V1 admission"
      ,
        [ "KeyDoorGrid return termination versions exactly its eight product rows"
        , "A2C optimizer recipe versions exactly its four canonical product rows"
        , "On-policy exploration recipes version exactly the four repaired product rows"
        ]
      )
    ,
      ( "bounded canonical native phase DATA codec"
      , ["A2C RMSProp appends a distinct optimizer tag without changing the original inventory"]
      )
    ,
      ( "selected-device on-policy evaluation"
      ,
        [ "every greedy decision uses the injected device and fixed evaluation start"
        , "explicit pure device retains the reference evaluator across all five variants"
        , "greedy ties choose the first action and MaskablePPO preserves legal-action masking"
        , "horizon truncation stays false and natural termination retains its actual reward and step"
        , "later device errors discard partial episodes and partial evaluation cohorts"
        , "wrong-width and non-finite device outputs fail before greedy action selection"
        , "invalid evaluation inputs fail before any device call"
        , "non-finite environment rewards cannot become a completed evaluation"
        ]
      )
    ,
      ( "on-policy time-limit bootstrap"
      ,
        [ "GAE bootstraps truncation but stops lambda recurrence across the reset"
        , "VecEnv separates terminal and time-limit flags without changing reset state or RNG"
        , "pure collector values the pre-reset truncated successor with unchanged sampling RNG"
        , "device collector values only actual truncated successors through the same frozen device"
        , "terminal-at-horizon has no successor bootstrap device dispatch"
        , "mixed vector slots retain their own terminal, pre-reset and continuing bootstrap values"
        , "true-terminal shaping ignores successor potential in pure and device collectors"
        , "discounted terminal shaping leaves only the initial-state offset"
        , "continuation and actual VecEnv truncation preserve shaping cancellation in successor bootstrap"
        , "environments without potentials retain raw rewards across every transition boundary"
        , "failed or malformed truncation successor output rejects the entire device rollout"
        , "completed iterations release previous parameter roots before the next rollout"
        ]
      )
    ,
      ( "PPO trainer end-to-end (Sprint 13.8)"
      ,
        [ "TRPO Fisher is advantage-independent, PSD, and matches finite-difference KL curvature"
        , "device TRPO Fisher preserves tiny and negative Float32 directions with nonzero curvature"
        , "device TRPO Fisher uses two device forwards and one gradient, and zero uses none"
        , "device TRPO Fisher validates zero directions and rejects invalid or overflowing inputs before dispatch"
        , "device TRPO Fisher propagates device failures and rejects non-finite results"
        ]
      )
    ,
      ( "native return five-member mathematical comparison"
      ,
        [ "three joint successes retain both finite failed members and the original serving observation"
        , "two successes cannot replace the whole-five median with a selected successful subset"
        , "four auxiliary successes cannot replace a failed original serving seed"
        , "passing every unchanged quality floor cannot replace strict initialization improvement"
        , "improvement over a weak initializer cannot replace beating every task reference"
        , "equality with one named reference defeats strict learning despite all other references"
        , "all five joint improvements retain a failing historical quality floor"
        , "joint successes count conjunctions within the same seed"
        , "all finite failed outcomes remain a complete assessable failed cohort"
        , "missing extra duplicated and reordered seed indices are invalid inputs"
        , "a replacement seed cannot occupy an original prescribed member"
        , "missing duplicated foreign or reordered evaluation keys invalidate the complete input"
        , "zero steps incomplete truncations and excess horizon reject before comparison"
        , "nonfinite observations are invalid rather than dropped from five"
        , "reference controllers cannot be omitted duplicated relabelled or reordered"
        , "per-controller and total reference work are independently checked"
        , "canonical native-zero controller identity preserves its actual signed-zero bits"
        , "new exact comparisons cannot borrow rounded legacy Double medians"
        , "legacy quality uses the actual existing Framework summary including finite large values"
        ]
      )
    ,
      ( "Phase 304.1 required scope admission"
      ,
        [ "the registered on-policy gate requires unit canonical device and all ten real rows"
        , "on-policy fixtures cannot replace missing failed or duplicated runtime gates"
        , "each on-policy gate retains its exact selector and cannot borrow a single row"
        ]
      )
    ]

-- | All three runtime/affected-path scopes conjoin with the unit scope.
-- Only the complete original cohorts and affected A2C controls can close 304.1.
onPolicyReadinessSelectionScopes :: [SelectionScope]
onPolicyReadinessSelectionScopes =
  [ named
      JitmlRlCanonicals
      "canonical"
      "/MaskablePPO KeyDoorGrid product config/ || /scaffolding: simulator loop/ || /scaffolding: KeyDoorGrid-v0 canonical coverage/ || /on-policy variants expose distinct update behavior/"
      [
        [ "jitml-rl-canonicals"
        , "MaskablePPO KeyDoorGrid product config enables phase-aware count exploration (Sprint 25.3)"
        ]
      ,
        [ "jitml-rl-canonicals"
        , "scaffolding: simulator loop is run-to-run deterministic across the canonical env catalog (Sprint 13.6 + 13.5)"
        ]
      ,
        [ "jitml-rl-canonicals"
        , "scaffolding: KeyDoorGrid-v0 canonical coverage is deterministic and maskable (Sprint 8.9 + 9.8)"
        ]
      , ["jitml-rl-canonicals", "on-policy variants expose distinct update behavior (Sprint 25.2)"]
      ]
  , named
      JitmlBackends
      "device"
      "/linux-cpu on-policy PPO trainer trains/ || /linux-cpu on-policy GAE bootstraps/ || /linux-cpu final on-policy evaluation uses/ || /linux-cpu TRPO Fisher preserves tiny-direction/"
      [
        [ "jitml-backends"
        , "linux-cpu on-policy PPO trainer trains through the batched device path (Phase 4 rebalance)"
        ]
      ,
        [ "jitml-backends"
        , "linux-cpu on-policy GAE bootstraps time limits on the real device (Phase 278)"
        ]
      ,
        [ "jitml-backends"
        , "linux-cpu final on-policy evaluation uses the selected real device (Phase 278)"
        ]
      ,
        [ "jitml-backends"
        , "linux-cpu TRPO Fisher preserves tiny-direction homogeneity on the real device (Phase 278)"
        ]
      ]
  , named
      JitmlIntegration
      "rows"
      "/Phase 304.1 affected on-policy rows/"
      [
        [ "jitml-integration"
        , "Phase 304.1 affected on-policy rows"
        , "PPO/mountain-car retains five real outcomes and physical served replay"
        ]
      ,
        [ "jitml-integration"
        , "Phase 304.1 affected on-policy rows"
        , "PPO/key-door-grid retains five real outcomes and physical served replay"
        ]
      ,
        [ "jitml-integration"
        , "Phase 304.1 affected on-policy rows"
        , "A2C/cartpole retains five real outcomes and physical served replay"
        ]
      ,
        [ "jitml-integration"
        , "Phase 304.1 affected on-policy rows"
        , "A2C/mountain-car retains five real outcomes and physical served replay"
        ]
      ,
        [ "jitml-integration"
        , "Phase 304.1 affected on-policy rows"
        , "A2C/lunar-lander retains five real outcomes and physical served replay"
        ]
      ,
        [ "jitml-integration"
        , "Phase 304.1 affected on-policy rows"
        , "A2C/key-door-grid retains five real outcomes and physical served replay"
        ]
      ,
        [ "jitml-integration"
        , "Phase 304.1 affected on-policy rows"
        , "MaskablePPO/mountain-car retains five real outcomes and physical served replay"
        ]
      ,
        [ "jitml-integration"
        , "Phase 304.1 affected on-policy rows"
        , "MaskablePPO/key-door-grid retains five real outcomes and physical served replay"
        ]
      ,
        [ "jitml-integration"
        , "Phase 304.1 affected on-policy rows"
        , "RecurrentPPO/mountain-car retains five real outcomes and physical served replay"
        ]
      ,
        [ "jitml-integration"
        , "Phase 304.1 affected on-policy rows"
        , "RecurrentPPO/key-door-grid retains five real outcomes and physical served replay"
        ]
      ]
  ]
 where
  named gate suffix patternText names =
    SelectionScope
      { selectionScopeGate = gate
      , selectionScopeSprint = "304.1"
      , selectionScopeRecordFile = "scoped-304-1-" <> suffix <> ".json"
      , selectionScopeReceiptFile = "scoped-304-1-" <> suffix <> "-selection.json"
      , selectionScopePattern = patternText
      , selectionScopeCases = names
      }

-- | 304.2: hermetic controls for the entropy-regularised (SAC-family) actor.
-- The real rows remain selected-lane acceptance and are not satisfied by these
-- controls.
sacPolicyGradientSelectionScope :: SelectionScope
sacPolicyGradientSelectionScope =
  groupedSelectionScope
    "304.2"
    "scoped-304-2-sac.json"
    "scoped-304-2-selection.json"
    "Phase 304.2"
    [
      ( "Phase 304.2 SAC policy gradient"
      ,
        [ "analytic reparameterised gradients match finite differences of the loss"
        , "the log density is the Gaussian log density minus the tanh/scale Jacobian"
        , "a wider policy has strictly lower log density at the same noise (entropy is learnable)"
        , "the entropy gradient on log-std is non-zero (the old fixed-std actor had none)"
        , "policy noise is deterministic, finite and varies with the salt"
        ]
      )
    ]

-- | 304.3: hermetic controls for TRPO stage observation and native stage
-- durations. They diagnose timing without changing numerical work; the real
-- bounded row observation and any learning refusal remain separate outcomes.
trpoStageObservationSelectionScope :: SelectionScope
trpoStageObservationSelectionScope =
  groupedSelectionScope
    "304.3"
    "scoped-304-3-trpo.json"
    "scoped-304-3-selection.json"
    "Phase 304.3"
    [
      ( "Phase 304.3 TRPO stage observation"
      ,
        [ "an observed TRPO update returns exactly the unobserved update result"
        , "an admitted TRPO update observes the policy gradient and critic stages"
        , "an inadmissible TRPO update observes no stage and keeps its parameters"
        , "a non-TRPO variant is returned through the unobserved update"
        ]
      )
    ,
      ( "Phase 304.3 native stage durations"
      ,
        [ "stage durations span each entry to the next and the last to the result"
        , "missing or non-monotonic stage observations are refused not repaired"
        , "an actual preflight refusal records its stage entries and result time in order"
        ]
      )
    ]

-- | 305.1: hermetic controls for the fixed nine-case Connect4 arena
-- measurement. A saturated initial observation is named as measurement
-- saturation, never as insufficient learning. The real row remains a retained
-- refusal that needs a protocol decision and is not satisfied by these controls.
connect4SaturationSelectionScope :: SelectionScope
connect4SaturationSelectionScope =
  groupedSelectionScope
    "305.1"
    "scoped-305-1-connect4.json"
    "scoped-305-1-selection.json"
    "Phase 305.1"
    [
      ( "Phase 305.1 Connect4 saturated initial"
      ,
        [ "an untrained initial score at the structural maximum is named measurement saturation"
        , "only the seeds whose initial score is maximal are named"
        , "an initial score below the maximum is never labelled saturation"
        , "a saturated initial score cannot be strictly exceeded by any nine-case result"
        , "the saturation label is data only and leaves the exact score and counts unchanged"
        ]
      )
    ]

-- | 305.2: hermetic controls for the unsaturated Hex arena measurement. The
-- real row remains a retained learning refusal and is not satisfied by these
-- controls.
hexUnsaturatedSelectionScope :: SelectionScope
hexUnsaturatedSelectionScope =
  groupedSelectionScope
    "305.2"
    "scoped-305-2-hex.json"
    "scoped-305-2-selection.json"
    "Phase 305.2"
    [
      ( "Phase 305.2 Hex unsaturated initial"
      ,
        [ "noisy unsaturated initial observations are never labelled saturation"
        , "a final score below or equal to an unsaturated initial score is not a gain"
        , "a strict gain from an unsaturated initial score remains attainable"
        , "arena counts render exactly as wins draws losses of the nine cases"
        ]
      )
    ]

-- | 306.1: hermetic campaign-protocol controls. Independent fixture
-- credentials, manifests and rows only; no real lane result is claimed.
campaignManifestAuthoritySelectionScope :: SelectionScope
campaignManifestAuthoritySelectionScope =
  groupedSelectionScope
    "306.1"
    "scoped-306-1-authority.json"
    "scoped-306-1-selection.json"
    "Phase 306.1"
    [
      ( "Phase 306.1 manifest and credential authority"
      ,
        [ "the campaign identity is canonical and every manifest field changes it"
        , "an owner retains a private regular nonlink credential and may issue row authority"
        , "a credential root inside a row-child or diagnostic mount is refused"
        , "a concurrent second owner of the same campaign is refused"
        , "a foreign issuer holding a different credential cannot issue row authority"
        , "source, device, criterion and policy mismatches cannot issue row authority"
        , "lost, replaced or linked credentials refuse every further issuance"
        ]
      )
    ]

-- | 306.2: hermetic campaign-protocol controls. Independent fixture
-- credentials, manifests and rows only; no real lane result is claimed.
atomicRowCommitSelectionScope :: SelectionScope
atomicRowCommitSelectionScope =
  groupedSelectionScope
    "306.2"
    "scoped-306-2-commit.json"
    "scoped-306-2-selection.json"
    "Phase 306.2"
    [
      ( "Phase 306.2 atomic sealed row commits"
      ,
        [ "a complete commit verifies independently of the writer"
        , "a crash at every write fsync and rename boundary yields a whole row or an incomplete attempt"
        , "a temporary file is never a commit"
        , "a row without all five prescribed outcomes is refused before any write"
        , "lost authority prevents a successful commit"
        , "an altered committed row fails authentication and is incomplete"
        ]
      )
    ]

-- | 306.3: hermetic campaign-protocol controls. Independent fixture
-- credentials, manifests and rows only; no real lane result is claimed.
retentionRetrySelectionScope :: SelectionScope
retentionRetrySelectionScope =
  groupedSelectionScope
    "306.3"
    "scoped-306-3-retention.json"
    "scoped-306-3-selection.json"
    "Phase 306.3"
    [
      ( "Phase 306.3 retention pins and finite retries"
      ,
        [ "garbage collection removes unpinned objects and never a pinned one"
        , "aggregate disk reservations sum and an exhausted disk blocks admission"
        , "an expired authority is refused by the absolute clock"
        , "infrastructure retries are bounded and a durable counter survives reconnection"
        , "a scientific refusal blocks admission and is never retried"
        ]
      )
    ]

-- | 306.4: hermetic campaign-protocol controls. Independent fixture
-- credentials, manifests and rows only; no real lane result is claimed.
crashRecoverySelectionScope :: SelectionScope
crashRecoverySelectionScope =
  groupedSelectionScope
    "306.4"
    "scoped-306-4-recovery.json"
    "scoped-306-4-selection.json"
    "Phase 306.4"
    [
      ( "Phase 306.4 crash recovery without seed splicing"
      ,
        [ "only whole verified rows are imported and unfinished rows rerun in full"
        , "a missing or altered retained object sends the row to a full rerun"
        , "a foreign manifest cannot be recovered under this authority"
        , "a gapped duplicated or reordered attempt history is refused"
        , "seeds from two attempts cannot be spliced into one sealed row"
        , "an abandoned attempt followed by a full sealed rerun is imported"
        ]
      )
    ]

-- | 302.1: tuning feature-materialization and concurrency regression.
tuningMemorySelectionScope :: SelectionScope
tuningMemorySelectionScope =
  groupedSelectionScope
    "302.1"
    "scoped-302-1-memory.json"
    "scoped-302-1-selection.json"
    "/Phase 302.1/"
    [
      ( "Phase 302.1 115.2.v1.memory"
      , ["retained assertion control"]
      )
    ,
      ( "Phase 302.1 115.2.v1.semantics"
      , ["retained assertion control"]
      )
    ,
      ( "Phase 302.1 115.2.d1.feature"
      , ["retained assertion control"]
      )
    ,
      ( "Phase 302.1 115.2.d2.concurrency"
      , ["retained assertion control"]
      )
    ,
      ( "Phase 302.1 278.1.rem.tuning-memory"
      , ["retained assertion control"]
      )
    ]

-- | 302.2: bounded complete single-row tuning readiness.
tuningRowSelectionScope :: SelectionScope
tuningRowSelectionScope =
  groupedSelectionScope
    "302.2"
    "scoped-302-2-row.json"
    "scoped-302-2-selection.json"
    "/Phase 302.2/"
    [
      ( "Phase 302.2 115.2.v2.row"
      , ["retained assertion control"]
      )
    ,
      ( "Phase 302.2 115.2.v2.impact"
      , ["retained assertion control"]
      )
    ,
      ( "Phase 302.2 115.2.v3.full"
      , ["retained assertion control"]
      )
    ,
      ( "Phase 302.2 115.2.d3.provenance"
      , ["retained assertion control"]
      )
    ]

-- | 302.3: canonical tuning event replay.
tuningReplaySelectionScope :: SelectionScope
tuningReplaySelectionScope =
  groupedSelectionScope
    "302.3"
    "scoped-302-3-replay.json"
    "scoped-302-3-selection.json"
    "/Phase 302.3/"
    [
      ( "Phase 302.3 177.1.replay.order"
      , ["retained assertion control"]
      )
    ,
      ( "Phase 302.3 177.1.replay.equality"
      , ["retained assertion control"]
      )
    ]

-- | 302.4: Hyperband, resumable exact sweeps, grid evidence and the live grid and restart.
tuningLiveSelectionScope :: SelectionScope
tuningLiveSelectionScope =
  gatedGroupedSelectionScope
    JitmlIntegration
    "302.4"
    "scoped-302-4-live.json"
    "scoped-302-4-selection.json"
    "/Phase 302.4/"
    [
      ( "Phase 302.4 hyperband brackets"
      , ["retained assertion control", "exact Hyperband execution honours each bracket's own rungs"]
      )
    ,
      ( "Phase 302.4 exact sweep resume"
      , ["retained assertion control"]
      )
    ,
      ( "Phase 302.4 grid evidence refusals"
      , ["retained assertion control"]
      )
    ,
      ( "Phase 302.4 177.1.live.grid"
      , ["retained assertion control"]
      )
    ,
      ( "Phase 302.4 177.1.live.restart"
      , ["retained assertion control"]
      )
    ]

groupedSelectionScope :: Text -> FilePath -> FilePath -> Text -> [(Text, [Text])] -> SelectionScope
groupedSelectionScope = gatedGroupedSelectionScope JitmlUnit

-- | A grouped selection scope for any test gate; its cases are rooted at that
-- gate's stanza name and its command is that stanza's selection.
gatedGroupedSelectionScope
  :: ValidationGate -> Text -> FilePath -> FilePath -> Text -> [(Text, [Text])] -> SelectionScope
gatedGroupedSelectionScope gate sprint recordFile receiptFile selection groups =
  SelectionScope
    { selectionScopeGate = gate
    , selectionScopeSprint = sprint
    , selectionScopeRecordFile = recordFile
    , selectionScopeReceiptFile = receiptFile
    , selectionScopePattern = selection
    , selectionScopeCases =
        [[renderValidationGate gate, group, name] | (group, names) <- groups, name <- names]
    }

simpleSelectionScope :: Text -> FilePath -> FilePath -> Text -> [Text] -> SelectionScope
simpleSelectionScope sprint recordFile receiptFile selection names =
  SelectionScope
    { selectionScopeGate = JitmlUnit
    , selectionScopeSprint = sprint
    , selectionScopeRecordFile = recordFile
    , selectionScopeReceiptFile = receiptFile
    , selectionScopePattern = selection
    , selectionScopeCases = [["jitml-unit", name] | name <- names]
    }

-- | The exact `--test-options` value that selects this scope.
selectionScopeOption :: SelectionScope -> Text
selectionScopeOption scope = "-p \"" <> selectionScopePattern scope <> "\""

-- | The readiness selectors use a deliberately small literal-OR subset of
-- Tasty's pattern language. Slash patterns match literal substrings: a period
-- stays a period, while regex-style bracket escapes would match bracket text.
selectionScopeLiteralPatterns :: SelectionScope -> Maybe [Text]
selectionScopeLiteralPatterns scope = do
  alternatives <- traverse (literal . Text.strip) (Text.splitOn "||" (selectionScopePattern scope))
  if length alternatives == length (List.nub alternatives) then Just alternatives else Nothing
 where
  literal alternative = do
    raw <- Text.stripPrefix "/" alternative >>= Text.stripSuffix "/"
    let value = raw
    if Text.null value
      || Text.any (\c -> isControl c || c `elem` ("\\/*+?()[]{}^$|&!<>=\"'" :: String)) value
      then Nothing
      else Just value

-- | Candidate invalidation follows the selected stanza as well as the exact
-- selector. A live or ordering gate cannot retain an earlier receipt merely
-- because the command dispatcher historically handled unit scopes first.
selectionScopesForTargets :: [Text] -> Text -> [SelectionScope]
selectionScopesForTargets targets option =
  [ scope
  | scope <- selectionScopes
  , renderValidationGate (selectionScopeGate scope) `elem` targets
  , option == selectionScopeOption scope
  ]

selectionScopeCommandMatches :: SelectionScope -> ValidationGate -> Substrate -> Text -> Bool
selectionScopeCommandMatches scope gate substrate command =
  gate == selectionScopeGate scope && substrate == LinuxCPU && commandHasCabalTail tailText command
 where
  args =
    [ "test"
    , renderValidationGate (selectionScopeGate scope)
    , "--test-options"
    , selectionScopeOption scope
    ]
  tailText = Text.drop (Text.length "cabal ") $ renderSubprocess $ subprocess "cabal" args

scopeNeedsProbeCode :: SelectionScope -> Bool
scopeNeedsProbeCode scope = selectionScopeSprint scope `elem` ["296.1", "296.2", "297.2"]

selectionScopeValue :: SelectionScope -> ValidationRecord -> Text -> Maybe VmProbeCodeStamp -> Value
selectionScopeValue scope record digest probeCode =
  object
    ( [ "format" .= ("jitml-scope-selection" :: Text)
      , "version" .= (if scopeNeedsProbeCode scope then 2 else 1 :: Int)
      , "sprint" .= selectionScopeSprint scope
      , "record_sha256" .= sha256Hex (renderValidationRecord record)
      , "test_executable_sha256" .= digest
      , "cases" .= fmap (Text.intercalate ".") (selectionScopeCases scope)
      ]
        <> ["producer_code_sha256" .= vmProbeCodeSha256 code | Just code <- [probeCode]]
    )

selectionScopeEvidenceBytes :: SelectionScope -> ValidationRecord -> Text -> Maybe ByteString
selectionScopeEvidenceBytes scope record output = do
  guard
    ( selectionScopeCommandMatches
        scope
        (recordGate record)
        (recordSubstrate record)
        (recordCommand record)
    )
  EvidencePassed stdoutSha _ <- Just (recordEvidence record)
  guard (sha256Hex (Text.Encoding.encodeUtf8 output) == stdoutSha)
  digest <- case [ Text.drop (Text.length inventoryTestMarker) line
                 | line <- Text.lines output
                 , inventoryTestMarker `Text.isPrefixOf` line
                 ] of
    [value] | isCanonicalSha256 value -> Just value
    _ -> Nothing
  probeCode <-
    if scopeNeedsProbeCode scope
      then
        Just
          <$> rightToMaybe
            ( if selectionScopeSprint scope == "297.2"
                then clusterProbeCodeFromOutput output
                else vmProbeCodeFromOutput output
            )
      else Just Nothing
  pure (LazyByteString.toStrict (encode (selectionScopeValue scope record digest probeCode)) <> "\n")

selectionScopeProbeCode :: ByteString -> Maybe VmProbeCodeStamp
selectionScopeProbeCode bytes =
  rightToMaybe
    ( eitherDecodeStrict' bytes
        >>= Data.Aeson.Types.parseEither
          (withObject "ProbeSelection" (fmap VmProbeCodeStamp . (.: "producer_code_sha256")))
    )

selectionScopeEvidenceMatches :: SelectionScope -> ValidationRecord -> ByteString -> Bool
selectionScopeEvidenceMatches scope record bytes =
  selectionScopeCommandMatches
    scope
    (recordGate record)
    (recordSubstrate record)
    (recordCommand record)
    && case recordEvidence record of
      EvidencePassed {} -> case eitherDecodeStrict' bytes >>= Data.Aeson.Types.parseEither parser of
        Right (digest, probeCode) ->
          isCanonicalSha256 digest
            && maybe True (isCanonicalSha256 . vmProbeCodeSha256) probeCode
            && bytes
              == LazyByteString.toStrict (encode (selectionScopeValue scope record digest probeCode)) <> "\n"
        Left _ -> False
      _ -> False
 where
  parser = withObject "ScopeSelection" $ \value -> do
    requireExactFields
      "ScopeSelection"
      ( ["format", "version", "sprint", "record_sha256", "test_executable_sha256", "cases"]
          <> ["producer_code_sha256" | scopeNeedsProbeCode scope]
      )
      value
    digest <- value .: "test_executable_sha256"
    code <-
      if scopeNeedsProbeCode scope
        then Just . VmProbeCodeStamp <$> value .: "producer_code_sha256"
        else pure Nothing
    pure (digest, code)

writeSelectionScopeRecordAtomic
  :: FilePath -> SelectionScope -> ValidationRecord -> IO (Either Text FilePath)
writeSelectionScopeRecordAtomic directory scope record
  | selectionScopeCommandMatches
      scope
      (recordGate record)
      (recordSubstrate record)
      (recordCommand record) =
      writeValidationRecordNamedAtomic directory (selectionScopeRecordFile scope) record
  | otherwise = pure (Left "record does not match the requested selection scope")

writeSelectionScopeReceiptAtomic
  :: FilePath -> SelectionScope -> ByteString -> IO (Either Text FilePath)
writeSelectionScopeReceiptAtomic directory scope = writeBytesNamedAtomic directory (selectionScopeReceiptFile scope)

ownerScopeCommandMatches :: ValidationGate -> Substrate -> Text -> Bool
ownerScopeCommandMatches gate substrate command =
  gate == JitmlUnit && substrate == LinuxCPU && commandHasCabalTail tailText command
 where
  args = ["test", "jitml-unit", "--test-options", "-p \"canonical owner\""]
  tailText = Text.drop (Text.length "cabal ") $ renderSubprocess $ subprocess "cabal" args

ownerSelectionValue :: ValidationRecord -> Text -> Value
ownerSelectionValue record digest =
  object
    [ "format" .= ("jitml-owner-selection" :: Text)
    , "version" .= (1 :: Int)
    , "record_sha256" .= sha256Hex (renderValidationRecord record)
    , "test_executable_sha256" .= digest
    , "cases" .= fmap (Text.intercalate ".") ownerScopeCasePaths
    ]

ownerSelectionEvidenceBytes :: ValidationRecord -> Text -> Maybe ByteString
ownerSelectionEvidenceBytes record output = do
  guard (ownerScopeCommandMatches (recordGate record) (recordSubstrate record) (recordCommand record))
  EvidencePassed stdoutSha _ <- Just (recordEvidence record)
  guard (sha256Hex (Text.Encoding.encodeUtf8 output) == stdoutSha)
  digest <- case [ Text.drop (Text.length inventoryTestMarker) line
                 | line <- Text.lines output
                 , inventoryTestMarker `Text.isPrefixOf` line
                 ] of
    [value] | isCanonicalSha256 value -> Just value
    _ -> Nothing
  pure (LazyByteString.toStrict (encode (ownerSelectionValue record digest)) <> "\n")

ownerSelectionEvidenceMatches :: ValidationRecord -> ByteString -> Bool
ownerSelectionEvidenceMatches record bytes =
  ownerScopeCommandMatches (recordGate record) (recordSubstrate record) (recordCommand record)
    && case recordEvidence record of
      EvidencePassed {} -> case eitherDecodeStrict' bytes >>= Data.Aeson.Types.parseEither parser of
        Right digest ->
          isCanonicalSha256 digest
            && bytes == LazyByteString.toStrict (encode (ownerSelectionValue record digest)) <> "\n"
        Left _ -> False
      _ -> False
 where
  parser = withObject "OwnerSelection" $ \value -> do
    requireExactFields
      "OwnerSelection"
      ["format", "version", "record_sha256", "test_executable_sha256", "cases"]
      value
    value .: "test_executable_sha256"

inventoryFilesystemFileName :: FilePath
inventoryFilesystemFileName = "scoped-290-3-filesystem.json"

inventoryTestMarker :: Text
inventoryTestMarker = "JITML_INVENTORY_TEST_SHA256="

filesystemTestMarker :: Text
filesystemTestMarker = "JITML_TEMP_FILESYSTEM_SHA256="

-- | The marker is meaningful only when it is part of the exact passing full
-- record's stdout; it does not establish every test's filesystem usage.
fullFilesystemReportedDigest :: ValidationRecord -> Text -> Maybe Text
fullFilesystemReportedDigest record output = do
  EvidencePassed stdoutSha _ <- Just (recordEvidence record)
  guard (sha256Hex (Text.Encoding.encodeUtf8 output) == stdoutSha)
  digest <- case [ Text.drop (Text.length filesystemTestMarker) line
                 | line <- Text.lines output
                 , filesystemTestMarker `Text.isPrefixOf` line
                 ] of
    [value] | isCanonicalSha256 value -> Just value
    _ -> Nothing
  _ <- rightToMaybe (mkFilesystemBinding digest digest record)
  pure digest

-- | Extract exactly one process-reported test executable digest from the
-- output bound by a passing full-stanza record. The before/after executable
-- observations and independent inventory comparison remain separate checks.
fullTestExecutableReportedDigest :: ValidationRecord -> Text -> Maybe Text
fullTestExecutableReportedDigest record output = do
  EvidencePassed stdoutSha _ <- Just (recordEvidence record)
  guard (sha256Hex (Text.Encoding.encodeUtf8 output) == stdoutSha)
  digest <- case [ Text.drop (Text.length inventoryTestMarker) line
                 | line <- Text.lines output
                 , inventoryTestMarker `Text.isPrefixOf` line
                 ] of
    [value] | isCanonicalSha256 value -> Just value
    _ -> Nothing
  _ <- rightToMaybe (mkTestExecutableBinding digest digest digest record)
  pure digest

inventorySelectionEvidenceBytes :: ValidationRecord -> Text -> Maybe ByteString
inventorySelectionEvidenceBytes record output = do
  EvidencePassed stdoutSha _ <- Just (recordEvidence record)
  guard (sha256Hex (Text.Encoding.encodeUtf8 output) == stdoutSha)
  digest <- case [ Text.drop (Text.length inventoryTestMarker) line
                 | line <- Text.lines output
                 , inventoryTestMarker `Text.isPrefixOf` line
                 ] of
    [value] | isCanonicalSha256 value -> Just value
    _ -> Nothing
  let value = inventorySelectionValue record digest
  pure (LazyByteString.toStrict (encode value) <> "\n")

-- | Bind a selected run's own filesystem observation to its exact record and
-- selection receipt. This cannot be used as evidence of a full stanza run.
inventoryFilesystemEvidenceBytes
  :: ValidationRecord -> ByteString -> Text -> Text -> Text -> Maybe ByteString
inventoryFilesystemEvidenceBytes record selection output before after = do
  guard
    (inventoryScopeCommandMatches (recordGate record) (recordSubstrate record) (recordCommand record))
  guard (inventorySelectionEvidenceMatches record selection)
  EvidencePassed stdoutSha _ <- Just (recordEvidence record)
  guard (sha256Hex (Text.Encoding.encodeUtf8 output) == stdoutSha)
  guard (isCanonicalSha256 before && before == after)
  guard
    ( [before]
        == [ Text.drop (Text.length filesystemTestMarker) line
           | line <- Text.lines output
           , filesystemTestMarker `Text.isPrefixOf` line
           ]
    )
  pure (inventoryFilesystemValue record selection before)

inventoryFilesystemValue :: ValidationRecord -> ByteString -> Text -> ByteString
inventoryFilesystemValue record selection identity =
  LazyByteString.toStrict
    ( encode
        ( object
            [ "format" .= ("jitml-inventory-filesystem" :: Text)
            , "version" .= (1 :: Int)
            , "record_sha256" .= sha256Hex (renderValidationRecord record)
            , "selection_sha256" .= sha256Hex selection
            , "filesystem_sha256" .= identity
            ]
        )
    )
    <> "\n"

inventoryFilesystemEvidenceMatches :: ValidationRecord -> ByteString -> Text -> ByteString -> Bool
inventoryFilesystemEvidenceMatches record selection current bytes =
  inventoryScopeCommandMatches (recordGate record) (recordSubstrate record) (recordCommand record)
    && inventorySelectionEvidenceMatches record selection
    && isCanonicalSha256 current
    && case recordEvidence record of
      EvidencePassed {} -> bytes == inventoryFilesystemValue record selection current
      _ -> False

writeInventoryFilesystemAtomic :: FilePath -> ByteString -> IO (Either Text FilePath)
writeInventoryFilesystemAtomic directory = writeBytesNamedAtomic directory inventoryFilesystemFileName

-- | An unsigned observation emitted by the real CPU tuning test after both
-- device runs complete. It is only minted from the full passing transcript;
-- independent source and executable binding are checked again by the reader.
tuningDeviceMarker :: Text
tuningDeviceMarker = "JITML_TUNING_CPU_WITNESS="

tuningDeviceFileName :: FilePath
tuningDeviceFileName = "jitml-hyperparameter.linux-cpu.device.json"

tuningDeviceCase :: Text
tuningDeviceCase =
  "device-backed trial executor is deterministic through the substrate JIT device (Sprint 9.11 --linux-cpu)"

tuningDeviceCaptureEligible :: ValidationRecord -> Text -> Bool
tuningDeviceCaptureEligible record output = isJust (tuningDeviceFields record output)

tuningDeviceFields :: ValidationRecord -> Text -> Maybe (Text, Text, Text)
tuningDeviceFields record output = do
  guard (recordGate record == JitmlHyperparameter && recordSubstrate record == LinuxCPU)
  guard (commandHasCabalTail "test jitml-hyperparameter" (recordCommand record))
  EvidencePassed stdoutSha _ <- Just (recordEvidence record)
  guard (sha256Hex (Text.Encoding.encodeUtf8 output) == stdoutSha)
  guard (length [line | line <- Text.lines output, tuningDeviceCase `Text.isInfixOf` line] == 1)
  guard
    ( length [line | line <- Text.lines output, "All 26 tests passed (" `Text.isPrefixOf` Text.strip line]
        == 1
    )
  fields <- case [ Text.drop (Text.length tuningDeviceMarker) line
                 | line <- Text.lines output
                 , tuningDeviceMarker `Text.isPrefixOf` line
                 ] of
    [value] -> Just (Text.splitOn "|" value)
    _ -> Nothing
  (kernelHash, artifactHash, executableHash) <- case fields of
    ["linux-cpu", "onednn", kernel, artifact, "mlp-forward-backward-tanh-linear", executable]
      | all isCanonicalSha256 [kernel, artifact, executable] -> Just (kernel, artifact, executable)
    _ -> Nothing
  pure (kernelHash, artifactHash, executableHash)

tuningDeviceEvidenceBytes :: ValidationRecord -> Text -> ByteString -> Text -> Maybe ByteString
tuningDeviceEvidenceBytes record output artifactBytes identity = do
  (kernelHash, artifactHash, executableHash) <- tuningDeviceFields record output
  guard (ByteString.take 4 artifactBytes == ByteString.pack [0x7f, 0x45, 0x4c, 0x46])
  guard (sha256Hex artifactBytes == artifactHash)
  guard (identity == "mlp-forward-backward-tanh-linear")
  pure
    ( LazyByteString.toStrict (encode (tuningDeviceValue record kernelHash artifactHash executableHash))
        <> "\n"
    )

tuningDeviceValue :: ValidationRecord -> Text -> Text -> Text -> Value
tuningDeviceValue record kernelHash artifactHash executableHash =
  object
    [ "format" .= ("jitml-tuning-cpu-witness" :: Text)
    , "version" .= (2 :: Int)
    , "artifact_observation" .= ("independent-cache-elf-v1" :: Text)
    , "record_sha256" .= sha256Hex (renderValidationRecord record)
    , "case" .= tuningDeviceCase
    , "substrate" .= ("linux-cpu" :: Text)
    , "backend" .= ("onednn" :: Text)
    , "executed_identity" .= ("mlp-forward-backward-tanh-linear" :: Text)
    , "kernel_sha256" .= kernelHash
    , "artifact_sha256" .= artifactHash
    , "test_executable_sha256" .= executableHash
    ]

-- | This admits canonical record-bound metadata and independent expected
-- executable/kernel identities. Like the validation record, it is unsigned;
-- producer integrity is established by the reviewed capture and retained run.
tuningDeviceEvidenceMatches :: ValidationRecord -> Text -> Text -> ByteString -> Bool
tuningDeviceEvidenceMatches record expectedKernel expectedExecutable bytes =
  recordGate record == JitmlHyperparameter
    && recordSubstrate record == LinuxCPU
    && commandHasCabalTail "test jitml-hyperparameter" (recordCommand record)
    && case recordEvidence record of
      EvidencePassed {} -> case eitherDecodeStrict' bytes >>= Data.Aeson.Types.parseEither parser of
        Right (kernel, artifact, executable) ->
          all isCanonicalSha256 [kernel, artifact, executable]
            && kernel == expectedKernel
            && executable == expectedExecutable
            && bytes
              == LazyByteString.toStrict (encode (tuningDeviceValue record kernel artifact executable)) <> "\n"
        Left _ -> False
      _ -> False
 where
  parser = withObject "TuningCpuWitness" $ \value -> do
    requireExactFields
      "TuningCpuWitness"
      [ "format"
      , "version"
      , "artifact_observation"
      , "record_sha256"
      , "case"
      , "substrate"
      , "backend"
      , "executed_identity"
      , "kernel_sha256"
      , "artifact_sha256"
      , "test_executable_sha256"
      ]
      value
    format <- value .: "format"
    version <- value .: "version"
    unless (format == ("jitml-tuning-cpu-witness" :: Text) && version == (2 :: Int)) $
      fail "unsupported tuning CPU witness"
    (,,)
      <$> value .: "kernel_sha256"
      <*> value .: "artifact_sha256"
      <*> value .: "test_executable_sha256"

writeTuningDeviceEvidenceAtomic :: FilePath -> ByteString -> IO (Either Text FilePath)
writeTuningDeviceEvidenceAtomic directory = writeBytesNamedAtomic directory tuningDeviceFileName

inventorySelectionValue :: ValidationRecord -> Text -> Value
inventorySelectionValue record digest =
  object
    [ "format" .= ("jitml-inventory-selection" :: Text)
    , "version" .= (1 :: Int)
    , "record_sha256" .= sha256Hex (renderValidationRecord record)
    , "test_executable_sha256" .= digest
    , "cases" .= fmap (Text.intercalate ".") inventoryScopeCasePaths
    ]

inventorySelectionEvidenceMatches :: ValidationRecord -> ByteString -> Bool
inventorySelectionEvidenceMatches record bytes =
  case eitherDecodeStrict' bytes >>= parseEitherSelection of
    Left _ -> False
    Right digest ->
      isCanonicalSha256 digest
        && bytes == LazyByteString.toStrict (encode (inventorySelectionValue record digest)) <> "\n"
 where
  parseEitherSelection = Data.Aeson.Types.parseEither $ withObject "InventorySelection" $ \value -> do
    requireExactFields
      "InventorySelection"
      ["format", "version", "record_sha256", "test_executable_sha256", "cases"]
      value
    value .: "test_executable_sha256"

inventoryScopeCommandMatches :: ValidationGate -> Substrate -> Text -> Bool
inventoryScopeCommandMatches gate substrate command =
  gate == JitmlUnit
    && substrate == LinuxCPU
    && commandHasCabalTail tailText command
 where
  args = ["test", renderValidationGate gate, "--test-options", "-p \"Phase 290 assertion inventory\""]
  tailText = Text.drop (Text.length "cabal ") $ renderSubprocess $ subprocess "cabal" args

commandHasCabalTail :: Text -> Text -> Bool
commandHasCabalTail tailText command = maybe False cabalToken (Text.stripSuffix (" " <> tailText) command)
 where
  cabalToken token = case Text.stripPrefix "'" token >>= Text.stripSuffix "'" of
    Just quoted -> not (Text.any (== '\'') quoted) && validName quoted
    Nothing -> not (Text.null token) && not (Text.any isSpace token) && validName token
  validName token =
    let name = Text.pack (takeFileName (Text.unpack token))
     in name == "cabal" || maybe False validVersion (Text.stripPrefix "cabal-" name)
  validVersion version = all (\part -> not (Text.null part) && Text.all isDigit part) (Text.splitOn "." version)

-- | What a failed run leaves behind. Streams are complete when present; a stream
-- is absent only when capture did not complete. The exit code is absent only when
-- the runner raised before any exit status existed, in which case the exception
-- text is present instead.
data FailedEvidence = FailedEvidence
  { failedExitCode :: !(Maybe Int)
  , failedStdout :: !(Maybe Text)
  , failedStderr :: !(Maybe Text)
  , failedException :: !(Maybe Text)
  }
  deriving stock (Eq, Show)

data RecordEvidence
  = -- | The stdout and stderr SHA-256 of a run that exited zero.
    EvidencePassed !Text !Text
  | EvidenceFailed !FailedEvidence
  | -- | The stanza whose failure stopped the run, and a description of it.
    EvidenceNotRun !Text !Text
  deriving stock (Eq, Show)

data ValidationRecord = ValidationRecord
  { recordGate :: !ValidationGate
  , recordSubstrate :: !Substrate
  , recordCommand :: !Text
  , recordExecutableSha256 :: !Text
  , recordSource :: !SourceStamp
  , recordEvidence :: !RecordEvidence
  }
  deriving stock (Eq, Show)

data ValidationRecordError
  = RecordMalformed !Text
  | RecordNonCanonical
  | RecordUnsupported !Text
  | RecordInconsistent !Text
  deriving stock (Eq, Show)

validationRecordFormat :: Text
validationRecordFormat = "jitml-validation-record"

validationRecordVersion :: Word64
validationRecordVersion = 1

-- | Where committed records live, one file per @(gate, substrate)@.
committedValidationDirectory :: FilePath
committedValidationDirectory = "DEVELOPMENT_PLAN" </> "attestations" </> "validation"

-- | Where @jitml test@ writes the record candidates for a human to copy into
-- 'committedValidationDirectory'. Nothing reads this directory.
candidateValidationDirectory :: FilePath
candidateValidationDirectory = ".build" </> "runtime" </> "validation"

validationRecordFileName :: ValidationGate -> Substrate -> FilePath
validationRecordFileName gate substrate =
  Text.unpack (renderValidationGate gate <> "." <> renderSubstrate substrate <> ".json")

validationRecordGate :: ValidationRecord -> ValidationGate
validationRecordGate = recordGate

validationRecordSubstrate :: ValidationRecord -> Substrate
validationRecordSubstrate = recordSubstrate

validationRecordCommand :: ValidationRecord -> Text
validationRecordCommand = recordCommand

validationRecordExecutableSha256 :: ValidationRecord -> Text
validationRecordExecutableSha256 = recordExecutableSha256

validationRecordSource :: ValidationRecord -> SourceStamp
validationRecordSource = recordSource

validationRecordEvidence :: ValidationRecord -> RecordEvidence
validationRecordEvidence = recordEvidence

-- | The only way to build a record. Every cross-field rule the wire admission
-- enforces is enforced here too, so an issued record and an admitted record obey
-- one definition.
mkValidationRecord
  :: ValidationGate
  -> Substrate
  -> Text
  -> Text
  -> SourceStamp
  -> RecordEvidence
  -> Either ValidationRecordError ValidationRecord
mkValidationRecord gate substrate command executableSha source evidence =
  case commandProblems <> digestProblems <> evidenceProblems evidence of
    [] ->
      Right
        ValidationRecord
          { recordGate = gate
          , recordSubstrate = substrate
          , recordCommand = command
          , recordExecutableSha256 = executableSha
          , recordSource = source
          , recordEvidence = evidence
          }
    problem : _ -> Left (RecordInconsistent problem)
 where
  commandProblems =
    [ "command is empty, untrimmed, or contains control characters"
    | Text.null command || Text.strip command /= command || Text.any isControl command
    ]
  digestProblems =
    [ "executable_sha256 is not canonical SHA-256"
    | not (isCanonicalSha256 executableSha)
    ]
      <> [ "source_sha256 is not canonical SHA-256"
         | not (isCanonicalSha256 (stampSha256 source))
         ]

evidenceProblems :: RecordEvidence -> [Text]
evidenceProblems evidence =
  case evidence of
    EvidencePassed stdoutSha stderrSha ->
      [ "passed run has a stream digest that is not canonical SHA-256"
      | not (isCanonicalSha256 stdoutSha && isCanonicalSha256 stderrSha)
      ]
    EvidenceFailed failed ->
      failedProblems failed
    EvidenceNotRun stanza detail ->
      [ "not-run record has an empty or untrimmed blocker stanza or detail"
      | not (plainText stanza && plainText detail)
      ]

failedProblems :: FailedEvidence -> [Text]
failedProblems failed =
  case (failedExitCode failed, failedException failed) of
    (Just code, Nothing)
      | code /= 0 -> []
      | otherwise -> ["failed run records a zero exit code"]
    (Nothing, Just exception)
      | plainText exception -> []
      | otherwise -> ["failed run records an empty or untrimmed exception"]
    (Just _, Just _) -> ["failed run records both an exit code and an exception"]
    (Nothing, Nothing) -> ["failed run records neither an exit code nor an exception"]

plainText :: Text -> Bool
plainText value = not (Text.null value) && Text.strip value == value

-- | Canonical bytes: one line of JSON with sorted keys, then a newline.
renderValidationRecord :: ValidationRecord -> ByteString
renderValidationRecord record =
  LazyByteString.toStrict (encode (recordValue record)) <> "\n"

-- | An unsigned structural binding between one passing record and a stable
-- configuration-tree observation. A trusted caller must capture the two stamps
-- around the actual invocation; this value alone is not provenance.
data ConfigBinding = ConfigBinding !ConfigStamp !Text
  deriving stock (Eq, Show)

mkConfigBinding :: ConfigStamp -> ConfigStamp -> ValidationRecord -> Either Text ConfigBinding
mkConfigBinding before after record
  | before /= after = Left "configuration changed during invocation"
  | not (isCanonicalSha256 (configStampSha256 before)) = Left "configuration digest is not canonical"
  | EvidencePassed {} <- validationRecordEvidence record =
      Right (ConfigBinding before (sha256Hex (renderValidationRecord record)))
  | otherwise = Left "configuration binding requires a passing validation record"

renderConfigBinding :: ConfigBinding -> ByteString
renderConfigBinding (ConfigBinding stamp recordHash) =
  LazyByteString.toStrict
    ( encode
        ( object
            [ "format" .= ("jitml-config-binding" :: Text)
            , "version" .= (1 :: Int)
            , "config_sha256" .= configStampSha256 stamp
            , "record_sha256" .= recordHash
            ]
        )
    )
    <> "\n"

-- | Check canonical encoding, exact record identity and the independently
-- observed current tree. This cannot authenticate how the binding was issued.
admitConfigBinding :: ValidationRecord -> ConfigStamp -> ByteString -> Either Text ConfigBinding
admitConfigBinding record current bytes = do
  value <- mapLeft Text.pack (eitherDecodeStrict' bytes)
  (stamp, recordHash) <- mapLeft Text.pack (Data.Aeson.Types.parseEither parser value)
  expected <- mkConfigBinding stamp current record
  let actual = ConfigBinding stamp recordHash
  if actual /= expected
    then Left "configuration binding does not match the validation record"
    else
      if renderConfigBinding actual /= bytes
        then Left "configuration binding bytes are not canonical"
        else Right actual
 where
  parser = withObject "ConfigBinding" $ \value -> do
    requireExactFields "ConfigBinding" ["format", "version", "config_sha256", "record_sha256"] value
    format <- value .: "format"
    version <- value .: "version"
    unless (format == ("jitml-config-binding" :: Text) && version == (1 :: Int)) $
      fail "unsupported configuration binding format or version"
    stamp <- ConfigStamp <$> value .: "config_sha256"
    recordHash <- value .: "record_sha256"
    pure (stamp, recordHash)

-- | Unsigned binding to the exact plan-document epoch surrounding a full
-- Linux CPU unit run. It is not proof of the capture process by itself.
data PlanDocumentBinding = PlanDocumentBinding !PlanDocumentStamp !Text
  deriving stock (Eq, Show)

mkPlanDocumentBinding
  :: PlanDocumentStamp -> PlanDocumentStamp -> ValidationRecord -> Either Text PlanDocumentBinding
mkPlanDocumentBinding before after record
  | before /= after = Left "plan documents changed during invocation"
  | not (isCanonicalSha256 (planDocumentStampSha256 before)) =
      Left "plan document digest is not canonical"
  | recordGate record /= JitmlUnit || recordSubstrate record /= LinuxCPU =
      Left "plan binding requires the Linux CPU unit gate"
  | not (fullTestExecutableCommandMatches JitmlUnit (recordCommand record)) =
      Left "plan binding requires a full unit invocation"
  | EvidencePassed {} <- validationRecordEvidence record =
      Right (PlanDocumentBinding before (sha256Hex (renderValidationRecord record)))
  | otherwise = Left "plan binding requires a passing validation record"

renderPlanDocumentBinding :: PlanDocumentBinding -> ByteString
renderPlanDocumentBinding (PlanDocumentBinding stamp recordHash) =
  LazyByteString.toStrict
    ( encode
        ( object
            [ "format" .= ("jitml-plan-document-binding" :: Text)
            , "version" .= (1 :: Int)
            , "plan_sha256" .= planDocumentStampSha256 stamp
            , "record_sha256" .= recordHash
            ]
        )
    )
    <> "\n"

admitPlanDocumentBinding
  :: ValidationRecord -> PlanDocumentStamp -> ByteString -> Either Text PlanDocumentBinding
admitPlanDocumentBinding record current bytes = do
  value <- mapLeft Text.pack (eitherDecodeStrict' bytes)
  (stamp, recordHash) <- mapLeft Text.pack (Data.Aeson.Types.parseEither parser value)
  expected <- mkPlanDocumentBinding stamp current record
  let actual = PlanDocumentBinding stamp recordHash
  if actual /= expected
    then Left "plan binding does not match the validation record"
    else
      if renderPlanDocumentBinding actual /= bytes
        then Left "plan binding bytes are not canonical"
        else Right actual
 where
  parser = withObject "PlanDocumentBinding" $ \value -> do
    requireExactFields "PlanDocumentBinding" ["format", "version", "plan_sha256", "record_sha256"] value
    format <- value .: "format"
    version <- value .: "version"
    unless (format == ("jitml-plan-document-binding" :: Text) && version == (1 :: Int)) $
      fail "unsupported plan binding format or version"
    stamp <- PlanDocumentStamp <$> value .: "plan_sha256"
    recordHash <- value .: "record_sha256"
    pure (stamp, recordHash)

-- | Unsigned record binding for a stable, independently observed local
-- filesystem identity. This is not proof that a test used that filesystem.
data FilesystemBinding = FilesystemBinding !Text !Text
  deriving stock (Eq, Show)

mkFilesystemBinding :: Text -> Text -> ValidationRecord -> Either Text FilesystemBinding
mkFilesystemBinding before after record
  | before /= after = Left "filesystem identity changed during invocation"
  | not (isCanonicalSha256 before) = Left "filesystem identity digest is not canonical"
  | recordSubstrate record /= LinuxCPU || recordGate record `notElem` [JitmlUnit, JitmlNegativeControls] =
      Left "filesystem binding requires Linux CPU unit or negative-control stanza"
  | not (fullTestExecutableCommandMatches (recordGate record) (recordCommand record)) =
      Left "filesystem binding requires a full stanza command"
  | EvidencePassed {} <- recordEvidence record =
      Right (FilesystemBinding before (sha256Hex (renderValidationRecord record)))
  | otherwise = Left "filesystem binding requires a passing validation record"

renderFilesystemBinding :: FilesystemBinding -> ByteString
renderFilesystemBinding (FilesystemBinding identity recordHash) =
  LazyByteString.toStrict
    ( encode
        ( object
            [ "format" .= ("jitml-filesystem-binding" :: Text)
            , "version" .= (1 :: Int)
            , "filesystem_sha256" .= identity
            , "record_sha256" .= recordHash
            ]
        )
    )
    <> "\n"

admitFilesystemBinding :: ValidationRecord -> Text -> ByteString -> Either Text FilesystemBinding
admitFilesystemBinding record current bytes = do
  value <- mapLeft Text.pack (eitherDecodeStrict' bytes)
  (identity, recordHash) <- mapLeft Text.pack (Data.Aeson.Types.parseEither parser value)
  expected <- mkFilesystemBinding identity current record
  let actual = FilesystemBinding identity recordHash
  if actual == expected && renderFilesystemBinding actual == bytes
    then Right actual
    else Left "filesystem binding does not match record or canonical bytes"
 where
  parser = withObject "FilesystemBinding" $ \value -> do
    requireExactFields
      "FilesystemBinding"
      ["format", "version", "filesystem_sha256", "record_sha256"]
      value
    format <- value .: "format"
    version <- value .: "version"
    unless (format == ("jitml-filesystem-binding" :: Text) && version == (1 :: Int)) $
      fail "unsupported filesystem binding"
    (,) <$> value .: "filesystem_sha256" <*> value .: "record_sha256"

filesystemBindingFileName :: ValidationGate -> Maybe FilePath
filesystemBindingFileName JitmlUnit = Just "jitml-unit.linux-cpu.filesystem.json"
filesystemBindingFileName JitmlNegativeControls = Just "jitml-negative-controls.linux-cpu.filesystem.json"
filesystemBindingFileName _ = Nothing

writeFilesystemBindingAtomic
  :: FilePath -> ValidationRecord -> FilesystemBinding -> IO (Either Text FilePath)
writeFilesystemBindingAtomic directory record binding@(FilesystemBinding identity _) =
  case (filesystemBindingFileName (recordGate record), mkFilesystemBinding identity identity record) of
    (Nothing, _) -> pure (Left "filesystem binding gate is unsupported")
    (_, Left reason) -> pure (Left reason)
    (Just name, Right expected)
      | binding == expected -> writeBytesNamedAtomic directory name (renderFilesystemBinding binding)
      | otherwise -> pure (Left "filesystem binding does not match record")

-- | An unsigned relationship between a full passing record and an observed
-- test executable. The capture must independently obtain the before, reported
-- and after digests; this value alone is not evidence that capture occurred.
data TestExecutableBinding = TestExecutableBinding !Text !Text
  deriving stock (Eq, Show)

mkTestExecutableBinding
  :: Text -> Text -> Text -> ValidationRecord -> Either Text TestExecutableBinding
mkTestExecutableBinding before reported after record
  | before /= reported || before /= after = Left "test executable observations differ"
  | not (isCanonicalSha256 before) = Left "test executable digest is not canonical"
  | recordSubstrate record /= LinuxCPU
      || recordGate record
        `notElem` [JitmlUnit, JitmlNegativeControls, JitmlHyperparameter, JitmlIntegration, JitmlModelConvergence] =
      Left "test executable binding requires a supported Linux CPU stanza"
  | not (fullTestExecutableCommandMatches (recordGate record) (recordCommand record)) =
      Left "test executable binding requires a full stanza command"
  | EvidencePassed {} <- recordEvidence record =
      Right (TestExecutableBinding before (sha256Hex (renderValidationRecord record)))
  | otherwise = Left "test executable binding requires a passing validation record"

fullTestExecutableCommandMatches :: ValidationGate -> Text -> Bool
fullTestExecutableCommandMatches gate command =
  commandHasCabalTail tailText command
    || maybe False (commandHasCabalTail tailText) (Text.stripPrefix nicePrefix command)
 where
  tailText = "test " <> renderValidationGate gate
  nicePrefix = renderSubprocess (subprocess niceExecutable niceArguments) <> " "

renderTestExecutableBinding :: TestExecutableBinding -> ByteString
renderTestExecutableBinding (TestExecutableBinding executable recordHash) =
  LazyByteString.toStrict
    ( encode
        ( object
            [ "format" .= ("jitml-test-executable-binding" :: Text)
            , "version" .= (1 :: Int)
            , "test_executable_sha256" .= executable
            , "record_sha256" .= recordHash
            ]
        )
    )
    <> "\n"

admitTestExecutableBinding
  :: ValidationRecord -> Text -> ByteString -> Either Text TestExecutableBinding
admitTestExecutableBinding record inventoryExecutable bytes = do
  value <- mapLeft Text.pack (eitherDecodeStrict' bytes)
  (executable, recordHash) <- mapLeft Text.pack (Data.Aeson.Types.parseEither parser value)
  expected <- mkTestExecutableBinding executable inventoryExecutable executable record
  let actual = TestExecutableBinding executable recordHash
  if actual == expected && renderTestExecutableBinding actual == bytes
    then Right actual
    else Left "test executable binding does not match record or canonical bytes"
 where
  parser = withObject "TestExecutableBinding" $ \value -> do
    requireExactFields
      "TestExecutableBinding"
      ["format", "version", "test_executable_sha256", "record_sha256"]
      value
    format <- value .: "format"
    version <- value .: "version"
    unless (format == ("jitml-test-executable-binding" :: Text) && version == (1 :: Int)) $
      fail "unsupported test executable binding"
    (,) <$> value .: "test_executable_sha256" <*> value .: "record_sha256"

testExecutableBindingFileName :: ValidationGate -> Maybe FilePath
testExecutableBindingFileName JitmlUnit = Just "jitml-unit.linux-cpu.test-executable.json"
testExecutableBindingFileName JitmlNegativeControls = Just "jitml-negative-controls.linux-cpu.test-executable.json"
testExecutableBindingFileName JitmlHyperparameter = Just "jitml-hyperparameter.linux-cpu.test-executable.json"
testExecutableBindingFileName JitmlIntegration = Just "jitml-integration.linux-cpu.test-executable.json"
testExecutableBindingFileName JitmlModelConvergence = Just "jitml-model-convergence.linux-cpu.test-executable.json"
testExecutableBindingFileName _ = Nothing

writeTestExecutableBindingAtomic
  :: FilePath -> ValidationRecord -> TestExecutableBinding -> IO (Either Text FilePath)
writeTestExecutableBindingAtomic directory record binding@(TestExecutableBinding executable _) =
  case ( testExecutableBindingFileName (recordGate record)
       , mkTestExecutableBinding executable executable executable record
       ) of
    (Nothing, _) -> pure (Left "test executable binding gate is unsupported")
    (_, Left reason) -> pure (Left reason)
    (Just name, Right expected)
      | binding == expected -> writeBytesNamedAtomic directory name (renderTestExecutableBinding binding)
      | otherwise -> pure (Left "test executable binding does not match record")

-- | Unsigned binding of a full passing unit record to the stable script epoch.
data BootstrapBinding = BootstrapBinding !BootstrapStamp !Text
  deriving stock (Eq, Show)

mkBootstrapBinding
  :: BootstrapStamp -> BootstrapStamp -> ValidationRecord -> Either Text BootstrapBinding
mkBootstrapBinding before after record
  | before /= after = Left "bootstrap scripts changed during invocation"
  | not (isCanonicalSha256 (bootstrapStampSha256 before)) = Left "bootstrap digest is not canonical"
  | recordGate record /= JitmlUnit || recordSubstrate record /= LinuxCPU =
      Left "bootstrap binding requires Linux CPU unit stanza"
  | not (fullTestExecutableCommandMatches JitmlUnit (recordCommand record)) =
      Left "bootstrap binding requires full unit command"
  | EvidencePassed {} <- recordEvidence record =
      Right (BootstrapBinding before (sha256Hex (renderValidationRecord record)))
  | otherwise = Left "bootstrap binding requires a passing validation record"

renderBootstrapBinding :: BootstrapBinding -> ByteString
renderBootstrapBinding (BootstrapBinding stamp recordHash) =
  LazyByteString.toStrict
    ( encode
        ( object
            [ "format" .= ("jitml-bootstrap-binding" :: Text)
            , "version" .= (1 :: Int)
            , "scripts_sha256" .= bootstrapStampSha256 stamp
            , "record_sha256" .= recordHash
            ]
        )
    )
    <> "\n"

admitBootstrapBinding
  :: ValidationRecord -> BootstrapStamp -> ByteString -> Either Text BootstrapBinding
admitBootstrapBinding record current bytes = do
  value <- mapLeft Text.pack (eitherDecodeStrict' bytes)
  (stamp, recordHash) <- mapLeft Text.pack (Data.Aeson.Types.parseEither parser value)
  expected <- mkBootstrapBinding stamp current record
  let actual = BootstrapBinding stamp recordHash
  if actual == expected && renderBootstrapBinding actual == bytes
    then Right actual
    else Left "bootstrap binding does not match record or canonical bytes"
 where
  parser = withObject "BootstrapBinding" $ \value -> do
    requireExactFields "BootstrapBinding" ["format", "version", "scripts_sha256", "record_sha256"] value
    format <- value .: "format"
    version <- value .: "version"
    unless (format == ("jitml-bootstrap-binding" :: Text) && version == (1 :: Int)) $
      fail "unsupported bootstrap binding"
    stamp <- BootstrapStamp <$> value .: "scripts_sha256"
    recordHash <- value .: "record_sha256"
    pure (stamp, recordHash)

bootstrapBindingFileName :: FilePath
bootstrapBindingFileName = "jitml-unit.linux-cpu.bootstrap.json"

writeBootstrapBindingAtomic :: FilePath -> BootstrapBinding -> IO (Either Text FilePath)
writeBootstrapBindingAtomic directory = writeBytesNamedAtomic directory bootstrapBindingFileName . renderBootstrapBinding

-- | Unsigned binding of a full passing unit record to the stable project schema epoch.
data ProjectDhallBinding = ProjectDhallBinding !ProjectDhallStamp !Text
  deriving stock (Eq, Show)

mkProjectDhallBinding
  :: ProjectDhallStamp -> ProjectDhallStamp -> ValidationRecord -> Either Text ProjectDhallBinding
mkProjectDhallBinding before after record
  | before /= after = Left "projectDhall schema changed during invocation"
  | not (isCanonicalSha256 (projectDhallStampSha256 before)) =
      Left "projectDhall digest is not canonical"
  | recordGate record /= JitmlUnit || recordSubstrate record /= LinuxCPU =
      Left "projectDhall binding requires Linux CPU unit stanza"
  | not (fullTestExecutableCommandMatches JitmlUnit (recordCommand record)) =
      Left "projectDhall binding requires full unit command"
  | EvidencePassed {} <- recordEvidence record =
      Right (ProjectDhallBinding before (sha256Hex (renderValidationRecord record)))
  | otherwise = Left "projectDhall binding requires a passing validation record"

renderProjectDhallBinding :: ProjectDhallBinding -> ByteString
renderProjectDhallBinding (ProjectDhallBinding stamp recordHash) =
  LazyByteString.toStrict
    ( encode
        ( object
            [ "format" .= ("jitml-project-dhall-binding" :: Text)
            , "version" .= (1 :: Int)
            , "schema_sha256" .= projectDhallStampSha256 stamp
            , "record_sha256" .= recordHash
            ]
        )
    )
    <> "\n"

admitProjectDhallBinding
  :: ValidationRecord -> ProjectDhallStamp -> ByteString -> Either Text ProjectDhallBinding
admitProjectDhallBinding record current bytes = do
  value <- mapLeft Text.pack (eitherDecodeStrict' bytes)
  (stamp, recordHash) <- mapLeft Text.pack (Data.Aeson.Types.parseEither parser value)
  expected <- mkProjectDhallBinding stamp current record
  let actual = ProjectDhallBinding stamp recordHash
  if actual == expected && renderProjectDhallBinding actual == bytes
    then Right actual
    else Left "projectDhall binding does not match record or canonical bytes"
 where
  parser = withObject "ProjectDhallBinding" $ \value -> do
    requireExactFields
      "ProjectDhallBinding"
      ["format", "version", "schema_sha256", "record_sha256"]
      value
    format <- value .: "format"
    version <- value .: "version"
    unless (format == ("jitml-project-dhall-binding" :: Text) && version == (1 :: Int)) $
      fail "unsupported projectDhall binding"
    stamp <- ProjectDhallStamp <$> value .: "schema_sha256"
    recordHash <- value .: "record_sha256"
    pure (stamp, recordHash)

projectDhallBindingFileName :: FilePath
projectDhallBindingFileName = "jitml-unit.linux-cpu.project-dhall.json"

writeProjectDhallBindingAtomic :: FilePath -> ProjectDhallBinding -> IO (Either Text FilePath)
writeProjectDhallBindingAtomic directory = writeBytesNamedAtomic directory projectDhallBindingFileName . renderProjectDhallBinding

-- | A scan epoch bound to one complete passing CPU convergence invocation.
data RepositoryScanBinding = RepositoryScanBinding !RepositoryScanStamp !Text
  deriving stock (Eq, Show)

mkRepositoryScanBinding
  :: RepositoryScanStamp -> RepositoryScanStamp -> ValidationRecord -> Either Text RepositoryScanBinding
mkRepositoryScanBinding before after record
  | before /= after = Left "repository scan inputs changed during invocation"
  | not (isCanonicalSha256 (repositoryScanStampSha256 before)) =
      Left "repository scan digest is not canonical"
  | recordGate record /= JitmlModelConvergence || recordSubstrate record /= LinuxCPU =
      Left "repository scan binding requires Linux CPU convergence stanza"
  | not (fullTestExecutableCommandMatches JitmlModelConvergence (recordCommand record)) =
      Left "repository scan binding requires full convergence command"
  | EvidencePassed {} <- recordEvidence record =
      Right (RepositoryScanBinding before (sha256Hex (renderValidationRecord record)))
  | otherwise = Left "repository scan binding requires a passing validation record"

renderRepositoryScanBinding :: RepositoryScanBinding -> ByteString
renderRepositoryScanBinding (RepositoryScanBinding stamp recordHash) =
  LazyByteString.toStrict
    ( encode
        ( object
            [ "format" .= ("jitml-repository-scan-binding" :: Text)
            , "version" .= (1 :: Int)
            , "scan_sha256" .= repositoryScanStampSha256 stamp
            , "record_sha256" .= recordHash
            ]
        )
    )
    <> "\n"

admitRepositoryScanBinding
  :: ValidationRecord -> RepositoryScanStamp -> ByteString -> Either Text RepositoryScanBinding
admitRepositoryScanBinding record current bytes = do
  value <- mapLeft Text.pack (eitherDecodeStrict' bytes)
  (stamp, recordHash) <- mapLeft Text.pack (Data.Aeson.Types.parseEither parser value)
  expected <- mkRepositoryScanBinding stamp current record
  let actual = RepositoryScanBinding stamp recordHash
  if actual == expected && renderRepositoryScanBinding actual == bytes
    then Right actual
    else Left "repository scan binding does not match record or canonical bytes"
 where
  parser = withObject "RepositoryScanBinding" $ \value -> do
    requireExactFields
      "RepositoryScanBinding"
      ["format", "version", "scan_sha256", "record_sha256"]
      value
    format <- value .: "format"
    version <- value .: "version"
    unless (format == ("jitml-repository-scan-binding" :: Text) && version == (1 :: Int)) $
      fail "unsupported repository scan binding"
    stamp <- RepositoryScanStamp <$> value .: "scan_sha256"
    recordHash <- value .: "record_sha256"
    pure (stamp, recordHash)

repositoryScanBindingFileName :: FilePath
repositoryScanBindingFileName = "jitml-model-convergence.linux-cpu.repository-scan.json"

writeRepositoryScanBindingAtomic :: FilePath -> RepositoryScanBinding -> IO (Either Text FilePath)
writeRepositoryScanBindingAtomic directory = writeBytesNamedAtomic directory repositoryScanBindingFileName . renderRepositoryScanBinding

recordValue :: ValidationRecord -> Value
recordValue record =
  object
    [ "format" .= validationRecordFormat
    , "version" .= validationRecordVersion
    , "gate" .= renderValidationGate (recordGate record)
    , "substrate" .= renderSubstrate (recordSubstrate record)
    , "command" .= recordCommand record
    , "executable_sha256" .= recordExecutableSha256 record
    , "source_digest_algorithm" .= stampAlgorithm (recordSource record)
    , "source_sha256" .= stampSha256 (recordSource record)
    , "outcome" .= outcome
    , "exit_code" .= exitCode
    , "stdout" .= stdout
    , "stderr" .= stderr
    , "stdout_sha256" .= stdoutSha
    , "stderr_sha256" .= stderrSha
    , "exception" .= exception
    , "blocked_by_stanza" .= blockedStanza
    , "blocked_by_detail" .= blockedDetail
    ]
 where
  none = Nothing :: Maybe Text
  (outcome, exitCode, stdout, stderr, stdoutSha, stderrSha, exception, blockedStanza, blockedDetail) =
    case recordEvidence record of
      EvidencePassed stdoutDigest stderrDigest ->
        ( "Passed" :: Text
        , Just (0 :: Int)
        , none
        , none
        , Just stdoutDigest
        , Just stderrDigest
        , none
        , none
        , none
        )
      EvidenceFailed failed ->
        ( "Failed"
        , failedExitCode failed
        , failedStdout failed
        , failedStderr failed
        , streamDigest <$> failedStdout failed
        , streamDigest <$> failedStderr failed
        , failedException failed
        , none
        , none
        )
      EvidenceNotRun stanza detail ->
        ( "NotRun"
        , Nothing
        , none
        , none
        , none
        , none
        , none
        , Just stanza
        , Just detail
        )

data RecordWire = RecordWire
  { wireFormat :: !Text
  , wireVersion :: !Word64
  , wireGate :: !Text
  , wireSubstrate :: !Text
  , wireCommand :: !Text
  , wireExecutableSha :: !Text
  , wireSourceAlgorithm :: !Word64
  , wireSourceSha :: !Text
  , wireOutcome :: !Text
  , wireExitCode :: !(Maybe Int)
  , wireStdout :: !(Maybe Text)
  , wireStderr :: !(Maybe Text)
  , wireStdoutSha :: !(Maybe Text)
  , wireStderrSha :: !(Maybe Text)
  , wireException :: !(Maybe Text)
  , wireBlockedStanza :: !(Maybe Text)
  , wireBlockedDetail :: !(Maybe Text)
  }

instance FromJSON RecordWire where
  parseJSON =
    withObject "ValidationRecord" $ \record -> do
      requireExactFields "ValidationRecord" wireFields record
      RecordWire
        <$> record .: "format"
        <*> record .: "version"
        <*> record .: "gate"
        <*> record .: "substrate"
        <*> record .: "command"
        <*> record .: "executable_sha256"
        <*> record .: "source_digest_algorithm"
        <*> record .: "source_sha256"
        <*> record .: "outcome"
        <*> record .: "exit_code"
        <*> record .: "stdout"
        <*> record .: "stderr"
        <*> record .: "stdout_sha256"
        <*> record .: "stderr_sha256"
        <*> record .: "exception"
        <*> record .: "blocked_by_stanza"
        <*> record .: "blocked_by_detail"

wireFields :: [Text]
wireFields =
  [ "format"
  , "version"
  , "gate"
  , "substrate"
  , "command"
  , "executable_sha256"
  , "source_digest_algorithm"
  , "source_sha256"
  , "outcome"
  , "exit_code"
  , "stdout"
  , "stderr"
  , "stdout_sha256"
  , "stderr_sha256"
  , "exception"
  , "blocked_by_stanza"
  , "blocked_by_detail"
  ]

requireExactFields :: String -> [Text] -> Object -> Parser ()
requireExactFields label expected record =
  unless (null unexpected) $
    fail
      ( label
          <> " contains unknown fields: "
          <> Text.unpack (Text.intercalate ", " unexpected)
      )
 where
  expectedKeys = fmap AesonKey.fromText expected
  unexpected =
    List.sort
      [ AesonKey.toText key
      | key <- AesonKeyMap.keys record
      , key `notElem` expectedKeys
      ]

-- | Strict admission of persisted bytes.
admitValidationRecord :: ByteString -> Either ValidationRecordError ValidationRecord
admitValidationRecord bytes = do
  wire <-
    case eitherDecodeStrict' bytes of
      Left detail -> Left (RecordMalformed (Text.pack detail))
      Right value -> Right value
  unless (wireFormat wire == validationRecordFormat) $
    Left (RecordUnsupported ("format " <> wireFormat wire))
  unless (wireVersion wire == validationRecordVersion) $
    Left (RecordUnsupported ("version " <> Text.pack (show (wireVersion wire))))
  record <- fromWire wire
  unless (renderValidationRecord record == bytes) $
    Left RecordNonCanonical
  pure record

fromWire :: RecordWire -> Either ValidationRecordError ValidationRecord
fromWire wire = do
  gate <-
    maybe
      (Left (RecordInconsistent ("unknown gate " <> wireGate wire)))
      Right
      (parseValidationGate (wireGate wire))
  substrate <-
    maybe
      (Left (RecordInconsistent ("unknown substrate " <> wireSubstrate wire)))
      Right
      (parseSubstrate (wireSubstrate wire))
  evidence <- evidenceFromWire wire
  mkValidationRecord
    gate
    substrate
    (wireCommand wire)
    (wireExecutableSha wire)
    SourceStamp {stampAlgorithm = wireSourceAlgorithm wire, stampSha256 = wireSourceSha wire}
    evidence

-- | The outcome fixes which other fields may be present; every disagreement is a
-- typed inconsistency rather than a silently ignored field.
evidenceFromWire :: RecordWire -> Either ValidationRecordError RecordEvidence
evidenceFromWire wire =
  case wireOutcome wire of
    "Passed" -> do
      requireAbsent "passed run" "stdout" (wireStdout wire)
      requireAbsent "passed run" "stderr" (wireStderr wire)
      requireAbsent "passed run" "exception" (wireException wire)
      requireAbsent "passed run" "blocked_by_stanza" (wireBlockedStanza wire)
      requireAbsent "passed run" "blocked_by_detail" (wireBlockedDetail wire)
      unless (wireExitCode wire == Just 0) $
        Left (RecordInconsistent "passed run must record exit_code 0")
      stdoutSha <- requirePresent "passed run" "stdout_sha256" (wireStdoutSha wire)
      stderrSha <- requirePresent "passed run" "stderr_sha256" (wireStderrSha wire)
      Right (EvidencePassed stdoutSha stderrSha)
    "Failed" -> do
      requireAbsent "failed run" "blocked_by_stanza" (wireBlockedStanza wire)
      requireAbsent "failed run" "blocked_by_detail" (wireBlockedDetail wire)
      requireStream "stdout" (wireStdout wire) (wireStdoutSha wire)
      requireStream "stderr" (wireStderr wire) (wireStderrSha wire)
      Right
        ( EvidenceFailed
            FailedEvidence
              { failedExitCode = wireExitCode wire
              , failedStdout = wireStdout wire
              , failedStderr = wireStderr wire
              , failedException = wireException wire
              }
        )
    "NotRun" -> do
      requireAbsent "not-run record" "exit_code" (wireExitCode wire)
      requireAbsent "not-run record" "stdout" (wireStdout wire)
      requireAbsent "not-run record" "stderr" (wireStderr wire)
      requireAbsent "not-run record" "stdout_sha256" (wireStdoutSha wire)
      requireAbsent "not-run record" "stderr_sha256" (wireStderrSha wire)
      requireAbsent "not-run record" "exception" (wireException wire)
      stanza <- requirePresent "not-run record" "blocked_by_stanza" (wireBlockedStanza wire)
      detail <- requirePresent "not-run record" "blocked_by_detail" (wireBlockedDetail wire)
      Right (EvidenceNotRun stanza detail)
    other -> Left (RecordInconsistent ("unknown outcome " <> other))
 where
  requireAbsent :: (Show a) => Text -> Text -> Maybe a -> Either ValidationRecordError ()
  requireAbsent context field value =
    unless (isNothing value) $
      Left (RecordInconsistent (context <> " must not carry " <> field))
  requirePresent :: Text -> Text -> Maybe a -> Either ValidationRecordError a
  requirePresent context field =
    maybe (Left (RecordInconsistent (context <> " must carry " <> field))) Right
  -- A retained stream and its digest appear together, and the digest is the
  -- digest of exactly the retained text.
  requireStream :: Text -> Maybe Text -> Maybe Text -> Either ValidationRecordError ()
  requireStream name stream digest =
    case (stream, digest) of
      (Nothing, Nothing) -> Right ()
      (Just text, Just recorded)
        | streamDigest text == recorded -> Right ()
        | otherwise ->
            Left (RecordInconsistent ("failed run " <> name <> " does not hash to its recorded digest"))
      _ ->
        Left (RecordInconsistent ("failed run must carry " <> name <> " and its digest together"))

streamDigest :: Text -> Text
streamDigest = sha256Hex . Text.Encoding.encodeUtf8

renderValidationRecordError :: ValidationRecordError -> Text
renderValidationRecordError err =
  case err of
    RecordMalformed detail -> "malformed validation record: " <> detail
    RecordNonCanonical -> "validation record is not in canonical form"
    RecordUnsupported detail -> "unsupported validation record " <> detail
    RecordInconsistent detail -> "inconsistent validation record: " <> detail

-- | Lower-case hexadecimal SHA-256 of the input bytes.
sha256Hex :: ByteString -> Text
sha256Hex = hexBytes . SHA256.hash

-- | Lower-case hexadecimal rendering of raw bytes, such as a digest.
hexBytes :: ByteString -> Text
hexBytes = Text.pack . concatMap hexOctet . ByteString.unpack
 where
  hexOctet :: Word8 -> String
  hexOctet byte =
    [ intToDigit (fromIntegral byte `div` 16)
    , intToDigit (fromIntegral byte `mod` 16)
    ]

isCanonicalSha256 :: Text -> Bool
isCanonicalSha256 value =
  Text.length value == 64
    && Text.all (`elem` ("0123456789abcdef" :: String)) value

-- | A sidecar is always named for the same gate and substrate as its record.
configBindingFileName :: ValidationGate -> Substrate -> FilePath
configBindingFileName gate substrate = validationRecordFileName gate substrate <> ".config.json"

planDocumentBindingFileName :: ValidationGate -> Substrate -> FilePath
planDocumentBindingFileName gate substrate = validationRecordFileName gate substrate <> ".plan-documents.json"

writePlanDocumentBindingAtomic
  :: FilePath -> ValidationRecord -> PlanDocumentBinding -> IO (Either Text FilePath)
writePlanDocumentBindingAtomic directory record =
  writeBytesNamedAtomic
    directory
    (planDocumentBindingFileName (recordGate record) (recordSubstrate record))
    . renderPlanDocumentBinding

writeConfigBindingAtomic
  :: FilePath -> ValidationRecord -> ConfigBinding -> IO (Either Text FilePath)
writeConfigBindingAtomic = writeConfigBindingAtomicObserved ignoreOutput

writeConfigBindingAtomicObserved
  :: OutputObserver -> FilePath -> ValidationRecord -> ConfigBinding -> IO (Either Text FilePath)
writeConfigBindingAtomicObserved observe directory record =
  writeBytesNamedAtomicObserved
    observe
    directory
    (configBindingFileName (recordGate record) (recordSubstrate record))
    . renderConfigBinding

-- | Write one record candidate into @directory@ under its
-- @<gate>.<substrate>.json@ name. The file is created beside its destination and
-- renamed into place, so a reader never observes a partial record, and it is
-- world-readable because a person has to copy it out of a container-owned tree.
writeValidationRecordAtomic
  :: FilePath
  -> ValidationRecord
  -> IO (Either Text FilePath)
writeValidationRecordAtomic = writeValidationRecordAtomicObserved ignoreOutput

writeValidationRecordAtomicObserved
  :: OutputObserver -> FilePath -> ValidationRecord -> IO (Either Text FilePath)
writeValidationRecordAtomicObserved observe directory record =
  writeBytesNamedAtomicObserved
    observe
    directory
    (validationRecordFileName (recordGate record) (recordSubstrate record))
    (renderValidationRecord record)

-- | A focused observation may only be stored under the name of its exact scope.
writeBootstrapValidationRecordAtomic
  :: FilePath -> BootstrapScope -> ValidationRecord -> IO (Either Text FilePath)
writeBootstrapValidationRecordAtomic directory scope record
  | bootstrapScopeCommandMatches
      scope
      (recordGate record)
      (recordSubstrate record)
      (recordCommand record) =
      writeValidationRecordNamedAtomic directory (bootstrapScopeFileName scope) record
  | otherwise = pure (Left "record does not match the requested bootstrap scope")

writeNumericalValidationRecordAtomic
  :: FilePath -> NumericalScope -> ValidationRecord -> IO (Either Text FilePath)
writeNumericalValidationRecordAtomic directory scope record
  | numericalScopeCommandMatches
      scope
      (recordGate record)
      (recordSubstrate record)
      (recordCommand record) =
      writeValidationRecordNamedAtomic directory (numericalScopeFileName scope) record
  | otherwise = pure (Left "record does not match the requested numerical scope")

writeInventoryValidationRecordAtomic :: FilePath -> ValidationRecord -> IO (Either Text FilePath)
writeInventoryValidationRecordAtomic directory record
  | inventoryScopeCommandMatches (recordGate record) (recordSubstrate record) (recordCommand record) =
      writeValidationRecordNamedAtomic directory inventoryScopeFileName record
  | otherwise = pure (Left "record does not match the requested inventory scope")

writeValidationRecordNamedAtomic
  :: FilePath -> FilePath -> ValidationRecord -> IO (Either Text FilePath)
writeValidationRecordNamedAtomic directory fileName record =
  writeBytesNamedAtomic directory fileName (renderValidationRecord record)

writeInventorySelectionAtomic :: FilePath -> ByteString -> IO (Either Text FilePath)
writeInventorySelectionAtomic directory = writeBytesNamedAtomic directory inventorySelectionFileName

writeOwnerValidationRecordAtomic :: FilePath -> ValidationRecord -> IO (Either Text FilePath)
writeOwnerValidationRecordAtomic directory record
  | ownerScopeCommandMatches (recordGate record) (recordSubstrate record) (recordCommand record) =
      writeValidationRecordNamedAtomic directory ownerScopeFileName record
  | otherwise = pure (Left "record does not match the requested owner scope")

writeOwnerSelectionAtomic :: FilePath -> ByteString -> IO (Either Text FilePath)
writeOwnerSelectionAtomic directory = writeBytesNamedAtomic directory ownerSelectionFileName

writeBytesNamedAtomic :: FilePath -> FilePath -> ByteString -> IO (Either Text FilePath)
writeBytesNamedAtomic = writeBytesNamedAtomicObserved ignoreOutput

writeBytesNamedAtomicObserved
  :: OutputObserver -> FilePath -> FilePath -> ByteString -> IO (Either Text FilePath)
writeBytesNamedAtomicObserved observe directory fileName bytes = do
  written <- tryIO $ do
    createDirectoryIfMissing True directory
    (temporaryPath, handle) <- openBinaryTempFile directory (fileName <> ".tmp")
    let cleanup = do
          _ <- tryIO (hClose handle)
          _ <- tryIO (removeFile temporaryPath)
          pure ()
    ( ByteString.hPut handle bytes
        >> hFlush handle
        >> hClose handle
        >> setFileMode temporaryPath 0o644
        >> observe StagedOutput temporaryPath
        >> renameFile temporaryPath target
        >> observe PublishedOutput target
      )
      `onException` cleanup
  pure $ case written of
    Left exception ->
      Left ("could not write " <> Text.pack target <> ": " <> Text.pack (show exception))
    Right () -> Right target
 where
  target = directory </> fileName

tryIO :: IO value -> IO (Either IOException value)
tryIO = try
