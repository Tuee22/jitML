# Phase 296: Lifecycle preservation

**Status**: Authoritative source
**Supersedes**: Current execution ownership for the mapped obligations; historical evidence remains scoped to its original source.
**Referenced by**: [ordered execution plan](ordered-execution-plan.md), [transfer register](ordered-plan-transfers.md), [README](README.md)
**Generated sections**: none

> **Purpose**: Engineering implementation for lifecycle preservation in the current numerical sequence.

## Phase State

**Current execution: Blocked.** Keep the original helper-only and dedicated probe reserve floors, exit handling and restored-data readback. A revised host grant is an outer precondition for a Mac launch.
Numerical revalidation follows [Phase 295](phase-295-host-resource-admission.md).

**Retained validation on the previous policy**: On `2d24fcd3…`, All owned selections passed and their exact source-bound records are retained. The actual inventory contains 7,500 cases across ten stanzas. Fresh typed status derives this phase Done and the frontier at 297.1. Full quality passed on this unchanged executable source. Final documentation passed; this phase is closed on this source. Earlier evidence retains its original source scope.

**Retained validation**: On `01056c9e…`, All owned selections passed and their exact source-bound records are retained. The actual inventory contains 7,463 cases across ten stanzas. Fresh typed status derives this phase Done and the frontier at 297.1. Full quality passed on this unchanged executable source. Final documentation passed; this phase is closed on this source. Earlier evidence retains its original source scope.

**Retained `be5d2eac…` validation**: On `be5d2eac…`, Both helper and retention selections passed with their exact source-bound records. The actual inventory contains 7,433 cases across ten stanzas. The typed report derives this phase Done and the frontier at 297.1. Full quality passed on this unchanged source. Final documentation validation passed; this phase is closed on this source. Earlier evidence retains its original source scope.

**Historical validation**: On `bac99960…`, ten lifecycle admission controls, seven producer-bound VM lifecycle consumers and the separate one-case Registry v2 command-construction diagnostic passed in sprint order. The actual inventory contains 7,418 cases across ten stanzas. Literal generated files remain in the validation home with exact source/selection bindings. The typed report derives this phase Done; the next frontier is 297.1. The full quality gate passed on this unchanged source. Final phase documentation alignment passed. Earlier results retain their exact original scope.

**Retained producer scope.** The three real helper, restoration and controlled-failure
receipts still match unchanged producer `3013dbd3…`, including their body digests.
Their original execution and image identities remain intact. The `58e9bcad…` Haskell consumers passed against those exact observations. The
producer files and three receipt/body digests are unchanged on `bac99960…`;
the ten helper-admission and seven lifecycle consumers passed on the current
Haskell source. The separate one-case Registry v2 command-construction diagnostic
also passed. Typed admission and final documentation alignment remain pending. This
does not qualify the old control image as the current application image.

**Historical validation: owned controls passed on the previous source.** On source `bbff9692…`,
ten lifecycle admission controls, seven producer-bound VM lifecycle consumers, and the separate Registry v2 command-construction diagnostic passed in sprint order; the actual inventory contains 7,416 cases
across 10 stanzas. Generated records are retained in the
validation home. The typed projection derives this phase Done. The full container
quality gate passed on the same source; documentation alignment is checked before
execution proceeds to 297.

**Historical validation, before the current reopening (296.1 and 296.2).** `JitML.Cluster.HelperAdmission`
refuses a helper before any lifecycle work for a name collision, a missing or
non-canonical image (a name pinned to a lowercase SHA-256 digest), an unpacked size over
its allocation, or limits that differ from the policy, reporting every problem and never
building, pulling or starting anything. `authorizeLifecycle` lets only an explicit
operator step start or stop a VM; tests, builds, login items, fallback profiles and
reconnecting observers are refused. The "tests and builds cannot start a VM implicitly"
control is a real scan of every Haskell and shell source under `src`, `app` and
`bootstrap` that finds no VM start outside the one explicit operator script and no
program source that invokes it, and a caller plus one serial helper must fit the client
slot. The helper-limits control reads a launched child's real cgroup. Ten controls pass
(`/Phase 296.1/`).

