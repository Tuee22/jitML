{-# LANGUAGE DataKinds #-}
{-# LANGUAGE GADTs #-}
{-# LANGUAGE OverloadedStrings #-}

-- | Real affected-row readiness, deliberately separate from a sealed campaign.
-- The production CLI runs every prescribed child. Original artifacts, bounded
-- capture and terminal observations remain on disk even when admission fails.
module SupervisedReadinessControls (groups, physicalContainerIdentity, runCaptured, successfulCapture) where

import Control.Exception (finally)
import Control.Monad (void)
import Data.Aeson (Value, encode, object, (.=))
import Data.ByteString qualified as BS
import Data.ByteString.Lazy qualified as LBS
import Data.Foldable (for_)
import Data.List (find)
import Data.Text (Text)
import Data.Text qualified as Text
import Data.Text.IO qualified as TextIO
import System.Directory (canonicalizePath, createDirectoryIfMissing, getCurrentDirectory)
import System.FilePath (makeRelative, splitDirectories, (</>))
import System.IO.Temp (createTempDirectory)
import Test.Tasty (TestTree, testGroup)
import Test.Tasty.HUnit (assertBool, assertFailure, testCase, (@?=))

import JitML.Bootstrap (readExistingLivePublication)
import JitML.Checkpoint.Store qualified as Store
import JitML.Cluster.Publication (publicationSubstrate)
import JitML.Plan.Plan qualified as Plan
import JitML.Product.ChangeImpact qualified as Impact
import JitML.Product.DeviceWitness qualified as Device
import JitML.Product.Matrix qualified as Matrix
import JitML.Product.Publisher qualified as Publisher
import JitML.Product.ServedMetric qualified as Served
import JitML.Product.SourceDigest qualified as Source
import JitML.Product.SupervisedCohortPlan qualified as Cohort
import JitML.Product.SupervisedQualification qualified as Qualification
import JitML.Product.SupervisedQualificationReceipt qualified as Receipt
import JitML.Product.ValidationRecord (sha256Hex)
import JitML.SL.Canonicals qualified as Canonicals
import JitML.SL.Dataset qualified as Dataset
import JitML.Sub.OwnedFamily
import JitML.Sub.Subprocess (Subprocess, subprocess)
import JitML.Sub.TerminalOutcome
import JitML.Substrate (Substrate (LinuxCPU))
import JitML.Training.Budget qualified as Budget

expectRight :: (Show error) => Either error value -> IO value
expectRight = either (\reason -> assertFailure (show reason) >> fail "unreachable") pure

-- Capture bounds are operational, not a change to training budgets or seeds.
-- Each CLI attempt has a twelve-hour deadline and a retained owned directory.
runCaptured :: FilePath -> Int -> Subprocess -> IO (TerminalOutcome, Text)
runCaptured directory deadline command = do
  createDirectoryIfMissing True directory
  limits <- expectRight (mkOperationalLimits 2000000 2000000 12000000 2000000)
  family <- launchOwned limits directory command
  ( do
      observed <- observeWithDeadline deadline family
      result <- waitOwned family
      TextIO.writeFile (directory </> "terminal.txt") (Text.pack (show observed))
      pure (observedOutcome observed, resultStdout result)
    )
    `finally` (retireOwned family >> void (waitOwned family))

successfulCapture :: FilePath -> Subprocess -> IO Text
successfulCapture directory command = do
  (terminal, captured) <- runCaptured directory 60000000 command
  terminal @?= CompletedSuccess
  pure captured

-- Host networking exposes the VM hostname, so HOSTNAME is not a container
-- identity. Docker mounts these two files from the actual container directory.
-- Require their independently parsed identities to agree before inspection.
physicalContainerIdentity :: Text -> Either Text Text
physicalContainerIdentity mountInfo = do
  hostname <- identity "/etc/hostname" "hostname"
  hosts <- identity "/etc/hosts" "hosts"
  if hostname == hosts
    then Right hostname
    else Left "physical Docker mount identities disagree"
 where
  identity target basename = case [ container
                                  | line <- Text.lines mountInfo
                                  , _ : _ : _ : root : mountPoint : _ <- [Text.words line]
                                  , mountPoint == target
                                  , file : container : "containers" : _ <- [reverse (Text.splitOn "/" root)]
                                  , file == basename
                                  , Text.length container == 64
                                  , Text.all (`elem` ("0123456789abcdef" :: String)) container
                                  ] of
    [container] -> Right container
    _ -> Left ("missing, invalid or ambiguous physical Docker mount identity: " <> target)

groups :: [TestTree]
groups =
  [ testGroup
      "Phase 303.2 affected supervised rows"
      [ testCase "Tiny ImageNet retains five real prescribed outcomes and exact served index zero" $
          runAffectedRow "tiny-imagenet-resnet50"
      , testCase "CIFAR-100 retains five real prescribed outcomes and exact served index zero" $
          runAffectedRow "cifar100-wide-resnet"
      ]
  ]

runAffectedRow :: Text -> IO ()
runAffectedRow rowIdentity = do
  publication <- readExistingLivePublication "."
  fmap publicationSubstrate publication @?= Just LinuxCPU
  source <- expectRight =<< Source.computeSourceStamp
  let parent = ".build/runtime/supervised-readiness" </> Text.unpack (Source.stampSha256 source)
  createDirectoryIfMissing True parent
  directory <- createTempDirectory parent (Text.unpack rowIdentity <> ".")
  row <-
    maybe
      (assertFailure "affected row is absent" >> fail "unreachable")
      pure
      (find ((== rowIdentity) . Matrix.rowId) Matrix.allProductRows)
  projected <- expectRight (Plan.validationToEither (Matrix.projectProductRow LinuxCPU row))
  (cohortIdentity, recipe) <- case projected of
    Matrix.SomeProductProjection Plan.SupervisedTrainingWitness projection -> do
      plan <- expectRight (Cohort.mkSupervisedCohortPlan projection)
      pure
        (Plan.planIdText (Cohort.supervisedCohortPlanId plan), Cohort.supervisedCohortPlanTransport plan)
    _ -> assertFailure "affected row projected to another workload family" >> fail "unreachable"
  graph <- Impact.scanModuleGraph "src"
  let changedSharedPaths = ["JitML.SL.Architecture", "JitML.Product.ServedMetric", "JitML.Product.SupervisedQualification"]
      affected = Impact.reverseClosure graph changedSharedPaths
  cli <-
    Text.unpack . Text.strip
      <$> successfulCapture (directory </> "lookup-cli") (subprocess "cabal" ["list-bin", "exe:jitml"])
  executableSha <- sha256Hex <$> BS.readFile cli
  mountInfo <- TextIO.readFile "/proc/self/mountinfo"
  container <- expectRight (physicalContainerIdentity mountInfo)
  let fixtureIdentity = Text.replicate 64 "a"
      mountLine identity target basename =
        "1 2 3:4 /docker/containers/"
          <> identity
          <> "/"
          <> basename
          <> " "
          <> target
          <> " rw - ext4 /dev/vdb rw\n"
      fixtureMounts =
        mountLine fixtureIdentity "/etc/hostname" "hostname"
          <> mountLine fixtureIdentity "/etc/hosts" "hosts"
  physicalContainerIdentity fixtureMounts @?= Right fixtureIdentity
  for_
    [ ""
    , mountLine fixtureIdentity "/etc/hostname" "hostname"
    , fixtureMounts <> fixtureMounts
    , mountLine fixtureIdentity "/etc/hostname" "hostname"
        <> mountLine (Text.replicate 64 "b") "/etc/hosts" "hosts"
    ]
    $ \invalid ->
      case physicalContainerIdentity invalid of
        Left _ -> pure ()
        Right _ -> assertFailure "missing, duplicate or conflicting physical container identity was accepted"
  image <-
    Text.strip
      <$> successfulCapture
        (directory </> "image")
        (subprocess "docker" ["inspect", "--format", "{{.Image}}", container])
  assertBool
    "actual runtime image identity is missing"
    ("sha256:" `Text.isPrefixOf` image && Text.length image == 71)
  memory <- Text.strip <$> TextIO.readFile "/sys/fs/cgroup/memory.max"
  swap <- Text.strip <$> TextIO.readFile "/sys/fs/cgroup/memory.swap.max"
  cpu <- Text.strip <$> TextIO.readFile "/sys/fs/cgroup/cpu.max"
  -- This is the admitted cluster-running CPU client, never the stopped-cluster
  -- compiler slot. All children inherit the same cgroup and no-swap envelope.
  memory @?= "4294967296"
  swap @?= "0"
  case fmap (reads . Text.unpack) (Text.words cpu) :: [[(Integer, String)]] of
    [[(quota, "")], [(period, "")]] -> assertBool "CPU quota exceeds one core" (quota > 0 && period > 0 && quota <= period)
    _ -> assertFailure "CPU quota is absent or unbounded"
  let cache = directory </> "cache"
      command =
        subprocess
          cli
          [ "--cache-dir"
          , Text.pack cache
          , "internal"
          , "train-and-publish-product-rows"
          , "--linux-cpu"
          , "--row"
          , rowIdentity
          ]
      ledger :: Maybe TerminalOutcome -> Value
      ledger terminal =
        object
          [ "source_sha256" .= Source.stampSha256 source
          , "cli_sha256" .= executableSha
          , "runtime_image" .= image
          , "row" .= rowIdentity
          , "cohort_plan" .= cohortIdentity
          , "complete_prescribed_recipe" .= recipe
          , "changed_shared_paths" .= changedSharedPaths
          , "affected_modules" .= affected
          , "affected_prior_validation_scopes" .= (["302.1", "302.2", "302.3", "302.4", "303.1"] :: [Text])
          , "source_binding_rule" .= ("Prior receipts for another source do not prove this attempt." :: Text)
          , "memory_max" .= memory
          , "memory_swap_max" .= swap
          , "cpu_max" .= cpu
          , "terminal" .= fmap show terminal
          , "cache" .= cache
          , "classification" .= ("affected-row engineering readiness; no sealed campaign claim" :: Text)
          ]
  LBS.writeFile (directory </> "admission.json") (encode (ledger Nothing))
  (terminal, captured) <- runCaptured (directory </> "cli") (12 * 60 * 60 * 1000000) command
  -- Publish the literal terminal before asserting success. A refusal, timeout
  -- or memory failure never becomes a missing attempt or an eligible row.
  LBS.writeFile (directory </> "attempt.json") (encode (ledger (Just terminal)))
  terminal @?= CompletedSuccess
  sourceAfter <- expectRight =<< Source.computeSourceStamp
  sourceAfter @?= source
  executableAfter <- sha256Hex <$> BS.readFile cli
  executableAfter @?= executableSha
  case projected of
    Matrix.SomeProductProjection Plan.SupervisedTrainingWitness projection -> do
      plan <- expectRight (Cohort.mkSupervisedCohortPlan projection)
      let references = filter (Text.isPrefixOf Receipt.supervisedQualificationReceiptPrefix) (Text.lines captured)
      reference <- case references of
        [value] -> expectRight (Receipt.parseSupervisedQualificationReference value)
        _ -> assertFailure "actual CLI did not publish exactly one five-run reference" >> fail "unreachable"
      Receipt.qualificationReferenceIsScenarioBound reference @?= False
      Receipt.qualificationReferenceSourceSha256 reference @?= Source.stampSha256 source
      Receipt.qualificationReferenceExecutableSha256 reference @?= executableSha
      let checkpointRoot = cache </> "checkpoints"
      bytes <-
        expectRight =<< Store.readObject checkpointRoot (Receipt.qualificationReferenceObjectKey reference)
      qualification <- expectRight (Qualification.decodeSupervisedQualification plan (LBS.toStrict bytes))
      qualified <-
        expectRight (Receipt.replaySupervisedQualificationReference plan reference (LBS.toStrict bytes))
      let raw = Qualification.supervisedQualificationToRaw qualification
          outcomes = Qualification.rawQualificationSeeds raw
          producer = Qualification.rawQualificationProducer raw
      Qualification.rawQualificationSourceSha256 producer @?= Source.stampSha256 source
      Qualification.rawQualificationExecutableSha256 producer @?= executableSha
      Qualification.rawQualificationRowId raw @?= rowIdentity
      fmap Qualification.rawSeedIndex outcomes @?= [0 .. 4]
      fmap Qualification.rawSeedValue outcomes
        @?= fmap Cohort.supervisedSeedPlanSeed (Cohort.supervisedCohortPlanChildren plan)
      problem <-
        maybe
          (assertFailure "canonical problem is absent" >> fail "unreachable")
          pure
          (find ((== rowIdentity) . Canonicals.problemName) Canonicals.canonicalProblems)
      datasetSha <- expectRight (Dataset.canonicalDatasetReadShaForProblem problem)
      Qualification.rawQualificationDatasetSha256 raw @?= datasetSha
      for_ outcomes $ \outcome -> do
        Qualification.rawSeedDatasetSha256 outcome @?= datasetSha
        witness <-
          expectRight (Device.refineRawDeviceExecutionWitness (Qualification.rawSeedDeviceWitness outcome))
        Device.witnessSubstrate witness @?= LinuxCPU
        artifact <- canonicalizePath (Text.unpack (Device.witnessArtifactPath witness))
        workspace <- getCurrentDirectory >>= canonicalizePath
        assertBool
          "device artifact escaped the owned build tree"
          (case splitDirectories (makeRelative workspace artifact) of ".build" : _ -> True; _ -> False)
        physical <- sha256Hex <$> BS.readFile artifact
        physical @?= Device.witnessArtifactSha256 witness
      checkpoint <-
        expectRight
          =<< Store.admitLocalLatestCheckpoint checkpointRoot (Matrix.productProjectionExperimentHash projection)
      admitted <- expectRight (Store.requireAdmittedCompletedCheckpoint checkpoint)
      let completed = Store.admittedCompletedTraining admitted
      expectRight (Publisher.validateProductCompletedTrainingPlanId projection completed)
      reported <- case [ Budget.coMetricValue metric
                       | metric <- Budget.completedTrainingMetrics completed
                       , Budget.coMetricName metric == "test_accuracy"
                       ] of
        [value] -> pure value
        _ -> assertFailure "actual completion lacks one exact held-out accuracy" >> fail "unreachable"
      evidence <- case Qualification.supervisedQualificationEvaluation qualification of
        Qualification.RawClassificationEvaluation examples -> pure (Served.HeldOutClassification examples)
        _ -> assertFailure "affected classifier changed evaluation channel" >> fail "unreachable"
      served <-
        Publisher.verifyAdmittedSupervisedServedMetric
          projection
          admitted
          ("test_accuracy", reported)
          evidence
      case Publisher.productPublishDisposition served of
        Publisher.ProductPublishEligible _ -> pure ()
        _ -> assertFailure (Text.unpack (Publisher.productPublishMessage served))
      rebound <-
        expectRight
          ( Receipt.bindSupervisedQualificationPublication
              plan
              qualified
              (Receipt.qualificationReferenceObjectKey reference)
              admitted
          )
      Receipt.renderSupervisedQualificationPublication rebound
        @?= Receipt.renderSupervisedQualificationReference reference
      -- Independent physical-byte mutations are rejected by the same production
      -- reader that admitted the actual artifact; no fixture supplies this row.
      assertBool
        "substituted detached bytes were accepted"
        ( case Receipt.replaySupervisedQualificationReference plan reference (LBS.toStrict bytes <> "x") of
            Left _ -> True
            Right _ -> False
        )
      LBS.writeFile
        (directory </> "accepted.json")
        ( encode
            ( object
                [ "attempt" .= ledger (Just terminal)
                , "qualification_sha256" .= sha256Hex (LBS.toStrict bytes)
                , "manifest_sha256" .= Store.admittedCheckpointManifestSha checkpoint
                , "cohort_plan" .= Plan.planIdText (Cohort.supervisedCohortPlanId plan)
                ]
            )
        )
    _ -> assertFailure "affected row projected to another workload family"
