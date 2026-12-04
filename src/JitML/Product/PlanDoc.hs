{-# LANGUAGE OverloadedStrings #-}

-- | Phase 288 - read the development plan's phase documents and check them
-- against the status projection.
--
-- These parsers used to live inside the @jitml-unit@ test driver, so the
-- registry-versus-document relation was enforced only when the unit stanza ran.
-- They live in @src/@ now, and @jitml docs check@ applies them to the worktree,
-- so a document that says Done without proof, or proof that outruns a non-Done
-- header, is a docs drift in the same gate that guards every other governed
-- document.
--
-- Everything here is pure text in, issues out; "JitML.Docs.Check" reads the files
-- and turns issues into drifts.
--
-- = Rules checked per sprint block
--
-- * the block has a bare-word @**Status**:@ line (@Done@, @Active@, @Planned@, or
--   @Blocked@), and its heading suffix and, for a single-sprint phase, the
--   @## Phase State@ line say the same;
-- * that status equals the status the evidence projection derives;
-- * every @**Blocked by**:@ edge points at a strictly lower sprint (rule M(a));
-- * a Blocked sprint has a @**Blocked by**:@ line naming every upstream sprint the
--   projection says is not Done, and a Planned or Done sprint has none;
-- * an evidenced sprint's @**Blocked by**:@ line names no sprint the catalogue does
--   not list as one of its upstream edges, so a document cannot declare a blocker
--   the projection cannot see;
-- * an Active sprint has a @### Remaining Work@ block that is not @None.@;
-- * the @### Validation@ block names a concrete gate command (rule M) and never
--   names both accelerators (rule M(b));
-- * every @jitml test <stanza> --<substrate>@ the @### Validation@ block of an
--   evidenced sprint names is a gate-transcript obligation of that sprint, so an
--   obligation cannot be dropped from the catalogue while the document still owes
--   the gate;
-- * a legacy-attested sprint cites a closure section that its block contains;
-- * every phase document from the first product phase on is in the catalogue, so
--   a phase cannot leave every closure verdict by being dropped from it.
module JitML.Product.PlanDoc
  ( AssertionAssignment (..)
  , AssertionClass (..)
  , AssertionInput (..)
  , AssertionSelection (..)
  , AssertionTranscript (..)
  , assertionInputSourceIdentity
  , assertionInventoryProblems
  , assertionSelectionProblems
  , parseTransferRegister
  , transferRouteProblems
  , PlanIssue (..)
  , PlanSprintFacts (..)
  , closureStatusHeading
  , closureStatusLengthIssue
  , closureStatusLineCap
  , closureStatusSectionLength
  , bootstrapCurrentPlan
  , bootstrapCurrentStatusProblems
  , bootstrapOwnStatusProblems
  , compareDottedId
  , currentPlanDocumentIssues
  , currentNumericalProblems
  , currentDeclarationProblems
  , extractDottedNumbers
  , parseCurrentPlanIndex
  , parsePhaseStateStatus
  , parsePlanSprintFacts
  , parsePlanSprintStatuses
  , parseSprintHeader
  , phaseDocumentNumber
  , planDocumentIssues
  , unregisteredPhaseDocuments
  , validationGatesNamed
  )
where

import Control.Monad (when)
import Data.Char (isDigit)
import Data.List (find, isSuffixOf, nub, sort, stripPrefix)
import Data.Maybe (isJust, isNothing)
import Data.Set qualified as Set
import Data.Text (Text)
import Data.Text qualified as Text
import Text.Read (readMaybe)

import JitML.Product.StatusEvidence
  ( Basis (..)
  , Closure (..)
  , LegacyCitation (..)
  , Obligation (..)
  , PhaseEntry (..)
  , Refusal (..)
  , SprintEntry (..)
  , SprintId
  , SprintProjection (..)
  , SprintStatus (..)
  , Unmet (..)
  , compareSprintId
  , parseSprintStatus
  , projectionOpen
  , renderRefusal
  , renderSprintStatus
  , sprintPhaseNumber
  , validateCatalogue
  )
import JitML.Product.ValidationRecord
  ( ValidationGate
  , parseValidationGate
  , renderValidationGate
  )
import JitML.Substrate (Substrate, parseSubstrate, renderSubstrate)

-- | Assertion inventory entries are distinct from validation outcomes: a
-- fixture can establish a hermetic assertion, but it cannot supply a hardware
-- observation or stand in for an acquired journal.
data AssertionClass = HermeticAssertion | LaneAssertion | AggregateAssertion
  deriving stock (Eq, Show)

data AssertionInput
  = FixtureInput !Text !Text
  | HardwareInput !Substrate !Text !Text
  | RuntimeInput !Substrate !Text !Text
  | JournalInput !SprintId !Text
  | EvidenceInput !SprintId !Text !Text
  | AlePolicyInput !Substrate !Text
  deriving stock (Eq, Ord, Show)

-- | Each prerequisite names its own epoch; a journal may legitimately belong
-- to an earlier source than the assertion's own test invocation.
assertionInputSourceIdentity :: AssertionInput -> Text
assertionInputSourceIdentity input = case input of
  FixtureInput _ source -> source
  HardwareInput _ _ source -> source
  RuntimeInput _ _ source -> source
  JournalInput _ source -> source
  EvidenceInput _ _ source -> source
  AlePolicyInput _ source -> source

data AssertionTranscript
  = SelectedAssertion !ValidationGate !Substrate !Text
  | FullAssertion !ValidationGate !Substrate
  | CommandAssertion !Substrate !Text ![Text]
  deriving stock (Eq, Show)

-- | An independently enumerated selection and the identity of the source
-- from which it was acquired. This is structural data, not proof that a
-- command ran or that its acquisition was trustworthy.
data AssertionSelection = AssertionSelection
  { selectionTranscript :: !AssertionTranscript
  , selectionSourceIdentity :: !Text
  , selectionCases :: ![Text]
  }
  deriving stock (Eq, Show)

-- | Check exact case coverage, scope and source against an independently
-- supplied expectation. Equal counts alone cannot establish equal coverage.
assertionSelectionProblems :: AssertionSelection -> AssertionSelection -> [Text]
assertionSelectionProblems expected observed =
  ["empty expected selection" | null expectedCases]
    <> ["empty selection case identity" | any (Text.null . Text.strip) (expectedCases <> observedCases)]
    <> ["duplicate expected selection case: " <> name | name <- duplicateItems expectedCases]
    <> ["duplicate observed selection case: " <> name | name <- duplicateItems observedCases]
    <> [ "missing selection source identity" | any (Text.null . Text.strip) [expectedSource, observedSource]
       ]
    <> [ "empty selection selector"
       | any emptySelector [selectionTranscript expected, selectionTranscript observed]
       ]
    <> ["selection source identity mismatch" | expectedSource /= observedSource]
    <> ["selection transcript mismatch" | selectionTranscript expected /= selectionTranscript observed]
    <> ["missing selected case: " <> name | name <- expectedCases, Set.notMember name observedSet]
    <> ["unexpected selected case: " <> name | name <- observedCases, Set.notMember name expectedSet]
 where
  expectedCases = selectionCases expected
  observedCases = selectionCases observed
  expectedSource = selectionSourceIdentity expected
  observedSource = selectionSourceIdentity observed
  expectedSet = Set.fromList expectedCases
  observedSet = Set.fromList observedCases
  emptySelector (SelectedAssertion _ _ selector) = Text.null (Text.strip selector)
  emptySelector FullAssertion {} = False
  emptySelector (CommandAssertion _ executable arguments) =
    Text.null (Text.strip executable) || any (Text.null . Text.strip) arguments

data AssertionAssignment = AssertionAssignment
  { assertionIdentity :: !Text
  , assertionOwner :: !SprintId
  , assertionClass :: !AssertionClass
  , assertionInputs :: ![AssertionInput]
  , assertionTranscript :: !AssertionTranscript
  , assertionSourceIdentity :: !Text
  }
  deriving stock (Eq, Show)

-- | Read the register's explicit assignment tables. This is a structural
-- inventory only: it does not establish that the retained prose is complete.
parseTransferRegister :: Text -> Either Text [(Text, SprintId)]
parseTransferRegister input = do
  linesOutside <- visible Nothing (Text.lines input)
  rows <- tables linesOutside
  when (null rows) (Left "empty transfer register")
  if length (nub (fmap fst rows)) == length rows
    then Right rows
    else Left "duplicate transfer assertion identity"
 where
  visible (Just _) [] = Left "unclosed transfer register fence"
  visible Nothing [] = Right []
  visible fence (line : rest) =
    let trimmed = Text.stripStart line
        indent = Text.length line - Text.length trimmed
        marker = case Text.uncons trimmed of
          Just (c, _)
            | c == '`' || c == '~' ->
                let (prefix, suffix) = Text.span (== c) trimmed
                 in if indent <= 3 && Text.length prefix >= 3 then Just (c, Text.length prefix, suffix) else Nothing
          _ -> Nothing
     in case (fence, marker) of
          (Nothing, Just (c, size, _)) -> visible (Just (c, size)) rest
          (Just (c, size), Just (candidate, n, suffix))
            | c == candidate && n >= size && Text.null (Text.strip suffix) -> visible Nothing rest
          (Just _, _) -> visible fence rest
          (Nothing, _) -> (line :) <$> visible Nothing rest
  tables [] = Right []
  tables (line : rest)
    | "| Assertion ID |" `Text.isPrefixOf` line = do
        case cells line of
          ["Assertion ID", _, "Current sprint", _] -> pure ()
          _ -> Left "invalid transfer assignment header"
        case rest of
          separator : body | validSeparator separator -> do
            let (tableRows, remaining) = span (Text.isPrefixOf "|") body
            when (null tableRows) (Left "empty transfer assignment table")
            parsed <- traverse parseRow tableRows
            (parsed <>) <$> tables remaining
          _ -> Left "invalid transfer assignment separator"
    | otherwise = tables rest
  cells line = case Text.splitOn "|" line of
    "" : rest -> case reverse rest of
      "" : middle -> fmap Text.strip (reverse middle)
      _ -> []
    _ -> []
  validSeparator line = case cells line of
    parts | length parts == 4 -> all validPart parts
    _ -> False
  validPart part =
    let dashes = Text.dropAround (== ':') part
     in not (Text.null dashes) && Text.all (== '-') dashes
  parseRow line = case cells line of
    [rawIdentity, assertion, rawOwner, boundary]
      | not (Text.null assertion) && not (Text.null boundary) -> do
          identity <- quoted rawIdentity
          owner <- quoted rawOwner
          case Text.splitOn "." owner of
            [phase, sprint]
              | all (\part -> not (Text.null part) && Text.all isDigit part) [phase, sprint] ->
                  Right (identity, owner)
            _ -> Left "invalid transfer owner"
    _ -> Left "invalid transfer assignment row"
  quoted value = case Text.stripPrefix "`" value >>= Text.stripSuffix "`" of
    Just name | not (Text.null name) && not (Text.any (== '`') name) -> Right name
    _ -> Left "invalid transfer identity"

-- | Existing routes must be present once and retain the documented owner.
-- Other register rows remain pending and are not treated as proven.
transferRouteProblems :: [(Text, SprintId)] -> [AssertionAssignment] -> [Text]
transferRouteProblems register routes =
  [ assertionIdentity route <> ": transfer register owner missing, duplicated or changed"
  | route <- routes
  , [assertionOwner route]
      /= [owner | (identity, owner) <- register, identity == assertionIdentity route]
  ]

-- | Compare assignments with an independently supplied assertion universe.
-- An entry is never accepted merely because it is present in the manifest: its
-- owner, input provenance, transcript scope and source binding must agree.
assertionInventoryProblems :: [SprintId] -> [Text] -> [AssertionAssignment] -> [Text]
assertionInventoryProblems owners universe assignments =
  ["empty assertion universe" | null universe]
    <> ["duplicate assertion in universe: " <> name | name <- duplicateItems universe]
    <> ["empty assertion identity" | any (Text.null . Text.strip) universe]
    <> ["duplicate assertion assignment: " <> name | name <- duplicateItems names]
    <> ["unassigned assertion: " <> name | name <- universe, Set.notMember name nameSet]
    <> ["unknown assertion assignment: " <> name | name <- names, Set.notMember name universeSet]
    <> concatMap entryProblems assignments
 where
  names = fmap assertionIdentity assignments
  nameSet = Set.fromList names
  universeSet = Set.fromList universe
  ownerSet = Set.fromList owners
  entryProblems entry =
    let label = assertionIdentity entry <> ": "
        owner = assertionOwner entry
        inputs = assertionInputs entry
        transcript = assertionTranscript entry
        substrate = case transcript of
          SelectedAssertion _ lane _ -> lane
          FullAssertion _ lane -> lane
          CommandAssertion lane _ _ -> lane
        hasFixture = any isFixture inputs
        hasHardware =
          any
            ( \case
                HardwareInput lane _ _ -> lane == substrate
                RuntimeInput lane _ _ -> lane == substrate
                AlePolicyInput lane _ -> lane == substrate
                _ -> False
            )
            inputs
        hasAggregateInput = any isAggregateInput inputs
        invalidFixture = any (\case FixtureInput name _ -> Text.null (Text.strip name); _ -> False) inputs
        invalidHardware = any (\case HardwareInput _ name _ -> Text.null (Text.strip name); _ -> False) inputs
        invalidRuntime = any (\case RuntimeInput _ name _ -> Text.null (Text.strip name); _ -> False) inputs
        invalidEvidence = any (\case EvidenceInput _ name _ -> Text.null (Text.strip name); _ -> False) inputs
        futureEvidence =
          any
            ( \case
                JournalInput source _ -> Set.notMember source ownerSet || compareSprintId source owner == GT
                EvidenceInput source _ _ -> Set.notMember source ownerSet || compareSprintId source owner == GT
                _ -> False
            )
            inputs
        invalidSelector = case transcript of
          SelectedAssertion _ _ selector -> Text.null (Text.strip selector)
          CommandAssertion _ executable arguments -> Text.null (Text.strip executable) || any (Text.null . Text.strip) arguments
          _ -> False
        classInvalid = case assertionClass entry of
          HermeticAssertion -> not hasFixture || not (all isFixture inputs)
          LaneAssertion -> not hasHardware
          AggregateAssertion -> not hasAggregateInput
     in [label <> "unknown current owner" | Set.notMember owner ownerSet]
          <> [label <> "missing source identity" | Text.null (Text.strip (assertionSourceIdentity entry))]
          <> [ label <> "duplicate prerequisite: " <> Text.pack (show input)
             | input <- duplicateItems inputs
             ]
          <> [label <> "missing fixture identity" | invalidFixture]
          <> [label <> "missing hardware observation identity" | invalidHardware]
          <> [label <> "missing runtime observation identity" | invalidRuntime]
          <> [label <> "missing evidence identity" | invalidEvidence]
          <> [ label <> "missing input source identity"
             | any (Text.null . Text.strip . assertionInputSourceIdentity) inputs
             ]
          <> [label <> "evidence belongs to an unknown or future sprint" | futureEvidence]
          <> [label <> "empty selected transcript selector" | invalidSelector]
          <> [label <> "input provenance does not satisfy result class" | classInvalid]
  isFixture (FixtureInput _ _) = True
  isFixture _ = False
  isAggregateInput (JournalInput _ _) = True
  isAggregateInput EvidenceInput {} = True
  isAggregateInput _ = False

-- Preserve the first-occurrence diagnostic order while avoiding quadratic
-- scans over the independently enumerated test universe.
duplicateItems :: (Ord a) => [a] -> [a]
duplicateItems items = collect Set.empty items
 where
  (_, repeated) = foldl' mark (Set.empty, Set.empty) items
  mark (seen, duplicates) item
    | Set.member item seen = (seen, Set.insert item duplicates)
    | otherwise = (Set.insert item seen, duplicates)
  collect _ [] = []
  collect seen (item : rest)
    | Set.member item repeated && Set.notMember item seen = item : collect (Set.insert item seen) rest
    | otherwise = collect seen rest

-- | Read the numerical sequence table without interpreting archived phase
-- documents as current owners. Reject ambiguous or malformed owner rows.
parseCurrentPlanIndex :: Text -> Either Text [(Int, FilePath)]
parseCurrentPlanIndex = fmap (fmap (\(number, path, _) -> (number, path))) . parseCurrentPlanRows

parseCurrentPlanRows :: Text -> Either Text [(Int, FilePath, Text)]
parseCurrentPlanRows content = do
  if length (filter ((== "## Numerical sequence") . Text.strip) (Text.lines content)) == 1
    then Right ()
    else Left "missing or duplicate numerical sequence"
  section <- case dropWhile ((/= "## Numerical sequence") . Text.strip) (Text.lines content) of
    [] -> Left "missing numerical sequence"
    _ : rest -> Right (takeWhile (not . isLevelTwoHeading) rest)
  let table = filter (("|" `Text.isPrefixOf`) . Text.strip) section
  rows <- case table of
    header : separator : rest
      | fmap Text.strip (Text.splitOn "|" (Text.strip header))
          == ["", "Phase", "Work", "Hardware", "Sprints", "Change boundary", ""]
      , validSeparator separator ->
          Right rest
    _ -> Left "malformed numerical sequence table"
  owners <- traverse parseOwner rows
  if null owners
    then Left "empty numerical sequence"
    else
      if length (nub [number | (number, _, _) <- owners]) /= length owners
        || length (nub [path | (_, path, _) <- owners]) /= length owners
        then Left "duplicate current owner"
        else Right owners
 where
  validSeparator line = case fmap Text.strip (Text.splitOn "|" (Text.strip line)) of
    ["", a, b, c, d, e, ""] -> all (\cell -> Text.length cell >= 3 && Text.all (== '-') cell) [a, b, c, d, e]
    _ -> False
  parseOwner row = do
    (firstCell, sprintRange) <- case fmap Text.strip (Text.splitOn "|" (Text.strip row)) of
      ["", first, work, hardware, range, boundary, ""]
        | not (any Text.null [work, hardware, range, boundary]) -> Right (first, range)
      _ -> Left "malformed current owner row"
    afterOpen <- maybe (Left "malformed current owner") Right (Text.stripPrefix "[" firstCell)
    let (numberText, afterNumber) = Text.breakOn "](" afterOpen
    pathText <-
      maybe
        (Left "malformed current owner")
        Right
        (Text.stripPrefix "](" afterNumber >>= Text.stripSuffix ")")
    number <- maybe (Left "malformed phase number") Right (readMaybe (Text.unpack numberText))
    let path = Text.unpack pathText
    if number <= 289 || phaseDocumentNumber path /= Just number || Text.pack (show number) /= numberText
      then Left "invalid or historical current owner"
      else Right (number, path, sprintRange)

-- | The 290.2 verifier is separate from the earlier bootstrap gate. It checks
-- the actual numeric order, each immediate predecessor and the hardware cell
-- of every indexed phase without loading future implementation or lane evidence.
currentNumericalProblems :: [(Int, FilePath, Int)] -> [PhaseEntry] -> Text -> [Text]
currentNumericalProblems owners phases index =
  case parseCurrentPlanRows index of
    Left problem -> [problem]
    Right rows ->
      orderingProblems rows <> validateCatalogue phases <> predecessorProblems <> hardwareProblems rows
 where
  ownerNumbers = [n | (n, _, _) <- owners]
  expectedIds =
    [Text.pack (show n <> "." <> show ordinal) | (n, _, count) <- owners, ordinal <- [1 .. count]]
  actualSprints = concatMap entrySprints phases
  actualIds = fmap entrySprintId actualSprints
  orderingProblems rows =
    [ "phase inventory is empty or has invalid counts"
    | null owners || any (\(n, _, count) -> n <= 289 || count < 1) owners
    ]
      <> [ "phase numbers are not consecutive numerical order"
         | any
             (\(a, b) -> toInteger b /= toInteger a + 1)
             (zip ownerNumbers (case ownerNumbers of [] -> []; _ : rest -> rest))
         ]
      <> ["index phases differ from numeric inventory" | [n | (n, _, _) <- rows] /= ownerNumbers]
      <> ["catalogue phases differ from numeric inventory" | fmap entryPhaseNumber phases /= ownerNumbers]
      <> ["sprint identities or execution order differ from inventory" | actualIds /= expectedIds]
  predecessorProblems =
    concat
      [ case entryClosure entry of
          LegacyAttested _ -> [entrySprintId entry <> " uses historical closure in the current sequence"]
          Evidenced _ upstream _ ->
            [ entrySprintId entry <> " is missing its immediate predecessor"
            | maybe (not (null upstream)) (`notElem` upstream) predecessor
            ]
              <> [entrySprintId entry <> " repeats a predecessor" | length (nub upstream) /= length upstream]
      | (entry, predecessor) <- zip actualSprints (Nothing : fmap (Just . entrySprintId) actualSprints)
      ]
  hardwareProblems rows =
    let section = case dropWhile ((/= "## Numerical sequence") . Text.strip) (Text.lines index) of
          [] -> []
          _ : rest -> takeWhile (not . isLevelTwoHeading) rest
        table = filter (("|" `Text.isPrefixOf`) . Text.strip) section
        cells =
          [ hardware
          | row <- drop 2 table
          , ["", _, _, hardware, _, _, ""] <- [fmap Text.strip (Text.splitOn "|" (Text.strip row))]
          ]
     in ["hardware table does not match phase rows" | length cells /= length rows]
          <> [ "invalid hardware set for phase " <> Text.pack (show n)
             | ((n, _, _), cell) <- zip rows cells
             , not (validHardware cell)
             ]
  validHardware cell =
    let parts = Text.splitOn "+" cell
        specific = filter (/= "linux-cpu") parts
     in length (filter (== "linux-cpu") parts) == 1
          && length specific <= 1
          && all (`elem` ["macos", "nvidia"]) specific
          && length parts == length (nub parts)

-- | Compare the indexed hardware and catalogue edges with the actual phase
-- and sprint declarations. Missing or ambiguous declarations fail closed.
currentDeclarationProblems
  :: [(Int, FilePath, Int)] -> [PhaseEntry] -> Text -> [(FilePath, Maybe Text)] -> [Text]
currentDeclarationProblems owners phases index documents =
  case parseCurrentPlanRows index of
    Left problem -> [problem]
    Right rows ->
      [ "phase declaration selection differs from owner inventory"
      | fmap fst documents /= [p | (_, p, _) <- owners]
      ]
        <> [ "indexed hardware rows differ from owner inventory"
           | [n | (n, _, _) <- rows] /= [n | (n, _, _) <- owners] || length hardwareCells /= length rows
           ]
        <> concatMap (checkDocument (zip [n | (n, _, _) <- rows] hardwareCells)) (zip owners documents)
 where
  section = case dropWhile ((/= "## Numerical sequence") . Text.strip) (Text.lines index) of
    [] -> []
    _ : rest -> takeWhile (not . isLevelTwoHeading) rest
  table = filter (("|" `Text.isPrefixOf`) . Text.strip) section
  hardwareCells =
    [ hardware
    | row <- drop 2 table
    , ["", _, _, hardware, _, _, ""] <- [fmap Text.strip (Text.splitOn "|" (Text.strip row))]
    ]
  checkDocument hardware ((number, path, _), (selected, content))
    | path /= selected = ["wrong phase declaration selected: " <> Text.pack selected]
    | otherwise = case (lookup number hardware, find ((== number) . entryPhaseNumber) phases, content) of
        (Just indexed, Just phase, Just body) ->
          let (header, _) = Text.breakOn "## Sprint " body
              sections = sprintSections (Text.lines body)
              phaseProblems = checkHardware ("phase " <> Text.pack (show number)) indexed (Text.lines header)
              ids = fmap (\(sid, _, _) -> sid) sections
              identityProblems =
                [ "declared sprint identities differ in " <> Text.pack path
                | ids /= fmap entrySprintId (entrySprints phase)
                ]
           in phaseProblems <> identityProblems <> concatMap (checkSprint indexed phase) sections
        _ -> ["missing phase declaration or indexed hardware: " <> Text.pack path]
  checkSprint indexed phase (sid, _, body) =
    checkHardware ("sprint " <> sid) indexed body <> case find ((== sid) . entrySprintId) (entrySprints phase) of
      Nothing -> ["unknown declared sprint " <> sid]
      Just entry -> case entryClosure entry of
        LegacyAttested _ -> ["current sprint has historical closure: " <> sid]
        Evidenced _ upstream _ ->
          let declarations = field "**Blocked by**:" body
           in if null upstream && null declarations
                then []
                else case declarations of
                  [raw] | parseEdges raw == Just upstream -> []
                  _ -> ["declared predecessors differ for sprint " <> sid]
  checkHardware label indexed body =
    case field "**Validation hardware**:" body of
      [raw] | hardwareName raw == Just indexed -> []
      _ -> ["declared hardware differs for " <> label]
  field prefix body = [Text.strip value | line <- body, Just value <- [Text.stripPrefix prefix (Text.strip line)]]
  hardwareName raw =
    lookup
      raw
      [ ("linux-cpu.", "linux-cpu")
      , ("NVIDIA Linux host + linux-cpu.", "nvidia+linux-cpu")
      , ("macOS Apple Silicon host + linux-cpu.", "macos+linux-cpu")
      ]
  parseEdges raw = do
    withoutPeriod <- Text.stripSuffix "." raw
    traverse parseEdge (Text.splitOn ", " withoutPeriod)
  parseEdge value = Text.stripPrefix "Sprint `" value >>= Text.stripSuffix "`"

-- | Check the independent owner inventory against the index and a non-empty
-- selection of phase documents. Unselected future documents and journals are
-- deliberately not read. This is a structural bootstrap, not closure evidence.
bootstrapCurrentPlan :: [(Int, FilePath, Int)] -> Text -> [(FilePath, Maybe Text)] -> [Text]
bootstrapCurrentPlan owners index documents =
  inventoryProblems <> indexProblems <> documentProblems
 where
  numbers = [number | (number, _, _) <- owners]
  paths = [path | (_, path, _) <- owners]
  inventoryProblems =
    ["empty or invalid current owner inventory" | null owners || any invalidOwner owners]
      <> [ "duplicate current owner inventory"
         | length (nub numbers) /= length numbers || length (nub paths) /= length paths
         ]
  invalidOwner (number, path, count) =
    number <= 289 || phaseDocumentNumber path /= Just number || count < 1
  indexProblems = case parseCurrentPlanRows index of
    Left problem -> [problem]
    Right parsed ->
      [ "current index differs from owner inventory"
      | parsed /= [(number, path, sprintRange number count) | (number, path, count) <- owners]
      ]
  sprintRange number count = Text.pack (show number <> ".1–" <> show number <> "." <> show count)
  documentProblems =
    ["no phase document selected" | null documents]
      <> ["duplicate selected phase document" | length (nub (fmap fst documents)) /= length documents]
      <> concatMap documentIssues documents
  documentIssues (path, content) = case find (\(_, ownerPath, _) -> ownerPath == path) owners of
    Nothing -> ["unknown selected phase document: " <> Text.pack path]
    Just (number, _, count) -> case content of
      Nothing -> ["missing selected phase document: " <> Text.pack path]
      Just body ->
        let sections = sprintSections (Text.lines body)
            actual = [sid | (sid, _, _) <- sections]
            expected = [Text.pack (show number <> "." <> show n) | n <- [1 .. count]]
            statusCount lines' = length [() | line <- lines', "**Status**:" `Text.isPrefixOf` Text.strip line]
         in ["sprint identities differ in " <> Text.pack path | sort actual /= sort expected]
              <> ["malformed sprint heading in " <> Text.pack path | any malformedHeading sections]
              <> [ "invalid status in " <> Text.pack path
                 | any ((/= 1) . statusCount . third) sections
                     || either (const True) (const False) (parsePlanSprintStatuses (Text.pack path) body)
                 ]
  malformedHeading (sid, heading, _) = not (("## Sprint " <> sid <> ":") `Text.isPrefixOf` Text.strip heading)
  third (_, _, value) = value

