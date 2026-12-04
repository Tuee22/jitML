# Phase 304: RL readiness

**Status**: Authoritative source
**Supersedes**: Current execution ownership for the mapped obligations; historical evidence remains scoped to its original source.
**Referenced by**: [ordered execution plan](ordered-execution-plan.md), [transfer register](ordered-plan-transfers.md), [README](README.md)
**Generated sections**: none

> **Purpose**: Engineering implementation for rl readiness in the current numerical sequence.

## Phase State

**Sprints 304.1–304.3 derive Done on `3d37d504…` for their owned hermetic controls; the real-row learning refusals and the TRPO key-door-grid deadline outcome remain documented and open.** This planning refactor supplies
no software, hardware, scientific or qualification pass.

**Current engineering progress (frozen and validated on `3d37d504…`).**

- *304.1 on-policy*: `PPO/mountain-car` and `RecurrentPPO/mountain-car` publish after
  one pre-registered repair: 25% of exploring-start training resets begin at the
  graded standard start (`VecEnv.resetState`), because the policy otherwise trades
  the single graded start away (best greedy evaluation early, degraded final).
  Falsified single-change hypotheses, retained as outcomes and not retried: count-bonus
  fade (mountain-car) and entropy-coefficient fade (key-door-grid). Remaining refusals
  are documented learning outcomes: `MaskablePPO/mountain-car` (median -159 vs floor
  -155), `A2C/lunar-lander`, and the PPO/A2C/MaskablePPO/RecurrentPPO key-door-grid
  rows. Per-iteration curves for the key-door-grid rows show no convergence trend
  except PPO (still rising); no budget was raised.
- *304.2 off-policy*: SAC, CrossQ and TQC now use a real squashed-Gaussian policy with
  a learned state-independent log-std, reparameterised entropy-regularised actor loss
  and automatic temperature tuning (checkpoint schema gains the `logStd` field; the
  hand-written pendulum warm start and its near-zero actor learning rate are removed;
  the `SAC/pendulum` 2,000-step special case is removed). `SAC/pendulum`,
  `SAC/lunar-lander`, `CrossQ/lunar-lander` and `TQC/lunar-lander` publish. Still
  refused: `DQN/key-door-grid` (collapse after exploration floor; an
  exploration-decay-over-half-budget hypothesis was falsified, median unchanged) and
  `QR-DQN/mountain-car` (median -156 vs floor -155).
- *304.3 TRPO*: hermetic stage-observation controls pass. A TRPO update can be observed
  stage by stage (`observeTrpoUpdate`: policy gradient, natural step, line search, critic)
  with results bit-identical to the unobserved update, and the native child execution
  report records monotonic per-stage times that the refusal message renders. Numerical
  work, budgets, seeds and floors are unchanged. The real bounded `TRPO/key-door-grid`
  row on this source reached its 6 h finite deadline (21,636 s, killed at the guard,
  no learning result): an operational outcome, not a quality result, and retained as such.
  The earlier source's run finished in 12,232 s (PPO on the same row: about 2,240 s) with
  89 MB peak residency and a learning refusal at `NativeExecutionProduce`. The stage
  breakdown of the timing difference was not obtained because the row did not finish; the
  TRPO timeout stays open in the cleanup ledger.

**Validation hardware**: linux-cpu.
**Change boundary**: Engineering implementation.
**Inherited obligations**: [249.2](phase-249-per-row-convergence-and-evidence.md), [278.1](phase-278-external-bars-no-self-referential-gate-lint-and-exact-served.md).

