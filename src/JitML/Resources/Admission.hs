{-# LANGUAGE OverloadedStrings #-}

-- | Host resource admission. Every admission decision is made from independent
-- measurements and one immutable policy: a missing, stale or malformed reading
-- refuses, a reserve breach or a wrong observed limit refuses, heavy work has
-- exactly one verified owner, every allocation class counts toward one aggregate
-- budget with no hidden capacity, and effective limits are the tightest limit
-- along the cgroup ancestry with unlimited and malformed ancestors kept distinct.
module JitML.Resources.Admission
  ( Resource (..)
  , ReadingKind (..)
  , Reading (..)
  , Budget (..)
  , AdmissionProblem (..)
  , admitReadings
  , HeavyKind (..)
  , HeavyOwner (..)
  , OwnershipProblem (..)
  , admitExclusive
  , Category (..)
  , Allocation (..)
  , AggregateProblem (..)
  , admitAggregate
  , aggregateTotals
  , Policy (..)
  , PolicyProblem (..)
  , mkPolicy
  , LaunchLimits (..)
  , GuardLimits (..)
  , launchLimits
  , guardLimits
  , Observation (..)
  , Enforcement (..)
  , enforce
  , CgroupLimit (..)
  , CgroupLimits (..)
  , Effective (..)
  , readCgroupLimits
  , readAncestry
  , effectiveOf
  , cgroupRoot
  , readSelfCgroupPath
  , readPidCgroupPath
  , HostObservation (..)
  , readHostObservation
  , StopOutcome (..)
  , classifyStop
  )
where

import Control.Exception (IOException, try)
import Data.ByteString qualified as ByteString
import Data.Char (isDigit)
import Data.List (nub)
import Data.Map.Strict (Map)
import Data.Map.Strict qualified as Map
import Data.Maybe (fromMaybe)
import Data.Text (Text)
import Data.Text qualified as Text
import Data.Text.Encoding qualified as Text.Encoding
import Data.Text.Encoding.Error (lenientDecode)
import System.Directory (doesFileExist)
import System.FilePath ((</>))

import JitML.Sub.Outcome (ProcessOutcome (..), ProcessTranscript (..))
import JitML.Sub.OwnedFamily (FamilyIdentity, RetireResult (..))
import JitML.Sub.Stream (capture, defaultSubprocessEnv)
import JitML.Sub.Subprocess (subprocess)

data Resource = MemoryBytes | CpuMillis | DiskBytes | SwapBytes
  deriving stock (Eq, Ord, Show)

-- | What a reading says: capacity still available, or the limit in force.
data ReadingKind = Available | EffectiveLimit
  deriving stock (Eq, Ord, Show)

data Reading = Reading
  { readingResource :: !Resource
  , readingKind :: !ReadingKind
  , readingRaw :: !(Maybe Text)
  , readingAgeMicros :: !Int
  }
  deriving stock (Eq, Show)

data Budget = Budget
  { budgetLimit :: !(Map Resource Integer)
  , budgetReserve :: !(Map Resource Integer)
  , budgetMaxAgeMicros :: !Int
  }
  deriving stock (Eq, Show)

data AdmissionProblem
  = MissingMeasurement Resource ReadingKind
  | StaleMeasurement Resource ReadingKind
  | MalformedMeasurement Resource ReadingKind Text
  | ReserveBreach Resource Integer Integer
  | WrongObservedLimit Resource Integer Integer
  deriving stock (Eq, Show)

parseNonNegative :: Text -> Maybe Integer
parseNonNegative text
  | not (Text.null text) && Text.all isDigit text = Just (read (Text.unpack text))
  | otherwise = Nothing

-- | Every budgeted resource needs a fresh, well-formed reading of each required
-- kind. All problems are reported, and nothing is admitted unless none remain.
admitReadings
  :: Budget -> [Reading] -> Either [AdmissionProblem] (Map (Resource, ReadingKind) Integer)
admitReadings budget readings
  | null problems = Right (Map.fromList admitted)
  | otherwise = Left problems
 where
  required =
    [(resource, Available) | resource <- Map.keys (budgetReserve budget)]
      <> [(resource, EffectiveLimit) | resource <- Map.keys (budgetLimit budget)]
  judged = fmap judge required
  problems = concatMap snd judged
  admitted = [(key, value) | key <- required, Just value <- [valueOf key]]
  valueOf (resource, kind) = case matching resource kind of
    [reading] -> readingRaw reading >>= parseNonNegative
    _ -> Nothing
  matching resource kind = [r | r <- readings, readingResource r == resource, readingKind r == kind]
  judge (resource, kind) = case matching resource kind of
    [] -> ((resource, kind), [MissingMeasurement resource kind])
    reading : _
      | readingAgeMicros reading > budgetMaxAgeMicros budget ->
          ((resource, kind), [StaleMeasurement resource kind])
      | otherwise -> case readingRaw reading of
          Nothing -> ((resource, kind), [MissingMeasurement resource kind])
          Just raw -> case parseNonNegative raw of
            Nothing -> ((resource, kind), [MalformedMeasurement resource kind raw])
            Just value -> ((resource, kind), compare' resource kind value)
  compare' resource kind value = case kind of
    Available ->
      [ ReserveBreach resource value reserve
      | Just reserve <- [Map.lookup resource (budgetReserve budget)]
      , value < reserve
      ]
    EffectiveLimit ->
      [ WrongObservedLimit resource value expected
      | Just expected <- [Map.lookup resource (budgetLimit budget)]
      , value /= expected
      ]

-- | Compiler and diagnostic work are heavy work like training.
data HeavyKind = TrainingWork | CompilerWork | DiagnosticWork | HelperWork
  deriving stock (Eq, Show)

-- | An owner is only an owner with a verified launch identity; a process name
-- alone establishes nothing.
data HeavyOwner = HeavyOwner
  { heavyName :: !Text
  , heavyKind :: !HeavyKind
  , heavyIdentity :: !(Maybe FamilyIdentity)
  }
  deriving stock (Eq, Show)

data OwnershipProblem
  = NoOwner
  | DuplicateOwner [Text]
  | OverlappingHelper [Text]
  | UnverifiedOwner Text
  deriving stock (Eq, Show)

admitExclusive :: [HeavyOwner] -> Either OwnershipProblem HeavyOwner
admitExclusive owners = case owners of
  [] -> Left NoOwner
  [single]
    | Nothing <- heavyIdentity single -> Left (UnverifiedOwner (heavyName single))
    | otherwise -> Right single
  _
    | any ((== HelperWork) . heavyKind) owners
        && any ((/= HelperWork) . heavyKind) owners ->
        Left (OverlappingHelper (fmap heavyName owners))
    | otherwise -> Left (DuplicateOwner (fmap heavyName owners))

-- | Every allocation class counts toward the same aggregate.
data Category
  = VmNode
  | PodAllocation
  | ClientAllocation
  | SerialHelper
  | ImageBuilder
  | CompilerTransient
  | ObserverAllocation
  | StandingLoad
  deriving stock (Eq, Show)

data Allocation = Allocation
  { allocKey :: !Text
  , allocCategory :: !Category
  , allocResource :: !Resource
  , allocAmount :: !Integer
  }
  deriving stock (Eq, Show)

data AggregateProblem
  = DoubleReservation Text
  | NegativeAllocation Text
  | UnbudgetedResource Resource
  | OverBudget Resource Integer Integer
  deriving stock (Eq, Show)

aggregateTotals :: [Allocation] -> Map Resource Integer
aggregateTotals allocations = Map.fromListWith (+) [(allocResource a, allocAmount a) | a <- allocations]

-- | A fitting aggregate is admitted exactly: there is no hidden headroom, so one
-- unit over the budget refuses.
admitAggregate :: Map Resource Integer -> [Allocation] -> Either [AggregateProblem] ()
admitAggregate budget allocations
  | null problems = Right ()
  | otherwise = Left problems
 where
  keys = fmap allocKey allocations
  problems =
    [DoubleReservation key | key <- nub keys, length (filter (== key) keys) > 1]
      <> [NegativeAllocation (allocKey a) | a <- allocations, allocAmount a < 0]
      <> concat
        [ case Map.lookup resource budget of
            Nothing -> [UnbudgetedResource resource]
            Just limit -> [OverBudget resource total limit | total > limit]
        | (resource, total) <- Map.toList (aggregateTotals allocations)
        ]

-- | One immutable policy generates both the launch limits and the guard limits.
data Policy = Policy
  { policyMemoryBytes :: !Integer
  , policyCpuMillis :: !Integer
  , policyPids :: !Integer
  , policyReserveBytes :: !Integer
  }
  deriving stock (Eq, Show)

data PolicyProblem
  = NonPositivePolicyField Text
  | ReserveNotBelowMemory
  deriving stock (Eq, Show)

mkPolicy :: Integer -> Integer -> Integer -> Integer -> Either PolicyProblem Policy
mkPolicy memory cpu pids reserve
  | memory <= 0 = Left (NonPositivePolicyField "memory")
  | cpu <= 0 = Left (NonPositivePolicyField "cpu")
  | pids <= 0 = Left (NonPositivePolicyField "pids")
  | reserve < 0 = Left (NonPositivePolicyField "reserve")
  | reserve >= memory = Left ReserveNotBelowMemory
  | otherwise = Right (Policy memory cpu pids reserve)

data LaunchLimits = LaunchLimits
  { launchMemoryBytes :: !Integer
  , launchCpuMillis :: !Integer
  , launchPids :: !Integer
  }
  deriving stock (Eq, Show)

data GuardLimits = GuardLimits
  { guardMemoryBytes :: !Integer
  , guardCpuMillis :: !Integer
  , guardPids :: !Integer
  , guardReserveBytes :: !Integer
  }
  deriving stock (Eq, Show)

launchLimits :: Policy -> LaunchLimits
launchLimits policy = LaunchLimits (policyMemoryBytes policy) (policyCpuMillis policy) (policyPids policy)

guardLimits :: Policy -> GuardLimits
guardLimits policy =
  GuardLimits
    (policyMemoryBytes policy)
    (policyCpuMillis policy)
    (policyPids policy)
    (policyReserveBytes policy)

data Observation = Observation
  { observedMemoryBytes :: !Integer
  , observedCpuIdlePercent :: !Int
  }
  deriving stock (Eq, Show)

data Enforcement = Continue | StopForQuota
  deriving stock (Eq, Show)

-- | A quota is enforced; CPU idleness is diagnostic only and never stops work.
enforce :: Policy -> Observation -> Enforcement
enforce policy observation
  | observedMemoryBytes observation > policyMemoryBytes policy = StopForQuota
  | otherwise = Continue

data CgroupLimit = Unlimited | Limited !Integer | MalformedLimit !Text
  deriving stock (Eq, Show)

data CgroupLimits = CgroupLimits
  { cgMemory :: !CgroupLimit
  , cgCpuMillis :: !CgroupLimit
  , cgMemoryCurrent :: !(Maybe Integer)
  , cgSwapCurrent :: !(Maybe Integer)
  }
  deriving stock (Eq, Show)

-- | The tightest limit along the ancestry. An unlimited ancestor constrains
-- nothing; a malformed ancestor is not treated as unlimited.
data Effective = EffectiveUnlimited | EffectiveLimit' !Integer | EffectiveMalformed !Text
  deriving stock (Eq, Show)

cgroupRoot :: FilePath
cgroupRoot = "/sys/fs/cgroup"

readText :: FilePath -> IO (Maybe Text)
readText path = do
  exists <- doesFileExist path
  if not exists
    then pure Nothing
    else do
      content <- try (ByteString.readFile path) :: IO (Either IOException ByteString.ByteString)
      pure
        (either (const Nothing) (Just . Text.strip . Text.Encoding.decodeUtf8With lenientDecode) content)

limitOf :: Maybe Text -> Maybe CgroupLimit
limitOf = fmap $ \text ->
  if text == "max"
    then Unlimited
    else maybe (MalformedLimit text) Limited (parseNonNegative text)

cpuLimitOf :: Maybe Text -> Maybe CgroupLimit
cpuLimitOf = fmap $ \text -> case Text.words text of
  ["max", _] -> Unlimited
  [quota, period]
    | Just q <- parseNonNegative quota
    , Just p <- parseNonNegative period
    , p > 0 ->
        Limited ((q * 1000) `div` p)
  _ -> MalformedLimit text

-- | The limits of one cgroup directory; 'Nothing' when it publishes no memory
-- limit file, which is missing metadata rather than an unlimited cgroup.
readCgroupLimits :: FilePath -> IO (Maybe CgroupLimits)
readCgroupLimits directory = do
  memory <- limitOf <$> readText (directory </> "memory.max")
  cpu <- cpuLimitOf <$> readText (directory </> "cpu.max")
  current <- (>>= parseNonNegative) <$> readText (directory </> "memory.current")
  swap <- (>>= parseNonNegative) <$> readText (directory </> "memory.swap.current")
  pure $ case memory of
    Nothing -> Nothing
    Just limit -> Just (CgroupLimits limit (fromMaybe Unlimited cpu) current swap)

-- | The root directory then each component of the relative path, in order.
readAncestry :: FilePath -> [FilePath] -> IO (Maybe [CgroupLimits])
readAncestry root components = do
  let directories = scanl (</>) root components
  found <- traverse readCgroupLimits directories
  pure (sequence found)

effectiveOf :: (CgroupLimits -> CgroupLimit) -> [CgroupLimits] -> Effective
effectiveOf field ancestry = case [text | MalformedLimit text <- limits] of
  text : _ -> EffectiveMalformed text
  [] -> case [value | Limited value <- limits] of
    [] -> EffectiveUnlimited
    values -> EffectiveLimit' (minimum values)
 where
  limits = fmap field ancestry

-- | The cgroup v2 path of this process, relative to the cgroup root.
readSelfCgroupPath :: IO (Maybe [FilePath])
readSelfCgroupPath = readPidCgroupPath' "self"

readPidCgroupPath :: Int -> IO (Maybe [FilePath])
readPidCgroupPath pid = readPidCgroupPath' (show pid)

readPidCgroupPath' :: String -> IO (Maybe [FilePath])
readPidCgroupPath' name = do
  content <- readText ("/proc" </> name </> "cgroup")
  pure $ do
    text <- content
    line <- case [l | l <- Text.lines text, "0::" `Text.isPrefixOf` l] of
      first : _ -> Just first
      [] -> Nothing
    pure (filter (not . null) (splitSlash (Text.unpack (Text.drop 3 line))))
 where
  splitSlash path = case break (== '/') path of
    (component, []) -> [component]
    (component, _ : rest) -> component : splitSlash rest

-- | Memory, swap and disk are separate observations; pressure is a fourth and
-- may legitimately be unpublished.
data HostObservation = HostObservation
  { hostMemoryAvailable :: !(Maybe Integer)
  , hostSwapFree :: !(Maybe Integer)
  , hostDiskFree :: !(Maybe Integer)
  , hostMemoryPressure :: !(Maybe Text)
  }
  deriving stock (Eq, Show)

readHostObservation :: FilePath -> IO HostObservation
readHostObservation diskPath = do
  meminfo <- readText "/proc/meminfo"
  pressure <- readText "/proc/pressure/memory"
  disk <- diskFreeBytes diskPath
  let kb key = meminfo >>= \text -> kbValue key text
  pure
    HostObservation
      { hostMemoryAvailable = (* 1024) <$> kb "MemAvailable:"
      , hostSwapFree = (* 1024) <$> kb "SwapFree:"
      , hostDiskFree = disk
      , hostMemoryPressure = pressure
      }
 where
  kbValue key text = case [Text.words line | line <- Text.lines text, key `Text.isPrefixOf` line] of
    (_ : value : _) : _ -> parseNonNegative value
    _ -> Nothing

-- | Free bytes on the filesystem holding the path, from the typed subprocess
-- interpreter; 'Nothing' when it cannot be read.
diskFreeBytes :: FilePath -> IO (Maybe Integer)
diskFreeBytes path = do
  outcome <- capture defaultSubprocessEnv (subprocess "stat" ["-f", "-c", "%a %S", Text.pack path])
  pure $ case outcome of
    ProcessSucceeded transcript -> case Text.words (processTranscriptStdout transcript) of
      [blocks, size] -> (*) <$> parseNonNegative blocks <*> parseNonNegative size
      _ -> Nothing
    ProcessFailed _ -> Nothing

-- | A stop that left members behind is not a stop.
data StopOutcome = StopClean | StopEscalated | StopIncomplete [Int]
  deriving stock (Eq, Show)

classifyStop :: RetireResult -> StopOutcome
classifyStop result
  | not (null (remainingMembers result)) = StopIncomplete (remainingMembers result)
  | escalatedToKill result = StopEscalated
  | otherwise = StopClean
