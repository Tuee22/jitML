# Daemon Architecture

**Status**: Authoritative source
**Canonical contracts**: daemon-architecture
**Supersedes**: N/A
**Referenced by**: README.md, ../documentation_standards.md, [legacy-to-new phase map](../../DEVELOPMENT_PLAN/README.md#legacy-to-new-phase-map), [Phase 60](../../DEVELOPMENT_PLAN/phase-60-typed-dhall-runconfig-and-bootconfig-mounted-worker-dispatch.md), [Phase 67](../../DEVELOPMENT_PLAN/phase-67-one-binary-engine-coordinator-webapp-role-model.md), [Phase 69](../../DEVELOPMENT_PLAN/phase-69-one-numerical-worker-per-kubernetes-node.md), [Phase 71](../../DEVELOPMENT_PLAN/phase-71-receipt-bound-delivery-and-total-settlement.md), ../../DEVELOPMENT_PLAN/phase-262-contract-driven-live-execution-browser-and-playwright.md, ../../DEVELOPMENT_PLAN/phase-272-apple-integration-e2e-and-attestation.md, cluster_topology.md, haskell_code_guide.md, jit_codegen_architecture.md, purescript_frontend.md, training_workloads.md, durable_state_dsl.md, run_contract.md
**Generated sections**: daemon.surface

> **Purpose**: Project-specific `jitml service` daemon architecture — the
> service-not-host-service unification, BootConfig / LiveConfig, hot reload,
> health endpoints, structured logging, recoverable vs fatal errors,
> capability classes, retry policy, and at-least-once Pulsar consumer.

## Current Status

The daemon roles, capability separation, at-least-once settlement, and Apple
host/cluster split are implemented. The checked-in Kind topology now supplies
one worker and Phase 53 closed the single-instance platform rollout. Phase 69
closed the profile-driven Linux Engine count, and Phase 262 is Done. Mutable
phase ownership is intentionally kept in the authoritative plan rather than
duplicated here; the current status is
[DEVELOPMENT_PLAN/README.md](../../DEVELOPMENT_PLAN/README.md#closure-status).

The target local profile has one clustered Linux Engine, one clustered
Coordinator, and one worker node. An operator may still select any positive
worker count; the placement invariant and Pulsar at-least-once contract apply,
but jitML does not require an explicit multi-worker or node-failover acceptance
lane.

**Durable-state topic family (Sprint 5.15):** the logical Pulsar topic family is
declared by the durable-state registry and held consistent with the per-substrate
routing in `JitML.Coordinator.Topology` by a `jitml-unit` anti-drift test
(`topologyLogicalNames`). See [durable_state_dsl.md](durable_state_dsl.md).

Worker configuration follows the
[raw-to-validated run boundary](run_contract.md#raw-and-validated-boundaries): a
mounted versioned Dhall DTO is authoritative input. Supervised, Tune, and
AlphaZero transports carry only a canonical resolved plan, its content-derived
`PlanId`, and the operational Pulsar endpoint. Their loaders re-refine and
reject malformed, non-canonical, version-incompatible, or identity-mismatched
input before effects. Traditional `RlRunConfig` follows the same boundary with
a canonical `CompiledRlPlan` transport and content-derived id. Its experiment
hash, optional ROM path, and Pulsar endpoint are operational fields rather than
duplicate semantic budgets. Mounted RL workers reject `--seed` and `--algorithm`
instead of treating those flags as a post-validation semantic source. Apple
host execution and Linux RunConfig rendering share one pure `StartRLRun` plan
adapter whose vector-environment input is explicit, not read from host process
environment.

## Worker Publication

`WorkerPublication.resolveWorkerLiveContext` uses a mounted service BootConfig
when present; otherwise it consults the host's cluster-publication file. A
present but unreadable or invalid source fails instead of falling back to an
offline or different endpoint. Only absence of both sources permits local-only
operation. These resolved coordinates identify configured services; they do
not prove live readiness, source identity or device execution.

## Service Daemon Model

There is **one CLI verb for the daemon — `jitml service` — parameterised
entirely by its Dhall config**. No separate `host-service` verb. The Dhall
declares `substrate`, `residency`, `inferenceMode`, and host-side connection
info when `residency = Host`.

| Substrate | Daemon topology | Dhall configs |
|-----------|-----------------|----------------|
| `apple-silicon` | one clustered Coordinator plus one host Engine; clustered Engine replicas are zero | Coordinator ConfigMap from the materialized cluster config (`Cluster + ForwardToHost`) + host Engine file `./.build/conf/host/apple-silicon.dhall` (`Host + SelfInference`) |
| `linux-cpu` | one clustered Engine replica plus one clustered Coordinator | Separate Engine and Coordinator ConfigMaps derived from `./.build/conf/cluster/linux-cpu.dhall` (`Cluster + SelfInference`) |
| `linux-cuda` | one clustered Engine replica plus one clustered Coordinator | Separate Engine and Coordinator ConfigMaps derived from `./.build/conf/cluster/linux-cuda.dhall` (`Cluster + SelfInference`) |

The clustered Engine and Coordinator Deployments are **stateless** — durable
state lives in MinIO and Pulsar exclusively. Required Engine pod anti-affinity at
`topologyKey: kubernetes.io/hostname` enforces scoped numerical worker
cardinality. The default Linux profile runs one Engine replica on its one worker,
with `jitml.compute="true"` and `jitml.compute-scope="service"`. Daemon-spawned
Linux Training/RL/Tune Jobs carry `jitml.compute="true"` and
`jitml.compute-scope="workload"`. Service replicas and workload Jobs each match
their own scope in required hostname anti-affinity and hard topology spread, so
an operator-selected expanded service profile and transient workload execution
do not deadlock each other. The single Coordinator is explicitly non-compute, uses its own
ServiceAccount, and owns namespace-scoped Job, per-run ConfigMap, and `pods/exec`
permissions; the Engine ServiceAccount has no workload-mutation Role. Apple Silicon's
Coordinator is the only clustered command daemon and host Metal work runs in
the host Engine. `maxSurge: 0` /
`maxUnavailable: 1` keeps rolling updates from temporarily exceeding compute
cardinality. 2026-05-23 live Linux CUDA validation historically proved the CUDA
RuntimeClass path against the compact topology; the current renderer preserves
that path on CUDA workers by rendering `runtimeClassName: nvidia`,
`NVIDIA_VISIBLE_DEVICES=all`, and
`NVIDIA_DRIVER_CAPABILITIES=compute,utility`. The prior replicated live
revalidation owned by Phase `15` Sprint `15.22` and Phase `16` Sprint `16.14`
is retained historical evidence and is not closure evidence for the target
cardinality.

Engine subscriptions use Pulsar `Failover`, not `Shared`. With an intentionally
expanded Engine count, one consumer is active and the others are standby;
throughput is not distributed across replicas by this subscription type.
Redelivery, application deduplication, receipt-bound settlement, and total drain
remain at-least-once regardless of the replica count. This is a delivery
semantic, not a platform high-availability guarantee.

Daemon diagnostics use the conjunctive selector
`app in (jitml-service,jitml-coordinator),jitml.role in (engine,coordinator)`.
The `app` clause restricts collection to the two daemon Deployments and the
`jitml.role` clause retains both command roles. Selecting only
`jitml.role=engine` is invalid because daemon-dispatched workload Jobs also
carry that execution-role label and may still be pending or
`ContainerCreating` when diagnostics are gathered.
Live Apple Silicon validation on 2026-05-23 historically completed
`./bootstrap/apple-silicon.sh up`, then ran the generated host Dhall through
`jitml service --consume-once 0` and acquired the
`inference.command.apple-silicon` subscription as `jitml-host`; the current host
plan also acquires the three workload host-command subscriptions and probes only
its Engine-owned MinIO capability.
Sprint `5.11` extends this two-daemon Apple topology from inference-only RPC to
Metal-backed Training/RL/Tune starts. The clustered Apple daemon remains the
orchestrator and owner of public substrate command topics; it does not render
Kubernetes Jobs for Apple work that needs `MlpDevice`/Metal execution, because
those Jobs run in Linux pods. Instead it plans such work as a host-resident
command carried by `training.host-command.apple-silicon`,
`tune.host-command.apple-silicon`, or `rl.host-command.apple-silicon`, with the
normal domain event topics used for completion.
See [cluster_topology.md → `jitml-service` Deployment, Not StatefulSet](cluster_topology.md#jitml-service-deployment-not-statefulset).

## Lifecycle

Target daemon lifecycle per doctrine `Long-Running Daemons in the Same Binary`:

```
load → prereq → acquire → ready → serve → drain → exit
```

| Phase | Behaviour |
|-------|-----------|
| `load` | Read `BootConfig` Dhall; resolve and SHA-hash; resolve `LiveConfig`. |
| `prereq` | Reconcile the prerequisite DAG via `reconcilePrerequisites`. |
| `acquire` | Acquire the role-specific capability profile and HTTP listener. Coordinator reconciles the exact topology-derived topic family through its retry policy before opening placement consumers; Engine opens only its compute consumers. On the Apple host, Engine first probes the host OS Metal runtime and fixed jitML Metal bridge, records `apple_metal_acquire`, and fails closed before subscribing if either is unavailable. It does not start Tart, run SwiftPM, unlock keychains, or depend on GUI-session state. |
| `ready` | `/readyz` flips to `200`. |
| `serve` | Process commands at-least-once until SIGTERM / SIGINT / SIGHUP-to-restart-required-field. |
| `drain` | Stop accepting new commands; finish in-flight; flush TensorBoard shards; final checkpoint flush. |
| `exit` | Release capabilities; close logger. |

This is the process lifecycle of the long-running daemon. Individual work
requests use the separate placement/evidence lifecycle in
[Typed Run Contract → Lifecycle State Machine](run_contract.md#lifecycle-state-machine);
daemon readiness does not constitute workload completion.

The implementation exposes these phases through a closed daemon state, renders
summaries, starts the in-binary HTTP listener, and derives readiness from the
evidence held by `Starting`, `Ready`, `Degraded`, and `Draining`. Coordinator
readiness additionally requires opaque exact-topic-family evidence before any
consumer connection or client probe can advance the state. POSIX drain keeps
the readiness endpoint available as `503` while in-flight consumer work settles,
then closes the listener and releases resources. Lifecycle and consumer
transitions emit filtered structured JSON on stderr.

Runtime hardening order is part of the daemon contract: POSIX signal handling,
readiness transitions, and graceful drain land before real Pulsar/MinIO/registry/
kubectl clients. The current local runner implements the signal/control surface
in `JitML.Service.Signal` and drops readiness when drain begins, so shutdown
semantics are deterministic before the daemon starts mutating external services.
The production `jitml` executable is linked with the threaded RTS; the
daemon-lifecycle stanza proves that capability against the actual built binary
with `+RTS -N1`. The shared HTTP listener masks the accepted-socket ownership
handoff into its connection thread. Server-push WebSocket routes race their
scoped handler against a read-side peer close/EOF watcher, so a quiet browser
disconnect cancels and joins the handler before the socket closes and cannot
retain its Pulsar subprocess, transcript files, or owned subscription.

## BootConfig and LiveConfig

`BootConfig` (start-time only; restart-required field changes force a full
restart):

| Field | Type | Purpose |
|-------|------|---------|
| `activeRole` | `Role` | `Engine \| Coordinator \| Webapp`; selects a disjoint subscription, probe, capability, and RBAC profile |
| `substrate` | `Substrate` | `apple-silicon \| linux-cpu \| linux-cuda` |
| `residency` | `Residency` | `Cluster \| Host` |
| `inferenceMode` | `InferenceMode` | `SelfInference \| ForwardToHost` |
| `pulsarServiceUrl` | `Text` | Pulsar broker URL |
| `pulsarAdminUrl` | `Text` | Pulsar admin URL |
| `minioEndpoint` | `Text` | MinIO S3 endpoint |
| `imageRegistry` | `Text` | Image-registry repository prefix, e.g. `registry.platform.svc.cluster.local:5000/library` in-cluster or `127.0.0.1:<edge-port>/library` from the host |
| `httpListener` | `Optional HttpListener` | None when `residency = Host` |
| `webappPulsarWsUrl` | `Optional Text` | Non-empty and present only for `activeRole = Webapp` |

`LiveConfig` (hot-reloadable on SIGHUP):

| Field | Type | Purpose |
|-------|------|---------|
| `logLevel` | `LogLevel` | Dynamic minimum level for the structured stderr sink |
| `retryPolicy` | `RetryPolicy` | Dynamic total-attempt/backoff or deadline policy for retryable daemon actions and Coordinator topic reconcile |
| `inferenceBatchSize` | positive `Natural` | Maximum compatible inference deliveries admitted to one batch |
| `inferenceMaxLatencyMillis` | positive `Natural` | Admission-to-handler/publication-entry monotonic latency budget for an inference batch |
| `dedupCacheSize` | `Natural` | Per-domain at-least-once dedup cache capacity |
| `dedupCacheTtlSeconds` | `Natural` | Target per-domain dedup entry lifetime |
| `drainDeadlineSeconds` | `Natural` | Graceful shutdown budget before forced exit |

Every accepted LiveConfig field has a live operational reader. Log emission
reads the atomic snapshot for every event; dispatch reads retry policy for every
command; the first delivery of each inference batch captures the current size
and latency policy; router reconfiguration reads dedup bounds; and shutdown plus
Apple-host registry drain read the current deadline. A reload affects subsequent
events, dispatches, batch admissions, and drain, but never mutates an already
admitted batch window.

The Dhall schemas at `dhall/service/{BootConfig,LiveConfig}.dhall` are present
for the current surface. `JitML.Service.BootConfig.loadBootConfig` uses
`Dhall.inputFile` for explicit `jitml service --config` files, then refines the
cross-field topology before a runtime can be built. Linux CPU/CUDA accept only
`Cluster + SelfInference`; Apple Silicon accepts `Cluster + ForwardToHost` or
the host Engine's `Host + SelfInference`. Host residency is Engine-only and has
no listener; cluster residency requires a non-empty listener with a port in
`1..65535`; the Webapp alone requires and owns `webappPulsarWsUrl`. Oversized
Dhall `Natural` ports are rejected before conversion to `Int`.

Role selection is exhaustive before runtime construction. Linux Engines consume
only `inference.request.<substrate>` as `jitml-engine`; Linux Coordinators
consume Training/Tune/RL placement commands as `jitml-coordinator`. The Apple
cluster Coordinator additionally consumes inference requests for host
forwarding, while the Apple host Engine consumes inference plus the three
host-command families as `jitml-host`. A cluster Apple Engine and every Webapp
have no compute-command plan. `service --consume-once` remains Engine-only, so
the diagnostic cannot make Coordinator or Webapp inherit Engine callbacks.

An explicit BootConfig loads the adjacent `LiveConfig.dhall` before service
startup; missing or malformed live configuration is an `InvalidConfig` failure
rather than a silent fallback to defaults.
`JitML.Service.Clients` turns those loaded endpoints into an opaque, closed
`DaemonRoleClientSettings` projection. Engine retains only
`EngineClientSettings` and runs through `EngineServiceClient`, whose only
instances are `HasMinIO` and `HasPulsar`; Coordinator alone retains the full
client settings and runs the registry/`kubectl` orchestration interpreter; Webapp
retains no daemon-client settings. Engine probes only MinIO. Coordinator first
reconciles the exact topic family and then probes MinIO, the registry, and kubectl.
Service startup
opens one persistent typed Pulsar consumer per role-derived subscription;
connected workers form part of `Ready` evidence and connection loss degrades
readiness. Probe results are rendered under `client_probe_status` and any
required failure drops readiness. Live Linux CPU
validation on 2026-05-20 confirms those daemon-acquired read-only probes pass
from the running pod. `JitML.Service.Workload` provides the local mutating
workload-effect runner over the same capability classes for checkpoint blob
writes, checkpoint pointer CAS, registry image promotion, kubectl
apply/status/delete, and RunInference result publication.
`JitML.Service.Runtime.daemonWorkloadDispatcher`
parses rendered byte-faithful `WorkloadEffect` payloads and routes them
through that runner from the consumer dispatcher contract; it also maps parsed
Training/RL/Tune start/stop command envelopes into workload-placement decisions.
For Linux substrates, device-backed Training/RL/Tune commands may plan
Kubernetes Job apply/delete effects. For Apple Silicon, Metal-backed starts plan
a host-resident Pulsar command instead of an in-cluster Job; Linux pods cannot
load the host Metal bridge or execute macOS Metal runtime calls. Apple
Training/Tune/RL Stops are forwarded by the Coordinator to the same typed host
command topics as Starts. The host Engine refines `(workload family,
experiment hash)`, claims the matching registered `Async` handle exactly once,
cancels or naturally drains it according to the typed Stop mode, joins it, and
returns success only after observing the exact terminal outcome. A successful
join is retained against the semantic delivery `EventId`, so a required terminal
status-publication failure can Nack and redeliver the same Stop without losing
the receipt; a distinct Stop still observes the terminal tombstone and fails
closed. Unknown, already-stopping, already-terminal, duplicate-Start, and
completion-race cases fail closed.

The portable owned-process dispatch API is a separate engineering boundary in
`JitML.Plan.NativeDispatch`, owned by
[Phase 298](../../DEVELOPMENT_PLAN/phase-298-portable-workload-placement.md).
Its registry binds admitted request scope and source to one exact process
identity and issued generation. Resource guarding and cancellation both resolve
the supplied owned family against that binding and verify its current kernel
ownership before acting. A quota breach or missing/malformed resource reader
retires the selected family through `OwnedFamily`; an unowned or stale handle
cannot signal another family. This API's Linux controls do not qualify the
Pulsar delivery and Apple host runtime described above.

`jitml
service --consume-once <n>` runs bounded persistent consumption through the
Engine's BootConfig-derived minimal client and renders dispatch / dedup /
disposition outcomes before exiting. It joins every Apple host workload handle
registered by the bounded pull and surfaces retained worker failures before
reporting success; an explicit `--consume-once 0` performs probes and exits
without pulling broker messages.
2026-05-21 live Linux CPU validation runs that mode from the
`jitml-service` pod, consumes one Training, Tune, RL, and Inference command
message, dispatches each domain before ack, and applies the Training, Tune, and
RL Jobs through the service account. A second 2026-05-21 live run routes
`WriteCheckpointBlob` workload-effect payloads through the same service-pod
consumer path and reads the written objects back from MinIO. A third 2026-05-21
live run routes `PromoteWorkloadImage` workload-effect payloads through the registry
same-repository tag promotion and verifies the promoted artifact through the
in-cluster Registry v2 API. The same service-pod path now routes `RunInference`
through MinIO latest-checkpoint reads and publishes `InferenceResult` through
Pulsar. The normal `jitml service` serve path starts a persistent WebSocket
interpreter for each opaque subscription and keeps one handler router per
worker. Non-inference deliveries produce one disposition. Inference workers use
the multi-receipt batching interpreter: each compatible batch captures the
current size/latency policy and a typed per-command deadline mode. Sparse
collection closes at the smaller of one millisecond and one tenth of the
captured latency budget. The deployed default budget is five seconds, yielding
a captured handler/publication-entry deadline for `RunInference`. The transport
timeout cancels a deadline-enforced inference handler that has not returned and
Nacks the admitted receipt set with `RetryRequested`; isolated catalogue,
comparison, adversarial, and transcript controls ignore that inference fence
and remain bounded by their request, retry, and drain policies. Dispatch commits semantic dedup
state one command at a time, so successful prefix commands remain committed if
a later command is cancelled and the broker redelivers the Nacked batch. Engine
samples the same deadline immediately before each inference publication and
refuses to enter that side effect after expiry.

A handler decision that does return is not retroactively converted to a Nack by
a later clock sample: publication may already be externally visible, and broker
acknowledgement or publication completion may occur after the deadline. Pulsar
therefore remains at-least-once rather than providing an atomic batch or
globally exactly-once guarantee. The bridge confirms every commanded or
drain-race settlement after its socket write flushes before reporting `Drained`;
settlement, drain/protocol, bridge-process, and cleanup failures remain typed.
The daemon keeps the HTTP listener active while workers drain messages.
2026-05-21 live Linux CPU
validation proves the historical held-open path handles
`RunInference` and publishes the expected `InferenceResult` without
`--consume-once`, and proves duplicate payloads produce exactly one matching
`InferenceResult`. That run also observed a missing-checkpoint dispatch failure
being negative-acked until broker redelivery published the result after the
checkpoint was seeded; that half is superseded by
[Terminal inference settlement](#terminal-inference-settlement) below and is
retained only as history.

Worker Jobs read their versioned transport mounted at `/etc/jitml/run/` before
consulting any explicitly developer-only fallback. Supervised, Tune, and
AlphaZero mounts contain the canonical resolved plan and `PlanId`; they do not
repeat primitive budgets or selector axes, and a corrupt or mismatched transport
fails before workload effects. Traditional `RlRunConfig` likewise re-refines
its canonical `CompiledRlPlan` transport and content-derived id before workload
effects; no primitive training/evaluation budget fields survive beside it. See
[Typed Plans and Dimensional Budgets](run_contract.md#typed-plans-and-dimensional-budgets).

The live `chart/local/jitml-service` ConfigMap carries the same current Dhall
surface: residency and inference mode use typed union constructors, and
`LiveConfig` uses `logLevel`, `retryPolicy`, `inferenceBatchSize`,
`inferenceMaxLatencyMillis`, `dedupCacheSize`, `dedupCacheTtlSeconds`, and
`drainDeadlineSeconds`. The chart renders separate Engine and Coordinator
ConfigMaps, Deployments, ServiceAccounts, probes, selectors, and scoped RBAC;
unsupported no-op fields and the former Tart idle/build-VM fields are absent.
The Engine Deployment preserves its existing immutable app-only selector while
the pod template retains `jitml.role: engine` for role-indexed operation.
Both command-role Deployments use a bounded five-minute `/healthz` startup probe
before liveness begins, covering topic reconciliation, persistent consumer
connection, and client probes without allowing an unbounded startup.

## Hot Reload

SIGHUP handling is wired through `JitML.Service.Signal` and the actual service
loop. A signal is only a reload request; it does not increment generation by
itself. The daemon rereads the original BootConfig and its adjacent
`LiveConfig.dhall`, retains the last-good live snapshot on malformed input, and
ignores an unchanged snapshot without incrementing. A valid changed LiveConfig
is applied atomically through `JitML.Service.HotReload`, after which generation
increments exactly once. Any BootConfig change or malformed replacement is
restart-required: readiness drops, in-flight work drains using the latest valid
deadline, and the process exits with `AppError InvalidConfig` so the
orchestrator restarts it.

The active snapshot is shared with consumer workers. Reloaded dedup capacity
and TTL resize/prune each handler router while retaining the newest entries that
remain valid; shutdown reads the current snapshot's drain deadline rather than
a startup copy. The structured logger reads the next level threshold, dispatch
reads the next retry policy, and a newly admitted inference batch reads the next
size/latency pair. Existing batch windows retain their admission-time snapshot.
Oversized or non-positive Dhall Naturals are rejected before `Int` conversion
where the corresponding operational boundary requires a positive value.

## Health Endpoints and Logging

| Endpoint | Behaviour |
|----------|-----------|
| `/healthz` | Served by the in-binary HTTP runtime; live local-chart validation returns `200` with `ok` |
| `/readyz` | Served by the in-binary HTTP runtime; live local-chart validation returns `200` with `ready` after rollout |
| `/metrics` | Prometheus text served by the in-binary HTTP runtime, exposed in-cluster by the `jitml-service` local chart's ClusterIP Service on port `8080` |

The `jitml-service` ClusterIP selects only the Coordinator. After applying the
Gateway and HTTPRoutes, live bootstrap performs a bounded retrying public
`/readyz` request. Linux then re-measures the Engine and Coordinator Deployments;
Apple re-measures only the clustered Coordinator and public edge. Apple records
no Engine component: the clustered Engine has zero replicas and the separately
launched host daemon is not part of cluster-bootstrap readiness.
`cluster-publication.json` is written only when every substrate-required
component has exactly one `ready` row; missing, duplicate, unexpected, or
not-ready role/edge evidence fails bootstrap without minting a live marker.

The daemon creates one process identity from its PID plus monotonic start time,
then writes structured JSON on stderr with fields `ts`, `level`, `msg`,
`lifecyclePhase`, and `daemonId`. Every emission reads the atomic LiveConfig
snapshot before applying the ordered `Debug < Info < Warn < Error` threshold,
so a valid SIGHUP level change governs the next event without rebuilding the
logger. Consumer-ready, outcome, and error paths use this operational sink.

## Recoverable vs Fatal Errors

| Class | Examples | Behaviour |
|-------|----------|-----------|
| Recoverable | `SEConflict`, `SETimeout`, `SETransient` | The command dispatcher reads the active `RetryPolicy`, performs real monotonic sleeps/backoff, and retains the final typed service error for settlement/logging |
| Fatal | `SEUnauthorized`, `PrerequisiteUnmet`, `InvalidConfig`, `CheckpointFormatUnsupported` | Stops retry immediately and maps to the typed `AppError`/structured diagnostic boundary |

## Capability Classes

| Class | Operations | Owning module |
|-------|-----------|---------------|
| `HasMinIO` | `minioPutIfAbsent`, `minioReadObject`, `minioReadBytes`, `putBlobIfAbsent`, `putBlobBytesIfAbsent`, `casPointer`, `listObjects`, `deleteObject` | `src/JitML/Service/Capabilities.hs`; local filesystem interpreter in `JitML.Service.FilesystemMinIO`; live HTTP S3 subprocess interpreter in `JitML.Service.MinIOSubprocess` |
| `HasPulsar` | Typed publication and scoped typed subscriptions; single and batched subscriptions yield receipt-hidden decoded deliveries and the interpreter settles each handler disposition | `src/JitML/Service/Capabilities.hs`; persistent single-/multi-receipt WebSocket interpreters in `JitML.Service.PulsarWebSocketSubprocess` |
| `HasImageRegistry` | `registryImageExists`, `registryPromoteImage`, `registryPushImage`, `registryPullImage`, `registryListImages` | `src/JitML/Service/Capabilities.hs`; explicit Docker/curl subprocess instance in `src/JitML/Service/HarborSubprocess.hs` |
| `HasKubectl` | `kubectlApply`, `kubectlStatus`, `kubectlGet`, `kubectlDelete` | `src/JitML/Service/Capabilities.hs` |

`JitML.Service.Clients` is the daemon acquisition settings layer. It derives a
closed role projection from the loaded `BootConfig`: opaque Engine settings and
an `EngineServiceClient` with only MinIO/Pulsar instances, full Coordinator
settings with the registry/kubectl interpreter, or no daemon clients for Webapp.
`DaemonRuntime` retains and prints only that projection under
`client_acquisition`; the same summary prints the BootConfig-derived opaque
daemon subscription plan under `pulsar_subscriptions`. Live consumer connection
state is runtime readiness evidence rather than an independently rendered
acquisition Boolean. The summary also prints role-specific
`client_probe_status`: MinIO for Engine; MinIO, the registry, and kubectl for
Coordinator.
Cluster daemons target direct in-cluster endpoints: MinIO at
`http://minio.platform.svc.cluster.local:9000`, Pulsar WebSocket at
`ws://pulsar-broker.platform.svc.cluster.local:8080/ws`, the Registry v2 API at
`http://registry.platform.svc.cluster.local:5000`, whose repository prefix is
`registry.platform.svc.cluster.local:5000`, and kubectl through the
in-cluster service-account environment. The local chart creates
`ServiceAccount/jitml-engine` with no workload-mutation Role and disables
service-account-token automounting in Engine pods. It creates
`ServiceAccount/jitml-coordinator` with namespace-scoped Job, pod-read, and
`pods/exec` permissions, so cluster orchestration does not require the host
kubeconfig in a pod. Webapp likewise disables service-account-token automounting
and never requests the NVIDIA RuntimeClass or device environment. Apple host
daemons derive only Engine settings from the patched host Dhall: routed MinIO
URLs are split into the root endpoint plus the `/minio/s3` request-target prefix,
`pulsar://127.0.0.1:<edge>/pulsar` becomes
`ws://127.0.0.1:<edge>/pulsar/ws`; no registry or kubectl configuration
are constructed or retained. The host-native Apple daemon
subscription path is live-validated on 2026-05-21 with
`jitml service --config ./.build/conf/host/apple-silicon.dhall --consume-once 0`
against the leased `127.0.0.1:9090` edge route; that historical run loads the patched Dhall,
passes the then-shared probes, and acquires
`persistent://public/default/inference.command.apple-silicon` as `jitml-host`.
The host workload subscriptions are derived from the same
`BootConfig { substrate = apple-silicon, residency = Host }` boundary rather than
from Kubernetes discovery; the host subscribes as `jitml-host` to
`training.host-command.apple-silicon`, `tune.host-command.apple-silicon`, and
`rl.host-command.apple-silicon`. The cluster reaches the host only through Pulsar
envelopes and MinIO object refs.

`HasPulsar`, `HasImageRegistry`, and `HasKubectl` operations route through the typed
`Subprocess` boundary where no native client is checked in. The Pulsar
WebSocket interpreter targets `ws://127.0.0.1:<edge-port>/pulsar/ws`, which
Envoy rewrites to the broker-embedded `/ws` endpoint on
`pulsar-broker:8080`. Its binding target is one persistent, scoped consumer
session: decoded deliveries retain their broker receipt, the Haskell handler
returns one disposition, and the interpreter settles that receipt on the same
session. Broker delivery identity is therefore no longer payload-derived. After
strict typed decode, `JitML.Service.Consumer` derives an opaque semantic
`PlanId` and then an `EventId` from that plan, the decoded command kind, and its
logical key. Alternate text/protobuf encodings of the same typed command agree,
while broker receipts remain a separate settlement identity. See
[Delivery and Settlement](run_contract.md#delivery-and-settlement). The daemon
now loads `BootConfig` from Dhall before starting the runtime and derives
concrete subprocess settings from those loaded coordinates. `jitml service`
opens the derived scoped Pulsar consumers and crosses its role-specific probe
boundaries through `EngineServiceClient` or the Coordinator interpreter before
serving, and drops readiness
when a required topic reconciliation, consumer, or probe fails. 2026-05-20
live validation of the Linux CPU chart confirms `/healthz`, `/readyz`,
`/metrics`, MinIO `jitml-checkpoints` listing, registry `library` listing, and
in-pod `kubectl get pods -n platform` through the historical shared service
account. The current Coordinator-only profile owns those registry/kubectl probes
and mutations. `JitML.Service.Workload` is the current typed workload-effect runner
for mutating daemon effects: it maps checkpoint blob writes to
`HasMinIO.putBlobBytesIfAbsent`, checkpoint pointer updates to
`HasMinIO.casPointer`, image promotion to `HasImageRegistry.registryPromoteImage`, and
resource apply/status/delete to `HasKubectl`; `RunInference` loads the latest
checkpoint manifest through `HasMinIO` and publishes `InferenceResult` through
`HasPulsar`. It also renders/parses
byte-faithful `WorkloadEffect` payloads, and `daemonWorkloadDispatcher` routes
parsed payloads through those calls before ack. On Linux lanes, the same
dispatcher maps parsed Training/RL/Tune start/stop command envelopes into Kubernetes Job apply/delete
workload effects and maps `RunInference` request envelopes into the inference
effect before ack. The daemon lifecycle suite validates those calls
against the synthetic daemon client instance, and
`jitml service --consume-once <n>` is the bounded service-pod validation surface
for the same dispatcher; 2026-05-21 live Linux CPU validation exercises that
surface against the running service pod for the command-envelope path and for
`WriteCheckpointBlob`, `PromoteWorkloadImage`, and `RunInference` payloads.
Registry settings are passed as a value
(`RegistrySettings`) containing the registry endpoint and base URL, optional
Docker host socket, and the repo-local Docker config directory; the client does
not read process environment variables or write to the user's global Docker
config.

The daemon writes the worker's canonical resolved supervised, Tune, AlphaZero,
or traditional-RL plan by experiment hash; the worker also mounts
`BootConfig.dhall` for substrate and Pulsar wiring. The applicable plan compiler,
not the daemon renderer or worker entry point, is the only place that interprets
training, evaluation, sampler, scheduler, pruner, trial, or self-play budgets.
For traditional RL, `compileRlPlan` alone performs schedule arithmetic and the
worker only re-refines and executes its canonical transport. See [Typed Plans
and Dimensional Budgets](run_contract.md#typed-plans-and-dimensional-budgets).

## RetryPolicy

`RetryPolicy` is a typed value with named strategies:

- `Once` — no retry.
- `LinearN k delayMs` — `k` total attempts with constant delay between them.
- `ExponentialN k baseMs cap` — `k` total attempts with capped exponential
  delay between them.
- `RetryUntil deadlineMs` — retry until the elapsed monotonic deadline.

`retryServiceActionEither :: RetryPolicy -> (env -> IO (Either ServiceError a))
-> env -> IO (Either ServiceError a)` is the production scheduler;
`retryServiceActionWith` injects its monotonic clock and sleeper for deterministic
tests. Non-retryable errors stop immediately. The daemon captures the active
policy for each command, while Coordinator acquisition uses the startup
snapshot for exact topic-family reconcile. Cluster-bootstrap compatibility uses
its own bounded typed-Haskell loop over exact subprocess outcomes.

Service-error kinds:

- `SEConflict` (retryable; from `If-Match`/`If-None-Match` `412`)
- `SEUnauthorized` (fatal)
- `SETimeout` (retryable per policy)
- `SETransient` (retryable per policy)

## TensorBoard Side Effects

The TensorBoard pod is stateless. A MinIO-client sidecar mirrors bucket
`jitml-tensorboard` into the pod's `/tensorboard/logs` `emptyDir`, and
TensorBoard serves that logdir behind `/tensorboard`. Live Linux CPU validation
on 2026-05-19 proves TFRecord shards written to MinIO appear in the scalars
API, including a Haskell-written shard sent through routed
`JitML.Service.MinIOSubprocess`. The daemon-side event writer owns the
long-lived shard buffer: `TensorBoardWriterState` tracks writer id, shard
sequence, file-version emission, buffered bytes, and start time;
`shouldRotateShard` decides when to flush; `encodeTfRecord` writes the TFRecord
frames; and `HasMinIO.putBlobBytesIfAbsent` performs write-once shard PUTs.

`JitML.Observability.TbSidecar.dispatchCheckpointDone` writes
`TbCheckpointMarker` CBOR sidecars through `HasMinIO`; filesystem-backed tests
and 2026-05-19 live routed MinIO validation cover the writer.
`checkpointDoneToMarker` converts an already-decoded typed `CheckpointDone`
event, and `dispatchCheckpointDone` writes its marker. The removed raw payload
parser and raw runtime dispatcher are not parallel protocol boundaries.

## At-Least-Once Pulsar Consumer

The daemon implements the shared receipt-bound rules in
[Typed Run Contract → Delivery and Settlement](run_contract.md#delivery-and-settlement).
In particular:

- semantic `EventId` values provide idempotency, while opaque broker receipts
  identify deliveries; neither substitutes for the other;
- `daemonSubscriptionsForBootConfig` derives Linux Engine inference, Linux
  Coordinator placement, Apple Coordinator placement/forwarding, and Apple host
  Engine command subscriptions from loaded `BootConfig` and the canonical
  topology;
- command and event bytes decode strictly into workload-specific typed values
  before dispatch; semantic identity is plan-, kind-, and logical-key-bound;
- a persistent consumer session yields a receipt-bearing delivery, the handler
  returns `Continue` or `Done` carrying one `Ack` or `Nack`, and the interpreter
  performs settlement only after the handler decision;
- inference dispatch commits semantic dedup transitions per command, preserving
  successful prefix commits if a later command is cancelled;
- failed decode, dispatch, settlement, drain/protocol, bridge-process, or cleanup
  remains a typed failure and cannot poison the semantic dedup cache; and
- subscriptions are scoped resources: `Owned` ephemeral subscriptions are
  deleted idempotently during cleanup, while `Borrowed` daemon subscriptions
  survive process shutdown.

### Terminal inference settlement

Every inference-family command — `RunInference`, `CompareCheckpoints`,
`SelectAdversarialMove`, `ListCheckpoints`, `LoadTranscript` — shares the one
durable `jitml-engine` subscription. A negative acknowledgement is therefore a
statement about that whole subscription, not about the one command: a command
that can never succeed and is only nacked returns forever and starves every
unrelated command behind it. Retrying is a settlement only when a retry could
change the answer.

The Engine classifies a failed checkpoint load by whether its operands can
change. A load is **terminal** when the store proved the object ABSENT
(`SENotFound`, distinct from a 401/403 that may clear on its own) or when the
admitted runtime rejected the request's own input — a value outside the
declared unit-image `[0,1]` domain, a width mismatch, a non-finite
standardization. Both verdicts are fixed by immutable operands: the request
bytes and an admitted, content-addressed checkpoint. A terminal load is
answered on the request's reply topic as a call-id-keyed `InferenceFailure`
frame, which both settles the delivery and hands the requester a diagnosis
instead of a reply timeout. Every other failure — transient store or broker
errors, and any runner-side execution failure — stays retryable and still
nacks.

A batch likewise keeps dispatching after one member fails. Aborting the batch
left every co-batched command undispatched while its receipt was nacked anyway,
so one unsatisfiable request forced the redelivery of unrelated healthy work
and the backlog sustained itself; the first failure still decides the batch
disposition.

### Request/reply client

The `jitml inference run` request/reply client establishes its correlated reply
subscription `FromLatest` with `Owned` scope — through an acknowledged admin
`CREATE`, not merely by attaching a consumer — before publishing. Its reply
consumer accepts a result only when both `callId` and experiment hash match the
request; a same-call result for another experiment is unrelated. It accepts a
call-id-matched `InferenceFailure` as a real answer and completes the caller's
wait with that diagnosis rather than sitting out the reply deadline; a failure
frame carrying another call's id is ignored, because the reply topic is shared.

The acknowledged `CREATE` is what makes the reply reachable, and an opaque
`ReplyCursor` is minted only from it. A consumer whose socket is open is not yet
a consumer the broker will deliver to: a latest-position cursor is planted at the
topic tail when the broker creates the subscription, so a reply published before
that creation is behind the cursor forever and no redelivery can recover it. The
correlated publish therefore takes the cursor token and reads the request topic
and reply-topic text out of it, which makes publishing before establishment, and
publishing a reply topic the subscription does not cover, unrepresentable rather
than merely discouraged. `ConsumerSessionConnected` remains what its name says —
a diagnostic lifecycle observation — and gates nothing. Every success,
timeout, publish failure, or exceptional exit cancels and joins that supervised
`Async` before the CLI returns. Joining keeps the transport's drain and
idempotent admin `DELETE` inside the owner scope. The DELETE is
cancellation-safe and bounded by explicit curl connection and total-time
limits. Settlement, drain/protocol, bridge-process, and cleanup failures
observed during cancellation remain typed; only a completely successful drain
and cleanup rethrows the original asynchronous exception. A live
request/reply-path failure maps to `PulsarFailed`, not checkpoint absence.
The lifecycle algebra and release classification live in
`JitML.Service.InferenceReplyScope`; its two public supervisors are non-inlining
boundaries so the library's exposed unfoldings do not reintroduce their
higher-order cleanup Core into the CLI composition module.

Inference uses `pulsarConsumeBatchesUntil`, the multi-receipt form of the same
capability. The transport permits one broker delivery at a time while admitting
a compatible batch, retains every receipt privately, and stops sparse
collection at the earlier collection cutoff. The command's typed deadline mode
participates in compatibility. For `RunInference`, the transport owns the
handler deadline while Engine independently refuses to enter publication after
the same captured deadline; if no decision returns, the transport cancels the
handler and Nacks the admitted set. Isolated catalogue, comparison, adversarial,
and transcript controls do not use that inference deadline and instead finish
under their request, retry, and drain bounds. If a decision returns, the
transport settles it without a retroactive clock-based Nack because publication
may already be visible. Every hidden receipt, including a delivery racing drain,
must flush and settle before `Drained`. Decode failure Nacks the admitted set and
fails the session; inference SLO expiry Nacks the set with `RetryRequested` and
continues. A policy reload applies only when the next batch admits its first
delivery.

Linux CPU/CUDA typed start commands select cluster-Job placement; Apple
Metal-backed starts select host-run placement and cannot produce a Linux
workload Job. Live integration scenarios use the shared live-workflow
interpreter, terminal/evidence join, structured observation states, exact
evidence reducers, and diagnostics-before-cleanup boundary described by
[Functional Core, Imperative Shell](run_contract.md#functional-core-imperative-shell).

Checkpoint-backed inference uses the Phase 10 read path:
`JitML.Checkpoint.Store.loadInferenceCheckpointWith` loads the latest pointer
and manifest through `HasMinIO`, strips optimizer/RNG parts, and hands the
weight-only manifest to the active engine. The local Linux CPU validation path
uses `JitML.Engines.Local.runLinuxCpuCheckpointInference` to compile, load, and
execute a generated FFI kernel from that manifest. The daemon workload
dispatcher exposes the same hook through
`daemonWorkloadDispatcherWithInference`; `jitml service` selects the Linux CPU
generated-kernel runner for `linux-cpu` + `SelfInference` configs, so routed
`RunInference` messages invoke the FFI-backed checkpoint path before Pulsar
result publication. Production weight-blob loading into substrate-specific
engines remains Phase 10 / Phase 7 work.

## Apple Silicon Hybrid Pattern

The Apple Silicon Coordinator (Dhall: `Cluster + ForwardToHost`) forwards
inference rather than computing it (Metal cannot run in-pod):

- On `inference.request.apple-silicon`, it decodes every inference-domain
  command — `RunInference`, `CheckpointCompareCommand`, and
  `AdversarialMoveCommand` — and publishes it through the canonical typed
  encoder for `inference.command.apple-silicon`.
- It does not await or republish a reply: the host Engine publishes the result
  to the request's reply-topic (`inference.result.apple-silicon`) directly.

The host daemon (Dhall: `Host + SelfInference`) is the Engine for
`apple-silicon`: it subscribes to `inference.command.apple-silicon`, runs the
Metal weighted kernel, and publishes the matching `InferenceResult` /
`CheckpointCompareResult` / `AdversarialMoveResult` (inline output values, the
converged values model) to the request's reply-topic, where the `jitml
inference run` CLI and the Webapp panels read it. `JitML.Proto.Inference` owns
the typed command/result render/parse surface; canonical re-encoding preserves
the values-model command family rather than converting it into a separate
refs-carrying envelope, so the host reply remains the `InferenceResult` the
client expects.

The same Coordinator forwards Training, Tune, RL, and AlphaZero Starts and
Stops to their typed host-command topics. The host Engine registers long-running
Starts under a refined family/hash key before releasing the worker action.
Natural completion and failure become retained terminal tombstones. Stop can
claim a running handle once, then returns success only after cancellation and
join; it never deletes a nonexistent Kubernetes Job or publishes an early false
terminal status. SIGTERM closes registry admission and joins all active host
actions under the current LiveConfig drain deadline.

`jitml bootstrap --apple-silicon` writes the cluster publication to
`./.build/runtime/cluster-publication.json` and the explicit live rollout patches
`./.build/conf/host/apple-silicon.dhall` with the routed Pulsar, MinIO, and
registry coordinates. The live bootstrap then starts the host daemon from that
Dhall. Linux has no host-level Dhall; numerical Jobs and clustered Engines
perform its JIT work.

The implementation renders separate role configs, topic names, lifecycle,
deployment/RBAC surfaces, BootConfig-derived client settings, and
BootConfig-derived daemon subscription plans. Cluster daemons expose the configured HTTP endpoint;
host daemons preserve `httpListener = None` and run without an operator listener
while their Pulsar workers consume host-resident work. Live Apple bootstrap,
host daemon startup, fixed-bridge execution, and the service-loop Pulsar/MinIO
flow are validated by the 2026-06-12 Apple `WorkflowMatrix` run and the
2026-06-13 full `bootstrap/apple-silicon.sh test` lane, which passed with no
Apple Metal-backed workload Jobs.

The Apple Silicon daemon owns no build VM. On `AppleSilicon + SelfInference`,
startup probes `apple.metal-runtime` and `apple.metal-bridge`, surfaces that
state in the daemon summary, and exits with a prerequisite error before Pulsar
subscription if the fixed bridge cannot be loaded/probed. The cache-miss
path writes `<hash>.metal.json` MSL source metadata and asks the fixed bridge to
compile with `MTLDevice.makeLibrary(source:options:)` in-process on the host GPU
with fast math disabled. There is no daemon-owned Tart lifecycle, SwiftPM build,
offline `metal` compiler invocation, or keychain-dependent step in this path.

Direct k8s API access from the host is hlint-forbidden.

## Validation

Daemon topology closure proves that the target profile renders one Linux Engine
and one Coordinator, Apple renders zero clustered Engines plus one host Engine,
and every numerical pod retains its compute-scope selector and hard
one-per-node placement. The live single-worker lane must retain Pulsar
redelivery, deduplication, receipt-bound Ack/Nack settlement, bounded drain, and
daemon lifecycle behavior:

```bash
docker compose build jitml
docker compose run --rm jitml jitml test jitml-integration --linux-cpu \
  --test-options='-p local-topology'
docker compose run --rm jitml jitml test jitml-daemon-lifecycle --linux-cpu
docker compose run --rm jitml jitml test jitml-unit --linux-cpu
docker compose run --rm jitml jitml docs check
docker compose run --rm jitml jitml check-code
```

No closure criterion requires more than one Engine, a `Shared` subscription, or
broker/node failover.

## Generated Daemon Surface Table

<!-- jitml:daemon.surface:start -->
| Surface | Current owner | Current behavior |
|---------|---------------|------------------|
| `/healthz` | `JitML.Service.Runtime.daemonHttpRoutes` | Served by the in-binary HTTP runtime as a `200` response body |
| `/readyz` | `JitML.Service.Runtime.daemonHttpRoutes` | Derived from closed daemon-state evidence; remains observable as `503` throughout graceful drain |
| `/metrics` | `JitML.Service.Runtime.daemonHttpRoutes` | Served by the in-binary HTTP runtime as Prometheus text |
| `BootConfig` | `JitML.Service.BootConfig` and `dhall/service/BootConfig.dhall` | Engine/Coordinator/Webapp role selects disjoint subscriptions, probes, capabilities, residency, inference mode, and listener ownership |
| `LiveConfig` | `JitML.Service.LiveConfig` and `dhall/service/LiveConfig.dhall` | Operational hot fields: log threshold, retry policy, inference batch size/latency, dedup cache size/TTL, and drain deadline |
| SIGHUP reload decision | `JitML.Service.HotReload` | Pure reload/ignore/restart-required decision surface |
| POSIX signal wiring | `JitML.Service.Signal` and `JitML.Service.Runtime` | SIGHUP requests a reread; only a valid changed LiveConfig increments generation. SIGINT/SIGTERM enter `Draining`, settle in-flight work within the active deadline, then close the listener |
| Structured daemon logger | `JitML.Service.Logger` | One process identity; every JSON stderr emission reads the active LiveConfig threshold |
| Service retry scheduler | `JitML.Service.Retry` | Retryable typed service errors use real monotonic delay/backoff; each dispatch reads the active policy |
| Typed Pulsar topology | `JitML.Coordinator.Topology` | Hidden-constructor protocol topics and opaque borrowed/owned subscriptions derived from the validated 34-route topology |
| Coordinator topic acquire | `JitML.Cluster.PulsarBootstrap` and `JitML.Service.RuntimeState` | Create/already-exists observations refine to exact-family evidence; readiness rejects duplicate, missing, unexpected, or unreconciled topics |
| Persistent delivery settlement | `JitML.Service.Capabilities` and `JitML.Service.PulsarWebSocketSubprocess` | Single- and multi-receipt consumers hide receipts; every commanded or drain-race settlement is socket-flush-confirmed before continuation or `Drained`, and settlement/drain/process/cleanup failures remain typed |
| Inference batching/SLO | `JitML.Service.InferenceBatch` and `JitML.Service.PulsarWebSocketSubprocess` | Admission snapshots positive size/latency and a handler/publication-entry deadline; timeout cancels and Nacks when no decision returns, Engine refuses publication entry after expiry, returned decisions are not retroactively Nacked, and broker delivery remains at-least-once |
| Apple host workload registry | `JitML.Service.HostWorkloadRegistry` | Refined family/hash keys supervise registered `Async` handles; Stop and bounded drain succeed only after exact cancellation/join |
| Daemon runtime state | `JitML.Service.RuntimeState` | `Starting`, `Ready`, `Degraded`, and `Draining` carry topic-family, connection, probe, and failure evidence without an independent readiness Boolean |
| Indexed workload effects | `JitML.Service.Workload` | Non-empty effect programs pair each effect kind with only its legal result and placement |
| Consumer idempotency | `JitML.Service.Consumer` | Strictly decoded commands derive opaque semantic `EventId` values from `PlanId`, command kind, and logical key; per-command commits survive later batch cancellation, while broker receipts remain separate at-least-once settlement identities |
| HTTP listener | `JitML.Service.Http` | Low-level typed route server shared by `jitml service` and Webapp route tests |
<!-- jitml:daemon.surface:end -->

## Cross-References

- [../../README.md → Apple Silicon hybrid pattern](../../README.md#apple-silicon-hybrid-pattern)
- [../../README.md → Pulsar as the control-plane ↔ data-plane bus](../../README.md#pulsar-as-the-control-plane--data-plane-bus)
- [haskell_code_guide.md](haskell_code_guide.md)
- [run_contract.md](run_contract.md)
- [cluster_topology.md](cluster_topology.md)
- [../../DEVELOPMENT_PLAN/phase-5-jitml-service-daemon.md](../../DEVELOPMENT_PLAN/README.md#legacy-to-new-phase-map)
