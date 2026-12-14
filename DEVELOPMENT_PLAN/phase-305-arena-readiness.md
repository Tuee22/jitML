# Phase 305: Arena readiness

**Status**: Authoritative source
**Supersedes**: Current execution ownership for the mapped obligations; historical evidence remains scoped to its original source.
**Referenced by**: [ordered execution plan](ordered-execution-plan.md), [transfer register](ordered-plan-transfers.md), [README](README.md)
**Generated sections**: none

> **Purpose**: Engineering implementation for arena readiness in the current numerical sequence.

## Phase State

**Blocked by Phase 304.** The scoped Linux CPU controls passed in the
retained `c8853c51…` records (five Connect4 and four Hex cases). Real learned/served evidence,
identical-seed replay and the unfiltered RL canonical CPU transcript still
belong to this phase.

**Retained production probe observations.**

- *Connect4*: the bounded production row refuses (`fewer than three joint learning
  successes`; served index 0 does not strictly exceed its initial observation) after
  about 167 s. Exact win/draw/loss counts of the nine addressed cases show every seed's
  untrained initial network already scoring 9/0/0 against the fixed uniform opponent
  (the neutral search reference also scores 9/0/0, the uniform reference 5/0/4), so the
  strict-initial-gain criterion cannot be met by any trained result under this
  measurement.
- *Hex*: the row refuses with the same joint-learning finding; initial/final counts are
  not saturated but noisy (for example 6/0/3 to 7/0/2, 8/0/1 to 6/0/3) and only one seed
  improves to the required 9/0/0, so learning is insufficient at the fixed budget.
- *Delivered in 305.1/305.2 (hermetic, no pinned contract changed)*: refusal diagnostics now carry the exact win/draw/loss counts of the nine addressed cases (`renderNativeArenaCohortObservations`), and a refused cohort whose seeds' untrained initial observation already attains the structural maximum is labelled *measurement saturation* (distinct from insufficient learning) by `nativeArenaSaturatedInitialFinding`. The label never creates or changes a decision, opponent, seed, budget or bar. The selectable hermetic receipts retain their original scope.
- *Othello* publishes on the same measurement, which shows the criterion is attainable
  when the initial observation is not saturated.

**Validation hardware**: linux-cpu.
**Change boundary**: Engineering implementation.
**Inherited obligations**: [254.2](phase-254-arena-convergence-evidence.md), [278.1](phase-278-external-bars-no-self-referential-gate-lint-and-exact-served.md).

The [execution contract](ordered-execution-plan.md#validation-contract) and
[transfer register](ordered-plan-transfers.md) define this phase's complete scope.
It closes before Phase 306 begins. Historical source receipts do not close it.

## Documentation Requirements

These are planned acceptance obligations; this planning edit does not mark any
documentation or implementation requirement complete.

**Engineering docs to create/update:**

- [training_workloads.md](../documents/engineering/training_workloads.md) — document bounded self-play, arena evaluation and candidate promotion.
- [training_metrics_and_splits.md](../documents/engineering/training_metrics_and_splits.md) — align authentic initial/final arena measurements and criterion policy.

**Product docs to create/update:**

- None.

**Cross-references to add:**

- Reconcile this phase in the [ordered execution index](ordered-execution-plan.md) and [obligation transfer register](ordered-plan-transfers.md).
- Add or verify the relevant current-owner link from [training_workloads.md](../documents/engineering/training_workloads.md); retain historical source/evidence links with their original scope.

## Sprint sizing

Every sprint targets **2–4 engineer-days**, with compute time recorded separately.
A sprint has one reviewable boundary and its own passing positive and negative
controls. If discovery makes it more than twice the peer median, split its
remaining scope prospectively before execution; never lower scientific budgets,
seed counts, assertions or acceptance bars to meet an effort estimate.


## Sprint 305.1: Connect4 authentic learning controls

**Status**: Blocked
**Implementation**: Planned targets: `src/JitML/RL/AlphaZero.hs`, `src/JitML/Product/NativeArenaLearningPolicy.hs`, `src/JitML/RL/AlphaZero/NativeArenaEvaluation.hs`, with this sprint's selectable controls in `test/`; changes stay within its declared work package.
**Docs to update**: `phase-305-arena-readiness.md`, `ordered-execution-plan.md`, `ordered-plan-transfers.md`, and the governed owners listed in this phase's Documentation Requirements.
**Blocked by**: Sprint `304.3`.
**Effort**: 2–4 engineer-days; one bounded acceptance unit.
**Validation hardware**: linux-cpu.

### Objective

Implement and verify Connect4 authentic learning controls, preserving all earlier completed contracts.

### Deliverables

- Own the `Connect4 authentic learning controls` work package from the transferred contracts; preserve the exact requirements and failure history linked above.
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

Resolve the structurally saturated Connect4 measurement through a
prospectively reviewed protocol. Run the prescribed Linux CPU whole cohort,
verify the learned result against the served artifact, obtain identical-seed
replay evidence, and revalidate affected arena paths and scoped controls.

## Sprint 305.2: Hex authentic learning controls

**Status**: Blocked
**Implementation**: Planned targets: `src/JitML/RL/AlphaZero.hs`, `src/JitML/Product/NativeArenaLearningPolicy.hs`, `src/JitML/RL/AlphaZero/NativeArenaEvaluation.hs`, with this sprint's selectable controls in `test/`; changes stay within its declared work package.
**Docs to update**: `phase-305-arena-readiness.md`, `ordered-execution-plan.md`, `ordered-plan-transfers.md`, and the governed owners listed in this phase's Documentation Requirements.
**Blocked by**: Sprint `305.1`.
**Effort**: 2–4 engineer-days; one bounded acceptance unit.
**Validation hardware**: linux-cpu.

### Objective

Implement and verify Hex authentic learning controls, preserving all earlier completed contracts.

### Deliverables

- Own the `Hex authentic learning controls` work package from the transferred contracts; preserve the exact requirements and failure history linked above. After individual arena readiness, run the full unfiltered CPU RL canonical stanza with its actual selected-device runtime, local inputs and explicitly admitted ALE/ROM environment; retain the complete transcript. The data-dependent full model-convergence stanza remains owned by 329.1.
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

Repair the Hex learning refusal and verify the prescribed Linux CPU whole
cohort, served artifact and identical-seed replay. Then run and retain the
unfiltered `jitml test jitml-rl-canonicals --linux-cpu` result with the actual
CPU device, local inputs and admitted ALE/ROM policy. Complete the scoped
quality and documentation gates.

## Required inherited detail

Retain authentic Connect4 and Hex learning/arena failures and real opponent/game transcripts; scripted wins and unchanged weights must fail.
