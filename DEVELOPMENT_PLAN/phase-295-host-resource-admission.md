# Phase 295: Host resource admission

**Status**: Authoritative source
**Supersedes**: Current execution ownership for the mapped obligations; historical evidence remains scoped to its original source.
**Referenced by**: [ordered execution plan](ordered-execution-plan.md), [transfer register](ordered-plan-transfers.md), [README](README.md)
**Generated sections**: none

> **Purpose**: Engineering implementation for host resource admission in the current numerical sequence.

## Phase State

**Reopened at 295.1, blocked by 294.2.** Current-source evidence revalidation
starts at 290.3. Linux policy, cgroup and owned-child controls passed on their
original sources. During actual image assembly, independently launched guests
could jointly demand more than host RAM. The jobs lacked an atomic pre-start
reservation. An absolute occupancy check then held up work for two days after
paging subsided. The extended gates below cover the physical host, normal
launch paths and a second participant. Their selectors and structured obligations
are still absent from the executable projection. Existing scoped receipts cannot
close the revised gates.

**Retained evidence.** The Linux selections cover fourteen manifest controls,
twenty-two reader controls and five retirement controls. The `scoped-295-1-manifest.json`, `scoped-295-2-readers.json` and
`scoped-295-3-retirement.json` records in the plan’s validation directory bind
those selections to `4b68fc3d…`. Their companion selection files identify the cases and executable.
Each earlier source below passed the then-owned selections and container quality
gate. The case counts are the whole inventory across ten stanzas.

| Source | Observed inventory | Last recorded scope |
|---|---:|---|
| `2d24fcd3…` | 7,500 | Original phase closed, documentation aligned, next gate 296.1 |
| `01056c9e…` | 7,463 | Same original closure and next gate |
| `be5d2eac…` | 7,433 | Same original closure and next gate |
| `bac99960…` | 7,418 | Same original closure, including owned-family verification |
| `bbff9692…` | 7,416 | Typed phase Done, final documentation alignment still required by the receipt narrative |
| `f7ef8b89…` | Unspecified | All three original selections passed, final documentation alignment still required by the receipt narrative |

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

The original forty-one Linux controls are implemented under their reserved group and case
names. The "actual" cases read this container's real cgroup v2 ancestry, `/proc`
memory and swap, and disk free space (through the typed subprocess interpreter), and
the retirement cases run real owned children. Three scoped selections (`/Phase 295.1/`
fourteen cases, `/Phase 295.2/` twenty-two, `/Phase 295.3/` five) wrote their records
on that Linux candidate after a fresh inventory capture. This proves the VirtualBox-
or-container Linux CPU venue it ran on, not other hosts.

**Validation hardware**: macOS Apple Silicon host + linux-cpu.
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

**Status**: Blocked
**Implementation**: `src/JitML/Resources/Admission.hs`, `test/unit/AdmissionControls.hs`.
**Docs to update**: `phase-295-host-resource-admission.md`, `ordered-execution-plan.md`, `ordered-plan-transfers.md`, and the governed owners listed in this phase's Documentation Requirements.
**Blocked by**: Sprint `294.2`.
**Effort**: 2–4 engineer-days; one bounded acceptance unit.
**Validation hardware**: macOS Apple Silicon host + linux-cpu.

### Objective

The host serializes heavy work before any explicit start and charges standing guests
through their full lifecycle. Every supported launcher uses the same versioned host
state. Preserve the existing Linux manifest and typed ownership checks.

### Deliverables

- Extend `JitML.Resources.Admission` with host/guest budgets, a versioned reservation and a transactional, host-native coordinator. The host operator owns the installed arbiter, state location and participant list. jitML and HostBootstrap use thin host launch adapters. Retain explicit starts and nested task budgets. Maintain the shared host implementation with HostBootstrap and pin the participant/protocol version in jitML. The operator owns the installation and grants. If the peer adapter is unavailable, report the missing participant at the 295.3 live gate.
- Under a stable-inode lock with close-on-exec, charge a pending start before unlock. Bind the project, boot, process start identity, VM/context, policy and generation. Check identity again at dispatch. Permit one heavy operation on the host and at most one waiting ticket per project. At each job boundary give the next waiting project its FIFO turn. Support cancellation and report the holder, requested and available GiB, failing predicate and release condition.
- Register the new evidence obligations in the existing scoped selection, loader and status machinery as they are implemented. Keep the original exact-case controls; require independent structured records for the added host proofs. The old Linux-only records must refuse as complete phase evidence.
- Account host/VM/container/native/helper/compiler/observer overlap in one immutable quota policy with exclusive heavy-work ownership.
- Boundary: Single aggregate admission manifest.
- Implement this package and its independently enumerated selectable controls, including a real positive path and rejection of missing, malformed or misleading inputs.
- Update the maintained source, generated references and documentation together. Use independent fixture credentials and bounded runtime probes where applicable; preserve all original cases in the gate inventory.

