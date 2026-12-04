{-# LANGUAGE OverloadedStrings #-}

-- | Prospective acceptance provenance. A criterion is admitted only when it has an
-- independent origin and rationale, was fixed before the qualifying observations
-- it grades, and is not derived from (or fitted to) the values it grades. A
-- revision is a new epoch that never relabels retained failures. Development and
-- held-out data stay separate and already-inspected data is never called unseen.
-- A review is keyed to the exact source, evaluator and recipe, must come from a
-- reviewer other than the author, and a diagnostic copy is never authority.
module JitML.Product.Prospective
  ( Origin (..)
  , Criterion (..)
  , Outcome (..)
  , Observation (..)
  , CriterionProblem (..)
  , admitCriterion
  , RevisionProblem (..)
  , reviseCriterion
  , Role (..)
  , Dataset (..)
  , SeparationProblem (..)
  , checkSeparation
  , ProvenanceProblem (..)
  , checkProvenance
  , FiveRunProblem (..)
  , acceptFiveRun
  , Review (..)
  , ReviewProblem (..)
  , reviewKey
  , sealReview
  , checkReview
  , authoritative
  , StatusProblem (..)
  , reconcileStatus
  , ParseProblem (..)
  , renderCriterion
  , parseCriterion
  , ReaderProblem (..)
  , readCriterionFile
  , contentDigest
  )
where

import Crypto.Hash.SHA256 qualified as SHA256
import Data.Bifunctor (first)
import Data.ByteString qualified as ByteString
import Data.Char (intToDigit)
import Data.List (nub)
import Data.Maybe (fromMaybe)
import Data.Text (Text)
import Data.Text qualified as Text
import Data.Text.Encoding qualified as Text.Encoding
import System.Directory (doesFileExist)
import Text.Read (readMaybe)

contentDigest :: ByteString.ByteString -> Text
contentDigest bytes = Text.pack (concatMap hex (ByteString.unpack (SHA256.hash bytes)))
 where
  hex byte = [intToDigit (fromIntegral byte `div` 16), intToDigit (fromIntegral byte `mod` 16)]

textDigest :: [Text] -> Text
textDigest = contentDigest . Text.Encoding.encodeUtf8 . Text.intercalate "\n"

-- | Where a criterion comes from. A historical floor is never an origin.
data Origin
  = ExternalAnchor Text
  | ProjectCalibration Text
  | DevelopmentStudy Text
  | HistoricalFloor Text
  deriving stock (Eq, Show)

data Criterion = Criterion
  { critMetric :: !Text
  , critThreshold :: !Double
  , critOrigin :: !Origin
  , critRationale :: !Text
  , critEpoch :: !Int
  , critFixedAt :: !Integer
  , critDerivedFrom :: !(Maybe Text)
  }
  deriving stock (Eq, Show)

data Outcome = Passed | Failed | Incomplete
  deriving stock (Eq, Show)

data Observation = Observation
  { obsId :: !Text
  , obsMetric :: !Text
  , obsValue :: !Double
  , obsAt :: !Integer
  , obsEpoch :: !Int
  , obsOutcome :: !Outcome
  }
  deriving stock (Eq, Show)

data CriterionProblem
  = UnsupportedOrigin Text
  | MissingRationale
  | FixedAfterObservation Text
  | SelfDerived Text
  | FittedToFailure Text
  | NonFiniteThreshold
  deriving stock (Eq, Show)

originReference :: Origin -> Text
originReference origin = case origin of
  ExternalAnchor ref -> ref
  ProjectCalibration ref -> ref
  DevelopmentStudy ref -> ref
  HistoricalFloor ref -> ref

-- | The observations are the qualifying ones the criterion will grade.
admitCriterion :: [Observation] -> Criterion -> Either CriterionProblem Criterion
admitCriterion observations criterion
  | isNaN threshold || isInfinite threshold = Left NonFiniteThreshold
  | HistoricalFloor ref <- critOrigin criterion = Left (UnsupportedOrigin ref)
  | Text.null (Text.strip (originReference (critOrigin criterion))) = Left (UnsupportedOrigin "")
  | Text.null (Text.strip (critRationale criterion)) = Left MissingRationale
  | Just metric <- critDerivedFrom criterion
  , any ((== metric) . obsMetric) graded =
      Left (SelfDerived metric)
  | (late : _) <- [obsId o | o <- graded, obsAt o <= critFixedAt criterion] =
      Left (FixedAfterObservation late)
  | (fit : _) <- [obsId o | o <- graded, obsOutcome o == Failed, obsValue o == threshold] =
      Left (FittedToFailure fit)
  | otherwise = Right criterion
 where
  threshold = critThreshold criterion
  graded = [o | o <- observations, obsMetric o == critMetric criterion]

data RevisionProblem
  = EpochNotAdvanced
  | RationaleUnchanged
  | RetainedRelabelled Text
  | RetainedDropped Text
  deriving stock (Eq, Show)

-- | A revised criterion is a new epoch with its own rationale; the observations
-- retained from before keep their epoch and outcome.
reviseCriterion
  :: Criterion -> Criterion -> [Observation] -> [Observation] -> Either RevisionProblem Criterion
reviseCriterion old new before after
  | critEpoch new <= critEpoch old = Left EpochNotAdvanced
  | Text.strip (critRationale new) == Text.strip (critRationale old)
      || Text.null (Text.strip (critRationale new)) =
      Left RationaleUnchanged
  | (missing : _) <- [obsId o | o <- before, o `notElem` after, obsId o `notElem` fmap obsId after] =
      Left (RetainedDropped missing)
  | (changed : _) <- [obsId o | o <- before, o `notElem` after] = Left (RetainedRelabelled changed)
  | otherwise = Right new

data Role = Development | HeldOut
  deriving stock (Eq, Show)

data Dataset = Dataset
  { dsName :: !Text
  , dsDigest :: !Text
  , dsRole :: !Role
  , dsInspected :: !Bool
  , dsObservations :: !Int
  , dsClaimsUnseen :: !Bool
  }
  deriving stock (Eq, Show)

data SeparationProblem
  = SharedData Text
  | InspectedClaimsUnseen Text
  | RepeatedClaimsUnseen Text
  deriving stock (Eq, Show)

checkSeparation :: [Dataset] -> Either SeparationProblem ()
checkSeparation datasets
  | shared : _ <- sharedNames = Left (SharedData shared)
  | name : _ <- [dsName d | d <- datasets, dsClaimsUnseen d, dsInspected d] =
      Left (InspectedClaimsUnseen name)
  | name : _ <- [dsName d | d <- datasets, dsClaimsUnseen d, dsObservations d > 1] =
      Left (RepeatedClaimsUnseen name)
  | otherwise = Right ()
 where
  sharedNames =
    [ dsName d
    | d <- datasets
    , dsRole d == Development
    , e <- datasets
    , dsRole e == HeldOut
    , dsDigest d == dsDigest e
    ]

data ProvenanceProblem = UnknownOrigin Text | OriginMismatch Text | DigestMismatch Text
  deriving stock (Eq, Show)

-- | A canonical table, dataset hash or baseline keeps its real origin: the
-- registered (name, origin, digest) must match exactly.
checkProvenance :: [(Text, Text, Text)] -> (Text, Text, Text) -> Either ProvenanceProblem ()
checkProvenance registered (name, origin, digest) =
  case [(o, d) | (n, o, d) <- registered, n == name] of
    [] -> Left (UnknownOrigin name)
    (expectedOrigin, expectedDigest) : _
      | expectedOrigin /= origin -> Left (OriginMismatch name)
      | expectedDigest /= digest -> Left (DigestMismatch name)
      | otherwise -> Right ()

data FiveRunProblem
  = WrongRunCount Int
  | DuplicateSeeds
  | InvalidFiveRunThreshold
  | NonFiniteRunValue Integer
  | RunBelowCriterion Integer
  deriving stock (Eq, Show)

-- | The independent prospective five-run procedure: exactly five distinct seeds,
-- each graded against the criterion fixed beforehand.
acceptFiveRun :: Criterion -> [(Integer, Double)] -> Either FiveRunProblem ()
acceptFiveRun criterion runs
  | length runs /= 5 = Left (WrongRunCount (length runs))
  | length (nub (fst <$> runs)) /= 5 = Left DuplicateSeeds
  | isNaN (critThreshold criterion) || isInfinite (critThreshold criterion) =
      Left InvalidFiveRunThreshold
  | (seed : _) <- [s | (s, v) <- runs, isNaN v || isInfinite v] = Left (NonFiniteRunValue seed)
  | (seed : _) <- [s | (s, v) <- runs, v < critThreshold criterion] = Left (RunBelowCriterion seed)
  | otherwise = Right ()

data Review = Review
  { rvSubject :: !Text
  , rvSource :: !Text
  , rvEvaluator :: !Text
  , rvRecipe :: !Text
  , rvReviewer :: !Text
  , rvAuthor :: !Text
  , rvDiagnostic :: !Bool
  , rvKey :: !Text
  }
  deriving stock (Eq, Show)

reviewKey :: Text -> Text -> Text -> Text -> Text
reviewKey subject source evaluator recipe = textDigest [subject, source, evaluator, recipe]

sealReview :: Review -> Review
sealReview review =
  review
    { rvKey = reviewKey (rvSubject review) (rvSource review) (rvEvaluator review) (rvRecipe review)
    }

data ReviewProblem
  = MissingReview
  | ForeignReview Text
  | StaleSource
  | ChangedEvaluator
  | ChangedRecipe
  | ReKeyedReview
  | NotIndependent
  | DiagnosticCopy
  deriving stock (Eq, Show)

authoritative :: Review -> Bool
authoritative review = not (rvDiagnostic review)

-- | Expected is (subject, source, evaluator, recipe).
checkReview :: (Text, Text, Text, Text) -> Maybe Review -> Either ReviewProblem ()
checkReview _ Nothing = Left MissingReview
checkReview (subject, source, evaluator, recipe) (Just review)
  | rvKey review
      /= reviewKey (rvSubject review) (rvSource review) (rvEvaluator review) (rvRecipe review) =
      Left ReKeyedReview
  | rvSubject review /= subject = Left (ForeignReview (rvSubject review))
  | rvSource review /= source = Left StaleSource
  | rvEvaluator review /= evaluator = Left ChangedEvaluator
  | rvRecipe review /= recipe = Left ChangedRecipe
  | rvDiagnostic review = Left DiagnosticCopy
  | rvReviewer review == rvAuthor review = Left NotIndependent
  | otherwise = Right ()

newtype StatusProblem = FailureLost Text
  deriving stock (Eq, Show)

-- | Failed and incomplete observations from the earlier status must survive, byte
-- for byte, into the later one; a later pass never replaces them.
reconcileStatus :: [Observation] -> [Observation] -> Either StatusProblem ()
reconcileStatus before after =
  case [obsId o | o <- before, obsOutcome o /= Passed, o `notElem` after] of
    lost : _ -> Left (FailureLost lost)
    [] -> Right ()

data ParseProblem = MissingField Text | BadNumber Text | UnknownOriginKind Text
  deriving stock (Eq, Show)

renderCriterion :: Criterion -> Text
renderCriterion criterion =
  Text.unlines
    [ "metric=" <> critMetric criterion
    , "threshold=" <> Text.pack (show (critThreshold criterion))
    , "origin-kind=" <> kind
    , "origin-ref=" <> originReference (critOrigin criterion)
    , "rationale=" <> critRationale criterion
    , "epoch=" <> Text.pack (show (critEpoch criterion))
    , "fixed-at=" <> Text.pack (show (critFixedAt criterion))
    , "derived-from=" <> fromMaybe "" (critDerivedFrom criterion)
    ]
 where
  kind = case critOrigin criterion of
    ExternalAnchor _ -> "external"
    ProjectCalibration _ -> "calibration"
    DevelopmentStudy _ -> "development"
    HistoricalFloor _ -> "historical-floor"

parseCriterion :: Text -> Either ParseProblem Criterion
parseCriterion content = do
  let fields =
        [ (key, Text.drop 1 value)
        | line <- Text.lines content
        , let (key, value) = Text.breakOn "=" line
        , not (Text.null value)
        ]
      field key = maybe (Left (MissingField key)) Right (lookup key fields)
      number :: (Read a) => Text -> Either ParseProblem a
      number key = field key >>= \value -> maybe (Left (BadNumber key)) Right (readMaybe (Text.unpack value))
  metric <- field "metric"
  threshold <- number "threshold"
  kind <- field "origin-kind"
  ref <- field "origin-ref"
  rationale <- field "rationale"
  epoch <- number "epoch"
  fixedAt <- number "fixed-at"
  derived <- field "derived-from"
  origin <- case kind of
    "external" -> Right (ExternalAnchor ref)
    "calibration" -> Right (ProjectCalibration ref)
    "development" -> Right (DevelopmentStudy ref)
    "historical-floor" -> Right (HistoricalFloor ref)
    other -> Left (UnknownOriginKind other)
  pure
    ( Criterion
        metric
        threshold
        origin
        rationale
        epoch
        fixedAt
        (if Text.null derived then Nothing else Just derived)
    )

data ReaderProblem = FileMissing FilePath | FileDigestMismatch FilePath | FileMalformed ParseProblem
  deriving stock (Eq, Show)

-- | The production reader: a required criterion input is read from its file,
-- checked against the digest that was recorded for it, then parsed.
readCriterionFile :: FilePath -> Text -> IO (Either ReaderProblem Criterion)
readCriterionFile path expectedDigest = do
  exists <- doesFileExist path
  if not exists
    then pure (Left (FileMissing path))
    else do
      bytes <- ByteString.readFile path
      pure $
        if contentDigest bytes /= expectedDigest
          then Left (FileDigestMismatch path)
          else case Text.Encoding.decodeUtf8' bytes of
            Left _ -> Left (FileMalformed (MissingField "utf-8"))
            Right content -> first FileMalformed (parseCriterion content)
