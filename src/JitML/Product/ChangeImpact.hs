{-# LANGUAGE OverloadedStrings #-}

-- | Change-impact determination read from the real source tree. The set of modules
-- a change reaches is the reverse transitive closure of the @import@ graph under
-- @src/@, and the supervised paths it names are the modules that run a supervised
-- tuning computation. A named supervised path must have a named rerun selector.
module JitML.Product.ChangeImpact
  ( ModuleGraph
  , scanModuleGraph
  , parseImports
  , moduleNameOfPath
  , reverseClosure
  , supervisedTuningPaths
  , affectedSupervisedPaths
  , rerunSelectorFor
  )
where

import Data.List (nub, sort)
import Data.Map.Strict (Map)
import Data.Map.Strict qualified as Map
import Data.Set qualified as Set
import Data.Text (Text)
import Data.Text qualified as Text
import Data.Text.IO qualified as Text.IO
import System.Directory (doesDirectoryExist, listDirectory)
import System.FilePath (dropExtension, splitDirectories, takeExtension, (</>))

-- | Module name to the modules it imports.
type ModuleGraph = Map Text [Text]

moduleNameOfPath :: FilePath -> FilePath -> Text
moduleNameOfPath root path =
  Text.intercalate "." (Text.pack <$> splitDirectories (dropExtension (drop (length root + 1) path)))

-- | Imported module names from a module's source text.
parseImports :: Text -> [Text]
parseImports source =
  nub
    [ name
    | line <- Text.lines source
    , Just rest <- [Text.stripPrefix "import " line]
    , let ws = Text.words rest
    , name <- take 1 (dropWhile (`elem` ["qualified", "safe", "{-#", "SOURCE", "#-}"]) ws)
    , Text.isPrefixOf "JitML." name
    ]

haskellFiles :: FilePath -> IO [FilePath]
haskellFiles directory = do
  isDirectory <- doesDirectoryExist directory
  if not isDirectory
    then pure []
    else do
      entries <- sort <$> listDirectory directory
      nested <- traverse (\entry -> haskellFiles (directory </> entry)) entries
      pure ([directory </> entry | entry <- entries, takeExtension entry == ".hs"] <> concat nested)

scanModuleGraph :: FilePath -> IO ModuleGraph
scanModuleGraph root = do
  files <- haskellFiles root
  entries <-
    traverse
      (\file -> (\source -> (moduleNameOfPath root file, parseImports source)) <$> Text.IO.readFile file)
      files
  pure (Map.fromList entries)

-- | Every module that depends, directly or transitively, on one of the changed modules.
reverseClosure :: ModuleGraph -> [Text] -> [Text]
reverseClosure graph changed = Set.toAscList (go (Set.fromList changed) (Set.fromList changed))
 where
  importers =
    Map.fromListWith
      (<>)
      [(imported, [name]) | (name, imports) <- Map.toList graph, imported <- imports]
  go seen frontier
    | Set.null frontier = seen
    | otherwise =
        let next = Set.fromList (concatMap (\m -> Map.findWithDefault [] m importers) (Set.toList frontier))
            fresh = next `Set.difference` seen
         in go (seen `Set.union` fresh) fresh

-- | The modules that run a supervised tuning computation.
supervisedTuningPaths :: [Text]
supervisedTuningPaths = ["JitML.Tune.Command", "JitML.Product.Publisher.Tuning"]

affectedSupervisedPaths :: ModuleGraph -> [Text] -> [Text]
affectedSupervisedPaths graph changed =
  [path | path <- supervisedTuningPaths, path `elem` reverseClosure graph changed]

-- | The real stanza case that exercises a named supervised path.
rerunSelectorFor :: Text -> Maybe Text
rerunSelectorFor path = case path of
  "JitML.Tune.Command" -> Just "tune command envelopes parse after render"
  "JitML.Product.Publisher.Tuning" -> Just "resolved parallelism and per-trial update budget affect real execution"
  _ -> Nothing
