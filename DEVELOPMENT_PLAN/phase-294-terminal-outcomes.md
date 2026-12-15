# Phase 294: Terminal outcomes

**Status**: Authoritative source
**Supersedes**: Current execution ownership for the mapped obligations; historical evidence remains scoped to its original source.
**Referenced by**: [ordered execution plan](ordered-execution-plan.md), [transfer register](ordered-plan-transfers.md), [README](README.md)
**Generated sections**: none

> **Purpose**: Engineering implementation for terminal outcomes in the current numerical sequence.

## Phase State

**Current candidate.** The prerequisite evidence is awaiting reissue on the changed executable source. Revalidate this phase in sprint order once its predecessor closes. The host repair belongs to [Phase 295](phase-295-host-resource-admission.md).

**Retained validation**: On `2d24fcd3…`, All owned selections passed and their exact source-bound records are retained. The actual inventory contains 7,500 cases across ten stanzas. Fresh typed status derives this phase Done and the frontier at 295.1. Full quality passed on this unchanged executable source. Final documentation passed; this phase is closed on this source. Earlier evidence retains its original source scope.

**Retained validation**: On `01056c9e…`, All owned selections passed and their exact source-bound records are retained. The actual inventory contains 7,463 cases across ten stanzas. Fresh typed status derives this phase Done and the frontier at 295.1. Full quality passed on this unchanged executable source. Final documentation passed; this phase is closed on this source. Earlier evidence retains its original source scope.

**Retained `be5d2eac…` validation**: On `be5d2eac…`, Both terminal-outcome and receipt selections passed with their exact source-bound records. The actual inventory contains 7,433 cases across ten stanzas. The typed report derives this phase Done and the frontier at 295.1. Full quality passed on this unchanged source. Final documentation validation passed; this phase is closed on this source. Earlier evidence retains its original source scope.

**Historical validation**: On `bac99960…`, seventeen primary/cleanup outcome controls and thirteen terminal-receipt controls passed in sprint order. The actual inventory contains 7,418 cases across ten stanzas. Literal generated files remain in the validation home with exact source/selection bindings. The typed report derives this phase Done; the next frontier is 295.1. The full quality gate passed on this unchanged source. Final phase documentation alignment passed. Earlier results retain their exact original scope.

**Historical validation: owned controls passed on the previous source.** On source `bbff9692…`,
seventeen primary and cleanup outcome controls and thirteen terminal-receipt controls passed in sprint order; the actual inventory contains 7,416 cases
across 10 stanzas. Generated records are retained in the
validation home. The typed projection derives this phase Done. The full container
quality gate passed on the same source; documentation alignment is checked before
execution proceeds to 295.

**Previous validation: owned controls passed.** On source `f7ef8b89…`,
the seventeen primary/cleanup outcome controls and thirteen terminal-receipt controls passed in sprint order and their generated records are retained.
The typed projection derives every sprint in this phase Done. The full container
quality gate passed on the same unchanged executable source; documentation alignment passed before execution proceeded to 295.

**Historical implementation and validation (original Linux CPU source only).** `JitML.Sub.TerminalOutcome` gives
every way a run can end its own constructor: completed success, scientific refusal,
resource refusal, operational timeout, incomplete measurement, capture failure,
cancellation, unobserved termination, signal exit, child failure and renderer
failure. Only completed success is a success. A negative exit status is the
terminating signal; an exit that was never observed is not a success; a truncated,
disk-exhausted or failed capture cannot turn a clean exit into complete success; a
failing child behind a successful renderer stays a child failure. `observeWithDeadline`
keeps a late-but-in-time result as the child's own outcome and reports only a missed
deadline as a timeout, with its bounded stop result. A terminal report keeps the
primary body failure beside every diagnostic, capture, preservation, cleanup and stop
failure, and a successful body with any secondary failure is not a success. A failed
observation has no field for a last passing sample, so one cannot stand in for it.
A terminal receipt carries a digest over its body, is written then renamed, and is
refused on reopening when missing, partial, unreadable, a directory, or for another
invocation.

The thirty planned controls are implemented under their reserved group and case
names (real children for signals, delayed results, timeout and stop results, exact
stream bytes and identity retention; fixtures and temporary files for the rest). The
two scoped selections (`/Phase 294.1/`, seventeen cases; `/Phase 294.2/`, thirteen
cases) wrote their records and receipts on the current source after a fresh inventory
capture. This does not claim cluster-overlay or native-host behavior.

