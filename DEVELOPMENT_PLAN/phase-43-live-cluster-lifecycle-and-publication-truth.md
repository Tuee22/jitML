# Phase 43: Live Cluster Lifecycle and Publication Truth

**Status**: Authoritative source
**Supersedes**: N/A
**Referenced by**: [README.md](README.md), [00-overview.md](00-overview.md), [development_plan_standards.md](development_plan_standards.md)
**Generated sections**: none

> **Purpose**: Live Cluster Lifecycle and Publication Truth. Originally migrated from legacy Sprint 3.7 in the 2026-07-24 phase renumber; see the old→new map in [README.md](README.md).

## Current execution ownership

**Revalidated owner.** Sprint 43.1 was reopened after the 2026-11-16 status-truth
regression below and revalidated on Linux CPU. Other
historical phases retain their original contracts, statuses and receipts below. Their former order, dependencies
and current-sounding statements are historical. They do not gate the new
[numerical execution sequence](ordered-execution-plan.md). No historical failure
is erased and no historical Done is promoted to current qualification.

Unfinished scope is **transferred, not completed**:

- Former sprint `43.2` → [296](phase-296-lifecycle-preservation.md), [318](phase-318-cuda-runtime-engineering.md), [319](phase-319-apple-runtime-engineering.md).

The [transfer register](ordered-plan-transfers.md) assigns implementation and
real-input acceptance separately. The complete retained contract is inherited;
examples or wrappers do not replace its detailed unmet requirements.

## Historical plan and evidence

## Phase State

