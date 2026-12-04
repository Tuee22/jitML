{-# LANGUAGE OverloadedStrings #-}

-- | Phase 288 - a deterministic digest of the code roots a validation gate ran
-- against.
--
-- A gate transcript is only worth as much as the tree it validated. The stamp
-- computed here is what 'JitML.Product.ValidationRecord' binds to and what the
-- status projection compares against the tree it is evaluated in, so a
-- transcript recorded for older code is reported as stale instead of being
-- honoured indefinitely.
--
-- Algorithm version @1@:
--
-- * roots: the directories @app@, @gen@, @src@, and @test@ plus the files
--   @cabal.project@ and @jitml.cabal@, relative to the repository root. They are
--   exactly the @hs-source-dirs@ of every stanza and the two project files, so
--   everything the Haskell build compiles is covered, including the checked-in
--   generated protocol modules under @gen@; a unit test compares the list with
--   the cabal file, so a new source directory cannot escape the digest;
-- * a file participates when its name does not start with a dot and its
--   extension is in 'sourceDigestExtensions'; anything else under a root is not
--   code and cannot move the digest;
-- * a symbolic link under a root is rejected rather than followed, because a
--   link target outside the roots would make the digest depend on the host;
-- * files are ordered by their @/@-separated relative path (code point order,
--   which equals UTF-8 byte order), so directory listing order cannot matter;
-- * each file contributes its path, its normalised byte length, and its
--   normalised bytes, where normalisation rewrites every CRLF pair to LF so a
--   checkout with converted line endings hashes identically;
-- * the SHA-256 is seeded with the tag @jitml-source-digest-v1@.
--
-- Any change to the roots, the extension set, or the normalisation must bump
-- 'sourceDigestAlgorithm'; a record carrying another version is never compared.
-- The stamp reads no clock, no environment, and no version-control state.
module JitML.Product.SourceDigest
  ( SourceStamp (..)
  , ConfigStamp (..)
  , BootstrapStamp (..)
  , PlanClauseProducerStamp (..)
  , ProjectDhallStamp (..)
  , RepositoryScanStamp (..)
  , PlanDocumentStamp (..)
  , AuthorityReviewStamp (..)
  , VmProbeCodeStamp (..)
  , computeVmProbeCodeStampIn
  , computeClusterProbeCodeStampIn
  , clusterProbeCodeMarker
  , clusterProbeCodeFromOutput
  , vmProbeCodeMarker
  , vmProbeCodeFromOutput
  , computeAuthorityReviewStampIn
  , computePlanDocumentStampIn
  , computeRepositoryScanStampIn
  , computeProjectDhallStampIn
  , computeBootstrapStampIn
  , computePlanClauseProducerStampIn
  , computeConfigStampIn
  , computeSourceStamp
  , computeSourceStampIn
  , sourceDigestAlgorithm
  , sourceDigestDirectoryRoots
  , sourceDigestExtensions
  , sourceDigestFileRoots
  , sourceStampFromFiles
  )
where

import Control.Exception (IOException, evaluate, try)
import Control.Monad (unless, when)
import Crypto.Hash.SHA256 qualified as SHA256
import Data.ByteString (ByteString)
import Data.ByteString qualified as ByteString
import Data.ByteString.Char8 qualified as ByteString.Char8
import Data.Char (intToDigit)
import Data.Foldable (traverse_)
import Data.Foldable qualified as Foldable
import Data.List qualified as List
import Data.Text (Text)
import Data.Text qualified as Text
import Data.Text.Encoding qualified as Text.Encoding
import Data.Word (Word64, Word8)
import Dhall.Parser qualified as DhallParser
import System.Directory
  ( doesDirectoryExist
  , doesFileExist
  , getFileSize
  , listDirectory
  , pathIsSymbolicLink
  )
import System.FilePath (takeExtension, (</>))
import System.Posix.Files qualified as Posix

import JitML.Project.Config (projectSchemaDhall)

-- | The algorithm version and the digest it produced.
data SourceStamp = SourceStamp
  { stampAlgorithm :: !Word64
  , stampSha256 :: !Text
  }
  deriving stock (Eq, Show)

sourceDigestAlgorithm :: Word64
sourceDigestAlgorithm = 1

-- | Directories walked recursively.
sourceDigestDirectoryRoots :: [FilePath]
sourceDigestDirectoryRoots = ["app", "gen", "src", "test"]

-- | Individual files read from the repository root.
sourceDigestFileRoots :: [FilePath]
sourceDigestFileRoots = ["cabal.project", "jitml.cabal"]

-- | Extensions of the files under the directory roots that count as code or
-- code-adjacent fixtures. Anything else under a root is ignored.
--
-- The set leaves out the extensions of JIT source artefacts (@.cc@, @.cpp@,
-- @.cxx@, @.cu@, @.metal@, @.swift@). That is safe only because the repository
-- lint @files.static-jit-source@ rejects a checked-in file with any of them
-- anywhere in the tree it lints, which includes @app/@, @src/@, and @test/@
-- (compiler inputs are rendered from Haskell under @.build/jit-src/@), so those
-- roots hold none. This guarantee does not depend on the image's recursive
-- @.dockerignore@ exclusions: the source lint must reject those files before
-- they can become unchecked compiler inputs. A file type added under a root
-- must be added here in the same change, together with a bump of
-- 'sourceDigestAlgorithm' (a unit test pins this list).
sourceDigestExtensions :: [String]
sourceDigestExtensions =
  [ ".hs"
  , ".hsc"
  , ".hs-boot"
  , ".c"
  , ".h"
  , ".txt"
  , ".md"
  , ".yaml"
  , ".yml"
  , ".json"
  , ".dhall"
  , ".cabal"
  , ".project"
  ]

-- | The pure core: digest an explicit file set. The input order is irrelevant.
sourceStampFromFiles :: [(FilePath, ByteString)] -> SourceStamp
sourceStampFromFiles files =
  SourceStamp
    { stampAlgorithm = sourceDigestAlgorithm
    , stampSha256 = hexDigest (SHA256.finalize (List.foldl' absorb seeded ordered))
    }
 where
  seeded = SHA256.update SHA256.init "jitml-source-digest-v1\NUL"
  ordered =
    List.sortOn
      fst
      [(normalisePath path, normaliseNewlines bytes) | (path, bytes) <- files]
  absorb context (path, bytes) =
    SHA256.updates
      context
      [ Text.Encoding.encodeUtf8 (Text.pack path)
      , "\NUL"
      , ByteString.Char8.pack (show (ByteString.length bytes))
      , "\NUL"
      , bytes
      , "\NUL"
      ]

-- | A separate epoch for the exact bytes under @experiments/@. It is not a
-- code 'SourceStamp', and by itself does not bind an invocation.
newtype ConfigStamp = ConfigStamp {configStampSha256 :: Text}
  deriving stock (Eq, Show)

-- | Exact bytes of the root README and the top-level plan Markdown files.
-- Evidence under attestations is intentionally outside this epoch. This stamp
-- only describes these files; a caller must separately bind it to a test run.
newtype PlanDocumentStamp = PlanDocumentStamp {planDocumentStampSha256 :: Text}
  deriving stock (Eq, Show)

-- | Identity of the specific documentation reviewed for the initial authority
-- transfers. This is not a source stamp or evidence that a review passed.
newtype AuthorityReviewStamp = AuthorityReviewStamp {authorityReviewStampSha256 :: Text}
  deriving stock (Eq, Show)

-- | Bind the three changed-root contracts and the reviewed inventory excerpt,
-- without incorporating future phase documents or mutable sprint status.
-- Missing files, links and ambiguous review boundaries fail closed.
computeAuthorityReviewStampIn :: FilePath -> IO (Either Text AuthorityReviewStamp)
computeAuthorityReviewStampIn root = do
  directories <- traverse inspectDirectory ["documents", "documents/engineering", "DEVELOPMENT_PLAN"]
  entries <- traverse readOne paths
  pure $ do
    sequence_ directories
    files <- sequence entries
    let seeded = SHA256.update SHA256.init "jitml-authority-review-v1\NUL"
        absorb context (path, bytes) =
          SHA256.updates
            context
            [ Text.Encoding.encodeUtf8 (Text.pack (normalisePath path))
            , "\NUL"
            , ByteString.Char8.pack (show (ByteString.length bytes))
            , "\NUL"
            , bytes
            , "\NUL"
            ]
    pure (AuthorityReviewStamp (hexDigest (SHA256.finalize (List.foldl' absorb seeded files))))
 where
  paths =
    [ "README.md"
    , "documents/engineering/product_completion_contract.md"
    , "documents/engineering/training_workloads.md"
    , "DEVELOPMENT_PLAN/phase-291-governed-authority.md"
    ]
  inspectDirectory path = do
    status <- tryIO (Posix.getSymbolicLinkStatus (root </> path))
    pure $ case status of
      Right value | Posix.isDirectory value -> Right ()
      _ -> Left ("authority-review directory missing or not a real directory: " <> Text.pack path)
  readOne path = do
    status <- tryIO (Posix.getSymbolicLinkStatus (root </> path))
    case status of
      Right value | Posix.isRegularFile value -> do
        result <- tryIO (ByteString.readFile (root </> path))
        pure $ case result of
          Left _ -> Left ("could not read authority-review input: " <> Text.pack path)
          Right bytes -> (path,) <$> selectContent path bytes
      _ -> pure (Left ("authority-review input missing or not a regular file: " <> Text.pack path))
  selectContent path bytes
    | path /= "DEVELOPMENT_PLAN/phase-291-governed-authority.md" = Right bytes
    | otherwise = do
        let start = "### Initial ownership inspection\n"
            end = "\n## Sprint 291.2:"
            (_, suffix) = ByteString.breakSubstring start bytes
        when (ByteString.null suffix) (Left "authority review start boundary missing")
        let (review, remaining) = ByteString.breakSubstring end suffix
        when
          ( ByteString.null remaining
              || ByteString.isInfixOf start (ByteString.drop (ByteString.length start) suffix)
          )
          (Left "authority review boundary ambiguous")
        pure review

computePlanDocumentStampIn :: FilePath -> IO (Either Text PlanDocumentStamp)
computePlanDocumentStampIn root = do
  directory <- tryIO (Posix.getSymbolicLinkStatus (root </> "DEVELOPMENT_PLAN"))
  case directory of
    Left err -> pure (Left ("could not inspect plan directory: " <> Text.pack (show err)))
    Right status
      | not (Posix.isDirectory status) -> pure (Left "plan directory is not a real directory")
      | otherwise -> do
          listed <- tryIO (listDirectory (root </> "DEVELOPMENT_PLAN"))
          case listed of
            Left err -> pure (Left ("could not list plan directory: " <> Text.pack (show err)))
            Right names -> do
              let markdown = List.sort [name | name <- names, takeExtension name == ".md"]
              if "ordered-execution-plan.md" `notElem` markdown
                then pure (Left "missing current plan index")
                else do
                  entries <- traverse readOne ("README.md" : fmap ("DEVELOPMENT_PLAN" </>) markdown)
                  pure $ do
                    files <- sequence entries
                    let seeded = SHA256.update SHA256.init "jitml-plan-documents-v1\NUL"
                        absorb context (path, bytes) =
                          SHA256.updates
                            context
                            [ Text.Encoding.encodeUtf8 (Text.pack (normalisePath path))
                            , "\NUL"
                            , ByteString.Char8.pack (show (ByteString.length bytes))
                            , "\NUL"
                            , bytes
                            , "\NUL"
                            ]
                    pure (PlanDocumentStamp (hexDigest (SHA256.finalize (List.foldl' absorb seeded files))))
 where
  readOne path = do
    status <- tryIO (Posix.getSymbolicLinkStatus (root </> path))
    case status of
      Left err ->
        pure (Left ("could not inspect plan document " <> Text.pack path <> ": " <> Text.pack (show err)))
      Right file
        | not (Posix.isRegularFile file) ->
            pure (Left ("plan document is not a regular file: " <> Text.pack path))
        | otherwise -> do
            content <- tryIO (ByteString.readFile (root </> path))
            pure $ case content of
              Left err -> Left ("could not read plan document " <> Text.pack path <> ": " <> Text.pack (show err))
              Right bytes -> Right (path, bytes)

-- | Exact-byte identity of the Haskell inputs traversed by the convergence
-- source scanner. Hidden entries are included; links and special files refuse
-- rather than allowing the scan to depend on an unbound external tree.
newtype RepositoryScanStamp = RepositoryScanStamp {repositoryScanStampSha256 :: Text}
  deriving stock (Eq, Show)

computeRepositoryScanStampIn :: FilePath -> IO (Either Text RepositoryScanStamp)
computeRepositoryScanStampIn root = do
  found <- traverse walkRequiredRoot ["app", "src", "test"]
  case sequence found of
    Left reason -> pure (Left reason)
    Right groups -> do
      let paths = List.sort (concat groups)
      if null paths
        then pure (Left "empty repository source scan")
        else do
          contents <- traverse readOne paths
          pure $ do
            entries <- sequence contents
            let seeded = SHA256.update SHA256.init "jitml-repository-scan-v1\NUL"
                absorb context (path, bytes) =
                  SHA256.updates
                    context
                    [ Text.Encoding.encodeUtf8 (Text.pack (normalisePath path))
                    , "\NUL"
                    , ByteString.Char8.pack (show (ByteString.length bytes))
                    , "\NUL"
                    , bytes
                    , "\NUL"
                    ]
            pure (RepositoryScanStamp (hexDigest (SHA256.finalize (List.foldl' absorb seeded entries))))
 where
  walkRequiredRoot path = do
    status <- tryIO (Posix.getSymbolicLinkStatus (root </> path))
    case status of
      Right entry | Posix.isDirectory entry -> walk path
      _ -> pure (Left ("missing or invalid repository scan root: " <> Text.pack path))
  walk path = do
    status <- tryIO (Posix.getSymbolicLinkStatus (root </> path))
    case status of
      Left failure ->
        pure (Left ("could not inspect scan path " <> Text.pack path <> ": " <> Text.pack (show failure)))
      Right entry
        | Posix.isSymbolicLink entry -> pure (Left ("symbolic link in repository scan: " <> Text.pack path))
        | Posix.isDirectory entry -> do
            listed <- tryIO (listDirectory (root </> path))
            case listed of
              Left failure -> pure (Left ("could not list scan path " <> Text.pack path <> ": " <> Text.pack (show failure)))
              Right names -> fmap concat . sequence <$> traverse (walk . (path </>)) (List.sort names)
        | Posix.isRegularFile entry -> pure (Right [path | takeExtension path == ".hs"])
        | otherwise -> pure (Left ("unsupported repository scan path: " <> Text.pack path))
  readOne path = do
    result <- tryIO (ByteString.readFile (root </> path))
    pure $ case result of
      Left failure -> Left ("could not read scan path " <> Text.pack path <> ": " <> Text.pack (show failure))
      Right bytes -> Right (path, bytes)

-- | Read the entire configuration tree, including hidden and extensionless
-- files, and reject links or special entries. Dhall files must parse and contain
-- no imports: imported files, environment values and network data cannot be
-- proven by this tree stamp. Hash exact bytes with a separate domain tag; a
-- missing or empty tree is not a valid configuration epoch.
computeConfigStampIn :: FilePath -> IO (Either Text ConfigStamp)
computeConfigStampIn root = do
  files <- walk "experiments"
  case files of
    Left reason -> pure (Left reason)
    Right [] -> pure (Left "empty configuration tree: experiments")
    Right paths -> do
      contents <- traverse readOne paths
      pure $ do
        entries <- sequence contents
        let seeded = SHA256.update SHA256.init "jitml-config-tree-v1\NUL"
            absorb context (path, bytes) =
              SHA256.updates
                context
                [ Text.Encoding.encodeUtf8 (Text.pack (normalisePath path))
                , "\NUL"
                , ByteString.Char8.pack (show (ByteString.length bytes))
                , "\NUL"
                , bytes
                , "\NUL"
                ]
        pure (ConfigStamp (hexDigest (SHA256.finalize (List.foldl' absorb seeded entries))))
 where
  walk path = do
    link <- tryIO (pathIsSymbolicLink (root </> path))
    case link of
      Left exception ->
        pure
          ( Left
              ("could not inspect configuration path " <> Text.pack path <> ": " <> Text.pack (show exception))
          )
      Right True -> pure (Left ("symbolic link in configuration tree: " <> Text.pack path))
      Right False -> do
        directory <- doesDirectoryExist (root </> path)
        file <- doesFileExist (root </> path)
        if directory
          then do
            listed <- tryIO (listDirectory (root </> path))
            case listed of
              Left exception ->
                pure
                  ( Left
                      ("could not list configuration directory " <> Text.pack path <> ": " <> Text.pack (show exception))
                  )
              Right names -> fmap concat . sequence <$> traverse (walk . (path </>)) (List.sort names)
          else
            pure $
              if file
                then Right [path]
                else Left ("missing or unsupported configuration path: " <> Text.pack path)
  readOne path = do
    content <- tryIO (ByteString.readFile (root </> path))
    pure $ case content of
      Left exception ->
        Left ("could not read configuration file " <> Text.pack path <> ": " <> Text.pack (show exception))
      Right bytes -> do
        validateDhall path bytes
        Right (path, bytes)
  validateDhall path bytes
    | takeExtension path /= ".dhall" = Right ()
    | otherwise = do
        source <- case Text.Encoding.decodeUtf8' bytes of
          Left err -> Left ("configuration Dhall is not UTF-8: " <> Text.pack path <> ": " <> Text.pack (show err))
          Right value -> Right value
        expression <- case DhallParser.exprFromText path source of
          Left err -> Left ("configuration Dhall does not parse: " <> Text.pack path <> ": " <> Text.pack (show err))
          Right value -> Right value
        if Foldable.null expression
          then Right ()
          else Left ("configuration Dhall imports are not covered: " <> Text.pack path)

-- | Exact-byte epoch for the four scripts copied by BootstrapLifecycle.tests.
-- It is separate from the Haskell source stamp and cannot stand in for one.
newtype BootstrapStamp = BootstrapStamp {bootstrapStampSha256 :: Text}
  deriving stock (Eq, Show)

-- | Exact-byte identity of the clause inventory producer and its controls.
-- This is not a transcript, an execution attestation, or a source stamp.
newtype PlanClauseProducerStamp = PlanClauseProducerStamp {planClauseProducerStampSha256 :: Text}
  deriving stock (Eq, Show)

computePlanClauseProducerStampIn :: FilePath -> IO (Either Text PlanClauseProducerStamp)
computePlanClauseProducerStampIn root = do
  let directory = root </> "bootstrap"
      paths = ["plan-clause-inventory.py", "test-plan-clause-inventory.py"]
  result <- tryIO $ do
    linkedDirectory <- pathIsSymbolicLink directory
    when linkedDirectory (ioError (userError "bootstrap directory is a symbolic link"))
    traverse (readProducer directory) paths
  pure $ case result of
    Left exception -> Left ("plan clause producer unavailable: " <> Text.pack (show exception))
    Right entries ->
      let seeded = SHA256.update SHA256.init "jitml-plan-clause-producer-v1\NUL"
          absorb context (name, bytes) =
            SHA256.updates
              context
              [ Text.Encoding.encodeUtf8 (Text.pack name)
              , "\NUL"
              , ByteString.Char8.pack (show (ByteString.length bytes))
              , "\NUL"
              , bytes
              , "\NUL"
              ]
       in Right (PlanClauseProducerStamp (hexDigest (SHA256.finalize (List.foldl' absorb seeded entries))))
 where
  readProducer directory name = do
    let path = directory </> name
    linked <- pathIsSymbolicLink path
    when linked (ioError (userError ("plan clause producer is a symbolic link: " <> name)))
    size <- getFileSize path
    when
      (size <= 0 || size > 2 * 1024 * 1024)
      (ioError (userError ("plan clause producer size invalid: " <> name)))
    bytes <- ByteString.readFile path
    when
      (toInteger (ByteString.length bytes) /= size)
      (ioError (userError ("plan clause producer changed during read: " <> name)))
    pure (name, bytes)

computeBootstrapStampIn :: FilePath -> IO (Either Text BootstrapStamp)
computeBootstrapStampIn root = do
  let directory = root </> "bootstrap"
      paths = ["_lib.sh", "apple-silicon.sh", "linux-cpu.sh", "linux-cuda.sh"]
  result <- tryIO $ do
    linkedDirectory <- pathIsSymbolicLink directory
    when linkedDirectory (ioError (userError "bootstrap directory is a symbolic link"))
    traverse (readScript directory) paths
  pure $ case result of
    Left exception -> Left ("bootstrap scripts unavailable: " <> Text.pack (show exception))
    Right entries ->
      let seeded = SHA256.update SHA256.init "jitml-bootstrap-scripts-v1\NUL"
          absorb context (name, bytes) =
            SHA256.updates
              context
              [ Text.Encoding.encodeUtf8 (Text.pack name)
              , "\NUL"
              , ByteString.Char8.pack (show (ByteString.length bytes))
              , "\NUL"
              , bytes
              , "\NUL"
              ]
       in Right (BootstrapStamp (hexDigest (SHA256.finalize (List.foldl' absorb seeded entries))))
 where
  readScript directory name = do
    let path = directory </> name
    linked <- pathIsSymbolicLink path
    when linked (ioError (userError ("bootstrap script is a symbolic link: " <> name)))
    size <- getFileSize path
    when
      (size <= 0 || size > 2 * 1024 * 1024)
      (ioError (userError ("bootstrap script size invalid: " <> name)))
    bytes <- ByteString.readFile path
    when
      (toInteger (ByteString.length bytes) /= size)
      (ioError (userError ("bootstrap script changed during read: " <> name)))
    pure (name, bytes)

-- | Exact bytes of the single project schema read by the unit parity test.
-- This is distinct from configuration inputs and does not itself prove a run.
newtype ProjectDhallStamp = ProjectDhallStamp {projectDhallStampSha256 :: Text}
  deriving stock (Eq, Show)

computeProjectDhallStampIn :: FilePath -> IO (Either Text ProjectDhallStamp)
computeProjectDhallStampIn root = do
  result <- tryIO $ do
    let parents = [root </> "dhall", root </> "dhall" </> "project"]
        path = root </> "dhall" </> "project" </> "Schema.dhall"
    traverse_
      ( \parent -> do
          linked <- pathIsSymbolicLink parent
          when linked (ioError (userError "project Dhall directory is a symbolic link"))
      )
      parents
    linked <- pathIsSymbolicLink path
    when linked (ioError (userError "project Dhall schema is a symbolic link"))
    size <- getFileSize path
    when (size <= 0 || size > 2 * 1024 * 1024) (ioError (userError "project Dhall schema size invalid"))
    bytes <- ByteString.readFile path
    when
      (toInteger (ByteString.length bytes) /= size)
      (ioError (userError "project Dhall schema changed during read"))
    pure bytes
  pure $ case result of
    Left exception -> Left ("project Dhall schema unavailable: " <> Text.pack (show exception))
    Right bytes -> do
      source <- case Text.Encoding.decodeUtf8' bytes of
        Left err -> Left ("project Dhall schema is not UTF-8: " <> Text.pack (show err))
        Right value -> Right value
      requireNoImports "project Dhall schema" source
      requireNoImports "in-source project schema" projectSchemaDhall
      Right
        ( ProjectDhallStamp
            (hexDigest (SHA256.finalize (SHA256.updates SHA256.init ["jitml-project-dhall-v1\NUL", bytes])))
        )
 where
  requireNoImports label source = do
    expression <- case DhallParser.exprFromText (Text.unpack label) source of
      Left err -> Left (label <> " does not parse: " <> Text.pack (show err))
      Right value -> Right value
    if Foldable.null expression
      then Right ()
      else Left (label <> " imports are not covered")

-- | Digest the code roots under the current directory. A missing root, an
-- unreadable file, or a symbolic link is reported instead of producing a
-- digest that depends on the host.
computeSourceStamp :: IO (Either Text SourceStamp)
computeSourceStamp = computeSourceStampIn "."

-- | Digest the code roots below @root@. Paths enter the digest relative to
-- @root@, so the same tree digests identically wherever it is checked out.
computeSourceStampIn :: FilePath -> IO (Either Text SourceStamp)
computeSourceStampIn root = do
  directoryPaths <- traverse (walkRoot root) sourceDigestDirectoryRoots
  filePaths <- traverse (requireFileRoot root) sourceDigestFileRoots
  case (sequence directoryPaths, sequence filePaths) of
    (Left reason, _) -> pure (Left reason)
    (_, Left reason) -> pure (Left reason)
    (Right directories, Right files) -> do
      loaded <- traverse readOne (concat directories <> files)
      case sequence loaded of
        Left reason -> pure (Left reason)
        Right entries -> do
          -- Return the small digest, rather than a thunk retaining every source
          -- file until a later evidence judgement happens to demand the stamp.
          stamp <- evaluate (sourceStampFromFiles entries)
          pure (Right stamp)
 where
  readOne path = do
    result <- tryIO (ByteString.readFile (root </> path))
    pure $ case result of
      Left exception ->
        Left ("could not read " <> Text.pack path <> ": " <> Text.pack (show exception))
      Right bytes -> Right (path, bytes)

-- | Every counted file below one directory root, as paths relative to @root@.
walkRoot :: FilePath -> FilePath -> IO (Either Text [FilePath])
walkRoot root directory = do
  exists <- doesDirectoryExist (root </> directory)
  if exists
    then walkDirectory root directory
    else pure (Left ("missing code root: " <> Text.pack directory))

walkDirectory :: FilePath -> FilePath -> IO (Either Text [FilePath])
walkDirectory root directory = do
  listed <- tryIO (listDirectory (root </> directory))
  case listed of
    Left exception ->
      pure (Left ("could not list " <> Text.pack directory <> ": " <> Text.pack (show exception)))
    Right names -> do
      results <- traverse (walkEntry root . (directory </>)) (List.sort (filter (not . hidden) names))
      pure (concat <$> sequence results)
 where
  hidden name = take 1 name == "."

walkEntry :: FilePath -> FilePath -> IO (Either Text [FilePath])
walkEntry root path = do
  linked <- tryIO (pathIsSymbolicLink (root </> path))
  case linked of
    Left exception ->
      pure (Left ("could not inspect " <> Text.pack path <> ": " <> Text.pack (show exception)))
    Right True -> pure (Left ("symbolic link under a code root: " <> Text.pack path))
    Right False -> do
      isDirectory <- doesDirectoryExist (root </> path)
      isFile <- doesFileExist (root </> path)
      if isDirectory
        then walkDirectory root path
        else
          pure
            ( Right
                [path | isFile, takeExtension path `elem` sourceDigestExtensions]
            )

requireFileRoot :: FilePath -> FilePath -> IO (Either Text FilePath)
requireFileRoot root path = do
  exists <- doesFileExist (root </> path)
  pure $
    if exists
      then Right path
      else Left ("missing code root: " <> Text.pack path)

-- | Path separators are normalised so the digest does not depend on the host.
normalisePath :: FilePath -> FilePath
normalisePath = fmap (\char -> if char == '\\' then '/' else char)

-- | Rewrite every CRLF pair to LF. A lone carriage return is content and stays.
normaliseNewlines :: ByteString -> ByteString
normaliseNewlines bytes =
  ByteString.concat (go bytes)
 where
  go remaining =
    case ByteString.breakSubstring "\r\n" remaining of
      (before, after)
        | ByteString.null after -> [before]
        | otherwise -> before : "\n" : go (ByteString.drop 2 after)

hexDigest :: ByteString -> Text
hexDigest = Text.pack . concatMap hexOctet . ByteString.unpack
 where
  hexOctet :: Word8 -> String
  hexOctet byte =
    [ intToDigit (fromIntegral byte `div` 16)
    , intToDigit (fromIntegral byte `mod` 16)
    ]

tryIO :: IO value -> IO (Either IOException value)
tryIO = try

-- | Code identity of the explicit operator, separate from Haskell build inputs.
newtype VmProbeCodeStamp = VmProbeCodeStamp {vmProbeCodeSha256 :: Text}
  deriving stock (Eq, Show)

vmProbeCodeMarker :: Text
vmProbeCodeMarker = "JITML_VM_PROBE_CODE_SHA256="

vmProbeCodeFromOutput :: Text -> Either Text VmProbeCodeStamp
vmProbeCodeFromOutput = probeCodeFromOutput vmProbeCodeMarker

probeCodeFromOutput :: Text -> Text -> Either Text VmProbeCodeStamp
probeCodeFromOutput marker output = case [ value
                                         | line <- Text.lines output
                                         , Just value <- [Text.stripPrefix marker (Text.strip line)]
                                         ] of
  [value]
    | Text.length value == 64
        && Text.all (\character -> character `elem` ("0123456789abcdef" :: String)) value ->
        Right (VmProbeCodeStamp value)
  _ -> Left "VM probe producer marker is missing, malformed or duplicated"

computeVmProbeCodeStampIn :: FilePath -> IO (Either Text VmProbeCodeStamp)
computeVmProbeCodeStampIn root =
  let names = ["vm-lifecycle-probe.sh", "vm-lifecycle-probe.py", "test-vm-lifecycle-probe.py"]
   in computeProbeCodeStampIn root "jitml-vm-probe-code-v1\NUL" names

clusterProbeCodeMarker :: Text
clusterProbeCodeMarker = "JITML_CLUSTER_PROBE_CODE_SHA256="

clusterProbeCodeFromOutput :: Text -> Either Text VmProbeCodeStamp
clusterProbeCodeFromOutput = probeCodeFromOutput clusterProbeCodeMarker

computeClusterProbeCodeStampIn :: FilePath -> IO (Either Text VmProbeCodeStamp)
computeClusterProbeCodeStampIn root =
  let names =
        ["vm-cluster-probe.sh", "vm-cluster-probe.py", "test-vm-cluster-probe.py", "vm-lifecycle-probe.py"]
   in computeProbeCodeStampIn root "jitml-cluster-probe-code-v1\NUL" names

computeProbeCodeStampIn :: FilePath -> ByteString -> [FilePath] -> IO (Either Text VmProbeCodeStamp)
computeProbeCodeStampIn root domain names = do
  let directory = root </> "bootstrap"
  result <- tryIO $ do
    directoryStatus <- Posix.getSymbolicLinkStatus directory
    unless
      (Posix.isDirectory directoryStatus)
      (ioError (userError "invalid probe producer directory"))
    traverse (readProducer directory) names
  pure $ case result of
    Left problem -> Left ("VM probe producer unavailable: " <> Text.pack (show problem))
    Right entries ->
      let seeded = SHA256.update SHA256.init domain
          absorb context (name, bytes) =
            SHA256.updates
              context
              [ Text.Encoding.encodeUtf8 (Text.pack name)
              , "\NUL"
              , ByteString.Char8.pack (show (ByteString.length bytes))
              , "\NUL"
              , bytes
              , "\NUL"
              ]
       in Right (VmProbeCodeStamp (hexDigest (SHA256.finalize (List.foldl' absorb seeded entries))))
 where
  readProducer directory name = do
    let path = directory </> name
    status <- Posix.getSymbolicLinkStatus path
    unless
      (Posix.isRegularFile status)
      (ioError (userError ("invalid probe producer file: " <> name)))
    size <- getFileSize path
    when (size <= 0 || size > 2 * 1024 * 1024) (ioError (userError "invalid probe producer size"))
    bytes <- ByteString.readFile path
    when
      (toInteger (ByteString.length bytes) /= size)
      (ioError (userError "probe producer changed during read"))
    pure (name, normaliseNewlines bytes)
