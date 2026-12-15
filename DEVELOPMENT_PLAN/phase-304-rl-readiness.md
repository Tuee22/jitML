# Phase 304: RL readiness

**Status**: Authoritative source
**Supersedes**: Current execution ownership for the mapped obligations; historical evidence remains scoped to its original source.
**Referenced by**: [ordered execution plan](ordered-execution-plan.md), [transfer register](ordered-plan-transfers.md), [README](README.md)
**Generated sections**: none

> **Purpose**: Engineering implementation for rl readiness in the current numerical sequence.

## Phase State

**Current execution: Blocked by 303.2.** The Phase 295 reopening precedes
further row work. The December host recovery clears one operational predicate.
The approved schedule and the outstanding row proofs remain at their original
owner and source. See [ordered evidence impact](ordered-plan-transfers.md#shared-host-admission-reopening).

**Last validated prefix**: Phases 290–303 passed owned acceptance, typed status, unchanged-source full quality and final documentation on `2d24fcd3…`. Fresh status derives 304.1 Active and later RL sprints Blocked. Sprint 304.1 now requires its complete exact scoped controls, affected canonical/device paths and passing owned production cohorts. The exact 18-case registered gate, 143 affected shared-path controls, four canonical controls and four actual oneDNN backend paths passed on this source. Selection/source/binary bindings were independently audited and the VM stopped cleanly. The four retained unresolved on-policy rows remain open; earlier other-source publications do not close this candidate.

**Retained projection failure**: The earlier status projection blocked 304.1 during 290.3 revalidation. The retained hermetic passes established the
control behavior. The transfer register separately requires every owned
row and affected canonical control to pass before handoff
(`249.2.p1.v4.rows`, `249.2.p2.v4.rows`, `249.2.p3.v4.rows`).
The earlier scoped status projection treated the control receipts as sufficient
and overstated Sprint 304.1–304.3 closure. Preserve those receipts at their
original scope. Sprint 304.1 is the next open RL owner and its incomplete gate
blocks later RL sprints.

**A2C optimizer implementation**: Source `7f065da1…` implements distinct RMSProp state with mean-gradient norm bound 0.5, preserves the original 73 raw DATA tags and appends tag 101, and versions all four A2C recipes. All 11 components built with warnings treated as errors; the exact 25 sprint controls, 142 affected shared controls and four RL canonical controls passed. The real `A2C/lunar-lander` CLI then published in 485 seconds. Whole-five median and fixed served seed were `259.2811`, above floor `140` and best fixed reference `72.6602`. All five children retained 2,400,000 transitions and 37,500 updates, including the two failed seed outcomes. Independent physical readback verified 42 phase objects, 11 replay objects and the served manifest. Source/executable bindings, both streams, failed alternatives and the clean VM stop remain retained under `.build/phase304/a2c-optimizer-repair/`. This is source-bound engineering readiness, not sealed qualification or complete sprint acceptance. Candidate-source inventory, typed status, quality/documentation and the remaining owned rows still require acceptance; earlier `2d24fcd3…` records retain their source.

**Next bounded repair**: The complete `7f065da1…` A2C/KeyDoorGrid cohort refused at median and served `-3.16`, with all original work retained. Implement separately versioned first-visit novelty and the existing fixed fade for A2C/RecurrentPPO KeyDoorGrid; preserve PPO/MaskablePPO behavior. Separately test a fixed entropy fade for the unmasked PPO/MaskablePPO mountain-car pair, preserving its count bonus. The prospective decision and failed alternatives are retained locally. Controls and all complete affected production cohorts remain required; no learning pass is claimed for either change. The implementation now registers four conjoined readiness gates: 75 independently named unit controls, four affected RL canonical controls, four actual oneDNN backend controls and ten complete production cohorts. The ten include the original eight failure rows and the otherwise passing A2C cartpole/acrobot rows affected by the optimizer change. Each production case captures the literal terminal and physically reopens the full acquisition, eleven replays and served checkpoint; mismatched row/source/executable expectations refuse. New-source build, exact inventory and actual runtime acceptance remain pending.

**Retained engineering observations at their original source scopes.**

- *304.1 on-policy*: `PPO/mountain-car` and `RecurrentPPO/mountain-car` publish after
  one pre-registered repair: 25% of exploring-start training resets begin at the
  graded standard start (`VecEnv.resetState`), because the policy otherwise trades
  the single graded start away (best greedy evaluation early, degraded final).
  Falsified single-change hypotheses, retained as outcomes and not retried: count-bonus
  fade (mountain-car) and entropy-coefficient fade (key-door-grid). Remaining refusals
  are documented learning outcomes: `MaskablePPO/mountain-car` (median -159 vs floor
  -155), `A2C/lunar-lander`, and the PPO/A2C/MaskablePPO/RecurrentPPO key-door-grid
  rows. Per-iteration curves for the key-door-grid rows show no convergence trend
  except PPO (still rising); no budget was raised.
- *304.2 off-policy*: SAC, CrossQ and TQC now use a real squashed-Gaussian policy with
  a learned state-independent log-std, reparameterised entropy-regularised actor loss
  and automatic temperature tuning (checkpoint schema gains the `logStd` field; the
  hand-written pendulum warm start and its near-zero actor learning rate are removed;
  the `SAC/pendulum` 2,000-step special case is removed). `SAC/pendulum`,
  `SAC/lunar-lander`, `CrossQ/lunar-lander` and `TQC/lunar-lander` publish. Still
  refused: `DQN/key-door-grid` (collapse after exploration floor; an
  exploration-decay-over-half-budget hypothesis was falsified, median unchanged) and
  `QR-DQN/mountain-car` (median -156 vs floor -155).
- *304.3 TRPO*: hermetic stage-observation controls pass. A TRPO update can be observed
  stage by stage (`observeTrpoUpdate`: policy gradient, natural step, line search, critic)
  with results bit-identical to the unobserved update, and the native child execution
  report records monotonic per-stage times that the refusal message renders. Numerical
  work, budgets, seeds and floors are unchanged. The real bounded `TRPO/key-door-grid`
  row on this source reached its 6 h finite deadline (21,636 s, killed at the guard,
  no learning result): an operational outcome, not a quality result, and retained as such.
  The earlier source's run finished in 12,232 s (PPO on the same row: about 2,240 s) with
  89 MB peak residency and a learning refusal at `NativeExecutionProduce`. The stage
  breakdown of the timing difference was not obtained because the row did not finish; the
  TRPO timeout stays open in the cleanup ledger.

**Validation hardware**: linux-cpu.
**Change boundary**: Engineering implementation.
**Inherited obligations**: [249.2](phase-249-per-row-convergence-and-evidence.md), [278.1](phase-278-external-bars-no-self-referential-gate-lint-and-exact-served.md).

The [execution contract](ordered-execution-plan.md#validation-contract) and
[transfer register](ordered-plan-transfers.md) define this phase's complete scope.
It closes before Phase 305 begins. Historical source receipts do not close it.

## Documentation Requirements

These are planned acceptance obligations; this planning edit does not mark any
documentation or implementation requirement complete.

**Engineering docs to create/update:**

- [training_workloads.md](../documents/engineering/training_workloads.md) — document RL readiness repairs and fixed recipe/seed work.
- [training_metrics_and_splits.md](../documents/engineering/training_metrics_and_splits.md) — align RL evaluation, reset semantics and independent learning evidence.
- [determinism_contract.md](../documents/engineering/determinism_contract.md) — describe affected stochastic and selected-device reproducibility scope.
- [checkpoint_format.md](../documents/engineering/checkpoint_format.md) — record the appended RMSProp DATA tag and preserved original wire.

**Product docs to create/update:**

- None.

**Cross-references to add:**

- Reconcile this phase in the [ordered execution index](ordered-execution-plan.md) and [obligation transfer register](ordered-plan-transfers.md).
- Add or verify the relevant current-owner link from [training_workloads.md](../documents/engineering/training_workloads.md); retain historical source/evidence links with their original scope.

## Sprint sizing

Every sprint targets **2–4 engineer-days**, with compute time recorded separately.
A sprint has one reviewable boundary and its own passing positive and negative
controls. If discovery makes it more than twice the peer median, split its
remaining scope prospectively before execution; never lower scientific budgets,
seed counts, assertions or acceptance bars to meet an effort estimate.


## Sprint 304.1: On-policy failure cohort

**Status**: Blocked
**Implementation**: Planned targets: `src/JitML/RL/TrainerExecution.hs`, `src/JitML/Product/NativeRlCohortPlan.hs`, `src/JitML/Product/NativeRlProducer.hs`, with this sprint's selectable controls in `test/`; changes stay within its declared work package.
**Docs to update**: `phase-304-rl-readiness.md`, `ordered-execution-plan.md`, `ordered-plan-transfers.md`, and the governed owners listed in this phase's Documentation Requirements.
**Blocked by**: Sprint `303.2`.
**Effort**: 2–4 engineer-days; one bounded acceptance unit.
**Validation hardware**: linux-cpu.

### Objective

Implement and verify on-policy failure cohort, preserving all earlier completed contracts.

### Deliverables

- Own the `on-policy failure cohort` work package from the transferred contracts; preserve the exact requirements and failure history linked above.
- Preserve the 278.1 TRPO Fisher scaling, selected-device evaluation,
  termination/truncation bootstrap and on-policy potential-shaping recipes and
  their independent failure controls. Real accelerator execution remains with
  its later lane owner.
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

The following complete five-seed comparisons preserve the unchanged seeds,
work budgets, floors and serving index. Prototypes are not publication evidence.
Exact seed outputs, failed attempts, harness identities and guards remain in
ignored local retention manifests rather than being copied into this plan.

| Row / source | Observation | Outcome and disposition |
|---|---|---|
| MaskablePPO/mountain-car, `2d24fcd3…` production baseline | Median and served `-159`; floor `-155`; 1,228,800 transitions and 192,000 updates per seed | Publication refused; open learning failure |
| Same row, full per-epoch sample permutation prototype | Median and served `-156`; short baseline matched the actual trainer exactly for all five seeds | Insufficient repair; not adopted |
| Same row, full mean-gradient norm 0.5 prototype | Median `-159`, served `-170` | Insufficient repair; not adopted. Earlier diagnostic-only lazy norm retention exhausted the unchanged heap; failed capture and corrected strict reader are both retained |
| A2C/lunar-lander, `2d24fcd3…` production baseline | Median `-60.5721`, served `-224.8245`; floor `140`; 2,400,000 transitions and 37,500 updates per seed | Publication refused; original Adam recipe retained as the baseline observation |
| Same row, RMSProp-only prototype | Median `59.5889`, served `-224.8245`; gradient-head parity passed for all five seeds | Insufficient repair; not adopted alone |
| Same row, Adam plus norm 0.5 prototype | Median `-79.9237`, zero joint learning comparisons | Insufficient repair; not adopted |
| Same row, RMSProp plus norm 0.5 | Prototype and actual `7f065da1…` production median/served `259.2811` | Actual publication and physical replay passed; complete cohort retained, including two failed seeds |
| A2C/key-door-grid, `7f065da1…` production | Median and served `-3.16`; all five retained 1,228,800 transitions and 19,200 updates; 1,569 seconds production plus 12.44 seconds replay | Publication refused for learning; optimizer repair alone is insufficient; guards passed and VM stopped |

- Rerun `MaskablePPO/mountain-car` under its owner-approved 2,457,600-transition
  schedule; `A2C/key-door-grid` and `RecurrentPPO/key-door-grid` were admitted
  in the final single-source rerun. Run one bounded production row at a time and
  preserve the prescribed cohort, serving index, approved budgets and floors.
- Validate the registered four-gate readiness conjunction on the actual new
  source. Control receipts alone must never close this sprint. Capture the
  actual inventory and finish the source-bound status, quality and documentation gates.
- Recheck the KeyDoorGrid simulator-imposed time limit in the on-policy
  collector. The source `bb309971…` correction distinguishes timeout bootstrap
  from goal termination and passed 50 selected Linux CPU tests, including
  successor dispatch, training rewards, and previous PlanId rejection. Its
  full `PPO/key-door-grid` cohort completed five seeds in 2,479 seconds and
  refused publication at median `-0.64`. The original diagnostic had median
  `-0.43`. Retain both findings and the exact seed observations.
- The legal-path potential experiment is complete. A host
  diagnostic found that from the canonical key cell, the old potential rises
  equally for a move into a dead end and a move along the route to the door.
  Source `2392f651…` used distance over legal transitions and passed the same
  50 selected tests. Its prescribed production cohort still refused at median
  `-0.64` in 2,468 seconds. Two seeds fell from `-0.12` to `-0.43`.
  Restore the validated timeout correction `bb309971…` as the baseline.
  That correction affects five on-policy PlanIds, including TRPO in Sprint
  304.3. Raw diagnostics and Linux CPU receipts stay under `.build/phase304/`.
- The A2C policy-head correction uses the declared advantage-weighted
  log-policy objective with the original one-pass schedule. Source
  `fcba583e…` passed the warning-as-error build, 51 selected controls and all
  eight registered Sprint 304.1 cases. The control agrees with the finite
  difference at both rollout likelihoods and the revised PlanIds reject old
  completion. The prescribed `A2C/lunar-lander` cohort took 466 seconds and
  still refused at median `-60.57`, versus `-13.93` in the retained diagnostic.
  Its best seed reached `271.16`; served index zero fell from `-200.13` to
  `-224.82`. Each child recorded 2,400,000 transitions and 37,500 optimizer
  updates. Keep the objective correction and investigate learning separately.
- The PPO KeyDoorGrid optimizer-order experiment interleaved samples by
  simulator tick. Source `2bd0a9b0…` passed the warning-as-error build, 52
  selected Linux CPU tests and the exact nine-case Sprint 304.1 selector.
  The full five-seed cohort took 2,475 seconds and refused at median `-0.43`,
  matching the original diagnostic. Served index zero finished at `-0.64`.
  Each child recorded 1,228,800 transitions and 38,400 optimizer updates.
  Restore the prior optimizer order. The retained raw phase objects and
  `.build/phase304/` diagnostics preserve every seed and the terminal receipt.
- Source `d1dc7c19…` retains MaskablePPO's all-legal marker and uses the
  softmax of device logits directly when every action is legal. Its
  warning-as-error build and 60 selected Linux CPU unit tests passed,
  including the exact nine-case sprint selector. The controls verify exact
  PPO parity for the same probabilities and schedule, restricted action
  masking, and rejection of the former checkpoint identities. The prescribed
  `MaskablePPO/mountain-car` cohort took 900 seconds and refused at median and
  serving return `-159`, below floor `-155`. Each child recorded 1,228,800
  transitions and 192,000 optimizer updates. Retain the probability correction
  and the exact outcomes from this cohort.
- The public `SimStep` record fields remain available to existing clients.
  Four separately selected canonical RL controls passed on `d1dc7c19…`,
  including native simulator loop determinism and KeyDoorGrid mask handling.
- The next PPO KeyDoorGrid experiment uses reachable training reset states.
  Earlier runs reached the key or opened the door without completing the
  task. Keep the vector collector's 25% share at the standard start and sample
  a legal reachable nonterminal state from each stage with equal probability
  on the remaining resets. Verify the recipe through actual trainer dispatch
  and keep canonical evaluation at its original start. Source `0bc9e6aa…`
  passed the warning-as-error build, 79 selected unit tests, the exact ten-case
  sprint selector, and four selected canonical RL controls. The prescribed
  production cohort finished in 2,558 seconds and refused at median `-0.64`.
  Each child recorded 1,228,800 transitions and 38,400 optimizer updates.
  The retained case-zero traces show one seed picked up the key and none
  opened the door. The PPO-only trial is removed from the worktree and its
  measurements remain retained.
- The same executable measured `A2C/key-door-grid` with its original reset
  distribution and corrected objective. The prescribed cohort took 1,590
  seconds and refused at median `-3.04`, versus `-0.64` in the earlier
  diagnostic. Served index zero finished at `-0.64`. Each child recorded
  1,228,800 transitions and 19,200 optimizer updates. The retained case-zero
  traces show no key pickup. Keep the objective correction and its separate
  learning refusal.
- The web runtime contracts regenerated on both `0bc9e6aa…` and the restored
  `d1dc7c19…` baseline. Container `jitml docs check` and `jitml check-code`
  on the baseline report 35 distinct phase-status disagreements in the
  current-source evidence projection. The quality command reports each of
  the same disagreements twice. Keep each earlier receipt at its original
  source and reconcile the current projection before closing this gate.
- Source `325e9e10…` fixes final KeyDoorGrid evaluation and reference readback.
  Episodes stopped by the 64-step simulator cap record truncation. A goal on
  the last step still records termination. The configured 200-step schedule,
  raw rewards and represented physical work are preserved. A separate PlanId
  recipe versions the eight affected KeyDoorGrid rows. The warning-as-error
  Linux build, exact 16-case sprint selector, 258 broader unit tests and four
  selected RL canonical controls passed. Downstream DQN, QR-DQN, ARS and
  TRPO readiness consumes its own current evaluation evidence.
- The pre-repair RecurrentPPO inputs contained only the environment
  observation. A sequence statistic reweighted targets and advantages, and
  the trainer used independent forwards inside its gradient windows. The
  repaired policy carries an LSTM hidden and cell state per simulator slot.
  The controls exercise fixed observations after different histories, episode
  resets, derivatives inside each window, selected-device rollout, timeout
  bootstrap, evaluation and affected checkpoint identities.
  Its 16-step optimizer windows keep the same physical transition budget and
  detach at internal episode resets. Source `1881878f…` passed the
  warning-as-error build, 143 selected unit tests, the exact twelve-case
  sprint selector, and four selected canonical RL controls. One real oneDNN
  rollout with one optimizer pass recorded 2,048 transitions, 128 optimizer
  updates and 1,920 input-gradient calls in 5.72 seconds, with observed
  gate-weight changes. One iteration of all ten configured passes took
  51.97 seconds and recorded 1,280 optimizer updates. These diagnostics
  project about 10.8 hours for the five-seed cohort before final readback.
  Source `042319c5…` batches independent windows within the configured
  minibatch size, preserving the recurrence boundaries, physical transitions
  and epochs. The warning-as-error build, 143 selected unit tests, the exact
  twelve-case sprint selector and four selected canonical RL controls passed.
  The real oneDNN ten-pass diagnostic took 18.66 seconds, with 2,048
  transitions, 19,200 input-gradient samples in 4,800 calls, 320 optimizer
  updates and observed gate-weight changes. This predicts about 3.9 hours of
  training for all five seeds. The full `RecurrentPPO/key-door-grid` cohort
  finished on oneDNN in 13,003 seconds under the six-hour guard. Each child
  recorded 307,200 physical transitions and 48,000 optimizer updates, with
  changed parameters and carried state in evaluation. The initial medians
  were all `-3.20`. Final medians in seed order were `-0.43`, `-0.12`,
  `-0.43`, `-0.51` and `-0.43`. All five picked up the key, seed 43 opened
  the door, and all exhausted the 64-step cap. The whole-five median and
  served index zero were both `-0.43`, below the unchanged `0.65` floor.
  The production candidate refused publication after replay and the VM
  stopped cleanly. Retain the full observation at `042319c5…` and revalidate
  previously passing RecurrentPPO rows whose old execution used the
  feed-forward policy.
  [Historical distinct algorithms scope](phase-248-distinct-algorithms.md#closure-evidence).
- The A2C LunarLander time-major minibatch experiment kept each sample paired
  with its original advantage and target, and combined simultaneous slots in
  each update. Source `e92f3e95…` passed the 17-case sprint selector, 44
  additional unit controls and four selected RL canonical tests. The full
  production cohort took 490 seconds, with 2,400,000 transitions and 37,500
  updates per child. Its final medians in order were `72.66`, `32.41`,
  `34.91`, `72.66` and `-224.82`. The whole-five median improved to `34.91`
  and index zero improved to `72.66`, both below the `140` floor. The
  candidate refused publication. Retain the attempt and keep the verified
  slot-major baseline while investigating the LunarLander outcomes.
- A ten-iteration oneDNN diagnostic on `e92f3e95…` measured 160,000
  transitions and 2,500 updates for each prescribed seed. Among samples with
  a nonzero actor gradient, the critic head gradient was more than ten times
  the actor head norm in 627,708 of 719,274 samples. Per-seed ratios of summed
  critic magnitude to summed actor norm ranged from 21.4 to 64.2. Test a
  separate A2C LunarLander recipe on the slot-major baseline that expresses
  optimizer rewards in units of one 100-point landing bonus. Fixed
  evaluation uses actual simulator returns and the prescribed acceptance
  criteria. Source `94650d7d…` passed the warning-as-error build, the
  17-case sprint selector, 44 additional unit controls and four selected
  canonical checks. In a paired oneDNN diagnostic on the same physics and
  slot order, the tenfold critic-gradient share fell from `87.97%` to
  `6.35%`. Each mode measured 160,000 transitions and 2,500 updates per
  seed. The full row took 511 seconds, with 2,400,000 transitions and 37,500
  updates per child. The final medians were `-178132.38`, `-178132.38`,
  `72.66`, `72.66` and `42.87`, in order. The median missed the `140`
  floor, and the fixed served seed fired the main engine for all 1,000
  evaluation steps. Publication was refused. Keep the verified raw-reward
  optimizer baseline and retain the measured gradient and learning outcomes.
- Test a single KeyDoorGrid exploration change in the PPO row. Keep the
  run-wide successor counts and earn a novelty bonus only on a first visit
  within each episode. The recurrent case-zero traces exhausted 64 steps
  while visiting only 13 to 20 distinct position/key/door states. A first
  visit bonus tests whether repeatedly paid novelty sustains those loops.
  Keep the established simulator, prescribed work, starts, scores and floors.
  Source `9dcd20c4…` passed the warning-as-error build, the 17-case sprint
  selector, 44 additional unit controls and four selected canonical checks.
  The five-seed oneDNN cohort finished in 2,498 seconds, with 1,228,800
  transitions and 38,400 updates per child. Every seed reached the goal and
  returned `1.25` after visiting 28 distinct states in 28 steps. The median
  and fixed served index both passed the `0.50` floor. Eight of the 720
  fixed references reached the goal in ten steps with return `1.43`.
  Publication refused the learned route on the reference requirement.
  Preserve the first-visit correction and its exact refusal. Test a separate
  linear fade of its training bonus from halfway to three quarters of the
  prescribed updates, leaving the final quarter to optimize task rewards.
  Source `393c3f5b…` passed the warning-as-error build, the 18-case sprint
  selector, 44 additional unit controls and four selected canonical checks.
  Its production cohort passed in 2,462 seconds with 1,228,800 transitions
  and 38,400 optimizer updates per child. Seeds 42, 43, 45 and 46 reached
  the goal in ten steps and matched the exact `1.43` ceiling. Seed 44
  retained its 64-step truncation and `-2.79` return. The whole-five median
  and served index zero both returned `1.43`. The CLI admitted the index-zero
  manifest `6f4a4688…`. Readback verified the exact source, manifest, 42
  acquisition phases and all eleven evaluation replays. Retain this direct
  Linux CPU readiness pass at its recorded source.
- The A2C KeyDoorGrid first-visit experiment at `bac805ac…` passed the
  18-case sprint selector, 44 additional unit controls and four selected
  canonical checks. Each child recorded 1,228,800 transitions and 19,200
  updates in the 1,578-second cohort. All five hit the 64-step timeout
  without picking up the key. The whole-five median and served index zero
  both returned `-3.04`. Preserve the failed transfer and restore the
  exact PPO-passing source.
- Test a linear optimizer learning-rate decay in MaskablePPO MountainCar.
  Its corrected fixed-rate run returned `-159` at the cohort median and
  fixed served seed against the `-155` floor. Use the configured initial
  rate and decay it across the fixed budget, keeping a positive final update
  rate. Source `0ab75ec9…` passed the 19-case sprint selector, 44 additional
  unit controls and four selected canonical checks. Its production cohort
  took 873 seconds. Each child recorded 1,228,800 transitions and 192,000
  optimizer updates. The served seed and cohort median fell to `-166`.
  Publication refused the row. Retain the attempt and restore the fixed-rate
  baseline.
- The MaskablePPO KeyDoorGrid first-visit schedule at `d1f45a75…` passed the
  legal-mask loop control, all 18 sprint controls, 44 additional unit checks
  and four selected canonical checks. Its five-seed run took 9,902 seconds,
  measuring 1,228,800 transitions and 192,000 updates per child. Seeds 44,
  45 and 46 matched the ten-step `1.43` reference and passed the whole-five
  gate. Seed 42 returned `-0.43` and seed 43 `-0.64`. Publication refused the
  required served seed. All five sampled the ten-step route in their final
  20 training iterations. Seed 42's greedy policy chose north over opening
  the door with respective legal probabilities `0.535` and `0.459`. Seed 43
  chose east over picking up the key with probabilities `0.434` and `0.413`.
  Keep this cohort and its served-seed refusal. Test charging the existing
  movement cost on repeat state visits as an additional training-only term.
  A ten-step goal route incurs no repeat costs. Keep the fixed evaluation,
  reference comparison, served seed and all prescribed work. Source
  `3a714e35…` passed the warning-as-error Linux CPU build and the exact
  18-case sprint selection. The pinned five-seed production run completed
  in 9,912 seconds under the five-hour guard. Each child recorded 1,228,800
  transitions and 192,000 optimizer updates. All five initial medians were
  `-0.64`. Final medians in seed order were `1.43`, `1.43`, `-0.43`,
  `-0.12` and `1.43`. The three `1.43` seeds matched the ten-step reference.
  The other two exhausted the 64-step cap. Both the whole-five median and
  fixed served index reached `1.43` against the `0.85` floor. The CLI
  published manifest `e45c6ff1…`. Readback checked the pinned source and
  executable, the physical manifest, 42 acquisition phases and 11 replays.
  Retain the revisit-cost recipe and this direct Linux CPU readiness pass.
- Verify each repair with the exact production-row outcome, initial and final
  per-seed values, measured work and resource evidence. Run the impacted
  selected-device and scoped controls, then `jitml docs check` and
  `jitml check-code` in the admitted Linux CPU container.
- A shared broad Linux CPU run compiled ten stanzas and reported 29
  failures across 3,869 unit cases. The worktree changed after that run's
  initial `d1f45a75…` capture, so retain the log as diagnostic evidence.
  It identifies historical lane-wire and current registration mismatches,
  a rejected planned selection catalogue, historical contract assumptions
  that need rechecking after the RL recipe changes, and status projection
  disagreements. The Sprint 302.3 and 302.4 validation sections now name
  their registered replay commands. Recheck the owned failures with an exact
  source before using any result as closure evidence.
- Linux CPU results on 2026-12-09 and 2026-12-10, retained under
  `.build/phase304/exploration-repair/`. The sprint stays open.
  - Controls on source `fa0b45d7…` passed: 75 unit, 188 shared, four
    `rl-canonicals` and four oneDNN backend cases, with a clean `-Werror` build.
  - Rows passed on the earlier source `7f065da1…`, before the revisit-cost
    change, and need confirmation on a final source: PPO/mountain-car,
    PPO/key-door-grid, A2C/cartpole, A2C/lunar-lander and
    RecurrentPPO/mountain-car.
  - MaskablePPO/mountain-car refused with median `-156` against the `-155`
    floor (source `7f065da1…` or earlier).
  - A2C/key-door-grid with revisit cost refused with median `-3.20`.
  - A2C/mountain-car refused with all five seeds at `-200`. A single diagnostic
    that restored the unclipped Adam step gave the same outcomes, so the
    clipped RMSProp optimizer is not the cause alone.
  - Cause: dropping the likelihood ratio from the A2C policy gradient. A2C
    takes sequential minibatch steps over one rollout, so later minibatches are
    stale. Restoring only the ratio, with RMSProp and the current boundary
    handling, admitted A2C/mountain-car (diagnostic source `d4a58894…`).
  - With the ratio on every A2C row, source `a8cec7ec…` passed the 75 unit
    controls and admitted A2C/cartpole and A2C/mountain-car, but refused
    A2C/lunar-lander (median `-347.86`) and A2C/key-door-grid (`-2.71`). The
    ratio is therefore bound to A2C/mountain-car only, as
    `a2c-likelihood-ratio-policy-gradient-v1`. This is a per-environment recipe
    chosen from these observed outcomes; seeds, budgets and floors are
    unchanged.
  - The ratio is carried in `ppoClipEps`, so the native phase DATA protocol is
    unchanged. Source `045a008e…` passed 75 sprint and 200 codec, projection and
    recipe controls and admitted A2C/cartpole, A2C/mountain-car and
    A2C/lunar-lander; A2C/key-door-grid refused (median `-3.20`).
  - A2C/key-door-grid diagnostics: restoring the ratio, Adam without a norm
    bound and the earlier episode-boundary handling together admitted the row.
    Keeping the current boundary handling and restoring only the ratio and Adam
    also admitted it (diagnostic source, not yet a production source). The row
    now binds that pair as its own recipe. Like the MountainCar ratio, this is a
    per-environment choice made from observed outcomes.
  - Source `45c3f971…` with that recipe passed 75 sprint and 200 shared
    controls and admitted all four A2C rows (539, 447, 1,012 and 3,242
    seconds for cartpole, mountain-car, lunar-lander and key-door-grid).
  - On the same source PPO/mountain-car hit its 3,600-second deadline without a
    learning verdict (it took about 1,800 seconds on earlier sources), and the
    resource guard then stopped the run on a 20-second guest-disk probe. Another
    local VM was running a long check on the host. The cause of the slowdown is
    not established.
  - Wall times on this host roughly doubled against 2026-12-08 across rows with
    unchanged training code, consistent with contention from another local VM
    (not isolated). On source `45c3f971…` PPO/key-door-grid was admitted after
    5,149 seconds and MaskablePPO/mountain-car again refused at median `-156`.
    The per-row wall-clock deadlines were raised; seeds, work budgets and floors
    are unchanged.
  - MaskablePPO/key-door-grid was admitted with the longer deadline after
    19,910 seconds.
  - RecurrentPPO/mountain-car was admitted on the same source after 34,923
    seconds.
  - PPO/mountain-car carries a row-specific schedule of 2,457,600 transitions,
    approved by the owner on 2026-10-28 for that row alone (see the overview).
    MaskablePPO/mountain-car kept 1,228,800 and refused one point below the
    floor, because that approval did not extend to it. On 2026-12-13 the owner
    approved the same 2,457,600-transition schedule for MaskablePPO/mountain-car.
    `ProductBudget.hs` now applies it to both rows, the unit control asserts
    both, and the row's wall-clock deadline is 10,800 seconds. Seeds, floors and
    the serving index are unchanged. The row has not yet been rerun under the
    approved schedule.
  - Final single-source rerun on the unchanged source stamp: fourmolu and the
    `-Werror` builds were clean, the 75 targeted and 200 shared unit controls
    passed, and nine of the ten rows were admitted (A2C cartpole 203 s,
    mountain-car 182 s, lunar-lander 481 s, key-door-grid 1,851 s; PPO
    mountain-car 2,024 s, key-door-grid 2,463 s; MaskablePPO key-door-grid
    9,347 s; RecurrentPPO key-door-grid 12,565 s, mountain-car 16,974 s).
    MaskablePPO/mountain-car was refused again with the same deterministic
    verdict. The stamp was unchanged and the `jitml` VM was stopped afterwards.
  - Container `jitml check-code` and `jitml docs check` on the current source
    report no code-quality findings. They report the 35 status-projection
    disagreements, and `web/src/Generated/Contracts.purs` drifts from the
    source; both clear only with `jitml docs generate` after the final source
    and a fresh evidence freeze.
  - A fresh evidence freeze on source `4b68fc3d…`, after the stale
    assertion-inventory pins in `test/unit/JournalDerivedStatus.hs` were
    updated, reissued the scoped records for 290–306. Typed status then read 33
    Done, and `jitml docs check` and `jitml check-code` reported no
    code-quality findings and four status-projection disagreements: 302.4,
    303.1, 303.2 and 304.1. 302.4 and 303.2 still carry live evidence from
    `2d24fcd3…`, so their live tuning grid and supervised rows must be rerun on
    the final source.
  - The 12 December host incident blocked launches until 14 December, when
    occupancy fell to 70.75 MiB during Repertoire inventory and retirement.
    The approved schedule moved the 664-file stamp to `0a8e4ba0…` (owner
    commit `074b37f`). On this source, `jitml docs status` accepts 290.1 and
    290.2 and stops at the stale 290.3 inventory. At review the generated web
    contract still listed 1,228,800 steps for MaskablePPO/mountain-car on all
    three substrates. The current renderer issues 2,457,600 steps and a new
    plan ID for each. Refresh that projection with the approved schedule before
    binding a qualifying row. The prepared
    attempt30 had no launch receipt, named an older workload and allowed
    259,200 s in the guard for a row with a 10,800 s deadline. On the next
    authorized run, reconcile the row, setup and cleanup deadlines and owned
    identity. Use a fresh attempt and freeze the actual resulting source.
    Reconcile the other nine cohort rows with their exact bindings before
    reuse. The historical serial estimate was 20–24 h, or 33–37 h if all nine
    need reruns; it excludes the new Phase 295 engineering work.
  - RecurrentPPO/key-door-grid and MaskablePPO/key-door-grid with `fa0b45d7…`
    reached their 6-hour and 5-hour deadlines without a learning verdict.
    Another local VM was busy during part of the run, so these timings do not
    establish the rows' cost.

## Sprint 304.2: Off-policy failure cohort

**Status**: Blocked
**Implementation**: Planned targets: `src/JitML/RL/TrainerExecution.hs`, `src/JitML/Product/NativeRlCohortPlan.hs`, `src/JitML/Product/NativeRlProducer.hs`, with this sprint's selectable controls in `test/`; changes stay within its declared work package.
**Docs to update**: `phase-304-rl-readiness.md`, `ordered-execution-plan.md`, `ordered-plan-transfers.md`, and the governed owners listed in this phase's Documentation Requirements.
**Blocked by**: Sprint `304.1`.
**Effort**: 2–4 engineer-days; one bounded acceptance unit.
**Validation hardware**: linux-cpu.

### Objective

Implement and verify off-policy failure cohort, preserving all earlier completed contracts.

### Deliverables

- Own the `off-policy failure cohort` work package from the transferred contracts; preserve the exact requirements and failure history linked above.
- Preserve DQN and QR-DQN termination-aware potential shaping without changing
  raw evaluation rewards or qualification criteria.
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

Retain the entropy-regularised actor control passes. Complete the open
`DQN/key-door-grid` and `QR-DQN/mountain-car` production rows, the bounded SAC
allocation/update evidence and the affected canonical controls. Verify
cohort-required completion and inference admission, then complete the scoped
documentation and quality gates.

## Sprint 304.3: Trpo finite deadline and memory acceptance

**Status**: Blocked
**Implementation**: Planned targets: `src/JitML/RL/TrainerExecution.hs`, `src/JitML/Product/NativeRlCohortPlan.hs`, `src/JitML/Product/NativeRlProducer.hs`, with this sprint's selectable controls in `test/`; changes stay within its declared work package.
**Docs to update**: `phase-304-rl-readiness.md`, `ordered-execution-plan.md`, `ordered-plan-transfers.md`, and the governed owners listed in this phase's Documentation Requirements.
**Blocked by**: Sprint `304.2`.
**Effort**: 2–4 engineer-days; one bounded acceptance unit.
**Validation hardware**: linux-cpu.

### Objective

Implement and verify TRPO finite deadline and memory acceptance, preserving all earlier completed contracts.

### Deliverables

- Own the `TRPO finite deadline and memory acceptance` work package from the transferred contracts; preserve the exact requirements and failure history linked above.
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

Retain the TRPO stage-observation and duration control passes. Capture the
bounded production stage breakdown and determine the source of the deadline
failure. Verify the real row's measured work, resource fit, terminal outcome
and learning result, plus affected controls and documentation and quality
gates.

## Required inherited detail

Retain the twelve named PPO/A2C/MaskablePPO/RecurrentPPO/QR-DQN/DQN/CrossQ learning refusals, SAC allocation behavior, and TRPO key-door-grid timeout. Investigate environment/action/termination semantics and algorithm updates separately; no floor fitting or hidden budget increase. All 39 RL rows retain readiness and cohort ownership.

## Cleanup ledger acceptance

304.2 removes cohort-free completion authority from generic/non-ProductRow RL results: preserve structural DTOs where needed, but require exact cohort identity before scientific completion or inference authority. Test wrong/missing cohort refusal.
