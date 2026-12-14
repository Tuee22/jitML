{-# LANGUAGE OverloadedStrings #-}

-- | Phase 288 - the journal-derived status registry.
--
-- Projection tests drive the pure model with fixtures so they never go red when
-- committed evidence goes stale. Exactly one test reads a committed lane journal
-- ("the committed linux-cuda journal admits ..."); the worktree-parity case reads
-- the phase documents and, through the production loader, the committed evidence,
-- because that is the guard rule N names as part of the standing gate.
module JournalDerivedStatus
  ( journalDerivedStatusTests
  , productPhaseStatusRegistryTests
  , closedVerdictFixture
  , refusedVerdictFixture
  , withCliWorker
  )
where

import Control.Exception (bracket)
import Control.Monad (forM_, replicateM, (>=>))
import Data.Aeson (Value (..), eitherDecodeStrict', encode)
import Data.Aeson.Key qualified as Key
import Data.Aeson.KeyMap qualified as KeyMap
import Data.Bifunctor qualified as Bifunctor
import Data.ByteString (ByteString)
import Data.ByteString qualified as ByteString
import Data.ByteString.Lazy qualified as LazyByteString
import Data.Either (isLeft, isRight)
import Data.IORef (atomicModifyIORef', modifyIORef', newIORef, readIORef)
import Data.List (nub, sort)
import Data.List qualified as List
import Data.List.NonEmpty (NonEmpty (..))
import Data.List.NonEmpty qualified as NonEmpty
import Data.Map.Strict qualified as Map
import Data.Maybe (fromMaybe, isJust, isNothing, mapMaybe)
import Data.Text (Text)
import Data.Text qualified as Text
import Data.Text.Encoding qualified as Text.Encoding
import Data.Text.IO qualified as Text.IO
import Data.Vector qualified as Vector
import GHC.Stats (GCDetails (..), RTSStats (..), getRTSStats, getRTSStatsEnabled)
import System.Directory
  ( canonicalizePath
  , copyFile
  , createDirectoryIfMissing
  , createFileLink
  , doesDirectoryExist
  , doesFileExist
  , getPermissions
  , listDirectory
  , removeFile
  , setOwnerExecutable
  , setPermissions
  )
import System.Environment (getExecutablePath, lookupEnv, setEnv, unsetEnv)
import System.Exit (ExitCode (..))
import System.FilePath (takeDirectory, takeFileName, (</>))
import System.IO.Temp (withSystemTempDirectory)
import System.Info qualified as SystemInfo
import System.Mem (performMajorGC)
import System.Posix.Files (fileMode, getFileStatus, intersectFileModes)
import Test.Tasty (TestTree, testGroup)
import Test.Tasty.HUnit (Assertion, assertBool, assertFailure, testCase, (@?=))
import Test.Tasty.QuickCheck qualified as QuickCheck

import JitML.App qualified as App
import JitML.Cache.Key qualified as Cache
import JitML.Docs.Check (DocsCheckEnvironment (..))
import JitML.Docs.Check qualified as DocsCheck
import JitML.Numerics.MlpOneDnn (mlpOneDnnHash)
import JitML.Plan.Plan (Validation (..))
import JitML.Product.LaneRegistration qualified as Registration
import JitML.Product.LaneRegistrationData qualified as RegistrationData
import JitML.Product.Matrix (ProductMatrixError (..))
import JitML.Product.Matrix qualified as Product
import JitML.Product.PhaseStatus qualified as PhaseStatus
import JitML.Product.PlanDoc qualified as PlanDoc
import JitML.Product.SourceDigest
  ( BootstrapStamp (..)
  , ConfigStamp (..)
  , PlanDocumentStamp (..)
  , ProjectDhallStamp (..)
  , RepositoryScanStamp (..)
  , SourceStamp (..)
  , computeBootstrapStampIn
  , computeConfigStampIn
  , computePlanClauseProducerStampIn
  , computePlanDocumentStampIn
  , computeProjectDhallStampIn
  , computeRepositoryScanStampIn
  , computeSourceStampIn
  , sourceDigestAlgorithm
  , sourceDigestDirectoryRoots
  , sourceDigestExtensions
  , sourceDigestFileRoots
  , sourceStampFromFiles
  )
import JitML.Product.StatusEvidence
  ( Basis (..)
  , ClosureVerdict
  , Derived (..)
  , EvidenceIndex (..)
  , EvidenceRef (..)
  , Obligation (..)
  , Phase278Context (..)
  , PhaseEntry (..)
  , Refusal (..)
  , Scope (..)
  , SprintEntry (..)
  , SprintProjection (..)
  , SprintStatus (..)
  , StatusCounts (..)
  , StatusReport
  , TranscriptEvidence (..)
  , Unmet (..)
  , WorkState (..)
  , reportProjections
  , reportVerdict
  )
import JitML.Product.StatusEvidence qualified as Evidence
import JitML.Product.StatusLoader qualified as Loader
import JitML.Product.ValidationRecord
  ( FailedEvidence (..)
  , RecordEvidence (..)
  , ValidationGate (..)
  , ValidationRecordError (..)
  )
import JitML.Product.ValidationRecord qualified as Record
import JitML.Sub.Outcome
  ( ObservedProcessFailure (..)
  , ProcessAttemptFailure (..)
  , ProcessDuration (..)
  , ProcessOutcome (..)
  , ProcessTranscript (..)
  , mkProcessFailure
  , processFailureExitCode
  , processFailureStderr
  , processFailureStdout
  )
import JitML.Sub.Render (renderSubprocess)
import JitML.Sub.Stream (runStreaming, subprocessEnvOverrideAndRemove)
import JitML.Sub.Subprocess (Subprocess (..), subprocess, underNice)
import JitML.Substrate (Substrate (..), allSubstrates, renderSubstrate)
import JitML.Test.Command qualified as TestCommand
import JitML.Test.NegativeControls (pendingProductionControls)
import JitML.Test.ProductAggregation
  ( ProductAggregationError (..)
  , ProductLaneInput (..)
  )
import JitML.Test.ProductAggregation qualified as Aggregate
import JitML.Test.ProductLaneJournal qualified as Lane
import JitML.Test.RegisteredLaneEvidence qualified as Registered
import JitML.Test.Report qualified as Report
import JitML.Test.ValidationEvidence qualified as ValidationEvidence

-- ---------------------------------------------------------------------------
-- Fixtures
-- ---------------------------------------------------------------------------

zeroDigest :: Text
zeroDigest = Text.replicate 64 "0"

digestOf :: Char -> Text
digestOf = Text.replicate 64 . Text.singleton

fixtureStamp :: SourceStamp
fixtureStamp = SourceStamp {stampAlgorithm = sourceDigestAlgorithm, stampSha256 = digestOf 'a'}

otherStamp :: SourceStamp
otherStamp = SourceStamp {stampAlgorithm = sourceDigestAlgorithm, stampSha256 = digestOf 'b'}

dropFirst :: [a] -> [a]
dropFirst [] = []
dropFirst (_ : rest) = rest

proven :: Text -> Derived
proven subject = Proven (EvidenceRef {evidenceSubject = subject, evidenceDigest = Just (digestOf 'c')} :| [])

unproven :: Unmet -> Derived
unproven reason = Unproven (reason :| [])

-- | A one-sprint phase whose sprint id is @<number>.1@.
phaseOf :: Int -> Evidence.Closure -> PhaseEntry
phaseOf number closure =
  PhaseEntry
    { entryPhaseNumber = number
    , entryPhaseTitle = "Fixture " <> tshow number
    , entryPhaseDocument = "DEVELOPMENT_PLAN/phase-" <> show number <> "-fixture.md"
    , entrySprints =
        [ SprintEntry
            { entrySprintId = tshow number <> ".1"
            , entrySprintTitle = "Fixture " <> tshow number
            , entryClosure = closure
            }
        ]
    }

legacyOf :: Int -> PhaseEntry
legacyOf number = phaseOf number (Evidence.legacyAttested "Closure Evidence")

evidencedOf :: Int -> WorkState -> [Text] -> NonEmpty Obligation -> PhaseEntry
evidencedOf number work upstream obligations =
  phaseOf number (Evidence.evidencedSprint work upstream obligations)

tshow :: (Show a) => a -> Text
tshow = Text.pack . show

statusOf :: StatusReport -> Text -> Maybe SprintStatus
statusOf report sprint =
  projectionStatus <$> List.find ((== sprint) . projectionSprint) (reportProjections report)

reasonsOf :: StatusReport -> Text -> [Unmet]
reasonsOf report sprint =
  maybe
    []
    (fmap refusalReason . Evidence.projectionOpen)
    (List.find ((== sprint) . projectionSprint) (reportProjections report))

statuses :: StatusReport -> [(Text, SprintStatus)]
statuses report = [(projectionSprint p, projectionStatus p) | p <- reportProjections report]

project :: [PhaseEntry] -> EvidenceIndex -> StatusReport
project phases = Evidence.projectStatusReport phases []

-- | Every laned, aggregate, transcript, ledger, and pending-control fact proven
-- and fresh: the index under which the real catalogue closes.
allProvenIndex :: EvidenceIndex
allProvenIndex =
  Evidence.emptyEvidenceIndex
    { indexLanes = Map.fromList [(lane, proven ("lane " <> renderSubstrate lane)) | lane <- allSubstrates]
    , indexAggregate = Just (proven "aggregate")
    , indexTranscripts =
        Map.fromList
          [ ((gate, lane), TranscriptEvidence (proven "transcript") (Just fixtureStamp))
          | gate <- Record.allValidationGates
          , lane <- allSubstrates
          ]
    , indexCurrentSource = Right fixtureStamp
    , indexPendingControls = Just []
    , indexLedger = Just (proven "ledger")
    , indexBootstrapTranscripts = Map.empty
    , indexNumericalTranscripts = Map.empty
    , indexPhase278Contexts =
        Map.fromList [(context, proven "observed Phase 278 context") | context <- [minBound .. maxBound]]
    }

-- | The evidence committed today, as fixtures: only the CUDA lane journal is
-- valid, the CPU and Apple journals and the aggregate are stale, no transcript
-- exists, and the ledger still has rows. The pending-control list is the real one.
todayIndex :: EvidenceIndex
todayIndex =
  Evidence.emptyEvidenceIndex
    { indexLanes =
        Map.fromList
          [ (LinuxCPU, unproven (Stale "PPO/key-door-grid contract_sha256" (digestOf '1') (digestOf '2')))
          , (LinuxCUDA, proven "cuda journal")
          , (AppleSilicon, unproven (Stale "PPO/key-door-grid contract_sha256" (digestOf '1') (digestOf '2')))
          ]
    , indexAggregate = Just (unproven (Stale "retained aggregate" (digestOf '3') (digestOf '4')))
    , indexCurrentSource = Right fixtureStamp
    , indexPendingControls = Just pendingProductionControls
    , indexLedger = Just (unproven (Incomplete "13 rows remain in Pending Removal"))
    }

-- | The real catalogue after every 'ExternalContext' obligation has been
-- deleted, which is the only way to clear one. The remaining obligations are all
-- machine-observable, so a fully proven index can close it.
withoutExternalObligations :: [PhaseEntry] -> [PhaseEntry]
withoutExternalObligations = fmap stripPhase
 where
  stripPhase phase = phase {entrySprints = fmap stripSprint (entrySprints phase)}
  stripSprint entry =
    case entryClosure entry of
      Evidence.Evidenced work upstream obligations
        | Just kept <- NonEmpty.nonEmpty (filter (not . isExternal) (NonEmpty.toList obligations)) ->
            entry {entryClosure = Evidence.Evidenced work upstream kept}
      _ -> entry
  isExternal (ExternalContext _) = True
  isExternal _ = False

-- | The projection of the external-free real catalogue over an index.
projectClosable :: EvidenceIndex -> StatusReport
projectClosable =
  Evidence.projectStatusReport
    (withoutExternalObligations PhaseStatus.historicalStatusCatalogue)
    PhaseStatus.productStandingObligations

-- | A closed verdict, obtained the only way one can be: a projection with nothing
-- owed. The verdict type has no public constructor, so no fixture can write one down.
closedVerdictFixture :: ClosureVerdict
closedVerdictFixture =
  reportVerdict (Evidence.projectStatusReport [] [] Evidence.emptyEvidenceIndex)

-- | A refused verdict: the standing ledger obligation with rows remaining.
refusedVerdictFixture :: ClosureVerdict
refusedVerdictFixture =
  reportVerdict
    ( Evidence.projectStatusReport
        []
        [LedgerClear]
        Evidence.emptyEvidenceIndex
          { indexLedger = Just (unproven (Incomplete "13 rows remain in Pending Removal"))
          }
    )

-- | The verdict of a one-sprint catalogue whose only obligation is @obligation@,
-- observed against @index@.
verdictFor :: Obligation -> EvidenceIndex -> ClosureVerdict
verdictFor obligation index =
  reportVerdict (project [evidencedOf 901 NotStarted [] (obligation :| [])] index)

-- | The refusals a one-obligation sprint carries, with the scope stripped.
refusalReasons :: ClosureVerdict -> [Unmet]
refusalReasons = fmap refusalReason . refusalsOf

-- | Every refusal of a verdict, none when it is closed.
refusalsOf :: ClosureVerdict -> [Refusal]
refusalsOf = either NonEmpty.toList (const []) . Evidence.closureOutcome

-- | Whether a verdict refuses closure.
isRefusedVerdict :: ClosureVerdict -> Bool
isRefusedVerdict = either (const True) (const False) . Evidence.closureOutcome

-- ---------------------------------------------------------------------------
-- The status relation
-- ---------------------------------------------------------------------------

-- | Six sprints that exercise every branch of the relation:
--
-- * 901 legacy;
-- * 902 started, depends on 901 and needs a lane journal and the aggregate;
-- * 903 not started, depends on 902 and needs an external prerequisite;
-- * 904 not started, no dependency, needs a lane journal (Planned when unmet);
-- * 905 not started, needs only an external prerequisite (Blocked when open);
-- * 906 started, needs an external prerequisite and a lane journal.
relationCatalogue :: [PhaseEntry]
relationCatalogue =
  [ legacyOf 901
  , evidencedOf 902 Started ["901.1"] (LaneJournal LinuxCPU :| [Aggregate])
  , evidencedOf 903 NotStarted ["902.1"] (ExternalContext "hardware" :| [])
  , evidencedOf 904 NotStarted [] (LaneJournal LinuxCUDA :| [])
  , evidencedOf 905 NotStarted [] (ExternalContext "other host" :| [])
  , evidencedOf 906 Started [] (ExternalContext "device" :| [LaneJournal LinuxCPU])
  ]

relationIndexProven :: EvidenceIndex
relationIndexProven =
  Evidence.emptyEvidenceIndex
    { indexLanes = Map.fromList [(lane, proven "lane") | lane <- allSubstrates]
    , indexAggregate = Just (proven "aggregate")
    }

statusRelationTests :: TestTree
statusRelationTests =
  testGroup
    "status relation"
    [ testCase "with no evidence a legacy sprint is Done and every evidenced sprint is unproven" $
        statuses (project relationCatalogue Evidence.emptyEvidenceIndex)
          @?= [ ("901.1", Done)
              , ("902.1", Active)
              , ("903.1", Blocked)
              , ("904.1", Planned)
              , ("905.1", Blocked)
              , ("906.1", Active)
              ]
    , testCase "proven obligations make a sprint Done and unblock its dependents" $ do
        let report = project relationCatalogue relationIndexProven
        statuses report
          @?= [ ("901.1", Done)
              , ("902.1", Done)
              , ("903.1", Blocked)
              , ("904.1", Done)
              , ("905.1", Blocked)
              , ("906.1", Active)
              ]
    , testCase "an open external obligation blocks a sprint that has not started" $ do
        let report = project relationCatalogue relationIndexProven
        statusOf report "905.1" @?= Just Blocked
        assertBool
          "905.1 carries an external refusal and no upstream one"
          (any isExternal (reasonsOf report "905.1") && not (any isAwaiting (reasonsOf report "905.1")))
    , testCase "an open external obligation leaves a started sprint Active, listed as remaining work" $ do
        let report = project relationCatalogue relationIndexProven
        statusOf report "906.1" @?= Just Active
        assertBool "906.1 still lists its external prerequisite" (any isExternal (reasonsOf report "906.1"))
    , testCase "an unproven upstream sprint blocks a dependent whatever it declares" $ do
        let started =
              [ legacyOf 901
              , evidencedOf 902 NotStarted [] (LaneJournal LinuxCPU :| [])
              , evidencedOf 903 Started ["902.1"] (LaneJournal LinuxCUDA :| [])
              ]
            report = project started relationIndexProven {indexLanes = Map.fromList [(LinuxCUDA, proven "lane")]}
        statusOf report "902.1" @?= Just Planned
        statusOf report "903.1" @?= Just Blocked
        assertBool "903.1 awaits 902.1" (AwaitsSprint "902.1" `elem` reasonsOf report "903.1")
    , testCase "declaring a sprint Started never makes it Done" $ do
        let catalogue =
              [ evidencedOf 902 Started [] (ExternalContext "hardware" :| [LaneJournal LinuxCPU])
              ]
            report = project catalogue Evidence.emptyEvidenceIndex
        statusOf report "902.1" @?= Just Active
        -- Even with every observable obligation proven, the external one keeps
        -- the sprint from Done: the declaration is not proof.
        statusOf (project catalogue relationIndexProven) "902.1" @?= Just Active
    , testCase "the projection does not depend on the order the catalogue is written in" $
        project (reverse relationCatalogue) Evidence.emptyEvidenceIndex
          @?= project relationCatalogue Evidence.emptyEvidenceIndex
    , testCase "the open chain and tally are derived from the projection, not written down" $ do
        let report = project relationCatalogue Evidence.emptyEvidenceIndex
        Evidence.openChain report @?= ["902.1", "903.1", "904.1", "905.1", "906.1"]
        Evidence.statusCounts report
          @?= StatusCounts {countDone = 1, countActive = 2, countPlanned = 1, countBlocked = 2}
        Evidence.renderStatusCounts (Evidence.statusCounts report)
          @?= "1 Done / 2 Active / 1 Planned / 2 Blocked"
    , testCase "an evidenced sprint with only an external obligation is never Done" $ do
        let catalogue = [evidencedOf 902 Started [] (ExternalContext "hardware" :| [])]
        statusOf (project catalogue allProvenIndex) "902.1" @?= Just Active
    , QuickCheck.testProperty "the relation invariants hold for arbitrary chains and evidence" $
        QuickCheck.forAll relationScenario $ \(catalogue, index) ->
          let report = project catalogue index
           in QuickCheck.conjoin
                [ QuickCheck.counterexample ("Done iff no open refusal: " <> show report) $
                    and
                      [ (projectionStatus p == Done) == null (Evidence.projectionOpen p)
                      | p <- reportProjections report
                      ]
                , QuickCheck.counterexample "Active and Planned are unproven and never awaiting" $
                    and
                      [ not (null (Evidence.projectionOpen p))
                          && not (any (isAwaiting . refusalReason) (Evidence.projectionOpen p))
                      | p <- reportProjections report
                      , projectionStatus p `elem` [Active, Planned]
                      ]
                , QuickCheck.counterexample "Blocked has an upstream or a not-started external cause" $
                    and
                      [ any (isAwaiting . refusalReason) open
                          || (any (isExternal . refusalReason) open && notStarted catalogue (projectionSprint p))
                      | p <- reportProjections report
                      , projectionStatus p == Blocked
                      , let open = Evidence.projectionOpen p
                      ]
                , QuickCheck.counterexample "a Done sprint has only Done upstream sprints" $
                    and
                      [ all (\upstream -> statusOf report upstream == Just Done) (upstreamOf catalogue (projectionSprint p))
                      | p <- reportProjections report
                      , projectionStatus p == Done
                      ]
                , QuickCheck.counterexample "legacy sprints are Done whatever the evidence is" $
                    and
                      [ projectionStatus p == Done
                      | p <- reportProjections report
                      , isLegacy (projectionBasis p)
                      ]
                , QuickCheck.counterexample "projection ignores catalogue order" $
                    project (reverse catalogue) index == report
                ]
    , QuickCheck.testProperty "unproven obligations never yield Done, whatever work state is declared" $
        QuickCheck.forAll (QuickCheck.elements [NotStarted, Started]) $ \work ->
          statusOf
            (project [evidencedOf 902 work [] (LaneJournal LinuxCPU :| [Aggregate])] Evidence.emptyEvidenceIndex)
            "902.1"
            /= Just Done
    ]
 where
  isExternal (External _) = True
  isExternal _ = False
  isAwaiting (AwaitsSprint _) = True
  isAwaiting _ = False
  isLegacy (BasisLegacy _) = True
  isLegacy _ = False
  notStarted catalogue sprint =
    or
      [ work == NotStarted
      | phase <- catalogue
      , entry <- entrySprints phase
      , entrySprintId entry == sprint
      , Evidence.Evidenced work _ _ <- [entryClosure entry]
      ]
  upstreamOf catalogue sprint =
    concat
      [ upstream
      | phase <- catalogue
      , entry <- entrySprints phase
      , entrySprintId entry == sprint
      , Evidence.Evidenced _ upstream _ <- [entryClosure entry]
      ]

-- | A random chain of up to six one-sprint phases and a random evidence index.
relationScenario :: QuickCheck.Gen ([PhaseEntry], EvidenceIndex)
relationScenario = do
  count <- QuickCheck.choose (1, 6)
  phases <- traverse phaseAt [0 .. count - 1]
  index <- randomIndex
  pure (phases, index)
 where
  phaseAt offset = do
    let number = 910 + offset
    legacy <- QuickCheck.frequency [(1, pure True), (4, pure False)]
    if legacy
      then pure (legacyOf number)
      else do
        work <- QuickCheck.elements [NotStarted, Started]
        upstream <-
          QuickCheck.sublistOf [tshow (910 + earlier) <> ".1" | earlier <- [0 .. offset - 1]]
        first <- randomObligation number
        rest <- QuickCheck.listOf (randomObligation number)
        pure (evidencedOf number work upstream (first :| take 2 rest))
  randomObligation number =
    QuickCheck.elements
      [ LaneJournal LinuxCPU
      , LaneJournal LinuxCUDA
      , Aggregate
      , NoPendingControls number
      , ExternalContext "hardware"
      , GateTranscript JitmlUnit LinuxCPU
      ]
  randomIndex = do
    lanes <- traverse (\lane -> (,) lane <$> randomDerived) allSubstrates
    aggregate <- randomDerived
    pending <-
      QuickCheck.sublistOf
        [entry | n <- [910 .. 915 :: Int], let entry = "Phase " <> tshow n <> ": pending"]
    transcript <- randomDerived
    pure
      Evidence.emptyEvidenceIndex
        { indexLanes = Map.fromList lanes
        , indexAggregate = Just aggregate
        , indexPendingControls = Just pending
        , indexTranscripts =
            Map.fromList [((JitmlUnit, LinuxCPU), TranscriptEvidence transcript Nothing)]
        }
  randomDerived =
    QuickCheck.elements
      [ proven "evidence"
      , unproven (Missing "file")
      , unproven (Stale "subject" (digestOf '1') (digestOf '2'))
      , unproven (Mismatched "detail")
      , unproven (FailedRun "detail")
      , unproven (Incomplete "detail")
      ]

-- ---------------------------------------------------------------------------
-- Each Unmet reason, produced by the code that produces it, refuses closure
-- ---------------------------------------------------------------------------

mkRecord
  :: ValidationGate
  -> Substrate
  -> Text
  -> SourceStamp
  -> RecordEvidence
  -> Record.ValidationRecord
mkRecord gate substrate command stamp evidence =
  case Record.mkValidationRecord gate substrate command (digestOf 'e') stamp evidence of
    Left err -> error ("fixture record rejected: " <> show err)
    Right record -> record

passedEvidence :: RecordEvidence
passedEvidence = EvidencePassed (digestOf '5') (digestOf '6')

standingCommand :: ValidationGate -> Substrate -> Text
standingCommand gate substrate =
  "/root/.ghcup/bin/cabal " <> Loader.standingCommandTail gate substrate

-- | The judgement of an admitted record for @(gate, substrate)@.
judgedAdmitted
  :: ValidationGate
  -> Substrate
  -> Record.ValidationRecord
  -> TranscriptEvidence
judgedAdmitted gate substrate record =
  Loader.judgeTranscriptFile
    gate
    substrate
    "DEVELOPMENT_PLAN/attestations/validation/fixture.json"
    (Loader.TranscriptAdmitted (digestOf 'd') record)

transcriptIndex :: ValidationGate -> Substrate -> TranscriptEvidence -> EvidenceIndex
transcriptIndex gate substrate evidence =
  Evidence.emptyEvidenceIndex
    { indexTranscripts = Map.singleton (gate, substrate) evidence
    , indexCurrentSource = Right fixtureStamp
    }

goodRecord :: Record.ValidationRecord
goodRecord =
  mkRecord JitmlUnit LinuxCPU (standingCommand JitmlUnit LinuxCPU) fixtureStamp passedEvidence

-- | The judgement of a passing end-to-end record that recorded @command@.
judgedE2e :: Text -> TranscriptEvidence
judgedE2e command =
  judgedAdmitted JitmlE2e LinuxCPU (mkRecord JitmlE2e LinuxCPU command fixtureStamp passedEvidence)

unmetConstructorTests :: TestTree
unmetConstructorTests =
  testGroup
    "every Unmet reason refuses closure claims"
    [ reasonCase
        "Missing: no committed transcript"
        (GateTranscript JitmlUnit LinuxCPU)
        Evidence.emptyEvidenceIndex
        (\case Missing _ -> True; _ -> False)
        (Just (transcriptIndex JitmlUnit LinuxCPU (judgedAdmitted JitmlUnit LinuxCPU goodRecord)))
    , reasonCase
        "Stale: a standing transcript recorded for another source tree"
        (StandingGate JitmlUnit LinuxCPU)
        ( transcriptIndex
            JitmlUnit
            LinuxCPU
            (judgedAdmitted JitmlUnit LinuxCPU goodRecord) {transcriptSource = Just otherStamp}
        )
        (\case Stale {} -> True; _ -> False)
        (Just (transcriptIndex JitmlUnit LinuxCPU (judgedAdmitted JitmlUnit LinuxCPU goodRecord)))
    , reasonCase
        "Mismatched: a transcript of a focused run is not the standing gate"
        (GateTranscript JitmlUnit LinuxCPU)
        ( transcriptIndex
            JitmlUnit
            LinuxCPU
            ( judgedAdmitted
                JitmlUnit
                LinuxCPU
                ( mkRecord
                    JitmlUnit
                    LinuxCPU
                    "/root/.ghcup/bin/cabal test jitml-unit --test-options '-p Journal'"
                    fixtureStamp
                    passedEvidence
                )
            )
        )
        (\case Mismatched _ -> True; _ -> False)
        (Just (transcriptIndex JitmlUnit LinuxCPU (judgedAdmitted JitmlUnit LinuxCPU goodRecord)))
    , reasonCase
        "FailedRun: a transcript that records a failing run"
        (GateTranscript JitmlUnit LinuxCPU)
        ( transcriptIndex
            JitmlUnit
            LinuxCPU
            ( judgedAdmitted
                JitmlUnit
                LinuxCPU
                ( mkRecord
                    JitmlUnit
                    LinuxCPU
                    (standingCommand JitmlUnit LinuxCPU)
                    fixtureStamp
                    ( EvidenceFailed
                        FailedEvidence
                          { failedExitCode = Just 1
                          , failedStdout = Just "1 out of 900 tests failed\n"
                          , failedStderr = Just ""
                          , failedException = Nothing
                          }
                    )
                )
            )
        )
        (\case FailedRun _ -> True; _ -> False)
        (Just (transcriptIndex JitmlUnit LinuxCPU (judgedAdmitted JitmlUnit LinuxCPU goodRecord)))
    , reasonCase
        "Incomplete: a transcript of a gate that never ran"
        (GateTranscript JitmlUnit LinuxCPU)
        ( transcriptIndex
            JitmlUnit
            LinuxCPU
            ( judgedAdmitted
                JitmlUnit
                LinuxCPU
                ( mkRecord
                    JitmlUnit
                    LinuxCPU
                    (standingCommand JitmlUnit LinuxCPU)
                    fixtureStamp
                    (EvidenceNotRun "jitml-unit" "an earlier stanza failed")
                )
            )
        )
        (\case Incomplete _ -> True; _ -> False)
        (Just (transcriptIndex JitmlUnit LinuxCPU (judgedAdmitted JitmlUnit LinuxCPU goodRecord)))
    , reasonCase
        "Incomplete: a production control is still pending for the phase"
        (NoPendingControls 901)
        Evidence.emptyEvidenceIndex {indexPendingControls = Just ["Phase 901: invalid fixtures"]}
        (\case Incomplete _ -> True; _ -> False)
        (Just Evidence.emptyEvidenceIndex {indexPendingControls = Just ["Phase 902: someone else's"]})
    , reasonCase
        "External: a prerequisite outside the repository is open"
        (ExternalContext "Apple Silicon execution context")
        Evidence.emptyEvidenceIndex
        (\case External _ -> True; _ -> False)
        Nothing
    , testCase "AwaitsSprint: an unproven upstream sprint refuses closure and blocks its dependent" $ do
        let catalogue =
              [ evidencedOf 901 NotStarted [] (ExternalContext "hardware" :| [])
              , evidencedOf 902 NotStarted ["901.1"] (LaneJournal LinuxCUDA :| [])
              ]
            report =
              project catalogue Evidence.emptyEvidenceIndex {indexLanes = Map.singleton LinuxCUDA (proven "lane")}
        statusOf report "902.1" @?= Just Blocked
        assertBool
          "the verdict names the awaited sprint"
          (AwaitsSprint "901.1" `elem` refusalReasons (reportVerdict report))
        assertClaimRefused (reportVerdict report)
    ]
 where
  reasonCase name obligation index matches positive =
    testCase name $ do
      case Evidence.observeObligation index obligation of
        Proven _ -> assertFailure "the obligation was proven, so the fixture proves nothing"
        Unproven reasons ->
          assertBool
            ("the first reason has the expected constructor: " <> show reasons)
            (matches (NonEmpty.head reasons))
      let verdict = verdictFor obligation index
      assertBool
        "the verdict carries a refusal with that constructor"
        (any matches (refusalReasons verdict))
      assertClaimRefused verdict
      -- The positive control shows the refusal is caused by the evidence, not by
      -- the shape of the fixture: with the evidence in order the same claim passes.
      forM_ positive $ \provenIndex -> do
        case Evidence.observeObligation provenIndex obligation of
          Proven _ -> pure ()
          Unproven reasons -> assertFailure ("the positive control is still unproven: " <> show reasons)
        Evidence.closureOutcome (verdictFor obligation provenIndex) @?= Right []
        DocsCheck.checkDocumentClosureClaimsText
          (verdictFor obligation provenIndex)
          "doc.md"
          productionReadyClaim
          @?= []

-- | Freshness of a standing transcript, judged by the model and not by the loader.
standingFreshnessTests :: TestTree
standingFreshnessTests =
  testGroup
    "standing gate freshness"
    [ testCase "a transcript recorded for the current tree is proven" $
        case Evidence.observeObligation
          (transcriptIndex JitmlUnit LinuxCPU (judgedAdmitted JitmlUnit LinuxCPU goodRecord))
          (StandingGate JitmlUnit LinuxCPU) of
          Proven _ -> pure ()
          Unproven reasons -> assertFailure (show reasons)
    , testCase "staleness names what the current tree requires and what the record carries" $
        Evidence.observeObligation
          ( transcriptIndex
              JitmlUnit
              LinuxCPU
              (judgedAdmitted JitmlUnit LinuxCPU goodRecord) {transcriptSource = Just otherStamp}
          )
          (StandingGate JitmlUnit LinuxCPU)
          @?= unproven (Stale "source tree" (stampSha256 fixtureStamp) (stampSha256 otherStamp))
    , testCase "a record made under another digest algorithm is never compared, it is mismatched" $
        case Evidence.observeObligation
          ( transcriptIndex
              JitmlUnit
              LinuxCPU
              (judgedAdmitted JitmlUnit LinuxCPU goodRecord)
                { transcriptSource = Just fixtureStamp {stampAlgorithm = 2}
                }
          )
          (StandingGate JitmlUnit LinuxCPU) of
          Unproven (Mismatched detail :| []) ->
            assertBool "names the algorithms" ("algorithm 2" `Text.isInfixOf` detail)
          other -> assertFailure ("expected Mismatched, got " <> show other)
    , testCase "an unavailable current digest or a stampless record cannot prove freshness" $ do
        let index = transcriptIndex JitmlUnit LinuxCPU (judgedAdmitted JitmlUnit LinuxCPU goodRecord)
        case Evidence.observeObligation
          index {indexCurrentSource = Left "no code roots"}
          (StandingGate JitmlUnit LinuxCPU) of
          Unproven (Mismatched detail :| []) ->
            assertBool "says why" ("no code roots" `Text.isInfixOf` detail)
          other -> assertFailure ("expected Mismatched, got " <> show other)
        case Evidence.observeObligation
          ( transcriptIndex
              JitmlUnit
              LinuxCPU
              (judgedAdmitted JitmlUnit LinuxCPU goodRecord) {transcriptSource = Nothing}
          )
          (StandingGate JitmlUnit LinuxCPU) of
          Unproven (Mismatched _ :| []) -> pure ()
          other -> assertFailure ("expected Mismatched, got " <> show other)
    , testCase "an unproven judgement passes through unchanged whatever the source says" $ do
        let failedRecord =
              mkRecord
                JitmlUnit
                LinuxCPU
                (standingCommand JitmlUnit LinuxCPU)
                otherStamp
                (EvidenceNotRun "jitml-unit" "blocked")
            index = transcriptIndex JitmlUnit LinuxCPU (judgedAdmitted JitmlUnit LinuxCPU failedRecord)
        Evidence.observeObligation index (StandingGate JitmlUnit LinuxCPU)
          @?= Evidence.observeObligation index (GateTranscript JitmlUnit LinuxCPU)
    , testCase "a historical transcript is not compared with the tree, however old it is" $
        Evidence.observeObligation
          ( (transcriptIndex JitmlUnit LinuxCPU (judgedAdmitted JitmlUnit LinuxCPU goodRecord))
              { indexCurrentSource = Right otherStamp
              }
          )
          (GateTranscript JitmlUnit LinuxCPU)
          @?= proven "DEVELOPMENT_PLAN/attestations/validation/fixture.json"
          `orDigest` digestOf 'd'
    ]
 where
  -- The judgement carries the file digest as its pointer.
  orDigest _ digest =
    Proven
      ( EvidenceRef
          { evidenceSubject = "DEVELOPMENT_PLAN/attestations/validation/fixture.json"
          , evidenceDigest = Just digest
          }
          :| []
      )

productionReadyClaim :: Text
productionReadyClaim = "This product is production ready."

-- | A closure claim is rejected under the verdict, with the tell-tale key and a
-- reason that names the verdict and the catalogue's phase range.
assertClaimRefused :: ClosureVerdict -> Assertion
assertClaimRefused verdict =
  case DocsCheck.checkDocumentClosureClaimsText verdict "doc.md" productionReadyClaim of
    [drift] -> do
      DocsCheck.driftKey drift @?= "closure-claim.production-ready"
      assertBool
        ("the drift reason names the verdict: " <> Text.unpack (DocsCheck.driftReason drift))
        ( "closure is refused" `Text.isInfixOf` DocsCheck.driftReason drift
            && "Phases 290-338" `Text.isInfixOf` DocsCheck.driftReason drift
        )
    other -> assertFailure ("expected exactly one closure-claim drift, got " <> show other)

closureGuardTests :: TestTree
closureGuardTests =
  testGroup
    "closure guard"
    [ testCase "with no evidence the real catalogue refuses closure and rejects a Done-sounding claim" $ do
        let report = PhaseStatus.projectHistoricalStatus Evidence.emptyEvidenceIndex
        assertBool "closure is refused" (isRefusedVerdict (reportVerdict report))
        let claim = "The no-caveat product complete status is current."
            drifts = DocsCheck.checkDocumentClosureClaimsText (reportVerdict report) "docs.md" claim
        fmap DocsCheck.driftKey drifts @?= ["closure-claim.no-caveat-product-complete"]
    , testCase "an external obligation keeps the real catalogue open however much else is proven" $ do
        let report = PhaseStatus.projectHistoricalStatus allProvenIndex
        Evidence.statusCounts report
          @?= StatusCounts {countDone = 63, countActive = 1, countPlanned = 0, countBlocked = 6}
        assertBool "closure is refused" (isRefusedVerdict (reportVerdict report))
        assertBool
          "every remaining refusal is an external prerequisite or a sprint awaiting one"
          ( all
              (\refusal -> isExternalReason (refusalReason refusal) || isAwaitingReason (refusalReason refusal))
              (refusalsOf (reportVerdict report))
          )
    , testCase
        "once its external obligations are deleted and the rest is proven the catalogue closes and discloses its legacy sprints"
        $ do
          let report = projectClosable allProvenIndex
          Evidence.statusCounts report
            @?= StatusCounts {countDone = 70, countActive = 0, countPlanned = 0, countBlocked = 0}
          Evidence.closureOutcome (reportVerdict report) @?= Right (Evidence.reportLegacy report)
          length (Evidence.reportLegacy report) @?= 62
          DocsCheck.checkDocumentClosureClaimsText (reportVerdict report) "docs.md" productionReadyClaim
            @?= []
          assertBool
            "the registry view reports every product phase Done"
            (PhaseStatus.productPhasesDone (PhaseStatus.historicalPhaseStatuses report))
    , testCase "one stale standing transcript is enough to refuse an otherwise closed catalogue" $ do
        let stale =
              allProvenIndex
                { indexTranscripts =
                    Map.insert
                      (JitmlUnit, LinuxCPU)
                      (TranscriptEvidence (proven "transcript") (Just otherStamp))
                      (indexTranscripts allProvenIndex)
                }
            report = projectClosable stale
        assertBool "closure is refused" (isRefusedVerdict (reportVerdict report))
        assertBool
          "the refusal is a standing one and stale"
          ( any
              (\refusal -> refusalScope refusal == StandingScope && isStale (refusalReason refusal))
              (refusalsOf (reportVerdict report))
          )
        -- Every sprint is still Done: staleness of a standing gate does not
        -- demote a sprint, only the closure claim.
        Evidence.statusCounts report
          @?= StatusCounts {countDone = 70, countActive = 0, countPlanned = 0, countBlocked = 0}
    , testCase "a non-empty Pending Removal ledger refuses an otherwise closed catalogue" $ do
        let report =
              projectClosable
                allProvenIndex {indexLedger = Just (unproven (Incomplete "1 row remains"))}
        assertBool "closure is refused" (isRefusedVerdict (reportVerdict report))
        assertBool
          "the refusal names the ledger"
          (any ((== LedgerClear) . refusalObligation) (refusalsOf (reportVerdict report)))
    , testCase "closure-claim scan exempts historical and prohibition blocks even when refused" $ do
        let historical =
              Text.unlines
                [ "Historical 2026-06-30 evidence:"
                , "The no-caveat product complete record is retained as history."
                ]
            prohibition =
              "No future closure may claim \"all phases done\" until evidence is current."
        DocsCheck.checkDocumentClosureClaimsText refusedVerdictFixture "docs.md" historical @?= []
        DocsCheck.checkDocumentClosureClaimsText refusedVerdictFixture "docs.md" prohibition @?= []
    , testCase "the verdict and report constructors are private to the projection module" $ do
        source <- Text.IO.readFile "src/JitML/Product/StatusEvidence.hs"
        -- The export list runs from the module header to its `where`. A closed
        -- verdict is evidence that every obligation was observed proven, so no caller
        -- may be able to write one down.
        let exportList =
              Text.unlines
                ( takeWhile
                    (/= "where")
                    (dropWhile (not . ("module JitML.Product.StatusEvidence" `Text.isPrefixOf`)) (Text.lines source))
                )
        assertBool "the export list was found" ("closureOutcome" `Text.isInfixOf` exportList)
        forM_ ["ClosureVerdict (", "StatusReport (", "Closed", "Refused"] $ \exposed ->
          assertBool
            (Text.unpack exposed <> " must not appear in the export list")
            (not (exposed `Text.isInfixOf` exportList))
    , testCase "a Closed verdict permits claims and a Refused verdict rejects them" $ do
        DocsCheck.checkDocumentClosureClaimsText closedVerdictFixture "docs.md" productionReadyClaim @?= []
        length
          (DocsCheck.checkDocumentClosureClaimsText refusedVerdictFixture "docs.md" productionReadyClaim)
          @?= 1
    ]
 where
  isStale (Stale {}) = True
  isStale _ = False
  isExternalReason (External _) = True
  isExternalReason _ = False
  isAwaitingReason (AwaitsSprint _) = True
  isAwaitingReason _ = False

-- ---------------------------------------------------------------------------
-- Phase document drift: header versus proof, and the structure rules
-- ---------------------------------------------------------------------------

-- | The parts of a phase document the rules read.
data Doc = Doc
  { docPhase :: Int
  , docTitle :: Text
  , docSprint :: Text
  , docStatus :: Text
  , docHeading :: Text
  , docPhaseState :: Text
  , docBlockedBy :: Maybe Text
  , docRemaining :: Maybe [Text]
  , docValidation :: [Text]
  , docSections :: [Text]
  }

baseDoc :: Doc
baseDoc =
  Doc
    { docPhase = 901
    , docTitle = "Fixture"
    , docSprint = "901.1"
    , docStatus = "Blocked"
    , docHeading = "Blocked"
    , docPhaseState = "Blocked"
    , docBlockedBy = Just "**Blocked by**: Sprint `900.1`"
    , docRemaining = Just ["- Blocked until Sprint `900.1` is Done."]
    , docValidation =
        [ "```bash"
        , "docker compose run --rm jitml jitml test jitml-unit --linux-cpu"
        , "```"
        ]
    , docSections = []
    }

renderDoc :: Doc -> Text
renderDoc doc =
  Text.unlines $
    [ "# Phase " <> tshow (docPhase doc) <> ": " <> docTitle doc
    , ""
    , "**Status**: Authoritative source"
    , ""
    , "## Phase State"
    , ""
    , "* **" <> docPhaseState doc <> "**."
    , ""
    , "## Sprint " <> docSprint doc <> ": " <> docTitle doc <> " [* " <> docHeading doc <> "]"
    , ""
    , "**Status**: " <> docStatus doc
    ]
      <> maybe [] pure (docBlockedBy doc)
      <> ["", "### Objective", "", "Fixture objective.", "", "### Validation", ""]
      <> docValidation doc
      <> concatMap (\section -> ["", "### " <> section, "", "Text."]) (docSections doc)
      <> maybe [] (\remaining -> ["", "### Remaining Work", ""] <> remaining) (docRemaining doc)
      <> ["", "## Documentation Requirements", "", "None."]

-- | A doc that agrees with the status: every scenario's baseline.
docFor :: SprintStatus -> Doc
docFor status =
  case status of
    Blocked -> baseDoc
    Active ->
      baseDoc
        { docStatus = "Active"
        , docHeading = "Active"
        , docPhaseState = "Active"
        , docBlockedBy = Nothing
        , docRemaining = Just ["- Land the lane journal."]
        }
    Planned ->
      baseDoc
        { docStatus = "Planned"
        , docHeading = "Planned"
        , docPhaseState = "Planned"
        , docBlockedBy = Nothing
        , docRemaining = Nothing
        }
    Done ->
      baseDoc
        { docStatus = "Done"
        , docHeading = "Done"
        , docPhaseState = "Done"
        , docBlockedBy = Nothing
        , docRemaining = Nothing
        , docSections = ["Closure Evidence"]
        }

-- | What sprint 901.1 owns in every scenario: a lane journal and the transcript of
-- the gate its fixture document's Validation block runs.
scenarioObligations :: NonEmpty Obligation
scenarioObligations = LaneJournal LinuxCPU :| [GateTranscript JitmlUnit LinuxCPU]

-- | Both obligations proven.
scenarioProvenIndex :: EvidenceIndex
scenarioProvenIndex =
  Evidence.emptyEvidenceIndex
    { indexLanes = Map.singleton LinuxCPU (proven "lane")
    , indexTranscripts =
        Map.singleton (JitmlUnit, LinuxCPU) (TranscriptEvidence (proven "transcript") Nothing)
    }

-- | Sprint 901.1 under each status the relation can derive.
scenarioFor :: SprintStatus -> (StatusReport, SprintProjection)
scenarioFor status = (report, projection)
 where
  upstream = evidencedOf 900 NotStarted [] (ExternalContext "hardware" :| [])
  report =
    case status of
      Blocked ->
        project
          [upstream, evidencedOf 901 NotStarted ["900.1"] scenarioObligations]
          scenarioProvenIndex
      Active ->
        project [evidencedOf 901 Started [] scenarioObligations] Evidence.emptyEvidenceIndex
      Planned ->
        project [evidencedOf 901 NotStarted [] scenarioObligations] Evidence.emptyEvidenceIndex
      Done ->
        project [evidencedOf 901 Started [] scenarioObligations] scenarioProvenIndex
  projection =
    case List.find ((== "901.1") . projectionSprint) (reportProjections report) of
      Just found -> found
      Nothing -> error "scenario has no sprint 901.1"

issuesFor :: SprintStatus -> Doc -> [PlanDoc.PlanIssue]
issuesFor status doc = PlanDoc.planDocumentIssues [snd (scenarioFor status)] (renderDoc doc)

issueKeys :: [PlanDoc.PlanIssue] -> [Text]
issueKeys = fmap PlanDoc.issueKey

-- An isolated tree with no retained current evidence projects 290.1 Active and
-- its successor Blocked regardless of the real worktree's later progress.
phaseWithoutBootstrapEvidence :: Text -> Text
phaseWithoutBootstrapEvidence = phaseWithFixtureStatuses Active Blocked Blocked

-- Reconstruct fixture claims independently of the worktree's actual progress.
phaseWithFixtureStatuses :: SprintStatus -> SprintStatus -> SprintStatus -> Text -> Text
phaseWithFixtureStatuses first second third = Text.unlines . snd . List.mapAccumL step Nothing . Text.lines
 where
  targets = [("290.1", first), ("290.2", second), ("290.3", third)]
  step current line
    | Just sid <- PlanDoc.parseSprintHeader line = (lookup sid targets, line)
    | Just status <- current
    , "**Status**:" `Text.isPrefixOf` Text.strip line =
        (current, "**Status**: " <> Evidence.renderSprintStatus status)
    | "## " `Text.isPrefixOf` Text.strip line = (Nothing, line)
    | otherwise = (current, line)

numericFixture :: ([(Int, FilePath, Int)], [PhaseEntry], Text)
numericFixture = (owners, phases, index)
 where
  owners = [(290, "phase-290-foundation.md", 2), (291, "phase-291-next.md", 1)]
  sprint sid upstream =
    SprintEntry
      sid
      sid
      (Evidence.evidencedSprint NotStarted upstream (UnregisteredScope "fixture" :| []))
  phases =
    [ PhaseEntry 290 "First" "phase-290-foundation.md" [sprint "290.1" [], sprint "290.2" ["290.1"]]
    , PhaseEntry 291 "Second" "phase-291-next.md" [sprint "291.1" ["290.2", "290.1"]]
    ]
  index =
    Text.unlines
      [ "## Numerical sequence"
      , "| Phase | Work | Hardware | Sprints | Change boundary |"
      , "|---|---|---|---|---|"
      , "| [290](phase-290-foundation.md) | work | linux-cpu | 290.1–290.2 | engineering |"
      , "| [291](phase-291-next.md) | work | macos+linux-cpu | 291.1–291.1 | engineering |"
      ]

planDocTests :: TestTree
planDocTests =
  testGroup
    "phase documents against the projection"
    [ testGroup
        "Phase 290 bootstrap"
        [ testCase "current index separates archive and rejects ambiguous owners" $ do
            let index rows =
                  Text.unlines
                    ( [ "## Numerical sequence"
                      , "| Phase | Work | Hardware | Sprints | Change boundary |"
                      , "|---|---|---|---|---|"
                      ]
                        <> rows
                        <> ["## End"]
                    )
                owner = "| [290](phase-290-foundation.md) | work | linux-cpu | 290.1–290.1 | engineering |"
                parsed = PlanDoc.parseCurrentPlanIndex . index
            parsed [owner] @?= Right [(290, "phase-290-foundation.md")]
            assertBool "empty table" (either (const True) (const False) (parsed []))
            assertBool
              "malformed table header"
              ( either
                  (const True)
                  (const False)
                  (PlanDoc.parseCurrentPlanIndex (Text.replace "| Hardware |" "| Device |" (index [owner])))
              )
            assertBool
              "duplicate sequence"
              (either (const True) (const False) (PlanDoc.parseCurrentPlanIndex (index [owner] <> index [owner])))
            assertBool "duplicate owner" (either (const True) (const False) (parsed [owner, owner]))
            assertBool
              "historical owner"
              ( either
                  (const True)
                  (const False)
                  (parsed ["| [289](phase-289-old.md) | work | cpu | 289.1–289.1 | engineering |"])
              )
            assertBool
              "mismatched document"
              ( either
                  (const True)
                  (const False)
                  (parsed ["| [290](phase-291-other.md) | work | cpu | 290.1–290.1 | engineering |"])
              )
            assertBool "malformed owner" (either (const True) (const False) (parsed ["| 290 | work |"]))
        , testCase "bootstrap current ownership without future documents" $ do
            let owners = [(290, "phase-290-foundation.md", 1), (291, "phase-291-next.md", 1)]
                index =
                  Text.unlines
                    [ "## Numerical sequence"
                    , "| Phase | Work | Hardware | Sprints | Change boundary |"
                    , "|---|---|---|---|---|"
                    , "| [290](phase-290-foundation.md) | work | cpu | 290.1–290.1 | engineering |"
                    , "| [291](phase-291-next.md) | work | cpu | 291.1–291.1 | engineering |"
                    ]
                phase = "## Sprint 290.1: First\n**Status**: Active\n"
                check = PlanDoc.bootstrapCurrentPlan owners index
                selected body = [("phase-290-foundation.md", body)]
            check (selected (Just phase)) @?= []
            assertBool "missing document" (not (null (check (selected Nothing))))
            assertBool
              "duplicate selection"
              (not (null (check (selected (Just phase) <> selected (Just phase)))))
            assertBool "duplicate sprint" (not (null (check (selected (Just (phase <> phase))))))
            assertBool
              "malformed heading"
              (not (null (check (selected (Just (Text.replace "290.1:" "290.1invalid:" phase))))))
            assertBool "missing status" (not (null (check (selected (Just "## Sprint 290.1: First\n")))))
            assertBool
              "unknown status"
              (not (null (check (selected (Just (Text.replace "Active" "Pretend" phase))))))
            assertBool "duplicate status" (not (null (check (selected (Just (phase <> "**Status**: Done\n"))))))
            assertBool "historical reactivation" (not (null (check [("phase-289-old.md", Just phase)])))
            assertBool
              "unknown index owner"
              (not (null (PlanDoc.bootstrapCurrentPlan (take 1 owners) index (selected (Just phase)))))
            assertBool
              "misleading index sprint range"
              ( not
                  ( null
                      ( PlanDoc.bootstrapCurrentPlan
                          owners
                          (Text.replace "290.1–290.1" "290.1–290.2" index)
                          (selected (Just phase))
                      )
                  )
              )
        , testCase "bootstrap inventory matches current index and first phase" $ do
            index <- Text.IO.readFile "DEVELOPMENT_PLAN/ordered-execution-plan.md"
            phase <- Text.IO.readFile "DEVELOPMENT_PLAN/phase-290-ordered-plan-and-validation-foundation.md"
            [number | (number, _, _) <- PhaseStatus.currentPhaseOwners] @?= [290 .. 338]
            PlanDoc.bootstrapCurrentPlan
              PhaseStatus.currentPhaseOwners
              index
              [("phase-290-ordered-plan-and-validation-foundation.md", Just phase)]
              @?= []
            DocsCheck.checkCurrentPlanBootstrap "." ["phase-290-ordered-plan-and-validation-foundation.md"]
              >>= (@?= [])
        , testCase "current catalogue cannot inherit historical completion" $ do
            let catalogue = PhaseStatus.currentStatusCatalogue
                report = Evidence.projectStatusReport catalogue [] allProvenIndex
                projections = reportProjections report
            PhaseStatus.productStatusCatalogue @?= catalogue
            PhaseStatus.productPhaseNumbers @?= [290 .. 338]
            PhaseStatus.productPhaseRange @?= (290, 338)
            PhaseStatus.validateProductStatusCatalogue @?= []
            assertBool
              "product projection is current and remains open"
              ( all
                  ((/= Done) . projectionStatus)
                  (reportProjections (PhaseStatus.projectProductStatus allProvenIndex))
              )
            Evidence.validateCatalogue catalogue @?= []
            length projections @?= 141
            Loader.advanceFoundationBoundary [] @?= "290.3"
            case [p | p <- projections, projectionSprint p == "290.3"] of
              [foundation] -> do
                assertBool
                  "an incomplete original assertion partition cannot close 290.3"
                  (projectionStatus foundation /= Done)
                Loader.advanceFoundationBoundary [foundation {projectionStatus = Done}] @?= "291.1"
                Loader.advanceFoundationBoundary [foundation {projectionStatus = Blocked}] @?= "290.3"
                Loader.advanceFoundationBoundary
                  [foundation {projectionStatus = Done}, foundation {projectionStatus = Done}]
                  @?= "290.3"
              _ -> assertFailure "expected exactly one foundation projection"
            fmap projectionStatus (take 2 projections) @?= [Active, Blocked]
            assertBool
              "no legacy basis in current catalogue"
              (not (any (any (Evidence.isLegacyClosure . entryClosure) . entrySprints) catalogue))
            assertBool "no current sprint is done" (all ((/= Done) . projectionStatus) projections)
            PlanDoc.bootstrapCurrentStatusProblems projections "## Sprint 290.1: First\n**Status**: Active\n"
              @?= []
            assertBool
              "literal Done is not evidence"
              ( not
                  ( null
                      (PlanDoc.bootstrapCurrentStatusProblems projections "## Sprint 290.1: First\n**Status**: Done\n")
                  )
              )
            assertBool
              "missing projection fails closed"
              ( not
                  (null (PlanDoc.bootstrapCurrentStatusProblems [] "## Sprint 290.1: First\n**Status**: Active\n"))
              )
            let ready =
                  PhaseEntry
                    900
                    "Fixture"
                    "phase-900-fixture.md"
                    [ SprintEntry
                        "900.1"
                        "Fixture"
                        (Evidence.evidencedSprint NotStarted [] (UnregisteredScope "unregistered" :| []))
                    ]
                readyReport = Evidence.projectStatusReport [ready] [] Evidence.emptyEvidenceIndex
            fmap projectionStatus (reportProjections readyReport) @?= [Planned]
            let early =
                  SprintEntry
                    "900.1"
                    "Early"
                    (Evidence.evidencedSprint Started [] (GateTranscript JitmlUnit LinuxCPU :| []))
                later =
                  SprintEntry
                    "900.2"
                    "Later"
                    (Evidence.evidencedSprint NotStarted ["900.1"] (UnregisteredScope "later inventory" :| []))
                partial =
                  Evidence.projectStatusReport
                    [PhaseEntry 900 "Fixture" "phase-900-fixture.md" [early, later]]
                    []
                    allProvenIndex
            fmap projectionStatus (reportProjections partial) @?= [Done, Planned]
        , testCase "bootstrap reader rejects unsupported Done in an isolated tree" $
            withSystemTempDirectory "jitml-current-bootstrap" $ \root -> do
              index <- Text.IO.readFile "DEVELOPMENT_PLAN/ordered-execution-plan.md"
              phase <- Text.IO.readFile "DEVELOPMENT_PLAN/phase-290-ordered-plan-and-validation-foundation.md"
              let path = "phase-290-ordered-plan-and-validation-foundation.md"
                  writePhase content = writeTree root [("DEVELOPMENT_PLAN/" <> path, Text.Encoding.encodeUtf8 content)]
              writeTree root [("DEVELOPMENT_PLAN/ordered-execution-plan.md", Text.Encoding.encodeUtf8 index)]
              let isolatedPhase = phaseWithoutBootstrapEvidence phase
              writePhase isolatedPhase
              DocsCheck.checkCurrentPlanBootstrap root [path] >>= (@?= [])
              writePhase (phaseWithFixtureStatuses Active Done Active phase)
              DocsCheck.checkCurrentPlanBootstrap root [path] >>= (@?= [])
              writePhase (phaseWithFixtureStatuses Done Blocked Blocked phase)
              issues <- DocsCheck.checkCurrentPlanBootstrap root [path]
              assertBool "Done requires current evidence" (any (Text.isInfixOf "status claim disagrees") issues)
        , testCase "production status projects current identities without historical records" $
            sourceStampResidencyControl
              >> withSystemTempDirectory
                "jitml-current-status"
                ( \root -> do
                    report <- Loader.loadProductStatusReportIn root
                    let projections = reportProjections report
                    fmap projectionSprint (take 2 projections) @?= ["290.1", "290.2"]
                    fmap projectionStatus (take 2 projections) @?= [Active, Blocked]
                    length projections @?= 141
                    assertBool
                      "historical sprints are not current"
                      (all (maybe False (>= 290) . Evidence.sprintPhaseNumber . projectionSprint) projections)
                    phase <- Text.IO.readFile "DEVELOPMENT_PLAN/phase-290-ordered-plan-and-validation-foundation.md"
                    case PhaseStatus.currentStatusCatalogue of
                      first : _ ->
                        DocsCheck.statusProjectionDrifts report [(first, Just (phaseWithoutBootstrapEvidence phase))] @?= []
                      [] -> assertFailure "current catalogue is empty"
                )
        ]
    , testGroup
        "Phase 290 assertion inventory"
        [ testCase "complete fixture, real lane and retained journal assignments are accepted" $ do
            let header =
                  "| Assertion ID | Retained assertion | Current sprint | Result class and prerequisite |\n|---|---|---|---|\n"
                row = "| `example` | A retained assertion | `290.1` | Hermetic fixture |\n"
                fenced = "```markdown\n" <> header <> row <> "```\n"
                parsed = PlanDoc.parseTransferRegister
            parsed (fenced <> header <> row) @?= Right [("example", "290.1")]
            assertBool "duplicate transfer rows refuse" (isLeft (parsed (header <> row <> row)))
            assertBool "unclosed transfer fence refuses" (isLeft (parsed (fenced <> "```\n")))
            assertBool
              "multiple owners refuse"
              (isLeft (parsed (header <> Text.replace "`290.1`" "`290.1`, `290.2`" row)))
            register <- Text.IO.readFile "DEVELOPMENT_PLAN/ordered-plan-transfers.md"
            rows <- either (assertFailure . Text.unpack) pure (parsed register)
            let routes = fmap fst (Loader.transferredFoundationCatalogue <> Loader.plannedTransferredCatalogue)
            PlanDoc.transferRouteProblems rows routes @?= []
            case routes of
              first : _ -> do
                let altered =
                      [ (identity, if identity == PlanDoc.assertionIdentity first then "290.2" else owner)
                      | (identity, owner) <- rows
                      ]
                assertBool
                  "changed registered owner refuses"
                  (not (null (PlanDoc.transferRouteProblems altered [first])))
                assertBool
                  "missing registered route refuses"
                  (not (null (PlanDoc.transferRouteProblems [] [first])))
              [] -> assertFailure "transferred route catalogue is empty"
            case Loader.judgeTransferRegister register of
              Proven _ -> pure ()
              result -> assertFailure ("expected matching maintained transfer register: " <> show result)
            let (coverageOwners, _, coverageEntries) = assertionInventoryFixture
                coverageRows = [(PlanDoc.assertionIdentity entry, PlanDoc.assertionOwner entry) | entry <- coverageEntries]
                coverage = Loader.judgeTransferCoverageWith coverageOwners
                expectCoverageRefusal value = case value of
                  Unproven _ -> pure ()
                  result -> assertFailure ("expected transfer coverage refusal: " <> show result)
            case coverage coverageRows coverageEntries of
              Proven _ -> pure ()
              result -> assertFailure ("expected complete independent transfer fixture: " <> show result)
            case coverageEntries of
              first : rest -> do
                expectCoverageRefusal (coverage coverageRows rest)
                expectCoverageRefusal (coverage coverageRows (first : coverageEntries))
                expectCoverageRefusal (coverage coverageRows (first {PlanDoc.assertionOwner = "291.1"} : rest))
                expectCoverageRefusal (coverage coverageRows (first {PlanDoc.assertionIdentity = "unknown"} : rest))
              [] -> assertFailure "coverage fixture is empty"
            expectCoverageRefusal (coverage (coverageRows <> take 1 coverageRows) coverageEntries)
            let currentOwners =
                  [ Text.pack (show number <> "." <> show ordinal)
                  | (number, _, count) <- PhaseStatus.currentPhaseOwners
                  , ordinal <- [1 .. count]
                  ]
            case Loader.judgeTransferCoverageWith currentOwners rows routes of
              Proven _ -> pure ()
              result -> assertFailure ("every transfer assertion must have a typed route: " <> show result)
            case Loader.judgeTransferCoverageWith currentOwners rows (drop 2 routes) of
              Unproven reasons ->
                assertBool "an unrouted transfer assertion is reported incomplete" $
                  any
                    ( \case
                        Incomplete message -> "transfer assertions lack typed routes" `Text.isSuffixOf` message
                        _ -> False
                    )
                    reasons
              result -> assertFailure ("an unrouted transfer must not pass coverage: " <> show result)
            let planned = Loader.plannedTransferredCatalogue
                testPlans =
                  [ route
                  | route@(assignment, _) <- planned
                  , case PlanDoc.assertionTranscript assignment of
                      PlanDoc.CommandAssertion {} -> False
                      PlanDoc.SelectedAssertion _ lane _ -> lane == LinuxCPU
                      PlanDoc.FullAssertion _ lane -> lane == LinuxCPU
                  ]
                plannedNames gate =
                  nub
                    [ name
                    | (assignment, names) <- planned
                    , PlanDoc.SelectedAssertion selected _ _ <- [PlanDoc.assertionTranscript assignment]
                    , selected == gate
                    , name <- names
                    ]
                plannedEntries unitNames =
                  [ Record.InventoryEntry
                      gate
                      (digestOf 'a')
                      ( if gate == JitmlUnit
                          then unitNames
                          else case plannedNames gate of
                            [] -> [Record.renderValidationGate gate <> ".fixture"]
                            names -> names
                      )
                  | gate <- Record.allValidationGates
                  ]
            PlanDoc.assertionInventoryProblems
              [ "290.3"
              , "291.1"
              , "291.2"
              , "291.3"
              , "292.1"
              , "292.2"
              , "292.3"
              , "293.1"
              , "293.2"
              , "294.1"
              , "294.2"
              , "295.1"
              , "295.2"
              , "295.3"
              , "296.1"
              , "296.2"
              , "297.1"
              , "297.2"
              , "298.1"
              , "298.2"
              , "299.1"
              , "299.2"
              , "299.3"
              , "300.1"
              , "300.2"
              , "301.1"
              , "301.2"
              , "301.3"
              , "302.1"
              , "302.2"
              , "302.3"
              , "302.4"
              , "294.1"
              , "294.2"
              , "295.1"
              , "295.2"
              , "295.3"
              , "296.1"
              , "296.2"
              , "297.1"
              , "297.2"
              , "298.1"
              , "298.2"
              , "299.1"
              , "299.2"
              , "299.3"
              , "300.1"
              , "300.2"
              , "301.1"
              , "301.2"
              , "301.3"
              , "302.1"
              , "302.2"
              , "302.3"
              , "302.4"
              , "295.1"
              , "295.2"
              , "295.3"
              , "296.1"
              , "296.2"
              , "297.1"
              , "297.2"
              , "298.1"
              , "298.2"
              , "299.1"
              , "299.2"
              , "299.3"
              , "300.1"
              , "300.2"
              , "301.1"
              , "301.2"
              , "301.3"
              , "302.1"
              , "302.2"
              , "302.3"
              , "302.4"
              , "300.1"
              , "300.2"
              , "301.1"
              , "301.2"
              , "301.3"
              , "302.1"
              , "302.2"
              , "302.3"
              , "302.4"
              , "301.1"
              , "301.2"
              , "301.3"
              , "302.1"
              , "302.2"
              , "302.3"
              , "302.4"
              , "302.1"
              , "302.2"
              , "302.3"
              , "302.4"
              , "302.2"
              , "302.3"
              , "302.4"
              , "302.3"
              , "302.4"
              , "302.4"
              , "303.1"
              , "303.2"
              , "304.1"
              , "304.2"
              , "304.3"
              , "305.1"
              , "305.2"
              , "306.1"
              , "306.2"
              , "306.3"
              , "306.4"
              , "307.1"
              , "307.2"
              , "308.1"
              , "308.2"
              , "309.1"
              , "309.2"
              , "310.1"
              , "310.2"
              , "311.1"
              , "311.2"
              , "312.1"
              , "312.2"
              , "313.1"
              , "313.2"
              , "314.1"
              , "314.2"
              , "315.1"
              , "315.2"
              , "315.3"
              , "316.1"
              , "316.2"
              , "317.1"
              , "317.2"
              , "317.3"
              , "318.1"
              , "318.2"
              , "318.3"
              , "319.1"
              , "319.2"
              , "319.3"
              , "320.1"
              , "320.2"
              , "321.15"
              , "322.1"
              , "322.2"
              , "323.15"
              , "324.15"
              , "325.1"
              , "326.1"
              , "326.2"
              , "327.1"
              , "328.1"
              , "328.2"
              , "328.3"
              , "329.1"
              , "330.1"
              , "331.1"
              , "333.1"
              , "334.1"
              , "335.1"
              , "336.1"
              , "337.1"
              , "338.1"
              ]
              (fmap (PlanDoc.assertionIdentity . fst) planned)
              (fmap fst planned)
              @?= []
            case Loader.judgePlannedTransferPlan of
              Proven _ -> pure ()
              result -> assertFailure ("expected independently valid planned contracts: " <> show result)
            let onPolicyRoute (assignment, _) = PlanDoc.assertionIdentity assignment == "249.2.p1.v2.negatives"
            case filter onPolicyRoute planned of
              [(assignment, first : rest)] -> do
                let alteredRoutes replacement = map (\route -> if onPolicyRoute route then replacement else route) planned
                    borrowedSelector =
                      assignment
                        { PlanDoc.assertionTranscript = PlanDoc.SelectedAssertion JitmlUnit LinuxCPU "-p \"/Phase 304.1/\""
                        }
                forM_ [(assignment, rest), (borrowedSelector, first : rest)] $ \replacement ->
                  case Loader.judgePlannedTransferPlanWith (alteredRoutes replacement) of
                    Unproven _ -> pure ()
                    result -> assertFailure ("incomplete on-policy selection passed the planned contract: " <> show result)
              _ -> assertFailure "expected one registered on-policy transfer with its cases"
            snapshot <-
              either
                (assertFailure . Text.unpack)
                pure
                (Record.mkObservedInventory fixtureStamp (plannedEntries (plannedNames JitmlUnit)))
            case Loader.judgePlannedTransferStructureWith testPlans snapshot of
              Proven _ -> pure ()
              result -> assertFailure ("expected planned case listing: " <> show result)
            case Loader.judgePlannedTransferStructure snapshot of
              Unproven _ -> pure ()
              result -> assertFailure ("Haskell inventory cannot prove command selection: " <> show result)
            let futureCase = "jitml-unit.future owner fixture.future owner case"
                futureAssignment =
                  PlanDoc.AssertionAssignment
                    "fixture.future-unimplemented"
                    "291.2"
                    PlanDoc.HermeticAssertion
                    [PlanDoc.FixtureInput "future:fixture" "candidate"]
                    (PlanDoc.SelectedAssertion JitmlUnit LinuxCPU "-p \"future owner fixture\"")
                    "candidate"
                futurePlan = planned <> [(futureAssignment, [futureCase])]
            case Loader.judgePlannedTransferPlanWith futurePlan of
              Proven _ -> pure ()
              result -> assertFailure ("unimplemented future case must not block the plan: " <> show result)
            case Loader.judgePlannedTransferStructureWith (testPlans <> [(futureAssignment, [futureCase])]) snapshot of
              Unproven _ -> pure ()
              result -> assertFailure ("absent future case must not pass owner inventory: " <> show result)
            let ownerNames =
                  nub
                    [ name
                    | (assignment, names) <- planned
                    , PlanDoc.assertionOwner assignment == "291.1"
                    , case PlanDoc.assertionTranscript assignment of
                        PlanDoc.CommandAssertion {} -> False
                        _ -> True
                    , name <- names
                    ]
                ownerEntries =
                  [ Record.InventoryEntry
                      gate
                      (digestOf 'a')
                      (if gate == JitmlUnit then ownerNames else [Record.renderValidationGate gate <> ".fixture"])
                  | gate <- Record.allValidationGates
                  ]
            ownerSnapshot <-
              either (assertFailure . Text.unpack) pure (Record.mkObservedInventory fixtureStamp ownerEntries)
            let fullAssignment =
                  PlanDoc.AssertionAssignment
                    "fixture.full-stanza"
                    "291.1"
                    PlanDoc.HermeticAssertion
                    [PlanDoc.FixtureInput "full:fixture" "candidate"]
                    (PlanDoc.FullAssertion JitmlUnit LinuxCPU)
                    "candidate"
                fullRoute = [(fullAssignment, ownerNames)]
                commandAssignment =
                  fullAssignment
                    { PlanDoc.assertionIdentity = "fixture.standalone"
                    , PlanDoc.assertionTranscript = PlanDoc.CommandAssertion LinuxCPU "python3" ["-I", "fixture.py"]
                    }
                commandRoute = [(commandAssignment, ["fixture.case"])]
                cudaRoute =
                  [
                    ( fullAssignment {PlanDoc.assertionTranscript = PlanDoc.FullAssertion JitmlUnit LinuxCUDA}
                    , ownerNames
                    )
                  ]
            case Loader.judgePlannedTransferPlanWith (planned <> cudaRoute) of
              Proven _ -> pure ()
              result -> assertFailure ("future CUDA contract must be structurally representable: " <> show result)
            case Loader.judgePlannedTransferPlanWith (planned <> commandRoute) of
              Proven _ -> pure ()
              result -> assertFailure ("standalone command must be structurally representable: " <> show result)
            case Loader.judgePlannedTransferOwnerWith "291.1" commandRoute ownerSnapshot of
              Unproven _ -> pure ()
              result -> assertFailure ("test inventory cannot prove standalone command: " <> show result)
            case transcriptJudgement
              ( Loader.judgeAssertionTranscript
                  (Map.singleton "candidate" fixtureStamp)
                  commandAssignment
                  "fixture"
                  ( Loader.TranscriptAdmitted
                      (digestOf 'd')
                      (mkRecord JitmlUnit LinuxCPU "cabal test jitml-unit" fixtureStamp passedEvidence)
                  )
              ) of
              Unproven _ -> pure ()
              result -> assertFailure ("test transcript reader must refuse standalone command: " <> show result)
            case Loader.judgePlannedTransferOwnerWith "291.1" fullRoute ownerSnapshot of
              Proven _ -> pure ()
              result -> assertFailure ("complete full stanza inventory must match: " <> show result)
            case Loader.judgePlannedTransferOwnerWith
              "291.1"
              [(fullAssignment, [name | (index, name) <- zip [(0 :: Int) ..] ownerNames, index /= 0])]
              ownerSnapshot of
              Unproven _ -> pure ()
              result -> assertFailure ("partial listing must not satisfy full stanza: " <> show result)
            case Loader.judgePlannedTransferOwnerWith "291.1" cudaRoute ownerSnapshot of
              Unproven _ -> pure ()
              result -> assertFailure ("CPU inventory must not establish CUDA listing: " <> show result)
            let listedFuturePlan = testPlans <> [(futureAssignment, [futureCase])]
            case Loader.judgePlannedTransferOwnerWith "291.1" listedFuturePlan ownerSnapshot of
              Proven _ -> pure ()
              result -> assertFailure ("later owners must not block this selection: " <> show result)
            case Loader.judgePlannedTransferOwnerWith "291.2" listedFuturePlan ownerSnapshot of
              Unproven _ -> pure ()
              result -> assertFailure ("owner selection with absent cases must refuse: " <> show result)
            case Loader.judgePlannedTransferOwnerWith "293.1" planned ownerSnapshot of
              Unproven _ -> pure ()
              result -> assertFailure ("unimplemented process controls must not pass owner inventory: " <> show result)
            case Loader.judgePlannedTransferOwnerWith "292.2" planned ownerSnapshot of
              Unproven _ -> pure ()
              result -> assertFailure ("Haskell inventory cannot prove path command: " <> show result)
            forM_ ["294.1", "294.2", "295.1", "295.2", "295.3"] $ \owner ->
              case Loader.judgePlannedTransferOwnerWith owner planned ownerSnapshot of
                Unproven _ -> pure ()
                result -> assertFailure ("unimplemented owner controls must not pass inventory: " <> show result)
            case Loader.judgePlannedTransferOwnerWith "999.1" futurePlan ownerSnapshot of
              Unproven _ -> pure ()
              result -> assertFailure ("unknown owner must refuse: " <> show result)
            let retainedCases identity =
                  concat [names | (assignment, names) <- planned, PlanDoc.assertionIdentity assignment == identity]
            length (retainedCases "280.1.requests.invalid") @?= 122
            length (retainedCases "280.1.events.invalid") @?= 105
            length (retainedCases "281.1.journal.admission") @?= 37
            length (retainedCases "281.1.reducer.properties") @?= 19
            length (retainedCases "281.1.reducer.fixed") @?= 9
            length (retainedCases "282.1.lifecycle.outcomes") @?= 58
            length (retainedCases "282.1.cursor.establishment") @?= 25
            length (retainedCases "282.1.row.registration") @?= 165
            length (retainedCases "282.1.row.guards") @?= 21
            length (retainedCases "282.1.row.unit") @?= 6
            length (retainedCases "278.1.criteria.aliases") @?= 9
            length (retainedCases "278.1.criteria.helpers") @?= 7
            length (retainedCases "278.1.criteria.records") @?= 4
            length (retainedCases "278.1.criteria.application") @?= 7
            length (retainedCases "278.1.criteria.positional") @?= 5
            length (retainedCases "278.1.criteria.tables") @?= 7
            length (retainedCases "278.1.criteria.observations") @?= 9
            length (retainedCases "278.1.criteria.finite") @?= 1
            length (retainedCases "9.2.v1.exit") @?= 4
            length (retainedCases "9.2.v1.capture") @?= 2
            length (retainedCases "9.2.v1.escalation") @?= 3
            length (retainedCases "9.2.v2.reconnect") @?= 2
            retainedCases "9.2.v2.identity"
              @?= fmap
                ("jitml-unit.Phase 293.1 ownership identity." <>)
                [ "wrong ownership identity is refused"
                , "stale PID is refused as ownership proof"
                , "owned identity survives live exec transitions"
                , "empty live environment refuses within a bounded observation"
                ]
            length (retainedCases "9.2.v3.capture-failure") @?= 3
            length (retainedCases "9.2.d4.policy") @?= 3
            length (retainedCases "21.2.d1.outcomes") @?= 9
            length (retainedCases "21.2.d4.receipt") @?= 4
            length (retainedCases "29.2.v4.runtime") @?= 7
            length (retainedCases "29.2.v3.stop") @?= 5
            length (retainedCases "3.2.v4.bounds.fixtures") @?= 25
            let captureRoutes =
                  [ assignment
                  | (assignment, _) <- planned
                  , PlanDoc.assertionIdentity assignment
                      `elem` [ "9.2.v1.exit"
                             , "9.2.v1.capture"
                             , "9.2.v1.escalation"
                             , "9.2.d2.cancel"
                             , "9.2.v2.reconnect"
                             , "9.2.v3.capture-failure"
                             ]
                  ]
            length captureRoutes @?= 6
            assertBool "process capture requires bounded disk-backed storage" $
              all
                ( elem (PlanDoc.RuntimeInput LinuxCPU "local:bounded-disk-backed-storage" "candidate")
                    . PlanDoc.assertionInputs
                )
                captureRoutes
            let classified name =
                  [ entry
                  | entry <- Loader.negativeControlAssertionCatalogue
                  , PlanDoc.assertionIdentity entry == name
                  ]
                journalCase = "jitml-negative-controls.journal controls.journal-storage-success-without-admission"
                lifecycleCase = "jitml-negative-controls.lifecycle controls.lifecycle-settlement-failure-before-completion"
                pureJoinCase = "jitml-negative-controls.lifecycle controls.lifecycle-join-terminal-alone-never-completes"
                rowCase = "jitml-negative-controls.per-row controls.row-mnist-shallow-mlp-invalid-request"
            fmap PlanDoc.assertionClass (classified journalCase) @?= [PlanDoc.LaneAssertion]
            fmap PlanDoc.assertionClass (classified lifecycleCase) @?= [PlanDoc.LaneAssertion]
            fmap PlanDoc.assertionClass (classified pureJoinCase) @?= [PlanDoc.HermeticAssertion]
            fmap PlanDoc.assertionClass (classified rowCase) @?= [PlanDoc.LaneAssertion]
            let journalGuard =
                  [ entry
                  | entry <- Loader.negativeGuardAssertionCatalogue
                  , "the journal baseline is admitted by the production reader"
                      `Text.isInfixOf` PlanDoc.assertionIdentity entry
                  ]
            fmap PlanDoc.assertionClass journalGuard @?= [PlanDoc.LaneAssertion]
            assertBool "journal baseline retains external executable identity" $
              all
                ( elem (PlanDoc.RuntimeInput LinuxCPU "local:fixture-executable-/usr/bin/true" "fixture-executable")
                    . PlanDoc.assertionInputs
                )
                journalGuard
            let withoutFirstRequest (assignment, names)
                  | PlanDoc.assertionIdentity assignment == "280.1.requests.invalid" =
                      (assignment, case names of [] -> []; _ : remaining -> remaining)
                  | otherwise = (assignment, names)
            case Loader.judgePlannedTransferStructureWith (fmap withoutFirstRequest testPlans) snapshot of
              Unproven _ -> pure ()
              result -> assertFailure ("omitted historical request must refuse: " <> show result)
            extraMatch <-
              either
                (assertFailure . Text.unpack)
                pure
                ( Record.mkObservedInventory
                    fixtureStamp
                    (plannedEntries ("jitml-unit.docs metadata unregistered matching fixture" : plannedNames JitmlUnit))
                )
            case Loader.judgePlannedTransferStructureWith testPlans extraMatch of
              Unproven _ -> pure ()
              result -> assertFailure ("extra selector match must refuse: " <> show result)
            case testPlans of
              (assignment, names) : rest -> do
                let wrongSelector =
                      assignment
                        { PlanDoc.assertionTranscript =
                            PlanDoc.SelectedAssertion JitmlUnit LinuxCPU "-p \"unrelated selection\""
                        }
                case Loader.judgePlannedTransferStructureWith ((wrongSelector, names) : rest) snapshot of
                  Unproven _ -> pure ()
                  result -> assertFailure ("registered cases outside selector must refuse: " <> show result)
                case Loader.judgePlannedTransferPlanWith ((wrongSelector, names) : rest) of
                  Unproven _ -> pure ()
                  result ->
                    assertFailure ("planned cases outside selector must refuse without an inventory: " <> show result)
              [] -> assertFailure "planned route catalogue is empty"
            case plannedNames JitmlUnit of
              _ : remaining -> do
                incomplete <-
                  either
                    (assertFailure . Text.unpack)
                    pure
                    (Record.mkObservedInventory fixtureStamp (plannedEntries remaining))
                case Loader.judgePlannedTransferStructureWith testPlans incomplete of
                  Unproven _ -> pure ()
                  result -> assertFailure ("missing planned case must refuse: " <> show result)
              [] -> assertFailure "planned case list is empty"
            let filesystem = PlanDoc.RuntimeInput LinuxCPU "local:posix-temporary-filesystem" "candidate"
                slDhallCase =
                  "jitml-sl-canonicals.supervised experiment Dhall resolves the canonical problem row (Sprint 8.12)"
                slFilesystemCases =
                  [ slDhallCase
                  , "jitml-sl-canonicals.dataset refs fetch and SHA-verify through HasMinIO"
                  , "jitml-sl-canonicals.verified artifact reads reject corrupt canonical bytes before decode (Sprint 22.3)"
                  ]
                rlFilesystemCase =
                  "jitml-rl-canonicals.AlphaZero per-game arena evidence writes refined completed checkpoints (Sprint 26.2 / 10.12)"
                registered = Loader.slCanonicalAssertionCatalogue <> Loader.rlCanonicalAssertionCatalogue
            forM_ (rlFilesystemCase : slFilesystemCases) $ \name ->
              case [entry | entry <- registered, PlanDoc.assertionIdentity entry == name] of
                [entry] -> do
                  PlanDoc.assertionClass entry @?= PlanDoc.LaneAssertion
                  assertBool
                    "real temporary filesystem must be registered"
                    (filesystem `elem` PlanDoc.assertionInputs entry)
                _ -> assertFailure ("missing or duplicate filesystem assignment: " <> Text.unpack name)
            case [entry | entry <- registered, PlanDoc.assertionIdentity entry == slDhallCase] of
              [entry] ->
                assertBool
                  "tracked experiment remains a separate input"
                  (PlanDoc.FixtureInput "tracked:experiments/mnist.dhall" "config" `elem` PlanDoc.assertionInputs entry)
              _ -> assertFailure "tracked experiment assignment is not unique"
            forM_ ["jitml-unit", "jitml-negative-controls"] $ \target -> do
              TestCommand.fullFilesystemMarkerEligible (Just LinuxCPU) target True @?= True
              TestCommand.fullFilesystemMarkerEligible (Just LinuxCPU) target False @?= False
              TestCommand.fullFilesystemMarkerEligible (Just LinuxCUDA) target True @?= False
              TestCommand.fullFilesystemMarkerEligible Nothing target True @?= False
            TestCommand.fullFilesystemMarkerEligible (Just LinuxCPU) "jitml-integration" True @?= False
            let (owners, universe, entries) = assertionInventoryFixture
            PlanDoc.assertionInventoryProblems owners universe entries @?= []
            withSystemTempDirectory "jitml-clause-producer-epoch" $ \root -> do
              computePlanClauseProducerStampIn root >>= \value -> assertBool "missing producer refuses" (isLeft value)
              let scripts = root </> "bootstrap"
                  producer = scripts </> "plan-clause-inventory.py"
                  controls = scripts </> "test-plan-clause-inventory.py"
              createDirectoryIfMissing True scripts
              ByteString.writeFile producer "producer"
              ByteString.writeFile controls "controls"
              first <- computePlanClauseProducerStampIn root >>= either (assertFailure . Text.unpack) pure
              computePlanClauseProducerStampIn root >>= (@?= Right first)
              ByteString.writeFile controls "changed controls"
              second <- computePlanClauseProducerStampIn root >>= either (assertFailure . Text.unpack) pure
              assertBool "control bytes affect producer epoch" (first /= second)
              ByteString.writeFile producer "changed producer"
              third <- computePlanClauseProducerStampIn root >>= either (assertFailure . Text.unpack) pure
              assertBool "producer bytes affect producer epoch" (second /= third)
              removeFile producer
              createFileLink controls producer
              computePlanClauseProducerStampIn root >>= \value -> assertBool "producer symlink refuses" (isLeft value)
            withSystemTempDirectory "jitml-bootstrap-epoch" $ \root -> do
              computeBootstrapStampIn root >>= \value -> assertBool "missing scripts refuse" (isLeft value)
              let scripts = root </> "bootstrap"
                  names = ["_lib.sh", "apple-silicon.sh", "linux-cpu.sh", "linux-cuda.sh"]
                  unitRecord = mkRecord JitmlUnit LinuxCPU "cabal test jitml-unit" fixtureStamp passedEvidence
                  selectedRecord =
                    mkRecord
                      JitmlUnit
                      LinuxCPU
                      "cabal test jitml-unit --test-options='-p subset'"
                      fixtureStamp
                      passedEvidence
                  scriptFile = scripts </> "linux-cpu.sh"
                  liveUnitCommand = renderSubprocess (underNice (subprocess "cabal" ["test", "jitml-unit"]))
                  liveUnitRecord = mkRecord JitmlUnit LinuxCPU liveUnitCommand fixtureStamp passedEvidence
                  selectedLiveUnitRecord =
                    mkRecord
                      JitmlUnit
                      LinuxCPU
                      (liveUnitCommand <> " --test-options subset")
                      fixtureStamp
                      passedEvidence
              createDirectoryIfMissing True scripts
              forM_ names $ \name -> ByteString.writeFile (scripts </> name) (Text.Encoding.encodeUtf8 (Text.pack name))
              first <- computeBootstrapStampIn root >>= either (assertFailure . Text.unpack) pure
              ByteString.writeFile scriptFile "changed"
              second <- computeBootstrapStampIn root >>= either (assertFailure . Text.unpack) pure
              assertBool "script bytes affect the epoch" (first /= second)
              assertBool
                "changed scripts cannot bind"
                (isLeft (Record.mkBootstrapBinding first second unitRecord))
              assertBool
                "selected unit cannot mint full binding"
                (isLeft (Record.mkBootstrapBinding second second selectedRecord))
              assertBool
                "full live unit can bind scripts"
                (isRight (Record.mkBootstrapBinding second second liveUnitRecord))
              assertBool
                "selected live unit cannot bind scripts"
                (isLeft (Record.mkBootstrapBinding second second selectedLiveUnitRecord))
              assertBool
                "malformed script stamp refuses"
                (isLeft (Record.mkBootstrapBinding (BootstrapStamp "bad") (BootstrapStamp "bad") unitRecord))
              binding <-
                either (assertFailure . Text.unpack) pure (Record.mkBootstrapBinding second second unitRecord)
              let encoded = Record.renderBootstrapBinding binding
              Record.admitBootstrapBinding unitRecord second encoded @?= Right binding
              assertBool
                "stale script epoch refuses"
                (isLeft (Record.admitBootstrapBinding unitRecord first encoded))
              assertBool
                "noncanonical binding refuses"
                (isLeft (Record.admitBootstrapBinding unitRecord second (encoded <> " ")))
              removeFile scriptFile
              createFileLink (scripts </> "_lib.sh") scriptFile
              computeBootstrapStampIn root >>= \value -> assertBool "script symlink refuses" (isLeft value)
              removeFile scriptFile
              ByteString.writeFile scriptFile "changed"
              early <-
                ValidationEvidence.captureBootstrapBaselineWith
                  (error "selected scope reads scripts")
                  (error "selected scope touches candidate")
                  (Just LinuxCPU)
                  ["jitml-unit"]
                  False
              case early of
                Nothing -> pure ()
                _ -> assertFailure "selected scope captured bootstrap epoch"
              let candidate = root </> Record.bootstrapBindingFileName
              ByteString.writeFile candidate "old"
              captured <-
                ValidationEvidence.captureBootstrapBaselineWith
                  (pure (Right second))
                  root
                  (Just LinuxCPU)
                  ["jitml-unit"]
                  True
              doesFileExist candidate >>= (@?= False)
              reports <- collectingReports $ \report ->
                ValidationEvidence.writeBootstrapBindingWith
                  report
                  (pure (Right second))
                  (pure (Right fixtureStamp))
                  root
                  captured
                  (Just (Right baselineFixture))
                  journalFixture
              reports @?= []
              candidateBytes <- ByteString.readFile candidate
              case ValidationEvidence.invocationRecords baselineFixture journalFixture of
                Right issued : _ ->
                  assertBool
                    "captured binding matches unit record"
                    (isRight (Record.admitBootstrapBinding issued second candidateBytes))
                _ -> assertFailure "expected passing unit record"
              recaptured <-
                ValidationEvidence.captureBootstrapBaselineWith
                  (pure (Right second))
                  root
                  (Just LinuxCPU)
                  ["jitml-unit"]
                  True
              stale <- collectingReports $ \report ->
                ValidationEvidence.writeBootstrapBindingWith
                  report
                  (pure (Right first))
                  (pure (Right fixtureStamp))
                  root
                  recaptured
                  (Just (Right baselineFixture))
                  journalFixture
              assertBool "changed bootstrap scripts are reported" (any (Text.isInfixOf "scripts changed") stale)
              doesFileExist candidate >>= (@?= False)
              assignment <- fixtureFirst Loader.bootstrapLifecycleAssertionCatalogue
              let refused result = case result of
                    Unproven _ -> pure ()
                    other -> assertFailure ("expected bootstrap reader refusal: " <> show other)
              Loader.loadBootstrapLifecycleEvidenceThroughIn (error "early scope reads files") "290.3" assignment
                >>= refused
              Loader.loadBootstrapLifecycleEvidenceThroughIn
                (error "forged assignment reads files")
                "328.1"
                (assignment {PlanDoc.assertionIdentity = "forged"})
                >>= refused
              forM_ ["app", "gen", "src", "test"] (createDirectoryIfMissing True . (root </>))
              writeTree root [("cabal.project", "fixture\n"), ("jitml.cabal", "fixture\n")]
              codeStamp <- computeSourceStampIn root >>= either (assertFailure . Text.unpack) pure
              let record = mkRecord JitmlUnit LinuxCPU "cabal test jitml-unit" codeStamp passedEvidence
                  recordDir = root </> Record.committedValidationDirectory
                  bindingDir = root </> "DEVELOPMENT_PLAN" </> "attestations" </> "validation-bootstrap"
                  recordFile = recordDir </> Record.validationRecordFileName JitmlUnit LinuxCPU
                  bindingFile = bindingDir </> Record.bootstrapBindingFileName
              createDirectoryIfMissing True recordDir
              createDirectoryIfMissing True bindingDir
              ByteString.writeFile recordFile (Record.renderValidationRecord record)
              Loader.loadBootstrapLifecycleEvidenceThroughIn root "328.1" assignment >>= refused
              proof <- either (assertFailure . Text.unpack) pure (Record.mkBootstrapBinding second second record)
              ByteString.writeFile bindingFile (Record.renderBootstrapBinding proof)
              Loader.loadBootstrapLifecycleEvidenceThroughIn root "328.1" assignment >>= \case
                Proven _ -> pure ()
                other -> assertFailure ("expected bootstrap input admission: " <> show other)
              ByteString.writeFile scriptFile "changed after capture"
              Loader.loadBootstrapLifecycleEvidenceThroughIn root "328.1" assignment >>= refused
              let schema = root </> "dhall" </> "project" </> "Schema.dhall"
                  schemaCandidate = root </> Record.projectDhallBindingFileName
                  schemaDir = root </> "DEVELOPMENT_PLAN" </> "attestations" </> "validation-project-dhall"
                  schemaBinding = schemaDir </> Record.projectDhallBindingFileName
              schemaAssignment <-
                fixtureFirst
                  [ entry
                  | entry <- Loader.reviewedLifecycleTopologyAssertionCatalogue
                  , PlanDoc.FixtureInput "tracked:dhall/project/Schema.dhall" "project-dhall"
                      `elem` PlanDoc.assertionInputs entry
                  ]
              computeProjectDhallStampIn root >>= \value -> assertBool "missing schema refuses" (isLeft value)
              createDirectoryIfMissing True (root </> "dhall" </> "project")
              ByteString.writeFile schema "first schema"
              firstSchema <- computeProjectDhallStampIn root >>= either (assertFailure . Text.unpack) pure
              ByteString.writeFile schema "second schema"
              secondSchema <- computeProjectDhallStampIn root >>= either (assertFailure . Text.unpack) pure
              assertBool "schema bytes affect epoch" (firstSchema /= secondSchema)
              assertBool
                "changed schema refuses binding"
                (isLeft (Record.mkProjectDhallBinding firstSchema secondSchema record))
              assertBool
                "full live unit can bind schema"
                (isRight (Record.mkProjectDhallBinding secondSchema secondSchema liveUnitRecord))
              assertBool
                "selected live unit cannot bind schema"
                (isLeft (Record.mkProjectDhallBinding secondSchema secondSchema selectedLiveUnitRecord))
              assertBool
                "selected unit refuses schema binding"
                (isLeft (Record.mkProjectDhallBinding secondSchema secondSchema selectedRecord))
              assertBool
                "malformed schema digest refuses"
                (isLeft (Record.mkProjectDhallBinding (ProjectDhallStamp "bad") (ProjectDhallStamp "bad") record))
              schemaProof <-
                either
                  (assertFailure . Text.unpack)
                  pure
                  (Record.mkProjectDhallBinding secondSchema secondSchema record)
              let schemaBytes = Record.renderProjectDhallBinding schemaProof
              Record.admitProjectDhallBinding record secondSchema schemaBytes @?= Right schemaProof
              assertBool
                "stale schema refuses"
                (isLeft (Record.admitProjectDhallBinding record firstSchema schemaBytes))
              assertBool
                "noncanonical schema binding refuses"
                (isLeft (Record.admitProjectDhallBinding record secondSchema (schemaBytes <> " ")))
              removeFile schema
              createFileLink scriptFile schema
              computeProjectDhallStampIn root >>= \value -> assertBool "schema symlink refuses" (isLeft value)
              removeFile schema
              ByteString.writeFile schema "env:SECRET"
              computeProjectDhallStampIn root >>= \value -> assertBool "schema environment import refuses" (isLeft value)
              ByteString.writeFile schema "./outside.dhall"
              computeProjectDhallStampIn root >>= \value -> assertBool "schema local import refuses" (isLeft value)
              ByteString.writeFile schema "https://example.com/schema.dhall"
              computeProjectDhallStampIn root >>= \value -> assertBool "schema remote import refuses" (isLeft value)
              ByteString.writeFile schema "let ="
              computeProjectDhallStampIn root >>= \value -> assertBool "malformed schema refuses" (isLeft value)
              ByteString.writeFile schema "second schema"
              selectedSchema <-
                ValidationEvidence.captureProjectDhallBaselineWith
                  (error "selected scope reads schema")
                  (error "selected scope touches schema candidate")
                  (Just LinuxCPU)
                  ["jitml-unit"]
                  False
              case selectedSchema of
                Nothing -> pure ()
                _ -> assertFailure "selected scope captured project schema"
              ByteString.writeFile schemaCandidate "old"
              capturedSchema <-
                ValidationEvidence.captureProjectDhallBaselineWith
                  (pure (Right secondSchema))
                  root
                  (Just LinuxCPU)
                  ["jitml-unit"]
                  True
              doesFileExist schemaCandidate >>= (@?= False)
              schemaReports <- collectingReports $ \report ->
                ValidationEvidence.writeProjectDhallBindingWith
                  report
                  (pure (Right secondSchema))
                  (pure (Right fixtureStamp))
                  root
                  capturedSchema
                  (Just (Right baselineFixture))
                  journalFixture
              schemaReports @?= []
              candidateSchemaBytes <- ByteString.readFile schemaCandidate
              case ValidationEvidence.invocationRecords baselineFixture journalFixture of
                Right issued : _ ->
                  assertBool
                    "captured schema binds exact unit record"
                    (isRight (Record.admitProjectDhallBinding issued secondSchema candidateSchemaBytes))
                _ -> assertFailure "expected passing unit record"
              Loader.loadProjectDhallEvidenceThroughIn (error "early schema read") "290.3" schemaAssignment
                >>= refused
              Loader.loadProjectDhallEvidenceThroughIn
                (error "forged schema read")
                "328.1"
                (schemaAssignment {PlanDoc.assertionIdentity = "forged"})
                >>= refused
              Loader.loadProjectDhallEvidenceThroughIn root "328.1" schemaAssignment >>= refused
              createDirectoryIfMissing True schemaDir
              ByteString.writeFile schemaBinding schemaBytes
              Loader.loadProjectDhallEvidenceThroughIn root "328.1" schemaAssignment >>= \case
                Proven _ -> pure ()
                other -> assertFailure ("expected schema input admission: " <> show other)
              Loader.judgeProjectDhallAssertionThroughIn
                (error "early schema assertion read")
                "290.3"
                schemaAssignment
                >>= refused
              Loader.judgeProjectDhallAssertionThroughIn root "328.1" schemaAssignment >>= refused
              let schemaEntries includeCase executableDigest =
                    [ Record.InventoryEntry
                        gate
                        executableDigest
                        ( if gate == JitmlUnit && includeCase
                            then [PlanDoc.assertionIdentity schemaAssignment]
                            else [Record.renderValidationGate gate <> ".fixture"]
                        )
                    | gate <- Record.allValidationGates
                    ]
                  schemaInventory = recordDir </> Record.observedInventoryFileName
                  schemaExecutableDir = root </> "DEVELOPMENT_PLAN" </> "attestations" </> "validation-test-executable"
              listedSchema <-
                either
                  (assertFailure . Text.unpack)
                  pure
                  (Record.mkObservedInventory codeStamp (schemaEntries True (digestOf 'a')))
              ByteString.writeFile schemaInventory (Record.renderObservedInventory listedSchema)
              Loader.judgeProjectDhallAssertionThroughIn root "328.1" schemaAssignment >>= refused
              createDirectoryIfMissing True schemaExecutableDir
              schemaExecutableName <- case Record.testExecutableBindingFileName JitmlUnit of
                Just name -> pure name
                Nothing -> assertFailure "unit executable binding name missing"
              let schemaExecutable = schemaExecutableDir </> schemaExecutableName
              wrongSchemaExecutable <-
                either
                  (assertFailure . Text.unpack)
                  pure
                  (Record.mkTestExecutableBinding (digestOf 'b') (digestOf 'b') (digestOf 'b') record)
              ByteString.writeFile schemaExecutable (Record.renderTestExecutableBinding wrongSchemaExecutable)
              Loader.judgeProjectDhallAssertionThroughIn root "328.1" schemaAssignment >>= refused
              rightSchemaExecutable <-
                either
                  (assertFailure . Text.unpack)
                  pure
                  (Record.mkTestExecutableBinding (digestOf 'a') (digestOf 'a') (digestOf 'a') record)
              ByteString.writeFile schemaExecutable (Record.renderTestExecutableBinding rightSchemaExecutable)
              admittedSchema <- Loader.judgeProjectDhallAssertionThroughIn root "328.1" schemaAssignment
              case admittedSchema of
                Proven _ -> pure ()
                other -> assertFailure ("expected full schema assertion admission: " <> show other)
              case Evidence.observeObligation Evidence.emptyEvidenceIndex ProjectDhallAssertion of
                Unproven _ -> pure ()
                other -> assertFailure ("missing schema projection passed: " <> show other)
              Evidence.observeObligation
                Evidence.emptyEvidenceIndex {Evidence.indexProjectDhallAssertion = Just admittedSchema}
                ProjectDhallAssertion
                @?= admittedSchema
              reportAtSchema <-
                Loader.loadProductStatusReportThroughIn root "328.1" >>= either (assertFailure . Text.unpack) pure
              let schemaRefusals report =
                    [ refusal
                    | projection <- reportProjections report
                    , projectionSprint projection == "328.1"
                    , refusal <- Evidence.projectionOpen projection
                    , refusalObligation refusal == ProjectDhallAssertion
                    ]
              schemaRefusals reportAtSchema @?= []
              missingSchemaCase <-
                either
                  (assertFailure . Text.unpack)
                  pure
                  (Record.mkObservedInventory codeStamp (schemaEntries False (digestOf 'a')))
              ByteString.writeFile schemaInventory (Record.renderObservedInventory missingSchemaCase)
              Loader.judgeProjectDhallAssertionThroughIn root "328.1" schemaAssignment >>= refused
              missingSchemaReport <-
                Loader.loadProductStatusReportThroughIn root "328.1" >>= either (assertFailure . Text.unpack) pure
              assertBool
                "missing schema assertion is visible in status"
                (not (null (schemaRefusals missingSchemaReport)))
              ByteString.writeFile schemaInventory (Record.renderObservedInventory listedSchema)
              ByteString.writeFile schema "schema changed after capture"
              Loader.loadProjectDhallEvidenceThroughIn root "328.1" schemaAssignment >>= refused
              filesystemEarly <-
                ValidationEvidence.captureFilesystemBaselineWith
                  (error "selected scope must not probe filesystem")
                  (error "selected scope must not touch filesystem candidate")
                  (Just LinuxCPU)
                  ["jitml-unit"]
                  False
              case filesystemEarly of
                Nothing -> pure ()
                _ -> assertFailure "selected scope captured filesystem evidence"
              filesystemName <- case Record.filesystemBindingFileName JitmlUnit of
                Just name -> pure name
                Nothing -> assertFailure "missing unit filesystem binding name"
              let filesystemCandidate = root </> filesystemName
              ByteString.writeFile filesystemCandidate "stale"
              ignoredSelection <-
                ValidationEvidence.captureFilesystemBaselineWith
                  (error "selected run must not probe")
                  root
                  (Just LinuxCPU)
                  ["jitml-unit"]
                  False
              case ignoredSelection of
                Nothing -> pure ()
                _ -> assertFailure "selected run captured filesystem evidence"
              ByteString.readFile filesystemCandidate >>= (@?= "stale")
              failedCapture <-
                ValidationEvidence.captureFilesystemBaselineWith
                  (pure (Left "probe failed"))
                  root
                  (Just LinuxCPU)
                  ["jitml-unit"]
                  True
              case failedCapture of
                Just (Left reason) -> reason @?= "probe failed"
                _ -> assertFailure "failed filesystem probe was not reported"
              doesFileExist filesystemCandidate >>= (@?= False)
              ByteString.writeFile filesystemCandidate "stale"
              assertBool
                "full live unit can bind filesystem"
                (isRight (Record.mkFilesystemBinding (digestOf 'a') (digestOf 'a') liveUnitRecord))
              assertBool
                "selected live unit cannot bind filesystem"
                (isLeft (Record.mkFilesystemBinding (digestOf 'a') (digestOf 'a') selectedLiveUnitRecord))
              let filesystemOutput = Record.filesystemTestMarker <> digestOf 'a' <> "\nAll 1 tests passed\n"
                  filesystemJournal =
                    Report.appendInvocation
                      Report.emptyInvocationJournal
                      (Report.passedInvocation "jitml-unit" (transcriptFixture liveUnitCommand filesystemOutput ""))
              filesystemCapture <-
                ValidationEvidence.captureFilesystemBaselineWith
                  (pure (Right (digestOf 'a')))
                  root
                  (Just LinuxCPU)
                  ["jitml-unit"]
                  True
              doesFileExist filesystemCandidate >>= (@?= False)
              filesystemReports <- collectingReports $ \report ->
                ValidationEvidence.writeFilesystemBindingsWith
                  report
                  (pure (Right (digestOf 'a')))
                  (pure (Right fixtureStamp))
                  root
                  filesystemCapture
                  (Just (Right baselineFixture))
                  filesystemJournal
              filesystemReports @?= []
              filesystemBytes <- ByteString.readFile filesystemCandidate
              case ValidationEvidence.invocationRecords baselineFixture filesystemJournal of
                Right issued : _ ->
                  assertBool "filesystem binding matches full unit record" $
                    isRight (Record.admitFilesystemBinding issued (digestOf 'a') filesystemBytes)
                _ -> assertFailure "expected passing filesystem record"
              filesystemAgain <-
                ValidationEvidence.captureFilesystemBaselineWith
                  (pure (Right (digestOf 'a')))
                  root
                  (Just LinuxCPU)
                  ["jitml-unit"]
                  True
              filesystemFailures <- collectingReports $ \report ->
                ValidationEvidence.writeFilesystemBindingsWith
                  report
                  (pure (Right (digestOf 'b')))
                  (pure (Right fixtureStamp))
                  root
                  filesystemAgain
                  (Just (Right baselineFixture))
                  filesystemJournal
              assertBool "changed filesystem identity is reported" (not (null filesystemFailures))
              doesFileExist filesystemCandidate >>= (@?= False)
              noMarkerPreparation <-
                ValidationEvidence.captureFilesystemBaselineWith
                  (pure (Right (digestOf 'a')))
                  root
                  (Just LinuxCPU)
                  ["jitml-unit"]
                  True
              noMarkerReports <- collectingReports $ \report ->
                ValidationEvidence.writeFilesystemBindingsWith
                  report
                  (pure (Right (digestOf 'a')))
                  (pure (Right fixtureStamp))
                  root
                  noMarkerPreparation
                  (Just (Right baselineFixture))
                  journalFixture
              assertBool "missing test-process filesystem marker is reported" (not (null noMarkerReports))
              doesFileExist filesystemCandidate >>= (@?= False)
              executableName <- case Record.testExecutableBindingFileName JitmlUnit of
                Just name -> pure name
                Nothing -> assertFailure "missing unit test executable binding name"
              let executableCandidate = root </> executableName
                  executableOutput = Record.inventoryTestMarker <> digestOf 'a' <> "\nAll 1 tests passed\n"
                  executableJournal =
                    Report.appendInvocation
                      Report.emptyInvocationJournal
                      (Report.passedInvocation "jitml-unit" (transcriptFixture "cabal test jitml-unit" executableOutput ""))
                  observeExecutable _ = pure (Right ("/fixture/unit", digestOf 'a'))
              ByteString.writeFile executableCandidate "stale"
              selectedPreparation <-
                ValidationEvidence.prepareTestExecutableCaptureIn root (Just LinuxCPU) ["jitml-unit"] False
              case selectedPreparation of
                Nothing -> pure ()
                _ -> assertFailure "selected run prepared a full executable binding"
              ByteString.readFile executableCandidate >>= (@?= "stale")
              executablePreparation <-
                ValidationEvidence.prepareTestExecutableCaptureIn root (Just LinuxCPU) ["jitml-unit"] True
              doesFileExist executableCandidate >>= (@?= False)
              executableCapture <-
                ValidationEvidence.captureTestExecutableBaselineWith observeExecutable executablePreparation
              executableReports <- collectingReports $ \report ->
                ValidationEvidence.writeTestExecutableBindingsWith
                  report
                  observeExecutable
                  (pure (Right fixtureStamp))
                  root
                  executableCapture
                  (Just (Right baselineFixture))
                  executableJournal
              executableReports @?= []
              executableBytes <- ByteString.readFile executableCandidate
              case ValidationEvidence.invocationRecords baselineFixture executableJournal of
                [Right issued] ->
                  assertBool "captured executable binds the exact record" $
                    isRight (Record.admitTestExecutableBinding issued (digestOf 'a') executableBytes)
                _ -> assertFailure "expected passing executable record"
              changedPreparation <-
                ValidationEvidence.prepareTestExecutableCaptureIn root (Just LinuxCPU) ["jitml-unit"] True
              changedCapture <-
                ValidationEvidence.captureTestExecutableBaselineWith observeExecutable changedPreparation
              changedReports <- collectingReports $ \report ->
                ValidationEvidence.writeTestExecutableBindingsWith
                  report
                  (\_ -> pure (Right ("/fixture/replaced", digestOf 'a')))
                  (pure (Right fixtureStamp))
                  root
                  changedCapture
                  (Just (Right baselineFixture))
                  executableJournal
              assertBool "changed executable path is reported" (not (null changedReports))
              doesFileExist executableCandidate >>= (@?= False)
            withSystemTempDirectory "jitml-repository-scan-epoch" $ \root -> do
              computeRepositoryScanStampIn root >>= \value -> assertBool "missing scan roots refuse" (isLeft value)
              forM_ ["app", "src", "test"] (createDirectoryIfMissing True . (root </>))
              computeRepositoryScanStampIn root >>= \value -> assertBool "empty scan refuses" (isLeft value)
              let source = root </> "app" </> "Main.hs"
                  hidden = root </> "src" </> ".hidden.hs"
                  ignored = root </> "src" </> "notes.txt"
                  linked = root </> "test" </> "linked.hs"
              ByteString.writeFile source "main = pure ()\n"
              initial <- computeRepositoryScanStampIn root
              initial
                @?= Right (RepositoryScanStamp "05b5a340e2ed859ca3538d9d783f93fc5ae84ddd9d83cc00535793b000398ce0")
              ByteString.writeFile ignored "not scanned"
              computeRepositoryScanStampIn root >>= (@?= initial)
              ByteString.writeFile hidden "hidden = 1\n"
              withHidden <- computeRepositoryScanStampIn root
              assertBool "hidden Haskell source changes scan epoch" (initial /= withHidden)
              ByteString.writeFile hidden "hidden = 2\n"
              changed <- computeRepositoryScanStampIn root
              assertBool "changed source changes scan epoch" (withHidden /= changed)
              createFileLink source linked
              computeRepositoryScanStampIn root >>= \value -> assertBool "scan symlink refuses" (isLeft value)
              removeFile linked
              computeRepositoryScanStampIn root >>= (@?= changed)
              scanStamp <- either (assertFailure . Text.unpack) pure changed
              createDirectoryIfMissing True (root </> "gen")
              writeTree root [("cabal.project", "fixture\n"), ("jitml.cabal", "fixture\n")]
              codeStamp <- computeSourceStampIn root >>= either (assertFailure . Text.unpack) pure
              let baseline = baselineFixture {ValidationEvidence.baselineSource = codeStamp}
                  scanJournal =
                    Report.appendInvocation
                      Report.emptyInvocationJournal
                      ( Report.passedInvocation
                          "jitml-model-convergence"
                          (transcriptFixture "cabal test jitml-model-convergence" "All 1 tests passed\n" "")
                      )
                  candidate = root </> Record.repositoryScanBindingFileName
                  recordDir = root </> Record.committedValidationDirectory
                  bindingDir = root </> "DEVELOPMENT_PLAN" </> "attestations" </> "validation-repository-scan"
                  recordPath = recordDir </> Record.validationRecordFileName JitmlModelConvergence LinuxCPU
                  bindingPath = bindingDir </> Record.repositoryScanBindingFileName
              assignment <-
                fixtureFirst
                  [ entry
                  | entry <- Loader.convergenceGuardAssertionCatalogue
                  , PlanDoc.FixtureInput "convergence:repository-scan" "repository-scan"
                      `elem` PlanDoc.assertionInputs entry
                  ]
              let refused result = case result of
                    Unproven _ -> pure ()
                    other -> assertFailure ("expected scan input refusal: " <> show other)
              selected <-
                ValidationEvidence.captureRepositoryScanBaselineWith
                  (error "selected scan read")
                  (error "selected scan candidate")
                  (Just LinuxCPU)
                  ["jitml-model-convergence"]
                  False
              case selected of
                Nothing -> pure ()
                _ -> assertFailure "selected run acquired scan epoch"
              ByteString.writeFile candidate "stale"
              captured <-
                ValidationEvidence.captureRepositoryScanBaselineWith
                  (pure (Right scanStamp))
                  root
                  (Just LinuxCPU)
                  ["jitml-model-convergence"]
                  True
              doesFileExist candidate >>= (@?= False)
              reports <- collectingReports $ \report ->
                ValidationEvidence.writeRepositoryScanBindingWith
                  report
                  (pure (Right scanStamp))
                  (pure (Right codeStamp))
                  root
                  captured
                  (Just (Right baseline))
                  scanJournal
              reports @?= []
              bindingBytes <- ByteString.readFile candidate
              record <- case ValidationEvidence.invocationRecords baseline scanJournal of
                [Right issued] -> pure issued
                _ -> assertFailure "expected passing convergence record"
              proof <-
                either
                  (assertFailure . Text.unpack)
                  pure
                  (Record.mkRepositoryScanBinding scanStamp scanStamp record)
              Record.admitRepositoryScanBinding record scanStamp bindingBytes @?= Right proof
              assertBool
                "changed scan cannot bind"
                (isLeft (Record.mkRepositoryScanBinding scanStamp (RepositoryScanStamp (digestOf 'f')) record))
              assertBool
                "noncanonical scan binding refuses"
                (isLeft (Record.admitRepositoryScanBinding record scanStamp (bindingBytes <> " ")))
              let selectedRecord =
                    mkRecord
                      JitmlModelConvergence
                      LinuxCPU
                      "cabal test jitml-model-convergence --test-options='-p subset'"
                      codeStamp
                      passedEvidence
                  failedRecord =
                    mkRecord
                      JitmlModelConvergence
                      LinuxCPU
                      "cabal test jitml-model-convergence"
                      codeStamp
                      (EvidenceFailed (Record.FailedEvidence (Just 1) (Just "failed") (Just "") Nothing))
                  liveCommand = renderSubprocess (underNice (subprocess "cabal" ["test", "jitml-model-convergence"]))
                  liveRecord = mkRecord JitmlModelConvergence LinuxCPU liveCommand codeStamp passedEvidence
                  foreignRecord =
                    mkRecord
                      JitmlModelConvergence
                      AppleSilicon
                      "cabal test jitml-model-convergence"
                      codeStamp
                      passedEvidence
              assertBool
                "selected convergence cannot bind scan"
                (isLeft (Record.mkRepositoryScanBinding scanStamp scanStamp selectedRecord))
              assertBool
                "failed convergence cannot bind scan"
                (isLeft (Record.mkRepositoryScanBinding scanStamp scanStamp failedRecord))
              assertBool
                "live full convergence can bind scan"
                (isRight (Record.mkRepositoryScanBinding scanStamp scanStamp liveRecord))
              assertBool
                "foreign lane cannot bind scan"
                (isLeft (Record.mkRepositoryScanBinding scanStamp scanStamp foreignRecord))
              changedCapture <-
                ValidationEvidence.captureRepositoryScanBaselineWith
                  (pure (Right scanStamp))
                  root
                  (Just LinuxCPU)
                  ["jitml-model-convergence"]
                  True
              changedReports <- collectingReports $ \report ->
                ValidationEvidence.writeRepositoryScanBindingWith
                  report
                  (pure (Right (RepositoryScanStamp (digestOf 'f'))))
                  (pure (Right codeStamp))
                  root
                  changedCapture
                  (Just (Right baseline))
                  scanJournal
              assertBool "changed scan is reported" (not (null changedReports))
              doesFileExist candidate >>= (@?= False)
              Loader.loadRepositoryScanEvidenceThroughIn (error "early scan read") "290.3" assignment >>= refused
              Loader.loadRepositoryScanEvidenceThroughIn
                (error "forged scan read")
                "329.1"
                (assignment {PlanDoc.assertionIdentity = "forged"})
                >>= refused
              createDirectoryIfMissing True recordDir
              createDirectoryIfMissing True bindingDir
              ByteString.writeFile recordPath (Record.renderValidationRecord record)
              Loader.loadRepositoryScanEvidenceThroughIn root "329.1" assignment >>= refused
              ByteString.writeFile bindingPath bindingBytes
              Loader.loadRepositoryScanEvidenceThroughIn root "329.1" assignment >>= \case
                Proven _ -> pure ()
                other -> assertFailure ("expected scan input admission: " <> show other)
              Loader.judgeRepositoryScanAssertionThroughIn root "329.1" assignment >>= refused
              Loader.loadRepositoryScanAssertionsThroughIn (error "early scan aggregate read") "290.3"
                >>= (@?= Right Nothing)
              let scanCases =
                    [ PlanDoc.assertionIdentity entry
                    | entry <- Loader.convergenceGuardAssertionCatalogue
                    , PlanDoc.FixtureInput "convergence:repository-scan" "repository-scan"
                        `elem` PlanDoc.assertionInputs entry
                    ]
                  inventoryEntries cases executable =
                    [ Record.InventoryEntry
                        gate
                        executable
                        (if gate == JitmlModelConvergence then cases else [Record.renderValidationGate gate <> ".fixture"])
                    | gate <- Record.allValidationGates
                    ]
                  inventoryPath = recordDir </> Record.observedInventoryFileName
                  executableDir = root </> "DEVELOPMENT_PLAN" </> "attestations" </> "validation-test-executable"
              length scanCases @?= 5
              inventory <-
                either
                  (assertFailure . Text.unpack)
                  pure
                  (Record.mkObservedInventory codeStamp (inventoryEntries scanCases (digestOf 'a')))
              ByteString.writeFile inventoryPath (Record.renderObservedInventory inventory)
              Loader.judgeRepositoryScanAssertionThroughIn root "329.1" assignment >>= refused
              executableProof <-
                either
                  (assertFailure . Text.unpack)
                  pure
                  (Record.mkTestExecutableBinding (digestOf 'a') (digestOf 'a') (digestOf 'a') record)
              executableName <- case Record.testExecutableBindingFileName JitmlModelConvergence of
                Just name -> pure name
                Nothing -> assertFailure "missing convergence executable binding name"
              createDirectoryIfMissing True executableDir
              ByteString.writeFile
                (executableDir </> executableName)
                (Record.renderTestExecutableBinding executableProof)
              Loader.judgeRepositoryScanAssertionThroughIn root "329.1" assignment >>= \case
                Proven _ -> pure ()
                other -> assertFailure ("expected scan assertion proof: " <> show other)
              Loader.loadRepositoryScanAssertionsThroughIn root "329.1" >>= \case
                Right (Just (Proven _)) -> pure ()
                other -> assertFailure ("expected scan aggregate proof: " <> show other)
              case Evidence.observeObligation Evidence.emptyEvidenceIndex RepositoryScanAssertions of
                Unproven _ -> pure ()
                other -> assertFailure ("missing scan obligation must refuse: " <> show other)
              incomplete <-
                either
                  (assertFailure . Text.unpack)
                  pure
                  (Record.mkObservedInventory codeStamp (inventoryEntries (dropFirst scanCases) (digestOf 'a')))
              ByteString.writeFile inventoryPath (Record.renderObservedInventory incomplete)
              Loader.loadRepositoryScanAssertionsThroughIn root "329.1" >>= \case
                Right (Just (Unproven _)) -> pure ()
                other -> assertFailure ("expected missing scan case refusal: " <> show other)
              ByteString.writeFile inventoryPath (Record.renderObservedInventory inventory)
              ByteString.writeFile hidden "hidden = changed after capture\n"
              Loader.loadRepositoryScanEvidenceThroughIn root "329.1" assignment >>= refused
              Loader.judgeRepositoryScanAssertionThroughIn root "329.1" assignment >>= refused
            withSystemTempDirectory "jitml-plan-document-epoch" $ \root -> do
              computePlanDocumentStampIn root >>= \value -> assertBool "missing plan directory refuses" (isLeft value)
              createDirectoryIfMissing True (root </> "DEVELOPMENT_PLAN")
              ByteString.writeFile (root </> "README.md") "readme\n"
              computePlanDocumentStampIn root >>= \value -> assertBool "missing index refuses" (isLeft value)
              let index = root </> "DEVELOPMENT_PLAN" </> "ordered-execution-plan.md"
                  hidden = root </> "DEVELOPMENT_PLAN" </> ".hidden.md"
                  link = root </> "DEVELOPMENT_PLAN" </> "linked.md"
              ByteString.writeFile index "index\n"
              initial <- computePlanDocumentStampIn root
              initial
                @?= Right (PlanDocumentStamp "5be5b5be1c2ef6c1468e863214837b73c515602b3198a3b83e969d74d4dca994")
              createDirectoryIfMissing True (root </> "DEVELOPMENT_PLAN" </> "attestations")
              ByteString.writeFile (root </> "DEVELOPMENT_PLAN" </> "attestations" </> "record.json") "evidence"
              computePlanDocumentStampIn root >>= (@?= initial)
              ByteString.writeFile hidden "hidden\n"
              withHidden <- computePlanDocumentStampIn root
              assertBool "hidden Markdown changes the plan epoch" (initial /= withHidden)
              ByteString.writeFile index "changed\n"
              changed <- computePlanDocumentStampIn root
              assertBool "plan content changes the epoch" (changed /= withHidden)
              ByteString.writeFile (root </> "README.md") "changed readme\n"
              changedReadme <- computePlanDocumentStampIn root
              assertBool "README changes the epoch" (changedReadme /= changed)
              createFileLink index link
              computePlanDocumentStampIn root >>= \value -> assertBool "linked plan document refuses" (isLeft value)
              removeFile link
              computePlanDocumentStampIn root >>= (@?= changedReadme)
              original <- either (assertFailure . Text.unpack) pure initial
              current <- either (assertFailure . Text.unpack) pure changedReadme
              let record = mkRecord JitmlUnit LinuxCPU "cabal test jitml-unit" fixtureStamp passedEvidence
                  otherRecord = mkRecord JitmlUnit LinuxCPU "cabal test jitml-unit --other" fixtureStamp passedEvidence
                  selected =
                    mkRecord
                      JitmlUnit
                      LinuxCPU
                      "cabal test jitml-unit --test-options='-p fixture'"
                      fixtureStamp
                      passedEvidence
              assertBool
                "changed plan cannot be bound"
                (isLeft (Record.mkPlanDocumentBinding original current record))
              assertBool
                "selected unit run cannot bind a plan"
                (isLeft (Record.mkPlanDocumentBinding original original selected))
              binding <-
                either (assertFailure . Text.unpack) pure (Record.mkPlanDocumentBinding original original record)
              let encoded = Record.renderPlanDocumentBinding binding
              Record.admitPlanDocumentBinding record original encoded @?= Right binding
              assertBool "changed plan refuses" (isLeft (Record.admitPlanDocumentBinding record current encoded))
              assertBool
                "different record refuses"
                (isLeft (Record.admitPlanDocumentBinding otherRecord original encoded))
              assertBool
                "noncanonical binding refuses"
                (isLeft (Record.admitPlanDocumentBinding record original (encoded <> " ")))
              assignment <-
                fixtureFirst
                  [ entry
                  | entry <- Loader.reviewedStatusLoaderAssertionCatalogue
                  , PlanDoc.FixtureInput "plan:phase-documents" "plan-documents" `elem` PlanDoc.assertionInputs entry
                  ]
              let refused result = case result of
                    Unproven _ -> pure ()
                    other -> assertFailure ("expected plan input refusal: " <> show other)
              Loader.loadPlanDocumentEvidenceThroughIn (error "early plan read") "290.3" assignment >>= refused
              Loader.loadPlanDocumentEvidenceThroughIn
                (error "forged plan read")
                "328.1"
                (assignment {PlanDoc.assertionInputs = []})
                >>= refused
              selectedCapture <-
                ValidationEvidence.capturePlanDocumentBaselineWith
                  (error "selected plan read")
                  (error "selected plan candidate")
                  (Just LinuxCPU)
                  ["jitml-unit"]
                  False
              case selectedCapture of
                Nothing -> pure ()
                _ -> assertFailure "selected run captured plan epoch"
              forM_ ["app", "gen", "src", "test"] (createDirectoryIfMissing True . (root </>))
              writeTree root [("cabal.project", "fixture\n"), ("jitml.cabal", "fixture\n")]
              codeStamp <- computeSourceStampIn root >>= either (assertFailure . Text.unpack) pure
              let baseline = baselineFixture {ValidationEvidence.baselineSource = codeStamp}
                  candidate = root </> Record.planDocumentBindingFileName JitmlUnit LinuxCPU
                  recordDir = root </> Record.committedValidationDirectory
                  bindingDir = root </> "DEVELOPMENT_PLAN" </> "attestations" </> "validation-plan"
                  recordPath = recordDir </> Record.validationRecordFileName JitmlUnit LinuxCPU
                  bindingPath = bindingDir </> Record.planDocumentBindingFileName JitmlUnit LinuxCPU
              ByteString.writeFile candidate "stale"
              captured <-
                ValidationEvidence.capturePlanDocumentBaselineWith
                  (pure (Right current))
                  root
                  (Just LinuxCPU)
                  ["jitml-unit"]
                  True
              doesFileExist candidate >>= (@?= False)
              reports <- collectingReports $ \report ->
                ValidationEvidence.writePlanDocumentBindingWith
                  report
                  (pure (Right current))
                  (pure (Right codeStamp))
                  root
                  captured
                  (Just (Right baseline))
                  journalFixture
              reports @?= []
              bytes <- ByteString.readFile candidate
              issued <- case ValidationEvidence.invocationRecords baseline journalFixture of
                Right value : _ -> pure value
                _ -> assertFailure "expected passing unit record"
              assertBool
                "captured plan binds issued record"
                (isRight (Record.admitPlanDocumentBinding issued current bytes))
              createDirectoryIfMissing True recordDir
              createDirectoryIfMissing True bindingDir
              ByteString.writeFile recordPath (Record.renderValidationRecord issued)
              ByteString.writeFile bindingPath bytes
              Loader.loadPlanDocumentEvidenceThroughIn root "328.1" assignment >>= \case
                Proven _ -> pure ()
                other -> assertFailure ("expected plan input proof: " <> show other)
              let probe = ValidationEvidence.probeLocalFilesystemIn root
                  documentCases =
                    [ entry
                    | entry <- Loader.reviewedStatusLoaderAssertionCatalogue
                    , any
                        (\case PlanDoc.FixtureInput _ source -> source `elem` ["plan-documents", "legacy-ledger"]; _ -> False)
                        (PlanDoc.assertionInputs entry)
                    ]
              negativeCase <-
                fixtureFirst
                  [ entry
                  | entry <- Loader.negativeLocalAssertionCatalogue
                  , PlanDoc.assertionClass entry == PlanDoc.HermeticAssertion
                  , [_] <- [PlanDoc.assertionInputs entry]
                  ]
              let hasTemporaryFilesystem entry = case PlanDoc.assertionInputs entry of
                    [ PlanDoc.FixtureInput _ "candidate"
                      , PlanDoc.RuntimeInput LinuxCPU "local:posix-temporary-filesystem" "candidate"
                      ] -> True
                    _ -> False
              negativeFilesystemCase <-
                fixtureFirst (filter hasTemporaryFilesystem Loader.negativeLocalAssertionCatalogue)
              unitFilesystemCase <-
                fixtureFirst (filter hasTemporaryFilesystem Loader.unitLocalAssertionCatalogue)
              let negativeInventoryCases =
                    [ PlanDoc.assertionIdentity entry
                    | entry <- Loader.registeredObservedAssertionCatalogue
                    , PlanDoc.assertionTranscript entry == PlanDoc.FullAssertion JitmlNegativeControls LinuxCPU
                    ]
                  inventoryEntries cases =
                    [ Record.InventoryEntry
                        gate
                        (digestOf 'a')
                        ( if gate == JitmlUnit
                            then cases
                            else
                              if gate == JitmlNegativeControls
                                then negativeInventoryCases
                                else [Record.renderValidationGate gate <> ".fixture"]
                        )
                    | gate <- Record.allValidationGates
                    ]
                  inventoryPath = recordDir </> Record.observedInventoryFileName
                  executableDir = root </> "DEVELOPMENT_PLAN" </> "attestations" </> "validation-test-executable"
                  filesystemDir = root </> "DEVELOPMENT_PLAN" </> "attestations" </> "validation-filesystem"
                  filesystemPath = filesystemDir </> "jitml-unit.linux-cpu.filesystem.json"
              length documentCases @?= 3
              Loader.loadObservedLocalAssertionsThroughWith
                (error "future local batch probe")
                (error "future local batch root")
                "290.3"
                JitmlNegativeControls
                >>= (@?= Right Nothing)
              Loader.judgeObservedAssertionThroughWith
                (error "future temporary-filesystem probe")
                (error "future temporary-filesystem root")
                "290.3"
                (PlanDoc.assertionIdentity negativeFilesystemCase)
                >>= refused
              Loader.judgeStatusDocumentAssertionThroughWith
                (error "early filesystem probe")
                (error "early root")
                "290.3"
                assignment
                >>= refused
              Loader.judgeObservedAssertionThroughWith
                (error "early observed filesystem probe")
                (error "early observed root")
                "290.3"
                (PlanDoc.assertionIdentity assignment)
                >>= refused
              Loader.judgeObservedAssertionThroughWith
                (error "unknown observed filesystem probe")
                (error "unknown observed root")
                "328.1"
                "not-a-registered-assertion"
                >>= refused
              unsupported <- fixtureFirst Loader.unitProductPlanAssertionCatalogue
              localCase <-
                fixtureFirst
                  [ entry
                  | entry <- Loader.reviewedStatusLoaderAssertionCatalogue
                  , PlanDoc.assertionInputs entry
                      == [PlanDoc.FixtureInput "unit:status-loader-constructed-inputs" "candidate"]
                  ]
              Loader.observedAssertionRouteCounts [localCase, unsupported] @?= (2, 1, 1)
              case Loader.judgeObservedRouteCoverage (proven "independent inventory") [localCase] of
                Proven _ -> pure ()
                other -> assertFailure ("supported route should admit covered inventory: " <> show other)
              case Loader.judgeObservedRouteCoverage (proven "independent inventory") [localCase, unsupported] of
                Unproven _ -> pure ()
                other -> assertFailure ("unsupported route must refuse: " <> show other)
              case Loader.judgeObservedRouteCoverage (proven "independent inventory") [] of
                Unproven _ -> pure ()
                other -> assertFailure ("empty route catalogue must refuse: " <> show other)
              case Loader.judgeObservedRouteCoverage (unproven (Missing "inventory")) [localCase] of
                Unproven _ -> pure ()
                other -> assertFailure ("missing independent inventory must refuse: " <> show other)
              Loader.judgeObservedAssertionThroughWith
                (error "unsupported observed filesystem probe")
                (error "unsupported observed root")
                "328.1"
                (PlanDoc.assertionIdentity unsupported)
                >>= refused
              Loader.loadStatusDocumentAssertionsThroughWith
                (error "early aggregate probe")
                (error "early aggregate root")
                "290.3"
                >>= (@?= Right Nothing)
              Loader.judgeStatusDocumentAssertionThroughWith
                (error "forged filesystem probe")
                (error "forged root")
                "328.1"
                (assignment {PlanDoc.assertionInputs = []})
                >>= refused
              identity <- probe >>= either (assertFailure . Text.unpack) pure
              inventory <-
                either (assertFailure . Text.unpack) pure $
                  Record.mkObservedInventory
                    codeStamp
                    (inventoryEntries (fmap PlanDoc.assertionIdentity (localCase : unitFilesystemCase : documentCases)))
              ByteString.writeFile inventoryPath (Record.renderObservedInventory inventory)
              executableProof <-
                either (assertFailure . Text.unpack) pure $
                  Record.mkTestExecutableBinding (digestOf 'a') (digestOf 'a') (digestOf 'a') issued
              executableName <-
                maybe
                  (assertFailure "missing unit executable binding name")
                  pure
                  (Record.testExecutableBindingFileName JitmlUnit)
              createDirectoryIfMissing True executableDir
              createDirectoryIfMissing True filesystemDir
              ByteString.writeFile
                (executableDir </> executableName)
                (Record.renderTestExecutableBinding executableProof)
              let negativeRecord =
                    mkRecord
                      JitmlNegativeControls
                      LinuxCPU
                      "cabal test jitml-negative-controls"
                      codeStamp
                      passedEvidence
                  negativeRecordPath = recordDir </> Record.validationRecordFileName JitmlNegativeControls LinuxCPU
              negativeProof <-
                either (assertFailure . Text.unpack) pure $
                  Record.mkTestExecutableBinding (digestOf 'a') (digestOf 'a') (digestOf 'a') negativeRecord
              negativeExecutableName <-
                maybe
                  (assertFailure "missing negative executable binding name")
                  pure
                  (Record.testExecutableBindingFileName JitmlNegativeControls)
              ByteString.writeFile negativeRecordPath (Record.renderValidationRecord negativeRecord)
              ByteString.writeFile
                (executableDir </> negativeExecutableName)
                (Record.renderTestExecutableBinding negativeProof)
              let negativeFilesystemPath = filesystemDir </> "jitml-negative-controls.linux-cpu.filesystem.json"
              Loader.judgeObservedAssertionThroughWith
                probe
                root
                "328.2"
                (PlanDoc.assertionIdentity negativeFilesystemCase)
                >>= refused
              missingFilesystemBatch <-
                Loader.loadObservedLocalAssertionsThroughWith probe root "328.2" JitmlNegativeControls
              case missingFilesystemBatch of
                Right (Just results) -> do
                  case lookup (PlanDoc.assertionIdentity negativeCase) results of
                    Just Proven {} -> pure ()
                    other -> assertFailure ("source-local case needs no filesystem: " <> show other)
                  case lookup (PlanDoc.assertionIdentity negativeFilesystemCase) results of
                    Just Unproven {} -> pure ()
                    other -> assertFailure ("missing filesystem must refuse: " <> show other)
                other -> assertFailure ("expected local batch: " <> show other)
              negativeFilesystemProof <-
                either
                  (assertFailure . Text.unpack)
                  pure
                  (Record.mkFilesystemBinding identity identity negativeRecord)
              ByteString.writeFile negativeFilesystemPath (Record.renderFilesystemBinding negativeFilesystemProof)
              Loader.judgeObservedAssertionThroughWith
                probe
                root
                "328.2"
                (PlanDoc.assertionIdentity negativeFilesystemCase)
                >>= \case
                  Proven _ -> pure ()
                  other -> assertFailure ("expected negative filesystem assertion proof: " <> show other)
              Loader.loadObservedLocalAssertionsThroughWith probe root "328.2" JitmlNegativeControls >>= \case
                Right (Just results) -> do
                  assertBool "local batch includes both input classes" (length results > 2)
                  assertBool
                    "every registered local batch case is proven"
                    (all (\(_, result) -> case result of Proven {} -> True; _ -> False) results)
                  firstResult <- fixtureFirst results
                  let obligation = ObservedLocalAssertions JitmlNegativeControls
                      oneProof = snd firstResult
                      admittedIndex =
                        Evidence.emptyEvidenceIndex
                          { indexObservedLocalAssertions = Map.singleton JitmlNegativeControls oneProof
                          }
                  case Evidence.observeObligation Evidence.emptyEvidenceIndex obligation of
                    Unproven _ -> pure ()
                    other -> assertFailure ("absent observed-local batch must refuse: " <> show other)
                  Evidence.observeObligation admittedIndex obligation @?= oneProof
                  case Evidence.observeObligation admittedIndex (ObservedLocalAssertions JitmlUnit) of
                    Unproven _ -> pure ()
                    other -> assertFailure ("another stanza cannot reuse the batch: " <> show other)
                other -> assertFailure ("expected complete local batch: " <> show other)
              Loader.loadObservedLocalAssertionsThroughWith
                (pure (Right (digestOf 'f')))
                root
                "328.2"
                JitmlNegativeControls
                >>= \case
                  Right (Just results) -> do
                    case lookup (PlanDoc.assertionIdentity negativeCase) results of
                      Just Proven {} -> pure ()
                      other -> assertFailure ("source-local case must remain proven: " <> show other)
                    case lookup (PlanDoc.assertionIdentity negativeFilesystemCase) results of
                      Just Unproven {} -> pure ()
                      other -> assertFailure ("stale filesystem must refuse: " <> show other)
                  other -> assertFailure ("expected stale-filesystem batch: " <> show other)
              firstObservation <- newIORef True
              let changingProbe = do
                    first <- atomicModifyIORef' firstObservation (\seen -> (not seen, seen))
                    pure (Right (if first then identity else digestOf 'f'))
              Loader.loadObservedLocalAssertionsThroughWith changingProbe root "328.2" JitmlNegativeControls >>= \case
                Right (Just results) -> case lookup (PlanDoc.assertionIdentity negativeFilesystemCase) results of
                  Just Unproven {} -> pure ()
                  other -> assertFailure ("changing filesystem must refuse: " <> show other)
                other -> assertFailure ("expected changing-filesystem batch: " <> show other)
              let fullUnitCases = fmap PlanDoc.assertionIdentity (localCase : unitFilesystemCase : documentCases)
                  omitNegative entry
                    | Record.inventoryEntryGate entry == JitmlNegativeControls =
                        entry
                          { Record.inventoryEntryCases =
                              filter (/= PlanDoc.assertionIdentity negativeCase) (Record.inventoryEntryCases entry)
                          }
                    | otherwise = entry
              incompleteBatchInventory <-
                either (assertFailure . Text.unpack) pure $
                  Record.mkObservedInventory codeStamp (fmap omitNegative (inventoryEntries fullUnitCases))
              ByteString.writeFile inventoryPath (Record.renderObservedInventory incompleteBatchInventory)
              Loader.loadObservedLocalAssertionsThroughWith probe root "328.2" JitmlNegativeControls >>= \case
                Right (Just results) ->
                  assertBool
                    "omitted case refuses entire local batch"
                    (all (\(_, result) -> case result of Unproven {} -> True; _ -> False) results)
                other -> assertFailure ("expected omitted-case refusal: " <> show other)
              ByteString.writeFile inventoryPath (Record.renderObservedInventory inventory)
              Loader.judgeObservedAssertionThroughWith
                (pure (Right (digestOf 'f')))
                root
                "328.2"
                (PlanDoc.assertionIdentity negativeFilesystemCase)
                >>= refused
              Loader.judgeObservedAssertionThroughWith probe root "328.2" (PlanDoc.assertionIdentity negativeCase) >>= \case
                Proven _ -> pure ()
                other -> assertFailure ("expected negative source-local assertion proof: " <> show other)
              let changedNegative =
                    mkRecord
                      JitmlNegativeControls
                      LinuxCPU
                      "/usr/bin/cabal test jitml-negative-controls"
                      codeStamp
                      passedEvidence
              ByteString.writeFile negativeRecordPath (Record.renderValidationRecord changedNegative)
              Loader.judgeObservedAssertionThroughWith probe root "328.2" (PlanDoc.assertionIdentity negativeCase)
                >>= refused
              Loader.judgeObservedAssertionThroughWith
                probe
                root
                "328.2"
                (PlanDoc.assertionIdentity negativeFilesystemCase)
                >>= refused
              ByteString.writeFile negativeRecordPath (Record.renderValidationRecord negativeRecord)
              Loader.judgeStatusDocumentAssertionThroughWith probe root "328.1" assignment >>= refused
              filesystemProof <-
                either (assertFailure . Text.unpack) pure (Record.mkFilesystemBinding identity identity issued)
              ByteString.writeFile filesystemPath (Record.renderFilesystemBinding filesystemProof)
              Loader.judgeObservedAssertionThroughWith
                probe
                root
                "328.1"
                (PlanDoc.assertionIdentity unitFilesystemCase)
                >>= \case
                  Proven _ -> pure ()
                  other -> assertFailure ("expected unit filesystem assertion proof: " <> show other)
              Loader.judgeObservedAssertionThroughWith probe root "328.1" (PlanDoc.assertionIdentity localCase) >>= \case
                Proven _ -> pure ()
                other -> assertFailure ("expected source-local assertion proof: " <> show other)
              forM_ documentCases $ \entry -> do
                outcome <- Loader.judgeStatusDocumentAssertionThroughWith probe root "328.1" entry
                case outcome of
                  Proven _ -> pure ()
                  other -> assertFailure ("expected status-document assertion proof: " <> show other)
                dispatched <-
                  Loader.judgeObservedAssertionThroughWith probe root "328.1" (PlanDoc.assertionIdentity entry)
                case dispatched of
                  Proven _ -> pure ()
                  other -> assertFailure ("expected registered observed assertion proof: " <> show other)
              Loader.loadStatusDocumentAssertionsThroughWith probe root "328.1" >>= \case
                Right (Just (Proven _)) -> pure ()
                other -> assertFailure ("expected status-document aggregate: " <> show other)
              case Evidence.observeObligation Evidence.emptyEvidenceIndex StatusDocumentAssertions of
                Unproven _ -> pure ()
                other -> assertFailure ("missing status-document obligation must refuse: " <> show other)
              incomplete <-
                either (assertFailure . Text.unpack) pure $
                  Record.mkObservedInventory
                    codeStamp
                    ( inventoryEntries
                        (fmap PlanDoc.assertionIdentity (localCase : unitFilesystemCase : dropFirst documentCases))
                    )
              ByteString.writeFile inventoryPath (Record.renderObservedInventory incomplete)
              Loader.loadStatusDocumentAssertionsThroughWith probe root "328.1" >>= \case
                Right (Just (Unproven _)) -> pure ()
                other -> assertFailure ("omitted status-document identity must refuse: " <> show other)
              ByteString.writeFile inventoryPath (Record.renderObservedInventory inventory)
              Loader.judgeStatusDocumentAssertionThroughWith (pure (Right (digestOf 'f'))) root "328.1" assignment
                >>= refused
              ByteString.writeFile index "changed after capture\n"
              Loader.loadPlanDocumentEvidenceThroughIn root "328.1" assignment >>= refused
              Loader.judgeStatusDocumentAssertionThroughWith probe root "328.1" assignment >>= refused
              recaptured <-
                ValidationEvidence.capturePlanDocumentBaselineWith
                  (pure (Right current))
                  root
                  (Just LinuxCPU)
                  ["jitml-unit"]
                  True
              staleReports <- collectingReports $ \report ->
                ValidationEvidence.writePlanDocumentBindingWith
                  report
                  (pure (Right original))
                  (pure (Right codeStamp))
                  root
                  recaptured
                  (Just (Right baseline))
                  journalFixture
              assertBool "changed plan is reported" (any (Text.isInfixOf "plan documents changed") staleReports)
              doesFileExist candidate >>= (@?= False)
            withSystemTempDirectory "jitml-config-epoch" $ \root -> do
              missing <- computeConfigStampIn root
              assertBool "missing configuration root must refuse" (isLeft missing)
              createDirectoryIfMissing True (root </> "experiments" </> "nested")
              empty <- computeConfigStampIn root
              assertBool "empty configuration tree must refuse" (isLeft empty)
              let config = root </> "experiments" </> "nested" </> "sample.dhall"
                  hidden = root </> "experiments" </> ".private"
                  link = root </> "experiments" </> "linked.dhall"
              ByteString.writeFile config "first\n"
              initial <- computeConfigStampIn root
              assertBool "ordinary configuration tree is admitted" (isRight initial)
              initial @?= Right (ConfigStamp "fa0fba975fc21f39ca748a0131f9d28af2ded6cbf2d491053e067e24d03df3e6")
              ByteString.writeFile hidden "hidden input"
              withHidden <- computeConfigStampIn root
              assertBool "hidden files affect the configuration epoch" (initial /= withHidden)
              ByteString.writeFile config "second\n"
              changed <- computeConfigStampIn root
              assertBool "configuration changes affect the epoch" (changed /= withHidden)
              ByteString.writeFile config "./outside.dhall"
              localImport <- computeConfigStampIn root
              assertBool "relative Dhall imports must refuse" (isLeft localImport)
              ByteString.writeFile config "env:SECRET"
              environmentImport <- computeConfigStampIn root
              assertBool "environment Dhall imports must refuse" (isLeft environmentImport)
              ByteString.writeFile config "https://example.com/config.dhall"
              remoteImport <- computeConfigStampIn root
              assertBool "remote Dhall imports must refuse" (isLeft remoteImport)
              ByteString.writeFile config "\"https://example.com/config.dhall\""
              urlLiteral <- computeConfigStampIn root
              assertBool "a URL string is not an import" (isRight urlLiteral)
              ByteString.writeFile config "let ="
              malformedDhall <- computeConfigStampIn root
              assertBool "malformed Dhall must refuse" (isLeft malformedDhall)
              ByteString.writeFile config "second\n"
              createFileLink config link
              linked <- computeConfigStampIn root
              assertBool "configuration symlink must refuse" (isLeft linked)
              removeFile link
              computeConfigStampIn root >>= (@?= changed)
              let record = mkRecord JitmlUnit LinuxCPU "cabal test jitml-unit" fixtureStamp passedEvidence
                  alteredRecord = mkRecord JitmlUnit LinuxCPU "cabal test jitml-unit --other" fixtureStamp passedEvidence
              case (initial, changed) of
                (Right first, Right second) -> do
                  assertBool
                    "changed configuration cannot be bound"
                    (isLeft (Record.mkConfigBinding first second record))
                  binding <- either (assertFailure . Text.unpack) pure (Record.mkConfigBinding second second record)
                  let encoded = Record.renderConfigBinding binding
                  Record.admitConfigBinding record second encoded @?= Right binding
                  assertBool
                    "a different record cannot reuse the binding"
                    (isLeft (Record.admitConfigBinding alteredRecord second encoded))
                  assertBool
                    "a stale configuration cannot reuse the binding"
                    (isLeft (Record.admitConfigBinding record first encoded))
                  assertBool
                    "noncanonical binding bytes refuse"
                    (isLeft (Record.admitConfigBinding record second (encoded <> " ")))
                  assertBool
                    "malformed digest refuses"
                    (isLeft (Record.mkConfigBinding (ConfigStamp "bad") (ConfigStamp "bad") record))
                  let notRun =
                        mkRecord JitmlUnit LinuxCPU "cabal test jitml-unit" fixtureStamp (EvidenceNotRun "prior" "failed")
                  assertBool
                    "not-run records cannot carry a passing configuration binding"
                    (isLeft (Record.mkConfigBinding second second notRun))
                  early <-
                    ValidationEvidence.captureConfigBaselineWith
                      (error "early scopes must not read config")
                      (error "early scopes must not touch candidates")
                      (Just LinuxCPU)
                      ["jitml-unit"]
                      False
                  case early of
                    Nothing -> pure ()
                    _ -> assertFailure "selected scope must not capture configuration"
                  let sidecar = root </> Record.configBindingFileName JitmlUnit LinuxCPU
                  ByteString.writeFile sidecar "stale candidate"
                  captured <-
                    ValidationEvidence.captureConfigBaselineWith
                      (pure (Right second))
                      root
                      (Just LinuxCPU)
                      ["jitml-unit"]
                      True
                  doesFileExist sidecar >>= (@?= False)
                  reports <- collectingReports $ \report ->
                    ValidationEvidence.writeConfigBindingsWith
                      report
                      (pure (Right second))
                      (pure (Right fixtureStamp))
                      root
                      captured
                      (Just (Right baselineFixture))
                      journalFixture
                  reports @?= []
                  bytes <- ByteString.readFile sidecar
                  case ValidationEvidence.invocationRecords baselineFixture journalFixture of
                    Right issued : _ ->
                      assertBool
                        "captured candidate binds the issued record"
                        (isRight (Record.admitConfigBinding issued second bytes))
                    _ -> assertFailure "expected passing unit record"
                  let liveCommand = renderSubprocess (underNice (subprocess "cabal" ["test", "jitml-unit"]))
                      liveJournal =
                        Report.appendInvocation
                          Report.emptyInvocationJournal
                          (Report.passedInvocation "jitml-unit" (transcriptFixture liveCommand "full live unit\n" ""))
                  liveCaptured <-
                    ValidationEvidence.captureConfigBaselineWith
                      (pure (Right second))
                      root
                      (Just LinuxCPU)
                      ["jitml-unit"]
                      True
                  liveReports <- collectingReports $ \report ->
                    ValidationEvidence.writeConfigBindingsWith
                      report
                      (pure (Right second))
                      (pure (Right fixtureStamp))
                      root
                      liveCaptured
                      (Just (Right baselineFixture))
                      liveJournal
                  liveReports @?= []
                  liveBytes <- ByteString.readFile sidecar
                  case ValidationEvidence.invocationRecords baselineFixture liveJournal of
                    [Right issued] ->
                      assertBool
                        "live full run binds its exact record"
                        (isRight (Record.admitConfigBinding issued second liveBytes))
                    _ -> assertFailure "expected passing live unit record"
                  let selectedLive =
                        Report.appendInvocation
                          Report.emptyInvocationJournal
                          ( Report.passedInvocation
                              "jitml-unit"
                              (transcriptFixture (liveCommand <> " --test-options subset") "selected live unit\n" "")
                          )
                  selectedLiveCapture <-
                    ValidationEvidence.captureConfigBaselineWith
                      (error "selected live config read")
                      root
                      (Just LinuxCPU)
                      ["jitml-unit"]
                      False
                  selectedReports <- collectingReports $ \report ->
                    ValidationEvidence.writeConfigBindingsWith
                      report
                      (error "selected live config reread")
                      (error "selected live source read")
                      root
                      selectedLiveCapture
                      (Just (Right baselineFixture))
                      selectedLive
                  selectedReports @?= []
                  ByteString.readFile sidecar >>= (@?= liveBytes)
                  recaptured <-
                    ValidationEvidence.captureConfigBaselineWith
                      (pure (Right second))
                      root
                      (Just LinuxCPU)
                      ["jitml-unit"]
                      True
                  doesFileExist sidecar >>= (@?= False)
                  staleReports <- collectingReports $ \report ->
                    ValidationEvidence.writeConfigBindingsWith
                      report
                      (pure (Right first))
                      (pure (Right fixtureStamp))
                      root
                      recaptured
                      (Just (Right baselineFixture))
                      journalFixture
                  assertBool
                    "changed configuration is reported"
                    (any (Text.isInfixOf "configuration changed") staleReports)
                  doesFileExist sidecar >>= (@?= False)
                  let deviceCandidate = root </> Record.tuningDeviceFileName
                  ByteString.writeFile deviceCandidate "stale device candidate"
                  selectedCapture <-
                    ValidationEvidence.captureConfigBaselineWith
                      (error "selected scope must not read configuration")
                      root
                      (Just LinuxCPU)
                      ["jitml-hyperparameter"]
                      False
                  case selectedCapture of
                    Nothing -> pure ()
                    _ -> assertFailure "selected scope unexpectedly captured device candidate"
                  doesFileExist deviceCandidate >>= (@?= True)
                  failedCapture <-
                    ValidationEvidence.captureConfigBaselineWith
                      (pure (Left "unreadable configuration"))
                      root
                      (Just LinuxCPU)
                      ["jitml-hyperparameter"]
                      True
                  case failedCapture of
                    Just (Left _) -> pure ()
                    _ -> assertFailure "failed full capture did not report configuration failure"
                  doesFileExist deviceCandidate >>= (@?= False)
                  let configInput = PlanDoc.FixtureInput "tracked:experiments/mnist-tune.dhall" "config"
                      configAssignments = filter (elem configInput . PlanDoc.assertionInputs) Loader.hyperparameterAssertionCatalogue
                      refused result = case result of
                        Unproven _ -> pure ()
                        other -> assertFailure ("expected configuration reader refusal: " <> show other)
                  assignment <- case configAssignments of
                    [entry] -> pure entry
                    _ -> assertFailure "expected one registered hyperparameter configuration assertion"
                  let findHyper name =
                        case filter
                          ((== "jitml-hyperparameter." <> name) . PlanDoc.assertionIdentity)
                          Loader.hyperparameterAssertionCatalogue of
                          [entry] -> pure entry
                          _ -> assertFailure ("missing hyperparameter case: " <> Text.unpack name)
                  localAssignment <- findHyper "sampler scheduler pruner axes are populated"
                  projectAssignment <- findHyper "report-card tuning knobs drive the local trial budget"
                  deviceAssignment <-
                    findHyper
                      "device-backed trial executor is deterministic through the substrate JIT device (Sprint 9.11 --linux-cpu)"
                  resourceAssignment <-
                    case filter
                      ( (== [PlanDoc.FixtureInput "unit:resource-render-and-reconcile-fixtures" "candidate"])
                          . PlanDoc.assertionInputs
                      )
                      Loader.reviewedResourceRenderingAssertionCatalogue of
                      entry : _ -> pure entry
                      [] -> assertFailure "missing source-local resource fixture"
                  runtimeAssignment <-
                    case filter
                      ( elem (PlanDoc.RuntimeInput LinuxCPU "local:posix-temporary-filesystem" "candidate")
                          . PlanDoc.assertionInputs
                      )
                      Loader.reviewedResourceRenderingAssertionCatalogue of
                      entry : _ -> pure entry
                      [] -> assertFailure "missing runtime-backed resource fixture"
                  Loader.judgeResourceFixtureAssertionThroughIn
                    (error "future resource scope must not read")
                    "290.3"
                    resourceAssignment
                    >>= refused
                  Loader.loadResourceFixtureAssertionsThroughIn
                    (error "early resource projection must not read")
                    "290.3"
                    >>= (@?= Right Nothing)
                  Loader.loadSimulatedTrainerAssertionsThroughIn
                    (error "early simulated trainer projection must not read")
                    "290.3"
                    >>= (@?= Right Nothing)
                  Loader.loadReviewedPureUnitAssertionsThroughIn
                    (error "early pure unit projection must not read")
                    "290.3"
                    >>= (@?= Right Nothing)
                  Loader.loadIntegrationRenderingAssertionsThroughIn
                    (error "early integration projection must not read")
                    "290.3"
                    >>= (@?= Right Nothing)
                  Loader.loadResourceFixtureAssertionsThroughIn
                    (error "unknown resource projection must not read")
                    "999.1"
                    >>= \result -> assertBool "unknown resource boundary rejected" (isLeft result)
                  Loader.judgeResourceFixtureAssertionThroughIn
                    (error "forged resource scope must not read")
                    "328.1"
                    (resourceAssignment {PlanDoc.assertionIdentity = "forged"})
                    >>= refused
                  Loader.judgeResourceFixtureAssertionThroughIn
                    (error "runtime fixture must not read")
                    "328.1"
                    runtimeAssignment
                    >>= refused
                  Loader.judgeHyperparameterLocalAssertionThroughIn
                    (error "future local scope must not read")
                    "290.3"
                    localAssignment
                    >>= refused
                  Loader.judgeHyperparameterLocalAssertionThroughIn
                    (error "unknown boundary must not read")
                    "999.1"
                    localAssignment
                    >>= refused
                  Loader.judgeHyperparameterLocalAssertionThroughIn
                    (error "forged local entry must not read")
                    "302.2"
                    (localAssignment {PlanDoc.assertionIdentity = "forged"})
                    >>= refused
                  Loader.judgeHyperparameterLocalAssertionThroughIn
                    (error "altered local entry must not read")
                    "302.2"
                    (localAssignment {PlanDoc.assertionInputs = [PlanDoc.FixtureInput "forged" "candidate"]})
                    >>= refused
                  Loader.judgeHyperparameterLocalAssertionThroughIn
                    (error "device input must not read")
                    "302.2"
                    deviceAssignment
                    >>= refused
                  Loader.judgeHyperparameterDeviceAssertionThroughIn
                    (error "future device scope must not read")
                    "290.3"
                    deviceAssignment
                    >>= refused
                  Loader.judgeHyperparameterDeviceAssertionThroughIn
                    (error "forged device assignment must not read")
                    "302.2"
                    (deviceAssignment {PlanDoc.assertionIdentity = "forged"})
                    >>= refused
                  Loader.judgeHyperparameterLocalAssertionThroughIn
                    (error "configuration input must not read")
                    "302.2"
                    assignment
                    >>= refused
                  Loader.loadHyperparameterConfigEvidenceThroughIn
                    (error "future input must not read")
                    "290.3"
                    assignment
                    >>= refused
                  Loader.loadHyperparameterConfigEvidenceThroughIn
                    (error "unregistered input must not read")
                    "302.2"
                    (assignment {PlanDoc.assertionIdentity = "forged"})
                    >>= refused
                  forM_ ["app", "gen", "src", "test"] (createDirectoryIfMissing True . (root </>))
                  filesystemProbe <- ValidationEvidence.probeLocalFilesystemIn root
                  if SystemInfo.os == "linux"
                    then do
                      identity <- either (assertFailure . Text.unpack) pure filesystemProbe
                      Text.length identity @?= 64
                      ValidationEvidence.probeLocalFilesystemIn root >>= (@?= Right identity)
                      createDirectoryIfMissing True (root </> "other-scratch")
                      otherIdentity <-
                        ValidationEvidence.probeLocalFilesystemIn (root </> "other-scratch")
                          >>= either (assertFailure . Text.unpack) pure
                      assertBool "different scratch directory has a distinct identity" (otherIdentity /= identity)
                    else assertBool "non-Linux filesystem probe refuses" (isLeft filesystemProbe)
                  ValidationEvidence.probeLocalFilesystemIn (root </> "missing-parent") >>= \result ->
                    assertBool "missing probe directory refuses" (isLeft result)
                  writeTree root [("cabal.project", "fixture\n"), ("jitml.cabal", "fixture\n")]
                  codeStamp <- computeSourceStampIn root >>= either (assertFailure . Text.unpack) pure
                  let gateRecord = mkRecord JitmlHyperparameter LinuxCPU "cabal test jitml-hyperparameter" codeStamp passedEvidence
                      recordDir = root </> Record.committedValidationDirectory
                      bindingDir = root </> "DEVELOPMENT_PLAN" </> "attestations" </> "validation-config"
                      recordFile = recordDir </> Record.validationRecordFileName JitmlHyperparameter LinuxCPU
                      bindingFile = bindingDir </> Record.configBindingFileName JitmlHyperparameter LinuxCPU
                  createDirectoryIfMissing True recordDir
                  createDirectoryIfMissing True bindingDir
                  ByteString.writeFile recordFile (Record.renderValidationRecord gateRecord)
                  let unitRecord = mkRecord JitmlUnit LinuxCPU "cabal test jitml-unit" codeStamp passedEvidence
                      unitRecordFile = recordDir </> Record.validationRecordFileName JitmlUnit LinuxCPU
                      integrationRecord = mkRecord JitmlIntegration LinuxCPU "cabal test jitml-integration" codeStamp passedEvidence
                      integrationRecordFile = recordDir </> Record.validationRecordFileName JitmlIntegration LinuxCPU
                  ByteString.writeFile unitRecordFile (Record.renderValidationRecord unitRecord)
                  ByteString.writeFile integrationRecordFile (Record.renderValidationRecord integrationRecord)
                  filesystemBinding <-
                    either
                      (assertFailure . Text.unpack)
                      pure
                      (Record.mkFilesystemBinding (digestOf 'a') (digestOf 'a') unitRecord)
                  let filesystemBindingBytes = Record.renderFilesystemBinding filesystemBinding
                  Record.admitFilesystemBinding unitRecord (digestOf 'a') filesystemBindingBytes
                    @?= Right filesystemBinding
                  assertBool "changed filesystem identity refuses" $
                    isLeft (Record.admitFilesystemBinding unitRecord (digestOf 'b') filesystemBindingBytes)
                  assertBool "wrong-gate filesystem binding refuses" $
                    isLeft (Record.mkFilesystemBinding (digestOf 'a') (digestOf 'a') integrationRecord)
                  let otherLaneRecord = mkRecord JitmlUnit AppleSilicon "cabal test jitml-unit" codeStamp passedEvidence
                      failedUnitRecord =
                        mkRecord JitmlUnit LinuxCPU "cabal test jitml-unit" codeStamp $
                          EvidenceFailed (Record.FailedEvidence (Just 1) (Just "failed") (Just "") Nothing)
                      negativeRecord =
                        mkRecord
                          JitmlNegativeControls
                          LinuxCPU
                          "cabal test jitml-negative-controls"
                          codeStamp
                          passedEvidence
                  assertBool "wrong-lane filesystem binding refuses" $
                    isLeft (Record.mkFilesystemBinding (digestOf 'a') (digestOf 'a') otherLaneRecord)
                  assertBool "failed filesystem binding refuses" $
                    isLeft (Record.mkFilesystemBinding (digestOf 'a') (digestOf 'a') failedUnitRecord)
                  assertBool "full negative-control filesystem binding is supported" $
                    isRight (Record.mkFilesystemBinding (digestOf 'a') (digestOf 'a') negativeRecord)
                  assertBool "noncanonical filesystem binding refuses" $
                    isLeft (Record.admitFilesystemBinding unitRecord (digestOf 'a') (filesystemBindingBytes <> " "))
                  executableBinding <-
                    either
                      (assertFailure . Text.unpack)
                      pure
                      (Record.mkTestExecutableBinding (digestOf 'a') (digestOf 'a') (digestOf 'a') unitRecord)
                  let executableBindingBytes = Record.renderTestExecutableBinding executableBinding
                  Record.admitTestExecutableBinding unitRecord (digestOf 'a') executableBindingBytes
                    @?= Right executableBinding
                  assertBool "different listed executable refuses" $
                    isLeft (Record.admitTestExecutableBinding unitRecord (digestOf 'b') executableBindingBytes)
                  assertBool "different reported executable refuses" $
                    isLeft (Record.mkTestExecutableBinding (digestOf 'a') (digestOf 'b') (digestOf 'a') unitRecord)
                  assertBool "changed executable after run refuses" $
                    isLeft (Record.mkTestExecutableBinding (digestOf 'a') (digestOf 'a') (digestOf 'b') unitRecord)
                  assertBool "failed executable binding refuses" $
                    isLeft
                      (Record.mkTestExecutableBinding (digestOf 'a') (digestOf 'a') (digestOf 'a') failedUnitRecord)
                  assertBool "wrong-gate executable binding refuses" $
                    isLeft
                      ( Record.mkTestExecutableBinding
                          (digestOf 'a')
                          (digestOf 'a')
                          (digestOf 'a')
                          (mkRecord JitmlBackends LinuxCPU "cabal test jitml-backends" codeStamp passedEvidence)
                      )
                  assertBool "integration executable binding is supported" $
                    isRight
                      (Record.mkTestExecutableBinding (digestOf 'a') (digestOf 'a') (digestOf 'a') integrationRecord)
                  let convergenceRecord =
                        mkRecord
                          JitmlModelConvergence
                          LinuxCPU
                          "cabal test jitml-model-convergence"
                          codeStamp
                          passedEvidence
                      selectedConvergenceRecord =
                        mkRecord
                          JitmlModelConvergence
                          LinuxCPU
                          "cabal test jitml-model-convergence --test-options='-p subset'"
                          codeStamp
                          passedEvidence
                  assertBool "full convergence executable binding is supported" $
                    isRight
                      (Record.mkTestExecutableBinding (digestOf 'a') (digestOf 'a') (digestOf 'a') convergenceRecord)
                  assertBool "selected convergence executable binding refuses" $
                    isLeft
                      ( Record.mkTestExecutableBinding
                          (digestOf 'a')
                          (digestOf 'a')
                          (digestOf 'a')
                          selectedConvergenceRecord
                      )
                  let liveIntegrationCommand = renderSubprocess (underNice (subprocess "cabal" ["test", "jitml-integration"]))
                      liveIntegrationRecord = mkRecord JitmlIntegration LinuxCPU liveIntegrationCommand codeStamp passedEvidence
                  assertBool "live integration executable binding is supported" $
                    isRight
                      (Record.mkTestExecutableBinding (digestOf 'a') (digestOf 'a') (digestOf 'a') liveIntegrationRecord)
                  assertBool "wrong-lane executable binding refuses" $
                    isLeft (Record.mkTestExecutableBinding (digestOf 'a') (digestOf 'a') (digestOf 'a') otherLaneRecord)
                  assertBool "different record cannot borrow executable binding" $
                    isLeft (Record.admitTestExecutableBinding negativeRecord (digestOf 'a') executableBindingBytes)
                  assertBool "noncanonical executable binding refuses" $
                    isLeft (Record.admitTestExecutableBinding unitRecord (digestOf 'a') (executableBindingBytes <> " "))
                  let executableOutput = Record.inventoryTestMarker <> digestOf 'a' <> "\n"
                      markedRecord =
                        mkRecord
                          JitmlUnit
                          LinuxCPU
                          "cabal test jitml-unit"
                          codeStamp
                          (EvidencePassed (Record.sha256Hex (Text.Encoding.encodeUtf8 executableOutput)) (digestOf '6'))
                      duplicateOutput = executableOutput <> executableOutput
                      duplicateRecord =
                        mkRecord
                          JitmlUnit
                          LinuxCPU
                          "cabal test jitml-unit"
                          codeStamp
                          (EvidencePassed (Record.sha256Hex (Text.Encoding.encodeUtf8 duplicateOutput)) (digestOf '6'))
                  Record.fullTestExecutableReportedDigest markedRecord executableOutput @?= Just (digestOf 'a')
                  Record.fullTestExecutableReportedDigest markedRecord duplicateOutput @?= Nothing
                  Record.fullTestExecutableReportedDigest duplicateRecord duplicateOutput @?= Nothing
                  Record.fullTestExecutableReportedDigest unitRecord executableOutput @?= Nothing
                  Loader.judgeResourceFixtureAssertionThroughIn root "328.1" resourceAssignment >>= refused
                  Loader.loadHyperparameterConfigEvidenceThroughIn root "302.2" assignment >>= refused
                  gateBinding <-
                    either (assertFailure . Text.unpack) pure (Record.mkConfigBinding second second gateRecord)
                  ByteString.writeFile bindingFile (Record.renderConfigBinding gateBinding)
                  Loader.loadHyperparameterConfigEvidenceThroughIn root "302.2" assignment >>= \case
                    Proven _ -> pure ()
                    other -> assertFailure ("expected registered configuration input: " <> show other)
                  let trackedFor gate =
                        fixtureFirst
                          [ entry
                          | entry <- Loader.trackedSourceAssertionCatalogue
                          , PlanDoc.assertionTranscript entry == PlanDoc.FullAssertion gate LinuxCPU
                          , any
                              ( \case
                                  PlanDoc.FixtureInput name "config" -> "tracked:experiments/" `Text.isPrefixOf` name
                                  _ -> False
                              )
                              (PlanDoc.assertionInputs entry)
                          ]
                  trackedUnit <- trackedFor JitmlUnit
                  trackedNegative <- trackedFor JitmlNegativeControls
                  let trackedCases gate =
                        [ entry
                        | entry <- Loader.trackedSourceAssertionCatalogue
                        , PlanDoc.assertionTranscript entry == PlanDoc.FullAssertion gate LinuxCPU
                        , [PlanDoc.FixtureInput _ "candidate", PlanDoc.FixtureInput name "config"] <-
                            [PlanDoc.assertionInputs entry]
                        , "tracked:experiments/" `Text.isPrefixOf` name
                        ]
                      trackedUnits = trackedCases JitmlUnit
                      trackedNegatives = trackedCases JitmlNegativeControls
                      trackedSourceCases gate =
                        [ entry
                        | entry <- Loader.trackedSourceAssertionCatalogue
                        , PlanDoc.assertionTranscript entry == PlanDoc.FullAssertion gate LinuxCPU
                        , [PlanDoc.FixtureInput name "candidate"] <- [PlanDoc.assertionInputs entry]
                        , name
                            `elem` fmap
                              ("source-control-fixture:" <>)
                              [ "ProductTruthScanner"
                              , "SupervisedCohortPlan"
                              , "SupervisedTrainingSeed"
                              , "ProductExperimentExactness"
                              ]
                        ]
                      trackedSourceUnits = trackedSourceCases JitmlUnit
                      trackedSourceNegatives = trackedSourceCases JitmlNegativeControls
                      negativeRecordFile = recordDir </> Record.validationRecordFileName JitmlNegativeControls LinuxCPU
                      trackedUnitBinding = bindingDir </> Record.configBindingFileName JitmlUnit LinuxCPU
                      trackedNegativeBinding = bindingDir </> Record.configBindingFileName JitmlNegativeControls LinuxCPU
                  Loader.loadTrackedConfigEvidenceThroughIn
                    (error "future tracked configuration must not read")
                    "290.3"
                    trackedUnit
                    >>= refused
                  Loader.loadTrackedConfigEvidenceThroughIn
                    (error "forged tracked configuration must not read")
                    "328.2"
                    (trackedNegative {PlanDoc.assertionIdentity = "forged"})
                    >>= refused
                  ByteString.writeFile negativeRecordFile (Record.renderValidationRecord negativeRecord)
                  forM_ [(unitRecord, trackedUnitBinding), (negativeRecord, trackedNegativeBinding)] $ \(capturedRecord, path) -> do
                    proof <-
                      either (assertFailure . Text.unpack) pure (Record.mkConfigBinding second second capturedRecord)
                    ByteString.writeFile path (Record.renderConfigBinding proof)
                  forM_ [("328.1", trackedUnit), ("328.2", trackedNegative)] $ \(boundary, entry) ->
                    Loader.loadTrackedConfigEvidenceThroughIn root boundary entry >>= \case
                      Proven _ -> pure ()
                      other -> assertFailure ("expected tracked configuration input: " <> show other)
                  ByteString.writeFile trackedNegativeBinding "malformed"
                  Loader.loadTrackedConfigEvidenceThroughIn root "328.2" trackedNegative >>= refused
                  restoredNegativeBinding <-
                    either (assertFailure . Text.unpack) pure (Record.mkConfigBinding second second negativeRecord)
                  ByteString.writeFile trackedNegativeBinding (Record.renderConfigBinding restoredNegativeBinding)
                  Loader.judgeTrackedConfigAssertionThroughIn
                    (error "early tracked assertion must not read")
                    "290.3"
                    trackedUnit
                    >>= refused
                  Loader.loadTrackedConfigAssertionsThroughIn
                    (error "future tracked aggregate must not read")
                    "290.3"
                    JitmlUnit
                    >>= (@?= Right Nothing)
                  Loader.loadTrackedSourceLocalAssertionsThroughIn
                    (error "future tracked source aggregate must not read")
                    "290.3"
                    JitmlUnit
                    >>= (@?= Right Nothing)
                  Loader.judgeTrackedConfigAssertionThroughIn
                    (error "extra tracked prerequisite must not read")
                    "328.2"
                    ( trackedNegative
                        { PlanDoc.assertionInputs =
                            PlanDoc.assertionInputs trackedNegative <> [PlanDoc.FixtureInput "extra" "candidate"]
                        }
                    )
                    >>= refused
                  sourceReads <- newIORef (0 :: Int)
                  let changingSource = do
                        count <- readIORef sourceReads
                        modifyIORef' sourceReads (+ 1)
                        pure (Right (if count == 0 then codeStamp else otherStamp))
                  Loader.loadHyperparameterConfigEvidenceWith
                    changingSource
                    (pure (Right second))
                    root
                    "302.2"
                    assignment
                    >>= refused
                  readIORef sourceReads >>= (@?= 2)
                  configReads <- newIORef (0 :: Int)
                  let changingConfig = do
                        count <- readIORef configReads
                        modifyIORef' configReads (+ 1)
                        pure (Right (if count == 0 then second else first))
                  Loader.loadHyperparameterConfigEvidenceWith
                    (pure (Right codeStamp))
                    changingConfig
                    root
                    "302.2"
                    assignment
                    >>= refused
                  readIORef configReads >>= (@?= 2)
                  Loader.loadHyperparameterConfigEvidenceWith
                    (error "future scope must not read source")
                    (error "future scope must not read configuration")
                    (error "future scope must not read evidence")
                    "290.3"
                    assignment
                    >>= refused
                  Loader.judgeHyperparameterConfigAssertionThroughIn
                    (error "future projection must not read")
                    "290.3"
                    assignment
                    >>= refused
                  Loader.judgeHyperparameterConfigAssertionThroughIn root "302.2" assignment >>= refused
                  Loader.judgeHyperparameterLocalAssertionThroughIn root "302.2" localAssignment >>= refused
                  let resourceFixtures =
                        filter
                          ( (== [PlanDoc.FixtureInput "unit:resource-render-and-reconcile-fixtures" "candidate"])
                              . PlanDoc.assertionInputs
                          )
                          Loader.reviewedResourceRenderingAssertionCatalogue
                      pureFixtures =
                        Loader.reviewedCliOverrideAssertionCatalogue
                          <> Loader.reviewedProtocolKernelAssertionCatalogue
                          <> Loader.reviewedProjectionCodegenAssertionCatalogue
                          <> Loader.reviewedNumericMathAssertionCatalogue
                          <> Loader.reviewedModelTranscriptAssertionCatalogue
                          <> sourceLocal "unit:cluster-snapshot-resource-fixture" Loader.reviewedClusterFixtureAssertionCatalogue
                          <> sourceLocal "unit:lifecycle-topology-data" Loader.reviewedLifecycleTopologyAssertionCatalogue
                          <> sourceLocal "unit:status-core-constructed-evidence" Loader.reviewedStatusCoreAssertionCatalogue
                          <> sourceLocal
                            "unit:constructed-report-measurements"
                            Loader.reviewedReportMeasurementAssertionCatalogue
                          <> sourceLocal "unit:pulsar-transport-offline" Loader.reviewedPulsarTransportAssertionCatalogue
                      sourceLocal name = filter ((== [PlanDoc.FixtureInput name "candidate"]) . PlanDoc.assertionInputs)
                      localInventoryEntries =
                        [ Record.InventoryEntry
                            gate
                            (digestOf 'a')
                            ( if gate == JitmlHyperparameter
                                then
                                  fmap PlanDoc.assertionIdentity [assignment, localAssignment, projectAssignment, deviceAssignment]
                                else
                                  if gate == JitmlUnit
                                    then
                                      fmap
                                        PlanDoc.assertionIdentity
                                        ( trackedUnits
                                            <> trackedSourceUnits
                                            <> resourceFixtures
                                            <> Loader.reviewedSimulatedTrainerAssertionCatalogue
                                            <> pureFixtures
                                        )
                                    else
                                      if gate == JitmlIntegration
                                        then fmap PlanDoc.assertionIdentity Loader.reviewedIntegrationRenderingAssertionCatalogue
                                        else
                                          if gate == JitmlNegativeControls
                                            then fmap PlanDoc.assertionIdentity (trackedNegatives <> trackedSourceNegatives)
                                            else [Record.renderValidationGate gate <> ".fixture"]
                            )
                        | gate <- Record.allValidationGates
                        ]
                  listed <-
                    either
                      (assertFailure . Text.unpack)
                      pure
                      (Record.mkObservedInventory codeStamp localInventoryEntries)
                  let inventoryFile = recordDir </> Record.observedInventoryFileName
                  ByteString.writeFile inventoryFile (Record.renderObservedInventory listed)
                  forM_ [("328.1", JitmlUnit), ("328.2", JitmlNegativeControls)] $ \(boundary, gate) ->
                    Loader.loadTrackedSourceLocalAssertionsThroughIn root boundary gate >>= \case
                      Right (Just (Unproven _)) -> pure ()
                      other -> assertFailure ("missing executable binding was accepted: " <> show other)
                  let executableDirectory = root </> "DEVELOPMENT_PLAN" </> "attestations" </> "validation-test-executable"
                  createDirectoryIfMissing True executableDirectory
                  forM_ [unitRecord, negativeRecord, gateRecord, integrationRecord] $ \capturedRecord -> do
                    capturedExecutableBinding <-
                      either (assertFailure . Text.unpack) pure $
                        Record.mkTestExecutableBinding (digestOf 'a') (digestOf 'a') (digestOf 'a') capturedRecord
                    name <- case Record.testExecutableBindingFileName (Record.validationRecordGate capturedRecord) of
                      Just value -> pure value
                      Nothing -> assertFailure "missing test executable binding filename"
                    ByteString.writeFile
                      (executableDirectory </> name)
                      (Record.renderTestExecutableBinding capturedExecutableBinding)
                  forM_ [("328.1", trackedUnit), ("328.2", trackedNegative)] $ \(boundary, entry) ->
                    Loader.judgeTrackedConfigAssertionThroughIn root boundary entry >>= \case
                      Proven _ -> pure ()
                      other -> assertFailure ("expected tracked configuration assertion: " <> show other)
                  forM_ [("328.1", JitmlUnit), ("328.2", JitmlNegativeControls)] $ \(boundary, gate) ->
                    Loader.loadTrackedConfigAssertionsThroughIn root boundary gate >>= \case
                      Right (Just (Proven _)) -> pure ()
                      other -> assertFailure ("expected tracked configuration aggregate: " <> show other)
                  forM_ [("328.1", JitmlUnit), ("328.2", JitmlNegativeControls)] $ \(boundary, gate) ->
                    Loader.loadTrackedSourceLocalAssertionsThroughIn root boundary gate >>= \case
                      Right (Just (Proven _)) -> pure ()
                      other -> assertFailure ("expected tracked source-local aggregate: " <> show other)
                  unitExecutableName <- case Record.testExecutableBindingFileName JitmlUnit of
                    Just name -> pure name
                    Nothing -> assertFailure "missing unit executable binding filename"
                  let unitExecutableFile = executableDirectory </> unitExecutableName
                  wrongExecutable <-
                    either (assertFailure . Text.unpack) pure $
                      Record.mkTestExecutableBinding (digestOf 'b') (digestOf 'b') (digestOf 'b') unitRecord
                  ByteString.writeFile unitExecutableFile (Record.renderTestExecutableBinding wrongExecutable)
                  Loader.judgeTrackedConfigAssertionThroughIn root "328.1" trackedUnit >>= refused
                  Loader.loadTrackedSourceLocalAssertionsThroughIn root "328.1" JitmlUnit >>= \case
                    Right (Just (Unproven _)) -> pure ()
                    other -> assertFailure ("mismatched executable inventory was accepted: " <> show other)
                  correctExecutable <-
                    either (assertFailure . Text.unpack) pure $
                      Record.mkTestExecutableBinding (digestOf 'a') (digestOf 'a') (digestOf 'a') unitRecord
                  ByteString.writeFile unitExecutableFile (Record.renderTestExecutableBinding correctExecutable)
                  length resourceFixtures @?= 37
                  Loader.loadResourceFixtureAssertionsThroughIn root "328.1" >>= \case
                    Right (Just (Proven _)) -> pure ()
                    other -> assertFailure ("expected complete resource projection: " <> show other)
                  Loader.loadSimulatedTrainerAssertionsThroughIn root "328.1" >>= \case
                    Right (Just (Proven _)) -> pure ()
                    other -> assertFailure ("expected complete simulated trainer projection: " <> show other)
                  length pureFixtures @?= 432
                  Loader.loadReviewedPureUnitAssertionsThroughIn root "328.1" >>= \case
                    Right (Just (Proven _)) -> pure ()
                    other -> assertFailure ("expected complete pure unit projection: " <> show other)
                  Loader.loadIntegrationRenderingAssertionsThroughIn root "328.1" >>= \case
                    Right (Just (Proven _)) -> pure ()
                    other -> assertFailure ("expected complete integration rendering projection: " <> show other)
                  let missingEntries =
                        [ Record.InventoryEntry
                            gate
                            (digestOf 'a')
                            ( if gate == JitmlHyperparameter
                                then
                                  fmap PlanDoc.assertionIdentity [assignment, localAssignment, projectAssignment, deviceAssignment]
                                else
                                  if gate == JitmlUnit
                                    then
                                      fmap
                                        PlanDoc.assertionIdentity
                                        ( dropFirst resourceFixtures
                                            <> dropFirst Loader.reviewedSimulatedTrainerAssertionCatalogue
                                            <> dropFirst pureFixtures
                                        )
                                    else
                                      if gate == JitmlIntegration
                                        then
                                          fmap PlanDoc.assertionIdentity (dropFirst Loader.reviewedIntegrationRenderingAssertionCatalogue)
                                        else [Record.renderValidationGate gate <> ".fixture"]
                            )
                        | gate <- Record.allValidationGates
                        ]
                  missingInventory <-
                    either (assertFailure . Text.unpack) pure (Record.mkObservedInventory codeStamp missingEntries)
                  ByteString.writeFile inventoryFile (Record.renderObservedInventory missingInventory)
                  Loader.judgeTrackedConfigAssertionThroughIn root "328.1" trackedUnit >>= refused
                  Loader.judgeTrackedConfigAssertionThroughIn root "328.2" trackedNegative >>= refused
                  forM_ [("328.1", JitmlUnit), ("328.2", JitmlNegativeControls)] $ \(boundary, gate) ->
                    Loader.loadTrackedConfigAssertionsThroughIn root boundary gate >>= \case
                      Right (Just (Unproven _)) -> pure ()
                      other -> assertFailure ("incomplete tracked configuration aggregate passed: " <> show other)
                  forM_ [("328.1", JitmlUnit), ("328.2", JitmlNegativeControls)] $ \(boundary, gate) ->
                    Loader.loadTrackedSourceLocalAssertionsThroughIn root boundary gate >>= \case
                      Right (Just (Unproven _)) -> pure ()
                      other -> assertFailure ("incomplete tracked source-local aggregate passed: " <> show other)
                  Loader.loadResourceFixtureAssertionsThroughIn root "328.1" >>= \case
                    Right (Just (Unproven _)) -> pure ()
                    other -> assertFailure ("incomplete resource inventory passed: " <> show other)
                  Loader.loadSimulatedTrainerAssertionsThroughIn root "328.1" >>= \case
                    Right (Just (Unproven _)) -> pure ()
                    other -> assertFailure ("incomplete simulated trainer inventory passed: " <> show other)
                  Loader.loadReviewedPureUnitAssertionsThroughIn root "328.1" >>= \case
                    Right (Just (Unproven _)) -> pure ()
                    other -> assertFailure ("incomplete pure unit inventory passed: " <> show other)
                  Loader.loadIntegrationRenderingAssertionsThroughIn root "328.1" >>= \case
                    Right (Just (Unproven _)) -> pure ()
                    other -> assertFailure ("incomplete integration inventory passed: " <> show other)
                  ByteString.writeFile inventoryFile (Record.renderObservedInventory listed)
                  Loader.judgeResourceFixtureAssertionThroughIn root "328.1" resourceAssignment >>= \case
                    Proven _ -> pure ()
                    other -> assertFailure ("expected source-bound resource fixture: " <> show other)
                  case Evidence.observeObligation Evidence.emptyEvidenceIndex ResourceFixtureAssertions of
                    Unproven _ -> pure ()
                    other -> assertFailure ("missing resource projection was accepted: " <> show other)
                  case Evidence.observeObligation
                    Evidence.emptyEvidenceIndex
                      { Evidence.indexResourceFixtureAssertions = Just (proven "resource fixtures")
                      }
                    ResourceFixtureAssertions of
                    Proven _ -> pure ()
                    other -> assertFailure ("resource projection did not use admitted input: " <> show other)
                  let selectedUnitRecord =
                        mkRecord
                          JitmlUnit
                          LinuxCPU
                          "cabal test jitml-unit --test-options '-p selected'"
                          codeStamp
                          passedEvidence
                  ByteString.writeFile unitRecordFile (Record.renderValidationRecord selectedUnitRecord)
                  assertBool "selected filesystem binding refuses" $
                    isLeft (Record.mkFilesystemBinding (digestOf 'a') (digestOf 'a') selectedUnitRecord)
                  assertBool "selected test executable binding refuses" $
                    isLeft
                      (Record.mkTestExecutableBinding (digestOf 'a') (digestOf 'a') (digestOf 'a') selectedUnitRecord)
                  Loader.judgeResourceFixtureAssertionThroughIn root "328.1" resourceAssignment >>= refused
                  Loader.loadResourceFixtureAssertionsThroughIn root "328.1" >>= \case
                    Right (Just (Unproven _)) -> pure ()
                    other -> assertFailure ("selected transcript passed resource projection: " <> show other)
                  Loader.loadSimulatedTrainerAssertionsThroughIn root "328.1" >>= \case
                    Right (Just (Unproven _)) -> pure ()
                    other -> assertFailure ("selected transcript passed simulated trainer projection: " <> show other)
                  Loader.loadReviewedPureUnitAssertionsThroughIn root "328.1" >>= \case
                    Right (Just (Unproven _)) -> pure ()
                    other -> assertFailure ("selected transcript passed pure unit projection: " <> show other)
                  ByteString.writeFile integrationRecordFile (Record.renderValidationRecord unitRecord)
                  Loader.loadIntegrationRenderingAssertionsThroughIn root "328.1" >>= \case
                    Right (Just (Unproven _)) -> pure ()
                    other -> assertFailure ("wrong-gate transcript passed integration projection: " <> show other)
                  ByteString.writeFile integrationRecordFile (Record.renderValidationRecord integrationRecord)
                  ByteString.writeFile unitRecordFile (Record.renderValidationRecord unitRecord)
                  Loader.judgeHyperparameterConfigAssertionThroughIn root "302.2" assignment >>= \case
                    Proven _ -> pure ()
                    other -> assertFailure ("expected exact registered assertion projection: " <> show other)
                  staleListed <-
                    either
                      (assertFailure . Text.unpack)
                      pure
                      (Record.mkObservedInventory otherStamp localInventoryEntries)
                  ByteString.writeFile inventoryFile (Record.renderObservedInventory staleListed)
                  Loader.judgeHyperparameterConfigAssertionThroughIn root "302.2" assignment >>= refused
                  ByteString.writeFile inventoryFile (Record.renderObservedInventory listed)
                  localResults <-
                    traverse
                      (Loader.judgeHyperparameterLocalAssertionThroughIn root "302.2")
                      [localAssignment, projectAssignment]
                  forM_ localResults $ \case
                    Proven _ -> pure ()
                    other -> assertFailure ("expected source-bound local assertion: " <> show other)
                  Loader.judgeHyperparameterDeviceAssertionThroughIn root "302.2" deviceAssignment >>= refused
                  let kernel = Cache.hashHex mlpOneDnnHash
                      executableSha = digestOf 'a'
                      artifactBytes = ByteString.pack [0x7f, 0x45, 0x4c, 0x46] <> "fake-elf"
                      artifactIdentity = "mlp-forward-backward-tanh-linear"
                      artifactPath = root </> ".build" </> "jit" </> "linux-cpu" </> Text.unpack kernel <> ".so"
                      marker =
                        Record.tuningDeviceMarker
                          <> Text.intercalate
                            "|"
                            ["linux-cpu", "onednn", kernel, Record.sha256Hex artifactBytes, artifactIdentity, executableSha]
                      deviceOutput =
                        PlanDoc.assertionIdentity deviceAssignment <> ": OK\n" <> marker <> "\nAll 26 tests passed (1s)\n"
                      deviceRecord =
                        mkRecord
                          JitmlHyperparameter
                          LinuxCPU
                          "cabal test jitml-hyperparameter"
                          codeStamp
                          (EvidencePassed (Record.sha256Hex (Text.Encoding.encodeUtf8 deviceOutput)) (digestOf 'c'))
                      deviceDir = root </> "DEVELOPMENT_PLAN" </> "attestations" </> "validation-device"
                      deviceFile = deviceDir </> Record.tuningDeviceFileName
                  missingArtifact <- ValidationEvidence.observeTuningCpuArtifactIn root
                  assertBool "missing artifact cannot be observed" (either (const True) (const False) missingArtifact)
                  createDirectoryIfMissing True (takeDirectory artifactPath)
                  ByteString.writeFile artifactPath artifactBytes
                  fakeArtifact <- ValidationEvidence.observeTuningCpuArtifactIn root
                  assertBool
                    "fake ELF cannot be observed as a real device library"
                    (either (const True) (const False) fakeArtifact)
                  witness <- case Record.tuningDeviceEvidenceBytes deviceRecord deviceOutput artifactBytes artifactIdentity of
                    Just value -> pure value
                    Nothing -> assertFailure "expected bounded CPU witness candidate"
                  assertBool
                    "device candidate binds the expected executable and kernel"
                    (Record.tuningDeviceEvidenceMatches deviceRecord kernel executableSha witness)
                  assertBool
                    "wrong executable cannot borrow a witness"
                    (not (Record.tuningDeviceEvidenceMatches deviceRecord kernel (digestOf 'd') witness))
                  assertBool
                    "wrong kernel cannot borrow a witness"
                    (not (Record.tuningDeviceEvidenceMatches deviceRecord (digestOf 'd') executableSha witness))
                  assertBool
                    "noncanonical witness refuses"
                    (not (Record.tuningDeviceEvidenceMatches deviceRecord kernel executableSha (witness <> " ")))
                  assertBool
                    "changed output cannot mint a witness"
                    ( isNothing
                        ( Record.tuningDeviceEvidenceBytes
                            deviceRecord
                            (deviceOutput <> marker)
                            artifactBytes
                            artifactIdentity
                        )
                    )
                  let duplicateDeviceOutput = deviceOutput <> marker <> "\n"
                      duplicateDeviceRecord =
                        mkRecord
                          JitmlHyperparameter
                          LinuxCPU
                          "cabal test jitml-hyperparameter"
                          codeStamp
                          (EvidencePassed (Record.sha256Hex (Text.Encoding.encodeUtf8 duplicateDeviceOutput)) (digestOf 'c'))
                      selectedDeviceRecord =
                        mkRecord
                          JitmlHyperparameter
                          LinuxCPU
                          "cabal test jitml-hyperparameter --test-options='-p subset'"
                          codeStamp
                          (EvidencePassed (Record.sha256Hex (Text.Encoding.encodeUtf8 deviceOutput)) (digestOf 'c'))
                  assertBool
                    "duplicate witness marker refuses"
                    ( isNothing
                        ( Record.tuningDeviceEvidenceBytes
                            duplicateDeviceRecord
                            duplicateDeviceOutput
                            artifactBytes
                            artifactIdentity
                        )
                    )
                  assertBool
                    "selected test cannot mint a full device witness"
                    ( isNothing
                        (Record.tuningDeviceEvidenceBytes selectedDeviceRecord deviceOutput artifactBytes artifactIdentity)
                    )
                  createDirectoryIfMissing True deviceDir
                  ByteString.writeFile deviceFile witness
                  ByteString.writeFile recordFile (Record.renderValidationRecord deviceRecord)
                  Loader.judgeHyperparameterDeviceAssertionThroughIn root "302.2" deviceAssignment >>= \case
                    Proven _ -> pure ()
                    other -> assertFailure ("expected admitted CPU device assertion: " <> show other)
                  ByteString.writeFile deviceFile (witness <> " ")
                  Loader.judgeHyperparameterDeviceAssertionThroughIn root "302.2" deviceAssignment >>= refused
                  ByteString.writeFile deviceFile witness
                  ByteString.writeFile recordFile (Record.renderValidationRecord gateRecord)
                  Loader.judgeHyperparameterDeviceAssertionThroughIn root "302.2" deviceAssignment >>= refused
                  let missingCase entry =
                        if Record.inventoryEntryGate entry == JitmlHyperparameter
                          then entry {Record.inventoryEntryCases = ["jitml-hyperparameter.different case"]}
                          else entry
                  missingCaseInventory <-
                    either
                      (assertFailure . Text.unpack)
                      pure
                      (Record.mkObservedInventory codeStamp (fmap missingCase localInventoryEntries))
                  ByteString.writeFile inventoryFile (Record.renderObservedInventory missingCaseInventory)
                  Loader.judgeHyperparameterConfigAssertionThroughIn root "302.2" assignment >>= refused
                  Loader.judgeHyperparameterLocalAssertionThroughIn root "302.2" localAssignment >>= refused
                  ByteString.writeFile inventoryFile (Record.renderObservedInventory listed)
                  ByteString.writeFile (root </> "cabal.project") "changed source\n"
                  Loader.judgeHyperparameterLocalAssertionThroughIn root "302.2" projectAssignment >>= refused
                  ByteString.writeFile (root </> "cabal.project") "fixture\n"
                  ByteString.writeFile config "changed\n"
                  Loader.loadHyperparameterConfigEvidenceThroughIn root "302.2" assignment >>= refused
                  ByteString.writeFile config "second\n"
                  let selectedRecord =
                        mkRecord
                          JitmlHyperparameter
                          LinuxCPU
                          "cabal test jitml-hyperparameter --test-options='-p subset'"
                          codeStamp
                          passedEvidence
                  ByteString.writeFile recordFile (Record.renderValidationRecord selectedRecord)
                  Loader.loadHyperparameterConfigEvidenceThroughIn root "302.2" assignment >>= refused
                  Loader.judgeHyperparameterLocalAssertionThroughIn root "302.2" localAssignment >>= refused
                  ByteString.writeFile recordFile (Record.renderValidationRecord gateRecord)
                  ByteString.writeFile bindingFile "malformed"
                  Loader.loadHyperparameterConfigEvidenceThroughIn root "302.2" assignment >>= refused
                _ -> assertFailure "expected configuration observations"
            let observedEntries =
                  [ Record.InventoryEntry gate (digestOf 'a') [Record.renderValidationGate gate <> ".independent case "]
                  | gate <- Record.allValidationGates
                  ]
            observed <-
              either (assertFailure . Text.unpack) pure (Record.mkObservedInventory fixtureStamp observedEntries)
            Record.admitObservedInventory (Record.renderObservedInventory observed) @?= Right observed
            let completeAssignments =
                  [ PlanDoc.AssertionAssignment
                      (Record.renderValidationGate gate <> ".independent case ")
                      "290.3"
                      PlanDoc.HermeticAssertion
                      [PlanDoc.FixtureInput "fixture" "candidate"]
                      (PlanDoc.FullAssertion gate LinuxCPU)
                      "candidate"
                  | gate <- Record.allValidationGates
                  ]
                structuralCoverage = Loader.judgeObservedAssertionCoverage ["290.3"] (Map.singleton "candidate" fixtureStamp) observed
            case structuralCoverage completeAssignments of
              Proven _ -> pure ()
              other -> assertFailure ("complete structural coverage refused: " <> show other)
            currentCoverage <-
              Loader.loadCurrentInventoryCoverageWith
                (pure (Right fixtureStamp))
                (pure (Right observed))
                ["290.3"]
                completeAssignments
            case currentCoverage of
              Proven _ -> pure ()
              other -> assertFailure ("current inventory source refused: " <> show other)
            let changedStamp = SourceStamp (stampAlgorithm fixtureStamp) (digestOf 'b')
            staleCoverage <-
              Loader.loadCurrentInventoryCoverageWith
                (pure (Right changedStamp))
                (pure (Right observed))
                ["290.3"]
                completeAssignments
            case staleCoverage of
              Unproven (Stale "assertion inventory source" _ _ :| []) -> pure ()
              other -> assertFailure ("stale inventory source accepted: " <> show other)
            sourceReadCount <- newIORef (0 :: Int)
            let changingSource = do
                  n <- atomicModifyIORef' sourceReadCount (\value -> (value + 1, value))
                  pure (Right (if n == 0 then fixtureStamp else changedStamp))
            changedCoverage <-
              Loader.loadCurrentInventoryCoverageWith
                changingSource
                (pure (Right observed))
                ["290.3"]
                completeAssignments
            case changedCoverage of
              Unproven (Mismatched "source changed during inventory admission" :| []) -> pure ()
              other -> assertFailure ("changing inventory source accepted: " <> show other)
            missingCoverage <-
              Loader.loadCurrentInventoryCoverageWith
                (pure (Left "missing source"))
                (error "inventory read without source")
                ["290.3"]
                completeAssignments
            case missingCoverage of
              Unproven (Missing _ :| []) -> pure ()
              other -> assertFailure ("missing inventory source accepted: " <> show other)
            (firstCompleteAssignment, remainingCompleteAssignments) <- case completeAssignments of
              leading : trailing -> pure (leading, trailing)
              [] -> assertFailure "expected a non-empty complete assignment fixture" >> fail "unreachable"
            case structuralCoverage remainingCompleteAssignments of
              Unproven reasons ->
                assertBool
                  "missing case remains incomplete"
                  (Incomplete "1 listed assertions are unassigned" `elem` reasons)
              other -> assertFailure ("missing structural coverage accepted: " <> show other)
            case structuralCoverage (firstCompleteAssignment : completeAssignments) of
              Unproven _ -> pure ()
              other -> assertFailure ("duplicate assignment accepted: " <> show other)
            let hyperNames =
                  [ "jitml-hyperparameter.sampler scheduler pruner axes are populated"
                  , "jitml-hyperparameter.canonical tuning spec round-trips and normalises signed zero"
                  , "jitml-hyperparameter.exact tuning rejects eta one and executes standard Hyperband brackets"
                  , "jitml-hyperparameter.tiny exact ASHA run retains every terminal trial and checkpoint prefix"
                  , "jitml-hyperparameter.tiny exact median pruner stops a measured checkpoint prefix"
                  , "jitml-hyperparameter.synthetic exact executor is content-addressed, deterministic, and validates identity"
                  , "jitml-hyperparameter.target sampler labels decode into local constructors"
                  , "jitml-hyperparameter.trial generation is deterministic per sampler"
                  , "jitml-hyperparameter.trial values are normalized"
                  , "jitml-hyperparameter.trial objectives expose checkpointable trained weights (Sprint 9.12)"
                  , "jitml-hyperparameter.TPE adapts later trials to prior measured objectives"
                  , "jitml-hyperparameter.ASHA scheduler and MedianPruner filter measured trial results"
                  , "jitml-hyperparameter.resolved execution keeps full coverage and exact promotion counts"
                  , "jitml-hyperparameter.resolved parallelism and per-trial update budget affect real execution"
                  , "jitml-hyperparameter.resume decode failures keep ResumeOutcome Eq/Show total (Sprint 9.15)"
                  , "jitml-hyperparameter.device-backed trial executor is deterministic through the substrate JIT device (Sprint 9.11 --linux-cpu)"
                  , "jitml-hyperparameter.Sobol and GA trial streams regenerate deterministically without fixtures"
                  , "jitml-hyperparameter.every sampler trial stream is deterministic without committed fixtures (Sprint 15.3)"
                  , "jitml-hyperparameter.every scheduler / pruner cohort reproduces under resume (Sprint 12.5)"
                  , "jitml-hyperparameter.mnist TPE tuning Dhall decodes into the Haskell tuning ADT"
                  , "jitml-hyperparameter.report-card tuning knobs drive the local trial budget"
                  , "jitml-hyperparameter.report-card knobs drive the full canonical sampler × scheduler × pruner sweep (Sprint 13.10)"
                  , "jitml-hyperparameter.tune command envelopes parse after render"
                  , "jitml-hyperparameter.tune event envelopes round-trip through proto3-compatible bytes"
                  , "jitml-hyperparameter.Sprint 1.12 — every catalog axis round-trips through CLI override decode"
                  , "jitml-hyperparameter.Sprint 1.12 — CLI overrides act on the named axis only (pillar 2)"
                  ]
                hyperAssignments = Loader.hyperparameterAssertionCatalogue
                hyperEntries =
                  [ if Record.inventoryEntryGate entry == JitmlHyperparameter
                      then entry {Record.inventoryEntryCases = hyperNames}
                      else entry
                  | entry <- observedEntries
                  ]
            hyperObserved <-
              either (assertFailure . Text.unpack) pure (Record.mkObservedInventory fixtureStamp hyperEntries)
            fmap PlanDoc.assertionIdentity hyperAssignments @?= hyperNames
            PlanDoc.assertionInventoryProblems ["302.2"] hyperNames hyperAssignments @?= []
            length (filter ((== PlanDoc.HermeticAssertion) . PlanDoc.assertionClass) hyperAssignments) @?= 25
            length (filter ((== PlanDoc.LaneAssertion) . PlanDoc.assertionClass) hyperAssignments) @?= 1
            let hyperProblems =
                  Loader.observedAssignmentProblems
                    ["302.2"]
                    (Map.singleton "candidate" fixtureStamp)
                    hyperObserved
                    hyperAssignments
            length hyperProblems @?= length Record.allValidationGates - 1
            assertBool
              "only other stanzas remain unassigned"
              (all (Text.isPrefixOf "unassigned assertion: ") hyperProblems)
            let reviewed = Loader.registeredObservedAssertionCatalogue
                rlNames =
                  [ "jitml-rl-canonicals.algorithm catalog covers PPO through AlphaZero"
                  , "jitml-rl-canonicals.Phase 250 — typed cohort rejects incompatible action-domain pairs"
                  , "jitml-rl-canonicals.Phase 250 — typed cohort accepts canonical pairs with the exact action domain and trainer kind"
                  , "jitml-rl-canonicals.Phase 250 — every canonical convergence cohort constructs and renders a byte-identical trainer kind"
                  , "jitml-rl-canonicals.canonical RL environment catalog exposes native product dynamics metadata (Sprint 25.1)"
                  , "jitml-rl-canonicals.VecEnv steps 16 product env instances deterministically (Sprint 25.1)"
                  , "jitml-rl-canonicals.product RL neural configs use widened 256-hidden networks (Sprint 25.2)"
                  , "jitml-rl-canonicals.MaskablePPO KeyDoorGrid product config enables phase-aware count exploration (Sprint 25.3)"
                  , "jitml-rl-canonicals.PPO trained-policy CartPole rollout regenerates deterministically without fixtures"
                  , "jitml-rl-canonicals.scaffolding: deterministic RL loop records rollout transitions in the replay buffer"
                  , "jitml-rl-canonicals.AlphaZero self-play records legal Connect 4 columns"
                  , "jitml-rl-canonicals.AlphaZero transcripts regenerate deterministically without fixtures"
                  , "jitml-rl-canonicals.AlphaZero terminal evaluators use canonical game rules (Sprint 9.12)"
                  , "jitml-rl-canonicals.per-algorithm trained-policy rollouts regenerate deterministically without fixtures"
                  , "jitml-rl-canonicals.rl-canonicals consumes cabal.project rl_steps and rl_eval_episodes knobs"
                  , "jitml-rl-canonicals.convergence threshold lookup covers every algorithm rollout cohort (Sprint 13.6)"
                  , "jitml-rl-canonicals.passesConvergence is a correct boundary predicate (Sprint 13.6 unit)"
                  , "jitml-rl-canonicals.real measured-median PPO/cartpole convergence + sample-efficiency metric (Sprint 9.13)"
                  , "jitml-rl-canonicals.RL row evidence asserts hashes, device evidence, convergence, and non-synthetic transitions (Sprint 25.3)"
                  , "jitml-rl-canonicals.RL product rows expose concrete thresholded evidence bars (Sprint 25.3)"
                  , "jitml-rl-canonicals.Phase 251 — compiled RL plan reproduces each canonical row's exact executed counts"
                  , "jitml-rl-canonicals.Phase 252 — evaluation evidence distinguishes environment termination from horizon truncation"
                  , "jitml-rl-canonicals.AlphaZero arena win-rate convergence against the baseline opponent (Sprint 9.13)"
                  , "jitml-rl-canonicals.scaffolding: simulator loop is run-to-run deterministic across the canonical env catalog (Sprint 13.6 + 13.5)"
                  , "jitml-rl-canonicals.scaffolding: KeyDoorGrid-v0 canonical coverage is deterministic and maskable (Sprint 8.9 + 9.8)"
                  , "jitml-rl-canonicals.atari-subset uses explicit ROM policy and optional ALE smoke validation (Sprint 8.8)"
                  , "jitml-rl-canonicals.PPO real loss math runs deterministically against the canonical PPO/cartpole rollout (Sprint 13.8)"
                  , "jitml-rl-canonicals.every Sprint 13.8 loss module returns a finite value on the canonical trajectory"
                  , "jitml-rl-canonicals.PPO trainer learns cartpole through the differentiable MLP (Sprint 13.8 + 13.9 seam)"
                  , "jitml-rl-canonicals.PPO trains and improves on cartpole through the substrate JIT device (Sprint 8.11 --linux-cpu)"
                  , "jitml-rl-canonicals.PPO trainer is bit-deterministic across two fresh runs (Sprint 13.8 determinism)"
                  , "jitml-rl-canonicals.every on-policy variant trains and improves on cartpole (Sprint 13.8 A2C/TRPO/MaskablePPO/RecurrentPPO)"
                  , "jitml-rl-canonicals.on-policy variants expose distinct update behavior (Sprint 25.2)"
                  , "jitml-rl-canonicals.DDPG continuous actor-critic runs deterministically on pendulum (Sprint 13.8 continuous seam)"
                  , "jitml-rl-canonicals.policy/value network forward emits a valid policy distribution (Sprint 13.9)"
                  , "jitml-rl-canonicals.policy/value network gradient update reduces an MCTS self-play loss (Sprint 13.9)"
                  , "jitml-rl-canonicals.AlphaZero self-play generation runs deterministically and reports an arena win rate (Sprint 13.9)"
                  , "jitml-rl-canonicals.network-driven MCTS self-play is deterministic and legal (Sprint 13.9 production prior)"
                  , "jitml-rl-canonicals.AlphaZero self-play is game-specific with persistent MCTS cache evidence (Sprint 26.1)"
                  , "jitml-rl-canonicals.AlphaZero per-game arena evidence writes refined completed checkpoints (Sprint 26.2 / 10.12)"
                  , "jitml-rl-canonicals.MCTS visit-count target is a valid search-derived distribution (Sprint 13.9 visit targets)"
                  , "jitml-rl-canonicals.MCTS visit-count target evaluates leaves through the substrate JIT device (Sprint 9.10 --linux-cpu)"
                  , "jitml-rl-canonicals.trained PolicyValueNet weights round-trip through the .jmw1 checkpoint blob (Sprint 13.9)"
                  , "jitml-rl-canonicals.RL command envelopes parse after render"
                  , "jitml-rl-canonicals.RL event envelopes round-trip through proto3-compatible bytes"
                  , "jitml-rl-canonicals.generated RL bindings match typed evidence envelopes"
                  , "jitml-rl-canonicals.RL evidence publication preserves values above the uint32 range"
                  ]
                slNames =
                  [ "jitml-sl-canonicals.canonical supervised problems are populated"
                  , "jitml-sl-canonicals.trainable canonical SL cohort covers every product row (Sprint 8.12)"
                  , "jitml-sl-canonicals.canonical epoch permutation is seeded, exact, and sample-preserving (Sprint 10.6)"
                  , "jitml-sl-canonicals.CIFAR ViT served graph retains its exact trained parameter layout (Sprint 10.6)"
                  , "jitml-sl-canonicals.ProductRow architecture features match literal LayerGraph topology (Sprint 24.1)"
                  , "jitml-sl-canonicals.literal supervised graph topologies carry documented named blocks (Sprint 24.1)"
                  , "jitml-sl-canonicals.feature parity rejects a simplified graph for a richer row (Sprint 24.1)"
                  , "jitml-sl-canonicals.supervised experiment Dhall resolves the canonical problem row (Sprint 8.12)"
                  , "jitml-sl-canonicals.Fashion-MNIST carries real train/test image and label SHA pins (Sprint 8.12)"
                  , "jitml-sl-canonicals.CIFAR archives carry real SHA pins and parse binary batches (Sprint 8.12)"
                  , "jitml-sl-canonicals.California Housing archive pin and regression parser use real row format (Sprint 8.12)"
                  , "jitml-sl-canonicals.Tiny ImageNet archive pin and metadata parsers use real file formats (Sprint 8.12)"
                  , "jitml-sl-canonicals.Tiny ImageNet training interleaves canonical labels and preserves every bounded prefix"
                  , "jitml-sl-canonicals.Tiny ImageNet gradient and selection prefixes both cover all 200 classes"
                  , "jitml-sl-canonicals.Tiny ImageNet selection validates class metadata before bounding image decoding"
                  , "jitml-sl-canonicals.Tiny ImageNet held-out decoding retains annotation order"
                  , "jitml-sl-canonicals.dataset refs fetch and SHA-verify through HasMinIO"
                  , "jitml-sl-canonicals.verified artifact reads reject corrupt canonical bytes before decode (Sprint 22.3)"
                  , "jitml-sl-canonicals.sl-canonicals consumes cabal.project sl_epochs and sl_batch knobs"
                  , "jitml-sl-canonicals.training command envelopes parse after render"
                  , "jitml-sl-canonicals.training event envelopes round-trip through proto3-compatible bytes"
                  , "jitml-sl-canonicals.SL classifier converges on a separable synthetic task (Sprint 13.4 network seam)"
                  , "jitml-sl-canonicals.SL classifier converges through the substrate JIT device (Sprint 8.10 --linux-cpu)"
                  , "jitml-sl-canonicals.real SL metrics: validation-driven selection, real CE loss, throughput (Sprint 8.13)"
                  , "jitml-sl-canonicals.canonical permuted device training replays weights, metrics, and update count (Sprint 10.6)"
                  , "jitml-sl-canonicals.supervised row evidence assertions cover split, throughput, hashes, and convergence (Sprint 24.2)"
                  , "jitml-sl-canonicals.supervised row assertions reject invalid or smoke-only learning evidence (Sprint 24.2)"
                  , "jitml-sl-canonicals.underpowered two-step supervised evidence fails the literature bar (Sprint 24.2)"
                  , "jitml-sl-canonicals.SL regression converges through the substrate JIT device (Sprint 8.12 --linux-cpu)"
                  , "jitml-sl-canonicals.all canonical SL architectures execute a substrate-backed train step (Sprint 8.12 --linux-cpu)"
                  , "jitml-sl-canonicals.all eleven trained canonical programs equal Store-loaded V2 inference on the same substrate (Sprint 10.6)"
                  , "jitml-sl-canonicals.all eleven live supervised latest pointers load exact V2 runtime identity (Sprint 10.6 Live)"
                  , "jitml-sl-canonicals.SL classifier training is run-to-run deterministic (Sprint 13.4)"
                  , "jitml-sl-canonicals.IDX image + label parsers round-trip the canonical MNIST format (Sprint 13.4)"
                  , "jitml-sl-canonicals.gunzip transparently decompresses the canonical compressed blob (Sprint 13.4)"
                  , "jitml-sl-canonicals.classifier trains over (gzipped) IDX bytes through the bounded entry (Sprint 13.4)"
                  , "jitml-sl-canonicals.SL convergence threshold table covers the classification problems (Sprint 13.4)"
                  , "jitml-sl-canonicals.passesSlConvergence accepts target and rejects below the slack band (Sprint 13.4)"
                  , "jitml-sl-canonicals.live all canonical SL rows materialize staged bytes and train through the substrate runtime (Sprint 8.12 Live)"
                  , "jitml-sl-canonicals.live MNIST SL training clears the convergence threshold (Sprint 13.4 Live)"
                  ]
                aleName =
                  "jitml-rl-canonicals.atari-subset uses explicit ROM policy and optional ALE smoke validation (Sprint 8.8)"
                negativeAssignments = Loader.negativeControlAssertionCatalogue
                localAssignments = Loader.negativeLocalAssertionCatalogue
                categoryNames = fmap PlanDoc.assertionIdentity negativeAssignments
                localNames = fmap PlanDoc.assertionIdentity localAssignments
                unitAssignments = Loader.unitLocalAssertionCatalogue
                unitNames = fmap PlanDoc.assertionIdentity unitAssignments
                hostAssignments = Loader.hostRuntimeAssertionCatalogue
                hostNames = fmap PlanDoc.assertionIdentity hostAssignments
                hostNegativeNames = filter (Text.isPrefixOf "jitml-negative-controls.") hostNames
                hostUnitNames = filter (Text.isPrefixOf "jitml-unit.") hostNames
                sourceAssignments = Loader.trackedSourceAssertionCatalogue
                sourceNames = fmap PlanDoc.assertionIdentity sourceAssignments
                sourceNegativeNames = filter (Text.isPrefixOf "jitml-negative-controls.") sourceNames
                sourceUnitNames = filter (Text.isPrefixOf "jitml-unit.") sourceNames
                checkpointAssignments = Loader.checkpointV1AssertionCatalogue
                checkpointNames = fmap PlanDoc.assertionIdentity checkpointAssignments
                checkpointNegativeNames = filter (Text.isPrefixOf "jitml-negative-controls.") checkpointNames
                checkpointUnitNames = filter (Text.isPrefixOf "jitml-unit.") checkpointNames
                backendAssignments = Loader.cpuBackendAssertionCatalogue
                backendNames = fmap PlanDoc.assertionIdentity backendAssignments
                guardAssignments = Loader.negativeGuardAssertionCatalogue
                guardNames = fmap PlanDoc.assertionIdentity guardAssignments
                convergenceAssignments = Loader.convergenceGuardAssertionCatalogue
                convergenceNames = fmap PlanDoc.assertionIdentity convergenceAssignments
                campaignAssignments = Loader.convergenceCampaignAssertionCatalogue
                campaignNames = fmap PlanDoc.assertionIdentity campaignAssignments
                productPlanAssignments = Loader.unitProductPlanAssertionCatalogue
                productPlanNames = fmap PlanDoc.assertionIdentity productPlanAssignments
                acceleratorAssignments = Loader.acceleratorBackendAssertionCatalogue
                acceleratorNames = fmap PlanDoc.assertionIdentity acceleratorAssignments
                baselineAssignments = Loader.convergenceBaselineAssertionCatalogue
                baselineNames = fmap PlanDoc.assertionIdentity baselineAssignments
                attemptAssignments = Loader.convergenceAttemptAssertionCatalogue
                attemptNames = fmap PlanDoc.assertionIdentity attemptAssignments
                integrationAssignments = Loader.integrationScenarioAssertionCatalogue
                integrationNames = fmap PlanDoc.assertionIdentity integrationAssignments
                daemonNames =
                  [ "jitml-daemon-lifecycle.lifecycle order reaches ready before serve"
                  , "jitml-daemon-lifecycle.role model: exactly the Engine computes; every role shares the skeleton"
                  , "jitml-daemon-lifecycle.endpoint status codes follow readiness"
                  , "jitml-daemon-lifecycle.daemon signals map to reload and graceful drain"
                  , "jitml-daemon-lifecycle.daemon control records reload generation and drain readiness"
                  , "jitml-daemon-lifecycle.retry policy retries transient errors"
                  , "jitml-daemon-lifecycle.daemon workload dispatcher can inject Linux CPU engine inference (Sprint 7.3)"
                  , "jitml-daemon-lifecycle.daemon dispatcher pairs Linux Stop resource effects (Sprint 12.16)"
                  , "jitml-daemon-lifecycle.generic workload effects reject Store-owned checkpoint control paths"
                  , "jitml-daemon-lifecycle.generic workload mutations reject path aliases before unweighted or weighted MinIO"
                  , "jitml-daemon-lifecycle.daemon workload dispatcher routes parsed payloads before ack (Sprint 5.4)"
                  , "jitml-daemon-lifecycle.Linux Stop attempts both deletions when either typed effect fails"
                  , "jitml-daemon-lifecycle.daemon-rendered workload Jobs enforce compute cardinality and CUDA RuntimeClass"
                  , "jitml-daemon-lifecycle.test delivery simulation observes a decision without settling a receipt"
                  , "jitml-daemon-lifecycle.malformed typed delivery fails decode before the handler"
                  , "jitml-daemon-lifecycle.daemon consumer batch with zero budget does not open a session"
                  , "jitml-daemon-lifecycle.the batch window cancels a batched forward pass but never a control command (Phase 262)"
                  , "jitml-daemon-lifecycle.consumerLoopExit short-circuits on first PulsarFailed (Sprint 5.5)"
                  , "jitml-daemon-lifecycle.daemon handler router uses LiveConfig dedup cache size (Sprint 5.5)"
                  , "jitml-daemon-lifecycle.dedup cache expires entries at LiveConfig TTL boundary (Sprint 5.5)"
                  , "jitml-daemon-lifecycle.hot reload resizes dedup caches without losing newest live entries"
                  , "jitml-daemon-lifecycle.semantic command identity is stable and plan-bound"
                  , "jitml-daemon-lifecycle.semantic command identity is encoding-independent after typed decode"
                  , "jitml-daemon-lifecycle.inference request and result protobuf envelopes round-trip"
                  , "jitml-daemon-lifecycle.local proto3 bytes decode through the proto-lens generated InferenceRequest"
                  , "jitml-daemon-lifecycle.daemon subscription plans are opaque topology-derived borrowed cursors"
                  , "jitml-daemon-lifecycle.runtime workload dispatch is restricted by role and command domain"
                  , "jitml-daemon-lifecycle.Apple host Stops refine to exact keyed cancel-or-drain actions"
                  , "jitml-daemon-lifecycle.Apple host AlphaZero starts refine to an executable host action"
                  , "jitml-daemon-lifecycle.workload placement routes Apple Metal starts to host command topics (Sprint 5.11)"
                  , "jitml-daemon-lifecycle.daemon runtime summary includes client acquisition and subscription settings (Sprints 5.4/5.5)"
                  , "jitml-daemon-lifecycle.Apple Metal acquire status renders success and failure (Sprint 5.10)"
                  , "jitml-daemon-lifecycle.Engine service client exposes only artifact and messaging capabilities (Sprint 12.16)"
                  , "jitml-daemon-lifecycle.daemon client settings are projected by active role (Sprint 12.16)"
                  , "jitml-daemon-lifecycle.daemon client probe invokes non-Pulsar capability clients (Sprint 5.4)"
                  , "jitml-daemon-lifecycle.daemon workload effects invoke non-Pulsar clients (Sprint 5.4)"
                  , "jitml-daemon-lifecycle.actual Linux stateful PV projection.PV consumer parser binds a running container to the actual registry"
                  , "jitml-daemon-lifecycle.actual Linux stateful PV projection.PV consumer parser accepts safe static subPath and refuses expressions or traversal"
                  , "jitml-daemon-lifecycle.actual Linux stateful PV projection.PV consumer parser ignores a foreign namespace claim alias"
                  , "jitml-daemon-lifecycle.actual Linux stateful PV projection.PV consumer parser refuses malformed active identities"
                  , "jitml-daemon-lifecycle.actual Linux stateful PV projection.effective unit properties accept the real preceding modprobe record"
                  , "jitml-daemon-lifecycle.actual Linux stateful PV projection.effective unit properties require both projection dependencies"
                  , "jitml-daemon-lifecycle.actual Linux stateful PV projection.effective unit properties require exact verifier executable and arguments"
                  , "jitml-daemon-lifecycle.actual Linux stateful PV projection.effective unit properties reject an ignored verifier failure"
                  ]
                daemonRuntimeNames =
                  [ "jitml-daemon-lifecycle.one-shot daemon HTTP server exposes healthz"
                  , "jitml-daemon-lifecycle.live readyz follows the shared control state"
                  , "jitml-daemon-lifecycle.Coordinator readyz requires exact topics, role subscriptions, and probes"
                  , "jitml-daemon-lifecycle.default batch capability captures the real monotonic admission time"
                  , "jitml-daemon-lifecycle.Engine refuses to enter publication after the batch deadline"
                  , "jitml-daemon-lifecycle.invalid semantic command identity Nacks without dispatch"
                  , "jitml-daemon-lifecycle.Apple cluster Stops forward exactly once to host command topics"
                  , "jitml-daemon-lifecycle.equal payloads with distinct receipts settle twice but dispatch once"
                  , "jitml-daemon-lifecycle.dispatch failure Nacks without a dedup mark and redelivery dispatches again"
                  , "jitml-daemon-lifecycle.settlement failure surfaces after exactly one handler decision"
                  , "jitml-daemon-lifecycle.bounded Done drains before return and ownership controls cleanup"
                  , "jitml-daemon-lifecycle.batch command commits survive cancellation of a later command"
                  ]
                daemonProcessNames =
                  [ "jitml-daemon-lifecycle.actual jitml executable is linked with the threaded RTS"
                  , "jitml-daemon-lifecycle.actual jitml service SIGTERM drops readiness and drains one in-flight delivery"
                  , "jitml-daemon-lifecycle.actual jitml service enforces configured drain deadline and joins forced cleanup"
                  , "jitml-daemon-lifecycle.actual jitml service reloads LiveConfig and drains restart-required BootConfig changes"
                  , "jitml-daemon-lifecycle.actual Webapp service survives LiveConfig reloads and exits cleanly on SIGTERM"
                  , "jitml-daemon-lifecycle.actual jitml service fails closed without a valid adjacent LiveConfig"
                  ]
                daemonStorageNames =
                  [ "jitml-daemon-lifecycle.actual Linux stateful PV projection.PV projection preserves restored Linux metadata"
                  , "jitml-daemon-lifecycle.actual Linux stateful PV projection.PV projection initializes only genuinely new leaves"
                  , "jitml-daemon-lifecycle.actual Linux stateful PV projection.PV projection refuses file backing without overwrite"
                  , "jitml-daemon-lifecycle.actual Linux stateful PV projection.PV projection refuses symlink backing without overwrite"
                  , "jitml-daemon-lifecycle.actual Linux stateful PV projection.PV projection refuses a wrong existing bind without overwrite"
                  , "jitml-daemon-lifecycle.actual Linux stateful PV projection.late node projection leaves an existing consumer stale and refuses it"
                  , "jitml-daemon-lifecycle.actual Linux stateful PV projection.systemd component ordering blocks failed projection and survives a cold restart"
                  , "jitml-daemon-lifecycle.actual Linux stateful PV projection.static subPath requires the selected physical child instead of the PV root"
                  ]
                daemonLiveNames =
                  [ "jitml-daemon-lifecycle.live typed-executable WorkflowMatrix executes every current-substrate CLI cell fail-closed (Sprint 12.11)"
                  , "jitml-daemon-lifecycle.live daemon places StartRLRun by substrate and Linux emits rl.event episodes (Sprint 13.5/13.6/12.12)"
                  , "jitml-daemon-lifecycle.live PPO cartpole convergence through daemon dispatch clears the literature threshold (Sprint 13.6)"
                  , "jitml-daemon-lifecycle.live generic ARS CLI binds actual host execution to its full compiled checkpoint and trajectory"
                  , "jitml-daemon-lifecycle.live generic ARS daemon binds Linux host publication or actual Apple host forwarding"
                  ]
                bootstrapLifecycleNames =
                  [ "jitml-unit.bootstrap lifecycle delegation." <> lane <> "." <> name
                  | lane <- ["apple-silicon", "linux-cpu", "linux-cuda"]
                  , name <-
                      [ "down delegates exact implemented target after build"
                      , "ordinary purge delegates exact reset target"
                      , "full purge delegates the implemented full flag exactly once"
                      , "unknown/extra lifecycle arguments refuse before build or mutation"
                      , "CLI failure17 propagates for down and both purges without fallback"
                      ]
                  ]
                runContractReviewedNames = fmap PlanDoc.assertionIdentity Loader.reviewedRunContractAssertionCatalogue
                pulsarReviewedNames = fmap PlanDoc.assertionIdentity Loader.reviewedPulsarTransportAssertionCatalogue
                clusterFixtureReviewedNames = fmap PlanDoc.assertionIdentity Loader.reviewedClusterFixtureAssertionCatalogue
                externalBarReviewedNames = fmap PlanDoc.assertionIdentity Loader.reviewedExternalBarAssertionCatalogue
                aggregationReviewedNames = fmap PlanDoc.assertionIdentity Loader.reviewedProductAggregationAssertionCatalogue
                lifecycleTopologyReviewedNames = fmap PlanDoc.assertionIdentity Loader.reviewedLifecycleTopologyAssertionCatalogue
                statusCoreReviewedNames = fmap PlanDoc.assertionIdentity Loader.reviewedStatusCoreAssertionCatalogue
                lifecycleFilesystemReviewedNames = fmap PlanDoc.assertionIdentity Loader.reviewedLifecycleFilesystemAssertionCatalogue
                reportMeasurementReviewedNames = fmap PlanDoc.assertionIdentity Loader.reviewedReportMeasurementAssertionCatalogue
                validationDigestReviewedNames = fmap PlanDoc.assertionIdentity Loader.reviewedValidationDigestAssertionCatalogue
                statusLoaderReviewedNames = fmap PlanDoc.assertionIdentity Loader.reviewedStatusLoaderAssertionCatalogue
                numericMathReviewedNames = fmap PlanDoc.assertionIdentity Loader.reviewedNumericMathAssertionCatalogue
                evidenceIOReviewedNames = fmap PlanDoc.assertionIdentity Loader.reviewedEvidenceIOAssertionCatalogue
                projectionCodegenReviewedNames = fmap PlanDoc.assertionIdentity Loader.reviewedProjectionCodegenAssertionCatalogue
                resourceRenderingReviewedNames = fmap PlanDoc.assertionIdentity Loader.reviewedResourceRenderingAssertionCatalogue
                simulatedTrainerReviewedNames = fmap PlanDoc.assertionIdentity Loader.reviewedSimulatedTrainerAssertionCatalogue
                workloadPlanReviewedNames = fmap PlanDoc.assertionIdentity Loader.reviewedWorkloadPlanAssertionCatalogue
                hostRegistryReviewedNames = fmap PlanDoc.assertionIdentity Loader.reviewedHostRegistryAssertionCatalogue
                protocolKernelReviewedNames = fmap PlanDoc.assertionIdentity Loader.reviewedProtocolKernelAssertionCatalogue
                runContractRemainingReviewedNames = fmap PlanDoc.assertionIdentity Loader.reviewedRunContractRemainingAssertionCatalogue
                integrationRenderingReviewedNames = fmap PlanDoc.assertionIdentity Loader.reviewedIntegrationRenderingAssertionCatalogue
                bootstrapProfileReviewedNames = fmap PlanDoc.assertionIdentity Loader.reviewedBootstrapProfileAssertionCatalogue
                journalFixtureReviewedNames = fmap PlanDoc.assertionIdentity Loader.reviewedJournalFixtureAssertionCatalogue
                cliOverrideReviewedNames = fmap PlanDoc.assertionIdentity Loader.reviewedCliOverrideAssertionCatalogue
                observedFoundationNames = fmap PlanDoc.assertionIdentity Loader.observedFoundationAssertionCatalogue
                e2eReviewedNames = fmap PlanDoc.assertionIdentity Loader.reviewedE2eAssertionCatalogue
                liveIntegrationReviewedNames = fmap PlanDoc.assertionIdentity Loader.reviewedLiveIntegrationAssertionCatalogue
                documentationReviewedNames = fmap PlanDoc.assertionIdentity Loader.reviewedDocumentationAssertionCatalogue
                processFamilyReviewedNames = fmap PlanDoc.assertionIdentity Loader.reviewedProcessFamilyAssertionCatalogue
                tuningLiveReviewedNames = fmap PlanDoc.assertionIdentity Loader.reviewedTuningLiveAssertionCatalogue
                supervisedReadinessLiveNames =
                  [ "jitml-integration.Phase 303.2 affected supervised rows.Tiny ImageNet retains five real prescribed outcomes and exact served index zero"
                  , "jitml-integration.Phase 303.2 affected supervised rows.CIFAR-100 retains five real prescribed outcomes and exact served index zero"
                  ]
                onPolicyReadinessLiveNames =
                  [ "jitml-integration.Phase 304.1 affected on-policy rows."
                      <> rowName
                      <> " retains five real outcomes and physical served replay"
                  | rowName <-
                      [ "PPO/mountain-car"
                      , "PPO/key-door-grid"
                      , "A2C/cartpole"
                      , "A2C/mountain-car"
                      , "A2C/lunar-lander"
                      , "A2C/key-door-grid"
                      , "MaskablePPO/mountain-car"
                      , "MaskablePPO/key-door-grid"
                      , "RecurrentPPO/mountain-car"
                      , "RecurrentPPO/key-door-grid"
                      ]
                  ]
                checkpointFormatReviewedNames = fmap PlanDoc.assertionIdentity Loader.reviewedCheckpointFormatAssertionCatalogue
                cliLifecycleReviewedNames = fmap PlanDoc.assertionIdentity Loader.reviewedCliLifecycleAssertionCatalogue
                snapshotGcReviewedNames = fmap PlanDoc.assertionIdentity Loader.reviewedSnapshotGcAssertionCatalogue
                configurationSchemaReviewedNames = fmap PlanDoc.assertionIdentity Loader.reviewedConfigurationSchemaAssertionCatalogue
                integrationChartReviewedNames = fmap PlanDoc.assertionIdentity Loader.reviewedIntegrationChartAssertionCatalogue
                integrationFilesystemReviewedNames = fmap PlanDoc.assertionIdentity Loader.reviewedIntegrationFilesystemAssertionCatalogue
                integrationLocalReviewedNames = fmap PlanDoc.assertionIdentity Loader.reviewedIntegrationLocalAssertionCatalogue
                remainingUnitReviewedNames =
                  [ PlanDoc.assertionIdentity entry
                  | entry <- Loader.reviewedRemainingAssertionCatalogue
                  , PlanDoc.assertionTranscript entry == PlanDoc.FullAssertion JitmlUnit LinuxCPU
                  ]
                remainingIntegrationReviewedNames =
                  [ PlanDoc.assertionIdentity entry
                  | entry <- Loader.reviewedRemainingAssertionCatalogue
                  , PlanDoc.assertionTranscript entry == PlanDoc.FullAssertion JitmlIntegration LinuxCPU
                  ]
                cacheProbeReviewedNames = fmap PlanDoc.assertionIdentity Loader.reviewedCacheProbeAssertionCatalogue
                environmentSearchReviewedNames = fmap PlanDoc.assertionIdentity Loader.reviewedEnvironmentSearchAssertionCatalogue
                modelTranscriptReviewedNames = fmap PlanDoc.assertionIdentity Loader.reviewedModelTranscriptAssertionCatalogue
                protocolDslReviewedNames = fmap PlanDoc.assertionIdentity Loader.reviewedProtocolDslAssertionCatalogue
                commandPrerequisiteReviewedNames = fmap PlanDoc.assertionIdentity Loader.reviewedCommandPrerequisiteAssertionCatalogue
                reportCompositionReviewedNames = fmap PlanDoc.assertionIdentity Loader.reviewedReportCompositionAssertionCatalogue
                negativeNames =
                  categoryNames
                    <> localNames
                    <> hostNegativeNames
                    <> sourceNegativeNames
                    <> checkpointNegativeNames
                    <> guardNames
                reviewedNames =
                  hyperNames
                    <> rlNames
                    <> slNames
                    <> negativeNames
                    <> unitNames
                    <> bootstrapLifecycleNames
                    <> runContractReviewedNames
                    <> pulsarReviewedNames
                    <> clusterFixtureReviewedNames
                    <> externalBarReviewedNames
                    <> aggregationReviewedNames
                    <> lifecycleTopologyReviewedNames
                    <> statusCoreReviewedNames
                    <> lifecycleFilesystemReviewedNames
                    <> reportMeasurementReviewedNames
                    <> validationDigestReviewedNames
                    <> statusLoaderReviewedNames
                    <> numericMathReviewedNames
                    <> evidenceIOReviewedNames
                    <> projectionCodegenReviewedNames
                    <> resourceRenderingReviewedNames
                    <> simulatedTrainerReviewedNames
                    <> workloadPlanReviewedNames
                    <> hostRegistryReviewedNames
                    <> protocolKernelReviewedNames
                    <> runContractRemainingReviewedNames
                    <> integrationRenderingReviewedNames
                    <> bootstrapProfileReviewedNames
                    <> journalFixtureReviewedNames
                    <> cliOverrideReviewedNames
                    <> observedFoundationNames
                    <> e2eReviewedNames
                    <> liveIntegrationReviewedNames
                    <> documentationReviewedNames
                    <> processFamilyReviewedNames
                    <> tuningLiveReviewedNames
                    <> supervisedReadinessLiveNames
                    <> onPolicyReadinessLiveNames
                    <> checkpointFormatReviewedNames
                    <> cliLifecycleReviewedNames
                    <> snapshotGcReviewedNames
                    <> configurationSchemaReviewedNames
                    <> integrationChartReviewedNames
                    <> integrationFilesystemReviewedNames
                    <> integrationLocalReviewedNames
                    <> remainingUnitReviewedNames
                    <> remainingIntegrationReviewedNames
                    <> cacheProbeReviewedNames
                    <> environmentSearchReviewedNames
                    <> modelTranscriptReviewedNames
                    <> protocolDslReviewedNames
                    <> commandPrerequisiteReviewedNames
                    <> reportCompositionReviewedNames
                    <> hostUnitNames
                    <> sourceUnitNames
                    <> checkpointUnitNames
                    <> backendNames
                    <> convergenceNames
                    <> campaignNames
                    <> productPlanNames
                    <> acceleratorNames
                    <> baselineNames
                    <> attemptNames
                    <> integrationNames
                    <> daemonNames
                    <> daemonRuntimeNames
                    <> daemonProcessNames
                    <> daemonStorageNames
                    <> daemonLiveNames
                reviewedEntries =
                  [ case Record.inventoryEntryGate entry of
                      JitmlE2e -> entry {Record.inventoryEntryCases = e2eReviewedNames}
                      JitmlRlCanonicals -> entry {Record.inventoryEntryCases = rlNames}
                      JitmlSlCanonicals -> entry {Record.inventoryEntryCases = slNames}
                      JitmlNegativeControls -> entry {Record.inventoryEntryCases = negativeNames}
                      JitmlIntegration ->
                        entry
                          { Record.inventoryEntryCases =
                              integrationNames
                                <> integrationRenderingReviewedNames
                                <> liveIntegrationReviewedNames
                                <> tuningLiveReviewedNames
                                <> supervisedReadinessLiveNames
                                <> onPolicyReadinessLiveNames
                                <> integrationChartReviewedNames
                                <> integrationFilesystemReviewedNames
                                <> integrationLocalReviewedNames
                                <> remainingIntegrationReviewedNames
                          }
                      JitmlDaemonLifecycle ->
                        entry
                          { Record.inventoryEntryCases =
                              daemonNames <> daemonRuntimeNames <> daemonProcessNames <> daemonStorageNames <> daemonLiveNames
                          }
                      JitmlBackends ->
                        entry
                          { Record.inventoryEntryCases = Record.inventoryEntryCases entry <> backendNames <> acceleratorNames
                          }
                      JitmlModelConvergence ->
                        entry
                          { Record.inventoryEntryCases = convergenceNames <> campaignNames <> baselineNames <> attemptNames
                          }
                      JitmlUnit ->
                        entry
                          { Record.inventoryEntryCases =
                              Record.inventoryEntryCases entry
                                <> unitNames
                                <> bootstrapLifecycleNames
                                <> runContractReviewedNames
                                <> pulsarReviewedNames
                                <> clusterFixtureReviewedNames
                                <> externalBarReviewedNames
                                <> aggregationReviewedNames
                                <> lifecycleTopologyReviewedNames
                                <> statusCoreReviewedNames
                                <> lifecycleFilesystemReviewedNames
                                <> reportMeasurementReviewedNames
                                <> validationDigestReviewedNames
                                <> statusLoaderReviewedNames
                                <> numericMathReviewedNames
                                <> evidenceIOReviewedNames
                                <> projectionCodegenReviewedNames
                                <> resourceRenderingReviewedNames
                                <> simulatedTrainerReviewedNames
                                <> workloadPlanReviewedNames
                                <> hostRegistryReviewedNames
                                <> protocolKernelReviewedNames
                                <> runContractRemainingReviewedNames
                                <> bootstrapProfileReviewedNames
                                <> journalFixtureReviewedNames
                                <> cliOverrideReviewedNames
                                <> observedFoundationNames
                                <> documentationReviewedNames
                                <> processFamilyReviewedNames
                                <> checkpointFormatReviewedNames
                                <> cliLifecycleReviewedNames
                                <> snapshotGcReviewedNames
                                <> configurationSchemaReviewedNames
                                <> cacheProbeReviewedNames
                                <> environmentSearchReviewedNames
                                <> modelTranscriptReviewedNames
                                <> protocolDslReviewedNames
                                <> commandPrerequisiteReviewedNames
                                <> remainingUnitReviewedNames
                                <> reportCompositionReviewedNames
                                <> hostUnitNames
                                <> sourceUnitNames
                                <> checkpointUnitNames
                                <> productPlanNames
                          }
                      _ -> entry
                  | entry <- hyperEntries
                  ]
            reviewedObserved <-
              either (assertFailure . Text.unpack) pure (Record.mkObservedInventory fixtureStamp reviewedEntries)
            length remainingUnitReviewedNames @?= 12
            length remainingIntegrationReviewedNames @?= 7
            Record.sha256Hex
              ( Text.Encoding.encodeUtf8
                  (Text.intercalate "\n" (sort (remainingUnitReviewedNames <> remainingIntegrationReviewedNames)))
              )
              @?= "418306bf98e5156ec57d82f791ebb90c49566ff0eb71890313bd100c1f26798a"
            let remainingInputs input = filter (elem input . PlanDoc.assertionInputs) Loader.reviewedRemainingAssertionCatalogue
            length
              (remainingInputs (PlanDoc.RuntimeInput LinuxCPU "local:tracked-worktree-sources" "candidate"))
              @?= 9
            length
              (remainingInputs (PlanDoc.RuntimeInput LinuxCPU "local:posix-temporary-filesystem" "candidate"))
              @?= 2
            length (remainingInputs (PlanDoc.RuntimeInput LinuxCPU "local:quickcheck-random-seed" "candidate"))
              @?= 2
            length
              (remainingInputs (PlanDoc.RuntimeInput LinuxCPU "local:runtime-probe-subprocesses" "candidate"))
              @?= 5
            length (remainingInputs (PlanDoc.RuntimeInput LinuxCPU "local:onednn-jit-execution" "candidate"))
              @?= 1
            length (remainingInputs (PlanDoc.JournalInput "328.1" "historical-cuda-journal")) @?= 1
            length (remainingInputs (PlanDoc.JournalInput "321.15" "cpu-campaign")) @?= 1
            length (remainingInputs (PlanDoc.JournalInput "323.15" "cuda-campaign")) @?= 1
            length (remainingInputs (PlanDoc.JournalInput "324.15" "apple-campaign")) @?= 1
            assertBool "remaining controls retain their owner" $
              all (\entry -> PlanDoc.assertionOwner entry == "328.1") Loader.reviewedRemainingAssertionCatalogue
            length integrationLocalReviewedNames @?= 21
            Record.sha256Hex
              (Text.Encoding.encodeUtf8 (Text.intercalate "\n" (sort integrationLocalReviewedNames)))
              @?= "4ae4ca0421ae78a98223ceae54e4b50dd10085fec9e79e5b9fc3ab7800745dea"
            let integrationLocalInputs input = filter (elem input . PlanDoc.assertionInputs) Loader.reviewedIntegrationLocalAssertionCatalogue
            length
              ( integrationLocalInputs
                  (PlanDoc.RuntimeInput LinuxCPU "local:child-process-and-posix-shell" "candidate")
              )
              @?= 4
            length (integrationLocalInputs (PlanDoc.RuntimeInput LinuxCPU "local:monotonic-clock" "candidate"))
              @?= 4
            length
              ( integrationLocalInputs
                  (PlanDoc.RuntimeInput LinuxCPU "local:thread-scheduling-and-timeouts" "candidate")
              )
              @?= 1
            length
              (integrationLocalInputs (PlanDoc.RuntimeInput LinuxCPU "local:loopback-port-binding" "candidate"))
              @?= 1
            length
              (integrationLocalInputs (PlanDoc.RuntimeInput LinuxCPU "local:process-environment" "candidate"))
              @?= 1
            length
              (integrationLocalInputs (PlanDoc.RuntimeInput LinuxCPU "local:tracked-worktree-sources" "candidate"))
              @?= 3
            assertBool "local integration controls retain their owner and full transcript" $
              all
                ( \entry ->
                    PlanDoc.assertionOwner entry == "328.1"
                      && PlanDoc.assertionTranscript entry == PlanDoc.FullAssertion JitmlIntegration LinuxCPU
                )
                Loader.reviewedIntegrationLocalAssertionCatalogue
            length reportCompositionReviewedNames @?= 11
            Record.sha256Hex
              (Text.Encoding.encodeUtf8 (Text.intercalate "\n" (sort reportCompositionReviewedNames)))
              @?= "f1a7270cecc70dfa3234160a89ba2fdfee509af7af0d0c5ad2c87a914e71e66a"
            let reportCompositionInputs input = filter (elem input . PlanDoc.assertionInputs) Loader.reviewedReportCompositionAssertionCatalogue
            length
              ( reportCompositionInputs
                  (PlanDoc.RuntimeInput LinuxCPU "local:posix-temporary-filesystem" "candidate")
              )
              @?= 7
            length
              (reportCompositionInputs (PlanDoc.RuntimeInput LinuxCPU "local:secure-random-key" "candidate"))
              @?= 7
            length
              ( reportCompositionInputs
                  (PlanDoc.RuntimeInput LinuxCPU "local:fixture-worker-child-process" "candidate")
              )
              @?= 7
            length (reportCompositionInputs (PlanDoc.RuntimeInput LinuxCPU "local:monotonic-clock" "candidate"))
              @?= 7
            length
              ( reportCompositionInputs
                  (PlanDoc.RuntimeInput LinuxCPU "local:thread-scheduling-and-timeouts" "candidate")
              )
              @?= 7
            length (reportCompositionInputs (PlanDoc.JournalInput "328.1" "historical-cuda-journal")) @?= 1
            assertBool "report composition controls retain their unit owner and full transcript" $
              all
                ( \entry ->
                    PlanDoc.assertionOwner entry == "328.1"
                      && PlanDoc.assertionTranscript entry == PlanDoc.FullAssertion JitmlUnit LinuxCPU
                )
                Loader.reviewedReportCompositionAssertionCatalogue
            length commandPrerequisiteReviewedNames @?= 36
            Record.sha256Hex
              (Text.Encoding.encodeUtf8 (Text.intercalate "\n" (sort commandPrerequisiteReviewedNames)))
              @?= "c9d4bea3b107397456b1b52c6f37d684c788660f27103454342a342cf35ac7b4"
            let commandPrerequisiteInputs input =
                  filter (elem input . PlanDoc.assertionInputs) Loader.reviewedCommandPrerequisiteAssertionCatalogue
            length
              ( commandPrerequisiteInputs
                  (PlanDoc.RuntimeInput LinuxCPU "local:posix-shell-child-process" "candidate")
              )
              @?= 5
            length
              (commandPrerequisiteInputs (PlanDoc.RuntimeInput LinuxCPU "local:monotonic-clock" "candidate"))
              @?= 5
            length
              ( commandPrerequisiteInputs
                  (PlanDoc.RuntimeInput LinuxCPU "local:posix-temporary-filesystem" "candidate")
              )
              @?= 5
            length
              (commandPrerequisiteInputs (PlanDoc.RuntimeInput LinuxCPU "local:process-context" "candidate"))
              @?= 3
            length
              ( commandPrerequisiteInputs
                  (PlanDoc.RuntimeInput LinuxCPU "local:tracked-worktree-sources" "candidate")
              )
              @?= 4
            assertBool "command and prerequisite controls retain their unit owner and full transcript" $
              all
                ( \entry ->
                    PlanDoc.assertionOwner entry == "328.1"
                      && PlanDoc.assertionTranscript entry == PlanDoc.FullAssertion JitmlUnit LinuxCPU
                )
                Loader.reviewedCommandPrerequisiteAssertionCatalogue
            length protocolDslReviewedNames @?= 33
            Record.sha256Hex
              (Text.Encoding.encodeUtf8 (Text.intercalate "\n" (sort protocolDslReviewedNames)))
              @?= "92e7a503f0d310f2650843b5d56416d981c13feebaa221db258045fd4f13adb2"
            let protocolDslInputs input = filter (elem input . PlanDoc.assertionInputs) Loader.reviewedProtocolDslAssertionCatalogue
            length
              (protocolDslInputs (PlanDoc.RuntimeInput LinuxCPU "local:posix-temporary-filesystem" "candidate"))
              @?= 4
            length
              (protocolDslInputs (PlanDoc.RuntimeInput LinuxCPU "local:posix-shell-child-process" "candidate"))
              @?= 4
            length (protocolDslInputs (PlanDoc.RuntimeInput LinuxCPU "local:monotonic-clock" "candidate")) @?= 4
            length
              (protocolDslInputs (PlanDoc.RuntimeInput LinuxCPU "local:thread-scheduling-and-timeouts" "candidate"))
              @?= 9
            length
              (protocolDslInputs (PlanDoc.RuntimeInput LinuxCPU "local:tracked-worktree-sources" "candidate"))
              @?= 4
            assertBool "protocol and DSL controls retain their unit owner and full transcript" $
              all
                ( \entry ->
                    PlanDoc.assertionOwner entry == "328.1"
                      && PlanDoc.assertionTranscript entry == PlanDoc.FullAssertion JitmlUnit LinuxCPU
                )
                Loader.reviewedProtocolDslAssertionCatalogue
            length modelTranscriptReviewedNames @?= 29
            Record.sha256Hex
              (Text.Encoding.encodeUtf8 (Text.intercalate "\n" (sort modelTranscriptReviewedNames)))
              @?= "86b1c6f6af8e93da5b090563218a1757fbcb64d3b01e59b94c91a3d010d80c5e"
            assertBool "model and transcript fixtures retain their unit owner and full transcript" $
              all
                ( \entry ->
                    PlanDoc.assertionOwner entry == "328.1"
                      && PlanDoc.assertionTranscript entry == PlanDoc.FullAssertion JitmlUnit LinuxCPU
                      && PlanDoc.assertionClass entry == PlanDoc.HermeticAssertion
                )
                Loader.reviewedModelTranscriptAssertionCatalogue
            length environmentSearchReviewedNames @?= 21
            Record.sha256Hex
              (Text.Encoding.encodeUtf8 (Text.intercalate "\n" (sort environmentSearchReviewedNames)))
              @?= "7a0e066deb807d4f1403df6f75e4a1362424bf670137aaa7385d5e0545d35790"
            length
              ( filter
                  ( elem (PlanDoc.RuntimeInput LinuxCPU "local:filesystem-path-probe" "candidate")
                      . PlanDoc.assertionInputs
                  )
                  Loader.reviewedEnvironmentSearchAssertionCatalogue
              )
              @?= 1
            assertBool "environment and search fixtures retain their unit owner and full transcript" $
              all
                ( \entry ->
                    PlanDoc.assertionOwner entry == "328.1"
                      && PlanDoc.assertionTranscript entry == PlanDoc.FullAssertion JitmlUnit LinuxCPU
                )
                Loader.reviewedEnvironmentSearchAssertionCatalogue
            length cacheProbeReviewedNames @?= 30
            Record.sha256Hex
              (Text.Encoding.encodeUtf8 (Text.intercalate "\n" (sort cacheProbeReviewedNames)))
              @?= "deb53b618b49a3b175b718e5f67c47afc57467d30758dda08f3c66ab02fcfdf7"
            let cacheProbeInputs input = filter (elem input . PlanDoc.assertionInputs) Loader.reviewedCacheProbeAssertionCatalogue
            length
              (cacheProbeInputs (PlanDoc.RuntimeInput LinuxCPU "local:posix-temporary-filesystem" "candidate"))
              @?= 11
            length (cacheProbeInputs (PlanDoc.RuntimeInput LinuxCPU "local:process-context" "candidate")) @?= 6
            length (cacheProbeInputs (PlanDoc.RuntimeInput LinuxCPU "local:monotonic-clock" "candidate")) @?= 2
            length (cacheProbeInputs (PlanDoc.RuntimeInput LinuxCPU "local:toolchain-shim-process" "candidate"))
              @?= 1
            length (cacheProbeInputs (PlanDoc.RuntimeInput LinuxCPU "local:tracked-cache-golden" "candidate"))
              @?= 1
            assertBool "cache probes retain their unit owner and full transcript" $
              all
                ( \entry ->
                    PlanDoc.assertionOwner entry == "328.1"
                      && PlanDoc.assertionTranscript entry == PlanDoc.FullAssertion JitmlUnit LinuxCPU
                )
                Loader.reviewedCacheProbeAssertionCatalogue
            length integrationFilesystemReviewedNames @?= 23
            Record.sha256Hex
              (Text.Encoding.encodeUtf8 (Text.intercalate "\n" (sort integrationFilesystemReviewedNames)))
              @?= "de07d8e8137d3ef4c54302cb18240313db3f48ccad77a05fbdd7f7237b185700"
            let integrationFilesystemInputs input =
                  filter (elem input . PlanDoc.assertionInputs) Loader.reviewedIntegrationFilesystemAssertionCatalogue
            length
              ( integrationFilesystemInputs
                  (PlanDoc.RuntimeInput LinuxCPU "local:posix-temporary-filesystem" "candidate")
              )
              @?= 23
            length
              ( integrationFilesystemInputs
                  (PlanDoc.RuntimeInput LinuxCPU "local:loopback-port-binding" "candidate")
              )
              @?= 2
            length
              (integrationFilesystemInputs (PlanDoc.RuntimeInput LinuxCPU "local:thread-scheduling" "candidate"))
              @?= 1
            assertBool "filesystem integration controls retain owner and full transcript" $
              all
                ( \entry ->
                    PlanDoc.assertionOwner entry == "328.1"
                      && PlanDoc.assertionTranscript entry == PlanDoc.FullAssertion JitmlIntegration LinuxCPU
                )
                Loader.reviewedIntegrationFilesystemAssertionCatalogue
            length integrationChartReviewedNames @?= 27
            Record.sha256Hex
              (Text.Encoding.encodeUtf8 (Text.intercalate "\n" (sort integrationChartReviewedNames)))
              @?= "4553ed415769d4350b4604f7adcc72b19e592e3ba81cd7e68ba256fa4cc75ce0"
            let integrationChartInputs input = filter (elem input . PlanDoc.assertionInputs) Loader.reviewedIntegrationChartAssertionCatalogue
            length
              (integrationChartInputs (PlanDoc.RuntimeInput LinuxCPU "local:tracked-chart-inputs" "candidate"))
              @?= 7
            length
              ( integrationChartInputs
                  (PlanDoc.RuntimeInput LinuxCPU "local:posix-temporary-filesystem" "candidate")
              )
              @?= 1
            length
              (integrationChartInputs (PlanDoc.RuntimeInput LinuxCPU "local:helm-template-subprocess" "candidate"))
              @?= 1
            length (integrationChartInputs (PlanDoc.RuntimeInput LinuxCPU "local:monotonic-clock" "candidate"))
              @?= 1
            assertBool "integration chart controls retain their owner and full transcript" $
              all
                ( \entry ->
                    PlanDoc.assertionOwner entry == "328.1"
                      && PlanDoc.assertionTranscript entry == PlanDoc.FullAssertion JitmlIntegration LinuxCPU
                )
                Loader.reviewedIntegrationChartAssertionCatalogue
            length configurationSchemaReviewedNames @?= 16
            Record.sha256Hex
              (Text.Encoding.encodeUtf8 (Text.intercalate "\n" (sort configurationSchemaReviewedNames)))
              @?= "638b0b524f849da2fceb7028a0ad20d5d8dc51bf488deab152ffc3cbefca4feb"
            let configurationSchemaInputs input =
                  filter (elem input . PlanDoc.assertionInputs) Loader.reviewedConfigurationSchemaAssertionCatalogue
            length
              ( configurationSchemaInputs
                  (PlanDoc.RuntimeInput LinuxCPU "local:posix-temporary-filesystem" "candidate")
              )
              @?= 7
            length
              (configurationSchemaInputs (PlanDoc.RuntimeInput LinuxCPU "local:tracked-dhall-schemas" "candidate"))
              @?= 6
            assertBool "configuration controls retain their unit owner and scope" $
              all
                ( \entry ->
                    PlanDoc.assertionOwner entry == "328.1"
                      && PlanDoc.assertionTranscript entry == PlanDoc.FullAssertion JitmlUnit LinuxCPU
                )
                Loader.reviewedConfigurationSchemaAssertionCatalogue
            length snapshotGcReviewedNames @?= 31
            Record.sha256Hex
              (Text.Encoding.encodeUtf8 (Text.intercalate "\n" (sort snapshotGcReviewedNames)))
              @?= "86e70235d92d2a3c642d3315af00fb7e9b3d51d6d9a8e8a3fc7bbfa385b8e360"
            let snapshotInputs input = filter (elem input . PlanDoc.assertionInputs) Loader.reviewedSnapshotGcAssertionCatalogue
            length
              (snapshotInputs (PlanDoc.RuntimeInput LinuxCPU "local:posix-temporary-filesystem" "candidate"))
              @?= 18
            length (snapshotInputs (PlanDoc.RuntimeInput LinuxCPU "local:thread-scheduling" "candidate")) @?= 3
            length (snapshotInputs (PlanDoc.RuntimeInput LinuxCPU "local:tracked-frontend-source" "candidate"))
              @?= 1
            assertBool "snapshot and GC controls retain unit scope and owner" $
              all
                ( \entry ->
                    PlanDoc.assertionOwner entry == "328.1"
                      && PlanDoc.assertionTranscript entry == PlanDoc.FullAssertion JitmlUnit LinuxCPU
                )
                Loader.reviewedSnapshotGcAssertionCatalogue
            length cliLifecycleReviewedNames @?= 25
            Record.sha256Hex
              (Text.Encoding.encodeUtf8 (Text.intercalate "\n" (sort cliLifecycleReviewedNames)))
              @?= "c00a5734ccdfba41c99203dbb21b083f2a9155458db777141214c58877bb4538"
            length
              ( filter
                  (elem (PlanDoc.RuntimeInput LinuxCPU "local:monotonic-clock" "candidate") . PlanDoc.assertionInputs)
                  Loader.reviewedCliLifecycleAssertionCatalogue
              )
              @?= 12
            assertBool "CLI lifecycle controls retain their unit owner and scope" $
              all
                ( \entry ->
                    PlanDoc.assertionOwner entry == "328.1"
                      && PlanDoc.assertionTranscript entry == PlanDoc.FullAssertion JitmlUnit LinuxCPU
                )
                Loader.reviewedCliLifecycleAssertionCatalogue
            length checkpointFormatReviewedNames @?= 20
            Record.sha256Hex
              (Text.Encoding.encodeUtf8 (Text.intercalate "\n" (sort checkpointFormatReviewedNames)))
              @?= "17b6b753c971cc0e8afd64a9ea890edb484b55b8c5945f757385d89109c2e115"
            length
              ( filter
                  ( elem (PlanDoc.RuntimeInput LinuxCPU "local:posix-temporary-filesystem" "candidate")
                      . PlanDoc.assertionInputs
                  )
                  Loader.reviewedCheckpointFormatAssertionCatalogue
              )
              @?= 2
            assertBool "checkpoint format controls retain their unit owner and scope" $
              all
                ( \entry ->
                    PlanDoc.assertionOwner entry == "328.1"
                      && PlanDoc.assertionTranscript entry == PlanDoc.FullAssertion JitmlUnit LinuxCPU
                )
                Loader.reviewedCheckpointFormatAssertionCatalogue
            length documentationReviewedNames @?= 48
            Record.sha256Hex
              (Text.Encoding.encodeUtf8 (Text.intercalate "\n" (sort documentationReviewedNames)))
              @?= "37c26e33f583bd62523ba2384358b632e3cef035580cb7461b9dcc1a5966f0f8"
            length
              ( filter
                  ( elem (PlanDoc.RuntimeInput LinuxCPU "local:posix-temporary-filesystem" "candidate")
                      . PlanDoc.assertionInputs
                  )
                  Loader.reviewedDocumentationAssertionCatalogue
              )
              @?= 17
            assertBool "documentation controls retain unit scope and owner" $
              all
                ( \entry ->
                    PlanDoc.assertionOwner entry == "328.1"
                      && PlanDoc.assertionTranscript entry == PlanDoc.FullAssertion JitmlUnit LinuxCPU
                )
                Loader.reviewedDocumentationAssertionCatalogue
            length liveIntegrationReviewedNames @?= 29
            Record.sha256Hex
              (Text.Encoding.encodeUtf8 (Text.intercalate "\n" (sort liveIntegrationReviewedNames)))
              @?= "8084054baf4ec82ff66ebe6168f5ce6e277684beee5bf35505f54468f7fc9e25"
            let liveIntegrationInputs input = filter (elem input . PlanDoc.assertionInputs) Loader.reviewedLiveIntegrationAssertionCatalogue
            length
              (liveIntegrationInputs (PlanDoc.RuntimeInput LinuxCPU "integration:live-cluster" "candidate"))
              @?= 29
            length
              (liveIntegrationInputs (PlanDoc.RuntimeInput LinuxCPU "integration:object-store" "candidate"))
              @?= 18
            length
              (liveIntegrationInputs (PlanDoc.RuntimeInput LinuxCPU "integration:messaging-service" "candidate"))
              @?= 15
            length
              (liveIntegrationInputs (PlanDoc.RuntimeInput LinuxCPU "integration:image-registry" "candidate"))
              @?= 1
            length
              ( liveIntegrationInputs
                  (PlanDoc.RuntimeInput LinuxCPU "integration:canonical-dataset-objects" "candidate")
              )
              @?= 1
            length
              (liveIntegrationInputs (PlanDoc.RuntimeInput LinuxCPU "integration:live-workflow" "candidate"))
              @?= 9
            length
              ( liveIntegrationInputs
                  (PlanDoc.RuntimeInput LinuxCPU "integration:host-self-play-generation" "candidate")
              )
              @?= 1
            length (liveIntegrationInputs (PlanDoc.RuntimeInput LinuxCPU "integration:current-cli" "candidate"))
              @?= 6
            assertBool "live integration cases retain their full transcript and publication" $
              all
                ( \entry ->
                    PlanDoc.assertionOwner entry == "328.1"
                      && PlanDoc.assertionClass entry == PlanDoc.LaneAssertion
                      && PlanDoc.FixtureInput "integration:live-publication" "cluster-publication"
                        `elem` PlanDoc.assertionInputs entry
                      && PlanDoc.assertionTranscript entry == PlanDoc.FullAssertion JitmlIntegration LinuxCPU
                )
                Loader.reviewedLiveIntegrationAssertionCatalogue
            length e2eReviewedNames @?= 28
            Record.sha256Hex
              (Text.Encoding.encodeUtf8 (Text.intercalate "\n" (sort e2eReviewedNames)))
              @?= "a9f18bdd0c891224e3e57fd7379e793dc5ec4887d5d6e3d203aba5e35ff88976"
            let e2eInputs input = filter (elem input . PlanDoc.assertionInputs) Loader.reviewedE2eAssertionCatalogue
            length (e2eInputs (PlanDoc.RuntimeInput LinuxCPU "local:tracked-e2e-inputs" "candidate")) @?= 6
            length (e2eInputs (PlanDoc.RuntimeInput LinuxCPU "local:loopback-http-websocket" "candidate")) @?= 7
            length
              (e2eInputs (PlanDoc.RuntimeInput LinuxCPU "local:thread-scheduling-and-timeouts" "candidate"))
              @?= 2
            length (e2eInputs (PlanDoc.RuntimeInput LinuxCPU "local:optional-browser-bundle" "candidate")) @?= 1
            length (e2eInputs (PlanDoc.RuntimeInput LinuxCPU "local:docker-kind-cluster-list" "candidate"))
              @?= 1
            assertBool "E2E controls retain the full live obligation and owner" $
              all
                ( \entry ->
                    PlanDoc.assertionOwner entry == "328.3"
                      && PlanDoc.assertionTranscript entry == PlanDoc.FullAssertion JitmlE2e LinuxCPU
                )
                Loader.reviewedE2eAssertionCatalogue
            length observedFoundationNames @?= 24
            Record.sha256Hex
              (Text.Encoding.encodeUtf8 (Text.intercalate "\n" (sort observedFoundationNames)))
              @?= "97a76cc076e4f964f9032a99858742880e2cd6e421cea9d29badc233d9f0b229"
            length
              ( filter
                  ( elem (PlanDoc.RuntimeInput LinuxCPU "local:posix-temporary-filesystem" "candidate")
                      . PlanDoc.assertionInputs
                  )
                  Loader.observedFoundationAssertionCatalogue
              )
              @?= 11
            length
              ( filter
                  ( elem (PlanDoc.RuntimeInput LinuxCPU "local:tracked-plan-documents" "candidate")
                      . PlanDoc.assertionInputs
                  )
                  Loader.observedFoundationAssertionCatalogue
              )
              @?= 5
            assertBool "foundation identities retain selected transcript scopes" $
              all
                ( \entry -> case PlanDoc.assertionTranscript entry of
                    PlanDoc.SelectedAssertion JitmlUnit LinuxCPU _ -> True
                    _ -> False
                )
                Loader.observedFoundationAssertionCatalogue
            length cliOverrideReviewedNames @?= 13
            Record.sha256Hex
              (Text.Encoding.encodeUtf8 (Text.intercalate "\n" (sort cliOverrideReviewedNames)))
              @?= "4aeae2669f93b86496ec77317ae418345b27bb1c8e826f781045ac4388e1fe1b"
            assertBool "CLI override controls preserve hermetic ownership and full unit scope" $
              all
                ( \entry ->
                    PlanDoc.assertionOwner entry == "328.1"
                      && PlanDoc.assertionClass entry == PlanDoc.HermeticAssertion
                      && PlanDoc.assertionInputs entry == [PlanDoc.FixtureInput "unit:cli-override-literals" "candidate"]
                      && PlanDoc.assertionTranscript entry == PlanDoc.FullAssertion JitmlUnit LinuxCPU
                )
                Loader.reviewedCliOverrideAssertionCatalogue
            length journalFixtureReviewedNames @?= 13
            Record.sha256Hex
              (Text.Encoding.encodeUtf8 (Text.intercalate "\n" (sort journalFixtureReviewedNames)))
              @?= "277d78cd296446f1f94531284cf38d9af5d55b0154a97a8922b7fd935c300057"
            let journalFixtureInputs input =
                  filter (elem input . PlanDoc.assertionInputs) Loader.reviewedJournalFixtureAssertionCatalogue
            length
              (journalFixtureInputs (PlanDoc.RuntimeInput LinuxCPU "local:posix-temporary-filesystem" "candidate"))
              @?= 13
            length (journalFixtureInputs (PlanDoc.RuntimeInput LinuxCPU "local:secure-random-key" "candidate"))
              @?= 11
            length
              ( journalFixtureInputs
                  (PlanDoc.RuntimeInput LinuxCPU "local:fixture-worker-child-process" "candidate")
              )
              @?= 6
            length (journalFixtureInputs (PlanDoc.RuntimeInput LinuxCPU "local:monotonic-clock" "candidate"))
              @?= 6
            length
              ( journalFixtureInputs
                  (PlanDoc.RuntimeInput LinuxCPU "local:thread-scheduling-and-timeouts" "candidate")
              )
              @?= 6
            assertBool "journal fixture controls preserve ownership and full unit scope" $
              all
                ( \entry ->
                    PlanDoc.assertionOwner entry == "328.1"
                      && PlanDoc.assertionClass entry == PlanDoc.LaneAssertion
                      && PlanDoc.assertionTranscript entry == PlanDoc.FullAssertion JitmlUnit LinuxCPU
                )
                Loader.reviewedJournalFixtureAssertionCatalogue
            length bootstrapProfileReviewedNames @?= 19
            Record.sha256Hex
              (Text.Encoding.encodeUtf8 (Text.intercalate "\n" (sort bootstrapProfileReviewedNames)))
              @?= "5d5c0fdf0e76d956fb6feb2632e0b39f34043ea9a7f437220ba25e16d52e777b"
            let bootstrapProfileInputs input =
                  filter (elem input . PlanDoc.assertionInputs) Loader.reviewedBootstrapProfileAssertionCatalogue
            length
              ( bootstrapProfileInputs
                  (PlanDoc.FixtureInput "tracked:bootstrap-stage-zero-scripts" "bootstrap-scripts")
              )
              @?= 13
            length
              (bootstrapProfileInputs (PlanDoc.RuntimeInput LinuxCPU "local:posix-shell-child-process" "candidate"))
              @?= 13
            length
              ( bootstrapProfileInputs
                  (PlanDoc.RuntimeInput LinuxCPU "local:posix-temporary-filesystem" "candidate")
              )
              @?= 14
            length
              ( bootstrapProfileInputs
                  (PlanDoc.RuntimeInput LinuxCPU "local:working-directory-and-stdout" "candidate")
              )
              @?= 1
            assertBool "bootstrap and profile controls preserve ownership and full unit scope" $
              all
                ( \entry ->
                    PlanDoc.assertionOwner entry == "328.1"
                      && PlanDoc.assertionTranscript entry == PlanDoc.FullAssertion JitmlUnit LinuxCPU
                )
                Loader.reviewedBootstrapProfileAssertionCatalogue
            length integrationRenderingReviewedNames @?= 22
            Record.sha256Hex
              (Text.Encoding.encodeUtf8 (Text.intercalate "\n" (sort integrationRenderingReviewedNames)))
              @?= "dbd32c2ace7cc0687923ba11b1f9d8d0e3c207e5ccb989d2c0c780949fabd805"
            assertBool "integration rendering controls preserve fixture and full integration scope" $
              all
                ( \entry ->
                    PlanDoc.assertionOwner entry == "328.1"
                      && PlanDoc.assertionClass entry == PlanDoc.HermeticAssertion
                      && PlanDoc.assertionInputs entry
                        == [PlanDoc.FixtureInput "integration:render-and-pagination-fixtures" "candidate"]
                      && PlanDoc.assertionTranscript entry == PlanDoc.FullAssertion JitmlIntegration LinuxCPU
                )
                Loader.reviewedIntegrationRenderingAssertionCatalogue
            length runContractRemainingReviewedNames @?= 33
            Record.sha256Hex
              (Text.Encoding.encodeUtf8 (Text.intercalate "\n" (sort runContractRemainingReviewedNames)))
              @?= "ef6ad1b616e4697e253e0ec3ad73e0cc5ae0671ec928a89cac595651886bc166"
            let runContractRemainingInputs input =
                  filter (elem input . PlanDoc.assertionInputs) Loader.reviewedRunContractRemainingAssertionCatalogue
            length
              ( runContractRemainingInputs
                  (PlanDoc.RuntimeInput LinuxCPU "local:posix-temporary-filesystem" "candidate")
              )
              @?= 14
            length
              ( runContractRemainingInputs
                  (PlanDoc.RuntimeInput LinuxCPU "local:thread-scheduling-and-timeouts" "candidate")
              )
              @?= 18
            length
              (runContractRemainingInputs (PlanDoc.FixtureInput "local:usr-bin-true-executable" "host-true"))
              @?= 13
            assertBool "remaining run-contract controls preserve ownership and full unit scope" $
              all
                ( \entry ->
                    PlanDoc.assertionOwner entry == "328.1"
                      && PlanDoc.assertionTranscript entry == PlanDoc.FullAssertion JitmlUnit LinuxCPU
                )
                Loader.reviewedRunContractRemainingAssertionCatalogue
            length protocolKernelReviewedNames @?= 46
            Record.sha256Hex
              (Text.Encoding.encodeUtf8 (Text.intercalate "\n" (sort protocolKernelReviewedNames)))
              @?= "ee96f7c6f9310881fc71d000e180281557f4714a73aef9d6ce9457ec7799ab30"
            assertBool "protocol and kernel controls preserve fixture and full unit scope" $
              all
                ( \entry ->
                    PlanDoc.assertionOwner entry == "328.1"
                      && PlanDoc.assertionClass entry == PlanDoc.HermeticAssertion
                      && PlanDoc.assertionInputs entry == [PlanDoc.FixtureInput "unit:protocol-kernel-fixtures" "candidate"]
                      && PlanDoc.assertionTranscript entry == PlanDoc.FullAssertion JitmlUnit LinuxCPU
                )
                Loader.reviewedProtocolKernelAssertionCatalogue
            length hostRegistryReviewedNames @?= 37
            Record.sha256Hex
              (Text.Encoding.encodeUtf8 (Text.intercalate "\n" (sort hostRegistryReviewedNames)))
              @?= "bc563c8741824958cb974850ca5775c439f4aca9943405dff6c7b4716a430182"
            length
              ( filter
                  ( elem (PlanDoc.RuntimeInput LinuxCPU "local:thread-scheduling-and-timeouts" "candidate")
                      . PlanDoc.assertionInputs
                  )
                  Loader.reviewedHostRegistryAssertionCatalogue
              )
              @?= 19
            assertBool "host registry controls preserve ownership and full unit scope" $
              all
                ( \entry ->
                    PlanDoc.assertionOwner entry == "328.1"
                      && PlanDoc.assertionTranscript entry == PlanDoc.FullAssertion JitmlUnit LinuxCPU
                )
                Loader.reviewedHostRegistryAssertionCatalogue
            length workloadPlanReviewedNames @?= 66
            Record.sha256Hex
              (Text.Encoding.encodeUtf8 (Text.intercalate "\n" (sort workloadPlanReviewedNames)))
              @?= "835a710aa56545884a737cfb7fdd06750fb20ab51fde32c463e24989ab56466e"
            let workloadPlanInputs input =
                  filter (elem input . PlanDoc.assertionInputs) Loader.reviewedWorkloadPlanAssertionCatalogue
            length (workloadPlanInputs (PlanDoc.RuntimeInput LinuxCPU "local:posix-process-id" "candidate"))
              @?= 1
            length (workloadPlanInputs (PlanDoc.RuntimeInput LinuxCPU "local:monotonic-clock" "candidate"))
              @?= 1
            length (workloadPlanInputs (PlanDoc.RuntimeInput LinuxCPU "local:wall-clock" "candidate")) @?= 1
            assertBool "workload controls preserve ownership and full unit scope" $
              all
                ( \entry ->
                    PlanDoc.assertionOwner entry == "328.1"
                      && PlanDoc.assertionTranscript entry == PlanDoc.FullAssertion JitmlUnit LinuxCPU
                )
                Loader.reviewedWorkloadPlanAssertionCatalogue
            length simulatedTrainerReviewedNames @?= 52
            Record.sha256Hex
              (Text.Encoding.encodeUtf8 (Text.intercalate "\n" (sort simulatedTrainerReviewedNames)))
              @?= "021455f4f22da33bf2b28fbb116e1f2889ac933bd36c399cd29fc649b800c965"
            assertBool "simulated trainer controls preserve fixture and full unit scope" $
              all
                ( \entry ->
                    PlanDoc.assertionOwner entry == "328.1"
                      && PlanDoc.assertionClass entry == PlanDoc.HermeticAssertion
                      && PlanDoc.assertionInputs entry
                        == [PlanDoc.FixtureInput "unit:seeded-simulated-trainer-reference-device" "candidate"]
                      && PlanDoc.assertionTranscript entry == PlanDoc.FullAssertion JitmlUnit LinuxCPU
                )
                Loader.reviewedSimulatedTrainerAssertionCatalogue
            length resourceRenderingReviewedNames @?= 46
            Record.sha256Hex
              (Text.Encoding.encodeUtf8 (Text.intercalate "\n" (sort resourceRenderingReviewedNames)))
              @?= "32bee7ed78e65ccaa3fb7bee8a29aa5cd09b2717bfa19375e190cf61b2c80966"
            let resourceRenderingInputs input =
                  filter (elem input . PlanDoc.assertionInputs) Loader.reviewedResourceRenderingAssertionCatalogue
            length
              ( resourceRenderingInputs
                  (PlanDoc.RuntimeInput LinuxCPU "local:posix-temporary-filesystem" "candidate")
              )
              @?= 6
            length
              ( resourceRenderingInputs
                  (PlanDoc.RuntimeInput LinuxCPU "local:thread-scheduling-and-timeouts" "candidate")
              )
              @?= 4
            length (resourceRenderingInputs (PlanDoc.RuntimeInput LinuxCPU "local:monotonic-clock" "candidate"))
              @?= 1
            length
              ( resourceRenderingInputs
                  (PlanDoc.RuntimeInput LinuxCPU "local:curl-child-process-and-loopback-http" "candidate")
              )
              @?= 1
            assertBool "resource rendering controls preserve ownership and full unit scope" $
              all
                ( \entry ->
                    PlanDoc.assertionOwner entry == "328.1"
                      && PlanDoc.assertionTranscript entry == PlanDoc.FullAssertion JitmlUnit LinuxCPU
                )
                Loader.reviewedResourceRenderingAssertionCatalogue
            length projectionCodegenReviewedNames @?= 56
            Record.sha256Hex
              (Text.Encoding.encodeUtf8 (Text.intercalate "\n" (sort projectionCodegenReviewedNames)))
              @?= "f7a9084b70f9cfdd6ef1dc6e5a9791e5694b0746a9076494a97496f2ba0905c2"
            assertBool "projection and codegen controls use fixtures and full unit scope" $
              all
                ( \entry ->
                    PlanDoc.assertionOwner entry == "328.1"
                      && PlanDoc.assertionClass entry == PlanDoc.HermeticAssertion
                      && PlanDoc.assertionInputs entry
                        == [PlanDoc.FixtureInput "unit:projection-and-codegen-fixtures" "candidate"]
                      && PlanDoc.assertionTranscript entry == PlanDoc.FullAssertion JitmlUnit LinuxCPU
                )
                Loader.reviewedProjectionCodegenAssertionCatalogue
            length evidenceIOReviewedNames @?= 46
            Record.sha256Hex
              (Text.Encoding.encodeUtf8 (Text.intercalate "\n" (sort evidenceIOReviewedNames)))
              @?= "8dad20f448803767409bca24de2c0c709d3f6ce5fa6a9e0e649eae73ba491a6c"
            let evidenceIOInputs input =
                  filter (elem input . PlanDoc.assertionInputs) Loader.reviewedEvidenceIOAssertionCatalogue
            length
              (evidenceIOInputs (PlanDoc.RuntimeInput LinuxCPU "local:posix-temporary-filesystem" "candidate"))
              @?= 33
            length (evidenceIOInputs (PlanDoc.RuntimeInput LinuxCPU "local:process-environment" "candidate"))
              @?= 2
            length
              (evidenceIOInputs (PlanDoc.RuntimeInput LinuxCPU "local:child-process-and-posix-shell" "candidate"))
              @?= 5
            assertBool "evidence I/O controls preserve ownership and full unit scope" $
              all
                ( \entry ->
                    PlanDoc.assertionOwner entry == "328.1"
                      && PlanDoc.assertionTranscript entry == PlanDoc.FullAssertion JitmlUnit LinuxCPU
                )
                Loader.reviewedEvidenceIOAssertionCatalogue
            length numericMathReviewedNames @?= 86
            Record.sha256Hex
              (Text.Encoding.encodeUtf8 (Text.intercalate "\n" (sort numericMathReviewedNames)))
              @?= "66e4bcdf0af8371747a015d61e2f16efb7085b83b820f5e9f899a887d6556d30"
            assertBool "numeric math controls use only fixed fixtures and full unit scope" $
              all
                ( \entry ->
                    PlanDoc.assertionOwner entry == "328.1"
                      && PlanDoc.assertionClass entry == PlanDoc.HermeticAssertion
                      && PlanDoc.assertionInputs entry
                        == [PlanDoc.FixtureInput "unit:seeded-numeric-math-fixtures" "candidate"]
                      && PlanDoc.assertionTranscript entry == PlanDoc.FullAssertion JitmlUnit LinuxCPU
                )
                Loader.reviewedNumericMathAssertionCatalogue
            length statusLoaderReviewedNames @?= 92
            Record.sha256Hex
              (Text.Encoding.encodeUtf8 (Text.intercalate "\n" (sort statusLoaderReviewedNames)))
              @?= "7b875f00930e959a919e3f7520710239d62c55b93bdbda07567a94cc23ad3649"
            let statusLoaderInputs input =
                  filter (elem input . PlanDoc.assertionInputs) Loader.reviewedStatusLoaderAssertionCatalogue
            length (statusLoaderInputs (PlanDoc.FixtureInput "plan:phase-documents" "plan-documents")) @?= 2
            length (statusLoaderInputs (PlanDoc.FixtureInput "plan:legacy-ledger" "legacy-ledger")) @?= 1
            length (statusLoaderInputs (PlanDoc.RuntimeInput LinuxCPU "local:posix-filesystem" "candidate"))
              @?= 3
            assertBool "status loader controls preserve ownership and full unit scope" $
              all
                ( \entry ->
                    PlanDoc.assertionOwner entry == "328.1"
                      && PlanDoc.assertionTranscript entry == PlanDoc.FullAssertion JitmlUnit LinuxCPU
                )
                Loader.reviewedStatusLoaderAssertionCatalogue
            length validationDigestReviewedNames @?= 44
            Record.sha256Hex
              (Text.Encoding.encodeUtf8 (Text.intercalate "\n" (sort validationDigestReviewedNames)))
              @?= "add367a05d428a2e0167447d1c00512dd641d2425606a3062d6ac9fd9b95a220"
            length
              ( filter
                  (elem (PlanDoc.RuntimeInput LinuxCPU "local:posix-filesystem" "candidate") . PlanDoc.assertionInputs)
                  Loader.reviewedValidationDigestAssertionCatalogue
              )
              @?= 10
            assertBool "validation and digest controls preserve ownership and full unit scope" $
              all
                ( \entry ->
                    PlanDoc.assertionOwner entry == "328.1"
                      && PlanDoc.assertionTranscript entry == PlanDoc.FullAssertion JitmlUnit LinuxCPU
                )
                Loader.reviewedValidationDigestAssertionCatalogue
            length reportMeasurementReviewedNames @?= 32
            Record.sha256Hex
              (Text.Encoding.encodeUtf8 (Text.intercalate "\n" (sort reportMeasurementReviewedNames)))
              @?= "8023a1ddb1fab0e436adfffa5a09f0bde6e8ddad01673ca6185b13d5af5540c8"
            length
              ( filter
                  ( elem (PlanDoc.RuntimeInput LinuxCPU "local:random-key-and-posix-temporary-filesystem" "candidate")
                      . PlanDoc.assertionInputs
                  )
                  Loader.reviewedReportMeasurementAssertionCatalogue
              )
              @?= 3
            assertBool "report controls preserve ownership and full unit scope" $
              all
                ( \entry ->
                    PlanDoc.assertionOwner entry == "328.1"
                      && PlanDoc.assertionTranscript entry == PlanDoc.FullAssertion JitmlUnit LinuxCPU
                )
                Loader.reviewedReportMeasurementAssertionCatalogue
            length lifecycleFilesystemReviewedNames @?= 55
            Record.sha256Hex
              (Text.Encoding.encodeUtf8 (Text.intercalate "\n" (sort lifecycleFilesystemReviewedNames)))
              @?= "e813afd1025f21d38e8c288861f9db98c39f8385611c95eab7e3ae28e2fc6ac4"
            let filesystemInputs input =
                  filter (elem input . PlanDoc.assertionInputs) Loader.reviewedLifecycleFilesystemAssertionCatalogue
            length
              (filesystemInputs (PlanDoc.RuntimeInput LinuxCPU "local:posix-temporary-filesystem" "candidate"))
              @?= 55
            length (filesystemInputs (PlanDoc.RuntimeInput LinuxCPU "local:fork-and-process-lock" "candidate"))
              @?= 1
            length (filesystemInputs (PlanDoc.RuntimeInput LinuxCPU "local:cross-thread-lease" "candidate"))
              @?= 1
            assertBool "filesystem controls require a real local lane and full unit scope" $
              all
                ( \entry ->
                    PlanDoc.assertionOwner entry == "328.1"
                      && PlanDoc.assertionClass entry == PlanDoc.LaneAssertion
                      && PlanDoc.assertionTranscript entry == PlanDoc.FullAssertion JitmlUnit LinuxCPU
                )
                Loader.reviewedLifecycleFilesystemAssertionCatalogue
            length statusCoreReviewedNames @?= 33
            Record.sha256Hex (Text.Encoding.encodeUtf8 (Text.intercalate "\n" (sort statusCoreReviewedNames)))
              @?= "d2118b8355cbfa12730019a5815f8418bd7491602b84c774c4484ad725748675"
            length
              ( filter
                  ( elem (PlanDoc.RuntimeInput LinuxCPU "quickcheck:unseeded-generator" "candidate")
                      . PlanDoc.assertionInputs
                  )
                  Loader.reviewedStatusCoreAssertionCatalogue
              )
              @?= 2
            assertBool "status core cases retain full-unit scope" $
              all
                ( \entry ->
                    PlanDoc.assertionOwner entry == "328.1"
                      && PlanDoc.assertionTranscript entry == PlanDoc.FullAssertion JitmlUnit LinuxCPU
                )
                Loader.reviewedStatusCoreAssertionCatalogue
            length lifecycleTopologyReviewedNames @?= 25
            Record.sha256Hex
              (Text.Encoding.encodeUtf8 (Text.intercalate "\n" (sort lifecycleTopologyReviewedNames)))
              @?= "15157be244f14a3be003508a6ea578be2292f4a21e23847a545686eca77c05aa"
            length
              ( filter
                  ( elem (PlanDoc.FixtureInput "tracked:dhall/project/Schema.dhall" "project-dhall")
                      . PlanDoc.assertionInputs
                  )
                  Loader.reviewedLifecycleTopologyAssertionCatalogue
              )
              @?= 1
            assertBool "lifecycle and topology controls retain fixture classification and unit scope" $
              all
                ( \entry ->
                    PlanDoc.assertionOwner entry == "328.1"
                      && PlanDoc.assertionClass entry == PlanDoc.HermeticAssertion
                      && PlanDoc.assertionTranscript entry == PlanDoc.FullAssertion JitmlUnit LinuxCPU
                )
                Loader.reviewedLifecycleTopologyAssertionCatalogue
            length aggregationReviewedNames @?= 41
            Record.sha256Hex (Text.Encoding.encodeUtf8 (Text.intercalate "\n" (sort aggregationReviewedNames)))
              @?= "1a486494c9a73121a4fea9fadd286f748795c13a0fe76244724c218d2dd1488e"
            let aggregationInputs input = filter (elem input . PlanDoc.assertionInputs) Loader.reviewedProductAggregationAssertionCatalogue
            length
              ( filter
                  ((== PlanDoc.HermeticAssertion) . PlanDoc.assertionClass)
                  Loader.reviewedProductAggregationAssertionCatalogue
              )
              @?= 1
            length (aggregationInputs (PlanDoc.JournalInput "328.1" "historical-cpu-journal")) @?= 39
            length (aggregationInputs (PlanDoc.JournalInput "328.1" "historical-cuda-journal")) @?= 39
            length (aggregationInputs (PlanDoc.JournalInput "328.1" "historical-apple-journal")) @?= 39
            length (aggregationInputs (PlanDoc.JournalInput "321.15" "cpu-campaign")) @?= 2
            length (aggregationInputs (PlanDoc.JournalInput "323.15" "cuda-campaign")) @?= 2
            length (aggregationInputs (PlanDoc.JournalInput "324.15" "apple-campaign")) @?= 2
            length (aggregationInputs (PlanDoc.FixtureInput "retained:product-aggregate" "retained-aggregate"))
              @?= 1
            assertBool "aggregation cases preserve full unit ownership" $
              all
                ( \entry ->
                    PlanDoc.assertionOwner entry == "328.1"
                      && PlanDoc.assertionTranscript entry == PlanDoc.FullAssertion JitmlUnit LinuxCPU
                )
                Loader.reviewedProductAggregationAssertionCatalogue
            length externalBarReviewedNames @?= 48
            Record.sha256Hex (Text.Encoding.encodeUtf8 (Text.intercalate "\n" (sort externalBarReviewedNames)))
              @?= "a5a6e2342ef7515c352a815fc08588f562cce1d360a0b1068c0cd91c00a16a88"
            let externalBarInputs input = filter (elem input . PlanDoc.assertionInputs) Loader.reviewedExternalBarAssertionCatalogue
            length
              ( filter
                  ((== PlanDoc.HermeticAssertion) . PlanDoc.assertionClass)
                  Loader.reviewedExternalBarAssertionCatalogue
              )
              @?= 41
            length (externalBarInputs (PlanDoc.FixtureInput "unit:synthetic-device-artifact" "candidate")) @?= 1
            length (externalBarInputs (PlanDoc.JournalInput "323.15" "cuda-campaign")) @?= 7
            length (externalBarInputs (PlanDoc.JournalInput "321.15" "cpu-campaign")) @?= 3
            assertBool "external-bar cases preserve full unit ownership" $
              all
                ( \entry ->
                    PlanDoc.assertionOwner entry == "328.1"
                      && PlanDoc.assertionTranscript entry == PlanDoc.FullAssertion JitmlUnit LinuxCPU
                )
                Loader.reviewedExternalBarAssertionCatalogue
            length clusterFixtureReviewedNames @?= 115
            Record.sha256Hex
              (Text.Encoding.encodeUtf8 (Text.intercalate "\n" (sort clusterFixtureReviewedNames)))
              @?= "51dd36c9ade081f1ef6cc79a730f2223ed1c82a8dc3d4c0117a06272fa4c23a3"
            length
              ( filter
                  ( elem (PlanDoc.FixtureInput "tracked:cluster-dhall-import-closure" "cluster-dhall")
                      . PlanDoc.assertionInputs
                  )
                  Loader.reviewedClusterFixtureAssertionCatalogue
              )
              @?= 2
            assertBool "cluster fixture controls never claim live node or Docker observations" $
              all
                ( \entry ->
                    PlanDoc.assertionOwner entry == "328.1"
                      && PlanDoc.assertionClass entry == PlanDoc.HermeticAssertion
                      && PlanDoc.assertionTranscript entry == PlanDoc.FullAssertion JitmlUnit LinuxCPU
                )
                Loader.reviewedClusterFixtureAssertionCatalogue
            length pulsarReviewedNames @?= 46
            Record.sha256Hex (Text.Encoding.encodeUtf8 (Text.intercalate "\n" (sort pulsarReviewedNames)))
              @?= "d7b73d37450f401eb4ac9832729d6087e30b7040e4c1c3f8aeb043535690279d"
            let pulsarInputs name =
                  filter
                    (elem (PlanDoc.RuntimeInput LinuxCPU name "candidate") . PlanDoc.assertionInputs)
                    Loader.reviewedPulsarTransportAssertionCatalogue
            length
              ( filter
                  ((== PlanDoc.HermeticAssertion) . PlanDoc.assertionClass)
                  Loader.reviewedPulsarTransportAssertionCatalogue
              )
              @?= 5
            length (pulsarInputs "local:shell-child-and-timing") @?= 37
            length (pulsarInputs "local:node-preloaded-fake-websocket") @?= 2
            length (pulsarInputs "local:curl-loopback-http") @?= 16
            length (pulsarInputs "local:curl-loopback-port-1-refusal") @?= 2
            length (pulsarInputs "local:thread-scheduling-and-timeout") @?= 2
            assertBool "offline Pulsar cases retain full-unit ownership" $
              all
                ( \entry ->
                    PlanDoc.assertionOwner entry == "328.1"
                      && PlanDoc.assertionTranscript entry == PlanDoc.FullAssertion JitmlUnit LinuxCPU
                )
                Loader.reviewedPulsarTransportAssertionCatalogue
            length runContractReviewedNames @?= 72
            Record.sha256Hex (Text.Encoding.encodeUtf8 (Text.intercalate "\n" (sort runContractReviewedNames)))
              @?= "7c81c0cf0256ca3dd5f32cb0fab2e73ce36749a966949c9143bcffc46b7c0e36"
            length
              ( filter
                  ((== PlanDoc.HermeticAssertion) . PlanDoc.assertionClass)
                  Loader.reviewedRunContractAssertionCatalogue
              )
              @?= 28
            length
              ( filter
                  ( elem (PlanDoc.RuntimeInput LinuxCPU "quickcheck:unseeded-generator" "candidate")
                      . PlanDoc.assertionInputs
                  )
                  Loader.reviewedRunContractAssertionCatalogue
              )
              @?= 19
            length
              ( filter
                  ( elem (PlanDoc.RuntimeInput LinuxCPU "local:thread-scheduling-and-timeout" "candidate")
                      . PlanDoc.assertionInputs
                  )
                  Loader.reviewedRunContractAssertionCatalogue
              )
              @?= 25
            assertBool "reviewed RunContract cases require the full unit stanza and owner" $
              all
                ( \entry ->
                    PlanDoc.assertionOwner entry == "328.1"
                      && PlanDoc.assertionTranscript entry == PlanDoc.FullAssertion JitmlUnit LinuxCPU
                )
                Loader.reviewedRunContractAssertionCatalogue
            fmap PlanDoc.assertionIdentity Loader.bootstrapLifecycleAssertionCatalogue
              @?= bootstrapLifecycleNames
            assertBool "wrapper controls require real shell execution and separate bootstrap script epoch" $
              all
                ( \entry ->
                    PlanDoc.assertionOwner entry == "328.1"
                      && PlanDoc.assertionClass entry == PlanDoc.LaneAssertion
                      && PlanDoc.assertionTranscript entry == PlanDoc.FullAssertion JitmlUnit LinuxCPU
                      && PlanDoc.FixtureInput "tracked:bootstrap-lifecycle-scripts" "bootstrap-scripts"
                        `elem` PlanDoc.assertionInputs entry
                      && PlanDoc.RuntimeInput LinuxCPU "bootstrap:local-shell-process" "candidate"
                        `elem` PlanDoc.assertionInputs entry
                )
                Loader.bootstrapLifecycleAssertionCatalogue
            fmap PlanDoc.assertionIdentity Loader.daemonLocalAssertionCatalogue @?= daemonNames
            assertBool
              "daemon registrations retain their reviewed owner, fixture class and full transcript"
              ( all
                  ( \entry ->
                      PlanDoc.assertionOwner entry == "328.3"
                        && PlanDoc.assertionClass entry == PlanDoc.HermeticAssertion
                        && PlanDoc.assertionTranscript entry == PlanDoc.FullAssertion JitmlDaemonLifecycle LinuxCPU
                        && case PlanDoc.assertionInputs entry of
                          [PlanDoc.FixtureInput _ "candidate"] -> True
                          _ -> False
                  )
                  Loader.daemonLocalAssertionCatalogue
              )
            fmap PlanDoc.assertionIdentity Loader.daemonRuntimeAssertionCatalogue @?= daemonRuntimeNames
            assertBool
              "daemon runtime registrations require an actual lane runtime and fixture"
              ( all
                  ( \entry ->
                      PlanDoc.assertionOwner entry == "328.3"
                        && PlanDoc.assertionClass entry == PlanDoc.LaneAssertion
                        && PlanDoc.assertionTranscript entry == PlanDoc.FullAssertion JitmlDaemonLifecycle LinuxCPU
                        && case PlanDoc.assertionInputs entry of
                          [PlanDoc.FixtureInput _ "candidate", PlanDoc.RuntimeInput LinuxCPU _ "candidate"] -> True
                          _ -> False
                  )
                  Loader.daemonRuntimeAssertionCatalogue
              )
            fmap PlanDoc.assertionIdentity Loader.daemonProcessAssertionCatalogue @?= daemonProcessNames
            fmap PlanDoc.assertionIdentity Loader.daemonStorageAssertionCatalogue @?= daemonStorageNames
            fmap PlanDoc.assertionIdentity Loader.daemonLiveAssertionCatalogue @?= daemonLiveNames
            assertBool "real process controls require their separate executable epoch" $
              all
                ( \entry ->
                    PlanDoc.assertionClass entry == PlanDoc.LaneAssertion
                      && PlanDoc.FixtureInput "daemon:jitml-cli-executable" "daemon-executable"
                        `elem` PlanDoc.assertionInputs entry
                      && PlanDoc.RuntimeInput LinuxCPU "daemon:local-process" "candidate"
                        `elem` PlanDoc.assertionInputs entry
                )
                Loader.daemonProcessAssertionCatalogue
            assertBool "real storage controls require a bounded Docker helper and an image epoch" $
              all
                ( \entry ->
                    PlanDoc.assertionClass entry == PlanDoc.LaneAssertion
                      && PlanDoc.RuntimeInput LinuxCPU "daemon:docker-helper-0.5cpu-1g-128pids" "candidate"
                        `elem` PlanDoc.assertionInputs entry
                      && any
                        ( \case
                            PlanDoc.FixtureInput _ imageEpoch -> imageEpoch `elem` ["jitml-image", "kind-node-image"]
                            _ -> False
                        )
                        (PlanDoc.assertionInputs entry)
                )
                Loader.daemonStorageAssertionCatalogue
            assertBool "live controls require separate live publication and actual cluster runtime" $
              all
                ( \entry ->
                    PlanDoc.assertionClass entry == PlanDoc.LaneAssertion
                      && PlanDoc.FixtureInput "daemon:live-publication" "cluster-publication"
                        `elem` PlanDoc.assertionInputs entry
                      && PlanDoc.RuntimeInput LinuxCPU "daemon:live-cluster-workflow" "candidate"
                        `elem` PlanDoc.assertionInputs entry
                )
                Loader.daemonLiveAssertionCatalogue
            sort (fmap PlanDoc.assertionIdentity reviewed) @?= sort reviewedNames
            PlanDoc.assertionInventoryProblems
              [ "290.1"
              , "290.2"
              , "290.3"
              , "293.1"
              , "293.2"
              , "294.1"
              , "294.2"
              , "295.1"
              , "295.2"
              , "295.3"
              , "296.1"
              , "296.2"
              , "297.1"
              , "297.2"
              , "298.1"
              , "298.2"
              , "299.1"
              , "299.2"
              , "299.3"
              , "300.1"
              , "300.2"
              , "301.1"
              , "301.2"
              , "301.3"
              , "302.1"
              , "302.2"
              , "302.3"
              , "302.4"
              , "302.2"
              , "302.3"
              , "302.4"
              , "303.1"
              , "303.2"
              , "304.1"
              , "304.2"
              , "304.3"
              , "305.1"
              , "305.2"
              , "306.1"
              , "306.2"
              , "306.3"
              , "306.4"
              , "321.15"
              , "323.15"
              , "324.15"
              , "328.1"
              , "328.2"
              , "328.3"
              , "329.1"
              ]
              reviewedNames
              reviewed
              @?= []
            length
              (filter ((== PlanDoc.LaneAssertion) . PlanDoc.assertionClass) Loader.rlCanonicalAssertionCatalogue)
              @?= 4
            length
              (filter ((== PlanDoc.LaneAssertion) . PlanDoc.assertionClass) Loader.slCanonicalAssertionCatalogue)
              @?= 13
            let reviewedProblems =
                  Loader.observedAssignmentProblems
                    [ "290.1"
                    , "290.2"
                    , "290.3"
                    , "293.1"
                    , "293.2"
                    , "294.1"
                    , "294.2"
                    , "295.1"
                    , "295.2"
                    , "295.3"
                    , "296.1"
                    , "296.2"
                    , "297.1"
                    , "297.2"
                    , "298.1"
                    , "298.2"
                    , "299.1"
                    , "299.2"
                    , "299.3"
                    , "300.1"
                    , "300.2"
                    , "301.1"
                    , "301.2"
                    , "301.3"
                    , "302.1"
                    , "302.2"
                    , "302.3"
                    , "302.4"
                    , "302.2"
                    , "302.3"
                    , "302.4"
                    , "303.1"
                    , "303.2"
                    , "304.1"
                    , "304.2"
                    , "304.3"
                    , "305.1"
                    , "305.2"
                    , "306.1"
                    , "306.2"
                    , "306.3"
                    , "306.4"
                    , "321.15"
                    , "323.15"
                    , "324.15"
                    , "328.1"
                    , "328.2"
                    , "328.3"
                    , "329.1"
                    ]
                    (Map.singleton "candidate" fixtureStamp)
                    reviewedObserved
                    reviewed
            length reviewedProblems @?= length Record.allValidationGates - 8
            assertBool
              "only other stanzas remain unassigned after registering reviewed cases"
              (all (Text.isPrefixOf "unassigned assertion: ") reviewedProblems)
            length negativeAssignments @?= 499
            Record.sha256Hex (Text.Encoding.encodeUtf8 (Text.intercalate "\n" (sort categoryNames)))
              @?= "c32bac07b62548f65a6ee9aceee289ada75ec69c006bd5573aeffc390089651d"
            length (nub (concatMap PlanDoc.assertionInputs negativeAssignments)) @?= 10
            length localAssignments @?= 1847
            Record.sha256Hex (Text.Encoding.encodeUtf8 (Text.intercalate "\n" (sort localNames)))
              @?= "958b3c0f3c0b1918d5d2d602d49ea75128b5deece0247af04b57d08978af8ebb"
            length (nub (concatMap PlanDoc.assertionInputs localAssignments)) @?= 92
            length unitAssignments @?= 1797
            Record.sha256Hex (Text.Encoding.encodeUtf8 (Text.intercalate "\n" (sort unitNames)))
              @?= "311d823a54ca5b92b3121200fbebca89a51283a8f8f657d70873febed4cf271f"
            length (nub (concatMap PlanDoc.assertionInputs unitAssignments)) @?= 89
            let pooledFileFamilies =
                  [ "NativeRetention"
                  , "NativePhysicalRead"
                  , "NativeLaneBundleFiles"
                  , "NativeDetachedArtifactRead"
                  , "CheckpointPublication"
                  ]
                pooledFilesystemCount prefix assignments =
                  length
                    [ entry
                    | entry <- assignments
                    , any
                        ( \family ->
                            PlanDoc.FixtureInput (prefix <> "temporary-files-and-store:" <> family) "candidate"
                              `elem` PlanDoc.assertionInputs entry
                        )
                        pooledFileFamilies
                    , PlanDoc.RuntimeInput LinuxCPU "local:posix-temporary-filesystem" "candidate"
                        `elem` PlanDoc.assertionInputs entry
                    , PlanDoc.assertionClass entry == PlanDoc.LaneAssertion
                    ]
                pooledPureCount prefix assignments =
                  length
                    [ entry
                    | entry <- assignments
                    , any
                        ( \family ->
                            PlanDoc.FixtureInput (prefix <> "offline-tree:" <> family) "candidate"
                              `elem` PlanDoc.assertionInputs entry
                        )
                        pooledFileFamilies
                    , PlanDoc.assertionClass entry == PlanDoc.HermeticAssertion
                    , PlanDoc.RuntimeInput LinuxCPU "local:posix-temporary-filesystem" "candidate"
                        `notElem` PlanDoc.assertionInputs entry
                    ]
            pooledFilesystemCount "unit:" unitAssignments @?= 92
            pooledFilesystemCount "negative-control:" localAssignments @?= 92
            pooledPureCount "unit:" unitAssignments @?= 9
            pooledPureCount "negative-control:" localAssignments @?= 9
            let pooledTimingCount prefix assignments =
                  length
                    [ entry
                    | entry <- assignments
                    , any
                        ( \family ->
                            PlanDoc.FixtureInput (prefix <> "temporary-files-and-store:" <> family) "candidate"
                              `elem` PlanDoc.assertionInputs entry
                        )
                        pooledFileFamilies
                    , PlanDoc.RuntimeInput LinuxCPU "local:thread-scheduling-and-timeouts" "candidate"
                        `elem` PlanDoc.assertionInputs entry
                    ]
            pooledTimingCount "unit:" unitAssignments @?= 5
            pooledTimingCount "negative-control:" localAssignments @?= 5
            let timeoutCases assignments =
                  [ entry
                  | entry <- assignments
                  , "endless exception rendering is bounded without a complete prefix"
                      `Text.isSuffixOf` PlanDoc.assertionIdentity entry
                  , PlanDoc.assertionClass entry == PlanDoc.LaneAssertion
                  , PlanDoc.RuntimeInput LinuxCPU "local:thread-scheduling-and-timeouts" "candidate"
                      `elem` PlanDoc.assertionInputs entry
                  , PlanDoc.RuntimeInput LinuxCPU "local:posix-temporary-filesystem" "candidate"
                      `notElem` PlanDoc.assertionInputs entry
                  ]
            length (timeoutCases unitAssignments) @?= 1
            length (timeoutCases localAssignments) @?= 1
            length integrationAssignments @?= 71
            Record.sha256Hex (Text.Encoding.encodeUtf8 (Text.intercalate "\n" (sort integrationNames)))
              @?= "10dc285a65f68602209b7c48cc7b62f5a394cd5911e88ecea264709bb3b6ac38"
            assertBool "every ProductRow integration test requires the full real acquisition" $
              all
                ( elem (PlanDoc.RuntimeInput LinuxCPU "integration:command-owned-55-scenario-acquisition" "candidate")
                    . PlanDoc.assertionInputs
                )
                integrationAssignments
            length
              ( filter
                  (elem (PlanDoc.FixtureInput "tracked:cpu-lane-fragment" "cpu-fragment") . PlanDoc.assertionInputs)
                  integrationAssignments
              )
              @?= 1
            length attemptAssignments @?= 21
            Record.sha256Hex (Text.Encoding.encodeUtf8 (Text.intercalate "\n" (sort attemptNames)))
              @?= "9032f57774eb5e3ffa25efd2216acec31c70773d8f70058314c63a0cd69dd698"
            length
              ( filter
                  ( elem (PlanDoc.RuntimeInput LinuxCPU "convergence:cuda-baseline-read-attempt" "candidate")
                      . PlanDoc.assertionInputs
                  )
                  attemptAssignments
              )
              @?= 20
            length
              ( filter
                  ( elem (PlanDoc.RuntimeInput LinuxCPU "convergence:selected-cpu-read-attempt" "candidate")
                      . PlanDoc.assertionInputs
                  )
                  attemptAssignments
              )
              @?= 1
            assertBool "a read attempt does not require successful journal admission" $
              not
                ( any
                    (any (\case PlanDoc.JournalInput {} -> True; _ -> False) . PlanDoc.assertionInputs)
                    attemptAssignments
                )
            length baselineAssignments @?= 48
            Record.sha256Hex (Text.Encoding.encodeUtf8 (Text.intercalate "\n" (sort baselineNames)))
              @?= "60939cee9e98069c0df5441860d5b66cbcf59b83c7f46218ec090640b1eff9d5"
            assertBool "every baseline control consumes the retained CUDA journal" $
              all
                (elem (PlanDoc.JournalInput "323.15" "cuda-campaign") . PlanDoc.assertionInputs)
                baselineAssignments
            length
              ( filter
                  ( elem (PlanDoc.FixtureInput "convergence:temporary-journal-copy" "candidate")
                      . PlanDoc.assertionInputs
                  )
                  baselineAssignments
              )
              @?= 1
            length acceleratorAssignments @?= 59
            Record.sha256Hex (Text.Encoding.encodeUtf8 (Text.intercalate "\n" (sort acceleratorNames)))
              @?= "44a123f6053aec901f336a3c17d17e57b0dfec713b87cbbac57859760fac4d51"
            length (filter ((== PlanDoc.HermeticAssertion) . PlanDoc.assertionClass) acceleratorAssignments)
              @?= 7
            length
              ( filter
                  ( elem (PlanDoc.RuntimeInput AppleSilicon "backend:three-process-coordinate" "candidate")
                      . PlanDoc.assertionInputs
                  )
                  acceleratorAssignments
              )
              @?= 1
            length
              ( filter
                  ( elem (PlanDoc.HardwareInput LinuxCPU "backend:onednn-comparison" "candidate")
                      . PlanDoc.assertionInputs
                  )
                  acceleratorAssignments
              )
              @?= 1
            length productPlanAssignments @?= 71
            Record.sha256Hex (Text.Encoding.encodeUtf8 (Text.intercalate "\n" (sort productPlanNames)))
              @?= "7ec4d0f7da5279dcf1582dbe2dd43ad79ff192e758ffb522d3e249600c35d184"
            length
              ( filter
                  ( elem (PlanDoc.FixtureInput "unit-product-plan:browser-generated" "browser-generated")
                      . PlanDoc.assertionInputs
                  )
                  productPlanAssignments
              )
              @?= 3
            length
              ( filter
                  (elem (PlanDoc.FixtureInput "unit-product-plan:experiment-config" "config") . PlanDoc.assertionInputs)
                  productPlanAssignments
              )
              @?= 2
            assertBool "synthetic device witnesses cannot prove hardware execution" $
              all ((== PlanDoc.HermeticAssertion) . PlanDoc.assertionClass) productPlanAssignments
            length campaignAssignments @?= 282
            Record.sha256Hex (Text.Encoding.encodeUtf8 (Text.intercalate "\n" (sort campaignNames)))
              @?= "c6e1de1a4a7f1f5d2e803f49fb6893569b50d2d3f532e85511bf8ff30b2ae272"
            length
              ( filter
                  (elem (PlanDoc.JournalInput "321.15" "cpu-campaign") . PlanDoc.assertionInputs)
                  campaignAssignments
              )
              @?= 222
            length
              ( filter
                  (elem (PlanDoc.JournalInput "323.15" "cuda-campaign") . PlanDoc.assertionInputs)
                  campaignAssignments
              )
              @?= 60
            assertBool "CUDA journal controls do not claim CUDA device execution" $
              not
                ( any
                    (any (\case PlanDoc.HardwareInput LinuxCUDA _ _ -> True; _ -> False) . PlanDoc.assertionInputs)
                    campaignAssignments
                )
            length convergenceAssignments @?= 39
            Record.sha256Hex (Text.Encoding.encodeUtf8 (Text.intercalate "\n" (sort convergenceNames)))
              @?= "3654c09091a8042077ea40e3effe4c55cf8362c9cd8af5063f32d5ef9b114e80"
            length
              ( filter
                  ( elem (PlanDoc.FixtureInput "convergence:repository-scan" "repository-scan")
                      . PlanDoc.assertionInputs
                  )
                  convergenceAssignments
              )
              @?= 5
            length guardAssignments @?= 92
            length (filter ((== PlanDoc.LaneAssertion) . PlanDoc.assertionClass) guardAssignments) @?= 5
            Record.sha256Hex (Text.Encoding.encodeUtf8 (Text.intercalate "\n" (sort guardNames)))
              @?= "2859a5fae4c18d3fd5d5b4bb855541b939d477c5c53761e6d7a193ca944f303e"
            assertBool "journal guard retains signed fixture input" $
              any
                ( elem (PlanDoc.FixtureInput "negative-control:signed-journal-fixture" "candidate")
                    . PlanDoc.assertionInputs
                )
                guardAssignments
            assertBool "row guard retains Store fixture input" $
              any
                ( elem (PlanDoc.FixtureInput "negative-control:store-admitted-row-fixture" "candidate")
                    . PlanDoc.assertionInputs
                )
                guardAssignments
            length backendAssignments @?= 43
            Record.sha256Hex (Text.Encoding.encodeUtf8 (Text.intercalate "\n" (sort backendNames)))
              @?= "a89465aa7f280b085788194928983844df8f25dd6c75ecaaeed01242708ddc96"
            assertBool "all CPU backend cases retain real hardware input" $
              all
                ( elem (PlanDoc.HardwareInput LinuxCPU "backend:onednn-jit-execution" "candidate")
                    . PlanDoc.assertionInputs
                )
                backendAssignments
            length
              ( filter
                  ( elem (PlanDoc.RuntimeInput LinuxCPU "backend:three-process-coordinates" "candidate")
                      . PlanDoc.assertionInputs
                  )
                  backendAssignments
              )
              @?= 1
            length checkpointAssignments @?= 44
            Record.sha256Hex (Text.Encoding.encodeUtf8 (Text.intercalate "\n" (sort checkpointNegativeNames)))
              @?= "ea61c087fe757380a6fc1570081532ba930f378f5d49228d1882e21d3f5dd427"
            Record.sha256Hex (Text.Encoding.encodeUtf8 (Text.intercalate "\n" (sort checkpointUnitNames)))
              @?= "afe59a8672dee5363bad59fc16af2a367759055100fe52b1f73931f53a72f0bf"
            length (filter ((== PlanDoc.LaneAssertion) . PlanDoc.assertionClass) checkpointAssignments) @?= 10
            length sourceAssignments @?= 284
            let temporarySourceAssignments =
                  [ entry
                  | entry <- sourceAssignments
                  , any
                      (`elem` PlanDoc.assertionInputs entry)
                      [ PlanDoc.FixtureInput "temporary-repository-tree" "candidate"
                      , PlanDoc.FixtureInput "temporary-config-mutation" "candidate"
                      ]
                  ]
            length temporarySourceAssignments @?= 18
            assertBool "temporary tracked-source fixtures require a real filesystem" $
              all
                ( \entry ->
                    PlanDoc.assertionClass entry == PlanDoc.LaneAssertion
                      && PlanDoc.RuntimeInput LinuxCPU "local:posix-temporary-filesystem" "candidate"
                        `elem` PlanDoc.assertionInputs entry
                )
                temporarySourceAssignments
            Record.sha256Hex (Text.Encoding.encodeUtf8 (Text.intercalate "\n" (sort sourceNegativeNames)))
              @?= "d15aa9744b5d858c1576a6893396227fa7fce32760fca51875abfd46bb5dc8f1"
            Record.sha256Hex (Text.Encoding.encodeUtf8 (Text.intercalate "\n" (sort sourceUnitNames)))
              @?= "b7f0726cb5afbdcfe7fd0a93842136e407c78384503583b834200e7acebbcf0f"
            assertBool "configuration outside source digest has an independent epoch" $
              any
                ( elem
                    ( PlanDoc.FixtureInput
                        "tracked:experiments/product/6d-6e-69-73-74-2d-73-68-61-6c-6c-6f-77-2d-6d-6c-70.dhall"
                        "config"
                    )
                    . PlanDoc.assertionInputs
                )
                sourceAssignments
            assertBool "tuning Dhall uses independent configuration epoch" $
              any
                ( elem (PlanDoc.FixtureInput "tracked:experiments/mnist-tune.dhall" "config")
                    . PlanDoc.assertionInputs
                )
                hyperAssignments
            assertBool "supervised Dhall uses independent configuration epoch" $
              any
                (elem (PlanDoc.FixtureInput "tracked:experiments/mnist.dhall" "config") . PlanDoc.assertionInputs)
                Loader.slCanonicalAssertionCatalogue
            length hostAssignments @?= 232
            Record.sha256Hex (Text.Encoding.encodeUtf8 (Text.intercalate "\n" (sort hostNegativeNames)))
              @?= "c589f050811779cf29187bf1a24fd10b4c47ce35749e243e57ee13b4ad8dc23d"
            Record.sha256Hex (Text.Encoding.encodeUtf8 (Text.intercalate "\n" (sort hostUnitNames)))
              @?= "a28a55c955c0cf096a15b222d96a7d53d58dd6e4a0f5de334f2fd6618aa13ce5"
            assertBool "host execution stays a real runtime prerequisite" $
              all ((== PlanDoc.LaneAssertion) . PlanDoc.assertionClass) hostAssignments
            let filesystemInput = PlanDoc.RuntimeInput LinuxCPU "local:posix-temporary-filesystem" "candidate"
                temporaryFixture entry =
                  any
                    ( \case
                        PlanDoc.FixtureInput name _ -> "temporary-files-and-store:" `Text.isInfixOf` name
                        _ -> False
                    )
                    (PlanDoc.assertionInputs entry)
                localTreeAssignments = localAssignments <> unitAssignments
                fileTreeAssignments = filter temporaryFixture localTreeAssignments
                pureTreeAssignments = filter (not . temporaryFixture) localTreeAssignments
            assertBool "offline file-tree controls are nonempty" (not (null fileTreeAssignments))
            assertBool "offline file trees require real filesystem evidence" $
              all
                ( \entry ->
                    PlanDoc.assertionClass entry == PlanDoc.LaneAssertion
                      && filesystemInput `elem` PlanDoc.assertionInputs entry
                )
                fileTreeAssignments
            assertBool "offline trees retain their actual runtime classification" $
              all
                ( \entry ->
                    if PlanDoc.RuntimeInput LinuxCPU "local:thread-scheduling-and-timeouts" "candidate"
                      `elem` PlanDoc.assertionInputs entry
                      then PlanDoc.assertionClass entry == PlanDoc.LaneAssertion
                      else PlanDoc.assertionClass entry == PlanDoc.HermeticAssertion
                )
                pureTreeAssignments
            length (filter ((== PlanDoc.LaneAssertion) . PlanDoc.assertionClass) negativeAssignments) @?= 254
            assertBool "negative controls retain isolated fixture provenance" $
              all
                (any (\case PlanDoc.FixtureInput _ "candidate" -> True; _ -> False) . PlanDoc.assertionInputs)
                negativeAssignments
            case filter ((== aleName) . PlanDoc.assertionIdentity) reviewed of
              [aleAssignment] -> PlanDoc.assertionInputs aleAssignment @?= [PlanDoc.AlePolicyInput LinuxCPU "candidate"]
              _ -> assertFailure "ALE case must have exactly one conditional assignment"
            assertBool "live cluster readback remains distinct from local fixtures" $
              any
                ( elem
                    ( PlanDoc.HardwareInput
                        LinuxCPU
                        "jitml-sl-canonicals:live-cluster-artifacts-device-store-readback"
                        "candidate"
                    )
                    . PlanDoc.assertionInputs
                )
                Loader.slCanonicalAssertionCatalogue
            let bindings = [("assigned", JitmlUnit, "jitml-unit.independent case ")]
            Loader.inventoryBindingProblems bindings observed @?= []
            assertBool "missing inventory case is refused" $
              not
                (null (Loader.inventoryBindingProblems [("assigned", JitmlUnit, "jitml-unit.missing")] observed))
            assertBool "duplicate assignment is refused" $
              not (null (Loader.inventoryBindingProblems (bindings <> bindings) observed))
            assertBool "wrong stanza is refused" $
              not
                ( null
                    ( Loader.inventoryBindingProblems
                        [("assigned", JitmlIntegration, "jitml-unit.independent case ")]
                        observed
                    )
                )
            let coverageSources = Map.singleton "fixture" fixtureStamp
                assignments =
                  [ PlanDoc.AssertionAssignment
                      name
                      "290.3"
                      PlanDoc.HermeticAssertion
                      [PlanDoc.FixtureInput "independent fixture" "fixture"]
                      (PlanDoc.FullAssertion (Record.inventoryEntryGate entry) LinuxCPU)
                      "fixture"
                  | entry <- observedEntries
                  , name <- Record.inventoryEntryCases entry
                  ]
                assignmentProblems = Loader.observedAssignmentProblems ["290.3"] coverageSources observed
            assignmentProblems assignments @?= []
            case assignments of
              first : rest -> do
                let substituted = first {PlanDoc.assertionIdentity = "jitml-unit.foreign"}
                    wrongScope = first {PlanDoc.assertionTranscript = PlanDoc.FullAssertion JitmlIntegration LinuxCPU}
                assertBool "omitted assignment refuses" (not (null (assignmentProblems rest)))
                assertBool "same-count substitution refuses" (not (null (assignmentProblems (substituted : rest))))
                assertBool "duplicate assignment refuses" (not (null (assignmentProblems (first : assignments))))
                assertBool "wrong transcript stanza refuses" (not (null (assignmentProblems (wrongScope : rest))))
                assertBool "source mismatch refuses" $
                  not
                    ( null
                        ( Loader.observedAssignmentProblems
                            ["290.3"]
                            (Map.singleton "fixture" otherStamp)
                            observed
                            assignments
                        )
                    )
              [] -> assertFailure "empty coverage fixture"
            assertBool
              "noncanonical inventory is refused"
              (isLeft (Record.admitObservedInventory (Record.renderObservedInventory observed <> " ")))
            assertBool
              "missing stanza is refused"
              ( isLeft
                  ( Record.mkObservedInventory
                      fixtureStamp
                      (filter ((/= JitmlUnit) . Record.inventoryEntryGate) observedEntries)
                  )
              )
            case observedEntries of
              first : rest -> do
                let duplicate =
                      first
                        { Record.inventoryEntryCases = Record.inventoryEntryCases first <> Record.inventoryEntryCases first
                        }
                    wrongGate = first {Record.inventoryEntryCases = ["other.case"]}
                assertBool
                  "duplicate case is refused"
                  (isLeft (Record.mkObservedInventory fixtureStamp (duplicate : rest)))
                assertBool
                  "foreign case is refused"
                  (isLeft (Record.mkObservedInventory fixtureStamp (wrongGate : rest)))
              [] -> assertFailure "empty observed gate fixture"
            withSystemTempDirectory "jitml-observed-inventory" $ \root -> do
              forM_ ["app", "gen", "src", "test"] (createDirectoryIfMissing True . (root </>))
              ByteString.writeFile (root </> "cabal.project") "packages: .\n"
              ByteString.writeFile (root </> "jitml.cabal") "name: fixture\n"
              current <- computeSourceStampIn root >>= either (assertFailure . Text.unpack) pure
              observedSnapshot <-
                either (assertFailure . Text.unpack) pure (Record.mkObservedInventory current observedEntries)
              let directory = root </> Record.committedValidationDirectory
              createDirectoryIfMissing True directory
              ByteString.writeFile
                (directory </> Record.observedInventoryFileName)
                (Record.renderObservedInventory observedSnapshot)
              Loader.loadObservedInventoryIn root >>= (@?= Right observedSnapshot)
              ByteString.writeFile (root </> "src" </> "changed.hs") "changed\n"
              Loader.loadObservedInventoryIn root
                >>= (assertBool "stale inventory refused" . isLeft)
            case entries of
              fixture : _ -> do
                let largeUniverse = ["case-" <> tshow n | n <- [(1 :: Int) .. 7210]]
                    largeAssignments = [fixture {PlanDoc.assertionIdentity = name} | name <- largeUniverse]
                    problems = PlanDoc.assertionInventoryProblems owners largeUniverse
                problems largeAssignments @?= []
                case largeAssignments of
                  first : rest ->
                    problems (first : first : rest)
                      @?= ["duplicate assertion assignment: " <> PlanDoc.assertionIdentity first]
                  [] -> assertFailure "large fixture unexpectedly empty"
              [] -> assertFailure "missing fixture assignment"
        , testCase "missing, duplicated and unknown assertions are rejected" $ do
            let (owners, universe, entries) = assertionInventoryFixture
                check = PlanDoc.assertionInventoryProblems owners universe
            case entries of
              first : rest ->
                forM_
                  [ rest
                  , first : entries
                  , entries <> [first {PlanDoc.assertionIdentity = "unknown"}]
                  ]
                  $ \bad -> assertBool "invalid partition" (not (null (check bad)))
              [] -> assertFailure "empty fixture"
        , testCase "fixture cannot impersonate hardware or a future journal" $ do
            let (owners, universe, entries) = assertionInventoryFixture
                check = PlanDoc.assertionInventoryProblems owners universe
            case entries of
              [fixture, lane, aggregate] ->
                forM_
                  [
                    [ fixture
                    , lane {PlanDoc.assertionInputs = [PlanDoc.FixtureInput "fake device" "candidate"]}
                    , aggregate
                    ]
                  , [fixture, lane, aggregate {PlanDoc.assertionInputs = [PlanDoc.JournalInput "293.1" "candidate"]}]
                  , [fixture, lane, aggregate {PlanDoc.assertionOwner = "999.1"}]
                  ,
                    [ fixture
                        { PlanDoc.assertionInputs = PlanDoc.assertionInputs fixture <> PlanDoc.assertionInputs fixture
                        }
                    , lane
                    , aggregate
                    ]
                  ,
                    [ fixture
                    , lane
                    , aggregate
                        { PlanDoc.assertionInputs = PlanDoc.assertionInputs aggregate <> PlanDoc.assertionInputs aggregate
                        }
                    ]
                  , [fixture, lane {PlanDoc.assertionSourceIdentity = ""}, aggregate]
                  , [fixture, lane {PlanDoc.assertionInputs = [PlanDoc.HardwareInput LinuxCPU "device" ""]}, aggregate]
                  ,
                    [ fixture
                    , lane {PlanDoc.assertionInputs = [PlanDoc.HardwareInput LinuxCPU "" "candidate"]}
                    , aggregate
                    ]
                  ,
                    [ fixture
                    , lane {PlanDoc.assertionTranscript = PlanDoc.SelectedAssertion JitmlBackends LinuxCPU ""}
                    , aggregate
                    ]
                  ]
                  $ \bad -> assertBool "misleading assignment" (not (null (check bad)))
              _ -> assertFailure "unexpected fixture"
        , testCase "assertion transcript requires its exact scope and source" $ do
            let (_, _, entries) = assertionInventoryFixture
                record command stamp =
                  Loader.TranscriptAdmitted (digestOf 'd') (mkRecord JitmlUnit LinuxCPU command stamp passedEvidence)
                selected =
                  PlanDoc.AssertionAssignment
                    "scope"
                    "290.3"
                    PlanDoc.HermeticAssertion
                    [PlanDoc.FixtureInput "fixture" "candidate"]
                    (PlanDoc.SelectedAssertion JitmlUnit LinuxCPU "-p Focus")
                    "candidate"
                full = selected {PlanDoc.assertionTranscript = PlanDoc.FullAssertion JitmlUnit LinuxCPU}
                judge assignment file =
                  transcriptJudgement
                    (Loader.judgeAssertionTranscript (Map.singleton "candidate" fixtureStamp) assignment "fixture" file)
                focused = record "cabal test jitml-unit --test-options '-p Focus'" fixtureStamp
                standing = record "cabal test jitml-unit" fixtureStamp
            assertBool "fixture inventory is nonempty" (not (null entries))
            forM_ [(selected, focused), (full, standing)] $ \(assignment, file) ->
              case judge assignment file of
                Proven _ -> pure ()
                result -> assertFailure ("expected exact transcript: " <> show result)
            forM_
              [ (full, focused)
              , (selected, standing)
              , (selected, record "cabal test jitml-unit --test-options '-p Other'" fixtureStamp)
              , (selected, record "cabal test jitml-unit --test-options '-p Focus'" otherStamp)
              , (selected {PlanDoc.assertionTranscript = PlanDoc.SelectedAssertion JitmlUnit LinuxCPU ""}, standing)
              , (selected {PlanDoc.assertionSourceIdentity = "unknown"}, focused)
              ]
              $ \(assignment, file) ->
                case judge assignment file of
                  Unproven _ -> pure ()
                  result -> assertFailure ("expected refusal: " <> show result)
            let selectedE2e = selected {PlanDoc.assertionTranscript = PlanDoc.SelectedAssertion JitmlE2e LinuxCPU "-p Focus"}
                fullE2e = selected {PlanDoc.assertionTranscript = PlanDoc.FullAssertion JitmlE2e LinuxCPU}
                e2eRecord command =
                  Loader.TranscriptAdmitted
                    (digestOf 'd')
                    (mkRecord JitmlE2e LinuxCPU command fixtureStamp passedEvidence)
                selectedE2eFile = e2eRecord "cabal test jitml-e2e --test-options '-p Focus'"
                nonLiveE2eFile = e2eRecord "cabal test jitml-e2e"
                liveE2eFile = e2eRecord "/usr/bin/nice -n 10 cabal test jitml-e2e"
            case judge selectedE2e selectedE2eFile of
              Proven _ -> pure ()
              result -> assertFailure ("expected non-live selected fixture scope: " <> show result)
            case judge fullE2e nonLiveE2eFile of
              Unproven _ -> pure ()
              result -> assertFailure ("expected full E2E live refusal: " <> show result)
            case judge fullE2e liveE2eFile of
              Proven _ -> pure ()
              result -> assertFailure ("expected full live E2E scope: " <> show result)
            let expectedSelection =
                  PlanDoc.AssertionSelection
                    (PlanDoc.SelectedAssertion JitmlUnit LinuxCPU "-p Focus")
                    "candidate"
                    ["group.first", "group.second"]
                selectionProblems = PlanDoc.assertionSelectionProblems expectedSelection
            selectionProblems expectedSelection @?= []
            forM_
              [ expectedSelection {PlanDoc.selectionTranscript = PlanDoc.FullAssertion JitmlUnit LinuxCPU}
              , expectedSelection {PlanDoc.selectionSourceIdentity = "other"}
              , expectedSelection {PlanDoc.selectionCases = ["group.first", "group.foreign"]}
              , expectedSelection {PlanDoc.selectionCases = ["group.first", "group.first"]}
              , expectedSelection {PlanDoc.selectionCases = []}
              ]
              $ \bad -> assertBool "scope and exact case coverage must match" (not (null (selectionProblems bad)))
        , testCase "assertion prerequisites require separate evidence" $ do
            let fixture = PlanDoc.FixtureInput "device fixture" "candidate"
                hardware = PlanDoc.HardwareInput LinuxCPU "observed-device" "candidate"
                future = PlanDoc.JournalInput "291.1" "prior"
                assignment =
                  PlanDoc.AssertionAssignment
                    "device-case"
                    "290.3"
                    PlanDoc.LaneAssertion
                    [fixture, hardware]
                    (PlanDoc.SelectedAssertion JitmlBackends LinuxCPU "-p representative")
                    "candidate"
                file =
                  Loader.TranscriptAdmitted
                    (digestOf 'd')
                    ( mkRecord
                        JitmlBackends
                        LinuxCPU
                        "cabal test jitml-backends --test-options '-p linux-cpu -p representative'"
                        fixtureStamp
                        passedEvidence
                    )
                owners = ["290.1", "290.2", "290.3", "291.1"]
                sources = Map.singleton "candidate" fixtureStamp
                check proofs entry = Loader.judgeAssertionEvidence owners sources proofs entry "fixture" file
                fixtureOnly =
                  Map.singleton fixture (Loader.AssertionInputEvidence (proven "fixture") (Just fixtureStamp) fixture)
                both =
                  Map.insert
                    hardware
                    (Loader.AssertionInputEvidence (proven "actual runtime observation") (Just fixtureStamp) hardware)
                    fixtureOnly
            case check fixtureOnly assignment of
              Unproven _ -> pure ()
              result -> assertFailure ("fixture alone must not prove hardware: " <> show result)
            let unrelatedHardware = PlanDoc.HardwareInput LinuxCPU "different-observation" "candidate"
                wrongObservation =
                  Map.insert
                    unrelatedHardware
                    (Loader.AssertionInputEvidence (proven "other runtime") (Just fixtureStamp) unrelatedHardware)
                    fixtureOnly
            case check wrongObservation assignment of
              Unproven _ -> pure ()
              result -> assertFailure ("unrelated hardware observation must be refused: " <> show result)
            case check both assignment of
              Proven _ -> pure ()
              result -> assertFailure ("expected independently observed inputs: " <> show result)
            let documentEvidence = PlanDoc.EvidenceInput "290.2" "checked-document-set" "candidate"
                aggregate =
                  assignment
                    { PlanDoc.assertionClass = PlanDoc.AggregateAssertion
                    , PlanDoc.assertionInputs = [documentEvidence]
                    }
                aggregateProof =
                  Map.singleton
                    documentEvidence
                    (Loader.AssertionInputEvidence (proven "document check") (Just fixtureStamp) documentEvidence)
            case check aggregateProof aggregate of
              Proven _ -> pure ()
              result -> assertFailure ("expected independently admitted document evidence: " <> show result)
            forM_
              [ (Map.empty, aggregate)
              ,
                ( Map.singleton
                    documentEvidence
                    (Loader.AssertionInputEvidence (proven "stale document") (Just otherStamp) documentEvidence)
                , aggregate
                )
              ,
                ( aggregateProof
                , aggregate {PlanDoc.assertionInputs = [PlanDoc.EvidenceInput "291.1" "future document" "candidate"]}
                )
              ,
                ( aggregateProof
                , aggregate {PlanDoc.assertionInputs = [PlanDoc.EvidenceInput "290.2" "" "candidate"]}
                )
              , (aggregateProof, aggregate {PlanDoc.assertionInputs = [fixture]})
              ]
              $ \(proofs, bad) -> case check proofs bad of
                Unproven _ -> pure ()
                result ->
                  assertFailure
                    ("aggregate evidence must be present, current and independently owned: " <> show result)
            let fixtureAsHardware =
                  Map.insert
                    hardware
                    (Loader.AssertionInputEvidence (proven "fixture") (Just fixtureStamp) fixture)
                    fixtureOnly
            case check fixtureAsHardware assignment of
              Unproven _ -> pure ()
              result -> assertFailure ("fixture evidence under a hardware key must be refused: " <> show result)
            forM_
              [ Map.insert
                  hardware
                  (Loader.AssertionInputEvidence (proven "stale runtime") (Just otherStamp) hardware)
                  fixtureOnly
              , Map.insert
                  hardware
                  (Loader.AssertionInputEvidence (proven "unstamped runtime") Nothing hardware)
                  fixtureOnly
              ]
              $ \bad -> case check bad assignment of
                Unproven _ -> pure ()
                result -> assertFailure ("expected missing or stale input source refusal: " <> show result)
            let runtime = PlanDoc.RuntimeInput LinuxCPU "actual host process" "candidate"
                runtimeAssignment = assignment {PlanDoc.assertionInputs = [fixture, runtime]}
                actualRuntime =
                  Map.insert
                    runtime
                    (Loader.AssertionInputEvidence (proven "actual host runtime") (Just fixtureStamp) runtime)
                    fixtureOnly
            case check fixtureOnly runtimeAssignment of
              Unproven _ -> pure ()
              result -> assertFailure ("fixture must not prove real runtime: " <> show result)
            case check actualRuntime runtimeAssignment of
              Proven _ -> pure ()
              result -> assertFailure ("expected independently observed host runtime: " <> show result)
            case check
              actualRuntime
              ( runtimeAssignment
                  { PlanDoc.assertionInputs =
                      [fixture, PlanDoc.RuntimeInput LinuxCUDA "actual host process" "candidate"]
                  }
              ) of
              Unproven _ -> pure ()
              result -> assertFailure ("wrong runtime lane must refuse: " <> show result)
            Loader.judgeRegisteredAssertionIn
              (error "future runtime must not be read")
              owners
              sources
              runtimeAssignment
              "future"
              >>= \case
                Unproven _ -> pure ()
                result -> assertFailure ("unregistered runtime reader must refuse before IO: " <> show result)
            let aleInput = PlanDoc.AlePolicyInput LinuxCPU "candidate"
                aleAssignment = assignment {PlanDoc.assertionInputs = [aleInput]}
                aleEvidence branch stamp =
                  Map.singleton
                    aleInput
                    (Loader.AlePolicyInputEvidence (proven "admitted ALE branch") stamp branch aleInput)
            forM_ [Loader.AleRomPolicyRefusal, Loader.AleRuntimeSmoke] $ \branch ->
              case check (aleEvidence branch (Just fixtureStamp)) aleAssignment of
                Proven _ -> pure ()
                result -> assertFailure ("expected explicitly observed ALE branch: " <> show result)
            forM_
              [ Map.empty
              , Map.singleton
                  aleInput
                  (Loader.AssertionInputEvidence (proven "untyped fixture") (Just fixtureStamp) fixture)
              , aleEvidence Loader.AleRomPolicyRefusal (Just otherStamp)
              , aleEvidence Loader.AleRuntimeSmoke Nothing
              ]
              $ \bad -> case check bad aleAssignment of
                Unproven _ -> pure ()
                result -> assertFailure ("unobserved, untyped or stale ALE branch must refuse: " <> show result)
            case check
              ( Map.singleton
                  hardware
                  ( Loader.AlePolicyInputEvidence
                      (proven "wrong kind")
                      (Just fixtureStamp)
                      Loader.AleRomPolicyRefusal
                      hardware
                  )
              )
              (assignment {PlanDoc.assertionInputs = [hardware]}) of
              Unproven _ -> pure ()
              result -> assertFailure ("ALE refusal cannot prove a hardware input: " <> show result)
            Loader.judgeRegisteredAssertionIn
              (error "future ALE input must not be read")
              owners
              sources
              aleAssignment
              "future"
              >>= \case
                Unproven _ -> pure ()
                result -> assertFailure ("unregistered ALE reader must refuse before IO: " <> show result)
            let earlier = PlanDoc.JournalInput "290.2" "prior"
                withEarlier = assignment {PlanDoc.assertionInputs = [fixture, hardware, earlier]}
                separateEpochs = Map.fromList [("candidate", fixtureStamp), ("prior", otherStamp)]
                earlierProof =
                  Map.insert
                    earlier
                    (Loader.AssertionInputEvidence (proven "earlier journal") (Just otherStamp) earlier)
                    both
            case Loader.judgeAssertionEvidence owners separateEpochs earlierProof withEarlier "fixture" file of
              Proven _ -> pure ()
              result -> assertFailure ("expected independently bound earlier epoch: " <> show result)
            let staleJournal =
                  Map.insert
                    earlier
                    (Loader.AssertionInputEvidence (proven "stale journal") (Just fixtureStamp) earlier)
                    both
            case Loader.judgeAssertionEvidence owners separateEpochs staleJournal withEarlier "fixture" file of
              Unproven _ -> pure ()
              result -> assertFailure ("journal from the wrong source epoch must refuse: " <> show result)
            case check earlierProof withEarlier of
              Unproven _ -> pure ()
              result -> assertFailure ("expected unresolved input epoch refusal: " <> show result)
            case check
              ( Map.insert
                  future
                  (Loader.AssertionInputEvidence (proven "future journal") (Just otherStamp) future)
                  both
              )
              (assignment {PlanDoc.assertionInputs = [fixture, hardware, future]}) of
              Unproven _ -> pure ()
              result -> assertFailure ("future journal must be refused: " <> show result)
        , testCase "bootstrap prerequisite reader separates fixture and CPU backend records" $
            withSystemTempDirectory "jitml-assertion-input" $ \root -> do
              let directory = root </> Record.committedValidationDirectory
                  path scope = directory </> Record.bootstrapScopeFileName scope
                  unitCommand = "cabal test jitml-unit --test-options '-p \"Phase 290 bootstrap\"'"
                  backendCommand = "cabal test jitml-backends --test-options '-p linux-cpu -p representative'"
                  unit = mkRecord JitmlUnit LinuxCPU unitCommand fixtureStamp passedEvidence
                  backend stamp = mkRecord JitmlBackends LinuxCPU backendCommand stamp passedEvidence
                  assignment =
                    PlanDoc.AssertionAssignment
                      "bootstrap-reader"
                      "290.3"
                      PlanDoc.LaneAssertion
                      [ PlanDoc.FixtureInput "bootstrap:BootstrapFixtures" "candidate"
                      , PlanDoc.HardwareInput LinuxCPU "bootstrap:BootstrapBackend" "candidate"
                      ]
                      (PlanDoc.SelectedAssertion JitmlUnit LinuxCPU "-p \"Phase 290 bootstrap\"")
                      "candidate"
                  file = Loader.TranscriptAdmitted (digestOf 'd') unit
                  judge entries =
                    Loader.judgeAssertionEvidence
                      ["290.1", "290.2", "290.3"]
                      (Map.singleton "candidate" fixtureStamp)
                      entries
                      assignment
                      "fixture"
                      file
                  write scope record = ByteString.writeFile (path scope) (Record.renderValidationRecord record)
                  expectMissing entries = case judge entries of
                    Unproven _ -> pure ()
                    result -> assertFailure ("expected prerequisite refusal: " <> show result)
              createDirectoryIfMissing True directory
              write Record.BootstrapFixtures unit
              Loader.loadBootstrapAssertionInputsIn root "candidate" >>= expectMissing
              write Record.BootstrapBackend unit
              Loader.loadBootstrapAssertionInputsIn root "candidate" >>= expectMissing
              write Record.BootstrapBackend (backend fixtureStamp)
              entries <- Loader.loadBootstrapAssertionInputsIn root "candidate"
              case judge entries of
                Proven _ -> pure ()
                result -> assertFailure ("expected admitted independent records: " <> show result)
              write Record.BootstrapBackend (backend otherStamp)
              Loader.loadBootstrapAssertionInputsIn root "candidate" >>= expectMissing
              let numericPath = directory </> Record.numericalScopeFileName Record.NumericalBackend
                  bootstrapKey = PlanDoc.HardwareInput LinuxCPU "bootstrap:BootstrapBackend" "candidate"
                  numericKey = PlanDoc.HardwareInput LinuxCPU "numerical:NumericalBackend" "candidate"
              ByteString.writeFile numericPath (Record.renderValidationRecord (backend fixtureStamp))
              numerical <- Loader.loadNumericalAssertionInputsIn root "candidate"
              assertBool
                "numerical input must not alias bootstrap observation"
                (Map.notMember bootstrapKey numerical)
              case Map.lookup numericKey numerical of
                Just (Loader.AssertionInputEvidence (Proven _) (Just stamp) _) -> stamp @?= fixtureStamp
                result -> assertFailure ("expected numerical observation: " <> show result)
              write Record.BootstrapBackend (backend fixtureStamp)
              let registeredPath = Record.committedValidationDirectory </> Record.bootstrapScopeFileName Record.BootstrapFixtures
                  sourceEpoch = Map.singleton "candidate" fixtureStamp
                  knownOwners = ["290.1", "290.2", "290.3"]
                  registered rootPath = Loader.judgeRegisteredAssertionIn rootPath knownOwners sourceEpoch
                  expectRefused result = case result of
                    Unproven _ -> pure ()
                    other -> assertFailure ("expected registered acquisition refusal: " <> show other)
              registered (error "unregistered assertion must not touch disk") assignment registeredPath
                >>= expectRefused
              write Record.BootstrapBackend unit
              registered root assignment registeredPath >>= expectRefused
              let futureAssignment = assignment {PlanDoc.assertionOwner = "290.1", PlanDoc.assertionInputs = [numericKey]}
                  journalAssignment = assignment {PlanDoc.assertionInputs = [bootstrapKey, PlanDoc.JournalInput "290.1" "candidate"]}
              registered (error "future input must not touch disk") futureAssignment registeredPath
                >>= expectRefused
              registered (error "unregistered journal must not touch disk") journalAssignment registeredPath
                >>= expectRefused
              registered (error "unregistered path must not touch disk") assignment ".build/forged.json"
                >>= expectRefused
              let earlierAssignment = assignment {PlanDoc.assertionOwner = "290.1"}
                  futurePath = Record.committedValidationDirectory </> Record.numericalScopeFileName Record.NumericalFixtures
                  fullAssignment = assignment {PlanDoc.assertionTranscript = PlanDoc.FullAssertion JitmlUnit LinuxCPU}
                  fullPath = Record.committedValidationDirectory </> Record.validationRecordFileName JitmlUnit LinuxCPU
              registered (error "future transcript must not touch disk") earlierAssignment futurePath
                >>= expectRefused
              registered (error "unregistered full gate must not touch disk") fullAssignment fullPath
                >>= expectRefused
              let foundationAssignment =
                    assignment
                      { PlanDoc.assertionOwner = "290.1"
                      , PlanDoc.assertionSourceIdentity = "bootstrap"
                      , PlanDoc.assertionInputs =
                          [ PlanDoc.FixtureInput "bootstrap:BootstrapFixtures" "bootstrap"
                          , PlanDoc.HardwareInput LinuxCPU "bootstrap:BootstrapBackend" "bootstrap"
                          ]
                      }
                  foundation = Loader.judgeFoundationAssertionWithCatalogueIn [foundationAssignment]
                  unitScope command = mkRecord JitmlUnit LinuxCPU command fixtureStamp passedEvidence
                  extra =
                    [
                      ( Record.BootstrapMissingIndex
                      , "cabal test jitml-unit --test-options '-p \"missing current index is a bootstrap drift\"'"
                      )
                    ,
                      ( Record.BootstrapWriter
                      , "cabal test jitml-unit --test-options '-p \"Phase 290 scoped candidates\"'"
                      )
                    ,
                      ( Record.BootstrapLoader
                      , "cabal test jitml-unit --test-options '-p \"Phase 290 scoped evidence loader\"'"
                      )
                    ]
              Loader.judgeFoundationAssertionIn
                (error "unregistered assertion must not touch disk")
                foundationAssignment
                registeredPath
                >>= expectRefused
              foundation root foundationAssignment registeredPath >>= expectRefused
              forM_ extra $ \(scope, command) -> write scope (unitScope command)
              write Record.BootstrapBackend (backend fixtureStamp)
              actualAssignment <-
                case [ entry
                     | entry <- Loader.foundationAssertionCatalogue
                     , PlanDoc.assertionIdentity entry
                         == "290.1.bootstrap::current index separates archive and rejects ambiguous owners"
                     ] of
                  [entry] -> pure entry
                  _ -> assertFailure "production bootstrap assignment must be unique"
              let actualSources = Map.singleton "bootstrap" fixtureStamp
              Loader.judgeRegisteredAssertionIn root knownOwners actualSources actualAssignment registeredPath >>= \case
                Proven _ -> pure ()
                result -> assertFailure ("expected registered production assertion: " <> show result)
              Loader.judgeRegisteredAssertionIn
                (error "substituted registered scope must not touch disk")
                knownOwners
                actualSources
                actualAssignment
                (Record.committedValidationDirectory </> Record.bootstrapScopeFileName Record.BootstrapLoader)
                >>= expectRefused
              Loader.judgeRegisteredAssertionIn
                (error "altered registered assertion must not touch disk")
                knownOwners
                actualSources
                (actualAssignment {PlanDoc.assertionInputs = []})
                registeredPath
                >>= expectRefused
              foundation root foundationAssignment registeredPath >>= \case
                Proven _ -> pure ()
                result -> assertFailure ("expected retained foundation evidence: " <> show result)
              write Record.BootstrapBackend (backend otherStamp)
              foundation root foundationAssignment registeredPath >>= expectRefused
              let futureFoundation =
                    foundationAssignment
                      { PlanDoc.assertionOwner = "290.1"
                      , PlanDoc.assertionInputs = [PlanDoc.HardwareInput LinuxCPU "numerical:NumericalBackend" "numerical"]
                      }
                  misnamed = foundationAssignment {PlanDoc.assertionSourceIdentity = "numerical"}
              foundation (error "future epoch must not touch disk") futureFoundation registeredPath
                >>= expectRefused
              foundation (error "misnamed epoch must not touch disk") misnamed registeredPath >>= expectRefused
              let numericalBackend =
                    foundationAssignment
                      { PlanDoc.assertionOwner = "290.2"
                      , PlanDoc.assertionSourceIdentity = "numerical"
                      , PlanDoc.assertionInputs = [PlanDoc.HardwareInput LinuxCPU "numerical:NumericalBackend" "numerical"]
                      , PlanDoc.assertionTranscript = PlanDoc.SelectedAssertion JitmlBackends LinuxCPU "-p representative"
                      }
                  bootstrapBackendPath = Record.committedValidationDirectory </> Record.bootstrapScopeFileName Record.BootstrapBackend
                  forgedNumerical = numericalBackend {PlanDoc.assertionSourceIdentity = "bootstrap"}
              Loader.judgeFoundationAssertionWithCatalogueIn
                [forgedNumerical]
                (error "wrong registered backend scope must not touch disk")
                forgedNumerical
                bootstrapBackendPath
                >>= expectRefused
        , testCase "registered predecessor assertions consume only their retained scopes" $
            withSystemTempDirectory "jitml-foundation-catalogue" $ \root -> do
              let bs = Record.bootstrapScopeFileName
                  ns = Record.numericalScopeFileName
                  expected =
                    [
                      ( "290.1.bootstrap::current index separates archive and rejects ambiguous owners"
                      , bs Record.BootstrapFixtures
                      )
                    ,
                      ( "290.1.bootstrap::bootstrap current ownership without future documents"
                      , bs Record.BootstrapFixtures
                      )
                    ,
                      ( "290.1.bootstrap::bootstrap inventory matches current index and first phase"
                      , bs Record.BootstrapFixtures
                      )
                    ,
                      ( "290.1.bootstrap::current catalogue cannot inherit historical completion"
                      , bs Record.BootstrapFixtures
                      )
                    ,
                      ( "290.1.bootstrap::bootstrap reader rejects unsupported Done in an isolated tree"
                      , bs Record.BootstrapFixtures
                      )
                    ,
                      ( "290.1.bootstrap::production status projects current identities without historical records"
                      , bs Record.BootstrapFixtures
                      )
                    , ("290.1.missing-index::missing current index is a bootstrap drift", bs Record.BootstrapMissingIndex)
                    ,
                      ( "290.1.writer::Phase 290 scoped candidates use exact commands and reject missing test counts"
                      , bs Record.BootstrapWriter
                      )
                    ,
                      ( "290.1.loader::Phase 290 scoped evidence loader rejects absent, mismatched and failed records"
                      , bs Record.BootstrapLoader
                      )
                    ,
                      ( "290.1.backend::linux-cpu runs representative oneDNN reduction, matmul, and convolution primitives"
                      , bs Record.BootstrapBackend
                      )
                    ,
                      ( "290.2.numeric::valid forward edges and one additional host are accepted"
                      , ns Record.NumericalFixtures
                      )
                    ,
                      ( "290.2.numeric::self, future, missing and repeated predecessor edges are rejected"
                      , ns Record.NumericalFixtures
                      )
                    ,
                      ( "290.2.numeric::unordered identities and invalid hardware sets are rejected"
                      , ns Record.NumericalFixtures
                      )
                    ,
                      ( "290.2.numeric::phase and sprint declarations agree with indexed hardware and catalogue edges"
                      , ns Record.NumericalFixtures
                      )
                    ,
                      ( "290.2.evidence::Phase 290 numerical evidence writes, loads and refuses mismatches"
                      , ns Record.NumericalEvidence
                      )
                    ,
                      ( "290.2.backend::linux-cpu runs representative oneDNN reduction, matmul, and convolution primitives"
                      , ns Record.NumericalBackend
                      )
                    ]
                  catalogue = filter ((/= "290.3") . PlanDoc.assertionOwner) Loader.foundationAssertionCatalogue
                  directory = root </> Record.committedValidationDirectory
                  copy name = copyFile (Record.committedValidationDirectory </> name) (directory </> name)
                  check (name, recordName) = case List.find ((== name) . PlanDoc.assertionIdentity) catalogue of
                    Nothing -> assertFailure ("missing known foundation assignment: " <> Text.unpack name)
                    Just entry ->
                      Loader.judgeFoundationAssertionIn root entry (Record.committedValidationDirectory </> recordName) >>= \case
                        Proven _ -> pure ()
                        result -> assertFailure ("expected retained proof for " <> Text.unpack name <> ": " <> show result)
              PlanDoc.assertionInventoryProblems ["290.1", "290.2", "290.3"] (fmap fst expected) catalogue @?= []
              createDirectoryIfMissing True directory
              forM_ Record.bootstrapScopes (copy . bs)
              forM_ (filter (Text.isPrefixOf "290.1." . fst) expected) check
              case List.find
                ( (== "290.2.numeric::valid forward edges and one additional host are accepted")
                    . PlanDoc.assertionIdentity
                )
                catalogue of
                Nothing -> assertFailure "missing numeric assignment"
                Just numerical ->
                  Loader.judgeFoundationAssertionIn
                    root
                    numerical
                    (Record.committedValidationDirectory </> ns Record.NumericalFixtures)
                    >>= \case
                      Unproven _ -> pure ()
                      result -> assertFailure ("missing numerical records must refuse: " <> show result)
              forM_ Record.numericalScopes (copy . ns)
              forM_ expected check
              ByteString.writeFile (directory </> bs Record.BootstrapWriter) "not a record"
              case List.find
                ( (== "290.1.bootstrap::current index separates archive and rejects ambiguous owners")
                    . PlanDoc.assertionIdentity
                )
                catalogue of
                Nothing -> assertFailure "missing bootstrap assignment"
                Just bootstrap ->
                  Loader.judgeFoundationAssertionIn
                    root
                    bootstrap
                    (Record.committedValidationDirectory </> bs Record.BootstrapFixtures)
                    >>= \case
                      Unproven _ -> pure ()
                      result -> assertFailure ("malformed predecessor must refuse: " <> show result)
        ]
    , testGroup
        "Phase 290 numeric hardware"
        [ testCase "valid forward edges and one additional host are accepted" $ do
            let (owners, phases, index) = numericFixture
            PlanDoc.currentNumericalProblems owners phases index @?= []
            currentIndex <- Text.IO.readFile "DEVELOPMENT_PLAN/ordered-execution-plan.md"
            PlanDoc.currentNumericalProblems
              PhaseStatus.currentPhaseOwners
              PhaseStatus.currentStatusCatalogue
              currentIndex
              @?= []
        , testCase "self, future, missing and repeated predecessor edges are rejected" $ do
            let (owners, phases, index) = numericFixture
                change edges = case phases of
                  [first, second] -> case entrySprints first of
                    [a, b] ->
                      [ first
                          { entrySprints =
                              [a, b {entryClosure = Evidence.evidencedSprint Started edges (UnregisteredScope "fixture" :| [])}]
                          }
                      , second
                      ]
                    _ -> phases
                  _ -> phases
            forM_ [["290.2"], ["291.1"], [], ["290.1", "290.1"], ["999.1"]] $ \edges ->
              assertBool
                ("invalid edges: " <> show edges)
                (not (null (PlanDoc.currentNumericalProblems owners (change edges) index)))
        , testCase "unordered identities and invalid hardware sets are rejected" $ do
            let (owners, phases, index) = numericFixture
                invalidHardware =
                  [ "windows+macos+linux-cpu"
                  , "nvidia+macos+linux-cpu"
                  , "linux-cpu+linux-cpu"
                  , "nvidia"
                  , "bogus+linux-cpu"
                  ]
            forM_ invalidHardware $ \hardware ->
              assertBool
                ("invalid hardware: " <> Text.unpack hardware)
                ( not
                    ( null
                        (PlanDoc.currentNumericalProblems owners phases (Text.replace "macos+linux-cpu" hardware index))
                    )
                )
            assertBool
              "reverse phase order"
              (not (null (PlanDoc.currentNumericalProblems (reverse owners) phases index)))
            assertBool
              "reverse catalogue order"
              (not (null (PlanDoc.currentNumericalProblems owners (reverse phases) index)))
            assertBool
              "duplicate phase owner"
              (not (null (PlanDoc.currentNumericalProblems owners (phases <> take 1 phases) index)))
            assertBool
              "missing phase owner"
              (not (null (PlanDoc.currentNumericalProblems owners (take 1 phases) index)))
        , testCase "phase and sprint declarations agree with indexed hardware and catalogue edges" $ do
            let (owners, phases, index) = numericFixture
                first =
                  Text.unlines
                    [ "**Validation hardware**: linux-cpu."
                    , "## Sprint 290.1: First"
                    , "**Validation hardware**: linux-cpu."
                    , "## Sprint 290.2: Second"
                    , "**Blocked by**: Sprint `290.1`."
                    , "**Validation hardware**: linux-cpu."
                    ]
                second =
                  Text.unlines
                    [ "**Validation hardware**: macOS Apple Silicon host + linux-cpu."
                    , "## Sprint 291.1: Third"
                    , "**Blocked by**: Sprint `290.2`, Sprint `290.1`."
                    , "**Validation hardware**: macOS Apple Silicon host + linux-cpu."
                    ]
                docs = [("phase-290-foundation.md", Just first), ("phase-291-next.md", Just second)]
                check = PlanDoc.currentDeclarationProblems owners phases index
                altered from to =
                  [("phase-290-foundation.md", Just (Text.replace from to first)), ("phase-291-next.md", Just second)]
            check docs @?= []
            forM_
              [ altered "**Blocked by**: Sprint `290.1`." "**Blocked by**: Sprint `291.1`."
              , altered
                  "**Blocked by**: Sprint `290.1`."
                  "**Blocked by**: Sprint `290.1`.\n**Blocked by**: Sprint `290.1`."
              , altered
                  "**Validation hardware**: linux-cpu."
                  "**Validation hardware**: macOS Apple Silicon host + linux-cpu."
              , [("phase-290-foundation.md", Nothing), ("phase-291-next.md", Just second)]
              , reverse docs
              ]
              $ \bad -> assertBool "misleading or missing declaration" (not (null (check bad)))
            actualIndex <- Text.IO.readFile "DEVELOPMENT_PLAN/ordered-execution-plan.md"
            actualDocs <-
              traverse
                (\(_, name, _) -> (,) name . Just <$> Text.IO.readFile ("DEVELOPMENT_PLAN" </> name))
                PhaseStatus.currentPhaseOwners
            PlanDoc.currentDeclarationProblems
              PhaseStatus.currentPhaseOwners
              PhaseStatus.currentStatusCatalogue
              actualIndex
              actualDocs
              @?= []
        ]
    , testGroup
        "a document that agrees with the projection has no issue"
        [ testCase (show status) (issueKeys (issuesFor status (docFor status)) @?= [])
        | status <- [Blocked, Active, Planned, Done]
        ]
    , testCase "scenarios derive the statuses they are named for" $
        forM_ [Blocked, Active, Planned, Done] $ \status ->
          projectionStatus (snd (scenarioFor status)) @?= status
    , testCase "header says Done without proof" $ do
        let doc = (docFor Done) {docSections = []}
            issues = issuesFor Blocked doc
        issueKeys issues @?= ["status-projection.901.1"]
        assertBool
          "the issue says Done without proof and lists the unmet obligation"
          ( all
              (\issue -> "Done without proof" `Text.isInfixOf` PlanDoc.issueMessage issue)
              issues
              && any (\issue -> "awaits sprint 900.1" `Text.isInfixOf` PlanDoc.issueMessage issue) issues
          )
    , testCase "proof exceeds a non-Done header" $ do
        let issues = issuesFor Done (docFor Active)
        issueKeys issues @?= ["status-projection.901.1"]
        assertBool
          "the issue says the evidence proves every obligation"
          (all (\issue -> "proves every obligation" `Text.isInfixOf` PlanDoc.issueMessage issue) issues)
    , testCase "docs check reports a lying header against the phase document's own path" $ do
        let (report, _) = scenarioFor Blocked
            phase = evidencedOf 901 NotStarted ["900.1"] scenarioObligations
            path = entryPhaseDocument phase
        -- The document says Done; the evidence derives Blocked.
        case DocsCheck.statusProjectionDrifts report [(phase, Just (renderDoc (docFor Done)))] of
          [drift] -> do
            DocsCheck.driftPath drift @?= path
            DocsCheck.driftKey drift @?= "status-projection.901.1"
            assertBool
              "the drift says Done without proof"
              ("Done without proof" `Text.isInfixOf` DocsCheck.driftReason drift)
            assertBool
              "the remedy points at docs status"
              ("jitml docs status" `Text.isInfixOf` DocsCheck.docsDriftRemedy drift)
          other -> assertFailure ("expected exactly one drift, got " <> show other)
        -- The same document agreeing with the evidence is clean.
        DocsCheck.statusProjectionDrifts report [(phase, Just (renderDoc (docFor Blocked)))] @?= []
        -- A missing phase document is a drift, not a skipped check.
        case DocsCheck.statusProjectionDrifts report [(phase, Nothing)] of
          [drift] -> do
            DocsCheck.driftPath drift @?= path
            DocsCheck.driftKey drift @?= "status-projection.901.1"
          other -> assertFailure ("expected exactly one drift, got " <> show other)
    , testCase "a structure violation is reported with its own key and remedy" $ do
        let (report, _) = scenarioFor Blocked
            phase = evidencedOf 901 NotStarted ["900.1"] scenarioObligations
        case DocsCheck.statusProjectionDrifts report [(phase, Just (renderDoc baseDoc {docBlockedBy = Nothing}))] of
          [statusDrift, structureDrift] -> do
            DocsCheck.driftKey statusDrift @?= "status-projection.901.1"
            DocsCheck.driftKey structureDrift @?= "plan-structure.901.1.blocked-by-missing"
            assertBool
              "the structure remedy cites the standards rules"
              ("rules C, H, and M" `Text.isInfixOf` DocsCheck.docsDriftRemedy structureDrift)
          other -> assertFailure ("expected two drifts, got " <> show other)
    , testCase "a header that differs from the derived status names both" $ do
        let issues = issuesFor Active (docFor Planned)
        issueKeys issues @?= ["status-projection.901.1"]
        assertBool
          "the issue names the header and the derived status"
          ( all
              ( \issue ->
                  "says Planned" `Text.isInfixOf` PlanDoc.issueMessage issue
                    && "derives Active" `Text.isInfixOf` PlanDoc.issueMessage issue
              )
              issues
          )
    , testCase "a Blocked sprint must name every unproven upstream sprint" $ do
        let doc = baseDoc {docBlockedBy = Just "**Blocked by**: an external prerequisite"}
        issueKeys (issuesFor Blocked doc) @?= ["status-projection.901.1"]
        assertBool
          "the issue names the omitted upstream sprint"
          ( any
              (\issue -> "does not name upstream sprint 900.1" `Text.isInfixOf` PlanDoc.issueMessage issue)
              (issuesFor Blocked doc)
          )
    , testCase "a Blocked sprint without a Blocked by line" $
        issueKeys (issuesFor Blocked baseDoc {docBlockedBy = Nothing})
          @?= ["status-projection.901.1", "plan-structure.901.1.blocked-by-missing"]
    , testCase "a Planned or Done sprint may declare no blocker" $ do
        issueKeys
          (issuesFor Planned (docFor Planned) {docBlockedBy = Just "**Blocked by**: Sprint `900.1`"})
          @?= ["plan-structure.901.1.blockers-declared"]
        issueKeys (issuesFor Done (docFor Done) {docBlockedBy = Just "**Blocked by**: Sprint `900.1`"})
          @?= ["plan-structure.901.1.blockers-declared"]
    , testCase "an Active sprint needs a Remaining Work block that is not None." $ do
        issueKeys (issuesFor Active (docFor Active) {docRemaining = Nothing})
          @?= ["plan-structure.901.1.remaining-work-missing"]
        issueKeys (issuesFor Active (docFor Active) {docRemaining = Just ["None."]})
          @?= ["plan-structure.901.1.remaining-work-missing"]
    , testCase "a Blocked-by edge must point at a strictly lower sprint" $ do
        issueKeys
          (issuesFor Blocked baseDoc {docBlockedBy = Just "**Blocked by**: Sprint `900.1`, Sprint `902.1`"})
          @?= ["plan-structure.901.1.backward-edge"]
        issueKeys
          (issuesFor Blocked baseDoc {docBlockedBy = Just "**Blocked by**: Sprint `900.1`, Sprint `901.1`"})
          @?= ["plan-structure.901.1.backward-edge"]
    , testCase "a Blocked-by line may not name a sprint the catalogue does not list as upstream" $ do
        issueKeys
          (issuesFor Blocked baseDoc {docBlockedBy = Just "**Blocked by**: Sprint `900.1`, Sprint `899.1`"})
          @?= ["plan-structure.901.1.undeclared-edge"]
        -- An Active sprint may carry a Blocked-by line, and the same rule applies.
        issueKeys
          (issuesFor Active (docFor Active) {docBlockedBy = Just "**Blocked by**: Sprint `899.1`"})
          @?= ["plan-structure.901.1.undeclared-edge"]
        -- Only sprint ids are edges: a version number in prose is not one.
        issueKeys
          (issuesFor Blocked baseDoc {docBlockedBy = Just "**Blocked by**: Sprint `900.1` and GHC 9.12.4"})
          @?= []
        -- A backward edge is reported once, not also as undeclared.
        issueKeys
          (issuesFor Blocked baseDoc {docBlockedBy = Just "**Blocked by**: Sprint `900.1`, Sprint `902.1`"})
          @?= ["plan-structure.901.1.backward-edge"]
        -- A Done sprint that declares any blocker is reported once, as declaring one.
        case reportProjections (project [legacyOf 901] Evidence.emptyEvidenceIndex) of
          [legacy] ->
            issueKeys
              ( PlanDoc.planDocumentIssues
                  [legacy]
                  (renderDoc (docFor Done) {docBlockedBy = Just "**Blocked by**: Sprint `899.1`"})
              )
              @?= ["plan-structure.901.1.blockers-declared"]
          other -> assertFailure ("expected one projection, got " <> show other)
    , testCase "a sprint needs a concrete validation gate and never both accelerators" $ do
        issueKeys (issuesFor Blocked baseDoc {docValidation = []})
          @?= ["plan-structure.901.1.validation-gate"]
        issueKeys (issuesFor Blocked baseDoc {docValidation = ["Run the checks."]})
          @?= ["plan-structure.901.1.validation-gate"]
        issueKeys
          ( issuesFor
              Blocked
              baseDoc
                { docValidation =
                    [ "./bootstrap/linux-cuda.sh test"
                    , "./bootstrap/apple-silicon.sh test"
                    ]
                }
          )
          @?= ["plan-structure.901.1.dual-accelerator"]
    , testCase "validation lines name the gate and substrate they run" $ do
        PlanDoc.validationGatesNamed "docker compose run --rm jitml jitml test jitml-unit --linux-cpu"
          @?= [(JitmlUnit, LinuxCPU)]
        PlanDoc.validationGatesNamed
          "docker compose run --rm jitml-cuda jitml test jitml-backends --linux-cuda"
          @?= [(JitmlBackends, LinuxCUDA)]
        PlanDoc.validationGatesNamed "jitml test jitml-e2e --apple-silicon --linux-cpu"
          @?= [(JitmlE2e, AppleSilicon), (JitmlE2e, LinuxCPU)]
        -- Nothing is named when the stanza is `all`, no substrate is selected, or the
        -- line runs no gate, so the rule that reads this can be missed but never tripped.
        PlanDoc.validationGatesNamed "docker compose run --rm jitml jitml test all --linux-cpu" @?= []
        PlanDoc.validationGatesNamed "jitml test jitml-unit" @?= []
        PlanDoc.validationGatesNamed "docker compose run --rm jitml jitml docs check" @?= []
        PlanDoc.validationGatesNamed "./bootstrap/linux-cpu.sh test" @?= []
    , testCase "the Validation block's gates are the sprint's gate-transcript obligations" $ do
        -- The baseline document runs jitml-unit on linux-cpu, which the sprint owns.
        issueKeys (issuesFor Blocked baseDoc) @?= []
        -- A gate the sprint does not own is reported with the gate and substrate named.
        case issuesFor
          Blocked
          baseDoc {docValidation = ["docker compose run --rm jitml jitml test jitml-integration --linux-cpu"]} of
          [issue] -> do
            PlanDoc.issueKey issue @?= "plan-structure.901.1.validation-obligation"
            assertBool
              "the issue names the gate and the substrate"
              ("jitml-integration on linux-cpu" `Text.isInfixOf` PlanDoc.issueMessage issue)
          other -> assertFailure ("expected one issue, got " <> show other)
        -- The same gate on another substrate is another obligation.
        issueKeys
          ( issuesFor
              Blocked
              baseDoc {docValidation = ["docker compose run --rm jitml-cuda jitml test jitml-unit --linux-cuda"]}
          )
          @?= ["plan-structure.901.1.validation-obligation"]
        -- A standing gate satisfies the document just as a transcript does.
        case reportProjections
          ( project
              [evidencedOf 901 Started [] (StandingGate JitmlUnit LinuxCPU :| [])]
              Evidence.emptyEvidenceIndex
          ) of
          [standing] -> issueKeys (PlanDoc.planDocumentIssues [standing] (renderDoc (docFor Active))) @?= []
          other -> assertFailure ("expected one projection, got " <> show other)
        -- A legacy sprint owes no transcript, so its document is not held to one.
        case reportProjections (project [legacyOf 901] Evidence.emptyEvidenceIndex) of
          [legacy] ->
            issueKeys
              ( PlanDoc.planDocumentIssues
                  [legacy]
                  ( renderDoc
                      (docFor Done)
                        { docValidation = ["docker compose run --rm jitml jitml test jitml-integration --linux-cpu"]
                        }
                  )
              )
              @?= []
          other -> assertFailure ("expected one projection, got " <> show other)
    , testCase "the heading and Phase State must agree with the Status line" $ do
        issueKeys (issuesFor Blocked baseDoc {docHeading = "Active"})
          @?= ["plan-structure.901.1.heading-status"]
        issueKeys (issuesFor Blocked baseDoc {docPhaseState = "Done"})
          @?= ["plan-structure.901.1.phase-state"]
    , testCase "an unrecognised or missing Status line is reported" $ do
        issueKeys (issuesFor Blocked baseDoc {docStatus = "Authoritative source"})
          @?= ["plan-structure.901.1.status-line"]
        let withoutStatus =
              Text.unlines
                (filter (not . ("**Status**: Blocked" `Text.isPrefixOf`)) (Text.lines (renderDoc baseDoc)))
        issueKeys (PlanDoc.planDocumentIssues [snd (scenarioFor Blocked)] withoutStatus)
          @?= ["plan-structure.901.1.status-line"]
    , testCase "a sprint the document lacks and a block the catalogue lacks are both reported" $ do
        issueKeys (PlanDoc.planDocumentIssues [snd (scenarioFor Blocked)] "# nothing here\n")
          @?= ["plan-structure.901.1.sprint-missing"]
        issueKeys (PlanDoc.planDocumentIssues [] (renderDoc baseDoc))
          @?= ["plan-structure.901.1.sprint-unregistered"]
    , testCase "a legacy sprint must cite a closure section its block contains" $ do
        let report = project [legacyOf 901] Evidence.emptyEvidenceIndex
            done = docFor Done
        case reportProjections report of
          [projection] -> do
            issueKeys (PlanDoc.planDocumentIssues [projection] (renderDoc done)) @?= []
            issueKeys (PlanDoc.planDocumentIssues [projection] (renderDoc done {docSections = []}))
              @?= ["plan-structure.901.1.legacy-citation"]
          other -> assertFailure ("expected one projection, got " <> show other)
    , testCase "sprint block parsing matches the historical test-local parser" $ do
        let content = renderDoc (docFor Active)
        PlanDoc.parsePlanSprintStatuses "doc.md" content @?= Right [("901.1", Active)]
        PlanDoc.parsePlanSprintStatuses "doc.md" (renderDoc baseDoc {docStatus = "Half done"})
          @?= Left "doc.md: unknown sprint status Half done for 901.1"
        PlanDoc.parseSprintHeader "## Sprint 23.2: Name [Done]" @?= Just "23.2"
        PlanDoc.parseSprintHeader "## Sprints" @?= Nothing
        PlanDoc.extractDottedNumbers "Sprint `278.1` and 9.12.4 and Phase 3" @?= ["278.1", "9.12.4"]
        PlanDoc.compareDottedId "9.1" "10.1" @?= LT
        PlanDoc.compareDottedId "23.2" "23.2" @?= EQ
        PlanDoc.parsePhaseStateStatus (renderDoc (docFor Planned)) @?= Just Planned
        PlanDoc.parsePhaseStateStatus "# no phase state here\n" @?= Nothing
    ]

-- ---------------------------------------------------------------------------
-- The catalogue and its frozen legacy class
-- ---------------------------------------------------------------------------

-- | The shrink-only legacy-attested class, written independently of the
-- catalogue. Reopening the behavioral detector removes Phase 279 from both.
frozenLegacyLiteral :: [Text]
frozenLegacyLiteral =
  [ tshow phase <> ".1"
  | phase <- [220 .. 289 :: Int]
  , phase `notElem` [278, 279, 280, 281, 282, 285, 288, 289]
  ]

-- | What every evidenced sprint owes as this phase froze it: the declared work
-- state, the upstream sprints, and the obligations.
pinnedEvidencedSprints :: [(Text, WorkState, [Text], [Obligation])]
pinnedEvidencedSprints =
  [
    ( "278.1"
    , Started
    , []
    ,
      [ LaneJournal LinuxCPU
      , LaneJournal AppleSilicon
      , GateTranscript JitmlNegativeControls LinuxCPU
      , GateTranscript JitmlBackends LinuxCPU
      , GateTranscript JitmlBackends AppleSilicon
      , GateTranscript JitmlDaemonLifecycle LinuxCPU
      , Phase278Prerequisite AppleExecutionContext
      , Phase278Prerequisite SupervisedCriterionContext
      , Phase278Prerequisite NativeCriterionContext
      , Phase278Prerequisite GenericRlLiveContext
      ]
    )
  ,
    ( "279.1"
    , Started
    , ["278.1"]
    ,
      [ LaneJournal LinuxCUDA
      , GateTranscript JitmlBackends LinuxCUDA
      , GateTranscript JitmlNegativeControls LinuxCPU
      , ExternalContext "Behavioral output-dependence detector and positive/negative validation"
      ]
    )
  ,
    ( "280.1"
    , Started
    , ["279.1"]
    ,
      [ NoPendingControls 280
      , Aggregate
      , GateTranscript JitmlNegativeControls LinuxCPU
      , GateTranscript JitmlUnit LinuxCPU
      , GateTranscript JitmlIntegration LinuxCPU
      ]
    )
  ,
    ( "281.1"
    , Started
    , ["280.1"]
    ,
      [ NoPendingControls 281
      , GateTranscript JitmlNegativeControls LinuxCPU
      , GateTranscript JitmlUnit LinuxCPU
      ]
    )
  ,
    ( "282.1"
    , Started
    , ["281.1"]
    ,
      [ NoPendingControls 282
      , GateTranscript JitmlNegativeControls LinuxCPU
      , GateTranscript JitmlUnit LinuxCPU
      ]
    )
  ,
    ( "285.1"
    , Started
    , ["282.1"]
    ,
      [ GateTranscript JitmlModelConvergence LinuxCPU
      , GateTranscript JitmlNegativeControls LinuxCPU
      , GateTranscript JitmlUnit LinuxCPU
      ]
    )
  ,
    ( "288.1"
    , Started
    , ["285.1"]
    , [GateTranscript JitmlUnit LinuxCPU, GateTranscript JitmlNegativeControls LinuxCPU]
    )
  ,
    ( "289.1"
    , Started
    , ["288.1"]
    ,
      [ GateTranscript JitmlUnit LinuxCPU
      , GateTranscript JitmlNegativeControls LinuxCPU
      , GateTranscript JitmlModelConvergence LinuxCPU
      , GateTranscript JitmlE2e LinuxCPU
      ]
    )
  ]

catalogueTests :: TestTree
catalogueTests =
  testGroup
    "catalogue"
    [ testCase "enumerates product phases 220 through 289, read from the catalogue" $ do
        PhaseStatus.historicalPhaseNumbers @?= [220 .. 289]
        PhaseStatus.historicalPhaseRange @?= (220, 289)
        PhaseStatus.validateHistoricalStatusCatalogue @?= []
    , testCase "the legacy-attested class is frozen: 62 sprints after the behavioral-detector reopening" $ do
        PhaseStatus.frozenLegacyAttested @?= frozenLegacyLiteral
        length frozenLegacyLiteral @?= 62
        legacyIds @?= frozenLegacyLiteral
    , testCase "the legacy class can shrink but never grow" $ do
        -- A legacy entry outside the frozen set is a catalogue problem.
        PhaseStatus.unfrozenLegacyProblems ["901.1"] [legacyOf 901, legacyOf 902]
          @?= ["legacy attestation is frozen and shrink-only: 902.1 is not in the frozen set"]
        -- Removing an entry from the class (re-proving it) is not.
        PhaseStatus.unfrozenLegacyProblems ["901.1", "902.1"] [legacyOf 901] @?= []
        assertBool
          "every legacy sprint of the real catalogue is in the test-side frozen literal"
          (all (`elem` frozenLegacyLiteral) legacyIds)
    , testCase "a phase dropped from the first product phase's run is reported, not a smaller registry" $ do
        let registry = PhaseStatus.historicalPhaseStatuses (PhaseStatus.projectHistoricalStatus todayIndex)
        PhaseStatus.firstHistoricalPhase @?= 220
        PhaseStatus.validateHistoricalPhaseStatuses (withoutFirst registry)
          @?= ["missing product phase: 220"]
        PhaseStatus.validateHistoricalPhaseStatuses (take 5 registry <> drop 6 registry)
          @?= ["missing product phase: 225"]
    , testCase "a plan document the catalogue does not list is a drift, from the first product phase on" $ do
        PlanDoc.phaseDocumentNumber "phase-278-external-bars.md" @?= Just 278
        PlanDoc.phaseDocumentNumber "phase-10-prerequisite-registry.md" @?= Just 10
        PlanDoc.phaseDocumentNumber "README.md" @?= Nothing
        PlanDoc.phaseDocumentNumber "phase-x-name.md" @?= Nothing
        PlanDoc.phaseDocumentNumber "phase-278.md" @?= Nothing
        PlanDoc.phaseDocumentNumber "phase-278-name.txt" @?= Nothing
        -- A phase dropped from the end of the catalogue leaves its document behind.
        fmap
          (Bifunctor.second PlanDoc.issueKey)
          ( PlanDoc.unregisteredPhaseDocuments
              220
              [220 .. 288]
              ["phase-289-evidence-typed-report-measurements.md", "phase-288-x.md"]
          )
          @?= [("phase-289-evidence-typed-report-measurements.md", "status-catalogue.unregistered-phase-289")]
        -- Documents below the first product phase, and files that are not phase documents, are not held to it.
        PlanDoc.unregisteredPhaseDocuments
          220
          [220]
          ["phase-219-old.md", "phase-10-x.md", "README.md", "00-overview.md"]
          @?= []
        case DocsCheck.phaseCoverageDrifts ["phase-999-new.md"] of
          [drift] -> do
            DocsCheck.driftPath drift @?= "DEVELOPMENT_PLAN/phase-999-new.md"
            DocsCheck.driftKey drift @?= "status-catalogue.unregistered-phase-999"
            assertBool
              "the remedy points at the catalogue"
              ("src/JitML/Product/PhaseStatus.hs" `Text.isInfixOf` DocsCheck.docsDriftRemedy drift)
          other -> assertFailure ("expected one drift, got " <> show other)
    , testCase
        "the phase documents on disk are exactly the catalogue's phases from the first product phase"
        $ do
          names <- sort <$> listDirectory "DEVELOPMENT_PLAN"
          DocsCheck.phaseCoverageDrifts names @?= []
          let (firstHistorical, lastHistorical) = PhaseStatus.historicalPhaseRange
          sort
            [ number
            | Just number <- fmap PlanDoc.phaseDocumentNumber names
            , number >= firstHistorical
            , number <= lastHistorical
            ]
            @?= sort PhaseStatus.historicalPhaseNumbers
          sort
            [ name
            | name <- names
            , Just number <- [PlanDoc.phaseDocumentNumber name]
            , number > lastHistorical
            ]
            @?= sort [path | (_, path, _) <- PhaseStatus.currentPhaseOwners]
    , testCase "every evidenced sprint owns a machine-observable obligation" $
        forM_ evidencedEntries $ \(sprint, _, obligations) ->
          assertBool
            (Text.unpack sprint <> " has only external obligations, so it could never be Done")
            (not (all isExternalObligation (NonEmpty.toList obligations)))
    , testCase "the open sprints are exactly 278, 279, 280, 281, 282, 285, 288, and 289" $
        fmap (\(sprint, _, _) -> sprint) evidencedEntries
          @?= ["278.1", "279.1", "280.1", "281.1", "282.1", "285.1", "288.1", "289.1"]
    , testCase "every pending production control is owned by a sprint that carries its obligation" $ do
        let covered =
              [ phase
              | (_, _, obligations) <- evidencedEntries
              , NoPendingControls phase <- NonEmpty.toList obligations
              ]
        forM_ pendingProductionControls $ \entry ->
          assertBool
            ("no sprint owns the pending control: " <> Text.unpack entry)
            (maybe False (`elem` covered) (Evidence.pendingControlOwner entry))
    , testCase
        "each evidenced sprint owes exactly what is pinned here, and the standing obligations are these"
        $ do
          -- Written independently of the catalogue, like the frozen legacy literal, so
          -- changing what a sprint owes (dropping a lane journal, the aggregate, an
          -- external prerequisite, or a standing gate) needs a matching edit here.
          [ (sprint, work, upstream, sort (NonEmpty.toList obligations))
            | (sprint, work, upstream, obligations) <- evidencedSprintEntries
            ]
            @?= [ (sprint, work, upstream, sort obligations)
                | (sprint, work, upstream, obligations) <- pinnedEvidencedSprints
                ]
          PhaseStatus.productStandingObligations
            @?= [ StandingGate JitmlUnit LinuxCPU
                , StandingGate JitmlNegativeControls LinuxCPU
                , StandingGate JitmlModelConvergence LinuxCPU
                , LedgerClear
                ]
    , testCase "the catalogue's upstream edges are the phase documents' Blocked by edges" $
        forM_ evidencedEntries $ \(sprint, upstream, _) ->
          upstream
            @?= case sprint of
              "279.1" -> ["278.1"]
              "280.1" -> ["279.1"]
              "281.1" -> ["280.1"]
              "282.1" -> ["281.1"]
              "285.1" -> ["282.1"]
              "288.1" -> ["285.1"]
              "289.1" -> ["288.1"]
              _ -> []
    , testGroup
        "structural validation rejects malformed catalogues"
        [ testCase "duplicate phases and sprint ids" $
            Evidence.validateCatalogue [legacyOf 901, legacyOf 901]
              @?= [ "duplicate product phase: 901"
                  , "duplicate sprint id: 901.1"
                  ]
        , testCase "an upstream edge to itself, an unknown sprint, or a higher sprint" $
            Evidence.validateCatalogue
              [ evidencedOf 901 NotStarted ["901.1"] (Aggregate :| [])
              , evidencedOf 902 NotStarted ["999.1"] (Aggregate :| [])
              , evidencedOf 903 NotStarted ["904.1"] (Aggregate :| [])
              , legacyOf 904
              ]
              @?= [ "901.1 depends on itself"
                  , "902.1 depends on unknown sprint 999.1"
                  , "903.1 declares a backward Blocked-by edge to higher-numbered 904.1"
                  ]
        , testCase "a sprint id must belong to its phase" $
            Evidence.validateCatalogue
              [ (legacyOf 901)
                  { entrySprints =
                      [ SprintEntry
                          { entrySprintId = "902.1"
                          , entrySprintTitle = "Wrong phase"
                          , entryClosure = Evidence.legacyAttested "Closure Evidence"
                          }
                      ]
                  }
              ]
              @?= ["sprint 902.1 is listed under phase 901"]
        , testCase "a phase with no sprints" $
            Evidence.validateCatalogue [(legacyOf 901) {entrySprints = []}]
              @?= ["phase 901 has no sprints"]
        , testCase "an upstream edge written as an obligation, and a blank legacy citation" $
            Evidence.validateCatalogue
              [ evidencedOf 901 NotStarted [] (UpstreamSprint "900.1" :| [])
              , phaseOf 902 (Evidence.legacyAttested " ")
              ]
              @?= [ "901.1 declares an upstream edge as an obligation"
                  , "legacy sprint 902.1 cites no closure section"
                  ]
        ]
    ]
 where
  legacyIds =
    [ entrySprintId entry
    | phase <- PhaseStatus.historicalStatusCatalogue
    , entry <- entrySprints phase
    , Evidence.isLegacyClosure (entryClosure entry)
    ]
  evidencedEntries =
    [ (entrySprintId entry, upstream, obligations)
    | phase <- PhaseStatus.historicalStatusCatalogue
    , entry <- entrySprints phase
    , Evidence.Evidenced _ upstream obligations <- [entryClosure entry]
    ]
  evidencedSprintEntries =
    [ (entrySprintId entry, work, upstream, obligations)
    | phase <- PhaseStatus.historicalStatusCatalogue
    , entry <- entrySprints phase
    , Evidence.Evidenced work upstream obligations <- [entryClosure entry]
    ]
  isExternalObligation (ExternalContext _) = True
  isExternalObligation _ = False
  withoutFirst (_ : rest) = rest
  withoutFirst [] = []

-- ---------------------------------------------------------------------------
-- The loader maps production reader errors to Unmet by constructor
-- ---------------------------------------------------------------------------

-- | Which family of reason a mapped error must produce. Written as a total case
-- with no wildcard, so adding a reader constructor breaks this test until it is
-- classified, exactly as it breaks the production mapping.
data Kind = KMissing | KStale | KMismatched | KIncomplete
  deriving stock (Eq, Show)

kindOf :: Unmet -> Kind
kindOf unmet =
  case unmet of
    Missing _ -> KMissing
    Stale {} -> KStale
    Mismatched _ -> KMismatched
    FailedRun _ -> KMismatched
    Incomplete _ -> KIncomplete
    AwaitsSprint _ -> KIncomplete
    External _ -> KIncomplete

expectedLaneKind :: Lane.ProductLaneJournalError -> Kind
expectedLaneKind err =
  case err of
    Lane.ProductLaneJournalSourceRejected _ -> KMismatched
    Lane.ProductLaneJournalContractStale {} -> KStale
    Lane.ProductLaneJournalWireStale _ _ -> KStale
    Lane.ProductLaneJournalMalformed _ -> KMismatched
    Lane.ProductLaneJournalNonCanonical -> KMismatched
    Lane.ProductLaneJournalDigestMismatch _ _ -> KMismatched
    Lane.ProductLaneJournalIOFailure _ _ -> KMissing

laneErrors :: [Lane.ProductLaneJournalError]
laneErrors =
  [ Lane.ProductLaneJournalSourceRejected "row: plan_id differs from the current projection"
  , Lane.ProductLaneJournalContractStale "PPO/key-door-grid" (digestOf '1') (digestOf '2')
  , Lane.ProductLaneJournalWireStale 2 1
  , Lane.ProductLaneJournalMalformed "unexpected end of input"
  , Lane.ProductLaneJournalNonCanonical
  , Lane.ProductLaneJournalDigestMismatch (digestOf '1') (digestOf '2')
  , Lane.ProductLaneJournalIOFailure "journal.json" "does not exist"
  ]

expectedAggregateKinds :: ProductAggregationError -> [Kind]
expectedAggregateKinds err =
  case err of
    ProductAggregationLaneCoverage _ -> [KIncomplete]
    ProductAggregationUnregisteredInput _ -> [KMismatched]
    ProductAggregationProjectionRejected _ _ -> [KMismatched]
    ProductAggregationLaneRejected _ errors -> fmap expectedLaneKind (NonEmpty.toList errors)
    ProductAggregationMissingRow _ _ -> [KIncomplete]
    ProductAggregationIOFailure _ _ -> [KMissing]
    ProductAggregationReportDrift _ -> [KMismatched]
    ProductAggregationRegisteredLaneRejected _ failure -> expectedRegisteredKinds failure

-- Keep every historical title unchanged; the longer new wrapper constructor
-- would otherwise truncate all nine new nested failures to the same title.
aggregateErrorCaseName :: ProductAggregationError -> String
aggregateErrorCaseName err =
  case err of
    ProductAggregationRegisteredLaneRejected _ failure -> "registered " <> take 160 (show failure)
    _ -> take 50 (show err)

expectedRegisteredKinds :: Registered.RegisteredLaneError -> [Kind]
expectedRegisteredKinds failure =
  case failure of
    Registered.RegisteredLaneSelectionRejected selection ->
      [ case selection of
          Registration.LaneRegistrationMissing _ -> KMissing
          Registration.LaneRegistrationReadFailure _ _ -> KMismatched
          Registration.LaneRegistrationRejected _ _ -> KMismatched
          Registration.LaneRegistrationFileMismatch {} -> KStale
          Registration.LaneRegistrationLaneMismatch _ _ -> KMismatched
      ]
    Registered.RegisteredLaneProjectionRejected _ -> [KMismatched]
    Registered.RegisteredLaneContractsStale _ _ -> [KStale]
    Registered.RegisteredLaneBindingRejected _ -> [KMismatched]
    Registered.RegisteredLaneJournalRejected errors -> fmap expectedLaneKind (NonEmpty.toList errors)

aggregateErrors :: [ProductAggregationError]
aggregateErrors =
  [ ProductAggregationLaneCoverage [(LinuxCPU, 0), (LinuxCUDA, 1), (AppleSilicon, 2)]
  , ProductAggregationUnregisteredInput AppleSilicon
  , ProductAggregationProjectionRejected LinuxCPU (EmptyProductProjectionBatch :| [])
  , ProductAggregationLaneRejected LinuxCPU (NonEmpty.fromList laneErrors)
  , ProductAggregationMissingRow LinuxCUDA "PPO/cartpole"
  , ProductAggregationIOFailure "product-aggregate.json" "does not exist"
  , ProductAggregationReportDrift "product-aggregate.json"
  ]
    <> [ ProductAggregationRegisteredLaneRejected LinuxCPU failure
       | failure <-
           [ Registered.RegisteredLaneSelectionRejected (Registration.LaneRegistrationMissing "selected.json")
           , Registered.RegisteredLaneSelectionRejected
               (Registration.LaneRegistrationReadFailure "selected.json" "unreadable selection")
           , Registered.RegisteredLaneSelectionRejected
               ( Registration.LaneRegistrationRejected
                   "selected.json"
                   (RegistrationData.LaneRegistrationDataError "malformed selection")
               )
           , Registered.RegisteredLaneSelectionRejected
               (Registration.LaneRegistrationFileMismatch "snapshot.json" (digestOf '1') (digestOf '2') 1 2)
           , Registered.RegisteredLaneSelectionRejected
               (Registration.LaneRegistrationLaneMismatch LinuxCPU AppleSilicon)
           , Registered.RegisteredLaneProjectionRejected (EmptyProductProjectionBatch :| [])
           , Registered.RegisteredLaneContractsStale (digestOf '1') (digestOf '2')
           , Registered.RegisteredLaneBindingRejected "substituted original review identity"
           , Registered.RegisteredLaneJournalRejected (NonEmpty.fromList laneErrors)
           ]
       ]

pinFixtures :: [ProductLaneInput]
pinFixtures =
  [ ProductLaneInput LinuxCPU "cpu.json" (digestOf '1')
  , ProductLaneInput LinuxCUDA "cuda.json" (digestOf '2')
  , ProductLaneInput AppleSilicon "apple.json" (digestOf '3')
  ]

-- | A retained aggregate that embeds exactly the fixture pins.
currentAggregate :: ByteString
currentAggregate =
  aggregateWithSources
    [("linux-cpu", digestOf '1'), ("linux-cuda", digestOf '2'), ("apple-silicon", digestOf '3')]

-- | What the reader would recompute when the retained file has gone out of date:
-- the same pins, other bytes.
recomputedAggregate :: ByteString
recomputedAggregate = currentAggregate <> " "

-- | A retained aggregate embedding a pin that is not the fixture pin for its lane.
staleAggregate :: ByteString
staleAggregate =
  aggregateWithSources
    [("linux-cpu", digestOf '1'), ("linux-cuda", digestOf '9'), ("apple-silicon", digestOf '3')]

aggregateWithSources :: [(Text, Text)] -> ByteString
aggregateWithSources sources =
  LazyByteString.toStrict . encode $
    Object
      ( KeyMap.fromList
          [
            ( Key.fromText "sources"
            , Array
                ( Vector.fromList
                    [ Object
                        ( KeyMap.fromList
                            [ (Key.fromText "substrate", String substrate)
                            , (Key.fromText "sha256", String sha)
                            ]
                        )
                    | (substrate, sha) <- sources
                    ]
                )
            )
          ]
      )

loaderMappingTests :: TestTree
loaderMappingTests =
  testGroup
    "loader"
    [ testGroup
        "lane journal reader errors map by constructor"
        ( [ testCase (take 40 (show err)) $
              kindOf (Loader.laneErrorUnmet "linux-cpu" err) @?= expectedLaneKind err
          | err <- laneErrors
          ]
            <> [ testCase "the typed contract-stale error becomes Stale carrying expected and actual" $
                   Loader.laneErrorUnmet
                     "linux-cpu"
                     (Lane.ProductLaneJournalContractStale "TRPO/cartpole" (digestOf '1') (digestOf '2'))
                     @?= Stale "linux-cpu TRPO/cartpole contract_sha256" (digestOf '1') (digestOf '2')
               , testCase "a pin that differs from the retained bytes is Mismatched, naming both digests" $
                   case Loader.laneErrorUnmet
                     "linux-cpu"
                     (Lane.ProductLaneJournalDigestMismatch (digestOf '1') (digestOf '2')) of
                     Mismatched detail ->
                       assertBool
                         "both digests appear"
                         (digestOf '1' `Text.isInfixOf` detail && digestOf '2' `Text.isInfixOf` detail)
                     other -> assertFailure ("expected Mismatched, got " <> show other)
               , testCase "an unreadable journal is Missing, naming the file" $
                   Loader.laneErrorUnmet "linux-cpu" (Lane.ProductLaneJournalIOFailure "j.json" "no such file")
                     @?= Missing "j.json"
               ]
        )
    , testGroup
        "aggregate reader errors map by constructor"
        [ testCase (aggregateErrorCaseName err) $
            fmap kindOf (Loader.aggregateErrorUnmet err) @?= expectedAggregateKinds err
        | err <- aggregateErrors
        ]
    , testGroup
        "a retained aggregate is compared with the current pins"
        [ testCase "matching pins are not stale" $
            Loader.aggregatePinDrift
              pinFixtures
              ( aggregateWithSources
                  [("linux-cpu", digestOf '1'), ("linux-cuda", digestOf '2'), ("apple-silicon", digestOf '3')]
              )
              @?= []
        , testCase "an embedded pin that is not the current pin is Stale, current pin expected" $
            Loader.aggregatePinDrift
              pinFixtures
              ( aggregateWithSources
                  [("linux-cpu", digestOf '1'), ("linux-cuda", digestOf '9'), ("apple-silicon", digestOf '3')]
              )
              @?= [Stale "linux-cuda journal pin embedded in the retained aggregate" (digestOf '2') (digestOf '9')]
        , testCase "a lane with no registered pin is Mismatched" $
            fmap kindOf (Loader.aggregatePinDrift pinFixtures (aggregateWithSources [("tpu", digestOf '1')]))
              @?= [KMismatched]
        , testCase "unreadable, sourceless, and malformed aggregates are Mismatched" $ do
            fmap kindOf (Loader.aggregatePinDrift pinFixtures "not json") @?= [KMismatched]
            fmap kindOf (Loader.aggregatePinDrift pinFixtures "{}") @?= [KMismatched]
            fmap kindOf (Loader.aggregatePinDrift pinFixtures "[]") @?= [KMismatched]
            fmap kindOf (Loader.aggregatePinDrift pinFixtures "{\"sources\":[1]}") @?= [KMismatched]
        , testCase "the judgement reports both the reader's errors and the embedded pin drift" $
            case Loader.judgeAggregate
              "product-aggregate.json"
              pinFixtures
              ( Left
                  ( ProductAggregationLaneRejected
                      LinuxCPU
                      (Lane.ProductLaneJournalContractStale "PPO/cartpole" (digestOf '1') (digestOf '2') :| [])
                      :| []
                  )
              )
              ( Right
                  ( aggregateWithSources
                      [("linux-cpu", digestOf '1'), ("linux-cuda", digestOf '9'), ("apple-silicon", digestOf '3')]
                  )
              ) of
              Unproven reasons ->
                fmap kindOf (NonEmpty.toList reasons) @?= [KStale, KStale]
              Proven _ -> assertFailure "a stale aggregate was proven"
        , testCase "a missing retained aggregate is Missing" $
            case Loader.judgeAggregate
              "product-aggregate.json"
              pinFixtures
              (Left (ProductAggregationIOFailure "cpu.json" "gone" :| []))
              (Left "does not exist") of
              Unproven reasons ->
                NonEmpty.toList reasons
                  @?= [Missing "product-aggregate.json", Missing "cpu.json"]
              Proven _ -> assertFailure "a missing aggregate was proven"
        , testGroup
            "the success path"
            [ testCase "a retained aggregate that embeds the current pins and equals the recomputation is Proven" $
                case Loader.judgeAggregate
                  "product-aggregate.json"
                  pinFixtures
                  (Right currentAggregate)
                  (Right currentAggregate) of
                  Proven (evidence :| []) -> do
                    evidenceSubject evidence @?= "product-aggregate.json"
                    evidenceDigest evidence @?= Just (Record.sha256Hex currentAggregate)
                  other -> assertFailure ("expected one proof, got " <> show other)
            , testCase "a retained aggregate that differs from the recomputation is Stale, naming both digests" $
                Loader.judgeAggregate
                  "product-aggregate.json"
                  pinFixtures
                  (Right recomputedAggregate)
                  (Right currentAggregate)
                  @?= unproven
                    ( Stale
                        "retained product aggregate"
                        (Record.sha256Hex recomputedAggregate)
                        (Record.sha256Hex currentAggregate)
                    )
            , testCase "a retained aggregate that cannot be read is Missing even when the lanes recompute" $
                Loader.judgeAggregate
                  "product-aggregate.json"
                  pinFixtures
                  (Right currentAggregate)
                  (Left "does not exist")
                  @?= unproven (Missing "product-aggregate.json")
            , testCase "the recomputation matching is not enough while the embedded pins are stale" $
                Loader.judgeAggregate
                  "product-aggregate.json"
                  pinFixtures
                  (Right staleAggregate)
                  (Right staleAggregate)
                  @?= unproven
                    ( Stale
                        "linux-cuda journal pin embedded in the retained aggregate"
                        (digestOf '2')
                        (digestOf '9')
                    )
            ]
        ]
    , testGroup
        "gate transcripts"
        [ testCase "an absent file is Missing, naming the path" $
            transcriptJudgement
              (Loader.judgeTranscriptFile JitmlUnit LinuxCPU "v/unit.json" Loader.TranscriptAbsent)
              @?= unproven (Missing "v/unit.json")
        , testCase "an unreadable file is Missing and says why" $
            case transcriptJudgement
              ( Loader.judgeTranscriptFile
                  JitmlUnit
                  LinuxCPU
                  "v/unit.json"
                  (Loader.TranscriptUnreadable "permission denied")
              ) of
              Unproven (Missing detail :| []) ->
                assertBool "the reason is retained" ("permission denied" `Text.isInfixOf` detail)
              other -> assertFailure ("expected Missing, got " <> show other)
        , testGroup
            "a rejected record is Mismatched with its typed reason"
            [ testCase (take 40 (show err)) $
                case transcriptJudgement
                  (Loader.judgeTranscriptFile JitmlUnit LinuxCPU "v/unit.json" (Loader.TranscriptRejected err)) of
                  Unproven (Mismatched detail :| []) ->
                    assertBool
                      "the record error is retained"
                      (Record.renderValidationRecordError err `Text.isInfixOf` detail)
                  other -> assertFailure ("expected Mismatched, got " <> show other)
            | err <-
                [RecordMalformed "x", RecordNonCanonical, RecordUnsupported "version 2", RecordInconsistent "y"]
            ]
        , testCase "a passing standing record is Proven with the file digest as its pointer" $
            transcriptJudgement (judgedAdmitted JitmlUnit LinuxCPU goodRecord)
              @?= Proven
                ( EvidenceRef
                    { evidenceSubject = "DEVELOPMENT_PLAN/attestations/validation/fixture.json"
                    , evidenceDigest = Just (digestOf 'd')
                    }
                    :| []
                )
        , testCase "the record's source stamp is carried for freshness" $
            transcriptSource (judgedAdmitted JitmlUnit LinuxCPU goodRecord) @?= Just fixtureStamp
        , testCase "a record filed under the wrong gate or substrate is Mismatched on each count" $ do
            let wrongGate = judgedAdmitted JitmlIntegration LinuxCPU goodRecord
                wrongLane = judgedAdmitted JitmlUnit LinuxCUDA goodRecord
            assertBool "gate" (any isMismatchedGate (reasonsOfJudgement wrongGate))
            assertBool "substrate" (any isMismatchedSubstrate (reasonsOfJudgement wrongLane))
        , testCase "a failed record retains its failure as FailedRun and never proves" $
            case transcriptJudgement
              ( judgedAdmitted
                  JitmlUnit
                  LinuxCPU
                  ( mkRecord
                      JitmlUnit
                      LinuxCPU
                      (standingCommand JitmlUnit LinuxCPU)
                      fixtureStamp
                      ( EvidenceFailed
                          FailedEvidence
                            { failedExitCode = Nothing
                            , failedStdout = Nothing
                            , failedStderr = Nothing
                            , failedException = Just "cabal: command not found"
                            }
                      )
                  )
              ) of
              Unproven (FailedRun detail :| []) ->
                assertBool "the missing exit status is stated" ("before an exit status" `Text.isInfixOf` detail)
              other -> assertFailure ("expected FailedRun, got " <> show other)
        ]
    , testGroup
        "the standing command is derived from the invocation planner"
        [ testCase "every gate on every substrate accepts its own planned command" $
            forM_ [(gate, lane) | gate <- Record.allValidationGates, lane <- allSubstrates] $ \(gate, lane) -> do
              let planned = Loader.standingCommandTail gate lane
              assertBool ("non-empty tail for " <> show (gate, lane)) (not (Text.null planned))
              assertBool
                ("plain cabal for " <> show (gate, lane))
                (Loader.commandIsStanding gate lane ("cabal " <> planned))
              assertBool
                ("absolute cabal path for " <> show (gate, lane))
                (Loader.commandIsStanding gate lane ("/root/.ghcup/bin/cabal " <> planned))
              assertBool
                ("live nice wrapper for " <> show (gate, lane))
                (Loader.commandIsStanding gate lane ("/usr/bin/nice -n 10 /root/.ghcup/bin/cabal " <> planned))
              assertBool
                ("quoted cabal path for " <> show (gate, lane))
                (Loader.commandIsStanding gate lane ("'/opt/my tools/cabal' " <> planned))
        , testCase "a versioned cabal file name, as a ghcup link resolves to, is the standing executable" $
            forM_ [(gate, lane) | gate <- Record.allValidationGates, lane <- allSubstrates] $ \(gate, lane) -> do
              let planned = Loader.standingCommandTail gate lane
              forM_
                [ "/home/matt/.ghcup/bin/cabal-3.16.1.0 "
                , "cabal-3.16.1.0 "
                , "/usr/bin/nice -n 10 /root/.ghcup/bin/cabal-3.16.1.0 "
                , "'/opt/my tools/cabal-3.16.1.0' "
                , "/opt/cabal-3 "
                ]
                $ \prefix ->
                  assertBool
                    (Text.unpack prefix <> " for " <> show (gate, lane))
                    (Loader.commandIsStanding gate lane (prefix <> planned))
        , testCase "a file name that merely starts with cabal is not cabal"
            $ forM_
              [ "cabal-"
              , "cabal-x"
              , "cabal-3..1"
              , "cabal-3.1."
              , "cabal-.1"
              , "cabal-3.1-beta"
              , "cabal-3.1.0.sh"
              , "cabalx"
              , "xcabal"
              , "my-cabal"
              , "cabal.exe"
              , "cabal_3"
              ]
            $ \name ->
              assertBool
                (name <> " is not the standing executable")
                ( not
                    ( Loader.commandIsStanding
                        JitmlUnit
                        LinuxCPU
                        (Text.pack ("/usr/bin/" <> name <> " test jitml-unit"))
                    )
                )
        , testCase "the cuda lane adds -fcuda and the backends stanza is lane-filtered" $ do
            Loader.standingCommandTail JitmlUnit LinuxCPU @?= "test jitml-unit"
            Loader.standingCommandTail JitmlUnit LinuxCUDA @?= "test -fcuda jitml-unit"
            Loader.standingCommandTail JitmlBackends LinuxCPU
              @?= "test jitml-backends --test-options '-p linux-cpu'"
        , testCase "a focused run, another stanza, another lane, or a foreign prefix is not standing" $ do
            let notStanding = not . Loader.commandIsStanding JitmlUnit LinuxCPU
            assertBool "focused" (notStanding "cabal test jitml-unit --test-options '-p Journal'")
            assertBool "other stanza" (notStanding "cabal test jitml-integration")
            assertBool "other lane" (notStanding "cabal test -fcuda jitml-unit")
            assertBool "foreign executable" (notStanding "make test jitml-unit")
            assertBool "shell prefix" (notStanding "rm -rf x; /usr/bin/cabal test jitml-unit")
            assertBool "no executable" (notStanding "test jitml-unit")
            assertBool "empty" (notStanding "")
        ]
    , testGroup
        "a gate that proves live-only code needs a live transcript"
        [ testCase "only the end-to-end stanza requires a live run" $
            [gate | gate <- Record.allValidationGates, Loader.gateRequiresLiveRun gate] @?= [JitmlE2e]
        , testCase "a live run is recognised by the nice wrapper alone" $ do
            assertBool
              "nice wrapper"
              (Loader.commandRanLive "/usr/bin/nice -n 10 /root/.ghcup/bin/cabal test jitml-e2e")
            assertBool "plain cabal" (not (Loader.commandRanLive "/root/.ghcup/bin/cabal test jitml-e2e"))
            assertBool
              "another priority"
              (not (Loader.commandRanLive "/usr/bin/nice -n 5 cabal test jitml-e2e"))
            assertBool
              "a shell prefix"
              (not (Loader.commandRanLive "echo /usr/bin/nice -n 10 cabal test jitml-e2e"))
            assertBool "empty" (not (Loader.commandRanLive ""))
        , testCase "the wrapper jitml test --live builds is exactly what the loader recognises" $
            forM_ [(gate, lane) | gate <- Record.allValidationGates, lane <- allSubstrates] $ \(gate, lane) ->
              case Report.substrateTestInvocations (Just lane) [Record.renderValidationGate gate] Nothing of
                [args] -> do
                  let plain = renderSubprocess (subprocess "/root/.ghcup/bin/cabal" args)
                      live = renderSubprocess (underNice (subprocess "/root/.ghcup/bin/cabal" args))
                  assertBool ("live run recognised for " <> show (gate, lane)) (Loader.commandRanLive live)
                  assertBool
                    ("live run is standing for " <> show (gate, lane))
                    (Loader.commandIsStanding gate lane live)
                  assertBool ("plain run is not live for " <> show (gate, lane)) (not (Loader.commandRanLive plain))
                  assertBool
                    ("plain run is standing for " <> show (gate, lane))
                    (Loader.commandIsStanding gate lane plain)
                other -> assertFailure ("expected one planned invocation, got " <> show other)
        , testCase "a passing non-live end-to-end record is Incomplete and does not prove the gate" $
            case transcriptJudgement (judgedE2e (standingCommand JitmlE2e LinuxCPU)) of
              Unproven (Incomplete detail :| []) ->
                assertBool "the non-live run is named" ("non-live" `Text.isInfixOf` detail)
              other -> assertFailure ("expected Incomplete, got " <> show other)
        , testCase "a passing live end-to-end record proves the gate" $
            case transcriptJudgement (judgedE2e ("/usr/bin/nice -n 10 " <> standingCommand JitmlE2e LinuxCPU)) of
              Proven _ -> pure ()
              other -> assertFailure ("expected Proven, got " <> show other)
        , testCase "every other gate proves on a passing run, live or not" $
            forM_ [gate | gate <- Record.allValidationGates, gate /= JitmlE2e] $ \gate ->
              forM_
                [standingCommand gate LinuxCPU, "/usr/bin/nice -n 10 " <> standingCommand gate LinuxCPU]
                $ \command ->
                  case transcriptJudgement
                    (judgedAdmitted gate LinuxCPU (mkRecord gate LinuxCPU command fixtureStamp passedEvidence)) of
                    Proven _ -> pure ()
                    other -> assertFailure (show gate <> " did not prove: " <> show other)
        , testCase "a record of another gate filed as the end-to-end transcript gets no liveness complaint" $ do
            let misfiled =
                  judgedAdmitted
                    JitmlE2e
                    LinuxCPU
                    (mkRecord JitmlUnit LinuxCPU (standingCommand JitmlUnit LinuxCPU) fixtureStamp passedEvidence)
            assertBool "the wrong gate is reported" (any isMismatchedGate (reasonsOfJudgement misfiled))
            assertBool
              "no reason claims a non-live end-to-end run"
              (not (any isNonLiveReason (reasonsOfJudgement misfiled)))
        , testCase "a failed or unfinished end-to-end run reports its own reason, not a liveness complaint" $ do
            let judgedWith evidence =
                  transcriptJudgement
                    ( judgedAdmitted
                        JitmlE2e
                        LinuxCPU
                        (mkRecord JitmlE2e LinuxCPU (standingCommand JitmlE2e LinuxCPU) fixtureStamp evidence)
                    )
            case judgedWith
              ( EvidenceFailed
                  FailedEvidence
                    { failedExitCode = Just 1
                    , failedStdout = Just ""
                    , failedStderr = Just ""
                    , failedException = Nothing
                    }
              ) of
              Unproven (FailedRun _ :| []) -> pure ()
              other -> assertFailure ("expected FailedRun alone, got " <> show other)
            case judgedWith (EvidenceNotRun "jitml-integration" "cabal test jitml-integration exited 1") of
              Unproven (Incomplete detail :| []) ->
                assertBool "the blocker is named" ("jitml-integration" `Text.isInfixOf` detail)
              other -> assertFailure ("expected the blocker alone, got " <> show other)
        ]
    , testGroup
        "the committed validation directory"
        [ testCase "exactly the <gate>.<substrate>.json names are expected" $ do
            let all30 = [Record.validationRecordFileName g s | g <- Record.allValidationGates, s <- allSubstrates]
            length all30 @?= 30
            Loader.unexpectedValidationFiles all30 @?= []
            Loader.unexpectedValidationFiles [] @?= []
        , testCase "misnamed files are reported and hidden files are not" $
            Loader.unexpectedValidationFiles
              [ ".gitkeep"
              , "jitml-unit.linux-cpu.json"
              , "jitml-unit.json"
              , "unit.linux-cpu.json"
              , "jitml-unit.linux-cpu.json.bak"
              , "README.md"
              , "jitml-unit.tpu.json"
              ]
              @?= [ "jitml-unit.json"
                  , "unit.linux-cpu.json"
                  , "jitml-unit.linux-cpu.json.bak"
                  , "README.md"
                  , "jitml-unit.tpu.json"
                  ]
        ]
    , testGroup
        "the legacy ledger"
        [ testCase "rows are counted from the Pending Removal table" $
            Loader.ledgerPendingRows (ledger ["| a | b |", "| c | d |"]) @?= Just 2
        , testCase "an empty table has no rows" $
            Loader.ledgerPendingRows (ledger []) @?= Just 0
        , testCase "prose that says None. is an empty ledger" $
            Loader.ledgerPendingRows "## Pending Removal\n\nNone.\n\n## Completed\n" @?= Just 0
        , testCase "an unreadable table is not read as empty" $ do
            Loader.ledgerPendingRows "## Pending Removal\n\nProse only.\n\n## Completed\n" @?= Nothing
            Loader.ledgerPendingRows "## Completed\n" @?= Nothing
            Loader.ledgerPendingRows "## Pending Removal\n\n| Name | Other |\n|---|---|\n| x | y |\n"
              @?= Nothing
        , testCase "the real ledger's Pending Removal table is readable" $ do
            content <- Text.IO.readFile Loader.legacyLedgerPath
            assertBool "the real ledger parses" (isJust (Loader.ledgerPendingRows content))
        , testCase "the judgement is proven only for an empty, readable table" $ do
            case Loader.judgeLedger "ledger.md" (Right (ledger [])) of
              Proven _ -> pure ()
              Unproven reasons -> assertFailure (show reasons)
            case Loader.judgeLedger "ledger.md" (Right (ledger ["| a | b |"])) of
              Unproven (Incomplete detail :| []) -> assertBool "the row count is stated" ("1 row" `Text.isInfixOf` detail)
              other -> assertFailure ("expected Incomplete, got " <> show other)
            fmap kindOf (unprovenReasons (Loader.judgeLedger "ledger.md" (Right "no section")))
              @?= [KMismatched]
            fmap kindOf (unprovenReasons (Loader.judgeLedger "ledger.md" (Left "gone"))) @?= [KMissing]
        ]
    ]
 where
  reasonsOfJudgement evidence =
    case transcriptJudgement evidence of
      Unproven reasons -> NonEmpty.toList reasons
      Proven _ -> []
  isMismatchedGate (Mismatched detail) = "records gate" `Text.isInfixOf` detail
  isMismatchedGate _ = False
  isMismatchedSubstrate (Mismatched detail) = "records substrate" `Text.isInfixOf` detail
  isMismatchedSubstrate _ = False
  isNonLiveReason (Incomplete detail) = "non-live" `Text.isInfixOf` detail
  isNonLiveReason _ = False
  unprovenReasons (Unproven reasons) = NonEmpty.toList reasons
  unprovenReasons (Proven _) = []
  ledger rows =
    Text.unlines
      ( ["## Pending Removal", "", "Prose.", "", "| Item | Location |", "|------|----------|"]
          <> rows
          <> ["", "## Completed", ""]
      )

-- ---------------------------------------------------------------------------
-- The validation record
-- ---------------------------------------------------------------------------

failedRecordFixture :: Record.ValidationRecord
failedRecordFixture =
  mkRecord
    JitmlUnit
    LinuxCPU
    "cabal test jitml-unit"
    fixtureStamp
    ( EvidenceFailed
        FailedEvidence
          { failedExitCode = Just 1
          , failedStdout = Just "All 5 tests\n  case: FAIL\n  caf\233 \8212 unicode\n"
          , failedStderr = Just ""
          , failedException = Nothing
          }
    )

attemptFailureFixture :: Record.ValidationRecord
attemptFailureFixture =
  mkRecord
    JitmlBackends
    LinuxCUDA
    "cabal test -fcuda jitml-backends"
    fixtureStamp
    ( EvidenceFailed
        FailedEvidence
          { failedExitCode = Nothing
          , failedStdout = Nothing
          , failedStderr = Just "partial"
          , failedException = Just "cabal: could not start"
          }
    )

notRunFixture :: Record.ValidationRecord
notRunFixture =
  mkRecord
    JitmlE2e
    AppleSilicon
    "cabal test jitml-e2e"
    fixtureStamp
    (EvidenceNotRun "jitml-integration" "cabal test jitml-integration exited 1")

recordFixtures :: [(String, Record.ValidationRecord)]
recordFixtures =
  [ ("passed", goodRecord)
  , ("failed with retained streams", failedRecordFixture)
  , ("failed by a runner exception with a stream unavailable", attemptFailureFixture)
  , ("not run", notRunFixture)
  ]

-- | Decode canonical bytes, change the JSON, and re-encode canonically, so a
-- tamper test exercises the record's own rejection and not JSON hygiene.
tamperWith :: (Value -> Value) -> ByteString -> ByteString
tamperWith change bytes =
  case eitherDecodeStrict' bytes of
    Left err -> error ("fixture bytes do not decode: " <> err)
    Right value -> LazyByteString.toStrict (encode (change value)) <> "\n"

setField :: Text -> Value -> Value -> Value
setField field value (Object record) = Object (KeyMap.insert (Key.fromText field) value record)
setField _ _ other = other

deleteField :: Text -> Value -> Value
deleteField field (Object record) = Object (KeyMap.delete (Key.fromText field) record)
deleteField _ other = other

fieldOf :: Text -> Value -> Maybe Value
fieldOf field (Object record) = KeyMap.lookup (Key.fromText field) record
fieldOf _ _ = Nothing

recordBytes :: Record.ValidationRecord -> ByteString
recordBytes = Record.renderValidationRecord

assertRecordError :: (ValidationRecordError -> Bool) -> String -> ByteString -> Assertion
assertRecordError matches label bytes =
  case Record.admitValidationRecord bytes of
    Left err -> assertBool (label <> ": unexpected error " <> show err) (matches err)
    Right _ -> assertFailure (label <> ": the tampered record was admitted")

isMalformed, isNonCanonical, isUnsupported, isInconsistent :: ValidationRecordError -> Bool
isMalformed (RecordMalformed _) = True
isMalformed _ = False
isNonCanonical RecordNonCanonical = True
isNonCanonical _ = False
isUnsupported (RecordUnsupported _) = True
isUnsupported _ = False
isInconsistent (RecordInconsistent _) = True
isInconsistent _ = False

inconsistentWith :: Text -> ValidationRecordError -> Bool
inconsistentWith needle (RecordInconsistent detail) = needle `Text.isInfixOf` detail
inconsistentWith _ _ = False

validationRecordTests :: TestTree
validationRecordTests =
  testGroup
    "validation record"
    [ testGroup
        "round trip"
        ( [ testCase label $ do
              Record.admitValidationRecord (recordBytes record) @?= Right record
              recordBytes record @?= recordBytes record
              assertBool "one line and a newline" (ByteString.count 10 (recordBytes record) == 1)
          | (label, record) <- recordFixtures
          ]
            <> [ testCase "distinct evidence renders distinct bytes" $
                   assertBool
                     "all four fixtures differ"
                     (length (nub (fmap (recordBytes . snd) recordFixtures)) == length recordFixtures)
               ]
        )
    , testCase "the wire carries exactly the version-1 field set" $ do
        raw <- either (assertFailure . show) pure (eitherDecodeStrict' (recordBytes goodRecord))
        case raw of
          Object record ->
            sort (fmap Key.toText (KeyMap.keys record))
              @?= sort
                [ "blocked_by_detail"
                , "blocked_by_stanza"
                , "command"
                , "exception"
                , "executable_sha256"
                , "exit_code"
                , "format"
                , "gate"
                , "outcome"
                , "source_digest_algorithm"
                , "source_sha256"
                , "stderr"
                , "stderr_sha256"
                , "stdout"
                , "stdout_sha256"
                , "substrate"
                , "version"
                ]
          _ -> assertFailure "the record is not a JSON object"
        fieldOf "format" raw @?= Just (String "jitml-validation-record")
        fieldOf "version" raw @?= Just (Number 1)
        fieldOf "gate" raw @?= Just (String "jitml-unit")
        fieldOf "substrate" raw @?= Just (String "linux-cpu")
        fieldOf "outcome" raw @?= Just (String "Passed")
        fieldOf "exit_code" raw @?= Just (Number 0)
        fieldOf "stdout" raw @?= Just Null
        fieldOf "stdout_sha256" raw @?= Just (String (digestOf '5'))
    , testCase "a failed run retains both complete streams and their digests" $ do
        raw <- either (assertFailure . show) pure (eitherDecodeStrict' (recordBytes failedRecordFixture))
        fieldOf "outcome" raw @?= Just (String "Failed")
        fieldOf "stdout" raw @?= Just (String "All 5 tests\n  case: FAIL\n  caf\233 \8212 unicode\n")
        fieldOf "stderr" raw @?= Just (String "")
        fieldOf
          "stdout_sha256"
          raw
          @?= Just
            ( String
                (Record.sha256Hex (Text.Encoding.encodeUtf8 "All 5 tests\n  case: FAIL\n  caf\233 \8212 unicode\n"))
            )
        fieldOf "stderr_sha256" raw @?= Just (String (Record.sha256Hex ""))
    , testGroup
        "the reader rejects each tamper with its typed reason"
        [ testCase "not JSON and empty input" $ do
            assertRecordError isMalformed "not json" "not json"
            assertRecordError isMalformed "empty" ""
        , testCase "an unknown field" $
            assertRecordError
              isMalformed
              "unknown field"
              (tamperWith (setField "extra" Null) (recordBytes goodRecord))
        , testCase "a missing field" $
            assertRecordError
              isMalformed
              "missing gate"
              (tamperWith (deleteField "gate") (recordBytes goodRecord))
        , testCase "a field of the wrong type" $
            assertRecordError
              isMalformed
              "string exit code"
              (tamperWith (setField "exit_code" (String "0")) (recordBytes goodRecord))
        , testCase "another format or version is unsupported, not malformed" $ do
            assertRecordError
              isUnsupported
              "format"
              (tamperWith (setField "format" (String "jitml-product-lane-journal")) (recordBytes goodRecord))
            assertRecordError
              isUnsupported
              "version"
              (tamperWith (setField "version" (Number 2)) (recordBytes goodRecord))
        , testCase "bytes that are not the canonical rendering" $ do
            assertRecordError isNonCanonical "trailing space" (recordBytes goodRecord <> " ")
            assertRecordError isNonCanonical "no newline" (ByteString.init (recordBytes goodRecord))
            assertRecordError
              isNonCanonical
              "reformatted"
              (ByteString.take 1 (recordBytes goodRecord) <> " " <> ByteString.drop 1 (recordBytes goodRecord))
        , testCase "an unknown gate, substrate, or outcome" $ do
            assertRecordError
              (inconsistentWith "unknown gate")
              "gate"
              (tamperWith (setField "gate" (String "jitml-fuzz")) (recordBytes goodRecord))
            assertRecordError
              (inconsistentWith "unknown substrate")
              "substrate"
              (tamperWith (setField "substrate" (String "tpu")) (recordBytes goodRecord))
            assertRecordError
              (inconsistentWith "unknown outcome")
              "outcome"
              (tamperWith (setField "outcome" (String "Skipped")) (recordBytes goodRecord))
        , testCase "a passed run must exit zero, retain no stream, and carry both digests" $ do
            assertRecordError
              (inconsistentWith "exit_code 0")
              "exit code"
              (tamperWith (setField "exit_code" (Number 1)) (recordBytes goodRecord))
            assertRecordError
              (inconsistentWith "must not carry stdout")
              "stream"
              (tamperWith (setField "stdout" (String "leak")) (recordBytes goodRecord))
            assertRecordError
              (inconsistentWith "must carry stdout_sha256")
              "digest"
              (tamperWith (setField "stdout_sha256" Null) (recordBytes goodRecord))
            assertRecordError
              (inconsistentWith "not canonical SHA-256")
              "hex"
              (tamperWith (setField "stderr_sha256" (String "XYZ")) (recordBytes goodRecord))
            assertRecordError
              (inconsistentWith "must not carry exception")
              "exception"
              (tamperWith (setField "exception" (String "boom")) (recordBytes goodRecord))
        , testCase "digests and the command must be canonical" $ do
            assertRecordError
              (inconsistentWith "executable_sha256")
              "executable"
              (tamperWith (setField "executable_sha256" (String "abc")) (recordBytes goodRecord))
            assertRecordError
              (inconsistentWith "source_sha256")
              "source"
              ( tamperWith
                  (setField "source_sha256" (String (Text.toUpper (digestOf 'a'))))
                  (recordBytes goodRecord)
              )
            assertRecordError
              (inconsistentWith "command is empty")
              "empty command"
              (tamperWith (setField "command" (String "")) (recordBytes goodRecord))
            assertRecordError
              (inconsistentWith "command is empty")
              "untrimmed command"
              (tamperWith (setField "command" (String " cabal test")) (recordBytes goodRecord))
            assertRecordError
              (inconsistentWith "command is empty")
              "multiline command"
              (tamperWith (setField "command" (String "cabal\ntest")) (recordBytes goodRecord))
        , testCase "a failed run's retained stream must hash to its recorded digest" $ do
            assertRecordError
              (inconsistentWith "does not hash to its recorded digest")
              "edited stdout"
              (tamperWith (setField "stdout" (String "All 5 tests passed\n")) (recordBytes failedRecordFixture))
            assertRecordError
              (inconsistentWith "does not hash to its recorded digest")
              "edited digest"
              (tamperWith (setField "stderr_sha256" (String (digestOf '7'))) (recordBytes failedRecordFixture))
            assertRecordError
              (inconsistentWith "together")
              "dropped stream"
              (tamperWith (setField "stdout" Null) (recordBytes failedRecordFixture))
        , testCase "a failed run must record a non-zero exit or an exception, never both or neither" $ do
            assertRecordError
              (inconsistentWith "zero exit code")
              "zero"
              (tamperWith (setField "exit_code" (Number 0)) (recordBytes failedRecordFixture))
            assertRecordError
              (inconsistentWith "neither")
              "neither"
              (tamperWith (setField "exit_code" Null) (recordBytes failedRecordFixture))
            assertRecordError
              (inconsistentWith "both")
              "both"
              (tamperWith (setField "exception" (String "boom")) (recordBytes failedRecordFixture))
        , testCase "flipping the outcome of a failed run cannot turn it into a pass" $
            assertRecordError
              isInconsistent
              "failed to passed"
              ( tamperWith
                  (setField "outcome" (String "Passed") . setField "exit_code" (Number 0))
                  (recordBytes failedRecordFixture)
              )
        , testCase "a not-run record carries a blocker and nothing else" $ do
            assertRecordError
              (inconsistentWith "must carry blocked_by_stanza")
              "no blocker"
              (tamperWith (setField "blocked_by_stanza" Null) (recordBytes notRunFixture))
            assertRecordError
              (inconsistentWith "must not carry exit_code")
              "exit"
              (tamperWith (setField "exit_code" (Number 0)) (recordBytes notRunFixture))
            assertRecordError
              (inconsistentWith "must not carry stdout_sha256")
              "digest"
              (tamperWith (setField "stdout_sha256" (String (digestOf '5'))) (recordBytes notRunFixture))
            assertRecordError
              isInconsistent
              "not run to passed"
              ( tamperWith
                  (setField "outcome" (String "Passed") . setField "exit_code" (Number 0))
                  (recordBytes notRunFixture)
              )
        , testCase "a not-run record cannot smuggle a blocker onto a passed or failed run" $ do
            assertRecordError
              (inconsistentWith "must not carry blocked_by_stanza")
              "passed"
              (tamperWith (setField "blocked_by_stanza" (String "x")) (recordBytes goodRecord))
            assertRecordError
              (inconsistentWith "must not carry blocked_by_detail")
              "failed"
              (tamperWith (setField "blocked_by_detail" (String "x")) (recordBytes failedRecordFixture))
        ]
    , testGroup
        "the smart constructor enforces the same rules"
        [ testCase "command shape" $ do
            forM_ ["", " padded", "line\nbreak", "tab\there"] $ \command ->
              assertBool
                ("rejects " <> show command)
                ( isLeft'
                    (Record.mkValidationRecord JitmlUnit LinuxCPU command (digestOf 'e') fixtureStamp passedEvidence)
                )
        , testCase "digest shape" $ do
            assertBool
              "executable"
              (isLeft' (Record.mkValidationRecord JitmlUnit LinuxCPU "c" "short" fixtureStamp passedEvidence))
            assertBool
              "source"
              ( isLeft'
                  ( Record.mkValidationRecord
                      JitmlUnit
                      LinuxCPU
                      "c"
                      (digestOf 'e')
                      fixtureStamp {stampSha256 = "short"}
                      passedEvidence
                  )
              )
            assertBool
              "stream"
              ( isLeft'
                  ( Record.mkValidationRecord
                      JitmlUnit
                      LinuxCPU
                      "c"
                      (digestOf 'e')
                      fixtureStamp
                      (EvidencePassed "x" (digestOf '6'))
                  )
              )
        , testCase "evidence shape" $ do
            let failed exitCode exception =
                  EvidenceFailed
                    FailedEvidence
                      { failedExitCode = exitCode
                      , failedStdout = Nothing
                      , failedStderr = Nothing
                      , failedException = exception
                      }
                build = Record.mkValidationRecord JitmlUnit LinuxCPU "c" (digestOf 'e') fixtureStamp
            assertBool "zero exit" (isLeft' (build (failed (Just 0) Nothing)))
            assertBool "no cause" (isLeft' (build (failed Nothing Nothing)))
            assertBool "both causes" (isLeft' (build (failed (Just 1) (Just "e"))))
            assertBool "blank exception" (isLeft' (build (failed Nothing (Just " "))))
            assertBool "blank blocker" (isLeft' (build (EvidenceNotRun "" "detail")))
            assertBool "valid failure" (not (isLeft' (build (failed (Just 2) Nothing))))
        ]
    , testGroup
        "gates and files"
        [ testCase "the gate enum is exactly the stanzas jitml test runs" $
            fmap Record.renderValidationGate Record.allValidationGates @?= Report.reportStanzas
        , testCase "gates parse and render as each other's inverse" $ do
            forM_ Record.allValidationGates $ \gate ->
              Record.parseValidationGate (Record.renderValidationGate gate) @?= Just gate
            Record.parseValidationGate "docs-check" @?= Nothing
            Record.parseValidationGate "check-code" @?= Nothing
        , testCase "there is one file per gate and substrate" $ do
            Record.validationRecordFileName JitmlUnit LinuxCPU @?= "jitml-unit.linux-cpu.json"
            Record.validationRecordFileName JitmlBackends AppleSilicon @?= "jitml-backends.apple-silicon.json"
            let names = [Record.validationRecordFileName g s | g <- Record.allValidationGates, s <- allSubstrates]
            length (nub names) @?= length names
        , testCase "the committed and candidate directories are the documented ones" $ do
            Record.committedValidationDirectory @?= "DEVELOPMENT_PLAN/attestations/validation"
            Record.candidateValidationDirectory @?= ".build/runtime/validation"
        , testCase "the atomic writer writes a world-readable record that admits and leaves no temporary file" $
            withSystemTempDirectory "jitml-validation-record" $ \directory -> do
              first <- Record.writeValidationRecordAtomic directory failedRecordFixture
              path <- either (assertFailure . Text.unpack) pure first
              takeFileName path @?= "jitml-unit.linux-cpu.json"
              written <- ByteString.readFile path
              Record.admitValidationRecord written @?= Right failedRecordFixture
              mode <- fileMode <$> getFileStatus path
              intersectFileModes mode 0o777 @?= 0o644
              -- Writing again replaces the record in place.
              second <- Record.writeValidationRecordAtomic directory failedRecordFixture
              second @?= Right path
              listDirectory directory >>= (@?= ["jitml-unit.linux-cpu.json"])
        ]
    ]
 where
  isLeft' (Left _) = True
  isLeft' (Right _) = False

-- ---------------------------------------------------------------------------
-- The source digest
-- ---------------------------------------------------------------------------

writeTree :: FilePath -> [(FilePath, ByteString)] -> IO ()
writeTree root files =
  forM_ files $ \(path, bytes) -> do
    createDirectoryIfMissing True (takeDirectory (root </> path))
    ByteString.writeFile (root </> path) bytes

baseTree :: [(FilePath, ByteString)]
baseTree =
  [ ("app/Main.hs", "main = pure ()\n")
  , ("gen/Proto/Jitml/Gen.hs", "module Proto.Jitml.Gen where\n")
  , ("src/JitML/A.hs", "module JitML.A where\n")
  , ("src/JitML/Deep/B.hs", "module JitML.Deep.B where\n")
  , ("test/unit/Main.hs", "main = pure ()\n")
  , ("test/snapshots/one.txt", "snapshot\n")
  , ("cabal.project", "packages: .\n")
  , ("jitml.cabal", "name: jitml\n")
  ]

stampIn :: FilePath -> IO SourceStamp
stampIn root = computeSourceStampIn root >>= either (failTest . Text.unpack) pure

-- Retain unforced results as the status reader does. Their lifetime must not
-- retain each source snapshot; force and compare them only after measuring GC.
sourceStampResidencyControl :: IO ()
sourceStampResidencyControl =
  withSystemTempDirectory "jitml-digest-residency" $ \root -> do
    enabled <- getRTSStatsEnabled
    assertBool "source digest residency requires RTS statistics (-T)" enabled
    writeTree root baseTree
    ByteString.writeFile (root </> "src/large.txt") (ByteString.replicate (8 * 1024 * 1024) 65)
    performMajorGC
    baseline <- gcdetails_live_bytes . gc <$> getRTSStats
    stamps <- replicateM 12 (computeSourceStampIn root)
    performMajorGC
    retained <- gcdetails_live_bytes . gc <$> getRTSStats
    assertBool
      ("deferred digest results retain source snapshots: " <> show (baseline, retained))
      (retained <= baseline + 24 * 1024 * 1024)
    case stamps of
      Right first : rest -> forM_ rest (@?= Right first)
      _ -> assertFailure "expected twelve successful source digests"

-- | Fail the test and satisfy the type of the value it was going to produce.
failTest :: String -> IO a
failTest message = assertFailure message >> fail message

-- | A fixed corpus whose digest is pinned below. It has a CRLF pair (normalised
-- before hashing), a non-ASCII path (hashed as UTF-8), and paths whose sorted
-- order differs from the order written here.
goldenCorpus :: [(FilePath, ByteString)]
goldenCorpus =
  [ ("src/JitML/B.hs", "module JitML.B where\r\nb = 2\r\n")
  , ("app/Main.hs", "main = pure ()\n")
  , ("src/JitML/A.hs", "module JitML.A where\n")
  , ("cabal.project", "packages: .\n")
  , ("jitml.cabal", "name: jitml\n")
  , ("src/JitML/caf\233.hs", "caf\195\169 = 1\n")
  , ("test/unit/Main.hs", "main = pure ()\n")
  ]

-- | One file per counted extension, and one per kind of file the walk must ignore.
goldenWalkerTree :: [(FilePath, ByteString)]
goldenWalkerTree =
  [ ("app/Main.hs", "main = pure ()\n")
  , ("gen/Proto/Jitml/Gen.hs", "module Proto.Jitml.Gen where\n")
  , ("src/JitML/A.hs", "module JitML.A where\n")
  , ("src/JitML/Deep/B.hs", "module JitML.Deep.B where\n")
  , ("src/JitML/Foreign.c", "int f(void) { return 0; }\n")
  , ("src/JitML/Foreign.h", "int f(void);\n")
  , ("src/JitML/Foreign.hsc", "module F where\n")
  , ("src/JitML/Loop.hs-boot", "module JitML.Loop where\n")
  , ("test/unit/Main.hs", "main = pure ()\n")
  , ("test/data/notes.txt", "notes\n")
  , ("test/data/readme.md", "# readme\n")
  , ("test/data/settings.yaml", "a: 1\n")
  , ("test/data/settings.yml", "b: 2\n")
  , ("test/data/fixture.json", "{}\n")
  , ("test/data/schema.dhall", "{=}\n")
  , ("test/data/extra.cabal", "name: extra\n")
  , ("test/data/extra.project", "packages: .\n")
  , ("cabal.project", "packages: .\n")
  , ("jitml.cabal", "name: jitml\n")
  ]

-- | Files under the roots the digest must not see.
goldenWalkerIgnored :: [(FilePath, ByteString)]
goldenWalkerIgnored =
  [ ("src/JitML/A.o", "object")
  , ("src/JitML/A.hi", "interface")
  , ("src/JitML/gen.cc", "int g;\n")
  , ("src/JitML/kernel.cu", "kernel\n")
  , ("src/JitML/kernel.metal", "kernel\n")
  , ("src/JitML/bridge.swift", "bridge\n")
  , ("src/notes", "no extension")
  , ("src/.hidden.hs", "hidden")
  , ("src/.git/config.hs", "hidden directory")
  , ("test/data/blob.bin", "\NUL\SOH")
  , ("docs/extra.hs", "not a code root")
  ]

sourceDigestTests :: TestTree
sourceDigestTests =
  testGroup
    "source digest"
    [ testCase "the algorithm is pinned by a golden digest over a fixed corpus" $
        -- The literal was computed by an independent implementation of the documented
        -- algorithm (seed tag, path-ordered records of path, length, bytes), so
        -- changing the seed, the order, the framing, or the normalisation moves it.
        sourceStampFromFiles goldenCorpus
          @?= SourceStamp
            { stampAlgorithm = 1
            , stampSha256 = "a7a009882a24e797b528de7f8b65c95de1566496e06380f0fb7bf38c08571c05"
            }
    , testCase
        "the walk counts exactly the pinned extensions: a golden digest over a tree with one file of each kind"
        $ withSystemTempDirectory "jitml-digest"
        $ \root -> do
          writeTree root (goldenWalkerTree <> goldenWalkerIgnored)
          stampIn root
            >>= ( @?=
                    SourceStamp
                      { stampAlgorithm = 1
                      , stampSha256 = "e65a19d57fb213bb218de51427ebbbf3c435a34a9574ee5da50b056bec5c6968"
                      }
                )
    , testCase "algorithm version 1 counts exactly these extensions and reads exactly these roots" $ do
        -- Any change here changes what every committed standing transcript means, so
        -- it must come with a bump of the algorithm version and a new golden digest.
        sourceDigestAlgorithm @?= 1
        sourceDigestExtensions
          @?= [ ".hs"
              , ".hsc"
              , ".hs-boot"
              , ".c"
              , ".h"
              , ".txt"
              , ".md"
              , ".yaml"
              , ".yml"
              , ".json"
              , ".dhall"
              , ".cabal"
              , ".project"
              ]
        sourceDigestDirectoryRoots @?= ["app", "gen", "src", "test"]
        sourceDigestFileRoots @?= ["cabal.project", "jitml.cabal"]
    , testCase "the pure digest is independent of the order files are supplied in" $
        sourceStampFromFiles baseTree @?= sourceStampFromFiles (reverse baseTree)
    , testCase "the algorithm version and a 64-digit digest are recorded" $ do
        let stamp = sourceStampFromFiles baseTree
        stampAlgorithm stamp @?= 1
        assertBool
          "64 lowercase hex digits"
          ( Text.length (stampSha256 stamp) == 64
              && Text.all (`elem` ("0123456789abcdef" :: String)) (stampSha256 stamp)
          )
    , testCase "CRLF and LF checkouts of the same file digest identically, a lone CR does not" $ do
        let crlf = [("src/A.hs", "a\r\nb\r\n")]
            lf = [("src/A.hs", "a\nb\n")]
            lone = [("src/A.hs", "a\rb\r")]
        sourceStampFromFiles crlf @?= sourceStampFromFiles lf
        assertBool
          "a lone carriage return is content"
          (sourceStampFromFiles lone /= sourceStampFromFiles lf)
    , testCase "content, path, and file boundaries all move the digest" $ do
        let stamp = sourceStampFromFiles [("src/A.hs", "bc")]
        assertBool "content" (stamp /= sourceStampFromFiles [("src/A.hs", "bd")])
        assertBool "path" (stamp /= sourceStampFromFiles [("src/B.hs", "bc")])
        assertBool
          "a byte moved across a file boundary"
          (sourceStampFromFiles [("a", "bc")] /= sourceStampFromFiles [("ab", "c")])
    , testCase "the digest is the same wherever the tree is checked out and however it was created" $
        withSystemTempDirectory "jitml-digest-a" $ \first ->
          withSystemTempDirectory "jitml-digest-b" $ \second -> do
            writeTree first baseTree
            writeTree second (reverse baseTree)
            firstStamp <- stampIn first
            secondStamp <- stampIn second
            firstStamp @?= secondStamp
            firstStamp @?= sourceStampFromFiles baseTree
    , testCase "files outside the counted set cannot move the digest" $
        withSystemTempDirectory "jitml-digest" $ \root -> do
          writeTree root baseTree
          before <- stampIn root
          writeTree
            root
            [ ("src/JitML/A.o", "object")
            , ("src/.hidden.hs", "hidden")
            , ("src/.git/config.hs", "hidden dir")
            , ("src/notes", "no extension")
            , ("src/JitML/gen.cc", "excluded by dockerignore")
            , ("docs/extra.hs", "not a code root")
            ]
          after <- stampIn root
          after @?= before
    , testCase "a counted change moves the digest" $
        withSystemTempDirectory "jitml-digest" $ \root -> do
          writeTree root baseTree
          before <- stampIn root
          writeTree root [("src/JitML/Deep/B.hs", "module JitML.Deep.B where\n-- edited\n")]
          after <- stampIn root
          assertBool "the digest moved" (after /= before)
    , testCase "the generated protocol modules under gen are counted like any other source" $
        withSystemTempDirectory "jitml-digest" $ \root -> do
          writeTree root baseTree
          before <- stampIn root
          writeTree root [("gen/Proto/Jitml/Gen.hs", "module Proto.Jitml.Gen where\n-- regenerated\n")]
          after <- stampIn root
          assertBool "the digest moved" (after /= before)
    , testCase "a missing root is reported, not digested around" $ do
        withSystemTempDirectory "jitml-digest" $ \root -> do
          writeTree root (filter ((/= "app/Main.hs") . fst) baseTree)
          computeSourceStampIn root >>= (@?= Left "missing code root: app")
        withSystemTempDirectory "jitml-digest" $ \root -> do
          writeTree root (filter ((/= "gen/Proto/Jitml/Gen.hs") . fst) baseTree)
          computeSourceStampIn root >>= (@?= Left "missing code root: gen")
        withSystemTempDirectory "jitml-digest" $ \root -> do
          writeTree root (filter ((/= "jitml.cabal") . fst) baseTree)
          computeSourceStampIn root >>= (@?= Left "missing code root: jitml.cabal")
    , testCase "the roots cover every hs-source-dirs entry of the cabal package and both project files" $ do
        -- Written against the cabal file, not against the digest module, so a new
        -- source directory added to any stanza fails here until it is a root.
        cabal <- Text.IO.readFile "jitml.cabal"
        let declared =
              nub
                [ Text.unpack (Text.takeWhile (/= '/') entry)
                | line <- Text.lines cabal
                , Just rest <- [Text.stripPrefix "hs-source-dirs:" (Text.strip line)]
                , entry <- Text.words (Text.replace "," " " rest)
                ]
        assertBool "the cabal file declares source directories" (length declared >= 4)
        forM_ declared $ \root ->
          assertBool
            ("source directory " <> root <> " is compiled into a stanza but is not a digest root")
            (root `elem` sourceDigestDirectoryRoots)
        sort sourceDigestDirectoryRoots @?= sort declared
        sourceDigestFileRoots @?= ["cabal.project", "jitml.cabal"]
    , testCase "a symbolic link under a root is rejected" $
        withSystemTempDirectory "jitml-digest" $ \root -> do
          writeTree root baseTree
          createFileLink (root </> "app/Main.hs") (root </> "src/JitML/Link.hs")
          result <- computeSourceStampIn root
          case result of
            Left reason ->
              assertBool
                "names the link"
                ("symbolic link under a code root: src/JitML/Link.hs" `Text.isPrefixOf` reason)
            Right _ -> assertFailure "a symbolic link was digested"
    , testCase "the real code roots digest, and digest identically twice" $ do
        first <- computeSourceStampIn "."
        second <- computeSourceStampIn "."
        assertBool "the worktree digests" (isRight' first)
        first @?= second
    ]
 where
  isRight' (Right _) = True
  isRight' (Left _) = False

-- ---------------------------------------------------------------------------
-- What jitml test writes
-- ---------------------------------------------------------------------------

transcriptFixture :: Text -> Text -> Text -> ProcessTranscript
transcriptFixture command out err =
  ProcessTranscript
    { processTranscriptCommand = command
    , processTranscriptStdout = out
    , processTranscriptStderr = err
    , processTranscriptWorkingDirectory = Nothing
    , processTranscriptDuration = ProcessDuration 5
    }

baselineFixture :: ValidationEvidence.ValidationBaseline
baselineFixture =
  ValidationEvidence.ValidationBaseline
    { ValidationEvidence.baselineSubstrate = LinuxCPU
    , ValidationEvidence.baselineExecutableSha256 = digestOf 'e'
    , ValidationEvidence.baselineSource = fixtureStamp
    }

journalFixture :: Report.InvocationJournal
journalFixture =
  foldl
    Report.appendInvocation
    Report.emptyInvocationJournal
    [ Report.passedInvocation
        "jitml-unit"
        (transcriptFixture "cabal test jitml-unit" "All 3 tests passed\n" "")
    , case mkProcessFailure (ExitFailure 3) (transcriptFixture "cabal test jitml-integration" "out\n" "err\n") of
        Just failure -> Report.failedObservedInvocation "jitml-integration" (ObservedProcessExitFailure failure)
        Nothing -> error "a non-zero exit is a failure"
    , Report.failedObservedInvocation
        "jitml-backends"
        ( ObservedProcessAttemptFailure
            ProcessAttemptFailure
              { processAttemptFailureCommand = "cabal test jitml-backends"
              , processAttemptFailureStdout = Nothing
              , processAttemptFailureStderr = Just "partial"
              , processAttemptFailureWorkingDirectory = Nothing
              , processAttemptFailureDuration = ProcessDuration 1
              , processAttemptFailureException = "  "
              }
        )
    , Report.notRunObservedInvocation
        "jitml-e2e"
        "cabal test jitml-e2e"
        "jitml-integration"
        ( ObservedProcessExitFailure
            ( either
                (error "no failure")
                id
                ( maybe
                    (Left ())
                    Right
                    (mkProcessFailure (ExitFailure 3) (transcriptFixture "cabal test jitml-integration" "" ""))
                )
            )
        )
    , Report.notRunAfterRefinement
        "jitml-model-convergence"
        "cabal test jitml-model-convergence"
        "jitml-e2e"
        "journal"
        "no journal was produced"
    , Report.passedInvocation "not-a-gate" (transcriptFixture "cabal test not-a-gate" "" "")
    ]

-- An independent small universe exercises the inventory partition without
-- requiring any future implementation or journal to exist.
assertionInventoryFixture :: ([Text], [Text], [PlanDoc.AssertionAssignment])
assertionInventoryFixture =
  ( ["290.1", "290.2", "290.3", "291.1", "292.1", "293.1"]
  , ["fixture-control", "real-lane", "journal-aggregate"]
  ,
    [ PlanDoc.AssertionAssignment
        "fixture-control"
        "290.3"
        PlanDoc.HermeticAssertion
        [PlanDoc.FixtureInput "independent fixture" "candidate"]
        (PlanDoc.SelectedAssertion JitmlUnit LinuxCPU "fixture")
        "candidate source"
    , PlanDoc.AssertionAssignment
        "real-lane"
        "291.1"
        PlanDoc.LaneAssertion
        [PlanDoc.HardwareInput LinuxCPU "bootstrap:BootstrapBackend" "candidate"]
        (PlanDoc.SelectedAssertion JitmlBackends LinuxCPU "representative")
        "candidate source"
    , PlanDoc.AssertionAssignment
        "journal-aggregate"
        "292.1"
        PlanDoc.AggregateAssertion
        [PlanDoc.JournalInput "291.1" "prior"]
        (PlanDoc.FullAssertion JitmlUnit LinuxCPU)
        "frozen source"
    ]
  )

-- | Run an action with a diagnostic sink and return what it reported, in order.
collectingReports :: ((Text -> IO ()) -> IO ()) -> IO [Text]
collectingReports action = do
  reported <- newIORef []
  action (\message -> modifyIORef' reported (message :))
  reverse <$> readIORef reported

jitmlTestRecordTests :: TestTree
jitmlTestRecordTests =
  testGroup
    "jitml test writes validation records"
    [ testGroup
        "Phase 290 assertion inventory"
        [ testCase "Phase 290 partial projection does not acquire later scopes" $
            withSystemTempDirectory "jitml-foundation-projection" $ \root -> do
              let directory = root </> Record.committedValidationDirectory
                  copy name = copyFile (Record.committedValidationDirectory </> name) (directory </> name)
                  projected boundary =
                    Loader.loadRegisteredFoundationAssertionsThroughIn root boundary
                      >>= either (assertFailure . Text.unpack) pure
                  isProven (_, Proven _) = True
                  isProven _ = False
              createDirectoryIfMissing True directory
              forM_ Record.bootstrapScopes (copy . Record.bootstrapScopeFileName)
              first <- projected "290.1"
              length first @?= 10
              assertBool "bootstrap cases proven without numerical records" (all isProven first)
              unknown <- Loader.loadProductStatusReportThroughIn (error "unknown boundary must not read") "999.1"
              assertBool "unknown status boundary refuses before I/O" (isLeft unknown)
              earlyStatus <-
                Loader.loadProductStatusReportThroughIn root "290.1"
                  >>= either (assertFailure . Text.unpack) pure
              statusOf earlyStatus "290.1" @?= Just Done
              statusOf earlyStatus "290.2" @?= Just Active
              assertBool
                "early status does not acquire future tuning inputs"
                (Missing "hyperparameter local assertions" `elem` reasonsOf earlyStatus "302.2")
              forM_ Record.numericalScopes (copy . Record.numericalScopeFileName)
              second <- projected "290.2"
              length second @?= 16
              assertBool "numerical cases proven without inventory record" (all isProven second)
              let transferred = Loader.judgeTransferredFoundationAssertions second
                  requiredCase = "290.1.bootstrap::current index separates archive and rejects ambiguous owners"
                  selectedCase = filter ((== requiredCase) . fst) second
                  withoutCase = filter ((/= requiredCase) . fst) second
                  changedCase =
                    [ (name, if name == requiredCase then Unproven (Missing "fixture refusal" :| []) else result)
                    | (name, result) <- second
                    ]
                  refused values = case lookup "3.2.d4.catalogue" (Loader.judgeTransferredFoundationAssertions values) of
                    Just (Unproven _) -> True
                    _ -> False
              fmap fst transferred
                @?= [ "3.2.d4.catalogue"
                    , "3.2.d4.edges"
                    , "221.2.v1.catalogue"
                    , "221.2.v1.order"
                    , "221.2.v2.open"
                    , "221.2.d3.dependencies"
                    , "279.1.order"
                    , "280.1.order"
                    , "281.1.order"
                    , "282.1.order"
                    , "285.1.order"
                    , "288.1.order"
                    , "289.1.order"
                    , "221.2.v2.history"
                    , "221.2.d2.catalogue"
                    , "221.2.d4.history"
                    , "279.2.d1.order"
                    , "221.2.v2.stale"
                    , "221.2.d1.selection"
                    , "221.2.v3.scopes"
                    , "278.1.v.incremental"
                    ]
              let typed = fmap fst Loader.transferredFoundationCatalogue
              PlanDoc.assertionInventoryProblems ["290.1", "290.2", "290.3"] (fmap fst transferred) typed @?= []
              case Loader.transferredFoundationCatalogue of
                (assignment, names) : rest -> do
                  let altered = assignment {PlanDoc.assertionTranscript = PlanDoc.FullAssertion JitmlUnit LinuxCPU}
                      wrongScope = Loader.judgeTransferredFoundationWith ((altered, names) : rest) second
                      repeated =
                        Loader.judgeTransferredFoundationWith
                          ((assignment, names) : Loader.transferredFoundationCatalogue)
                          second
                  let firstRefused values = case lookup "3.2.d4.catalogue" values of
                        Just (Unproven _) -> True
                        _ -> False
                  assertBool "substituted full transcript refuses" (firstRefused wrongScope)
                  assertBool "duplicate transferred owner refuses" (firstRefused repeated)
                [] -> assertFailure "transferred foundation catalogue is empty"
              assertBool "predecessor routes admit their cases" (all isProven (take 17 transferred))
              assertBool
                "later routes remain unproven before their own scope"
                (not (any isProven (drop 17 transferred)))
              assertBool "missing transferred case refuses" (refused withoutCase)
              assertBool "duplicate transferred case refuses" (refused (second <> selectedCase))
              assertBool "failed transferred case refuses" (refused changedCase)
              let missingNumeric =
                    filter
                      ((/= "290.2.numeric::unordered identities and invalid hardware sets are rejected") . fst)
                      second
                  affected =
                    [ "221.2.d3.dependencies"
                    , "279.1.order"
                    , "280.1.order"
                    , "281.1.order"
                    , "282.1.order"
                    , "285.1.order"
                    , "288.1.order"
                    , "289.1.order"
                    ]
                  judged = Loader.judgeTransferredFoundationAssertions missingNumeric
                  isRefused name = case lookup name judged of
                    Just (Unproven _) -> True
                    _ -> False
              assertBool
                "all transferred ordering routes require the selected hardware case"
                (all isRefused affected)
              numericalStatus <-
                Loader.loadProductStatusReportThroughIn root "290.2"
                  >>= either (assertFailure . Text.unpack) pure
              statusOf numericalStatus "290.1" @?= Just Done
              statusOf numericalStatus "290.2" @?= Just Done
              assertBool
                "numerical status does not acquire future inventory"
                (Missing "assertion inventory coverage" `elem` reasonsOf numericalStatus "290.3")
              futureStatus <-
                Loader.loadProductStatusReportThroughIn root "302.2"
                  >>= either (assertFailure . Text.unpack) pure
              assertBool
                "requested later status reports its missing source instead of passing"
                ( any
                    (\case Missing message -> "local hyperparameter source:" `Text.isPrefixOf` message; _ -> False)
                    (reasonsOf futureStatus "302.2")
                )
              forM_ ["app", "gen", "src", "test"] (createDirectoryIfMissing True . (root </>))
              ByteString.writeFile (root </> "cabal.project") "packages: .\n"
              ByteString.writeFile (root </> "jitml.cabal") "name: fixture\n"
              stamp <- computeSourceStampIn root >>= either (assertFailure . Text.unpack) pure
              let command = "cabal test jitml-unit --test-options '-p \"Phase 290 assertion inventory\"'"
                  output = Record.inventoryTestMarker <> digestOf 'a' <> "\n"
                  evidence = EvidencePassed (Record.sha256Hex (Text.Encoding.encodeUtf8 output)) (digestOf '6')
                  record = mkRecord JitmlUnit LinuxCPU command stamp evidence
                  observedCases =
                    [ "jitml-unit.Journal-derived status registry (Phase 288).docs check composition.missing current index is a bootstrap drift"
                    , "jitml-unit.Journal-derived status registry (Phase 288).jitml test writes validation records.Phase 290 assertion inventory.Phase 290 inventory candidate requires the exact command and ten tests"
                    , "jitml-unit.Journal-derived status registry (Phase 288).jitml test writes validation records.Phase 290 assertion inventory.Phase 290 inventory reader binds registered cases to their own scope"
                    , "jitml-unit.Journal-derived status registry (Phase 288).jitml test writes validation records.Phase 290 assertion inventory.Phase 290 partial projection does not acquire later scopes"
                    , "jitml-unit.Journal-derived status registry (Phase 288).jitml test writes validation records.Phase 290 numerical evidence writes, loads and refuses mismatches"
                    , "jitml-unit.Journal-derived status registry (Phase 288).jitml test writes validation records.Phase 290 scoped candidates use exact commands and reject missing test counts"
                    , "jitml-unit.Journal-derived status registry (Phase 288).jitml test writes validation records.Phase 290 scoped evidence loader rejects absent, mismatched and failed records"
                    , "jitml-unit.Journal-derived status registry (Phase 288).phase documents against the projection.Phase 290 assertion inventory.assertion prerequisites require separate evidence"
                    , "jitml-unit.Journal-derived status registry (Phase 288).phase documents against the projection.Phase 290 assertion inventory.assertion transcript requires its exact scope and source"
                    , "jitml-unit.Journal-derived status registry (Phase 288).phase documents against the projection.Phase 290 assertion inventory.bootstrap prerequisite reader separates fixture and CPU backend records"
                    , "jitml-unit.Journal-derived status registry (Phase 288).phase documents against the projection.Phase 290 assertion inventory.complete fixture, real lane and retained journal assignments are accepted"
                    , "jitml-unit.Journal-derived status registry (Phase 288).phase documents against the projection.Phase 290 assertion inventory.fixture cannot impersonate hardware or a future journal"
                    , "jitml-unit.Journal-derived status registry (Phase 288).phase documents against the projection.Phase 290 assertion inventory.missing, duplicated and unknown assertions are rejected"
                    , "jitml-unit.Journal-derived status registry (Phase 288).phase documents against the projection.Phase 290 assertion inventory.registered predecessor assertions consume only their retained scopes"
                    , "jitml-unit.Journal-derived status registry (Phase 288).phase documents against the projection.Phase 290 bootstrap.bootstrap current ownership without future documents"
                    , "jitml-unit.Journal-derived status registry (Phase 288).phase documents against the projection.Phase 290 bootstrap.bootstrap inventory matches current index and first phase"
                    , "jitml-unit.Journal-derived status registry (Phase 288).phase documents against the projection.Phase 290 bootstrap.bootstrap reader rejects unsupported Done in an isolated tree"
                    , "jitml-unit.Journal-derived status registry (Phase 288).phase documents against the projection.Phase 290 bootstrap.current catalogue cannot inherit historical completion"
                    , "jitml-unit.Journal-derived status registry (Phase 288).phase documents against the projection.Phase 290 bootstrap.current index separates archive and rejects ambiguous owners"
                    , "jitml-unit.Journal-derived status registry (Phase 288).phase documents against the projection.Phase 290 bootstrap.production status projects current identities without historical records"
                    , "jitml-unit.Journal-derived status registry (Phase 288).phase documents against the projection.Phase 290 numeric hardware.phase and sprint declarations agree with indexed hardware and catalogue edges"
                    , "jitml-unit.Journal-derived status registry (Phase 288).phase documents against the projection.Phase 290 numeric hardware.self, future, missing and repeated predecessor edges are rejected"
                    , "jitml-unit.Journal-derived status registry (Phase 288).phase documents against the projection.Phase 290 numeric hardware.unordered identities and invalid hardware sets are rejected"
                    , "jitml-unit.Journal-derived status registry (Phase 288).phase documents against the projection.Phase 290 numeric hardware.valid forward edges and one additional host are accepted"
                    ]
                  backendCase =
                    "jitml-backends.linux-cpu runs representative oneDNN reduction, matmul, and convolution primitives"
                  makeEntries unitCases =
                    [ Record.InventoryEntry gate (digestOf 'a') $
                        case gate of
                          JitmlUnit -> unitCases
                          JitmlBackends -> [backendCase]
                          _ -> [Record.renderValidationGate gate <> ".fixture"]
                    | gate <- Record.allValidationGates
                    ]
                  writeInventory unitCases = do
                    snapshot <-
                      either (assertFailure . Text.unpack) pure (Record.mkObservedInventory stamp (makeEntries unitCases))
                    ByteString.writeFile
                      (directory </> Record.observedInventoryFileName)
                      (Record.renderObservedInventory snapshot)
                  scoped = directory </> Record.inventoryScopeFileName
                  receipt = directory </> Record.inventorySelectionFileName
              ByteString.writeFile scoped (Record.renderValidationRecord record)
              case Record.inventorySelectionEvidenceBytes record output of
                Nothing -> assertFailure "expected selected fixture receipt"
                Just selection -> ByteString.writeFile receipt selection
              third <- projected "290.3"
              length third @?= 26
              length (filter isProven third) @?= 16
              case observedCases of
                _ : remaining -> writeInventory remaining
                [] -> assertFailure "empty independent foundation inventory"
              missing <- projected "290.3"
              length (filter isProven missing) @?= 16
              writeInventory observedCases
              admitted <- projected "290.3"
              assertBool "complete source-bound inventory admits registered cases" (all isProven admitted)
              assertBool
                "transferred routes require and admit their complete scoped evidence"
                (all isProven (Loader.judgeTransferredFoundationAssertions admitted))
              ByteString.writeFile (directory </> Record.observedInventoryFileName) "malformed"
              firstAfter <- projected "290.1"
              secondAfter <- projected "290.2"
              assertBool "bootstrap does not read later inventory" (all isProven firstAfter)
              assertBool "numerical scope does not read later inventory" (all isProven secondAfter)
              rejected <- projected "290.3"
              length (filter isProven rejected) @?= 16
              Loader.loadRegisteredFoundationAssertionsThroughIn (error "unknown boundary must not read") "291.1"
                >>= (@?= Left "unknown foundation projection boundary")
        , testCase "Phase 290 inventory reader binds registered cases to their own scope" $
            withSystemTempDirectory "jitml-inventory-reader" $ \root -> do
              let directory = root </> Record.committedValidationDirectory
                  path = Record.committedValidationDirectory </> Record.inventoryScopeFileName
                  command = "cabal test jitml-unit --test-options '-p \"Phase 290 assertion inventory\"'"
                  entries = filter ((== "290.3") . PlanDoc.assertionOwner) Loader.foundationAssertionCatalogue
                  expectRefusal result = case result of
                    Unproven _ -> pure ()
                    other -> assertFailure ("expected inventory refusal: " <> show other)
              length entries @?= 10
              createDirectoryIfMissing True directory
              forM_ ["app", "gen", "src", "test"] (createDirectoryIfMissing True . (root </>))
              ByteString.writeFile (root </> "cabal.project") "packages: .\n"
              ByteString.writeFile (root </> "jitml.cabal") "name: fixture\n"
              forM_ Record.numericalScopes $ \scope -> do
                let name = Record.numericalScopeFileName scope
                copyFile (Record.committedValidationDirectory </> name) (directory </> name)
              forM_ entries $ \entry -> Loader.judgeFoundationAssertionIn root entry path >>= expectRefusal
              current <- computeSourceStampIn root >>= either (assertFailure . Text.unpack) pure
              let output =
                    Record.inventoryTestMarker
                      <> digestOf 'a'
                      <> "\n"
                      <> Record.filesystemTestMarker
                      <> digestOf 'c'
                      <> "\n"
                  evidence = EvidencePassed (Record.sha256Hex (Text.Encoding.encodeUtf8 output)) (digestOf '6')
                  record = mkRecord JitmlUnit LinuxCPU command current evidence
                  selectionPath = directory </> Record.inventorySelectionFileName
              ByteString.writeFile
                (directory </> Record.inventoryScopeFileName)
                (Record.renderValidationRecord record)
              forM_ entries $ \entry -> Loader.judgeFoundationAssertionIn root entry path >>= expectRefusal
              case Record.inventorySelectionEvidenceBytes record output of
                Nothing -> assertFailure "expected selection receipt"
                Just selection -> ByteString.writeFile selectionPath selection
              forM_ entries $ \entry ->
                Loader.judgeFoundationAssertionIn root entry path >>= \case
                  Proven _ -> pure ()
                  result -> assertFailure ("expected registered inventory proof: " <> show result)
              let observedFixtures =
                    [ entry
                    | entry <- Loader.observedFoundationAssertionCatalogue
                    , PlanDoc.assertionOwner entry == "290.3"
                    , PlanDoc.assertionInputs entry
                        == [PlanDoc.FixtureInput "phase290:reviewed-control-inputs" "candidate"]
                    ]
                  observedRuntime =
                    [ entry
                    | entry <- Loader.observedFoundationAssertionCatalogue
                    , PlanDoc.assertionOwner entry == "290.3"
                    , length (PlanDoc.assertionInputs entry) > 1
                    ]
                  inventoryEntries executable =
                    [ Record.InventoryEntry
                        gate
                        executable
                        ( if gate == JitmlUnit
                            then fmap PlanDoc.assertionIdentity (observedFixtures <> observedRuntime)
                            else [Record.renderValidationGate gate <> ".fixture"]
                        )
                    | gate <- Record.allValidationGates
                    ]
                  inventoryPath = directory </> Record.observedInventoryFileName
              assertBool "selected inventory has hermetic cases" (not (null observedFixtures))
              firstObservedFixture <- fixtureFirst observedFixtures
              let ownedRoutes = observedFixtures <> observedRuntime
              futureUnsupported <- fixtureFirst Loader.unitProductPlanAssertionCatalogue
              let badOwned = firstObservedFixture {PlanDoc.assertionInputs = []}
                  coverage = proven "independent inventory"
              case Loader.judgeObservedRouteCoverageForOwner "290.3" coverage (ownedRoutes <> [futureUnsupported]) of
                Proven _ -> pure ()
                other -> assertFailure ("future route blocked current owner: " <> show other)
              forM_
                [ Loader.judgeObservedRouteCoverageForOwner "290.3" coverage [badOwned, futureUnsupported]
                , Loader.judgeObservedRouteCoverageForOwner "290.3" coverage [futureUnsupported]
                , Loader.judgeObservedRouteCoverageForOwner "unknown" coverage ownedRoutes
                , Loader.judgeObservedRouteCoverageForOwner "290.3" (unproven (Missing "inventory")) ownedRoutes
                ]
                expectRefusal
              Loader.judgeObservedAssertionThroughWith
                (error "future foundation probe")
                (error "future foundation root")
                "290.2"
                (PlanDoc.assertionIdentity firstObservedFixture)
                >>= expectRefusal
              assertBool "selected inventory has filesystem cases" (not (null observedRuntime))
              Loader.loadObservedInventoryControlsThroughWith
                (error "early inventory controls probe")
                (error "early inventory controls root")
                "290.2"
                >>= (@?= Right Nothing)
              fixtureInventory <-
                either (assertFailure . Text.unpack) pure $
                  Record.mkObservedInventory current (inventoryEntries (digestOf 'a'))
              ByteString.writeFile inventoryPath (Record.renderObservedInventory fixtureInventory)
              selection <-
                maybe
                  (assertFailure "expected selection receipt")
                  pure
                  (Record.inventorySelectionEvidenceBytes record output)
              binding <-
                maybe (assertFailure "expected selected filesystem binding") pure $
                  Record.inventoryFilesystemEvidenceBytes record selection output (digestOf 'c') (digestOf 'c')
              assertBool "changed filesystem is refused" $
                not (Record.inventoryFilesystemEvidenceMatches record selection (digestOf 'd') binding)
              forM_ observedRuntime $ \entry ->
                Loader.judgeObservedAssertionThroughWith
                  (pure (Right (digestOf 'c')))
                  root
                  "290.3"
                  (PlanDoc.assertionIdentity entry)
                  >>= expectRefusal
              Loader.loadObservedInventoryControlsThroughWith (pure (Right (digestOf 'c'))) root "290.3" >>= \case
                Right (Just result) -> expectRefusal result
                other -> assertFailure ("missing filesystem binding must refuse aggregate: " <> show other)
              ByteString.writeFile (directory </> Record.inventoryFilesystemFileName) binding
              Loader.loadObservedInventoryControlsThroughWith (pure (Right (digestOf 'c'))) root "290.3" >>= \case
                Right (Just (Proven _)) -> pure ()
                other -> assertFailure ("expected typed inventory control projection: " <> show other)
              Loader.loadObservedInventoryControlsThroughWith (pure (Right (digestOf 'd'))) root "290.3" >>= \case
                Right (Just result) -> expectRefusal result
                other -> assertFailure ("changed filesystem must refuse aggregate: " <> show other)
              forM_ observedRuntime $ \entry -> do
                Loader.judgeObservedAssertionThroughWith
                  (pure (Right (digestOf 'c')))
                  root
                  "290.3"
                  (PlanDoc.assertionIdentity entry)
                  >>= \case
                    Proven _ -> pure ()
                    result -> assertFailure ("expected filesystem-backed foundation proof: " <> show result)
                Loader.judgeObservedAssertionThroughWith
                  (pure (Right (digestOf 'd')))
                  root
                  "290.3"
                  (PlanDoc.assertionIdentity entry)
                  >>= expectRefusal
              forM_ observedFixtures $ \entry ->
                Loader.judgeObservedAssertionThroughIn root "290.3" (PlanDoc.assertionIdentity entry) >>= \case
                  Proven _ -> pure ()
                  result -> assertFailure ("expected receipt-backed foundation proof: " <> show result)
              otherInventory <-
                either (assertFailure . Text.unpack) pure $
                  Record.mkObservedInventory current (inventoryEntries (digestOf 'b'))
              ByteString.writeFile inventoryPath (Record.renderObservedInventory otherInventory)
              forM_ observedFixtures $ \entry ->
                Loader.judgeObservedAssertionThroughIn root "290.3" (PlanDoc.assertionIdentity entry)
                  >>= expectRefusal
              ByteString.writeFile inventoryPath (Record.renderObservedInventory fixtureInventory)
              removeFile selectionPath
              forM_ observedFixtures $ \entry ->
                Loader.judgeObservedAssertionThroughIn root "290.3" (PlanDoc.assertionIdentity entry)
                  >>= expectRefusal
              ByteString.writeFile (root </> "src" </> "changed.hs") "changed\n"
              forM_ entries $ \entry -> Loader.judgeFoundationAssertionIn root entry path >>= expectRefusal
              case entries of
                first : _ -> do
                  let earlier = first {PlanDoc.assertionOwner = "290.2"}
                  Loader.judgeFoundationAssertionWithCatalogueIn
                    [earlier]
                    (error "future scope must not read")
                    earlier
                    path
                    >>= expectRefusal
                [] -> assertFailure "missing inventory assignments"
              ByteString.writeFile (directory </> Record.inventoryScopeFileName) "malformed"
              forM_ entries $ \entry -> Loader.judgeFoundationAssertionIn root entry path >>= expectRefusal
        , testCase "Phase 290 inventory candidate requires the exact command and ten tests" $
            withSystemTempDirectory "jitml-inventory-evidence" $ \root -> do
              let command = "cabal test jitml-unit --test-options '-p \"Phase 290 assertion inventory\"'"
                  path = root </> Record.inventoryScopeFileName
                  names =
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
                  output namesSeen =
                    Text.unlines
                      ( [ Record.inventoryTestMarker <> digestOf 'a'
                        , "jitml-unit"
                        , "  Journal-derived status registry (Phase 288)"
                        , "    phase documents against the projection"
                        , "      Phase 290 assertion inventory"
                        ]
                          <> fmap (("        " <>) . (<> ": OK")) (take 7 namesSeen)
                          <> ["    jitml test writes validation records", "      Phase 290 assertion inventory"]
                          <> fmap (("        " <>) . (<> ": OK")) (drop 7 namesSeen)
                          <> ["All 10 tests passed (0.01s)"]
                      )
                  refusal = ["inventory validation record not written: exact selected test results were not observed"]
                  run reportedOutput = collectingReports $ \report ->
                    ValidationEvidence.writeValidationRecordsWith
                      report
                      (pure (Right fixtureStamp))
                      root
                      (Just (Right baselineFixture))
                      ( Report.appendInvocation
                          Report.emptyInvocationJournal
                          (Report.passedInvocation "jitml-unit" (transcriptFixture command reportedOutput ""))
                      )
              names @?= Record.inventoryScopeCaseNames
              assertBool "exact selected command" (Record.inventoryScopeCommandMatches JitmlUnit LinuxCPU command)
              assertBool
                "foreign lane refused"
                (not (Record.inventoryScopeCommandMatches JitmlUnit LinuxCUDA command))
              assertBool
                "full command refused"
                (not (Record.inventoryScopeCommandMatches JitmlUnit LinuxCPU "cabal test jitml-unit"))
              run (Text.replace (Record.inventoryTestMarker <> digestOf 'a' <> "\n") "" (output names))
                >>= (@?= ["inventory validation record not written: test executable identity was not observed"])
              doesFileExist path >>= (@?= False)
              run (output names) >>= (@?= [])
              bytes <- ByteString.readFile path
              case Record.admitValidationRecord bytes of
                Left err -> assertFailure ("expected admitted inventory candidate: " <> show err)
                Right record -> Record.validationRecordCommand record @?= command
              run (Text.replace "phase documents against the projection" "unrelated group" (output names))
                >>= (@?= refusal)
              doesFileExist path >>= (@?= False)
              run (output (take 9 names <> ["unrelated test"])) >>= (@?= refusal)
              doesFileExist path >>= (@?= False)
              run (output names) >>= (@?= [])
              run (output (take 9 names <> take 1 names)) >>= (@?= refusal)
              doesFileExist path >>= (@?= False)
              run "All 10 tests passed (0.01s)\n" >>= (@?= refusal)
              doesFileExist path >>= (@?= False)
        ]
    , testCase "Phase 290 numerical evidence writes, loads and refuses mismatches" $
        withSystemTempDirectory "jitml-numerical-evidence" $ \root -> do
          let directory = root </> "candidates"
              fixtures =
                [
                  ( Record.NumericalFixtures
                  , JitmlUnit
                  , "cabal test jitml-unit --test-options '-p \"Phase 290 numeric hardware\"'"
                  , 4 :: Int
                  )
                ,
                  ( Record.NumericalEvidence
                  , JitmlUnit
                  , "cabal test jitml-unit --test-options '-p \"Phase 290 numerical evidence\"'"
                  , 1
                  )
                ,
                  ( Record.NumericalBackend
                  , JitmlBackends
                  , "cabal test jitml-backends --test-options '-p linux-cpu -p representative'"
                  , 1
                  )
                ]
              run gate command output = collectingReports $ \report ->
                ValidationEvidence.writeValidationRecordsWith
                  report
                  (pure (Right fixtureStamp))
                  directory
                  (Just (Right baselineFixture))
                  ( Report.appendInvocation
                      Report.emptyInvocationJournal
                      (Report.passedInvocation (Record.renderValidationGate gate) (transcriptFixture command output ""))
                  )
          forM_ fixtures $ \(scope, gate, command, count) -> do
            assertBool
              "exact command accepted"
              (Record.numericalScopeCommandMatches scope gate LinuxCPU command)
            assertBool
              "other substrate rejected"
              (not (Record.numericalScopeCommandMatches scope gate LinuxCUDA command))
            run gate command ("All " <> tshow count <> " tests passed (0.01s)\n") >>= (@?= [])
            let source = directory </> Record.numericalScopeFileName scope
                destination = root </> Record.committedValidationDirectory </> Record.numericalScopeFileName scope
            createDirectoryIfMissing True (takeDirectory destination)
            copyFile source destination
          Loader.unexpectedValidationFiles (fmap Record.numericalScopeFileName Record.numericalScopes) @?= []
          loaded <- Loader.loadNumericalEvidenceIn root
          length loaded @?= 3
          let numericalIndex = Evidence.emptyEvidenceIndex {indexNumericalTranscripts = loaded}
          case Evidence.observeObligation numericalIndex NumericalSourceEpoch of
            Proven _ -> pure ()
            other -> assertFailure ("expected numerical epoch: " <> show other)
          let stale = Map.adjust (\item -> item {transcriptSource = Just otherStamp}) Record.NumericalBackend loaded
          case Evidence.observeObligation (numericalIndex {indexNumericalTranscripts = stale}) NumericalSourceEpoch of
            Unproven _ -> pure ()
            other -> assertFailure ("expected mixed epoch refusal: " <> show other)
          let wrong = mkRecord JitmlUnit LinuxCPU "cabal test jitml-unit" fixtureStamp passedEvidence
          case transcriptJudgement
            ( Loader.judgeNumericalTranscript
                Record.NumericalFixtures
                "fixture"
                (Loader.TranscriptAdmitted (digestOf 'd') wrong)
            ) of
            Unproven _ -> pure ()
            other -> assertFailure ("expected wrong command refusal: " <> show other)
          let numericCommand = "cabal test jitml-unit --test-options '-p \"Phase 290 numeric hardware\"'"
          reports <- run JitmlUnit numericCommand "All 0 tests passed (0.01s)\n"
          reports @?= ["numerical validation record not written: selected test count was not observed"]
          doesFileExist (directory </> Record.numericalScopeFileName Record.NumericalFixtures) >>= (@?= False)
          report <- Loader.loadProductStatusReportIn root
          statusOf report "290.1" @?= Just Active
          statusOf report "290.2" @?= Just Blocked
    , testCase "Phase 290 scoped evidence loader rejects absent, mismatched and failed records" $
        withSystemTempDirectory "jitml-bootstrap-load" $ \root -> do
          let bootstrapCommand = "cabal test jitml-unit --test-options '-p \"Phase 290 bootstrap\"'"
              fixtures =
                [
                  ( Record.BootstrapFixtures
                  , JitmlUnit
                  , bootstrapCommand
                  )
                ,
                  ( Record.BootstrapMissingIndex
                  , JitmlUnit
                  , "cabal test jitml-unit --test-options '-p \"missing current index is a bootstrap drift\"'"
                  )
                ,
                  ( Record.BootstrapWriter
                  , JitmlUnit
                  , "cabal test jitml-unit --test-options '-p \"Phase 290 scoped candidates\"'"
                  )
                ,
                  ( Record.BootstrapLoader
                  , JitmlUnit
                  , "cabal test jitml-unit --test-options '-p \"Phase 290 scoped evidence loader\"'"
                  )
                ,
                  ( Record.BootstrapBackend
                  , JitmlBackends
                  , "cabal test jitml-backends --test-options '-p linux-cpu -p representative'"
                  )
                ]
              path scope =
                root </> Record.committedValidationDirectory </> Record.bootstrapScopeFileName scope
              writeRecord scope record = do
                let destination = path scope
                createDirectoryIfMissing True (takeDirectory destination)
                ByteString.writeFile destination (Record.renderValidationRecord record)
              judge scope file = transcriptJudgement (Loader.judgeBootstrapTranscript scope "fixture" file)
              admitted = Loader.TranscriptAdmitted (digestOf 'd')
              correct =
                mkRecord
                  JitmlUnit
                  LinuxCPU
                  bootstrapCommand
                  fixtureStamp
                  passedEvidence
              wrong = mkRecord JitmlUnit LinuxCPU "cabal test jitml-unit" fixtureStamp passedEvidence
              failed =
                mkRecord
                  JitmlUnit
                  LinuxCPU
                  bootstrapCommand
                  fixtureStamp
                  (EvidenceNotRun "blocked" "fixture")
          case judge Record.BootstrapFixtures (admitted correct) of
            Proven _ -> pure ()
            other -> assertFailure ("expected scoped proof: " <> show other)
          forM_
            [ judge Record.BootstrapFixtures Loader.TranscriptAbsent
            , judge Record.BootstrapFixtures (admitted wrong)
            , judge Record.BootstrapFixtures (admitted failed)
            ]
            $ \case
              Unproven _ -> pure ()
              other -> assertFailure ("expected scoped refusal: " <> show other)
          empty <- Loader.loadBootstrapEvidenceIn root
          assertBool
            "all absent"
            (all (\e -> case transcriptJudgement e of Unproven _ -> True; _ -> False) (Map.elems empty))
          forM_ fixtures $ \(scope, gate, command) ->
            writeRecord scope (mkRecord gate LinuxCPU command fixtureStamp passedEvidence)
          loaded <- Loader.loadBootstrapEvidenceIn root
          length loaded @?= 5
          assertBool
            "all exact records admitted"
            (all (\e -> case transcriptJudgement e of Proven _ -> True; _ -> False) (Map.elems loaded))
          let scopeIndex = Evidence.emptyEvidenceIndex {indexBootstrapTranscripts = loaded}
              alterStamp stamp = Map.adjust (\e -> e {transcriptSource = Just stamp}) Record.BootstrapWriter loaded
          Loader.unexpectedValidationFiles (fmap Record.bootstrapScopeFileName Record.bootstrapScopes) @?= []
          case Evidence.observeObligation scopeIndex BootstrapSourceEpoch of
            Proven _ -> pure ()
            other -> assertFailure ("expected a single source epoch: " <> show other)
          forM_
            [ scopeIndex {indexBootstrapTranscripts = Map.delete Record.BootstrapWriter loaded}
            , scopeIndex {indexBootstrapTranscripts = alterStamp otherStamp}
            , scopeIndex {indexBootstrapTranscripts = alterStamp fixtureStamp {stampAlgorithm = 999}}
            ]
            $ \index -> case Evidence.observeObligation index BootstrapSourceEpoch of
              Unproven _ -> pure ()
              other -> assertFailure ("expected source epoch refusal: " <> show other)
          report <- Loader.loadProductStatusReportIn root
          statusOf report "290.1" @?= Just Done
          statusOf report "290.2" @?= Just Active
          reasonsOf report "290.1" @?= []
          index <- Text.IO.readFile "DEVELOPMENT_PLAN/ordered-execution-plan.md"
          phase <- Text.IO.readFile "DEVELOPMENT_PLAN/phase-290-ordered-plan-and-validation-foundation.md"
          let phasePath = "phase-290-ordered-plan-and-validation-foundation.md"
              planDirectory = root </> "DEVELOPMENT_PLAN"
              donePhase = phaseWithFixtureStatuses Done Active Blocked phase
          createDirectoryIfMissing True planDirectory
          Text.IO.writeFile (planDirectory </> "ordered-execution-plan.md") index
          Text.IO.writeFile (planDirectory </> phasePath) donePhase
          DocsCheck.checkCurrentPlanBootstrap root [phasePath] >>= (@?= [])
          ByteString.writeFile (path Record.BootstrapFixtures) "not a record"
          broken <- Loader.loadBootstrapEvidenceIn root
          case transcriptJudgement (broken Map.! Record.BootstrapFixtures) of
            Unproven _ -> pure ()
            other -> assertFailure ("expected malformed refusal: " <> show other)
          brokenReport <- Loader.loadProductStatusReportIn root
          statusOf brokenReport "290.1" @?= Just Active
          DocsCheck.checkCurrentPlanBootstrap root [phasePath] >>= \issues ->
            assertBool "done claim rejects broken evidence" (not (null issues))
    , testCase "Phase 290 scoped candidates use exact commands and reject missing test counts" $
        withSystemTempDirectory "jitml-bootstrap-record" $ \directory -> do
          let command = "cabal test jitml-unit --test-options '-p \"Phase 290 bootstrap\"'"
              journal output =
                Report.appendInvocation Report.emptyInvocationJournal $
                  Report.passedInvocation "jitml-unit" (transcriptFixture command output "")
              run output = collectingReports $ \report ->
                ValidationEvidence.writeValidationRecordsWith
                  report
                  (pure (Right fixtureStamp))
                  directory
                  (Just (Right baselineFixture))
                  (journal output)
              scoped =
                directory </> Record.bootstrapScopeFileName Record.BootstrapFixtures
          assertBool
            "exact selector"
            (Record.bootstrapScopeCommandMatches Record.BootstrapFixtures JitmlUnit LinuxCPU command)
          assertBool
            "other lane rejected"
            (not (Record.bootstrapScopeCommandMatches Record.BootstrapFixtures JitmlUnit LinuxCUDA command))
          assertBool
            "extra argument rejected"
            ( not
                ( Record.bootstrapScopeCommandMatches
                    Record.BootstrapFixtures
                    JitmlUnit
                    LinuxCPU
                    (command <> " --extra")
                )
            )
          assertBool
            "shell prefix rejected"
            ( not
                ( Record.bootstrapScopeCommandMatches
                    Record.BootstrapFixtures
                    JitmlUnit
                    LinuxCPU
                    ("env X=1 " <> command)
                )
            )
          run "All 6 tests passed (0.03s)\n" >>= (@?= [])
          doesFileExist scoped >>= (@?= True)
          bytes <- ByteString.readFile scoped
          assertBool
            "scoped record admits"
            (either (const False) (const True) (Record.admitValidationRecord bytes))
          reports <- run "All 0 tests passed (0.01s)\n"
          reports @?= ["scoped validation record not written: selected test count was not observed"]
          doesFileExist scoped >>= (@?= False)
          doesFileExist (directory </> Record.validationRecordFileName JitmlUnit LinuxCPU) >>= (@?= True)
    , testCase "every gate invocation becomes one record and other stanzas are skipped" $ do
        let built = ValidationEvidence.invocationRecords baselineFixture journalFixture
        length built @?= 5
        forM_ built $ \entry -> assertBool ("built: " <> show entry) (either (const False) (const True) entry)
    , testCase "a passed run keeps the digests of its streams, not the streams" $ do
        records <- requireRecords
        case List.find ((== JitmlUnit) . Record.validationRecordGate) records of
          Nothing -> assertFailure "no jitml-unit record"
          Just record -> do
            Record.validationRecordCommand record @?= "cabal test jitml-unit"
            Record.validationRecordSubstrate record @?= LinuxCPU
            Record.validationRecordExecutableSha256 record @?= digestOf 'e'
            Record.validationRecordSource record @?= fixtureStamp
            Record.validationRecordEvidence record
              @?= EvidencePassed
                (Record.sha256Hex (Text.Encoding.encodeUtf8 "All 3 tests passed\n"))
                (Record.sha256Hex "")
    , testCase "a failed run retains the exit code and both complete streams" $ do
        records <- requireRecords
        fmap
          Record.validationRecordEvidence
          (List.find ((== JitmlIntegration) . Record.validationRecordGate) records)
          @?= Just
            ( EvidenceFailed
                FailedEvidence
                  { failedExitCode = Just 3
                  , failedStdout = Just "out\n"
                  , failedStderr = Just "err\n"
                  , failedException = Nothing
                  }
            )
    , testCase "a runner exception keeps its text, and an unavailable stream stays unavailable" $ do
        records <- requireRecords
        fmap
          Record.validationRecordEvidence
          (List.find ((== JitmlBackends) . Record.validationRecordGate) records)
          @?= Just
            ( EvidenceFailed
                FailedEvidence
                  { failedExitCode = Nothing
                  , failedStdout = Nothing
                  , failedStderr = Just "partial"
                  , failedException = Just "the runner raised without exception text"
                  }
            )
    , testCase "a fail-fast suffix stays NotRun with the exact command that would have run" $ do
        records <- requireRecords
        let notRun = List.find ((== JitmlE2e) . Record.validationRecordGate) records
        fmap Record.validationRecordCommand notRun @?= Just "cabal test jitml-e2e"
        fmap Record.validationRecordEvidence notRun
          @?= Just (EvidenceNotRun "jitml-integration" "cabal test jitml-integration")
        fmap
          Record.validationRecordEvidence
          (List.find ((== JitmlModelConvergence) . Record.validationRecordGate) records)
          @?= Just (EvidenceNotRun "jitml-e2e" "journal: no journal was produced")
    , testCase "an entry the record constructor refuses is reported with its stanza" $ do
        let journal =
              Report.appendInvocation
                Report.emptyInvocationJournal
                (Report.passedInvocation "jitml-unit" (transcriptFixture "line\nbreak" "" ""))
        case ValidationEvidence.invocationRecords baselineFixture journal of
          [Left reason] -> assertBool "names the stanza" ("jitml-unit:" `Text.isPrefixOf` reason)
          other -> assertFailure ("expected one refusal, got " <> show other)
    , testCase "records are written per gate and substrate, and admit, with nothing reported" $
        withSystemTempDirectory "jitml-validation-write" $ \directory -> do
          reports <- collectingReports $ \report ->
            ValidationEvidence.writeValidationRecordsWith
              report
              (pure (Right fixtureStamp))
              directory
              (Just (Right baselineFixture))
              journalFixture
          reports @?= []
          written <- sort <$> listDirectory directory
          written
            @?= [ "jitml-backends.linux-cpu.json"
                , "jitml-e2e.linux-cpu.json"
                , "jitml-integration.linux-cpu.json"
                , "jitml-model-convergence.linux-cpu.json"
                , "jitml-unit.linux-cpu.json"
                ]
          forM_ written $ \name -> do
            bytes <- ByteString.readFile (directory </> name)
            assertBool
              (name <> " admits")
              (either (const False) (const True) (Record.admitValidationRecord bytes))
    , testCase "nothing is written, and the reason is reported, when the tree changed while the gates ran" $
        withSystemTempDirectory "jitml-validation-write" $ \directory -> do
          reports <- collectingReports $ \report ->
            ValidationEvidence.writeValidationRecordsWith
              report
              (pure (Right otherStamp))
              directory
              (Just (Right baselineFixture))
              journalFixture
          reports @?= ["validation records not written: the source tree changed while the gates ran"]
          listDirectory directory >>= (@?= [])
    , testCase
        "nothing is written when the stamp cannot be recomputed, the baseline failed, or no lane was selected"
        $ withSystemTempDirectory "jitml-validation-write"
        $ \directory -> do
          unreadable <- collectingReports $ \report ->
            ValidationEvidence.writeValidationRecordsWith
              report
              (pure (Left "unreadable"))
              directory
              (Just (Right baselineFixture))
              journalFixture
          unreadable @?= ["validation records not written: unreadable"]
          failedBaseline <- collectingReports $ \report ->
            ValidationEvidence.writeValidationRecordsWith
              report
              (pure (Right fixtureStamp))
              directory
              (Just (Left "no executable digest"))
              journalFixture
          failedBaseline @?= ["validation records not written: no executable digest"]
          noLane <- collectingReports $ \report ->
            ValidationEvidence.writeValidationRecordsWith
              report
              (pure (Right fixtureStamp))
              directory
              Nothing
              journalFixture
          noLane @?= []
          listDirectory directory >>= (@?= [])
    , testCase
        "an entry the record constructor refuses is skipped with its reason and the rest are still written"
        $ withSystemTempDirectory "jitml-validation-write"
        $ \directory -> do
          let journal =
                foldl
                  Report.appendInvocation
                  Report.emptyInvocationJournal
                  [ Report.passedInvocation "jitml-integration" (transcriptFixture "line\nbreak" "" "")
                  , Report.passedInvocation "jitml-unit" (transcriptFixture "cabal test jitml-unit" "ok\n" "")
                  ]
          reports <- collectingReports $ \report ->
            ValidationEvidence.writeValidationRecordsWith
              report
              (pure (Right fixtureStamp))
              directory
              (Just (Right baselineFixture))
              journal
          fmap (Text.takeWhile (/= ':')) reports @?= ["validation record skipped"]
          listDirectory directory >>= (@?= ["jitml-unit.linux-cpu.json"])
    , testCase "a record's stamp is the one taken before the run" $ do
        records <- requireRecords
        forM_ records $ \record -> Record.validationRecordSource record @?= stampAt baselineFixture
    , testGroup
        "an environment that changes the run is not a standing invocation"
        [ testCase "variables that drop tests or weaken them are named, sorted" $ do
            ValidationEvidence.runAlteringEnvironment [("TASTY_PATTERN", "$0 !~ /x/"), ("PATH", "/bin")]
              @?= ["TASTY_PATTERN"]
            ValidationEvidence.runAlteringEnvironment
              [("TASTY_TIMEOUT", "1s"), ("TASTY_QUICKCHECK_TESTS", "1"), ("TASTY_PATTERN", "p")]
              @?= ["TASTY_PATTERN", "TASTY_QUICKCHECK_TESTS", "TASTY_TIMEOUT"]
        , testCase "presentational variables, empty values, and unrelated variables are not" $
            ValidationEvidence.runAlteringEnvironment
              [ ("TASTY_COLOR", "never")
              , ("TASTY_HIDE_SUCCESSES", "true")
              , ("TASTY_NUM_THREADS", "4")
              , ("TASTY_ANSI_TRICKS", "false")
              , ("TASTY_PATTERN", "")
              , ("JITML_SUBSTRATE", "linux-cpu")
              , ("MY_TASTY_PATTERN", "x")
              ]
              @?= []
        , testCase "the baseline refuses to start under such an environment and names the variable" $
            withEnvironmentVariable "TASTY_PATTERN" "$0 !~ /Phase 276/" $ do
              baseline <- ValidationEvidence.captureValidationBaseline (Just LinuxCPU)
              case baseline of
                Just (Left reason) ->
                  assertBool "names the variable" ("TASTY_PATTERN" `Text.isInfixOf` reason)
                other ->
                  assertFailure
                    ("expected a refused baseline, got " <> show (fmap (either Just (const Nothing)) other))
        , testCase "an unflagged run still yields no baseline under such an environment" $
            withEnvironmentVariable "TASTY_PATTERN" "x" $ do
              baseline <- ValidationEvidence.captureValidationBaseline Nothing
              assertBool "no baseline" (null baseline)
        ]
    ]
 where
  requireRecords =
    case sequence (ValidationEvidence.invocationRecords baselineFixture journalFixture) of
      Left reason -> assertFailure (Text.unpack reason) >> pure []
      Right records -> pure records
  stampAt = ValidationEvidence.baselineSource

-- | Run an action with one environment variable set, restoring its previous value
-- (or absence) afterwards. The unit stanza reads no @TASTY_*@ variable after start-up,
-- so setting one here cannot change how the surrounding tests run.
withEnvironmentVariable :: String -> String -> IO a -> IO a
withEnvironmentVariable name value action =
  bracket
    (lookupEnv name <* setEnv name value)
    (maybe (unsetEnv name) (setEnv name))
    (const action)

-- ---------------------------------------------------------------------------
-- The thin Closure Status cap and the status report
-- ---------------------------------------------------------------------------

readmeWith :: Int -> Text
readmeWith bodyLines =
  Text.unlines
    ( ["# Plan", "", "## Standards", "", "## Closure Status"]
        <> replicate bodyLines "line"
        <> ["", "## Historical Current-Status Diary", "", "old narrative"]
    )

closureStatusCapTests :: TestTree
closureStatusCapTests =
  testGroup
    "thin Closure Status"
    [ testCase "the section length counts its heading and stops at the next level-two heading" $ do
        -- heading + 4 body lines + the blank line before the next heading
        PlanDoc.closureStatusSectionLength (readmeWith 4) @?= Just 6
        PlanDoc.closureStatusSectionLength "# Plan\n\n## Other\n" @?= Nothing
    , testCase "a section over the cap is a drift naming both numbers" $
        case DocsCheck.closureStatusDrifts (Just 5) "DEVELOPMENT_PLAN/README.md" (readmeWith 4) of
          [drift] -> do
            DocsCheck.driftKey drift @?= "closure-status.length"
            DocsCheck.driftPath drift @?= "DEVELOPMENT_PLAN/README.md"
            assertBool
              "the reason states the length and the cap"
              ( "6 lines" `Text.isInfixOf` DocsCheck.driftReason drift
                  && "cap of 5" `Text.isInfixOf` DocsCheck.driftReason drift
              )
          other -> assertFailure ("expected one drift, got " <> show other)
    , testCase "a section at or under the cap is accepted" $ do
        DocsCheck.closureStatusDrifts (Just 6) "README.md" (readmeWith 4) @?= []
        DocsCheck.closureStatusDrifts (Just 60) "README.md" (readmeWith 4) @?= []
    , testCase "a README with no Closure Status section is a drift once the cap is on" $
        fmap DocsCheck.driftKey (DocsCheck.closureStatusDrifts (Just 60) "README.md" "# Plan\n\n## Other\n")
          @?= ["closure-status.length"]
    , testCase "with the cap off nothing is enforced, however long the section is" $
        DocsCheck.closureStatusDrifts Nothing "README.md" (readmeWith 5000) @?= []
    , testCase "the cap is configured in one constant and the real README is checked against it" $ do
        content <- Text.IO.readFile ("DEVELOPMENT_PLAN" </> "README.md")
        DocsCheck.closureStatusDrifts PlanDoc.closureStatusLineCap "DEVELOPMENT_PLAN/README.md" content
          @?= []
        -- Whatever the cap is today, the real section is one the check can measure, so
        -- setting the constant enforces it on this README rather than on nothing.
        assertBool
          "the real README has a measurable Closure Status section"
          (isJust (PlanDoc.closureStatusSectionLength content))
    ]

statusReportRenderTests :: TestTree
statusReportRenderTests =
  testGroup
    "docs status report"
    [ testCase "renders the tally, legacy disclosure, open chain, verdict, and every unmet obligation" $ do
        let rendered = Evidence.renderStatusReport (PhaseStatus.projectHistoricalStatus todayIndex)
            renderedLines = Text.lines rendered
        take 5 renderedLines
          @?= [ "status: 62 Done / 1 Active / 0 Planned / 7 Blocked across 70 sprints"
              , "legacy attested: 62 sprint(s), frozen and shrink-only; legacy attestation never mints a Done"
              , "open chain: 278 -> 279 -> 280 -> 281 -> 282 -> 285 -> 288 -> 289"
              , "closure: refused (" <> countText rendered <> " unmet obligations)"
              , "docs check and check-code are computed when they run, never attested"
              ]
        assertBool "278.1 is listed Active" ("sprint 278.1 Active - " `Text.isInfixOf` rendered)
        assertBool
          "proven CUDA journal is listed as proven"
          ("  proven  lane-journal linux-cuda: cuda journal" `Text.isInfixOf` rendered)
        assertBool
          "stale CPU lane is listed as unmet"
          ("  unmet   lane-journal linux-cpu: stale: " `Text.isInfixOf` rendered)
        assertBool
          "the unresolved machine-observable context is listed"
          ("missing: Apple Silicon execution context" `Text.isInfixOf` rendered)
        assertBool
          "standing obligations are listed"
          ("standing obligations guard the closure verdict:" `Text.isInfixOf` rendered)
    , testCase "rendering is deterministic" $
        Evidence.renderStatusReport (PhaseStatus.projectHistoricalStatus todayIndex)
          @?= Evidence.renderStatusReport (PhaseStatus.projectHistoricalStatus todayIndex)
    , testCase "a closed report says so and still discloses its legacy sprints" $ do
        let rendered = Evidence.renderStatusReport (projectClosable allProvenIndex)
        assertBool
          "closed"
          ( "closure: closed on machine evidence (62 legacy-attested sprints disclosed)"
              `Text.isInfixOf` rendered
          )
        assertBool "no open chain" ("open chain: (none)" `Text.isInfixOf` rendered)
    ]
 where
  countText rendered =
    case [ Text.takeWhile (/= ' ') (Text.drop (Text.length "closure: refused (") line)
         | line <- Text.lines rendered
         , "closure: refused (" `Text.isPrefixOf` line
         ] of
      count : _ -> count
      [] -> "?"

-- ---------------------------------------------------------------------------
-- The one real-file admission test
-- ---------------------------------------------------------------------------

realFileTests :: TestTree
realFileTests =
  testGroup
    "committed evidence"
    [ testCase "the committed linux-cuda journal admits, and a contract-tampered copy is Stale" $ do
        input <-
          case [i | i <- Aggregate.productLaneInputs, productLaneInputSubstrate i == LinuxCUDA] of
            i : _ -> pure i
            [] -> assertFailure "no linux-cuda lane input is registered" >> fail "unreachable"
        bytes <- ByteString.readFile (productLaneInputPath input)
        case Loader.judgeLaneJournalBytes input bytes of
          Proven (evidence :| []) -> do
            evidenceSubject evidence @?= Text.pack (productLaneInputPath input)
            evidenceDigest evidence @?= Just (productLaneInputSha256 input)
          other -> assertFailure ("the committed CUDA journal did not admit: " <> show other)
        raw <- either failTest pure (eitherDecodeStrict' bytes)
        (rowId, originalDigest) <- firstRowFields raw
        let tampered = canonicalJournal (setFirstRowField "contract_sha256" (String zeroDigest) raw)
            repinned = input {productLaneInputSha256 = Record.sha256Hex tampered}
        assertBool "the mutation changed the bytes" (tampered /= bytes)
        -- The disk loader reads the same bytes from below a root and judges them the
        -- same way, and an absent journal is Missing rather than proven or skipped.
        withSystemTempDirectory "jitml-lane" $ \root -> do
          Loader.loadLaneJournalIn root input
            >>= (@?= (LinuxCUDA, unproven (Missing (Text.pack (productLaneInputPath input)))))
          writeTree root [(productLaneInputPath input, bytes)]
          Loader.loadLaneJournalIn root input
            >>= (@?= (LinuxCUDA, Loader.judgeLaneJournalBytes input bytes))
          writeTree root [(productLaneInputPath input, tampered)]
          Loader.loadLaneJournalIn root repinned
            >>= ( @?=
                    ( LinuxCUDA
                    , unproven (Stale ("linux-cuda " <> rowId <> " contract_sha256") originalDigest zeroDigest)
                    )
                )
        case Loader.judgeLaneJournalBytes repinned tampered of
          Unproven reasons ->
            -- Exactly one reason, typed Stale, carrying what the current projection
            -- requires (the untampered digest) and what the journal now carries.
            reasons
              @?= Stale ("linux-cuda " <> rowId <> " contract_sha256") originalDigest zeroDigest
              :| []
          Proven _ -> assertFailure "a journal issued under another contract was proven"
        -- The typed constructor is what the production reader produced.
        case Product.projectProductRows LinuxCUDA Product.allProductRows of
          Failure errors -> assertFailure (show errors)
          Success batch ->
            case Lane.admitProductLaneJournal (Record.sha256Hex tampered) batch tampered of
              Left errors ->
                errors
                  @?= Lane.ProductLaneJournalContractStale rowId originalDigest zeroDigest
                  :| []
              Right _ -> assertFailure "the reader admitted a contract-tampered journal"
    ]
 where
  canonicalJournal value = LazyByteString.toStrict (encode value) <> "\n"
  firstRowFields raw =
    case fieldOf "rows" raw of
      Just (Array rows) | Just row <- rows Vector.!? 0 ->
        case (fieldOf "row_id" row, fieldOf "contract_sha256" row) of
          (Just (String rowId), Just (String digest)) -> pure (rowId, digest)
          _ -> assertFailure "the first row has no row_id and contract_sha256" >> fail "unreachable"
      _ -> assertFailure "the journal has no rows" >> fail "unreachable"
  setFirstRowField field value raw =
    case fieldOf "rows" raw of
      Just (Array rows) ->
        setField
          "rows"
          (Array (Vector.imap (\index row -> if index == 0 then setField field value row else row) rows))
          raw
      _ -> raw

-- ---------------------------------------------------------------------------
-- The registry group (rewritten from the six-case test-local group)
-- ---------------------------------------------------------------------------

-- | Read each current catalogue phase document, in catalogue order. Historical
-- documents retain their original status and dependency narrative.
readPhaseDocuments :: IO [(PhaseEntry, Text)]
readPhaseDocuments =
  traverse
    (\phase -> (,) phase <$> Text.IO.readFile (entryPhaseDocument phase))
    PhaseStatus.currentStatusCatalogue

productPhaseStatusRegistryTests :: TestTree
productPhaseStatusRegistryTests =
  testGroup
    "Product phase status registry (Phase 221)"
    [ testCase "enumerates product phases 220 through 289" $ do
        PhaseStatus.historicalPhaseNumbers @?= [220 .. 289]
        PhaseStatus.validateHistoricalStatusCatalogue @?= []
        PhaseStatus.validateHistoricalPhaseStatuses
          (PhaseStatus.historicalPhaseStatuses (PhaseStatus.projectHistoricalStatus todayIndex))
          @?= []
    , testCase "the derived registry reproduces 62 Done / 1 Active / 0 Planned / 7 Blocked from evidence" $ do
        let report = PhaseStatus.projectHistoricalStatus todayIndex
        Evidence.statusCounts report
          @?= StatusCounts {countDone = 62, countActive = 1, countPlanned = 0, countBlocked = 7}
        [ status
          | (sprint, status) <- statuses report
          , sprint `elem` ["278.1", "279.1", "280.1", "281.1", "282.1", "285.1", "288.1", "289.1"]
          ]
          @?= [Active, Blocked, Blocked, Blocked, Blocked, Blocked, Blocked, Blocked]
    , testCase "the open chain 278 -> 279 -> 280 -> 281 -> 282 -> 285 -> 288 -> 289 is derived, not typed" $ do
        let report = PhaseStatus.projectHistoricalStatus todayIndex
        Evidence.openChain report
          @?= ["278.1", "279.1", "280.1", "281.1", "282.1", "285.1", "288.1", "289.1"]
        mapMaybe Evidence.sprintPhaseNumber (Evidence.openChain report)
          @?= [278, 279, 280, 281, 282, 285, 288, 289]
        -- With no evidence at all the chain is the same: nothing typed keeps it.
        Evidence.openChain (PhaseStatus.projectHistoricalStatus Evidence.emptyEvidenceIndex)
          @?= Evidence.openChain report
        -- And it moves with the evidence: proving 278.1 leaves 279.1 next.
        let progressed =
              PhaseStatus.projectHistoricalStatus
                todayIndex
                  { indexLanes = Map.fromList [(lane, proven "lane") | lane <- allSubstrates]
                  , indexAggregate = Just (proven "aggregate")
                  , indexTranscripts =
                      Map.singleton (JitmlUnit, LinuxCPU) (TranscriptEvidence (proven "unit") (Just fixtureStamp))
                  }
        -- 278.1 still lacks observed criterion/live evidence, so the chain
        -- head does not move on lane journals alone.
        take 1 (Evidence.openChain progressed) @?= ["278.1"]
    , testCase "completing Phase 278 cannot close the reopened behavioral detector or start Phase 280" $ do
        let report = PhaseStatus.projectHistoricalStatus allProvenIndex
        statusOf report "278.1" @?= Just Done
        statusOf report "279.1" @?= Just Active
        statusOf report "280.1" @?= Just Blocked
        take 1 (Evidence.openChain report) @?= ["279.1"]
        assertBool
          "passing existing gates cannot prove the absent behavioral detector"
          ( External "Behavioral output-dependence detector and positive/negative validation"
              `elem` reasonsOf report "279.1"
          )
    , testCase "fresh Apple evidence cannot close unresolved supervised anchors" $ do
        let report =
              PhaseStatus.projectHistoricalStatus
                allProvenIndex
                  { indexPhase278Contexts = Map.delete SupervisedCriterionContext (indexPhase278Contexts allProvenIndex)
                  }
        statusOf report "278.1" @?= Just Active
        statusOf report "280.1" @?= Just Blocked
        assertBool
          "the independent anchor review remains an owned unmet obligation"
          ( Missing "Independent supervised convergence-anchor review"
              `elem` reasonsOf report "278.1"
          )
    , testCase "fresh journals do not replace generic RL live validation" $ do
        let report =
              PhaseStatus.projectHistoricalStatus
                allProvenIndex
                  { indexPhase278Contexts = Map.delete GenericRlLiveContext (indexPhase278Contexts allProvenIndex)
                  }
        statusOf report "278.1" @?= Just Active
        assertBool
          "the generic RL live validation remains an owned unmet obligation"
          ( Missing "Live generic RL CLI and daemon validation"
              `elem` reasonsOf report "278.1"
          )
    , testCase "reports incomplete while any product sprint is open" $ do
        let open = PhaseStatus.historicalPhaseStatuses (PhaseStatus.projectHistoricalStatus todayIndex)
            closed = PhaseStatus.historicalPhaseStatuses (projectClosable allProvenIndex)
        assertBool "today's evidence leaves sprints open" (not (PhaseStatus.productPhasesDone open))
        assertBool "all-proven evidence completes every sprint" (PhaseStatus.productPhasesDone closed)
        assertBool
          "one unproven sprint again leaves the registry incomplete"
          ( not
              ( PhaseStatus.productPhasesDone
                  ( PhaseStatus.historicalPhaseStatuses
                      ( projectClosable
                          allProvenIndex {indexLanes = Map.delete LinuxCPU (indexLanes allProvenIndex)}
                      )
                  )
              )
          )
    , testCase
        "matches the sprint Status headers in phase documents and the evidence committed in the worktree"
        $ do
          report <- Loader.loadProductStatusReportIn "."
          documents <- readPhaseDocuments
          DocsCheck.statusProjectionDrifts report [(phase, Just content) | (phase, content) <- documents]
            @?= []
    , testCase "every dependency edge is forward-only (rule M(a))" $ do
        documents <- readPhaseDocuments
        forM_ documents $ \(_, content) ->
          forM_ (PlanDoc.parsePlanSprintFacts content) $ \facts ->
            forM_ (PlanDoc.psfBlockedBy facts) $ \reference ->
              assertBool
                ( Text.unpack (PlanDoc.psfId facts)
                    <> " declares a backward Blocked-by edge to higher-numbered "
                    <> Text.unpack reference
                )
                (PlanDoc.compareDottedId reference (PlanDoc.psfId facts) == LT)
    , testCase "every sprint declares a concrete validation gate" $ do
        documents <- readPhaseDocuments
        forM_ documents $ \(_, content) ->
          forM_ (PlanDoc.parsePlanSprintFacts content) $ \facts ->
            assertBool
              (Text.unpack (PlanDoc.psfId facts) <> " has no non-empty ### Validation gate")
              (PlanDoc.psfHasValidationGate facts)
    , testCase "no sprint validation requires both accelerators (rule M(b))" $ do
        documents <- readPhaseDocuments
        forM_ documents $ \(_, content) ->
          forM_ (PlanDoc.parsePlanSprintFacts content) $ \facts ->
            assertBool
              ( Text.unpack (PlanDoc.psfId facts)
                  <> " validation names both a linux-cuda and an apple-silicon lane"
              )
              (not (PlanDoc.psfValidationNamesCuda facts && PlanDoc.psfValidationNamesApple facts))
    , testCase
        "every phase document satisfies the plan-structure rules and cites a closure section it contains"
        $ do
          report <- Loader.loadProductStatusReportIn "."
          documents <- readPhaseDocuments
          forM_ documents $ \(phase, content) -> do
            let projections =
                  [ p | p <- reportProjections report, projectionSprint p `elem` fmap entrySprintId (entrySprints phase)
                  ]
            fmap PlanDoc.issueKey (PlanDoc.currentPlanDocumentIssues projections content) @?= []
    ]

-- ---------------------------------------------------------------------------
-- The composed docs check, run over a fixture repository
-- ---------------------------------------------------------------------------

-- | A plan document that says what a projection derives: the status word in the
-- three places the parser reads, the upstream sprints a Blocked sprint waits on,
-- remaining work when Active, the gate lines a sprint owns, and the closure section
-- a legacy sprint cites. @claimed@ is the status the document asserts, which a
-- lying-header case sets to something the evidence does not derive.
planDocumentFor :: PhaseEntry -> SprintProjection -> SprintStatus -> Text
planDocumentFor phase projection claimed =
  renderDoc
    baseDoc
      { docPhase = entryPhaseNumber phase
      , docTitle = entryPhaseTitle phase
      , docSprint = projectionSprint projection
      , docStatus = word
      , docHeading = word
      , docPhaseState = word
      , docBlockedBy =
          if claimed == Blocked
            then Just ("**Blocked by**: " <> blockers)
            else Nothing
      , docRemaining =
          if claimed == Active
            then Just ["- Land the evidence."]
            else Nothing
      , docValidation = ["```bash"] <> gateLines <> ["```"]
      , docSections = [Evidence.citedSection citation | claimed == Done, Just citation <- [legacyCitation]]
      }
 where
  word = Evidence.renderSprintStatus claimed
  checked =
    case projectionBasis projection of
      BasisEvidence _ obligations -> obligations
      BasisLegacy _ -> []
  legacyCitation =
    case projectionBasis projection of
      BasisLegacy citation -> Just citation
      BasisEvidence _ _ -> Nothing
  awaited = [upstream | (Evidence.UpstreamSprint upstream, Unproven _) <- checked]
  blockers
    | null awaited = "an external prerequisite"
    | otherwise = Text.intercalate ", " ["Sprint `" <> upstream <> "`" | upstream <- awaited]
  gateLines =
    case [ "docker compose run --rm jitml jitml test "
             <> Record.renderValidationGate gate
             <> " --"
             <> renderSubstrate lane
         | (obligation, _) <- checked
         , Just (gate, lane) <- [gateOf obligation]
         ] of
      [] -> ["docker compose run --rm jitml jitml docs check"]
      gates -> gates
  gateOf (GateTranscript gate lane) = Just (gate, lane)
  gateOf (StandingGate gate lane) = Just (gate, lane)
  gateOf _ = Nothing

-- | Every catalogue phase's document, agreeing with the report.
planTreeFor :: StatusReport -> [(FilePath, ByteString)]
planTreeFor report =
  [ ( entryPhaseDocument phase
    , Text.Encoding.encodeUtf8 (planDocumentFor phase projection (projectionStatus projection))
    )
  | phase <- PhaseStatus.historicalStatusCatalogue
  , projection <- reportProjections report
  , projectionSprint projection `elem` fmap entrySprintId (entrySprints phase)
  ]

-- | The catalogue entry of a product phase.
phaseEntryFor :: Int -> PhaseEntry
phaseEntryFor number =
  case [phase | phase <- PhaseStatus.historicalStatusCatalogue, entryPhaseNumber phase == number] of
    phase : _ -> phase
    [] -> error ("the catalogue has no phase " <> show number)

-- | The projection of one sprint of a report.
projectionOf :: StatusReport -> Text -> SprintProjection
projectionOf report sprint =
  case [p | p <- reportProjections report, projectionSprint p == sprint] of
    found : _ -> found
    [] -> error ("the report has no sprint " <> Text.unpack sprint)

-- | A fixture repository whose phase documents agree with the projection of the
-- real catalogue over the evidence committed in it (none). The action receives the
-- root and the projection.
withPlanTree :: (FilePath -> StatusReport -> IO a) -> IO a
withPlanTree action =
  withSystemTempDirectory "jitml-docs-check" $ \root -> do
    report <- Loader.loadHistoricalStatusReportIn root
    writeTree root (planTreeFor report)
    action root report

-- | The production check pointed at a fixture root, reading that root's evidence.
fixtureEnvironment :: FilePath -> DocsCheckEnvironment
fixtureEnvironment root =
  DocsCheckEnvironment
    { docsRoot = root
    , docsClosureStatusLineCap = Nothing
    , docsCatalogueProblems = PhaseStatus.validateHistoricalStatusCatalogue
    , docsStatusCatalogue = PhaseStatus.historicalStatusCatalogue
    , docsStatusReport = Loader.loadHistoricalStatusReportIn root
    }

-- | The drift families the status projection owns. The composed check also reports
-- generated-section, metadata, and link drifts, and a fixture tree holds none of
-- the files those compare with, so those are noise here and every assertion
-- filters them out.
statusDriftFamilies :: [Text]
statusDriftFamilies =
  [ "status-projection."
  , "plan-structure."
  , "status-catalogue."
  , "validation-record."
  , "closure-claim."
  , "closure-status."
  ]

statusDrifts :: [DocsCheck.DocsDrift] -> [DocsCheck.DocsDrift]
statusDrifts drifts =
  [ drift
  | drift <- drifts
  , any (`Text.isPrefixOf` DocsCheck.driftKey drift) statusDriftFamilies
  ]

driftKeysOf :: [DocsCheck.DocsDrift] -> [Text]
driftKeysOf = fmap DocsCheck.driftKey . statusDrifts

claimDocumentPath :: FilePath
claimDocumentPath = "documents/engineering/product_completion_contract.md"

claimDocument :: (FilePath, ByteString)
claimDocument =
  (claimDocumentPath, Text.Encoding.encodeUtf8 (Text.unlines ["# Claim", "", productionReadyClaim]))

docsCheckCompositionTests :: TestTree
docsCheckCompositionTests =
  testGroup
    "docs check composition"
    [ testCase "missing current index is a bootstrap drift" $
        withPlanTree $ \root _ -> do
          drifts <- DocsCheck.checkDocsWith (fixtureEnvironment root)
          let bootstrap = filter ((== "current-plan.bootstrap") . DocsCheck.driftKey) drifts
          fmap DocsCheck.driftReason bootstrap @?= ["missing current plan index"]
    , testCase "a tree whose plan documents agree with the projection has no status drift" $
        withPlanTree $ \root report -> do
          Evidence.statusCounts report
            @?= StatusCounts {countDone = 62, countActive = 1, countPlanned = 0, countBlocked = 7}
          length (planTreeFor report) @?= 70
          drifts <- DocsCheck.checkDocsWith (fixtureEnvironment root)
          driftKeysOf drifts @?= []
    , testCase "a closure claim is refused through the composed check while the verdict is refused" $
        withPlanTree $ \root report -> do
          assertBool "the fixture verdict refuses" (isRefusedVerdict (reportVerdict report))
          writeTree root [claimDocument]
          drifts <- DocsCheck.checkDocsWith (fixtureEnvironment root)
          case statusDrifts drifts of
            [drift] -> do
              DocsCheck.driftKey drift @?= "closure-claim.production-ready"
              DocsCheck.driftPath drift @?= claimDocumentPath
              assertBool
                "the reason names the refused verdict"
                ("closure is refused" `Text.isInfixOf` DocsCheck.driftReason drift)
            other -> assertFailure ("expected exactly one closure-claim drift, got " <> show other)
    , testCase "the same claim passes when the report the check consumes is closed" $
        withPlanTree $ \root _ -> do
          writeTree root [claimDocument]
          let closed = projectClosable allProvenIndex
          assertBool "the closed fixture closes" (not (isRefusedVerdict (reportVerdict closed)))
          drifts <-
            DocsCheck.checkDocsWith (fixtureEnvironment root) {docsStatusReport = pure closed}
          filter (Text.isPrefixOf "closure-claim." . DocsCheck.driftKey) drifts @?= []
    , testCase "a lying phase header is reported against its document through the composed check" $
        withPlanTree $ \root report -> do
          let phase = phaseEntryFor 289
              lying = planDocumentFor phase (projectionOf report "289.1") Done
          writeTree root [(entryPhaseDocument phase, Text.Encoding.encodeUtf8 lying)]
          drifts <- DocsCheck.checkDocsWith (fixtureEnvironment root)
          case statusDrifts drifts of
            [drift] -> do
              DocsCheck.driftKey drift @?= "status-projection.289.1"
              DocsCheck.driftPath drift @?= entryPhaseDocument phase
              assertBool
                "the drift says Done without proof"
                ("Done without proof" `Text.isInfixOf` DocsCheck.driftReason drift)
            other -> assertFailure ("expected exactly one status drift, got " <> show other)
    , testCase "a phase document missing from the tree is a drift, not a skipped comparison" $
        withPlanTree $ \root _ -> do
          removeFile (root </> entryPhaseDocument (phaseEntryFor 285))
          drifts <- DocsCheck.checkDocsWith (fixtureEnvironment root)
          driftKeysOf drifts @?= ["status-projection.285.1"]
    , testCase "a plan document the catalogue does not list is reported" $
        withPlanTree $ \root _ -> do
          writeTree root [("DEVELOPMENT_PLAN/phase-290-unlisted.md", "# Phase 290: Unlisted\n")]
          drifts <- DocsCheck.checkDocsWith (fixtureEnvironment root)
          case statusDrifts drifts of
            [drift] -> do
              DocsCheck.driftKey drift @?= "status-catalogue.unregistered-phase-290"
              DocsCheck.driftPath drift @?= "DEVELOPMENT_PLAN/phase-290-unlisted.md"
            other -> assertFailure ("expected exactly one coverage drift, got " <> show other)
    , testCase "a misnamed validation record is reported and a hidden file is not" $
        withPlanTree $ \root _ -> do
          writeTree
            root
            [ (Record.committedValidationDirectory </> ".gitkeep", "")
            , (Record.committedValidationDirectory </> "notes.txt", "scratch\n")
            ]
          drifts <- DocsCheck.checkDocsWith (fixtureEnvironment root)
          case statusDrifts drifts of
            [drift] -> do
              DocsCheck.driftKey drift @?= "validation-record.notes.txt"
              DocsCheck.driftPath drift @?= Record.committedValidationDirectory </> "notes.txt"
            other -> assertFailure ("expected exactly one validation-record drift, got " <> show other)
    , testCase "the Closure Status cap is enforced through the composed check only when it is set" $
        withPlanTree $ \root _ -> do
          Text.IO.writeFile (root </> "DEVELOPMENT_PLAN" </> "README.md") (readmeWith 30)
          let environmentWith cap = (fixtureEnvironment root) {docsClosureStatusLineCap = cap}
          over <- DocsCheck.checkDocsWith (environmentWith (Just 10))
          case statusDrifts over of
            [drift] -> do
              DocsCheck.driftKey drift @?= "closure-status.length"
              DocsCheck.driftPath drift @?= "DEVELOPMENT_PLAN/README.md"
            other -> assertFailure ("expected exactly one length drift, got " <> show other)
          off <- DocsCheck.checkDocsWith (environmentWith Nothing)
          driftKeysOf off @?= []
          within <- DocsCheck.checkDocsWith (environmentWith (Just 100))
          driftKeysOf within @?= []
    , testCase "a catalogue problem is reported through the composed check, against the catalogue's file" $
        withPlanTree $ \root _ -> do
          let problem = "duplicate sprint id: 901.1"
          drifts <-
            DocsCheck.checkDocsWith (fixtureEnvironment root) {docsCatalogueProblems = [problem]}
          case statusDrifts drifts of
            [drift] -> do
              DocsCheck.driftKey drift @?= "status-catalogue.duplicate-sprint-id--901-1"
              DocsCheck.driftPath drift @?= "src/JitML/Product/PhaseStatus.hs"
              DocsCheck.driftReason drift @?= problem
              assertBool
                "the remedy points at the catalogue"
                ("src/JitML/Product/PhaseStatus.hs" `Text.isInfixOf` DocsCheck.docsDriftRemedy drift)
            other -> assertFailure ("expected exactly one catalogue drift, got " <> show other)
    , testCase "catalogue problems become drifts whose key is a bounded slug of the problem" $ do
        DocsCheck.catalogueProblemDrifts [] @?= []
        let long = Text.replicate 8 "legacy attestation is frozen "
        fmap DocsCheck.driftKey (DocsCheck.catalogueProblemDrifts ["a: b", long])
          @?= [ "status-catalogue.a--b"
              , "status-catalogue." <> Text.take 60 (Text.replace " " "-" long)
              ]
    , testCase
        "the production environment reads the working directory, the configured cap, and the committed evidence"
        $ do
          docsRoot DocsCheck.productionDocsEnvironment @?= "."
          docsClosureStatusLineCap DocsCheck.productionDocsEnvironment @?= PlanDoc.closureStatusLineCap
          docsCatalogueProblems DocsCheck.productionDocsEnvironment
            @?= PhaseStatus.validateCurrentStatusCatalogue
          docsStatusCatalogue DocsCheck.productionDocsEnvironment @?= PhaseStatus.currentStatusCatalogue
          produced <- docsStatusReport DocsCheck.productionDocsEnvironment
          expected <- Loader.loadProductStatusReport
          produced @?= expected
          -- The entry point every caller uses is the composed check under that environment.
          fromEntry <- DocsCheck.checkDocs
          fromEnvironment <- DocsCheck.checkDocsWith DocsCheck.productionDocsEnvironment
          fromEntry @?= fromEnvironment
    ]

-- ---------------------------------------------------------------------------
-- The loader's disk seam, over temporary repository trees
-- ---------------------------------------------------------------------------

-- | The committed path of a validation record, relative to the repository root.
transcriptRelativePath :: ValidationGate -> Substrate -> FilePath
transcriptRelativePath gate substrate =
  Record.committedValidationDirectory </> Record.validationRecordFileName gate substrate

-- | A repository tree holding exactly the given files, plus the code roots when
-- 'baseTree' is among them.
withTree :: [(FilePath, ByteString)] -> (FilePath -> IO a) -> IO a
withTree files action =
  withSystemTempDirectory "jitml-evidence" $ \root -> writeTree root files >> action root

-- | The stamp the code roots of 'baseTree' digest to.
treeStamp :: SourceStamp
treeStamp = sourceStampFromFiles baseTree

-- | A passed record of the standing command, made against @stamp@.
standingRecordAt :: SourceStamp -> Record.ValidationRecord
standingRecordAt stamp =
  mkRecord JitmlUnit LinuxCPU (standingCommand JitmlUnit LinuxCPU) stamp passedEvidence

-- | A record file placed where the committed validation directory expects the
-- record for @(gate, substrate)@.
committedRecordAt :: ValidationGate -> Substrate -> ByteString -> (FilePath, ByteString)
committedRecordAt gate substrate bytes = (transcriptRelativePath gate substrate, bytes)

-- | The unit gate's record as the loader sees it.
unitGate :: Obligation
unitGate = GateTranscript JitmlUnit LinuxCPU

unitStanding :: Obligation
unitStanding = StandingGate JitmlUnit LinuxCPU

-- | The registered lane input of a substrate.
registeredLaneInput :: Substrate -> ProductLaneInput
registeredLaneInput lane =
  case [input | input <- Aggregate.productLaneInputs, productLaneInputSubstrate input == lane] of
    input : _ -> input
    [] -> error ("no registered lane input for " <> show lane)

-- | Ordinary checked selection/generation DATA with current full55 contracts.
-- The journal marker is deliberately replaced by same-length different bytes,
-- so actual registered loading must stop at FILE identity before journal or
-- review admission. No successfully admitted lane capability is manufactured.
writeRegisteredJournalMismatchFixture :: FilePath -> Substrate -> IO (Text, Text, Text)
writeRegisteredJournalMismatchFixture root lane = do
  batch <- case Product.projectProductRows lane Product.allProductRows of
    Failure errors -> failTest (show errors)
    Success projected -> pure projected
  let contracts = Registered.currentLaneRowContracts batch
      expectedJournal = "registered journal A\n"
      actualJournal = "registered journal B\n"
      expectedJournalSha = Record.sha256Hex expectedJournal
      actualJournalSha = Record.sha256Hex actualJournal
      journalPath = RegistrationData.laneGenerationJournalPath lane expectedJournalSha
  contractSet <- either (failTest . show) pure (RegistrationData.laneRowContractsSha256 contracts)
  let reviewForScope scope =
        let prefix =
              "DEVELOPMENT_PLAN/attestations/phase278-20261015-mac-validation/criterion-reviews/"
                <> stampSha256 fixtureStamp
                <> "/"
                <> renderSubstrate lane
                <> "/"
                <> scope
                <> "/"
         in RegistrationData.LaneReviewIdentityData
              (RegistrationData.SelectedLaneFileData (prefix <> "selection.cbor") (digestOf 'c') 1)
              (RegistrationData.SelectedLaneFileData (prefix <> "receipt.cbor") (digestOf 'd') 1)
              contractSet
      fixtureGeneration =
        RegistrationData.LaneGenerationData
          lane
          fixtureStamp
          ( RegistrationData.SelectedLaneFileData
              journalPath
              expectedJournalSha
              (fromIntegral (ByteString.length expectedJournal))
          )
          contracts
          (reviewForScope "supervised")
          (reviewForScope "native")
  generationBytes <-
    either (failTest . show) pure (RegistrationData.encodeLaneGenerationData fixtureGeneration)
  let generationSha = Record.sha256Hex generationBytes
      generationPath = RegistrationData.laneGenerationPath generationSha
      fixtureSelection =
        RegistrationData.LaneRegistrationData
          lane
          [ RegistrationData.LaneRegistrationEntryData
              0
              Nothing
              ( RegistrationData.SelectedLaneFileData
                  generationPath
                  generationSha
                  (fromIntegral (ByteString.length generationBytes))
              )
          ]
  selectionBytes <-
    either (failTest . show) pure (RegistrationData.encodeLaneRegistrationData fixtureSelection)
  ByteString.length actualJournal @?= ByteString.length expectedJournal
  assertBool "registered journal mutation changed SHA" (actualJournalSha /= expectedJournalSha)
  writeTree
    root
    [ (RegistrationData.laneRegistrationPath lane, selectionBytes)
    , (Text.unpack generationPath, generationBytes)
    , (Text.unpack journalPath, actualJournal)
    ]
  pure (journalPath, expectedJournalSha, actualJournalSha)

loaderDiskTests :: TestTree
loaderDiskTests =
  testGroup
    "the loader reads committed evidence below a root"
    [ testCase "an empty tree: every lane, the aggregate, every transcript, and the ledger are Missing" $
        withTree [] $ \directory -> do
          root <- canonicalizePath directory
          index <- Loader.loadEvidenceIndexIn root
          Map.toList (indexLanes index)
            @?= List.sortOn
              fst
              [ ( lane
                , unproven (Missing (Text.pack (RegistrationData.laneRegistrationPath lane)))
                )
              | lane <- allSubstrates
              ]
          case indexAggregate index of
            Just (Unproven reasons) ->
              NonEmpty.toList reasons
                @?= [ Missing (Text.pack Aggregate.productAggregatePath)
                    , Missing (Text.pack (RegistrationData.laneRegistrationPath LinuxCPU))
                    ]
            other -> assertFailure ("expected an unproven aggregate, got " <> show other)
          Map.size (indexTranscripts index) @?= 30
          forM_ (Map.toList (indexTranscripts index)) $ \((gate, lane), evidence) -> do
            transcriptJudgement evidence
              @?= unproven (Missing (Text.pack (transcriptRelativePath gate lane)))
            transcriptSource evidence @?= Nothing
          indexCurrentSource index @?= Left "missing code root: app"
          indexPendingControls index @?= Just pendingProductionControls
          indexLedger index
            @?= Just (unproven (Missing (Text.pack Loader.legacyLedgerPath)))
    , testCase "a complete code tree is digested below the root it is read from" $
        withTree baseTree $ \root -> do
          index <- Loader.loadEvidenceIndexIn root
          indexCurrentSource index @?= Right treeStamp
    , testCase
        "a committed passed record proves its gate, and the standing gate for the tree it ran against"
        $ withTree
          (baseTree <> [committedRecordAt JitmlUnit LinuxCPU (recordBytes (standingRecordAt treeStamp))])
        $ \root -> do
          index <- Loader.loadEvidenceIndexIn root
          let expected =
                Proven
                  ( EvidenceRef
                      { evidenceSubject = Text.pack (transcriptRelativePath JitmlUnit LinuxCPU)
                      , evidenceDigest = Just (Record.sha256Hex (recordBytes (standingRecordAt treeStamp)))
                      }
                      :| []
                  )
          Evidence.observeObligation index unitGate @?= expected
          Evidence.observeObligation index unitStanding @?= expected
          fmap transcriptSource (Map.lookup (JitmlUnit, LinuxCPU) (indexTranscripts index))
            @?= Just (Just treeStamp)
          -- Only the gate that was committed is proven.
          Evidence.observeObligation index (GateTranscript JitmlNegativeControls LinuxCPU)
            @?= unproven (Missing (Text.pack (transcriptRelativePath JitmlNegativeControls LinuxCPU)))
    , testCase "a record made for another tree still proves its gate but no longer the standing gate"
        $ withTree
          (baseTree <> [committedRecordAt JitmlUnit LinuxCPU (recordBytes (standingRecordAt otherStamp))])
        $ \root -> do
          index <- Loader.loadEvidenceIndexIn root
          case Evidence.observeObligation index unitGate of
            Proven _ -> pure ()
            Unproven reasons -> assertFailure ("the historical transcript was refused: " <> show reasons)
          Evidence.observeObligation index unitStanding
            @?= unproven (Stale "source tree" (stampSha256 treeStamp) (stampSha256 otherStamp))
    , testGroup
        "a committed record that does not prove is refused with its own reason"
        [ testCase label $
            withTree (baseTree <> [committedRecordAt JitmlUnit LinuxCPU bytes]) $ \root -> do
              index <- Loader.loadEvidenceIndexIn root
              forM_ [unitGate, unitStanding] $ \obligation ->
                case Evidence.observeObligation index obligation of
                  Unproven (reason :| []) ->
                    assertBool
                      (label <> ": unexpected reason " <> show reason)
                      (matches reason)
                  other -> assertFailure (label <> ": expected one unmet reason, got " <> show other)
        | (label, bytes, matches) <- refusedRecords
        ]
    , testCase
        "a lane journal that is not the pinned one is Mismatched, never proven, and an absent one is Missing"
        $ do
          let cuda = registeredLaneInput LinuxCUDA
              cpu = registeredLaneInput LinuxCPU
          withTree [(productLaneInputPath cuda, "not the pinned journal\n")] $ \directory -> do
            root <- canonicalizePath directory
            -- The explicit historical reader retains the original pinned-byte
            -- Mismatched/Missing contract; a legacy file is never a registration.
            (_, legacyCuda) <- Loader.loadLaneJournalIn root cuda
            case legacyCuda of
              Unproven (Mismatched detail :| []) ->
                assertBool
                  "the pin is named"
                  (productLaneInputSha256 cuda `Text.isInfixOf` detail)
              other -> assertFailure ("expected Mismatched, got " <> show other)
            Loader.loadLaneJournalIn root cpu
              >>= (@?= (LinuxCPU, unproven (Missing (Text.pack (productLaneInputPath cpu)))))
            index <- Loader.loadEvidenceIndexIn root
            forM_ [LinuxCPU, LinuxCUDA] $ \lane ->
              Map.lookup lane (indexLanes index)
                @?= Just (unproven (Missing (Text.pack (RegistrationData.laneRegistrationPath lane))))
            (journalPath, expectedJournalSha, actualJournalSha) <-
              writeRegisteredJournalMismatchFixture root LinuxCUDA
            mismatched <- Loader.loadEvidenceIndexIn root
            Map.lookup LinuxCUDA (indexLanes mismatched)
              @?= Just (unproven (Stale journalPath expectedJournalSha actualJournalSha))
    , testCase
        "a retained aggregate is read from the tree: another pin is Stale, and nothing is proven without the lanes"
        $ do
          let pinOf = productLaneInputSha256 . registeredLaneInput
              retained =
                aggregateWithSources
                  [ ("linux-cpu", pinOf LinuxCPU)
                  , ("linux-cuda", digestOf '9')
                  , ("apple-silicon", pinOf AppleSilicon)
                  ]
          withTree [(Aggregate.productAggregatePath, retained)] $ \directory -> do
            root <- canonicalizePath directory
            -- Preserve the exact ordinary legacy-pin comparison without claiming
            -- these DATA pins are actually admitted current registered lanes.
            case Loader.judgeAggregate
              Aggregate.productAggregatePath
              Aggregate.productLaneInputs
              ( Left
                  ( ProductAggregationIOFailure
                      (productLaneInputPath (registeredLaneInput LinuxCPU))
                      "missing fixture lane"
                      :| []
                  )
              )
              (Right retained) of
              Unproven reasons -> do
                assertBool
                  "the embedded pin is stale against the registered one"
                  ( Stale
                      "linux-cuda journal pin embedded in the retained aggregate"
                      (pinOf LinuxCUDA)
                      (digestOf '9')
                      `elem` reasons
                  )
                assertBool
                  "the missing lane journal is reported, so the aggregate cannot be proven"
                  ( Missing (Text.pack (productLaneInputPath (registeredLaneInput LinuxCPU)))
                      `elem` reasons
                  )
                assertBool
                  "the retained file itself was found"
                  (Missing (Text.pack Aggregate.productAggregatePath) `notElem` reasons)
              other -> assertFailure ("expected an unproven aggregate, got " <> show other)
            index <- Loader.loadEvidenceIndexIn root
            case indexAggregate index of
              Just (Unproven reasons) -> do
                assertBool
                  "unadmitted legacy pins cannot replace current registrations"
                  (Mismatched "retained aggregate names an unregistered lane linux-cuda" `elem` reasons)
                assertBool
                  "missing current CPU registration refuses the aggregate"
                  (Missing (Text.pack (RegistrationData.laneRegistrationPath LinuxCPU)) `elem` reasons)
                assertBool
                  "the actual retained aggregate FILE was found"
                  (Missing (Text.pack Aggregate.productAggregatePath) `notElem` reasons)
              other -> assertFailure ("expected an unproven registered aggregate, got " <> show other)
    , testGroup
        "the legacy ledger"
        [ testCase "rows in Pending Removal keep the ledger Incomplete"
            $ withTree
              [(Loader.legacyLedgerPath, Text.Encoding.encodeUtf8 (ledgerWith ["| a | b |", "| c | d |"]))]
            $ \root -> do
              index <- Loader.loadEvidenceIndexIn root
              case indexLedger index of
                Just (Unproven (Incomplete detail :| [])) ->
                  assertBool "the row count is stated" ("2 row(s)" `Text.isInfixOf` detail)
                other -> assertFailure ("expected Incomplete, got " <> show other)
        , testCase "an empty table proves the ledger, with the file digest as the pointer" $ do
            let bytes = Text.Encoding.encodeUtf8 (ledgerWith [])
            withTree [(Loader.legacyLedgerPath, bytes)] $ \root -> do
              index <- Loader.loadEvidenceIndexIn root
              indexLedger index
                @?= Just
                  ( Proven
                      ( EvidenceRef
                          { evidenceSubject = Text.pack Loader.legacyLedgerPath <> " has no Pending Removal row"
                          , evidenceDigest = Just (Record.sha256Hex bytes)
                          }
                          :| []
                      )
                  )
        ]
    , testCase "the committed validation directory is listed below the root, hidden files included" $ do
        withTree
          [ (Record.committedValidationDirectory </> "notes.txt", "x")
          , (Record.committedValidationDirectory </> ".gitkeep", "")
          ]
          (Loader.listCommittedValidationFilesIn >=> (@?= [".gitkeep", "notes.txt"]))
        withTree [] (Loader.listCommittedValidationFilesIn >=> (@?= []))
    , testCase "the rooted aggregate reader is the production reader at the working-directory root" $ do
        rooted <- Loader.loadProductAggregationIn "."
        production <- Aggregate.loadProductAggregation
        rooted @?= production
    , testCase "underRoot leaves a path untouched at the working-directory root and nests it otherwise" $ do
        Loader.underRoot "." "DEVELOPMENT_PLAN/x.json" @?= "DEVELOPMENT_PLAN/x.json"
        Loader.underRoot "/tmp/tree" "DEVELOPMENT_PLAN/x.json" @?= "/tmp/tree/DEVELOPMENT_PLAN/x.json"
    ]
 where
  ledgerWith rows =
    Text.unlines
      ( ["## Pending Removal", "", "Prose.", "", "| Item | Location |", "|------|----------|"]
          <> rows
          <> ["", "## Completed", ""]
      )

-- | Committed record files that must not prove the unit gate, each with the reason
-- constructor and text the loader must give.
refusedRecords :: [(String, ByteString, Unmet -> Bool)]
refusedRecords =
  [
    ( "a failed run is FailedRun"
    , recordBytes
        ( mkRecord
            JitmlUnit
            LinuxCPU
            (standingCommand JitmlUnit LinuxCPU)
            treeStamp
            ( EvidenceFailed
                FailedEvidence
                  { failedExitCode = Just 1
                  , failedStdout = Just "1 out of 900 tests failed\n"
                  , failedStderr = Just ""
                  , failedException = Nothing
                  }
            )
        )
    , \case FailedRun detail -> "exit 1" `Text.isInfixOf` detail; _ -> False
    )
  ,
    ( "a gate that never ran is Incomplete"
    , recordBytes
        ( mkRecord
            JitmlUnit
            LinuxCPU
            (standingCommand JitmlUnit LinuxCPU)
            treeStamp
            (EvidenceNotRun "jitml-integration" "cabal test jitml-integration exited 1")
        )
    , \case Incomplete detail -> "jitml-integration" `Text.isInfixOf` detail; _ -> False
    )
  ,
    ( "a record of another gate filed under this name is Mismatched"
    , recordBytes
        ( mkRecord
            JitmlIntegration
            LinuxCPU
            (standingCommand JitmlUnit LinuxCPU)
            treeStamp
            passedEvidence
        )
    , \case Mismatched detail -> "records gate jitml-integration" `Text.isInfixOf` detail; _ -> False
    )
  ,
    ( "a record of a focused run is Mismatched: not the standing invocation"
    , recordBytes
        ( mkRecord
            JitmlUnit
            LinuxCPU
            "cabal test jitml-unit --test-options '-p Journal'"
            treeStamp
            passedEvidence
        )
    , \case Mismatched detail -> "not the standing invocation" `Text.isInfixOf` detail; _ -> False
    )
  ,
    ( "bytes that are not JSON are Mismatched"
    , "not json\n"
    , \case Mismatched detail -> "malformed" `Text.isInfixOf` detail; _ -> False
    )
  ,
    ( "a record that is not in canonical form is Mismatched"
    , recordBytes (standingRecordAt treeStamp) <> " "
    , \case Mismatched detail -> "canonical" `Text.isInfixOf` detail; _ -> False
    )
  ]

-- ---------------------------------------------------------------------------
-- The production entry points: jitml test and jitml docs status
-- ---------------------------------------------------------------------------

-- | The environment variable that turns this test binary into a @jitml@
-- executable. The entry-point cases run the real command line as a child of this
-- binary, in a fixture repository and with a fake @cabal@ on its @PATH@, so nothing
-- about the test process (its working directory, @PATH@, or standard streams) is
-- touched and the production parse, dispatch, and command code are what run.
cliWorkerVariable :: String
cliWorkerVariable = "JITML_UNIT_CLI_WORKER"

-- | The unit driver's @main@ wrapper: as a worker the binary runs the production
-- @main@ on its own arguments, otherwise it runs the test driver.
withCliWorker :: IO () -> IO ()
withCliWorker testDriver =
  lookupEnv cliWorkerVariable >>= \case
    Just "1" -> App.main
    _ -> testDriver

-- | How a child @jitml@ ended and what it wrote.
data CliRun = CliRun
  { cliExit :: ExitCode
  , cliStdout :: Text
  , cliStderr :: Text
  }
  deriving stock (Eq, Show)

-- | Run @jitml <args>@ as a child of this binary in @root@, with @pathPrefix@ (if
-- any) first on its @PATH@.
runCliChild :: FilePath -> Maybe FilePath -> [Text] -> IO CliRun
runCliChild root pathPrefix args = do
  executable <- getExecutablePath
  original <- Text.pack . fromMaybe "" <$> lookupEnv "PATH"
  let path = maybe original (\directory -> Text.pack directory <> ":" <> original) pathPrefix
      environment =
        subprocessEnvOverrideAndRemove
          [(Text.pack cliWorkerVariable, "1"), ("PATH", path)]
          []
  outcome <-
    runStreaming
      environment
      (subprocess executable args) {subprocessWorkingDirectory = Just root}
  pure $
    case outcome of
      ProcessSucceeded transcript ->
        CliRun ExitSuccess (processTranscriptStdout transcript) (processTranscriptStderr transcript)
      ProcessFailed failure ->
        CliRun
          (processFailureExitCode failure)
          (processFailureStdout failure)
          (processFailureStderr failure)

-- | A fake @cabal@ installed the way ghcup installs the real one: a versioned
-- executable and a @cabal@ link to it, so the path @jitml test@ resolves and records
-- is the versioned file. The script runs in the repository, as cabal does. The
-- action receives the directory to put first on @PATH@.
withFakeCabal :: [Text] -> (FilePath -> IO a) -> IO a
withFakeCabal scriptLines action =
  withSystemTempDirectory "jitml-fake-cabal" $ \directory -> do
    let versioned = directory </> "cabal-9.9.9"
    Text.IO.writeFile versioned (Text.unlines ("#!/bin/sh" : scriptLines))
    permissions <- getPermissions versioned
    setPermissions versioned (setOwnerExecutable True permissions)
    createFileLink "cabal-9.9.9" (directory </> "cabal")
    action directory

-- | A repository tree @jitml test@ can run in: the code roots the source digest
-- reads, and the real @cabal.project@ because the report card reads its knobs.
withTestRepository :: (FilePath -> IO a) -> IO a
withTestRepository action = do
  cabalProject <- ByteString.readFile "cabal.project"
  withTree (filter ((/= "cabal.project") . fst) baseTree <> [("cabal.project", cabalProject)]) action

candidateRecordPath :: FilePath -> FilePath
candidateRecordPath root = root </> Record.candidateValidationDirectory </> "jitml-unit.linux-cpu.json"

-- | Read and admit the candidate record @jitml test@ left for the unit gate.
readCandidateRecord :: FilePath -> IO (ByteString, Record.ValidationRecord)
readCandidateRecord root = do
  bytes <- ByteString.readFile (candidateRecordPath root)
  record <- either (assertFailure . show) pure (Record.admitValidationRecord bytes)
  pure (bytes, record)

-- | Commit the candidate record into the tree, as the person closing a sprint does.
commitCandidateRecord :: FilePath -> IO ()
commitCandidateRecord root = do
  createDirectoryIfMissing True (root </> Record.committedValidationDirectory)
  copyFile
    (candidateRecordPath root)
    (root </> transcriptRelativePath JitmlUnit LinuxCPU)

entryPointTests :: TestTree
entryPointTests =
  testGroup
    "production entry points"
    [ testCase
        "jitml test on a lane leaves a passed record that admits, and once committed the loader proves the gate"
        $ withTestRepository
        $ \root ->
          withFakeCabal ["echo 'fake cabal ran'", "exit 0"] $ \shim -> do
            run <- runCliChild root (Just shim) ["test", "jitml-unit", "--linux-cpu"]
            cliExit run @?= ExitSuccess
            -- Writing the record leaves the report card as it was.
            forM_ ["  jitml-unit: PASS", "    status: passed", "      fake cabal ran"] $ \cardLine ->
              assertBool
                ("the report card lacks " <> show cardLine <> ": " <> Text.unpack (cliStdout run))
                (cardLine `elem` Text.lines (cliStdout run))
            (_, record) <- readCandidateRecord root
            Record.validationRecordGate record @?= JitmlUnit
            Record.validationRecordSubstrate record @?= LinuxCPU
            stamp <- stampIn root
            Record.validationRecordSource record @?= stamp
            Record.validationRecordEvidence record
              @?= EvidencePassed (Record.sha256Hex "fake cabal ran\n") (Record.sha256Hex "")
            -- The command names the versioned cabal a ghcup link resolves to.
            case Text.words (Record.validationRecordCommand record) of
              executable : arguments -> do
                takeFileName (Text.unpack executable) @?= "cabal-9.9.9"
                arguments @?= ["test", "jitml-unit"]
              [] -> assertFailure "the record has an empty command"
            -- Committed, that record proves the gate and, for this tree, the standing gate.
            commitCandidateRecord root
            index <- Loader.loadEvidenceIndexIn root
            forM_ [unitGate, unitStanding] $ \obligation ->
              case Evidence.observeObligation index obligation of
                Proven _ -> pure ()
                Unproven reasons -> assertFailure ("the committed record did not prove it: " <> show reasons)
    , testCase "a failing gate exits 1 as before, and its record keeps the exit code and both streams" $
        withTestRepository $ \root ->
          withFakeCabal ["echo 'fake stdout'", "echo 'fake stderr' >&2", "exit 7"] $ \shim -> do
            run <- runCliChild root (Just shim) ["test", "jitml-unit", "--linux-cpu"]
            cliExit run @?= ExitFailure 1
            forM_ ["  jitml-unit: FAIL", "    status: failed", "    exit: 7"] $ \cardLine ->
              assertBool
                ("the report card lacks " <> show cardLine <> ": " <> Text.unpack (cliStdout run))
                (cardLine `elem` Text.lines (cliStdout run))
            assertBool
              ("the failure is still reported on standard error: " <> Text.unpack (cliStderr run))
              ("subprocess failed:" `Text.isInfixOf` cliStderr run)
            (_, record) <- readCandidateRecord root
            Record.validationRecordEvidence record
              @?= EvidenceFailed
                FailedEvidence
                  { failedExitCode = Just 7
                  , failedStdout = Just "fake stdout\n"
                  , failedStderr = Just "fake stderr\n"
                  , failedException = Nothing
                  }
            commitCandidateRecord root
            index <- Loader.loadEvidenceIndexIn root
            case Evidence.observeObligation index unitGate of
              Unproven (FailedRun detail :| []) ->
                assertBool "the exit status is stated" ("exit 7" `Text.isInfixOf` detail)
              other -> assertFailure ("expected FailedRun, got " <> show other)
    , testCase "a run that selects no lane writes no record" $
        withTestRepository $ \root ->
          withFakeCabal ["exit 0"] $ \shim -> do
            run <- runCliChild root (Just shim) ["test", "jitml-unit"]
            cliExit run @?= ExitSuccess
            doesDirectoryExist (root </> Record.candidateValidationDirectory) >>= (@?= False)
    , testCase
        "a tree edited while the gate ran writes no record, says why, and leaves the exit status alone"
        $ withTestRepository
        $ \root ->
          withFakeCabal ["echo '-- edited while the gate ran' >> src/JitML/A.hs", "exit 0"] $ \shim -> do
            run <- runCliChild root (Just shim) ["test", "jitml-unit", "--linux-cpu"]
            cliExit run @?= ExitSuccess
            doesFileExist (candidateRecordPath root) >>= (@?= False)
            assertBool
              ("the reason is reported on standard error: " <> Text.unpack (cliStderr run))
              ( "validation records not written: the source tree changed while the gates ran"
                  `Text.isInfixOf` cliStderr run
              )
    , testCase "jitml docs status prints the derived tally, the open chain, and the unmet obligations" $
        withTree [] $ \root -> do
          run <- runCliChild root Nothing ["docs", "status"]
          cliExit run @?= ExitSuccess
          let outputLines = Text.lines (cliStdout run)
          take 1 outputLines
            @?= ["status: 0 Done / 1 Active / 0 Planned / 138 Blocked across 139 sprints"]
          assertBool
            "the open chain is derived and printed"
            (any ("open chain: 290 -> 290 -> 290 -> 291" `Text.isPrefixOf`) outputLines)
          assertBool
            "an unmet obligation carries its evidence pointer"
            ( any
                ( "  unmet   bootstrap-transcript BootstrapFixtures: missing: DEVELOPMENT_PLAN/attestations/validation/scoped-290-1-bootstrap.json"
                    `Text.isPrefixOf`
                )
                outputLines
            )
    ]

-- ---------------------------------------------------------------------------
-- Everything
-- ---------------------------------------------------------------------------

journalDerivedStatusTests :: TestTree
journalDerivedStatusTests =
  testGroup
    "Journal-derived status registry (Phase 288)"
    [ statusRelationTests
    , unmetConstructorTests
    , standingFreshnessTests
    , closureGuardTests
    , planDocTests
    , catalogueTests
    , loaderMappingTests
    , validationRecordTests
    , sourceDigestTests
    , jitmlTestRecordTests
    , closureStatusCapTests
    , statusReportRenderTests
    , docsCheckCompositionTests
    , loaderDiskTests
    , entryPointTests
    , realFileTests
    ]

-- Fixture lookups fail as assertions instead of throwing a partial-list error.
fixtureFirst :: [a] -> IO a
fixtureFirst values = case values of
  value : _ -> pure value
  [] -> assertFailure "expected a non-empty catalogue fixture" >> fail "unreachable"
