# Phase 303: Supervised readiness

**Status**: Authoritative source
**Supersedes**: Current execution ownership for the mapped obligations; historical evidence remains scoped to its original source.
**Referenced by**: [ordered execution plan](ordered-execution-plan.md), [transfer register](ordered-plan-transfers.md), [README](README.md)
**Generated sections**: none

> **Purpose**: Engineering implementation for supervised readiness in the current numerical sequence.

## Phase State

**Current execution: Blocked.** Refresh the working-set and affected-row records on the final source, through the admitted launch path.
Numerical revalidation follows [Phase 295](phase-295-host-resource-admission.md).

**Retained validation on the previous policy**: Phases 290–302 passed their owned controls, typed status, full quality and final documentation on `2d24fcd3…` (661 source files; 7,500 observed cases across ten stanzas). Sprint 303.1 passed ten working-set controls, all seven fresh measurement reports and 104 shared-path regressions; held-out growth was 394,384,936 bytes against the unchanged 402,653,184-byte ceiling. Sprint 303.2 passed 114 unit controls in 1.24 seconds, five Tiny ImageNet ordering controls in 0.53 seconds, and both complete real affected-row integration cases in 28,766.00 seconds. Tiny ImageNet passed in 18,908.02 seconds and CIFAR-100 in 9,857.98 seconds. All ten prescribed outcomes, physical device artifacts, exact served-index-zero Store/qualification replay and detached-byte rejection were checked by the production integration tests and retained under ignored `.build/`. Current-source selection and artifact hashes were independently audited. Cleanup and explicit VM stop passed. Fresh typed status derives both sprints Done and frontier 304.1. Full quality passed on unchanged executable source. Final scoped documentation passed; Phase 303 is closed on this source. This is affected-row engineering readiness, not sealed campaign or full substrate qualification. The failed local image-pin preflight remains retained separately; it ran no training.

**Retained validation**: On `01056c9e…`, All owned selections passed and their exact source-bound records are retained. The actual inventory contains 7,463 cases across ten stanzas. Fresh typed status derives this phase Done and the frontier at 305.1. Full quality passed on this unchanged executable source. Final documentation passed; this phase is closed on this source. Earlier evidence retains its original source scope.

**Retained historical validation**: On `bac99960…`, all eight 303.1 controls passed in 62.08 seconds and all 104 affected served-metric/compact-qualification regressions passed in 9.03 seconds. The two literal scoped records and seven measurement reports retain that source. Held-out sampled growth was 346,956,136 bytes against the unchanged 402,653,184-byte ceiling. Source-58 failures retain both fixture backend-witness mismatches and the held-out sampled-growth breach; source-46 diagnostics retain their corrected fixture identity and detached vector capacity. Those measurements establish neither current-source acceptance nor literal training, data provenance or scientific qualification.

**Validation hardware**: linux-cpu.
**Change boundary**: Engineering implementation.
**Inherited obligations**: [245.2](phase-245-convergence-and-evidence.md), [278.1](phase-278-external-bars-no-self-referential-gate-lint-and-exact-served.md).