**Validation hardware**: linux-cpu.
**Change boundary**: Engineering implementation.
**Inherited obligations**: [21.2](phase-21-structured-subprocess-outcomes.md).

The [execution contract](ordered-execution-plan.md#validation-contract) and
[transfer register](ordered-plan-transfers.md) define this phase's complete scope.
It closes before Phase 295 begins. Historical source receipts do not close it.

## Documentation Requirements

These requirements define the phase's documentation acceptance. Current
validation and evidence are recorded in Phase State above.

**Engineering docs to create/update:**

- [run_contract.md](../documents/engineering/run_contract.md) — document complete primary and cleanup outcomes with capture completeness.
- [validation_execution.md](../documents/engineering/validation_execution.md) — define durable terminal receipts and incomplete-observation behavior.

**Product docs to create/update:**

- None.

**Cross-references to add:**

- Reconcile this phase in the [ordered execution index](ordered-execution-plan.md) and [obligation transfer register](ordered-plan-transfers.md).
- Add or verify the relevant current-owner link from [run_contract.md](../documents/engineering/run_contract.md); retain historical source/evidence links with their original scope.

## Sprint sizing

Every sprint targets **2–4 engineer-days**, with compute time recorded separately.
A sprint has one reviewable boundary and its own passing positive and negative
controls. If discovery makes it more than twice the peer median, split its
remaining scope prospectively before execution; never lower scientific budgets,
seed counts, assertions or acceptance bars to meet an effort estimate.


## Sprint 294.1: Typed primary/cleanup outcomes

**Status**: Blocked
**Implementation**: `src/JitML/Sub/TerminalOutcome.hs`, `test/unit/TerminalOutcomeControls.hs`.
**Docs to update**: `phase-294-terminal-outcomes.md`, `ordered-execution-plan.md`, `ordered-plan-transfers.md`, and the governed owners listed in this phase's Documentation Requirements.
**Blocked by**: Sprint `293.2`.
**Effort**: 2–4 engineer-days; one bounded acceptance unit.
**Validation hardware**: linux-cpu.

### Objective

Implement and verify typed primary/cleanup outcomes, preserving all earlier completed contracts.

### Deliverables

- Persist scientific/infrastructure/capture/cleanup outcomes and exact owned identities without success-shaped defaults.
- Boundary: Typed primary and cleanup outcomes.
- Implement this package and its independently enumerated selectable controls, including a real positive path and rejection of missing, malformed or misleading inputs.
- Update the maintained source, generated references and documentation together. Use independent fixture credentials and bounded runtime probes where applicable; preserve all original cases in the gate inventory.

### Validation

**Required result:** Missing exit status, reader error, failed capture and cleanup failure remain distinct; later cleanup cannot overwrite the primary failure.

1. Run the owned selectable hermetic controls and bounded real runtime observations on the declared hardware, after publishing their exact inventory and selectors in the existing command machinery.
2. Verify a positive implementation path and independent negative controls for this work package; a fixture cannot satisfy a real-hardware or scientific assertion.
3. Pass phase-scoped documentation, generated-source, lint/build and gate-inventory checks. Planned future owners may remain unimplemented; none of their real lane records or complete aggregate suites is a prerequisite here.

The scoped gate must be implemented in Phase 290 before it is invoked. Existing
`jitml test <stanza> --<substrate> --test-options=...` selectors remain the test
boundary; this plan does not invent an already-supported CLI flag. A scoped pass
never becomes a full-stanza pass. Every deferred assertion has an explicit later
owner in the transfer register, rather than a skip, allowlist or deleted case.

### Remaining Work

After 293.2, reissue the typed primary and cleanup outcome evidence on the current source.

## Sprint 294.2: Reader failure and terminal receipt controls

**Status**: Blocked
**Implementation**: `src/JitML/Sub/TerminalOutcome.hs`, `test/unit/TerminalOutcomeControls.hs`.
**Docs to update**: `phase-294-terminal-outcomes.md`, `ordered-execution-plan.md`, `ordered-plan-transfers.md`, and the governed owners listed in this phase's Documentation Requirements.
**Blocked by**: Sprint `294.1`.
**Effort**: 2–4 engineer-days; one bounded acceptance unit.
**Validation hardware**: linux-cpu.

### Objective

Implement and verify reader failure and terminal receipt controls, preserving all earlier completed contracts.

### Deliverables

- Record failed samples when available, incomplete-reader error/age, deadline predicate and bounded stop result.
- Boundary: Failed observation and terminal receipts.
- Implement this package and its independently enumerated selectable controls, including a real positive path and rejection of missing, malformed or misleading inputs.
- Update the maintained source, generated references and documentation together. Use independent fixture credentials and bounded runtime probes where applicable; preserve all original cases in the gate inventory.

### Validation

**Required result:** Stale/missing readers refuse work; the last healthy sample cannot replace a missing failed observation or prove successful retirement.

1. Run the owned selectable hermetic controls and bounded real runtime observations on the declared hardware, after publishing their exact inventory and selectors in the existing command machinery.
2. Verify a positive implementation path and independent negative controls for this work package; a fixture cannot satisfy a real-hardware or scientific assertion.
3. Pass phase-scoped documentation, generated-source, lint/build and gate-inventory checks. Planned future owners may remain unimplemented; none of their real lane records or complete aggregate suites is a prerequisite here.

The scoped gate must be implemented in Phase 290 before it is invoked. Existing
`jitml test <stanza> --<substrate> --test-options=...` selectors remain the test
boundary; this plan does not invent an already-supported CLI flag. A scoped pass
never becomes a full-stanza pass. Every deferred assertion has an explicit later
owner in the transfer register, rather than a skip, allowlist or deleted case.

### Remaining Work

After 294.1, reissue reader failure and terminal-receipt controls before 295.1 opens.

## Planned independently listed controls

These are registered acceptance contracts. Their implemented cases, actual
executable inventory and current source-bound selected results are recorded in
Phase State above. The exact group and case names remain in the Phase 290
transfer catalogue. Changing a registered case requires reconciling that
register and preserving every assertion below. Scoped cases do not replace the
owning sprint's full acceptance or quality gates.

Signal, rendering, terminal observation and failure retention controls require finite real POSIX children, scheduling and timeouts, and bounded disk-backed temporary storage. Receipt publication requires actual filesystem effects. Capture, partial-receipt and failure-precedence fixtures are independent pure controls.

**Phase 294.1 signal outcomes**

- `signal exit retains the actual signal outcome`
- `delayed child result remains distinct from timeout`

**Phase 294.2 capture states**

- `failed reader remains distinct from missing stream`
- `truncated stream cannot become complete success`
- `complete streams retain their exact bytes`

**Phase 294.2 partial receipt fixtures**

- `interrupted receipt fixture refuses reopening`
- `complete receipt fixture reopens with exact identity`

**Phase 294.1 failure precedence**

- `body failure remains primary with every secondary failure and stop result`
- `successful body cannot hide diagnostic or cleanup failure`

**Phase 294.1 child rendering**

- `failing child behind successful renderer retains child failure`

**Phase 294.1 typed terminal outcomes**

- `completed success remains distinct`
- `scientific refusal remains distinct`
- `resource refusal remains distinct`
- `operational timeout remains distinct`
- `incomplete measurement remains distinct`
- `capture failure remains distinct`
- `cancellation remains distinct`
- `unobserved termination cannot become success`
- `real signal and delayed child outcomes retain exact identity`

**Phase 294.2 failed observation**

- `actual failed observation and stop result are retained`
- `missing failed observation is not replaced by last passing sample`
- `incomplete reader remains distinct from reserve failure`
- `invocation identity and timing survive observation failure`

**Phase 294.1 primary failure retention**

- `body failure retains diagnostic capture preservation cleanup and stop failures`
- `successful renderer cannot replace failing child exit`
- `preservation failure remains secondary to body failure`

**Phase 294.2 atomic receipt publication**

- `complete terminal receipt is atomically published and reopened`
- `interrupted partial receipt refuses reopening`
- `unreadable receipt cannot mint completion`
- `stale or foreign invocation receipt is refused`

## Platform acceptance partition

This phase implements common/Linux CPU behavior and validates its actual Linux
runtime; it does not certify the Mac or NVIDIA host adapter. Corresponding
actual OS/device process/resource/lifecycle/producer controls remain mandatory
in 318/319 before the shared freeze. CPU hermetic checks cannot pass those
controls and those later observations cannot block this retained Linux scope.