### Validation

On Linux and the Mac, race two independent processes against one fitting slot;
exactly one grant may be published before either explicit launch. Prove cancellation,
FIFO handoff, duplicate/replayed request refusal and standing-VM accounting.
Use separate ledgers for host commitments and guest allocations. At the host,
sum standing and starting VM ceilings once, requested additional ceilings,
native allowances, measured host overhead and the OS/emergency reserve in bytes.
Inside each VM, fit simultaneous nodes, daemon, builder, client and helpers.
On a 64 GiB fixture with a 16 GiB reserve, 70 and 56 GiB of guest ceilings refuse
even at zero swap. A 36 GiB request leaves 12 GiB for all other charges and can
pass only if they fit. Charge known nonparticipants at their full ceilings.
Require an owner handoff whenever a request assumes a peer will stay light.
An unknown guest or incomplete required handoff must refuse.
Use real host locks and a fixture provider in this sprint; the peer integration
gate belongs to 295.3.

**Required result:** Overlapping helpers and unrelated standing load are counted; double admission or aggregate over-budget work refuses before numerical launch.

1. Run the owned selectable hermetic controls and bounded real runtime observations on the declared hardware, after publishing their exact inventory and selectors in the existing command machinery.
2. Verify a positive implementation path and independent negative controls for this work package; a fixture cannot satisfy a real-hardware or scientific assertion.
3. Pass phase-scoped documentation, generated-source, lint/build and gate-inventory checks. Planned future owners may remain unimplemented; none of their real lane records or complete aggregate suites is a prerequisite here.

Run the original Linux selection with
`jitml test jitml-unit --linux-cpu --test-options='-p "/Phase 295.1/"'`.
Publish the separate host-lock race selection and its producer in this sprint.
Retain exact cases, executable and source, host identity and the actual result.

### Remaining Work

Implement the coordinator and registration, inventory its exact new cases and
retain the real lock-race and capacity receipts alongside the original fourteen
Linux controls. Reissue the scoped status, documentation and quality gates on
the same executable source.

## Sprint 295.2: Effective quota and reserve observation

**Status**: Blocked
**Implementation**: `src/JitML/Resources/Admission.hs`, `test/unit/AdmissionControls.hs`.
**Docs to update**: `phase-295-host-resource-admission.md`, `ordered-execution-plan.md`, `ordered-plan-transfers.md`, and the governed owners listed in this phase's Documentation Requirements.
**Blocked by**: Sprint `295.1`.
**Effort**: 2–4 engineer-days; one bounded acceptance unit.
**Validation hardware**: macOS Apple Silicon host + linux-cpu.

### Objective

The Linux reader keeps its existing effective-limit and reserve checks. The Mac host
adapter observes pressure, gross paging and available capacity independently of the
guest and retains a continuous, same-boot history.

### Deliverables

- Add a Darwin host reader for Colima, standalone/alternate-home Lima, VZ, native work, pressure and swap counters. Reconcile provider and process identities, deduplicate standing guests and charge known nonparticipants. Unknown capacity or identity refuses. Sample the host before any guest inventory that can itself cause page-ins.
- Record raw inputs, page size, boot and monotonic times, occupancy, gross writes, pressure, compressor trend, disk reserve, sampling gaps and policy version. Schedule fast host reads independently of slow guest probes. Preserve old and proposed verdicts side by side.
- Specify the candidate emergency ceiling, continuity window, growth and retirement allowance from replay and bounded measurements. Carry the incident baseline across jobs. Existing absolute and probe-specific limits continue to govern trials.
- Compare actual cgroup/ancestor/VM limits and host memory/swap/disk/PID/scratch counters with the manifest using named APIs/units.
- Boundary: Effective limits and reserve readers.
- Implement this package and its independently enumerated selectable controls, including a real positive path and rejection of missing, malformed or misleading inputs.
- Update the maintained source, generated references and documentation together. Use independent fixture credentials and bounded runtime probes where applicable; preserve all original cases in the gate inventory.

### Validation