-- | Literal status is only a claim: selected current blocks must agree with
-- the supplied evidence projection. Structural agreement alone never closes a
-- sprint. Malformed and missing identities are separately checked above.
bootstrapCurrentStatusProblems :: [SprintProjection] -> Text -> [Text]
bootstrapCurrentStatusProblems projections content =
  case parsePlanSprintStatuses "current phase" content of
    Left problem -> [problem]
    Right statuses -> concatMap checkStatus statuses
 where
  checkStatus (sid, claimed) =
    case filter ((== sid) . projectionSprint) projections of
      [projected]
        | claimed == projectionStatus projected -> []
        | otherwise -> [sid <> ": status claim disagrees with current evidence projection"]
      _ -> [sid <> ": missing or duplicate current evidence projection"]

-- | The bootstrap gate owns 290.1 only. Future sprint claims remain checked
-- by the composed current-plan projection, not by this earlier scoped gate.
bootstrapOwnStatusProblems :: [SprintProjection] -> Text -> [Text]
bootstrapOwnStatusProblems projections content =
  case [(heading, body) | (sid, heading, body) <- sprintSections (Text.lines content), sid == "290.1"] of
    [(heading, body)] -> bootstrapCurrentStatusProblems projections (Text.unlines (heading : body))
    _ -> ["290.1: missing or duplicate bootstrap sprint"]

