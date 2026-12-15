# Phase 292: Generated output portability

**Status**: Authoritative source
**Supersedes**: Current execution ownership for the mapped obligations; historical evidence remains scoped to its original source.
**Referenced by**: [ordered execution plan](ordered-execution-plan.md), [transfer register](ordered-plan-transfers.md), [README](README.md)
**Generated sections**: none

> **Purpose**: Engineering implementation for generated output portability in the current numerical sequence.

## Phase State

**Current candidate.** The prerequisite evidence is awaiting reissue on the changed executable source. Revalidate this phase in sprint order once its predecessor closes. The host repair belongs to [Phase 295](phase-295-host-resource-admission.md).

**Retained validation**: On `2d24fcd3…`, All owned selections passed and their exact source-bound records are retained. The actual inventory contains 7,500 cases across ten stanzas. Fresh typed status derives this phase Done and the frontier at 293.1. Full quality passed on this unchanged executable source. Final documentation passed; this phase is closed on this source. Earlier evidence retains its original source scope.

**Retained validation**: On `01056c9e…`, All owned selections passed and their exact source-bound records are retained. The actual inventory contains 7,463 cases across ten stanzas. Fresh typed status derives this phase Done and the frontier at 293.1. Full quality passed on this unchanged executable source. Final documentation passed; this phase is closed on this source. Earlier evidence retains its original source scope.

**Retained `be5d2eac…` validation**: On `be5d2eac…`, All three owned selections passed: four producer-inventory controls, two path-guard controls and two portability-boundary controls. The repaired real retirement and interruption checks passed, and the exact 25-case path-guard capture and reader verification passed. All six literal phase records are retained. The actual inventory contains 7,433 cases across ten stanzas. The typed report derives this phase Done and the frontier at 293.1. Full quality passed on this unchanged source. Final documentation validation passed; this phase is closed on this source. Earlier evidence retains its original source scope.

**Reopened finding and repair diagnostic**: Sprint 292.2 is reopened for an observed false failure in its path-capture retirement control. The process disappeared between procfs lookup and read, producing `ProcessLookupError`; no live descendant was demonstrated. The reader now accepts only an absent process or an observed zombie, with independent missing-process, running-process and permission-error controls. On `be5d2eac…`, the repaired real retirement path and its deterministic refusal controls passed, all 25 path guards passed, targeted Haskell lint and the full warning-as-error build passed, and all ten executable inventories were captured. The owned phase gates, full quality, typed status and documentation checks remain required before reclosing. Later source-bound evidence must be reissued in order. The current typed frontier is 292.1; revalidate 292.1 before the reopened 292.2 owner and then 292.3.

**Historical validation**: On `bac99960…`, four producer-inventory controls with 73 real observed files across all 17 families, two path-guard controls including the 25-case helper suite, and two portability-boundary controls passed in sprint order. The actual inventory contains 7,418 cases across ten stanzas. Literal generated files remain in the validation home with exact source/selection bindings. The typed report derives this phase Done; the next frontier is 293.1. The full quality gate passed on this unchanged source. Final phase documentation alignment passed. Earlier results retain their exact original scope.

**Producer correction diagnostic on source 58e9bcad**: The producer-observation correction passed diagnostics on `58e9bcad…`: the real producer control and all four inventory controls passed, observing 73 files across all 17 required families. The sample maxima were 191 UTF-16 units for a full path including its terminator and 64 for a component; these are observations, not universal maxima or Windows/GPU execution proof. Live staging and final readback, real refused-publication cleanup, system temporary files and explicit external/tool boundaries are now exercised. Fresh 290–291 evidence, all eight 292 owned gates and full container quality have now passed on the unchanged source; final documentation alignment remains pending. The earlier eight declaration/guard passes on `cb0a7ffc…` retain their exact original scope.

**Historical validation: owned controls passed on the previous source.** On source `bbff9692…`,
four producer-inventory controls, two generated-path guard controls with the 25-case Linux helper suite, and two portability-boundary controls passed in sprint order; the actual inventory contains 7,416 cases
across 10 stanzas. Generated records are retained in the
validation home. The typed projection derives this phase Done. The full container
quality gate passed on the same source; documentation alignment is checked before
execution proceeds to 293.

**Previous validation: all eight owned controls passed.** On source `f7ef8b89…`,
the four producer, two generated-path guard and two portability-boundary controls
passed in sprint order and their generated records are retained. The typed
projection derives 292.1–292.3 Done. The full container quality gate passed on
the same unchanged executable source; documentation alignment passed before execution proceeded to 293.

