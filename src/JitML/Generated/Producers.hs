{-# LANGUAGE OverloadedStrings #-}

-- | The inventory of generated-output producers and the roots they write below.
-- It is advisory documentation made checkable: every build, cache, runtime,
-- dataset, download and third-party root named by the source must be registered
-- here with its exposure, temporary-suffix ownership and boundary, and an
-- unregistered root is reported. No host-filesystem portability proof is implied.
module JitML.Generated.Producers
  ( ProducerKind (..)
  , Exposure (..)
  , ProducerBoundary (..)
  , ProducerRoot (..)
  , OutputStage (..)
  , OutputObserver
  , ignoreOutput
  , producerRoots
  , producerRootCovers
  , uncoveredBuildPaths
  , buildPathLiterals
  )
where

import Data.Char (isSpace)
import Data.List (isPrefixOf)
import Data.Text (Text)
import Data.Text qualified as Text

data ProducerKind
  = BuildProducer
  | CacheProducer
  | RuntimeProducer
  | DatasetProducer
  | DownloadProducer
  | ThirdPartyProducer
  deriving stock (Eq, Show)

-- | Exposure of a default path or a logical root selector. Dollar-prefixed
-- labels are parameters, not filesystem paths and never cover arbitrary paths.
data Exposure
  = IgnoredLocal
  | DataHome
  | SystemTemporary
  | CallerSelected
  | RegisteredSource
  | ToolControlled
  deriving stock (Eq, Show)

-- | Synchronous observation of a real file while it still exists. Default
-- writers use 'ignoreOutput'; observers do not choose names or alter payloads.
data OutputStage = StagedOutput | PublishedOutput
  deriving stock (Eq, Show)

type OutputObserver = OutputStage -> FilePath -> IO ()

ignoreOutput :: OutputObserver
ignoreOutput _ _ = pure ()

-- | A root is either observed by the generated-path controls or carries an
-- explicit reason it is outside them.
data ProducerBoundary
  = Observed
  | Unsupported Text
  deriving stock (Eq, Show)

data ProducerRoot = ProducerRoot
  { producerKey :: Text
  , producerRoot :: FilePath
  , producerKind :: ProducerKind
  , producerExposure :: Exposure
  , producerTemporarySuffixes :: [Text]
  , producerBoundary :: ProducerBoundary
  }
  deriving stock (Eq, Show)

producerRoots :: [ProducerRoot]
producerRoots =
  [ root "runtime" ".build/runtime" RuntimeProducer IgnoredLocal [".tmp"] Observed
  , root "jit-cache" ".build/jit" CacheProducer IgnoredLocal [".tmp"] Observed
  , root
      "jit-scratch"
      ".build/jit-scratch"
      CacheProducer
      IgnoredLocal
      [".tmp"]
      ( Unsupported
          "compiler-owned intermediates depend on the selected native toolchain; render-only observations do not prove their layout"
      )
  , root "jit-source" ".build/jit-src" CacheProducer IgnoredLocal [".tmp"] Observed
  , root "cluster-conf" ".build/conf" BuildProducer IgnoredLocal [".tmp"] Observed
  , root
      "native-host"
      ".build/host"
      BuildProducer
      IgnoredLocal
      [".tmp"]
      (Unsupported "native host bridge materialization is observed by its own hardware owner, 319")
  , root "checkpoints" ".build/checkpoints" RuntimeProducer IgnoredLocal [".jitml.tmp"] Observed
  , root
      "native-attempts"
      ".build/native-parent-attempts"
      RuntimeProducer
      IgnoredLocal
      [".tmp"]
      ( Unsupported
          "this is the native attempt protocol namespace; no acquisition or qualification output is claimed by the path inventory"
      )
  , root
      "kubeconfig"
      ".build/jitml.kubeconfig"
      RuntimeProducer
      IgnoredLocal
      [".lock"]
      ( Unsupported
          "Kind owns credential-file contents and creation; the inventory does not launch a cluster"
      )
  , root
      "reference-downloads"
      ".build/reference"
      DownloadProducer
      IgnoredLocal
      []
      ( Unsupported
          "external reference content and archive member names require their own pinned input contract"
      )
  , root
      "pv-snapshots"
      ".data"
      DatasetProducer
      DataHome
      [".jitml-minio-object.tmp", ".jitml-minio-pointer.tmp"]
      Observed
  , root
      "cabal-build"
      "dist-newstyle"
      ThirdPartyProducer
      IgnoredLocal
      []
      (Unsupported "cabal owns its layout; overlong user roots are the user's to shorten")
  , root "system-temporary" "$TMPDIR" RuntimeProducer SystemTemporary [] Observed
  , root
      "caller-selected-output"
      "$OUTPUT_ROOT"
      RuntimeProducer
      CallerSelected
      [".tmp", ".jitml-object.tmp"]
      Observed
  , root "configured-cache-home" "$CACHE_DIR" CacheProducer CallerSelected [".tmp"] Observed
  , root
      "configured-data-home"
      "$DATA_DIR"
      DatasetProducer
      CallerSelected
      [".jitml-minio-object.tmp", ".jitml-minio-pointer.tmp"]
      ( Unsupported
          "caller-selected dataset contents and external input names have no universal path or host-filesystem guarantee"
      )
  , root
      "registered-generated-source"
      "$GENERATED_PATHS"
      BuildProducer
      RegisteredSource
      [".tmp"]
      Observed
  , root
      "frontend-spago"
      "web/.spago"
      ThirdPartyProducer
      ToolControlled
      []
      (Unsupported "Spago owns dependency paths; no arbitrary dependency/root portability claim")
  , root
      "frontend-output"
      "web/output"
      ThirdPartyProducer
      ToolControlled
      []
      ( Unsupported
          "PureScript owns module output paths; supported build checks do not prove arbitrary host roots"
      )
  , root
      "frontend-bundle"
      "web/dist"
      ThirdPartyProducer
      ToolControlled
      []
      (Unsupported "Spago/esbuild own bundle intermediates; no arbitrary host-root guarantee")
  , root
      "node-dependencies"
      "node_modules"
      ThirdPartyProducer
      ToolControlled
      []
      (Unsupported "Node tools may select their own prefix and dependency paths")
  , root
      "playwright-output"
      "test-results"
      ThirdPartyProducer
      ToolControlled
      []
      (Unsupported "Playwright owns diagnostic paths and may use an explicit external output root")
  ]
 where
  root key path kind exposure suffixes boundary =
    ProducerRoot
      { producerKey = key
      , producerRoot = path
      , producerKind = kind
      , producerExposure = exposure
      , producerTemporarySuffixes = suffixes
      , producerBoundary = boundary
      }

-- | A path is covered by a root when it equals the root, lies below it, or is
-- the root plus one of the temporary suffixes the root owns (a sibling lock or
-- temporary file).
producerRootCovers :: ProducerRoot -> FilePath -> Bool
producerRootCovers root path =
  producerExposure root `notElem` [SystemTemporary, CallerSelected, RegisteredSource]
    && ( normalized == base
           || (base <> "/") `isPrefixOf` normalized
           || any (\suffix -> normalized == base <> Text.unpack suffix) (producerTemporarySuffixes root)
       )
 where
  base = producerRoot root
  normalized = reverse (dropWhile (== '/') (reverse path))

-- | The paths no registered root covers. The bare build home is the parent of
-- every root and not itself a producer.
uncoveredBuildPaths :: [FilePath] -> [FilePath]
uncoveredBuildPaths paths =
  [ path
  | path <- paths
  , reverse (dropWhile (== '/') (reverse path)) /= ".build"
  , not (any (`producerRootCovers` path) producerRoots)
  ]

-- | Build-output paths named by Haskell source: slash literals such as
-- @".build/runtime/x"@ and component chains such as
-- @".build" </> "runtime" </> "x"@. Examples and comments are not filtered:
-- a name in either position is a name worth registering.
buildPathLiterals :: Text -> [FilePath]
buildPathLiterals source = slashLiterals <> chains
 where
  collapsed = Text.unwords (Text.words (Text.map (\c -> if isSpace c then ' ' else c) source))
  slashLiterals =
    [ Text.unpack (".build/" <> Text.takeWhile (/= '"') rest)
    | piece <- afterFirst (Text.splitOn "\".build/" collapsed)
    , let rest = piece
    ]
  chains =
    [ Text.unpack (Text.intercalate "/" (".build" : components))
    | piece <- afterFirst (Text.splitOn "\".build\" </> " collapsed)
    , let components = chainComponents piece
    , not (null components)
    ]
  chainComponents text = case Text.stripPrefix "\"" text of
    Just rest ->
      let (component, after) = Text.breakOn "\"" rest
       in case Text.stripPrefix "\" </> " after of
            Just more -> component : chainComponents more
            Nothing -> [component | not (Text.null component)]
    Nothing -> []

afterFirst :: [a] -> [a]
afterFirst (_ : rest) = rest
afterFirst [] = []
