# Phase 299: Durable diagnostic supervisor

**Status**: Authoritative source
**Supersedes**: Current execution ownership for the mapped obligations; historical evidence remains scoped to its original source.
**Referenced by**: [ordered execution plan](ordered-execution-plan.md), [transfer register](ordered-plan-transfers.md), [README](README.md)
**Generated sections**: none

> **Purpose**: Engineering implementation for durable diagnostic supervisor in the current numerical sequence.

## Phase State

**Current execution: Blocked.** Preserve the primary failed sample and stop result when supervision crosses the host grant. An observer reconnect cannot extend the deadline or admit a second family.
Numerical revalidation follows [Phase 295](phase-295-host-resource-admission.md).

**Retained validation on the previous policy**: On `2d24fcd3…`, All owned selections passed and their exact source-bound records are retained. The actual inventory contains 7,500 cases across ten stanzas. Fresh typed status derives this phase Done and the frontier at 300.1. Full quality passed on this unchanged executable source. Final documentation passed; this phase is closed on this source. Earlier evidence retains its original source scope.

**Retained validation**: On `01056c9e…`, All owned selections passed and their exact source-bound records are retained. The actual inventory contains 7,463 cases across ten stanzas. Fresh typed status derives this phase Done and the frontier at 305.1. Full quality passed on this unchanged executable source. Final documentation passed; this phase is closed on this source. Earlier evidence retains its original source scope.

**Retained `be5d2eac…` validation**: On `be5d2eac…`, All three diagnostic-supervisor selections passed with their exact source-bound records. The actual inventory contains 7,433 cases across ten stanzas. The typed report derives this phase Done and the frontier at 305.1. Full quality passed on this unchanged source. Final documentation validation passed; this phase is closed on this source. Earlier evidence retains its original source scope.

**Historical validation**: On `bac99960…`, two manifest and handoff controls, two observer controls, and six real watchdog safety and preservation controls passed in sprint order. The actual inventory contains 7,418 cases across ten stanzas. Literal generated files remain in the validation home with exact source/selection bindings. The typed report derives this phase Done; the next frontier is 300.1. The full quality gate passed on this unchanged source. Final phase documentation alignment passed. Earlier results retain their exact original scope.

**Historical validation: owned controls passed on the previous source.** On source `bbff9692…`,
two manifest and handoff controls, two observer controls, and six real watchdog safety and preservation controls passed in sprint order; the actual inventory contains 7,416 cases
across 10 stanzas. Generated records are retained in the
validation home. The typed projection derives this phase Done. The full container
quality gate passed on the same source; documentation alignment is checked before
execution proceeds to 300.

**Current-source controls.** On `bac99960…`, all two manifest/handoff,
two observer and six safety/preservation controls passed in sprint order.
Their six literal source-bound and executable-bound records are retained.
The separate lifecycle producer and exact receipt digests were reverified
unchanged. Typed status and final documentation alignment remain pending;
these controls do not qualify a live daemon or scientific campaign.

### Current source repair

Review found that the safety-loss control manually retired the worker rather
than detecting the death of a separate authority process. The maintained
supervisor now starts an independent watchdog bound to an immutable manifest
and a single monotonic deadline. It checks the kernel ownership of distinct
owner and safety-reader processes, retires only the selected worker family on
loss or deadline, and retains the failed readings, actual terminal/capture and
retirement outcomes in an atomic receipt. Observer cancellation only interrupts
observation. Persistence errors remain separate from the primary stop reason.

The existing selectable controls now kill the real owner and reader separately,
check bounded worker retirement and unrelated-family survival, and reconnect
after observer loss without renewing the deadline. The same review made
manifest identities unique and length-framed, and tightened complete handoff
field validation. These executable changes produced source `8dbf2329…`.
That source passed the direct Cabal repair diagnostic, its ordered predecessor
replay and all three supported-CLI selections. Its first 4-GiB status-heap
attempt was incomplete; the 5-GiB retry passed within the same 6-GiB container
slot with healthy host reserves. The original failure and those passing records
retain their source scope, as do the earlier `7f4f632f…` records.

