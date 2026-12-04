{-# LANGUAGE OverloadedStrings #-}

module JitML.Test.Command
  ( TestCommandRuntime (..)
  , runTest
  , withProductScenarioAttemptDirectory
  , integrationSelectionRequiresProductScenario
  , fullFilesystemMarkerEligible
  )
where

import Control.Exception.Safe
  ( bracket
  , displayException
  , generalBracket
  , throwIO
  , tryAny
  )
import Control.Monad (unless, when)
import Control.Monad.Reader (ask, liftIO, runReaderT)
import Crypto.Hash.SHA256 qualified as SHA256
import Data.ByteString qualified
import Data.Foldable qualified as Foldable
import Data.IORef (IORef, newIORef, readIORef, writeIORef)
import Data.List.NonEmpty qualified as NonEmpty
import Data.Text (Text)
import Data.Text qualified as Text
import Data.Text.IO qualified as Text.IO
import System.Directory
  ( canonicalizePath
  , copyFile
  , createDirectoryIfMissing
  , doesFileExist
  , findExecutable
  , makeAbsolute
  , removeFile
  )
import System.Environment (getExecutablePath)
import System.Exit (ExitCode (..))
import System.FilePath (takeDirectory, takeFileName, (</>))
import System.IO.Error (catchIOError, isDoesNotExistError)
import System.IO.Temp (createTempDirectory, withSystemTempDirectory, withTempDirectory)
import System.Posix.Files (setFileMode)
import System.Posix.IO
  ( OpenFileFlags (cloexec, creat, exclusive)
  , OpenMode (WriteOnly)
  , closeFd
  , defaultFileFlags
  , fdWrite
  , openFd
  )

import JitML.AppError.AppError (AppError (..))
import JitML.Bootstrap (readExistingLivePublication)
import JitML.CLI.Output (exitWithError, writeLine, writeText)
import JitML.CLI.Parser (ParsedOption)
import JitML.CLI.Spec (commandPathText)
import JitML.Cluster.Publication qualified as Publication
import JitML.Engines.CudaRuntime (cudaRuntimeAvailable, probeCudaRuntime)
import JitML.Engines.MetalRuntime (metalRuntimeAvailable, probeMetalRuntime)
import JitML.Engines.OneDnnRuntime
  ( oneDnnRuntimeAvailable
  , probeOneDnnRuntime
  )
import JitML.Env.Env (App, Env)
import JitML.Plan.Plan (Validation (..))
import JitML.Product.BrowserCatalogue qualified as BrowserCatalogue
import JitML.Product.Matrix qualified as ProductMatrix
import JitML.Product.ValidationRecord
  ( ValidationGate (JitmlUnit)
  , inventoryScopeCommandMatches
  , ownerScopeCommandMatches
  , selectionScopeCommandMatches
  , selectionScopeGate
  , selectionScopes
  , selectionScopesForTargets
  )
import JitML.Sub.Outcome
  ( ObservedProcessFailure (..)
  , ObservedProcessOutcome (..)
  , ProcessOutcome (..)
  , ProcessTranscript (processTranscriptStdout)
  , processFailureExitCode
  )
import JitML.Sub.Render (renderSubprocess)
import JitML.Sub.Stream
  ( SubprocessEnv
  , runStreaming
  , runStreamingObserved
  , subprocessEnvOverrideAndRemove
  )
import JitML.Sub.Subprocess (subprocess, underNice)
import JitML.Substrate (Substrate (..), parseSubstrate, renderSubstrate)
import JitML.Test.BrowserEvidenceJournal qualified as BrowserEvidenceJournal
import JitML.Test.LiveE2EScope qualified as LiveE2EScope
import JitML.Test.LiveMeasurements qualified as LiveMeasurements
import JitML.Test.LivePlan
  ( BrowserEvidencePlanPaths (..)
  , LivePlanStep (..)
  , LiveResourceOwnership (..)
  , ScopedLivePlan (..)
  , scopedLiveE2EPlanFor
  , scopedLiveE2EPlanForBrowserEvidence
  )
import JitML.Test.ProductLaneJournal qualified as ProductLaneJournal
import JitML.Test.ProductScenarioAuthorization qualified as ProductScenarioAuthorization
import JitML.Test.ProductScenarioJournal qualified as ProductScenarioJournal
import JitML.Test.Report
  ( InvocationJournal
  , ReportCard (..)
  , ReportMeasurements
  , appendInvocation
  , emptyInvocationJournal
  , failedObservedInvocation
  , firstObservedInvocationFailure
  , loadReportCardKnobs
  , notRequestedMeasurements
  , notRunObservedInvocation
  , passedInvocation
  , renderReportCardWithKnobs
  , reportStanzas
  , substrateRuntimeStanzas
  , substrateTestInvocations
  )
import JitML.Test.ValidationEvidence qualified as ValidationEvidence

-- | App-owned option resolution and browser-catalogue publication consumed by
-- the test command. Keeping these effects explicit lets the command/report
-- orchestration compile independently without importing "JitML.App". The
-- report itself owns no measurement effect: every value it renders is a
-- projection of journals the interpreter already captured.
data TestCommandRuntime = TestCommandRuntime
  { testCommandBootstrapSubstrates :: [ParsedOption] -> [Text]
  , testCommandHasOption :: Text -> [ParsedOption] -> Bool
  , testCommandSelectedValue :: Text -> Text -> [ParsedOption] -> Text
  , testCommandPublishBrowserCatalogue
      :: ProductMatrix.ProductProjectionBatch
      -> ProductScenarioJournal.AuthenticatedProductScenarioReport
      -> App (Either Text BrowserCatalogue.ProductBrowserCatalogue)
  }

-- | One command-owned cross-process evidence scope.  The constructor remains
-- private so child environment variables, the reader's immutable checkpoint
-- root, and the expected projection batch cannot drift independently.
data ProductScenarioCommandScope = ProductScenarioCommandScope
  { productScenarioRunId :: !Text
  , productScenarioJournalPath :: !FilePath
  , productScenarioJournalKey :: !ProductScenarioAuthorization.ProductScenarioJournalKey
  , productScenarioJournalKeyPath :: !FilePath
  , productScenarioExecutablePath :: !FilePath
  , productScenarioExecutableSha256 :: !Text
  , productScenarioCheckpointRoot :: !FilePath
  , productScenarioProjectionBatch :: !ProductMatrix.ProductProjectionBatch
  }

-- | Fresh browser-only authority and host-visible handoff paths.  The browser
-- scope contains neither the ProductScenario key nor its checkpoint root.  Its
-- expected row set is installed only after the parent has authenticated,
-- re-admitted, and published the current ProductScenario aggregate.
data BrowserEvidenceCommandScope = BrowserEvidenceCommandScope
  { browserEvidenceCatalogueInputPath :: !FilePath
  , browserEvidencePublicationInputPath :: !FilePath
  , browserEvidenceLivePublicationPath :: !FilePath
  , browserEvidenceWritableScopePath :: !FilePath
  , browserEvidenceResultPath :: !FilePath
  , browserEvidenceFallbackResultPath :: !FilePath
  , browserEvidenceResultKeyPath :: !FilePath
  , browserEvidenceResultKey :: !BrowserEvidenceJournal.BrowserEvidenceJournalKey
  , browserEvidencePreparedEvidence
      :: !( IORef
              ( Maybe
                  ( BrowserEvidenceJournal.BrowserEvidenceExpectation
                  , ProductScenarioJournal.AuthenticatedProductScenarioReport
                  )
              )
          )
  }

runTest :: TestCommandRuntime -> [Text] -> [ParsedOption] -> App ()
runTest runtime ["test", "all"] parsedOptions =
  runCabalTest runtime parsedOptions reportStanzas
runTest runtime ["test", stanza] parsedOptions
  | stanza `elem` reportStanzas =
      runCabalTest runtime parsedOptions [stanza]
  | otherwise =
      exitWithError (UnknownCommand ("unknown test stanza: " <> stanza))
runTest _runtime path _ =
  exitWithError (UnknownCommand ("unknown test command: " <> commandPathText path))
{-# NOINLINE runTest #-}

liveE2ESubstrate :: TestCommandRuntime -> [ParsedOption] -> App Substrate
liveE2ESubstrate runtime parsedOptions =
  case testCommandBootstrapSubstrates runtime parsedOptions of
    [substrateName] ->
      case parseSubstrate substrateName of
        Just substrate -> pure substrate
        Nothing -> exitWithError (InvalidConfig ("unknown substrate: " <> substrateName))
    [] -> do
      publication <- liftIO (readExistingLivePublication ".")
      case publication of
        Just existing
          | Publication.publicationHasLiveEvidence existing ->
              pure (Publication.publicationSubstrate existing)
        _ ->
          exitWithError
            ( InvalidConfig
                "test --live requires one substrate flag when no live cluster publication exists"
            )
    _ -> exitWithError (InvalidConfig "test --live accepts at most one substrate flag")

-- | Run the requested Cabal test stanzas, optionally restricted to one
-- substrate's lane. Every stanza receives its own process invocation so its
-- outcome is exact and a fail-fast suffix can be retained as @NotRun@. With
-- exactly one substrate flag the
-- 'substratePartitionedStanzas' run under @-p \<substrate\>@ (and @-fcuda@ on
-- @linux-cuda@), while non-partitioned stanzas run in full, one invocation at a
-- time, so live substrate tests do not contend over the same cluster/device.
-- The canonical SL/RL/tuning stanzas still contain selected-substrate device
-- cases, so a precondition probe first asserts the substrate's runtime is
-- really present and the child test process receives @JITML_SUBSTRATE@. A
-- missing-hardware run fails by design instead of silently degrading.
runCabalTest :: TestCommandRuntime -> [ParsedOption] -> [Text] -> App ()
runCabalTest runtime parsedOptions targets =
  case testCommandBootstrapSubstrates runtime parsedOptions of
    []
      | testCommandHasOption runtime "live" parsedOptions -> do
          substrate <- liveE2ESubstrate runtime parsedOptions
          runCabalInvocations
            runtime
            parsedOptions
            targets
            (Just substrate)
            (substrateTestInvocations (Just substrate) targets userOptions)
      | otherwise ->
          runCabalInvocations
            runtime
            parsedOptions
            targets
            Nothing
            (substrateTestInvocations Nothing targets userOptions)
    [substrateName] ->
      case parseSubstrate substrateName of
        Nothing -> exitWithError (InvalidConfig ("unknown substrate: " <> substrateName))
        Just substrate -> do
          runCabalInvocations
            runtime
            parsedOptions
            targets
            (Just substrate)
            (substrateTestInvocations (Just substrate) targets userOptions)
    _ -> exitWithError (InvalidConfig "test accepts at most one substrate flag")
 where
  -- `--test-options` is an opaque passthrough forwarded verbatim to
  -- `cabal test`; under a substrate flag it is appended after the synthesized
  -- `-p <substrate>` lane selector.
  userOptions =
    case testCommandSelectedValue runtime "test-options" "" parsedOptions of
      "" -> Nothing
      opts -> Just opts

-- | Fail fast when a substrate lane is requested but its runtime is absent,
-- but only when the run actually includes a stanza with substrate-backed
-- device work.
ensureSubstrateRuntimeFor :: Substrate -> [Text] -> App ()
ensureSubstrateRuntimeFor substrate targets
  | not
      ( any (`elem` substrateRuntimeStanzas) targets
          || "jitml-e2e" `elem` targets
      ) =
      pure ()
  | otherwise =
      case substrate of
        LinuxCUDA ->
          guardRuntime
            (cudaRuntimeAvailable <$> probeCudaRuntime)
            "test --linux-cuda requires an NVIDIA GPU and the CUDA toolkit (nvcc + libcublas/libcudnn); none detected"
        LinuxCPU ->
          guardRuntime
            (oneDnnRuntimeAvailable <$> probeOneDnnRuntime)
            "test --linux-cpu requires oneDNN (libdnnl plus headers); none detected"
        AppleSilicon ->
          guardRuntime
            (metalRuntimeAvailable <$> probeMetalRuntime)
            "test --apple-silicon requires a visible Apple Metal device; the core path uses the fixed jitML Metal bridge and does not require swiftc, xcrun metal, Tart, or keychain state"
 where
  guardRuntime probe message = do
    available <- liftIO probe
    unless available (exitWithError (InvalidConfig message))

-- | Run each planned @cabal test@ invocation in order. On the first failure,
-- retain the failed outcome and append @NotRun@ rows for the fail-fast suffix;
-- render the complete journal before propagating that original failure.
runCabalInvocations
  :: TestCommandRuntime
  -> [ParsedOption]
  -> [Text]
  -> Maybe Substrate
  -> [[Text]]
  -> App ()
runCabalInvocations runtime parsedOptions targets selectedTestSubstrate invocations = do
  -- Invalidate previous full-run candidates before setup can fail. A missing
  -- substrate, Cabal executable or report configuration must not leave them.
  let unfiltered = testCommandSelectedValue runtime "test-options" "" parsedOptions == ""
      inventoryFilesystem =
        selectedTestSubstrate == Just LinuxCPU
          && "jitml-unit" `elem` targets
          && testCommandSelectedValue runtime "test-options" "" parsedOptions
            == "-p \"Phase 290 assertion inventory\""
      ownerSelection =
        selectedTestSubstrate == Just LinuxCPU
          && "jitml-unit" `elem` targets
          && testCommandSelectedValue runtime "test-options" "" parsedOptions == "-p \"canonical owner\""
  ownerInvalidation <- liftIO (ValidationEvidence.invalidateOwnerCandidates ownerSelection)
  either (exitWithError . InvalidConfig) pure ownerInvalidation
  let selectedScopes =
        if selectedTestSubstrate == Just LinuxCPU
          then
            selectionScopesForTargets targets (testCommandSelectedValue runtime "test-options" "" parsedOptions)
          else []
  scopeInvalidation <- liftIO (ValidationEvidence.invalidateSelectionScopeCandidates selectedScopes)
  either (exitWithError . InvalidConfig) pure scopeInvalidation
  authorityReviewBaseline <- liftIO (ValidationEvidence.captureAuthorityReviewBaseline ownerSelection)
  inventoryFilesystemBaseline <-
    liftIO (ValidationEvidence.captureInventoryFilesystemBaseline inventoryFilesystem)
  executablePreparation <-
    liftIO
      ( ValidationEvidence.prepareTestExecutableCapture
          selectedTestSubstrate
          targets
          (testCommandSelectedValue runtime "test-options" "" parsedOptions == "")
      )
  filesystemBaseline <-
    liftIO
      ( ValidationEvidence.captureFilesystemBaseline
          selectedTestSubstrate
          targets
          unfiltered
      )
  configBaseline <-
    liftIO
      ( ValidationEvidence.captureConfigBaseline
          selectedTestSubstrate
          targets
          unfiltered
      )
  planDocumentBaseline <-
    liftIO
      ( ValidationEvidence.capturePlanDocumentBaseline
          selectedTestSubstrate
          targets
          unfiltered
      )
  bootstrapBaseline <-
    liftIO
      ( ValidationEvidence.captureBootstrapBaseline
          selectedTestSubstrate
          targets
          unfiltered
      )
  projectDhallBaseline <-
    liftIO
      ( ValidationEvidence.captureProjectDhallBaseline
          selectedTestSubstrate
          targets
          unfiltered
      )
  repositoryScanBaseline <-
    liftIO
      ( ValidationEvidence.captureRepositoryScanBaseline
          selectedTestSubstrate
          targets
          unfiltered
      )
  Foldable.for_ selectedTestSubstrate (`ensureSubstrateRuntimeFor` targets)
  cabalExecutable <- resolveCabalExecutable
  executableBaseline <-
    liftIO (ValidationEvidence.captureTestExecutableBaseline cabalExecutable executablePreparation)
  loadedKnobs <- liftIO (loadReportCardKnobs "cabal.project")
  case loadedKnobs of
    Left err -> exitWithError (InvalidConfig err)
    Right knobs -> do
      validationBaseline <-
        liftIO (ValidationEvidence.captureValidationBaseline selectedTestSubstrate)
      planned <-
        case pairPlannedInvocations targets invocations of
          Nothing ->
            exitWithError
              (InvalidConfig "internal test plan mismatch between stanzas and Cabal invocations")
          Just paired -> pure paired
      (journal, scenarioJournals, measurements, liveFailure) <-
        if testCommandHasOption runtime "live" parsedOptions
          then
            runScopedLiveInvocations
              cabalExecutable
              targets
              selectedTestSubstrate
              planned
          else do
            evidenceTargets <-
              if "jitml-integration" `elem` targets
                && testCommandSelectedValue runtime "test-options" "" parsedOptions /= ""
                then do
                  integrationArgs <- case [args | (target, args) <- planned, target == "jitml-integration"] of
                    [args] -> pure args
                    _ -> exitWithError (InvalidConfig "focused integration plan has no unique invocation")
                  listing <-
                    liftIO $
                      runStreamingObserved
                        (testDiscoveryEnvironment selectedTestSubstrate)
                        (commandFor cabalExecutable integrationArgs)
                  needsScenario <- case listing of
                    ObservedProcessFailed failure -> exitWithError (observedProcessAppError failure)
                    ObservedProcessSucceeded transcript ->
                      either
                        (exitWithError . InvalidConfig)
                        pure
                        (integrationSelectionRequiresProductScenario (processTranscriptStdout transcript))
                  pure (if needsScenario then targets else filter (/= "jitml-integration") targets)
                else pure targets
            scenarioBatch <-
              productScenarioBatchFor evidenceTargets selectedTestSubstrate
            env <- ask
            (observed, verification) <-
              liftIO
                ( withProductScenarioCommandScope scenarioBatch $ \scenarioScope ->
                    do
                      observed <-
                        runReaderT
                          ( runPlannedInvocations
                              cabalExecutable
                              scenarioScope
                              emptyInvocationJournal
                              planned
                          )
                          env
                      verification <-
                        verifyGreenProductScenarioJournal
                          evidenceTargets
                          scenarioScope
                          observed
                      pure (observed, verification)
                )
            case verification of
              Left detail -> exitWithError (InvalidConfig detail)
              Right () ->
                pure (observed, [], notRequestedMeasurements, Nothing)
      liftIO (ValidationEvidence.writeValidationRecords validationBaseline journal)
      liftIO (ValidationEvidence.writeAuthorityReviewBinding authorityReviewBaseline validationBaseline)
      liftIO (ValidationEvidence.writeConfigBindings configBaseline validationBaseline journal)
      liftIO (ValidationEvidence.writePlanDocumentBinding planDocumentBaseline validationBaseline journal)
      liftIO (ValidationEvidence.writeBootstrapBinding bootstrapBaseline validationBaseline journal)
      liftIO (ValidationEvidence.writeProjectDhallBinding projectDhallBaseline validationBaseline journal)
      liftIO
        (ValidationEvidence.writeRepositoryScanBinding repositoryScanBaseline validationBaseline journal)
      liftIO (ValidationEvidence.writeFilesystemBindings filesystemBaseline validationBaseline journal)
      liftIO
        ( ValidationEvidence.writeInventoryFilesystemBinding
            inventoryFilesystemBaseline
            validationBaseline
            journal
        )
      liftIO
        ( ValidationEvidence.writeTestExecutableBindings
            cabalExecutable
            executableBaseline
            validationBaseline
            journal
        )
      writeText
        ( renderReportCardWithKnobs
            knobs
            ReportCard
              { reportInvocationJournal = journal
              , reportMeasurements = measurements
              , reportScenarioJournals = scenarioJournals
              }
        )
      case liveFailure of
        Just err -> exitWithError err
        Nothing ->
          Foldable.for_
            (firstObservedInvocationFailure journal)
            (exitWithError . observedProcessAppError)
 where
  pairPlannedInvocations [] [] = Just []
  pairPlannedInvocations (target : remainingTargets) (args : remainingInvocations) =
    ((target, args) :) <$> pairPlannedInvocations remainingTargets remainingInvocations
  pairPlannedInvocations _ _ = Nothing

  runPlannedInvocations _cabalExecutable _scenarioScope journal [] = pure journal
  runPlannedInvocations cabalExecutable scenarioScope journal ((target, args) : remaining) = do
    let command =
          commandFor
            cabalExecutable
            args
        environment =
          testInvocationEnvironment
            selectedTestSubstrate
            target
            scenarioScope
            ( maybe
                False
                (\substrate -> inventoryScopeCommandMatches JitmlUnit substrate (renderSubprocess command))
                selectedTestSubstrate
                || maybe
                  False
                  (\substrate -> ownerScopeCommandMatches JitmlUnit substrate (renderSubprocess command))
                  selectedTestSubstrate
                || maybe
                  False
                  ( \substrate ->
                      any
                        ( \scope ->
                            selectionScopeCommandMatches scope (selectionScopeGate scope) substrate (renderSubprocess command)
                        )
                        selectionScopes
                  )
                  selectedTestSubstrate
                || ( selectedTestSubstrate == Just LinuxCPU
                       && target
                         `elem` [ "jitml-unit"
                                , "jitml-negative-controls"
                                , "jitml-hyperparameter"
                                , "jitml-integration"
                                , "jitml-model-convergence"
                                ]
                       && testCommandSelectedValue runtime "test-options" "" parsedOptions == ""
                   )
            )
            ( ( selectedTestSubstrate == Just LinuxCPU
                  && target == "jitml-unit"
                  && testCommandSelectedValue runtime "test-options" "" parsedOptions
                    == "-p \"Phase 290 assertion inventory\""
              )
                || fullFilesystemMarkerEligible
                  selectedTestSubstrate
                  target
                  (testCommandSelectedValue runtime "test-options" "" parsedOptions == "")
            )
    (outcome, keyRemoval) <-
      liftIO
        ( generalBracket
            (pure ())
            ( \() _exitCase ->
                if target == "jitml-integration"
                  then tryAny (removeProductScenarioJournalKeyFileIfPresent scenarioScope)
                  else pure (Right ())
            )
            (\() -> runStreamingObserved environment command)
        )
    case outcome of
      ObservedProcessSucceeded transcript ->
        case keyRemoval of
          Left _cleanupException ->
            exitWithError
              ( InvalidConfig
                  "could not remove the ProductScenario journal key file"
              )
          Right () ->
            runPlannedInvocations
              cabalExecutable
              scenarioScope
              (appendInvocation journal (passedInvocation target transcript))
              remaining
      ObservedProcessFailed failure ->
        pure
          ( Foldable.foldl'
              ( \observed (notRunTarget, notRunArgs) ->
                  appendInvocation
                    observed
                    ( notRunObservedInvocation
                        notRunTarget
                        ( renderSubprocess
                            ( commandFor
                                cabalExecutable
                                notRunArgs
                            )
                        )
                        target
                        failure
                    )
              )
              (appendInvocation journal (failedObservedInvocation target failure))
              remaining
          )

  runScopedLiveInvocations cabalExecutable selectedTargets substrateMaybe planned =
    case substrateMaybe of
      Nothing ->
        exitWithError
          (InvalidConfig "internal live test plan is missing its selected substrate")
      Just substrate -> do
        existing <- liftIO (readExistingLivePublication ".")
        ownership <- liveResourceOwnership substrate existing
        let browserRequested = "jitml-e2e" `elem` selectedTargets
            scenarioTargets
              | browserRequested && "jitml-integration" `notElem` selectedTargets =
                  "jitml-integration" : selectedTargets
              | otherwise = selectedTargets
        scenarioBatch <-
          productScenarioBatchFor scenarioTargets (Just substrate)
        producerPair <-
          if browserRequested
            then case [ pair
                      | pair@(target, _args) <- planned
                      , target == "jitml-integration"
                      ] of
              [pair] -> pure (Just pair)
              [] ->
                case substrateTestInvocations (Just substrate) ["jitml-integration"] Nothing of
                  [args] -> pure (Just ("jitml-integration", args))
                  _ ->
                    exitWithError
                      ( InvalidConfig
                          "internal live e2e plan could not construct its integration producer"
                      )
              _ ->
                exitWithError
                  ( InvalidConfig
                      "internal live e2e plan contains multiple integration producers"
                  )
            else pure Nothing
        env <- ask
        scoped <-
          liftIO
            ( withProductScenarioCommandScope scenarioBatch $ \scenarioScope -> do
                if browserRequested
                  then withBrowserEvidenceCommandScope $ \browserScope -> do
                    let scopePlan =
                          scopedLiveE2EPlanForBrowserEvidence
                            (browserEvidencePlanPaths browserScope)
                            ownership
                            substrate
                        playwrightSteps =
                          [ step
                          | step <- scopedLivePlanBody scopePlan
                          , livePlanStepName step == "playwright"
                          ]
                        selectedE2EPairs =
                          [ pair
                          | pair@(target, _args) <- planned
                          , target == "jitml-e2e"
                          ]
                        remainingPairs =
                          [ pair
                          | pair@(target, _args) <- planned
                          , target /= "jitml-integration"
                          , target /= "jitml-e2e"
                          ]
                    case (producerPair, playwrightSteps, selectedE2EPairs) of
                      (Just producer, [playwrightStep], [e2ePair]) -> do
                        let producerInvocation =
                              cabalInvocationFor
                                cabalExecutable
                                substrate
                                scenarioScope
                                producer
                            playwrightInvocation =
                              LiveE2EScope.PlannedTestInvocation
                                { LiveE2EScope.plannedTestStanza = "jitml-e2e-playwright"
                                , LiveE2EScope.plannedTestCommand =
                                    livePlanStepCommand playwrightStep
                                , LiveE2EScope.plannedTestEnvironment =
                                    testInvocationEnvironment
                                      (Just substrate)
                                      "jitml-e2e-playwright"
                                      scenarioScope
                                      False
                                      False
                                }
                            postRefinementInvocations =
                              fmap
                                ( cabalInvocationFor
                                    cabalExecutable
                                    substrate
                                    scenarioScope
                                )
                                (e2ePair : remainingPairs)
                            producerRefinement =
                              LiveE2EScope.LiveE2ERefinement
                                { LiveE2EScope.liveE2ERefinementSourceStanza =
                                    "jitml-integration"
                                , LiveE2EScope.liveE2ERefinementName =
                                    "product-browser-catalogue"
                                , LiveE2EScope.liveE2ERefinementAction =
                                    prepareBrowserEvidence
                                      env
                                      runtime
                                      scenarioScope
                                      browserScope
                                }
                            browserRefinement =
                              LiveE2EScope.LiveE2ERefinement
                                { LiveE2EScope.liveE2ERefinementSourceStanza =
                                    "jitml-e2e-playwright"
                                , LiveE2EScope.liveE2ERefinementName =
                                    "browser-result-journal"
                                , LiveE2EScope.liveE2ERefinementAction =
                                    refineBrowserEvidenceAndMeasurements
                                      selectedTargets
                                      scenarioScope
                                      browserScope
                                }
                        LiveE2EScope.runStagedLiveE2EScope
                          ( liveE2EScopeBackend
                              substrate
                              scenarioScope
                              (Just browserScope)
                          )
                          scopePlan
                          [producerInvocation]
                          producerRefinement
                          [playwrightInvocation]
                          browserRefinement
                          postRefinementInvocations
                      _ ->
                        ioError
                          ( userError
                              "live e2e plan requires exactly one integration producer, Playwright step, and Haskell e2e invocation"
                          )
                  else do
                    let scopePlan = scopedLiveE2EPlanFor ownership substrate
                        cabalInvocations =
                          fmap
                            ( cabalInvocationFor
                                cabalExecutable
                                substrate
                                scenarioScope
                            )
                            planned
                    LiveE2EScope.runLiveE2EScope
                      (liveE2EScopeBackend substrate scenarioScope Nothing)
                      scopePlan
                      cabalInvocations
                      (collectMeasurements selectedTargets scenarioScope)
            )
        pure
          ( LiveE2EScope.liveE2EInvocationJournal scoped
          , [LiveE2EScope.liveE2EScenarioJournal scoped]
          , LiveMeasurements.liveScopeMeasurements selectedTargets scoped
          , liveScopeAppError scoped
          )

  cabalInvocationFor cabalExecutable substrate scenarioScope (target, args) =
    LiveE2EScope.PlannedTestInvocation
      { LiveE2EScope.plannedTestStanza = target
      , LiveE2EScope.plannedTestCommand = commandFor cabalExecutable args
      , LiveE2EScope.plannedTestEnvironment =
          testInvocationEnvironment
            (Just substrate)
            target
            scenarioScope
            ( substrate == LinuxCPU
                && target
                  `elem` [ "jitml-unit"
                         , "jitml-negative-controls"
                         , "jitml-hyperparameter"
                         , "jitml-integration"
                         , "jitml-model-convergence"
                         ]
                && testCommandSelectedValue runtime "test-options" "" parsedOptions == ""
            )
            ( fullFilesystemMarkerEligible
                (Just substrate)
                target
                (testCommandSelectedValue runtime "test-options" "" parsedOptions == "")
            )
      }

  -- The non-browser live scope's post-body.  There is no other measurement
  -- path: this only retires the signing capability and supplies the journal
  -- reader, and 'LiveMeasurements.productRowsPostBody' decides everything else.
  collectMeasurements selectedTargets scenarioScope = do
    keyRemoval <-
      tryAny (removeProductScenarioJournalKeyFileIfPresent scenarioScope)
    case keyRemoval of
      Left _cleanupException ->
        pure (Left "could not remove the ProductScenario journal key file")
      Right () ->
        LiveMeasurements.productRowsPostBody
          selectedTargets
          (productScenarioRead <$> scenarioScope)

  productScenarioBatchFor selectedTargets substrateMaybe
    | not (productScenarioAcquisitionRequired selectedTargets) = pure Nothing
    | otherwise =
        case substrateMaybe of
          Nothing ->
            exitWithError
              ( InvalidConfig
                  "product scenario integration acquisition requires one selected substrate"
              )
          Just substrate ->
            case ProductMatrix.projectProductRows
              substrate
              ProductMatrix.allProductRows of
              Failure errors ->
                exitWithError
                  ( InvalidConfig
                      ( "product scenario projection failed: "
                          <> Text.pack (show (NonEmpty.toList errors))
                      )
                  )
              Success batch -> pure (Just batch)

  liveResourceOwnership substrate existing =
    case existing of
      Nothing -> pure OwnedEphemeralCluster
      Just publication
        | Publication.publicationSubstrate publication /= substrate ->
            exitWithError
              ( InvalidConfig
                  ( "test --live requested "
                      <> renderSubstrate substrate
                      <> " but cluster-publication.json is for "
                      <> renderSubstrate (Publication.publicationSubstrate publication)
                  )
              )
        | Publication.publicationHasLiveEvidence publication -> do
            writeLine
              ( "test --live: borrowing existing "
                  <> renderSubstrate substrate
                  <> " publication at edge :"
                  <> Text.pack (show (Publication.publicationEdgePort publication))
              )
            pure BorrowedLiveCluster
        | otherwise -> pure OwnedEphemeralCluster

  liveE2EScopeBackend substrate scenarioScope browserScope =
    LiveE2EScope.LiveE2EScopeBackend
      { LiveE2EScope.liveE2ERunStep =
          \environment step -> do
            (attemptedOutcome, keyRemoval) <-
              generalBracket
                (pure ())
                ( \() _exitCase ->
                    tryAny (removeStepCapabilityFiles step)
                )
                ( \() ->
                    tryAny (runStreaming environment (livePlanStepCommand step))
                )
            case attemptedOutcome of
              Left processException -> throwIO processException
              Right outcome ->
                case (outcome, keyRemoval) of
                  (ProcessSucceeded _transcript, Left _cleanupException) ->
                    throwIO
                      (userError "could not remove a completed test step capability file")
                  _ -> pure outcome
      , LiveE2EScope.liveE2ELifecycleEnvironment =
          testInvocationEnvironment
            (Just substrate)
            "live-e2e-lifecycle"
            scenarioScope
            False
            False
      , LiveE2EScope.liveE2EDiagnosticSteps =
          [ LivePlanStep
              "cluster-pods"
              ( subprocess
                  "kubectl"
                  [ "--kubeconfig"
                  , "./.build/jitml.kubeconfig"
                  , "get"
                  , "pods"
                  , "--all-namespaces"
                  , "-o"
                  , "wide"
                  ]
              )
          ]
      , LiveE2EScope.liveE2EAcceptReleaseFailure =
          (== ExitFailure 3) . processFailureExitCode
      }
   where
    removeStepCapabilityFiles step = do
      when
        (livePlanStepName step == "jitml-integration")
        (removeProductScenarioJournalKeyFileIfPresent scenarioScope)
      when
        (livePlanStepName step == "jitml-e2e-playwright")
        (removeBrowserEvidenceResultKeyFileIfPresent browserScope)

  liveScopeAppError scoped =
    case LiveE2EScope.liveE2EScopeFailure scoped of
      Just (LiveE2EScope.LiveE2EProcessFailure failure) ->
        Just
          ( observedProcessAppError
              (LiveE2EScope.liveE2EFailureProcess failure)
          )
      Just (LiveE2EScope.LiveE2EPostBodyIssue failure) ->
        Just (InvalidConfig failure)
      Nothing -> Nothing

  observedProcessAppError failure =
    case failure of
      ObservedProcessExitFailure processFailure ->
        SubprocessFailed processFailure
      ObservedProcessAttemptFailure attemptFailure ->
        SubprocessAttemptFailed attemptFailure

  commandFor cabalExecutable args =
    prioritizeLiveCabal
      (testCommandHasOption runtime "live" parsedOptions)
      (subprocess cabalExecutable args)

  prioritizeLiveCabal live command
    | not live = command
    | otherwise = underNice command
{-# NOINLINE runCabalInvocations #-}

-- | Ask the same Tasty executable to list the exact user selection before
-- deciding whether its shared ProductScenario resource is needed. A successful
-- but empty or incomplete listing is not authority to omit that resource.
integrationSelectionRequiresProductScenario :: Text -> Either Text Bool
integrationSelectionRequiresProductScenario output
  | "Test suite jitml-integration: PASS" `notElem` linesOfOutput =
      Left "focused integration discovery did not complete successfully"
  | null cases = Left "focused integration discovery selected no tests"
  | otherwise = Right (any (Text.isPrefixOf productScenarioPrefix) cases)
 where
  linesOfOutput = fmap Text.strip (Text.lines output)
  cases = filter (Text.isPrefixOf "jitml-integration.") linesOfOutput
  productScenarioPrefix = "jitml-integration.ProductRow authenticated integration evidence."

productScenarioAcquisitionRequired :: [Text] -> Bool
productScenarioAcquisitionRequired = elem "jitml-integration"

-- | Resolve the Cabal driver once in the already-established trusted
-- container toolchain context.  Every planned transcript and execution then
-- retains that exact canonical path instead of performing a child-side PATH
-- lookup.
resolveCabalExecutable :: App FilePath
resolveCabalExecutable = do
  resolved <-
    liftIO
      ( tryAny $ do
          discovered <- findExecutable "cabal"
          case discovered of
            Nothing -> ioError (userError "cabal is absent from the trusted toolchain PATH")
            Just path -> canonicalizePath path
      )
  case resolved of
    Left exception ->
      exitWithError
        ( InvalidConfig
            ( "could not resolve the trusted Cabal executable: "
                <> Text.pack (displayException exception)
            )
        )
    Right path -> pure path

verifyGreenProductScenarioJournal
  :: [Text]
  -> Maybe ProductScenarioCommandScope
  -> InvocationJournal
  -> IO (Either Text ())
verifyGreenProductScenarioJournal targets scenarioScope journal
  | not (productScenarioAcquisitionRequired targets) = pure (Right ())
  | Just _childFailure <- firstObservedInvocationFailure journal = pure (Right ())
  | otherwise =
      case scenarioScope of
        Nothing ->
          pure
            ( Left
                "green integration acquisition has no command-owned ProductScenario scope"
            )
        Just scope -> do
          loaded <-
            ProductScenarioJournal.readAuthenticatedProductScenarioJournal
              (productScenarioJournalKey scope)
              (productScenarioJournalPath scope)
              (productScenarioCheckpointRoot scope)
              (productScenarioRunId scope)
              (productScenarioExecutablePath scope)
              (productScenarioExecutableSha256 scope)
              (productScenarioProjectionBatch scope)
          case loaded of
            Left errors ->
              pure
                ( Left
                    ( "green integration acquisition did not produce an authenticated "
                        <> "ProductScenario journal: "
                        <> Text.pack (show (NonEmpty.toList errors))
                    )
                )
            Right authenticated -> do
              let lane =
                    ProductMatrix.productProjectionBatchSubstrate
                      (productScenarioProjectionBatch scope)
                  candidatePath =
                    ".build"
                      </> "runtime"
                      </> "product-lane-journals"
                      </> Text.unpack (renderSubstrate lane)
                      <> ".json"
              issued <-
                ProductLaneJournal.writeProductLaneJournalAtomic
                  candidatePath
                  (productScenarioProjectionBatch scope)
                  authenticated
              pure $
                case issued of
                  Left errors ->
                    Left
                      ( "green integration acquisition could not retain its portable "
                          <> "ProductLane journal: "
                          <> Text.pack (show (NonEmpty.toList errors))
                      )
                  Right _journal -> Right ()

-- | Allocate one fresh retained parent for the child invocations and the
-- post-body journal read. Failed and cancelled attempts retain their original
-- workspace and raw files; only the signing key is removed at scope release.
-- The integration writer owns creation of @workspace@ and its checkpoint
-- objects; observing a pre-existing journal or checkpoint root is therefore
-- impossible for a command-created scope.
withProductScenarioCommandScope
  :: Maybe ProductMatrix.ProductProjectionBatch
  -> (Maybe ProductScenarioCommandScope -> IO value)
  -> IO value
withProductScenarioCommandScope Nothing action = action Nothing
withProductScenarioCommandScope (Just batch) action =
  withProductScenarioAttemptDirectory (".build" </> "runtime" </> "product-scenario-attempts") $ \parent -> do
    executablePath <- getExecutablePath >>= canonicalizePath
    executableSha256 <- productScenarioFileSha256 executablePath
    generatedKey <- ProductScenarioAuthorization.generateProductScenarioJournalKey
    journalKey <-
      case generatedKey of
        Left keyError ->
          ioError
            ( userError
                ( "product scenario journal key generation failed: "
                    <> show keyError
                )
            )
        Right key -> pure key
    let journalPath = parent </> "journal.json"
        journalKeyPath = parent </> "journal.key"
        checkpointRoot =
          takeDirectory journalPath
            </> "workspace"
            </> ".build"
            </> "checkpoints"
        runId = Text.pack (takeFileName parent)
    writeProductScenarioJournalKeyFile journalKeyPath journalKey
    action
      ( Just
          ProductScenarioCommandScope
            { productScenarioRunId = runId
            , productScenarioJournalPath = journalPath
            , productScenarioJournalKey = journalKey
            , productScenarioJournalKeyPath = journalKeyPath
            , productScenarioExecutablePath = executablePath
            , productScenarioExecutableSha256 = executableSha256
            , productScenarioCheckpointRoot = checkpointRoot
            , productScenarioProjectionBatch = batch
            }
      )

-- | Ordinary directory lifetime only, with no journal or execution authority.
-- Each private namespace remains after every outcome. The release is installed
-- before the caller can write any part of the exact journal key, including
-- during setup; an absent key is the only ignored cleanup failure.
withProductScenarioAttemptDirectory :: FilePath -> (FilePath -> IO value) -> IO value
withProductScenarioAttemptDirectory retainedRoot action = do
  absoluteRoot <- makeAbsolute retainedRoot
  createDirectoryIfMissing True absoluteRoot
  root <- canonicalizePath absoluteRoot
  bracket
    ( do
        parent <- createTempDirectory root "jitml-product-scenario-"
        setFileMode parent 0o700
        canonicalizePath parent
    )
    (\parent -> removeProductScenarioJournalKeyFile (parent </> "journal.key"))
    action

-- | Allocate browser-only authority below the repository's host-visible
-- runtime directory.  The nested Playwright Docker command receives only the
-- two exact read-only files and this fresh writable scope; the ProductScenario
-- key, checkpoint root, and executable challenge remain in their independent
-- private retained command scope.
withBrowserEvidenceCommandScope
  :: (BrowserEvidenceCommandScope -> IO value)
  -> IO value
withBrowserEvidenceCommandScope action = do
  runtimeRoot <- makeAbsolute (".build" </> "runtime")
  createDirectoryIfMissing True runtimeRoot
  withSystemTempDirectory "jitml-browser-parent" $ \rawParentOnly ->
    withTempDirectory runtimeRoot "jitml-browser-evidence-" $ \rawParent -> do
      parent <- makeAbsolute rawParent
      parentOnly <- makeAbsolute rawParentOnly
      let catalogueRoot = parent </> "input"
          writableRoot = parent </> "scope"
          cataloguePath = catalogueRoot </> "catalogue.json"
          publicationInputPath = catalogueRoot </> "cluster-publication.json"
          resultPath = writableRoot </> "result.json"
          fallbackResultPath = parentOnly </> "fallback-result.json"
          resultKeyPath = writableRoot </> "result.key"
      createDirectoryIfMissing True catalogueRoot
      createDirectoryIfMissing True writableRoot
      livePublicationPath <-
        makeAbsolute (".build" </> "runtime" </> "cluster-publication.json")
      generatedKey <- BrowserEvidenceJournal.generateBrowserEvidenceJournalKey
      resultKey <-
        case generatedKey of
          Left keyError ->
            ioError
              ( userError
                  ( "browser evidence journal key generation failed: "
                      <> show keyError
                  )
              )
          Right key -> pure key
      preparedEvidence <- newIORef Nothing
      action
        BrowserEvidenceCommandScope
          { browserEvidenceCatalogueInputPath = cataloguePath
          , browserEvidencePublicationInputPath = publicationInputPath
          , browserEvidenceLivePublicationPath = livePublicationPath
          , browserEvidenceWritableScopePath = writableRoot
          , browserEvidenceResultPath = resultPath
          , browserEvidenceFallbackResultPath = fallbackResultPath
          , browserEvidenceResultKeyPath = resultKeyPath
          , browserEvidenceResultKey = resultKey
          , browserEvidencePreparedEvidence = preparedEvidence
          }

browserEvidencePlanPaths
  :: BrowserEvidenceCommandScope
  -> BrowserEvidencePlanPaths
browserEvidencePlanPaths scope =
  BrowserEvidencePlanPaths
    { browserEvidenceCataloguePath = browserEvidenceCatalogueInputPath scope
    , browserEvidencePublicationPath = browserEvidencePublicationInputPath scope
    , browserEvidenceScopePath = browserEvidenceWritableScopePath scope
    }

-- | Authenticate the exact current integration aggregate, publish it through
-- the live MinIO admission/CAS transaction, then materialize the browser-safe
-- input and an authenticated all-NotRun seed.  No browser process starts until
-- this entire parent-owned refinement succeeds.
prepareBrowserEvidence
  :: Env
  -> TestCommandRuntime
  -> Maybe ProductScenarioCommandScope
  -> BrowserEvidenceCommandScope
  -> IO (LiveE2EScope.LiveE2ERefinementOutcome ())
prepareBrowserEvidence _env _runtime Nothing _browserScope =
  pure
    ( LiveE2EScope.LiveE2ERefinementRejected
        "browser evidence preparation has no command-owned ProductScenario scope"
    )
prepareBrowserEvidence env runtime (Just scenarioScope) browserScope = do
  authenticated <-
    ProductScenarioJournal.readAuthenticatedProductScenarioJournal
      (productScenarioJournalKey scenarioScope)
      (productScenarioJournalPath scenarioScope)
      (productScenarioCheckpointRoot scenarioScope)
      (productScenarioRunId scenarioScope)
      (productScenarioExecutablePath scenarioScope)
      (productScenarioExecutableSha256 scenarioScope)
      (productScenarioProjectionBatch scenarioScope)
  case authenticated of
    Left errors ->
      pure
        ( LiveE2EScope.LiveE2ERefinementRejected
            ( "authenticated ProductScenario refinement failed: "
                <> Text.pack (show (NonEmpty.toList errors))
            )
        )
    Right authenticatedReport -> do
      published <-
        runReaderT
          ( testCommandPublishBrowserCatalogue
              runtime
              (productScenarioProjectionBatch scenarioScope)
              authenticatedReport
          )
          env
      case published of
        Left failure ->
          pure
            ( LiveE2EScope.LiveE2ERefinementRejected
                ("browser catalogue publication failed: " <> failure)
            )
        Right catalogue ->
          case browserExpectationFromCatalogue catalogue of
            Left errors ->
              pure
                ( LiveE2EScope.LiveE2ERefinementRejected
                    ( "published browser catalogue identity refinement failed: "
                        <> Text.pack (show (NonEmpty.toList errors))
                    )
                )
            Right expectation -> do
              livePublication <- readExistingLivePublication "."
              case livePublication of
                Just publication
                  | Publication.publicationSubstrate publication
                      == BrowserCatalogue.productBrowserCatalogueSubstrate catalogue -> do
                      copyFile
                        (browserEvidenceLivePublicationPath browserScope)
                        (browserEvidencePublicationInputPath browserScope)
                      Text.IO.writeFile
                        (browserEvidenceCatalogueInputPath browserScope)
                        (BrowserCatalogue.renderProductBrowserCatalogueInput catalogue)
                      initialized <-
                        BrowserEvidenceJournal.writeInitialBrowserEvidenceJournalAtomic
                          (browserEvidenceResultKey browserScope)
                          (browserEvidenceFallbackResultPath browserScope)
                          expectation
                      case initialized of
                        Left errors ->
                          pure
                            ( LiveE2EScope.LiveE2ERefinementRejected
                                ( "could not initialize browser result journal: "
                                    <> Text.pack (show (NonEmpty.toList errors))
                                )
                            )
                        Right () -> do
                          writeBrowserEvidenceResultKeyFile
                            (browserEvidenceResultKeyPath browserScope)
                            (browserEvidenceResultKey browserScope)
                          writeIORef
                            (browserEvidencePreparedEvidence browserScope)
                            (Just (expectation, authenticatedReport))
                          pure (LiveE2EScope.LiveE2ERefined ())
                _ ->
                  pure
                    ( LiveE2EScope.LiveE2ERefinementRejected
                        "browser catalogue was published without an exact matching live cluster publication"
                    )

browserExpectationFromCatalogue
  :: BrowserCatalogue.ProductBrowserCatalogue
  -> Either
       (NonEmpty.NonEmpty BrowserEvidenceJournal.BrowserEvidenceJournalError)
       BrowserEvidenceJournal.BrowserEvidenceExpectation
browserExpectationFromCatalogue catalogue =
  BrowserEvidenceJournal.browserEvidenceExpectation
    (BrowserCatalogue.productBrowserCatalogueRunId catalogue)
    (BrowserCatalogue.productBrowserCatalogueSubstrate catalogue)
    (BrowserCatalogue.productBrowserCatalogueSha256 catalogue)
    (BrowserCatalogue.productBrowserCatalogueSourceJournalDigest catalogue)
    (fmap expectedRow (BrowserCatalogue.productBrowserCatalogueRows catalogue))
 where
  expectedRow row =
    BrowserEvidenceJournal.BrowserEvidenceExpectedRow
      { BrowserEvidenceJournal.expectedBrowserOrdinal =
          BrowserCatalogue.productBrowserCatalogueRowOrdinal row
      , BrowserEvidenceJournal.expectedBrowserRowId =
          BrowserCatalogue.productBrowserCatalogueRowRowId row
      , BrowserEvidenceJournal.expectedBrowserPlanId =
          BrowserCatalogue.productBrowserCatalogueRowPlanId row
      , BrowserEvidenceJournal.expectedBrowserExperimentHash =
          BrowserCatalogue.productBrowserCatalogueRowExperimentHash row
      , BrowserEvidenceJournal.expectedBrowserManifestSha256 =
          BrowserCatalogue.productBrowserCatalogueRowManifestSha row
      , BrowserEvidenceJournal.expectedBrowserE2ETest =
          BrowserCatalogue.productBrowserCatalogueRowE2ETest row
      }

-- | Consume the browser key before parsing the untrusted result, authenticate
-- and join every catalogue row to the published catalogue expectation, then
-- retain the exact row report even when explicit Failed/NotRun statuses make
-- the gate non-green.  The report's measurements are projections of the two
-- authenticated journals alone: the browser journal just refined and the
-- ProductScenario journal that produced the catalogue.  A failure to re-read the
-- latter keeps the ProductScenario report the parent already authenticated.
refineBrowserEvidenceAndMeasurements
  :: [Text]
  -> Maybe ProductScenarioCommandScope
  -> BrowserEvidenceCommandScope
  -> IO (LiveE2EScope.LiveE2ERefinementOutcome ReportMeasurements)
refineBrowserEvidenceAndMeasurements
  targets
  scenarioScope
  browserScope = do
    removeBrowserEvidenceResultKeyFileIfPresent (Just browserScope)
    prepared <- readIORef (browserEvidencePreparedEvidence browserScope)
    case prepared of
      Nothing ->
        pure
          ( LiveE2EScope.LiveE2ERefinementRejected
              "browser result refinement has no authenticated published expectation"
          )
      Just (expectation, authenticatedSource) -> do
        resultExists <- doesFileExist (browserEvidenceResultPath browserScope)
        let journalPath
              | resultExists = browserEvidenceResultPath browserScope
              | otherwise = browserEvidenceFallbackResultPath browserScope
        refined <-
          BrowserEvidenceJournal.readBrowserEvidenceJournal
            (browserEvidenceResultKey browserScope)
            journalPath
            expectation
        case refined of
          Left errors ->
            pure
              ( LiveE2EScope.LiveE2ERefinementRejected
                  ( "browser result journal refinement failed: "
                      <> Text.pack (show (NonEmpty.toList errors))
                  )
              )
          Right browserReport -> do
            reread <-
              LiveMeasurements.productRowsMeasurement
                targets
                (productScenarioRead <$> scenarioScope)
            pure
              ( LiveMeasurements.browserRefinementOutcome
                  ( ProductScenarioJournal.authenticatedProductScenarioReport
                      authenticatedSource
                  )
                  reread
                  browserReport
              )

-- | Only the integration acquisition process receives the signing capability.
-- The parent retains its in-memory key for the optional post-body read; the E2E
-- process and unrelated child stanzas never receive the key-file path.
productScenarioEnvironment
  :: Text
  -> Maybe ProductScenarioCommandScope
  -> [(Text, Text)]
productScenarioEnvironment target scenarioScope
  | target /= "jitml-integration" = []
  | otherwise =
      case scenarioScope of
        Nothing -> []
        Just scope ->
          [
            ( "JITML_PRODUCT_SCENARIO_JOURNAL_PATH"
            , Text.pack (productScenarioJournalPath scope)
            )
          , ("JITML_PRODUCT_SCENARIO_RUN_ID", productScenarioRunId scope)
          ,
            ( "JITML_PRODUCT_SCENARIO_JOURNAL_KEY_FILE"
            , Text.pack (productScenarioJournalKeyPath scope)
            )
          ,
            ( "JITML_PRODUCT_SCENARIO_EXECUTABLE"
            , Text.pack (productScenarioExecutablePath scope)
            )
          ,
            ( "JITML_PRODUCT_SCENARIO_EXECUTABLE_SHA256"
            , productScenarioExecutableSha256 scope
            )
          ]

-- | Carry test-only capabilities out of band from the rendered command.  An
-- override replaces an ambient value of the same name; every capability that
-- is not deliberately installed for this stanza is removed before launch.
-- In particular, unrelated stanzas cannot inherit either the command-owned
-- journal authority or a stale per-scenario invocation.
testInvocationEnvironment
  :: Maybe Substrate
  -> Text
  -> Maybe ProductScenarioCommandScope
  -> Bool
  -> Bool
  -> SubprocessEnv
testInvocationEnvironment = testInvocationEnvironmentWithDiscovery False

-- | Force listing only for the separate discovery subprocess; the user's
-- opaque Tasty options remain unchanged, even when they request listing too.
testDiscoveryEnvironment :: Maybe Substrate -> SubprocessEnv
testDiscoveryEnvironment substrate =
  testInvocationEnvironmentWithDiscovery True substrate "jitml-integration" Nothing False False

fullFilesystemMarkerEligible :: Maybe Substrate -> Text -> Bool -> Bool
fullFilesystemMarkerEligible substrate target unfiltered =
  substrate == Just LinuxCPU
    && target `elem` ["jitml-unit", "jitml-negative-controls"]
    && unfiltered

testInvocationEnvironmentWithDiscovery
  :: Bool
  -> Maybe Substrate
  -> Text
  -> Maybe ProductScenarioCommandScope
  -> Bool
  -> Bool
  -> SubprocessEnv
testInvocationEnvironmentWithDiscovery discovery substrateMaybe target scenarioScope inventoryIdentity filesystemIdentity =
  subprocessEnvOverrideAndRemove overrides removals
 where
  overrides =
    maybe
      []
      (\substrate -> [("JITML_SUBSTRATE", renderSubstrate substrate)])
      substrateMaybe
      <> productScenarioEnvironment target scenarioScope
      <> [("JITML_INVENTORY_TEST_IDENTITY", "1") | inventoryIdentity]
      <> [("JITML_FULL_FILESYSTEM_IDENTITY", "1") | filesystemIdentity]
      <> [("TASTY_LIST_TESTS", "true") | discovery]
  overriddenNames = fmap fst overrides
  removals =
    filter
      (`notElem` overriddenNames)
      ( "JITML_SUBSTRATE"
          : "JITML_INVENTORY_TEST_IDENTITY"
          : "JITML_FULL_FILESYSTEM_IDENTITY"
          : "TASTY_LIST_TESTS"
          : productScenarioEnvironmentVariableNames
            <> browserEvidenceEnvironmentVariableNames
      )

productScenarioEnvironmentVariableNames :: [Text]
productScenarioEnvironmentVariableNames =
  [ "JITML_PRODUCT_SCENARIO_JOURNAL_PATH"
  , "JITML_PRODUCT_SCENARIO_RUN_ID"
  , "JITML_PRODUCT_SCENARIO_JOURNAL_KEY_FILE"
  , "JITML_PRODUCT_SCENARIO_EXECUTABLE"
  , "JITML_PRODUCT_SCENARIO_EXECUTABLE_SHA256"
  , "JITML_PRODUCT_SCENARIO_INVOCATION"
  ]

browserEvidenceEnvironmentVariableNames :: [Text]
browserEvidenceEnvironmentVariableNames =
  [ "JITML_BROWSER_CATALOGUE_PATH"
  , "JITML_BROWSER_PUBLICATION_PATH"
  , "JITML_BROWSER_RESULT_PATH"
  , "JITML_BROWSER_RESULT_KEY_FILE"
  , "PLAYWRIGHT_TEST_RESULTS_DIR"
  ]

-- | The command-owned re-read of the authenticated cross-process ProductScenario
-- journal.  This is the only function that names the private scope's fields for
-- the report: whether and how its result becomes a report measurement is decided
-- in "JitML.Test.LiveMeasurements", which the unit tests exercise.
productScenarioRead
  :: ProductScenarioCommandScope
  -> LiveMeasurements.ProductScenarioRead
productScenarioRead scope =
  LiveMeasurements.refinedProductScenarioRead
    ( ProductScenarioJournal.readProductScenarioJournal
        (productScenarioJournalKey scope)
        (productScenarioJournalPath scope)
        (productScenarioCheckpointRoot scope)
        (productScenarioRunId scope)
        (productScenarioExecutablePath scope)
        (productScenarioExecutableSha256 scope)
        (productScenarioProjectionBatch scope)
    )

writeProductScenarioJournalKeyFile
  :: FilePath
  -> ProductScenarioAuthorization.ProductScenarioJournalKey
  -> IO ()
writeProductScenarioJournalKeyFile path key =
  bracket
    ( openFd
        path
        WriteOnly
        defaultFileFlags
          { creat = Just 0o600
          , exclusive = True
          , cloexec = True
          }
    )
    closeFd
    (`writeAll` encodedKey)
 where
  encodedKey =
    Text.unpack (ProductScenarioAuthorization.renderProductScenarioJournalKey key)

  writeAll _fileDescriptor [] = pure ()
  writeAll fileDescriptor remaining = do
    written <- fdWrite fileDescriptor remaining
    if written <= 0
      then ioError (userError "product scenario journal key file write made no progress")
      else writeAll fileDescriptor (drop (fromIntegral written) remaining)

writeBrowserEvidenceResultKeyFile
  :: FilePath
  -> BrowserEvidenceJournal.BrowserEvidenceJournalKey
  -> IO ()
writeBrowserEvidenceResultKeyFile path key =
  bracket
    ( openFd
        path
        WriteOnly
        defaultFileFlags
          { creat = Just 0o600
          , exclusive = True
          , cloexec = True
          }
    )
    closeFd
    (`writeAll` encodedKey)
 where
  encodedKey =
    Text.unpack (BrowserEvidenceJournal.renderBrowserEvidenceJournalKey key)

  writeAll _fileDescriptor [] = pure ()
  writeAll fileDescriptor remaining = do
    written <- fdWrite fileDescriptor remaining
    if written <= 0
      then ioError (userError "browser result journal key file write made no progress")
      else writeAll fileDescriptor (drop (fromIntegral written) remaining)

removeProductScenarioJournalKeyFileIfPresent
  :: Maybe ProductScenarioCommandScope
  -> IO ()
removeProductScenarioJournalKeyFileIfPresent Nothing = pure ()
removeProductScenarioJournalKeyFileIfPresent (Just scope) =
  removeProductScenarioJournalKeyFile (productScenarioJournalKeyPath scope)

removeProductScenarioJournalKeyFile :: FilePath -> IO ()
removeProductScenarioJournalKeyFile keyPath =
  catchIOError
    (removeFile keyPath)
    (\exception -> unless (isDoesNotExistError exception) (throwIO exception))

removeBrowserEvidenceResultKeyFileIfPresent
  :: Maybe BrowserEvidenceCommandScope
  -> IO ()
removeBrowserEvidenceResultKeyFileIfPresent Nothing = pure ()
removeBrowserEvidenceResultKeyFileIfPresent (Just scope) = do
  let keyPath = browserEvidenceResultKeyPath scope
  exists <- doesFileExist keyPath
  when exists (removeFile keyPath)

productScenarioFileSha256 :: FilePath -> IO Text
productScenarioFileSha256 path =
  productScenarioHexBytes . SHA256.hash <$> Data.ByteString.readFile path

productScenarioHexBytes :: Data.ByteString.ByteString -> Text
productScenarioHexBytes = Text.pack . concatMap byteHex . Data.ByteString.unpack
 where
  byteHex byte =
    let alphabet = "0123456789abcdef"
        value = fromIntegral byte
     in [ alphabet !! (value `div` 16)
        , alphabet !! (value `mod` 16)
        ]
