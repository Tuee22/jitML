# Phase 293: Owned process families

**Status**: Authoritative source
**Supersedes**: Current execution ownership for the mapped obligations; historical evidence remains scoped to its original source.
**Referenced by**: [ordered execution plan](ordered-execution-plan.md), [transfer register](ordered-plan-transfers.md), [README](README.md)
**Generated sections**: none

> **Purpose**: Engineering implementation for owned process families in the current numerical sequence.

## Phase State

**Current candidate.** The prerequisite evidence is awaiting reissue on the changed executable source. Revalidate this phase in sprint order once its predecessor closes. The host repair belongs to [Phase 295](phase-295-host-resource-admission.md).

**Retained validation**: On `2d24fcd3…`, All owned selections passed and their exact source-bound records are retained. The actual inventory contains 7,500 cases across ten stanzas. Fresh typed status derives this phase Done and the frontier at 294.1. Full quality passed on this unchanged executable source. Final documentation passed; this phase is closed on this source. Earlier evidence retains its original source scope.

**Retained validation**: On `01056c9e…`, All owned selections passed and their exact source-bound records are retained. The actual inventory contains 7,463 cases across ten stanzas. Fresh typed status derives this phase Done and the frontier at 294.1. Full quality passed on this unchanged executable source. Final documentation passed; this phase is closed on this source. Earlier evidence retains its original source scope.

**Retained `be5d2eac…` validation**: On `be5d2eac…`, Both owned process-family and retirement selections passed with their exact source-bound records. The actual inventory contains 7,433 cases across ten stanzas. The typed report derives this phase Done and the frontier at 294.1. Full quality passed on this unchanged source. Final documentation validation passed; this phase is closed on this source. Earlier evidence retains its original source scope.

**Historical validation**: On `bac99960…`, thirteen real family identity/capture controls including both live-exec regressions, eight retirement/saturation controls and ten Linux guard-reader checks passed in sprint order. The actual inventory contains 7,418 cases across ten stanzas. Literal generated files remain in the validation home with exact source/selection bindings. The typed report derives this phase Done; the next frontier is 294.1. The full quality gate passed on this unchanged source. Final phase documentation alignment passed. Earlier results retain their exact original scope.

**Reopened finding and repair diagnostic (293.1).** The `46f0f835…` record passed the former eleven family controls but omitted the live-`exec` observation window. A phase 295.1 run then rejected a freshly launched owned child as `StalePid`. The retained production-verifier probe independently reproduced 2,401 refusals in 50,000 reads of one continuously re-executing live process; follow-up reads found its exact token, and actual empty environment reads were observed while that same process remained alive. The defect belongs to 293.1. Its affected downstream 293.2, 294 and 295 ownership/admission evidence requires revalidation on the repair candidate; older records retain their original source and outcome. The repair retries only an empty environment read, at most ten reads with nine one-millisecond waits, and still requires the exact token. Two registered controls add 5,000 live-`exec` verifications and bounded refusal of a genuinely empty live environment. On `0a4acd23…`, formatting, targeted lint and the warning-clean CLI/library/unit rebuild passed. The new live-exec regression failed against the retained old library, then all thirteen 293.1 controls passed on the repair (1.02 seconds); the same 50,000-read live-exec probe reported zero refusals. These are diagnostic repair results. Coherent source/inventory gates, source-bound acceptance, quality and documentation validation remain pending.

**Historical validation: owned controls passed on the previous source.** On source `bbff9692…`,
eleven real process-family identity and capture controls, eight real retirement and saturation controls, and ten Linux guard-reader checks passed in sprint order; the actual inventory contains 7,416 cases
across 10 stanzas. Generated records are retained in the
validation home. The typed projection derives this phase Done. The full container
quality gate passed on the same source; documentation alignment is checked before
execution proceeds to 294.

**Previous validation: owned controls passed.** On source `f7ef8b89…`,
the eleven family identity/capture controls and eight cancellation/saturation controls passed in sprint order and their generated records are retained.
The typed projection derives every sprint in this phase Done. The full container
quality gate passed on the same unchanged executable source; documentation alignment passed before execution proceeded to 294.