The [execution contract](ordered-execution-plan.md#validation-contract) and
[transfer register](ordered-plan-transfers.md) define this phase's complete scope.
It closes before Phase 305 begins. Historical source receipts do not close it.

## Documentation Requirements

These are planned acceptance obligations; this planning edit does not mark any
documentation or implementation requirement complete.

**Engineering docs to create/update:**

- [training_workloads.md](../documents/engineering/training_workloads.md) — document RL readiness repairs and fixed recipe/seed work.
- [training_metrics_and_splits.md](../documents/engineering/training_metrics_and_splits.md) — align RL evaluation, reset semantics and independent learning evidence.
- [determinism_contract.md](../documents/engineering/determinism_contract.md) — describe affected stochastic and selected-device reproducibility scope.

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


## Sprint 304.1: On-policy failure cohort

**Status**: Done
**Implementation**: Planned targets: `src/JitML/RL/TrainerExecution.hs`, `src/JitML/Product/NativeRlCohortPlan.hs`, `src/JitML/Product/NativeRlProducer.hs`, with this sprint's selectable controls in `test/`; changes stay within its declared work package.
**Docs to update**: `phase-304-rl-readiness.md`, `ordered-execution-plan.md`, `ordered-plan-transfers.md`, and the governed owners listed in this phase's Documentation Requirements.
**Blocked by**: Sprint `303.2`.
**Effort**: 2–4 engineer-days; one bounded acceptance unit.
**Validation hardware**: linux-cpu.

### Objective

Implement and verify on-policy failure cohort, preserving all earlier completed contracts.

### Deliverables

- Own the `on-policy failure cohort` work package from the transferred contracts; preserve the exact requirements and failure history linked above.
- Preserve the 278.1 TRPO Fisher scaling, selected-device evaluation,
  termination/truncation bootstrap and on-policy potential-shaping recipes and
  their independent failure controls. Real accelerator execution remains with
  its later lane owner.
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

None. Owned controls (the hermetic on-policy failure-cohort controls (reset-share, whole-five median refusal, inclusive floor boundary and unchanged retained bars)) and typed status passed on `3d37d504…`; the real-row learning refusals listed in the cleanup ledger remain documented outcomes, not closed by these hermetic controls.

## Sprint 304.2: Off-policy failure cohort

**Status**: Done
**Implementation**: Planned targets: `src/JitML/RL/TrainerExecution.hs`, `src/JitML/Product/NativeRlCohortPlan.hs`, `src/JitML/Product/NativeRlProducer.hs`, with this sprint's selectable controls in `test/`; changes stay within its declared work package.
**Docs to update**: `phase-304-rl-readiness.md`, `ordered-execution-plan.md`, `ordered-plan-transfers.md`, and the governed owners listed in this phase's Documentation Requirements.
**Blocked by**: Sprint `304.1`.
**Effort**: 2–4 engineer-days; one bounded acceptance unit.
**Validation hardware**: linux-cpu.

### Objective

Implement and verify off-policy failure cohort, preserving all earlier completed contracts.

### Deliverables

- Own the `off-policy failure cohort` work package from the transferred contracts; preserve the exact requirements and failure history linked above.
- Preserve DQN and QR-DQN termination-aware potential shaping without changing
  raw evaluation rewards or qualification criteria.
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

None. Owned controls (the hermetic entropy-regularised SAC-family actor controls) and typed status passed on `3d37d504…`; the real-row learning refusals listed in the cleanup ledger remain documented outcomes, not closed by these hermetic controls.

## Sprint 304.3: Trpo finite deadline and memory acceptance

**Status**: Done
**Implementation**: Planned targets: `src/JitML/RL/TrainerExecution.hs`, `src/JitML/Product/NativeRlCohortPlan.hs`, `src/JitML/Product/NativeRlProducer.hs`, with this sprint's selectable controls in `test/`; changes stay within its declared work package.
**Docs to update**: `phase-304-rl-readiness.md`, `ordered-execution-plan.md`, `ordered-plan-transfers.md`, and the governed owners listed in this phase's Documentation Requirements.
**Blocked by**: Sprint `304.2`.
**Effort**: 2–4 engineer-days; one bounded acceptance unit.
**Validation hardware**: linux-cpu.

### Objective

Implement and verify TRPO finite deadline and memory acceptance, preserving all earlier completed contracts.

### Deliverables

- Own the `TRPO finite deadline and memory acceptance` work package from the transferred contracts; preserve the exact requirements and failure history linked above.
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

None. Owned controls (hermetic TRPO stage observation and native stage durations) and typed status passed on `3d37d504…`. The real bounded `TRPO/key-door-grid` row reached its 6 h finite deadline on this source; that operational outcome remains documented and open in the cleanup ledger and is not closed by these controls.

## Required inherited detail

Retain the twelve named PPO/A2C/MaskablePPO/RecurrentPPO/QR-DQN/DQN/CrossQ learning refusals, SAC allocation behavior, and TRPO key-door-grid timeout. Investigate environment/action/termination semantics and algorithm updates separately; no floor fitting or hidden budget increase. All 39 RL rows retain readiness and cohort ownership.

## Cleanup ledger acceptance

304.2 removes cohort-free completion authority from generic/non-ProductRow RL results: preserve structural DTOs where needed, but require exact cohort identity before scientific completion or inference authority. Test wrong/missing cohort refusal.
