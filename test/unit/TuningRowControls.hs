{-# LANGUAGE OverloadedStrings #-}

-- | Controls for bounded complete single-row tuning readiness (Phase 302.2).
-- The row is the real exact-spec tuning run, executed as an owned child of this
-- test binary under a deadline with bounded capture; impact is read from the real
-- source tree; provenance is compared across real runs; and the complete
-- unfiltered hyperparameter stanza record is admitted against the current source.
module TuningRowControls
  ( completeRow
  , changeImpact
  , fullStanza
  , provenance
  )
where

import Control.Exception (finally)
import Control.Monad (void)
import Data.ByteString qualified as ByteString
import Data.Text (Text)
import Data.Text qualified as Text
import Data.Text.IO qualified as Text.IO
import System.Directory (doesFileExist)
import System.Environment (getExecutablePath)
import System.IO.Temp (withSystemTempDirectory)
import Test.Tasty (TestTree, testGroup)
import Test.Tasty.HUnit (assertBool, assertFailure, testCase, (@?=))

import JitML.Numerics.MlpDevice (pureReferenceMlpDevice)
import JitML.Product.ChangeImpact
import JitML.Product.SourceDigest (computeSourceStampIn)
import JitML.Product.ValidationRecord
import JitML.Sub.OwnedFamily
import JitML.Sub.Subprocess (subprocess)
import JitML.Sub.TerminalOutcome
import JitML.Substrate (Substrate (LinuxCPU))
import JitML.Tune.Catalog qualified as Tune
import JitML.Tune.Provenance
import TuningFixture
  ( fixtureConfig
  , fixtureProblem
  , fixtureSpec
  , fixtureTrainSet
  , fixtureValidationSet
  )

limits :: Int -> OperationalLimits
limits bytes = either (error . show) id (mkOperationalLimits bytes bytes 20000000 1000000)

-- | Run a child under the owned boundary with a deadline; return its terminal
-- outcome and its complete capture.
runRow :: Int -> [Text] -> IO (TerminalOutcome, Text, Text)
runRow deadlineMicros args = do
  executable <- getExecutablePath
  withSystemTempDirectory "jitml-tuning-row" $ \directory -> do
    family <- launchOwned (limits 4000000) directory (subprocess executable args)
    ( do
        observed <- observeWithDeadline deadlineMicros family
        result <- waitOwned family
        pure (observedOutcome observed, resultStdout result, resultStderr result)
      )
      `finally` (retireOwned family >> void (waitOwned family))

-- | A complete row exited successfully and its capture shows at least one case ran.
rowComplete :: TerminalOutcome -> Text -> Bool
rowComplete outcome capture =
  outcome == CompletedSuccess
    && any ranCases (Text.lines capture)
 where
  ranCases line = case Text.stripPrefix "All " line of
    Just rest -> case Text.words rest of
      count : "tests" : "passed" : _ -> count /= "0"
      _ -> False
    Nothing -> False

runShell :: Text -> IO (TerminalOutcome, Text, Text)
runShell script =
  withSystemTempDirectory "jitml-tuning-row-shell" $ \directory -> do
    family <- launchOwned (limits 4000000) directory (subprocess "sh" ["-c", script])
    ( do
        observed <- observeWithDeadline 60000000 family
        result <- waitOwned family
        pure (observedOutcome observed, resultStdout result, resultStderr result)
      )
      `finally` (retireOwned family >> void (waitOwned family))

completeRow :: TestTree
completeRow =
  testGroup
    "Phase 302.2 115.2.v2.row"
    [ testCase "retained assertion control" $ do
        -- The complete exact-spec tuning row, run as an owned child inside its envelope.
        (outcome, out, _) <- runRow 120000000 ["-p", "/Phase 302.1 278.1.rem.tuning-memory/"]
        outcome @?= CompletedSuccess
        assertBool
          "the child's capture shows the row passed"
          ("OK" `Text.isInfixOf` out && "All 1 tests passed" `Text.isInfixOf` out)
        -- The same envelope with a missed deadline is a timeout, not a success.
        (late, _, _) <- runRow 1 ["-p", "/Phase 302.1 278.1.rem.tuning-memory/"]
        late @?= OperationalTimeout
        -- A row that selects nothing exits zero ("All 0 tests passed"), so a zero
        -- exit alone is not a complete row: at least one case must have run.
        (none, noneOut, _) <- runRow 120000000 ["-p", "/Phase 999.9 no such row/"]
        none @?= CompletedSuccess
        assertBool "an empty selection is not a complete row" (not (rowComplete none noneOut))
        assertBool "the real row is a complete row" (rowComplete outcome out)
        -- A genuinely failing child keeps its own outcome and capture.
        (failed, failOut, failErr) <- runShell "echo partial; echo broken >&2; exit 3"
        failed @?= ChildFailure 3
        (failOut, failErr) @?= ("partial\n", "broken\n")
        assertBool "a failed row is not complete" (not (rowComplete failed failOut))
    ]

changeImpact :: TestTree
changeImpact =
  testGroup
    "Phase 302.2 115.2.v2.impact"
    [ testCase "retained assertion control" $ do
        graph <- scanModuleGraph "src"
        assertBool "the real tree was read" (length graph > 100)
        -- The Phase 302.1 change to the tuning catalogue reaches both supervised paths.
        let affected = affectedSupervisedPaths graph ["JitML.Tune.Catalog"]
        affected @?= ["JitML.Tune.Command", "JitML.Product.Publisher.Tuning"]
        -- A leaf with no tuning dependents names no supervised path.
        affectedSupervisedPaths graph ["JitML.Product.Prospective"] @?= []
        -- Every named path has a rerun selector that exists in the hyperparameter stanza.
        stanza <- Text.IO.readFile "test/hyperparameter/Main.hs"
        mapM_
          ( \path -> case rerunSelectorFor path of
              Nothing -> assertFailure ("no rerun selector for " <> Text.unpack path)
              Just selector -> assertBool ("selector exists: " <> Text.unpack selector) (selector `Text.isInfixOf` stanza)
          )
          affected
        -- The import parser reads qualified and plain imports of project modules only.
        parseImports
          "import Data.Text (Text)\nimport JitML.Tune.Catalog qualified as Tune\nimport JitML.Sub.OwnedFamily\n"
          @?= ["JitML.Tune.Catalog", "JitML.Sub.OwnedFamily"]
        moduleNameOfPath "src" "src/JitML/Tune/Catalog.hs" @?= "JitML.Tune.Catalog"
    ]

fullStanza :: TestTree
fullStanza =
  testGroup
    "Phase 302.2 115.2.v3.full"
    [ testCase "retained assertion control" $ do
        -- The complete unfiltered stanza was run on the real CPU substrate for the
        -- current source; its record is admitted and its selection is not filtered.
        let path = candidateValidationDirectory <> "/" <> validationRecordFileName JitmlHyperparameter LinuxCPU
        present <- doesFileExist path
        assertBool ("run `jitml test jitml-hyperparameter --linux-cpu` first: " <> path) present
        bytes <- ByteString.readFile path
        record <-
          either
            (assertFailure . Text.unpack . renderValidationRecordError)
            pure
            (admitValidationRecord bytes)
        validationRecordGate record @?= JitmlHyperparameter
        let command = validationRecordCommand record
        assertBool
          "the command names the hyperparameter stanza"
          ("jitml-hyperparameter" `Text.isInfixOf` command)
        mapM_
          ( \filtered ->
              assertBool
                ("unfiltered command lacks " <> Text.unpack filtered)
                (not (filtered `Text.isInfixOf` command))
          )
          ["--test-options", "-p ", "--match", "--pattern"]
        case validationRecordEvidence record of
          EvidencePassed _ _ -> pure ()
          other -> assertFailure ("the full stanza did not pass: " <> show other)
        current <- computeSourceStampIn "."
        either (assertFailure . Text.unpack) (\stamp -> validationRecordSource record @?= stamp) current
        -- The real selected-device witness accompanies it.
        device <-
          doesFileExist (candidateValidationDirectory <> "/jitml-hyperparameter.linux-cpu.device.json")
        assertBool "the tuning device observation is retained" device
    ]

provenance :: TestTree
provenance =
  testGroup
    "Phase 302.2 115.2.d3.provenance"
    [ testCase "retained assertion control" $ do
        let spec = fixtureSpec 4 2
            run =
              Tune.trialObjectiveResultsWithDeviceForExecutionSpec
                pureReferenceMlpDevice
                31
                spec
                fixtureProblem
                fixtureConfig
                fixtureTrainSet
                (fixtureValidationSet 0)
        first <- run >>= either (assertFailure . Text.unpack) pure
        second <- run >>= either (assertFailure . Text.unpack) pure
        let expected = provenanceOf spec first
        -- A repeated run preserves objective, order, budget, seed and artifacts exactly.
        compareProvenance expected (provenanceOf spec second) @?= Right ()
        provObjective expected @?= "valLoss"
        provTrialOrder expected @?= [0 .. 3]
        provSeed expected @?= 31
        -- Each silent alteration is named.
        compareProvenance expected expected {provTrialOrder = reverse (provTrialOrder expected)}
          @?= Left OrderChanged
        compareProvenance expected expected {provBudgets = fmap (+ 1) (provBudgets expected)}
          @?= Left BudgetChanged
        compareProvenance expected expected {provSeed = 32} @?= Left SeedChanged
        compareProvenance expected expected {provCeiling = provCeiling expected + 1} @?= Left CeilingChanged
        compareProvenance expected expected {provObjective = "valAcc"} @?= Left ObjectiveChanged
        compareProvenance expected expected {provTrials = 5} @?= Left TrialCountChanged
        -- A different dataset changes the artifact identity even though the plan is the same.
        shifted <-
          Tune.trialObjectiveResultsWithDeviceForExecutionSpec
            pureReferenceMlpDevice
            31
            spec
            fixtureProblem
            fixtureConfig
            fixtureTrainSet
            (fixtureValidationSet 1)
            >>= either (assertFailure . Text.unpack) pure
        compareProvenance expected (provenanceOf spec shifted) @?= Left ArtifactChanged
    ]
