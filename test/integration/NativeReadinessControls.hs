{-# LANGUAGE OverloadedStrings #-}

-- | Actual complete on-policy readiness, separate from sealed qualification.
-- One serial CLI child owns each original five-seed cohort. Physical readback
-- consumes that child's actual publication and cannot manufacture a pass.
module NativeReadinessControls (groups) where

import Control.Concurrent.MVar (newMVar, withMVar)
import Control.Monad (forM_, when)
import Control.Monad.Reader (runReaderT)
import Data.Aeson (encode, object, (.=))
import Data.ByteString qualified as BS
import Data.ByteString.Lazy qualified as LBS
import Data.List (find)
import Data.Maybe (isNothing)
import Data.Text (Text)
import Data.Text qualified as Text
import Data.Text.Encoding qualified as TextEncoding
import Data.Text.IO qualified as TextIO
import System.Directory
  ( canonicalizePath
  , copyFile
  , createDirectoryIfMissing
  , doesDirectoryExist
  , doesFileExist
  , listDirectory
  , pathIsSymbolicLink
  )
import System.Environment (lookupEnv)
import System.FilePath ((</>))
import System.IO.Temp (createTempDirectory)
import Test.Tasty (TestTree, testGroup, withResource)
import Test.Tasty.HUnit (assertBool, assertFailure, testCase, (@?=))

import JitML.Env.Build (GlobalFlags (..), buildEnv, defaultGlobalFlags)
import JitML.Plan.NativeSingletonPlan qualified as Singleton
import JitML.Plan.Plan qualified as Plan
import JitML.Product.Matrix qualified as Matrix
import JitML.Product.NativeQualificationReference qualified as Reference
import JitML.Product.NativeRlCohortPlan qualified as Cohort
import JitML.Product.SourceDigest qualified as Source
import JitML.Product.ValidationRecord (sha256Hex)
import JitML.Sub.Subprocess (Subprocess (..), subprocess)
import JitML.Sub.TerminalOutcome (TerminalOutcome (CompletedSuccess))
import JitML.Substrate (Substrate (LinuxCPU))

import NativeDirectReadiness (readDirectReadiness)
import SupervisedReadinessControls (physicalContainerIdentity, runCaptured, successfulCapture)

expectRight :: (Show error) => Either error value -> IO value
expectRight = either (\reason -> assertFailure (show reason) >> fail "unreachable") pure

-- Original eight failure rows, plus the two otherwise passing A2C rows whose
-- optimizer changed. The canonical cohort supplies every seed and work unit.
-- Deadlines are wall-clock bounds in seconds, not work budgets. They allow
-- roughly twice the slowest time measured on a contended four-core host.
rows :: [(Text, Int)]
rows =
  [ ("PPO/mountain-car", 10800)
  , ("PPO/key-door-grid", 14400)
  , ("A2C/cartpole", 3600)
  , ("A2C/mountain-car", 3600)
  , ("A2C/lunar-lander", 3600)
  , ("A2C/key-door-grid", 10800)
  , ("MaskablePPO/mountain-car", 10800)
  , ("MaskablePPO/key-door-grid", 43200)
  , ("RecurrentPPO/mountain-car", 57600)
  , ("RecurrentPPO/key-door-grid", 57600)
  ]

groups :: [TestTree]
groups =
  [ withResource (newMVar ()) (const (pure ())) $ \lock ->
      testGroup
        "Phase 304.1 affected on-policy rows"
        [ testCase (Text.unpack row <> " retains five real outcomes and physical served replay") $
            lock >>= \mutex -> withMVar mutex (\() -> runAffectedRow row deadline)
        | (row, deadline) <- rows
        ]
  ]

runAffectedRow :: Text -> Int -> IO ()
runAffectedRow row deadline = do
  forM_ ["JITML_PRODUCT_ROW_FILTER", "JITML_PRODUCT_SCENARIO_INVOCATION"] $ \name -> do
    override <- lookupEnv name
    assertBool (name <> " must be absent for direct complete readiness") (isNothing override)
  source <- expectRight =<< Source.computeSourceStamp
  batch <- expectRight (Cohort.mkCanonicalNativeRlCohorts LinuxCPU)
  cohort <-
    maybe (assertFailure "readiness row is absent from the canonical batch" >> fail "unreachable") pure $
      find
        ((== row) . Matrix.rowId . Cohort.nativeRlCohortPlanRow)
        (Cohort.nativeRlCohortBatchPlans batch)
  let parent = ".build/runtime/native-readiness" </> Text.unpack (Source.stampSha256 source)
  createDirectoryIfMissing True parent
  directory <-
    createTempDirectory parent (Text.unpack (Text.replace "/" "-" row) <> ".") >>= canonicalizePath
  let workspace = directory </> "workspace"
      cache = directory </> "cache"
      dataDirectory = directory </> "data"
  createDirectoryIfMissing True workspace
  forM_ ["app", "gen", "src", "test", "dhall", "experiments", "share"] $ \name ->
    copyTree name (workspace </> name)
  forM_ ["cabal.project", "jitml.cabal"] $ \name -> copyFile name (workspace </> name)
  doesFileExist (workspace </> ".build/runtime/cluster-publication.json") >>= (@?= False)
  workspaceSource <- expectRight =<< Source.computeSourceStampIn workspace
  workspaceSource @?= source
  cli <-
    canonicalizePath . Text.unpack . Text.strip
      =<< successfulCapture (directory </> "lookup-cli") (subprocess "cabal" ["list-bin", "exe:jitml"])
  executable <- sha256Hex <$> BS.readFile cli
  container <- expectRight . physicalContainerIdentity =<< TextIO.readFile "/proc/self/mountinfo"
  image <-
    Text.strip
      <$> successfulCapture
        (directory </> "image")
        (subprocess "docker" ["inspect", "--format", "{{.Image}}", container])
  assertBool
    "actual client image SHA is absent"
    ("sha256:" `Text.isPrefixOf` image && Text.length image == 71)
  memory <- Text.strip <$> TextIO.readFile "/sys/fs/cgroup/memory.max"
  swap <- Text.strip <$> TextIO.readFile "/sys/fs/cgroup/memory.swap.max"
  cpu <- Text.strip <$> TextIO.readFile "/sys/fs/cgroup/cpu.max"
  assertBool
    "readiness requires the bounded 4-GiB client or stopped-cluster 6-GiB slot"
    (memory `elem` ["4294967296", "6442450944"])
  swap @?= "0"
  case fmap (reads . Text.unpack) (Text.words cpu) :: [[(Integer, String)]] of
    [[(quota, "")], [(period, "")]] -> assertBool "CPU quota exceeds one core" (quota > 0 && period > 0 && quota <= period)
    _ -> assertFailure "CPU quota is absent or unbounded"
  whenSixGiB memory directory
  let command =
        ( subprocess
            cli
            [ "--cache-dir"
            , Text.pack cache
            , "--data-dir"
            , Text.pack dataDirectory
            , "internal"
            , "train-and-publish-product-rows"
            , "--linux-cpu"
            , "--row"
            , row
            ]
        )
          { subprocessWorkingDirectory = Just workspace
          }
      ledger terminal =
        object
          [ "row" .= row
          , "source_sha256" .= Source.stampSha256 source
          , "cli_sha256" .= executable
          , "runtime_image" .= image
          , "cohort_plan" .= Plan.planIdText (Cohort.nativeRlCohortPlanId cohort)
          , "complete_prescribed_recipe"
              .= TextEncoding.decodeUtf8Lenient (Cohort.nativeRlCohortPlanTransport cohort)
          , "serving_plan"
              .= Plan.planIdText
                ( Singleton.nativeSingletonPlanId
                    (Cohort.nativeRlSeedPlanSingleton (Cohort.nativeRlCohortServingChild cohort))
                )
          , "cache" .= cache
          , "workspace" .= workspace
          , "deadline_seconds" .= deadline
          , "memory_max" .= memory
          , "memory_swap_max" .= swap
          , "cpu_max" .= cpu
          , "command" .= show command
          , "terminal" .= terminal
          , "classification"
              .= ("actual affected-row engineering readiness; no sealed campaign authority" :: Text)
          ]
  LBS.writeFile (directory </> "admission.json") (encode (ledger (Nothing :: Maybe String)))
  (terminal, captured) <- runCaptured (directory </> "cli") (deadline * 1000000) command
  LBS.writeFile (directory </> "attempt.json") (encode (ledger (Just (show terminal))))
  terminal @?= CompletedSuccess
  after <- expectRight =<< Source.computeSourceStamp
  after @?= source
  copiedAfter <- expectRight =<< Source.computeSourceStampIn workspace
  copiedAfter @?= source
  executableAfter <- sha256Hex <$> BS.readFile cli
  executableAfter @?= executable
  reference <- case filter (Text.isPrefixOf Reference.nativeQualificationReceiptPrefix) (Text.lines captured) of
    [line] -> expectRight (Reference.parseNativeQualificationReference line)
    _ ->
      assertFailure "actual CLI must emit exactly one complete native publication reference"
        >> fail "unreachable"
  env <- buildEnv defaultGlobalFlags {globalCacheDir = Just cache, globalDataDir = Just dataDirectory}
  expectRight =<< runReaderT (readDirectReadiness workspace source executable row reference) env
  -- A valid retained publication does not prove a different row, source or
  -- executable. These counterfactual reads never start another training run.
  forM_
    [ (source, Text.replicate 64 "0", row)
    , (source, executable, "unallocated/readiness-row")
    , (source {Source.stampSha256 = Text.replicate 64 "0"}, executable, row)
    ]
    $ \(wrongSource, wrongExecutable, wrongRow) -> do
      rejected <-
        runReaderT (readDirectReadiness workspace wrongSource wrongExecutable wrongRow reference) env
      case rejected of
        Left _ -> pure ()
        Right _ -> assertFailure "a foreign expected identity admitted the retained publication"
  LBS.writeFile
    (directory </> "readback.json")
    (encode (ledger (Just ("physical readback passed" :: String))))

whenSixGiB :: Text -> FilePath -> IO ()
whenSixGiB memory directory = when (memory == "6442450944") $ do
  running <-
    successfulCapture
      (directory </> "cluster-stopped")
      (subprocess "docker" ["ps", "--format", "{{.Names}}"])
  assertBool
    "the 6-GiB slot requires stopped Kind nodes"
    (all (`notElem` Text.lines running) ["jitml-linux-cpu-control-plane", "jitml-linux-cpu-worker"])

copyTree :: FilePath -> FilePath -> IO ()
copyTree source destination = do
  symbolic <- pathIsSymbolicLink source
  assertBool "source-identical readiness workspace refuses symbolic links" (not symbolic)
  directory <- doesDirectoryExist source
  if directory
    then do
      createDirectoryIfMissing True destination
      entries <- listDirectory source
      forM_ entries $ \entry -> copyTree (source </> entry) (destination </> entry)
    else copyFile source destination