The retained `bbff9692…` replay passed Phases 290–298 and the three Phase 299
CLI selections in sprint order: two manifest/handoff, two observer and six
safety/preservation controls. Their six fresh source-bound and executable-bound
records are retained. The full container quality gate passed on this unchanged
source, and the 5-GiB typed status check derives all three sprints Done within
the 6-GiB container slot. Final documentation alignment precedes Phase 300.

The historical `66e6032c…` replay passed Phases 290–298 and all three Phase 299
CLI selections in numerical order: two manifest/handoff, two observer and six
safety/preservation controls. Its six fresh source-bound and executable-bound
records are retained. The 5-GiB typed status check derives all three sprints
Done within the 6-GiB container slot. Earlier records, including the failed
4-GiB attempt, retain their original source scope. Final documentation
alignment precedes Phase 300.

**Historical validation, not current-source closure.** `JitML.Sub.Supervisor` supplies
the durable diagnostic supervisor's building blocks on top of the owned-family
boundary. An attempt is bound to one immutable manifest of nine identities (data,
source, executable, image, toolchain, device, criterion, resource, seeds): a missing,
blank or unknown identity is refused, order does not matter, and any change changes the
attempt digest. The campaign lock is an atomic directory holding its owner's pid and
launch token; a second acquirer is refused, and a lock whose owner no longer carries its
token is reported stale, never silently taken over. A handoff record is written then
renamed and is authority only when complete, its digest matches, it names the expected
invocation and it carries an owner token (a guessed session has none). Supervisor and
safety-reader loss are distinct from, and outrank, observer loss. Original application
state is a per-file digest summary taken before any action, and a missing before summary
is incomplete even when an after summary exists. A supervisor is bound to the full row
deadline (a shorter maintenance watch is refused) and seeds, work, bars and the served
index must survive unchanged.

The ten planned controls run under their reserved group names with real owned children:
reconnect after launcher and tool loss keeps the child's identity and result; the lock,
finite deadline and bounded stream are owned together while an observer disconnects;
cleanup retires the child, releases the lock and reads the real VM-lifecycle receipt for
the explicit VM stop; supervisor death, a partial handoff, a wrong identity and a
duplicate owner each produce their own finite state; missing and stale readers, a silent
child, a saturated stream and TERM then KILL give exact bounded outcomes; controlled
failure preserves original state; and the safety loss retires the owned work and
retains the failed observation. Five consecutive runs passed before the three scoped
selections (`/Phase 299.1/`, `/Phase 299.2/`, `/Phase 299.3/`) wrote their records and
receipts on that historical source after its inventory capture. This does not exercise
a live daemon or qualification campaign.

**Validation hardware**: linux-cpu.
**Change boundary**: Engineering implementation.
**Inherited obligations**: [160.2](phase-160-functional-core-live-workflow-interpreter.md).

