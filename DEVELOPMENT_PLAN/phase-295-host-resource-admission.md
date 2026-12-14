# Phase 295: Host resource admission

**Status**: Authoritative source
**Supersedes**: Current execution ownership for the mapped obligations; historical evidence remains scoped to its original source.
**Referenced by**: [ordered execution plan](ordered-execution-plan.md), [transfer register](ordered-plan-transfers.md), [README](README.md)
**Generated sections**: none

> **Purpose**: Engineering implementation for host resource admission in the current numerical sequence.

## Phase State

**Current validation**: On `2d24fcd3…`, All owned selections passed and their exact source-bound records are retained. The actual inventory contains 7,500 cases across ten stanzas. Fresh typed status derives this phase Done and the frontier at 296.1. Full quality passed on this unchanged executable source. Final documentation passed; this phase is closed on this source. Earlier evidence retains its original source scope.

**Retained validation**: On `01056c9e…`, All owned selections passed and their exact source-bound records are retained. The actual inventory contains 7,463 cases across ten stanzas. Fresh typed status derives this phase Done and the frontier at 296.1. Full quality passed on this unchanged executable source. Final documentation passed; this phase is closed on this source. Earlier evidence retains its original source scope.

**Retained `be5d2eac…` validation**: On `be5d2eac…`, All three admission, reader and retirement selections passed with their exact source-bound records. The actual inventory contains 7,433 cases across ten stanzas. The typed report derives this phase Done and the frontier at 296.1. Full quality passed on this unchanged source. Final documentation validation passed; this phase is closed on this source. Earlier evidence retains its original source scope.

**Historical validation**: On `bac99960…`, fourteen aggregate admission-policy controls, twenty-two real Linux system-reader controls and five real retirement controls, including the original ownership-verification case passed in sprint order. The actual inventory contains 7,418 cases across ten stanzas. Literal generated files remain in the validation home with exact source/selection bindings. The typed report derives this phase Done; the next frontier is 296.1. The full quality gate passed on this unchanged source. Final phase documentation alignment passed. Earlier results retain their exact original scope.

**Historical validation: owned controls passed on the previous source.** On source `bbff9692…`,
fourteen aggregate admission-manifest controls, twenty-two Linux system-reader controls, and five real retirement controls passed in sprint order; the actual inventory contains 7,416 cases
across 10 stanzas. Generated records are retained in the
validation home. The typed projection derives this phase Done. The full container
quality gate passed on the same source; documentation alignment is checked before
execution proceeds to 296.

**Previous validation: owned controls passed.** On source `f7ef8b89…`,
the fourteen admission-policy controls, twenty-two real system-reader controls and five retirement controls passed in sprint order and their generated records are retained.
The typed projection derives every sprint in this phase Done. The full container
quality gate passed on the same unchanged executable source; documentation
alignment is checked before execution proceeds to 296.

**Historical implementation and validation (original Linux CPU source only).** `JitML.Resources.Admission`
makes every admission decision from independent measurements and one immutable
policy. A missing, stale or malformed reading refuses, a reserve breach or a wrong
observed limit refuses, and every problem is reported. Heavy work has exactly one
owner and an owner needs a verified launch identity, so a process name alone
establishes nothing; compiler and diagnostic work count as heavy owners and a helper
overlapping an owner refuses. All eight allocation classes (VM node, pod, client,
serial helper, image builder, compiler transient, observer, standing load) count
toward one aggregate budget with no hidden capacity: a double reservation or one unit
over refuses. One typed policy generates both the launch and the guard limits and an
inconsistent policy refuses before launch; CPU idleness is diagnostic only while the
memory quota is enforced. Effective limits are the tightest limit along the cgroup
ancestry with unlimited and malformed ancestors kept distinct and the cgroup's own
memory counter used instead of summed shared RSS. A stop that leaves members behind is
`StopIncomplete`, never clean.

