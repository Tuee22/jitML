{-# LANGUAGE OverloadedStrings #-}

-- | Controls for prospective acceptance provenance (Phases 301.1 to 301.3). Group
-- and case names are the independently listed identities of the planned routes.
-- Reader controls use real files through the production reader.
module ProspectiveControls
  ( criteria245
  , criteria249
  , provenance
  , selfReference
  , policy
  , development
  , epochs
  , reader
  , criteria278
  , diagnosticReview
  , reviewKeying
  , reviewRefusals
  , statusReconcile
  )
where

import Data.ByteString qualified as ByteString
import Data.Text (Text)
import Data.Text qualified as Text
import Data.Text.Encoding qualified as Text.Encoding
import Data.Text.IO qualified as Text.IO
import System.FilePath ((</>))
import System.IO.Temp (withSystemTempDirectory)
import Test.Tasty (TestTree, testGroup)
import Test.Tasty.HUnit (assertBool, testCase, (@?=))

import JitML.Product.Prospective

criterion :: Criterion
criterion =
  Criterion
    "accuracy"
    0.9
    (ExternalAnchor "published-benchmark-2019")
    "Published baseline for this task."
    1
    100
    Nothing

observation :: Text -> Double -> Integer -> Outcome -> Observation
observation name value at = Observation name "accuracy" value at 1

qualifying :: [Observation]
qualifying = [observation "run-1" 0.88 200 Failed, observation "run-2" 0.95 210 Passed]

criteria245 :: TestTree
criteria245 =
  testGroup
    "Phase 301.1 245.2.d3.criteria"
    [ testCase "retained assertion control" $ do
        admitCriterion qualifying criterion @?= Right criterion
        admitCriterion qualifying criterion {critRationale = " "} @?= Left MissingRationale
        admitCriterion qualifying criterion {critOrigin = ExternalAnchor ""} @?= Left (UnsupportedOrigin "")
        -- Fixed after an observation it grades: not prospective.
        admitCriterion qualifying criterion {critFixedAt = 205} @?= Left (FixedAfterObservation "run-1")
    ]

criteria249 :: TestTree
criteria249 =
  testGroup
    "Phase 301.1 249.2.d5.criteria"
    [ testCase "retained assertion control" $ do
        -- A floor cut to the failed value, and a historical floor, are refused.
        admitCriterion qualifying criterion {critThreshold = 0.88} @?= Left (FittedToFailure "run-1")
        admitCriterion qualifying criterion {critOrigin = HistoricalFloor "last-release"}
          @?= Left (UnsupportedOrigin "last-release")
        admitCriterion qualifying criterion {critOrigin = DevelopmentStudy "dev-study-7"}
          @?= Right criterion {critOrigin = DevelopmentStudy "dev-study-7"}
        admitCriterion qualifying criterion {critThreshold = 1 / 0} @?= Left NonFiniteThreshold
    ]

provenance :: TestTree
provenance =
  testGroup
    "Phase 301.1 278.1.criteria.provenance"
    [ testCase "retained assertion control" $ do
        let registered = [("mnist-table", "yann-lecun-2010", "d1"), ("arena-baseline", "project-arena", "d2")]
        checkProvenance registered ("mnist-table", "yann-lecun-2010", "d1") @?= Right ()
        checkProvenance registered ("mnist-table", "historical-floor", "d1")
          @?= Left (OriginMismatch "mnist-table")
        checkProvenance registered ("mnist-table", "yann-lecun-2010", "other")
          @?= Left (DigestMismatch "mnist-table")
        checkProvenance registered ("invented", "x", "y") @?= Left (UnknownOrigin "invented")
        -- The compact acceptance is an independent five-run procedure.
        let runs = zip [1 ..] [0.91, 0.92, 0.93, 0.91, 0.95]
        acceptFiveRun criterion runs @?= Right ()
        acceptFiveRun criterion (take 4 runs) @?= Left (WrongRunCount 4)
        acceptFiveRun criterion (runs <> [(1, 0.99)]) @?= Left (WrongRunCount 6)
        acceptFiveRun criterion (take 4 runs <> [(1, 0.9)]) @?= Left DuplicateSeeds
        acceptFiveRun criterion (take 4 runs <> [(9, 0.5)]) @?= Left (RunBelowCriterion 9)
        -- Every seed must have a finite measurement meeting a finite bar.
        mapM_
          ( \value -> do
              acceptFiveRun criterion {critThreshold = value} runs @?= Left InvalidFiveRunThreshold
              mapM_
                ( \seed ->
                    acceptFiveRun criterion [(s, if s == seed then value else v) | (s, v) <- runs]
                      @?= Left (NonFiniteRunValue seed)
                )
                [1 .. 5]
          )
          [0 / 0, 1 / 0, -(1 / 0)]
        acceptFiveRun criterion [(s, 0.9) | (s, _) <- runs] @?= Right ()
    ]

selfReference :: TestTree
selfReference =
  testGroup
    "Phase 301.1 278.1.criteria.self-reference"
    [ testCase "retained assertion control" $ do
        -- A threshold derived from the value it grades is self-referential.
        admitCriterion qualifying criterion {critDerivedFrom = Just "accuracy"}
          @?= Left (SelfDerived "accuracy")
        -- A threshold derived from an independent metric is allowed.
        admitCriterion qualifying criterion {critDerivedFrom = Just "published-baseline"}
          @?= Right criterion {critDerivedFrom = Just "published-baseline"}
        -- With no graded observation of that metric there is nothing to derive from.
        admitCriterion [] criterion {critDerivedFrom = Just "accuracy"}
          @?= Right criterion {critDerivedFrom = Just "accuracy"}
    ]

policy :: TestTree
policy =
  testGroup
    "Phase 301.1 278.2.v1.policy"
    [ testCase "retained assertion control" $ do
        admitCriterion qualifying criterion {critOrigin = HistoricalFloor "x"}
          @?= Left (UnsupportedOrigin "x")
        admitCriterion qualifying criterion {critThreshold = 0.88, critRationale = "matches what we saw"}
          @?= Left (FittedToFailure "run-1")
        fmap critThreshold (admitCriterion qualifying criterion) @?= Right 0.9
    ]

development :: TestTree
development =
  testGroup
    "Phase 301.1 278.2.d1.development"
    [ testCase "retained assertion control" $ do
        let dev = Dataset "dev" "h1" Development False 1 False
            held = Dataset "held" "h2" HeldOut False 1 True
        checkSeparation [dev, held] @?= Right ()
        checkSeparation [dev, held {dsDigest = "h1"}] @?= Left (SharedData "dev")
        -- Already-inspected data is recorded and never labelled unseen.
        checkSeparation [dev, held {dsInspected = True}] @?= Left (InspectedClaimsUnseen "held")
        checkSeparation [dev, held {dsObservations = 3}] @?= Left (RepeatedClaimsUnseen "held")
        checkSeparation [dev, held {dsInspected = True, dsClaimsUnseen = False}] @?= Right ()
    ]

epochs :: TestTree
epochs =
  testGroup
    "Phase 301.1 283.2.d2.criteria"
    [ testCase "retained assertion control" $ do
        let revised =
              criterion
                { critEpoch = 2
                , critThreshold = 0.85
                , critRationale = "Independent review lowered the anchor."
                }
        reviseCriterion criterion revised qualifying qualifying @?= Right revised
        reviseCriterion criterion criterion qualifying qualifying @?= Left EpochNotAdvanced
        reviseCriterion criterion revised {critRationale = critRationale criterion} qualifying qualifying
          @?= Left RationaleUnchanged
        -- Retained failures keep their epoch and outcome; relabelling or dropping is refused.
        let relabelled =
              [o {obsOutcome = Passed, obsEpoch = 2} | o <- qualifying, obsOutcome o == Failed]
                <> withoutFirst qualifying
        reviseCriterion criterion revised qualifying relabelled @?= Left (RetainedRelabelled "run-1")
        reviseCriterion criterion revised qualifying (withoutFirst qualifying)
          @?= Left (RetainedDropped "run-1")
    ]

criterionText :: Text
criterionText = renderCriterion criterion

reader :: TestTree
reader =
  testGroup
    "Phase 301.2 278.2.v2.reader"
    [ testCase "retained assertion control" $
        withSystemTempDirectory "jitml-criterion" $ \directory -> do
          let path = directory </> "criterion.txt"
              bytes = Text.Encoding.encodeUtf8 criterionText
              digest = contentDigest bytes
          readCriterionFile path digest >>= (@?= Left (FileMissing path))
          ByteString.writeFile path bytes
          readCriterionFile path digest >>= (@?= Right criterion)
          readCriterionFile path "wrong" >>= (@?= Left (FileDigestMismatch path))
          -- A truncated or malformed file with its own digest is still refused.
          let broken = Text.Encoding.encodeUtf8 "metric=accuracy\nthreshold=high\n"
          ByteString.writeFile path broken
          readCriterionFile path (contentDigest broken) >>= (@?= Left (FileMalformed (BadNumber "threshold")))
          let partial = Text.Encoding.encodeUtf8 "metric=accuracy\n"
          ByteString.writeFile path partial
          readCriterionFile path (contentDigest partial)
            >>= (@?= Left (FileMalformed (MissingField "threshold")))
          let mystery = Text.replace "origin-kind=external" "origin-kind=mystery" criterionText
          Text.IO.writeFile path mystery
          readCriterionFile path (contentDigest (Text.Encoding.encodeUtf8 mystery))
            >>= (@?= Left (FileMalformed (UnknownOriginKind "mystery")))
    ]

criteria278 :: TestTree
criteria278 =
  testGroup
    "Phase 301.2 278.2.d2.criteria"
    [ testCase "retained assertion control" $ do
        parseCriterion criterionText @?= Right criterion
        parseCriterion (renderCriterion criterion {critDerivedFrom = Just "m"})
          @?= Right criterion {critDerivedFrom = Just "m"}
        -- A rationale-free revision is refused and a fitted floor is not a revision.
        let revised = criterion {critEpoch = 2, critThreshold = 0.88}
        reviseCriterion criterion revised {critRationale = ""} qualifying qualifying
          @?= Left RationaleUnchanged
        admitCriterion qualifying revised @?= Left (FittedToFailure "run-1")
    ]

subject :: (Text, Text, Text, Text)
subject = ("criterion-review", "src-1", "eval-1", "recipe-1")

review :: Review
review =
  sealReview (Review "criterion-review" "src-1" "eval-1" "recipe-1" "reviewer-a" "author-b" False "")

diagnosticReview :: TestTree
diagnosticReview =
  testGroup
    "Phase 301.3 115.2.d4.criteria"
    [ testCase "retained assertion control" $ do
        checkReview subject (Just review) @?= Right ()
        assertBool "a sealed independent review is authoritative" (authoritative review)
        let copy = sealReview review {rvDiagnostic = True}
        assertBool "a diagnostic copy is not authoritative" (not (authoritative copy))
        checkReview subject (Just copy) @?= Left DiagnosticCopy
    ]

reviewKeying :: TestTree
reviewKeying =
  testGroup
    "Phase 301.3 278.1.rem.review-keying"
    [ testCase "retained assertion control" $ do
        -- A re-keyed readiness copy (fields changed, key kept) never qualifies.
        checkReview subject (Just review {rvSource = "src-2"}) @?= Left ReKeyedReview
        checkReview subject (Just review {rvKey = reviewKey "criterion-review" "src-2" "eval-1" "recipe-1"})
          @?= Left ReKeyedReview
        -- A correctly re-sealed review for other source is stale, not accepted.
        checkReview subject (Just (sealReview review {rvSource = "src-2"})) @?= Left StaleSource
        checkReview subject (Just (sealReview review {rvReviewer = "author-b"})) @?= Left NotIndependent
    ]

reviewRefusals :: TestTree
reviewRefusals =
  testGroup
    "Phase 301.3 278.2.v1.review"
    [ testCase "retained assertion control" $ do
        checkReview subject Nothing @?= Left MissingReview
        checkReview subject (Just (sealReview review {rvSubject = "other-review"}))
          @?= Left (ForeignReview "other-review")
        checkReview subject (Just (sealReview review {rvSource = "src-2"})) @?= Left StaleSource
        checkReview subject (Just (sealReview review {rvEvaluator = "eval-2"})) @?= Left ChangedEvaluator
        checkReview subject (Just (sealReview review {rvRecipe = "recipe-2"})) @?= Left ChangedRecipe
    ]

statusReconcile :: TestTree
statusReconcile =
  testGroup
    "Phase 301.3 278.2.remaining.status"
    [ testCase "retained assertion control" $ do
        let before = [observation "a" 0.5 1 Failed, observation "b" 0.9 2 Incomplete, observation "c" 0.99 3 Passed]
        reconcileStatus before before @?= Right ()
        reconcileStatus before (before <> [observation "d" 0.97 4 Passed]) @?= Right ()
        reconcileStatus before (withoutFirst before) @?= Left (FailureLost "a")
        reconcileStatus before [observation "a" 0.5 1 Passed, observation "b" 0.9 2 Incomplete]
          @?= Left (FailureLost "a")
    ]

withoutFirst :: [a] -> [a]
withoutFirst items = case items of
  [] -> []
  _ : rest -> rest
