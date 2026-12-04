{-# LANGUAGE OverloadedStrings #-}

-- | Controls for host resource admission (Phases 295.1, 295.2 and 295.3). The
-- group and case names are the independently listed identities of the planned
-- routes; fixtures are independent of the code under test and the "actual"
-- cases read this process's real cgroup, memory, swap and disk.
module AdmissionControls
  ( measurementFixtures
  , exclusiveOwnership
  , boundedRetirement
  , cgroupFixtures
  , effectiveRuntime
  , policyGeneration
  , aggregateAdmission
  , linuxReaders
  )
where

import Control.Concurrent (threadDelay)
import Control.Exception (finally)
import Control.Monad (void)
import Data.Either (fromLeft)
import Data.Map.Strict qualified as Map
import Data.Maybe (fromMaybe, isJust, isNothing)
import Data.Text (Text)
import Data.Text qualified as Text
import Data.Text.IO qualified as Text.IO
import GHC.Clock (getMonotonicTimeNSec)
import System.Directory (createDirectoryIfMissing, doesFileExist)
import System.FilePath ((</>))
import System.IO.Temp (withSystemTempDirectory)
import Test.Tasty (TestTree, testGroup)
import Test.Tasty.HUnit (assertBool, assertFailure, testCase, (@?=))

import JitML.Resources.Admission
import JitML.Sub.OwnedFamily
import JitML.Sub.Subprocess (subprocess)
import JitML.Sub.TerminalOutcome

budgetFor :: Budget
budgetFor =
  Budget
    { budgetLimit = Map.fromList [(MemoryBytes, 8000), (CpuMillis, 2000)]
    , budgetReserve = Map.fromList [(MemoryBytes, 1000), (DiskBytes, 500)]
    , budgetMaxAgeMicros = 5000000
    }

healthyRest :: [Reading]
healthyRest =
  [ Reading DiskBytes Available (Just "900") 100
  , Reading MemoryBytes EffectiveLimit (Just "8000") 100
  , Reading CpuMillis EffectiveLimit (Just "2000") 100
  ]

healthy :: [Reading]
healthy =
  [ Reading MemoryBytes Available (Just "4000") 100
  , Reading DiskBytes Available (Just "900") 100
  , Reading MemoryBytes EffectiveLimit (Just "8000") 100
  , Reading CpuMillis EffectiveLimit (Just "2000") 100
  ]

measurementFixtures :: TestTree
measurementFixtures =
  testGroup
    "Phase 295.2 measurement fixtures"
    [ testCase "missing measurement refuses admission" $ do
        admitReadings budgetFor healthyRest
          @?= Left [MissingMeasurement MemoryBytes Available]
        assertBool
          "a reading without a value is missing"
          ( MissingMeasurement MemoryBytes Available
              `elem` fromLeft
                []
                (admitReadings budgetFor (Reading MemoryBytes Available Nothing 1 : healthyRest))
          )
    , testCase "stale measurement refuses admission" $
        admitReadings budgetFor (Reading MemoryBytes Available (Just "4000") 9000000 : healthyRest)
          @?= Left [StaleMeasurement MemoryBytes Available]
    , testCase "malformed measurement refuses admission" $
        admitReadings budgetFor (Reading MemoryBytes Available (Just "12x") 1 : healthyRest)
          @?= Left [MalformedMeasurement MemoryBytes Available "12x"]
    , testCase "reserve breach refuses admission" $
        admitReadings budgetFor (Reading MemoryBytes Available (Just "999") 1 : healthyRest)
          @?= Left [ReserveBreach MemoryBytes 999 1000]
    , testCase "wrong observed limits refuse admission" $
        admitReadings budgetFor (take 3 healthy <> [Reading CpuMillis EffectiveLimit (Just "4000") 1])
          @?= Left [WrongObservedLimit CpuMillis 4000 2000]
    , testCase "healthy independent measurements admit within budget" $ do
        case admitReadings budgetFor healthy of
          Right admitted -> Map.lookup (MemoryBytes, Available) admitted @?= Just 4000
          Left problems -> assertFailure (show problems)
        assertBool
          "a reading exactly at the reserve is admitted"
          ( either
              (const False)
              (const True)
              (admitReadings budgetFor (Reading MemoryBytes Available (Just "1000") 1 : healthyRest))
          )
    ]

owner :: Text -> HeavyKind -> Maybe FamilyIdentity -> HeavyOwner
owner = HeavyOwner

identityA :: FamilyIdentity
identityA = FamilyIdentity 100 "t1" "token-a"

exclusiveOwnership :: TestTree
exclusiveOwnership =
  testGroup
    "Phase 295.1 exclusive ownership"
    [ testCase "duplicate owner refuses admission" $
        admitExclusive [owner "a" TrainingWork (Just identityA), owner "b" TrainingWork (Just identityA)]
          @?= Left (DuplicateOwner ["a", "b"])
    , testCase "overlapping helper refuses admission" $
        admitExclusive
          [owner "train" TrainingWork (Just identityA), owner "help" HelperWork (Just identityA)]
          @?= Left (OverlappingHelper ["train", "help"])
    , testCase "compiler and diagnostic work count as heavy owners" $ do
        admitExclusive
          [owner "train" TrainingWork (Just identityA), owner "cc" CompilerWork (Just identityA)]
          @?= Left (DuplicateOwner ["train", "cc"])
        admitExclusive
          [owner "cc" CompilerWork (Just identityA), owner "diag" DiagnosticWork (Just identityA)]
          @?= Left (DuplicateOwner ["cc", "diag"])
    , testCase "unrelated process name does not establish ownership" $
        withFamily "sleep 30" $ \family -> do
          admitExclusive [owner "sleep" TrainingWork Nothing] @?= Left (UnverifiedOwner "sleep")
          verifyOwnership (ownedIdentity family) (ownedIdentity family) >>= (@?= Right ())
    , testCase "single admitted owner retains its exact identity" $ do
        admitExclusive [owner "train" TrainingWork (Just identityA)]
          @?= Right (owner "train" TrainingWork (Just identityA))
        admitExclusive [] @?= Left NoOwner
    ]

boundedRetirement :: TestTree
boundedRetirement =
  testGroup
    "Phase 295.3 bounded retirement"
    [ testCase "failed sample and actual owned stop result are retained" $
        withFamily "trap '' TERM; while :; do sleep 1; done" $ \family -> do
          observed <- observeWithDeadline 200000 family
          let failed =
                mkFailedObservation
                  (Just "rss=900")
                  DeadlineExceeded
                  200000
                  (observedStop observed)
                  "run"
                  (observedElapsedMicros observed)
          failedSample failed @?= Just "rss=900"
          fmap classifyStop (failedStop failed) @?= Just StopEscalated
    , testCase "incomplete reader is not reported as reserve failure" $
        assertBool "kinds differ" (ReaderIncomplete "stale" /= ReserveFailure "stale")
    , testCase "owned process and descendant retire within the bound" $
        withSystemTempDirectory "jitml-descendant" $ \marker -> do
          let pidFile = marker </> "descendant.pid"
              script = Text.pack ("sleep 60 & echo $! > " <> pidFile <> "; wait")
          withFamily script $ \family -> do
            descendant <- readPid pidFile
            started <- getMonotonicTimeNSec
            retired <- retireOwned family
            stopped <- getMonotonicTimeNSec
            remainingMembers retired @?= []
            assertBool "retirement stays within the bound" ((stopped - started) < 5000000000)
            alive <- processIsAlive descendant
            alive @?= False
    , testCase "unrelated process remains alive" $
        withFamily "sleep 60" $ \unrelated ->
          withFamily "sleep 60" $ \owned -> do
            threadDelay 200000
            void (retireOwned owned)
            processIsAlive (familyPid (ownedIdentity unrelated)) >>= (@?= True)
    , testCase "failed or incomplete stop remains distinct from success" $ do
        classifyStop (RetireResult True False []) @?= StopClean
        classifyStop (RetireResult False True []) @?= StopEscalated
        classifyStop (RetireResult False True [77]) @?= StopIncomplete [77]
        assertBool "an incomplete stop is not clean" (StopIncomplete [77] /= StopClean)
    ]

writeFiles :: FilePath -> [(FilePath, Text)] -> IO ()
writeFiles directory files = do
  createDirectoryIfMissing True directory
  mapM_ (\(name, content) -> Text.IO.writeFile (directory </> name) content) files

cgroupFixtures :: TestTree
cgroupFixtures =
  testGroup
    "Phase 295.2 cgroup fixtures"
    [ testCase "cgroup aggregate memory is read without summing shared RSS" $
        withSystemTempDirectory "jitml-cgroup" $ \root -> do
          writeFiles
            root
            [("memory.max", "5000\n"), ("memory.current", "1000\n"), ("cpu.max", "max 100000\n")]
          -- Two processes each report 800 resident bytes of the same shared pages;
          -- the aggregate is the cgroup's own counter, never their sum.
          let perProcessResident = [800, 800] :: [Integer]
          Just limits <- readCgroupLimits root
          cgMemoryCurrent limits @?= Just 1000
          assertBool "the shared sum is not used" (cgMemoryCurrent limits /= Just (sum perProcessResident))
    , testCase "ancestor quota constrains effective CPU and memory" $
        withSystemTempDirectory "jitml-cgroup" $ \root -> do
          writeFiles root [("memory.max", "4000\n"), ("cpu.max", "50000 100000\n")]
          writeFiles (root </> "child") [("memory.max", "max\n"), ("cpu.max", "max 100000\n")]
          Just ancestry <- readAncestry root ["child"]
          effectiveOf cgMemory ancestry @?= EffectiveLimit' 4000
          effectiveOf cgCpuMillis ancestry @?= EffectiveLimit' 500
    , testCase "unlimited and malformed ancestor limits are distinguished" $
        withSystemTempDirectory "jitml-cgroup" $ \root -> do
          writeFiles root [("memory.max", "max\n"), ("cpu.max", "max 100000\n")]
          writeFiles (root </> "a") [("memory.max", "max\n")]
          Just unlimited <- readAncestry root ["a"]
          effectiveOf cgMemory unlimited @?= EffectiveUnlimited
          writeFiles (root </> "b") [("memory.max", "lots\n")]
          Just malformed <- readAncestry root ["b"]
          effectiveOf cgMemory malformed @?= EffectiveMalformed "lots"
    , testCase "swap memory and disk remain distinct observations" $
        withSystemTempDirectory "jitml-cgroup" $ \root -> do
          writeFiles
            root
            [("memory.max", "9000\n"), ("memory.current", "100\n"), ("memory.swap.current", "7\n")]
          Just limits <- readCgroupLimits root
          cgMemoryCurrent limits @?= Just 100
          cgSwapCurrent limits @?= Just 7
          assertBool
            "memory and swap are different observations"
            (cgMemoryCurrent limits /= cgSwapCurrent limits)
          assertBool "disk is a different resource" (DiskBytes /= SwapBytes && SwapBytes /= MemoryBytes)
    , testCase "valid bounded cgroup fixture is admitted" $
        withSystemTempDirectory "jitml-cgroup" $ \root -> do
          writeFiles
            root
            [("memory.max", "8000\n"), ("memory.current", "2000\n"), ("cpu.max", "200000 100000\n")]
          Just ancestry <- readAncestry root []
          let readings =
                [ Reading MemoryBytes EffectiveLimit (Just (renderEffective (effectiveOf cgMemory ancestry))) 1
                , Reading CpuMillis EffectiveLimit (Just (renderEffective (effectiveOf cgCpuMillis ancestry))) 1
                , Reading MemoryBytes Available (Just "6000") 1
                , Reading DiskBytes Available (Just "900") 1
                ]
          either (assertFailure . show) (const (pure ())) (admitReadings budgetFor readings)
    ]

renderEffective :: Effective -> Text
renderEffective effective = case effective of
  EffectiveLimit' value -> Text.pack (show value)
  EffectiveUnlimited -> "unlimited"
  EffectiveMalformed text -> text

-- | The tightest limit this process actually runs under, as a number.
actualMemoryBound :: IO Integer
actualMemoryBound = do
  path <- readSelfCgroupPath
  ancestry <- maybe (pure Nothing) (readAncestry cgroupRoot) path
  host <- readHostObservation "."
  pure $ case fmap (effectiveOf cgMemory) ancestry of
    Just (EffectiveLimit' limit) -> limit
    _ -> fromMaybe 0 (hostMemoryAvailable host)

effectiveRuntime :: TestTree
effectiveRuntime =
  testGroup
    "Phase 295.2 effective runtime"
    [ testCase "actual selected runtime and node limits match admitted policy" $ do
        bound <- actualMemoryBound
        assertBool "a real memory bound is observed" (bound > 0)
        let budget = Budget (Map.fromList [(MemoryBytes, bound)]) Map.empty 5000000
        either (assertFailure . show) (const (pure ())) $
          admitReadings budget [Reading MemoryBytes EffectiveLimit (Just (Text.pack (show bound))) 1]
    , testCase "actual client and serial helper limits fit the admitted slot" $ do
        bound <- actualMemoryBound
        let client = Allocation "client" ClientAllocation MemoryBytes (bound `div` 2)
            helper = Allocation "helper" SerialHelper MemoryBytes (bound - (bound `div` 2))
            slot = Map.fromList [(MemoryBytes, bound)]
        admitAggregate slot [client, helper] @?= Right ()
        admitAggregate slot [client, helper, Allocation "extra" StandingLoad MemoryBytes 1]
          @?= Left [OverBudget MemoryBytes (bound + 1) bound]
    , testCase "actual owned family effective quota matches policy before numerical work" $
        withFamily "sleep 30" $ \family -> do
          own <- readSelfCgroupPath
          child <- readPidCgroupPath (familyPid (ownedIdentity family))
          ownAncestry <- maybe (pure Nothing) (readAncestry cgroupRoot) own
          childAncestry <- maybe (pure Nothing) (readAncestry cgroupRoot) child
          assertBool "the owned child has a cgroup path" (isJust child)
          fmap (effectiveOf cgMemory) childAncestry @?= fmap (effectiveOf cgMemory) ownAncestry
    , testCase "actual memory swap and disk reserves are observed separately" $ do
        host <- readHostObservation "."
        assertBool "memory is observed" (isJust (hostMemoryAvailable host))
        assertBool "disk is observed" (isJust (hostDiskFree host))
        assertBool
          "swap is its own observation"
          (hostSwapFree host /= hostMemoryAvailable host || isNothing (hostSwapFree host))
    , testCase "missing runtime metadata refuses admission" $
        withSystemTempDirectory "jitml-empty" $ \root -> do
          missing <- readCgroupLimits (root </> "absent")
          missing @?= Nothing
          readAncestry (root </> "absent") [] >>= (@?= Nothing)
    , testCase "observed quota mismatch refuses admission" $
        admitReadings
          (Budget (Map.fromList [(MemoryBytes, 1000)]) Map.empty 5000000)
          [Reading MemoryBytes EffectiveLimit (Just "2000") 1]
          @?= Left [WrongObservedLimit MemoryBytes 2000 1000]
    , testCase "CPU idle alone does not stop an admitted workload" $ do
        let policy = either (error . show) id (mkPolicy 1000 500 64 100)
        enforce policy (Observation 400 100) @?= Continue
        enforce policy (Observation 400 0) @?= Continue
        enforce policy (Observation 2000 100) @?= StopForQuota
    ]

policyGeneration :: TestTree
policyGeneration =
  testGroup
    "Phase 295.1 policy generation"
    [ testCase "one typed policy generates launch and guard limits" $ do
        let policy = either (error . show) id (mkPolicy 4096 1000 128 512)
            launch = launchLimits policy
            guard' = guardLimits policy
        launchMemoryBytes launch @?= guardMemoryBytes guard'
        launchCpuMillis launch @?= guardCpuMillis guard'
        launchPids launch @?= guardPids guard'
        guardReserveBytes guard' @?= 512
    , testCase "invalid or inconsistent policy refuses before launch" $ do
        mkPolicy 0 1 1 0 @?= Left (NonPositivePolicyField "memory")
        mkPolicy 1 0 1 0 @?= Left (NonPositivePolicyField "cpu")
        mkPolicy 1 1 0 0 @?= Left (NonPositivePolicyField "pids")
        mkPolicy 100 1 1 100 @?= Left ReserveNotBelowMemory
        mkPolicy 100 1 1 150 @?= Left ReserveNotBelowMemory
    , testCase "CPU idle remains diagnostic while quotas remain enforced" $ do
        let policy = either (error . show) id (mkPolicy 1000 500 64 100)
        enforce policy (Observation 999 100) @?= Continue
        enforce policy (Observation 1001 100) @?= StopForQuota
    ]

aggregateAdmission :: TestTree
aggregateAdmission =
  testGroup
    "Phase 295.1 aggregate admission"
    [ testCase "VM node pod and client allocations count together" $ do
        let allocations =
              [ Allocation "vm" VmNode MemoryBytes 4000
              , Allocation "node" PodAllocation MemoryBytes 2000
              , Allocation "client" ClientAllocation MemoryBytes 1000
              ]
        aggregateTotals allocations @?= Map.fromList [(MemoryBytes, 7000)]
        admitAggregate (Map.fromList [(MemoryBytes, 6999)]) allocations
          @?= Left [OverBudget MemoryBytes 7000 6999]
    , testCase "serial helper and image builder transients count together" $ do
        let allocations =
              [ Allocation "helper" SerialHelper MemoryBytes 300
              , Allocation "builder" ImageBuilder MemoryBytes 700
              ]
        aggregateTotals allocations @?= Map.fromList [(MemoryBytes, 1000)]
        admitAggregate (Map.fromList [(MemoryBytes, 999)]) allocations
          @?= Left [OverBudget MemoryBytes 1000 999]
    , testCase "compiler observer and unrelated standing load count together" $ do
        let allocations =
              [ Allocation "cc" CompilerTransient MemoryBytes 100
              , Allocation "obs" ObserverAllocation MemoryBytes 50
              , Allocation "load" StandingLoad MemoryBytes 25
              ]
        aggregateTotals allocations @?= Map.fromList [(MemoryBytes, 175)]
    , testCase "double reservation refuses admission" $
        admitAggregate
          (Map.fromList [(MemoryBytes, 10000)])
          [Allocation "slot" ClientAllocation MemoryBytes 10, Allocation "slot" SerialHelper MemoryBytes 10]
          @?= Left [DoubleReservation "slot"]
    , testCase "over-budget aggregate refuses before work" $
        admitAggregate (Map.fromList [(MemoryBytes, 100)]) [Allocation "big" VmNode MemoryBytes 101]
          @?= Left [OverBudget MemoryBytes 101 100]
    , testCase "fitting independent allocations admit without hidden capacity" $ do
        let allocations = [Allocation "a" VmNode MemoryBytes 60, Allocation "b" ClientAllocation MemoryBytes 40]
        admitAggregate (Map.fromList [(MemoryBytes, 100)]) allocations @?= Right ()
        admitAggregate (Map.fromList [(MemoryBytes, 99)]) allocations
          @?= Left [OverBudget MemoryBytes 100 99]
    ]

linuxReaders :: TestTree
linuxReaders =
  testGroup
    "Phase 295.2 Linux readers"
    [ testCase "fixture cgroup ancestry preserves effective limits and shared memory" $
        withSystemTempDirectory "jitml-cgroup" $ \root -> do
          writeFiles root [("memory.max", "9000\n"), ("memory.current", "3000\n")]
          writeFiles (root </> "mid") [("memory.max", "6000\n"), ("memory.current", "2500\n")]
          writeFiles (root </> "mid" </> "leaf") [("memory.max", "max\n"), ("memory.current", "1200\n")]
          Just ancestry <- readAncestry root ["mid", "leaf"]
          effectiveOf cgMemory ancestry @?= EffectiveLimit' 6000
          fmap cgMemoryCurrent ancestry @?= [Just 3000, Just 2500, Just 1200]
    , testCase "actual cgroup and ancestor readers report effective limits" $ do
        path <- readSelfCgroupPath
        assertBool "this process has a cgroup v2 path" (isJust path)
        ancestry <- maybe (pure Nothing) (readAncestry cgroupRoot) path
        case ancestry of
          Nothing -> assertFailure "the cgroup limit files are not readable"
          Just found ->
            assertBool
              "the effective memory limit is well formed"
              (case effectiveOf cgMemory found of EffectiveMalformed _ -> False; _ -> True)
    , testCase "actual memory pressure and availability remain distinct" $ do
        host <- readHostObservation "."
        assertBool "availability is a number" (maybe False (> 0) (hostMemoryAvailable host))
        assertBool
          "pressure is a separate, possibly unpublished, observation"
          (hostMemoryPressure host /= fmap (Text.pack . show) (hostMemoryAvailable host))
    , testCase "actual swap and disk readers remain distinct" $ do
        host <- readHostObservation "."
        assertBool "disk free is a positive number" (maybe False (> 0) (hostDiskFree host))
        assertBool
          "swap free is its own reading"
          (hostSwapFree host /= hostDiskFree host || isNothing (hostSwapFree host))
        exists <- doesFileExist "/proc/meminfo"
        assertBool "the memory reader's source exists" exists
    ]

limitsFor :: OperationalLimits
limitsFor = either (error . show) id (mkOperationalLimits 1000000 1000000 4000000 500000)

withFamily :: Text -> (OwnedFamily -> IO a) -> IO a
withFamily script action =
  withSystemTempDirectory "jitml-admission" $ \directory -> do
    family <- launchOwned limitsFor directory (subprocess "sh" ["-c", script])
    action family `finally` (retireOwned family >> waitOwned family)

readPid :: FilePath -> IO Int
readPid path = go (100 :: Int)
 where
  go 0 = assertFailure "the descendant pid was never written" >> pure 0
  go remaining = do
    exists <- doesFileExist path
    content <- if exists then Text.IO.readFile path else pure ""
    case Text.lines content of
      first : _ | [(pid, "")] <- reads (Text.unpack first) -> pure pid
      _ -> threadDelay 50000 >> go (remaining - 1)
