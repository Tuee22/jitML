# Phase 302: Tuning readiness

**Status**: Authoritative source
**Supersedes**: Current execution ownership for the mapped obligations; historical evidence remains scoped to its original source.
**Referenced by**: [ordered execution plan](ordered-execution-plan.md), [transfer register](ordered-plan-transfers.md), [README](README.md)
**Generated sections**: none

> **Purpose**: Engineering implementation for tuning readiness in the current numerical sequence.

## Phase State

**Current execution: Blocked.** The revised host policy must identify the image-assembly operation as well as the cluster client. Sprint 302.4 owns the source-bound application image and the live grid.
Numerical revalidation follows [Phase 295](phase-295-host-resource-admission.md).

**Retained validation on the previous policy**: On `2d24fcd3…`, All owned selections passed and their exact source-bound records are retained. The actual inventory contains 7,500 cases across ten stanzas. Fresh typed status derives this phase Done and the frontier at 303.1. Full quality passed on this unchanged executable source. Final documentation passed; this phase is closed on this source. Earlier evidence retains its original source scope.

**Retained validation**: On `01056c9e…`, All owned selections passed and their exact source-bound records are retained. The actual inventory contains 7,463 cases across ten stanzas. Fresh typed status derives this phase Done and the frontier at 305.1. Full quality passed on this unchanged executable source. Final documentation passed; this phase is closed on this source. Earlier evidence retains its original source scope.

**Retained `be5d2eac…` validation**: On `be5d2eac…`, All tuning-readiness selections passed with exact source-bound records, including the 132-combination live grid, three restart equalities, 135 verified outcome checksums, eight-component restoration and cleanup. The actual inventory contains 7,433 cases across ten stanzas. The typed report derives this phase Done and the frontier at 305.1. Full quality passed on this unchanged source. Final documentation validation passed; this phase is closed on this source. Earlier evidence retains its original source scope.

**Historical validation**: On `bac99960…`, the five measured memory/concurrency controls, three bounded-row controls plus the unfiltered 26-case CPU hyperparameter stanza and four admission controls, two persisted replay controls, and six live controls covering the complete 132-combination grid at 64 trials and the 1,000-update ceiling with three FIFO restart equalities; all 135 outcome checksums, worker image/source bindings, eight-component restoration and cleanup passed in sprint order. The actual inventory contains 7,418 cases across ten stanzas. Literal generated files remain in the validation home with exact source/selection bindings. The typed report derives this phase Done; the next frontier is 303.1. The full quality gate passed on this unchanged source. Final phase documentation alignment passed. Earlier results retain their exact original scope.

**Retained `bac99960…` progress.** On `bac99960…`, all five 302.1 memory/concurrency
controls passed. Recorded aggregate growth was 1,270,384 and 4,665,128 bytes,
below the unchanged 192-MiB ceiling, with peak in-flight counts of two. The
three targeted 302.2 controls, all 26 unfiltered CPU hyperparameter tests, four
final row controls and both 302.3 local replay controls passed in order. Exact
source-bound records, device/configuration/executable sidecars and local
measurements are retained.

That historical worker image was independently verified against the 653-file
source digest, 755 copied files and exact CLI bytes, then activated under both
canonical aliases. Both Kind nodes' ordered filesystem layers and runtime
configuration match that image; all three running application CLI hashes also
match. Bounded bootstrap passed 125 steps and published all eight components
Ready. Preparatory failures and incomplete startup reads remain retained;
the succeeding preflight verified current applications and the BookKeeper
filesystem reader before freeing the documented tuning slot.

