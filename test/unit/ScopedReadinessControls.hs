{-# LANGUAGE OverloadedStrings #-}

-- | One sprint may require several independently retained test gates. None
-- may be replaced by another gate's success or by a duplicate receipt.
module ScopedReadinessControls (tests, barVerdicts, catalogue, onPolicy) where

import Codec.CBOR.Encoding qualified as CBOR
import Codec.CBOR.Write qualified as CBOR
import Codec.Serialise qualified as Serialise
import Data.Foldable (for_)
import Data.List.NonEmpty (NonEmpty (..))
import Data.Map.Strict qualified as Map
import Data.Text (Text)
import Data.Text qualified as Text
import Test.Tasty (TestTree, testGroup)
import Test.Tasty.HUnit (assertBool, assertFailure, testCase, (@?=))

import JitML.Product.Convergence (ConvergenceBar (..))
import JitML.Product.ExternalBars qualified as Bars
import JitML.Product.PlanDoc qualified as PlanDoc
import JitML.Product.StatusEvidence (Derived (..), EvidenceRef (..), Unmet (..))
import JitML.Product.StatusLoader
  ( combineScopedControlResults
  , judgePlannedTransferPlan
  , judgePlannedTransferPlanWith
  , plannedTransferredCatalogue
  )
import JitML.Product.ValidationRecord
  ( SelectionScope (..)
  , ValidationGate (..)
  , renderValidationGate
  , selectionScopeLiteralPatterns
  , selectionScopeOption
  , selectionScopes
  , selectionScopesForTargets
  )
import JitML.Substrate (Substrate (LinuxCPU, LinuxCUDA))
import JitML.Training.Budget qualified as Budget

scopes :: [SelectionScope]
scopes =
  [ scope JitmlUnit "unit.json"
  , scope JitmlSlCanonicals "sl.json"
  , scope JitmlIntegration "live.json"
  ]
 where
  scope gate record =
    SelectionScope gate "303.2" record (record <> ".selection") "owned controls" [["owned", "case"]]

passed :: Text -> Derived
passed name = Proven (EvidenceRef name Nothing :| [])

results :: [(FilePath, Derived)]
results = [("unit.json", passed "unit"), ("sl.json", passed "sl"), ("live.json", passed "live")]

assertRefused :: Map.Map Text Derived -> IO ()
assertRefused values = case Map.lookup "303.2" values of
  Just (Unproven _) -> pure ()
  value -> assertFailure ("incomplete or ambiguous scopes were not refused: " <> show value)

tests :: TestTree
tests =
  testGroup
    "Phase 303.2 required scope admission"
    [ testCase "the registered readiness contract requires unit ordering and both actual rows" $ do
        let actual = filter ((== "303.2") . selectionScopeSprint) selectionScopes
        fmap selectionScopeGate actual @?= [JitmlUnit, JitmlSlCanonicals, JitmlIntegration]
        fmap (length . selectionScopeCases) actual @?= [114, 5, 2]
        [ fmap (Text.intercalate ".") (selectionScopeCases scopeValue)
          | scopeValue <- actual
          , selectionScopeGate scopeValue == JitmlIntegration
          ]
          @?= [
                [ "jitml-integration.Phase 303.2 affected supervised rows.Tiny ImageNet retains five real prescribed outcomes and exact served index zero"
                , "jitml-integration.Phase 303.2 affected supervised rows.CIFAR-100 retains five real prescribed outcomes and exact served index zero"
                ]
              ]
    , testCase "candidate invalidation uses each gate and its exact selector" $ do
        for_ (filter ((== "303.2") . selectionScopeSprint) selectionScopes) $ \scopeValue -> do
          let gate = renderValidationGate (selectionScopeGate scopeValue)
              option = selectionScopeOption scopeValue
          selectionScopesForTargets [gate] option @?= [scopeValue]
          selectionScopesForTargets [] option @?= []
          selectionScopesForTargets [gate] (option <> " ") @?= []
          for_ (filter (/= gate) ["jitml-unit", "jitml-sl-canonicals", "jitml-integration"]) $ \other ->
            selectionScopesForTargets [other] option @?= []
    , testCase "all three independently identified gates are required" $ do
        Map.lookup "303.2" (combineScopedControlResults scopes results)
          @?= Just (Proven (EvidenceRef "unit" Nothing :| [EvidenceRef "sl" Nothing, EvidenceRef "live" Nothing]))
        for_ results $ \(missing, _) ->
          assertRefused (combineScopedControlResults scopes (filter ((/= missing) . fst) results))
    , testCase "a later success cannot overwrite an earlier failed gate" $ do
        let failed = Unproven (FailedRun "unit failure" :| [])
            actual = ("unit.json", failed) : filter ((/= "unit.json") . fst) results
        Map.lookup "303.2" (combineScopedControlResults scopes actual) @?= Just failed
        Map.lookup "303.2" (combineScopedControlResults scopes (reverse actual)) @?= Just failed
    , testCase "duplicate result identities cannot supply a missing gate" $ do
        let duplicates = [("unit.json", passed "first"), ("unit.json", passed "second")]
        assertRefused (combineScopedControlResults scopes duplicates)
        assertRefused (combineScopedControlResults scopes (results <> duplicates))
    , testCase "configured scopes cannot share one record identity" $ do
        let duplicateRecords = [value {selectionScopeRecordFile = "shared.json"} | value <- scopes]
        assertRefused (combineScopedControlResults duplicateRecords [("shared.json", passed "shared")])
    , testCase "unregistered result identities are rejected" $
        assertRefused
          (combineScopedControlResults scopes (results <> [("borrowed.json", passed "borrowed")]))
    , testCase "success in another sprint cannot replace a required gate" $ do
        let other = SelectionScope JitmlUnit "other-owner" "other.json" "other.selection" "other" [["other", "case"]]
            actual =
              combineScopedControlResults
                (scopes <> [other])
                (("other.json", passed "other-owner") : filter ((/= "unit.json") . fst) results)
        Map.lookup "other-owner" actual @?= Just (passed "other-owner")
        assertRefused actual
    , testCase "no declared scopes create no completion claim" $
        combineScopedControlResults [] [] @?= Map.empty
    ]

-- Independent fixture conjunctions are not real-row execution evidence.
onPolicy :: TestTree
onPolicy =
  testGroup
    "Phase 304.1 required scope admission"
    [ testCase "the registered on-policy gate requires unit canonical device and all ten real rows" $ do
        let actual = filter ((== "304.1") . selectionScopeSprint) selectionScopes
        fmap selectionScopeGate actual @?= [JitmlUnit, JitmlRlCanonicals, JitmlBackends, JitmlIntegration]
        fmap (length . selectionScopeCases) actual @?= [75, 4, 4, 10]
        [ name
          | scopeValue <- actual
          , selectionScopeGate scopeValue == JitmlIntegration
          , [_, _, name] <- selectionScopeCases scopeValue
          ]
          @?= [ row <> " retains five real outcomes and physical served replay"
              | row <-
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
    , testCase "on-policy fixtures cannot replace missing failed or duplicated runtime gates" $ do
        let actual = filter ((== "304.1") . selectionScopeSprint) selectionScopes
            records = [(selectionScopeRecordFile scopeValue, passed "independent fixture") | scopeValue <- actual]
            refuses recordsToCheck = case Map.lookup "304.1" (combineScopedControlResults actual recordsToCheck) of
              Just (Unproven _) -> pure ()
              _ -> assertFailure "an incomplete actual-readiness gate was admitted"
        case Map.lookup "304.1" (combineScopedControlResults actual records) of
          Just (Proven _) -> pure ()
          _ -> assertFailure "the complete independent scope fixture failed"
        for_ records $ \(record, value) -> do
          refuses (filter ((/= record) . fst) records)
          refuses (records <> [(record, value)])
          refuses
            ((record, Unproven (FailedRun "retained actual failure" :| [])) : filter ((/= record) . fst) records)
    , testCase "each on-policy gate retains its exact selector and cannot borrow a single row" $ do
        for_ (filter ((== "304.1") . selectionScopeSprint) selectionScopes) $ \scopeValue -> do
          let gate = renderValidationGate (selectionScopeGate scopeValue)
              option = selectionScopeOption scopeValue
          selectionScopesForTargets [gate] option @?= [scopeValue]
          selectionScopesForTargets [gate] (option <> " ") @?= []
        let oneRow =
              SelectionScope
                JitmlIntegration
                "304.1"
                "one.json"
                "one.selection"
                "/Phase 304.1 affected on-policy rows/ && /MaskablePPO/ && /mountain-car retains five/"
                [["one", "row"]]
        selectionScopesForTargets ["jitml-integration"] (selectionScopeOption oneRow) @?= []
    ]

barVerdicts :: TestTree
barVerdicts =
  testGroup
    "Phase 303.2 independent bar verdicts"
    [ testCase "a borrowed passing criterion cannot change the product bar verdict" $ do
        let bar = ConvergenceBar "score" Budget.MetricMaximise 1.0 0.25 0.75
            observation threshold value =
              either
                (\reason -> assertFailure (show reason) >> fail "unreachable")
                pure
                ( Budget.refineConvergenceObservation
                    (Budget.RawConvergenceObservation "score" Budget.RawCriterionAtLeast threshold value)
                )
        genuine <- observation 0.75 1.0
        below <- observation 0.75 0.5
        borrowed <- observation 0.0 0.5
        Budget.convergencePassed genuine @?= True
        Budget.convergencePassed below @?= False
        Budget.convergencePassed borrowed @?= True
        Bars.assertConvergenceObservationsAgainstBar bar [genuine] @?= []
        -- An honestly failed observation remains inspectable. Completion
        -- admission separately requires the derived predicate to pass.
        Bars.assertConvergenceObservationsAgainstBar bar [below] @?= []
        assertBool
          "a borrowed passing verdict was trusted"
          (not (null (Bars.assertConvergenceObservationsAgainstBar bar [borrowed])))
    , testCase "a wire passed flag cannot be added to the measurement DTO" $
        for_ [False, True] $ \claimed -> do
          let forged =
                CBOR.toLazyByteString
                  ( CBOR.encodeListLen 6
                      <> CBOR.encodeWord 0
                      <> CBOR.encodeString "score"
                      <> Serialise.encode Budget.RawCriterionAtLeast
                      <> CBOR.encodeDouble 0.75
                      <> CBOR.encodeDouble 0.5
                      <> CBOR.encodeBool claimed
                  )
          case Serialise.deserialiseOrFail forged
                 :: Either Serialise.DeserialiseFailure Budget.RawConvergenceObservation of
            Left _ -> pure ()
            Right _ -> assertFailure "a stored verdict flag entered the opaque measurement boundary"
    ]

catalogue :: TestTree
catalogue =
  testGroup
    "Phase 303.2 scoped catalogue selectors"
    [ testCase "literal alternatives preserve periods and reject regex widening" $ do
        let fixture patternText = SelectionScope JitmlUnit "fixture" "r.json" "s.json" patternText [["fixture"]]
        selectionScopeLiteralPatterns (fixture "/Phase 303.2/||/other/") @?= Just ["Phase 303.2", "other"]
        for_ ["/Phase 303[.]2/", "/.*/", "/x/||", "x", "/x|y/", "/x/&&/y/", "//", "/x/||/x/"] $ \patternText ->
          selectionScopeLiteralPatterns (fixture patternText) @?= Nothing
    , testCase "planned readiness requires the complete exact registered owner gate and selector" $ do
        case judgePlannedTransferPlan of
          Proven _ -> pure ()
          Unproven _ -> assertFailure "the actual registered transfer catalogue is invalid"
        let routes = plannedTransferredCatalogue
            target = "245.2.v2.row"
            replace changed =
              [ if PlanDoc.assertionIdentity assignment == target then changed else entry
              | entry@(assignment, _) <- routes
              ]
            refused changed = case judgePlannedTransferPlanWith (replace changed) of
              Unproven _ -> pure ()
              Proven _ -> assertFailure "an incomplete or borrowed readiness selection was admitted"
            inherited identity = concat [names | (assignment, names) <- routes, PlanDoc.assertionIdentity assignment == identity]
        length (inherited "278.1.criteria.observations") @?= 9
        length (inherited "278.1.criteria.finite") @?= 1
        case [entry | entry@(assignment, _) <- routes, PlanDoc.assertionIdentity assignment == target] of
          [(assignment, names)] -> do
            length names @?= 2
            case names of
              _ : remaining -> refused (assignment, remaining)
              [] -> assertFailure "the registered readiness scope is empty"
            refused
              (assignment, names <> ["jitml-integration.Phase 303.2 affected supervised rows.unregistered child"])
            refused (assignment, names <> names)
            refused
              ( assignment
                  { PlanDoc.assertionTranscript =
                      PlanDoc.SelectedAssertion JitmlIntegration LinuxCPU "-p \"affected supervised rows\""
                  }
              , names
              )
            for_ (filter ((== "303.2") . selectionScopeSprint) selectionScopes) $ \scopeValue ->
              if selectionScopeGate scopeValue == JitmlIntegration
                then
                  refused
                    ( assignment
                        { PlanDoc.assertionTranscript =
                            PlanDoc.SelectedAssertion JitmlIntegration LinuxCUDA (selectionScopeOption scopeValue)
                        }
                    , names
                    )
                else
                  refused
                    ( assignment
                        { PlanDoc.assertionTranscript =
                            PlanDoc.SelectedAssertion JitmlIntegration LinuxCPU (selectionScopeOption scopeValue)
                        }
                    , names
                    )
            refused (assignment {PlanDoc.assertionOwner = "304.1"}, names)
          _ -> assertFailure "the actual affected-row obligation is absent or duplicated"
    ]
