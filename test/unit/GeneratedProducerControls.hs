{-# LANGUAGE DeriveAnyClass #-}
{-# LANGUAGE DeriveGeneric #-}
{-# LANGUAGE OverloadedStrings #-}

-- | Real bounded producer observations for 292.1. GPU sources are rendered on
-- the CPU; this does not compile or execute CUDA or Metal. The curl transport
-- is an independent fixture, while MinIOSubprocess's temporary files are real.
module GeneratedProducerControls (observeProducers) where

import Control.Concurrent (forkFinally, newEmptyMVar, putMVar, takeMVar, threadDelay)
import Control.Exception (SomeException, bracket, throwIO, try)
import Control.Monad (forM_)
import Data.Aeson (FromJSON, ToJSON, eitherDecodeStrict', encode, object, (.=))
import Data.Bits ((.&.))
import Data.ByteString qualified as BS
import Data.ByteString.Lazy qualified as LBS
import Data.IORef (modifyIORef', newIORef, readIORef)
import Data.List (isPrefixOf, sort)
import Data.Set qualified as Set
import Data.Text (Text)
import Data.Text qualified as Text
import Data.Text.Encoding qualified as Text.Encoding
import Data.Text.IO qualified as Text.IO
import Foreign.Marshal.Alloc (allocaBytes)
import Foreign.Ptr (plusPtr)
import GHC.Generics (Generic)
import Path (Abs, Dir, Path, toFilePath)
import Path.IO (resolveDir')
import System.Directory
  ( createDirectoryIfMissing
  , doesDirectoryExist
  , doesFileExist
  , getFileSize
  , getPermissions
  , getTemporaryDirectory
  , listDirectory
  , setOwnerExecutable
  , setPermissions
  )
import System.FilePath (splitDirectories, takeDirectory, takeFileName, (</>))
import System.IO.Temp (withSystemTempDirectory)
import System.Posix.Files (fileMode, getFileStatus)
import System.Posix.IO (OpenMode (ReadOnly), closeFd, defaultFileFlags, fdReadBuf, openFd)
import System.Timeout (timeout)
import Test.Tasty.HUnit (assertBool, assertFailure, (@?=))

import JitML.Bootstrap (materializeBootstrapFiles)
import JitML.Cache.Key qualified as Cache
import JitML.Cache.Manifest qualified as Manifest
import JitML.Checkpoint.Format (blobKey)
import JitML.Checkpoint.Store qualified as Store
import JitML.Checkpoint.WeightCodec qualified as Weight
import JitML.Codegen.RuntimeSource qualified as Source
import JitML.Docs.Generate qualified as Generate
import JitML.Env.Build (GlobalFlags (..), buildEnv, defaultGlobalFlags)
import JitML.Generated.Paths (TrackedGeneratedPath (..), trackingGeneratedPaths)
import JitML.Generated.Producers qualified as Producers
import JitML.Product.SourceDigest (ConfigStamp (..), SourceStamp (..))
import JitML.Product.ValidationRecord qualified as Record
import JitML.Service.Capabilities
  ( BucketName (..)
  , HasMinIO (..)
  , ObjectKey (..)
  , ObjectRef (..)
  )
import JitML.Service.FilesystemMinIO qualified as Filesystem
import JitML.Service.MinIOSubprocess qualified as MinIO
import JitML.Sub.Outcome (ProcessOutcome (..), processTranscriptStdout)
import JitML.Sub.Stream (defaultSubprocessEnv, runStreaming)
import JitML.Sub.Subprocess (subprocess)
import JitML.Substrate (Substrate (..), renderSubstrate)

data ObservedFile = ObservedFile
  { obsFamily :: Text
  , obsStage :: Text
  , obsPath :: FilePath
  , obsBytes :: Integer
  , obsSha256 :: Text
  , obsMode :: Integer
  }
  deriving stock (Show, Generic)
  deriving anyclass (ToJSON, FromJSON)

expectRight :: (Show e) => Either e a -> IO a
expectRight = either (\e -> assertFailure (show e) >> fail "producer refused") pure

-- Read the real inode without GHC's handle lock: atomic writers and subprocess
-- capture handles are deliberately still open at the observation boundary.
readLiveBytes :: FilePath -> Int -> IO BS.ByteString
readLiveBytes path size =
  bracket (openFd path ReadOnly defaultFileFlags) closeFd $ \fd ->
    allocaBytes (max 1 size) $ \buffer -> do
      let fill offset
            | offset == size = pure offset
            | otherwise = do
                count <- fdReadBuf fd (buffer `plusPtr` offset) (fromIntegral (size - offset))
                if count == 0 then pure offset else fill (offset + fromIntegral count)
      count <- fill 0
      BS.packCStringLen (buffer, count)

-- | The set is deliberately independent of the inventory and the observations.
-- Omitting a producer call or returning no files cannot create a passing report.
expectedFamilies :: [Text]
expectedFamilies =
  [ "source-linux-cpu-Training"
  , "source-linux-cpu-Inference"
  , "source-linux-cuda-Training"
  , "source-linux-cuda-Inference"
  , "source-apple-silicon-Training"
  , "source-apple-silicon-Inference"
  , "cache-manifest"
  , "checkpoint-object"
  , "validation-record"
  , "validation-sidecar"
  , "validation-refused-publication"
  , "registered-generated-source"
  , "bootstrap-materialization"
  , "subprocess-system-temporary"
  , "minio-system-temporary"
  , "filesystem-minio-object"
  , "filesystem-minio-pointer"
  ]

observeProducers :: IO ()
observeProducers = withSystemTempDirectory "jitml-producer-observations" $ \root -> do
  observed <- newIORef []
  let append value = modifyIORef' observed (value :)
      snapshot family stage path = do
        exists <- doesFileExist path
        assertBool ("actual producer file absent: " <> path) exists
        size <- getFileSize path
        assertBool "bounded producer observation" (size <= 2 * 1024 * 1024)
        bytes <- readLiveBytes path (fromInteger size)
        toInteger (BS.length bytes) @?= size
        mode <- toInteger . (.&. 0o777) . fileMode <$> getFileStatus path
        append (ObservedFile family (Text.pack (show stage)) path size (Record.sha256Hex bytes) mode)
      observer = snapshot
      cacheRoot = root </> "external-cache-é"
  env <-
    buildEnv
      defaultGlobalFlags
        { globalCacheDir = Just cacheRoot
        , globalDataDir = Just (root </> "external-data")
        }
  forM_ [LinuxCPU, LinuxCUDA, AppleSilicon] $ \lane ->
    forM_ [Cache.Training, Cache.Inference] $ \kind -> do
      let spec = Cache.KernelSpec "phase-2-kernel:linear"
          source = Source.renderRuntimeSource spec kind lane Cache.defaultTuningChoice
          hash =
            Cache.cacheKey
              spec
              kind
              lane
              (Cache.ToolchainFingerprint "producer-fixture-render-only")
              (Source.runtimeSourcePayload source)
              Cache.defaultTuningChoice
          family = "source-" <> renderSubstrate lane <> "-" <> Text.pack (show kind)
      directory <- Source.materializeRuntimeSourceObserved (observer family) env source hash
      -- The published files must equal the renderer's real payloads, not just exist.
      forM_ (Source.runtimeSourceFiles source) $ \file -> do
        actual <- Text.IO.readFile (showPath directory </> Source.sourceRelativePath file)
        actual @?= Source.sourceContents file
  cache <- resolveDirectory cacheRoot
  Manifest.writeManifestAtomicObserved (observer "cache-manifest") cache Manifest.emptyManifest
  Manifest.readManifest cache >>= (@?= Right Manifest.emptyManifest)
  let bytes = Weight.encodeJmw1 [0.25, -0.5]
      key = blobKey "producer-observation" (Weight.jmw1ContentSha bytes)
      outputRoot = root </> "caller-selected-output"
  first <-
    Store.writeObjectIfAbsentObserved (observer "checkpoint-object") outputRoot key bytes
      >>= expectRight
  first @?= Store.ObjectCreated key
  Store.readObject outputRoot key >>= (@?= Right bytes)
  -- Exact redelivery and conflicting bytes exercise the real publication rules.
  Store.writeObjectIfAbsent outputRoot key bytes >>= (@?= Right (Store.ObjectAlreadyPresent key))
  conflict <- Store.writeObjectIfAbsent outputRoot key "different"
  assertBool "conflicting checkpoint bytes refuse" (case conflict of Left _ -> True; _ -> False)
  let fsRoot = root </> "external-data"
      fsObject = ObjectRef (BucketName "producer-fixture") (ObjectKey "nested/blob")
      pointer = ObjectRef (BucketName "producer-fixture") (ObjectKey "nested/pointer")
      fsBytes = "filesystem-producer-payload"
  Filesystem.putFilesystemBytesObserved (observer "filesystem-minio-object") fsRoot fsObject fsBytes
    >>= expectRight
  Filesystem.runFilesystemMinIO fsRoot (minioReadBytes fsObject) >>= (@?= Right fsBytes)
  pointerEtag <-
    Filesystem.casFilesystemPointerObserved
      (observer "filesystem-minio-pointer")
      fsRoot
      pointer
      Nothing
      "first"
      >>= expectRight
  _ <-
    Filesystem.runFilesystemMinIO fsRoot (casPointer pointer (Just pointerEtag) "second")
      >>= expectRight
  Filesystem.runFilesystemMinIO fsRoot (minioReadObject pointer) >>= (@?= Right "second")
  stalePointer <- Filesystem.runFilesystemMinIO fsRoot (casPointer pointer (Just pointerEtag) "stale")
  assertBool "stale filesystem pointer refuses" (case stalePointer of Left _ -> True; _ -> False)
  snapshot
    "filesystem-minio-pointer"
    Producers.PublishedOutput
    (fsRoot </> "producer-fixture" </> "nested" </> "pointer.lock")
  let sha = Record.sha256Hex "producer-fixture"
  record <-
    expectRight $
      Record.mkValidationRecord
        Record.JitmlUnit
        LinuxCPU
        "cabal test jitml-unit --test-options producer-fixture"
        sha
        (SourceStamp 1 sha)
        (Record.EvidencePassed (Record.sha256Hex "fixture output") (Record.sha256Hex ""))
  target <-
    Record.writeValidationRecordAtomicObserved
      (observer "validation-record")
      (outputRoot </> "validation")
      record
      >>= expectRight
  BS.readFile target >>= (expectRight . Record.admitValidationRecord) >>= (@?= record)
  binding <- expectRight (Record.mkConfigBinding (ConfigStamp sha) (ConfigStamp sha) record)
  sidecar <-
    Record.writeConfigBindingAtomicObserved
      (observer "validation-sidecar")
      (outputRoot </> "sidecars")
      record
      binding
      >>= expectRight
  BS.readFile sidecar >>= (@?= Record.renderConfigBinding binding)
  let failedRoot = outputRoot </> "refused"
      blocked = failedRoot </> Record.validationRecordFileName Record.JitmlUnit LinuxCPU
  createDirectoryIfMissing True blocked
  failed <-
    Record.writeValidationRecordAtomicObserved
      (observer "validation-refused-publication")
      failedRoot
      record
  assertBool "real failed rename is retained as a refusal" (case failed of Left _ -> True; _ -> False)
  doesDirectoryExist blocked >>= (@?= True)
  listDirectory failedRoot >>= (@?= [takeFileName blocked])
  tracked <- case trackingGeneratedPaths of
    [] -> assertFailure "generated registry is empty" >> fail "missing registry"
    item : _ -> pure item {trackedPath = root </> "generated-checkout" </> trackedPath item}
  Generate.generateTrackedGeneratedPathObserved (observer "registered-generated-source") tracked
    >>= (@?= True)
  Generate.generateTrackedGeneratedPathObserved (observer "registered-generated-source") tracked
    >>= (@?= False)
  generated <- Text.IO.readFile (trackedPath tracked)
  assertBool "registered renderer produced a nonempty artifact" (not (Text.null generated))
  let bootRoot = root </> "bootstrap-checkout"
  _ <- materializeBootstrapFiles bootRoot LinuxCPU
  files <- filesUnder bootRoot
  assertBool "bootstrap produced real nested files" (length files > 10)
  forM_ files (snapshot "bootstrap-materialization" Producers.PublishedOutput)
  observeSystemTemps root append
  rows <- readIORef observed
  Set.fromList (fmap obsFamily rows) @?= Set.fromList expectedFamilies
  forM_ [row | row <- rows, obsStage row == "StagedOutput"] $ \row ->
    doesFileExist (obsPath row) >>= (@?= False)
  forM_
    [ family
    | family <- expectedFamilies
    , family
        `notElem` [ "bootstrap-materialization"
                  , "subprocess-system-temporary"
                  , "minio-system-temporary"
                  , "validation-refused-publication"
                  ]
    ]
    $ \family -> do
      let own = [row | row <- rows, obsFamily row == family]
      assertBool
        ("no live staging observation: " <> Text.unpack family)
        (any ((== "StagedOutput") . obsStage) own)
      assertBool
        ("no final readback: " <> Text.unpack family)
        (any ((== "PublishedOutput") . obsStage) own)
  let units path = BS.length (Text.Encoding.encodeUtf16LE (Text.pack path)) `div` 2
      largestPath = maximum [units (obsPath row) + 1 | row <- rows]
      largestComponent = maximum [units part | row <- rows, part <- splitDirectories (obsPath row)]
  createDirectoryIfMissing True ".build/runtime/generated-producers"
  LBS.writeFile ".build/runtime/generated-producers/observations.json" $
    encode $
      object
        [ "format" .= ("jitml-generated-producer-observations-v1" :: Text)
        , "scope"
            .= ( "real bounded local producers; render-only GPU variants; fixture curl; no Windows/GPU execution claim"
                   :: Text
               )
        , "families" .= expectedFamilies
        , "files" .= rows
        , "longest_observed_path_utf16_including_nul" .= largestPath
        , "longest_observed_component_utf16" .= largestComponent
        ]

-- These names come from actual curl arguments while production MinIO temp
-- brackets are live. The fixture observes the existing files before writing a
-- response; it supplies no network/service or scientific evidence.
observeSystemTemps :: FilePath -> (ObservedFile -> IO ()) -> IO ()
observeSystemTemps root append = do
  let executable = root </> "fixture-curl"
      trace = root </> "curl-files.json"
      payload = "producer-temp-payload"
      script =
        Text.unlines
          [ "#!/usr/bin/env python3"
          , "import sys, os, json, hashlib, stat"
          , "a=sys.argv[1:]; rows=[]"
          , "for flag in ['--upload-file','--output','--etag-save']:"
          , " if flag in a:"
          , "  p=a[a.index(flag)+1]; data=open(p,'rb').read(); s=os.stat(p)"
          , "  if flag=='--upload-file': assert data==b'producer-temp-payload'"
          , "  rows.append(dict(obsFamily='minio-system-temporary',obsStage='LiveTemporary',obsPath=p,obsBytes=len(data),obsSha256=hashlib.sha256(data).hexdigest(),obsMode=stat.S_IMODE(s.st_mode)))"
          , "json.dump(rows,open(" <> Text.pack (show trace) <> ",'w'))"
          , "open(a[a.index('--output')+1],'wb').write(b'')"
          , "open(a[a.index('--etag-save')+1],'w').write('\"producer-fixture-etag\"')"
          , "print('201',end='')"
          ]
  Text.IO.writeFile executable script
  permissions <- getPermissions executable
  setPermissions executable (setOwnerExecutable True permissions)
  let settings = MinIO.defaultMinIOSettings {MinIO.minioCurlBinary = executable}
      ref = ObjectRef (BucketName "producer-fixture") (ObjectKey "nested/object")
  result <- MinIO.runMinIOSubprocess settings (putBlobIfAbsent ref payload)
  _ <- expectRight result
  traceBytes <- BS.readFile trace
  rows <- expectRight (eitherDecodeStrict' traceBytes :: Either String [ObservedFile])
  length rows @?= 3
  forM_ rows $ \row -> do
    assertBool "actual temp prefix" ("jitml-minio-" `isPrefixOf` takeFileName (obsPath row))
    doesFileExist (obsPath row) >>= (@?= False)
    append row
  -- The curl invocation also ran through the production subprocess capture.
  -- Observe that directory independently while a bounded child holds it open.
  tempRoot <- getTemporaryDirectory
  let marker = root </> "ready"
      release = root </> "release"
      child =
        Text.unlines
          [ "import os,time,sys"
          , "print(sys.argv[3],flush=True); print('producer-capture-error',file=sys.stderr,flush=True)"
          , "open(sys.argv[1],'w').write('ready')"
          , "until=time.monotonic()+20"
          , "while not os.path.exists(sys.argv[2]) and time.monotonic()<until: time.sleep(.01)"
          ]
  runCaptureObserved tempRoot marker release child append

resolveDirectory :: FilePath -> IO (Path Abs Dir)
resolveDirectory = resolveDir'

showPath :: Path Abs Dir -> FilePath
showPath = toFilePath

runCaptureObserved :: FilePath -> FilePath -> FilePath -> Text -> (ObservedFile -> IO ()) -> IO ()
runCaptureObserved tempRoot marker release child append = do
  finished <- newEmptyMVar
  let token = "producer-capture-live-" <> Text.pack (takeFileName (takeDirectory marker))
  _ <-
    forkFinally
      ( runStreaming
          defaultSubprocessEnv
          (subprocess "python3" ["-c", child, Text.pack marker, Text.pack release, token])
      )
      (putMVar finished)
  observation <-
    try
      ( do
          ready <- timeout 15000000 waitReady
          assertBool "owned child became ready" (case ready of Just () -> True; _ -> False)
          names <- listDirectory tempRoot
          matches <-
            concat
              <$> mapM (findOwned token) [tempRoot </> name | name <- names, "jitml-subprocess" `isPrefixOf` name]
          directory <- case matches of
            [path] -> pure path
            _ ->
              assertFailure ("expected one actual capture directory: " <> show matches) >> fail "missing capture"
          forM_ [directory </> "stdout", directory </> "stderr"] $ \path -> do
            size <- getFileSize path
            assertBool "bounded live capture" (size <= 2 * 1024 * 1024)
            bytes <- readLiveBytes path (fromInteger size)
            mode <- toInteger . (.&. 0o777) . fileMode <$> getFileStatus path
            append
              ( ObservedFile
                  "subprocess-system-temporary"
                  "LiveTemporary"
                  path
                  (toInteger (BS.length bytes))
                  (Record.sha256Hex bytes)
                  mode
              )
          pure directory
      )
      :: IO (Either SomeException FilePath)
  -- Release and join the owned child even when the observation failed.
  writeFile release "release"
  terminal <- timeout 30000000 (takeMVar finished)
  outcome <- case terminal of
    Just (Right result) -> pure result
    Just (Left err) -> throwIO err
    Nothing -> assertFailure "capture child did not terminate within its deadline" >> fail "capture timeout"
  case outcome of
    ProcessSucceeded transcript ->
      assertBool
        "captured actual child output"
        (token `Text.isPrefixOf` processTranscriptStdout transcript)
    ProcessFailed failure -> assertFailure (show failure)
  directory <- either throwIO pure observation
  doesDirectoryExist directory >>= (@?= False)
 where
  waitReady = do
    exists <- doesFileExist marker
    if exists then pure () else threadDelay 10000 >> waitReady
  findOwned token directory = do
    let prefix = Text.Encoding.encodeUtf8 token
    result <-
      try
        (readLiveBytes (directory </> "stdout") (BS.length prefix))
        :: IO (Either IOError BS.ByteString)
    pure $ case result of
      Right bytes | prefix == bytes -> [directory]
      _ -> []

filesUnder :: FilePath -> IO [FilePath]
filesUnder root = do
  names <- sort <$> listDirectory root
  concat
    <$> mapM
      ( \name -> do
          let path = root </> name
          directory <- doesDirectoryExist path
          if directory then filesUnder path else pure [path]
      )
      names
