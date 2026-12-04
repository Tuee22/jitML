{-# LANGUAGE OverloadedStrings #-}

-- | Admission of bounded image and snapshot helpers before any lifecycle
-- action, and the rule that only an explicit operator step may start or stop a
-- VM. A helper is refused for a name collision, a missing or non-canonical
-- image, an unpacked size over its allocation or limits that differ from the
-- policy; none of these refusals builds, pulls or starts anything.
module JitML.Cluster.HelperAdmission
  ( ImageRef (..)
  , HelperSpec (..)
  , HelperEnv (..)
  , HelperProblem (..)
  , admitHelper
  , isCanonicalDigest
  , Initiator (..)
  , LifecycleAction (..)
  , LifecycleRefusal (..)
  , authorizeLifecycle
  , implicitVmStartsIn
  , ClientSlot (..)
  , SlotProblem (..)
  , fitClientSlot
  )
where

import Data.Char (isDigit)
import Data.Map.Strict (Map)
import Data.Map.Strict qualified as Map
import Data.Set (Set)
import Data.Set qualified as Set
import Data.Text (Text)
import Data.Text qualified as Text

-- | A canonical image identity is a name pinned to a lowercase SHA-256 digest.
data ImageRef = ImageRef
  { imageName :: !Text
  , imageDigest :: !Text
  }
  deriving stock (Eq, Ord, Show)

data HelperSpec = HelperSpec
  { helperName :: !Text
  , helperImage :: !ImageRef
  , helperMemoryBytes :: !Integer
  , helperCpuMillis :: !Integer
  , helperUnpackedBytes :: !Integer
  }
  deriving stock (Eq, Show)

-- | What is already known, observed without starting anything: running helper
-- names, the cached images with their unpacked sizes, the unpacked allocation
-- the policy admits, and the limits the policy requires of a helper.
data HelperEnv = HelperEnv
  { envHelpers :: !(Set Text)
  , envCached :: !(Map ImageRef Integer)
  , envUnpackedBudget :: !Integer
  , envRequiredLimits :: !(Integer, Integer)
  }
  deriving stock (Eq, Show)

data HelperProblem
  = NameCollision Text
  | NonCanonicalImage Text
  | ImageNotCached ImageRef
  | UnpackedOverAllocation Integer Integer
  | LimitMismatch (Integer, Integer) (Integer, Integer)
  deriving stock (Eq, Show)

isCanonicalDigest :: Text -> Bool
isCanonicalDigest digest = case Text.stripPrefix "sha256:" digest of
  Just hex -> Text.length hex == 64 && Text.all (\c -> isDigit c || (c >= 'a' && c <= 'f')) hex
  Nothing -> False

-- | Every problem is reported; nothing is built, pulled or started to cure one.
admitHelper :: HelperEnv -> HelperSpec -> Either [HelperProblem] ()
admitHelper env spec
  | null problems = Right ()
  | otherwise = Left problems
 where
  image = helperImage spec
  problems =
    [NameCollision (helperName spec) | helperName spec `Set.member` envHelpers env]
      <> [NonCanonicalImage (imageDigest image) | not (isCanonicalDigest (imageDigest image))]
      <> [ImageNotCached image | isCanonicalDigest (imageDigest image), image `Map.notMember` envCached env]
      <> [ UnpackedOverAllocation (helperUnpackedBytes spec) (envUnpackedBudget env)
         | helperUnpackedBytes spec > envUnpackedBudget env
         ]
      <> [ LimitMismatch (helperMemoryBytes spec, helperCpuMillis spec) (envRequiredLimits env)
         | (helperMemoryBytes spec, helperCpuMillis spec) /= envRequiredLimits env
         ]

-- | Who is asking. Only an explicit operator step may change a VM's state.
data Initiator
  = ExplicitOperatorStep
  | TestCommand
  | BuildCommand
  | LoginItem
  | FallbackProfile
  | ReconnectingObserver
  deriving stock (Eq, Show)

data LifecycleAction = StartVm | StopVm | ObserveVm
  deriving stock (Eq, Show)

newtype LifecycleRefusal = ImplicitVmChange Initiator
  deriving stock (Eq, Show)

authorizeLifecycle :: Initiator -> LifecycleAction -> Either LifecycleRefusal ()
authorizeLifecycle _ ObserveVm = Right ()
authorizeLifecycle ExplicitOperatorStep _ = Right ()
authorizeLifecycle initiator _ = Left (ImplicitVmChange initiator)

-- | The VM-start invocations a source text names: a hypervisor CLI followed by
-- its start verb. A source that names one outside an explicit operator step is
-- an implicit VM start.
implicitVmStartsIn :: Text -> [Text]
implicitVmStartsIn source =
  if null known then ["colima --profile start" | structuredStart tokens] else known
 where
  known =
    [ needle
    | needle <-
        [ "colima start"
        , "limactl start"
        , "VBoxManage startvm"
        , "VBoxManage\", \"startvm"
        , "\"colima\", [\"start\""
        , "\"colima\", \"start\""
        ]
    , needle `Text.isInfixOf` source
    ]
  tokens =
    Text.words
      ( Text.map
          (\character -> if character `elem` ("\"',[]()\n\t" :: String) then ' ' else character)
          source
      )
  structuredStart ("colima" : "--profile" : _ : "start" : _) = True
  structuredStart (_ : remaining) = structuredStart remaining
  structuredStart [] = False

-- | The client slot that the caller and one serial helper must fit together.
newtype ClientSlot = ClientSlot Integer
  deriving stock (Eq, Show)

data SlotProblem = SlotOverflow Integer Integer
  deriving stock (Eq, Show)

fitClientSlot :: ClientSlot -> Integer -> Integer -> Either SlotProblem ()
fitClientSlot (ClientSlot slot) caller helper
  | caller + helper <= slot = Right ()
  | otherwise = Left (SlotOverflow (caller + helper) slot)
