# Training Metrics and Data Splits

**Status**: Authoritative source
**Canonical contracts**: training-metrics-and-splits
**Supersedes**: N/A
**Referenced by**: [root README](../../README.md), [engineering index](README.md), [training workloads](training_workloads.md), [numerical core](numerical_core.md), [checkpoint format](checkpoint_format.md), [PureScript frontend](purescript_frontend.md), [typed run contract](run_contract.md), [legacy-to-new phase map](../../DEVELOPMENT_PLAN/README.md#legacy-to-new-phase-map), [Phase 262](../../DEVELOPMENT_PLAN/phase-262-contract-driven-live-execution-browser-and-playwright.md), [Phase 278](../../DEVELOPMENT_PLAN/phase-278-external-bars-no-self-referential-gate-lint-and-exact-served.md), [Phase 285](../../DEVELOPMENT_PLAN/phase-285-contract-driven-per-model-evidence.md)
**Generated sections**: none

> **Purpose**: The single source of truth for jitML's supervised-learning
> train/test/validation split discipline and convergence/performance metric
> definitions for SL, RL, AlphaZero, and tuning.

## Current Status

**Refactor boundary.** The campaign/resource contracts below are targets. Current
implementation does not acquire their safety or qualification authority from
this documentation change. The [ordered execution plan](../../DEVELOPMENT_PLAN/README.md#validation-foundation-refactor)
resolves current owners and transfers from superseded phase IDs. Historical
phase references below retain their original scope; they are not an alternate
execution order or future prerequisites of an earlier phase.


[Phase 303](../../DEVELOPMENT_PLAN/phase-303-supervised-readiness.md) owns current
supervised working-set readiness. Accuracy and cross-entropy reduce examples in
input order with strict scalar accumulators, so evaluation does not keep a list
of forward tapes or predictions. Store-loaded classification similarly retains
only count, correct count and output width; regression retains its prediction
vector for the existing learning-signal check. Packed held-out inputs retain
binary64 feature/target bits and original row boundaries. These implementation
changes have separate acceptance owners: [Sprint 303.1](../../DEVELOPMENT_PLAN/phase-303-supervised-readiness.md#sprint-3031-working-set-and-allocation-controls)
measures full-input-shape retention, physical codec transients and eleven-cohort
accumulation; [Sprint 303.2](../../DEVELOPMENT_PLAN/phase-303-supervised-readiness.md#sprint-3032-targeted-learning-correction-and-affected-pass-checks)
requires authentic affected-row execution, all five outcomes and production
Store/qualification replay. Synthetic retention controls do not establish
literal-architecture memory fit or five-outcome learning. Shared evaluation
changes invalidate reuse of older supervised/tuning passes as current-source
acceptance. Historical Tiny ImageNet post-training heap failures remain at their
original source boundary.

The bar discipline below is the contract. Its anchoring invariant is enforced by
two predicates and a source lint (first point); what a literal constant's origin
is cannot be enforced mechanically (second point), so this section states that
boundary rather than letting the target read as implemented.

- **The no-self-referential-threshold invariant is enforced at three points.**
  `ExternalBars.assertProductBarExternal` rejects a bar with non-positive slack,
  non-finite fields, or a threshold that is not the target moved by its slack.
  `ExternalBars.assertConvergenceObservationsAgainstBar` grades a completed
  observation set against the ProductRow's *own* bar: exactly one observation of
  the row's metric, carrying the bar's goal and threshold, the value the bar was
  evaluated with, and a verdict re-derived from that value rather than trusted.
  The source lint (`JitML.Lint.ProductTruth`) rejects a bar target, slack, or
  threshold that mentions a measured value directly or through bindings, and any
  numeric bar argument that is neither a literal nor a projection of the
  canonical threshold tables (a selector applied as the whole argument); see
  [Product Completion Contract](product_completion_contract.md#realness-completion-bar-2026-07-05)
  for its coverage and limits.
- **Generic RL convergence is bound to the executed cohort.** The completion
  carries the canonical compiled RL plan whose `PlanId` and exact physical
  transition count match the completion. Admission looks up that plan's own
  algorithm/environment threshold, requires exactly one observation of each
  criterion, and rejects borrowed thresholds, unrelated metrics, and missing or
  duplicate observations. HER requires both of its goal criteria. A reward
  observation without a bound compiled plan cannot pass generic completion
  admission. Unbound canonical RL completions additionally match the row's
  projected `PlanId` and exact budget on the measured device substrate;
  a canonical experiment name alone supplies no cohort identity.
- **Provenance of a literal is not something a predicate can establish.** A
  positive slack does not prove the target came from an external source, and a
  literal constant is accepted whatever its origin: the lint shows that a bar is
  not *computed* from a measurement, not that its constants were chosen
  independently of one. Positive slack also does not by itself make a bar
  meaningful: some committed cohorts carry slack wide enough that the resulting
  bar is not a real assertion against its environment.

The independent literal-provenance and meaningfulness obligation is owned by
[Phase 278](../../DEVELOPMENT_PLAN/phase-278-external-bars-no-self-referential-gate-lint-and-exact-served.md),
which is where the current status and the closing work are tracked.

Per-model completed-run evidence has its own stated boundary. The
`jitml-model-convergence` stanza
([Phase 285](../../DEVELOPMENT_PLAN/phase-285-contract-driven-per-model-evidence.md))
grades opaque evidence minted only from the retained, pinned lane journals, so
it is exactly as current as those journals and fails closed on a stale one. The
model-evidence projection uses scalar row summaries, with no per-iteration
learning curve, per-episode evaluation set or general served-artifact inference
measurement exposed by that facade. Current native qualification separately
requires the complete original evaluation graphs and raw parent capture in its
attached, physically checked closure. Each completed artifact
records its own execution seed; compact SL additionally requires the separate
replayable five-run qualification described below. See
[Per-Model Completed-Run Evidence](#per-model-completed-run-evidence).

On-policy final reward evaluation uses the same selected `MlpDevice` as training.
Time-limit truncation retains the actual pre-reset successor value under the
current rollout parameters, through that device. True termination has zero
bootstrap; either reset stops GAE recursion. Additional value forwards do not
count as environment transitions. Separate producer-owned evaluation and rollout
recipe versions bind the affected canonical ProductRow identities. These
correctness requirements do not establish convergence or replace the independent
criterion, training-seed and fresh-journal obligations tracked in Phase `278`.

The [native learning qualification below](#target-native-rl-learning-qualification)
is the selected target for the 43 native RL/HER/AlphaZero rows. Numerical
comparison, prepared-state and fixed-case evaluation DATA APIs remain separate
from the implemented canonical producer and owned-parent path. That path binds
the five prescribed child outcomes, whole allocation, original source/process
and invocation, prelaunch criterion review, actual Store admission and eleven
exact evaluation replays before authenticated source-journal qualification.
Attempt records are retained in the selected execution workspace; persistent
acquisition must preserve that workspace and every failure rather than rely on
the CLI's system-temporary command scope. Implemented APIs and controls are not
current qualifying execution or fresh registered lane journals. A singleton
completion alone cannot attest the target; genuine qualification remains open
in Phase `278`.

### Current final-policy runtime scope

Selected-device final scoring routes on-policy, DQN, QR-DQN, continuous, HER
and AlphaZero network-backed arenas through their selected neural device.
Reported device failures reject evaluation without selecting another engine.
On-policy, DQN, QR-DQN, continuous, HER and AlphaZero evaluators apply their
explicit family-specific shape, finite-value and input-representation checks.
The adopted DQN guards and producer-owned final-evaluation recipe have focused
controls and exact compiled proof: nine DQN ProductRow PlanIds change across
the three lanes, preserving the other156 plans and all165 report contracts.
This identity proof is not current DQN training or qualification evidence.
Declared starts, horizons, counts and action domains remain fixed. DQN and
QR-DQN select over actual legal indices, avoiding finite mask sentinels.
Native dynamics and explicit pure reference evaluators remain separate from the
selected neural scoring path.

`TrainerObservation` retains actual family/configuration, initial/final vectors,
uncensored statistics, counters and complete returned evaluation data. Its
budget-complete refinement checks data/work consistency and permits observed
zero updates; it grants no learning, source authentication or eligibility.
The existing strict completion adapter retains its positive-counter and
learned-state requirements. The 514-input native producer checkpoint implements
durable prepared initial/raw capture, independent references, assessment and
replay boundaries. Its actual ARS/cartpole seeds **42..46** each complete the **800,000** budget with **50** updates, with initial median **8** and final median **500**, ten matching
in-memory replays and **48** physical objects read back. This diagnostic does not
supply Store-loaded replay, authenticated parent/publication, current journals
or other native rows; complete qualification remains owned by Phase `278`.

ARS remains non-MLP host linear search. The canonical producer and owned parent
record and check its actual host origin, complete trace, source/process and
invocation without querying an MLP witness. Generic ARS host publication uses a
separate compiled-plan/namespace branch that binds its full plan, budget,
trajectory and initial/final weights; it cannot relabel a generic run as a
canonical ProductRow. These implemented paths do not supply current five-run
qualification, fresh journals or actual owned live CLI/daemon evidence; those
remain obligations of
[Phase 278](../../DEVELOPMENT_PLAN/phase-278-external-bars-no-self-referential-gate-lint-and-exact-served.md#remaining-work).

## Prospective Scientific Readiness Target

**Target; the existing structural bar checks do not prove independent scientific
provenance.** Reopened Phases 115, 245, 249 and 254 own readiness; Phase 278 owns
independent criterion policy and source-bound review. Current status and named
failures remain in the [development plan](../../DEVELOPMENT_PLAN/README.md#validation-foundation-refactor).

Every investigation records a falsifiable hypothesis and the smallest bounded
experiment that distinguishes it. Preserve authentic initial/final observations,
actual work counters and learning curves. Separate memory/throughput/refusal
failures from learning failure; host survival or successful publication does not
establish convergence. Common environment/action/reward/termination behavior is
checked before treating related algorithm failures as unrelated recipes.

Development, calibration and qualification evidence have explicit roles. Recipes
and acceptance predicates are fixed prospectively for qualifying execution.
Budget or criterion changes need independent justification using appropriate
calibration data, declared seed/split cohorts and provenance; they never relabel
old results. Do not reduce a floor to a measured failing result, select favorable
seeds, omit failures, or describe repeatedly inspected qualification values as
unseen evidence. Historical project-calibrated constants remain honestly labeled.
No literature-style field name or lexical lint proves an external anchor.

Final exact-source implementation assessment and runtime criterion retention are
required even when the acceptance policy itself is unchanged. Diagnostic contexts
cannot refine into qualification. The original fixed served-index and whole-cohort
learning checks remain until an explicitly reviewed replacement policy is
implemented and all affected lane evidence is regenerated. Qualification under a
fixed inspected seed set supports its stated scope, not an unstated statistical
generalization claim.


## Additional held-out learning-signal policy

Supervised ProductRow eligibility requires a label-only learning-signal check
in addition to the existing convergence bar and served-versus-reported metric
comparison. `JitML.Product.LearningSignal` defines the policy; the publisher
applies it to outputs recomputed once through Store-admitted serving bytes.
This does not establish a published architecture's convergence floor. The
current v2 policy participates in the compact qualification below; the earlier
v1 guard remains historical evidence for its actual scope. Phase `278` owns
final validation and fresh real-lane qualification evidence.

For classification, let `n` be the exact held-out example count, `C` the
canonical row's class count, and `m` the largest label count in that set. The
number of correct served predictions must be at least `max(m + 1, q)`, where
`q` is the smallest integer with `Pr[Binomial(n, 1/C) >= q] <= 1/5000`.
Integer arithmetic evaluates the exact binomial tail. If even perfect accuracy
cannot meet the rule, the set is rejected. The majority term rejects every
constant classifier, including one selected with knowledge of those labels;
the chance term rejects a prescribed uniform-random-prediction null at the
frozen per-comparison level. For 1,000 examples, the current chance counts are
136, 24 and 16 for 10, 100 and 200 semantic classes. The earlier v1 values
135, 23 and 15 used alpha `1/3000` and do not satisfy this current policy.
The product exposes no automatic familywise probability guarantee; the precise
conditional, prospectively allocated calculation appears below.
The baseline definitions are described by the
[DummyClassifier reference](https://scikit-learn.org/stable/modules/generated/sklearn.dummy.DummyClassifier.html),
and exact binomial-tail inversion by
[NIST](https://itl.nist.gov/div898/handbook/prc/section2/prc241.htm).

For regression, the actual served predictions must have a strictly smaller
sum of squared errors than the held-out mean predictor, equivalent to
[strictly positive held-out R²](https://scikit-learn.org/stable/modules/generated/sklearn.metrics.r2_score.html).
The comparison uses exact rational representations of the finite binary64
targets and predictions, so rounding the reported RMSE cannot turn equality
into success. Zero held-out variance, invalid scales, empty sets, and non-finite
values fail. The positive target scale cancels from this comparison; it still
converts the independent provenance metric to standardized RMSE.

Neither provenance tolerance can loosen these predicates: classification uses
the integer served correct count, and regression uses the served prediction
vector. Canonical output width and evidence kind must agree. The supervised
scenario contract digest includes a versioned learning-signal policy token;
previous journals cannot claim this check merely because their old scalar
metric passes a bar. Non-supervised row contracts retain their existing digests.

This is ProductRow publication/report eligibility, rather than a new universal
Store admission rule. The check runs after completed-checkpoint persistence and
Store admission; a rejected row's objects remain in Store. General weighted
inference can still admit an otherwise valid current completed artifact without
replaying held-out learning-signal checks. The authenticated product browser
catalogue separately requires all 55 current row/contract identities and live
Store admission after issuance from complete scenario evidence, so an old catalogue or rejected publication
cannot become a current eligible ProductRow by that route.

## Compact qualification

The user's 2026-10-16 compact-recipe decision retains the exact graphs, data
selections and per-run budgets. The independently reviewed contract in
[README → Threshold methodology](../../README.md#threshold-methodology)
reconciles the former unqualified literature-target claim explicitly. The
versioned implementation uses opaque policy/cohort/qualification/publication
boundaries; Phase `278` still owns final validation and real five-run evidence.
Earlier v1 guard or singleton artifacts do not meet the new contract.

Every row uses actual training seeds canonical base plus `0..4`, ordered and
fixed before qualifying execution. The original base seed remains served.
At least three runs jointly pass exact paired initialization improvement and
the reference control. Classification uses integer correct counts, strict
majority and exact uniform-binomial alpha `1/5000`; regression uses exact
binary64-rational `SSE_final < SSE_initial` and `SSE_final < SST`. The all-five
median additionally clears the exact unchanged historical floor. All finite
below-floor/non-improving runs remain in that median. Missing, incomplete,
non-finite, substituted or wrong-budget children fail; none is replaced.

The served seed independently passes its own floor, paired criterion, budget,
device, completion, Store admission and final served-byte replay. Its metric is
not the cohort median. Initial/final graph descriptors and fitted transforms
are identical, with actual before-update parameter snapshots. Separate raw
outcomes preserve all five runs; below-floor members are never forged
`CompletedTraining` values. A separately authenticated replayable cohort object
binds exact child plans, data/split identities, source/invocation, actual
counters and initial/final artifacts. Hashes alone do not prove execution.

The selected-device check uses the [execution-family backend
identities](checkpoint_format.md#compact-supervised-qualification): the typed
projection chooses classification's layer-graph identity or regression's MLP
identity before the recorded witness is compared exactly.

The classification probability bound is limited to at most thirty planned
all-five uniform-per-example-null cohorts: `P(N>=3) <= 5/(3*5000)`, followed by
the union bound `<=0.01`. This conditional calculation requires prospective
allocation and exhaustive all-attempt retention, and is not an automatic claim
of a qualified object or public API. Each seed must satisfy the stated binomial
null: independent uniform class predictions across its held-out examples;
uniform marginals alone are insufficient. No cross-seed independence is needed.
The bound establishes no population confidence, arbitrary-random-network
rejection or regression confidence. All qualifying attempts remain in an append-only ledger; adaptive
retries do not inherit the same budget. Historical floors keep their actual
provenance, including Tiny's measured-calibrated `0.008`; preserving them adds
restrictions but does not make their origins external. The claim is observed
compact-model learning on pinned benchmarks, not published-model parity.

Criterion-review selection precedes qualifying training and binds the original
source, lane, supervised/native scope and all 55 ordered row contracts. The
selected artifacts retain the independent review decision and finite-claim
limits; a parser does not establish independence. The actual parent observes and
retains that selection before launch and checks the same identity afterward.
Current lane registration requires the authenticated review binding for all 54
training rows, while preserving full 55-row admission and the tuning row's
explicitly unrecorded original code source. New journal output pins are selected
separately after real whole-lane evidence and independent review. These
mechanisms do not replace the required five actual runs or owned live gates.

## Invariants

- **No hardcoded weights.** Every model — including checkpoints exposed by demo
  surfaces — uses weights produced by the model's declared training workflow with correct
  per-tensor shapes; synthetic, zero-padded, byte-identical, randomly
  initialized, or untrained payloads are prohibited (see
  [checkpoint_format.md](checkpoint_format.md)).
- **Real losses.** The published training loss is a real cross-entropy (classification) or
  MSE (regression) value computed from the model output — never `1 − accuracy`, and the
  validation loss is a real held-out measurement, not the final training loss.
- **Measured metrics, independently specified acceptance.** The convergence and performance
  *metrics* are measured from real training runs, never literature-target
  placeholders. The *bar* each metric is graded against is structurally distinct
  from the measurement, and that separation is what forbids a self-referential
  `threshold = measured` gate. Compact SL requires the prospective fixed
  comparison procedure above, with a finite threshold and finite measurement
  for every seed; `NaN` and infinities refuse acceptance. Its historical extra floors are not claimed
  published anchors. Native RL adds the fixed paired learning procedure below
  while retaining every existing target/slack restriction and its independent
  provenance obligation. The numeric representation `literatureTarget − slack`
  and positive slack alone establish no origin. `JitML.Product.ExternalBars`
  ([Phase 278](../../DEVELOPMENT_PLAN/phase-278-external-bars-no-self-referential-gate-lint-and-exact-served.md))
  owns the anchoring invariant; the target and slack tables live in
  `JitML.SL.ConvergenceThresholds` and `JitML.RL.ConvergenceThresholds`.
  Regression and tuning share their current policy constructors in
  `JitML.Product.Convergence` between ProductRows and generic metric admission;
  those constants remain project policy pending independent review. Generic
  HER success and AlphaZero arena metrics read the canonical RL anchors, with
  the exact ProductRow bar parity checked by the unit provenance controls.
- **Fixed terminating budgets.** A model is not trained "until converged."
  Each canonical model has a pure, reproducible, finite, unit-indexed training
  plan declared before execution. Training must perform exactly that budget
  unless a typed failure aborts the run; convergence is demonstrated by the
  metrics at the completed budget. Budget representation is owned by
  [Typed Plans and Dimensional Budgets](run_contract.md#typed-plans-and-dimensional-budgets).
  For supervised work, hidden `SupervisedPlan` binds epochs, training examples,
  evaluation examples, batch examples, and the derived optimizer-update count;
  its ProductRow projection also binds the exact finite-positive learning rate
  into semantic `PlanId` identity and passes it unchanged to execution;
  refinement requires
  `updates = epochs * ceil(trainingExamples / batchExamples)`. Its canonical
  version-`1` transport determines the `PlanId` used by execution and evidence.
- **Trainer-owned update observations.** The derived count declares the exact
  budget; it is not execution evidence. A successful supervised trainer return
  owns `tmOptimizerUpdatesExecuted` and records it only after every requested
  epoch and mini-batch update has completed. Writer and Product Publisher must
  carry that observed count unchanged and reject any mismatch with the
  `SupervisedPlan`, `CompletedTraining`, or supervised-graph manifest. Callers may not recreate
  a successful count from epochs, dataset size, or batch size after training.
- **Deterministic classification training order is split-local.** After the
  authoritative partitions are materialized, canonical classification training
  stable-sorts the training examples once per one-based epoch by
  `(SplitMixWord, originalZeroBasedIndex)`. The words come from
  `splitMixWords (length trainSet)` with seed
  `deriveSplitMixSeed (SplitMixSeed (fromIntegral clfSeed)) (fromIntegral epoch)`.
  Validation and test remain unpermuted. The permutation changes neither the
  examples in the partition nor the authoritative example/batch quantities,
  batch count/sizes, `examples_processed`, or actual optimizer-update counter.
  The tuning exact-update path remains fixed-order and cyclic.
- **Inference requires persisted completion admission.** Inference cannot accept
  a raw manifest, decoded completion payload, random initialization, or partially
  trained checkpoint. The only value that may flow into an inference runner is
  Store's opaque `AdmittedCompletedCheckpoint`, minted after exact persisted
  envelope, manifest, and blob admission plus completion revalidation.

## Metric Projection into Completed Runs

The generic planning, evidence-reduction, and completion-witness vocabulary
lives in [Typed Run Contract](run_contract.md). This document owns the
training-metric payload projected into that contract.
`JitML.Checkpoint.Format` performs structural completion validation only;
`JitML.Checkpoint.Store` alone combines it with exact persisted-address and
physical-blob evidence before any weight-only inference load.

| Concept | Meaning | Invariant |
|---|---|---|
| `RunPlan kind` | A pure declaration of exact terminating work using unit-indexed quantities and a non-empty seed cohort where required. | Known before execution; no adaptive "keep training until convergence" loop and no stringly unit label. |
| `SupervisedPlan` | The hidden supervised projection of one `RunPlan`, including exact epoch, train/evaluation-example, batch-example, and derived optimizer-update quantities plus its content-derived `PlanId`. | Producer and worker re-refine the same canonical transport; no primitive worker record, clamp, or default may redefine the budget. |
| `TrainingMetrics` successful return | The exact training-returned runtime program, exact initial/final JMW1 bytes, verified dataset-at-read SHA, finite held-out probe, completed budget units, and `tmOptimizerUpdatesExecuted`. | The update count exists only after all epoch/batch loops succeed. Writer and Publisher consume it; neither derives it from the plan. |
| `TrainingEvidence` | The smart-constructed weight-delta witness in `JitML.Product.Evidence`: initial weight hash, final weight hash, trainer-observed positive update count, and dataset SHA observed at read. For product SL rows this SHA is produced by `JitML.SL.Dataset.datasetReadShaForArtifacts` over payloads returned by `fetchVerifiedDatasetArtifactBytes`, after each artifact has matched its pinned SHA and before any decoder receives bytes. | `mkTrainingEvidence` rejects empty hashes, equal initial/final hashes, zero updates, and missing dataset-read provenance; the supervised publication boundary additionally requires exact equality with the successful trainer return and authoritative plan. |
| Product supervised metric projection | Exactly four finite, uniquely named rows in canonical order: `train_loss`, `validation_loss`, `examples_processed`, and the authoritative held-out metric named by the ProductRow convergence bar. | `examples_processed` must equal `epochs * trainingExamples`; extra, reordered, duplicated, renamed, or non-finite rows cannot become Product-origin completion evidence. |
| `CompletedRunEvidence kind` | The opaque result of terminal workload success plus the workload's complete pure evidence contract. | Failed, cancelled, partial, skipped, equal-weight, zero-update, smoke-only, missing-event, or hardcoded-pass runs cannot construct it. |
| `RawCompletedTraining` | The versioned, deliberately forgeable completion DTO: plan identity, raw budget, repeated observed kind/count/unit, training evidence, raw typed criteria/measurements, and TensorBoard metadata. | It is never proof; decode must re-refine it, and the wire carries no authoritative pass boolean. |
| `CompletedTraining` | The checkpoint-facing training projection of completed run evidence: originating `PlanId`, exact observed primary budget, moved learned state, a non-empty set of finite bar-evaluated measurements, and TensorBoard metadata. | Its constructor is hidden. Refinement rejects kind/unit mismatch, underrun, overrun, invalid evidence, zero criteria, and any failed criterion. |
| `AdmittedCheckpoint` | Store's opaque exact persisted checkpoint: addressed canonical outer envelope and typed payload plus independently fetched, address-checked physical blobs and any graph-derived flat layout. | Known-address admission performs no pointer read. Latest admission reads `P1`, verifies the exact addressed manifest, requires exact `P1 == P2`, and only then fetches/binds blobs. A decoded or caller-built manifest cannot construct it. |
| `AdmittedCompletedCheckpoint` | The only value accepted by the shared checkpoint inference loader before `eval`, `inference run`, demo routes, RL rollout/eval, or AlphaZero game endpoints consume weights. | `requireAdmittedCompletedCheckpoint` revalidates mandatory completion only on an `AdmittedCheckpoint`; its constructor is hidden and Product Pipeline consumes this Store value. |

The type boundary is the product requirement: an untrained initialization,
seed-only demo network, hardcoded fixture checkpoint, or transport-smoke
checkpoint cannot cross Store admission as `AdmittedCompletedCheckpoint`.

Persistence preserves the same distinction. Candidate writers accept only a
candidate manifest, return opaque `StoredCandidateCheckpoint`, and never write
the inference-selected `latest` pointer. Completed writers take
`CompletedTraining` directly, return opaque `StoredCompletedCheckpoint` only
after the exact pointer CAS adopts their manifest, and expose no optional-proof
upgrade path. An existing immutable object is idempotent success only when a
follow-up read proves exact byte equality. Local persistence reports
`CheckpointWriteError` with distinct object-conflict and pointer-conflict
constructors; MinIO uses typed `ServiceError` conflicts.

`JitML.Test.RowAssertions` is the executable supervised-row evidence gate used
by Sprint `24.2`. A row evidence record must carry non-empty and unequal
initial/final weight hashes, a positive update count, positive train,
validation, and test split sizes, positive examples seen and throughput,
finite non-negative train/validation losses, a finite held-out test metric, a
finite literature target/slack bar, and a finite positive gradient norm. It
also rejects smoke-threshold evidence and deliberately underpowered two-step
evidence whose held-out metric fails the row's literature/slack bar. Those
records are forgeable, hand-built values kept for the toy-configuration
canonical stanzas and the negative-control fixtures; completed ProductRow
evidence is graded through the opaque `ModelRowEvidence` described under
[Per-Model Completed-Run Evidence](#per-model-completed-run-evidence), for which
`RowAssertions.assertCompletedRowEvidence` is the entry point.

Dataset-read provenance is not an upload-time promise. Product and generic supervised-graph
training obtain artifact bytes through the verified read boundary, record the
observed image/label/archive digest for the row, and only then enter gunzip,
IDX, tar, Zip64/JPEG, or regression parsing. Refinement independently derives
`canonicalDatasetReadShaForProblem` for the exact origin row and requires the
training return, manifest, and completion evidence to equal it. Mirroring one
forged digest into all three values therefore cannot pass admission. Corrupt or
substituted canonical bytes are typed failures before decode and cannot produce
`TrainingEvidence`.

The completed checkpoint records:

- full budget fields;
- completed iteration counters (`completed_epochs`, `completed_env_steps`,
  `completed_self_play_generations`, or `completed_trials`, as applicable);
- initial/final weight hashes, positive update count, and dataset SHA observed
  at read;
- seed-cohort identity;
- substrate and device runner identity;
- convergence-statistics payload for the model;
- performance metric payload;
- TensorBoard run key and scalar tag prefix;
- readiness witness for the checkpoint store and inference loader.

For supervised-graph publication, “positive update count” above means the exact
successful trainer observation, not the mathematically projected budget. The
projection and observation are independent values that must be equal. A failed
or interrupted training call returns no successful `TrainingMetrics` value and
therefore cannot supply the count consumed by completion or checkpoint writing.

Convergence observations are derived by a total evaluator from an independent,
typed criterion and a finite measured payload. The criterion owns its finite
threshold and one closed comparison rule: at-least, at-most, or at-least while
excluding a finite sentinel within a finite non-negative tolerance. A passing
measurement is an opaque `PassedMeasurement` produced only by evaluating that
rule. `CompletedTraining` requires `NonEmpty PassedMeasurement`, so an empty
metric list cannot become a successful completion. The persisted raw
representation records the criterion inputs but carries no freely
constructible `passed` boolean or redundant threshold/verdict pair that can
disagree with the evaluator.

Checkpoint protocol events preserve the same distinction. Training and RL each
have a candidate checkpoint event without completion and a separate completed
checkpoint event whose hidden wrapper carries mandatory, re-refined
`CompletedTraining`. Tuning similarly separates proof-free `SweepFinished`
from proof-bearing `SweepCompleted`. A candidate remains useful for inspection,
resume, and telemetry, but it cannot satisfy product completion or inference
eligibility.

TensorBoard and the PureScript UI consume the same metric names that appear in
the checkpoint manifest. TensorBoard is the scalar history; the UI is the
workflow/control surface and checkpoint selector. Neither invents metrics that
are absent from the manifest.

## SL data splits (R4)

Tiny ImageNet training paths are grouped by the canonical `wnids.txt` label
index, sorted within each class, and interleaved across classes before any
bounded prefix is taken. Training and selection-validation consume adjacent
disjoint portions of that single sequence; held-out validation annotations keep
their original order. With the canonical 8,000 training and 1,600 selection
examples, every one of the 200 classes contributes 40 and 8 images respectively.
Unknown training classes and duplicate canonical class identifiers fail before
prefix selection. JPEG inflation remains bounded. The ProductRow's semantic
subject binds `tiny-imagenet-training-class-interleaved-v1`, so an earlier
class-contiguous recipe has a different `PlanId` despite identical example and
update budgets. This selection policy addresses class coverage; it does not
establish the row's published convergence anchor.

Supervised learning uses a **three-way** split (`JitML.SL.Dataset` `DataSplit`:
`TrainSplit | TestSplit | ValidationSplit`, parsed at `App.hs`, consumed by
`JitML.SL.Classifier` / `JitML.SL.TinyImageNet`):

| Partition | Role |
|---|---|
| **train** | gradient updates only; canonical classification stably permutes this complete partition from the fixed seed and one-based epoch before forming batches |
| **validation** | model **selection** / early-stop — the partition that picks the final model; never trained on |
| **test** | the held-out **final-evaluation** set, measured once on the selected model; never seen during training or selection |

The convergence assertion's final accuracy is reported on the **test** partition; model
selection runs against **validation**. (Datasets whose canonical archive ships no separate
validation partition, e.g. CIFAR-10/100, declare that explicitly rather than reusing test
as validation.) The epoch permutation is never a repartition: each training
example appears exactly once in that epoch's training order, while validation
and test retain their fixed decoder order and membership. Consequently no
split-size, budget, throughput, or observed-update evidence changes merely
because canonical classification training is shuffled.

The current `cifar10-vit` ProductRow keeps **2,000** training examples, forty
epochs, batch size 128, **80,000** processed examples, and **640** observed
successful mini-batch updates in its final typed recipe. Earlier
executable-topology diagnostics used their then-current plans and remain dated
evidence in Sprint `10.6`.
Validation and test values do not influence its RGB fit; all three model-input
partitions receive the transform fitted from training only, while the supervised-graph reload-parity
probe remains in raw `[0,1]` units. Fresh validation uses the descriptor-bound
finite-positive rate (`3e-3` for `fashion-mnist-resnet`, `1.1e-3` for
`cifar10-resnet20`, `1.5e-3` for `cifar10-vit`, and `1e-3` for the other eight
rows), whose value participates in `PlanId` and passes unchanged into
classification or California regression.
Measured diagnostic chronology for the superseded Mixer lives in Sprint
`10.6`; the literal small-ViT graph, its current budget, and its measured
closure evidence subsequently closed through Phases `240`–`246`.

## SL metrics (R3)

- **Compact qualification** — all five prescribed fixed-budget training outcomes
  are retained, at least three jointly satisfy the paired learning criterion,
  and the full median clears the unchanged historical floor. Index `0`
  independently qualifies and retains its own served accuracy/RMSE. The exact
  contract and remaining real-evidence obligations are described above.
  Numeric bar consistency is owned by `JitML.Product.ExternalBars`
  ([Phase 278](../../DEVELOPMENT_PLAN/phase-278-external-bars-no-self-referential-gate-lint-and-exact-served.md))
  and the historical target/slack table by `JitML.SL.ConvergenceThresholds`;
  their field names do not establish published provenance. Regression rows use the declared
  regression metric rather than accuracy. Cross-entropy / MSE training loss and
  held-out validation loss are reported per run. The ProductScenario integration
  journal measures each row end-to-end from a real random initialization, and the
  retained lane journal is that run's committed completed-run evidence. The
  `jitml-model-convergence` stanza
  ([Phase 285](../../DEVELOPMENT_PLAN/phase-285-contract-driven-per-model-evidence.md))
  grades every row's opaque completed-run evidence against a criterion
  re-derived independently from `JitML.SL.ConvergenceThresholds`
  (classification) or the `rmse` bar (regression), never from the row's own
  registry bar.
- **Performance** — a **non-wall-clock** work count, never a rate. Wall-clock
  latency is excluded from the determinism contract (see
  [determinism_contract.md](determinism_contract.md)), so the performance metric
  is a distinct, deterministic, non-timing measure: `examples_seen`, the
  training examples the run consumed, which is the observed epoch count times
  the plan's fixed training-split size (every example is consumed exactly once
  per epoch). The committed bound is `AtLeast (epochs × training examples)` in
  `JitML.Product.ExternalBars`, built from the plan's exact planned quantities
  and never from the measured count. The trainer-observed optimizer-update
  count is graded separately, as learning telemetry, against the plan's exact
  `epochs × ceil(training / batch)`. The measurement is bound to the plan,
  experiment, and admitted manifest identity of the same lane-journal row; the
  stanza executes no inference, and the journals retain no served-artifact
  inference measurement. Because lane admission refines exact budget units, the
  observed epoch count of a retained row equals the plan, so this bound guards
  the evidence boundary rather than measuring a run (see
  [Per-Model Completed-Run Evidence](#per-model-completed-run-evidence)).

| Canonical SL model | Fixed budget unit | Stand-alone convergence metric |
|---|---|---|
| `mnist-shallow-mlp` | epochs over the fixed train split | median held-out test accuracy over the seed cohort |
| `mnist-deep-mlp` | epochs over the fixed train split | median held-out test accuracy over the seed cohort |
| `mnist-lenet` | epochs over the fixed train split | median held-out test accuracy over the seed cohort |
| `fashion-mnist-mlp` | epochs over the fixed train split | median held-out test accuracy over the seed cohort |
| `fashion-mnist-resnet` | epochs over the fixed train split | median held-out test accuracy over the seed cohort |
| `cifar10-resnet20` | epochs over the fixed train split | median held-out test accuracy over the seed cohort |
| `cifar10-resnet56` | epochs over the fixed train split | median held-out test accuracy over the seed cohort |
| `cifar100-wide-resnet` | epochs over the fixed train split | median held-out top-1 accuracy over the seed cohort |
| `cifar10-vit` | epochs over the fixed train split | median held-out test accuracy over the seed cohort |
| `tiny-imagenet-resnet50` | epochs over the fixed train split | median held-out top-1 accuracy plus top-5 accuracy over the seed cohort |
| `california-housing-mlp` | epochs over the fixed train split | median held-out RMSE and MSE over the seed cohort |

## RL metrics (R3 / R5)

- **Convergence** — a cohort converges when the **real measured-median** episode
  return over `k` seeds clears its per-cohort return threshold. That threshold is
  `literatureTarget − slack`, with each target's actual provenance and the
  project-calibrated slack kept explicit. The numeric representation alone does
  not establish an external published origin. It is anchored structurally by
  `JitML.Product.ExternalBars`
  ([Phase 278](../../DEVELOPMENT_PLAN/phase-278-external-bars-no-self-referential-gate-lint-and-exact-served.md))
  and tabulated by `JitML.RL.ConvergenceThresholds`, never derived from the
  measured return. The measured return is a **trained-policy rollout** — the learned policy
  acting in the environment — not a scripted expert controller. ProductScenario
  execution records the trained-policy result, and Phase `285` grades it: each
  per-model `jitml-model-convergence` case consumes that completed-run evidence
  from the retained lane journal and checks its median final reward against a
  criterion re-derived from the RL cohort table (and the HER and AlphaZero
  tables), not from the registry bar.
- **Trainer-owned counters** — every successful traditional trainer returns
  opaque positive `MeasuredEnvironmentTransitions` and
  `MeasuredOptimizerUpdates` values from the loop that executed the work.
  Callers do not reconstruct either value from iteration counts, rollout widths,
  episode horizons, fixed-step limits, or replay settings. The measured physical
  transition count must equal the compiled plan's exact transition target and is
  used unchanged as the checkpoint step and `CompletedTraining` observed budget.
  Traditional RL has no planned optimizer-update quantity: the removed field
  mixed iterations, transitions, and episodes across trainer families. The
  measured update count instead flows unchanged through `TrainingEvidence`,
  completion, and the persisted manifest.
- **Learning versus final evaluation** — `LearningCurve` is a non-empty,
  strictly iteration-ordered sequence of finite trainer-produced
  `IterationSummary` values. `EvaluationSet` is a complete map containing each
  planned zero-based evaluation episode id exactly once, with a finite reward
  and positive actual step count. Each `EpisodeOutcome` also preserves the
  environment's terminal bit: natural termination is `True`, while exhaustion
  of the evaluation episode-step horizon is a truncation and remains `False`.
  Evaluator adapters may not replace that distinction with the fact that their
  own loop finished. Final reward medians consume the full `EvaluationSet`; a
  partial set, tail subset, or broker arrival order is neither a final metric nor
  a learning curve.
  The current Sprint 304.1 exploration repairs change only the explicitly
  versioned training recipes. First-visit novelty for A2C/RecurrentPPO KeyDoorGrid
  and entropy fading for the unmasked mountain-car PPO pair use the existing
  schedule; evaluation still consumes the same raw simulator rewards, twenty
  prescribed episodes, fixed references and original complete five-seed policy.
  Their production readiness is still open; the A2C/LunarLander optimizer
  publication does not establish these different rows.

- **Row evidence** — neural and learned-policy RL rows record deterministic
  initial/final policy-or-Q hashes, the trainer-owned positive measured counters,
  and `linux-cpu` device evidence before a `CompletedTraining` witness can enter
  the checkpoint manifest. The update count is measured by the trainer against
  the exact flattened tensor whose
  initial/final hashes are recorded: DQN, QR-DQN, and HER report online-Q Adam
  applications; PPO variants report combined policy/value minibatch Adam
  applications, while A2C reports combined policy/value minibatch RMSProp
  applications after averaging and joint norm clipping; TRPO also reports every accepted actor natural-gradient
  application; and continuous-control rows report actor Adam applications only,
  excluding auxiliary critic and temperature state that is not in the hashed
  checkpoint tensor. HER rows use goal success rate and achieved-goal distance
  as their convergence observations.
  Row assertions reject synthetic transitions, missing thresholds, missing
  device evidence, initialized-only checkpoints, and failed convergence.
- **AlphaZero** — the current arena measures player 1 against a uniform legal
  opponent, with half credit for draws, rather than a retained prior-best
  network. It is a deliberate non-return metric; the exact per-game outcomes,
  comparison randomness and selected-device scoring remain separate contract
  obligations, rather than consequences of a passing scalar floor.
- **Performance** — a non-wall-clock RL sample-efficiency count,
  `environment_transitions`: the physical transitions the trainer counted for
  the completed run, graded against a committed **ceiling** in
  `JitML.Product.ExternalBars`, `AtMost` the plan's environment-transition
  budget, that is never derived from the measured value. A lane journal retains
  no per-iteration curve, so a steps-to-threshold figure cannot be recovered from
  it; the tightest ceiling a final-only journal can prove is the exact budget
  the run consumed, and the Phase `285` case grades that count from the exact
  completed run, bound to its plan and admitted manifest identity. Because
  lane admission refines the exact transition budget, a retained row's count
  equals the plan and the ceiling guards the evidence boundary rather than
  measuring a run (see
  [Per-Model Completed-Run Evidence](#per-model-completed-run-evidence)). The
  same-seed reproducibility assertions stay in `jitml-rl-canonicals` and
  `jitml-backends`.

| RL / self-play model | Fixed budget unit | Stand-alone convergence metric |
|---|---|---|
| PPO, A2C, TRPO, MaskablePPO, RecurrentPPO | training: environment transitions; evaluation: keyed episodes with an episode-step horizon | median evaluation return per algorithm/environment cohort |
| DQN, QR-DQN | training: environment transitions; evaluation: keyed episodes with an episode-step horizon | median evaluation return on discrete-action cohorts |
| DDPG, TD3, SAC, CrossQ, TQC | training: environment transitions; evaluation: keyed episodes with an episode-step horizon | median evaluation return on continuous-control cohorts |
| ARS | training: physical perturbation-rollout environment transitions; evaluation: keyed episodes with an episode-step horizon | median evaluation return and accepted-direction improvement over the seed cohort |
| HER | training: goal-conditioned environment transitions; evaluation: keyed episodes with an episode-step horizon | goal success rate and mean achieved-goal distance |
| AlphaZero Connect 4, Othello, Hex, Gomoku | self-play generations, MCTS simulations per move, and arena games | player-1 draw-adjusted arena score against the uniform legal opponent, plus legal-move rate |
| Hyperparameter tuning | fixed trial count or fixed scheduler-rung budget | best validation objective at the completed budget plus replayable sampler state |

### Target native RL learning qualification

This target covers 38 RETURN rows, one HER row and four AlphaZero games. It
retains each actual native algorithm/environment, recipe, action domain,
training budget, existing quality bar and stronger family requirement. The
claim is observed learning on these exact pinned tasks and cases. It is not
published-recipe parity, population generalization, a calibrated probability
bound or an SL-null calculation transferred to RL.

**Five actual models and fixed serving.** The prescribed training seeds are
`42,43,44,45,46`, in order. Every model runs its unchanged full training
allocation. All attempts and returned outcomes remain visible, including finite
below-floor, zero-update and no-improvement data. Missing, incomplete or
nonfinite required observations fail qualification; they are not replaced by
another seed or retrained to a score. Index `0`/seed 42 is fixed for serving
before scores are known. At least three models must each satisfy their entire
joint learning predicate. Passing different coordinates on different models
does not make three joint successes.

The full five-model median of every existing per-model quality statistic must
clear its unchanged bar, with the existing binary64 operations and exclusions.
Index `0` independently satisfies its own learning and quality restrictions,
exact budget/counters, honest execution provenance, completion and actual
Store admission. Its served metric remains separate from the cohort median;
neither the best nor median seed replaces it. Episode pooling cannot replace
the median of the five per-policy statistics.

**Actual initial policies and paired cases.** Each initial observation uses the
actual numerical state handed to the same single-use continuation that produces
the final policy. Reconstructing an initializer after training or retaining only
its hash does not supply this observation. SAC/pendulum keeps its cold actor,
the preparation over 425 samples and 800 passes (340,000 Adam applications), and
the effective actor/optimizer used to begin scheduled training. Strict gain is
measured from that effective initialization. Preparation and its work are
retained separately; its improvement is not relabelled scheduled learning or
silently added to the old counters.

RETURN uses the same 20 fresh canonical starts and actual row horizon for both
policies and references. Fresh resets need not be distinct or independent
tasks. KeyDoorGrid fixes the evaluation bound at the lesser of the configured
horizon and the simulator's 64-step cap. A goal reached at that boundary is a
termination. Exhaustion of the cap is a truncation. Both retain the actual
episode return and step count. HER uses one 20-goal sampler-only schedule owned by the row
with base `42` plus `104729`, shared by all five initial/final comparisons; duplicate
goals remain. AlphaZero uses the row's fixed nine addressed cases at base `7961`,
current player `1` role, uniform legal opponent, declared search/horizon/pass rules
and draw scoring. Game/ply/signed-role addresses keep draws independent of
previous game length. Child training seeds do not replace these common cases.
The 20 HER goals are not 20 independent tasks, and an equal sequential RNG seed
does not itself pair later policy-dependent cases.

**References and exact maximum-only equality.** New improvement comparisons use
integer counts or exact rational interpretations of the retained finite
binary64 values, without an epsilon. Existing quality statistics keep their
original arithmetic and remain additional restrictions.

| Family | Joint per-model learning requirements |
| --- | --- |
| RETURN | The exact final median return strictly exceeds the actual initial median and every fixed-reference median, except the certified maximum case below. Discrete references enumerate all complete fixed action preferences and choose the first actual legal action; equivalent unmasked preferences collapse to one constant per action. Continuous references use native `0` and the actual finite low/high endpoints. These are the declared finite families, not all possible controllers. |
| HER | Final success count strictly exceeds the actual initial count, and exact mean normalized terminal distance is strictly lower than the actual initial distance. The same final policy must also beat both extrema from all 46,656 six-action goal-blind length-six sequences on the identical 20 goals: maximum success and minimum distance, allowing only their exact endpoint ties below. All outcomes and every attaining reference identity remain retained. |
| AlphaZero | Exact final draw-adjusted score strictly exceeds its actual initial score and separately beats both actual plain legal-uniform and neutral-prior/zero-value MCTS references, allowing only the exact maximum tie below. References use the same cases, opponent and actual game-aware search rules; search alone is not learned-network gain. |

Reference equality passes only when **both the actual reference statistic and
the final statistic equal an independently proved optimum**. The private mathematical
RETURN maximum implementation supports only the eight canonical KeyDoor rows, whose
mathematical certificate is recomputed/replayed through the actual public
simulator, full native state/time, legal actions, finite reward addition and
declared horizon. Every finite episode is bounded; no supplied scalar maximum
creates a certificate. Unsupported RETURN tasks retain strict reference
comparisons. No historical measured maximum or trajectory becomes a numerical
golden.

HER's structural optimum is 20 successes and zero normalized distance; the
actual exhaustive reference extrema must attain the endpoint for its equality
exception. AlphaZero's structural maximum is score `1`, derived from all nine
actual keyed win/draw/loss outcomes as `(2*wins + draws)/18`; the actual named
reference must also score `1`. A rounded display value, mean of a subset or supplied
score is insufficient. Initial gain remains strict even at an optimum. These
rules do not create a general non-strict reference comparison. HER retains both
old goal bars; AlphaZero retains both arena/legal bars and the existing `0.5`
exclusion at their original served and cohort scopes.

ARS remains actual host-Double linear search with its discrete simulator lookup,
including lunar-lander. Its accepted-direction requirement concerns at least
one **actually applied aggregate** theta-before→theta-after step that improves
the same fixed return evaluation, with the whole actual trace retained and
checked. Top-b ranking or a favorable sampled perturbation is insufficient.
All steps, including no-ops/worsening steps, remain; intermediate-policy scoring
occurs after training and has separate evaluation-work accounting. With the
complete chain, strict final-over-initial gain implies a positive adjacent
difference; that observation adds no independent statistical guarantee. ARS
requires honest host provenance, not an unrelated MLP probe or witness.

**Implementation and evidence boundary.** Source `39547f58…` implementations of
`NativeReturnLearningPolicy`, `NativeHerLearningPolicy` and
`NativeArenaLearningPolicy` compare ordinary observations; `NativeReturnCeiling`
supplies mathematical certificates, and `NativeRlCohortPlan` describes checked
plans. The concrete acquisition/publication path and owned parent additionally
bind the five actual training outcomes, whole allocation, policy-specific
physical data and eleven exact replays before source-journal qualification.

**Arena measurement saturation (Phase 305).** The fixed nine-case arena score is
`(2·wins + draws) / 18`, so an untrained initial observation of `9/0/0` already
attains the structural maximum and a strict initial gain is unattainable by any
trained result. A refused cohort in which such seeds exist now carries an explicit
*measurement saturation* finding, distinct from insufficient learning, and every
arena refusal diagnostic reports the exact win/draw/loss counts of both reference
calibrations and each seed's initial and final observation. The label is data only:
it never creates or changes a decision, opponent, seed, budget or bar, and the
`native-arena-learning-v1` contract is unchanged. Connect4's real row remains a
retained refusal that needs a protocol decision; Hex remains a learning refusal.
The portable lane bundle retains the checked recorded closure for separate CPU
file audit without selecting a device or recomputing the original policy.
Implementation, compilation and focused controls alone establish no qualifying
execution. The historical 514-input ARS/cartpole diagnostic supplies five real
runs and ten in-memory replays; it does not supply the final integrated parent,
Store-selected replay, authenticated journal or complete lane evidence.
Scripted callbacks, synthetic DTO mutations, an opaque mathematical calibration
or a compiled test family do not establish five trained models. Real execution
still needs the complete checked five-child association, one actual device or
honest ARS host path, durable claim/start/cold/effective/raw boundaries before
dependent work, complete reference/attempt retention, bounded canonical codec
and replay, authenticated source/process/invocation bindings, and exact admitted
index-zero policy/head/search replay. Generic CLI completion is not this
qualification. No new criterion identity token, plan change or eligibility
follows from this prose or a data-only API. The
[Phase 278 criterion review](../../DEVELOPMENT_PLAN/attestations/phase278-20261015-mac-validation/rl-criterion-review/README.md)
owns the source/evidence boundary and pending acquisition work.

## Per-Model Completed-Run Evidence

[Phase 285](../../DEVELOPMENT_PLAN/phase-285-contract-driven-per-model-evidence.md)
makes every per-model assertion of `jitml-model-convergence` consume an opaque,
kind-indexed `ModelRowEvidence` (`JitML.Test.ModelEvidence`) instead of a
registry declaration. The value is completed-run evidence, not a claim that the
run passed: it can carry a below-bar measurement, and the assertions grade it.

**Where it comes from.** The lane journals
(`DEVELOPMENT_PLAN/attestations/<lane>-product-lane-journal.json`, pinned in
`JitML.Test.ProductAggregation.productLaneInputs`) are the committed,
authenticated, versioned completed-run evidence. `admitModelEvidence` reads the
selected lane's registered journal (`JITML_SUBSTRATE`, default `linux-cpu`),
admits it against the current validated projection with the production reader,
and mints one evidence value per ProductRow through a typed join that mirrors
the report join (`Missing`, `Duplicate`, `Orphan`, `WrongPlan`, `WrongLane`,
`StaleContract`). A stale, missing, altered, or inadmissible journal is a typed
failure of every lane-dependent case, by design: loading reports
`LaneJournalNotRegistered`, `LaneJournalUnreadable`, `LaneProjectionRejected`,
or `LaneJournalRejected` (the pinned production reader's own typed reason, such
as a digest mismatch), and a journal that admits but does not join reports
`LaneEvidenceRejected`.

The raw, forgeable view of a journal row, the refinement that mints evidence
from it, and the loader with its pins and registry as arguments
(`loadLaneJournalIn`, which lets a control offer a tampered, missing, or
unregistered journal to the same fail-closed path) are kept in
`JitML.Test.ModelEvidence.Raw`. The cabal library exposes that module, because
the evidence types are shared by the library modules `JitML.Test.RowAssertions`
and `JitML.Test.ModelConvergence` and by the stanza, so a barrier around it is
enforced by the compiler and then by scans rather than by visibility. The
module carries a `WARNING in "x-model-evidence-raw"`, so every importer is
reported whatever its import syntax, and the
`cabal build all --ghc-options=-Werror` pass that `jitml check-code` runs turns
the report into an error for any library or executable module that has not
opted out with an explicit `{-# OPTIONS_GHC -Wno-x-model-evidence-raw #-}`. The
stanza asserts that exactly its four control modules import `Raw` and exactly
those opt out, and that only the two evidence facades import the hidden
`Internal` module. The scan is tokenising: comments, pragmas, and string or
character literals are skipped; a package string, a `SOURCE` pragma, `safe`, a
post-positive `qualified`, and an import split across lines are all seen; and
sources are read as UTF-8 whatever the locale. Its reach is that of the stanza:
it runs only when the stanza runs, a stanza built without `-Werror` sees the
report as a warning, and a blanket `-w` silences the report, which only the
import scan detects.

**Identity binding.** Minting re-checks, against the validated projection, the
row id, `PlanId`, lane, experiment hash, admitted and inference manifest
identities, the report contract digest, the completion's own plan, experiment,
invocation, and device-witness identities, and that the measured digest is the
digest of the completion the values were read from. Any difference is a typed
`BindingMismatch`, not a silent repair.

**Seed cohorts.** Evidence must cover `runPlanSeeds` exactly: a gap, a
duplicate, an extra seed, or an empty cohort is a typed seed-coverage failure,
and every measurement must be finite. The cohort statistic of each criterion is
the median across seeds (the mean of the two middle values for an even cohort).
The served artifact's completion remains a singleton execution. Compact SL
does not widen that one-run plan to five seeds: its detached qualification
retains five separately resolved child plans, their actual outcomes and the
all-five statistic. The existing per-completed-artifact model-evidence facade
still reads the singleton completion; it cannot claim that its scalar is the
separate qualification median. Pure multi-seed controls exercise the generic
cohort predicate, but supply no actual training executions. Phase `278` owns
real five-run SL qualification and current lane admission; Phase `285` later
consumes and extends per-model evidence without becoming its prerequisite.
Traditional RL still has singleton served completions. Its twenty final
evaluation episodes are not the selected native target's five actual training
models. The [native qualification](#target-native-rl-learning-qualification)
retains all five prescribed child outcomes separately from that served
completion. Mathematical comparison APIs do not acquire or authenticate those
runs. Phase `278` owns the complete acquisition, provenance, replay and admission
work; the SL choice supplies none of it. No seed, cohort or failed outcome is
changed to fit an observed score.

**Independent criterion.** `JitML.Product.ExternalBars.externalCriteriaFor`
re-derives each row's criterion directly from the canonical tables (SL cohort
table, the `rmse` bar for regression, the RL cohort table, the HER goal metric
with its achieved-goal-distance companion, the AlphaZero arena threshold with
its all-draw exclusion, and the tuning objective), keyed by row identity. The
recorded criterion of each seed (metric name, rule, exclusion parameters,
threshold) must equal it, each required metric must appear exactly once, no
other metric may appear, and the cohort statistic must satisfy it; the registry
bar must also agree with it. These are separate typed failures
(`MissingMetric`, `DuplicateMetric`, `UnexpectedMetric`, `CriterionMismatch`,
`BelowBar`, `RegistryBarDrift`).

**RL learning telemetry versus final quality.** `LearningTelemetry` (observed
budget units, optimizer-update count, weight-hash delta) and `FinalQuality` (the
final-evaluation criterion observations) are distinct types, checked by
distinct assertions (`assertModelLearning`, `assertModelConvergence`) with
distinct failure sums, and neither can stand in for the other. The compiler
prevents passing one where the other is expected; at the raw boundary every
payload declares its channel and a payload offered in the wrong slot, such as a
transition counter that numerically clears the reward bar, is a typed
`RowChannelSubstituted`. `LearningCurve` (strictly ordered iteration summaries)
and `EvaluationSet` (the exact keyed final cohort) remain the per-iteration and
per-episode forms of the two channels. The model-evidence facade consumes their
scalar row summaries; attached native qualification graphs remain separately
checked evidence and do not extend that facade's measurement surface.

**Deterministic performance bounds.** Bounds live in
`JitML.Product.ExternalBars` as `PerformanceBound` (`AtLeast` | `AtMost`) values
built from the plan's exact planned quantities; nothing the run reports is an
input. The measured quantities are counts the completed evidence records:

| Family | Metric | Measured from the completed run | Committed bound |
|---|---|---|---|
| Supervised | `examples_seen` | observed epochs × plan training examples per epoch | `AtLeast` plan epochs × plan training examples |
| RL, HER | `environment_transitions` | physical transitions the trainer counted | `AtMost` plan environment-transition budget |
| AlphaZero | `alphazero_optimizer_updates` | trainer-observed optimizer applications | `AtLeast` plan generations × optimizer updates per generation |
| Tuning | `promoted_trial_optimizer_updates` | trainer-observed optimizer applications of the promoted trial | `AtLeast` and `AtMost` the plan's per-trial optimizer-update ceiling |

A rate or a quantity the completed evidence does not record is not a
performance metric: `examples_per_second` is a rate, `env_steps_to_threshold`
needs the per-iteration curve, and `arena_nodes_per_inference` and
`objective_evaluations_per_trial` have no measured source, so none of them is
used, and no literal `1.0` floor stands in for a bound. Each performance
measurement is emitted as a receipt bound to the row's `PlanId`, experiment
hash, and admitted manifest identity from the same journal row, never to a
latest pointer.

**What a bound can and cannot catch on retained evidence.** Lane admission
refines each embedded `CompletedTraining` (`Budget.parseCompletedTraining`), and
that refinement requires the observed budget units to equal the plan's target
exactly. On an admitted row the observed-unit counts therefore equal the plan by
construction, so the supervised `examples_seen` floor, the RL and HER
`environment_transitions` ceiling, and the learning check's exact-unit
comparison cannot fail on retained evidence; they guard the evidence boundary (a
raw or forged view, or a journal version that stopped refining exact units), and
each has a control that violates it. The optimizer-update counts differ in kind:
the trainer records them, the issuing scenario's completion projection requires
them to equal the plan (supervised, AlphaZero, and the tuning ceiling), and lane
admission does not re-check them, so the update-count comparison and the
AlphaZero and tuning bounds are the independent re-check of that quantity on
retained evidence. None of these is a measured performance figure. No inference
is executed and no served-artifact measurement is retained, so the receipt
binding compares a receipt with the `PlanId`, experiment hash, and admitted
manifest identity of the journal row it was built from (`assertReceiptBinding`,
one identity at a time): it detects a receipt attached to another row, plan,
experiment, or manifest, not a differently measured artifact.

**Limits of the model-evidence projection.** Its lane-row view retains the
refined `CompletedTraining`: observed units, optimizer-update count, initial and
final weight hashes, dataset digest, passed cohort measurements, and invocation,
digest and applicable device-witness bindings. This scalar view exposes no
per-iteration learning curve, per-episode evaluation set, checkpoint bytes or
served-artifact inference measurement. Current native qualification additionally
requires complete original evaluation graphs, raw parent capture and the closed
checkpoint payloads; authenticated lane admission physically checks those
attached objects. Their retention does not make the model-evidence stanza run
inference, compute steps-to-threshold, re-derive an episode median or recompute a
served metric. Same-seed determinism assertions remain in
`jitml-sl-canonicals`, `jitml-rl-canonicals`, and `jitml-backends`. Additional
measurements in this facade require explicit typed projections and bindings;
they cannot be inferred from its scalar summaries.

## Status

This document defines metric semantics, not implementation or closure status.
The current phase state, remaining work, blockers, and validation evidence live
only in the
[Development Plan](../../DEVELOPMENT_PLAN/README.md#closure-status).

## Cross-References

- [Typed Run Contract](run_contract.md)
- [Training Workloads](training_workloads.md)
- [Checkpoint Format](checkpoint_format.md)
- [Product Completion Contract](product_completion_contract.md)
- [Development Plan](../../DEVELOPMENT_PLAN/README.md)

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
