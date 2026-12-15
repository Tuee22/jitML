# Phase 298: Portable workload placement

**Status**: Authoritative source
**Supersedes**: Current execution ownership for the mapped obligations; historical evidence remains scoped to its original source.
**Referenced by**: [ordered execution plan](ordered-execution-plan.md), [transfer register](ordered-plan-transfers.md), [README](README.md)
**Generated sections**: none

> **Purpose**: Engineering implementation for portable workload placement in the current numerical sequence.

## Phase State

**Current execution: Blocked.** Generic dispatch consumes a reservation from the physical host. Recheck the generation and the actual bounded family before release to the workload.
Numerical revalidation follows [Phase 295](phase-295-host-resource-admission.md).

**Retained validation on the previous policy**: On `2d24fcd3…`, All owned selections passed and their exact source-bound records are retained. The actual inventory contains 7,500 cases across ten stanzas. Fresh typed status derives this phase Done and the frontier at 299.1. Full quality passed on this unchanged executable source. Final documentation passed; this phase is closed on this source. Earlier evidence retains its original source scope.

**Retained validation**: On `01056c9e…`, All owned selections passed and their exact source-bound records are retained. The actual inventory contains 7,463 cases across ten stanzas. Fresh typed status derives this phase Done and the frontier at 299.1. Full quality passed on this unchanged executable source. Final documentation passed; this phase is closed on this source. Earlier evidence retains its original source scope.

**Retained `be5d2eac…` validation**: On `be5d2eac…`, Both portable placement selections passed with their exact source-bound records. The actual inventory contains 7,433 cases across ten stanzas. The typed report derives this phase Done and the frontier at 299.1. Full quality passed on this unchanged source. Final documentation validation passed; this phase is closed on this source. Earlier evidence retains its original source scope.

**Historical validation**: On `bac99960…`, four workload-dispatch and quota-retirement controls and four real cancellation and observer-boundary controls passed in sprint order. The actual inventory contains 7,418 cases across ten stanzas. Literal generated files remain in the validation home with exact source/selection bindings. The typed report derives this phase Done; the next frontier is 299.1. The full quality gate passed on this unchanged source. Final phase documentation alignment passed. Earlier results retain their exact original scope.

**Historical validation: owned controls passed on the previous source.** On source `bbff9692…`,
four workload-dispatch and quota-retirement controls and four real cancellation and observer-boundary controls passed in sprint order; the actual inventory contains 7,416 cases
across 10 stanzas. Generated records are retained in the
validation home. The typed projection derives this phase Done. The full container
quality gate passed on the same source; documentation alignment is checked before
execution proceeds to 299.

**Current-source controls.** On `bac99960…`, all four dispatch controls and
all four real cancellation/observer controls passed in sprint order. Their four
literal source-bound and executable-bound records are retained. Typed status and
final documentation alignment remain pending; no live cluster-daemon or native
Mac/NVIDIA qualification is inferred.

### Current source repair

Review reopened Sprint 298.1: future generations could resolve as current handles, negative byte counts could manufacture budget capacity, and the native control only calculated a quota decision instead of applying it to the real child. Binding also refuses blank request/workload/source/token fields and revalidates memory, CPU, PID and reserve policy fields instead of trusting a directly constructed record. The shared owned-handle resolver now checks the supplied family's exact identity and current kernel ownership; both resource guarding and cancellation use that binding. A dispatch guard actually retires the selected family on an exceeded quota or missing/malformed reader, while CPU idleness stays diagnostic. The strengthened four owned controls exercise real continuation, retirement and unrelated-family protection as well as the pure rejection cases.

The dispatch repair produced source `7f4f632f…`, where both four-case CLI
selections passed after their ordered predecessor replay. The later watchdog
repair produced `8dbf2329…`, whose ordered prefix and both Phase 298 selections
also passed. Those records retain their exact source scope.

The retained `bbff9692…` replay passed Phases 290–297 and both four-case
Phase 298 selections in numerical order. Their fresh source-bound and
executable-bound records are retained, and the typed projection derives both
sprints Done. The separate lifecycle and cluster producers remain `3013dbd3…`
and `887d5ff7…`; their exact raw observations keep those unchanged component
identities. No earlier pass is re-keyed. Final documentation alignment is
checked before Phase 299.

The historical `66e6032c…` replay passed Phases 290–297 and both four-case
Phase 298 CLI selections in numerical order. Its four fresh source-bound and
executable-bound records are retained, and typed status derives both sprints
Done. Earlier records and the unchanged lifecycle/cluster observations retain
their original source or component identities. Final documentation alignment
precedes Phase 299.

