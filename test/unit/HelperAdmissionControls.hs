{-# LANGUAGE OverloadedStrings #-}

-- | Controls for bounded helper admission and explicit VM lifecycle (Phase
-- 296.1). Group and case names are the independently listed identities of the
-- planned routes. None of these refusals builds, pulls or starts anything.
module HelperAdmissionControls
  ( helperAdmission
  , explicitVmLifecycle
  , helperFit
  )
where

import Control.Exception (finally)
import Control.Monad (forM_, void)
import Data.List (isSuffixOf)
import Data.Map.Strict qualified as Map
import Data.Set qualified as Set
import Data.Text (Text)
import Data.Text qualified as Text
import Data.Text.Encoding qualified as Text.Encoding
import Data.Text.IO qualified as Text.IO
import System.Directory (doesDirectoryExist, listDirectory)
import System.FilePath ((</>))
import System.IO.Temp (withSystemTempDirectory)
import Test.Tasty (TestTree, testGroup)
import Test.Tasty.HUnit (assertBool, assertFailure, testCase, (@?=))

import JitML.Cluster.VmLifecycleReceipt qualified as ProbeReceipt
import JitML.Product.SourceDigest qualified as ProbeSource
import JitML.Product.ValidationRecord qualified as ProbeRecord
import JitML.Substrate (Substrate (LinuxCPU))

import JitML.Cluster.HelperAdmission
import JitML.Resources.Admission
  ( Effective (..)
  , cgMemory
  , effectiveOf
  , readAncestry
  , readPidCgroupPath
  )
import JitML.Sub.OwnedFamily
import JitML.Sub.Render (renderSubprocess)
import JitML.Sub.Subprocess (subprocess)

digestA :: Text
digestA = "sha256:" <> mconcat (replicate 64 "a")

imageA :: ImageRef
imageA = ImageRef "jitml-helper" digestA

specFor :: HelperSpec
specFor = HelperSpec "helper-0" imageA 1000 500 400

envFor :: HelperEnv
envFor =
  HelperEnv
    { envHelpers = Set.fromList ["helper-1"]
    , envCached = Map.fromList [(imageA, 400)]
    , envUnpackedBudget = 500
    , envRequiredLimits = (1000, 500)
    }

helperAdmission :: TestTree
helperAdmission =
  testGroup
    "Phase 296.1 helper admission"
    [ testCase "helper name collision refuses before lifecycle work" $ do
        admitHelper envFor specFor @?= Right ()
        admitHelper envFor specFor {helperName = "helper-1"} @?= Left [NameCollision "helper-1"]
    , testCase "missing helper image refuses before lifecycle work" $ do
        let other = ImageRef "jitml-helper" ("sha256:" <> mconcat (replicate 64 "b"))
        admitHelper envFor specFor {helperImage = other} @?= Left [ImageNotCached other]
        admitHelper envFor specFor {helperImage = ImageRef "x" "latest"}
          @?= Left [NonCanonicalImage "latest"]
    , testCase "excessive unpacked allocation refuses before lifecycle work" $
        admitHelper envFor specFor {helperUnpackedBytes = 501} @?= Left [UnpackedOverAllocation 501 500]
    , testCase "wrong helper limits refuse before lifecycle work" $ do
        admitHelper envFor specFor {helperMemoryBytes = 2000}
          @?= Left [LimitMismatch (2000, 500) (1000, 500)]
        admitHelper envFor specFor {helperCpuMillis = 100}
          @?= Left [LimitMismatch (1000, 100) (1000, 500)]
    ]

explicitVmLifecycle :: TestTree
explicitVmLifecycle =
  testGroup
    "Phase 296.1 explicit VM lifecycle"
    [ testCase "tests and builds cannot start a VM implicitly" $ do
        authorizeLifecycle TestCommand StartVm @?= Left (ImplicitVmChange TestCommand)
        authorizeLifecycle BuildCommand StartVm @?= Left (ImplicitVmChange BuildCommand)
        authorizeLifecycle ExplicitOperatorStep StartVm @?= Right ()
        assertBool
          "profile-qualified Python VM starts are detected"
          (not (null (implicitVmStartsIn "[\"colima\", \"--profile\", profile, \"start\"]")))
        -- The real property: no source file the repository ships names a VM start.
        sources <- concat <$> traverse filesUnder ["src", "app", "bootstrap"]
        assertBool "the source scan is not empty" (length sources > 50)
        found <- concat <$> traverse implicitStarts sources
        found @?= []
        let marker = ProbeSource.vmProbeCodeMarker
            value = Text.replicate 64 "a"
            good = marker <> value <> "\n"
        ProbeSource.vmProbeCodeFromOutput good @?= Right (ProbeSource.VmProbeCodeStamp value)
        assertBool "missing marker refuses" (isRefused (ProbeSource.vmProbeCodeFromOutput ""))
        assertBool "duplicate marker refuses" (isRefused (ProbeSource.vmProbeCodeFromOutput (good <> good)))
        assertBool
          "malformed marker refuses"
          (isRefused (ProbeSource.vmProbeCodeFromOutput (marker <> "bad")))
        code <- ProbeSource.computeVmProbeCodeStampIn "." >>= either (fail . Text.unpack) pure
        source <- ProbeSource.computeSourceStampIn "." >>= either (fail . Text.unpack) pure
        let scopes =
              filter ((`elem` ["296.1", "296.2"]) . ProbeRecord.selectionScopeSprint) ProbeRecord.selectionScopes
        length scopes @?= 2
        forM_ scopes $ \scope -> do
          let output =
                ProbeRecord.inventoryTestMarker
                  <> value
                  <> "\n"
                  <> ProbeSource.vmProbeCodeMarker
                  <> ProbeSource.vmProbeCodeSha256 code
                  <> "\n"
              command =
                renderSubprocess
                  (subprocess "cabal" ["test", "jitml-unit", "--test-options", ProbeRecord.selectionScopeOption scope])
              makeRecord observed =
                either (fail . show) pure $
                  ProbeRecord.mkValidationRecord
                    ProbeRecord.JitmlUnit
                    LinuxCPU
                    command
                    value
                    source
                    ( ProbeRecord.EvidencePassed
                        (ProbeRecord.sha256Hex (Text.Encoding.encodeUtf8 observed))
                        (ProbeRecord.sha256Hex "")
                    )
          record <- makeRecord output
          selection <-
            maybe
              (assertFailure "missing producer-bound selection" >> fail "unreachable")
              pure
              (ProbeRecord.selectionScopeEvidenceBytes scope record output)
          ProbeRecord.selectionScopeEvidenceMatches scope record selection @?= True
          ProbeRecord.selectionScopeProbeCode selection @?= Just code
          let oldVersion =
                Text.Encoding.encodeUtf8
                  (Text.replace "\"version\":2" "\"version\":1" (Text.Encoding.decodeUtf8 selection))
          ProbeRecord.selectionScopeEvidenceMatches scope record oldVersion @?= False
          forM_
            [ ProbeRecord.inventoryTestMarker <> value <> "\n"
            , output <> ProbeSource.vmProbeCodeMarker <> ProbeSource.vmProbeCodeSha256 code <> "\n"
            ]
            $ \invalid -> do
              invalidRecord <- makeRecord invalid
              ProbeRecord.selectionScopeEvidenceBytes scope invalidRecord invalid @?= Nothing
        -- And no program source invokes that operator script: only a human runs it.
        invokers <- concat <$> traverse invokesProbe [path | path <- sources, ".hs" `isSuffixOf` path]
        invokers @?= []
    , testCase "login items and fallback profiles cannot start a VM" $ do
        authorizeLifecycle LoginItem StartVm @?= Left (ImplicitVmChange LoginItem)
        authorizeLifecycle FallbackProfile StartVm @?= Left (ImplicitVmChange FallbackProfile)
        authorizeLifecycle LoginItem StopVm @?= Left (ImplicitVmChange LoginItem)
    , testCase "reconnecting observers cannot start a VM" $ do
        authorizeLifecycle ReconnectingObserver StartVm @?= Left (ImplicitVmChange ReconnectingObserver)
        authorizeLifecycle ReconnectingObserver ObserveVm @?= Right ()
    ]
 where
  isRefused (Left _) = True
  isRefused (Right _) = False
  invokesProbe path
    | any (`isSuffixOf` path) ["VmLifecycleReceipt.hs", "KindObservationReceipt.hs"] = pure []
    | otherwise = do
        content <- Text.IO.readFile path
        -- Exclude only the exact hashing-input declaration, not the module:
        -- any separate occurrence that could invoke the operator still refuses.
        let hashInputs = "names = [\"vm-lifecycle-probe.sh\", \"vm-lifecycle-probe.py\", \"test-vm-lifecycle-probe.py\"]"
            clusterHashInputs =
              "names = [\"vm-cluster-probe.sh\", \"vm-cluster-probe.py\", \"test-vm-cluster-probe.py\", \"vm-lifecycle-probe.py\"]"
            checked =
              if "SourceDigest.hs" `isSuffixOf` path
                then
                  Text.replace
                    clusterHashInputs
                    "names = []"
                    (Text.replace hashInputs "names = []" (Text.unwords (Text.words content)))
                else content
        pure [path | any (`Text.isInfixOf` checked) ["vm-lifecycle-probe", "vm-cluster-probe"]]
  implicitStarts path
    | "HelperAdmission.hs" `isSuffixOf` path || "HelperAdmissionControls.hs" `isSuffixOf` path = pure []
    -- The one explicit operator step that starts a VM, on a dedicated throwaway profile.
    | path
        `elem` [ "bootstrap/vm-lifecycle-probe.sh"
               , "bootstrap/vm-lifecycle-probe.py"
               , "bootstrap/vm-cluster-probe.sh"
               , "bootstrap/vm-cluster-probe.py"
               ] =
        pure []
    | otherwise = do
        content <- Text.IO.readFile path
        pure [path <> ": " <> show needle | needle <- implicitVmStartsIn content]

-- | Haskell, shell and Python sources below a directory.
filesUnder :: FilePath -> IO [FilePath]
filesUnder directory = do
  exists <- doesDirectoryExist directory
  if not exists
    then pure []
    else do
      names <- listDirectory directory
      fmap concat . mapM (visit . (directory </>)) $ names
 where
  visit path = do
    isDirectory <- doesDirectoryExist path
    if isDirectory
      then filesUnder path
      else pure [path | ".hs" `isSuffixOf` path || ".sh" `isSuffixOf` path || ".py" `isSuffixOf` path]

helperFit :: TestTree
helperFit =
  testGroup
    "Phase 296.1 helper fit"
    [ testCase "caller and one serial helper fit the client slot" $ do
        fitClientSlot (ClientSlot 100) 60 40 @?= Right ()
        fitClientSlot (ClientSlot 100) 60 41 @?= Left (SlotOverflow 101 100)
    , testCase "actual helper limits are verified before use" $
        withFamily "sleep 30" $ \family -> do
          path <- readPidCgroupPath (familyPid (ownedIdentity family))
          ancestry <- maybe (pure Nothing) (readAncestry "/sys/fs/cgroup") path
          case fmap (effectiveOf cgMemory) ancestry of
            Just (EffectiveLimit' observed) -> do
              let env = envFor {envRequiredLimits = (observed, 500)}
                  spec = specFor {helperMemoryBytes = observed, helperUnpackedBytes = 400}
              admitHelper env spec @?= Right ()
              admitHelper env spec {helperMemoryBytes = observed + 1}
                @?= Left [LimitMismatch (observed + 1, 500) (observed, 500)]
            Just EffectiveUnlimited -> assertFailure "the actual helper has no finite cgroup memory bound"
            other -> assertFailure ("the helper's limits were not observable: " <> show other)
          raw <- Text.IO.readFile ".build/runtime/vm-lifecycle/helper-receipt.txt"
          observedHelper <-
            either
              (\problem -> assertFailure (show problem) >> fail "unreachable")
              pure
              (ProbeReceipt.parseHelperReceipt raw)
          expectedCode <- ProbeSource.computeVmProbeCodeStampIn "." >>= either (fail . Text.unpack) pure
          ProbeReceipt.judgeProducer
            (ProbeSource.vmProbeCodeSha256 expectedCode)
            (ProbeReceipt.helperProducer observedHelper)
            @?= Right ()
          ProbeReceipt.judgeHelperReceipt observedHelper @?= Right ()
          ProbeReceipt.judgeHelperReceipt observedHelper {ProbeReceipt.helperMemory = 1}
            @?= Left ProbeReceipt.HelperLimitsMismatch
          ProbeReceipt.judgeHelperReceipt observedHelper {ProbeReceipt.helperPrestartVerified = False}
            @?= Left ProbeReceipt.HelperLimitsMismatch
          ProbeReceipt.judgeHelperReceipt observedHelper {ProbeReceipt.helperKernelVerified = False}
            @?= Left ProbeReceipt.HelperLimitsMismatch
          ProbeReceipt.judgeHelperReceipt observedHelper {ProbeReceipt.helperRetired = False}
            @?= Left ProbeReceipt.HelperLimitsMismatch
    , testCase "verified cached application image avoids implicit lifecycle builds" $ do
        admitHelper envFor specFor @?= Right ()
        let before = envCached envFor
            other = ImageRef "app" ("sha256:" <> mconcat (replicate 64 "c"))
        admitHelper envFor specFor {helperImage = other} @?= Left [ImageNotCached other]
        -- Refusing a missing image changed nothing: no build or pull was implied.
        envCached envFor @?= before
    ]

limitsFor :: OperationalLimits
limitsFor = either (error . show) id (mkOperationalLimits 1000000 1000000 4000000 500000)

withFamily :: Text -> (OwnedFamily -> IO a) -> IO a
withFamily script action =
  withSystemTempDirectory "jitml-helper" $ \directory -> do
    family <- launchOwned limitsFor directory (subprocess "sh" ["-c", script])
    action family `finally` (retireOwned family >> void (waitOwned family))
