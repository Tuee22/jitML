{-# LANGUAGE OverloadedStrings #-}

-- | Evidence for a live sampler x scheduler x pruner grid and for a deliberately
-- restarted sweep. A grid outcome is complete only when every combination of the
-- canonical catalogue ran once with the declared budgets and left its full set of
-- persisted transcripts; a restart is accepted only when it began from a genuinely
-- partial sweep and ended with exactly the uninterrupted sweep's ranking and
-- outcome. Nothing here skips: every shortfall is named.
module JitML.Tune.GridEvidence
  ( GridCombo (..)
  , canonicalGrid
  , comboLabel
  , SweepOutcome (..)
  , GridProblem (..)
  , checkGrid
  , RestartProblem (..)
  , compareRestart
  , ranking
  , renderSweepOutcome
  , parseSweepOutcome
  )
where

import Crypto.Hash.SHA256 qualified as SHA256
import Data.ByteString qualified as ByteString
import Data.Char (intToDigit)
import Data.List (nub, sortOn)
import Data.Text (Text)
import Data.Text qualified as Text
import Data.Text.Encoding qualified as Text.Encoding
import Text.Read (readMaybe)

import JitML.Tune.Catalog
  ( Pruner
  , Sampler
  , Scheduler
  , TrialDisposition (..)
  , prunerCatalog
  , samplerCatalog
  , schedulerCatalog
  )

data GridCombo = GridCombo
  { comboSampler :: !Sampler
  , comboScheduler :: !Scheduler
  , comboPruner :: !Pruner
  }
  deriving stock (Eq, Show)

-- | The full canonical grid in deterministic Cartesian order: 11 x 4 x 3 = 132.
canonicalGrid :: [GridCombo]
canonicalGrid = [GridCombo s sc p | s <- samplerCatalog, sc <- schedulerCatalog, p <- prunerCatalog]

comboLabel :: GridCombo -> Text
comboLabel combo =
  Text.intercalate
    "-"
    [ Text.pack (show (comboSampler combo))
    , Text.pack (show (comboScheduler combo))
    , Text.pack (show (comboPruner combo))
    ]

-- | What a live sweep left behind: its plan, the objective and execution of every
-- persisted trial transcript in trial-index order, and the outcome it published.
data SweepOutcome = SweepOutcome
  { outcomeCombo :: !GridCombo
  , outcomeExperimentHash :: !Text
  , outcomeTrialBudget :: !Int
  , outcomeBudgetPerTrial :: !Int
  , outcomeTrials :: ![(Int, Double, Int, TrialDisposition, [(Int, Double)])]
  , outcomeBestObjective :: !Double
  , outcomeCompleted :: !Int
  , outcomePromoted :: !Int
  , outcomePruned :: !Int
  }
  deriving stock (Eq, Show)

data GridProblem
  = GridIncomplete [GridCombo]
  | GridDuplicate GridCombo
  | GridUnknownCombination Text
  | GridBudgetMismatch GridCombo
  | GridTranscriptCount GridCombo Int Int
  | GridNoPromotion GridCombo
  | GridOutcomeDisagrees GridCombo
  deriving stock (Eq, Show)

-- | The declared trial budget and per-trial update ceiling must have been used for
-- every combination, each combination exactly once, with one persisted transcript
-- per trial, a promoted ceiling-reaching trial, and counts that add up.
checkGrid :: Int -> Int -> [SweepOutcome] -> Either GridProblem ()
checkGrid trials budget outcomes =
  case [combo | combo <- nub combos, length (filter (== combo) combos) > 1] of
    duplicate : _ -> Left (GridDuplicate duplicate)
    [] -> case [combo | combo <- canonicalGrid, combo `notElem` combos] of
      missing@(_ : _) -> Left (GridIncomplete missing)
      [] -> case mapM_ check outcomes of
        Left problem -> Left problem
        Right () -> Right ()
 where
  combos = outcomeCombo <$> outcomes
  check outcome
    | outcomeCombo outcome `notElem` canonicalGrid =
        Left (GridUnknownCombination (comboLabel (outcomeCombo outcome)))
    | outcomeTrialBudget outcome /= trials || outcomeBudgetPerTrial outcome /= budget =
        Left (GridBudgetMismatch combo)
    | length (outcomeTrials outcome) /= trials =
        Left (GridTranscriptCount combo trials (length (outcomeTrials outcome)))
    | [i | (i, _, _, _, _) <- outcomeTrials outcome] /= [0 .. trials - 1] =
        Left (GridTranscriptCount combo trials (length (outcomeTrials outcome)))
    | not (any reachedCeiling (outcomeTrials outcome)) = Left (GridNoPromotion combo)
    | outcomeCompleted outcome /= trials
        || outcomePromoted outcome < 1
        || outcomePromoted outcome > trials =
        Left (GridOutcomeDisagrees combo)
    | otherwise = Right ()
   where
    combo = outcomeCombo outcome
  reachedCeiling (_, _, _, disposition, _) = disposition == ReachedMaxBudget

-- | Trial indices best-first by objective, ties by earlier index.
ranking :: Bool -> SweepOutcome -> [Int]
ranking maximise outcome =
  [i | (i, _, _, _, _) <- sortOn key (outcomeTrials outcome)]
 where
  key (i, objective, _, _, _) = (if maximise then negate objective else objective, i)

data RestartProblem
  = RestartNotPartial Int Int
  | RestartDifferentPlan
  | RestartRankingMismatch
  | RestartTrialMismatch Int
  | RestartOutcomeMismatch Text
  deriving stock (Eq, Show)

-- | The restart began from @checkpointsAtKill@ persisted cohorts out of @totalCohorts@
-- (it must be strictly between), and must reproduce the uninterrupted sweep's
-- ranking, every trial's transcript and the published outcome exactly.
compareRestart :: Bool -> Int -> Int -> SweepOutcome -> SweepOutcome -> Either RestartProblem ()
compareRestart maximise checkpointsAtKill totalCohorts uninterrupted restarted
  | checkpointsAtKill <= 0 || checkpointsAtKill >= totalCohorts =
      Left (RestartNotPartial checkpointsAtKill totalCohorts)
  | outcomeCombo uninterrupted /= outcomeCombo restarted
      || outcomeTrialBudget uninterrupted /= outcomeTrialBudget restarted
      || outcomeBudgetPerTrial uninterrupted /= outcomeBudgetPerTrial restarted =
      Left RestartDifferentPlan
  | ranking maximise uninterrupted /= ranking maximise restarted = Left RestartRankingMismatch
  | (mismatch : _) <-
      [i | (a@(i, _, _, _, _), b) <- zip (outcomeTrials uninterrupted) (outcomeTrials restarted), a /= b] =
      Left (RestartTrialMismatch mismatch)
  | outcomeBestObjective uninterrupted /= outcomeBestObjective restarted =
      Left (RestartOutcomeMismatch "best objective")
  | (outcomeCompleted uninterrupted, outcomePromoted uninterrupted, outcomePruned uninterrupted)
      /= (outcomeCompleted restarted, outcomePromoted restarted, outcomePruned restarted) =
      Left (RestartOutcomeMismatch "trial counts")
  | otherwise = Right ()

hex :: Text -> Text
hex text = Text.pack (concatMap byte (ByteString.unpack (SHA256.hash (Text.Encoding.encodeUtf8 text))))
 where
  byte b = [intToDigit (fromIntegral b `div` 16), intToDigit (fromIntegral b `mod` 16)]

-- | A retained, self-checking record of one sweep outcome.
renderSweepOutcome :: SweepOutcome -> Text
renderSweepOutcome outcome = body <> "end " <> hex body <> "\n"
 where
  body =
    Text.unlines $
      [ "sampler " <> Text.pack (show (comboSampler (outcomeCombo outcome)))
      , "scheduler " <> Text.pack (show (comboScheduler (outcomeCombo outcome)))
      , "pruner " <> Text.pack (show (comboPruner (outcomeCombo outcome)))
      , "experiment " <> outcomeExperimentHash outcome
      , "trials " <> Text.pack (show (outcomeTrialBudget outcome))
      , "budget " <> Text.pack (show (outcomeBudgetPerTrial outcome))
      , "best " <> Text.pack (show (outcomeBestObjective outcome))
      , "completed " <> Text.pack (show (outcomeCompleted outcome))
      , "promoted " <> Text.pack (show (outcomePromoted outcome))
      , "pruned " <> Text.pack (show (outcomePruned outcome))
      ]
        <> [ Text.unwords
               ( [ "trial"
                 , Text.pack (show i)
                 , Text.pack (show objective)
                 , Text.pack (show updates)
                 , renderDisposition disposition
                 ]
                   <> [Text.pack (show u) <> ":" <> Text.pack (show o) | (u, o) <- observations]
               )
           | (i, objective, updates, disposition, observations) <- outcomeTrials outcome
           ]

renderDisposition :: TrialDisposition -> Text
renderDisposition disposition = case disposition of
  ReachedMaxBudget -> "max"
  SchedulerStopped scheduler rung -> "scheduler=" <> Text.pack (show scheduler) <> "@" <> Text.pack (show rung)
  PrunerStopped pruner rung -> "pruner=" <> Text.pack (show pruner) <> "@" <> Text.pack (show rung)

parseDisposition :: Text -> Maybe TrialDisposition
parseDisposition token
  | token == "max" = Just ReachedMaxBudget
  | Just rest <- Text.stripPrefix "scheduler=" token = do
      let (name, rung) = Text.breakOn "@" rest
      scheduler <- lookupShown schedulerCatalog name
      SchedulerStopped scheduler <$> readText (Text.drop 1 rung)
  | Just rest <- Text.stripPrefix "pruner=" token = do
      let (name, rung) = Text.breakOn "@" rest
      pruner <- lookupShown prunerCatalog name
      PrunerStopped pruner <$> readText (Text.drop 1 rung)
  | otherwise = Nothing

lookupShown :: (Show a) => [a] -> Text -> Maybe a
lookupShown catalogue name = case [item | item <- catalogue, Text.pack (show item) == name] of
  [item] -> Just item
  _ -> Nothing

readText :: (Read a) => Text -> Maybe a
readText = readMaybe . Text.unpack

-- | Refuses a record that is truncated, edited after writing or names an unknown
-- combination; a stale or corrupt record is never read as evidence.
parseSweepOutcome :: Text -> Maybe SweepOutcome
parseSweepOutcome content = do
  let ls = Text.lines content
  lastLine <- if null ls then Nothing else Just (last ls)
  digest <- Text.stripPrefix "end " lastLine
  let body = Text.unlines (init ls)
  if hex body == digest && "\n" `Text.isSuffixOf` content then Just () else Nothing
  let field name = [rest | line <- init ls, Just rest <- [Text.stripPrefix (name <> " ") line]]
      single name = case field name of
        [value] -> Just value
        _ -> Nothing
  sampler <- single "sampler" >>= lookupShown samplerCatalog
  scheduler <- single "scheduler" >>= lookupShown schedulerCatalog
  pruner <- single "pruner" >>= lookupShown prunerCatalog
  experiment <- single "experiment"
  trials <- single "trials" >>= readText
  budget <- single "budget" >>= readText
  best <- single "best" >>= readText
  completed <- single "completed" >>= readText
  promoted <- single "promoted" >>= readText
  pruned <- single "pruned" >>= readText
  rows <- traverse readTrial (field "trial")
  pure
    SweepOutcome
      { outcomeCombo = GridCombo sampler scheduler pruner
      , outcomeExperimentHash = experiment
      , outcomeTrialBudget = trials
      , outcomeBudgetPerTrial = budget
      , outcomeTrials = rows
      , outcomeBestObjective = best
      , outcomeCompleted = completed
      , outcomePromoted = promoted
      , outcomePruned = pruned
      }
 where
  readTrial row = case Text.words row of
    indexText : objectiveText : updatesText : dispositionText : observationTexts -> do
      i <- readText indexText
      objective <- readText objectiveText
      updates <- readText updatesText
      disposition <- parseDisposition dispositionText
      observations <- traverse readObservation observationTexts
      pure (i, objective, updates, disposition, observations)
    _ -> Nothing
  readObservation token = do
    let (updatesText, rest) = Text.breakOn ":" token
    u <- readText updatesText
    o <- readText (Text.drop 1 rest)
    pure (u, o)