**Historical implementation and validation (original Linux CPU source only).** By operator decision
2026-11-19 the Windows host-filesystem portability proof is retired and the WSL2
venue is replaced by a dedicated VirtualBox VM; path-length findings are advisory.
Each sprint's evidence is a scoped selection of exact `jitml-unit` cases with a
record and receipt bound to the current source and a fresh inventory capture:

- **292.1** (`/generated producer inventory/`, four cases): the producer-root
  registry `JitML.Generated.Producers` (twelve roots with kind, exposure,
  temporary-suffix ownership and an observed or explicitly unsupported boundary).
  One control scans every Haskell file under `src` and `app` for the `.build` paths
  it names and refuses any unregistered root (it first found the
  `.build/jitml.kubeconfig.lock` sibling, now covered as an owned suffix); another
  refuses an unregistered fixture root; one checks declarations; one checks that
  `execution_resources.md` documents every registered root.
- **292.2** (`/generated path guard/`, two cases): the standalone 25-control path
  guard suite passes, and the guard refuses a fixture tree containing `CON.txt`
  while accepting a clean tree. The 516 existing long tracked paths remain
  advisory and the criterion-path migration is optional follow-up.
- **292.3** (`/portability boundary/`, two cases): `checkPortabilityBoundary`
  accepts the governed documents (the same VirtualBox section in AGENTS and CLAUDE,
  no WSL2 venue, no phase declaring Windows hardware) and refuses a fixture that
  retains a WSL2 venue, lacks the VirtualBox section or declares Windows hardware.

The seven 292.3 and seven migration-dependent 292.2 register rows are recorded as
retired by that decision rather than deleted. This does not prove native Windows
behavior, which is not claimed.

**Validation hardware**: linux-cpu.
**Change boundary**: Engineering implementation.
**Inherited obligations**: [3.2](phase-3-governed-document-metadata-enforcement.md), [29.2](phase-29-dhall-cluster-resource-profile-kind-node-cap-and-host-ram-pr.md), [278.2](phase-278-external-bars-no-self-referential-gate-lint-and-exact-served.md).