Replay the incident observations below and the passing series. Report each predicate
separately and exercise the Mac readers for real. A reset, missing page size,
sample gap, malformed counter or timeout yields an incomplete observation.
The initial trip predicate is any increase in gross swap-out bytes, computed as
the same-boot counter delta times the reported page size. It trips even during
falling occupancy. A quiet high-occupancy series
may clear only the residual predicate. Exercise warning/critical pressure, disk
failure, emergency occupancy and repeated trips. Under delayed guest-disk I/O,
the fast host observer must either meet its deadline or record reader loss.

**Required result:** Configured/observed mismatch and incomplete measurements refuse; CPU idle is diagnostic and never the sole stop predicate.

1. Run the owned selectable hermetic controls and bounded real runtime observations on the declared hardware, after publishing their exact inventory and selectors in the existing command machinery.
2. Verify a positive implementation path and independent negative controls for this work package; a fixture cannot satisfy a real-hardware or scientific assertion.
3. Pass phase-scoped documentation, generated-source, lint/build and gate-inventory checks. Planned future owners may remain unimplemented; none of their real lane records or complete aggregate suites is a prerequisite here.

Run the original Linux selection with
`jitml test jitml-unit --linux-cpu --test-options='-p "/Phase 295.2/"'`.
Publish the separate Darwin reader and replay selection and its producer in this sprint.
Retain exact cases, executable and source, host identity and the actual result.

### Remaining Work

After 295.1, implement the sampler, replay controls and versioned limits. Capture
a real Mac reader transcript and the original twenty-two Linux controls.
Record false refusals and actual sampling latency before proposing activation.

## Sprint 295.3: Bounded failure/retirement controls

**Status**: Blocked
**Implementation**: `src/JitML/Resources/Admission.hs`, `test/unit/AdmissionControls.hs`.
**Docs to update**: `phase-295-host-resource-admission.md`, `ordered-execution-plan.md`, `ordered-plan-transfers.md`, and the governed owners listed in this phase's Documentation Requirements.
**Blocked by**: Sprint `295.2`.
**Effort**: 2–4 engineer-days; one bounded acceptance unit.
**Validation hardware**: macOS Apple Silicon host + linux-cpu.

### Objective

The host grants one project a heavy turn, verifies actual launch and retirement,
and stays closed to conflicting work through a crash or uncertain stop. The
emergency path is exercised at safe fixture limits on the declared host.

### Deliverables

- Integrate real host entry points for explicit jitML VM starts, VM-backed heavy work and native heavy operations, plus the HostBootstrap gate and publish launchers. Record the tested peer version. Unknown or version-mismatched participants get no grant. Preserve Repertoire's guest scheduler if it rejoins. Later Metal and scientific consumers own their device/row acceptance.
- Supervise the grant independently of an interactive client. Keep standing VM RAM charged after launcher exit. A timeout requests reconciliation. Clean release requires actual owned task/helper/daemon-work retirement and verified provider state. Retain pre-trip, failed and post-stop samples, outstanding members and actual stop result.
- Exercise the image burst with a bounded non-scientific fixture and separate host/guest budgets. Use measured peak drawdown plus uncertainty and growth during detection and retirement. Unknown burst margin refuses scale-up.
- Apply safe fixture thresholds, growth/overshoot allowance, finite observation latency and verified owned-family stop escalation.
- Boundary: Bounded allocation and retirement.
- Implement this package and its independently enumerated selectable controls, including a real positive path and rejection of missing, malformed or misleading inputs.
- Update the maintained source, generated references and documentation together. Use independent fixture credentials and bounded runtime probes where applicable; preserve all original cases in the gate inventory.

### Validation

Race actual jitML and HostBootstrap requests on the Mac, including the peer's
gate and publish entry points. Use finite commands and lowered fixture limits.
Verify one launch, fair next turn, independent standing charges and survival
of an unrelated job. Exercise partial creation, owner death with a live guest,
PID reuse, stale generation, canceled ticket, failed stop and late daemon work.
No inspection, retry or recovery may start a guest implicitly. Demonstrate
that each normal launcher refuses an absent grant. On a measured bounded pilot
record maximum observation/stop latency, reserve for overshoot, teardown and
rollback. Enable residual admission prospectively only after these gates pass.
Use the absolute guard until then and on rollback. Exercise the stop path with
lowered fixture limits.

**Required result:** Reserve failure and safety-owner death preserve their failed observation and terminal cleanup result without exhausting the host.

1. Run the owned selectable hermetic controls and bounded real runtime observations on the declared hardware, after publishing their exact inventory and selectors in the existing command machinery.
2. Verify a positive implementation path and independent negative controls for this work package; a fixture cannot satisfy a real-hardware or scientific assertion.
3. Pass phase-scoped documentation, generated-source, lint/build and gate-inventory checks. Planned future owners may remain unimplemented; none of their real lane records or complete aggregate suites is a prerequisite here.

