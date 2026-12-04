# Phase 335: Pre-bootstrap report and handoff preparation

**Status**: Authoritative source
**Supersedes**: Current execution ownership for the mapped obligations; historical evidence remains scoped to its original source.
**Referenced by**: [ordered execution plan](ordered-execution-plan.md), [transfer register](ordered-plan-transfers.md), [README](README.md)
**Generated sections**: none

> **Purpose**: Frozen-candidate report and handoff preparation before the remaining full hardware tests.

## Phase State

**Blocked; implementation and validation are open.** This planning refactor supplies
no software, hardware, scientific or qualification pass.

**Validation hardware**: linux-cpu.
**Change boundary**: Frozen-candidate acceptance.
**Inherited obligations**: [275.2](phase-275-no-caveat-closure-guard.md), [286.2](phase-286-evidence-derived-closure-guard.md), [289.1](phase-289-evidence-typed-report-measurements.md), [289.2](phase-289-evidence-typed-report-measurements.md).

The [execution contract](ordered-execution-plan.md#validation-contract) and
[transfer register](ordered-plan-transfers.md) define this phase's complete scope.
Its prepared output is an input to the later complete hardware tests and final closure; historical receipts do not close it.

## Documentation Requirements

These are planned acceptance obligations; this planning edit does not mark any
documentation or implementation requirement complete.

**Engineering docs to create/update:**

- [product_completion_contract.md](../documents/engineering/product_completion_contract.md) — review final no-caveat handoff and retained evidence duties.
- [cli_command_surface.md](../documents/engineering/cli_command_surface.md) — review the frozen report command/output contract and generated reference.

Review these contracts against the already frozen implementation. Record actual
results and limitations in this phase; a needed source/schema/recipe or contract
change reopens its earliest engineering owner and creates a new epoch.

**Product docs to create/update:**

- [Root README](../README.md) — link the final admitted report and the authoritative plan handoff without duplicating its status ledger.

**Cross-references to add:**

- Reconcile this phase in the [ordered execution index](ordered-execution-plan.md) and [obligation transfer register](ordered-plan-transfers.md).
- Add or verify the relevant current-owner link from [product_completion_contract.md](../documents/engineering/product_completion_contract.md); retain historical source/evidence links with their original scope.

## Sprint sizing

Every sprint targets **2–4 engineer-days**, with compute time recorded separately.
A sprint has one reviewable boundary and its own passing positive and negative
controls. If discovery makes it more than twice the peer median, split its
remaining scope prospectively before execution; never lower scientific budgets,
seed counts, assertions or acceptance bars to meet an effort estimate.


## Sprint 335.1: Prepare evidence-typed report and retained-data handoff

**Status**: Blocked
**Implementation**: Execute the already-implemented production paths in `src/JitML/Test/Report.hs`, `src/JitML/Product/Completion.hs`, `src/JitML/Product/StatusEvidence.hs`; retain evidence without executable-source, schema, recipe or criterion changes.
**Docs to update**: Evidence/status updates to `phase-335-final-report-handoff.md` and `ordered-execution-plan.md`; review the listed governed contracts without changing the frozen acceptance rules.
**Blocked by**: Sprint `334.1`.
**Effort**: 2–4 engineer-days; one bounded acceptance unit.
**Validation hardware**: linux-cpu.

### Objective

Prepare and validate the evidence-typed report and retained-data handoff from the completed inputs, explicitly leaving the later full hardware tests and final closure pending.

### Deliverables

- Validate the prepared report, audit/status evidence, credential/data retention and restoration/readback. Preserve the unstarted final closing-receipt obligation for Sprint 338.1.
- Boundary: Prepared typed report and retained-data handoff; final independent closure follows both complete hardware tests.
- Consume the Phase 320 frozen candidate through existing production APIs; preserve source, schema, recipes, criteria, seed order, served index and execution policy.
- Retain actual observations, terminal outcomes, source/device bindings and preservation seals. Any discovered implementation defect reopens its earliest engineering owner and invalidates affected downstream evidence.

### Validation

**Required result:** The prepared output and handoff validate while the later hardware tests and final closure remain open; missing output, stale source or incomplete handoff refuses this scope.

1. Validate the exact real inputs produced by earlier phases through the pre-freeze production implementation, including refusal controls for absent, stale, foreign, reordered, duplicated and tampered evidence.
2. Retain complete scoped transcripts and preservation receipts. CPU aggregation consumes hardware records and starts no accelerator or replacement training.
3. A scientific refusal or missing measurement blocks this sprint. A code/schema correction starts a new epoch through explicit reopening; it is not hidden in an acceptance phase.

The scoped gate must be implemented in Phase 290 before it is invoked. Existing
`jitml test <stanza> --<substrate> --test-options=...` selectors remain the test
boundary; this plan does not invent an already-supported CLI flag. A scoped pass
never becomes a full-stanza pass. Every deferred assertion has an explicit later
owner in the transfer register, rather than a skip, allowlist or deleted case.

### Remaining Work

Reissue this sprint's owned source-bound controls and records on `66e6032c…` in numerical order. Earlier records retain their exact source scope. Complete the required quality and documentation checks before closure.

## Required inherited detail

Deliver the typed complete report, retained-data/credential ownership, restoration/readback, finite retention release and operator handoff. Repository source is unchanged from the shared epoch; human performs any staging/commit/push.

## Final completion without self-reference

The earlier plan claimed this sprint could issue the final decision without
later phases. The complete CUDA and Apple bootstrap commands were subsequently
found to consume the later joined evidence. Their real unfiltered executions now
belong to 336.1 and 337.1, and the final independent receipt and decision are
explicitly transferred to 338.1. This unstarted sprint retains report and
handoff preparation; it cannot assert final closure while those scopes are open.
The transfer preserves the original requirement and invalidates any proposed
final decision that omits either command. No prior completed gate is enlarged.