The [execution contract](ordered-execution-plan.md#validation-contract) and
[transfer register](ordered-plan-transfers.md) define this phase's complete scope.
It closes before Phase 304 begins. Historical source receipts do not close it.

## Documentation Requirements

These are planned acceptance obligations; this planning edit does not mark any
documentation or implementation requirement complete.

**Engineering docs to create/update:**

- [training_metrics_and_splits.md](../documents/engineering/training_metrics_and_splits.md) — document supervised readiness, split discipline and affected-pass invalidation.
- [numerical_core.md](../documents/engineering/numerical_core.md) — align literal graph/operator and device-training readiness boundaries.

**Product docs to create/update:**

- None.

**Cross-references to add:**

- Reconcile this phase in the [ordered execution index](ordered-execution-plan.md) and [obligation transfer register](ordered-plan-transfers.md).
- Add or verify the relevant current-owner link from [training_metrics_and_splits.md](../documents/engineering/training_metrics_and_splits.md); retain historical source/evidence links with their original scope.

## Sprint sizing

Every sprint targets **2–4 engineer-days**, with compute time recorded separately.
A sprint has one reviewable boundary and its own passing positive and negative
controls. If discovery makes it more than twice the peer median, split its
remaining scope prospectively before execution; never lower scientific budgets,
seed counts, assertions or acceptance bars to meet an effort estimate.


## Sprint 303.1: Working-set and allocation controls

**Status**: Blocked
**Implementation**: `src/JitML/SL/Architecture.hs`, `src/JitML/Product/ServedMetric.hs`, `src/JitML/Product/SupervisedQualification.hs`, `test/unit/SupervisedMemoryControls.hs`, `test/unit/SupervisedQualification.hs`, `src/JitML/Product/StatusLoader.hs`, `src/JitML/Product/ValidationRecord.hs`, and the existing scoped inventory/record machinery.
**Docs to update**: `phase-303-supervised-readiness.md`, `ordered-execution-plan.md`, `ordered-plan-transfers.md`, and the governed owners listed in this phase's Documentation Requirements.
**Blocked by**: Sprint `302.4`.
**Effort**: 2–4 engineer-days; one bounded acceptance unit.
**Validation hardware**: linux-cpu.

### Objective

Implement and verify working-set and allocation controls, preserving all earlier completed contracts.

### Deliverables

- Own the `working-set and allocation controls` work package from the transferred contracts; preserve the exact requirements and failure history linked above.
- Implement this package and its independently enumerated selectable controls, including a real positive path and rejection of missing, malformed or misleading inputs.
- Update the maintained source, generated references and documentation together. Use independent fixture credentials and bounded runtime probes where applicable; preserve all original cases in the gate inventory.

### Validation

1. Run the owned selectable hermetic controls and bounded real runtime observations on the declared hardware, after publishing their exact inventory and selectors in the existing command machinery.
2. Verify a positive implementation path and independent negative controls for this work package; a fixture cannot satisfy a real-hardware or scientific assertion.
3. Pass phase-scoped documentation, generated-source, lint/build and gate-inventory checks. Planned future owners may remain unimplemented; none of their real lane records or complete aggregate suites is a prerequisite here.

The scoped gate must be implemented in Phase 290 before it is invoked. Existing
`jitml test <stanza> --<substrate> --test-options=...` selectors remain the test
boundary; this plan does not invent an already-supported CLI flag. A scoped pass
never becomes a full-stanza pass. Every deferred assertion has an explicit later
owner in the transfer register, rather than a skip, allowlist or deleted case.

### Remaining Work

Repeat the scoped working-set controls, seven measured reports and affected shared-path regressions under the candidate policy.

## Sprint 303.2: Targeted learning correction and affected-pass checks

**Status**: Blocked
**Implementation**: `src/JitML/SL/TrainingExecution.hs`, `src/JitML/Product/SupervisedQualification.hs`, `src/JitML/Product/SupervisedCohortPlan.hs`, with this sprint's selectable controls in `test/`; changes stay within its declared work package.
**Docs to update**: `phase-303-supervised-readiness.md`, `ordered-execution-plan.md`, `ordered-plan-transfers.md`, and the governed owners listed in this phase's Documentation Requirements.
**Blocked by**: Sprint `303.1`.
**Effort**: 2–4 engineer-days; one bounded acceptance unit.
**Validation hardware**: linux-cpu.

### Objective

Implement and verify targeted learning correction and affected-pass checks, preserving all earlier completed contracts.

### Deliverables

- Own the `targeted learning correction and affected-pass checks` work package from the transferred contracts; preserve the exact requirements and failure history linked above.
- Implement this package and its independently enumerated selectable controls, including a real positive path and rejection of missing, malformed or misleading inputs.
- Update the maintained source, generated references and documentation together. Use independent fixture credentials and bounded runtime probes where applicable; preserve all original cases in the gate inventory.

### Validation

1. Run the owned selectable hermetic controls and bounded real runtime observations on the declared hardware, after publishing their exact inventory and selectors in the existing command machinery.
2. Verify a positive implementation path and independent negative controls for this work package; a fixture cannot satisfy a real-hardware or scientific assertion.
3. Pass phase-scoped documentation, generated-source, lint/build and gate-inventory checks. Planned future owners may remain unimplemented; none of their real lane records or complete aggregate suites is a prerequisite here.

The scoped gate must be implemented in Phase 290 before it is invoked. Existing
`jitml test <stanza> --<substrate> --test-options=...` selectors remain the test
boundary; this plan does not invent an already-supported CLI flag. A scoped pass
never becomes a full-stanza pass. Every deferred assertion has an explicit later
owner in the transfer register, rather than a skip, allowlist or deleted case.

### Remaining Work

Run the exact unit and ordering controls, both Tiny ImageNet and CIFAR-100 cohorts, all five prescribed outcomes per row and physical Store/serving replay on the final stamp.

## Required inherited detail

Measure working-set and allocation growth before scaling; preserve current SL fixes as source-bound hypotheses until independently demonstrated. Keep all eleven supervised rows and affected shared-path regressions.