-- | Current plan blocks use plain sprint headings, rather than the historical
-- emoji/status suffix. Identity and status checks remain fail closed while the
-- later numeric and transcript inventories are still being implemented.
currentPlanDocumentIssues :: [SprintProjection] -> Text -> [PlanIssue]
currentPlanDocumentIssues expected content =
  identityIssues <> statusIssues <> projectedIssues
 where
  sections = sprintSections (Text.lines content)
  actual = [sid | (sid, _, _) <- sections]
  expectedIds = fmap projectionSprint expected
  identityIssues =
    [ PlanIssue "current-plan.identities" "current phase sprint identities differ from its catalogue"
    | sort actual /= sort expectedIds
    ]
  statusIssues =
    [ PlanIssue
        "current-plan.status-lines"
        "a current sprint has a missing, duplicate or invalid status line"
    | any invalidStatus sections
    ]
  invalidStatus (_, _, body) =
    case [rest | line <- body, Just rest <- [Text.stripPrefix "**Status**:" (Text.strip line)]] of
      [raw] -> isNothing (parseSprintStatus raw)
      _ -> True
  projectedIssues =
    [ PlanIssue "current-plan.status-projection" problem
    | problem <- bootstrapCurrentStatusProblems expected content
    ]

-- | One violated rule, with the drift key it is reported under.
data PlanIssue = PlanIssue
  { issueKey :: !Text
  , issueMessage :: !Text
  }
  deriving stock (Eq, Show)