The [execution contract](ordered-execution-plan.md#validation-contract) and
[transfer register](ordered-plan-transfers.md) define this phase's complete scope.
It closes before Phase 293 begins. Historical source receipts do not close it.

## Documentation Requirements

These requirements define the phase's documentation acceptance. Current
validation and evidence are recorded in Phase State above.

**Engineering docs to create/update:**

- [execution_resources.md](../documents/engineering/execution_resources.md) — declare supported output roots and the advisory path boundaries; no host-filesystem portability proof is required.
- [checkpoint_format.md](../documents/engineering/checkpoint_format.md) — document portable local layouts and retained-data compatibility obligations.

**Product docs to create/update:**

- [Root README](../README.md) — state only the verified output-root boundaries; the Windows host-filesystem proof is retired.

**Cross-references to add:**

- Reconcile this phase in the [ordered execution index](ordered-execution-plan.md) and [obligation transfer register](ordered-plan-transfers.md).
- Add or verify the relevant current-owner link from [execution_resources.md](../documents/engineering/execution_resources.md); retain historical source/evidence links with their original scope.

## Sprint sizing

Every sprint targets **2–4 engineer-days**, with compute time recorded separately.
A sprint has one reviewable boundary and its own passing positive and negative
controls. If discovery makes it more than twice the peer median, split its
remaining scope prospectively before execution; never lower scientific budgets,
seed counts, assertions or acceptance bars to meet an effort estimate.


## Sprint 292.1: Complete generated producer and root inventory

**Status**: Blocked
**Implementation**: `JitML.Generated.Producers`, the observed variants of runtime-source, cache-manifest, checkpoint-object, validation/sidecar, filesystem-MinIO and generated-source writers, and `test/unit/GeneratedProducerControls.hs` through the existing selectable inventory controls.
**Docs to update**: `phase-292-generated-output-portability.md`, `ordered-execution-plan.md`, `ordered-plan-transfers.md`, and the governed owners listed in this phase's Documentation Requirements.
**Blocked by**: Sprint `291.3`.
**Effort**: 2–4 engineer-days; one bounded acceptance unit.
**Validation hardware**: linux-cpu.

### Objective

Implement and verify complete generated producer and root inventory, preserving all earlier completed contracts.

### Deliverables

- Enumerate build/cache/dataset/download/test/runtime/third-party roots, final/staging names, exposure and temporary suffix ownership from actual callers.
- Boundary: Complete producer/root inventory.
- Implement this package and its independently enumerated selectable controls, including a real positive path and rejection of missing, malformed or misleading inputs.
- Update the maintained source, generated references and documentation together. Use independent fixture credentials and bounded runtime probes where applicable; preserve all original cases in the gate inventory.

### Validation

**Required result:** Every producer root the source names is registered with an observed boundary or an explicit unsupported boundary; ignored output is included and an empty source scan is not an observation.

1. Run the owned selectable hermetic controls and bounded real runtime observations on the declared hardware, after publishing their exact inventory and selectors in the existing command machinery.
2. Verify a positive implementation path and independent negative controls for this work package; a fixture cannot satisfy a real-hardware or scientific assertion.
3. Pass phase-scoped documentation, generated-source, lint/build and gate-inventory checks. Planned future owners may remain unimplemented; none of their real lane records or complete aggregate suites is a prerequisite here.

The scoped gate must be implemented in Phase 290 before it is invoked. Existing
`jitml test <stanza> --<substrate> --test-options=...` selectors remain the test
boundary; this plan does not invent an already-supported CLI flag. A scoped pass
never becomes a full-stanza pass. Every deferred assertion has an explicit later
owner in the transfer register, rather than a skip, allowlist or deleted case.

### Remaining Work

After 291.3, reissue the existing producer and root inventory selection on the current source.

## Sprint 292.2: Portable layouts, budgets and early refusal

**Status**: Blocked
**Implementation**: `bootstrap/check-generated-paths.py`, `bootstrap/capture-path-controls.py`, `test/unit/generated_path_guard_test.py`, `test/unit/path_capture_test.py`, `test/unit/Main.hs`.
**Docs to update**: `phase-292-generated-output-portability.md`, `ordered-execution-plan.md`, `ordered-plan-transfers.md`, and the governed owners listed in this phase's Documentation Requirements.
**Blocked by**: Sprint `292.1`.
**Effort**: 2–4 engineer-days; one bounded acceptance unit.
**Validation hardware**: linux-cpu.

### Objective

Implement and verify portable layouts, budgets and early refusal, preserving all earlier completed contracts.

### Deliverables

- Declare root budgets and refuse unsafe planned names before writes. The criterion-review path/data/reader/Docker layout migration is optional follow-up now that path-length findings are advisory (2026-11-19); preserve exact identities and legacy reads if it is attempted.
- Boundary: Mechanical layout and admission refusal.
- Implement this package and its independently enumerated selectable controls, including a real positive path and rejection of missing, malformed or misleading inputs.
- Update the maintained source, generated references and documentation together. Use independent fixture credentials and bounded runtime probes where applicable; preserve all original cases in the gate inventory.

### Validation

**Required result:** Overlong roots, invalid/device names, case/prefix collisions and temporary overflows are refused by the guard controls on a fixture tree while a clean tree is accepted; the 516 existing long tracked paths are advisory and do not block this sprint.

1. Run the owned selectable hermetic controls and bounded real runtime observations on the declared hardware, after publishing their exact inventory and selectors in the existing command machinery.
2. Verify a positive implementation path and independent negative controls for this work package; a fixture cannot satisfy a real-hardware or scientific assertion.
3. Pass phase-scoped documentation, generated-source, lint/build and gate-inventory checks. Planned future owners may remain unimplemented; none of their real lane records or complete aggregate suites is a prerequisite here.

The scoped gate must be implemented in Phase 290 before it is invoked. Existing
`jitml test <stanza> --<substrate> --test-options=...` selectors remain the test
boundary; this plan does not invent an already-supported CLI flag. A scoped pass
never becomes a full-stanza pass. Every deferred assertion has an explicit later
owner in the transfer register, rather than a skip, allowlist or deleted case.

### Remaining Work

After 292.1, reissue the portable-path, budget and early-refusal evidence on the current source.

## Sprint 292.3: Portability boundary declaration and venue readiness

**Status**: Blocked
**Implementation**: `src/JitML/Docs/Check.hs`, `test/unit/Main.hs`, `AGENTS.md`, `CLAUDE.md`.
**Docs to update**: `phase-292-generated-output-portability.md`, `ordered-execution-plan.md`, `ordered-plan-transfers.md`, and the governed owners listed in this phase's Documentation Requirements.
**Blocked by**: Sprint `292.2`.
**Effort**: 2–4 engineer-days; one bounded acceptance unit.
**Validation hardware**: linux-cpu.

### Objective

Declare the supported output-root and portability boundary now that no Windows host-filesystem proof is required, preserving all earlier completed contracts.

### Deliverables

- Retire the real Windows host-mounted output proof and the dedicated WSL2 venue acceptance (operator decision 2026-11-19). The Linux CPU venue may be a dedicated VirtualBox VM under the conditions in AGENTS and CLAUDE; its result is Linux validation only.
- State the boundary in the governed documents: path-length and name checks are advisory, native Windows filesystem behavior is not claimed, and agents are responsible for keeping builds up to date with code changes and for propagating changes correctly.
- Boundary: Documented portability boundary; no host proof.
- Implement this package and its independently enumerated selectable controls, including a real positive path and rejection of missing, malformed or misleading inputs.
- Update the maintained source, generated references and documentation together. Preserve all original cases in the gate inventory.

### Validation

**Required result:** The governed documents state the retired Windows-host proof and the VirtualBox venue consistently, and no current gate or plan row requires a Windows host.

1. Run the owned selectable hermetic controls on Linux CPU, after publishing their exact inventory and selectors in the existing command machinery.
2. Verify a positive implementation path and independent negative controls for this work package.
3. Pass phase-scoped documentation, generated-source, lint/build and gate-inventory checks. Planned future owners may remain unimplemented; none of their real lane records or complete aggregate suites is a prerequisite here.

The scoped gate must be implemented in Phase 290 before it is invoked. Existing
`jitml test <stanza> --<substrate> --test-options=...` selectors remain the test
boundary; this plan does not invent an already-supported CLI flag. A scoped pass
never becomes a full-stanza pass. Every deferred assertion has an explicit later
owner in the transfer register, rather than a skip, allowlist or deleted case.

### Remaining Work

After 292.2, reissue venue-readiness and portability-boundary evidence on the current source.

## Required inherited detail

Inventory every build/cache/data/download/runtime/test producer and temporary name, declare bounded Windows roots, shorten owned layouts without breaking retained data, and provide early refusal for unsupported tool/root combinations. No Windows host-mounted path proof is required (retired 2026-11-19); the dedicated VirtualBox Linux CPU venue in AGENTS/CLAUDE is Linux validation only. Check traditional path limits and actual filesystem semantics. This is Windows path/venue acceptance, not NVIDIA work or a Windows-native numerical substrate.

## Planned path-control scope

The planned `3.2.v4.bounds.fixtures` route names the standalone command
`python3 -I test/unit/generated_path_guard_test.py` and these 25 case identities.
Its source identity includes the capture script, both path guards, test source
and actual Python interpreter; the Linux CPU run requires isolated filesystem,
Python, Git and shell execution. A local capture is diagnostic only: 292.2 must
independently admit its exact command, source and execution evidence. The
third-party overflow and clean checkout obligations remain
separate and unproven; the Windows host proof is retired.

- `test_checkout_guard_detects_ascii_directory_case_collisions`
- `test_checkout_guard_detects_portability_names`
- `test_checkout_guard_detects_unicode_case_collisions`
- `test_checkout_guard_detects_unicode_directory_case_collisions`
- `test_checkout_guard_fails_closed_without_unicode_checker`
- `test_checkout_guard_refuses_git_enumeration_failures`
- `test_component_budget_counts_utf16_units`
- `test_device_stems_with_spaces_before_extensions_are_rejected`
- `test_empty_tree_is_not_a_passing_observation`
- `test_file_suffix_reserve_checks_path_and_component_boundaries`
- `test_includes_ignored_and_nested_outputs`
- `test_path_budget_includes_root_surrogate_pair_and_nul`
- `test_planned_path_does_not_hide_existing_bad_output`
- `test_planned_path_preflights_empty_tree_at_exact_boundary`
- `test_planned_paths_check_existing_entries_and_allow_exact_reuse`
- `test_planned_paths_detect_case_collisions_and_file_directory_conflicts`
- `test_planned_paths_reject_unsafe_components_and_reserve_overflow`
- `test_rejects_case_collisions_and_invalid_names`
- `test_rejects_console_devices_and_leading_spaces`
- `test_rejects_missing_inspection_root`
- `test_rejects_negative_suffix_reserve`
- `test_rejects_relative_and_overlong_roots`
- `test_rejects_special_files`
- `test_rejects_superscript_device_names_with_extensions`
- `test_rejects_symlinks_instead_of_skipping_them`

## Platform and mechanical migration boundary

This phase owns CPU-exposed outputs and the advisory path boundary. Actual CUDA compiler/device outputs and Metal/native bridge outputs
are engineered and observed in 318/319 on their own hosts; they do not gate 292.
292.2 owns the guard and early-refusal controls and the optional 516-path
criterion-data layout migration, reader compatibility, deliberate data/identity
retention and Docker inclusion.
301 owns prospective acceptance policy/review method, not a future repair needed
to pass 292. Preserve both logical keys and retained bytes or implement a verified
migration before any old name is retired. The migration is optional follow-up:
path-length findings are advisory (2026-11-19) and no human index operation
gates this phase.

Use existing explicit operator resource limits for bounded probes. The unified target admission implementation in 295 is not a prerequisite
for this phase; missing current CPU/RAM/storage reserves refuse the probe.
