# Unit Testing Policy

**Status**: Authoritative source
**Canonical contracts**: project-unit-testing-policy
**Supersedes**: N/A
**Referenced by**: [engineering index](README.md), [documentation standards](../documentation_standards.md), [root README](../../README.md), [determinism contract](determinism_contract.md), [training workloads](training_workloads.md), [product completion contract](product_completion_contract.md), [JIT code-generation architecture](jit_codegen_architecture.md), [typed run contract](run_contract.md), [legacy-to-new phase map](../../DEVELOPMENT_PLAN/README.md#legacy-to-new-phase-map), [Phase 261](../../DEVELOPMENT_PLAN/phase-261-contract-driven-live-execution-integration-journal.md), [Phase 262](../../DEVELOPMENT_PLAN/phase-262-contract-driven-live-execution-browser-and-playwright.md), [Phase 272](../../DEVELOPMENT_PLAN/phase-272-apple-integration-e2e-and-attestation.md), [Phase 277](../../DEVELOPMENT_PLAN/phase-277-negative-control-suite.md), [Phase 280](../../DEVELOPMENT_PLAN/phase-280-runcontract-negative-controls-request-and-event-fixtures.md), [Phase 281](../../DEVELOPMENT_PLAN/phase-281-runcontract-negative-controls-journal-fixtures-and-reducer-p.md), [Phase 282](../../DEVELOPMENT_PLAN/phase-282-runcontract-negative-controls-lifecycle-and-per-row-registra.md), [Phase 285](../../DEVELOPMENT_PLAN/phase-285-contract-driven-per-model-evidence.md)
**Generated sections**: none

> **Purpose**: Project-specific testing policy for jitML. Defers to the
> doctrine for the per-tier stanza model, the standard testing stack, the
> seven test categories, and the test-organization invariants; names the
> jitML test stanzas — the ten declared in `jitml.cabal`, including the
> realness stanzas whose retained and successor scopes are owned by Phases
> `276`, `279`–`281`, and `284` — the doctrine-category mapping,
> and the integration/e2e verification boundary for typed run contracts.

## Behavioral realness and metric authority

The [Phase 300](../../DEVELOPMENT_PLAN/phase-300-behavioral-realness.md)
controls keep weight dependence separate from learning correctness. Positive
weights come from bounded actual Adam updates; aliases, helpers and imported
functions do not affect the behavioral verdict.

A reported metric and its self-computed hash remain a forgeable DTO.
`Realness.observeAdmittedMetric` instead consumes a production Store-admitted
completed checkpoint and executes its serving graph over the admitted physical
weight snapshot. Only this
opaque observation can support `admitObservedRow`; raw `admitRow` always refuses
measurement authority. Admission checks the requested checkpoint, architecture,
metric and the production device witness's substrate, backend, kernel hash,
canonical physical artifact path, artifact hash and executed identity. A
transplanted observation or changed field refuses. Controlled physical
checkpoint fixtures establish this engineering boundary; complete scientific
rows, actual device execution and convergence retain their ordered owners.

## Current Status

**Refactor boundary.** The campaign/resource contracts below are targets. Current
implementation does not acquire their safety or qualification authority from
this documentation change. The [ordered execution plan](../../DEVELOPMENT_PLAN/README.md#validation-foundation-refactor)
resolves current owners and transfers from superseded phase IDs. Historical
phase references below retain their original scope; they are not an alternate
execution order or future prerequisites of an earlier phase.

The selected bootstrap controls for current catalogue ownership are
inventoried in [sprint 290.1](../../DEVELOPMENT_PLAN/phase-290-ordered-plan-and-validation-foundation.md#sprint-2901-catalogue-and-ownership-schema).
Their focused selectors do not run the complete unit stanza or satisfy later
hardware, full-suite or real-input acceptance. The declared Linux CPU selections
and scoped gates passed for sprint 290.1.

The CPU test-identity inventory can be reproduced with
[`bootstrap/capture-test-inventory.sh`](../../bootstrap/capture-test-inventory.sh)
inside the admitted Linux CPU project container with the cluster stopped. Build
the project library first, provide bounded disk-backed `TMPDIR`, and enforce the
applicable one-job, 3-GiB GHC heap and container limits. The command rejects
ambient `TASTY_` variables, hashes each executable before and after listing,
checks the source stamp, and writes a candidate under `.build/runtime/validation/`.
It lists cases without running them; it does not itself admit hardware, prove
assertions, or stage a retained record. Capture scripts are outside the code-root
source digest and must be reviewed with the structured record.

Source-digest acquisition evaluates the digest before returning from IO. The
Phase 290 status control retains multiple unforced results and measures live
bytes after GC before comparing the hashes; retaining results must not retain
one full source snapshot per observation. The digest algorithm and freshness
checks are unchanged. Source-bound validation after a reader repair follows the
[ordered plan](../../DEVELOPMENT_PLAN/ordered-execution-plan.md).


**Implemented today.** `jitml-sl-canonicals` asserts the current literal trained
`LayerGraph`, its graph-derived parameter count, the single supervised-graph
checkpoint envelope, Store reload parity, and row convergence/evidence.
`jitml-backends` covers batched device gradients and correct-operator execution
against the finite-difference-validated pure oracle in the real `linux-cpu` and
`apple-silicon` lanes. The Apple cases compile generated MSL through the fixed
host bridge, execute the parallel dense/Conv2D/Conv3D/normalization opcodes on
the Metal GPU, and retain artifact-bound device witnesses. The obsolete
byte-frozen V1 fixture and the `cifar10-vit` frozen-Mixer 123,595-parameter
layout are retired. Development-plan status parity remains an executable unit
and documentation gate; this policy does not carry a second status ledger.

Phase `278`'s learning-signal controls separately test exact binomial-count
boundaries, rejection of every constant classifier, and strict regression
improvement over the held-out mean, including equality and binary64 extremes.
Store-admitted input-dependent fixtures distinguish successful learning signal
from metric provenance alone; publisher controls prove that the eligibility
boundary applies both checks. Historical supervised contract identities are
negative fixtures for journal freshness, not frozen numerical outputs.
Tiny ImageNet synthetic archive cases test canonical class order, ragged queues,
bounded-prefix consistency, class coverage in both training partitions, invalid
metadata rejection before bounding, and unchanged evaluation annotation order.
The real lane journals remain the authority for actual training and convergence.

The live GenericRL immutable-image proof reserves a sibling inside the selected
typed client budget before creating it. One helper receives **0.5 CPU / 512 MiB**,
no swap, **64 PIDs**, a read-only root, no network and a **64-MiB** temporary
filesystem. Actual Docker identity, image, command, ownership and limits are
checked after creation and immediately before start. A fixed helper name per
caller prevents two concurrent proofs from consuming the same reservation.
On the Mac profile, append `compose.lifecycle-bounded.yaml` after
`compose.cluster-bounded.yaml` for these live tests: the caller receives
**0.5 CPU / 3 GiB**, and caller plus helper fit the existing **1 CPU / 4 GiB**
slot. Synthetic inspector-rejection controls do not establish real runtime fit.

On the cluster-stopped Mac, the full negative-control command uses the normal
full-test slot reduced to **1 CPU / 6 GiB / no swap**, with a **3-GiB RTS heap**
and one Cabal job. An up-to-date Cabal cache still starts GHC for an ephemeral
test target; the smaller **1-GiB** compiler heap can overflow before tests run.
Treat dry-run readiness and actual full-command resource fit as separate checks.
The smaller scoped-artifact budget and the live lifecycle client/helper budget
remain separate; do not use this full-test slot while the cluster is running.

The unfiltered `jitml-negative-controls` stanza also runs complete local
families from the shared unit/SL modules, including compact policy/cohort,
initial-comparison, qualification, physical receipt/object and actual injected
five-child producer controls. Current exact inventories live in the owning
phase evidence rather than a second status/count ledger here. `LocalGateRegistry` checks the actual
Tasty trees against an independent family/root/leaf inventory; missing, duplicate,
aliased and misassigned registrations fail. `ProductBarLocalControls` separates
local predicate tests from the retained-lane positives left in
`ProductBarProvenance`. `TinyArchiveControls` and `TrpoFisherControls` retain the
original assertion bodies and positions in their original stanzas. This sharing
does not remove any original unit, SL or negative-control test. Coverage guards
establish registration structure; Phase `225` owns the reopened CPU behavioral truth
detection, and complete training/journal evidence remains necessary.

The on-policy unit controls inject distinguishable devices and failures to test
final-policy evaluation, action masks, episode boundaries and complete-cohort
rejection. Analytical GAE controls distinguish terminals, truncated successors
and continuing rollout cuts, including mixed vector slots and reset isolation.
The backend stanza exercises final evaluation and nonzero pre-reset bootstrap
through each real selected device. Canonical admission controls reconstruct
legacy recipe identities and reject their completed checkpoints, while retaining
current positive admission. These controls prove their own predicates and device
seams; they do not supply five independent training runs or convergence evidence.

The shared local gate also registers whole selected-device witness,
worker-publication, generic physical-proof, off-policy evaluation, raw-result
and AlphaZero evaluation families with independent anchors. Offline Docker/OCI/
Pod, Store and MinIO fixtures challenge the same typed refiners used by live
helpers without claiming a daemon or provider run. `GenericRlLiveControls`
shares the original whole generic Integration cases and appends them to Daemon;
no original leaf or assertion is removed. Backend arena fixtures must execute in
their real device lanes; registration and enumeration are not hardware passes.
No extraction changes phase ownership, external guards or global standing gates.
Actual source-bound validation stays in the Development Plan.

## Validation Evidence Boundaries

**Target; not implemented by this documentation change.**
[Validation execution](validation_execution.md) owns diagnostic/readiness versus
qualification authority. [Phase 290](../../DEVELOPMENT_PLAN/phase-290-ordered-plan-and-validation-foundation.md)
places status/dependency machinery and scoped gates before their first consumer;
the ordered plan assigns actual execution and campaign boundaries to later
owners after their prerequisites have closed. Current tests still include a shared complete-matrix acquisition;
selecting one integration leaf does not establish that only one row ran.

| Evidence | What it establishes | What it cannot establish |
|---|---|---|
| Diagnostic | A stated hypothesis and actual observation under a bounded envelope | Learning eligibility, final-source readiness or qualification |
| Readiness | Exact selected row/control on recorded inputs and resources | Complete lane coverage or unaffected behavior after a change |
| Engineering baseline | Actual hermetic/process/resource predicates in their proper lanes | A missing real device, trained cohort or remote service |
| Qualified row | Whole authentic cohort and completed physical/preservation seal | A complete lane without every other required row |
| Admitted lane | Exact full campaign join plus required consumer/closing checks | Another substrate or cross-substrate numerical parity |

All existing cases and assertion bodies remain obligations. Classify current
failures into hermetic logic, registration, stale fixtures and genuine runtime
admission; fix their causes. No known-failure allowlist, weakened assertion or
unavailable-lane pass is admitted. A selected substrate without its runtime
fails; cases owned by another explicit lane are registered there rather than
reported as skipped successes. Hermetic checks precede hardware work; checks
consuming newly produced lane records follow those actual prerequisites. An
earlier phase closes with the tests and inputs available at its own boundary.
Later production campaigns and cross-lane consumers are stronger obligations
of their later owners, and cannot retroactively gate the earlier producer.

Lane-local engineering cases consume their own lane's objects or hermetic
fixtures. Cross-lane journal/aggregate consumers have explicit CPU aggregation
ownership and run after all producer lanes; they are not prerequisites for each
hardware lane's local test command. Classification preserves every assertion and
requires independently checked inventories rather than skip/allowlist behavior.
The current registration must be changed before that target separation is claimed.
The plan orders all producer phases before these consumers; an unavailable
current hardware lane stops numerical execution at its owner. It does not permit
later phases to bypass that owner.

The maintained runner's controls include real child-tree ownership, observer
disconnect/reconnect, safety-owner death, silent/output-heavy children, bounded
capture, stale/incomplete measurement, cancellation escalation and cleanup. Use
bounded threshold injection and controlled allocations; do not exhaust the host.
Whole-campaign retention/consumer tests exercise accumulated objects, catalogue
publication and final joins. Isolated row success alone does not prove aggregate
working-set fit. Enumerating or statically checking a command is not executing it.

Every failing or unrun row is selectable through the production row mechanism
before another full campaign is attempted. Readiness records name source/image,
recipe/seeds, selected lane, actual resources, deadlines, outcome and evidence.
A shared-path change names affected earlier greens. Gate discovery itself starts
no training. Realness behavior belongs to reopened Phase 225; hardware execution
witnesses remain separate proofs. Final full required suites run after their
actual data prerequisites, even when all targeted checks passed.


## Doctrine Deferrals

This doc defers to [../../README.md](../../README.md) for:

- **Testing Doctrine** — every behavioural surface gated by a stanza; no
  spanning `tasty` tree.
- **Standard Testing Stack** — Cabal + `exitcode-stdio-1.0` + `tasty` +
  `tasty-hunit` + `tasty-quickcheck` + `typed-process` + `temporary`.
  Snapshot comparisons for renderer output are spelled with
  plain `tasty-hunit` equality assertions over `Text` / `ByteString`
  values; jitML does not depend on `tasty-golden`.
- **Test Categories** — Pure Logic, Parser, Property, Snapshot (pure-renderer
  output only), Integration, Daemon Lifecycle, Ephemeral-Cluster
  Infrastructure. Snapshot tests are restricted to deterministic,
  non-numerical renderer output — CLI help text, `CommandSpec` JSON, route
  tables, dashboard JSON, prerequisite renderings, cache keys, and other
  pure `Text` / `ByteString` artefacts — per [Snapshot Tests and the
  Prohibition on Numerical Fixtures](#snapshot-tests-and-the-prohibition-on-numerical-fixtures).
- **Test Organization** — one `test-suite` stanza per tier with `type:
  exitcode-stdio-1.0` and `tasty` as the in-stanza runner; project-specific
  stanzas under §Test Organization → project-specific stanzas.

## jitML Stanzas

The ten Cabal test-suite stanzas are declared in `jitml.cabal`. This document
owns their category and verification boundaries. Current phase state, remaining
work, blockers, and validation evidence live only in
[Development Plan → Closure Status](../../DEVELOPMENT_PLAN/README.md#closure-status).
A representative workflow, static browser matrix, declared evidence handle, or
fake browser runtime does not satisfy product-row evidence.

Live workload cases share the plan, pure reducer, receipt settlement,
placement/terminal lifecycle, append-only journal, and resource-safe interpreter
defined by [Typed Run Contract](run_contract.md). The common interpreter is the
only collector for the evidence-bearing Linux cluster supervised,
traditional-RL, Tune, AlphaZero, GC, and inference scenarios. The Sprint
`12.11` workflow matrix separately executes typed public-CLI subprocesses; it
does not invent an outer subscription for commands that own their reply or
produce no correlated event. Direct Apple forwarding and daemon-dedup cases are
explicitly scoped transport/placement smokes and are not treated as completion
evidence. The interpreter's transport establishes the event source (for a broker
source, an acknowledged admin `CREATE` of the reply cursor) before it publishes
and releases exactly what it established; the diagnostic
`ConsumerSessionConnected` socket-open event gates nothing. Stanza-specific
sections below state the required verification boundary and identify current
stand-ins where relevant.

The supervised live adapter tests the protocol the worker actually emits: one
exact terminal-epoch snapshot plus the proof-bearing completed checkpoint.  It
rejects earlier/out-of-range epochs, wrong-plan completion, non-finite values,
and a missing checkpoint.  This terminal snapshot is not counted as a complete
training iteration curve.

Sprint `19.4` keeps the product registry boundary in `jitml-unit`. Tests project
all 55 rows across all three substrates, pin representative semantic PlanIds,
exercise exact budget, seed, dimension, RL vector-environment, and
`InProcessRun` identity, reject duplicate and unprojectable batches, and require
WorkflowMatrix commands to use the projected
`internal train-and-publish-product-rows --<substrate> --row <rowId>` argv.
`JitML.Test.RunContract` owns report-admission tests: only a successful opaque
`CompletedRunEvidence ... (ProductScenarioCompletion kind)` carrying a matching
Store-admitted checkpoint is accepted. The admitted manifest must preserve its
exact SHA and match the projection's experiment, canonical row, `PlanId`, full
completion, budget/kind/criterion, every dimensionally defined update-count
relation, and Product runtime provenance. Traditional RL has no projected
optimizer-update plan axis: its admitted completion retains the trainer-measured
positive update count without comparing it to the removed heterogeneous
descriptor. The typed trainer boundary separately rejects zero counters and a
measured transition count that differs from the compiled plan, then binds the
measured update count unchanged into `TrainingEvidence`. Cross-experiment,
cross-plan, generic-origin supervised, missing completion, projection mismatch,
duplicate, orphan, and wrong-lane joins fail. E2E report
rendering tests may consume the opaque report, but cannot manufacture a generic
completion fixture.

At the historical Sprint `19.4` boundary, the unit suite proved that the
then-canonical non-supervised Product V1 form could be Store-admitted only with
exact transcript bytes, while then-non-product V1 and supervised V1 remained
outside completed admission. Phase `235` subsequently migrated the current
tests and writes to one self-describing checkpoint envelope with weight-only
and supervised-graph body variants. Publisher tests exercise stored/admitted
address equality, Product projection substitution rejection, and the separate
versioned tuning-transcript (`tuning-v2`) semantics rather than treating a
successful write receipt as eligibility.

| Stanza | Verification boundary | Final Tier | Owning Sprint |
|--------|--------------|------------|---------------|
| `jitml-unit` | `test/unit/Main.hs` covers current CLI, docs, prerequisite, env, app-error, plan, subprocess, bootstrap-script, cache, hot-reload, capability, RL framework, AlphaZero, tuning resume, checkpoint key/CAS/store, deterministic snapshot preparation, canonical original/scoped/payload-SHA descriptor reconstruction and tamper rejection, zero-payload-object commit admission/GC, unique reservation attempts plus marker-conflict/leaked-entry/marker roots, the canonical versioned `ExperimentGcFence` path and experiment/revision/writer-root-epoch/reservation/history validation, contiguous generation histories, experiment-scoped writer/GC CAS transitions including cross-snapshot parent overlap, epoch increments on reservation register/unregister, complete-root-view epoch bracketing, exact fresh-plan missing-intent discovery/persistence and whole-view restart before no-op, late ready/published-transient recovery classification and cleanup, absent-target rejection without exact `Executing`/`Reaped` history, exact-epoch `Open`/`Cancelled` → `Planned` despite sibling GC-only revisions, `Planned` → `Cancelling` writer insertion, durable byte-identical immutable cancellation-artifact settlement without semantic-intent deletion to complete `Cancelled`, delayed-helper idempotence, no premature re-arm, executing/reaped writer rejection, post-`Reaped` intent cleanup, and helpable exact-executing authorization through Store's sole destructive `executeAuthorizedGcIntents` export without cancellation-artifact retirement, whole-intent cancellation and terminal-state contradictions, commit-inclusive one-snapshot GC events, strict protobuf-hex decoding, `.jmw1` encode/decode, TensorBoard scalar-event codec / TFRecord writer / sidecar, Grafana fixture, frontend bundle/panel/demo-route surfaces, the structural `ValidatedCheckpointCompletion` boundary plus Store-admitted completed-checkpoint gate, total ProductRow projection/batch identity, opaque completed-product report admission, the generated reducer-property suite (`JitML.Test.ReducerProperties`), the per-row negative-control registration guard (`JitML.Test.NegativeControls.PerRow`, the twin of the guard the negative-controls stanza runs beside the controls it guards), pure all-model workflow-matrix enumeration, and inference-reply matching by both `callId` and experiment hash. It also checks all eleven canonical supervised learning rates (`3e-3` for `fashion-mnist-resnet`, `1.1e-3` for `cifar10-resnet20`, `1.5e-3` for `cifar10-vit`, and `1e-3` for the other eight rows), rejects zero/negative/NaN/infinite values, proves rate-sensitive `PlanId` identity, and observes exact Publisher callback propagation. | Pure Logic + Parser + Property + Snapshot | Sprint 10.6 / Sprint 12.1 / Sprint 19.4 / Phase 262 |
| `jitml-integration` | `test/integration/Main.hs` covers typed process results, bootstrap/live-rollout renderers, route-table snapshots, real-binary spawn, filesystem-backed MinIO checkpoint/inference/resume, local Linux CPU weighted checkpoint inference, partial-manifest rejection, routed MinIO/Pulsar behavior, exact 34-topic bootstrap evidence, daemon settings, Kind/RBAC rendering, Dhall numerics, oneDNN probing, and typed service command shapes. Its checkpoint/GC boundary covers scoped candidate conflicts, complete fail-closed ListObjectsV2 pagination and token echo/global ordering, atomic MinIO byte-plus-ETag coordination reads and CAS, canonical `ExperimentGcFence` path/identity/revision/writer-root-epoch/reservation/history validation, cross-snapshot writer/GC authorization and recovery, marker-conflict retained-entry protection, epoch increments on reservation register/unregister, complete-root-view epoch bracketing, exact-epoch planning with sibling GC-only revision tolerance, `Planned` → `Cancelling` crash recovery through byte-identical immutable cancellation persistence without intent removal, complete `Cancelled`, delayed-helper idempotence, exact-executing help without cancellation-artifact retirement, post-`Reaped` ready/published intent cleanup, durable cancelled/ready/published recovery, commit-inclusive exact deletion outcomes, idempotent already-absent DELETE, stored-substrate ready replay, and pre-capability weighted/unweighted Workload rejection of noncanonical bucket/key aliases and Store-owned control prefixes. The independent Product inventory uses one self-describing envelope: supervised rows carry supervised-graph bodies with no companion pointer; RL, AlphaZero, and tuning rows carry weight-only bodies with exactly one family-appropriate content-addressed companion pointer. The independently versioned `tuning-v2` transcript payload is re-read and header-bound separately; it is not a checkpoint-envelope version. Missing, duplicate, orphaned, and substituted pointer mutations fail. Its evidence-bearing live workflow cases execute `runLiveWorkflow` over typed topics/subscriptions, exact reducers, closed workload observations, a terminal/evidence join, diagnostics-before-cleanup, and retained journals. The command-owned startup capability, complete projection-batch ProductScenario resource, invocation-bound version-2 `RawCompletedTraining` completion DTO (not a checkpoint-envelope version), version-`4` authenticated journal with detached compact qualification, and parent-side exact Store re-admission bind every ordered ProductRow record. The uniform WorkflowMatrix remains public-CLI executable-outcome coverage, while exact Apple forwarding and duplicate-delivery cases are explicitly non-completion transport/placement smokes. Dated counts and current gate evidence live in the owning phase files. | Integration | Sprint 12.2 / Sprint 12.11 / Sprint 12.12 / Sprint 12.13 / Sprint 5.18 / Sprint 12.16 / Sprint 19.4 / Phases 261–262 |
| `jitml-sl-canonicals` | `test/sl-canonicals/Main.hs` covers the canonical SL `(dataset, model)` matrix, dataset parsing, Training command/event envelope round-trips, exact canonical epoch-permutation replay, and every row's read-time SHA verification, literal trained-`LayerGraph` feature/block parity, fixed `TrainingBudget`, measured update proof, completed-training witness, convergence statistics, single-envelope checkpoint write/reload, trained-versus-Store-loaded inference parity, and infer-before-complete rejection. The current `cifar10-vit` assertion derives its 8×8-patch/16-token graph parameter count and one physical graph-ordered `supervised.weights` shape from the literal graph; the obsolete Sprint `10.6` 123,595-parameter frozen-Mixer slices are not used as current truth. No per-substrate numerical fixtures are committed. | Integration (project-specific) | Sprint 10.6 / Sprint 12.3 / Phases 24, 235–246, and 28 |
| `jitml-rl-canonicals` | `test/rl-canonicals/Main.hs` covers the RL algorithm catalog, canonical-game surface, RL command/event envelope round-trips, representative measured convergence, and AlphaZero metrics. Sprint `20.1` relocated the deterministic `runRLLoop`, simulator-loop runners, and `deterministicStep` into `test/rl-canonicals/Support/`; tests that exercise them carry a `scaffolding:` title prefix and are not product evidence. Phase `25`/`28` make this row-complete: every documented algorithm/env row dispatches to its named environment, updates learned state where applicable, writes completed artifacts, and has named integration/e2e evidence. No per-substrate trajectory or reward-distribution fixtures are committed. | Integration (project-specific) | Sprint 12.4 / Sprint 20.1 / Phase 25 / Phase 28 |
| `jitml-hyperparameter` | `test/hyperparameter/Main.hs` covers sampler / scheduler / pruner axes including TPE, the TPE worked-example Dhall decode, sampler resume equality (replay an event log → next-batch matches first-pass), checkpointable trained weights for measured trial objectives, fixed trial-budget completion, promoted-checkpoint eligibility, and Tune command/event envelope round-trips. Sampler trial values are checked as properties rather than committed numerical sequences. | Integration (project-specific) | Sprint 12.5 |
| `jitml-backends` | `test/backends/Main.hs` covers per-substrate JIT backend validation, symmetric across all three backends for the family and MLP surfaces: generated kernel compile/load/run + family/output-count symbols, weighted-family numeric correctness vs the pure `JitML.Numerics.FamilyReference` oracle, MLP forward/backward/batched-gradient/input-gradient vs the pure `JitML.Numerics.Mlp` network, the PPO/DQN/QR-DQN/HER/DDPG/AlphaZero device trainers (via the injected `JitML.Numerics.MlpDevice` backend), run-to-run bit-determinism, benchmark-candidate measurement, and tuning-cache persistence — each substrate's cases run **for real** in their own lane (Apple host-native Metal; linux-cpu oneDNN in the `jitml` container; linux-cuda CUDA in the `jitml-cuda` GPU container), selected with `jitml test jitml-backends --<substrate>`; the orchestrator synthesizes the backend stanza's `-p <substrate>` filter and `-fcuda` on `linux-cuda`, with **no skipped tests**. Correctness is asserted within-lane against the in-process pure-Haskell oracle within `1e-3`; no cross-substrate cohort | Integration (project-specific) | Sprint 12.6 |
| `jitml-daemon-lifecycle` | `test/daemon-lifecycle/{Main,SigtermRegression}.hs` covers lifecycle ordering, endpoints, opaque role-derived borrowed subscriptions, receipt-bound equal-payload delivery, strict decode failure, handler and settlement failure, owned cleanup, bounded persistent consumption, exact Coordinator topic/readiness state, role/domain dispatch separation, per-command dedup commits that survive later batch cancellation, Engine publication-entry refusal after the captured deadline, and actual compiled Engine/Webapp processes. Its companion unit groups cover dynamic log/retry/batch/SLO policy and the keyed Apple host workload registry, including duplicate/unknown/terminal Stops and bounded drain. Process cases exercise adjacent LiveConfig fail-closed loading; unchanged, valid changed, malformed-live, and immutable-Boot SIGHUP decisions; dynamically resized/expired dedup state; SIGTERM readiness loss; configured drain deadlines; forced-cleanup joins; and clean Webapp reload/termination. | Daemon Lifecycle | Sprint 12.7 / Sprint 5.18 / Sprint 12.16 |
| `jitml-e2e` | `test/e2e/Main.hs` covers route, bucket, publication, browser-contract, demo HTTP including generated stream routes, deployment, report-card, no leaked `jitml-e2e-*` clusters when `kind` is present and the active Docker context answers `docker info`, typed live-plan surfaces, browser-evidence mount/capability isolation, reporter wiring, and structural workflow assertions. Live execution borrows an existing publication without deletion or owns an auto-bootstrapped cluster and always releases it; primary failure is preserved when cleanup also fails. Phase `262` creates exactly 55 positive tests from the command-owned catalogue, binds their exact row/PlanId/artifact/measured identities through the real API/UI path, and returns a separately authenticated browser journal. | Ephemeral-Cluster Infrastructure | Sprint 12.8 / Sprint 12.11 / Sprint 12.13 / Sprint 12.16 / Phase 27 / Phase 28 / Phase 262 |
| `jitml-negative-controls` | **Owned by [Phase 277](../../DEVELOPMENT_PLAN/phase-277-negative-control-suite.md) and wired into `jitml test all`; extended by Phases [`280`](../../DEVELOPMENT_PLAN/phase-280-runcontract-negative-controls-request-and-event-fixtures.md), [`281`](../../DEVELOPMENT_PLAN/phase-281-runcontract-negative-controls-journal-fixtures-and-reducer-p.md), and [`282`](../../DEVELOPMENT_PLAN/phase-282-runcontract-negative-controls-lifecycle-and-per-row-registra.md).** `test/negative-controls/Main.hs` (backed by `src/JitML/Test/NegativeControls.hs` and its `Core`, `Request`, `Event`, `Journal`, `Lifecycle`, and `PerRow` modules) commits one tasty case per known-invalid fixture, grouped by pipeline stage (`Gate`, `Request`, `Event`, `Journal`, `Lifecycle`, `PerRow`; every stage is populated and none is deferred). A control passes only when the production gate rejects its fixture **for the reason it names**: acceptance, a rejection for a different reason, and an unbuildable baseline each fail the stanza. `Request` controls drive valid-baseline-plus-injected-defect raw requests through `resolveRun`, the workload plan resolvers and transport parsers, `projectProductRow`, and `mkCohort`; `Event` controls drive gap, duplicate, wrong-plan, malformed, non-finite, missing-terminal, and completion-before-budget streams through the contract combinators and the live supervised/RL, tuning, and AlphaZero reducers; `Journal` controls persist a Store-admitted journal in-process, then omit, substitute, or mismatch its manifest identity (unsigned, and re-signed by a key holder) and read it back through the production reader, Store admission, and portable lane-journal admission. `Lifecycle` controls run the production live interpreter over scripted scenarios that each make one thing go wrong (a refused establishment, a failed settlement, a workload that never terminates, a cleanup that fails) and require it to withhold completion for the specific reason named, and `PerRow` controls run three known-invalid fixtures for every `ProductRow` of the registry (an invalid request, a wrong-plan event, and a foreign Store admission), derived from the registry so a new row is registered without anyone remembering to. A fixed-seed subset of the reducer properties also runs here. `pendingProductionControls` is empty and a stanza case fails if it is not. Current status and validation evidence live in the development plan. | Integration (project-specific) | Phase 277 (legacy Sprint 32.1) / Phases 280–282 (legacy Sprints 32.4–32.6) |
| `jitml-model-convergence` | **Established under [legacy Phase 33](../../DEVELOPMENT_PLAN/README.md#legacy-to-new-phase-map); declared and wired into `jitml test all`.** [Phase 285](../../DEVELOPMENT_PLAN/phase-285-contract-driven-per-model-evidence.md) makes it a contract-driven grader: it reads `JITML_SUBSTRATE` (default `linux-cpu`), admits that lane's pinned retained journal through the production reader against the validated projection, and per `ProductRow` asserts convergence against an independent external criterion, learning telemetry, committed deterministic performance bounds bound to the artifact identity, and plan/experiment/manifest/cohort binding, with typed missing/duplicate/cross-plan failures and mutation controls. It fails closed when the lane's journal is stale, trains and infers nothing, and cannot recover what the journals do not retain. | Integration (project-specific) | Sprint 33.1 / Sprint 33.2 / Phase 285 |

Sprint `10.6` records historical pre-IR execution counts and diagnostics. The
current policy requires the complete unit run to include the graph-runtime,
permuted-training/fitted-transform, typed-rate recipe/refinement, `PlanId`
sensitivity, and Publisher propagation checks; structural passes cannot replace
the phase-owned live/integration, standing, docs, and code-quality gates.

The table states the current verification boundary, not phase status.
`jitml-negative-controls` grades known-invalid fixture rejection through the
production gates but is not a substitute for the contract-driven production
evidence of the live lanes; `jitml-model-convergence` is only as current as the
retained lane journals it grades. Current closure evidence lives only in the
Development Plan.

Each stanza is `type: exitcode-stdio-1.0` with `tasty` as the in-stanza
runner. A single `tasty` tree spanning all tiers is forbidden per doctrine
`Test Organization`.

## Doctrine Category → Stanza Mapping

| Doctrine Test Category | Owning Stanza |
|------------------------|---------------|
| Pure Logic | `jitml-unit` |
| Parser | `jitml-unit` |
| Property | `jitml-unit` |
| Snapshot (pure-renderer output only) | `jitml-unit` |
| Integration | `jitml-integration`, `jitml-sl-canonicals`, `jitml-rl-canonicals`, `jitml-hyperparameter`, `jitml-backends`, `jitml-negative-controls`, `jitml-model-convergence` |
| Daemon Lifecycle | `jitml-daemon-lifecycle` |
| Ephemeral-Cluster Infrastructure | `jitml-e2e` |

The four `*-canonicals`/HPO/backends rows, plus the two 2026-07-05 realness
rows (`jitml-negative-controls`, retained by Phase `277` from legacy Phase
`32`; `jitml-model-convergence`, legacy Phase `33`), are **project-specific Integration** stanzas under doctrine §Test
Organization's project-specific stanzas allowance — extensions of the
Integration category, not parallel test systems.

`jitml test all` fans out to every test stanza above through structured process
results. Each target becomes `Passed transcript`, `Failed failure`, or
`NotRun blockedBy`; a fail-fast invocation therefore cannot fabricate passes
for work that never ran. Failures retain the command, stdout, stderr, non-zero
exit, and duration. Suite status, counts, and duration are a pure projection of
the append-only invocation journal. Live workflow journals remain inside their
own test cases; the `--live` measurement layer launches no post-test probe and
only projects those journals (see [Live Report Card](#live-report-card)). See
[Evidence Journals and Reporting](run_contract.md#evidence-journals-and-reporting).

For the Apple product lane, `jitml test all --apple-silicon` is the host-native
full-lane gate: it preflights Metal, binds substrate-backed stanzas through
`JITML_SUBSTRATE`, runs the complete authenticated ProductScenario batch, and
fails closed when the fixed bridge, Metal runtime, host Engine daemon, or live
publication is absent. The separate
`jitml test jitml-e2e --live --apple-silicon` invocation owns the live browser
consumer. It must refine an authenticated 55-row browser-result journal before
its Haskell e2e body can pass. Neither command may replace a failed supported
row with an unsupported or skipped result.

A green `jitml-integration` acquisition also writes the authenticated portable
lane-journal candidate to
`.build/runtime/product-lane-journals/<substrate>.json`. Unit coverage exercises
its canonical encoding, exact digest pin, current projection order, and refined
completion identities; only the real substrate lane can issue closure evidence
for its tracked
`DEVELOPMENT_PLAN/attestations/<substrate>-product-lane-journal.json` file.
Retain the version-`2` candidate byte-for-byte together with its exact detached
qualification object directory; admit the main digest and complete explicit
object map against the current projection before closing the lane phase.
Version-`1` lane bytes are historical and typed stale after their digest pin is
checked, rather than silently decoded as the current schema.

The CPU-only aggregation tests consume all three retained journals without
executing accelerator code. They exercise exact lane/row coverage, projection
identity, digest and schema rejection, incomplete status rejection, and measured
report regeneration. The integration stanza admits the retained merged artifact
through this same production boundary. Aggregate counts never come from the
seven-column Markdown fragments.

Substrate-selected runs serialize stanzas so live tests do not contend over one
cluster/device. `jitml test <stanza>` uses the same result shape for one target.
Style and code-quality commands remain separate; use `docker compose run --rm
jitml jitml lint *` and `docker compose run --rm jitml jitml check-code` inside
the headless `jitml:local` service.

## Project-Specific Stanza Notes

### `jitml-sl-canonicals` — SL canon coverage

The current body exercises the eleven canonical cells from
`src/JitML/SL/Canonicals.hs`, verifies dataset fetch and SHA validation through
`HasMinIO`, round-trips Training command/event envelopes, and asserts the
fixed-budget trained-artifact contract for every SL row: complete budget,
convergence-statistics payload, checkpoint reload, inference eligibility, and
infer-before-complete rejection. No `.txt` / `.json` files of hardcoded
per-epoch loss values are committed — see [Snapshot Tests and the Prohibition
on Numerical Fixtures](#snapshot-tests-and-the-prohibition-on-numerical-fixtures).

The retained Sprint `10.6` compact-Mixer counts are historical diagnostics, not
the current graph contract. Current cases derive the literal ViT parameter
count from its 8×8-patch/16-token trained `LayerGraph`, require one physical
`supervised.weights` object of that exact graph-ordered length, and prove
trained-versus-Store-reloaded inference parity. The ProductRow plan supplies
**2,000** training examples, forty epochs, batch size 128, **80,000** processed
examples, **640** successful optimizer updates, and the typed `1.5e-3` rate.
Phases `245`–`246` own the literal-graph convergence and completion closure;
Phase `262` separately owns the browser/e2e consumption of authenticated live
evidence.

### `jitml-rl-canonicals` — RL canon coverage

The current body checks entries in `algorithmCatalog`, verifies same-substrate,
same-seed run-to-run trajectory equality
(two fresh runs compared bit-for-bit against each other — no stored
trajectory file), property-tests the canonical environments (legal-move
generation, terminal detection, draw conditions for Connect 4, Othello,
Hex, and Gomoku), and round-trips RL command/event envelopes. Sprint `12.15`
requires and now validates that every RL algorithm row and every AlphaZero game
has a fixed budget, completed-training witness, stand-alone
convergence-statistics payload, checkpoint reload, inference/rollout
eligibility, and infer-before-complete rejection for the `linux-cpu` baseline.
No per-substrate trajectory, reward-distribution, or AlphaZero transcript files
are committed.

`KeyDoorGrid-v0` is the required visual discrete-control canonical demo target
introduced by the Phase `8` / Phase `9` replacement work. Its tests assert
same-seed map generation, legal-action masks, key pickup, locked-door
transition behavior, goal termination, render-frame determinism, and run-to-run
trajectory equality without committed trajectory fixtures.

Sprint `20.1` keeps the historical deterministic loop and simulator-runner
checks only as test scaffolding under `test/rl-canonicals/Support/`. Those test
titles begin with `scaffolding:` so the relocated `deterministicStep`,
`runRLLoop`, and `runSimulatedEpisode*` helpers cannot be mistaken for product
runtime evidence.

The ALE-backed `atari-subset` path is optional runtime support only, not a
required canonical demo dependency. Mandatory tests may assert the no-ROM
fail-closed diagnostic without possessing ROM bytes. Any real ALE smoke run is
manual/opportunistic and requires an explicit ignored user-provided ROM
path/object plus a generated or externally supplied runtime shim; commercial
ROM bytes and C/C++ adapter sources are never committed or baked into images.
JIT compiler inputs and project-owned native adapter sources remain generated
only by Haskell renderers.

### `jitml-hyperparameter` — sampler / scheduler / pruner reproducibility

The current body checks the local `Grid`, `Sobol`, `Random`, `TPE`, `GPBO`,
`GeneticAlgorithm`, `NSGA2`, `MuLambdaES`, `CMAES`, `EvolutionStrategies`,
and `PBT` samplers; `Fifo`, `SuccessiveHalving`, `Hyperband`, and `ASHA`
schedulers; and `NoPruner`, `MedianPruner`, and `PercentilePruner` pruners.
Sampler behaviour is exercised as properties — sampler state is a pure
function of its seed and event log, two runs produce bit-identical
trial-spec sequences, and `replaySweep` over a recorded event log yields
the same next-batch as the first-pass dispatcher. The stanza also covers
sampler-label parsing, the `experiments/mnist-tune.dhall` TPE
worked-example decode, and Tune command/event envelope round-trips. No
committed numerical trial-value fixtures.

### `jitml-backends` — per-substrate within-substrate determinism

The current body checks that every local substrate has deterministic engine
flags and that checkpoint weight-only tensor selection is substrate-independent.
It also routes the generated oneDNN/CUDA/Metal primitive
kernels through the shared cache artifact loader, loads `jitml_kernel` and
`jitml_kernel_family_name` / `jitml_kernel_output_count` with `dlopen`,
verifies the reported family and output length, and asserts three successive
FFI runs return bit-identical output (run-to-run determinism only — no
stored output bytes). It also dispatches a generated family kernel through
the local `HasEngine` interpreter and checks the loaded family metadata at
that boundary. There is **no cross-substrate cohort, no tolerance band, and
no `jitml verify cross-backend` command**: cross-substrate equivalence is not
asserted (RNG draws + float reduction order differ across substrates per
[determinism_contract.md → The Contract](determinism_contract.md#the-contract)).

Each substrate's cases run **for real** in their own lane and **none are
skipped**: Apple Metal writes cached MSL metadata and executes through the fixed
host Metal bridge on the host GPU, `linux-cpu` oneDNN runs in the `jitml`
container, and `linux-cuda` runs in the `jitml-cuda` GPU container.
A lane is selected with the public substrate flags, for example
`jitml test jitml-backends --linux-cpu` or `jitml test jitml-backends
--linux-cuda`; the orchestrator synthesizes the backend stanza's
`-p <substrate>` filter and adds `-fcuda` for `linux-cuda`. The lower-level
`--test-options='-p <substrate>'` tasty passthrough remains available for
ad-hoc runs.

**A `jitml-backends` case name contains exactly one substrate token.** Selection
is a tasty `-p` substring match against the whole test path, so a name carrying
two tokens is pulled into both lanes — including one whose toolchain is absent,
where it fails on a missing compiler rather than being skipped — and a name
carrying none runs in no lane at all, which the no-skipped-tests rule forbids. A
cross-lane case is therefore named for the lane whose container must run it and
describes the other side without naming it, for example "linux-cuda batched MLP
gradient is bit-identical to the oneDNN lane".

Two independent equalities are asserted here, both within a substrate:
**kernel-output** reproducibility (repeated runs of one kernel return identical
values) and **artifact-byte** reproducibility (the same rendered source compiled
twice yields identical bytes — see
[determinism_contract.md → Artifact Reproducibility](determinism_contract.md#artifact-reproducibility)).
No cross-substrate equality is asserted.

This one-real-lane-per-substrate model is the test-stanza instance of the
project's [Substrate-affinity phasing](../../README.md#substrate-affinity-phasing)
doctrine: each accelerator lane is exercised on its own host with no
cross-substrate cohort. The development plan generalizes it to whole phases —
each closure phase validates Linux CPU and at most one additional specific
OS/device set, and a later Linux CPU phase aggregates already admitted lane
evidence. Phase and sprint gates follow numerical order and use no future
implementation or evidence — bound, with
deterministic enforcement, by
[`DEVELOPMENT_PLAN/development_plan_standards.md` rule M](../../DEVELOPMENT_PLAN/development_plan_standards.md).
Phase order, blockers, and closure status live in the development plan, not here.
The unit suite owns the executable product-truth guardrails for that plan:
`test/unit/Main.hs` checks the `ProductRow` matrix floor, and `test/unit/JournalDerivedStatus.hs`
checks the evidence-derived status registry: the status relation over fixtures (one
case per `Unmet` reason, each proving a closure claim is refused), the frozen
legacy-attested class and the pinned obligations of every evidenced sprint, the
plan-structure rules, the validation record's tamper controls, the source digest
against golden vectors computed by an independent implementation, and the worktree's
phase documents against the projection of the committed evidence. Projection tests
are fixture-driven so they cannot go red when committed evidence goes stale; exactly
one test admits a committed lane journal.

The I/O seams that turn committed files into that projection are covered over
temporary repository trees, not by their pure cores alone. The evidence loader has
an `...In root` form (`loadEvidenceIndexIn`), and the composed `docs check`
(`checkDocsWith`) takes its root, cap, catalogue problems, and report source in a
`DocsCheckEnvironment`, so the unit suite runs the real disk reads and the real
composition over a fixture tree and asserts the specific drift keys: a closure claim
while the verdict is refused, a lying phase header, an unlisted plan document, a
misnamed validation record, and an over-cap Closure Status. `jitml test` and `jitml
docs status` are covered through the production entry point: the unit binary doubles
as a `jitml` executable when `JITML_UNIT_CLI_WORKER=1`, and the cases run the real
command line as a child of it, in a fixture repository with a fake `cabal` on its
`PATH`, so the test process's own working directory, `PATH`, and standard streams
are never touched. The two worktree-parity cases of the registry group run the
production loader on the worktree on purpose: they are the `jitml-unit` face of the
`docs check` header-versus-projection rule, so they are expected to change together
with a sprint document header when committed evidence changes.
It also covers the Sprint `20.2` ProductTruth lint boundary: direct product
source mentions of enforced fossils are rejected, product-reachable imports of
relocated scaffold modules fail, and no `ProductRow` implementation names an
entry from `nonProductScaffolding`.
Phase `278` adds three suites. The ProductTruth bar-scanner controls pair every
layout the scanner must see through (a field split over lines, a helper around a
target, a renamed measurement, a split cohort constructor, an operator before the
last argument, a table projection with something added to it, the positional bar
constructor) with a benign twin. They excuse constructor and record patterns
while keeping every expression that merely resembles one rejected, and they run
the gate itself over a temporary repository tree so that its file walk,
repository-relative exemptions, and import walk are seen through findings rather
than through their absence. A zero-finding control covers the repository's own
`src/` (with the size of the gate's own walk asserted, since a gate that read
nothing also reports nothing), and further controls mutate the real registry and
table sources to prove they are analysed rather than skipped. The served-metric
suite runs the exact served-byte check against real Store-admitted checkpoints:
tolerance boundaries (including that the regression allowance scales with the
reported value), typed rejections, replay of each example's own input (a
classification checkpoint whose served class and a regression checkpoint whose
served value depend on the input, over interleaved, asymmetric evidence, so a
replay that reuses one input or misaligns labels or targets cannot reproduce the
honest metric), the extracted post-admission gate, and the supervised publisher
over a real local Store. The
external-bar suite admits the retained `linux-cuda` lane journal through the
production reader as a regression net for the observation gate and rebuilds all
55 ProductRow bars from the canonical tables.
Current lane evidence and any withdrawn historical evidence live in the
development plan and its attestations, not in this policy.

`jitml-unit` owns the CUDA runtime-probe parser snapshots for `nvcc`,
`nvidia-smi`, and `ldconfig`, plus the guarded CUDA benchmark-runner preflight
checks for wrong-substrate rejection, unavailable runtime summaries, and
available-runtime fail-closed behavior; `jitml-integration` owns the live probe
attempt through typed subprocesses. The same split covers the Metal runtime
probe snapshots and the guarded Metal benchmark-runner preflight checks. On
`apple-silicon` the live Metal path writes `<hash>.metal.json`, calls the fixed
bridge, and JIT-compiles the Metal shader via
`MTLDevice.makeLibrary(source:)` on the host GPU. The Apple `jitml-backends`
lane therefore needs a visible host Metal device plus a loadable fixed bridge;
each substrate's lane runs its own cases for real with no skipped tests. See
[../engineering/jit_codegen_architecture.md → Apple Silicon Fixed-Bridge Metal JIT](../engineering/jit_codegen_architecture.md#apple-silicon-fixed-bridge-metal-jit).
Only within-substrate bit-for-bit reproducibility is asserted; there is no
cross-substrate drift check and no tolerance band. See
[determinism_contract.md → The Contract](determinism_contract.md#the-contract).

### `jitml-negative-controls` — committed known-fakes must be rejected

**The retained pure gate-soundness scope is owned by
[Phase 277](../../DEVELOPMENT_PLAN/phase-277-negative-control-suite.md)
(legacy Sprint `32.1`; declared in `jitml.cabal` and exposed through
`jitml test all`); the request, event, and journal controls and the reducer
properties are the Phase `280` and `281` extension of the same stanza, and the
lifecycle and per-row controls are Phase `282`'s.** The
realness contract requires a gate that is not self-authored or
self-referential. `test/negative-controls/Main.hs` therefore commits known-invalid
artifacts, pairs each with the production gate that must reject it, and **fails
the build if any fixture is accepted or is rejected for a reason other than the
one its control names**.

Each control is one tasty case named after it, tagged with the pipeline stage it
exercises:

| Stage | Fixtures | Production gate driven |
|-------|----------|------------------------|
| `Gate` | Hand-built known-fake row evidence, bars, and codegen text | `RowAssertions`, `ExternalBars`, codegen renderers |
| `Request` | Valid raw request plus one defect: zero/negative/out-of-range quantities per run kind, blank identities, run-plan and transport versions, invalid placement, empty/duplicate seeds, derived-quantity and cardinality relations, tuning-spec dimensions, incompatible or unknown algorithm/environment pairs, unknown game/sampler/scheduler/pruner, completed-training kind/unit dimensions | `resolveRun`, the workload plan resolvers and transport parsers, `projectProductRow`, `mkCohort`, `refineCompletedTraining` |
| `Event` | Valid event stream plus one defect: gaps, conflicting duplicates, wrong plan, malformed and undecodable payloads, non-finite measurements, missing terminals, completion below or beyond its declared budget | `JitML.Run.Contract` combinators, live supervised/RL reducers, tuning and AlphaZero completion contracts, protobuf event decoders |
| `Journal` | A journal written by the production writer from Store-admitted evidence, then corrupted: storage success without admission, caller-held or another row's completion at the inference-eligibility gate, manifest identity omitted, zeroed, foreign, or mismatched with inference (unsigned and re-signed by a key holder), cross-row/substrate admission, stale-invocation copy, lane-journal digest/content/canonical drift | `Checkpoint.Store` admission, `Pipeline.markInferenceEligible`, `Report.productScenarioCompletion`, `ProductScenarioJournal` reader, `ProductLaneJournal` admission |
| `Lifecycle` | The live interpreter run over a scripted scenario that makes exactly one thing go wrong: an acquisition, establishment, or publication that fails or throws; a placement, source, or transport that does not fit the completion boundary; a reducer rejection (which must be nacked), a settlement that fails before completion or at the final acknowledgement, each transport failure a consumer can report; a workload that fails, whose probe fails (never treated as absence), or that never terminates (each observation state, and a timeout with the terminal but no evidence, the evidence but no terminal, or no response); local precondition, command, evidence-resolution, incompleteness, and reducer failures; a placement, event-source, owned-object, or diagnostics cleanup that fails or throws; and the conflicts of the pure terminal/evidence join | `runLiveWorkflow` (with `withOwnedCleanup`) and the completion join of `JitML.Test.LiveWorkflow` |
| `PerRow` | For every `ProductRow`: its own request with a zeroed budget quantity, its own plan fed into its kind's live contract with another row's plan stamped on the event, and a completed checkpoint the Store admitted for another row | `projectProductRow`, the supervised and RL live reducers, the tuning and AlphaZero completion contracts, `Report.productScenarioCompletion` |

Pure controls stay pure; controls that need a file system or a Store are
effectful (`effectfulControl`) and their check runs in `IO`. Request and Event
controls are valid-baseline-plus-injected-defect perturbations whose
accumulated rejection is compared whole, so such a control cannot pass because
its baseline was already invalid or because a second defect was reported beside
the injected one. Two payload kinds are matched more loosely: the plan-id
mismatch transport controls pin the single error and the tampered id but not the
derived hash, and the protobuf wire-decoder controls match the start of the
decoder's free-text message. Journal and Gate controls assert the specific
constructor or message that names the guard with a weaker comparison: a Journal
control compares the whole rejection where its payloads are stable and
otherwise pins the constructor names or one message fragment
(`singleJournalError` also requires it to be the only error), and a Gate
control requires each expected failure message to be named while tolerating
further messages beside them. A Lifecycle control compares a whole rejection (the
primary failure with its payload, the placement kept, the completion facts that
survived, the diagnostics, the retained cleanup issues, the hooks the interpreter
drove, and the milestone order of its journal), so it also proves the run was not
rejected for some other reason; a run the interpreter completes is reported as an
accepted fixture. A PerRow control compares the whole rejection its kind yields
(an invalid request), the kind's specific plan-mismatch violation after accepting
the row's own event (a wrong-plan event), or the four identity mismatches
(experiment, plan, canonical row, manifest plan) of a foreign admission. The
stanza additionally asserts that every request baseline refines, that the
journal baseline is admitted by the production reader, that the lifecycle
baselines complete and both arrival orders of the workload terminal and the
completed evidence mint the same completion (the same placement, terminal fact,
evidence, diagnostics, and set of journal records, with each order's evidence
equal to the events the scenario delivered; the evidence is a real value, the
events the reducer accepted, so a different evidence is a difference), and that
every registry row is a sound baseline for its controls. A registry guard
requires every non-deferred category to have controls (and a deferred category to
have none), control names to be unique, and `pendingProductionControls` to be
empty: a pending control is a failure, never a green assertion. A harness self-test proves that an accepted
fixture, a wrong-reason rejection, and an unbuildable baseline each fail a real
tasty run, and pins the verdict helpers every control's verdict comes from (`rejectedWith`,
`rejectedWhere`, `rejectedOnlyWhere`, `withFixture`, `gateRejected`) on the
inputs they must not pass, so a helper that waved a defect through cannot turn
the controls built on it into controls that pass for any reason.

Some illegal states cannot be produced by the production adapters and are
covered at the boundary that stops them rather than by a fixture that cannot be
written: `Quantity` units are type-indexed, so unit-swapped quantities are
compile-time errors; and an `EventId` is derived from plan, kind, and key, so
the workload adapters cannot emit a same-key/different-id duplicate (the
duplicate rule is exercised on the generic combinators). A tuning completion
whose proof disagrees with its sweep's plan, budget kind, or trial total is
refused by `completeSweep`, and the controls assert that refusal; because the
sweep type's field selectors are exported, a record update can still forge such
a terminal, so the controls also feed a forged terminal to the tuning reducer,
which re-checks the proof itself.

The reducer laws (permutation invariance, identical-redelivery idempotence,
deterministic conflicting-duplicate rejection, exact ascending missing-key
diagnostics, left-then-right product diagnostics, wrong-plan rejection, and the
commutative/idempotent/conflict-rejecting terminal-evidence join) are QuickCheck
properties in `JitML.Test.ReducerProperties`, registered in the `jitml-unit`
RunContract group, with a fixed-seed subset in this stanza.

The Lifecycle scenarios are scripted (`JitML.Test.LifecycleFixtures`): the
transport, backend, and consumer hooks are values a control supplies, and the
interpreter is the production one. Where an outcome depends on whether the
workload terminal or the completed evidence arrives first, the scenario forces the
order with gates (the observer waits until the evidence is recorded, or the
consumer waits until the observer thread has finished), so the order is a fact of
the scenario and not of the scheduler; where only the outcome matters, the
scenario removes the race instead. The interpreter's failure vocabulary is a
family of closed sums, and every constructor must be provoked and pinned by a
control: each constructor of the run's primary failure (through a classifier
total under `-Werror=incomplete-patterns`, so a new constructor does not compile
until it is classified, and a new classification without a control fails the
stanza), each workload observation state, each transport failure as the run
reports it, each cleanup site, successful and failed settlement, and each
conflict of the terminal/evidence join. A control's coverage is derived from what
it pins, never declared beside it.

Per-row registration is derived, not hand-authored: a row's registration is
computed from its family (a closed sum, so a new run kind cannot be left without
specs), every registered spec becomes one control named
`row-<id>-invalid-request`, `row-<id>-wrong-plan-event`, or
`row-<id>-foreign-admission`, and a new row in `allProductRows` is registered
without anyone remembering to add it. The foreign-admission controls share one
Store-admitted fixture (two supervised rows' completed checkpoints, so every row
has an admission that is not its own) built once through tasty `withResource`. A
guard compares four views of the rows: the registry, the `projectProductRows`
batch, the registrations, and the `PerRow` controls of the committed control list
the stanza runs (`allNegativeControls`). The control view is read from that list,
never from the per-row module's own control function, because the registrations
and that function are both derived from the registry and so could not notice a
per-row control dropped from, or filed under another category in, the list the
stanza really runs. The guard fails the stanza on a row without a registration, a
row registered twice, a registration or control that names no row, a run kind
without every spec kind, a spec whose family is not its row's, and a registered
spec whose control the committed list lacks; the same guard, over the same list,
runs in `jitml-unit`, so adding a row to the registry without its controls, or
losing a per-row control from the stanza, fails the always-on gate too. The
lifecycle specs are bound to the same list (every spec is a committed control,
and every committed lifecycle control is a spec), so a lifecycle control dropped
from the stanza cannot keep counting as covered by the closed-sum table.

### `jitml-model-convergence` — per-model completed-run evidence

**Established under [legacy Phase 33](../../DEVELOPMENT_PLAN/README.md#legacy-to-new-phase-map)
and owned for production evidence by
[Phase 285](../../DEVELOPMENT_PLAN/phase-285-contract-driven-per-model-evidence.md)
(declared in `jitml.cabal` and exposed through `jitml test all`).** The realness
audit found that artifact readers and declared evidence handles are not training
drivers, so the stanza no longer rebuilds a bar from a registry row and grades
its own target. `test/model-convergence/Main.hs` (backed by
`src/JitML/Test/ModelConvergence.hs` and `src/JitML/Test/ModelEvidence.hs`) reads
`JITML_SUBSTRATE` (default `linux-cpu`), loads that lane's pinned retained
journal through the production reader, admits it against the current validated
projection, and grades an opaque `ModelRowEvidence` minted only from that
projection and the admitted journal row. Per `ProductRow` it asserts, as separate
cases: final-quality convergence against a criterion re-derived independently
from the canonical threshold tables; learning telemetry (budget exhausted
exactly, updates applied, weights moved), kept a distinct type and failure sum
from final quality; committed `AtLeast`/`AtMost` performance bounds over
deterministic non-wall-clock work counts, bound to the row's plan, experiment,
and admitted manifest identity; and plan, experiment, manifest, contract, and
seed-cohort binding. Missing, duplicate, orphan, cross-plan, wrong-lane, and
stale-contract evidence are typed failures. A stale, missing, or inadmissible
journal fails every lane-dependent case by design; which lanes currently admit
is development-plan status, not stated here.

The stanza also carries lane-independent guards (canonical criteria agree with
the registry bars, committed bounds equal the plan's quantities, the registry
projects to exactly its rows, k > 1 seed-cohort fixtures) and mutation controls
that corrupt one field of a real retained `linux-cuda` row (drop, duplicate,
orphan, cross-plan, wrong-lane, stale contract, seed gap, non-finite, below-bar,
criterion mismatch, wrong-channel payload, manifest-identity mismatch,
performance overrun and underrun, and each identity field the mint compares,
offered wrong on its own). Wiring controls rebuild the lane evidence around one
corrupted row and require each of the four per-row checks to report exactly its
own channel's failures, so a case that silently dropped an assertion cannot stay
green on clean evidence. Boundary controls pin the closed rules one
representable step either side (at-least and at-most inclusive, the exclusion
band symmetric and edge-inclusive), registry drift is pinned per component (name,
goal, threshold), and a three-seed plan cohort is minted and graded end to end.
Gate controls offer each of the gate's own fail-closed guards a defective input
by hand, after proving the well-formed input is accepted: loading a lane (no
registered journal, an unreadable path, a registry that does not project, a
wrong or non-canonical pin, a copy altered by one byte, an admitted journal that
does not join), the criterion lookup (every table-miss arm, and a row with no
canonical criterion reaching the convergence assertion), and the receipt binding
(each identity dimension on its own, a missing receipt, a receipt for a row the
journal does not hold). Each control first proves its unmutated baseline grades
clean and then asserts the specific typed failure. The forgeable raw boundary
(`JitML.Test.ModelEvidence.Raw`) carries a compile-time warning that the
`-Werror` build turns into an error for any importer that has not opted out, and
the stanza asserts, with a tokenising source scan that reads UTF-8 whatever the
locale, that exactly its own control modules import it and opt out. Because lane
admission refines exact budget units, the observed-unit bounds hold by
construction on a retained row and guard the evidence boundary rather than
measure performance. The stanza executes no inference and runs no rerun:
same-seed determinism assertions stay in the canonical and backend stanzas, and
the journals retain no per-iteration curve, per-episode evaluation set, or
served-artifact measurement (see
[training_metrics_and_splits.md → Per-Model Completed-Run Evidence](training_metrics_and_splits.md#per-model-completed-run-evidence)).
The stanza runs in well under a second and needs no cluster, oneDNN, or device.

### `jitml-daemon-lifecycle`

The current body exercises lifecycle ordering, endpoint responses, strict typed
decode followed by plan/kind/key semantic identity (including encoding
independence), strict protocol byte round-trips, opaque subscription planning,
receipt-bound settlement, scoped
owned/borrowed cleanup, derived readiness, exact Coordinator topic/readiness
evidence, and role/domain-separated workload dispatch. Synthetic broker cases prove
equal payloads with distinct receipts, Nack redelivery, decode failure before
dispatch, settlement failure, bounded drain, cleanup ownership, and lossless
dedup-cache resizing/expiry under a valid reload. `SigtermRegression` first
proves the actual production executable accepts `+RTS -N1`, enforcing its
threaded RTS link, then launches compiled Engine and Webapp `jitml service`
processes. Its Engine cases prove adjacent LiveConfig fail-closed loading;
unchanged, valid changed,
malformed-live, and restart-required immutable-Boot SIGHUP decisions; readiness
loss during SIGTERM drain; one confirmed settlement per receipt; enforcement of
the active handler/publication-entry deadline; and joined forced cleanup with no
orphan child. The daemon cases additionally prove that each completed command
commits its semantic dedup transition independently, so cancellation of a later
command cannot roll back the successful prefix, and that Engine refuses to enter
Pulsar publication after the captured deadline. The Webapp case proves the
shared reload decisions while HTTP serving remains live,
followed by clean SIGTERM exit. Companion unit groups prove operational dynamic
log/retry/batch/SLO policy, multi-receipt inference settlement, and the keyed
Apple host workload registry: duplicate, unknown, and already-terminal Stops
fail closed, while a live Stop cancels and joins exactly the selected workload
before success and bounded drain joins all remaining work. These surfaces are
exercised by the Sprint `12.16` daemon-lifecycle and canonical Linux CPU
validation.

The sparse-inference regression boundary is explicit and focused:
the `InferenceBatch` unit group covers the distinct early collection cutoff and
exact shared deadline predicate. The daemon supplies a typed per-command
deadline mode to the lower Pulsar batch transport and that mode participates in
batch compatibility: `RunInference` batches remain subject to the configured
forward-pass deadline, while isolated catalogue, comparison, adversarial, and
transcript controls run under their request/retry/drain bounds instead of that
inference fence. The `PulsarTransport` group proves both a late inference batch
is cancelled and nacked before publication and an over-deadline isolated control
can complete and ack exactly once; it also covers redirect-safe owned cleanup,
under-capacity dispatch, cancellation
settlement/drain/process/cleanup failure precedence, and an actual Node bridge
drain race whose hidden Nack flushes before `Drained`. The harness-transport
cases (`JitML.Test.LivePulsarTransport`) drive `runLiveWorkflow` against the
same fake node and fake admin API: the admin `CREATE` reaches the broker before
the first publish and the `DELETE` follows the consumer's stop; a refused
`CREATE` publishes nothing and starts no consumer; a borrowed source, or a typed
executable on the protocol transport, is refused before any broker call; a
failed `DELETE` is retained beside the completed facts; a cancellation that
races the `CREATE`, whether the correlated one or a typed executable's
subscription-only one, still deletes the cursor exactly once with its identity
unchanged; and a typed executable's subscription-only cursor exists before the
executable runs. The four `inference reply
scope` branches prove the CLI cancels and
joins its `Async` reply worker, treats the expected joined `AsyncCancelled` as a
clean release, preserves a typed DELETE failure beside a normal primary failure,
avoids duplicating a natural consumer failure, and observes cleanup before
rethrowing an exceptional primary with its identity unchanged. Unit coverage
also rejects a same-`callId` reply carrying the wrong experiment hash and maps
live request/reply transport failure to `PulsarFailed`, not checkpoint absence.
They import the isolated `JitML.Service.InferenceReplyScope` boundary directly,
while `JitML.App` only composes it into the public command.
The live WorkflowMatrix additionally snapshots `jitml-infer-*` subscriptions on
the result topic before and after its CLI cells and rejects any newly leaked
`Owned` cursor.

### `jitml-e2e` and the ephemeral-cluster live driver

The current `jitml-e2e` body validates local route, bucket, `chart/values.yaml`
MinIO coverage, publication, browser-contract, demo HTTP routes including the
generated stream endpoints, deployment, report-card rendering plus the
`cabal.project` knob-block parser, typed live-plan surfaces, no leaked
`jitml-e2e-*` Kind clusters when `kind` is present and the active Docker
context answers `docker info`, the bundle-serving fallback, and repeated quiet
WebSocket peer closure returning the active handler count to zero. When either
binary is absent or Docker is unreachable, the local Docker-backed Kind query
fails closed. The typed
`JitML.Test.LivePlan.liveE2EPlan` records the live orchestration as `Subprocess`
values: `helm dependency build chart` → `jitml bootstrap` (ephemeral Kind +
phased Helm rollout) → substrate-bound Playwright in the pinned browser image
with the repository read-only, the exact catalogue and publication mounted as
individual read-only files, and one command-owned browser-evidence directory
read-write → cluster release. The browser subprocess receives no Phase 261
journal, executable challenge, checkpoint root, or ProductScenario/integration
signing capability. Its only signing key is the independent browser-result key
created after the parent-only fallback is durable.
The live driver is an explicit command path, not a
process-environment gate or part of default `cabal test all`, because it selects
or bootstraps Kind, builds Helm dependencies, mutates image/runtime state, and
polls live routes.
Live test driver:

1. A typed `helm dependency build chart` step prepares subchart dependencies
   before any apply. `Chart.lock` becomes part of the reproducible surface only
   if the project adopts committed chart dependency locking.
2. `jitml bootstrap --<substrate>` brings up the stack (ephemeral Kind cluster,
   Helm chart in its `final` phase, plus the `jitml-demo` Deployment) and writes
   `cluster-publication.json`.
3. Exactly one fresh `jitml-integration` producer runs inside the command-owned
   ProductScenario scope and is the only child that receives the Phase `261`
   capability. Its zero exit is not proof: before Playwright starts, the parent
   authenticates the resulting 55-row journal, re-admits every exact immutable
   checkpoint through Store, and publishes the projection-ordered browser
   catalogue. After precondition success, every row retains its exact typed
   plan under the same bounded four-hour command-and-evidence-resolution
   envelope; that wall-clock safety limit is not a
   training-budget axis, and expiry cannot contribute or authorize reuse of a
   partial row.
   The command retains each fresh private attempt workspace under ignored
   `.build/runtime/product-scenario-attempts/` on success, failure and managed
   cancellation, while retiring its exact journal-key file even if setup fails.
   Retained partial DATA cannot be resumed or admitted as a completed row.
4. The parent writes an authenticated all-`NotRun` fallback in a separate
   parent-only temporary directory while the browser result path is absent.
   Only after that succeeds does it create the fresh `0600` browser-only key in
   the isolated writable browser scope. The exact catalogue and matching
   cluster publication are individual read-only mounts; the browser scope is
   the only read-write mount. An empty read-only filesystem covers `/work/.build`
   inside the repository mount, keeping retained ProductScenario workspaces,
   signing challenges and original checkpoint roots outside the browser input.
5. The suite validates the exact live publication and catalogue and performs one
   authenticated real checkpoint API/panel load in a serial setup. It then runs
   one exact-title test per catalogue `e2e_test`; each case asserts its row id,
   PlanId, experiment, manifest, measured result, explicit status/reason, and
   family renderer against the shared refined DOM. Route mocks occur only in
   separate negative contract cases.
6. The custom reporter retains the final retry outcome for every exact planned
   title, maps missing/skipped work to reasoned `NotRun`, consumes and unlinks
   its fresh key, HMAC-signs a strict ordered 55-row result, and publishes it
   atomically without replacing stale output.
7. Final parent refinement first removes any surviving key, then authenticates
   the exact result when present or the inaccessible parent fallback otherwise
   and joins all 55 ordered identities to the catalogue. Structural or
   authentication rejection records every later stanza as
   `NotRunAfterRefinement`. An authenticated report with a `Failed`/`NotRun`
   row, or with a later measurement issue, is `LiveE2ERefinedWithIssue`: its
   measurements remain reportable, but it still blocks later stanzas. Only an
   all-`Passed` refinement permits the Haskell e2e and remaining `test all`
   stanzas. The browser never receives authority to mint integration evidence.
8. Release follows the acquisition ownership: a borrowed publication is never
   deleted; an auto-bootstrapped Kind cluster is always deleted on success or
   failure. If primary execution and cleanup both fail, the primary exception
   is preserved and the cleanup failure is emitted as additional diagnostics.
   The teardown audit then rejects orphan PVs, MinIO buckets, registry repositories,
   or Docker volumes.

Cluster acquisition and release use one outer resource scope; every seeded
workflow owns its subscription, placement, evidence journal, diagnostics, and
cleanup through the nested scope in
[Functional Core, Imperative Shell](run_contract.md#functional-core-imperative-shell).
Assertions cannot bypass teardown. Evidence-bearing workflows establish their
event source before publishing and journal diagnostics before the established
source's release and the placement's release; the `RunContract` group's
`LiveWorkflow event-source establishment` cases drive a scripted transport to
prove the strict establish-before-publish order, exactly-once release under
completion, publication failure, consumer failure, and cancellation (including
a cancellation that races an uninterruptible establishment), typed establishment
failure (and an establishment hook that throws) with no publication, that a
release that fails, whatever its typed failure, or throws is retained beside the
completed facts, withholds completion, and is never journalled as a release,
that a cleanup failure reported by the consumer is likewise retained and
withholds completion, and that a local evidence source never reaches the
establishment hook. Live integration
fixtures created directly in MinIO, plus the duplicate-Start smoke's raw Job and
derived `runconfig-<jobName>` ConfigMap, use exception-safe outer ownership;
every typed deletion failure remains visible beside an assertion failure rather
than being treated as best-effort cleanup.
Cancellation keeps its exact asynchronous exception identity, with simultaneous
fixture-cleanup failures sent to the deterministic cleanup diagnostic channel.

### Live Report Card

`jitml test all` remains local by default: it runs the ten declared test-only
Cabal stanzas and derives the report card from actual `Passed`, `Failed`, and
`NotRun` invocation results. Every planned stanza has one journal row, including
the exact command that a fail-fast suffix would have run; aggregate status,
counts, and duration are derived from that journal.

The `--live` layer launches nothing after the selected stanza invocations. Every
report measurement is a projection of a journal the interpreter already captured
and is exactly one of `NotRequested`, reasoned `Unavailable`, or journal-bound
`Available` (`JitML.Test.Measurement`). Product-row evidence can only be an
opaque `CompletedProductScenarioReport`, and when selected targets request it
without the exact authenticated cross-process journal, collection fails closed
instead of silently omitting rows. The command-owned writer/reader boundary
gives only the integration child the current run, `0600` key-file capability,
journal path, and canonical executable identity; startup consumes and clears
that capability before Tasty; and the parent authenticates the returned
aggregate before exact Store re-admission. Phase `262` owns the separate
browser/Playwright consumption boundary described above; it cannot mint or
replace the integration journal.

The SL, RL, AlphaZero, and tuning lines and the `product_row_counts` line are
pure projections of that one product-row journal measurement: each family line
lists its rows' own completed metrics in journal order, and each count is derived
from the journal rows over the registry's per-family row count, so no line or
total is a separate field or a literal. The browser matrix is the authenticated
browser result journal, whose row denominator is the registry's row count. A
requested measurement whose evidence was not collected renders
`unavailable (<reason>)` and is never rendered as unrequested. Failed invocations
retain their complete subprocess transcript/failure and make every requested
measurement unavailable with the stage that stopped the live scope as the
reason, spelled exactly as the `NOT-RUN` rows spell their blocker; that is the
stage that stopped collection, which need not be the stage that produces the
measurement, because the interpreter skips its post-body collection after any
failed invocation. A rejected journal refinement is named as such, ahead of a
process failure that preceded it, as the invocation journal's
`NotRunAfterRefinement` rows already blame it. The two daemon-edge observations
(`jit_cache_hit_rate`, `daemon_healthz`) have no journaled source, so they render
`unavailable (not journaled: ...)` on every live run until a live-plan step
records them.

Every decision the test command makes about a measurement is a function of
`JitML.Test.LiveMeasurements` that it calls verbatim, and the unit coverage
(`test/unit/ReportMeasurements.hs` and the ProductScenario-journal report cases)
runs those functions over real live scopes and over a journal a real executed
scenario wrote. It pins each measurement state and each unavailable reason, that
a failed live scope never reports a requested measurement as unrequested, that
counts and lines move with the journal rows (including rows with several
observations), that a card without product evidence renders no product block and
keeps its exact pre-Phase-289 text, and that no removed probe or literal row
denominator reappears. Only the effect lines of `Test/Command.hs` (retiring the
signing capability, building the journal reader from the private scope, and
threading the selected targets in) run solely in a live run; a source guard pins
that the command names no measurement state itself and pins the exact calls that
supply those functions. See
[Evidence Journals and Reporting](run_contract.md#evidence-journals-and-reporting).

### Playwright

Playwright belongs to the doctrine's Ephemeral-Cluster Infrastructure test
category. The checked-in `playwright/jitml-demo.spec.ts` is a live-only product
matrix. It reads `JITML_BROWSER_CATALOGUE_PATH` plus the individually mounted
`JITML_BROWSER_PUBLICATION_PATH`, validates exact live-readiness and substrate,
and drives the published edge route. The positive 55-row group contains no
route mocks and does not parse `Generated.Contracts` for evidence identities.
Its separate negative suite supplies complete frozen frames with intentional
identity/status faults and proves the panel rejects them without a Passed
fallback. The default `jitml-e2e` body validates the typed Playwright plan,
capability isolation, reporter wiring, and server-side route/concurrency
invariants without invoking the live stack; live edge-route execution stays on
the explicit live orchestration path. Static route/API scaffold checks stay in
the local Haskell e2e and the `purescript-spec` smoke suite run by `spago test`
through the Node `spec-node` runner.

The list reporter remains available for ordinary tooling. The evidence reporter
is enabled only when all four browser-evidence path variables are present; a
partial environment fails configuration. In evidence mode it rejects malformed
catalogues, stale output, non-exact key files, missing or duplicate planned test
titles, and publishes all 55 final retry outcomes as `Passed`, `Failed`, or
reasoned `NotRun` under a canonical UTF-8 byte-length HMAC-SHA256 receipt.
Failure detail is normalized by Unicode code point, removes every Unicode `Cc`
control, and is bounded to 4096 code points to match Haskell `Text`; an
independent multibyte golden fixes the cross-language receipt bytes.

The live Playwright expansion starts real
SL/RL/AlphaZero/tuning workflows, waits for live events and checkpoint evidence,
invokes model-specific interactions, observes non-identical RL animation
frames, drives legal moves on every canonical adversarial game, replays
persisted transcripts, and exercises tuning controls.
User-interaction fixtures such as drawn strokes, uploaded image files, or fixed
human move sequences are allowed as inputs; numerical curves, reward
distributions, policy outputs, and replay transcripts remain runtime-produced
and are never committed as golden numerical fixtures.

### Real-Workflow Matrix

`JitML.Test.WorkflowMatrix` is the source of truth for workflow coverage. Its
public-workflow cells enumerate SL train/eval, RL train/eval/rollout, tune,
inference, and AlphaZero self-play for each canonical substrate, with the
canonical `jitml` command and typed protocol instance for each cell. Its
ProductRow model cells instead derive from the common opaque projection batch
and carry the exact internal per-row executor argv. The completed Phase `261` integration
group executes the complete projection-ordered ProductRow batch, admits each
row only from its exact completed local-workflow evidence, and atomically writes
the authenticated aggregate for the parent command; declared ids, artifact-only
reads, and process outcomes cannot substitute for that journal. The separate
public WorkflowMatrix cells retain executable-outcome coverage. Phase `262`
owns the downstream browser/Playwright consumer of this boundary. The integration
`Live` group filters the matrix to the current publication
substrate, stages required input state, resolves each plan, and runs it through
the real binary plus common live interpreter. The
AlphaZero cell uses `jitml rl alphazero self-play`, so it follows the same CLI
boundary as the other cells. Without a live publication the selector fails
closed with the missing `cluster-publication.json` diagnostic; it does not pass
offline.

Workload observation distinguishes missing, pending, running, succeeded,
failed, and probe-failed states. A failed or unobservable producer captures Job
or host diagnostics and terminates the run rather than leaving an evidence
collector polling. Metal-backed Apple starts must resolve to host placement and
must not create workload Jobs; Linux CPU/CUDA cells resolve to the expected Job
placement. Terminal success alone is insufficient until the exact evidence
contract is complete, and complete events alone are insufficient until the
producer succeeds.

Daemon log diagnostics use the exact conjunctive selector
`app in (jitml-service,jitml-coordinator),jitml.role in (engine,coordinator)`.
The integration renderer regression requires both clauses: the application
clause excludes workload Jobs, which also carry `jitml.role=engine`, while the
role clause retains both daemon command roles. The WorkflowMatrix inference
cell also compares the result-topic broker subscription inventory before and
after execution and fails if the CLI leaves a new `jitml-infer-*` subscription.

### Property Invariants

Per doctrine `Test Categories → Property Tests`, every codec exposes the
canonical invariants:

- `decode . encode == id`
- `render is deterministic`
- `parser roundtrips`

Every run-contract reducer additionally property-tests valid event
permutations, identical and conflicting duplicates, gaps, extra/out-of-range
events, non-finite values, wrong-plan events, both terminal/evidence arrival
orders, settlement failure, and cleanup failure. See
[Verification Contract](run_contract.md#verification-contract).

Current checked coverage applies these invariants to the local parser, renderers,
route registry, cache helpers, checkpoint key/CAS/store helpers, runtime-source
renderers, numerical/RL Dhall catalog mirrors, local catalog helpers, and the
current route/Grafana renderer snapshots.
Transcript codecs, manifest CBOR, protobuf schemas, generated Grafana
fixtures, and richer numerical-core Dhall round-trips remain target validation.

### Snapshot Tests and the Prohibition on Numerical Fixtures

Snapshot fixtures live under `test/snapshots/`. They are restricted to
**pure, deterministic, non-numerical renderer output** — CLI help text,
`CommandSpec` JSON, route tables, Grafana dashboard JSON, Prometheus
scrape configs, Helm route templates, the report-card summary block,
cache keys (SHA-256 over rendered runtime source), and prerequisite
renderings. Non-deterministic content (wall-clock readings, hostnames,
timestamps) is replaced with sentinel placeholders.

Snapshot tests are **forbidden** for numerical content. jitML is a
numerical-methods repository; floating-point reduction order, transcendental
implementations, RNG host word size, and BLAS/DNN dispatch all vary across
substrates and toolchain pins. Committing `.txt` / `.json` / `.bin` files
of hardcoded SL training curves, RL trajectories, RL reward distributions,
AlphaZero transcripts, sampler trial values, per-tensor cross-substrate
deltas, or wall-clock performance numbers would harden the producing host's floating-point behavior into the
repository, giving a false sense of authority that whichever host wrote
the fixture first defines correctness. Numerical correctness is asserted
through:

- **Run-to-run determinism** — two fresh runs on the same substrate / same
  seed produce bit-identical outputs, compared against each other, never
  against a stored file.
- **Measured qualification** — compact supervised learning uses the
  five-training-seed paired learning contract. Native RL additionally requires
  paired initial/reference comparisons alongside its unchanged fixed-five
  quality requirements; reference equality is allowed only at an independently
  proved optimum. Authenticated acquisition and actual qualification remain
  separate from mathematical DATA comparisons. The
  [threshold methodology](../../README.md#threshold-methodology) retains the
  applicable criteria and provenance.
- **Property tests** — finite gradients, monotonically-decreasing training
  loss, monotone evaluator reward over a sliding window, codec round-trips,
  legal-move generation, terminal detection.

Cross-substrate equivalence is **not** asserted at all — neither by fixtures
nor by a tolerance band. RNG draws and float reduction order differ across
substrates, so each substrate is validated for real within its own lane.

## Cross-References

- [../../README.md](../../README.md)
- [Development Plan legacy-to-new phase map](../../DEVELOPMENT_PLAN/README.md#legacy-to-new-phase-map)
- [determinism_contract.md](determinism_contract.md)
- [run_contract.md](run_contract.md)
- [../documentation_standards.md](../documentation_standards.md)

## Validation

The following existing commands are run inside the explicitly admitted, bounded
project container with real linux-cpu prerequisites. Target-specific cases are
implemented by the owning reopened sprints before these commands can prove the
new contract. No result from this documentation change is a passing execution.

```bash
# Example: Existing validation entrypoints inside the bounded project container
jitml test jitml-unit --linux-cpu
jitml test jitml-negative-controls --linux-cpu
jitml docs check
jitml check-code
```

Real backend, integration, browser and cohort evidence is additionally required
where the owning sprint names it; pure controls cannot replace selected hardware.
