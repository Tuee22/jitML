{-# LANGUAGE LambdaCase #-}
{-# LANGUAGE OverloadedStrings #-}

-- | Phase 306 hermetic controls for the campaign protocol. Credentials,
-- manifests and rows are independent fixtures built here; none of them is a
-- real lane result, and none changes a seed, budget, bar or opponent.
module CampaignProtocolControls
  ( manifestAuthorityTests
  , atomicRowCommitTests
  , retentionRetryTests
  , crashRecoveryTests
  ) where

import Control.Monad (forM_)
import Crypto.Hash.SHA256 qualified as SHA256
import Data.ByteString (ByteString)
import Data.ByteString qualified as ByteString
import Data.ByteString.Char8 qualified as Char8
import Data.Text (Text)
import Data.Text qualified as Text
import Numeric (showHex)
import System.Directory
  ( createDirectoryIfMissing
  , doesFileExist
  , removeFile
  )
import System.FilePath ((</>))
import System.IO.Temp (withSystemTempDirectory)
import System.Posix.Files (createSymbolicLink, fileMode, getFileStatus, intersectFileModes)
import Test.Tasty (TestTree, testGroup)
import Test.Tasty.HUnit (assertBool, assertFailure, testCase, (@?=))

import JitML.Test.CampaignProtocol

manifest :: CampaignManifest
manifest =
  CampaignManifest
    { manifestSource = "source-aaaa"
    , manifestExecutable = "executable-bbbb"
    , manifestImage = "image-cccc"
    , manifestToolchain = "toolchain-dddd"
    , manifestRows = ["row-a", "row-b", "row-c"]
    , manifestDatasets = ["dataset-1"]
    , manifestDevice = "linux-cpu"
    , manifestCriteria = "criteria-eeee"
    , manifestPolicy = "policy-ffff"
    }

secretOne :: ByteString
secretOne = Char8.replicate 32 'k'

secretTwo :: ByteString
secretTwo = Char8.replicate 32 'q'

acquired :: FilePath -> ByteString -> IO CampaignAuthority
acquired root secret =
  acquireCampaignAuthority
    (root </> "private")
    [root </> "rows", root </> "diagnostics"]
    manifest
    secret
    >>= either (\refusal -> assertFailure ("authority refused: " <> show refusal)) pure

request :: ByteString -> Text -> RowRequest
request secret row =
  RowRequest
    { requestRow = row
    , requestSource = manifestSource manifest
    , requestDevice = manifestDevice manifest
    , requestCriteria = manifestCriteria manifest
    , requestPolicy = manifestPolicy manifest
    , requestSecret = secret
    }

seal :: Text -> Int -> RowSeal
seal row attempt =
  RowSeal
    { sealRow = row
    , sealAttempt = attempt
    , sealOutcomes = [SeedOutcome seed attempt (Text.pack ("outcome-" <> show seed)) | seed <- [0 .. 4]]
    , sealArtifacts = ["artifact-0", "artifact-1"]
    , sealPreservationBefore = "before-digest"
    , sealPreservationAfter = "after-digest"
    }

manifestAuthorityTests :: TestTree
manifestAuthorityTests =
  testGroup
    "Phase 306.1 manifest and credential authority"
    [ testCase "the campaign identity is canonical and every manifest field changes it" $ do
        campaignIdentity manifest @?= campaignIdentity manifest
        let variants =
              [ manifest {manifestSource = "other"}
              , manifest {manifestExecutable = "other"}
              , manifest {manifestImage = "other"}
              , manifest {manifestToolchain = "other"}
              , manifest {manifestRows = ["row-a", "row-b"]}
              , manifest {manifestDatasets = ["dataset-2"]}
              , manifest {manifestDevice = "linux-cuda"}
              , manifest {manifestCriteria = "other"}
              , manifest {manifestPolicy = "other"}
              , manifest {manifestRows = ["row-a", "row-bro", "w-c"]}
              ]
        forM_ variants $ \variant ->
          assertBool
            "a changed manifest kept its identity"
            (campaignIdentity variant /= campaignIdentity manifest)
    , testCase "an owner retains a private regular nonlink credential and may issue row authority" $
        withSystemTempDirectory "campaign-authority" $ \root -> do
          authority <- acquired root secretOne
          mode <-
            fileMode
              <$> getFileStatus (root </> "private" </> Text.unpack (authorityIdentity authority) <> ".credential")
          intersectFileModes mode 0o077 @?= 0
          issued <- issueRowAuthority authority (request secretOne "row-a")
          case issued of
            Right rowAuthority -> do
              rowAuthorityRow rowAuthority @?= "row-a"
              rowAuthorityCampaign rowAuthority @?= authorityIdentity authority
            Left refusal -> assertFailure ("issuance refused: " <> show refusal)
    , testCase "a credential root inside a row-child or diagnostic mount is refused" $
        withSystemTempDirectory "campaign-authority" $ \root -> do
          let mount = root </> "rows"
          refused <- acquireCampaignAuthority (mount </> "nested") [mount] manifest secretOne
          case refused of
            Left (AuthorityInsideForbiddenMount _) -> pure ()
            other ->
              assertFailure ("expected a forbidden-mount refusal, got " <> either show (const "authority") other)
    , testCase "a concurrent second owner of the same campaign is refused" $
        withSystemTempDirectory "campaign-authority" $ \root -> do
          _ <- acquired root secretOne
          second <- acquireCampaignAuthority (root </> "private") [] manifest secretTwo
          case second of
            Left refusal -> refusal @?= AuthorityConcurrentOwner
            Right _ -> assertFailure "a second owner acquired the same campaign"
    , testCase "a foreign issuer holding a different credential cannot issue row authority" $
        withSystemTempDirectory "campaign-authority" $ \root -> do
          authority <- acquired root secretOne
          issued <- issueRowAuthority authority (request secretTwo "row-a")
          issued @?= Left AuthorityForeignIssuer
    , testCase "source, device, criterion and policy mismatches cannot issue row authority" $
        withSystemTempDirectory "campaign-authority" $ \root -> do
          authority <- acquired root secretOne
          let base = request secretOne "row-a"
          source <- issueRowAuthority authority base {requestSource = "other"}
          device <- issueRowAuthority authority base {requestDevice = "linux-cuda"}
          criteria <- issueRowAuthority authority base {requestCriteria = "other"}
          policy <- issueRowAuthority authority base {requestPolicy = "other"}
          unlisted <- issueRowAuthority authority (request secretOne "row-z")
          source @?= Left (AuthorityMismatch "source")
          device @?= Left (AuthorityMismatch "device")
          criteria @?= Left (AuthorityMismatch "criteria")
          policy @?= Left (AuthorityMismatch "policy")
          unlisted @?= Left (AuthorityRowNotInManifest "row-z")
    , testCase "lost, replaced or linked credentials refuse every further issuance" $
        withSystemTempDirectory "campaign-authority" $ \root -> do
          authority <- acquired root secretOne
          let path = root </> "private" </> Text.unpack (authorityIdentity authority) <> ".credential"
          ByteString.writeFile path "6161"
          changed <- issueRowAuthority authority (request secretOne "row-a")
          changed @?= Left (AuthorityLost "credential changed")
          removeFile path
          missing <- issueRowAuthority authority (request secretOne "row-a")
          missing @?= Left (AuthorityLost "credential missing")
          ByteString.writeFile (root </> "elsewhere") "6b6b"
          createSymbolicLink (root </> "elsewhere") path
          linked <- issueRowAuthority authority (request secretOne "row-a")
          linked @?= Left AuthorityCredentialLinked
    ]

atomicRowCommitTests :: TestTree
atomicRowCommitTests =
  testGroup
    "Phase 306.2 atomic sealed row commits"
    [ testCase "a complete commit verifies independently of the writer" $
        withSystemTempDirectory "campaign-commit" $ \root -> do
          authority <- acquired root secretOne
          committed <- commitSealedRow Nothing (root </> "rows") authority (seal "row-a" 1)
          committed @?= Right Committed
          state <- inspectRow (root </> "rows") authority "row-a"
          state @?= RowComplete (seal "row-a" 1)
    , testCase
        "a crash at every write fsync and rename boundary yields a whole row or an incomplete attempt"
        $ forM_ [minBound .. maxBound]
        $ \boundary ->
          withSystemTempDirectory "campaign-commit" $ \root -> do
            authority <- acquired root secretOne
            crashed <- commitSealedRow (Just boundary) (root </> "rows") authority (seal "row-a" 1)
            crashed @?= Right (CrashedAt boundary)
            state <- inspectRow (root </> "rows") authority "row-a"
            case state of
              RowComplete found -> do
                assertBool "only a crash after the rename may leave a committed row" (boundary >= CrashAfterRename)
                found @?= seal "row-a" 1
              RowIncomplete _ ->
                assertBool "a crash after the rename left no committed row" (boundary < CrashAfterRename)
    , testCase "a temporary file is never a commit" $
        withSystemTempDirectory "campaign-commit" $ \root -> do
          authority <- acquired root secretOne
          _ <- commitSealedRow (Just CrashAfterTempFsync) (root </> "rows") authority (seal "row-a" 1)
          present <- doesFileExist (root </> "rows" </> "row-a.sealed.tmp")
          assertBool "the crash left the temporary file" present
          state <- inspectRow (root </> "rows") authority "row-a"
          state @?= RowIncomplete "no committed row"
    , testCase "a row without all five prescribed outcomes is refused before any write" $
        withSystemTempDirectory "campaign-commit" $ \root -> do
          authority <- acquired root secretOne
          let short = (seal "row-a" 1) {sealOutcomes = take 4 (sealOutcomes (seal "row-a" 1))}
          refused <- commitSealedRow Nothing (root </> "rows") authority short
          refused @?= Left (SealIncomplete "the prescribed cohort outcomes are not all sealed")
          written <- doesFileExist (root </> "rows" </> "row-a.sealed")
          assertBool "a refused seal wrote a file" (not written)
    , testCase "lost authority prevents a successful commit" $
        withSystemTempDirectory "campaign-commit" $ \root -> do
          authority <- acquired root secretOne
          releaseCampaignAuthority authority
          refused <- commitSealedRow Nothing (root </> "rows") authority (seal "row-a" 1)
          refused @?= Left (AuthorityLost "credential missing")
    , testCase "an altered committed row fails authentication and is incomplete" $
        withSystemTempDirectory "campaign-commit" $ \root -> do
          authority <- acquired root secretOne
          _ <- commitSealedRow Nothing (root </> "rows") authority (seal "row-a" 1)
          let path = root </> "rows" </> "row-a.sealed"
          original <- ByteString.readFile path
          ByteString.writeFile
            path
            (Char8.pack (replaceFirst "outcome-3" "outcome-9" (Char8.unpack original)))
          state <- inspectRow (root </> "rows") authority "row-a"
          state @?= RowIncomplete "committed row failed authentication"
    ]

retentionRetryTests :: TestTree
retentionRetryTests =
  testGroup
    "Phase 306.3 retention pins and finite retries"
    [ testCase "garbage collection removes unpinned objects and never a pinned one" $
        withSystemTempDirectory "campaign-retention" $ \root -> do
          let objects = root </> "objects"
              pins = root </> "pins"
          createDirectoryIfMissing True objects
          forM_ ["aa11", "bb22", "cc33"] $ \name -> ByteString.writeFile (objects </> name) "object"
          pinObject pins "row-a" "bb22"
          removed <- collectGarbage pins objects
          removed @?= ["aa11", "cc33"]
          kept <- doesFileExist (objects </> "bb22")
          assertBool "a pinned object was removed" kept
          stillPinned <- isPinned pins "bb22"
          assertBool "the pin did not survive collection" stillPinned
    , testCase "aggregate disk reservations sum and an exhausted disk blocks admission" $ do
        let capacity = 100
        first <- either (assertFailure . show) pure (reserveDisk capacity [] ("row-a", 60))
        second <- either (assertFailure . show) pure (reserveDisk capacity first ("row-b", 40))
        second @?= [("row-a", 60), ("row-b", 40)]
        reserveDisk capacity second ("row-c", 1) @?= Left DiskExhausted
        reserveDisk capacity [] ("row-d", 0) @?= Left DiskExhausted
    , testCase "an expired authority is refused by the absolute clock" $ do
        admitAttemptBefore 99 100 @?= Right ()
        admitAttemptBefore 100 100 @?= Left AuthorityExpired
        admitAttemptBefore 500 100 @?= Left AuthorityExpired
    , testCase "infrastructure retries are bounded and a durable counter survives reconnection" $
        withSystemTempDirectory "campaign-retention" $ \root -> do
          let retries = root </> "retries"
          first <- recordFailure retries "campaign" "row-a" 2 InfrastructureFailure
          second <- recordFailure retries "campaign" "row-a" 2 InfrastructureFailure
          third <- recordFailure retries "campaign" "row-a" 2 InfrastructureFailure
          (first, second, third) @?= (Right 1, Right 2, Left RetriesExhausted)
          other <- recordFailure retries "campaign" "row-b" 2 InfrastructureFailure
          other @?= Right 1
    , testCase "a scientific refusal blocks admission and is never retried" $
        withSystemTempDirectory "campaign-retention" $ \root -> do
          refused <- recordFailure (root </> "retries") "campaign" "row-a" 5 ScientificRefusal
          refused @?= Left ScientificRefusalBlocks
          untouched <- doesFileExist (root </> "retries")
          assertBool "a scientific refusal consumed a retry counter" (not untouched)
    ]

crashRecoveryTests :: TestTree
crashRecoveryTests =
  testGroup
    "Phase 306.4 crash recovery without seed splicing"
    [ testCase "only whole verified rows are imported and unfinished rows rerun in full" $
        withRecoveryFixture $ \root authority objects -> do
          let rows = root </> "rows"
          _ <- commitSealedRow Nothing rows authority (recoverySeal "row-a" 1)
          _ <- commitSealedRow (Just CrashAfterTempFsync) rows authority (recoverySeal "row-b" 1)
          plan <-
            planRecovery
              rows
              objects
              authority
              manifest
              (history [("row-a", 1, AttemptSealed), ("row-b", 1, AttemptStarted)])
          plan
            @?= Right [ImportSealedRow (recoverySeal "row-a" 1), RerunRowInFull "row-b", RerunRowInFull "row-c"]
    , testCase "a missing or altered retained object sends the row to a full rerun" $
        withRecoveryFixture $ \root authority objects -> do
          let rows = root </> "rows"
          _ <- commitSealedRow Nothing rows authority (recoverySeal "row-a" 1)
          _ <- commitSealedRow Nothing rows authority (recoverySeal "row-b" 1)
          removeFile (objects </> Text.unpack (digestOf "artifact-1" "row-a"))
          ByteString.writeFile (objects </> Text.unpack (digestOf "artifact-0" "row-b")) "tampered"
          plan <-
            planRecovery
              rows
              objects
              authority
              manifest
              (history [("row-a", 1, AttemptSealed), ("row-b", 1, AttemptSealed)])
          plan @?= Right [RerunRowInFull "row-a", RerunRowInFull "row-b", RerunRowInFull "row-c"]
    , testCase "a foreign manifest cannot be recovered under this authority" $
        withRecoveryFixture $ \root authority objects -> do
          plan <- planRecovery (root </> "rows") objects authority manifest {manifestPolicy = "other"} []
          plan @?= Left RecoveryForeignManifest
    , testCase "a gapped duplicated or reordered attempt history is refused" $
        withRecoveryFixture $ \root authority objects -> do
          let rows = root </> "rows"
              recover = planRecovery rows objects authority manifest
          gapped <- recover (history [("row-a", 2, AttemptSealed)])
          reordered <- recover (history [("row-a", 2, AttemptAbandoned), ("row-a", 1, AttemptSealed)])
          doubled <- recover (history [("row-a", 1, AttemptSealed), ("row-a", 2, AttemptSealed)])
          later <- recover (history [("row-a", 1, AttemptSealed), ("row-a", 2, AttemptStarted)])
          forM_ [gapped, reordered, doubled, later] $ \case
            Left (RecoveryHistoryInvalid _) -> pure ()
            other -> assertFailure ("expected an invalid-history refusal, got " <> show other)
    , testCase "seeds from two attempts cannot be spliced into one sealed row" $
        withRecoveryFixture $ \root authority _ -> do
          let spliced =
                (recoverySeal "row-a" 2)
                  { sealOutcomes =
                      [ SeedOutcome 0 1 "old"
                      , SeedOutcome 1 2 "new"
                      , SeedOutcome 2 2 "new"
                      , SeedOutcome 3 2 "new"
                      , SeedOutcome 4 2 "new"
                      ]
                  }
          refused <- commitSealedRow Nothing (root </> "rows") authority spliced
          refused @?= Left SeedSplice
    , testCase "an abandoned attempt followed by a full sealed rerun is imported" $
        withRecoveryFixture $ \root authority objects -> do
          let rows = root </> "rows"
          _ <- commitSealedRow Nothing rows authority (recoverySeal "row-a" 2)
          plan <-
            planRecovery
              rows
              objects
              authority
              manifest
              (history [("row-a", 1, AttemptAbandoned), ("row-a", 2, AttemptSealed)])
          plan
            @?= Right [ImportSealedRow (recoverySeal "row-a" 2), RerunRowInFull "row-b", RerunRowInFull "row-c"]
    ]
 where
  history entries = [AttemptRecord row number state | (row, number, state) <- entries]

-- | An authority plus retained objects for every artifact the fixtures seal.
-- Each artifact is a file named by the SHA-256 of its own bytes, so the seals
-- here name artifacts by those real digests through 'digestOf'.
withRecoveryFixture :: (FilePath -> CampaignAuthority -> FilePath -> IO ()) -> IO ()
withRecoveryFixture action =
  withSystemTempDirectory "campaign-recovery" $ \root -> do
    authority <- acquired root secretOne
    let objects = root </> "objects"
    createDirectoryIfMissing True objects
    forM_
      [(artifact, row) | artifact <- ["artifact-0", "artifact-1"], row <- ["row-a", "row-b", "row-c"]]
      $ \(artifact, row) ->
        ByteString.writeFile (objects </> Text.unpack (digestOf artifact row)) (artifactBytes artifact row)
    action root authority objects

artifactBytes :: Text -> Text -> ByteString
artifactBytes artifact row = Char8.pack (Text.unpack (artifact <> "@" <> row))

-- | The retained-object name of a fixture artifact: the SHA-256 of its bytes.
digestOf :: Text -> Text -> Text
digestOf artifact row =
  Text.pack (concatMap byteHex (ByteString.unpack (SHA256.hash (artifactBytes artifact row))))
 where
  byteHex byte = let digits = showHex byte "" in if length digits == 1 then '0' : digits else digits

-- | A seal whose artifacts are the real digests of the retained fixture objects.
recoverySeal :: Text -> Int -> RowSeal
recoverySeal row attempt =
  (seal row attempt) {sealArtifacts = [digestOf "artifact-0" row, digestOf "artifact-1" row]}

replaceFirst :: String -> String -> String -> String
replaceFirst needle replacement = go
 where
  go [] = []
  go rest@(character : remaining)
    | take (length needle) rest == needle = replacement <> drop (length needle) rest
    | otherwise = character : go remaining