Run the original Linux selection with
`jitml test jitml-unit --linux-cpu --test-options='-p "/Phase 295.3/"'`.
Publish the separate two-project retirement selection and its producer in this sprint.
Retain exact cases, executable and source, host identity and the actual result.

### Remaining Work

After 295.2, wire the host adapters, run two real participants, and publish
source-, participant- and policy-bound positive, failure and recovery receipts
alongside the original five Linux retirement controls. Verify owner handoff,
rollback, scoped status, documentation and quality. Until the peer participates,
record the external blocker and use the existing conservative policy.

## Planned independently listed controls

These are the original Linux acceptance contracts. Phase State records the
implemented cases, executable inventory and source of each retained selection.
The exact group and case names remain in the Phase 290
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

The original 295.1–295.3 selections remain Linux CPU gates. The additional physical
host for this phase is macOS on Apple Silicon. Its receipts prove host reservation,
observation and retirement with safe workloads. They require neither a Metal
training run nor an NVIDIA GPU. Device-specific dispatch and numerical proofs
remain at 318 and 319. The host arbiter can be built and tested using the
existing Linux admission and owned-process primitives from completed predecessors;
it requires no future cluster, tuning, diagnostic supervisor or campaign journal.

## Host swap evidence and policy trials

The 14 December 2026 review covered jitML, Repertoire and HostBootstrap on a
64 GiB Apple Silicon Mac with 16 KiB pages. The durable semantics are in
[execution resources](../documents/engineering/execution_resources.md#shared-host-admission).
These measurements supply regression inputs and operational context. Raw logs
remain local under `.build/`.

| EST | Observation | What a replay must establish |
|---|---|---|
| 30 Nov, 11:24:32–11:25:06 | The gross swap-out counter first rose at 451.81 MiB occupied. The absolute guard tripped at 1,132.69 MiB. Later, two Repertoire restarts freed at most 8 MiB. After Shipnorth retirement the next reading fell from 1,500.31 to 169.12 MiB. | Fresh writes led the trip by about 34 seconds. Per-process compressed memory is insufficient to identify the owner of disk swap. |
| 7 Dec, successful assembly | Compressor occupancy began near 0.55 million pages and grew by about 1.53 million. Raw swap-out counters showed zero increases across 40 assembly readings and 698 live-grid readings. A separate long row run had zero increases across 4,510 readings. | Count unnecessary trips on successful jobs. A successful peak supplies a calibration observation, never a guaranteed upper bound. |
| 12 Dec, 10:53:03 | Before the 20 GiB jitML start, the free indicator was 69%, swap zero and the compressor occupied 1,131,135 pages. Four configured guest ceilings including jitML totaled 70 GiB. | Refuse for prospective capacity even at zero swap. The free indicator cannot be multiplied by physical RAM to obtain unclaimed bytes. |
| 12 Dec, 10:54:16–19 | During `docker commit`, occupancy jumped from zero to **1,366 MiB in 2.59 s**. At trip the free indicator was 38%, compressor occupancy 2,409,042 pages, Swapouts 87,024. The Docker client exited 143 and the operator stopped the VM. | Preserve the actual failed sample. Gross writes rose once in 23 readings. Both guards first saw this burst after it happened. Early protection requires a fitted pre-start and pre-assembly margin. |
| 12 Dec, 10:54:57 and 11:57:40 | After shutdown occupancy reached **1,512.12 MiB**. The retry refused before VM start at 61% free and 96,776 swap-outs. | Distinguish the trip from the post-stop high and the pre-start refusal. A client exit alone cannot certify daemon retirement. |
| 14 Dec, 17:07:46 | Occupancy was **1,312.12 MiB** with normal pressure, 79% free, 13,592 swap-ins and the same 96,776 swap-outs. Only 200 MiB had cleared in more than two days. | Use a continuous quiet series to evaluate a residual. A single snapshot cannot authorize work. |
| 14 Dec, 17:08:15–27 | After Repertoire guest inventory, immediately before its stop, occupancy was already **344.12 MiB**, with 75,600 swap-ins and 96,776 swap-outs. After shutdown it was **70.75 MiB** with 92,631 swap-ins, 102,044 swap-outs, normal pressure and 91% free. | Gross new writes were 5,268 pages (82.3 MiB) during a 273.37 MiB net decline. Most of the earlier drop preceded shutdown. Preserve both observations without attributing individual pages. |

The historical estimate of 1.28 million pages of compressor headroom at the
failed start used an onset formula inferred from an older XNU release. Gate
calibration uses measured growth and retirement latency. A five-minute continuous
normal-pressure window with zero new swap-outs and non-rising occupancy, and a
16 GiB OS/emergency reserve on this machine, are **shadow parameters**. Before
activation, fit the absolute emergency ceiling, pressure, host and guest disk
floors and burst margin, and record evidence and a policy version. On unsafe
admission, unexplained refusal or incomplete retirement, revert to the existing
1,024 MiB occupancy rule. Capacity and disk checks continue to apply.

| Participant or prior control | Review finding and handoff |
|---|---|
| jitML, 4 vCPU / 20 GiB | The 1 CPU / 3 GiB no-swap assembly container covered its own processes. Docker's daemon performed the commit. Charge the outer operation and compare image paths at [302.4](phase-302-tuning-readiness.md#sprint-3024-live-full-grid-tuning-restart). |
| Repertoire, 9 vCPU / 20 GiB | Its scheduler divides Linux work among descendants of one gate. Acceptance requests 16,384 MiB. Compose shared-memory sizing supplies no aggregate memory ceiling. Development moved to another machine. The owner authorized stopping the guest. Its Docker endpoint had zero running containers and one exited portal test. The context and socket disappeared on stop. Its roughly 98 GiB offline disk contains the populated `repertoire_check-evidence` volume. Disposition is a separate storage decision. Preserve its nine-CPU gate and nested limits if it returns. |
| HostBootstrap gate and publish | Standalone Lima listed `hbgate-linux-cpu` (8 vCPU / 16 GiB), absent from Colima's list, with a HostBootstrap checkout in the guest. Its Mac preflight compared one project's request plus 4 GiB with physical RAM. Its Python build sizer observed Linux. The 4 vCPU / 14 GiB publish profile ran during the burst and was absent at review. Only the gate remained running after Repertoire retired. Participation and stop authority require verified owners. |
| Existing safeguards | The removed August draft (`fdc6549`) recorded no participating applications and its rendezvous was absent. The personal memguard's last heartbeat preceded the 9 December reboot and its defaults exempt VM processes. The earlier native compressor incidents still require native family limits. A guest scheduler, presumed balloon return or heartbeat supplies no host grant. |

With the example reserve, 70 GiB of guest ceilings exceeds the available 48 GiB
by 22 GiB. After the publish VM left, 56 GiB still exceeded it by 8 GiB. After
Repertoire stopped, the gate plus jitML would leave 12 GiB for overhead and
native work. Each case still needs an exclusive turn and fresh pressure/disk
checks. Retire a finished guest through its owner, qualify a smaller profile
against actual compiler/node/helper requirements, or place the job elsewhere.

The copied operators generally used 20% free, 1,024 MiB swap used, 100 GiB host
disk and 15 GiB guest disk. Of 1,112 retained Python files with a literal named
jitML start, 890 had the labelled earlier check and 166 had no preceding
`vm.swapusage` literal. Those are static counts across historical copies.
`reissue4b68/master.py` actually starts the VM before its guard. The 900 MiB
waiters were stopped at the owner's request. One targeted stale source and
deleted working receipts. [Removal and replacement ownership](legacy-tracking-for-deletion.md#validation-refactor-removals)

Local replay sources include `.build/phase303/epoch4e4a4461/phase302/sprint4/attempt1-swap-abort/live-run/`,
`.build/phase303/epoch2d24fcd3/phase302/sprint4/`, the `attempt1` and `attempt2`
image-operator receipts under `.build/phase303/epoch4b68fc3d/phase302/sprint4/`,
and `.build/phase304/exploration-repair/rows-attempt29/`. Repertoire's
`054187d` records the peer gate in `documents/gate.md`,
`src/repertoire_cli/checks/native_admission.py` and `compose.yaml`.
HostBootstrap's `69959be` records its sizing in
`documents/engineering/resource_budgeting.md` and `hostbootstrap/resources.py`,
with the publish profile in `DEVELOPMENT_PLAN/phase-23-base-image-and-warm-store.md`.
Use small
sanitized counter-series fixtures with declared units and timing for repeatable
tests on a clean checkout. Retain native pilot receipts separately. [Apple memory measurements](https://support.apple.com/guide/activity-monitor/view-memory-usage-actmntr1004/mac) · [Apple guest balloon semantics](https://developer.apple.com/documentation/virtualization/vzvirtiotraditionalmemoryballoondevice/targetvirtualmachinememorysize)