The [execution contract](ordered-execution-plan.md#validation-contract) and
[transfer register](ordered-plan-transfers.md) define this phase's complete scope.
It closes before Phase 300 begins. Historical source receipts do not close it.

## Documentation Requirements

These requirements define the phase's documentation acceptance. Current
validation and evidence are recorded in Phase State above.

**Engineering docs to create/update:**

- [validation_execution.md](../documents/engineering/validation_execution.md) — document durable owner/observer separation and recovery controls.
- [execution_resources.md](../documents/engineering/execution_resources.md) — define bounded supervision and safety-owner retirement.
- [run_contract.md](../documents/engineering/run_contract.md) — align supervisor manifest and command boundaries.

**Product docs to create/update:**

- [Root README](../README.md) — summarize only the implemented supervisor/observer operator workflow.

**Cross-references to add:**

- Reconcile this phase in the [ordered execution index](ordered-execution-plan.md) and [obligation transfer register](ordered-plan-transfers.md).
- Add or verify the relevant current-owner link from [validation_execution.md](../documents/engineering/validation_execution.md); retain historical source/evidence links with their original scope.
- Reconcile affected architecture and runtime ownership in [system-components.md](system-components.md).

## Sprint sizing

Every sprint targets **2–4 engineer-days**, with compute time recorded separately.
A sprint has one reviewable boundary and its own passing positive and negative
controls. If discovery makes it more than twice the peer median, split its
remaining scope prospectively before execution; never lower scientific budgets,
seed counts, assertions or acceptance bars to meet an effort estimate.


## Sprint 299.1: Manifest and exclusive owner

**Status**: Blocked
**Implementation**: `src/JitML/Sub/Supervisor.hs` and `test/unit/SupervisorControls.hs` implement the manifest, owner/handoff, independent watchdog, reconnect and controlled authority-loss boundary on top of `OwnedFamily`.
**Docs to update**: `phase-299-durable-diagnostic-supervisor.md`, `ordered-execution-plan.md`, `ordered-plan-transfers.md`, and the governed owners listed in this phase's Documentation Requirements.
**Blocked by**: Sprint `298.2`.
**Effort**: 2–4 engineer-days; one bounded acceptance unit.
**Validation hardware**: linux-cpu.

### Objective

Implement and verify manifest and exclusive owner, preserving all earlier completed contracts.

### Deliverables

- Persist immutable launch identity, exact executable, finite policy and exclusive owner separately from the observing terminal.
- Boundary: Durable diagnostic manifest/owner.
- Implement this package and its independently enumerated selectable controls, including a real positive path and rejection of missing, malformed or misleading inputs.
- Update the maintained source, generated references and documentation together. Use independent fixture credentials and bounded runtime probes where applicable; preserve all original cases in the gate inventory.

### Validation

**Required result:** A second/foreign owner refuses; a healthy bounded job continues under the same identity after observer disconnect.

1. Run the owned selectable hermetic controls and bounded real runtime observations on the declared hardware, after publishing their exact inventory and selectors in the existing command machinery.
2. Verify a positive implementation path and independent negative controls for this work package; a fixture cannot satisfy a real-hardware or scientific assertion.
3. Pass phase-scoped documentation, generated-source, lint/build and gate-inventory checks. Planned future owners may remain unimplemented; none of their real lane records or complete aggregate suites is a prerequisite here.

The scoped gate must be implemented in Phase 290 before it is invoked. Existing
`jitml test <stanza> --<substrate> --test-options=...` selectors remain the test
boundary; this plan does not invent an already-supported CLI flag. A scoped pass
never becomes a full-stanza pass. Every deferred assertion has an explicit later
owner in the transfer register, rather than a skip, allowlist or deleted case.

### Remaining Work

Verify that a new observer or launcher cannot obtain a second owner or a fresh budget for admitted work.

## Sprint 299.2: Observer reconnect and bounded capture

**Status**: Blocked
**Implementation**: `src/JitML/Sub/Supervisor.hs` and `test/unit/SupervisorControls.hs` implement the manifest, owner/handoff, independent watchdog, reconnect and controlled authority-loss boundary on top of `OwnedFamily`.
**Docs to update**: `phase-299-durable-diagnostic-supervisor.md`, `ordered-execution-plan.md`, `ordered-plan-transfers.md`, and the governed owners listed in this phase's Documentation Requirements.
**Blocked by**: Sprint `299.1`.
**Effort**: 2–4 engineer-days; one bounded acceptance unit.
**Validation hardware**: linux-cpu.

### Objective

Implement and verify observer reconnect and bounded capture, preserving all earlier completed contracts.

### Deliverables

- Expose supported status/observation through maintained machinery with bounded logs and unchanged manifest/deadline on reconnection.
- Boundary: Reconnect and capture.
- Implement this package and its independently enumerated selectable controls, including a real positive path and rejection of missing, malformed or misleading inputs.
- Update the maintained source, generated references and documentation together. Use independent fixture credentials and bounded runtime probes where applicable; preserve all original cases in the gate inventory.

### Validation

**Required result:** Reconnect observes actual progress/result; client growth/loss cannot silently renew deadlines or mint execution authority.

1. Run the owned selectable hermetic controls and bounded real runtime observations on the declared hardware, after publishing their exact inventory and selectors in the existing command machinery.
2. Verify a positive implementation path and independent negative controls for this work package; a fixture cannot satisfy a real-hardware or scientific assertion.
3. Pass phase-scoped documentation, generated-source, lint/build and gate-inventory checks. Planned future owners may remain unimplemented; none of their real lane records or complete aggregate suites is a prerequisite here.

The scoped gate must be implemented in Phase 290 before it is invoked. Existing
`jitml test <stanza> --<substrate> --test-options=...` selectors remain the test
boundary; this plan does not invent an already-supported CLI flag. A scoped pass
never becomes a full-stanza pass. Every deferred assertion has an explicit later
owner in the transfer register, rather than a skip, allowlist or deleted case.

### Remaining Work

Reissue bounded capture and reconnect controls with the original task-specific deadline and host grant.

## Sprint 299.3: Safety-owner death and preservation

**Status**: Blocked
**Implementation**: `src/JitML/Sub/Supervisor.hs` and `test/unit/SupervisorControls.hs` implement the manifest, owner/handoff, independent watchdog, reconnect and controlled authority-loss boundary on top of `OwnedFamily`.
**Docs to update**: `phase-299-durable-diagnostic-supervisor.md`, `ordered-execution-plan.md`, `ordered-plan-transfers.md`, and the governed owners listed in this phase's Documentation Requirements.
**Blocked by**: Sprint `299.2`.
**Effort**: 2–4 engineer-days; one bounded acceptance unit.
**Validation hardware**: linux-cpu.

### Objective

Implement and verify safety-owner death and preservation, preserving all earlier completed contracts.

### Deliverables

- Supervise safety-owner lifetime and retain terminal, cleanup and preservation receipts independent of agent/tool handles.
- Boundary: Owner loss and preserved retirement.
- Implement this package and its independently enumerated selectable controls, including a real positive path and rejection of missing, malformed or misleading inputs.
- Update the maintained source, generated references and documentation together. Use independent fixture credentials and bounded runtime probes where applicable; preserve all original cases in the gate inventory.

### Validation

**Required result:** Kill the controlled owner/safety reader and verify bounded retirement of exactly owned children, preserved failed facts and no unrelated kills.

1. Run the owned selectable hermetic controls and bounded real runtime observations on the declared hardware, after publishing their exact inventory and selectors in the existing command machinery.
2. Verify a positive implementation path and independent negative controls for this work package; a fixture cannot satisfy a real-hardware or scientific assertion.
3. Pass phase-scoped documentation, generated-source, lint/build and gate-inventory checks. Planned future owners may remain unimplemented; none of their real lane records or complete aggregate suites is a prerequisite here.

The scoped gate must be implemented in Phase 290 before it is invoked. Existing
`jitml test <stanza> --<substrate> --test-options=...` selectors remain the test
boundary; this plan does not invent an already-supported CLI flag. A scoped pass
never becomes a full-stanza pass. Every deferred assertion has an explicit later
owner in the transfer register, rather than a skip, allowlist or deleted case.

### Remaining Work

Reissue safety-owner-death controls and preserve primary failure, incomplete readers and the actual terminal result.

## Platform acceptance partition

This phase implements common/Linux CPU behavior and validates its actual Linux
runtime; it does not certify the Mac or NVIDIA host adapter. Corresponding
actual OS/device process/resource/lifecycle/producer controls remain mandatory
in 318/319 before the shared freeze. CPU hermetic checks cannot pass those
controls and those later observations cannot block this retained Linux scope.
