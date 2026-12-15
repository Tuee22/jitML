# Execution Resources

**Status**: Authoritative source
**Canonical contracts**: execution-resources
**Supersedes**: N/A
**Referenced by**: [engineering index](README.md), [validation execution](validation_execution.md), [run contract](run_contract.md), [cluster topology](cluster_topology.md), [plan standards](../../DEVELOPMENT_PLAN/development_plan_standards.md)
**Generated sections**: none

> **Purpose**: Define whole-host resource admission, process ownership, measurement and retirement for builds, diagnostics, training and qualification.

## TL;DR

**Target.** One explicit admission owns one heavy workload on a host. Admission accounts for
its native processes, VM, containers, helpers, compilers and observers together.
Configured limits are compared with actual runtime limits before numerical work.
Incomplete safety observations do not count as healthy reserves. CPU idle is
diagnostic; quotas and memory, swap, disk and monitoring constraints are enforced.

## Current Status

**Implemented boundary.** The repository has typed cluster resource profiles,
bounded Compose configurations and scoped operational guards. Container limits
do not constrain native Haskell/Metal processes, a separate image builder or an
interactive terminal client. Personal host guards are external emergency tools,
not repository qualification evidence.

The common admission code observes Linux cgroups and procfs. On macOS, the
maintained VM probes enforce their own reserves. Local operators also use
absolute host swap occupancy. These paths do not exchange a host reservation
with other projects. Darwin manages a single swap pool. Guest swap limits
constrain guest processes and provide no per-project allowance on the Mac.

The generic dispatch API in `JitML.Plan.NativeDispatch`, owned by
[Phase 298](../../DEVELOPMENT_PLAN/phase-298-portable-workload-placement.md), binds
the workload/device, source identity, admitted token, policy, exact owned family
and issued generation. Binding refuses blank required fields and revalidates the resource policy. Neither an older nor a future generation resolves. Its
native budget rejects negative allocation, capacity and retirement values while
counting heap, footprint, output, VM, observer and retirement bytes together.
`guardDispatch` verifies the actual family and kernel ownership before applying
the bound memory policy. It retires that family on an exceeded quota or a
missing/malformed resource observation, with a distinct reader-refusal result;
an unrelated family cannot be signalled. CPU idleness remains diagnostic. This
generic Linux boundary does not certify the native Metal/NVIDIA adapter or a
complete daemon delivery path; their real acceptance remains with the ordered
platform owners.

