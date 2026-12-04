{-# LANGUAGE OverloadedStrings #-}

-- | The durable tuning event log. A completed trial is persisted as an event with
-- a durable identity (plan, strategy step, intra-step rank), a content hash that
-- excludes wall-clock time, and its strategy-visible result. Replay reads the
-- events in any arrival order, refuses missing, corrupt, conflicting and
-- wrong-plan input, orders the rest by @(strategy step, intra-step rank)@ — never
-- by creation time or hash — and folds them into the continuation of the sweep.
module JitML.Tune.EventLog
  ( TuningPlanIdentity (..)
  , planIdentityText
  , TrialEvent (..)
  , eventHash
  , eventsFromResults
  , renderEvent
  , parseEvent
  , eventFileName
  , writeEvent
  , LogProblem (..)
  , readEventLog
  , resumeFromEvents
  )
where

import Control.Exception (IOException, try)
import Crypto.Hash.SHA256 qualified as SHA256
import Data.ByteString qualified as ByteString
import Data.Char (intToDigit)
import Data.List (nub, sortOn)
import Data.Map.Strict qualified as Map
import Data.Text (Text)
import Data.Text qualified as Text
import Data.Text.Encoding qualified as Text.Encoding
import System.Directory (listDirectory, renameFile)
import System.FilePath (takeExtension, (</>))
import Text.Read (readMaybe)

import JitML.Tune.Catalog
  ( CompletedTrial (..)
  , Pruner
  , Sampler
  , Scheduler
  , TrialObjectiveResult
  , resumeTrialObjectiveResultsForSeededBudget
  , trialResultIndex
  , trialResultObjective
  , trialResultUpdatesExecuted
  )

-- | The plan a sweep belongs to. Every event carries its digest, so an event from
-- another plan can never be folded into this one.
data TuningPlanIdentity = TuningPlanIdentity
  { planSampler :: !Sampler
  , planScheduler :: !Scheduler
  , planPruner :: !Pruner
  , planSeed :: !Int
  , planTrials :: !Int
  , planParallelism :: !Int
  , planUpdates :: !Int
  }
  deriving stock (Eq, Show)

hexDigest :: Text -> Text
hexDigest text = Text.pack (concatMap byte (ByteString.unpack (SHA256.hash (Text.Encoding.encodeUtf8 text))))
 where
  byte b = [intToDigit (fromIntegral b `div` 16), intToDigit (fromIntegral b `mod` 16)]

planIdentityText :: TuningPlanIdentity -> Text
planIdentityText plan =
  hexDigest
    ( Text.intercalate
        "|"
        [ Text.pack (show (planSampler plan))
        , Text.pack (show (planScheduler plan))
        , Text.pack (show (planPruner plan))
        , Text.pack (show (planSeed plan))
        , Text.pack (show (planTrials plan))
        , Text.pack (show (planParallelism plan))
        , Text.pack (show (planUpdates plan))
        ]
    )

data TrialEvent = TrialEvent
  { evPlan :: !Text
  , evStep :: !Int
  , evRank :: !Int
  , evIndex :: !Int
  , evObjective :: !Double
  , evUpdates :: !Int
  , evCreatedAtNs :: !Integer
  }
  deriving stock (Eq, Show)

-- | The content hash covers everything except the wall-clock creation time.
eventHash :: TrialEvent -> Text
eventHash event =
  hexDigest
    ( Text.intercalate
        "|"
        [ evPlan event
        , Text.pack (show (evStep event))
        , Text.pack (show (evRank event))
        , Text.pack (show (evIndex event))
        , Text.pack (show (evObjective event))
        , Text.pack (show (evUpdates event))
        ]
    )

-- | The strategy emits one event per completed trial: its cohort is the step and
-- its position in the cohort is the rank. The clock is wall time and carries no
-- meaning for replay.
eventsFromResults :: TuningPlanIdentity -> Integer -> [TrialObjectiveResult] -> [TrialEvent]
eventsFromResults plan clock results =
  [ TrialEvent
      { evPlan = planIdentityText plan
      , evStep = index `div` planParallelism plan
      , evRank = index `mod` planParallelism plan
      , evIndex = index
      , evObjective = trialResultObjective result
      , evUpdates = trialResultUpdatesExecuted result
      , evCreatedAtNs = clock + toInteger index
      }
  | result <- results
  , let index = trialResultIndex result
  ]

renderEvent :: TrialEvent -> Text
renderEvent event = body <> "end " <> hexDigest body <> "\n"
 where
  body =
    Text.unlines
      [ "plan " <> evPlan event
      , "step " <> Text.pack (show (evStep event))
      , "rank " <> Text.pack (show (evRank event))
      , "index " <> Text.pack (show (evIndex event))
      , "objective " <> Text.pack (show (evObjective event))
      , "updates " <> Text.pack (show (evUpdates event))
      , "created " <> Text.pack (show (evCreatedAtNs event))
      , "hash " <> eventHash event
      ]

-- | Refuses anything incomplete, edited after writing, or whose declared content
-- hash disagrees with its content.
parseEvent :: Text -> Maybe TrialEvent
parseEvent content = do
  let ls = Text.lines content
  lastLine <- if null ls then Nothing else Just (last ls)
  digest <- Text.stripPrefix "end " lastLine
  let body = Text.unlines (init ls)
  if hexDigest body /= digest || not ("\n" `Text.isSuffixOf` content) then Nothing else Just ()
  case Text.lines body of
    [planLine, stepLine, rankLine, indexLine, objectiveLine, updatesLine, createdLine, hashLine] -> do
      plan <- Text.stripPrefix "plan " planLine
      step <- Text.stripPrefix "step " stepLine >>= readText
      rank <- Text.stripPrefix "rank " rankLine >>= readText
      index <- Text.stripPrefix "index " indexLine >>= readText
      objective <- Text.stripPrefix "objective " objectiveLine >>= readText
      updates <- Text.stripPrefix "updates " updatesLine >>= readText
      created <- Text.stripPrefix "created " createdLine >>= readText
      declared <- Text.stripPrefix "hash " hashLine
      let event = TrialEvent plan step rank index objective updates created
      if eventHash event == declared then Just event else Nothing
    _ -> Nothing
 where
  readText :: (Read a) => Text -> Maybe a
  readText = readMaybe . Text.unpack

-- | A durable name that is a function of the identity and content hash only, so a
-- redelivered event lands on the same file and a conflicting one lands beside it.
eventFileName :: TrialEvent -> FilePath
eventFileName event =
  "step-"
    <> pad (evStep event)
    <> "-rank-"
    <> pad (evRank event)
    <> "-"
    <> Text.unpack (Text.take 16 (eventHash event))
    <> ".event"
 where
  pad n = let s = show n in replicate (8 - length s) '0' <> s

-- | Written then renamed, so a reader never sees a partial event.
writeEvent :: FilePath -> TrialEvent -> IO ()
writeEvent directory event = do
  let path = directory </> eventFileName event
      temporary = path <> ".tmp"
  ByteString.writeFile temporary (Text.Encoding.encodeUtf8 (renderEvent event))
  renameFile temporary path

data LogProblem
  = EventCorrupt FilePath
  | EventWrongPlan FilePath
  | EventSlotMismatch Int
  | EventConflict (Int, Int)
  | EventMissing (Int, Int)
  | EventBeyondBudget Int
  deriving stock (Eq, Show)

-- | Read every event under a directory in whatever order the filesystem lists
-- them, and return the canonical log.
readEventLog :: FilePath -> TuningPlanIdentity -> IO (Either LogProblem [TrialEvent])
readEventLog directory plan = do
  listed <- try (listDirectory directory) :: IO (Either IOException [FilePath])
  case listed of
    Left _ -> pure (Right [])
    Right names -> do
      parsed <- mapM readOne [name | name <- names, takeExtension name == ".event"]
      pure (fold' parsed)
 where
  readOne name = do
    bytes <- ByteString.readFile (directory </> name)
    pure $ case Text.Encoding.decodeUtf8' bytes >>= Right . parseEvent of
      Right (Just event) -> Right (name, event)
      _ -> Left (EventCorrupt name)
  expectedPlan = planIdentityText plan
  width = planParallelism plan
  fold' results = do
    pairs <- sequence (sortOn (either (const "") fst) results)
    events <- traverse (check . uncurry (,)) pairs
    let slots = Map.fromListWith (<>) [((evStep e, evRank e), [e]) | e <- events]
    resolved <- traverse resolve (Map.toAscList slots)
    let ordered = sortOn (\e -> (evStep e, evRank e)) resolved
    case [ (slot, i) | (i, e) <- zip [0 ..] ordered, let slot = (i `div` width, i `mod` width), evIndex e /= i
         ] of
      (slot, _) : _ -> Left (EventMissing slot)
      [] ->
        if length ordered > planTrials plan
          then Left (EventBeyondBudget (length ordered))
          else Right ordered
  check (name, event)
    | evPlan event /= expectedPlan = Left (EventWrongPlan name)
    | evIndex event /= evStep event * width + evRank event || evRank event >= width || evRank event < 0 =
        Left (EventSlotMismatch (evIndex event))
    | otherwise = Right event
  -- Redelivery of identical content (even with another timestamp) is idempotent;
  -- two different contents for one slot conflict.
  resolve (slot, es) = case (nub (eventHash <$> es), sortOn evCreatedAtNs es) of
    ([_], earliest : _) -> Right earliest
    _ -> Left (EventConflict slot)

-- | Fold the canonical log into the continuation of the sweep and run the rest.
resumeFromEvents :: TuningPlanIdentity -> [TrialEvent] -> Either Text [TrialObjectiveResult]
resumeFromEvents plan events =
  resumeTrialObjectiveResultsForSeededBudget
    (planSeed plan)
    (planSampler plan)
    (planParallelism plan)
    (planUpdates plan)
    (planTrials plan)
    [ CompletedTrial (evIndex e) (evObjective e) (evUpdates e)
    | e <- sortOn (\e -> (evStep e, evRank e)) events
    ]