⏸️ **Blocked** for the expanded validation foundation in Sprint `43.2`.
Sprint `43.1` was reopened because the source violated its status-truth
contract and has since been revalidated as recorded below. The execution
order and transition authority are [the validation-foundation refactor](README.md#validation-foundation-refactor).

The new source/catalogue, runner and hardware controls remain unimplemented.
Sprint `221.2` owns reconciliation of the existing checker with these documented
targets; this documentation-only change supplies no machine-validation receipt.

## Sprint 43.2: Bounded lifecycle preservation and explicit VM retirement [⏸️ Blocked]

**Status**: Blocked
**Implementation**: Target changes to `src/JitML/Bootstrap.hs`, `src/JitML/Cluster/Publication.hs`, `src/JitML/Cluster/ReconcileStamp.hs`.
**Blocked by**: Sprint `29.2`, Sprint `21.2`.
**Docs to update**: `../documents/engineering/execution_resources.md`, `../documents/engineering/validation_execution.md`, `../documents/engineering/cluster_topology.md`, `../documents/engineering/durable_state_dsl.md`, `README.md`, `system-components.md`, `legacy-tracking-for-deletion.md`.

### Objective

Lifecycle operations preserve application data and publish live readiness under the admitted resource envelope, with explicit VM management and attributable retirement.

The target contracts are [execution resources](../documents/engineering/execution_resources.md)
and [validation execution](../documents/engineering/validation_execution.md).
Their acceptance requirements below are planned work, not implemented behavior.

### Deliverables

- Own the state-preserving lifecycle correction formerly accumulated in Phase `278`: original-data readback, snapshot retention, fresh restore, real readiness and truthful publication after teardown.
- Keep VM start and stop explicit operator steps. No test, build, login item, default profile fallback or observer reconnection starts a VM implicitly.
- Bound lifecycle caller plus one serial helper within the declared client slot, verify helper limits before start, and require cached verified application images rather than implicit image builds during constrained lifecycle work.
- Preserve original before/after data summaries and helper retirement. Missing original after-state proof remains missing; later readback does not retroactively complete a failed operation.

### Validation

1. Use lifecycle fixtures for helper collision, absent image, wrong resource limit, failed snapshot/readback and incomplete publication; each refuses before unsafe work.
2. Run a separately admitted finite real lifecycle/readback sequence with known original data, verify retained identities after restoration, then verify publication invalidation and explicit named-VM stop.
3. Confirm failure paths retain exact command errors, helper stop results, preserved recovery data and absence of stray owned processes.

Closure requires the owned targeted/hermetic controls listed above, with a
nonempty independently enumerated test inventory and exact scoped transcripts.
The implementation publishes actual selectable groups in the existing stanzas
and uses the supported `--test-options` passthrough; no invented selector or
unfiltered full-matrix acquisition is an acceptable substitute. A scoped result
is recorded as scoped, never as a passing full stanza. Resource/live controls
also require the actual owned runtime observations named above.

Complete evidence-dependent unit/integration/negative-control transcripts belong
to Sprints `277.2` and `280.2`; cross-family convergence belongs to `283.2` and
`285.2`. Those downstream records are not prerequisites for this foundation or
readiness closure. Every original case remains registered with an explicit owner.
The existing documentation/code-quality commands below run after source parity
is implemented, inside the admitted profile; they do not execute these controls.

```bash
docker --context colima-jitml compose -f compose.yaml -f compose.vm-bounded.yaml run --rm jitml jitml docs check
docker --context colima-jitml compose -f compose.yaml -f compose.vm-bounded.yaml run --rm jitml jitml check-code
```

Cluster-running jobs use the separately admitted cluster/lifecycle overlays
instead of the stopped-cluster build profile. A real hardware lane is never
claimed by CPU fixtures; absent required runtime capability fails that lane.

### Remaining Work

- Implement and validate the bounded lifecycle and preservation contract without deleting retained recovery data.
- Reprove live readback/restore and publication truth under the current resource policy before campaign ownership depends on them.

## Retained Historical Scope

The following state, commands, measurements and closure statements describe the
original Sprint `43.1` surface only. New execution rules and acceptance
above supersede any conflicting operational instruction; old receipts are not
reinterpreted as current readiness.

### Historical Phase State

✅ **Done**.

The retained closure covers the original measured reconcile/publication
surface. Phase `278` owns the later node-local PV preservation and fresh-restore
handoff across cluster deletion, including readiness after restoration. This
explicit [ownership transfer](phase-278-external-bars-no-self-referential-gate-lint-and-exact-served.md#remaining-work)
adds no backward dependency and does not make the current failed runtime ready.

## Sprint 43.1: Live Cluster Lifecycle and Publication Truth [✅ Done]

**Status**: Done (reopened and revalidated 2026-11-16; prior re-closure 2026-07-15)
**Implementation**: `src/JitML/App.hs`, `src/JitML/Bootstrap.hs`,
`src/JitML/Cluster/Publication.hs`, `src/JitML/Cluster/ReconcileStamp.hs`,
`src/JitML/Cluster/PulsarBootstrap.hs`, `chart/values/pulsar.yaml`,
`chart/values.yaml`, `src/JitML/Plan/Plan.hs`,
`src/JitML/CLI/Spec.hs`, generated command docs after code changes
**Docs to update**: `README.md`, `documents/engineering/cluster_topology.md`,
`documents/engineering/daemon_architecture.md`, `system-components.md`,
`legacy-tracking-for-deletion.md`

### Reopened finding

A Phase 290.3 Linux CPU integration selection found `cluster status` returned
ready with exit 0 for a default publication lacking live readiness evidence.
This disproves the earlier status contract. The command now rejects that input;
the spawned-binary regression and the live owner validation below passed on
Linux CPU after the fix. Later lifecycle and full-integration evidence that
relies on status truth must be revalidated against the corrected source epoch
by its own owner.

### Objective

Make the cluster lifecycle command surface tell the truth and keep readiness
live-measured. A command documented as bringing the cluster up must perform the
live reconcile, and a status command must never manufacture a ready cluster from
missing, corrupt, or default-local publication data.

### Deliverables

- `jitml cluster up --substrate <s>` is the lower-level live Kind/Helm
  reconciler described by `CommandSpec` and `Plan.Plan`
  (`materialize-substrate` → dependency build → Kind create/export → image
  build/load → Helm/apply/readiness → measured publication); it is not a
  file-only lifecycle command.
- A ready `defaultPublication` is never written from file materialization
  alone. Publications that claim component readiness are written only after
  live readiness has been observed.
- `jitml cluster status` fails closed or reports `unknown/not-ready` when
  `./.build/runtime/cluster-publication.json` is missing, corrupt, or locally
  materialized without live evidence. It does not fall back to an Apple Silicon
  ready default.
- `jitml bootstrap --<substrate>` remains the canonical full-stack entrypoint
  and preserves staged image, Dhall, Apple host patching, and measured
  publication semantics.
- Kind/Gateway/Envoy inputs are materialized from the recovered retained-cluster
  port before convergence classification. A versioned desired-state stamp is
  persisted only after successful live publication; exact non-vacuous release,
  readiness, topic, node-image, and app-image evidence maps an exact match to
  exit `3` without mutating cluster or publication state.
- Each stamp binds its schema version, substrate, recovered edge port,
  deterministic desired-input fingerprint, and top-level host OCI descriptor
  for each repo-app tag. Every expected node/tag containerd target matches that
  descriptor, each tag has one uniform node config digest, and every ready app
  Pod reports that exact config digest.
- All 34 authoritative Pulsar topics are probed with exact read-only per-topic
  `stats` commands, and only JSON objects are accepted. Direct and umbrella Pulsar
  values set `brokerDeleteInactiveTopicsEnabled: "false"` and
  `restartPodsOnConfigMapChange: true`, preventing inactive deletion and
  rolling retained brokers when the rendered policy changes.
- `README.md`, `documents/cli/commands.md`, manpages, and completions remain
  generated from `CommandSpec`.

### Validation

- The first exact `docker compose run -T --rm jitml jitml cluster up
  --substrate linux-cpu` invocation exited `0` after 157 live steps in 2692
  seconds, retaining edge `127.0.0.1:9091`, all four Kind nodes, and all 20 PVCs
  while reconciling nine Helm releases, five repo-app Pods, and three Pulsar
  brokers.
- All 34 exact read-only `pulsar-admin topics stats <topic>` probes returned one
  JSON object after the reconcile and again after more than 60 seconds. The
  broker ConfigMap and all three live broker runtimes reported
  `brokerDeleteInactiveTopicsEnabled=false`; broker restart counts and
  expected-topic inactivity-deletion log matches were both zero.
- Host and all eight node/tag image rows agreed on top-level OCI descriptor
  `sha256:87b478abc5aade79b613386a9ad7c4a77a145b7cf3d54391ca4f1fa8d11013b0`.
  Every node/tag row and all five app Pods agreed on config digest
  `sha256:43238c272a7d54ac2c2212d211f209d1b991385c21e8badd4283710580d6f227`.
- The second identical command exited `3` in 58 seconds. Publication, stamp,
  edge, four-node set, 20-PVC set, nine Helm revisions, five app Pods, three
  brokers, and eight node-image rows were byte-stable across the two snapshots.
- Focused gates passed for reconcile stamp/classification **8 / 8**, Kind
  recovery/materialization **12 / 12**, app-image evidence **2 / 2**, Pulsar
  stats parsing/retry **1 / 1**, and direct/umbrella Pulsar values **1 / 1**.
  Haskell lint, `jitml check-code`, the warning-clean build, and the immutable
  container build all passed.

### Current Revalidation

- The corrected status command, live reconcile/no-op pair, canonical bootstrap
  and tested application-data restore passed on the explicitly sized Linux CPU
  environment described below.
- With the cluster stopped, the canonical `jitml:local` image was rebuilt on
  2026-11-16 with a 2-CPU / 10-GiB / no-swap BuildKit container. Its image ID
  is `sha256:86dc7e15f9dc50051dbcc0380fd47cf90ff06ef0e731a01a4205a34248897a75`;
  the 618-file application-source comparison matched the worktree digest
  `cda57237c334082193fe015f7212eebfbda0e68fe4157d81dddb0921af8b693f`.
  That first image predates the fingerprint fix. A subsequent canonical rebuild
  passed its image-local quality and frontend stages and produced
  `sha256:da2624df80aaea3c235958a03efc78837d1708e55e0782a03830054d733061d3`;
  its 618-file application-source digest matched
  `70451c837c9b9854f50332b99fd4c07cc0043e547d2352f523097bf8dc9054df`.
  This comparison does not cover the complete image context.
- A guarded Linux CPU live reconcile on the two-node Mac profile completed
  118 steps and published live readiness. An identical repeat instead exited 0
  after 100 steps, rather than the required exit 3: publication bytes matched,
  but the desired-input fingerprint changed. The lifecycle claim directory
  contains a newly generated owner token per invocation and was included in
  that fingerprint. The root claim directory is now excluded, while a nested
  namesake remains an input; all nine focused stamp controls passed. This is a
  candidate fix. A source-matched rebuild then restored the retained state and
  completed 117 live steps on Linux CPU; the identical repeat returned exit 3
  and both publication and stamp bytes remained unchanged. Two capped nodes,
  the required publication components, application pods and deployed releases
  were observed. Guarded `cluster down` preserved stateful data before deleting
  the owned cluster, and the dedicated VM was stopped.
- On 2026-11-16, a known object was written and read through the live MinIO
  route, retained through guarded cluster teardown and snapshot restoration,
  and read back byte-for-byte after the restored cluster reached readiness.
  Both reads matched SHA-256
  `30cc53528d1fb2d26e2a25054e6a36eca72dca5519be05784a9a1e57ddc975ab`.
  A second guarded teardown completed and the dedicated VM was stopped. This
  proves the tested object, not every retained volume or historical dataset;
  review the remaining original acceptance evidence before re-closure.
- A subsequent guarded Linux CPU run retained exact `pulsar-admin topics stats`
  JSON objects for all **34 / 34** topology addresses in each of two sweeps,
  whose starts were 711.684 seconds apart. On the admitted two-node profile,
  the one live broker's ConfigMap and effective `broker.conf` disabled inactive
  topic deletion; its restart count was zero before and after the sweeps, and
  the final broker log contained no expected-topic inactivity-deletion lines.
  The raw individual responses, inventory, broker observations and resource
  samples remain under ignored `.build/phase43/topic-audit/`. Guarded teardown
  completed and the dedicated VM was stopped. This observation covers one
  broker, not the three brokers in the historical topology.
- With the cluster stopped, scoped Linux CPU controls on the corrected source
  passed **10 / 10** integration cases covering the spawned status matrix,
  retained Kind recovery and selection, node/app image evidence, and Pulsar
  values; **5 / 5** unit cases covered topic scheduling, failure handling and
  transport framing. The job used 1 CPU / 6 GiB / no swap and a 3-GiB GHC
  heap; its exact selectors and transcripts remain in ignored `.build/phase43/`.
  These are scoped results, not full-stanza passes.
- A further guarded Linux CPU reconcile and identical repeat returned **0**
  and **3**, respectively. Before and after the repeat, the same two node UIDs,
  four bound PVC identities and volumes, eight Helm release revisions and
  statuses, three ready application pod identities and image IDs, one ready
  broker identity, and four node/tag image target and config rows were retained.
  Each node target matched its stamped host OCI descriptor and each app image
  ID matched the corresponding node config ID. Publication and stamp hashes
  were unchanged. The normalized before/after snapshots matched byte-for-byte;
  raw local evidence is in ignored `.build/phase43/identity-audit/`. Guarded
  teardown completed and the dedicated VM stopped.
- The canonical `jitml bootstrap --linux-cpu` entrypoint subsequently exited
  **0** after 117 live steps on the same two-node profile, with the verified
  cached image explicitly selected by `JITML_BOOTSTRAP_SKIP_IMAGE_BUILD=1`.
  `jitml cluster status` then reported Linux CPU live-readiness and all eight
  publication components ready. The guarded state-preserving teardown exited
  **0** and the dedicated VM was stopped; local command and resource receipts
  remain under ignored `.build/phase43/`.
- The source-matched canonical container build ran `jitml check-code`
  successfully. A subsequent bounded container `jitml docs check` exited **0**
  with `docs check: ok`; the dedicated VM was stopped afterwards.
- Reissue downstream lifecycle and full-integration evidence that relied on the
  old status behavior under the downstream owners; it is not an additional
  prerequisite for this earlier owner.
- The retained no-op executes the source's serial, fail-closed topic and image
  convergence checks. The separate audit above closes the individual topic and
  single-broker observation gaps for the current profile. The current two-node
  profile is not evidence of the historical four-node topology, three brokers,
  or 20 PVC identities. Those counts describe the earlier measured deployment;
  the deliverables require the selected profile's complete expected identity
  sets, observed before and after the no-op as above.
- The dedicated `jitml` Colima profile was explicitly resized and observed at
  4 CPUs, approximately 19.5 GiB guest RAM (20 GiB configured), and a 200-GiB
  data disk, then stopped. The expanded guest filesystem had 129 GiB free;
  the host had 914 GiB free. Docker reports the application image at 26.9 GB
  unpacked, distinct from its 7.2-GB compressed size. The Mac profile's hard envelope is two 5-GiB node caps, a 4-GiB
  client slot and 1.5 GiB system reserve; the default 12-GiB-per-node profile
  does not fit. The prior receipt used four nodes, but the deliverables above do
  not explicitly require that count. Verify source-matched cached image,
  storage, live resource reserves and all original acceptance criteria before
  a live run; profile sizing alone does not establish readiness or validation.

### Remaining Work

None within Sprint 43.1. Downstream evidence is reissued by its owning phases.

## Documentation Requirements

**Engineering docs to create/update:**

- `../documents/engineering/execution_resources.md`.
- `../documents/engineering/validation_execution.md`.
- `../documents/engineering/cluster_topology.md`.
- `../documents/engineering/durable_state_dsl.md`.

**Product docs to create/update:**

- [Development-plan entry](README.md#validation-foundation-refactor), [component inventory](system-components.md), and [deletion ledger](legacy-tracking-for-deletion.md).

**Cross-references to add:**

- Link the target contracts, exact sprint dependencies and evidence pointers together when source implementation lands; update root summaries only in an authorized root-file change.