**Historical implementation and validation (original Linux CPU source only).** `JitML.Sub.OwnedFamily` gives a
launched child its own session and process group, which is the only set the owner
signals. The child records its own pid before it `exec`s the target, so identity is
known even for a child that exits immediately; ownership is the private launch token,
injected into the child's environment at launch and read back from
`/proc/<pid>/environ`, so a bare, stale or reused PID is refused. The kernel start time
is recorded for diagnostics only: in the VM it was observed to be quantized and
unstable (the same pid reported two different values milliseconds apart, a roughly 1%
false refusal), so it is not an identity proof.
Output goes to bounded capture files through separate reader threads with their own
terminal state (complete, truncated, disk exhausted, or the reader's own failure),
which never masks the child's exit status. Retirement sends TERM to the group, waits
a bounded grace, escalates to KILL, and reports what remained; unrelated processes
are never in the group. The terminal identity and result are persisted atomically so
a reconnecting observer sees the same record.

The nineteen planned controls are implemented under their reserved group and case
names and run against real children (floods of 3 MB on both streams, a TERM-ignoring
child, a backgrounded descendant, an unrelated process, an observer that
disconnects, and reader, output and disk exhaustion). Two defects the controls found
while they were written were fixed: `getPid` races a fast-exiting child (the child now
reports its own pid), and the result watcher could write after the capture
directory was removed (persistence is best effort and waits are joined). Five
consecutive runs passed, then the two scoped selections (`/Phase 293.1/`, eleven
cases; `/Phase 293.2/`, eight cases) wrote their records and receipts on the current
source after a fresh inventory capture. This does not claim cluster-overlay or
native-host process behavior, which stay with their owners.

**Validation hardware**: linux-cpu.
**Change boundary**: Engineering implementation.
**Inherited obligations**: [9.2](phase-9-subprocess-typed-values-runstreaming-capture-interpreter.md).

The [execution contract](ordered-execution-plan.md#validation-contract) and
[transfer register](ordered-plan-transfers.md) define this phase's complete scope.
It closes before Phase 294 begins. Historical source receipts do not close it.

## Documentation Requirements

These requirements define the phase's documentation acceptance. Current
validation and evidence are recorded in Phase State above.

**Engineering docs to create/update:**

- [run_contract.md](../documents/engineering/run_contract.md) — describe typed child-family ownership and cancellation boundaries.
- [execution_resources.md](../documents/engineering/execution_resources.md) — define actual process identity, containment and retirement observations.

**Product docs to create/update:**

- None.

**Cross-references to add:**

- Reconcile this phase in the [ordered execution index](ordered-execution-plan.md) and [obligation transfer register](ordered-plan-transfers.md).
- Add or verify the relevant current-owner link from [run_contract.md](../documents/engineering/run_contract.md); retain historical source/evidence links with their original scope.
- Reconcile affected architecture and runtime ownership in [system-components.md](system-components.md).

## Sprint sizing

Every sprint targets **2–4 engineer-days**, with compute time recorded separately.
A sprint has one reviewable boundary and its own passing positive and negative
controls. If discovery makes it more than twice the peer median, split its
remaining scope prospectively before execution; never lower scientific budgets,
seed counts, assertions or acceptance bars to meet an effort estimate.


## Sprint 293.1: Bounded family identity and capture

**Status**: Blocked
**Implementation**: `src/JitML/Sub/OwnedFamily.hs`, `test/unit/OwnedFamilyControls.hs`.
**Docs to update**: `phase-293-owned-process-families.md`, `ordered-execution-plan.md`, `ordered-plan-transfers.md`, and the governed owners listed in this phase's Documentation Requirements.
**Blocked by**: Sprint `292.3`.
**Effort**: 2–4 engineer-days; one bounded acceptance unit.
**Validation hardware**: linux-cpu.

### Objective

Implement and verify bounded family identity and capture, preserving all earlier completed contracts.

### Deliverables

- Give launched processes stable verified ownership, child containment, bounded byte capture and separate reader state.
- Boundary: Owned process-family launch/capture.
- Implement this package and its independently enumerated selectable controls, including a real positive path and rejection of missing, malformed or misleading inputs.
- Update the maintained source, generated references and documentation together. Use independent fixture credentials and bounded runtime probes where applicable; preserve all original cases in the gate inventory.

### Validation

**Required result:** Real bounded children and saturated stdout/stderr complete without deadlock; unrelated processes never enter the owned kill set.

1. Run the owned selectable hermetic controls and bounded real runtime observations on the declared hardware, after publishing their exact inventory and selectors in the existing command machinery.
2. Verify a positive implementation path and independent negative controls for this work package; a fixture cannot satisfy a real-hardware or scientific assertion.
3. Pass phase-scoped documentation, generated-source, lint/build and gate-inventory checks. Planned future owners may remain unimplemented; none of their real lane records or complete aggregate suites is a prerequisite here.

The scoped gate must be implemented in Phase 290 before it is invoked. Existing
`jitml test <stanza> --<substrate> --test-options=...` selectors remain the test
boundary; this plan does not invent an already-supported CLI flag. A scoped pass
never becomes a full-stanza pass. Every deferred assertion has an explicit later
owner in the transfer register, rather than a skip, allowlist or deleted case.

### Remaining Work

After 292.3, reissue the owned-family identity and bounded capture selections on the current source.

## Sprint 293.2: Cancellation and saturated-stream controls

**Status**: Blocked
**Implementation**: `src/JitML/Sub/OwnedFamily.hs`, `test/unit/OwnedFamilyControls.hs`.
**Docs to update**: `phase-293-owned-process-families.md`, `ordered-execution-plan.md`, `ordered-plan-transfers.md`, and the governed owners listed in this phase's Documentation Requirements.
**Blocked by**: Sprint `293.1`.
**Effort**: 2–4 engineer-days; one bounded acceptance unit.
**Validation hardware**: linux-cpu.

### Objective

Implement and verify cancellation and saturated-stream controls, preserving all earlier completed contracts.

### Deliverables

- Implement orderly cancellation, finite escalation, descendant retirement and observer/capture accounting.
- Boundary: Cancellation and stream retirement.
- Implement this package and its independently enumerated selectable controls, including a real positive path and rejection of missing, malformed or misleading inputs.
- Update the maintained source, generated references and documentation together. Use independent fixture credentials and bounded runtime probes where applicable; preserve all original cases in the gate inventory.

### Validation

**Required result:** Real child/grandchild stalls, reader loss and saturated streams produce retained primary/cleanup outcomes and no uncontrolled survivors.

1. Run the owned selectable hermetic controls and bounded real runtime observations on the declared hardware, after publishing their exact inventory and selectors in the existing command machinery.
2. Verify a positive implementation path and independent negative controls for this work package; a fixture cannot satisfy a real-hardware or scientific assertion.
3. Pass phase-scoped documentation, generated-source, lint/build and gate-inventory checks. Planned future owners may remain unimplemented; none of their real lane records or complete aggregate suites is a prerequisite here.

The scoped gate must be implemented in Phase 290 before it is invoked. Existing
`jitml test <stanza> --<substrate> --test-options=...` selectors remain the test
boundary; this plan does not invent an already-supported CLI flag. A scoped pass
never becomes a full-stanza pass. Every deferred assertion has an explicit later
owner in the transfer register, rather than a skip, allowlist or deleted case.

### Remaining Work

After 293.1, reissue cancellation, stream saturation and owned-family retirement evidence on the current source.

## Planned independently listed controls

These are registered acceptance contracts. Their implemented cases, actual
executable inventory and current source-bound selected results are recorded in
Phase State above. The exact group and case names remain in the Phase 290
transfer catalogue. Changing a registered case requires reconciling that
register and preserving every assertion below. Scoped cases do not replace the
owning sprint's full acceptance or quality gates.

| Owner and planned group | Required case names |
|---|---|
| `293.1` — `Phase 293.1 finite exits` | `zero exit retains exact status and complete streams`; `nonzero exit retains exact status and complete streams`; `silent child retains exact status and empty streams`; `exit during observation retains the actual terminal result` |
| `293.1` — `Phase 293.1 bounded capture` | `simultaneous stdout and stderr floods complete without deadlock`; `disk backed stream capture respects its configured bounds` |
| `293.1` — `Phase 293.1 ownership identity` | `wrong ownership identity is refused`; `stale PID is refused as ownership proof` |
| `293.1` — `Phase 293.1 operational policy` | `operational limits do not alter numerical budget or PlanId`; `numerical identity does not authorize process ownership`; `invalid operational resource limits are refused` |
| `293.2` — `Phase 293.2 owned retirement` | `TERM ignoring owned child receives bounded KILL escalation`; `owned descendant is retired with its parent`; `independent unrelated process remains alive` |
| `293.2` — `Phase 293.2 observer handoff` | `observer disconnect leaves owned child running`; `reconnected observer retrieves the same identity and result` |
| `293.2` — `Phase 293.2 capture failures` | `reader failure retains primary child failure and stop result`; `bounded output exhaustion retains primary child failure and stop result`; `bounded disk exhaustion retains primary child failure and stop result` |

These cases cover the explicitly named transfer fragments, not the complete
293.1 or 293.2 acceptance gates. Implementation review, capture completeness,
overlay use and phase-scoped documentation and quality obligations remain
separate, as do actual native-host process observations.

## Platform acceptance partition

This phase implements common/Linux CPU behavior and validates its actual Linux
runtime; it does not certify the Mac or NVIDIA host adapter. Corresponding
actual OS/device process/resource/lifecycle/producer controls remain mandatory
in 318/319 before the shared freeze. CPU hermetic checks cannot pass those
controls and those later observations cannot block this retained Linux scope.