Sprint 296.2 rests on a real VM lifecycle. `bootstrap/vm-lifecycle-probe.sh` is an
explicit operator step: it refuses to run if its profile exists, never touches the
`jitml` profile, and against a dedicated throwaway Colima profile `jitml-probe` (2 CPU,
4 GiB, Docker, no Kubernetes) starts the VM, records Docker readiness, writes known
original data into a volume, snapshots generation 1 into a second volume, destroys the
original, restores it fresh, reads it back and compares SHA-256 digests, records
publication invalidation, then stops and deletes the probe VM and confirms the profile
is gone while `jitml` is still running. A digest-checked receipt records all of it.
Its first run took about 31 seconds and the original and restored digests matched. A
deliberately failed run (`JITML_VM_PROBE_FAIL_AFTER_START=1`) retained the failing
step, exit status, error text and that the probe profile was already deleted in a
separate failure receipt. `JitML.Cluster.VmLifecycleReceipt` accepts a receipt only when
complete, its digest matches, the original data was restored byte-for-byte,
publication was invalidated, the VM was stopped, deleted and absent, and the protected
profile stayed running; with the original summary absent the proof is refused. Seven
controls (`/Phase 296.2/`, each under its reserved group name) read those receipts, and
without the receipts the lane fails by design. The receipts live under ignored
`.build/runtime/vm-lifecycle/`; rerun the script as an explicit operator step to
refresh them. This proves a Colima VM on this host, not other hypervisors.

**Validation hardware**: linux-cpu.
**Change boundary**: Engineering implementation.
**Inherited obligations**: [43.2](phase-43-live-cluster-lifecycle-and-publication-truth.md).

