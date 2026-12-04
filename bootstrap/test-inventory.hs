{-# LANGUAGE OverloadedStrings #-}

-- Capture metadata only; this never interprets a listing as a test pass.
import Control.Monad (forM, unless)
import Data.Text qualified as Text
import Data.Text.IO qualified as Text.IO
import System.Environment (getArgs)
import System.FilePath ((</>))

import JitML.CLI.Output qualified as CLIOutput
import JitML.Product.SourceDigest (computeSourceStamp, stampSha256)
import JitML.Product.ValidationRecord
  ( InventoryEntry (..)
  , allValidationGates
  , candidateValidationDirectory
  , mkObservedInventory
  , renderValidationGate
  , writeObservedInventoryAtomic
  )

main :: IO ()
main = do
  args <- getArgs
  source <- computeSourceStamp >>= either (fail . Text.unpack) pure
  case args of
    ["stamp"] -> CLIOutput.writeLineIO (stampSha256 source)
    ["write", directory, expectedStamp] -> do
      unless (stampSha256 source == Text.pack expectedStamp) $
        fail "source changed before inventory record issuance"
      entries <- forM allValidationGates $ \gate -> do
        let base = directory </> Text.unpack (renderValidationGate gate)
        cases <- Text.lines <$> Text.IO.readFile (base <> ".cases")
        digestWords <- Text.words <$> Text.IO.readFile (base <> ".sha256")
        digest <- case digestWords of
          [value] -> pure value
          _ -> fail "executable digest is missing or malformed"
        pure (InventoryEntry gate digest cases)
      inventory <- either (fail . Text.unpack) pure (mkObservedInventory source entries)
      result <- writeObservedInventoryAtomic candidateValidationDirectory inventory
      either (fail . Text.unpack) (CLIOutput.writeLineIO . Text.pack) result
    _ -> fail "usage: test-inventory.hs stamp | write CAPTURE_DIR SOURCE_SHA256"