The complete six-control 302.4 live scope passed in 6,757.93 seconds. All
132 combinations ran at the declared 64-trial / 1,000-update ceiling; 135
self-checking files retain 8,448 grid transcript rows and all three restart
payload equalities. The actual closing query found no tuning Jobs or pods.
The first restoration attempt then failed the guest-disk reserve at
15,701,774,336 bytes free (below 15 GiB). The guard retained that failed
observation and successfully stopped its caller, both nodes and the VM.
Restoration is incomplete; this phase remains open pending successful
typed status and final documentation gates. Restoration and cleanup subsequently passed as recorded below. The stopped project image builder’s disposable cache was explicitly removed, increasing measured guest free space from 24,001,996 to 55,844,884 KiB while retaining current and historical images, Cabal compilation caches and cluster data. Subsequent attempts retained a stale lifecycle-claim refusal and a host image-archive limit stop. With the VM stopped, exact interrupted claims were archived under the exclusive lifecycle lock and stale image-packing scratch was inventoried and removed. The final restoration attempt kept those limits and passed after a real readiness wait verified stable active pod identities. Bootstrap exited zero, the fresh publication reported all eight components Ready, no tuning Jobs or pods remained, and no helpers remained. The closing resource query and VM stop both exited zero. All eight phase-scoped records were independently verified and retained on the unchanged 653-file source. The typed status check passed and derives all four sprints Done with 303.1 next. Final documentation validation remains pending.
Earlier source-58 results retain their original scope; no scientific
qualification is inferred.

**Retained source-58 live boundary.** The live grid used the declared synthetic exact-spec dataset to validate dispatch, scheduling, persistence and restart equality; it does not establish scientific qualification or hyperparameter quality. That worker image's source, CLI bytes and filesystem layers were independently verified. No tuning Jobs remained after the scope. Bounded bootstrap restored all eight components to Ready, all helpers ended, and the owned VM was stopped. Raw transcripts, configuration/image identities, 135 self-checking outcome files and their input/artifact manifest remain under ignored `.build/`. Earlier interrupted attempts retain their literal outcomes and do not establish a pass.