The Phase 299 diagnostic watchdog keeps its launch deadline and manifest fixed
while observers reconnect. Actual owner/reader loss closes only its bound
worker family; its receipt retains the failed kernel reading and actual stop,
independently of the worker exit and capture state. The polling interval must
be positive and no greater than the admitted row deadline; a shorter outer
watch is refused. This runtime boundary is described in
[validation execution](validation_execution.md#diagnostic-supervision-boundary).

**Target.** [Host resource admission](../../DEVELOPMENT_PLAN/phase-295-host-resource-admission.md)
owns the shared grant, Darwin observations and witnessed retirement at the Mac
operator boundary. Native device dispatch consumes that contract at its platform
owner. The original unified admission, whole-family supervision and failure controls
below are obligations of reopened [Phase 29](../../DEVELOPMENT_PLAN/phase-29-dhall-cluster-resource-profile-kind-node-cap-and-host-ram-pr.md),
[Phase 43](../../DEVELOPMENT_PLAN/phase-43-live-cluster-lifecycle-and-publication-truth.md),
[Phase 51](../../DEVELOPMENT_PLAN/phase-51-per-pod-resource-limits-and-right-sized-replicas-from-the-dh.md),
[Phase 64](../../DEVELOPMENT_PLAN/phase-64-workload-placement-planner-and-apple-host-workload-dispatch.md)
and [Phase 160](../../DEVELOPMENT_PLAN/phase-160-functional-core-live-workflow-interpreter.md).
These target rules do not claim that the current runner enforces them or that
software can prevent every kernel panic. The [ordered development plan](../../DEVELOPMENT_PLAN/README.md#validation-foundation-refactor)
resolves current owners and transfers from superseded phase IDs; the older
references above retain contract provenance, not a second execution order.
Status and validation receipts belong to that plan.

## Scope and Authority

This document owns resource semantics. [Cluster topology](cluster_topology.md)
owns profile/node/pod arithmetic; [validation execution](validation_execution.md)
owns the durable supervisor; [run contract](run_contract.md) owns evidence and
admission. A resource refusal is not a scientific non-convergence verdict.

No absent shared protocol or unverified lock mechanism supplies admission.
Cross-project coordination requires an implemented, versioned protocol with
explicit participants and verified ownership; until then the operator refuses
incompatible heavy work instead of assuming another project has reserved space.

### Shared host admission

**Target.** Participating launchers use one host-native arbiter, policy version
and local state directory installed by the host operator. The shared implementation
belongs in the HostBootstrap host layer. jitML owns its consumer, observations
and admission evidence. Its operators and the HostBootstrap gate and publish
launchers use the same installation. A returning
participant registers before it can rely on a turn. The VM start remains an
explicit operator action. Queries, queued requests and recovery have no start
authority.

Admission checks two budgets. At the host, the sum of running and starting VM
ceilings, newly requested VM ceilings, native work, host-side overhead, and the
OS and emergency reserve must fit physical RAM. Count each VM once. Inside it,
fit nodes, daemon, builder, client and overlapping helpers into its ceiling.
Sample host counters before querying guests. Reconcile named Colima profiles,
standalone and alternate-home Lima guests, VZ instances and native families.
Unknown ownership or unbounded demand refuses a grant. Charge a known
nonparticipant in full and require its owner's handoff if the fit assumes it
will stay light. Guest free memory and host CPU idleness release no reservation.

Under a short lock on a stable host inode, reconcile capacity and publish the
reservation before an explicit launch. Mark the lock descriptor close-on-exec
and update separate state atomically. The manifest identifies project, operation,
generation, boot, policy, VM/provider/context or native family, and ceilings.
Verify actual identity and limits again before dispatch. A start request in
Linux goes through its host launcher. Standing guest RAM stays charged after
its launcher exits. On owner loss, partial start, reboot or failed cleanup,
reconcile boot, PID and start identity, provider state and outstanding work.
An uncertain release stays charged. Only an owner with verified identities
may retire its family.

Serve one finite heavy operation per turn in FIFO project order, with at most
one pending ticket per project. Nested helpers use the parent's allowance.
At a job boundary a waiting peer precedes the previous owner's next heavy job.
Cancellation withdraws its ticket. A refusal identifies the holder, requested
and available capacity, failing predicate or reader, and release condition.

## Target Admission Contract

The owner obtains exclusive heavy-workload admission before starting a build,
test, experiment or training family. Nested helpers consume its declared budget;
they do not obtain a second independent allowance. An agent cannot bypass this
through native `nohup`, an interactive pane, or a copied launcher.

The immutable execution manifest declares:

| Domain | Required admission and observation |
|---|---|
| Host | Total memory/commit accounting, pressure, swap policy, free disk, reserved emergency capacity, unrelated standing load |
| VM | Named profile, configured CPU/memory/disk, actual identity and lifecycle owner |
| Container/node | Actual quota, memory, effective ancestor swap limit, PID and scratch/output limits; OOM/limit counters |
| Native family | Executable and process identities, runtime heap and CPU budget, measured footprint including relevant native/GPU allocations |
| Helpers/compiler | Transient overlap and scratch usage, included in the parent's aggregate allowance |
| Observer | Agent, terminal/multiplexer and monitoring costs counted in host reserve; lifetime independent of execution authority |

One configuration generates requested quotas and expected runtime comparisons.
A configured value is not proof that the OS applied it. The owner verifies
actual limits and process-family containment before releasing numerical work.
A compiler's `+RTS -M` does not cap the program it builds. Each Haskell child
must expose and apply its own runtime cap; the heap cap supplements whole-process
measurement rather than replacing it. Unbounded diagnostics are refused.

## Measurement Semantics

**Darwin target.** Record boot identity, monotonic observation time, kernel
pressure level, free indicator, compressor pages, page size and cumulative
swap-ins/outs from the host, swap bytes used/total and free disk on the relevant
volume. Gross write bytes equal the change in `vm_stat` Swapouts times its
reported page size over a continuous same-boot interval. Occupancy can fall
while writes rise. None of these counters identifies a page's project. Treat
missing, reset, stale or malformed observations as incomplete. Run the fast
host sampler independently of slow guest-disk probes.

Pressure warnings, active paging, inadequate fit or disk reserve refuse a
start. Measure compressor growth, uncertainty and maximum sample-plus-retire
latency before admitting a burst-prone step. During a grant, new writes or
pressure/reserve failure close admission and trigger bounded owned retirement.
A distinct reader failure retains its own cause. The host incident record
survives job boundaries. A quiet residual can clear the occupancy predicate
only under a prospectively adopted policy with a measured emergency ceiling,
continuous quiet window and all other reserves passing. Repeated trips require
a revised fit or owner review. The existing absolute guard governs shadow
evaluation and is the rollback policy. [Rollout and incident controls](../../DEVELOPMENT_PLAN/phase-295-host-resource-admission.md#host-swap-evidence-and-policy-trials)

Measurements name the API/counter, units, timestamp, scope and uncertainty.
RSS, live Haskell heap, physical footprint and compressed accounting are
distinct values. Do not sum shared RSS as unique physical memory.
On macOS `top`'s `MEM` is physical footprint; adding compressed memory to it
again is not valid footprint accounting. A fallback that cannot observe the
required quantity reports an incomplete observation, not a passing reserve.

Native Metal executes on the host through the fixed bridge. Its resource
allowance includes host/native allocations and GPU/unified-memory accounting
where measurable. No VM allowance is presented as a native hard limit.

On a platform without a verified aggregate native memory ceiling, admission
requires bounded work, measured allocation growth, maximum observation and
retirement latency, and a reserve sufficient for the resulting overshoot.
Unknown growth or insufficient observation means scaling is not admitted.
A small warmup is not proof of a long SAC run's steady-state memory use.

A durable workload launched outside a multiplexer still shares the host with
its client. Heavy work unrelated to psmux acceptance uses headless bounded logs
without an attached psmux client. This is an observer-isolation policy, not a
claim to repair psmux. Native psmux acceptance
remains owned by the relevant sibling project.

## Enforcement and Retirement

CPU quotas remain explicit. Low CPU idle alone never delays, pauses or stops a
workload. Memory, swap, disk, PID, scratch/output limits and the availability of
required safety measurements remain enforced.

The manifest supplies task-specific finite observation and execution windows.
A short startup timer cannot replace a scientific deadline. Deadline changes
are prospective operational-policy changes; they cannot silently alter epochs,
examples, seeds, learning predicates or measured scientific counters.

A failed reserve records the failed sample when available, the predicate and
owned identities. An incomplete reader records its error and last observation
age; the last passing sample never substitutes for the missing failed sample.
Both conditions block launch or trigger bounded retirement of owned work.

Retirement attempts orderly cancellation, then bounded escalation against
verified owned identities. It records primary failure, secondary capture/cleanup
failures, surviving processes, preservation and final stop result. It neither
kills unrelated programs by name nor continues because a terminal is protected.
Observer loss is handled by the execution contract; safety-owner loss must not
leave uncontrolled numerical children.

The Linux owned-family verifier requires the exact launch PID and private token
read from the live process environment. Kernel start time is diagnostic only.
An `exec` transition can temporarily expose an empty `/proc/<pid>/environ` while
the same owned process remains alive. Verification retries only an empty read,
up to ten reads separated by at most nine one-millisecond waits; success still
requires a nonempty read containing the exact token. A nonempty wrong token,
unreadable process or persistently empty environment refuses ownership. The
bounded observation does not authorize signalling an unrelated process.

## Explicit VM and Storage Lifecycle

VM start and stop are separate explicit operator actions. They are not side
effects of a test/build command or login/boot startup. The selected named profile
and context are recorded; a generic VM is not an automatic fallback.

Compiler scratch, caches, raw capture and archives use bounded disk-backed,
ignored homes. Host free space, packed archives and unpacked node storage have
separate allocations. Limits and helper overlap are checked before snapshot,
image import and restoration. Recovery data is retained until its replacement
and restoration have been verified; a documentation refactor authorizes no purge.
After terminal queries, preservation and owned helper retirement, the VM is
explicitly stopped. Analysis does not keep it idle.

### Explicit lifecycle probe budgets

Each explicit operator mode first runs its own hermetic controls in one bounded
Linux project-image helper, with the current bootstrap sources mounted read-only
and networking disabled. Helper admission runs nine controls; preservation runs
eight. A failure prevents that mode's live actions, and the command streams and
actual immutable control-image ID are retained. Earlier helper admission does
not execute the later preservation controls.

[Phase 296](../../DEVELOPMENT_PLAN/phase-296-lifecycle-preservation.md) owns the
explicit operator probe and its current validation. Its helpers receive 0.5 CPU,
512 MiB memory with no swap, 64 PIDs and a 64 MiB `/tmp` tmpfs. Docker inspection
precedes start; the helper reads its effective cgroup limits before doing work.
The helper-only observation uses an immutable ID of the cached `jitml:local`
image and refuses an absent image without a build or pull. The snapshot probe
prepares its pinned small helper image explicitly, bounds its packed host archive
to 128 MiB and unpacked image to 64 MiB, then imports that exact ID into the
throwaway VM. These are separate allocations from the recovery archive's 1 MiB.

The throwaway profile `jitml-probe` has 2 CPU, 4 GiB RAM and separate 20 GiB root
and data disks, with Kubernetes, mount inotify and context activation disabled.
Actual guest CPU, memory, disks and context socket are checked. Admission retains
20% host memory plus the new VM allocation, at most 1 GiB swap use and 100 GiB
host disk free plus both new disks. An incomplete reader and a failed reserve are
distinct retained failures. CPU idleness is diagnostic. Body and cleanup have
finite windows, and a successful complete lifecycle must finish within 600 seconds.
Raw attempts, original recovery data and failed cleanup observations remain under
ignored `.build/runtime/vm-lifecycle/`. A failed preservation proof stops the VM
and retains its data instead of deleting the only original.

## VirtualBox VM: Linux CPU Only

A host may supply Linux CPU validation through an explicitly created, dedicated
jitML VirtualBox VM. Declare and verify its CPU, RAM and storage allocation
against the complete workload: Linux services, Docker containers, Kind nodes,
helpers, compiler scratch, output and retained data. Include the host's own
reserve and the VM's actual memory and disk behavior in admission. A VM name
alone is not proof of exclusive resource ownership or effective quotas.

Install and verify all needed Linux dependencies inside the VM, including
Docker/Compose, Kind and the required toolchain. Start and stop the VM and
owned workloads explicitly. Share the repository from the host into the VM and
use that shared worktree, because agents cannot publish a detached clone through
Git push. Preserve human-only staging, commit and push authority.

Use `--linux-cpu` only. jitML performs no NVIDIA/CUDA work or GPU pass-through in
the VM. Keep the existing Mac and native Linux NVIDIA venues for their declared
hardware phases. A VirtualBox result proves Linux CPU behavior on that recorded
venue; no host-filesystem portability proof is required, and native Windows
behavior is not claimed. A missing current hardware set stops its phase in
numerical order rather than turning another venue's pass into equivalent
evidence.

## Generated Output Roots

`JitML.Generated.Producers` registers default checkout namespaces and explicit
selectors for configured, caller-selected, system-temporary and tool-controlled
roots. Dollar-prefixed labels below are selectors, not paths to create. They do
not cover arbitrary paths in the literal `.build` source scan. External ROMs and
user-supplied datasets are inputs, not generated names.

The producer control invokes real local writers and reads their actual outputs.
Synchronous `...Observed` variants report a staging path after its bytes are
written and a published path after rename/link; existing entry points use the
same implementation with a no-op observer. The control reads the live files,
records byte counts, digests and modes, verifies final readback, and measures the
longest observed full path (UTF-16 units including NUL) and component. These are
sampled lengths on the selected Linux filesystem, not universal maxima or a
Windows host-filesystem proof. The existing guard's path findings remain advisory.

| Root or selector | Kind/exposure | Temporary ownership and observation boundary |
|---|---|---|
| `.build/runtime` | runtime, ignored local | validation records and sidecars; actual random same-directory `.tmp` names and final readback |
| `.build/jit` | cache, ignored local | manifest `.tmp` and final manifest readback; rendered source variants do not prove GPU compilation |
| `.build/jit-scratch` | compiler scratch, ignored local | unsupported tool-controlled intermediates; selected native toolchains own their layout |
| `.build/jit-src` | rendered source, ignored local | actual `<file>.<pid>.<unique>.tmp` names for CPU, CUDA and Metal renderings, both kinds; GPU execution is not claimed |
| `.build/conf` | build, ignored local | bounded bootstrap materialization, including nested generated chart/configuration files |
| `.build/host` | native bridge, ignored local | unsupported here; actual native bridge output belongs to the Apple hardware owner, 319 |
| `.build/checkpoints` | checkpoint objects, ignored local | actual `.jitml-object.tmp` files, hard-link publication, exact redelivery and conflicting-byte refusal |
| `.build/native-parent-attempts` | native attempt slots, ignored local | declared protocol namespace; the path inventory claims no acquisition or qualification output |
| `.build/jitml.kubeconfig` | credentials, ignored local | unsupported Kind-controlled creation; no cluster is launched by the inventory |
| `.build/reference` | downloads, ignored local | unsupported external reference/archive content; each pinned input has its own contract |
| `.data` | dataset/snapshot home | bounded filesystem MinIO object and pointer writers, actual random temporary names, readback and stale-CAS refusal; this is not live MinIO or snapshot restoration |
| `dist-newstyle` | third-party build, ignored local | unsupported Cabal-controlled layout and arbitrary user roots |
| `$TMPDIR` | environment-selected temporary home | actual subprocess stdout/stderr while an owned child holds them open; real MinIOSubprocess payload/response files observed by a fixture curl transport, then verified removed |
| `$OUTPUT_ROOT` | caller-selected output | checkpoint, validation and sidecar writers at an explicit root outside the fixture checkout; real failed publication preserves the blocker and cleans its staging file |
| `$CACHE_DIR` | configured cache home | actual rendered sources and cache manifest under a nondefault Unicode-containing root |
| `$DATA_DIR` | configured data home | bounded controlled-key filesystem writes are observed above; arbitrary external dataset contents/root lengths remain unsupported |
| `$GENERATED_PATHS` | registered generated source | actual registered renderer, staging/final bytes and second-pass no-op; Paths/Registry retain ownership of the targets |
| `web/.spago` | tool-controlled dependencies | unsupported arbitrary Spago dependency names/root lengths |
| `web/output` | tool-controlled modules | unsupported PureScript module layout on arbitrary host roots |
| `web/dist` | tool-controlled bundle | unsupported Spago/esbuild intermediates on arbitrary host roots |
| `node_modules` | tool-controlled dependencies | Node tools can choose their own prefix and dependency names |
| `test-results` | tool-controlled diagnostics | Playwright can choose an external output root; its tool-controlled names are not a host-portability claim |

The independently enumerated producer families and their live observations are
retained locally in `.build/runtime/generated-producers/observations.json` by the
owned control. Empty coverage, missing live staging/final observations and
mismatched readback fail the control. This local diagnostic is not an admitted
scientific artifact. Phase 292 retains its source-bound selected-control record
and exact-case receipt through the existing validation machinery.

## Validation

The reopened owners supply controlled fixtures for stale/missing observations,
actual-limit mismatch, aggregate over-budget admission, bounded allocation,
output/disk refusal, owned-family cancellation, helper overlap, observer growth
and safety-owner death. Trigger fixture thresholds below safe host reserves;
do not deliberately exhaust the host to test panic prevention.

Run through existing supported commands after the implementation is present and
its explicitly started runtime is admitted:

```bash
# Example: container checks; Compose budgets/context come from the admitted manifest.
docker --context colima-jitml compose -f compose.yaml -f compose.vm-bounded.yaml run --rm jitml jitml test jitml-unit --linux-cpu
docker --context colima-jitml compose -f compose.yaml -f compose.vm-bounded.yaml run --rm jitml jitml docs check
docker --context colima-jitml compose -f compose.yaml -f compose.vm-bounded.yaml run --rm jitml jitml check-code
```

Targeted controls run first under the [incremental rule](../../DEVELOPMENT_PLAN/development_plan_standards.md#o-incremental-readiness-and-complete-qualification-campaigns).
Native process controls run on the real host; final Metal/CUDA proof belongs to
its hardware owner. A successful fixture proves its named containment behavior,
not scientific readiness or immunity to unresolved OS faults.