The forty-one planned controls are implemented under their reserved group and case
names. The "actual" cases read this container's real cgroup v2 ancestry, `/proc`
memory and swap, and disk free space (through the typed subprocess interpreter), and
the retirement cases run real owned children. Three scoped selections (`/Phase 295.1/`
fourteen cases, `/Phase 295.2/` twenty-two, `/Phase 295.3/` five) wrote their records
on the current source after a fresh inventory capture. This proves the VirtualBox-
or-container Linux CPU venue it ran on, not other hosts.

**Validation hardware**: linux-cpu.
**Change boundary**: Engineering implementation.
**Inherited obligations**: [29.2](phase-29-dhall-cluster-resource-profile-kind-node-cap-and-host-ram-pr.md).

The [execution contract](ordered-execution-plan.md#validation-contract) and
[transfer register](ordered-plan-transfers.md) define this phase's complete scope.
It closes before Phase 296 begins. Historical source receipts do not close it.

## Documentation Requirements

These requirements define the phase's documentation acceptance. Current
validation and evidence are recorded in Phase State above.

**Engineering docs to create/update:**

- [execution_resources.md](../documents/engineering/execution_resources.md) — document whole-host admission, standing load and reserve refusals.
- [cluster_topology.md](../documents/engineering/cluster_topology.md) — align configured and observed host/VM/container budgets.

**Product docs to create/update:**

- [Root README](../README.md) — summarize the implemented operator admission and resource-budget rules.

**Cross-references to add:**

- Reconcile this phase in the [ordered execution index](ordered-execution-plan.md) and [obligation transfer register](ordered-plan-transfers.md).
- Add or verify the relevant current-owner link from [execution_resources.md](../documents/engineering/execution_resources.md); retain historical source/evidence links with their original scope.
- Reconcile affected architecture and runtime ownership in [system-components.md](system-components.md).

## Sprint sizing

Every sprint targets **2–4 engineer-days**, with compute time recorded separately.
A sprint has one reviewable boundary and its own passing positive and negative
controls. If discovery makes it more than twice the peer median, split its
remaining scope prospectively before execution; never lower scientific budgets,
seed counts, assertions or acceptance bars to meet an effort estimate.


## Sprint 295.1: Immutable aggregate admission manifest

**Status**: Done
**Implementation**: `src/JitML/Resources/Admission.hs`, `test/unit/AdmissionControls.hs`.
**Docs to update**: `phase-295-host-resource-admission.md`, `ordered-execution-plan.md`, `ordered-plan-transfers.md`, and the governed owners listed in this phase's Documentation Requirements.
**Blocked by**: Sprint `294.2`.
**Effort**: 2–4 engineer-days; one bounded acceptance unit.
**Validation hardware**: linux-cpu.

### Objective

Implement and verify immutable aggregate admission manifest, preserving all earlier completed contracts.

### Deliverables

- Account host/VM/container/native/helper/compiler/observer overlap in one immutable quota policy with exclusive heavy-work ownership.
- Boundary: Single aggregate admission manifest.
- Implement this package and its independently enumerated selectable controls, including a real positive path and rejection of missing, malformed or misleading inputs.
- Update the maintained source, generated references and documentation together. Use independent fixture credentials and bounded runtime probes where applicable; preserve all original cases in the gate inventory.

### Validation

**Required result:** Overlapping helpers and unrelated standing load are counted; double admission or aggregate over-budget work refuses before numerical launch.

1. Run the owned selectable hermetic controls and bounded real runtime observations on the declared hardware, after publishing their exact inventory and selectors in the existing command machinery.
2. Verify a positive implementation path and independent negative controls for this work package; a fixture cannot satisfy a real-hardware or scientific assertion.
3. Pass phase-scoped documentation, generated-source, lint/build and gate-inventory checks. Planned future owners may remain unimplemented; none of their real lane records or complete aggregate suites is a prerequisite here.

The scoped gate must be implemented in Phase 290 before it is invoked. Existing
`jitml test <stanza> --<substrate> --test-options=...` selectors remain the test
boundary; this plan does not invent an already-supported CLI flag. A scoped pass
never becomes a full-stanza pass. Every deferred assertion has an explicit later
owner in the transfer register, rather than a skip, allowlist or deleted case.

### Remaining Work

None. Owned controls, typed status, full unchanged-source quality and final documentation validation passed on `2d24fcd3…`.

## Sprint 295.2: Effective quota and reserve observation

**Status**: Done
**Implementation**: `src/JitML/Resources/Admission.hs`, `test/unit/AdmissionControls.hs`.
**Docs to update**: `phase-295-host-resource-admission.md`, `ordered-execution-plan.md`, `ordered-plan-transfers.md`, and the governed owners listed in this phase's Documentation Requirements.
**Blocked by**: Sprint `295.1`.
**Effort**: 2–4 engineer-days; one bounded acceptance unit.
**Validation hardware**: linux-cpu.

### Objective

Implement and verify effective quota and reserve observation, preserving all earlier completed contracts.

### Deliverables

- Compare actual cgroup/ancestor/VM limits and host memory/swap/disk/PID/scratch counters with the manifest using named APIs/units.
- Boundary: Effective limits and reserve readers.
- Implement this package and its independently enumerated selectable controls, including a real positive path and rejection of missing, malformed or misleading inputs.
- Update the maintained source, generated references and documentation together. Use independent fixture credentials and bounded runtime probes where applicable; preserve all original cases in the gate inventory.

### Validation

**Required result:** Configured/observed mismatch and incomplete measurements refuse; CPU idle is diagnostic and never the sole stop predicate.

1. Run the owned selectable hermetic controls and bounded real runtime observations on the declared hardware, after publishing their exact inventory and selectors in the existing command machinery.
2. Verify a positive implementation path and independent negative controls for this work package; a fixture cannot satisfy a real-hardware or scientific assertion.
3. Pass phase-scoped documentation, generated-source, lint/build and gate-inventory checks. Planned future owners may remain unimplemented; none of their real lane records or complete aggregate suites is a prerequisite here.

The scoped gate must be implemented in Phase 290 before it is invoked. Existing
`jitml test <stanza> --<substrate> --test-options=...` selectors remain the test
boundary; this plan does not invent an already-supported CLI flag. A scoped pass
never becomes a full-stanza pass. Every deferred assertion has an explicit later
owner in the transfer register, rather than a skip, allowlist or deleted case.

### Remaining Work

None. Owned controls, typed status, full unchanged-source quality and final documentation validation passed on `2d24fcd3…`.

## Sprint 295.3: Bounded failure/retirement controls

**Status**: Done
**Implementation**: `src/JitML/Resources/Admission.hs`, `test/unit/AdmissionControls.hs`.
**Docs to update**: `phase-295-host-resource-admission.md`, `ordered-execution-plan.md`, `ordered-plan-transfers.md`, and the governed owners listed in this phase's Documentation Requirements.
**Blocked by**: Sprint `295.2`.
**Effort**: 2–4 engineer-days; one bounded acceptance unit.
**Validation hardware**: linux-cpu.

### Objective

Implement and verify bounded failure/retirement controls, preserving all earlier completed contracts.

### Deliverables

- Apply safe fixture thresholds, growth/overshoot allowance, finite observation latency and verified owned-family stop escalation.
- Boundary: Bounded allocation and retirement.
- Implement this package and its independently enumerated selectable controls, including a real positive path and rejection of missing, malformed or misleading inputs.
- Update the maintained source, generated references and documentation together. Use independent fixture credentials and bounded runtime probes where applicable; preserve all original cases in the gate inventory.

### Validation

**Required result:** Reserve failure and safety-owner death preserve their failed observation and terminal cleanup result without exhausting the host.

1. Run the owned selectable hermetic controls and bounded real runtime observations on the declared hardware, after publishing their exact inventory and selectors in the existing command machinery.
2. Verify a positive implementation path and independent negative controls for this work package; a fixture cannot satisfy a real-hardware or scientific assertion.
3. Pass phase-scoped documentation, generated-source, lint/build and gate-inventory checks. Planned future owners may remain unimplemented; none of their real lane records or complete aggregate suites is a prerequisite here.

The scoped gate must be implemented in Phase 290 before it is invoked. Existing
`jitml test <stanza> --<substrate> --test-options=...` selectors remain the test
boundary; this plan does not invent an already-supported CLI flag. A scoped pass
never becomes a full-stanza pass. Every deferred assertion has an explicit later
owner in the transfer register, rather than a skip, allowlist or deleted case.

### Remaining Work

None. Owned controls, typed status, full unchanged-source quality and final documentation validation passed on `2d24fcd3…`.

## Planned independently listed controls

These are registered acceptance contracts. Their implemented cases, actual
executable inventory and current source-bound selected results are recorded in
Phase State above. The exact group and case names remain in the Phase 290
transfer catalogue. Changing a registered case requires reconciling that
register and preserving every assertion below. Scoped cases do not replace the
owning sprint's full acceptance or quality gates.

Measurement, ownership, cgroup, policy and aggregate cases use independent fixtures. Effective-runtime and Linux-reader controls require actual selected VM, node, client and helper metadata, cgroup ancestry, memory, swap and disk observations as applicable. Retirement uses finite owned and unrelated child processes with a controlled failure threshold; it must not exhaust host reserves. Native host lanes retain their separate obligations.

**Phase 295.2 measurement fixtures**

- `missing measurement refuses admission`
- `stale measurement refuses admission`
- `malformed measurement refuses admission`
- `reserve breach refuses admission`
- `wrong observed limits refuse admission`
- `healthy independent measurements admit within budget`

**Phase 295.1 exclusive ownership**

- `duplicate owner refuses admission`
- `overlapping helper refuses admission`
- `compiler and diagnostic work count as heavy owners`
- `unrelated process name does not establish ownership`
- `single admitted owner retains its exact identity`

**Phase 295.3 bounded retirement**

- `failed sample and actual owned stop result are retained`
- `incomplete reader is not reported as reserve failure`
- `owned process and descendant retire within the bound`
- `unrelated process remains alive`
- `failed or incomplete stop remains distinct from success`

**Phase 295.2 cgroup fixtures**

- `cgroup aggregate memory is read without summing shared RSS`
- `ancestor quota constrains effective CPU and memory`
- `unlimited and malformed ancestor limits are distinguished`
- `swap memory and disk remain distinct observations`
- `valid bounded cgroup fixture is admitted`

**Phase 295.2 effective runtime**

- `actual selected runtime and node limits match admitted policy`
- `actual client and serial helper limits fit the admitted slot`
- `actual owned family effective quota matches policy before numerical work`
- `actual memory swap and disk reserves are observed separately`
- `missing runtime metadata refuses admission`
- `observed quota mismatch refuses admission`
- `CPU idle alone does not stop an admitted workload`

**Phase 295.1 policy generation**

- `one typed policy generates launch and guard limits`
- `invalid or inconsistent policy refuses before launch`
- `CPU idle remains diagnostic while quotas remain enforced`

**Phase 295.1 aggregate admission**

- `VM node pod and client allocations count together`
- `serial helper and image builder transients count together`
- `compiler observer and unrelated standing load count together`
- `double reservation refuses admission`
- `over-budget aggregate refuses before work`
- `fitting independent allocations admit without hidden capacity`

**Phase 295.2 Linux readers**

- `fixture cgroup ancestry preserves effective limits and shared memory`
- `actual cgroup and ancestor readers report effective limits`
- `actual memory pressure and availability remain distinct`
- `actual swap and disk readers remain distinct`
- `missing or stale Linux reader refuses admission`

## Platform acceptance partition

This phase implements common/Linux CPU behavior and validates its actual Linux
runtime; it does not certify the Mac or NVIDIA host adapter. Corresponding
actual OS/device process/resource/lifecycle/producer controls remain mandatory
in 318/319 before the shared freeze. CPU hermetic checks cannot pass those
controls and those later observations cannot block this retained Linux scope.