-- | The structural facts of one @## Sprint@ block.
data PlanSprintFacts = PlanSprintFacts
  { psfId :: Text
  , psfStatusText :: Maybe Text
  , psfHeaderStatus :: Maybe SprintStatus
  , psfHeadingStatus :: Maybe SprintStatus
  , psfBlockedByLines :: Int
  , psfBlockedBy :: [Text]
  , psfHasRemainingWork :: Bool
  , psfHasValidationGate :: Bool
  , psfValidationNamesCuda :: Bool
  , psfValidationNamesApple :: Bool
  , psfValidationGates :: [(ValidationGate, Substrate)]
  , psfHeadings :: [Text]
  }
  deriving stock (Eq, Show)

-- | @## Sprint 278.1: ...@ to @278.1@.
parseSprintHeader :: Text -> Maybe Text
parseSprintHeader line =
  case Text.stripPrefix "## Sprint " (Text.strip line) of
    Nothing -> Nothing
    Just rest ->
      let sprintId' = Text.takeWhile isSprintIdChar rest
       in if Text.null sprintId' then Nothing else Just sprintId'
 where
  isSprintIdChar char =
    char == '.' || isDigit char

-- | The bare-word @**Status**:@ of every sprint block, in document order.
parsePlanSprintStatuses :: Text -> Text -> Either Text [(Text, SprintStatus)]
parsePlanSprintStatuses path content =
  traverse status (sprintSections (Text.lines content))
 where
  status (sprintId', _heading, body) =
    case [rest | line <- body, Just rest <- [Text.stripPrefix "**Status**:" (Text.strip line)]] of
      [] -> Left (path <> ": no **Status**: line for " <> sprintId')
      rawStatus : _ ->
        case parseSprintStatus rawStatus of
          Just parsed -> Right (sprintId', parsed)
          Nothing ->
            Left
              ( path
                  <> ": unknown sprint status "
                  <> Text.strip rawStatus
                  <> " for "
                  <> sprintId'
              )

-- | Group lines into @(sprint id, heading line, body lines)@ per @## Sprint X.Y@
-- header; a body runs until the next level-two heading.
sprintSections :: [Text] -> [(Text, Text, [Text])]
sprintSections [] = []
sprintSections (line : rest)
  | Just sid <- parseSprintHeader line =
      let (body, after) = break isLevelTwoHeading rest
       in (sid, line, body) : sprintSections after
  | otherwise = sprintSections rest

isLevelTwoHeading :: Text -> Bool
isLevelTwoHeading line = "## " `Text.isPrefixOf` Text.strip line

-- | Structural facts per sprint block, in document order.
parsePlanSprintFacts :: Text -> [PlanSprintFacts]
parsePlanSprintFacts content =
  fmap sprintFacts (sprintSections (Text.lines content))
 where
  sprintFacts (sid, heading, body) =
    let validationBlock = validationBlockLines body
        statusText =
          case [rest | line <- body, Just rest <- [Text.stripPrefix "**Status**:" (Text.strip line)]] of
            [] -> Nothing
            rest : _ -> Just (Text.strip rest)
        blockedByLines = filter isBlockedByLine body
     in PlanSprintFacts
          { psfId = sid
          , psfStatusText = statusText
          , psfHeaderStatus = statusText >>= parseSprintStatus
          , psfHeadingStatus = headingStatus heading
          , psfBlockedByLines = length blockedByLines
          , psfBlockedBy = concatMap extractDottedNumbers blockedByLines
          , psfHasRemainingWork = remainingWorkHasContent body
          , psfHasValidationGate = any lineNamesGateCommand validationBlock
          , psfValidationNamesCuda = any (lineNamesAny cudaTokens) validationBlock
          , psfValidationNamesApple = any (lineNamesAny appleTokens) validationBlock
          , psfValidationGates = nub (concatMap validationGatesNamed validationBlock)
          , psfHeadings =
              [Text.strip (Text.dropWhile (== '#') (Text.strip line)) | line <- body, isSubHeading line]
          }
  isBlockedByLine line = "**Blocked by**:" `Text.isPrefixOf` Text.strip line
  isSubHeading line = "###" `Text.isPrefixOf` Text.strip line
  -- The lines of a sprint's `### Validation` block (up to the next heading).
  validationBlockLines body =
    case dropWhile (not . isValidationHeading) body of
      [] -> []
      (_ : afterHeading) -> takeWhile (not . isAnyHeading) afterHeading
  isValidationHeading line = "### Validation" `Text.isPrefixOf` Text.strip line
  isAnyHeading line = "##" `Text.isPrefixOf` Text.strip line
  lineNamesGateCommand line = any (`Text.isInfixOf` line) ["jitml", "bootstrap", "docker", "cabal"]
  lineNamesAny toks line = any (`Text.isInfixOf` line) toks
  cudaTokens = ["--linux-cuda", "-fcuda", "linux-cuda.sh"]
  appleTokens = ["--apple-silicon", "apple-silicon.sh"]

-- | The gate and substrate a validation line runs: every @jitml test <stanza>@
-- whose stanza is a validation gate, paired with each @--<substrate>@ flag on the
-- line. A line that runs @all@ stanzas, or that names no substrate flag, names
-- nothing here, so the rule that reads this can only be missed, never falsely
-- tripped.
validationGatesNamed :: Text -> [(ValidationGate, Substrate)]
validationGatesNamed line =
  case afterJitmlTest (Text.words line) of
    Nothing -> []
    Just rest ->
      [ (gate, substrate)
      | stanza <- take 1 rest
      , Just gate <- [parseValidationGate stanza]
      , flag <- rest
      , Just substrate <- [Text.stripPrefix "--" flag >>= parseSubstrate]
      ]
 where
  afterJitmlTest ("jitml" : "test" : rest) = Just rest
  afterJitmlTest (_ : rest) = afterJitmlTest rest
  afterJitmlTest [] = Nothing

-- | The phase number of a phase document file name: @phase-278-external-bars.md@
-- is phase @278@.
phaseDocumentNumber :: FilePath -> Maybe Int
phaseDocumentNumber name = do
  afterPrefix <- stripPrefix "phase-" name
  let (digits, rest) = span isDigit afterPrefix
  if not (null digits) && take 1 rest == "-" && ".md" `isSuffixOf` name
    then readMaybe digits
    else Nothing

-- | The phase documents at or above @first@ that the catalogue does not list,
-- each with the file it is reported against. Without this a phase could be
-- dropped from the catalogue, and so from every closure verdict, while its
-- document stayed in the plan.
unregisteredPhaseDocuments :: Int -> [Int] -> [FilePath] -> [(FilePath, PlanIssue)]
unregisteredPhaseDocuments first registered names =
  [ ( name
    , PlanIssue
        ("status-catalogue.unregistered-phase-" <> Text.pack (show number))
        ( Text.pack name
            <> " is phase "
            <> Text.pack (show number)
            <> "'s plan document, but the status catalogue has no entry for it"
        )
    )
  | name <- names
  , Just number <- [phaseDocumentNumber name]
  , number >= first
  , number `notElem` registered
  ]

-- | The status word in the trailing @[<emoji> <Word>]@ of a sprint heading.
headingStatus :: Text -> Maybe SprintStatus
headingStatus heading = do
  let stripped = Text.strip heading
  inner <- Text.stripSuffix "]" stripped
  let (_, afterBracket) = Text.breakOnEnd "[" inner
  word <- lastWord afterBracket
  parseSprintStatus word
 where
  lastWord text =
    case reverse (Text.words text) of
      [] -> Nothing
      word : _ -> Just word

-- | A @### Remaining Work@ heading followed by content other than @None.@.
remainingWorkHasContent :: [Text] -> Bool
remainingWorkHasContent body =
  case dropWhile (not . isRemainingHeading) body of
    [] -> False
    (_ : afterHeading) ->
      case filter (not . Text.null . Text.strip) (takeWhile (not . isHeading) afterHeading) of
        [] -> False
        [single] -> Text.strip single /= "None."
        _ -> True
 where
  isRemainingHeading line = "### Remaining Work" `Text.isPrefixOf` Text.strip line
  isHeading line = "##" `Text.isPrefixOf` Text.strip line

-- | The status word of the first bold token of the first line under
-- @## Phase State@.
parsePhaseStateStatus :: Text -> Maybe SprintStatus
parsePhaseStateStatus content =
  case dropWhile ((/= "## Phase State") . Text.strip) (Text.lines content) of
    [] -> Nothing
    (_ : after) ->
      case dropWhile (Text.null . Text.strip) after of
        [] -> Nothing
        first : _ ->
          case Text.splitOn "**" first of
            _ : word : _ : _ -> parseSprintStatus word
            _ -> Nothing

-- | Extract maximal digit/dot tokens containing a dot (i.e. @X.Y@ sprint ids).
extractDottedNumbers :: Text -> [Text]
extractDottedNumbers =
  filter (Text.any (== '.')) . Text.split (\c -> not (isDigit c || c == '.'))

-- | Compare two dotted numeric ids (@23.2@ against @24.1@) component-wise.
compareDottedId :: Text -> Text -> Ordering
compareDottedId = compareSprintId

-- | Every rule violated by one phase document, given the projections of the
-- sprints the catalogue expects it to contain.
planDocumentIssues :: [SprintProjection] -> Text -> [PlanIssue]
planDocumentIssues expected content =
  concatMap sprintIssues expected
    <> unregistered
    <> phaseState
 where
  facts = parsePlanSprintFacts content
  factsFor sprintId' = find ((== sprintId') . psfId) facts
  expectedIds = fmap projectionSprint expected
  unregistered =
    [ structure (psfId fact) "sprint-unregistered" "the block is not in the status catalogue"
    | fact <- facts
    , psfId fact `notElem` expectedIds
    ]
  sprintIssues projection =
    case factsFor (projectionSprint projection) of
      Nothing ->
        [ structure
            (projectionSprint projection)
            "sprint-missing"
            "the phase document has no `## Sprint` block for this sprint"
        ]
      Just fact -> sprintFactIssues projection fact
  -- A single-sprint phase's `## Phase State` line must agree with its sprint.
  phaseState =
    case (expected, facts) of
      ([projection], [fact])
        | Just header <- psfHeaderStatus fact
        , parsePhaseStateStatus content /= Just header ->
            [ structure
                (projectionSprint projection)
                "phase-state"
                ( "the `## Phase State` line does not say "
                    <> renderSprintStatus header
                )
            ]
      _ -> []

sprintFactIssues :: SprintProjection -> PlanSprintFacts -> [PlanIssue]
sprintFactIssues projection fact =
  statusLineIssues
    <> projectionIssues
    <> edgeIssues
    <> undeclaredEdgeIssues
    <> blockedByIssues
    <> remainingWorkIssues
    <> validationIssues
    <> validationObligationIssues
    <> legacyIssues
 where
  sprint = psfId fact
  header = psfHeaderStatus fact
  derived = projectionStatus projection
  open = projectionOpen projection

  statusLineIssues =
    case (psfStatusText fact, header) of
      (Nothing, _) -> [structure sprint "status-line" "the block has no **Status**: line"]
      (Just raw, Nothing) ->
        [structure sprint "status-line" ("unknown sprint status `" <> raw <> "`")]
      (Just _, Just status) ->
        [ structure
            sprint
            "heading-status"
            ( "the sprint heading says "
                <> maybe "nothing recognisable" renderSprintStatus (psfHeadingStatus fact)
                <> " but **Status**: says "
                <> renderSprintStatus status
            )
        | psfHeadingStatus fact /= Just status
        ]

  projectionIssues =
    case header of
      Nothing -> []
      Just status
        | status == derived -> omittedUpstream
        | status == Done ->
            [ projectionIssue
                ( "the header says Done without proof: "
                    <> unmetSummary open
                )
            ]
        | derived == Done ->
            [ projectionIssue
                ( "the evidence proves every obligation, so the header must say Done, but it says "
                    <> renderSprintStatus status
                )
            ]
        | otherwise ->
            [ projectionIssue
                ( "the header says "
                    <> renderSprintStatus status
                    <> " but the evidence derives "
                    <> renderSprintStatus derived
                    <> ": "
                    <> unmetSummary open
                )
            ]
  projectionIssue reason =
    PlanIssue ("status-projection." <> sprint) (sprint <> ": " <> reason)

  -- The Blocked by line must name every upstream sprint the projection says
  -- is not Done.
  omittedUpstream =
    [ projectionIssue ("the Blocked by line does not name upstream sprint " <> upstream)
    | derived == Blocked
    , upstream <- awaited
    , upstream `notElem` psfBlockedBy fact
    ]
  awaited = [upstream | Refusal {refusalReason = AwaitsSprint upstream} <- open]

  edgeIssues =
    [ structure
        sprint
        "backward-edge"
        ("declares a Blocked-by edge to " <> ref <> ", which is not a strictly lower sprint")
    | ref <- psfBlockedBy fact
    , compareSprintId ref sprint /= LT
    ]

  -- A sprint id the block names that the catalogue does not list as an upstream
  -- edge of this sprint is a blocker the projection cannot see. A backward edge is
  -- reported once, by 'edgeIssues', and a Planned or Done sprint that declares any
  -- blocker once, by 'blockedByIssues'.
  undeclaredEdgeIssues =
    [ structure
        sprint
        "undeclared-edge"
        ( "names "
            <> ref
            <> " in its **Blocked by**: line, which the status catalogue does not list as an upstream edge"
        )
    | header `elem` [Just Blocked, Just Active]
    , Just catalogued <- [catalogueUpstream]
    , ref <- psfBlockedBy fact
    , isJust (sprintPhaseNumber ref)
    , compareSprintId ref sprint == LT
    , ref `notElem` catalogued
    ]
  catalogueUpstream =
    case projectionBasis projection of
      BasisEvidence _ checked -> Just [upstream | (UpstreamSprint upstream, _) <- checked]
      BasisLegacy _ -> Nothing

  blockedByIssues =
    case header of
      Just Blocked ->
        [ structure sprint "blocked-by-missing" "a Blocked sprint has no **Blocked by**: line"
        | psfBlockedByLines fact == 0
        ]
      Just status
        | status `elem` [Planned, Done] ->
            [ structure
                sprint
                "blockers-declared"
                (renderSprintStatus status <> " sprint declares a **Blocked by**: line")
            | psfBlockedByLines fact > 0
            ]
      _ -> []

  remainingWorkIssues =
    [ structure
        sprint
        "remaining-work-missing"
        "an Active sprint has no `### Remaining Work` block naming its unmet obligations"
    | header == Just Active
    , not (psfHasRemainingWork fact)
    ]

  validationIssues =
    [ structure sprint "validation-gate" "the sprint has no non-empty `### Validation` gate"
    | not (psfHasValidationGate fact)
    ]
      <> [ structure
             sprint
             "dual-accelerator"
             "the validation block names both a linux-cuda and an apple-silicon lane"
         | psfValidationNamesCuda fact && psfValidationNamesApple fact
         ]

  -- The gates the document's Validation block runs are the gates the sprint owes:
  -- an evidenced sprint that dropped one of them from the catalogue could be Done
  -- without it.
  validationObligationIssues =
    case projectionBasis projection of
      BasisEvidence _ checked ->
        [ structure
            sprint
            "validation-obligation"
            ( "the ### Validation block runs "
                <> renderValidationGate gate
                <> " on "
                <> renderSubstrate substrate
                <> ", but the sprint owns no gate-transcript obligation for it"
            )
        | (gate, substrate) <- psfValidationGates fact
        , not (any (ownsGate gate substrate . fst) checked)
        ]
      BasisLegacy _ -> []
  ownsGate gate substrate obligation =
    case obligation of
      GateTranscript ownedGate ownedSubstrate -> ownedGate == gate && ownedSubstrate == substrate
      StandingGate ownedGate ownedSubstrate -> ownedGate == gate && ownedSubstrate == substrate
      BootstrapTranscript _ -> False
      BootstrapSourceEpoch -> False
      NumericalTranscript _ -> False
      NumericalSourceEpoch -> False
      AssertionInventoryCoverage -> False
      AssertionInventoryControls -> False
      AssertionRouteCoverage -> False
      OwnerControlSelection -> False
      OwnerReviewBinding -> False
      ScopedControlSelection _ -> False
      HyperparameterLocalAssertions -> False
      HyperparameterConfigAssertion -> False
      HyperparameterDeviceAssertion -> False
      ResourceFixtureAssertions -> False
      SimulatedTrainerAssertions -> False
      ReviewedPureUnitAssertions -> False
      StatusDocumentAssertions -> False
      ProjectDhallAssertion -> False
      RepositoryScanAssertions -> False
      IntegrationRenderingAssertions -> False
      TrackedConfigAssertions _ -> False
      TrackedSourceLocalAssertions _ -> False
      ObservedLocalAssertions _ -> False
      LaneJournal _ -> False
      Aggregate -> False
      NoPendingControls _ -> False
      LedgerClear -> False
      ExternalContext _ -> False
      UnregisteredScope _ -> False
      Phase278Prerequisite _ -> False
      UpstreamSprint _ -> False

  legacyIssues =
    case projectionBasis projection of
      BasisLegacy citation
        | not (any (citedSection citation `Text.isPrefixOf`) (psfHeadings fact)) ->
            [ structure
                sprint
                "legacy-citation"
                ( "the legacy attestation cites the section `"
                    <> citedSection citation
                    <> "`, which the sprint block does not contain"
                )
            ]
      _ -> []

structure :: SprintId -> Text -> Text -> PlanIssue
structure sprint rule message =
  PlanIssue
    { issueKey = "plan-structure." <> sprint <> "." <> rule
    , issueMessage = sprint <> ": " <> message
    }

-- | The unmet obligations of a sprint for a drift message: how many, and the
-- first few.
unmetSummary :: [Refusal] -> Text
unmetSummary [] = "no unmet obligations"
unmetSummary refusals =
  Text.pack (show (length refusals))
    <> " unmet obligation(s): "
    <> Text.intercalate "; " (fmap renderRefusal (take 3 refusals))
    <> (if length refusals > 3 then "; ..." else "")

-- ---------------------------------------------------------------------------
-- The thin Closure Status section
-- ---------------------------------------------------------------------------

closureStatusHeading :: Text
closureStatusHeading = "## Closure Status"

-- | The longest @## Closure Status@ section, in lines including its heading,
-- that @jitml docs check@ accepts in @DEVELOPMENT_PLAN/README.md@. 'Nothing'
-- disables the check. Development-plan standards rule N requires the section to
-- stay thin: per-commit narrative belongs in the README's historical diary, and
-- current status is what @jitml docs status@ derives. This is the only place the
-- number is written.
closureStatusLineCap :: Maybe Int
closureStatusLineCap = Just 60

-- | The length in lines, heading included, of the @## Closure Status@ section:
-- from its heading to the line before the next level-two heading.
closureStatusSectionLength :: Text -> Maybe Int
closureStatusSectionLength content =
  case break ((== closureStatusHeading) . Text.strip) (Text.lines content) of
    (_, []) -> Nothing
    (_, _ : after) -> Just (1 + length (takeWhile (not . isLevelTwoHeading) after))

-- | The issue, if any, for a README under the given cap.
closureStatusLengthIssue :: Maybe Int -> Text -> [PlanIssue]
closureStatusLengthIssue Nothing _ = []
closureStatusLengthIssue (Just cap) content =
  case closureStatusSectionLength content of
    Nothing ->
      [PlanIssue "closure-status.length" "the plan README has no `## Closure Status` section"]
    Just lengthInLines
      | lengthInLines > cap ->
          [ PlanIssue
              "closure-status.length"
              ( "the Closure Status section is "
                  <> Text.pack (show lengthInLines)
                  <> " lines, over the cap of "
                  <> Text.pack (show cap)
                  <> "; rule N keeps it to status, gate commands, and links"
              )
          ]
      | otherwise -> []