**Historical validation (not current-source closure).** `JitML.Plan.NativeDispatch` binds a dispatch to its
selected workload and device, an admission token, the validated resource policy and the
exact owned process identity. A handle resolves only with the identity it was issued for
and a current generation: an unknown request or another identity is the wrong handle, an
older generation is stale, a request id is used once, and an unadmitted token is refused.
An Apple plan is a host command and a Linux plan is a cluster Job; an Apple request
placed on the cluster is refused rather than emitted as a Linux training Job. The native
budget counts heap, footprint, output, VM and observer bytes together with retirement
headroom, so a fitting total is admitted exactly, one byte over refuses, headroom below
the measured retirement need refuses, and CPU and the deadline must be positive. The
native-dispatch control launches a real owned child, carries the policy and exact
identity through the dispatch (ownership re-verified from the child's environment) and
shows native work is bounded by the policy's own quota, whatever a Kubernetes client
limit says: the child's real resident size stops it under a tight quota and lets it
continue under a loose one. Four controls (`/Phase 298.1/`, under the reserved group
names) passed, and the scoped selection wrote its record and receipt on that historical
source after a fresh inventory capture.

Sprint 298.2 integrates cancellation with real owned children. `cancelDispatch`
resolves the handle (right request, exact identity, current generation) before any
signal is sent, so a wrong or stale handle cancels nothing, and `terminalRecordFor`
carries the request and the exact owned identity with the outcome classified from the
actual result. Four controls (`/Phase 298.2/`, under the reserved group names) run real
children: observer loss leaves the child running and a later cancellation retains the
actual outcome (`SignalExit 15`) with the exact identity; a TERM-ignoring child that
also exceeds its output bound is escalated to KILL, retains its `ReaderTruncated`
capture state and `SignalExit 9` outcome, and leaves an unrelated workload alive;
cancellation bound to one handle drains only that workload (another workload's identity
and a stale generation both cancel nothing); and the terminal record of a finished child
propagates the exact identity, invocation and `ChildFailure 3` outcome (the exited
process verifies as a stale-process refusal). The controls ran eight times in a row
without a failure before the scoped selection (`/Phase 298.2/`, four cases) wrote its
record and receipt on that historical source after a fresh inventory capture. The daemon
path is the in-process dispatch registry; the live cluster daemon and Apple real runtime
stay with their own owners.

**Validation hardware**: linux-cpu.
**Change boundary**: Engineering implementation.
**Inherited obligations**: [64.2](phase-64-workload-placement-planner-and-apple-host-workload-dispatch.md).

The [execution contract](ordered-execution-plan.md#validation-contract) and
[transfer register](ordered-plan-transfers.md) define this phase's complete scope.
It closes before Phase 299 begins. Historical source receipts do not close it.

## Documentation Requirements

These requirements define the phase's documentation acceptance. Current
validation and evidence are recorded in Phase State above.

**Engineering docs to create/update:**

- [cluster_topology.md](../documents/engineering/cluster_topology.md) — document the portable placement decision and numerical-worker constraints.
- [daemon_architecture.md](../documents/engineering/daemon_architecture.md) — describe host dispatch and the selected workload venue.
- [execution_resources.md](../documents/engineering/execution_resources.md) — align host/client/helper admission.

**Product docs to create/update:**

- [Root README](../README.md) — summarize supported workload placement and its actual host requirements.

**Cross-references to add:**

- Reconcile this phase in the [ordered execution index](ordered-execution-plan.md) and [obligation transfer register](ordered-plan-transfers.md).
- Add or verify the relevant current-owner link from [cluster_topology.md](../documents/engineering/cluster_topology.md); retain historical source/evidence links with their original scope.
- Reconcile affected architecture and runtime ownership in [system-components.md](system-components.md).

## Sprint sizing

Every sprint targets **2–4 engineer-days**, with compute time recorded separately.
A sprint has one reviewable boundary and its own passing positive and negative
controls. If discovery makes it more than twice the peer median, split its
remaining scope prospectively before execution; never lower scientific budgets,
seed counts, assertions or acceptance bars to meet an effort estimate.


## Sprint 298.1: Resource-aware generic dispatch

**Status**: Blocked
**Implementation**: `src/JitML/Plan/NativeDispatch.hs` binds admitted placement, exact handles and resource enforcement; `test/unit/DispatchControls.hs` owns the four selectable controls.
**Docs to update**: `phase-298-portable-workload-placement.md`, `ordered-execution-plan.md`, `ordered-plan-transfers.md`, and the governed owners listed in this phase's Documentation Requirements.
**Blocked by**: Sprint `297.2`.
**Effort**: 2–4 engineer-days; one bounded acceptance unit.
**Validation hardware**: linux-cpu.

### Objective

Implement and verify resource-aware generic dispatch, preserving all earlier completed contracts.

### Deliverables

- Bind selected workload/device scope, admission token, actual launch quota and source identity to the dispatch plan.
- Boundary: Generic admitted placement.
- Implement this package and its independently enumerated selectable controls, including a real positive path and rejection of missing, malformed or misleading inputs.
- Update the maintained source, generated references and documentation together. Use independent fixture credentials and bounded runtime probes where applicable; preserve all original cases in the gate inventory.

### Validation

**Required result:** CPU placement executes the selected real path; foreign admission, unsupported placement and unbudgeted helpers refuse.

1. Run the owned selectable hermetic controls and bounded real runtime observations on the declared hardware, after publishing their exact inventory and selectors in the existing command machinery.
2. Verify a positive implementation path and independent negative controls for this work package; a fixture cannot satisfy a real-hardware or scientific assertion.
3. Pass phase-scoped documentation, generated-source, lint/build and gate-inventory checks. Planned future owners may remain unimplemented; none of their real lane records or complete aggregate suites is a prerequisite here.

The scoped gate must be implemented in Phase 290 before it is invoked. Existing
`jitml test <stanza> --<substrate> --test-options=...` selectors remain the test
boundary; this plan does not invent an already-supported CLI flag. A scoped pass
never becomes a full-stanza pass. Every deferred assertion has an explicit later
owner in the transfer register, rather than a skip, allowlist or deleted case.

### Remaining Work

Pass the current-source dispatch controls. Demonstrate that an admitted generation and family survive placement and a mismatched grant refuses dispatch.

## Sprint 298.2: Portable cancellation integration; apple real runtime deferred to apple engineering phase

**Status**: Blocked
**Implementation**: `src/JitML/Plan/NativeDispatch.hs` routes cancellation through the exact owned-handle resolver and retains terminal identity; `test/unit/CancellationControls.hs` owns four real-process integration controls.
**Docs to update**: `phase-298-portable-workload-placement.md`, `ordered-execution-plan.md`, `ordered-plan-transfers.md`, and the governed owners listed in this phase's Documentation Requirements.
**Blocked by**: Sprint `298.1`.
**Effort**: 2–4 engineer-days; one bounded acceptance unit.
**Validation hardware**: linux-cpu.

### Objective

Implement and verify portable cancellation integration; Apple real runtime deferred to Apple engineering phase, preserving all earlier completed contracts.

### Deliverables

- Route launch/cancel/terminal capture through the maintained process and admission interfaces.
- Boundary: Dispatch cancellation integration.
- Implement this package and its independently enumerated selectable controls, including a real positive path and rejection of missing, malformed or misleading inputs.
- Update the maintained source, generated references and documentation together. Use independent fixture credentials and bounded runtime probes where applicable; preserve all original cases in the gate inventory.

### Validation

**Required result:** Real Linux cancellation and missing reader/owner cases close all owned descendants; later actual Mac/NVIDIA adapters have separate 318/319 acceptance.

1. Run the owned selectable hermetic controls and bounded real runtime observations on the declared hardware, after publishing their exact inventory and selectors in the existing command machinery.
2. Verify a positive implementation path and independent negative controls for this work package; a fixture cannot satisfy a real-hardware or scientific assertion.
3. Pass phase-scoped documentation, generated-source, lint/build and gate-inventory checks. Planned future owners may remain unimplemented; none of their real lane records or complete aggregate suites is a prerequisite here.

The scoped gate must be implemented in Phase 290 before it is invoked. Existing
`jitml test <stanza> --<substrate> --test-options=...` selectors remain the test
boundary; this plan does not invent an already-supported CLI flag. A scoped pass
never becomes a full-stanza pass. Every deferred assertion has an explicit later
owner in the transfer register, rather than a skip, allowlist or deleted case.

### Remaining Work

Revalidate portable cancellation against the admitted family and actual stop. The native Metal adapter remains with 319.1.

## Platform acceptance partition

This phase implements common/Linux CPU behavior and validates its actual Linux
runtime; it does not certify the Mac or NVIDIA host adapter. Corresponding
actual OS/device process/resource/lifecycle/producer controls remain mandatory
in 318/319 before the shared freeze. CPU hermetic checks cannot pass those
controls and those later observations cannot block this retained Linux scope.