The [execution contract](ordered-execution-plan.md#validation-contract) and
[transfer register](ordered-plan-transfers.md) define this phase's complete scope.
It closes before Phase 297 begins. Historical source receipts do not close it.

### Current reader-receipt repair

The operator now retains each OS reader's command, exit and both captured streams,
including partial timeout output. Malformed successful output remains an incomplete
reader; a failed reserve retains its measured value. Existing Python case identities
cover these negatives. This changes the separate producer identity and requires fresh
helper, preservation/restoration and controlled-failure observations before the new
source closes. The earlier producer and its receipts remain local historical evidence.

## Documentation Requirements

These requirements define the phase's documentation acceptance. Current
validation and evidence are recorded in Phase State above.

**Engineering docs to create/update:**

- [cluster_topology.md](../documents/engineering/cluster_topology.md) — document explicit lifecycle ownership, helpers and restore verification.
- [checkpoint_format.md](../documents/engineering/checkpoint_format.md) — align preservation and restored exact-object readback requirements.
- [execution_resources.md](../documents/engineering/execution_resources.md) — bound archive, scratch and helper overlap.

**Product docs to create/update:**

- [Root README](../README.md) — summarize supported lifecycle/preservation commands and their verified prerequisites.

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


## Sprint 296.1: Bounded image/snapshot helpers

**Status**: Blocked
**Implementation**: `src/JitML/Cluster/HelperAdmission.hs`, `src/JitML/Cluster/VmLifecycleReceipt.hs`, `bootstrap/vm-lifecycle-probe.py`, and `test/unit/HelperAdmissionControls.hs`; the explicit operator wrapper is `bootstrap/vm-lifecycle-probe.sh`.
**Docs to update**: `phase-296-lifecycle-preservation.md`, `ordered-execution-plan.md`, `ordered-plan-transfers.md`, and the governed owners listed in this phase's Documentation Requirements.
**Blocked by**: Sprint `295.3`.
**Effort**: 2–4 engineer-days; one bounded acceptance unit.
**Validation hardware**: linux-cpu.

### Objective

Implement and verify bounded image/snapshot helpers, preserving all earlier completed contracts.

### Deliverables

- Admit caller+helper overlap, actual limits, packed/archive/host/node storage and canonical image identity before lifecycle actions.
- Boundary: Snapshot and image helpers.
- Implement this package and its independently enumerated selectable controls, including a real positive path and rejection of missing, malformed or misleading inputs.
- Update the maintained source, generated references and documentation together. Use independent fixture credentials and bounded runtime probes where applicable; preserve all original cases in the gate inventory.

### Validation

**Required result:** Missing cached image, excessive unpacked allocation and helper-limit mismatch refuse without implicit VM/image startup.

1. Run the owned selectable hermetic controls and bounded real runtime observations on the declared hardware, after publishing their exact inventory and selectors in the existing command machinery.
2. Verify a positive implementation path and independent negative controls for this work package; a fixture cannot satisfy a real-hardware or scientific assertion.
3. Pass phase-scoped documentation, generated-source, lint/build and gate-inventory checks. Planned future owners may remain unimplemented; none of their real lane records or complete aggregate suites is a prerequisite here.

The scoped gate must be implemented in Phase 290 before it is invoked. Existing
`jitml test <stanza> --<substrate> --test-options=...` selectors remain the test
boundary; this plan does not invent an already-supported CLI flag. A scoped pass
never becomes a full-stanza pass. Every deferred assertion has an explicit later
owner in the transfer register, rather than a skip, allowlist or deleted case.

### Remaining Work

Recheck the bounded image and snapshot helper inside the parent reservation and issue the candidate selection.

## Sprint 296.2: Controlled interruption and original-data readback

**Status**: Blocked
**Implementation**: `src/JitML/Cluster/VmLifecycleReceipt.hs`, `bootstrap/vm-lifecycle-probe.py`, `bootstrap/test-vm-lifecycle-probe.py`, and `test/unit/VmLifecycleControls.hs`.
**Docs to update**: `phase-296-lifecycle-preservation.md`, `ordered-execution-plan.md`, `ordered-plan-transfers.md`, and the governed owners listed in this phase's Documentation Requirements.
**Blocked by**: Sprint `296.1`.
**Effort**: 2–4 engineer-days; one bounded acceptance unit.
**Validation hardware**: linux-cpu.

### Objective

Implement and verify controlled interruption and original-data readback, preserving all earlier completed contracts.

### Deliverables

- Run controlled archive/restore/readback and cancellation with exact generation selection and explicit VM retirement.
- Boundary: Preservation and interruption.
- Implement this package and its independently enumerated selectable controls, including a real positive path and rejection of missing, malformed or misleading inputs.
- Update the maintained source, generated references and documentation together. Use independent fixture credentials and bounded runtime probes where applicable; preserve all original cases in the gate inventory.

### Validation

On a Mac-hosted run, verify the outer grant at the explicit operator boundary and retain the probe’s original 1 GiB occupancy cutoff, host/disk budget, helper identity and verified stop. A residual-swap exception cannot pass a failing probe.

**Required result:** Original application data reads back after restore; partial/unproven preservation prevents destructive deletion and retains recovery data.

1. Run the owned selectable hermetic controls and bounded real runtime observations on the declared hardware, after publishing their exact inventory and selectors in the existing command machinery.
2. Verify a positive implementation path and independent negative controls for this work package; a fixture cannot satisfy a real-hardware or scientific assertion.
3. Pass phase-scoped documentation, generated-source, lint/build and gate-inventory checks. Planned future owners may remain unimplemented; none of their real lane records or complete aggregate suites is a prerequisite here.

The scoped gate must be implemented in Phase 290 before it is invoked. Existing
`jitml test <stanza> --<substrate> --test-options=...` selectors remain the test
boundary; this plan does not invent an already-supported CLI flag. A scoped pass
never becomes a full-stanza pass. Every deferred assertion has an explicit later
owner in the transfer register, rather than a skip, allowlist or deleted case.

### Remaining Work

Verify interruption, terminal cleanup and original-data readback; check retained receipts against the producer and inputs.

## Platform acceptance partition

This phase implements common/Linux CPU behavior and validates its actual Linux
runtime; it does not certify the Mac or NVIDIA host adapter. Corresponding
actual OS/device process/resource/lifecycle/producer controls remain mandatory
in 318/319 before the shared freeze. CPU hermetic checks cannot pass those
controls and those later observations cannot block this retained Linux scope.

## Cleanup ledger acceptance

296.2 audits generic preservation and Harbor/Percona/API/portal removal claims against exact code, callers, validation and retention. Actual Mac default-VM recovery disk/OS/settings verification belongs to 319.2. Keep pending rows until evidence establishes retirement; preserve recovery data until verified restoration and an explicit human release. Never purge or automatically start the retired default VM.

### Current lifecycle evidence

Producer `3013dbd3…` passed the helper-only observation, normal preservation
sequence and injected post-start failure after the reader-receipt repair.
The nine helper controls and eight preservation controls ran in their bounded
Linux preflight helpers. Configured limits were inspected before start and kernel
limits were read before helper work; two helper-only helpers and five normal-run
helpers retired. The current ten admission and seven lifecycle controls passed
on Haskell source `66e6032c…` with producer-bound v2 selection records.
The producer code and the retained receipt body digests were verified unchanged
before this replay; the actual VM observations keep their component identity.

The success took 61 seconds. The observed VM had 2 CPUs, 4,095,569,920 bytes
of RAM, a 19,682,557,952-byte root disk and a 20,955,348,992-byte data disk,
within its explicit 20+20-GiB allocation. Its Docker socket was verified; automatic
context activation, embedded Kubernetes and mount inotify were disabled.
The known original and fresh-volume restored payloads both hash to
`23f90f8b2c3a4b5f3b5e156339994afd5c2718b378aca6f0e17111f80a70d4ec`.
The bounded host-backed generation-1 archive was verified before original-volume
deletion. Publication readback and invalidation succeeded. Stop/delete returned
zero and the profile was absent while the protected VM and context were retained.
The deliberately injected failure returned 1 with its primary error and complete
cleanup retained. These observations establish the generic preservation contract;
application-stack restoration and retained Mac recovery data keep their owners.

### Retained lifecycle evidence on the previous producer

Producer code `d446037d…` ran the helper-only observation and both lifecycle
sequences. The success receipt uses `jitml-vm-lifecycle-v2`: the actual VM had
2 CPU, 4,095,578,112 bytes of RAM, separate measured root/data disks within the
20-GiB allocations, and its own verified Docker socket. Automatic context
activation, embedded Kubernetes and mount inotify were disabled. The original
and fresh-volume restored payloads both hash to
`23f90f8b2c3a4b5f3b5e156339994afd5c2718b378aca6f0e17111f80a70d4ec`.
Generation 1 remains in a verified host-backed recovery archive. The probe's
publication was read back, invalidated and checked absent; every serial helper
retired, and stop/delete returned zero. The complete success took 61 seconds.
The deliberately injected post-start failure returned 1, retained the primary
error and complete cleanup result, and left no probe profile. These observations
preserve the protected `jitml` VM and Docker context. They establish the bounded
probe's original-data preservation, not full application-stack restoration.

### Cleanup audit disposition

The current `bac99960…` source/caller review confirms the disposition below,
including the absent retired paths, unchanged bucket/retention policy and five-portal
source arrays. It makes no new browser, live registry or application-store claim.
The three Harbor/Percona/API/portal entries in the
[Pending Removal ledger](legacy-tracking-for-deletion.md) remain Pending. This
CPU audit establishes the current source/caller state and records the limits of
prior validation; it does not promote a historical lane receipt to current
retirement proof or authorize deleting retained recovery data.

| Surface | Reviewed source and callers | Evidence and disposition |
|---|---|---|
| Harbor chart and Percona consumer | `chart/Chart.yaml` and `chart/Chart.lock` contain no Harbor/Percona dependency; the retired route/PV/value files and vendored archives are absent. `Cluster.Helm.phasedReleases` installs the local registry after MinIO. `Cluster.PostgresRegistry.postgresRegistry` is empty; bootstrap, readiness and storage callers consume that registry. | The replacement uses the unchanged `harbor-registry` bucket, with `KeepAll` in `Project.Config`; no bucket rename, data migration or purge is performed by this audit. Native Mac recovery verification and human release remain owned by 319.2. |
| Proprietary registry API | `HasImageRegistry`, `RegistrySubprocess`, `Clients` and `BootConfig` use the Registry v2 endpoint. Catalogue, manifest HEAD and manifest PUT builders replace the retired API; the old module is absent. | The explicit-local-settings case passed on `bac99960…` (one selected command-construction case, not a live registry or full integration-stanza pass); the source-66 result retains its original scope. |
| Admin portal | `Routes` has `/v2` without an admin label; `Web.AdminPortals`, the generated PureScript array, its five-portal test and the Playwright expected array contain no Harbor portal. | The historical [269.1 record](phase-269-registry2-migration-and-harbor-deprecation.md) reports its original 77-test browser run. This audit does not claim a new browser run or reissue a live component count. |

Current full build, code-quality and documentation checks cover their declared
source/generated-reference surfaces. The fresh lifecycle controls and archive
prove the separate generic preservation contract. Pending retirement evidence
remains explicit in the ledger; the audit changes no retained application data.