**Historical validation, not current-source closure.** Sprint 302.1 ran the real exact-spec tuning path
under measurement and found a real defect: each rung's result was returned from
`advanceExactRuntimeTo` as an unevaluated thunk, so the cohort's training compute was
forced later by one sequential `sequence` and the planned concurrency was nominal (only
about 17% of a measured run happened inside the concurrently launched trial work, and a
cohort's live state was held until then). The rung is now evaluated inside the
concurrent region (`evaluate`), changing where evaluation happens and not any result;
the summed in-region trial time now covers the whole run. A no-op `TrialObserver` seam
around each concurrently launched computation supports the measurement. Five controls
under the reserved group names record real GC residency, fragmentation, aggregate
growth, allocation and the actual in-flight trial count (never above the effective
capability) to `.build/runtime/tuning-memory/`, show that outputs are identical across
runtime capability widths and that the objective is measured on the held-out set, and
that aggregate growth is bounded by live trials rather than total trials. The scoped
selection `/Phase 302.1/` recorded its evidence on the current source. This is a
measured regression on a small exact-spec fixture.

Sprint 302.2 closes the bounded single-row readiness. The row is the real exact-spec
tuning run executed as an owned child of the test binary under a deadline with bounded
capture: it completes with its own terminal outcome and capture, a missed deadline is
`OperationalTimeout`, a failing child keeps its exit and capture, and a selection that
runs no case exits zero ("All 0 tests passed") so a complete row is defined as a
successful exit whose capture shows at least one case ran. Change impact is read from the
real `src/` import graph (`JitML.Product.ChangeImpact`): the 302.1 change to the tuning
catalogue reaches both supervised tuning paths, each of which has a named rerun selector
that exists in the hyperparameter stanza, while an unrelated leaf names none.
`JitML.Tune.Provenance` records the objective, candidate order, per-trial budgets, seed,
ceiling and an artifact digest, and a repeated real run agrees exactly while each
silent alteration (and a different held-out set) is named. The complete unfiltered
`jitml test jitml-hyperparameter --linux-cpu` run on the real CPU substrate was
executed against the current source after its targeted controls; its record and
device observation are retained and a control admits the record against the current
source stamp and refuses a filtered command or a stale stamp (the earlier committed
record was refused for exactly that reason before the rerun). What stays with later
sprints: the canonical event replay (302.3), and the live full-grid restart on an
admitted cluster (302.4). The live product row against MinIO and Pulsar is not
exercised here.

Sprint 302.3 implements the canonical replay contract for the local deterministic sweep
(`JitML.Tune.EventLog`, `resumeTrialObjectiveResultsForSeededBudget`): durable event
files with a plan-bound identity and a content hash that excludes wall-clock time, read
back in any order and sorted by `(strategy step, intra-step rank)`; missing, corrupt,
tampered, forged-hash, wrong-plan, slot-mismatched, conflicting and over-budget input is
refused by name while identical redelivery is idempotent. Strategy state is rebuilt by
folding the ordered log (a trial's hyperparameters from the cohorts before it), and the
continuation of every one of the 11 canonical samplers, resumed from a shuffled partial
sweep with changed timestamps at three cut points (one mid-cohort), equals the
uninterrupted sweep trial for trial, with equal chosen hyperparameters and equal
rankings across all 132 sampler x scheduler x pruner combinations. A perturbation control
shows the persisted state really changes an adaptive sampler's next choices, so the
equality is not vacuous. These are local-filesystem fixtures and are not live-store
evidence.

**Historical source only; not current-source closure.** Sprint 302.4 ran the full canonical grid and a deliberate restart against a real Kind
cluster (the two-node `mac16` profile in the user's `jitml` Colima VM, 4 CPU / 20 GiB,
with MinIO, Pulsar, the registry and the jitML daemon roles, brought up through the
documented bounded bootstrap). One scope selection, `jitml test jitml-integration
--linux-cpu --test-options '-p "/Phase 302.4/"'`, ran six controls in a single 6885 s run:
the Hyperband bracket arithmetic and execution, the resumable-sweep controls, the
grid-evidence refusals, the live grid, and the live restart. The live grid dispatched
all 132 sampler x scheduler x pruner sweeps (11 x 4 x 3) through the daemon at the declared
report-card budgets (64 trials, 1000 updates per trial), each as its own cluster Job, and
read back one persisted transcript per trial from MinIO; the grid record is accepted only
when every combination ran exactly once with the declared budgets, one transcript per trial,
a promoted ceiling-reaching trial and consistent counts (a partial grid, a duplicate, a
budget or transcript-count mismatch, a stale or edited record and a mismatched restart are
each refused by name in the controls). The live restart interrupts a FIFO sweep midway
(deleting its Job after one or more persisted cohort checkpoints), rolls the daemon
roles, publishes the same command again, and requires the resumed sweep's ranking,
every trial's transcript (objective, updates, rung observations, disposition) and published
outcome to equal the uninterrupted sweep's, for three FIFO combinations with different
samplers and pruners. The scope record and receipt are retained under
`DEVELOPMENT_PLAN/attestations/validation/` (`scoped-302-4-*`); the per-combination records
stay under ignored `.build/runtime/live-tune-grid/`.

What this required and what it does not prove:

- **Hyperband** was not executable, and the sprint forbids lowering the grid, so exact
  Hyperband was implemented with the standard bracket construction (Li et al. 2017; see
  `README.md`). Each bracket is one checkpointable cohort; the plan's trial budget is split
  across brackets in proportion to the standard start sizes. This was a semantics decision
  taken on the user's instruction and is covered by local controls.
- **Restart** needed real product work: the worker used to persist transcripts only after the
  whole sweep. It now persists a checkpoint per completed cohort (transcript data,
  hyperparameters, rung histories, and weights for ceiling-reaching trials) and a restarted
  worker with the same experiment hash restores the leading cohorts and continues.
- **Synthetic dataset.** The live grid and restart run the synthetic-dataset exact spec. The
  Mac-local profile limits a numerical Job to 1536 MiB, and loading real MNIST in the worker
  exceeds it (the worker is OOM-killed within seconds); the profile's own note says live fit
  still needed validation. Every combination's best objective on the synthetic dataset is
  exactly 1.0 (it is separable), so the grid validates dispatch, scheduling, brackets,
  persistence and restart equality, not hyperparameter quality. A real-MNIST sweep was
  measured only through the local `jitml tune` path (about 12 minutes for 64 trials at a 1-CPU
  cap), not in-cluster. Moving the MNIST worker in-cluster needs a larger Job limit or a
  smaller dataset footprint, a profile decision for the owner.
- **Restart coverage.** On the synthetic dataset ASHA, successive-halving and Hyperband sweeps
  finish in seconds, faster than a Job can be deleted, so only FIFO sweeps can be interrupted
  midway live; restart equality for ASHA and Hyperband cohorts is covered by the local
  controls, which interrupt at every cohort boundary.
- **Operational facts found live.** The profile cannot co-host a tuning Job with the full
  observability stack (the worker node has 1250m allocatable CPU and the platform requests
  1050m), so grafana, prometheus, the operator, kube-state-metrics and tensorboard were scaled
  to zero for the run (restored by re-running bootstrap). The daemon deduplicates an identical
  `StartSweep` for an hour from memory, so the restart control rolls the daemon roles first.
  The VM disk crossing BookKeeper's write threshold (0.95, low-water 0.85) made Pulsar unable
  to persist messages; leftover application images inside the Kind nodes caused it and were
  pruned. The Dockerfile's embedded `jitml check-code` cannot pass inside `docker build` for
  evidence bound to externally built executables, so the cluster ran a derived image: the
  previous runtime layers plus the current-source CLI built in the bounded toolchain
  container.

**Validation hardware**: linux-cpu.
**Change boundary**: Engineering implementation.
**Inherited obligations**: [115.2](phase-115-real-hyperparameter-tuning-objective-executor.md), [278.1](phase-278-external-bars-no-self-referential-gate-lint-and-exact-served.md).

The [execution contract](ordered-execution-plan.md#validation-contract) and
[transfer register](ordered-plan-transfers.md) define this phase's complete scope.
It closes before Phase 303 begins. Historical source receipts do not close it.

## Documentation Requirements

These requirements define the phase's documentation acceptance. Current
validation and evidence are recorded in Phase State above.

**Engineering docs to create/update:**

- [training_workloads.md](../documents/engineering/training_workloads.md) — document bounded tuning execution and candidate selection.
- [training_metrics_and_splits.md](../documents/engineering/training_metrics_and_splits.md) — align tuning readiness measurements, recipe identity and failure evidence.

**Product docs to create/update:**

- [Root README](../README.md) — update the supported tuning/readiness workflow after validation.

**Cross-references to add:**

- Reconcile this phase in the [ordered execution index](ordered-execution-plan.md) and [obligation transfer register](ordered-plan-transfers.md).
- Add or verify the relevant current-owner link from [training_workloads.md](../documents/engineering/training_workloads.md); retain historical source/evidence links with their original scope.

## Sprint sizing

Every sprint targets **2–4 engineer-days**, with compute time recorded separately.
A sprint has one reviewable boundary and its own passing positive and negative
controls. If discovery makes it more than twice the peer median, split its
remaining scope prospectively before execution; never lower scientific budgets,
seed counts, assertions or acceptance bars to meet an effort estimate.


## Sprint 302.1: Feature-materialization and concurrency regression

**Status**: Blocked
**Implementation**: `src/JitML/Tune/Catalog.hs`, `test/unit/TuningMemoryControls.hs`, and `test/shared/TuningFixture.hs`.
**Docs to update**: `phase-302-tuning-readiness.md`, `ordered-execution-plan.md`, `ordered-plan-transfers.md`, and the governed owners listed in this phase's Documentation Requirements.
**Blocked by**: Sprint `301.3`.
**Effort**: 2–4 engineer-days; one bounded acceptance unit.
**Validation hardware**: linux-cpu.

### Objective

Implement and verify feature-materialization and concurrency regression, preserving all earlier completed contracts.

### Deliverables

- Own the `feature-materialization and concurrency regression` work package from the transferred contracts; preserve the exact requirements and failure history linked above.
- Implement this package and its independently enumerated selectable controls, including a real positive path and rejection of missing, malformed or misleading inputs.
- Update the maintained source, generated references and documentation together. Use independent fixture credentials and bounded runtime probes where applicable; preserve all original cases in the gate inventory.

### Validation

1. Run the owned selectable hermetic controls and bounded real runtime observations on the declared hardware, after publishing their exact inventory and selectors in the existing command machinery.
2. Verify a positive implementation path and independent negative controls for this work package; a fixture cannot satisfy a real-hardware or scientific assertion.
3. Pass phase-scoped documentation, generated-source, lint/build and gate-inventory checks. Planned future owners may remain unimplemented; none of their real lane records or complete aggregate suites is a prerequisite here.

The scoped gate must be implemented in Phase 290 before it is invoked. Existing
`jitml test <stanza> --<substrate> --test-options=...` selectors remain the test
boundary; this plan does not invent an already-supported CLI flag. A scoped pass
never becomes a full-stanza pass. Every deferred assertion has an explicit later
owner in the transfer register, rather than a skip, allowlist or deleted case.

### Remaining Work

Recheck feature materialization and measured bounded concurrency on the candidate.

## Sprint 302.2: Bounded complete single-row tuning readiness

**Status**: Blocked
**Implementation**: `src/JitML/Tune/Provenance.hs`, `src/JitML/Product/ChangeImpact.hs`, `test/unit/TuningRowControls.hs`, and the full `test/hyperparameter/Main.hs` stanza.
**Docs to update**: `phase-302-tuning-readiness.md`, `ordered-execution-plan.md`, `ordered-plan-transfers.md`, and the governed owners listed in this phase's Documentation Requirements.
**Blocked by**: Sprint `302.1`.
**Effort**: 2–4 engineer-days; one bounded acceptance unit.
**Validation hardware**: linux-cpu.

### Objective

Implement and verify bounded complete single-row tuning readiness, preserving all earlier completed contracts.

### Deliverables

- Own the `bounded complete single-row tuning readiness` work package from the transferred contracts; preserve the exact requirements and failure history linked above.
- After the targeted controls pass, run the complete unfiltered hyperparameter stanza on the real CPU substrate as required by 115.2; retain its full transcript.
- Implement this package and its independently enumerated selectable controls, including a real positive path and rejection of missing, malformed or misleading inputs.
- Update the maintained source, generated references and documentation together. Use independent fixture credentials and bounded runtime probes where applicable; preserve all original cases in the gate inventory.

### Validation

1. Run the owned selectable hermetic controls and bounded real runtime observations on the declared hardware, after publishing their exact inventory and selectors in the existing command machinery.
2. Verify a positive implementation path and independent negative controls for this work package; a fixture cannot satisfy a real-hardware or scientific assertion.
3. Pass phase-scoped documentation, generated-source, lint/build and gate-inventory checks. Planned future owners may remain unimplemented; none of their real lane records or complete aggregate suites is a prerequisite here.

The scoped gate must be implemented in Phase 290 before it is invoked. Existing
`jitml test <stanza> --<substrate> --test-options=...` selectors remain the test
boundary; this plan does not invent an already-supported CLI flag. A scoped pass
never becomes a full-stanza pass. Every deferred assertion has an explicit later
owner in the transfer register, rather than a skip, allowlist or deleted case.

### Remaining Work

Reissue the bounded row and its required unfiltered CPU tuning stanza under the declared resource envelope.

## Sprint 302.3: Canonical tuning event replay

**Status**: Blocked
**Implementation**: `src/JitML/Tune/`, tuning event and storage consumers, and independently selectable controls in `test/`.
**Docs to update**: `phase-302-tuning-readiness.md`, `ordered-plan-transfers.md`, `documents/engineering/training_workloads.md`, and affected root references.
**Blocked by**: Sprint `302.2`.
**Effort**: 2–4 engineer-days; split remaining work prospectively if required.
**Validation hardware**: linux-cpu.

### Objective

Implement the retained strategy-event replay contract for tuning without
weakening the earlier single-row readiness gate.

### Deliverables

- Preserve the full historical [177.1](phase-177-live-tuning-sweep-with-minio-trial-persistence.md)
  sampler × scheduler × pruner scope and the root strategy-step/intra-step-rank
  ordering rule. Implement durable event identity, canonical ordering, strategy
  state reconstruction and continuation for the supported grid; reject missing,
  corrupt, conflicting, duplicate or wrong-plan inputs as appropriate.
- Publish exact independent selectors in the existing test machinery. Exercise
  real producer/reader paths with independent fixtures, including shuffled input,
  changed timestamps and hashes, partial-sweep restart, invalid inputs and
  equality of resumed versus uninterrupted state and ranking. Preserve every
  existing assertion and distinguish fixture results from live-store evidence.
- Update the topic and transfer register with actual implementation boundaries;
  do not claim the separate live acceptance below from local fixtures.

### Validation

1. Run `jitml test jitml-unit --linux-cpu --test-options='-p "/Phase 302.3/"'`
   in the Linux CPU container. Retain the exact inventory, source binding
   and outcome of the owned replay ordering and equality controls.
2. Exercise the real local persistence and replay paths with bounded inputs,
   and pass phase-scoped documentation, generated-source, lint and build checks.
3. Complete this sprint using its own deliverables and predecessors; later live
   cluster evidence is not a prerequisite.

### Remaining Work

Reissue canonical event replay and its missing, corrupt, conflicting and stale-input controls.

## Sprint 302.4: Live full-grid tuning restart

**Status**: Blocked
**Implementation**: Existing tuning CLI, daemon, cluster and persisted replay paths; selectable live integration controls.
**Docs to update**: `phase-302-tuning-readiness.md` and `ordered-plan-transfers.md`.
**Blocked by**: Sprint `302.3`.
**Effort**: 2–4 engineer-days; compute time recorded separately.
**Validation hardware**: linux-cpu.

### Objective

Validate the historical full-grid persisted-sweep restart on an admitted real
Linux CPU cluster, without substituting fixture round-trips or lowering the grid.

### Deliverables

- Execute the full canonical sampler × scheduler × pruner grid through the live
  tuner using the declared report-card budgets and actual persisted transcripts.
  Deliberately restart a partial sweep from those transcripts and compare its
  final ranking and outcome with the uninterrupted sweep.
- Retain source, configuration, grid and input identities, exact controls,
  complete terminal outcomes and cleanup evidence. Resource admission and
  reserves are checked before launching the cluster and workload.

### Validation

Before the grid, compare the existing filesystem commit with a minimal payload layer
in an explicitly bounded Linux CPU builder. On a Mac-hosted VM, consume the
host policy qualified at 295. Native Linux is also a valid venue for this gate.
Use the same intended source, cached base and
payload with the cluster stopped. Bind the actual Docker endpoint, base, builder,
daemon operation, host/guest budgets and task deadline. Keep the old protection in
force during comparison. Measure peaks and worst detection/stop delay, then verify
contents, configuration, digest, application readback and cleanup of each candidate.
Only the verified candidate is eligible for canonical tagging. A guard trip must
retire owned daemon work before releasing the grant. On 14 December the named
jitML Docker endpoint still contained the stopped `jitml-4b68-image-assembly`
container (`8debd1417d55…`). Its exit 0 belongs to the container process.
The interrupted daemon commit still lacks a finished-image proof. Use a fresh
attempt and preserve the original receipts. [Builder resource controls](https://docs.docker.com/build/builders/drivers/docker-container/)

1. Run `jitml test jitml-integration --linux-cpu --test-options='-p "/Phase 302.4/"'`
   against the real Linux CPU cluster. Require refusals for absent publication,
   a partial grid, stale or corrupt transcripts, and mismatched ranking.
2. Retain the complete unfiltered relevant transcript and verified cleanup; a
   local MinIO interpreter or a transcript round-trip alone does not satisfy it.
3. Pass scoped documentation, generated-source, lint/build and gate-inventory
   checks without requiring future phase evidence.

### Remaining Work

Qualify the candidate image assembly and run the complete live grid, persisted restarts, restoration and application readback. Retain the December abort as failed evidence.

## Required inherited detail

Preserve feature-materialization, held-out representation, concurrency and aggregate allocation repairs with unchanged objective provenance; complete tuning readiness on current source.
