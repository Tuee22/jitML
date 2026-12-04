# Phase 278: External Bars, No-Self-Referential-Gate Lint, and Exact Served-Byte Provenance

**Status**: Authoritative source
**Supersedes**: N/A
**Referenced by**: [README.md](README.md), [00-overview.md](00-overview.md), [development_plan_standards.md](development_plan_standards.md)
**Generated sections**: none

> **Purpose**: External Bars, No-Self-Referential-Gate Lint, and Exact Served-Byte Provenance. Originally migrated from legacy Sprint 32.2 in the 2026-07-24 phase renumber; see the old→new map in [README.md](README.md).

## Current execution ownership

**Historical record; no current execution gate.** Phases 1–289 retain their
original contracts, statuses and receipts below. Their former order, dependencies
and current-sounding statements are historical. They do not gate the new
[numerical execution sequence](ordered-execution-plan.md). No historical failure
is erased and no historical Done is promoted to current qualification.

Unfinished scope is **transferred, not completed**:

- Former sprint `278.2` → [292](phase-292-generated-output-portability.md), [301](phase-301-prospective-criteria.md), [320](phase-320-qualification-epoch-freeze.md).
- Former sprint `278.3` → [314](phase-314-provenance-audit-machinery.md), [326](phase-326-real-provenance-audit.md).
- Former sprint `278.1` → [300](phase-300-behavioral-realness.md), [301](phase-301-prospective-criteria.md), [302](phase-302-tuning-readiness.md), [303](phase-303-supervised-readiness.md), [304](phase-304-rl-readiness.md), [305](phase-305-arena-readiness.md), [314](phase-314-provenance-audit-machinery.md), [318](phase-318-cuda-runtime-engineering.md), [319](phase-319-apple-runtime-engineering.md), [320](phase-320-qualification-epoch-freeze.md), [321](phase-321-cpu-qualification.md), [323](phase-323-cuda-qualification.md), [324](phase-324-apple-qualification.md), [326](phase-326-real-provenance-audit.md), [328](phase-328-complete-standing-engineering.md).

The [transfer register](ordered-plan-transfers.md) assigns implementation and
real-input acceptance separately. The complete retained contract is inherited;
examples or wrappers do not replace its detailed unmet requirements.

## Historical plan and evidence

## Phase State

⏸️ **Blocked** on the expanded campaign obligations below. Historical closure
remains scoped to the execution and implementation it actually proved.

The [validation foundation refactor](README.md#validation-foundation-refactor)
owns the current execution order. Sprint `221.2` first updates the source
catalogue/checkers for the reopened sprint graph; those source changes are not
part of this documentation-only revision. Current machine projection still
reflects the old catalogue and must not be reported as validating these targets.

The [execution contract](../documents/engineering/validation_execution.md) and
[resource contract](../documents/engineering/execution_resources.md) state the
new targets. Atomic row recovery is not implemented or authorized by prose: until
`261.2` passes, existing qualification remains non-resumable. No historical partial
attempt, diagnostic review copy or readiness ledger is adopted as qualification.

The latest retained individual screening records 40/55 passes across multiple
source/image versions, not final-source qualification. Twelve RL learning refusals
and the TRPO/key-door-grid timeout belong to 249.2; Connect4/Hex learning refusals
belong to 254.2. The two repaired memory rows require current-source impact and
resource validation under 115.2/245.2. Phase 278 no longer owns supervisor development
or execution of every hardware lane.

## Sprint 278.1: External Bars, No-Self-Referential-Gate Lint, and Exact Served-Byte Provenance [⏸️ Blocked]

**Status**: Blocked
**Blocked by**: Sprint `278.2`, Sprint `278.3`
**Docs to update**: `../documents/engineering/validation_execution.md`, `../documents/engineering/execution_resources.md`, `../documents/engineering/run_contract.md`, `../documents/engineering/unit_testing_policy.md`, `README.md`, `system-components.md`

### Objective

Retain the original unmet obligation and historical failures while completing
its explicitly reassigned or expanded proof below. The prior numerical chain
and old command sequence in the historical section are not current launch
authority. No previous failure or missing closing proof is erased.

### Deliverables

- Preserve the original contract and evidence obligations through the named
  current owners; qualify no obligation from diagnostic or historical data.
- Reconcile the typed catalogue and replacement acceptance in 221.2, then admit
  the complete current evidence without duplicate training at consumer phases.

### Validation

Run the applicable complete CPU unit and negative-control stanzas only after
their real data/live prerequisites exist; the expanded sprint below specifies
its live or production-reader acceptance.

```bash
docker --context colima-jitml compose -f compose.yaml -f compose.vm-bounded.yaml run --rm jitml jitml test jitml-unit --linux-cpu
docker --context colima-jitml compose -f compose.yaml -f compose.vm-bounded.yaml run --rm jitml jitml test jitml-negative-controls --linux-cpu
```

### Remaining Work

- Complete the named prerequisites and expanded acceptance below.
- Reconcile all original owned obligations and obtain evidence-derived status;
  the historical text supplies no current closure claim.

## Sprint 278.2: Prospective criteria and final-source review binding [⏸️ Blocked]

**Status**: Blocked
**Blocked by**: Sprint `225.2`
**Docs to update**: `../documents/engineering/validation_execution.md`, `../documents/engineering/execution_resources.md`, `../documents/engineering/run_contract.md`, `../documents/engineering/unit_testing_policy.md`, `README.md`, `system-components.md`

### Objective

Independent acceptance policy and provenance reviews are fixed before qualifying acquisition. Phase 278 owns this policy/audit boundary; it no longer develops the process supervisor or schedules all hardware lanes.

### Deliverables

- Separate legitimate development/calibration experiments from qualification; identify evaluation data already inspected and do not call repeatedly observed outcomes unseen evidence.
- Review the actual product goals and supported quantitative bars prospectively. A recipe/criterion revision needs independent rationale and fresh qualification, never a lowered floor fitted to a failing measured result.
- Provide short Windows-portable criterion data paths with exact source, scope, policy and review identities; verify clean-checkout and image retention before the source freeze.
- Retain conservative full-source qualification invalidation. Bind final-source implementation reviews independently; copying/re-keying diagnostic review data never creates independent review authority.
- Preserve real learning, real kernels, full cohort outcomes, fixed served-model selection, authentic counters, exact serving and complete row coverage. Clarify the trusted reviewer/issuer boundary.

### Validation

These are acceptance requirements for the target implementation. They are not
passes from this documentation change. Targeted failing controls run first; the
complete applicable stanzas run only after their actual evidence prerequisites
exist. Commands use the explicit named context and task-specific approved bounds;
cluster-running work uses the separately admitted cluster/lifecycle profile.

1. Use controls for missing/stale/foreign/re-keyed reviews, changed source/evaluator/recipe, unsupported provenance and a criterion fitted to observed qualifying outcomes.
2. Verify required criterion inputs through actual production FILE readers and literal tracked/image retention. These DATA checks are necessary and do not supply scientific execution evidence.
3. After migrating the tracked criterion tree and all embedded references and
   identities, verify clean-checkout and image retention and run
   `bootstrap/check-path-lengths.sh` successfully. Preserve required current and
   historical data before the human untracks the old tree; deleting tracked data
   alone does not close the runtime-input obligation. Generated-output coverage
   is separately owned by Sprint `3.2`.

```bash
docker --context colima-jitml compose -f compose.yaml -f compose.vm-bounded.yaml run --rm jitml jitml test jitml-unit --linux-cpu
docker --context colima-jitml compose -f compose.yaml -f compose.vm-bounded.yaml run --rm jitml jitml test jitml-negative-controls --linux-cpu
docker --context colima-jitml compose -f compose.yaml -f compose.vm-bounded.yaml run --rm jitml jitml docs check
docker --context colima-jitml compose -f compose.yaml -f compose.vm-bounded.yaml run --rm jitml jitml check-code
```

### Remaining Work

- Implement the deliverables after the listed prerequisites; retain every failed or incomplete observation in its original scope.
- Migrate and verify the criterion data and retire the old tracked long-path tree
  with human Git action; the existing 516 guard findings remain open.
- Complete the listed acceptance in its declared evidence scope, retain the required records, and reconcile the source status catalogue before claiming closure.

## Sprint 278.3: Independent current qualification and provenance audit [⏸️ Blocked]

**Status**: Blocked
**Blocked by**: Sprint `263.3`, Sprint `268.2`, Sprint `273.2`, Sprint `278.2`
**Docs to update**: `../documents/engineering/validation_execution.md`, `../documents/engineering/execution_resources.md`, `../documents/engineering/run_contract.md`, `../documents/engineering/unit_testing_policy.md`, `README.md`, `system-components.md`

### Objective

Audit the completed current campaigns and scientific/provenance evidence on CPU. Each hardware owner executes its own lane; this sprint consumes the retained proof.

### Deliverables

- Verify exact source/criterion/contract bindings, all prescribed attempts and cohorts, original index-zero serving, authenticated journals and Store/replay admission across the three lanes.
- Require resolved scientific/readiness failures through 115.2/245.2/249.2/254.2, qualified execution foundations and actual aggregate memory/preservation evidence.
- Retain the distinction between the October spinlock incident of unresolved cause and the November watchdog/compressor incident; controlled containment and clean campaigns establish their scope, not immunity from every kernel fault.
- Preserve original failures and interrupted attempts without adopting their prefixes or reconstructing missing closing evidence.

### Validation

These are acceptance requirements for the target implementation. They are not
passes from this documentation change. Targeted failing controls run first; the
complete applicable stanzas run only after their actual evidence prerequisites
exist. Commands use the explicit named context and task-specific approved bounds;
cluster-running work uses the separately admitted cluster/lifecycle profile.

1. Independently reopen and readmit exact portable objects and original qualified artifacts through production APIs; reject diagnostic authority, hidden attempts, missing closings and mixed source.
2. Complete current CPU negative/provenance controls and documentation/code-quality gates after all audit inputs exist. No training or accelerator execution is introduced by the audit.

```bash
docker --context colima-jitml compose -f compose.yaml -f compose.vm-bounded.yaml run --rm jitml jitml test jitml-negative-controls --linux-cpu
docker --context colima-jitml compose -f compose.yaml -f compose.vm-bounded.yaml run --rm jitml jitml test jitml-unit --linux-cpu
docker --context colima-jitml compose -f compose.yaml -f compose.vm-bounded.yaml run --rm jitml jitml docs check
docker --context colima-jitml compose -f compose.yaml -f compose.vm-bounded.yaml run --rm jitml jitml check-code
```

### Remaining Work

- Implement the deliverables after the listed prerequisites; retain every failed or incomplete observation in its original scope.
- Complete the listed acceptance in its declared evidence scope, retain the required records, and reconcile the source status catalogue before claiming closure.

## Retained Historical Contract and Evidence

The remainder records prior implementation, commands, status and failures. Its
claims retain their original source, policy and date. Superseded launch ordering,
resource rules and uninterrupted-process requirements do not override the current
sprints above. Preserve these receipts; do not execute a historical recipe as a
current authorized campaign.

## Retained Historical Phase State

Phase `278` remains **Active**. Source **495822c9… / 617** retains engineering
negative2712/backend43/daemon75 validation and all110 unchanged training
contracts. Latest V returns **1 / 7,368.5776 s** with qualification CLI1,
writer0/fsync and guardian0. All eight surrounding checks pass, including the
four original closings, original12 DATA and102 cache contracts/three volumes.
The caller peaks at3,526,426,624 bytes under4 GiB with zero OOM events. Explicit
VM stop, independent five-domain local preservation and safe thaw pass. V is a
sealed failed qualification. A bounded guest-only projection identifies
fashion-mnist-resnet shared acquisition with heap exhaustion under the configured
2-GiB heap. Bounded controls identify per-example scalar retention; the repair
passes direct-module regressions and coherent library/CLI/four-test compilation.
Current source **bca776a5… /617** is confirmed by the canonical source-stamp API;
a distinct corrected compilation seed retains the verified binaries and passes
its default CLI smoke check. Current contract/review bindings, canonical
image/quality and full training memory fit remain open.
The read-only diagnostic preserves all five local domains and102 prior cache
contracts; four new cache callers yield106 retained users, with all six V callers
inactive. The VM is stopped. V admits no native build, scientific pass or
automatic retry. The finite numerical-only CPU recovery control passes **0 /
295.9742 s**, including real freeze/fresh recheck within the original5-s lease,
three-Ready recovery, capture/fsync/retirement, original12 DATA,96 cache users/
three volumes and strict local preservation. The VM is explicitly **Stopped**.
The earlier scientific CPU55 attempt T returns **125 / 30,753.2994 s**. Retained
kernel history proves an OOM in its exact4-GiB caller and killed `jitml`
PID1312708, with3.326-GiB RSS alongside the integration runner's0.628-GiB RSS
and other caller processes. Anonymous memory dominates; file cache is negligible
and delayed-free counters are zero. Host reserves remain healthy. RSS does not
measure live Haskell heap, and the per-process3-GiB heap allowance does not prove
aggregate fit. Later recovered original capture metadata proves CLI exit1 and
writer0/fsync; convergence remains unverified, and the original owner result and
four after-roles remain missing. The diagnostic's fresh five-domain local preservation and
safe thaw pass; the VM is stopped. U subsequently passes current99 continuity,
readiness, binding, guardian startup and final admission, but returns **125**
after an auxiliary startup-monitor handoff error causes VM shutdown. Its scientific
exit/convergence are unobserved; original before-roles pass and after-roles remain
`NotRun`. Independent local preservation and safe thaw pass. Automatic handoff
repair passes **37** validator and **11** observer-loop fixture controls, without
starting a VM or training. Successor hardware admission, caller-memory validation, full CPU/Apple
qualification, typed admission and final quality gates remain in
[Remaining Work](#remaining-work). Retained evidence keeps its original scope and
literal failures.

## Retained Operational Evidence

### Former root status narrative

This text is retained from the root README as historical context. Its dates,
source bindings and reported outcomes remain as recorded; it is not current
execution authority or evidence that an open gate has passed.

Phase `278` remains Active; the [plan's Closure Status](README.md#closure-status)
is the current execution record. Latest CPU55 attempt V returns **1 / 7,368.5776 s**:
the qualification CLI exits1 normally, capture writer0/fsync and guardian0 pass,
and all eight surrounding checks pass. The caller peaks at **3,526,426,624 bytes**
under its4-GiB limit with zero OOM events. Original12 DATA,102 cache contracts/
three volumes and all five local preservation domains pass. The VM is explicitly
stopped and the failed interval is sealed. A bounded guest-only inspection
identifies **fashion-mnist-resnet** shared acquisition and **heap exhaustion**
under the configured2-GiB Haskell heap. Bounded synthetic evaluation controls
confirm forward-tape retention by lazy per-example scalar results; the strict
candidate preserves exact output bits. The edited production module now passes
container style checks, direct compilation and six synthetic regressions. The
repaired source **bca776a5… / 617** now passes coherent library/CLI/four-test
compilation, the canonical source-stamp API and CLI smoke checks. A distinct
compilation seed retains the verified binaries. The current ordered110-contract
export matches the prior export exactly; two independent reviewers accept all
four criterion scopes. Real typed planning/materialization and production FILE
readback of the20 installed criterion files pass. Literal Git and real Docker
filter checks retain the selected20 and exclude all five controls. Canonical
image **9a4e488c…** now passes the maintained build/code-quality/frontend steps,
`jitml docs check` and source/CLI/library/four-test/criterion postproof. It is
`jitml:local`; the previous image is retained. The repaired image now passes
real CPU backends **43 /43** and unfiltered negative controls **2,712 /2,712**
through the supported CLI; both exact producer records are retained. The negative
suite uses derived runtime-cache image **dc5162f6…**, whose source617/criterion20/
library/CLI/four-test bytes match the canonical image. Its1-CPU/6-GiB/no-swap run
with a3-GiB heap passes in about13 minutes, peaking at2,148,438,016 bytes with zero
limit/OOM events. Earlier1-GiB compiler-startup failures remain literal: Cabal
still invokes GHC for an ephemeral test target even after cache preparation.
All106 original cache users/three volumes and five local preservation domains
verify. A new current cache volume and two owned callers yield108 users/four
volumes; mounted canonical-image readiness passes without compilation. The
cluster remains stopped. A verified10.05-GB image archive is retained on the Mac;
its export consumes no observed VM disk space. Opaque retention precedes
retirement of two owned development layers and two derived compiler-cache
records, recovering853,331,968 bytes while retaining every image and named
volume. Offline metadata finds38 existing image-content records and seven
missing per node. Guest layer verification and block accounting now put the
two-node plan above the32-GiB reserve, including128 MiB additional metadata
allowance per node. A bounded offline check confirms both retained nodes disable
low-disk eviction and set image-GC high threshold100%; the separate32-GiB
operational reserve remains binding. Original12-DATA readback now passes, then
control-plane current-image import0/71.466s verifies both aliases complete60/60
and unpacked. The worker full-archive import crosses the32-GiB disk reserve;
guard stop0 preserves the failed sample. Its later observed exit is2, no OOM.
Offline metadata confirms45 required blobs on control,38 present/seven missing
on worker, with no lingering ingests. Exact containerd2.1.3 source identifies
size-only archive ingestion that can temporarily duplicate cached layers; this
explains the observed transient pattern, without proving its exact live digest.
The worker-only recovery now passes: guest-built524,963,840-byte OCI archive
preserves manifest/index and verifies all seven new blob hashes, omitting38
cached blobs. Worker import0/12.722s reuses the completed control-plane import.
Both nodes verify current aliases complete60/60 and unpacked. Original12-DATA
and fixture readbacks match before/after; final free space34,690,838,528bytes
exceeds the unchanged32-GiB reserve. Host monitor minimum idle57.21%, available
memory84%, swap0. All108 cache contracts/four volumes, five local domains and
534 frozen references verify; VM explicitly stopped. The original failed
full-archive attempt still has DATA-after NotRun and remains1. Current bootstrap,
daemon75, CPU/Apple qualification and final maintenance remain open. A later
startup refusal precedes bootstrap: the completed numerical pod displays its
unchanged imageID instead of the former tag. Control-only metadata proves this
is the sole changed field; five execution-change controls reject broader
changes. The exact operator baseline is reconciled, with all original execution
identities and outcomes preserved. The caller name/CID lookup is also repaired
and contract-tested. Actual supported bootstrap then returns1/33.493s at the
refused redundant `jitml:local` export. Docker29.5.2 reports manifest9a4e while
CRI identifies config5cfab5ba; local results match upstream Kind issue4236.
All15 export attempts are refused before writing. Publication is reconciling,
DATA-after NotRun, no training. Guest-only context checks preserve kubeconfig,
restore marker, registry credentials and the old reconcile record; private
metadata changes are limited to publication/kubeconfig metadata and one exact
owned lifecycle event. Cache108/four and frozen599 checks pass, VM stopped.
A bootstrap-only adapter using real Kind's OCI-index loader is prepared to
re-register the fully verified cached graph without transferring layer payloads.
It remains unexecuted; current bootstrap and daemon qualification remain open. Guarded startup of the retained historical
platform passes0/152.483s, preserving four terminal Jobs and one successful
numerical Pod; all services reach three consecutive ready samples. This is
preparation for current-image loading, not repaired-source qualification.
Host idle stays at least58.0%, available memory84%, swap0; the VM is stopped.
Two guard interventions remain literal: an initial reserve/reader
failure lacks its exact observation, and a later900-second maintenance timer
stops an idle VM. Improved failure logging passes three controls; the final
metadata-only closing session passes. The VM is explicitly stopped. Daemon, full CPU/Apple qualification, exact admission and
final maintenance checks remain open; these engineering passes close no
scientific obligation. Pre-repair source **495822c9… / 617** retains CPU negative
controls **2,712 / 2,712**, real CPU backends **43 / 43**, and the complete daemon
gate **75 / 75** with all nine original operations passing. Full CPU55 remains
incomplete: the earlier T attempt returns **125 / 30,753.2994 s** after a
memory-cgroup OOM. The retained kernel journal identifies the exact caller and
killed `jitml` PID: about **3.33 GiB RSS**, alongside an integration runner at
**0.63 GiB RSS** and other caller processes, within the **4-GiB** container.
The shared acquisition failure names **cifar10-resnet56**. Anonymous memory
dominates; file cache is negligible and delayed-free counters are zero. RSS does not establish live Haskell heap size. Host memory remains
**87%** available with zero swap.
The VM is stopped, owned host processes are absent, and independent local
preservation passes against both pre-run baselines. Later recovered original capture
metadata proves CLI exit1 and writer0/fsync; convergence remains unverified and
the original owner result and four after-roles remain missing. Completed finite CPU
recovery controls retain their actual scope; they do not establish full scientific
memory fit. A2-GiB heap candidate passes the reused production precondition
control without compilation or training; scientific fit remains unproved. Fresh
U passes fresh continuity, readiness, exact binding and guardian startup checks,
but returns **125** after the auxiliary startup monitor fails to hand off and
stops the VM. Scientific exit, convergence and memory fit remain unobserved.
The VM is stopped, owned supervision processes are absent, and independent local
preservation passes. The automatic handoff repair passes **37** validator controls
and **11** observer-loop controls with local fixtures; this is not qualification.
Successor hardware admission, complete CPU/Apple qualification, typed admissions
and final quality gates remain open. No automatic retry is admitted.

### Former root source and recovery chronology

This retained root chronology records historical outcomes and source bindings.
It does not supersede current execution order or close a reopened gate.

Adopted source `8e1a0b13…` / **514** inputs adds the durable
native producer and ARS physical admission. Its warning-free supported private
build, formatting, HLint, docs and both focused **256 / 256** scopes pass.
The first actual ARS/cartpole diagnostic trains seeds **42..46** at **800,000** each:
all initial medians **8**, final medians **500**, ten matching in-memory replays
and **48** physical objects read back. Authenticated qualification, stored replay,
publication, current journals and other rows remain open. Native `2dc13331…`,
helper sync, quality and CPU **42 / 42** / Metal **29 / 29** results retain
historical `39547f58…` / **471** scope; final integrated native gates remain due.
The forward allocation assigns CPU/Apple qualification and journals plus local,
backend and live CPU daemon gates to Phase `278`; CUDA and its behavioral
detector to `279`; and CPU aggregation plus unchanged full unit/integration to
`280`. No standing obligation or evidence guard is removed.
Source `79bbe30b…` passes its canonical container and supported Linux root
builds, exact image/root CLI comparisons, focused CPU regression/browser-plan
gates and unfiltered CPU negative/backend gates. Initial genuine CPU Ready and
all twelve supported uploads and complete dataset GET/bucket checks pass.
Original sentinel/message readback passes before down. The normal down attempt
is interrupted and supplies no pass. Docker's exit-event rejection is confirmed;
the underlying timestamp-order trigger remains unproved. Controllers and original
PV data are preserved; Ready recovery and original-data readback pass. The strict
preservation comparison fails on two Docker resource differences, so whole
preservation remains unproved. A separate preparatory shutdown and full selected
snapshot readback pass, leaving the cluster stopped before the upgrade. The Docker
**29.6.1** upgrade approved on **2026-10-24** is applied and verified. The shared
restart interrupted the unrelated validation, which returned container exit
**143**; no foreign preservation pass is claimed. Source `79bbe30b…` CPU recovery
passes actual Ready, pre-service restoration manifests and all original-data
readbacks. A subsequent supported down leaves the cluster stopped with data
retained. This is recovery scope, not a complete normal cycle. Bootstrap's
permission-preservation repair is implemented: the old producer fails the
metadata counterexample, and the repaired producer passes **5 / 5** Linux
projection regressions plus **1 / 1** rollout renderer case. Four-file HLint and
test-module formatter checks pass. Native shared state was restored and verified
before the supported native build passed. The retained Source605 helper export
identifies Source `576d3731…` with **605 inputs** and confirms all **110** ordered
CPU/Apple contract objects are unchanged. Fresh scoped native controls pass
**61 / 61**, the typed browser-plan case passes **1 / 1**, and the full Metal
backend lane passes **30 / 30**. Post-gate native build state is preserved and
verified. Four independently assessed prospective criterion scopes are installed
and production FILE-captured as **60 files**; prior selections remain retained.
The canonical successor build and independent image adoption pass for
`4c413561…`, with all **605** sources, selected **60** files and whole installed/
baked CLI equal. The supported Linux root build and all **10** test-stanza
prebuilds pass, with whole root/image CLI equality after both. Independent review
verifies the complete Linux transition and preservation. Fresh CPU focused unit
controls pass **61 / 61**, the typed browser-plan case **1 / 1**, and unfiltered
negative/backend gates **2,703 / 2,703** and **43 / 43**; all four return `0` within
their stated scopes. At that earlier boundary, shared Cabal state is Linux; native backup `2d4166f3…` remains
preserved for restoration after terminal CPU work. Supported Source `576d3731…`
recovery completes with actual Ready, checked pre-service restoration, all twelve
original object and sentinel/message readbacks, and the closing frame. Independent
scoped recovery assessment passes. The complete fresh normal cycle now returns
`0`, including public up, checked restoration, original-data and fixture readbacks,
and strict preservation with all **11** checks true. Independent assessment accepts
normal closure and A1's public wrong-target refusal; A1's guardian `1`/result
`false` from an immediate-exit observer race remains literal. B's compensated STOPPING data/preservation and Ready recovery are accepted.
The material C-only case's strict patch witness, compensation, STOPPING data and
genuine Ready recovery, plus all three isolated snapshot component controls, are
independently accepted. Prior B observer nonpasses and the original C timing miss
remain literal. Current **02777** roots without xattrs show no observed loss.
The full unfiltered CPU daemon invocation returns `0`: **64 / 64** in
**7,326.983851 seconds**. The bounded reader verifies Source **605**, whole CLI
`4244706c…` and integrity of **70** proof emissions. Independent semantic review
`770e0c7e…` and the specific preservation/owned-cleanup assessment `b7381068…` are
accepted within their stated opaque-proof limits. The literal **671-byte** daemon
record `a9d95…` is adopted; the failed full-unit record remains unchanged.
Original full twelve-object and normal-fixture Ready readback and closing frames
pass. The original strict comparison **1**/whole-Docker `false` stays literal for
removed foreign `repertoire-v42-one-r2-quality` (`5c9a90c1…`). Its owner confirms
normal completion; no machine exit is reconstructed. The exact scoped assessment
accepts all remaining **25** containers, **10** volumes, images, Kind nodes and
other protected facts, plus the reviewed owned outputs; no blanket foreign waiver
or whole-inventory pass is claimed. Corrected Source576d Linux caller compilation
and all six preparation/preservation steps return `0`: **201,304,696 bytes**,
SHA `3d875f4f…`, independently checked. It has not been invoked or admitted a lane.
Old Source79 callers remain retained. Source605 CPU **55** acquisition
`cpu55-acquisition-576d-20261025` returns **1 / 44,129.779593167 s**. Observed Tasty
**60 / 60 failed** through one shared California resource-acquisition failure,
not sixty independent training failures. Its fresh child returns `2`: all five
original **10-epoch / 70,000-example** runs complete, then the strict held-out
best-constant predicate refuses qualification. All **44** later RL/arena/tuning
rows stay NotRun; no CPU candidate or whole qualifications directory is published. The
**373-entry** parent remains retained and its signing key is absent. Original-data/
fixture Ready readback, closing frame and local-after collection return `0`.
The new strict comparison **1** has only Docker false, with all **17** other checks
true: `repertoire:local` changes `95eb…→43d8…` and volume
`repertoire_check-evidence` is added; all containers, prior volumes and owned nodes
stay exact. Assessments `93b87032…`/`d6504211…` accept only jitML-protected state
and source-bound noninterference. Selected metadata joins the changes to Compose
project/service `repertoire`; actor, intent and mechanism remain unknown. Raw
comparison `1`/whole-Docker `false` stays literal, without a daemon5c9 or blanket
waiver. Source605 retains all five negative R², **0 / 5** joint successes and
served index0 failing. Endpoint review `1ac06931…` covers **10** frozen states,
**630** batches and **80,000** visits without identifying a concrete CPU
forward/backward/transform defect or a causal learning failure. Pre-approval Source605 interim
maintenance QA passes: six actual commands and scoped preservation pass
(`74222826…`), with no full-unit, qualification or phase-closure claim.

### Retained fixed-trial authorization and outcomes

This text is retained from the root README. The user's recorded trial limits
and restrictions remain as stated; source-specific results and status are
historical observations. This relocation does not authorize another run.

The user approved **one fixed California 100-epoch trial** (authorization
`26e92ac4…`, recorded 2026-10-27 UTC): **700,000 examples / 5,500 updates per
original seed**. Only California's epoch allocation changes. Original data/split,
seeds **1011..1015**, model, learning rate, Adam, `reg-ord1`, report contract,
quality bars and exact index-0 serving remain fixed. Source605 and Source9b90
failures stay retained; the private mechanical pass establishes no efficacy.
The approved three-file change now has actual public Source `8af7549a…` /
**606 inputs**: **3** changed, **603** byte-identical to9b90. Supported native
build returns `0` in **781.793632 s**, CLI **213,139,152 bytes / 5e9d886f…**.
Native unit **86 / 86**, browser **1 / 1** and real Metal **30 / 30** pass;
helper `ace02882…` and caller `d6e840d3…` compile `0` without admission.
The actual **110**-contract export (**21,726 bytes / c73823ef…**) changes only
California's CPU/Apple PlanIds (**3bdc28ad… / 572c2090…**): **108** whole objects
and all report digests, including `13c8781d…`, remain unchanged (`7237a6f1…`).
The literal **705-byte / a40a6736…** Apple backend record is adopted through
one path, preserving the other four records (`20cd36c9…`). Four new-source
prospective criterion scopes are installed: **60 files / 8,018,122 bytes**,
profiles **15 / 6 / 15 / 16** (final manifest `4573954d…`). Root delegated the
principal review to Terminal `012f9fa2…`, distinct from the Root draft author
and Plan peer `9f9bd3f4…`; Root's own assessment is supplemental, not counted.
Production FILE capture returns `0` (**3,547 bytes / 56858a02…**). Append-only
retention `1b48fc80…` adds **12** Git exceptions and **60** literal Docker paths,
preserving old605/9b DATA and all five canonical records. Canonical image
attempt1 returns **1 / 5,558.483324875 s** after compile/link: `check-code` fails
only the stale registered `web/src/Generated/Contracts.purs` catalogue.
Supported native `docs generate` returns **0 / 0.189642083 s**, updating only
three California catalogue budgets **10→100** and their PlanIds; the private
preview keeps the other **37** registered outputs exact. The corrected file is
**118,945 bytes / 77da4453…**, outside Source606; Source8af, criteria60 and native8f
remain unchanged. The second canonical build returns **0 / 3,207.332503791 s**,
including `check-code` and frontend checks. Actual image `.Id` **931a54cb…** has
FILE adoption proof **0 / 21.28366 s** (`590744da…`), binding all **606** source
inputs, current **60** criterion files, five literal records and corrected catalogue.
Whole baked/installed Linux CLI bytes match: **234,074,528 / 504b29ae…**.
The owned proof container was never started and was removed; the post-proof
native/history check returns `0` at its retained cutoff. Build1 remains failed.
Serialized Linux staging, retention, architecture-only import, supported
configuration and Root CLI build return `0`. All **10** stanza **BUILDS** return
**0 / 1,513.114247084 s**; these builds execute no tests. Whole Root/image CLI **504b29ae…**
coherence passes after both Root build and all10 (`006067fb…` settlement).
Post-all10 native **2,223 + saved14** and old-five metadata preservation return
`0`; the native8f restoration backup remains exact at that boundary. Shared
cache/DB/config transition to Linux for CPU work; the native restoration below
follows terminal CPU cleanup.
Linux helper/caller direct compiles return `0` in isolated scopes with GHC
**9.12.4**, Source606 and **22** inputs exact before/after. Whole public110
export **c73823ef…** and FILE capture **56858a02…** match native bytes.
Initial read-only metadata nonpasses remain retained; private edge-whitespace/
store-ABI corrections change no Source606 or protocol. Real unfiltered negatives
pass **2,706 / 2,706**, CPU backends **43 / 43**; inspections and independent
review `473a39b8…` accept current Source8af / whole Root ELF CLI **504b29ae…**.
Post-gate native **2,223 + saved14** and old-five metadata replay returns `0`.
Exact two-record adoption after full-five CAS installs negative **673/7976ce8a…**
and CPU backend **685/83bc9a4f…**; the other three retain full metadata, including
the failed **307,306-byte** unit and historical Source9b daemon record.
The Linux-active V5 guard passes before and after genuine recovery, preserving
native **2,223 + saved14**, all **24,894** rows, current five/60/source606 and
both retained failed parents; Linux mutable domains remain observed. The first
before-frame `1` on omitted dataset paths remains retained, with no UP then;
the corrected fresh before-frame returns `0` on Source8af/image931a/CLI504b.
Supported recovery UP, restoration, original readback and closing frame all
return `0`: **115** steps, a new lease and owned CIDs `2d4403…` / `d3522…`,
restoring `p1-1639220521425949` / `439bb…`. Actual **8 Ready**, readyz `200`,
all **12 / 629,581,277 bytes** and hashes, original **140-byte** sentinel and
**138-byte** CK8C message survive, with backlog1/ACK0/WebSocket close1000.
Raw strict comparison remains **1**: all eight owned checks and global
container/volume checks are true; only the image flag is false because the
expected `jitml-demo:local` tag/digest moves `7700… → 931a…`. No image is added
or deleted and other image fields hold; the two new owned Kind nodes and their
two var volumes are authenticated. Independent review **a8f5ec7c… / 18,474
bytes** accepts genuine recovery and finite protection, retaining raw `1`;
there is no fresh Source8af normal/fault pass. The unfiltered Source8af daemon
returns **0 / 6,759.976 s** with actual **64 / 64** (**6,751.89 s** body);
inspector/reader return `0`, checking **70** emitted proofs for integrity.
All nine operation roles return `0`; all **19** scoped protected checks and
owned/global Docker equality are true. Full12+same CK8C/sentinel/backlog1/ACK0/
WebSocket close1000 survive. The pre-adoption V5 allfive check returns `0`, preserving
all **24,894** rows/native2,223+saved14/current60/source606 and old failures.
The frozen broader comparison still raises/external-preservation is **false**
on five shared Cabal cache metadata differences; build/PV-fixture changes are
observed separately, and the raw nonpass stays literal.
Root accepts independent semantic **69,480/12652cd0…** and finite-preservation
**28,076/d6ed…** reviews. Exact daemon-only literal adoption returns `0`;
canonical daemon is now Source8af **671/3b6e9670…**. The other four retain
full bytes/mode/uid/gid/mtime, including the failed **307,306/a453…** unit;
all five prewrite literals and prior `a84c…` five remain retained unchanged.
Fresh V5 POST_DAEMON_ADOPTION capture/check returns `0`, replacing the stale
pre-adoption boundary. A NEW six-copy observer obtains genuine Ready/full12/
original CK8C readback and frame, both `0`; its POST_DAEMON_OBSERVER_EXTENSION
capture/check returns `0` across **26,421** rows. Predecessor guard checker
`ad5a73b3…`, scope `1e3aa187…`, baseline `39f9972d…` and check `742e3c59…`
bind Source8af/current60/currentfive/native2,223+saved14/retained failures;
actual post-adoption frame `33e1d52f…` and Ready `604900fc…` are now closed.
CPU55 FILE preparation and all four before-operations return `0`. The single
approved Source8af California100 whole-CPU55 trial returns **1 / 49,071.541401708 s**,
completed **2026-10-28 02:06:40 UTC**. All **60** Tasty cases fail through the same
shared-acquisition exception. The authentic child records **PPO/mountain-car
`NativeServingLearningRefusal`**: the whole-five return median and served original
index-0 final metric each fall below the unchanged quality floor. Serial acquisition
reaches row **13**; the prior **12** calls returned without independently established
partial qualification, and the later **42** are unreached. No new complete CPU
candidate, qualification, journal or admission publishes. The one fresh attempt
`ce1a1fff2f24386f` is preserved; no retry, search or splicing follows.
All four original after-operations return `0`: `data-after`, `frame-after`,
`local-after` and `compare`. Independent review accepts owned preservation:
**25** protected/**8** owned-runtime checks, **1,527** immutables, Source8af's
**606** inputs, currentfive, native **2,223 + saved14**, history and all original
**12 / 629,581,277 bytes**. The original after-operations retain **8 Ready** and
original fixtures; the comparison's global Docker booleans are true. The frozen
`all_checks_passed` remains **false** solely for five Linux Cabal cache metadata
rows. The predecessor **26,421**-row
preservation guard returns `0` at **02:17:13 UTC** and again after DOWN at
**02:44:21 UTC** on **2026-10-28**.
Supported DOWN returns **0 / 552.294531583 s**, ending **2026-10-28 02:38:02 UTC**.
The subsequent frozen Root/Linux full four-PV snapshot readback returns
**0 / 10.521077 s**, selecting new generation `p1-1755076146212073`, epoch **0**,
selected FILE **1,903,513 bytes / 72595239…**; predecessor `439bb…` is historical.
Raw readback checks both whole archives/manifests, POSIX root metadata, the same
pre-DOWN **2** node CIDs and **4** PV roots. Actual Root Stopped/claim readback
returns **0 / 0.758 s**: all **8** components stopped, evidence null, no owned nodes,
lease claim absent and permanent flock FILE present. The actual new lease
`lease-1-1755076114397047` retains its **251**-line event stream.
Root and independent review accept the new full snapshot/Stopped scope
(**5,818/5ad771…**). New preservation capture/check return `0` across **27,370**
rows, **404** roots and **389** pins, protecting the full new generation, all **3**
failed attempts, Source606/currentfive/criteria and native **2,223 + saved14**.
Actual native restoration returns **0 / 4.069188083 s**: **2,237** native entries,
**14** saved, **15** retained Linux-shared and **98** development entries, with
local Cabal config **ABSENT**. Independent current-filesystem review
(**4,091/433142b1…**) accepts these restored/retained sets and both full native/Linux
CLI identities. The same **27,370**-row guard returns **0 / 27.462185375 s** after
restoration, at **2026-10-28 03:54:35 UTC**.
The historical Source605 compatibility correction, whole-backup and inventory
protection retain their accepted scopes. Failed full-unit evidence stays literal.
The retained Source8af PPO/mountain-car failure supplies no CPU qualification/
admission or fresh Apple55 pass. On **2026-10-28**, the user approves one product-only
PPO/mountain-car **150→300-iteration** trial (**2,457,600 transitions/seed**;
**12,288,000** across original seeds **42..46**, served index **0**) and further
convergence investigation if it still fails. The one trial has now failed in shared
CIFAR/ViT setup; current state is **FAILED_CPU55_RUNTIME_STOPPED**:
Current Source **f1381784… / 606** (**3** changed/**603** same8af) retains only
two test-file corrections from CFA; production ProductBudget **5d33151e…**, approved
PPO300, California100 and all other recipes/bars stay fixed. Format/HLint, supported
native build, **86 / 10 / 1 / 30** gate commands, Apple **705 / 81492319…**
Sourcef138 **Passed / 30** adoption and native helper/caller compilation return `0`.
The expected7-count wrapper nonpass, first CFA **85 / 86** fixture failure/Main warning/
later **NotRun**, Source8af scientific failure and failed full-unit record stay literal.
Actual public110 review confirms **108** unchanged whole objects and all **110**
report digests unchanged; only two PPO/mountain-car PlanIds change. The separate
**11** canonical C2 policy/reference source FILE pins are independently confirmed exact.
Two distinct reviewers approve the four Sourcef138 prospective criterion scopes (local-only `criterion-reviews/f1381784c66b…`);
final assembly, materialization, production capture and append-only retention return `0`.
The actual closure is **60 files / 8,189,443 bytes**, profiles **15 / 6 / 15 / 16**:
**52** artifacts, **4** receipts and **4** selectors. Exactly **12** Git exceptions and
**60** literal Docker paths append; old prefixes/closures hold and `git check-ignore`
returns **1** with empty streams. Generation comparisons and criterion status-doc pins retain their recorded cutoffs.
The observed Sourcef138 native backup is **2,237 entries = 2,223 + saved14**,
accepted by Root and independent filesystem review. Canonical native generation
returns `0` once: `Contracts.purs` **118,945 / 8703e1a2…**, exactly three PPO
metadata rows, **37** other whole files/metadata unchanged and all38 preview-equal.
Canonical V2 Docker build returns `0` (**2,578.934067375 s**), including
`check-code: ok` and the frontend build. Compose plugin verification passes;
actual image inspection returns `0`, selecting **773e5c10…**. The first V1
build's Phase-State-token failure stays literal. Bounded image FILE proof returns `0`
(**35f622…**), independently accepted **f2e0eb6b…**. Stopped staging and old-Linux
retention return `0` (**10.019608875 / 16.402652375 s**); independent **02a6…** accepts
**2,590 entries / 3,920,052,786 bytes** and the original **504b…** CLI. V4 history
check returns `0` (**57.257367416 s**), preserving original27370 and the exact old-CLI map.
All **7** supported import/configuration/build/coherence operations return `0`; all
**10** ELF test executables **build** in **1,431.422127916 s**. Two whole Root/image
CLI checks return `0`, binding actual Root CLI **234,007,416 / fd86f0ea…**.
**No test was executed by the Linux build preparation.** Current Linux helper/caller
compilation returns `0`; public110 export and selected60 capture match the whole native
outputs. Independent **87af25f2…** accepts this source606/package/metadata provenance.
The caller remains uninvoked and its inherited **532-byte** warning stays literal.
Finite **PRE_RECOVERY** Scope and the **34,906-row** first-frame mapping are independently
accepted **c6418248…**; actual first capture and reference check return `0`.
Current CPU negatives **2,706 / 2,706** and backends **43 / 43** return `0`
(**945.477048958 / 12.561796792 s**). Corrected v3 candidate inspections return `0`,
joining the original receipts/source606/whole fd86 CLI. Exact two-record literal
adoption returns `0`, independently accepted **0448bd4d…**; the other three records
and every prior-five literal remain exact, including the **Failed** full-unit.
The accepted current Scope first capture/reference check return `0`: **34,944** rows
with all **34,908** expected full-row assertions exact; peer **0a5e622f… / 062d5446…**
accepts this boundary. Recovery FILE finalization, seven-file allocation and read-only
host export/capture parity return `0`. The before-frame passes (**139.199399291 s**,
**de0bc586…**); independent packet/allocation review **217c1539…** is accepted.
Genuine recovery is independently accepted **21d6c392…**. Supported UP returns `0`
(**1,415.455668083 s**), restoring selected `p1-1755076146212073` / epoch `0` /
`72595239…` with new owned nodes and lease. Actual **8 Ready** / readyz `200`, all
**12 HTTP 200 / 629,581,277 bytes** and the exact whole bucket pass. Original sentinel
**140 bytes**, CK8C **138 bytes**, backlog **1**, unacked/ACK **0**, one pull permit
and sent/peer close `1000` remain exact. Closing raw comparison retains `1` solely
for the supported owned `jitml-demo:local`/RepoDigest move **931a→773e**; no image
IDs were added/deleted. All **8** owned checks and unrelated container/volume checks
pass. The current guard returns `0` over the same **34,944** rows; no rebaseline.
Fresh current-five retention, observer DATA allocation and daemon FILE finalization
return `0`. The unfiltered daemon target passes **64 / 64** (**7,704.399605708 s**;
Tasty body **7,692.72 s**); all nine original roles and all four after-operations return
`0`. Safe-reader **70** proof-integrity checks, corrected v3 candidate inspection and
same-Scope guard replay return `0`. Comparison records **19** protected checks true and
`jitml_owned_preservation_exact` true; broad raw external `false` and its failed marker
stay literal. Independent semantic **28a4ff85…** and owned-preservation **d6780229…**
reviews are accepted. One-path daemon adoption returns `0`, independently accepted
**b8563107…**: current daemon **951526ba…** is the only delta; the other four and all
retained prior-five literals remain exact, including **Failed** full-unit. The actual
`POST_DAEMON_ADOPTION` first capture/reference check return `0`: Scope **73f4f17d…** /
baseline **04eae09d…**, **36,192** rows, all **34,944** predecessor rows mapped exactly
and the new daemon literal verified. The fresh post-adoption observer and monotonic
`POST_DAEMON_OBSERVER_EXTENSION` capture/check return `0`, independently accepted
**d647…**: current Scope **20c7…** / checker **72a7…** / baseline **253c…**,
**36,500** rows. The criterion append's **423** old rows plus **71** authenticated
additions are physically accepted. Six fresh CPU55 observer DATA copies are prepared
at `0`; input packet **62aba…** has accepted independent binding review **3a068…**
(**47** keys / **1,364** pins / **676** roots), and strict **1,438-FILE** preflight returns
`0`. All **336** original history roots / **13,040** recorded rows now have accepted
closure; the original v7 raw `1` and two-fixture addendum `0` stay literal. Final FILE
preparation returns `0`, with distinct history **aa0ee…** / packet **386daf54…** reviews
accepted. All four before-operations return `0`. The single wholeCPU55 returns
**1 / 57,832.582448375 s**, finishing **2026-10-30 09:24:33 UTC**. All **60 / 60**
assertions fail from one shared **cifar10-vit** workflow timeout. Sequential execution
stops at supervised row **9 / 11**, before PPO300; no PPO convergence result follows.
No complete-matrix journal, qualification or admission is established. The original
coordinator is absent and all four closing labels/receipts are absent; no post-trial
preservation, normal DOWN, new four-PV snapshot or native restoration pass is claimed.
At the user's resource-stop request, Colima is stopped. Following a host kernel panic
and reboot, its automatic startup job is disabled/unloaded and the VM is stopped again.
The panic's initiating cause remains unresolved. The local resource/restart analysis (`.build/phase278-resource-incident-20261030-a/analysis.json`)
records the incident's memory recovery, uncapped training and causal limits.
The explicitly managed `jitml` VM is configured for **4 CPUs / 16 GiB**,
with explicit startup/shutdown and no automatic context activation or Kubernetes.
The dedicated generic Colima autostart plist and wrapper are removed after preserving
copies; both known startup services remain disabled. Bounded startup validation now
reuses the completed filesystem restoration; current execution state lives in
[the plan's Closure Status](README.md#closure-status).
The bounded Compose override
verifies **2 CPUs / 6 GiB / zero swap** for a job using actual cgroup readback.
The VM setup and continuation record (`.build/phase278-managed-vm-20261031-a/summary.json`)
confirms Sourcef138 is unchanged across all **606** inputs. Retain accepted builds,
caches, datasets and engineering evidence; do not regenerate merely for a VM change.
The old default profile stays offline for verified data/image recovery. Retained f138
cluster ceilings exceed this VM; the selected bounded profile requires live validation.
No qualifying aggregate
rerun occurred; the existing fresh-only issuer cannot resume the partial eight-row prefix.
A later bounded host continuity check stops at its **120 CPU-second** limit
(**136.38 s** wall, **936 MiB** maximum sampled RSS), with no preservation result.
No original closing role is replaced. The recovery preparation record (`.build/phase278-recovery-preparation-20261031-a/summary.json`)
retains that nonpass and the limited empty-VM Docker flag inspection; the old runtime
has not been started or migrated.
A separate streamed FILE check (`.build/phase278-recovery-preparation-20261031-a/final-continuation.json`)
passes all **1,971** selected pins / **1,605,723,512 bytes** in **12.41 s**, using
**28.1 MiB** peak RAM. The later full FILE-continuity check (`.build/phase278-runtime-recovery-20261031-a/current-status-02-frame-pass.json`)
passes baseline **36,500** and native **2,223 + saved14** role membership before/after,
**34,620 unique files / 26,762,668,482 bytes**, in **320.59 s / 97.8 MiB** peak RAM.
It safely reuses **9,506** prior hashes and hashes the remaining **25,114** once.
Original closing roles/runtime/PV health remain unverified. Bounded recovery uses an
independent APFS data clone; the original default stays offline. The first cloned
daemon attempt stops at a conservative summary-counter guard; its failure stays literal.
The bounded recovery and profiling record (`.build/phase278-runtime-recovery-20261031-a/final-summary.json`)
now verifies image **773e** and all **13** layers in the new VM, without a rebuild.
Actual **51** stopped-container/PID and empty-task proofs precede the official image export.
A one-update diagnostic returns `0` at **2.13 GiB** peak; a **16-update** first-epoch
prefix returns `0` in **25.30 s / 2.03 GiB**, with no OOM/limit events. Process memory
plateaus near **1.74 GiB**; warm 128-example updates have **0.964 s** median.
These are bounded diagnostics, not full-cohort/qualification or historical-timeout proof.
All VMs are stopped. The resource audit finds component CPU/memory fields unused by
production renderers and selected explicit pod limits already **14,976 MiB**, before
uncapped roles. Complete effective budget wiring/profile validation before full-stack
work; changing source will require corresponding refreshed source-bound evidence.
Qualifying runtime and original closing operations stay unexecuted; container docs QA is deferred.
Phase278 remains **Active**. Root's
truncated-SHA inspector invocation retains auxiliary `1`; full fd86 CLI is unchanged,
and no test retry occurred. The original v2 APFS auxiliary nonpass stays literal.
Recovery is no new normal, fault, scientific or qualification pass.
Nativef138 **2,223 + saved14** remains the restoration target; shared cache/DB/config
has deliberately transitioned to Linux. Source606/current60/policies/Purs stay unchanged;
current five add the accepted daemon replacement after the two control replacements. Local literal-preflight
ordering and unsuffixed-store metadata probes
each retain `1` as preparation nonpasses. WholeCPU55 is **Failed** from the shared
CIFAR/ViT timeout; PPO300 was not reached by this matrix. No complete-matrix
qualification/admission or Phase278 closure is claimed; four evidence guards and
final quality remain open. Runtime stays stopped at the user's request. Seen-benchmark adaptivity, unproven cause and lack of a
success guarantee remain explicit.
Fresh complete CPU55 precedes genuine Apple
context/datasets/55 if CPU qualifies; replay/Store/lane admission, four guards
and final quality stay open. Seen-held-out adaptivity/no guarantee applies;
a failed trial authorizes no automatic next search, score retry or row splicing.
Foreign Docker changes remain informational, without owner questions or actor
inference. Phase `278` stays Active; the user handles NVIDIA after278, with no279 execution.
Seen-held-out adaptivity/no guarantee and all other fixed budgets, seeds, split,
model, optimizer and bars remain binding. Freeze before training, retain every failure,
and perform no adaptive search, row reuse or splicing. Replay/Store/admission, genuine
Apple context/datasets, typed lane admission, all four evidence guards and
final quality remain open. Phase `278` stays Active; the
user takes the NVIDIA handoff after it finishes. The execution owner, host
prerequisites, validation evidence, and status counts live in
[DEVELOPMENT_PLAN/README.md → Closure Status](README.md#closure-status).

### Earlier operational record

The retained O attempt passes guest artifact/cache recertification **0 /
38.4018 s**, with all **88** inactive cache users and **three** volumes exact,
including N's known retained environment caller. The original N preflight refusal
remains **125** and started no training. O's parent/guest name contract passes
**20** focused checks; M's validated numerical suspension and scientific settings
remain unchanged. Stopped-host admission and explicit named-VM boot pass, with
minimum CPU idle **83.8004% / 78.1655%**, preserved memory reserves and zero swap.
O retained-node readiness passes **0 / 152.3933 s**, with three Ready launch-reserve
observations and both **52 / 52** aliases on both nodes. Binding, metadata baseline
and actual independent guardian pass. O's original qualification returns **125 /
44.3171 s**, owner1/guardian125: environment, local-before and frame-before pass;
data-before's Docker create returns1 before training. The readback name still
uses G's suffix, matching its retained completed helper. This strongly indicates
a name collision; the original API stderr was discarded, so its exact daemon
error is unavailable. Guardian retirement0 and independent local preservation0
prove all five raw domains exact against both actual original local-before and
the extra preowner baseline, including native2237/private620 and frozen Root/RF/
70docs/40runtime. The attempt is sealed and safely thawed; VM **Stopped**. All55
training rows and missing original closings remain `NotRun`. Correct all helper
naming paths and retain bounded API-failure diagnostics in a fresh successor;
At O's closure, current90 cache verification remained `NotRun`. No completed scientific validation
has been repeated.

Fresh P unifies all six guest/readback identities under one attempt-derived
namespace. Its **32** controls exercise both actual nested creation paths,
parent/guest agreement and refusals, all six names' separation from retained
names, and bounded original API-failure stream retention using a real fixed
metadata-only child. Source preservation and cached daemon75/selection60 reuse
pass; all M numerical runtime, scientific settings, quotas and deadlines remain
unchanged. P prepares **41** source/input pins. Fresh stopped-host admission0 and
explicit bounded VM start/boot observation0 precede actual guest artifact/cache
certification **0 / 40.0670 s** for all **90** users/three volumes, minimum CPU idle
**79.8118%**, with no build, test listing or training. Independent read-only
inspection confirms the original completed G readback helper still owns the
exact name O requested; O's lost API stderr is not reconstructed. P retained-node
readiness passes **0 / 166.3014 s**, with three Ready launch-reserve observations
and both **52 / 52** aliases on both nodes. Binding, the original guardian probe
and launch admission subsequently pass. P's original qualification returns
**125 / 32,754.1782 s** (about nine hours): all four original before-roles pass,
including full12 original DATA, but the complete CPU55 result is
`UnsafeIncomplete`. The observer's owned-caller cgroup check finds at least one
nonzero `oom`, `oom_kill` or `oom_group_kill` counter under the **4-GiB** limit.
The parsed failing reply was not retained, so exact counter values and the
affected process were unavailable from that observation. The scientific CLI terminal and convergence
outcome are unobserved; the owner exits **-9**, guardian/supervisor **125**, and
all four original after-roles are `NotRun`.

At the failed observation the Mac has **82.06%** CPU idle, **87%** memory
availability and **zero swap**. Guardian VM retirement returns **0**; the named
VM is **Stopped**, and the original supervising processes are absent. Independent
stopped-host local preservation returns **0 / 6.6496 s**, with all five protected
domains exact against both actual original local-before and the extra preowner
baseline, including **2,237** native metadata entries and **620** private roots.
This separate check does not replace original guest/DATA-after operations.
The original result is sealed; safe checkpoint thaw **0** verifies all **2**
Root/RF, **70** document and **42** runtime/input pins before status edits.
P's local terminal summary (`../.build/phase278-current4958-full55-p/attempt-summary.json`)
retains the literal failed result. Completed validation remains reusable.
Diagnose the caller's joint memory use and observation overhead before another
scientific launch; no automatic retry, interrupted-prefix adoption or convergence
claim follows from this attempt. Executed P sources and original receipts remain
immutable.

Bounded post-terminal diagnosis subsequently recovers the original kernel OOM
record from its single retained journal file. It names the exact P container,
`CONSTRAINT_MEMCG` and killed `jitml` PID **1510310**, with **3.3263 GiB** resident
memory. Retained Docker state confirms `OOMKilled=true / ExitCode137`; this is
container state, not the missing scientific CLI result. The same kernel task
table includes the original integration parent, outer CLI, Cabal, monitor/writer
and an additional Python process. The observer's in-container Python queries
therefore add to an already shared allocation; the invoking task was not selected,
so the query is not asserted to have caused the OOM. Separate **3-GiB** heaps did
not establish joint fit. Earlier `LazyFree` readings do not measure terminal live
heap, and the kernel's large virtual-address reservation is not resident RAM.

The VM is explicitly started only for this read-only diagnosis, with all retained
containers stopped, then explicitly stopped again. Supervision passes **264**
samples / **293.8462 s**, minimum CPU idle **71.5%**. All five local preservation
domains and the frozen **2 / 70 / 42** Root/document/runtime pins remain exact.
Initial broad journal searches are incomplete under their address-space caps;
the fresh single-file searches complete without warnings. No training or new
container starts. An external kernel reader and retain-before-assert decoder are
prepared; **36** host refusal controls pass. Real reader hardware validation,
separate orchestration/worker memory-budget admission and fresh complete CPU55
remain open. The
local diagnosis (`../.build/phase278-current4958-memory-diagnosis-a/diagnosis.json`)
supplements the sealed original attempt without reconstructing its missing
counter reply or scientific/closing results.

The subsequent real external-reader control passes **0 / 7.1257 s**: **six**
counter reads across running, paused and resumed states keep the same init/birth
and exactly **one** caller process; frozen CPU-work counters remain unchanged.
Three real guest identity/quota refusals and **40** host decoder controls pass,
including requested-cap binding and exact OOM-fact retention. The reader uses at
most **12,996,608 bytes** RSS outside the caller. Six RTS metadata-only exits from
the exact cached CLI/integration executables accept the eager-return and capped
orchestration options; both report GHC **9.12.4 / rts_thr / compiled default -T**.
These exits run no application main and prove no full working-set fit.

The retained kernel header identifies OOM-invoking `python3` PID **1795783**,
distinct from the original monitor/writer PIDs. Its identification as the
observer query is an inference from the sealed identities and original
successful-query/failing-counter trace; no historical argv is reconstructed.
All **93** retained cache users/three volumes satisfy their exact before/after
contracts, preserving the prior90 plus P's three original cache callers. The
new fixed fixture is retired and removed. Supervision passes **171** samples /
**189.3876 s**, minimum runtime CPU idle **65.87%**, within the unchanged30%
reserve; startup admission requires70%. Explicit VM stop, all five local domains
and all frozen Root/document/runtime/source pins pass. No training, compiler or
Cabal starts, and source617/contracts/criteria remain unchanged.
The control summary (`../.build/phase278-current4958-external-memory-control-a/summary.json`)
records exact scopes.

Source review confirms that executable freshness/pinning/revalidation reads the
full **238,108,400-byte** CLI into strict buffers. The real current-library API
control now passes all three variants, after Main-only compilation **0 /
11.1624 s**, with **802,115,584 bytes** peak child RSS and no library rebuild.
The whole serial operation returns **0 / 59.5349 s**, including before/after
CLI/library/four-ELF/package-cache certification with exact plan bytes/bindings.
The unexecuted initial preparation's constructor typo is preserved; fresh sourceB
uses the actual exported constructor and is the source that compiles/runs.

All variants perform the actual freshness check, content pin and immediate
revalidation, allocating about **715 MB**, then allow natural idle GC without
running a scenario. Post-idle live Haskell data is about **68 KB**. The last three
alive kernel samples average **553.723 MiB** anonymous group memory under the
original settings, **99.570 MiB** with eager return at the same3-GiB heap, and
**99.598 MiB** with the640-MiB orchestration candidate. These are sampled group
values, not unique per-process PSS or full training peaks. Eager return has a
higher transient process RSS peak here: **784.348 MiB**, versus **682.625 MiB**.

The selected correction preserves **`-M3G -c`** and adds
**`-Fd1 --disable-delayed-os-memory-return`**, together with the external wholeCPU55
counter reader. The smaller heap adds no retained-memory benefit in this control
and is not selected. Original recipes, work, thresholds, seeds, five outcomes,
served index0, quotas and scientific deadlines remain unchanged. All93 retained
cache contracts and five local domains pass again; the original native2237/
private620 and frozen public pins remain exact at closure. The guard passes
**325** samples / **359.8142 s**, minimum CPU idle **73.57%**. The VM is explicitly
stopped, all six owned containers are retired/removed and no training runs.
The measured correction decision (`../.build/phase278-current4958-precondition-memory-control-a/decision.json`)
records the actual comparisons and higher temporary peak. Bind and validate this
correction in a fresh operator, then require current readiness/binding/baseline/
guardian admission before complete55. Actual coupled scientific fit remains open.

Q implements the selected eager-return flags at the original3-GiB heap and moves
only wholeCPU55 live counter reads outside the caller. Its **32** namespace/API
and **16** counter/race controls pass; full or partial OOM facts cannot become a
terminal-race success. Source preservation, reuse/preparation, current93-contract
continuity **0 / 48.1659 s**, retained readiness **0 / 156.2045 s**, final binding,
metadata baseline and actual guardian probe pass. Both **52 / 52** image aliases
are present on both original nodes, with three fresh Ready launch-reserve samples.
Completed source617 artifact-byte certification is explicitly reused.

The original Q invocation (`../.build/phase278-current4958-full55-q/attempt-summary.json`)
returns **125 / 10,820.5705 s**, owner-9/guardian125. All four before-roles pass;
complete55 is `UnsafeIncomplete`, its scientific CLI/convergence outcome is
unobserved, and the four original after-roles are `NotRun`. The trigger is
**29.3882%** host CPU idle over a fresh **1.0049-s** Mach interval, below the
unchanged **30%** reserve. All ten selected metadata operations return0; the
failed observation retains **196,239** selected bytes within its five-second
budget. Memory availability is **87%**, swap is zero, and caller OOM counters
are zero. Caller peak is **4 GiB**, with **1,295** memory-limit events. The
numerical controller completes **41** pause/resume cycles before the hard stop.
This result does not establish a convergence failure or full-run memory fit.

Owned VM retirement returns **0 / 14.0413 s**. All three original supervising
PIDs and the telemetry writer are absent. The independent stopped-VM local check
returns **0 / 13.3406 s**: all five domains match both before-run baselines,
including native2237/private620 metadata. It supplies neither the original closing
roles nor guest DATA-after. Safe thaw0 records exact two-Root/70-document/51-source
pins before status maintenance; executed Q sources and original receipts remain
immutable. The VM is **Stopped**. Saved process-interval diagnostics are partial
and do not yet attribute the entire host CPU spike to a single process.

🔄 **Active** — current source **495822c9… / 617** passes the complete unfiltered
CPU daemon gate: **75 / 75**, CLI/owner/guardian/supervisor **0**, and all **nine**
before/body/after roles **0**. The original full12 DATA readbacks and scoped
preservation pass. All **64** physical proof records, including **18** node-content
records, match the corrected inventory. The guardian completes **10,433** guarded
observations, minimum CPU idle **35.17%**, with its final worker joined and no
active owned workload. Resource limits and the **30%** CPU reserve are unchanged.
The complete local summary (`../.build/phase278-current4958-full-daemon-j/attempt-summary.json`)
retains exact receipt scopes; the [current canonical daemon record](attestations/validation/jitml-daemon-lifecycle.linux-cpu.json)
is guest-certified and adopted at **0**.

Post-success owned-node/VM retirement and cached-artifact verification return
**0**, preserving current compiled artifacts and proving the complete **60-test /
55-row** CPU selection. The other four canonical records remain exact, including
the historical failed unit record. Explicit VM stop/Stopped follows that check;
a separate headroom check and explicit named-VM start precede retained same-node
warmup **0 / 150.9817 s**, three Ready launch-reserve samples and both **52 / 52**
image aliases. Full55 preparation passes **33** focused and **28** integrated
operator checks. Every original full CPU55 launch requires fresh complete guards
and final binding, currently at **0.5 CPU / 4 GiB / no swap**. Empirical coupled fit and
qualification remain unproved; scientific contracts, seeds, work, bars, five
outcomes and served index0 are unchanged.

The initial full55 operator launch exits **125** before owner/test-role startup.
Isolated native controls confirm an inherited hard-CPU-limit ordering fault and
prove the proposed ordering with both original limits unchanged. Independent
post-abort local preservation passes, and the named VM is verified **Stopped**.
The startup summary (`../.build/phase278-current4958-full55-a/attempt-summary.json`)
retains every `NotRun` role and the bounded diagnostic scope. A fresh successor
applies the same-budget correction. Its isolated positive/negative OS controls
and actual telemetry-writer startup/shutdown pass, as do **28** integration checks
and **four** owner/payload identity cases. These operator checks do not establish
live readiness or scientific fit. Reuse completed daemon, cached-artifact and
canonical-adoption evidence. Current cache/node continuity passes **0 /
20.6967 s** against all **75** stopped cache users and **three** volumes,
accounting only for the audited cached-check container empty-DNS representation.
Raw prior cache equality remains false; all other selected fields stay exact.
The earlier refusal is retained. Fresh retained-node readiness passes **0 /
169.0035 s**, with three Ready launch-reserve samples and both **52 / 52** aliases
on both original nodes. Three complete live guards, final binding and the actual
no-owner guardian probe pass. All four original before-roles pass before the
full55 invocation is interrupted at **10,699.0830 s** by **28.99% CPU idle /
1.0042 s**, below the unchanged **30%** running reserve. Supervisor/owner/guardian
results are **125 / -9 / 125**; the scientific CLI outcome is unobserved and the
four original after-roles are `NotRun`. Owned-VM retirement returns **0 /
14.4080 s**, with `Stopped` verified and native supervisory PIDs gone. Independent
post-abort local preservation proves all five domains raw-exact against this
invocation’s original before-frame, including **2,237** native entries and **620**
private roots. Frozen root/resume, all **70** documents and runtime source pins
are exact before reconciliation. The interrupted-run summary (`../.build/phase278-current4958-full55-b/attempt-summary.json`)
retains actual scopes. Partial measured CPU intervals show News, the VM and
Spotlight activity; they establish no sole culprit or complete accounting.
The original B kernel-peak proposal remains unapplied to that preserved run and
was not its stop trigger. A separate C operator implements exact terminal kernel
quotas/OOM checks while retaining the raw peak literally: **80** focused controls
and a bounded real Linux PID1 capture of all **seven** diagnostic fields pass.
Policy, **30%** host reserve and all **18** scientific payload functions remain
unchanged. The stopped-cache audit returns **0 / 23.1671 s** for all **78** users
and **three** volumes: prior **75** remain exact; the three proven B-created
users retain only explicit empty-DNS and false/null OOM-flag representations,
with **18** rejection controls. Raw create-to-stopped configuration equality is
false; no generic normalization is introduced. The B body wrapper is **137 /
OOM false**, distinct from its unknown scientific CLI result. Explicit VM stop
returns **0 / 2.9084 s**, with `Stopped` verified and no node/training startup.
The current issuer rejects reused workspaces and has no completed aggregate or
portable journal in this interrupted attempt; retained partial files cannot
close the full55. A genuine read-only guest artifact check returns **0 /
2.1581 s** with CLI/library/four test ELF/package-cache byte identity and exact
selected Cabal bindings; it executes no compiler or test. Its wrapper remains
**1** for a receipt-name collision, and a separate metadata command remains
**1** for raw mount-array order. The existing comparator proves all **78** saved
users’ values and mount mappings exact; **73** arrays differ only in order. These
scopes remain separate in the artifact engineering certificate (`../.build/phase278-current4958-full55-c/artifact-identity-certificate.json`),
without relabelling either invocation. Both owned artifact verifiers are removed
only after identity/terminal proof; explicit VM stop returns **0**. Fresh C
handoff composition/refusal controls pass **16** cases. Fresh continuity returns
**0 / 15.9978 s** for all **78** users and **three** volumes, and current retained-
node warmup returns **0 / 377.5504 s**, with three consecutive Ready launch-reserve
observations and both **52 / 52** aliases on both original nodes. Its **169**
guarded observations retain minimum host memory availability **87%** and zero
swap; no training or DATA acquisition occurs during warmup. Three complete live
guards/final binding and the actual no-owner guardian probe pass. A pre-owner
launch refusal **1** for descriptive fields in the document-pin record is
retained; the corrected record and actual driver assertions pass without
changing protected files, runtime source or scientific payload functions.
The original C CPU55 then passes all four before-roles and is interrupted after
**194.7308 s** at **29.34% CPU idle / 1.0098 s**, below the unchanged **30%**
reserve. Supervisor/owner/guardian are **125 / -9 / 125**; the scientific CLI
outcome remains unobserved and all four original after-roles are `NotRun`.
Across **87** successful observations, host memory availability stays at least
**86%**, swap is zero and the training caller peaks at **3,050,246,144 bytes /
4 GiB**, with zero limit/OOM events. Those samples exclude the failed CPU
interval. Partial native measurements show the VM and a host GHC compiler;
they establish neither its job origin nor complete CPU attribution. Owned VM
retirement returns **0 / 14.2384 s**, with **4 CPUs / 16 GiB / Stopped** verified
and original supervisory PIDs absent. Independent local preservation proves
all five domains raw-exact, including **2,237** native entries and **620** private
roots. Both frozen checkpoints, all **70** documents and runtime **20** source
pins are exact before reconciliation. Its genuine frame command remains **0**;
the initial summarizer's **1** for a small-file allowance is retained, and the
existing bounded metadata loader completes comparison without rerunning the
frame. The current interrupted-run summary (`../.build/phase278-current4958-full55-c/attempt-summary.json`)
retains these scopes. Another training attempt requires resource-coexistence
analysis and fresh admission; completed daemon75/cached60 remain reusable.
The separate D candidate halves only the caller CPU to **0.5**, retaining
**4 GiB / no swap / 256 PIDs**, the VM/node envelopes, all deadlines and the
entire scientific payload AST after attempt-name normalization. Its **27**
controls exercise actual owner command construction, independent identity
checks, guest self-container names and terminal quota refusals. The initial
extractor refusal **1** is retained; no Docker command runs in these controls.
Post-C cache/artifact continuity, actual D kernel caps, readiness, monitor
startup and launch admission are separate obligations. The first metadata
recovery returns **1** before helper creation because an added check wrongly
requires inherited image/Compose labels to be absent; explicit VM stop passes.
A separate corrected operator binds the complete label set to the independently
accepted same-image B cache user and each original C create-plan's sole role
override. **38** controls pass, including both actual captured refusal rows and
changed-label rejection. The original refusal/source remain unchanged.
The real corrected recovery returns **0 / 37.2555 s**, with all **78** prior cache
users exact under the existing contract and exactly **three** original C users
accounted for. Each retains only the explicit empty-DNS and false/null OOM-flag
representations. All **81** users and **three** volumes pass the actual before/
after comparison; **75** mount arrays differ only in order, so raw snapshot
equality remains false. The read-only Linux PID1 artifact check returns **0 /
2.2947 s** for CLI/library/four ELF/package-cache/plan bytes and selected Cabal
bindings. Actual kernel limits are **50,000 / 100,000** CPU, **4 GiB** memory,
**zero** swap and **256** PIDs, with zero OOM events. The **28** guarded samples
remain within the five-second/one-MiB limits, minimum idle **56.34%**, memory
availability **87%** and zero swap. No node, compiler, test listing or training
starts. Verifier removal returns **0**, followed by explicit VM stop **0 /
2.9691 s** and verified **Stopped**. The current engineering certificate (`../.build/phase278-current4958-full55-d/artifact-identity-certificate.json`)
retains the original refusal. These physical and identity checks do not prove
coupled training fit or supply live launch admission; subsequent live stages
retain their own results below.
Fresh handoff composition catches one owner-directory literal still pointing at
the previous C attempt. Before any D bound inputs or workload acquisition, the
original owner source/refusal is preserved and exactly that global coordinate is
corrected; every owner function AST and all compiled/scientific artifacts stay
unchanged. The current prerequisite gate verifies the archived original bytes,
the exact one-literal change and all current runtime pins. **15** handoff controls
then pass, including actual missing-D-input refusals and rejection of rich or
incorrect freeze identities. Prepared D inputs return **0** and remain unadmitted.
The source-coordinate correction (`../.build/phase278-current4958-full55-d/source-correction-b-result.json`)
retains its limited scope; the real diagnostic is reused without relabelling or
rehashing. Fresh continuity returns **0 / 15.2848 s** for all **81** current users,
**three** volumes and exact stopped-node states, without repeating artifact
hashes. Current retained warmup returns **0 / 184.5378 s**, with three consecutive
Ready launch-reserve observations and both **52 / 52** aliases on both original
nodes. Its **83** guarded observations retain minimum idle **30.70%**, memory
availability **87%** and zero swap; the final three satisfy the separate **70%**
launch reserve. No training or DATA readback runs during warmup. An initial
binding refusal at **67.21%** idle retains its literal **1**. A bounded headroom
wait obtains three fresh launch-reserve observations, and final binding returns
**0** without relaxing either reserve. The actual no-owner guardian probe returns
**0 / 7.7969 s**, including final worker join. The original D full55 then passes
all four before-roles and is interrupted after **1,217.0325 s** at **25.04% CPU
idle / 1.1329 s**, below the unchanged **30%** reserve. Supervisor/owner/guardian
are **125 / -9 / 125**. Its scientific CLI outcome remains unobserved and the
four original after-roles remain `NotRun`. The **584** successful observations
exclude the failed interval; minimum observed memory availability is **86%**,
swap is zero, and the caller peaks at **4,289,843,200 bytes / 4 GiB**, with zero
memory-limit or OOM events. Partial process intervals show VM activity and
host Cabal processes, without complete attribution or a sole cause.
Owned VM retirement returns **0 / 14.2694 s**, with **4 CPUs / 16 GiB / Stopped**
rechecked and original supervisory PIDs absent. Independent local preservation
returns **0 / 6.4257 s**, proving all five domains exact, including **2,237** native
entries and **620** private roots. Both checkpoints, all **70** documents and
runtime **20** pins are exact before reconciliation. The D interrupted-run summary (`../.build/phase278-current4958-full55-d/attempt-summary.json`)
retains actual scopes. Halving caller CPU has not established uninterrupted fit;
investigate coexistence before another launch and reuse daemon75/cached60.
The subsequent stopped-VM diagnosis returns **0 / 28.3526 s** with **25** fresh
samples: minimum idle **35.25%**, median **81.00%**, minimum memory availability
**87%** and zero swap. Seven samples are below **70%** idle and six below **50%**.
Current sampled Cabal ancestry reaches an `agentctl` check; this establishes
present overlap, without assigning the original D failure a sole cause.
An extra preflight requires **60 seconds / 80% idle** with the VM stopped and no
recognized concurrent build/test process, before the unchanged complete live
admission. Its original **0 / 52 samples** measured genuine headroom but missed
macOS's capitalized `Python` executable and does not rule out the preexisting
check. That source/result stays literal. The intermediate preflight returns
**75** after eight samples on Cabal/GHC overlap. The corrected classifier passes
**24** operation cases, six malformed-metadata refusals and the spaced-path case;
its actual invocation returns **75 / 0.5878 s**, before any quiet sample or VM
startup, detecting the current `agentctl` coverage/pytest process. A current
snapshot also contains four GHC compiler processes. The foreign check's exact
PID/birth/executable identity is captured read-only for a subsequent wait; it is
not owned or stopped. Original D runtime20 pins remain exact.
The current investigation (`../.build/phase278-current4958-full55-d/host-only-cpu-diagnosis-a/investigation-summary-b.json`)
preserves all these scopes. A separate owned-container freeze/thaw primitive
passes **26** controls covering staged resume, changed identities/caps, foreign
membership and partial failures. Its prepared three-sentinel kernel probe uses
only **0.5 CPU / 64 MiB / no swap / 32 PIDs** per container and no volumes or
network, and rejects obsolete quiet-preflight sources. The physical kernel test,
retained-cluster recovery and any integration into scientific supervision remain
`NotRun`. This is a prospective resource strategy, not a new product gate or a
scientific pass. This preparation starts no VM or training, leaves foreign jobs
untouched, and preserves scientific deadlines and the **30%** running reserve.
The subsequent exact-process poll finds the original foreign process absent
(`ESRCH`), with both recorded parent processes also absent. Its exit code is
unknown. A fresh corrected extra quiet preflight returns **75** after **21**
samples, at minimum idle **77.06%**, memory availability **87%** and zero swap,
without recognized build overlap. Its extra **80%** long-run condition remains
unmet; that refusal is not relabelled. A separate, finite control-only admission
uses the existing **70% startup / 30% running** reserves for three disposable
sentinels, and cannot authorize a scientific run. Three complete prestart
observations pass at minimum idle **92.72%**, followed by explicit named-VM start
**0** and three boot-resource observations at minimum idle **80.59%**.
The prepared pulse reader is corrected before execution: inspected
[Moby filesystem-view code](https://github.com/moby/moby/blob/v28.5.1/daemon/containerfs_linux.go)
uses independent tmpfs views, so archive reads cannot be assumed to see the live
control counter. The bounded guest reader holds the owned proc directory open,
checks cgroup membership, reads only the numeric control fixture, and rechecks
PID identity. **15** boundary controls pass. Their original **1** is retained:
the first fixture converted a Boolean PID to integer1; the corrected fixture
preserves the supplied type, with the real validator unchanged.
The actual Linux kernel probe returns **0 / 17.2590 s**. All three **0.5-CPU /
64-MiB / no-swap / 32-PID** containers report `frozen=1`; their CPU counters and
live control pulses remain unchanged while frozen. Staged resume retains the
same PIDs and continuing progress. Initial/final kernel quotas are exact, OOM
counters are zero, and all owned containers are removed. Its **10** complete
guard observations retain minimum idle **79.16%**; the observer joins cleanly.
There are no active containers before explicit VM stop **0**, and **4 CPUs /
16 GiB / Stopped** is verified. Original retained nodes, DATA, training and
scientific transcripts are not acquired by this control. The scoped kernel summary (`../.build/phase278-current4958-full55-d/cpu-pause-controls-a/physical-summary.json`)
retains original receipts and limits. It supplies no retained-cluster or
scientific-supervision proof; the separate retained-cluster control below owns
that recovery evidence. All original CPU55 and current Apple55 obligations
remain open.
The first retained-cluster client control reuses the exact primitive, daemon75
and cached60 evidence, passes **47** new boundary checks, and runs at **0 /
324.3164 s**. Only the tiny client is paused; both original nodes stay live with
their PIDs/boots and the application context intact. At least **90 seconds** of
frozen execution are required, with zero sampled client CPU and unchanged pulse;
resume retains the client PID and advances its original counter. Original full12
DATA readbacks (**629,581,277 bytes**, eight Ready components, no new fixture)
match before/after, and all **84** cache users/three volumes remain exact under
the existing contract. Owned helpers are removed and explicit VM stop returns
**0**, with **Stopped** verified.
Its combined result nevertheless remains **1**: both genuine local frame
commands return **0**, but the strict local-after comparison rejects the agent's
progress update to the protected continuation checkpoint. Four complete domains
and **619 / 620** private roots match; the sole changed file differs in inode,
size, mtime and ctime. The prior checkpoint body was not separately retained, so
this is not an exact before/after content proof. The original combined result (`../.build/phase278-current4958-retained-freezer-a/combined-result.json`)
preserves the control0, wrapper1 and precise comparison scope. No failure is
relabeled. A successor retains the exact core implementation, captures both
status checkpoint bodies/metadata **before** its baseline, checks them during
warmup and live observations, and writes progress only in its own directory.
Its **eight** regression controls reject the real prior replacement and changed,
replaced, missing, symlinked, directory or hardlinked fixtures. The successor's
actual invocation returns **0 / 322.3571 s**, followed by explicit VM stop **0**
and local-after command/wrapper **0 / 5.6828 s**. All five local domains match
raw-exact, including **2,237** native entries and **620** private roots; both
protected status bodies and metadata remain exact until validation permits thaw.
Original full12 DATA readbacks and all **84** cache users/three volumes match.
Both nodes stay live with their original PIDs/boots. The tiny client remains
frozen for an observed lower bound of **100.0814 s**, with constant sampled CPU
usage, then resumes with the same PID and advancing pulse before removal.
The **56** published complete cycles stay within the existing limits: maximum
**3.7936 s / 221,630 selected bytes**, with minimum saved main-loop CPU idle
**68.79%**. This minimum does not reconstruct transient warmup samples.
The validated combined result (`../.build/phase278-current4958-retained-freezer-b/validated-result.json`)
retains the original A failure and literal tool exits. The named VM is verified
**Stopped / 4 CPUs / 16 GiB**. The fresh E supervisor integrates client-only
prospective pause below **60%** idle, while retaining the original **30%** abort
reserve, followed by three fresh complete **70%** recovery samples. Its **34**
pressure/identity, **11** integration and **three** elapsed-deadline controls
pass. Original payload/owner code is exact after attempt-name/coordinate
normalization, and the entire policy remains byte-exact. Frozen checkpoints,
same-PID ownership, per-cycle tool deadlines, constant paused CPU counters and
bounded acknowledged telemetry remain mandatory. The stage-alias fixture
failure and original replay-refusal diagnostic remain retained. The
controller preparation (`../.build/phase278-current4958-full55-e/controller-preparation.json`)
admits only a finite fixed-pulse live control under the actual **0.5-CPU / 4-GiB /
no-swap / 256-PID** caps, with unmodified real host measurements and an explicit
manual pause trigger. The actual E invocation stops during retained-node warmup
at **1 / 34.3953 s**, with a **29.38%** CPU-idle interval below the unchanged
**30%** reserve. The fixed-pulse caller and every scientific role remain
`NotRun`; only the two original nodes are active at retirement. Explicit VM stop
returns **0**, and local-after command/wrapper **0 / 5.6607 s** proves all five
domains raw-exact, including native2237/private620. The
literal combined failure (`../.build/phase278-current4958-full55-e/combined-result.json`)
retains control1, preservation0 and the original missing-observation scope.
The original warmup projection saves six host summaries, so it cannot identify
the failed interval's consuming processes. Twelve fresh stopped-VM observations
subsequently retain minimum idle **88.08%**, memory availability **87%** and zero
swap; these later intervals do not establish the earlier spike's cause.
The fresh F preparation (`../.build/phase278-current4958-retained-controller-f/controller-preparation.json`)
reuses the exact controller/probe and all48 controls, and passes **five** new
capture controls. It retains the full bounded selected host/process observation
before applying the unchanged warmup reserve check. Actual F control, independent
E guardian and full55 qualification remain `NotRun` at preparation. F's actual
invocation then reaches retained Ready and returns **1 / 194.9169 s** during the
manual fixed-client pause. All selected tool commands, including `pause`, return
**0**; the frozen-kernel decoder rejects a dotted counter name. The saved running
owner's `cpu.stat` contains `core_sched.force_idle_usec 0`; the unchanged old table
reproduces that refusal. The fixed caller is removed and only the original nodes
remain active. Explicit VM stop returns **0**, and local-after command/wrapper
**0 / 5.4962 s** proves all five domains raw-exact before thaw. The
combined result (`../.build/phase278-current4958-retained-controller-f/combined-result.json`)
preserves control1 and preservation0. All **79** full warmup host observations
remain available; their measurements do not reconstruct E's earlier failed
interval. A fresh H control corrects only the counter-key regular expression,
retaining nonnegative numeric values, duplicate rejection and every required
quota/OOM/freezer/constant-CPU invariant. Its **12** actual-schema regression
controls and the original **34 + 11 + three** operator controls pass. The
fresh preparation (`../.build/phase278-current4958-retained-controller-h/controller-preparation.json`)
retains both original failures and admits only another finite fixed-pulse
control. H live operation, independent scientific guardian and full55 qualification
remain `NotRun` at preparation. H's actual corrected finite control returns
**0 / 203.6366 s**. Its fixed caller pauses and resumes with PID **19099**;
the pulse advances **26 → 59** after resume. Four kernel reads include three
complete paused observations with CPU usage fixed at **60,432 μs**. The two
original nodes stay live with their PIDs/boots unchanged. All **22** published
complete cycles satisfy the original bounds, with maximum **1.7164 s / 226,919
selected bytes**. Main-loop saved minimum idle is **72.83%**; the separate **72**
full warmup frames retain minimum **51.62%**, above the unchanged30-percent floor.
The manual transition trigger uses unmodified real host measurements; this
finite pulse supplies no full4-GiB working-set or scientific qualification claim.
All **84** cache users/three volumes match under the existing complete-mapping
contract. Raw before/after cache equality remains **false**: **79** mount arrays
serialize in a different order, with complete mappings and every other selected
field exact. The caller is removed, only the original nodes remain active, and
explicit VM stop returns **0**. Local-after command/wrapper **0 / 5.3468 s** proves
all five domains raw-exact, including native2237/private620, before validated
status thaw. The combined H result (`../.build/phase278-current4958-retained-controller-h/combined-result.json`)
retains the original E/F failures and literal operator exits.
The fresh G scientific supervisor source passes **28** source/coordinate checks
and **14** prerequisite/handoff controls, reusing actual H0 and the original
daemon75/cached60 evidence. The operator preparation (`../.build/phase278-current4958-full55-g/operator-preparation.json`)
keeps every fresh artifact/readiness/binding/guardian requirement unmet until
its actual evidence exists. Current G artifact certification, readiness,
independent guardian and full55 qualification remain `NotRun`; launch admission
is false at that preparation checkpoint. Fresh stopped-host admission then
passes three samples with minimum idle **87.18%**; the named VM starts through
a separate explicit operator step. G read-only artifact/kernel/cache84
certification returns **0 / 38.7871 s**, verifies the original CLI/library/four
test executables and plan without compiler/Cabal/test-listing/training, removes
its verifier and leaves both original nodes stopped. All84 cache users/three
volumes match under the existing comparison contract; raw cache equality remains
false. Retained warmup returns **0 / 169.7387 s**, three Ready launch-reserve
samples and both **52 / 52** aliases on both nodes. Its six additional driver
controls require fresh exact node/active-roster verification before error-path
whole-VM retirement; uncertain or foreign ownership refuses that retirement.
The current certificate (`../.build/phase278-current4958-full55-g/artifact-identity-certificate.json`)
and actual readiness (`../.build/phase278-current4958-full55-g/warm-start-a/result.json`)
retain these operational scopes. At this prelaunch checkpoint, final binding,
independent guardian and scientific full55 remain `NotRun`. During the protected
qualifying interval, actual handles and live state stay only in the
G operator record (`../.build/phase278-current4958-full55-g/operator-live.json`);
frozen checkpoint/document values retain their captured prelaunch scope.
No changed scientific acceptance criterion or completed scientific result is admitted.
G final binding returns **0**, and the actual no-owner guardian probe returns
**0 / 8.2492 s**, four samples, original ACK/completion protocol and terminal
telemetry fsync. A separate bounded pre-owner local baseline passes **0 /
5.6712 s**; its initial wrapper1 for a missing import is retained and supplies no
original before-role result. The actual full55 exec then returns **125 /
514.0204 s**, with owner/guardian **1 / 125**. All four original before-roles
pass, but the whole55 guest wrapper returns1 with incomplete stream capture.
The stream receipt reports `ConnectionResetError`, writer exit1, unobserved CLI
exit before retirement and command-group termination during cleanup. The
scientific CLI outcome remains unknown; all four original after-roles are
`NotRun`. No convergence cause or prefix admission is inferred.
The real controller completes one pause/resume: the recorded pause-associated
span is **6.2624 s**, including command time, while the unchanged stream writer
uses a five-second wall-clock receive wait. The original code/receipt supports
an interaction hypothesis; a finite Linux reproduction is still required.
The caller records peak **3,215,360,000 bytes** under its exact4-GiB quota, with
zero memory-limit/OOM events. The **243** accepted guard samples retain minimum
CPU idle **49.61%**. A secondary observation expires its shared five-second
metadata deadline; that failed sample's selected CPU idle is **60.80%**, memory
availability **87%**, swap0. Guardian retirement returns **0 / 14.1128 s**, with
the VM verified **Stopped / 4 CPUs / 16 GiB** and original supervisory PIDs absent.
Independent local preservation returns **0 / 5.7861 s**, all five domains
raw-exact, including native2237/private620 and frozen checkpoints/docs/runtime
before thaw. It supplies none of the missing guest/DATA closings. The
sealed G summary (`../.build/phase278-current4958-full55-g/attempt-summary.json`)
retains all literal exits, original failure, scope and missing authority.
No scientific qualification, missing guest/DATA closing pass or phase closure is claimed.

The first finite Linux stream fixture I returns **1 / 15.2018 s**. It reproduces
the connection reset with deliberate generated text and no training; the writer's
exact exception is not recorded. Cleanup observes writer exit **-15**, so the
fixture's assertion requiring exit1 fails. The operator's unpause post-inspection
also refuses the already-exited fixture. Retain both literal failures. The owned
fixture is removed, original cluster nodes stay stopped, explicit VM stop returns0,
and all five local preservation domains remain raw-exact (native2237/private620).
The I result (`../.build/phase278-current4958-stream-pause-controls-i/combined-result.json`)
and safe status thaw establish those scopes only. Fresh fixture J adds writer
exception logging and an explicit fixture-exit release; original IPC waits and
scientific deadlines remain unchanged. Its actual control returns **0 /
15.9806 s**, with a measured **8.4707-s** pause and direct writer receipt
`StreamUnsafe: owned stream deadline expired`. This establishes the whole-container
pause/stream-deadline mechanism in the generated-text fixture; the original G
writer did not record its exact exception. J peaks at **38,400,000 bytes**, with
zero OOM events, at least **89.04%** host CPU idle, **87%** memory availability
and zero swap. The fixture is removed and original cluster nodes remain stopped.
Explicit VM stop and strict local preservation pass, including native2237/private620.
The J combined result (`../.build/phase278-current4958-stream-pause-controls-j/combined-result.json`)
and status thaw retain the actual diagnostic/preservation scope. Qualification-
supervisor integration of numerical-process suspension remains open, and the
full scientific attempt remains unqualified.
Control K places a waiting pre-exec launcher into an
owned child cgroup by passing only that group's `cgroup.procs` descriptor, then
the launcher writes zero to migrate itself before exec. Subsequent forks inherit
the group; the capture owner and writer stay in the original caller group. The
real Linux control covers two numerical-only freezes, constant numerical
CPU/progress with live capture heartbeat, separate process groups, a late fork,
three identity refusals and literal child/writer/fsync cleanup. The existing
half-CPU/4-GiB/no-swap caller quotas and original IPC/scientific deadlines remain
unchanged. Its actual invocation returns **0 / 73.8761 s**. Numerical holds last
**13.0711 / 13.5910 s**, with **5 / 3** numerical processes across separate process
groups; their CPU counters, process births/ticks and generated progress remain
constant while the capture heartbeat advances. A late fork inherits the child
group. All three changed init-birth/child-inode/writer-birth operations refuse
without a freeze mutation. The original capture source returns literal command0,
writer0 and completed fsync/owned-group retirement. All **36** complete selected
kernel cycles stay below **1.8534 s**, with minimum host idle **79.33%**, memory
availability **87%** and swap0. The numerical group, socket directory and fixture
are removed. Explicit VM stop and independent strict preservation pass across all
five domains, including native2237/private620. No numerical memory peak was
exported; the unchanged4-GiB limit supplies no peak measurement. The
K combined result (`../.build/phase278-current4958-numerical-freezer-controls-k/combined-result.json`)
and safe status thaw retain those scopes. Real Ready-node/supervisor integration
and scientific admission remain open.
L's offline ownership preparation identifies G's three original stopped cache
callers against its cache84 baseline and defines a current expected87-user/three-
volume check. It permits only the two explicit Docker default-value transitions;
all other configuration fields and complete mount mappings must remain exact.
Its original wrapper outcomes remain0/0/1 and the scientific CLI outcome remains
unknown. This preparation supplies no current Docker observation or compiled-
artifact recertification. M's current cache checks below still require a separate
compiled-artifact certificate before scientific admission.
L now wires the numerical boundary into a fresh supervisor candidate: the caller
launches through the waiting gate, the observer retains its original root-cgroup
checks and adds numerical membership, and the native controller freezes only the
child group. A token-bound completion/retirement handshake keeps PID1 alive until
the empty group is removed. Strict telemetry accepts the new numerical fields.
All **15** critical host refusal controls pass, and source inspection retains the
original scientific policy, exact capture/IPC source and coordinate-only guardian
protocol. Its finite real-cluster control exercises
the actual controller/observer/gate/retirement and telemetry writer with generated
descendants, original full12 DATA readback and exact cache87/three-volume checks.
The control's telemetry writer uses stricter **180 CPU seconds / 64 MiB disk**
limits, preserving the production **4,096-byte** line and shared **5-second**
observation bounds. It admits no training, compiled-artifact recertification,
independent guardian pass, full4-GiB fit claim or scientific qualification.
The actual L integration returns **1 / 197.0945 s**. Cache87/three volumes,
retained Ready warmup and the original full12 DATA-before operation pass. The
controller records one numerical pause/resume, **17** frozen reads and a
**10.2995-s** pause-associated span; native telemetry acknowledges **18** samples.
The control then asserts its manual-trigger70 condition at a fresh **67.86%**
idle sample instead of deferring the requested pause. Memory availability is87%,
swap0 and the original runtime30 reserve remains satisfied. Preserve literal1:
the complete fixture/retirement handshake, DATA-after, cache-after and native
telemetry fsync terminal remain absent. The fixture/socket are removed, explicit
VM stop and all five strict local preservation domains pass (native2237/private620).
The L combined refusal (`../.build/phase278-current4958-retained-numerical-controller-l/combined-result.json`)
and safe thaw retain these boundaries. Fresh M changes only the control driver
to defer a manual trigger below70, clear a pending trigger after either pause
path and refuse if its finite generated workload ends before the requested
pause. The controller, telemetry, IPC, scientific policy and resource limits
remain unchanged in M's prepared sources.
M's original invocation returns **0 / 271.4024 s**. Its two numerical-only holds
last **10.0127 / 10.7677 s**, with **17** distinct complete frozen observations,
unchanged numerical CPU/births/ticks/progress and advancing capture heartbeat.
Each resume follows three fresh actual Ready-node observations at **≥70%** idle.
The late fork remains in the numerical group; command/writer return0, capture
fsync completes, and the token-bound empty-group retirement handshake passes.
Native telemetry completes **73** acknowledged samples / **207,548 bytes**, with
literal writer0 and completed fsync. All complete control cycles remain below **1.8240 s**;
minimum main/warm idle is **65.05 / 64.26%**, memory availability87% and swap0.
The generated caller's observed peak is **74,596,352 bytes**, not a scientific
working-set measurement. Original full12 DATA before/after are equal, with no
reseed. All87 cache users/three volumes satisfy complete field/mount contracts;
raw inequality is solely83 mount-array order changes. The fixture/socket and
numerical group are removed. Explicit VM stop and strict local preservation
pass across all five domains, including native2237/private620. The initial
operator closure validator refuses a stopped-summary entry without a live-frame
receipt; the corrected validator uses distinct acquired frames and preserves
that refusal. No test invocation is rerun. The
M combined result (`../.build/phase278-current4958-retained-numerical-controller-m/combined-result.json`)
and safe status thaw retain these operational scopes. Raw controller counter36
counts invariant rechecks; the curated distinct-acquisition count is17. Current
compiled-artifact certification, binding/readiness and an actual independent
guardian probe remain prerequisites before any fresh scientific launch.
Fresh N binds its preparation to actual M integration0 and current87 evidence.
Its eight operational runtime sources remain exact after receipt coordinates;
the16 original scientific support/policy files remain byte-exact. Reuse checks
and preparation pass without hardware or training. After explicit named-VM start,
the original guest artifact-certification core returns **0 / 38.7455 s**, with
all87 inactive cache users/three volumes exact before/after and source617/image09
unchanged. The CLI/library/four executable/package/plan checks pass with the cache
read-only, no compiler/Cabal/test listing/training and minimum host idle **83.84%**.
The N artifact certificate (`../.build/phase278-current4958-full55-n/artifact-identity-certificate.json`)
and derived continuity come from that same actual invocation. An initial warm
wrapper omits its required mode and returns2 before node startup; retain that
refusal. The corrected supported `run` invocation is warming original nodes;
readiness, binding, actual guardian and scientific acquisition remain `NotRun`
at this checkpoint. Progress is recorded in the
N live operator record (`../.build/phase278-current4958-full55-n/operator-live.json`).
N readiness subsequently returns **0 / 169.1072 s**, with original nodes Ready,
three fresh launch-reserve samples and both52/52 image aliases on both nodes.
Binding returns0. Its independent guardian probe returns **0 / 8.0106 s**, with
four actual samples, completed writer fsync and no owner/training acquisition.
The metadata-only preowner baseline passes (native2237/private620). Protected
roots,70 documents and39 runtime sources remain frozen through the attempt.
The original qualification then returns **125 / 18.8104 s**, owner1/guardian125.
Environment preflight returns1 at `unexpected full55 self-container role/name`:
the owner assigns its fresh `-n` name but the inherited guest regex requires
`-g`. This rejects before Docker self-inspection, authority/Cabal operations or
training; the scientific CLI,55 training rows and other original roles remain
`NotRun`. Guardian retirement returns **0 / 14.1340 s** and the VM is Stopped.
Independent local preservation returns **0 / 5.8901 s** against the actual
preowner baseline, all five domains raw-exact. It supplies no missing original
guest/DATA closing operation. The
N sealed refusal (`../.build/phase278-current4958-full55-n/attempt-summary.json`)
and safe checkpoint thaw retain those literal scopes.
Fresh O replaces the fixed suffix with the exact expected caller name carried
in read-only prepared metadata, preserving role/prefix and inspected-label
checks. Its **20** parent/guest coupling controls exercise the actual parent
create-plan construction and guest name function across all four guest roles;
older names, wrong roles, missing metadata and foreign inspected names refuse.
No Docker command executes in these controls. The eight actual M numerical
runtime sources and16 original scientific support files remain exact. Reuse
and preparation pass without hardware or training. O additionally defines exact
accounting for N's one stopped preflight caller (literal wrapper1), making the
current expected cache88/three volumes. Only its two explicit Docker default
transitions may differ from creation; current verification and scientific
acquisition remain `NotRun`.

Full CPU55/Apple55, real Metal, typed admissions, remaining standing/FILE/replay/
journal/documentation/code-quality gates and this phase remain open. NVIDIA
Phase `279` follows this phase and belongs to the human.

### Retained operator and resource history

Historical snapshot before the complete successor: source **495822c9… / 617**
had no successful nine-role daemon validation. The interrupted attempt passes all four before-body
roles, including original-DATA readback, then the unchanged host CPU guard stops
it at **29.66% idle / 1.0179 s**, below the **30%** running reserve.
Supervisor/owner/guardian outcomes are **125 / 1 / 125** after **10,001.1621 s**.
The suite/CLI result remains unobserved and all four closing roles are `NotRun`.
There are **7,282** successful guarded observations before that failure; their
minimum idle is **46.03%**, excluding the failed interval. At failure, host memory
availability is **86%**, swap is zero, and the half-CPU caller peaks at
**2,275,299,328 bytes / 3 GiB**, with zero limit/OOM events.

The new diagnostic retains measured per-process CPU intervals for **576** matched
processes and records **325** unavailable PID pairs. VM/Chrome interval activity
and macOS security/installation-service process averages are partial evidence;
no exhaustive attribution or sole culprit is established. Explicit VM retirement
returns **0 / 18.8568 s**, with **4 CPUs / 16 GiB / Stopped** rechecked and all
three owned supervisor processes gone. Independent post-abort local preservation
returns **0 / 8.1078 s** across all five protected areas; frozen checkpoints and
all **70** bound documents are verified exact before any reconciliation. This
local proof does not replace the missing guest/DATA closing operations.

The separate supplementary process-counter implementation passes **24** host/
operator checks. Its successor passes **103** source/operator cases, including
**15** composition checks: both saved CPU-stop tick intervals still refuse at
**30%**, both supplementary reads charge the existing **1-MiB** allowance, and
native Mach acquisition, heartbeat/lease and guardian code remain unchanged.
Fresh stopped-cache preservation returns **0 / 9.5550 s**, preserving **67**
existing users plus exactly **3** users from the interrupted invocation, across
**3** volumes. The interrupted wrapper's observed **137 / OOM false** remains
distinct from an unobserved CLI result. Explicit cache VM stop and static input
validation return **0**.

A separate **95.69%-idle / 86%-memory / zero-swap** admission precedes explicit
warm VM start **0 / 16.2342 s**. Same-node readiness returns **0 / 171.0747 s**,
with both **52 / 52** image aliases retained. All **147** warm host samples
contain the supplementary diagnostic; minimum idle is **55.69%**, memory **86%**,
swap zero and maximum host cycle **1.2422 s**. Three complete host/Docker/
Kubernetes/two-node guards return **0 / 3.5722 s**, with a **1.2329-s** maximum
cycle and **211,740** maximum selected metadata bytes, including both charged
supplementary reads. Their CPU idle is **83.99% / 83.21% / 81.28%**, with **86%**
memory availability and zero swap. All guard source pins are sealed exact.
The named VM is explicitly running within **4 CPUs / 16 GiB** for the checked
successor. Final binding and every original nine-role before/body/after
obligation remain required. These idle admission proofs are no new test body,
complete55, qualification or phase pass; resource limits remain unchanged.

The actual attempt summary (`../.build/phase278-current4958-full-daemon-i/attempt-summary.json`)
retains literal outcomes and diagnostic scope. That failed invocation is not
restarted or adopted. The separately checked successor retains the same CPU
reserve and hard limits. Current compiled artifacts, complete controls, focused
convergence, all **110** unchanged training contracts and **20** reviewed criterion
files remain reusable. Full CPU55/Apple55, real Metal, typed admissions, final
standing/FILE/replay/journal/documentation/code-quality gates and this phase remain
open. NVIDIA Phase `279` follows this phase and belongs to the human.

The prior unfiltered daemon command's **75 / 75 / CLI 0** remains scoped: its
wrapper rejects **64** authenticated proof records against an incomplete **61**
expectation. Exactly **3** omitted `image-proof-helper-before-start` records
explain that operator error; original counts and all **18** node-content records
match. Its wrapper/owner/supervisor **1 / 1 / 125** and four `NotRun` closings
remain literal. Corrected inventory/safe-closing **22**, protocol **14**,
completion **26** and resource-boundary **10** checks pass. Complete current
before/body/after validation, CPU55/Apple55 and remaining admission, standing and
quality gates remain required. No failed receipt is adopted as a pass.

The retained repair history begins with a live-role review that found an
uncapped image-capability helper in the real GenericRL tests. The patch reserves
one sibling inside the
existing client slot, creates it with **0.5 CPU / 512 MiB / no swap / 64 PIDs**,
and verifies actual immutable image, ownership, command, isolation and caps
before start. Its fixed name per caller prevents concurrent sibling creation.
The caller uses **0.5 CPU / 3 GiB** through the existing final bounded override.
Source **225a927a… / 617** changes three Haskell test files; **614** files remain
exact, including numerical library/CLI source. Container formatting/HLint passes,
and four selected components compile **0 / 228.2474 s** at **1 CPU / 6 GiB /
no swap**, with one compiler job, a **3-GiB** heap and zero limit/OOM events.
Library/CLI bytes and file metadata remain exact; no large unit entry is built.
The compiled physical-proof family passes **13 / 13** at **0 / 2.8588 s**;
actual guest export confirms both ordered 55-row vectors/all **110** contracts
unchanged at **0 / 8.4860 s**. These scoped checks do not replace standing gates.
The actual helper resource primitive passes **0 / 13.6408 s**, verifies caller
and helper limits before start, observes normal completion and removes its
exact helper. It uses the retained656 image solely for resource/isolation
evidence; it supplies no current225 image/producer or live training proof.
Two independent exact225 reviewers accept the helper fix and all four finite
criterion scopes with their original scientific restrictions. Typed planning,
materialization, create-only publication and capture of **20** deliberate DATA
files return **0**, retaining prior files and exact literal ignore exceptions.
Current225 canonical image/code-quality/frontend build returns **0 / 253.9237 s**.
Baked **617** source/**1,206** public/**20** current criterion files, unchanged
CLI/library binaries and docs check pass; image **63961359…** is adopted while
retaining the verified656 image. Complete current CPU negatives pass
**2,711 / 2,711** (**0 / 821.1071 s**) and real CPU backends **43 / 43**
(**0 / 24.9765 s**) at **1 CPU / 3 GiB / no swap**, without recompilation or
CLI/library/test-artifact changes. Negatives reach **3 GiB**, with **1,708** max
events and **zero OOM/oom-kill/group-kill**; backends remain below the cap.
Only those two actual Passed canonical records change; other three/all prior
literals remain exact. Current live, Metal and scientific gates remain open.
Two independent read-only follow-ups confirm that only source/image constants
change in the calibrated child owner; its ten-case algorithm calibration is
reused. Fresh production observer cadence and live admission remain required.
Current225 cached bootstrap and original-data readback return **0** at
**489.7608 s / 6.0659 s**, reusing the prebuilt image. The first quiet observer
attempt stays **1** at a combined node-metadata equality check; its comparison
sides were not retained, so the exact cause is not reconstructed. Its reviewed
successor compares complete mount mappings independent of list order, passes
that seal, then stops at the application readiness/image predicate. Both
refusals explicitly stop the VM; neither starts a caller or numerical Job.
Fresh bounded diagnostics show correct current **6dfaa37d…** images but engine/
coordinator startup restarts. Guest-only log keyword counts support a Pulsar
startup-dependency explanation; all platform Pods subsequently become ready
without app/source/config changes. The ready snapshot remains a diagnostic,
not a reconstructed pass for either refusal.
The same reviewed observer then passes **4 / 4** complete quiet cycles at
**0 / 5.6794 s**, with a **1.2230-s** maximum and **2.9534-s** worst adjacent
complete-observation age including **0.25 s** polling margin under the unchanged
**5-s** lease. First idle **83.55%** passes the **70%** initial reserve; later
minimum **69.86%** passes the **30%** runtime reserve, with **88%** memory
availability and **zero swap**. All **36** selected local tools exit **0** and
join naturally. Exact node boot/FD domains, full mount mappings/caps, app/Node
UIDs, current images and coordinator budget/config coordinate remain stable;
node OOM/kill/group-kill counters remain **0** at this fresh warm-boot cutoff.
Raw mount serialization order actually changes while complete mappings remain
exact; this observation does not reconstruct the missing first-failure sides.
Two independent reviewers reconcile the actual quiet result. This validates no
running-caller branch, helper/Job lifecycle, numerical peak/time margin, full
stanza or scientific qualification. The named VM/original nodes are explicitly
managed; no caller or training has run.

Last validated source **656efe8f… / 617** repairs numerical-budget
transport through both local Helm charts and all three role ConfigMaps.
Container style/HLint, library/CLI and selected component compilation, **68 / 68**
scoped resource tests, **45** actual Helm-to-typed config loads and **3** original
omission rejection controls pass. All **110** training contracts and **38**
registered outputs/schema remain exact. Two independent reviewers accept four
prospective finite criterion scopes; typed DATA publication/capture passes.
Canonical image/code-quality/frontend build returns **0 / 323.6003 s**; baked
**1,186** public inputs/source **617**/current criterion **20**, exact CLI/library
and docs checks pass, then image **0c6dca2f…** is adopted. Current CPU negatives
pass **2,710 / 2,710** at **0 / 831.0794 s** and real CPU backends **43 / 43**
at **0 / 24.8754 s**, without recompilation or limit/OOM events. Only those two
canonical records change; other three/all prior literals remain exact.

The current source now completes bounded bootstrap **0 / 407.9830 s** and
unchanged original-data readback **0 / 5.7766 s**: **8 Ready / 12 original
objects / 629,581,277 bytes**, plus original fixtures with no reseed. Engine,
Coordinator and Webapp use the current image. The actual coordinator budget is
**250m / 1-GiB requests; 1-CPU / 1536-MiB limits**. A read-only census records
**32** Pods, **3** completed Jobs and no active numerical workload. Actual
parent cgroup domains prove each **1.5-CPU / 5-GiB / no-swap** node budget.
Both parents reach their caps during startup, with **2,209 / 7,763** max events
and **zero OOM/oom-kill/group-kill** events. The worker's later snapshot is
**4,374,867,968 bytes** total, including **2,227,728,384** anonymous and
**2,023,448,576** file-cache bytes; subtraction alone does not admit numerical
training. Runtime host idle remains at least **34.77%**, memory availability
**89%**, swap **0**. Real numerical/platform/node/client fit remains open.

The earlier656 prelaunch attempt is literally `NotRun`: initial **55.17%** CPU
idle fails the unchanged **70%** starting reserve, then the supervisor stops
the VM. Explicit restart and a bounded **34.1828-s** wait record the startup
CPU burst and three consecutive qualifying samples before successful bootstrap.
No reserve, scientific allocation or deadline is weakened. The copied startup
helper's role-label refusal remains a separate prelaunch receipt. The explicit
node stop returns **0**; actual nodes are stopped/OOMfalse. Its redundant
cleanup-hook NameError is retained and separately reconciled against the
already-reaped exit0 stop client and empty active inventory, without repeating
shutdown. Source **617** and native **2,237** remain exact after these operations.
The final working-tree container docs check returns **0**. Explicit named VM
shutdown returns **0**, with **4 CPUs / 16 GiB / Stopped** verified.
No training has run; full daemon, real Metal, CPU/Apple55 qualification,
resource/process admission and final phase gates remain open.

The isolated process-owner calibration passed natural child exits **0 / 2 / 125**,
then returned **125** when its resource-observer freshness expired during the
natural-137 case. That fourth case is incomplete; **6** later cases are `NotRun`.
The guardian killed the exact active fixture, verified all owned fixtures terminal
and stopped the VM; observed CPU idle was **92.89%**, memory availability **89%**
and swap **0**. A complete observation took **2.7072 s**, leaving insufficient
margin for consecutive cycles under the unchanged **5-s start-based freshness**.
The combined freshness assertion does not establish which lease expired.
Read-only profiling of the direct CPU-counter observer passes six full cycles
at **1.219–1.295 s**. Two independent reviewers accept the corrected exact
successor plan; an earlier plan-label mismatch is caught before creation and its
acceptance withdrawn. The fresh run passes **6** cases, including natural137,
escaped-session and adopted-zombie, then returns **125** before child-OOM starts;
the final **3** cases are `NotRun`. Three actual observation cycles take
**1.154–1.297 s**, with CPU idle at least **83.80%**, memory availability **90%**
and swap **0**. The failed metadata probe follows an asynchronous container start
without a Running-state gate. This strongly supports a startup race; the exact
initial API error was not retained. Main retirement verifies all fixtures
terminal or never started and stops the VM; the guardian's concurrent shutdown
inventory failure remains separate. Source **617** and native **2,237** metadata
remain exact afterward. The next exact correction has two independent reviews
and passes all **10 / 10** fresh cases at **0 / 10.2914 s**. It verifies actual
Running identity before each probe within the same **10-s** readiness deadline;
later probe errors remain fatal. Guardian **0** records **7** fresh samples,
minimum CPU idle **80.50%**, maximum complete cycle **1.2283 s**, last memory
availability **89%** and swap **0**, then joins its post-DONE observer. The OOM
toy records one actual child kill while PID1 survives; no training is involved.
Post original-node/volume/source/native checks return **0** and explicit normal
VM stop returns **0 / 2.6296 s**, with **4-CPU / 16-GiB / Stopped** verified.
Actual isolated calibration review (`../.build/cpu55-role-owner-calibration-current656-e/calibration-e-review.json`)
links exact primary results; earlier failures are retained without pooling.
Its ten cases retain
**0.25 CPU / 256 MiB / no swap / 32 PIDs**, one at a time, with both original
nodes stopped and no original-data/cache/socket/network mounts. Earlier reviews
and isolated checks grant no numerical, production or full55 admission.

Current recovery review (`../.build/phase278-resource-helm-live-fit-b/live-recovery-review.json`)
retains exact primary references and scope. Source490's bootstrap1/readbackNotRun
and Source J's failed daemon/original fourNotRun closings are not reconstructed.

The retained **490d5fa4… / 617** engineering cutoff follows. Two user-authorized independent criterion reviews found a
daemon test API migration defect; the successor corrects that call and eight
remaining test callers. Container formatting/HLint, actual daemon/integration
component compilation and all **3 / 3** affected synthetic tests pass. The
compilation returns **0 / 171.9743 s** under **1 CPU / 6 GiB / no swap** with
zero limit/OOM events; library/CLI bytes remain exact. The predecessor's
library/CLI build and **34 / 34** scoped regressions remain at their recorded
scope. Fresh actual export confirms all **110** training contracts unchanged.
The registered **38** generated outputs plus BootConfig schema are byte-equal.
Both independent reviewers accept all four exact-source prospective criterion
scopes. Typed plan/materialization and canonical FILE capture pass for the
new **20** deliberate criterion files; all prior records remain retained.
Numerical algorithms and recipes are unchanged.
The canonical compile/code-quality/frontend stages pass. Their first export is
interrupted by an unclassified observer assertion; its failed receipt is retained.
A **28.0833-s** continuation reuses all three cached stages and exports image
**d9d672cc…** without repeating compilation. Read-only proof checks all **1,166**
public inputs, source **617**, current criterion **20** and exact CLI/library bytes;
`jitml docs check` returns **0**, then the image is adopted. Current CPU control
components compile **0 / 146.6818 s** at **1 CPU / 6 GiB / no swap**, with zero
limit/OOM events. Current supported CPU negative controls pass **2,710 / 2,710**
(actual CLI **0**; the original post-checker **1** used a retained-record path,
then a separate reconciliation returns **0** without a test retry). Real CPU
backends pass **43 / 43** at **0 / 24.6268 s**. Only these two canonical records
are updated; the other three and all five prior literals are preserved. These
jobs retain at least **68.93%** host idle, normal memory pressure and zero swap.
No current daemon, Metal, full55 scientific or phase pass is claimed, and no new
qualification training has run.

Retained Source J **19d1739f… / 617** has passing container
code-quality/image checks, CPU negative controls **2,710 / 2,710**, and real
CPU backends **43 / 43**. Supported cached-image recovery returns **0**, with
all **8** components Ready and all **12** original objects and sentinel
fixtures preserved at that recovery cutoff. That Source J daemon command fails
**2 / 75** tests: both dispatched RL pods are **OOMKilled / 137** under the
inherited **512-MiB** helper default. Its closing safety assertion fails and
all four after-operations remain `NotRun`. Separate recovery and original
full12/fixture readback now pass; all **2,237** native entries retain their
metadata. At that retained engineering cutoff the same original nodes and named VM
were explicitly stopped, with no owned workload left running.
Numerical Job resource fit and focused real RL validation remain open
before another complete run. Current daemon validation, Apple Metal validation,
complete CPU/Apple 55-row qualification and final documentation/quality gates
remain open. This phase closes on the Apple Silicon Mac plus its Docker CPU
lane; NVIDIA validation belongs to Phase `279` after this phase closes.

Saved guest-decoded findings are retained in
the local failure review (`../.build/phase278-daemon-failure-diagnosis-b/findings.json`).
No failed gate is promoted and no training is repeated by this diagnosis.

## Historical Sourcef138 State

The following checkpoint retains its original source and execution cutoff;
Current Continuation and Remaining Work define the current state.

🔄 **Active** — **FAILED_CPU55_RUNTIME_STOPPED** (2026-10-30 UTC). One product-only
PPO/mountain-car **150→300-iteration** trial is approved with original indices
**0..4**/seeds **42..46**, served **0**, fixed recipes/evaluation/bars and further
convergence investigation if it fails. Source **f1381784… / 606** (**3** changed/
**603** same8af) retains the exact approved production patch **5d33151e…**.
Native build/**86 / 10 / 1 / 30** gates/Apple8149 adoption/helper/caller pass.
Actual public110 confirms **108** unchanged objects/all110 report digests exact;
all **11** C2 policy/reference FILE pins are independently exact. Two distinct
reviewers approve four prospective scopes; final assembly/materialization/production
capture/append-only retention return `0`: **60 files / 8,189,443 bytes**, profiles
**15 / 6 / 15 / 16**, exact12Git/60Docker append. Observed Sourcef138 native
backup **2,237 = 2,223 + saved14** is accepted by Root+peer. Canonical generation
returns `0` once, `Contracts.purs` **8703e1a2…**/three PPO metadata rows/37same.
CFA/wrapper nonpasses, Source8af scientific failure and failed full-unit remain literal.
Canonical V2 Docker build returns `0` (**2,578.934067375 s**), with check-code
and frontend build passing. The Compose plugin is verified; actual image inspect
returns `0`, selecting **773e5c10…**. V1's Phase-State-token build failure stays literal.
Bounded image FILE proof `0` (**35f622…**) is independently accepted **f2e0eb6b…**.
Stopped staging/old-Linux retention pass; independent **02a6…** accepts **2,590 entries /
3,920,052,786 bytes**/original504b. V4 history check `0` preserves original27370/old-CLI map.
All **7** supported Linux preparation operations return `0`, including all **10** ELF
**BUILDS** (**1,431.422127916 s**) and both whole Root/image CLI checks; actual Root CLI
is **234,007,416 / fd86f0ea…**. **No test was executed by this preparation.**
Linux helper/caller compilation and public110/selected60 whole-native parity return `0`,
independently accepted **87af25f2…**. Finite PRE_RECOVERY Scope/34,906-row first-frame mapping
is accepted **c6418248…**; actual first capture/reference check return `0`.
CPU negatives **2,706 / 2,706** and backends **43 / 43** return `0`; corrected v3
inspections and same-Scope post-controls preservation return `0`/all34,906 rows.
Reviewed two-record adoption returns `0`; other three/all prior-five literals remain
exact, including Failed full-unit. Current Scope/first34,944-row capture/reference check
and all34,908 full-row assertions pass with independent acceptance. Recovery FILE/
seven-file allocation/read-only transport parity return `0`; before-frame passes
(**139.199399291 s / de0bc586…**) and packet review **217c1539…** is accepted.
Genuine recovery is accepted **21d6c392…**: supported UP returns `0`
(**1,415.455668083 s**), restoring selected `p1-1755076146212073` / epoch `0`.
Actual **8 Ready**, readyz `200` and all **12** original objects/fixtures pass.
Raw comparison `1` retains only the supported owned image alias move **931a→773e**;
all eight owned checks and unrelated containers/volumes pass. Current guard `0`
preserves **34,944** rows; no rebaseline. The unfiltered daemon target passes
**64 / 64** (**7,704.399605708 s**); all nine roles/four after-operations return `0`.
Safe-reader70 proof-integrity checks/corrected v3 inspection/same-Scope replay pass.
Comparison records19 protected checks/owned preservation true; broad raw external `false`
and its failed marker stay literal. Independent semantic/owned-preservation reviews are
accepted; one-path daemon adoption returns `0` with only current daemon **951526ba…**
changed and the other four/prior-five literals exact, including Failed full-unit.
`POST_DAEMON_ADOPTION` capture/check return `0`: **36,192** rows, all **34,944** predecessors
mapped exactly and new daemon verified. The fresh post-adoption observer/extension
capture/check return `0`, peer **d647…** accepted: current Scope **20c7…** /
checker **72a7…** / baseline **253c…**, **36,500** rows. Criterion423 old/71 append rows
are physically accepted. CPU55 six-copy DATA allocation, independent input binding review
(**47** keys / **1,364** pins / **676** roots) and strict **1,438-FILE** preflight pass.
All336 original history roots/13,040 recorded rows are closed; v7 raw `1`/two-fixture
addendum `0` stay literal. FILE preparation returns `0`; distinct history **aa0ee…** /
packet **386daf54…** reviews are accepted. All four before-operations return `0`.
The one wholeCPU55 exits **1 / 57,832.582448375 s**: all **60 / 60** assertions share
one **cifar10-vit** workflow timeout at supervised row **9 / 11**, before PPO300.
All four closing labels/receipts are absent. Runtime is stopped at the user's request;
Colima automatic startup is disabled. Named `jitml` VM setup (**4 CPU / 16 GiB**) and
actual job limits (**2 CPU / 6 GiB / zero swap**) pass operational checks; it is stopped.
Sourcef138 is independently reverified unchanged across **606** inputs. No full cluster
or qualifying aggregate resumed. Bounded one-/16-update diagnostics and later host FILE
continuity pass within their stated scopes. No complete preservation/normal DOWN/new snapshot/native
restoration pass is claimed; container docs QA remains deferred.
The truncated-SHA inspector auxiliary `1` is retained; full fd86 CLI is unchanged,
with no test retry. Recovery is no new normal, fault, scientific or qualification pass.
Original v2 APFS nonpass stays literal; no test retry. Nativef1382223+saved14
remains the restoration target; shared cache/DB/config deliberately transitionedLinux.
Local preflight-order/store-metadata-probe `1` stay literal preparation nonpasses.
Source606/current60/policies/Purs stay unchanged; current5 adds only the accepted
daemon replacement after the two control replacements. WholeCPU55 is **Failed**;
no PPO result, complete-matrix qualification/admission or phase pass is claimed. Generation comparisons
and criterion doc pins retain recorded cutoffs; later prose does not revise criterion DATA.
The retained California **100-epoch / 700,000-example / 5,500-update** approval
(`26e92ac4…`) and its original data/seeds/model/optimizer/`reg-ord1`/report/serving
requirements remain fixed. Retained public Source `8af7549a…` /
**606 inputs** (**603** unchanged from9b90) passes native build `0`, CLI
**213,139,152 / 5e9d886f…**, unit **86 / 86**, browser **1 / 1** and real Metal
**30 / 30**. Helper/caller compilation and public **110**-contract export pass:
only two California PlanIds change; **108** objects and report digests stay fixed.
Literal Apple backend **705-byte / a40a6736…** adoption preserves four records.
Four Source8af criterion scopes and production FILE capture pass: **60 files /
8,018,122 bytes**, profiles **15 / 6 / 15 / 16**. Root-delegated Terminal principal
and Plan peer independently assess the Root-authored drafts; Root's assessment
is supplemental. Append-only retention preserves historical DATA/canonical5.
Canonical image attempt1 returns **1 / 5,558.483324875 s** after compile/link:
`check-code` finds only stale registered `Contracts.purs` rows. Supported native
`docs generate` returns `0`, updating only three California budgets/PlanIds;
**37** other registered outputs match the preview. Generated `Contracts.purs`
(**118,945 bytes / 77da4453…**) is corrected outside Source606. Build2 returns
**0 / 3,207.332503791 s**, including quality/frontend checks; actual image `.Id`
**931a54cb…** passes FILE proof `0` (`590744da…`): source606/current60/literal5
and whole baked/installed Linux CLI **234,074,528 / 504b29ae…** match. The proof
container was never started and was removed. Build1 stays failed. Serialized
Linux stage/retention/architecture-only import/configure/Root build return `0`;
all **10** stanza **BUILDS** return `0`, with whole Root/image CLI coherence.
Native **2,223 + saved14** and old-five metadata remain protected. Shared
cache/DB/config transition to Linux for CPU work; native8f restoration and
independent **2,237**-entry/config-ABSENT verification are now complete.
Linux helper/caller compiles and whole public110/capture parity now pass. Real
CPU negatives **2,706 / 2,706** and backends **43 / 43** pass on Source8af/CLI504b;
exact two-record adoption preserves the other three, including failed full-unit
and historical Source9b daemon records. Genuine Source8af recovery UP,
restoration, original full12/fixture readback and closing frame return `0`;
the V5 check preserves all **24,894** rows. Raw comparison remains **1**, solely
the expected own demo image tag/digest movement; all eight owned checks and
global container/volume checks are true. Independent review `a8f5ec7c…`
accepts the genuine recovery scope, retaining raw `1` and no new normal pass.
The unfiltered Source8af CPU daemon returns `0`, actual **64 / 64** with
**70** proof-emission integrity checks. All nine operation roles and **19**
scoped protected checks pass; owned/global Docker equality holds. The broader
raw preservation nonpass remains literal for five shared Cabal cache metadata
differences; build/PV changes remain separately observed.
Root accepts semantic `12652cd0…` and preservation `d6ed…` reviews; exact
single-path adoption returns `0`, installing Source8af daemon **671/3b6e9670…**
with the other four full-metadata exact, including failed full-unit. Fresh
allfive capture/check and post-adoption six-copy Ready/full12/CK8C/frame
observer extension pass; that predecessor guard closes **26,421** rows.
The single approved Source8af California100 whole-CPU55 trial returns **1 /
49,071.541401708 s**, completed **2026-10-28 02:06:40 UTC**. All **60** Tasty
cases fail through one shared PPO/mountain-car `NativeServingLearningRefusal`:
the full-five return median and served original index-0 final metric each miss
the unchanged quality floor. The acquisition reaches row **13**; prior **12**
returned calls establish no independent partial qualification, and later **42**
are unreached. No complete new CPU candidate, qualification, journal or admission
publishes. All four before/four after operations return `0`; independent review
accepts owned preservation of **25** protected/**8** runtime checks, **1,527**
immutables, Source606/currentfive/native2,223+saved14/history/full12. Frozen raw
**false** stays literal solely for five Linux Cabal cache metadata rows. Supported
DOWN, frozen Root/Linux readback of new full four-PV generation
`p1-1755076146212073` / `72595239…`, and actual all-eight Stopped/claim readback
return `0`, with Root and independent snapshot/Stopped acceptance. New guard
capture/check return `0` across **27,370** rows/**404** roots/**389** pins, protecting
the full new generation and all **3** failed attempts. Native8f restoration returns
**0 / 4.069188083 s**, with **2,237** entries/saved14/Linux-shared15/development98/
config **ABSENT**; independent current-filesystem verification accepts these sets
and both full CLI identities. The same Source8af guard returns `0` after restoration.
The retained scientific refusal remains a failure. The user now approves one
PPO/mountain-car **300-iteration** trial and further investigation if it still fails.
Successor Source/build/contract/criterion/gate preparation is open, with no new
scientific result, CPU admission or Apple55 pass. Four evidence guards, final
quality and Phase278 closure remain open.
Retained Source `9b90cf0f…` / **606 inputs** passed CPU engineering gates,
daemon **64 / 64**, native build, Metal **30 / 30** and helper/public readbacks,
but CPU55 failed California, joint **0 / 5**, without a candidate or whole
qualification/admission. Source605 and all Source9b90 failures remain literal.
Seen-held-out adaptivity/no guarantee binds this single developmental trial;
there is no automatic next search. Phase279 stays unexecuted; the user handles
NVIDIA after278 finishes.

## Current Continuation

[Phase State](#phase-state) records current **495822c9… / 617** engineering gates,
P's incomplete CPU55 qualification, safe VM retirement and independent local
preservation. CPU/Apple qualification and admission remain open. The following initial resource-implementation
checkpoint retains its original **47750c62…** scope and stopped-VM cutoff; it
is not the current image or runtime state.

The numerical Job repair carries a separate Dhall budget through BootConfig,
the coordinator and all four generated numerical Job kinds. The Mac profile
proposes **250-mCPU / 1-GiB requests** and **1-CPU / 1.5-GiB limits**, inside
the unchanged parent node/VM caps; live fit is not yet established. Invalid,
inverted and nonserial budgets are rejected. Scoped container formatting and
HLint pass over the twelve changed Haskell files, followed by the added
BootConfig transport test's separate style check. The candidate library/CLI
build uses a private read-only-parent cache fork under **1 CPU / 6 GiB / no
swap**, a **3-GiB heap** and disk-backed scratch. It does not build the large
unit entry module or run training. Candidate **47750c62… / 617** builds its library/CLI at **0 / 21.2994 s**.
The exact two exported regression groups pass **34 / 34**, compiling only
`Main` and `ClusterResourceBudget`; no large unit entry module is built.
Build peak is **2,583,048,192 bytes**; regression peak is **1,463,222,272 bytes**.
Both have zero memory-limit/OOM events and host swap `0`. The original
**2,237** native metadata entries still match after development. Earlier
argument-migration compile failures remain literal in the local receipts.
Development evidence (`../.build/phase278-numerical-job-resource-fix-a/development-review.json`)
binds the candidate, exact compiled library/CLI and actual test results.
Canonical generation/image, fresh standing gates and live validation remain open.
The final explicit VM stop returns `0`; both original nodes stay stopped.

Separate post-failure recovery returns **0 / 373.6981 s**; unchanged original
DATA/fixture readback returns **0 / 5.7546 s**, with **8 Ready / 12 objects /
629,581,277 bytes**. Minimum host idle is **41.95%**, memory-pressure
availability **89%**, and swap **0**. Native **2,237**, source617,
criterion20 and canonical-five metadata/hash checks pass at the pre-repair
cutoff. Strict local comparison remains **1** solely for Root's recorded
continuation-checkpoint edit; separate exact reconciliation returns **0**,
retaining that literal and the **1,770** operation-owned additions. Saved
post-CLI guest compiler frames also compare exactly. These observations do not
replace the missing original nine-role closings or establish private byte
identity. After all Jobs were observed terminal, the same two nodes were
explicitly stopped for development, with no OOM flags. The retained node
volumes and cached image remain in place; no cluster-down snapshot is claimed.

Retained Source J **19d1739f… / 617** retains the validated packed qualification
implementation and scoped **25 / 25** qualification tests plus **3 / 3** phase
guards. Fresh current-library helper compilation and contract export pass
**0 / 13.3635 s** under **1 CPU / 3 GiB / no swap**, compiling only the helper
entry module. Both complete **55**-row contract vectors match the prior export;
this establishes contract invariance, not a new scientific result. Two fresh,
independent reviews accept the four CPU/Apple supervised/native scopes for
prospective finite observed-learning checks, retaining historical-floor and
published-benchmark limitations. The concrete packet preserves both reviewers'
exact files and a mechanical binding record per scope. Typed planning,
workspace materialization and real-Root production FILE capture all return
**0**, with payload durations **1.6537 / 2.0258 / 1.4392 s**. The create-only
publication contains **20 files / 1,136,422 bytes**; all nonselectors are verified
before selectors. Source checks remain exact across all **617** files. Each
operation uses **1 CPU / 3 GiB / no swap**; peak is at most **367,116,288 bytes**,
with zero memory-limit/OOM events. Exact retention exceptions cover the selected
files, and the explicit post-batch VM stop returns **0**. The subsequent verified
Source J image is adopted as recorded below; standing engineering and
qualification checks remain open.
The detailed records below
retain their original source and execution scopes; [Remaining Work](#remaining-work)
owns current engineering, runtime, full55 memory admission and qualification gaps.

The current canonical-configuration plan command returns **0 / 2.3474 s**.
Both unchanged executable and warning-clean `all` dry runs select only the
library and CLI; neither compiles the large unit-test entry module. The original
wrapper remains **1 / 8.4047 s** because its later image check compares a manifest
ID with the configuration ID written to the iid file. A separate local metadata
verification returns **0 / 0.0781 s**, joining both recorded identifiers without
repeating either dry run. The plan image retains the historical H-c executable
and is not adopted. Strict builder supervision records minimum host idle
**81.8%**, memory-pressure availability **96%**, zero swap and more than **88 GiB**
of guest Docker free space. The final explicit VM stop returns **0**. Host input
and ignore-policy freezes are distinguished from an observed full filtered
context; actual Docker `COPY` applies the policy.

The warm-derived Source J candidate builds at **0 / 502.1711 s** using the
verified H-c toolchain image. The unchanged canonical final RUN, including
`jitml check-code`, passes in **475.2 s**; the frontend build/bundle and Compose
plugin stages pass in **1.5 s / 0.3 s**. Across **196** host observations,
minimum CPU idle is **57.64%**, memory-pressure availability **93%**, and swap
`0`. The baked-image postcheck passes **0 / 0.8584 s** under **1 CPU / 512 MiB /
no swap**, at **153,280,512 bytes** peak with zero memory-limit/OOM events.
All **617** source files, **392** Markdown/ignore files, the exact **20** current
criterion files, **117** static web/build inputs and two recorded Cabal
configuration outputs match. The frontend bundle and Compose plugin pass.
Installed and image-plan CLI bytes are identical at **237,973,704 / 342aa335…**;
the actual library **279,076,146 / 06a7a0bc…**, package cache and plan metadata
also equal the validated private Source J artifacts. This observed equality
supports cache reuse without a helper or library rebuild. Criterion coverage
preserves the prior four typed FILE identities; it is not a fresh typed capture.
Independent build and postcheck reviews accept these exact scopes. Local
canonical alias adoption returns **0**, selecting manifest **aef2b49c…** for
`jitml:local` and retaining the historical H-c base alias. The explicit final VM
stop returns **0**; the retained nodes remain stopped with `restart=no`.
Unfiltered standing tests, current-stack recovery/readback, full55 memory
admission and CPU/Apple scientific qualification remain open.

The current Source J four-component prebuild returns **0 / 247.4348 s**.
Its corrected dry run selects only negative-controls, backends,
daemon-lifecycle and integration; the actual build reuses the library and CLI
and never compiles the large unit entry module. No test suite executes during
this preparation. Under **1 CPU / 6 GiB / no swap** with a **3-GiB GHC heap**,
the container reaches its memory ceiling and records **281** limit events,
with **0** OOM/kill events. Disk-backed compiler scratch peaks at
**330,476,528 bytes** and is removed. Across **97** host observations, minimum
CPU idle is **74.83%**, memory-pressure availability **96%**, and swap **0**.
The separate cached-driver invocation passes exactly the original **3 / 3**
phase guards at **0 / 2.8735 s**, using **1 CPU / 3 GiB / no swap** and a
**1-GiB heap**; peak is **539,009,024 bytes**, with zero memory-limit/OOM events.
Both operations preserve all **617** source inputs, their recorded **70**
phase documents and library/CLI authority. The guard invocation also preserves
the four newly compiled test artifacts. Independent
review accepts compilation and scoped guard validation separately. These
checks establish neither an unfiltered standing pass nor full55 memory fit.

The supported current-source CPU negative-control command passes **2,710 /
2,710**, CLI **0 / 862.1209 s**. Its separate postcheck remains **1** because
the Cabal status log contains `PASS`, while the Tasty count is in actual CLI
stdout. Independent reconciliation joins both fresh records, source/library/CLI
and unchanged compiled artifacts without repeating the suite. The real CPU
backend lane passes **43 / 43**, CLI **0 / 20.6165 s**, with supervisor **0**.
Both jobs use **1 CPU / 3 GiB / no swap**. The negative container reaches its
ceiling with **1,626** limit events and **0** OOM/kill events; backend peak is
**2,802,167,808 bytes**, with all memory events zero. Host idle remains at least
**60.6%**, memory-pressure availability at least **96%**, and swap **0**.
Exact literal adoption updates only the two CPU validation records; the other
three, including failed full-unit, retain their full metadata. Daemon, current
Metal and scientific qualification remain open.

Current Source J cached-image recovery passes all four serial operations:
mapped tools, the same two retained nodes, supported bootstrap, and unchanged
V3 original-data readback. Bootstrap returns **0 / 396.4314 s**, executing
**120** live phased steps; readback returns **0 / 5.6665 s**, verifying all
**8 Ready** components, **12 original objects / 629,581,277 bytes**, and the
original sentinel/message/zero-ACK expectations. No new fixture or rebaseline
is introduced. The named VM remains **4 CPU / 16 GiB**; each retained node
remains **1.5 CPU / 5 GiB / no swap / restart=no**. Across this recovery,
minimum host idle is **46.21%**, memory-pressure availability **86%**, and
swap **0**. This proves current recovery and original-data survival; a new
normal DOWN/snapshot/native restoration, daemon and scientific qualification
retain their separate obligations.

The `a6bf31d3…` canonical image build returns **1 / 2,646.563 seconds** after
successful compilation/linking: its full Fourmolu gate requires a second layout
pass on three new retention tests. The original inplace formatter return `0`
was not a conformance check. Full original streams remain local; no final image
or code-quality pass follows from that failed build.

The canonical container formatter applies exactly those three layouts, then its
full `--mode check src app test` returns **0 / 29.830 seconds**. An exact inverse
text comparison reconstructs the original **33,089-byte** test file and its
recorded hash from the new **33,113-byte** file. The supported native build
returns **0 / 3.019 seconds**; selected-package helper compilation and actual
public export return **0**, binding Source
`79bbe30b71b533bc79ccb91da23f9c9abe0d0bab44b2bb7c62e49386983e0312`
to both byte-identical complete 55-row contract vectors. The signed CLI remains
**213,100,240** bytes, SHA-256
`a80cc79c0c8af0eaa1b96b5d58c342a2830150212cb96c2dbd8f828a373b7c3c`.
Full container HLint returns **0 / 260.881 seconds**, with zero hints. Fresh
native unit controls pass **61 / 61** (body **0.68 s**), the typed
browser-plan case passes **1 / 1**, and the full Apple backend lane passes
**30 / 30** (body **137.44 s**, outer **150.428 s**); its exact record is adopted
after independent transcript review. Root and a distinct peer assess all four
prospective criterion scopes. Final assembly embeds the exact draft and both
actual judgments; create-only installation and production FILE capture return
`0`, selecting **60** files with unchanged **15 / 6 / 15 / 16** artifact profiles.
The canonical `docker compose build jitml` returns **0 / 2,849.294172291 seconds**,
including `jitml check-code` and the PureScript build/bundle. Actual immutable
image adoption returns **0 / 10.513787208 seconds** for
`sha256:01076bcea6f8d1dbf779fa1f2260a77fc85a269de916a4110999fafeab35a908`.
It compares every raw byte and path of all **604** source inputs and the closed
**60-file / 8,208,100-byte** selected criterion set. The installed and baked
Linux CLIs are whole-file equal: **234,048,288** bytes, SHA-256
`b9829fe55d08efd3209ff4bcd98724adb3c1322b676ab57c2390d1b49ae78542`.
The actual FILE proof (`../.build/phase278-current/image-adoption-proof-format-fixed-point/proof.json`)
and original build/adoption streams remain under ignored `.build/`.
The supported Linux root CLI build returns **0 / 30.705054375 seconds**; its
strict whole-file comparison to the installed image CLI returns
**0 / 2.214865584 seconds**. All **10** test stanzas prebuild with actual
**0 / 1,326.332651916 seconds**; the strict CLI recheck returns
**0 / 3.298940333 seconds**, preserving the same **234,048,288-byte** executable.
Focused CPU unit controls pass **61 / 61** (body **0.23 s**, outer
**0 / 31.373566125 seconds**), and the CPU typed browser-plan case passes
**1 / 1** (body **0.00 s**, outer **0 / 4.551419708 seconds**).
Unfiltered CPU negatives pass **2,703 / 2,703** (body **837.19 s**, outer
**0 / 847.109236709 seconds**), and CPU backends pass **43 / 43** (body
**22.94 s**, outer **0 / 31.023472625 seconds**). Their literal current-source
[negative](attestations/validation/jitml-negative-controls.linux-cpu.json) and
[backend](attestations/validation/jitml-backends.linux-cpu.json) validation
records are adopted after independent review. Supported initial CPU bootstrap
returns **0 / 1,087.871248666 seconds** with **116** rollout steps. Actual
publication has all **8** components ready, `live-readiness`, `linux-cpu` and edge
**9091**; the public `/healthz` and `/readyz` checks both return **200**.
All **12** supported uploads return `0` (outer **0 / 10.580058500 seconds**).
The actual before frame passes independent review. `datasets-before` and the
explicit `readback-before` each verify all **12** full routed GETs, totaling
**629,581,277** bytes, with exact SHA/count and whole bucket inventory. Fresh
fixture creation and before-down readback pass for the **140-byte** sentinel
with its original opaque ETag and **138-byte** original unacknowledged Pulsar
message; actual no-ACK readback retains backlog **1** and observed WS close
**1000**. Normal public down is interrupted by one verified owned-CLI SIGINT and
returns **255 / 821.887856167 seconds**. Helper7's finite scratch-manifest output
is complete, but Docker continued to report Running and its attach waited after
the actual helper PID was absent. The same-boot dockerd journal and independently
reviewed Moby **29.2.1** guard establish exit-event rejection: the helper's actual
exit-code-0 event precedes Docker's recorded StartedAt by **25,804,240 ns**.
The underlying timestamp-order trigger remains unproved. The
[upstream fix](https://github.com/moby/moby/pull/52156) replaces timestamp-based
duplicate-exit handling with a live task-status check. Full original helper logs
remain retained. Actual post-cancellation
checks verify all **18** original UID/replica owners, original **2** Kind CIDs and
mounts, and all **4** complete PV manifests. The old claim is released, no selector
is published and the partial archive remains unaccepted. Supported public Ready
recovery returns **0 / 494.124398625 seconds** under a separate lease. Original
dataset/sentinel/message readback returns **0 / 6.055035417 seconds**, retaining
all twelve objects, exact whole bucket inventory, sentinel bytes/ETag and original
unacknowledged message. The after frame returns **0 / 5.295482875 seconds**;
strict preservation comparison remains **Failed / 1 / 0.088863625 seconds**.
Source/reviews/CLI/image/native inputs and prior immutable history stay exact.
Its only differences are the removed foreign container and retained owned failed
scratch volume; the comparison remains literal and supplies no whole-preservation
pass. A separately labelled preparatory public down returns
**0 / 120.699666667 seconds**. Full selected-snapshot readback returns
**0 / 3.267872625 seconds**: publication was stopped, both original owned nodes
were absent, and the exact selected generation binds their original CIDs and four
registered PV roots. Both complete manifests and **630,743,040** archive bytes
pass full hash/count checks. This is preparatory downtime; it repairs neither the
earlier `255` nor the failed preservation comparison, and supplies no complete
normal-cycle or restoration pass. The two-package Docker **29.6.1** upgrade
approved on **2026-10-24** is applied and verified, with containerd **2.2.1**
retained and the original three package holds restored and verified. The shared
restart interrupted the unrelated validation, which returned container exit
**143**; no foreign preservation pass is claimed. Source `79bbe30b…` supported
CPU recovery returns **0 / 1,392.662223959 seconds** with **115** bootstrap steps.
Actual eight-component Ready, fresh-node pre-service restoration manifests and
all original-data readbacks pass: the restored reader returns
**0 / 5.015624791 seconds**, and the twelve-object/sentinel/message readback
returns **0 / 8.776431833 seconds**. These results establish the preparatory
snapshot's recovery scope, not a fresh complete normal-cycle pass. A subsequent
supported source-transition down returns **0** and leaves the cluster stopped
with data retained during the permission correction.

Source review finds that Bootstrap in Source `79bbe30b…` unconditionally runs
`chmod 0777` on existing restored non-Postgres PV leaves. A valid **02751** leaf can become **02777** and
its extended ACL mask can change; directory SGID remains under GNU chmod, and
snapshot admission imposes no **0777** precondition. Current actual leaves are
**02777** with no xattrs, so no current metadata loss is claimed. The repair is
implemented. Its old-producer counterexample returns **1 / 107.187546833 seconds**
after **29** successful commands and retains the actual **02751 → 02777** mode
and ACL-mask changes. The final repaired producer passes **5 / 5** real Linux
projection regressions (body **40.06 s**, outer **102.865703709 s**) without GHC
warnings; the focused rollout renderer passes **1 / 1**. Final four-file HLint
and test-module formatter checks return **0** within their changed-file scopes.
The original failed formatter path and initial HLint **1** remain literal. These
focused results do not close the successor source. Native cache/configuration
restoration returns **0 / 3.308912667 seconds**, independently verifying all
**2,233** original native entries and **14** saved-backup entries before Mac
Cabal. The supported native build then returns **0 / 65.754826750 seconds**; its
signed **213,111,568-byte** CLI has SHA-256 `3ca65053…`. This is build scope only.
The retained Source605 selected-package helper compilation and public export
return **0**, identifying Source `576d37311199cb3be896b8511c0e049ea5dc784533976f6c9c386f22a5c28ee1`
with **605 inputs**. All **110** ordered CPU/Apple contract objects are exactly
unchanged from Source `79bbe30b…`; this establishes no qualifying outcome.
Fresh scoped native controls pass **61 / 61** (outer **183.625845041 s**), the
typed browser-plan case passes **1 / 1** (outer **20.234619584 s**), and the full
Metal backend lane passes **30 / 30** (body **66.58 s**, outer **78.045131125 s**).
The fresh post-gate native backup returns **0 / 3.322971375 s**, verifying
**2,233** entries and the copied cache/package DB against the actual native frame.
Root and a distinct peer independently assess all four exact prospective
criterion drafts, with their implementation roles disclosed. Final assembly
embeds both literal assessments; the actual linked helper plan, create-only
materialization and production FILE capture return **0** and match all four
identities. The closed **60-file** set totals **8,246,082 bytes** with unchanged
**15 / 6 / 15 / 16** artifact profiles. Ignore-policy closure preserves prior
selections, unrelated exclusions and the literal failed CPU unit record. No
qualification follows from these prospective records. The first image attempt
is deliberately interrupted (**130 / 2,203.756000583 s**) after a plan preflight
finds an overlong closure summary; its image quality gate is **NotRun**. The
summary is shortened, deterministic scans and container docs preflight pass, and
the corrected canonical build returns **0 / 2,373.101499083 s**, including
`jitml check-code` and the frontend build. Independent image adoption returns
**0 / 3.797230916 s** for immutable `4c413561…`, verifying all **605** raw source
files, the closed selected **60-file** set and whole installed/baked CLI equality
(**233,995,936 bytes**, SHA-256 `4244706c…`). All **1,064** declared frozen inputs
and the exact native state remain unchanged through that build and proof.
Verified staging and retention preserve the whole old Linux development tree
(**2,598 entries / 3,913,538,107 bytes**) and prior Linux shared state before
import. All **1,910** imported baked-platform entries match full bytes/metadata,
with native state still exact before supported configuration. The supported
Linux root CLI build returns **0 / 33.027962875 s**, then strict whole root/image
CLI comparison returns **0 / 2.498819500 s**. All **10** declared test-stanza
prebuilds return **0 / 1,253.131505792 s**; the second whole-CLI check returns
**0 / 3.355998042 s**. Independent review verifies the complete supported Linux
transition and preservation. Fresh CPU focused unit controls return `0` with
**61 / 61** cases, and the typed browser-plan case returns `0` with **1 / 1**.
Unfiltered CPU negatives return `0` with **2,703 / 2,703**, and CPU backends return
`0` with **43 / 43**. Independent review verifies all four actual CPU scopes;
the literal negative/backend records are adopted with their prior Source `79bbe30b…`
records retained. These results supply no full unit/integration, runtime or
qualification pass. The earlier Linux `29aa0357…` and native `53586ab6…` caller
compiles remain preserved with their Source `79bbe30b…` pin; neither can admit the
current source. The corrected private Source `576d3731…` Linux caller subsequently
compiles with all six preparation/preservation steps passing; it remains uninvoked.
The corrected native caller still waits for terminal CPU work and native restoration. The fresh recovery-only context and its own before-frame pass.
Supported Source `576d3731…` recovery returns `0` with **115** rollout steps and
**8** Ready components. The frozen restored reader, complete original twelve-object
and sentinel/message readback, and closing frame each return `0`. Independent
scoped assessment verifies all **233** protected inputs and prior immutable
history. The demo-image alias/digest change remains literal; unrelated Docker
containers and volumes stay exact. This is no complete normal-cycle pass.
Supported fresh normal initialization returns `0`, allocating its new intent,
configuration and generated command plan. Its own baseline, all twelve full GETs,
one fresh fixture seed and original fixture readback return `0`. The generated
public down returns `0`; selected-snapshot validation returns `0` and binds both
actual pre-down nodes, four registered PV roots and both complete archives.
Generated public up returns `0` with **115** steps and all eight components Ready.
Checked restoration, original-data/fixture readbacks, the closing frame and strict
preservation return `0`; all **11** preservation checks are true. Independent
assessment accepts complete normal closure. A1's actual public CLI returns `2`
with the exact wrong-target conflict and no signal or new lease journal/events;
A1's final claim is absent and its preservation and original Ready/controller
facts hold. A brief lifecycle claim may precede target refusal. Independent source-bound
assessment accepts that public refusal. The guardian's literal `1`/result `false`
from an immediate-exit observer race remains retained; no live PID/executable
readback is claimed. B's public CLI returns `2` at exclusive generation mkdirat
with the exact read-only-filesystem refusal, no signal or OOM, and all **18**
original controller UID/full-spec/replica facts compensated. Its guardian returns
`1` at the subsequent bounded coordinator rollout timeout, before its final
frame/result. A separate read-only completion returns `0`: all **18** fresh
UID/full-spec/replica vectors and rollouts pass, exact STOPPING full twelve-object
and original-fixture checks pass, and all **11** preservation checks are true with
only the owned B client excluded. The original guardian `1`/absent result and first
completion reader `1` from a duplicate exclusive filename remain literal.
Supported public Ready reuse returns `0` with **113** steps and eight Ready
components; full original-data/fixture readbacks and the recovery frame return
`0`. Actual nodes, selected snapshot, source, criteria, image, CLI and protected
inputs stay exact, with the claim released. No further down or fixture seed is
used. The original C case misses its required partial-quiescence window: all **18** zero patches
complete before the actual user interrupt during pod wait, with no interrupted
zero patch or later positive owner. The public process returns `255`; its guardian
returns `1` at a subsequent bounded rollout timeout and leaves no result. One
owned interrupt, full compensation, unchanged selector and released claim do not
satisfy C for that case. Separate safety-only readback returns `0` with `partial_C_pass: false`:
all **18** compensated controllers and rollouts, exact STOPPING original-data and
fixture checks, and all **11** preservation checks pass. Supported public Ready
reuse returns `0` with **113** steps and eight Ready components; fresh original-data/
fixture readbacks and the recovery frame return `0`. Actual nodes, selected
snapshot, released claim and all protected source/review/image/CLI/native inputs
stay exact. The materially corrected C-only observer and its new STOPPING adapter
complete technical review, read-only host/client compatibility checks and **16**
local AST fixture cases. An earlier client diagnostic `1` remains literal. The
single fresh new-version attempt now returns `0` with the strict witness:
Deployment `tensorboard`'s positive-to-zero patch is actually interrupted after
**10** completed zero patches and before **7** later positive owners are entered.
All **18** owners compensate and their final rollouts pass; three earlier bounded
rollout `1` observations remain literal. Exact external/snapshot/Kind preservation
holds with STOPPING publication and no Ready claim. The new STOPPING reader
returns `0` for full original twelve-object and normal-fixture readbacks.
Independent assessment accepts the strict C witness, compensation/preservation,
STOPPING full-data scope and subsequent genuine Ready recovery. Supported public
reuse, fresh full original-data/fixture readbacks and the recovery frame return
`0`, with all eight components Ready and exact protected inputs, original nodes,
selected snapshot and released claim. The original timing miss/guardian `1` stays
literal. The isolated snapshot component attempt returns `0`; independent retained
review accepts the complete POSIX archive/restore roundtrip, exact nonempty
no-overwrite refusal and one-byte-tamper SHA refusal, with unchanged targets,
original data, all **258** protected inputs and unrelated Docker resources.
Its **18** helpers and **4** scratch volumes remain retained. These controls grant
no model qualification or lane-admission authority. The prepared **81-input**
Source `79bbe30b…` normal initialization remains unexecuted; no fresh normal cycle
or qualifying training may use it. The full unfiltered CPU daemon invocation returns
`0` with **64 / 64** actual cases in **7,326.983851 seconds**. The bounded reader
returns `0` for current Source **605**, whole CLI `4244706c…` and byte/SHA integrity
of **70** proof emissions. Independent semantic assessment `770e0c7e…` is accepted
with its explicit opaque-binary limits; the reader alone supplies no such authority.
Closing full twelve-object and original normal-fixture Ready readback, runtime
frame and local-after collection each return `0`. The literal **671-byte** daemon
validation record `a9d95…` is adopted after review; its adoption record remains
local. The original failed full-unit record is unchanged.

The original strict comparison **1**/whole-Docker `false` remains literal. Its only
protected mismatch is removal of foreign container
`5c9a90c19dae7ba310ffac7f45583b3e2b4a3d3c9fb9943ff8fd0904908f299e`,
name `repertoire-v42-one-r2-quality`, image `95ebfb01…`, with read/write bind to
`/Users/matthewnowak/repertoire`. The user confirms: “Yes, it finished normally”.
The retained Docker journal records `/tasks/delete` at **22:47:18Z**; the events
query is empty. Neither is a reconstructed machine exit. Specific preservation/
noninterference assessment `b7381068…` accepts the exact before-minus-only-this-CID
join to the complete after frame: all **25** remaining containers, **10** volumes,
images, original Kind nodes and every other protected source/**110** contracts/
**60** reviews/whole CLI/native/input/configuration/history/snapshot/publication
fact remain exact. It also accepts the actual five cache-file changes and owned
build/PV-fixture output/cleanup evidence within its explicit limitations. This
resolves that finite concern without rewriting raw comparison `1`, declaring the
whole Docker inventory unchanged or granting a general foreign exclusion.

Corrected private Source576d Linux caller compilation and all six preparation/
preservation steps return `0`; its independently checked binary is **201,304,696**
bytes, SHA `3d875f4f…` (actual compile assessment `89246a7d…`). No caller invocation,
registration or admission has occurred. Original `f78c0656…` source, Linux
`29aa0357…` and native `53586ab6…` binaries retain their stale Source79 pin and
remain preserved. New native Source605 caller compilation waits for ALL CPU work
to finish and actual `2d4166f3…` native restoration/full-frame verification.
The exact complete Source605 CPU **55** acquisition
`cpu55-acquisition-576d-20261025` returns **1 / 44,129,779,593,167 ns**
(**44,129.779593167 seconds**, approximately **12 h 15 m 29.78 s**). Actual Tasty
reports **60 / 60 failed**, body **44,119.74 s**, because one shared California
resource-acquisition fails; these are not sixty independent training failures.
The fresh California child returns **2 / 5.306163989 s** after all five original
runs complete **10 epochs / 70,000 examples each**. Their validation MSEs are
**0.21983531702038692**, **0.21842933339517948**, **0.22260216881183653**,
**0.21664357927715044**, and **0.21317923187985036**. Strict held-out best-constant
predicate `9cb7…` refuses qualification. Native RL, arena and tuning remain NotRun.
No CPU candidate or whole qualifications directory is published. The complete
**373-entry** parent `jitml-product-scenario--1198c911270458eb` remains retained;
the actual name/absence guard returns `0` and its signing key is absent. No
rerun, row reuse/splicing, criterion/budget extension or seed replacement occurs.

All four before checks passed with Source **605**, **110** contracts, selected
**60** reviews, whole image/CLI and the other **256** protected inputs exact;
eight Ready components, full twelve objects and original fixture were observed,
with candidate/whole qualifications/attempts absent before launch. Original
post-step5 data readback returns **0 / 7.467307375 s** with full twelve objects,
original fixture and Ready; step6 frame returns **0 / 16.366276333 s** and step7
local collection **0 / 6.342782792 s**. The new strict comparison returns
**1 / 0.305980333 s** with ONLY Docker false and all **17** other checks true.
Actual differences are `repertoire:local` image `95eb…→43d8…` and new volume
`repertoire_check-evidence`; all containers, prior volumes and owned nodes remain
unchanged. Specific assessments `93b87032…` (**16,097 bytes**) and supplement
`d6504211…` (**5,603 bytes**) accept only jitML-protected state and source-bound
noninterference. Both selected read-only metadata observations return `0` and
join to the actual after-frame hashes: image service/Compose project `repertoire`
and the new `check-evidence` volume belong to that separate metadata domain.
Entered Source605 matrix code contains neither image-tag nor volume mutations.
Names/labels establish no actor, intent or mechanism; those remain unknown.
Raw gate `1`, strict comparison `1` and whole-Docker `false` remain literal.
The older daemon5c9 owner-confirmed case is not used and supplies no general waiver.

Passive retained-model review `13ef…` preserves all five negative R²,
**0 / 5** joint successes and served index0 failing. Actual real-CPU endpoint
parity returns **0 / 3.300780875 s** across all **10** original frozen initial/final
states, **630** batches and **80,000** example visits. Maximum mean-gradient and
forward errors are **7.09309e-7** and **9.74672e-7**. Review `1ac06931…`
(**28,195 bytes**) identifies no concrete CPU forward/backward/transform defect.
All four preservation checks return `0`, including after-device **8.933834833 s**.
These finite endpoint observations establish no historical parameter trajectory,
Adam cause, universal numerical bound or qualification. The Source605 failed
cohort and **44** later NotRun rows remain literal. Its pre-approval interim maintenance QA
snapshot passes: docs status/check, check-code and three **1 / 1** structural guards
return `0`, with host/client authority preservation and finite isolated-layer
review accepted (`74222826…`). This is not a full-unit or scientific pass.

The user explicitly approved exact proposal `705610b2…`; its single versioned
generic regression training-order successor, `reg-ord1`, is now implemented. It is a
disclosed developmental hypothesis, not a diagnosed causal bug or guaranteed
improvement; already-seen held-out results remain an adaptivity limitation.
The single ordering policy uses SplitMix domain `0x7265672d6f726431`, derived
first from the unchanged training seed and then from each one-based epoch.
Every epoch starts from the original indexed training list and sorts whole
examples by `(key, originalIndex)`; it never permutes the previous epoch's list.
Standardizers fit in original training order before permutation; held-out rows
and evaluation order stay fixed. Initializer and Adam state semantics, model,
learning rate, seeds, split, batches, budgets and every quality bar stay unchanged.
Freeze this one complete recipe/contract/source epoch before any new training;
require fresh four-scope assessments, current-source owned gates and complete
fresh CPU/Apple **55-row** acquisitions. Retain all outcomes without adaptive
search, retries to select scores, row reuse or splicing. If the frozen successor
fails, retain that failure and keep Phase278 Active; another scientific change
requires a new explicit decision. Actual selected-package helper compilation
and linked public export return `0`, binding Source
`9b90cf0f171c41b900dc0452c438a6656a56f68a3a7ccb640b910b17ea2f48a5`
to **606 inputs**, exactly two California PlanId/report changes and **108 / 110**
unchanged CPU/Apple objects. Helper **202,063,576-byte** ELF `c107…` links the
actual current static/shared libraries (`d00…`/`294…`) through eight selected
package IDs/GHC9.12.4. Focused Linux **4 / 4**, **11 / 11**, **8 / 8**, six-file
Fourmolu/HLint and supported root CLI build pass; retained engineering CLI is
**234,010,400 bytes**, `d35c826a…`. The earlier `4c413561…`/installed
`4244706c…` image and all its passes remain historical Source605; none is
inherited by the successor.

All four fresh prospective judgments are complete (final manifest `f219…`).
Actual helper plan, create-only materialization and production FILE capture return
`0` in **2.213049041 / 4.594051041 / 3.372198584 s**: new current **60 files /
8,641,074 bytes**, profiles **15 / 6 / 15 / 16**. Retention appends only **12** Git
and **60** literal Docker exceptions; old Source605's **60** files stay intact
(closure `a468a8f0…`). These are prospective criteria, not qualification; all four
evidence guards remain Pending and both lane journals absent. Supported docs
generation updates only three California PlanIds in pure catalog metadata;
all **606** source inputs stay unchanged, and no CUDA execution occurs.

Old Source605's direct preparatory down and complete retained snapshot remain
historical (`b47801e1…`); no old pass is inherited by `reg-ord1`.

Current public Source `9b90cf0f…` / **606 inputs**, image `7700205c…` and current
**60 / 8,641,074-byte** prospective criterion closure remain frozen. Image build
and whole-image adoption pass (`e3ff14fb…`, independent `55fbde3d…`). All three
whole compiled products match: CLI `d35c826a…`, static `d00c1dd3…` and shared
`29431f0e…`. Supported Linux configure/root build and all **10** enabled test-
stanza prebuilds return `0`; complete **183-unit** plan/package configuration,
source606 and final full CLI/library coherence pass. This builds tests; it does
not execute deferred convergence or full integration/unit qualification.

Fresh scoped CPU controls **61 / 61**, typed browser-plan **1 / 1**, unfiltered
negative controls **2,705 / 2,705** and CPU backends **43 / 43** return `0`.
Independent review `70cb400c…` accepts those exact scopes. Negative/backend
and daemon records are adopted byte-exact. Old canonical five, original339a,
prewrite2ef and20556 baselines remain literal; CPU-epoch guard `35e941eb…`
retains its closed five-record/native/history cutoff. Later supported native
build and one-path Apple-record changes have separate exact reviewed scopes. Actual compiled Linux caller
**201,817,536 bytes**, `8553b5c6…`, passes selected-package/preservation checks
(`93bda7d6…`) and remains uninvoked. Compilation grants no admission.

Source9b90 public recovery UP, checked pre-service restoration and complete
original-data/fixture readback return `0`. Independent `ca54c703…` accepts only
recovery and specific protected-state/noninterference: current source/reviews/
image/CLI, all **324** protected inputs, old immutable history and original
twelve **629,581,277-byte** dataset objects plus sentinel/message survive.
Raw strict comparison **1** retains exactly its two failed Docker predicates:
own demo alias/digest transition and departure of unrelated Repertoire v66.
Only the own alias transition is attributed; foreign actor/mechanism/exit are
unknown. No whole-Docker or fresh normal-cycle pass is substituted.
Fresh owned normal down/snapshot/up, pre-service restoration and full twelve-
object/new-fixture readbacks return `0`. Independent `ed689e48…` accepts the
completed owned cycle and exact **361** protected inputs. The broad environment
comparison remains literal **1**; other-workspace activity is outside the jitML
task, as the user clarified, and does not block owned validation.

Owned A1/B/strict-C outcomes and all **3** isolated snapshot controls pass.
B refuses the read-only reservation; C returns **255** after one authenticated
interrupt, **16** completed zero patches and before a later positive owner.
All **18** controllers compensate with final rollouts passing; both STOPPING
full12/original-fixture readbacks and genuine Ready recoveries pass. Original
Kind/snapshot/source/native state holds. Raw observer failures and intermediate
timeouts remain literal; no model qualification or phase closure follows.

The retained Source `9b90cf0f…` unfiltered CPU daemon returns `0`: **64 / 64**
in **7,776.734683208 s**. Reader integrity covers **70** proof emissions.
Independent physical/semantic `3eaf6928…` and owned-preservation `ced8131c…`
reviews accept their exact scopes; original-data readback and all postchecks
return `0`. The literal **671-byte** record `1017dd6e…` is adopted; CPU-epoch
guard `35e941eb…`, opaque/replay limits and raw global observations stay literal.

Retained Source9b90/reg-ord1 CPU55 returns **1 / 39,791.007070292 s**.
Observed Tasty **60 / 60 failed** through one shared California acquisition
refusal: all five original **10-epoch / 70,000-example / 550-update** runs
fail the strict held-out best constant, joint **0 / 5**. Ten earlier row DATA
artifacts are retained without admission; the later **44** rows are unexecuted.
No CPU candidate, whole qualification or lane admission publishes. California
initial weights are retained, but initial scalar assessments are not; no own-initial
gain is claimed. All four before/four after steps return `0`; review `11c0fb87…`
accepts closed owned preservation. Source605 failures remain unchanged.

Retained Source9b90 native restoration precedes its supported native
build `0`: CLI **213,138,976 bytes / 6836d517…**. Real Metal backends pass
**30 / 30**; literal **705-byte** record `f2fc11d6…` is adopted through one path,
with the other four canonical records preserved. Native helper `f60b72e9…` and
caller `b0d9360e…` compile `0`; public **110**-contract export and four-scope
**60**-file capture are byte-equal to current Linux (`bf5e7547…`). The caller
remains uninvoked. Saved native14 stay protected; current Mac build products
are intentionally changed, without a post-build original2219 preservation claim.

The user approved **one fixed California 100-epoch trial** (authorization
`california-default100-authorization-20261027.json`, **2,899 bytes / 26e92ac4…**,
retained under ignored `.build/phase278-current/`): **700,000 examples / 5,500 updates per
original seed**. Only California's epoch allocation changes. Original data/split,
seeds **1011..1015**, model, learning rate, Adam, `reg-ord1`, report contract,
quality bars and exact index-0 serving remain fixed. Source605 and Source9b90
failures stay retained; the private mechanical pass establishes no efficacy.
The approved three-file change now has actual public Source `8af7549a…` /
**606 inputs**: **3** changed, **603** byte-identical to9b90. Supported native
build returns `0` in **781.793632 s**, CLI **213,139,152 bytes / 5e9d886f…**.
Native unit **86 / 86**, browser **1 / 1** and real Metal **30 / 30** pass;
helper `ace02882…` and caller `d6e840d3…` compile `0` without admission.
The actual **110**-contract export (**21,726 bytes / c73823ef…**) changes only
California's CPU/Apple PlanIds (**3bdc28ad… / 572c2090…**): **108** whole objects
and all report digests, including `13c8781d…`, remain unchanged (`7237a6f1…`).
The literal **705-byte / a40a6736…** Apple backend record is adopted through
one path, preserving the other four records (`20cd36c9…`). Four new-source
prospective criterion scopes are installed: **60 files / 8,018,122 bytes**,
profiles **15 / 6 / 15 / 16** (final manifest `4573954d…`). Root delegated the
principal review to Terminal `012f9fa2…`, distinct from the Root draft author
and Plan peer `9f9bd3f4…`; Root's own assessment is supplemental, not counted.
Production FILE capture returns `0` (**3,547 bytes / 56858a02…**). Append-only
retention `1b48fc80…` adds **12** Git exceptions and **60** literal Docker paths,
preserving old605/9b DATA and all five canonical records. Canonical image
attempt1 returns **1 / 5,558.483324875 s** after compile/link: `check-code` fails
only the stale registered `web/src/Generated/Contracts.purs` catalogue.
Supported native `docs generate` returns **0 / 0.189642083 s**, updating only
three California catalogue budgets **10→100** and their PlanIds; the private
preview keeps the other **37** registered outputs exact. The corrected file is
**118,945 bytes / 77da4453…**, outside Source606; Source8af, criteria60 and native8f
remain unchanged. The second canonical build returns **0 / 3,207.332503791 s**,
including `check-code` and frontend checks. Actual image `.Id` **931a54cb…** has
FILE adoption proof **0 / 21.28366 s** (`590744da…`), binding all **606** source
inputs, current **60** criterion files, five literal records and corrected catalogue.
Whole baked/installed Linux CLI bytes match: **234,074,528 / 504b29ae…**.
The owned proof container was never started and was removed; the post-proof
native/history check returns `0` at its retained cutoff. Build1 remains failed.
Serialized Linux staging, retention, architecture-only import, supported
configuration and Root CLI build return `0`. All **10** stanza **BUILDS** return
**0 / 1,513.114247084 s**; these builds execute no tests. Whole Root/image CLI **504b29ae…**
coherence passes after both Root build and all10 (`006067fb…` settlement).
The owned inert stage retains **12** zero calls and removes its exact CID;
retention preserves **2,600** old Linux entries / **3.919 GB**. Architecture-only
import returns `0`; Root build is **0 / 33.82975 s**, and repeat whole-CLI
coherence is **0 / 5.630355875 s**. The retained old-five literal manifest is
**2,714 bytes / a84c1129…**; the failed full-unit record remains unchanged.
Post-all10 native **2,223 + saved14** and old-five metadata preservation return
`0`; the native8f restoration backup remains exact at that boundary. Shared
cache/DB/config transition to Linux for CPU work; the native restoration below
follows terminal CPU cleanup.
Linux helper/caller direct compiles return `0` in isolated scopes with GHC
**9.12.4**, Source606 and **22** inputs exact before/after. Whole public110
export **c73823ef…** and FILE capture **56858a02…** match native bytes.
Initial read-only metadata nonpasses remain retained; private edge-whitespace/
store-ABI corrections change no Source606 or protocol. Real unfiltered negatives
pass **2,706 / 2,706**, CPU backends **43 / 43**; inspections and independent
review `473a39b8…` accept current Source8af / whole Root ELF CLI **504b29ae…**.
Negative body **1,005.20 s** / outer **1,077.327946083 s**, CPU backend body
**3.26 s** / outer **9.416902959 s**, both return `0`. Post-gate native
**2,223 + saved14** and old-five metadata replay is **0 / 2.226479 s**.
Exact two-record adoption after full-five CAS installs negative **673/7976ce8a…**
and CPU backend **685/83bc9a4f…**; the other three retain full metadata, including
the failed **307,306-byte** unit and historical Source9b daemon record.
The Linux-active V5 guard passes before and after genuine recovery, preserving
native **2,223 + saved14**, all **24,894** rows, current five/60/source606 and
both retained failed parents; Linux mutable domains remain observed. The first
before-frame `1` on omitted dataset paths remains retained, with no UP then;
the corrected fresh before-frame returns `0` on Source8af/image931a/CLI504b.
Supported recovery UP, restoration, original readback and closing frame all
return `0`: **115** steps, a new lease and owned CIDs `2d4403…` / `d3522…`,
restoring `p1-1639220521425949` / `439bb…`. Actual **8 Ready**, readyz `200`,
all **12 / 629,581,277 bytes** and hashes, original **140-byte** sentinel and
**138-byte** CK8C message survive, with backlog1/ACK0/WebSocket close1000.
Raw strict comparison remains **1**: all eight owned checks and global
container/volume checks are true; only the image flag is false because the
expected `jitml-demo:local` tag/digest moves `7700… → 931a…`. No image is added
or deleted and other image fields hold; the two new owned Kind nodes and their
two var volumes are authenticated. Independent review **a8f5ec7c… / 18,474
bytes** accepts genuine recovery and finite protection, retaining raw `1`;
there is no fresh Source8af normal/fault pass. The unfiltered Source8af daemon
returns **0 / 6,759.976 s** with actual **64 / 64** (**6,751.89 s** body);
inspector/reader return `0`, checking **70** emitted proofs for integrity.
All nine operation roles return `0`; all **19** scoped protected checks and
owned/global Docker equality are true. Full12+same CK8C/sentinel/backlog1/ACK0/
WebSocket close1000 survive. The pre-adoption V5 allfive check returns `0`, preserving
all **24,894** rows/native2,223+saved14/current60/source606 and old failures.
The frozen broader comparison still raises/external-preservation is **false**
on five shared Cabal cache metadata differences; build/PV-fixture changes are
observed separately, and the raw nonpass stays literal.
Root accepts independent semantic **69,480/12652cd0…** and finite-preservation
**28,076/d6ed…** reviews. Exact daemon-only literal adoption returns `0`;
canonical daemon is now Source8af **671/3b6e9670…**. The other four retain
full bytes/mode/uid/gid/mtime, including the failed **307,306/a453…** unit;
all five prewrite literals and prior `a84c…` five remain retained unchanged.
Fresh V5 POST_DAEMON_ADOPTION capture/check returns `0`, replacing the stale
pre-adoption boundary. A NEW six-copy observer obtains genuine Ready/full12/
original CK8C readback and frame, both `0`; its POST_DAEMON_OBSERVER_EXTENSION
capture/check returns `0` across **26,421** rows. Predecessor guard checker
`ad5a73b3…`, scope `1e3aa187…`, baseline `39f9972d…` and check `742e3c59…`
bind Source8af/current60/currentfive/native2,223+saved14/retained failures;
actual post-adoption frame `33e1d52f…` and Ready `604900fc…` are now closed.
CPU55 FILE preparation and all four before-operations return `0`. The single
approved Source8af California100 whole-CPU55 trial returns **1 / 49,071.541401708 s**,
completed **2026-10-28 02:06:40 UTC**. All **60** Tasty cases fail through the same
shared-acquisition exception. The authentic child records **PPO/mountain-car
`NativeServingLearningRefusal`**: the whole-five return median and served original
index-0 final metric each fall below the unchanged quality floor. Serial acquisition
reaches row **13**; the prior **12** calls returned without independently established
partial qualification, and the later **42** are unreached. No new complete CPU
candidate, qualification, journal or admission publishes. The one fresh attempt
`ce1a1fff2f24386f` is preserved; no retry, search or splicing follows.
All four original after-operations return `0`: `data-after`, `frame-after`,
`local-after` and `compare`. Independent review accepts owned preservation:
**25** protected/**8** owned-runtime checks, **1,527** immutables, Source8af's
**606** inputs, currentfive, native **2,223 + saved14**, history and all original
**12 / 629,581,277 bytes**. The original after-operations retain **8 Ready** and
original fixtures; the comparison's global Docker booleans are true. The frozen
`all_checks_passed` remains **false** solely for five Linux Cabal cache metadata
rows. The predecessor **26,421**-row
preservation guard returns `0` at **02:17:13 UTC** and again after DOWN at
**02:44:21 UTC** on **2026-10-28**.
Supported DOWN returns **0 / 552.294531583 s**, ending **2026-10-28 02:38:02 UTC**.
The subsequent frozen Root/Linux full four-PV snapshot readback returns
**0 / 10.521077 s**, selecting new generation `p1-1755076146212073`, epoch **0**,
selected FILE **1,903,513 bytes / 72595239…**; predecessor `439bb…` is historical.
Raw readback checks both whole archives/manifests, POSIX root metadata, the same
pre-DOWN **2** node CIDs and **4** PV roots. Actual Root Stopped/claim readback
returns **0 / 0.758 s**: all **8** components stopped, evidence null, no owned nodes,
lease claim absent and permanent flock FILE present. The actual new lease
`lease-1-1755076114397047` retains its **251**-line event stream.
Root and independent review accept the new full snapshot/Stopped scope
(**5,818/5ad771…**). New preservation capture/check return `0` across **27,370**
rows, **404** roots and **389** pins, protecting the full new generation, all **3**
failed attempts, Source606/currentfive/criteria and native **2,223 + saved14**.
Actual native restoration returns **0 / 4.069188083 s**: **2,237** native entries,
**14** saved, **15** retained Linux-shared and **98** development entries, with
local Cabal config **ABSENT**. Independent current-filesystem review
(**4,091/433142b1…**) accepts these restored/retained sets and both full native/Linux
CLI identities. The same **27,370**-row guard returns **0 / 27.462185375 s** after
restoration, at **2026-10-28 03:54:35 UTC**.
The historical Source605 compatibility correction, whole-backup and inventory
protection retain their accepted scopes. Failed full-unit evidence stays literal.
The retained Source8af PPO/mountain-car failure supplies no CPU qualification/
admission or fresh Apple55 pass. On **2026-10-28**, the user approves one product-only
PPO/mountain-car **150→300-iteration** trial (**2,457,600 transitions/seed**;
**12,288,000** across original seeds **42..46**, served index **0**) and further
convergence investigation if it still fails. The one trial has now failed in shared
CIFAR/ViT setup; current state is **FAILED_CPU55_RUNTIME_STOPPED**:
Current Source **f1381784… / 606** (**3** changed/**603** same8af) retains only
two test-file corrections from CFA; production ProductBudget **5d33151e…**, approved
PPO300, California100 and all other recipes/bars stay fixed. Format/HLint, supported
native build, **86 / 10 / 1 / 30** gate commands, Apple **705 / 81492319…**
Sourcef138 **Passed / 30** adoption and native helper/caller compilation return `0`.
The expected7-count wrapper nonpass, first CFA **85 / 86** fixture failure/Main warning/
later **NotRun**, Source8af scientific failure and failed full-unit record stay literal.
Actual public110 review confirms **108** unchanged whole objects and all **110**
report digests unchanged; only two PPO/mountain-car PlanIds change. The separate
**11** canonical C2 policy/reference source FILE pins are independently confirmed exact.
Two distinct reviewers approve the four Sourcef138 prospective criterion scopes (local-only `criterion-reviews/f1381784c66b…`);
final assembly, materialization, production capture and append-only retention return `0`.
The actual closure is **60 files / 8,189,443 bytes**, profiles **15 / 6 / 15 / 16**:
**52** artifacts, **4** receipts and **4** selectors. Exactly **12** Git exceptions and
**60** literal Docker paths append; old prefixes/closures hold and `git check-ignore`
returns **1** with empty streams. Generation comparisons and criterion status-doc pins retain their recorded cutoffs.
The observed Sourcef138 native backup is **2,237 entries = 2,223 + saved14**,
accepted by Root and independent filesystem review. Canonical native generation
returns `0` once: `Contracts.purs` **118,945 / 8703e1a2…**, exactly three PPO
metadata rows, **37** other whole files/metadata unchanged and all38 preview-equal.
Canonical V2 Docker build returns `0` (**2,578.934067375 s**), including
`check-code: ok` and the frontend build. Compose plugin verification passes;
actual image inspection returns `0`, selecting **773e5c10…**. The first V1
build's Phase-State-token failure stays literal. Bounded image FILE proof returns `0`
(**35f622…**), independently accepted **f2e0eb6b…**. Stopped staging and old-Linux
retention return `0` (**10.019608875 / 16.402652375 s**); independent **02a6…** accepts
**2,590 entries / 3,920,052,786 bytes** and the original **504b…** CLI. V4 history
check returns `0` (**57.257367416 s**), preserving original27370 and the exact old-CLI map.
All **7** supported import/configuration/build/coherence operations return `0`; all
**10** ELF test executables **build** in **1,431.422127916 s**. Two whole Root/image
CLI checks return `0`, binding actual Root CLI **234,007,416 / fd86f0ea…**.
**No test was executed by the Linux build preparation.** Current Linux helper/caller
compilation returns `0`; public110 export and selected60 capture match the whole native
outputs. Independent **87af25f2…** accepts this source606/package/metadata provenance.
The caller remains uninvoked and its inherited **532-byte** warning stays literal.
Finite **PRE_RECOVERY** Scope and the **34,906-row** first-frame mapping are independently
accepted **c6418248…**; actual first capture and reference check return `0`.
Current CPU negatives **2,706 / 2,706** and backends **43 / 43** return `0`
(**945.477048958 / 12.561796792 s**). Corrected v3 candidate inspections return `0`,
joining the original receipts/source606/whole fd86 CLI. Exact two-record literal
adoption returns `0`, independently accepted **0448bd4d…**; the other three records
and every prior-five literal remain exact, including the **Failed** full-unit.
The accepted current Scope first capture/reference check return `0`: **34,944** rows
with all **34,908** expected full-row assertions exact; peer **0a5e622f… / 062d5446…**
accepts this boundary. Recovery FILE finalization, seven-file allocation and read-only
host export/capture parity return `0`. The before-frame passes (**139.199399291 s**,
**de0bc586…**); independent packet/allocation review **217c1539…** is accepted.
Genuine recovery is independently accepted **21d6c392…**. Supported UP returns `0`
(**1,415.455668083 s**), restoring selected `p1-1755076146212073` / epoch `0` /
`72595239…` with new owned nodes and lease. Actual **8 Ready** / readyz `200`, all
**12 HTTP 200 / 629,581,277 bytes** and the exact whole bucket pass. Original sentinel
**140 bytes**, CK8C **138 bytes**, backlog **1**, unacked/ACK **0**, one pull permit
and sent/peer close `1000` remain exact. Closing raw comparison retains `1` solely
for the supported owned `jitml-demo:local`/RepoDigest move **931a→773e**; no image
IDs were added/deleted. All **8** owned checks and unrelated container/volume checks
pass. The current guard returns `0` over the same **34,944** rows; no rebaseline.
Fresh current-five retention, observer DATA allocation and daemon FILE finalization
return `0`. The unfiltered daemon target passes **64 / 64** (**7,704.399605708 s**;
Tasty body **7,692.72 s**); all nine original roles and all four after-operations return
`0`. Safe-reader **70** proof-integrity checks, corrected v3 candidate inspection and
same-Scope guard replay return `0`. Comparison records **19** protected checks true and
`jitml_owned_preservation_exact` true; broad raw external `false` and its failed marker
stay literal. Independent semantic **28a4ff85…** and owned-preservation **d6780229…**
reviews are accepted. One-path daemon adoption returns `0`, independently accepted
**b8563107…**: current daemon **951526ba…** is the only delta; the other four and all
retained prior-five literals remain exact, including **Failed** full-unit. The actual
`POST_DAEMON_ADOPTION` first capture/reference check return `0`: Scope **73f4f17d…** /
baseline **04eae09d…**, **36,192** rows, all **34,944** predecessor rows mapped exactly
and the new daemon literal verified. The fresh post-adoption observer and monotonic
`POST_DAEMON_OBSERVER_EXTENSION` capture/check return `0`, independently accepted
**d647…**: current Scope **20c7…** / checker **72a7…** / baseline **253c…**,
**36,500** rows. The criterion append's **423** old rows plus **71** authenticated
additions are physically accepted. Six fresh CPU55 observer DATA copies are prepared
at `0`; input packet **62aba…** has accepted independent binding review **3a068…**
(**47** keys / **1,364** pins / **676** roots), and strict **1,438-FILE** preflight returns
`0`. All **336** original history roots / **13,040** recorded rows now have accepted
closure; the original v7 raw `1` and two-fixture addendum `0` stay literal. Final FILE
preparation returns `0`, with distinct history **aa0ee…** / packet **386daf54…** reviews
accepted. All four before-operations return `0`. The single wholeCPU55 returns
**1 / 57,832.582448375 s**, finishing **2026-10-30 09:24:33 UTC**. All **60 / 60**
assertions fail from one shared **cifar10-vit** workflow timeout. Sequential execution
stops at supervised row **9 / 11**, before PPO300; no PPO convergence result follows.
No complete-matrix journal, qualification or admission is established. The original
coordinator is absent and all four closing labels/receipts are absent; no post-trial
preservation, normal DOWN, new four-PV snapshot or native restoration pass is claimed.
At the user's resource-stop request, Colima is stopped. Following a host kernel panic
and reboot, its automatic startup job is disabled/unloaded and the VM is stopped again.
The panic's initiating cause remains unresolved. The local resource/restart analysis (`../.build/phase278-resource-incident-20261030-a/analysis.json`)
records the incident's memory recovery, uncapped training and causal limits.
The explicitly managed `jitml` VM is now prepared and **Stopped**: **4 CPUs / 16 GiB**,
no automatic startup/context activation or Kubernetes. The bounded Compose override
verifies **2 CPUs / 6 GiB / zero swap** for a job using actual cgroup readback.
The VM setup and continuation record (`../.build/phase278-managed-vm-20261031-a/summary.json`)
confirms Sourcef138 is unchanged across all **606** inputs. Retain accepted builds,
caches, datasets and engineering evidence; do not regenerate merely for a VM change.
The old default profile stays offline for verified data/image recovery. Current cluster
ceilings do not fit this VM and must not be started unchanged. No qualifying aggregate
rerun occurred; the existing fresh-only issuer cannot resume the partial eight-row prefix.
A later bounded host continuity check stops at its **120 CPU-second** limit
(**136.38 s** wall, **936 MiB** maximum sampled RSS), with no preservation result.
No original closing role is replaced. The recovery preparation record (`../.build/phase278-recovery-preparation-20261031-a/summary.json`)
retains that nonpass and the limited empty-VM Docker flag inspection; the old runtime
has not been started or migrated.
A separate streamed FILE check (`../.build/phase278-recovery-preparation-20261031-a/final-continuation.json`)
passes all **1,971** selected pins / **1,605,723,512 bytes** in **12.41 s**, using
**28.1 MiB** peak RAM. The later full FILE-continuity check (`../.build/phase278-runtime-recovery-20261031-a/current-status-02-frame-pass.json`)
passes baseline **36,500** and native **2,223 + saved14** role membership before/after,
**34,620 unique files / 26,762,668,482 bytes**, in **320.59 s / 97.8 MiB** peak RAM.
It safely reuses **9,506** prior hashes and hashes the remaining **25,114** once.
Original closing roles/runtime/PV health remain unverified. Bounded recovery uses an
independent APFS data clone; the original default stays offline. The first cloned
daemon attempt stops at a conservative summary-counter guard; its failure stays literal.
The bounded recovery and profiling record (`../.build/phase278-runtime-recovery-20261031-a/final-summary.json`)
now verifies image **773e** and all **13** layers in the new VM, without a rebuild.
Actual **51** stopped-container/PID and empty-task proofs precede the official image export.
A one-update diagnostic returns `0` at **2.13 GiB** peak; a **16-update** first-epoch
prefix returns `0` in **25.30 s / 2.03 GiB**, with no OOM/limit events. Process memory
plateaus near **1.74 GiB**; warm 128-example updates have **0.964 s** median.
These are bounded diagnostics, not full-cohort/qualification or historical-timeout proof.
All VMs are stopped. The resource audit finds component CPU/memory fields unused by
production renderers and selected explicit pod limits already **14,976 MiB**, before
uncapped roles. Complete effective budget wiring/profile validation before full-stack
work; changing source will require corresponding refreshed source-bound evidence.
Qualifying runtime and original closing operations stay unexecuted; container docs QA is deferred.
Phase278 remains **Active**. Root's
truncated-SHA inspector invocation retains auxiliary `1`; full fd86 CLI is unchanged,
and no test retry occurred. The original v2 APFS auxiliary nonpass stays literal.
Recovery is no new normal, fault, scientific or qualification pass.
Nativef138 **2,223 + saved14** remains the restoration target; shared cache/DB/config
has deliberately transitioned to Linux. Source606/current60/policies/Purs stay unchanged;
current five add the accepted daemon replacement after the two control replacements. Local literal-preflight
ordering and unsuffixed-store metadata probes
each retain `1` as preparation nonpasses. WholeCPU55 is **Failed** from the shared
CIFAR/ViT timeout; PPO300 was not reached by this matrix. No complete-matrix
qualification/admission or Phase278 closure is claimed; four evidence guards and
final quality remain open. Runtime stays stopped at the user's request. Seen-benchmark adaptivity, unproven cause and lack of a
success guarantee remain explicit.

Local original receipt **2,701/9fc0bedd…** retains stdout **228,499/6531cea4…**
and stderr **224,382/b1f4abcc…**. Child stdout **539/9bf0fbce…** and stderr
**377/9222ba14…** carry the actual refusal; operation comparison is
**327,977/9566a4f3…**. Original `data-after` / `frame-after` / `local-after` /
`compare` take **8.455 / 37.191 / 45.303 / 14.183 s**, all returning `0`.

Local cleanup receipts retain supported DOWN **2,775/b9f1f97b…**, frozen
Root/Linux snapshot readback **3,025/7bb29765…**, and post-DOWN preservation
**3,207/1801b20a…**. Actual Stopped literal is **487/6561ac93…**; the new lease
event FILE is **13,497,019/f661adad…**, **251** lines. These observations retain
the new selected FILE's identity. Root+peer snapshot/Stopped review is
**5,818/5ad771…**; post-restoration guard receipt is **3,221/6c9e0444…**, retaining
stdout **696/72707f…**. Independent native filesystem acceptance is
**4,091/433142b1…**: **2,128** files/**109** directories/**2,389,905,088** regular
bytes, saved14/retainedLinux15/development98/configABSENT and both full CLI identities.
Root+peer cleanup acceptance summary **2,638/3085b95c…** closes these finite scopes.

Recovery UP returns **0 / 1,109.147 s**; restoration returns **0 / 8.862 s**,
original readback **0 / 7.377 s**, and closing frame **0 / 35.252 s**. The same
V5 check returns **0 / 16.690 s**, preserving native2,223/saved14 and both old
failed parents (**374** entries/**214** files each). The first V5 baseline
remains **8,477,459 bytes / 9031a71e… / 24,894 rows**. Fresh `7e15…` uses
**27,163 bytes / 297** config paths and genuine before-binding `437dff54…`;
its host export/capture match native whole bytes. These facts do not turn the
raw global comparison `1` into a pass or qualify the approved scientific trial.
The current daemon command is `docker compose run --rm jitml jitml test jitml-daemon-lifecycle --linux-cpu`,
outer label `default100-daemon-whole-daemon-20261027-9507e4b565af`; its one
invocation is terminal `0`, with no scientific qualification claim. Original
readback, after-frame and local-after all return `0` (**7.451 / 33.651 /
20.686 s** respectively); scoped comparison returns `0`. The retained frozen broad
comparison/external-preservation false reflects **5** shared Cabal cache
metadata differences; Linux build **6 added / 17 changed / 1 removed** cache,
plan/CLI metadata/log entries, with the CLI binary unchanged; PV-fixture
**978** fresh additions and one root change, with all old rows unchanged.
Before adoption, the same V5 guard check returns **0 / 15.0845 s**, retaining source606,
current60/currentfive/native2,223+saved14 and both old failed parents
(**374** entries/**214** files each), all **24,894** rows exact. Independent
reviews now have Root acceptance; adoption is **0 / 0.122970167 s** with result
**6,700/e92b9d59…** and exactly one daemon path replaced. The prewrite currentfive
remain in `canonical-adoption-inputs-default100-daemon-20261027-4ca230e7bad1`;
prior `a84c…` five stay untouched. Fresh POST_DAEMON_ADOPTION capture/check
returns `0` across **26,126** rows; the old pre-adoption guard remains historical.
The NEW `fcaa0b35aab8` observer readback/frame return `0`, then extension
capture/check returns `0` across **26,421** rows (**314** roots/**247** pins).
That predecessor guard is checker `ad5a73b3…` / scope `1e3aa187…` / baseline
**9,011,549 / 39f9972d…** / check `742e3c59…`; actual frame is
**13,150,625 / 33e1d52f…**, Ready **6,592 / 604900fc…**. The observer is closed,
without a new normal/fault/scientific qualification claim. CPU55 preparation
and all four before/four after operations pass; the single approved whole trial
has failed the shared PPO/mountain-car learning refusal. No complete CPU
qualification/admission follows. Owned preservation is independently accepted;
supported DOWN/new snapshot readback/Stopped and the post-DOWN guard return `0`.
Root+peer accept the new snapshot/Stopped scope; the current **27,370**-row guard
passes before and after native restoration. Native **2,237** entries/configABSENT
and the selected retained sets/both CLI identities are independently verified.
Fresh complete CPU55 precedes genuine Apple
context/datasets/55 if CPU qualifies; replay/Store/lane admission, four guards
and final quality stay open. Seen-held-out adaptivity/no guarantee applies;
a failed trial authorizes no automatic next search, score retry or row splicing.
Foreign Docker changes remain informational, without owner questions or actor
inference. Phase `278` stays Active; the user handles NVIDIA after278, with no279 execution.

**Retained Source9b90 10-epoch failure.** California PlanId `a8ef1d7f…` is
the first shared-resource refusal. Final
validation MSEs for original indices **0..4** / seeds **1011..1015** are
**0.21318041326088524**, **0.20682326568192866**, **0.18789092625373796**,
**0.19048160988456225**, and **0.188161034939499**. All fail the strict held-out
best constant; joint success is **0 / 5**. These terminal endpoint observations
do not establish historical optimizer cause, replay, initial gain or qualification.
Scientific summary `65c259df…`, public acquisition receipt `d7353f3f…` and
closed-preservation review `11c0fb87…` retain the actual failure and own-state scope. The later
**44** rows are unexecuted after serial abort, not a fabricated NotRun journal.

The ordered outstanding work remains within Phase `278`; all prior failures
and raw comparison nonpasses stay literal. No completed qualification follows.

### Earlier Retained-Attempt Source

The retained-attempt source rebuild returns `0` in **51.904 seconds**. The
selected-package helper and public export also return `0`, binding Source
`a6bf31d320190a3d4ba0a61ea4157967c1fae9300ae0fbf834ece2b7d35ad3c3`
to both unchanged complete 55-row vectors. The signed CLI is **213,100,240**
bytes, SHA-256 `a80cc79c0c8af0eaa1b96b5d58c342a2830150212cb96c2dbd8f828a373b7c3c`.

Fresh private command scopes now retain original attempt workspaces under
ignored `.build/runtime/product-scenario-attempts/`; managed cleanup removes
only their exact signing key, including partial setup failure. The focused
native unit invocation passes **61 / 61**, including six real directory-lifetime
controls, shaping/bootstrap and diagnostic controls. The typed browser-plan
control passes **1 / 1** after correcting an invalid Tasty filter; that earlier
filter failure retains its actual `1` and supplies no test-body result. An
actual Docker probe verifies the empty read-only `/work/.build` overlay hides
host artifacts, rejects writes, preserves exact external input mounts and
leaves the isolated browser output writable. Host probe inputs remain exact.
This is mount-behavior evidence, not a live browser or lifecycle pass.

The full current-source Apple backend rerun passes **30 / 30** (body **86.72 s**,
outer **96.292 s**), and its record is adopted after independent exact transcript
review. Independent prospective assessments approve each CPU/Apple supervised
and native finite-criterion scope. The final assembly embeds the exact draft and
both actual assessments; create-only materialization and production FILE capture
return `0`. Its **60** selected files preserve artifact profiles **15 / 6 / 15 /
16**, with all nonselectors verified before publishing selectors. Git and Docker
expose that deliberate current closure; historical review files are unchanged.
Parsing and installation confer no qualification authority. The successor
canonical image build and CPU owned gates remain pending. No qualifying
training has begun. Earlier review drafts and all failed attempts remain literal
historical evidence; no source or result is repinned. Phase `278` remains Active.

### Earlier Report-Owner Source

The focused unit build stops before its test body because a new diagnostic test
imports the hidden publisher module. The child refusal renderer now belongs to
the already exposed `NativeRlExecution` report module; publisher and test call
that same renderer. The first move build fails on a missing `OverloadedStrings`
pragma; the corrected supported native rebuild returns `0` in **44.379 seconds**.
Both failures retain their full streams. Focused container formatter and HLint
checks pass. Fresh selected-package helper build and public export return `0`,
binding Source
`44144f8ec7f4f6a264232a8d03377bb4d59a8926e513e687ca81a9161d8ec7a7`
to both unchanged 55-row contract vectors. The signed CLI is **213,075,888**
bytes, SHA-256 `dcbb58d789f747c8c0d2731f7a96baf61effa44c665044a1b923ef0a0e452cd9`.
The scoped unit reruns pass **11 / 11** shaping/bootstrap and **18 / 18**
diagnostic/preflight cases. The full real Apple backend rerun passes **30 / 30**
(body **63.00 s**, outer **72.419 s**). These passes retain Source `44144f8e…`.

Before qualification, an independent audit confirms a retention gap: the public
command's system-temporary parent removes failed or cancelled native issued
slots, reports and raw payloads, while only green portable journals copy out.
The correction retains each fresh private scope below ignored
`.build/runtime/product-scenario-attempts/` and erases only its exact signing
key during managed cleanup, including setup failure. The browser must receive
an empty read-only overlay at `/work/.build` so its repository mount exposes
none of these private attempts. Implementation and actual retention/isolation
regressions remain pending. This changes no qualification, recipe, budget or seed.
The `44144f8e…` and earlier `c5f8672a…` criterion drafts remain unadopted and
cannot be repinned to a successor source. Fresh source-bound selection and a
successor canonical image remain pending. No qualifying training has begun.

### Earlier Build Source

The session starts without `.build/`, Docker images or containers. Docker is
available on the arm64 Mac, with 64 GiB host memory.
The pinned GHC `9.12.4` and Cabal `3.16.1.0` are installed; Apple stage-0 doctor
passes. The initial supported native build returns `0` in 3,406.232 seconds;
the frozen-source supported rebuild returns `0` in 70.505 seconds. Compiled
public export returns `0` with Source
`c5f8672a7e32672b68c9111e1cec9ba7734fd561591fcb21567289207b93df63`
and both complete 55-row contract vectors. The signed CLI SHA-256 is
`234f8dd639f0e552ca96c0108417f347c7491556d9fa644dabef8f3ae57a02f4`;
the separately recorded Cabal executable has its own identity. No whole-file
equivalence between those two native artifacts is claimed. The first standalone
helper compile fails on two exposed Aeson versions; the corrected invocation
selects exact current-plan package IDs and passes. The canonical container
build returns `0` in **2,598.694 seconds**, including `check-code: ok` and the
frontend bundle, and produces immutable image `d1e52ba6…`. Full local receipts
live under `.build/phase278-current/`.

The device-witness coordinate correction and shared true-terminal shaping
correction are implemented and compiled; focused unit execution is pending. The real
CPU/Apple backend regression uses three separate compile/load/execute processes;
four unit regressions cover terminal shaping and continuation/truncation
bootstrap. The installed fixed Metal bridge passes its actual device probe.
The full real Apple backend rerun passes **30 / 30** (body **66.04 s**, public
outer **112.484 s**), including the three-process regression (**0.54 s**).
The first attempt fails during compilation because `opt` is absent from PATH;
the rerun selects the same installed LLVM 19 used by bootstrap. The original
failure remains retained. Independent transcript review accepts the backend
candidate, now adopted byte-for-byte in the canonical validation record.
Focused shaping and diagnostic unit execution remains pending.
An independent source review identifies no blocking integration
error; it supplies no runtime pass. The mandatory plan scans report zero
backward edges, dual-accelerator gates and aggregation accelerator reruns.
The two refusal emitters additionally preserve bounded actual Candidate and
nested parent-evaluation detail, with eight controls covering fallbacks,
unrelated payloads and asynchronous cancellation. They change no qualification
decision or failure classification. The full container formatter recheck passes
after a required second pass on three new tests. Initial HLint reports one
`drop1` hint in the new shaping test; the test now expresses its successor
sequence directly, and the full HLint recheck passes with zero hints.

The initial broader diagnostic also records 32 pre-registry legacy sprint
blocks without literal gate commands; the registered 220–289 scope has zero.
The final-source container build supersedes three earlier source/format scopes,
each explicitly cancelled with exit `130`; their full streams and receipts
remain local. The canonical-toolchain prefix and container formatting export
pass independently; neither is the complete image/code-quality gate.
Tiny ImageNet's original endpoint is
unreachable; the mirrored 248,100,043-byte archive matches the unchanged canonical
SHA-256 exactly. The two CIFAR transfers complete and a separate full readback
verifies all twelve archives, **629,581,277 bytes**, against the original pins.
The original aggregate download failure and premature partial-file verification
failure retain their outcomes. No cluster upload or qualification follows from
these local dataset checks.

A separate source-bound prospective California diagnostic returns `0` with
the actual Metal witness, canonical seed **1011**, **321** parameters, all
**7,000** training examples/**55** batches (including the **88**-example tail)
and all **1,000** held-out examples. It executes no trainer or optimizer.
All batches use one generated initializer and common pure residual upstreams.
Maximum Metal/pure forward differences are **4.08e-7** on the training prefix
and **2.88e-7** held out; the four summed-gradient differences are at most
**9.08e-5**. Pure inner-graph outputs match exactly. The full prospective raw
serving-transform route matches the production standardizer and inverse target
transform; raw Metal/pure output difference is at most **0.03325** in raw target
units. These are finite numerical observations, not a tolerance, learning,
historical-initial, causal, qualification or Store-admission result. Independent
actual-result review verifies receipt hashes, dataset preparation, all batch
aggregates, initializer bytes and the Metal artifact identity within that scope.

The historical failed unit validation record
is preserved byte-for-byte: its complete failure streams are required structured
evidence under rule N and the validation-record schema. The former raw-unit
deletion/ignore-removal proposal is superseded; loose logs and executable
payloads still belong in ignored local storage. Strict artifact identity and qualification
criteria, recipes, budgets and seeds remain binding. Historical failures below
retain their original outcomes; fresh build, regression, hardware, lifecycle,
qualification, admission, documentation and code-quality gates remain open.
No later phase begins before this phase validates.

## Prior Checkpoint (2026-10-21)

🔄 **Active** (2026-10-21 UTC). Current Source `c2f8ed6a…` / **603** adopts the
five-file offline-fixture family correction after Source75's actual CPU negative
failure. Classification fixtures
now mint the exact layer-training backend for each lane; generic MLP/regression
identities remain unchanged. Production qualification, numerical recipes, budgets,
bars and seeds are unchanged. Actual public SourceDigest and fresh **110**-contract
export return **0**, with both complete **55-row** vectors unchanged. Supported
native build returns **0 / 79.635356 s** through the same signed `7929f007…` CLI.
Real unfiltered Metal returns **0 / 81.735960 s**, **29 / 29** (**63.41 s** body).
Four new prospective judgments, create-only materialization/installation and
actual public four-scope capture return **0**. The **56** selected files preserve
profiles **14 / 5 / 14 / 15**; all **52** nonselectors are verified before the
**4** selectors. Source603 and **336** older criterion files remain exact; Git
and Docker expose only the current56 criterion closure. Canonical image build
returns **0 / 2,489.334722 s**, including `check-code: ok`, and exports `24a9ccae…`.
Baked-package/helper coherence returns **0**, preserving its fresh protected frame.
Raw build-monitor/outer **1** remains literal: the displaced Source75 image lookup
required metadata-only restoration of its exact immutable ID, Config and RootFS.
The optional old provenance blob remains unavailable; full old OCI exportability
is not claimed.

A separate read-only BuildKit history query triggers a Docker daemon panic and
automatic restart. The same Kind nodes retain their original `/var` data but lose
eight transient PV bind overlays. Controlled quiescence and same-node remounting
restore all ten original controller UIDs/specs/replica counts and actual readiness.
The first recovery guard refuses a valid SGID mode before any bind; that failure
is retained, and the continuation preserves the original mode. All twelve original
datasets pass HTTP 200 and full SHA-256 checks; the original MinIO sentinel/ETag
and unacknowledged Pulsar message `CEcQADAA` survive. The new daemon/runtime epoch
is recorded explicitly; pre-crash PID continuity is not claimed. This incident
recovery supplies no model qualification or lifecycle-fault-test pass.
Canonical CPU build returns **0 / 98.993578 s**; strict whole-file image/CLI
comparison returns **0 / 1.239123 s**. Actual unfiltered CPU negatives pass
**2,685 / 2,685** (**0 / 967.791924 s**) and real CPU backends pass **42 / 42**
(**0 / 11.000732 s**). All **7** receipts/**14** output streams join, with fresh
functional bodies and typed candidate hashes. The final package readback passes;
Source603, eligible1301, current56/history336, helpers, PV records and the **28**
container/**11** image preservation frame remain exact. Candidates are not yet
promoted. A separate exact cleanup removes **33** superseded ignored HOST build
leaves and measures **2,020,581,376 bytes** more HOST free space; protected HOST
files, native889 and all three native DB memberships remain exact.
The current-source public cluster refresh returns **255 / 487.963087 s** after
its unchanged **14 GiB** Docker guest early floor triggers one verified owned-PID1
interrupt. Raw guardian/outer **1** remains retained. The owned process exits,
the claim is released, and neither original node retains a `ctr` importer. All
**28** protected contexts, **11** volumes, immutable images, source/review/native
inputs, snapshot selection and daemon identity remain exact. The intended demo
alias moves to the current image; publication components remain reconciling with
null evidence. That failed attempt supplies no genuine Ready refresh, lifecycle
pass or data-payload readback; the later accepted refresh is recorded below.
Exact duplicate cleanup removes two obsolete AFTER19 tensor/index files, releasing
**8,469,876,736 allocated bytes** while retaining the fully rehashed identical
OLD19 originals and all **198** case-metadata entries. The archive-only size-cap
refusal is retained; it removed no originals, and its incomplete gzip is removed.
Single-filesystem free-block trimming measures **27,197,612,032 bytes** more HOST
space; protected **29-context** projections pass with Destination-sorted mounts.
Only container `6263c98a…`'s healthy-log rollover changes; the first comparator
refusal remains retained. The **11** images/volumes and protected HOST/native/PV
inputs remain exact. At that checkpoint, capacity and a genuine refresh remain open.
Exact removal of **225** obsolete copied libraries/CLIs/test executables releases
**47,291,822,080 allocated bytes** in the idle container. All **200** affected
parents lose only selected entries; **75** siblings, original tensor bytes, case
metadata and protected inputs remain exact. The completed owned read-only hash
probe's ExecID transition is reconciled against its exact command and exit **0**;
the first full-inspect comparator refusal remains retained. A second free-block
trim measures **47,237,029,888 bytes** more HOST space without a restart.
Fresh full-20-GiB admission and **15** recorded baseline queries pass. The next
actual public refresh returns **0 / 719.084188 s**, executes **101** rollout steps
and publishes eight Ready components. Raw guardian/outer **1** and resultfalse
remain literal: the canonical CLI prints the step count while the wrapper demands
an internal successful-step label. Independent source-bound execution review
joins both mandatory production reuse guards to six fresh leased commands, the
current CLI/image, original nodes and unchanged selected p1/epoch0/completed
restore; it accepts actual same-node reuse without repeating UP or inventing a
standalone guard transcript. Current-source original-data readback returns **0**:
all **12** HTTP200 bodies match full original hashes (**629,581,277 bytes**),
including independent Root rehashes. The original **74-byte** MinIO sentinel
and opaque ETag remain exact. The sole original Pulsar message `CEcQADAA` is
read with one permit and no ACK/NACK/unsubscribe; durable backlog stays **1**,
with a clean **1000** close. Protected HOST1301/Source603/current56/history336,
native889/three DBs and publication remain exact across that Ready readback.
Actual public Mode B now passes with guardian/outer **0** and expected public
**2 / 44.332908 s**: the client-only read-only snapshot mount causes exclusive
reserve `mkdirat` to return EROFS. The current-C2 canonical CLI is observed as
PID1 under its fresh lease; no signal is sent. All **18** original controllers
are UID/replica-tested, quiesced to zero and compensated to their exact originals.
The original **30** contexts, **11** images/**11** volumes, Source603/current56/
history336, package, snapshot p1/epoch0/complete, archives and protected files stay
exact. The production typed validator accepts the **495-byte** canonical STOPPING
publication `af240318…`; it carries no readiness evidence.
After-B STOPPING readback has **9** actual receipts returning **0**. All twelve
HTTP200 raw bodies match full original SHA-256 values (**629,581,277 bytes**),
with independent rehashes. The original **74-byte** MinIO sentinel and opaque ETag
remain exact with zero PUT. An actual uncapped Linux client on image `24a9ccae…`
reads original Pulsar `CEcQADAA` with one permit, no ACK/NACK/unsubscribe and a
clean **1000** close. The sole original durable subscription retains backlog **1**
and zero acknowledgement/mark-delete timestamps. Observed type **None** before
and **Failover** after is retained literally. HOST1301 and native889/three DB
memberships remain exact. Local control review `0bc11f…`, independent control
review `8dd1421a…` and data review `8b3af4bd…` retain these scopes.
Post-B genuine Reuse returns public **0 / 620.357084 s**, guardian/outer **0**.
All **32** original contexts remain exact; the owned `cd2c7ef2…` client is
retained as the **33rd**. The current canonical CLI is PID1 under its fresh lease.
Two authenticated mandatory-guard discovery groups contain six exact command
events. Actual source-bound public success proves both fail-closed POSIX guards
returned; the command journal is not a pure guard certificate. The fresh
**483-byte** publication carries eight Ready components. All **11** images,
**11** volumes, **3,686** protected inputs, Source603/current56/history336,
native889/three DBs, package and selected p1/epoch0/complete archives stay exact.
No signals or resource failures occur. The **1,265** clean resource rows measure
minimum HOST **76,087,468,032 bytes**, minimum guest **70,521,307,136 bytes** and
maximum TMP **7,200,501,760 bytes**, with final TMP **0**. Review `99a585d4…` and
independent review accept this operation; earlier raw guardian **1**, public
**255** and expected Mode B public **2** retain their original outcomes.
Fresh after-Reuse Ready readback has **7** receipts returning **0**. Twelve raw
HTTP200 bodies match the original full SHA-256 values (**629,581,277 bytes**).
The original **74-byte** MinIO sentinel and opaque ETag remain exact, with zero
PUT. Pulsar `CEcQADAA` is read with one permit, no ACK/NACK/unsubscribe and clean
**1000** close; the sole original Failover subscription retains backlog **1**
and zero acknowledgement/mark-delete timestamps. HOST1301 and native889/three
DBs stay exact. Combined review `73d2c818…` and independent review accept these
fresh Ready readbacks separately from the prior STOPPING readbacks.
Current-source native A1 DOWN with the explicit wrong Apple substrate returns
expected **2 / 0.086683 s**, naming the publication/substrate conflict. Its full
before/after **33-context / 11-image / 11-volume / 3,686-input** frame, source,
criteria, native/package/PV/runtime controls, Ready publication, lock/event
membership and boot identity stay exact. The final claim is absent. Root review
`332b05b0…` and independent artifact review accept this refusal-only scope.
Actual C cancellation returns guardian/outer **0 / 28.232154 s** and expected
public **255 / 8.108284 s**. One verified owned-PID1 INT API call returns **0**;
actual `user interrupt` occurs during a UID/replica-tested controller patch.
This is partial-quiescence entry before generation reservation or capture,
not interruption of an archive helper or an all-18-zero state. Exact compensation
restores **13** controllers and verifies **5** already at their original replicas;
all **18** original controller UIDs/specs/replicas match. The prior **33** contexts,
**11** images/**11** volumes, **3,686** inputs, **22** lane records, selected p1/
epoch0/complete archives, controls, package and native frame stay exact. The
owned `05ce4e7b…` client is retained as the **34th** context. The journal retains
**82** events; **40** resource rows and **29** probes record no resource problems.
Minimum HOST is
**89,293,266,944 bytes**, minimum guest **79,455,051,776 bytes**, and TMP stays **0**.
Typed STOPPING is **495 bytes**, `af240318…`, with new inode **480422979** and no
readiness evidence; its authority is **2,088 bytes**, `240ed36d…`. Root control
review `f66ef682…` and independent actual review accept this cancellation scope.
After-C STOPPING data has **8** actual receipts/**16** streams returning **0**;
no new Node-binary probe is claimed. All twelve HTTP200 bodies match the original
full SHA-256 values (**629,581,277 bytes**). MinIO retains the original **74-byte**
sentinel and opaque ETag with zero PUT. Pulsar `CEcQADAA` is read with one permit,
no ACK/NACK/unsubscribe and clean **1000** close; the sole original Failover
subscription has backlog **1** and zero acknowledgement/mark-delete timestamps
before and after. HOST observations are byte-identical and native889/three DBs
remain exact. The actual same-image Linux Node client `02e97ad9…` exits **0** and
is retained as the **35th** context. Root data review `25f43d8e…` accepts these
readbacks; independent data review accepts this scope.
Separate post-C genuine Reuse returns public **0 / 626.755331 s** and
guardian/outer **0**, with no signals or failures. The current C2 canonical CLI
is PID1 on image `24a9ccae…` under its fresh lease. The original **35** full context
projections stay exact; its owned `acbb3a0a…` client exits **0** and is retained
as the **36th**. All **11** images/**11** volumes, **3,686** inputs, **22** lane
records, selected p1/epoch0/complete archives, controls, package and native frame
stay exact. Two authenticated leased discovery groups supply six command events.
Actual source-bound public success proves both mandatory fail-closed POSIX reuse
guards returned; the journal itself is not a pure guard certificate. Fresh
**483-byte** publication `ab850ce4…`, inode **480441051**, has eight Ready components.
All **1,277** resource rows record no resource problems: minimum HOST is
**66,748,968,960 bytes**, minimum guest **70,614,454,272 bytes**, maximum TMP
**7,206,432,768 bytes** and final TMP **0**. Publication/runtime-image stamp change;
kubeconfig metadata refreshes with identical content; registry credentials stay
exact. Root review `5501d362…` and independent actual review accept this Reuse;
all **6** receipts/**12** streams join.
Fresh after-Reuse Ready data has **7** actual receipts/**14** streams returning
**0**. Independent Root rehashes join all twelve ordered original HTTP200 bodies
and full SHA-256 values (**629,581,277 bytes**). The original **74-byte** MinIO
sentinel/opaque ETag stay exact with zero PUT. Pulsar `CEcQADAA` is read with one
permit, no ACK/NACK/unsubscribe and clean **1000** close; the sole original durable
Failover subscription has backlog **1**, no clients and zero acknowledgement/
mark-delete timestamps before and after. HOST observations are byte-identical;
Root separately observes native889/three DB membership equality. The HOST Node
receiver creates no **37th** container. Combined Root review `55c70d9b…` and
independent data review accept these seven readbacks/current Ready identity,
with the fixed **36-context** frame. The separate native889/DB observation retains
its Root-only scope. All previous raw outcomes remain literal.
Actual unfiltered CPU daemon reaches its **7,200 s** guardian limit. Graph build
returns **0 / 62.062843 s** and initial strict package readback returns
**0 / 1.284692 s**. The daemon invocation returns **130** after one recorder INT
and one verified operation-owned client stop; guardian/outer returns
**1 / 7,202.437529 s**. Captured public stdout is empty; no completed functional
**59-case** body or typed candidate is produced. Suite-log and original final
strict readback remain **NotRun**. Source603, HOST1301 and the internal Docker
preservation frame match before/final. Independent external closure verifies
all **36** full context projections, **11** full volume objects, native889
metadata and native DB memberships **93 / 771 / 3**. All **481** resource rows
retain boot/floors/freshness: minimum HOST **80,132,050,944 bytes**, minimum guest
**79,068,647,424 bytes**. Separate read-only strict closure returns
**0 / 1.301857 s**, with **10** actual receipts/**20** streams joined; the literal
package comparator matches the original initial actual package. It changes no
original outcome. The first closure preflight's JSON-quoted engine-ID refusal
is retained; it started no package client. Root review `d8153771…`, external
review `aef59663…`, separate closure `f0a068e8…` and independent artifact review
accept preservation/settlement only; none changes that failed attempt.
The separate fresh unfiltered daemon gate passes **59 / 59**. All five inner
stages and outer return **0** (**7,015.585215 s** outer), with exact ordered
functional bodies, initial/final strict package readback and a captured typed
candidate `3dea8f48…` (**671 bytes**, not yet promoted). No signal or abort occurs.
External preservation returns **0**: all **36** full context projections,
**11** full volume objects, native889 metadata and native DB memberships
**93 / 771 / 3** match. Source603/HOST1301/current56/history336 remain exact.
The **21,600 s** operational ceiling changes no production work, budgets or seeds.
A2 is optional under approved PLANv2. Historical C33 normal **12 + 375** restore
and unchanged-program nonempty/tamper component applicability keep their scopes.
Snapshot 2026-10-21 20:43:05 UTC: the original CPU **55-row** acquisition is **Running**
under its prospective allocation, with **41** closed rows: **10** returned cohorts /
**50** SL DATA outcomes and **31** production refusals, with **0** observer exceptions.
At this snapshot, current041+ remains untouched; these are acquisition counts,
not qualification or percentage completion.
Recorded PPO/MountainCar DATA fails the unchanged population-quality floor.
Ten recorded path-only mismatches are now confirmed: rows `011`, `013`–`018`,
`020`, `021` and `023`. A2C/LunarLander and TRPO/MountainCar DATA fail necessary
recorded return predicates; their exact Candidate causes remain unproven. California's held-out cause remains unresolved;
its selected loop/wrapper audit identifies no concrete defect in its scope.
The DeviceWitness fix/three-process regression and shared true-terminal reward
correction/four unit regressions remain HELD and unrun. California causal diagnosis,
fresh initial-prediction replay and typed Store/Lane readmission remain pending.
Snapshot 2026-10-21 18:11:29 UTC: Apple's **270** seeds/tuning remain **NotRun**;
both complete journals/admissions and owned final quality remain pending. Retain
every attempt without splicing. After CPU closure, validate CPU DOWN and establish genuine Apple
context/twelve datasets before Apple **55**. Phase 278 remains Active.
Registration payloads contain built executables/raw streams; the modified canonical unit record contains raw logs.
HELD: transport/policy and raw-unit cleanup; C2 gate payloads become historical after source fixes.
After final source edits, require actual fresh canonical-gate receipts for the derived identity.
Review a record-excluding retention successor before adopting cleanup.
The exact ignored **307306-byte / a453401a…** unit backup retains historical **Failed / 1**, source `a145173f…`,
**18 of 1,569** failed cases. Its canonical deletion, unit Git deny and unit Docker-literal removal stay HELD.
Root's isolated composed smoke passes **5 patches / 10 administrative Git commands / 17 Git patterns**
(**12** targets: **11** present, **1** unit deletion; no index). Source, policies and all gate records remain unchanged.
The byte-exact Python pair keeps **20 / 20** existing synthetic passes/ignored-scratch instructions; no rerun,
Docker-filter or new admission proof follows. Durable destination, real pack/hydration/upload/retrieval,
clean-checkout and Store/Lane admission remain pending. Metadata alone closes nothing; original readers stay unchanged.

Intermediate Source `ad8d6ef4…` / **603** contains
an independently reviewed four-file correction after C33's actual five-run
cohort is refused for a backend-identity mismatch. Classification now requires
the exact layer-training backend for its projected substrate; regression retains
its exact MLP backend. The other **599** source inputs remain identical to C33.
The public source observer and fresh **110**-contract export return **0**, with
both complete **55-row** vectors unchanged. Four renewed independent prospective
criterion judgments are complete; materialization and installation remain held.
Canonical docs check returns **0 / 9.06 s**. Container Haskell lint first
returns **1** on unit-fixture formatting; targeted container formatting returns
**0**; repeat full Haskell lint passes **0 / 241.43 s**, preserving all source
inputs. Supported native build returns **0 / 367.63 s** through signed CLI
`7929f007…`; real unfiltered Metal passes **29 / 29**, including the new witness
assertions. Retained-DIST CPU CLI/unit/backend compilation returns
**0 / 2,667.156152 s**, preserving Source603 and resource floors.
Focused qualification **21 / 21**, lifecycle **100 / 100** and real CPU
backends **42 / 42** pass through the measured `b499522a…` CLI, with Source603 and
CLI identity exact. These scoped controls precede the comment-only final cut;
final-source image and fresh cohort/full55 remain open.

Historical Source `c33dd96c…` / **603** passes the **12** deterministic LLVM
fixture cases, canonical image build and **21-stage** baked-package coherence.
Its ordinary repository-root build and strict comparison prove whole-file
installed/canonical CLI equality (`8e1d2a9d…`). CPU negatives **2,683 / 2,683**,
CPU backends **42 / 42**, native build and Metal **29 / 29** pass at that epoch.
Its normal CPU down/up and AFTER byte/message survival also pass. These receipts
do not validate the new backend-identity correction; qualification remains open.

Prior Source `eff02fb7…` / **603** changes only the checkpoint and backend
cache-path fixture modules from `57cf61d1…`. Its unfiltered CPU negatives **2,683 / 2,683**, CPU backends
**42 / 42**, real Metal backends **29 / 29** and full container Haskell lint pass.
Fresh independent criterion reviews and public four-scope FILE readback pass.
Its canonical image build and fresh baked-package/helper coherence pass.
The repository-root CLI build returns **0**, but strict baked-CLI comparison
returns **1** with a **208-byte** size difference. Diagnosis and live gates stay open.
The earlier `57cf61d1…` validation epoch
includes the reviewed **32-file** state-preserving lifecycle repair and
single-module root-metadata extraction correction. Its targeted container formatting
and HLint, supported warning-free native build, guest-native CPU lifecycle
controls **100 / 100** and real Metal backends **29 / 29** pass. The separate
shared-filesystem control failure remains unresolved. The earlier-source image
attempt remains **130** at its export disk-space floor. A separate `57cf61d1…`
canonical build completes **0** in **2,811.68 s**, including warning-clean code
quality, frontend bundling and image export. Its immutable image is `83d5b0d3…`;
all **1,413** frozen inputs and **9** existing containers remain exact. A fresh
image-owned client subsequently passes source/program/CLI/package coherence and
five direct-GHC helper compilations, preserving all original contexts.

The actual Docker snapshot-resource fixture exposed a root-metadata extraction
defect despite successful archive/extract commands. The independently reviewed
correction passes private full-tree comparisons on both fixtures and both real
backup archives; remaining conformance/fault checks and supported down/up remain
required. After explicit administrative preservation, selected, frozen and
stopped PV manifests match. A single guarded Kind deletion now removes both
original nodes but returns **1** on private kubeconfig locking. Original `/var`
volumes remain retained by never-started read-only keepers, with rootfs/config
records preserved. Verified incident
archives, complete historical scratch restores and the etcd snapshot remain
available locally. A production-API import and independent post-readback durably
selected both verified PV archives. At import time, the original nodes and failed
generation were preserved. Fresh current-source bootstrap returns **0** across
**97** steps, restoring **12 + 352** PV records. Both new nodes resume through two
commands returning **0**; the monitor and resume envelopes retain **1** on digest-alias
and mount-order comparisons. All twelve canonical raw dataset GETs return **200**
with matching SHA before any upload or repair at that observation. Supported
normal DOWN/UP, AFTER twelve-GET and MinIO/Pulsar survival, and current full
code-quality now pass. Remaining fault controls, worker/daemon and qualification
stay open. The [current partial validation](#current-partial-validation)
records exact gate scopes and unresolved failures.

Historical Source `4f593f2b…` / **586** passes CPU negative controls **2,683 /
2,683** and CPU backends **42 / 42**. Its **42** selected criterion DATA files
remain historical source-bound inputs. The `57cf61d1…` export of **110**
CPU/Apple contracts preserves both complete **55-row** sets. Four independently
authored reviews for that source materialize **52** DATA files, installed
create-only with all **48** nonselectors verified before **4** selectors. The
actual public four-scope FILE capture matches the materialized identities;
the old **116** DATA files remain exact. Prior `eff02fb7…` has a fresh actual
**110**-contract export with identical full **55-row** vectors. Independent review
of its two-test-file delta produces **56** selected DATA files: **4** selections,
**4** receipts and **48** whole review artifacts. Create-only installation
verifies all **52** nonselectors before the **4** selectors; actual public
four-scope capture returns **0** and matches every expected identity. The prior
**168** files remain byte-exact locally and are ignored by Git and Docker; the
current **56** are self-contained, with no retained admitted generation requiring
those older source trees. A private metadata-only JSON correction precedes the
successful materialization; its original strict-parser failure remains local.
Helper synchronization and current-worker
admission remain required; these review results supply no training evidence.

The user-selected compact recipes, budgets, seeds and existing quality floors
remain unchanged. The [compact criterion review](attestations/phase278-20261015-mac-validation/compact-criterion-review/README.md)
and [native scope review](attestations/phase278-20261015-mac-validation/rl-criterion-review/README.md)
require five actual prescribed runs, strict improvement over actual effective
initialization, three joint successes, the whole-five quality median and
independent serving eligibility for index `0`. Reference ties are allowed only
at supported proved optima. The finite benchmark claim asserts neither published
model parity nor population generalization.

Fresh CPU/Apple **55-row** qualification, the eleventh Store-loaded replay,
authenticated complete journals/registration, the unfiltered CPU generic/daemon
proof and remaining standing/quality gates stay open. Earlier numerical,
checkpoint, image, storage and validation outcomes retain their original scopes
in the [historical checkpoint index](attestations/phase278-20261015-mac-validation/runtime-receipts/README.md).
The [retention policy](attestations/README.md) distinguishes committed summaries
and deliberate DATA from local-only diagnostic payloads; removing raw files
closes no validation obligation. Phase `279` retains its existing CUDA and
behavioral-detector ownership, and numerical execution does not advance past
this open phase.

### Validated Numerical and Serving Repairs

The current source preserves Tiny's class-interleaved gradient/selection split,
exact held-out learning-signal checks, TRPO's unit-direction Float32 Fisher
repair, selected-device on-policy final evaluation and typed terminal/truncated
GAE. Earlier source `a145…` passes CPU/Apple backends **41 / 41** and **28 / 28**;
full units at that scope fail **1,551 / 1,569** with the same eighteen stale
journal cases. Corrected TRPO publishes and Store-readmits **500 ≥ 400** on CPU
and **497 ≥ 400** on Metal, each with **1,228,800** transitions and **192,150**
updates. Those singleton runs are not five training seeds or current full lanes.
[Source-bound numerical evidence](attestations/phase278-20261015-mac-validation/README.md#runtime-validation)
preserves the original failed attempts and their source scopes.

### Historical Evidence

The complete preceding phase narrative (`attestations/phase278-20261015-mac-validation/runtime-receipts/compact-unit-wire-validation/objects/96c29c8b3416850a82dea7f9967f4652141815b287106d5dedbabca11dff4266.txt`; local historical payload unavailable)
retains the exact original text and audit chronology. Historical records retain
their authentic outcomes; no failed record, obsolete journal or focused check is
upgraded into current closure evidence.

### Private Compact Implementation Validation

The historical [416-input runtime checkpoint](attestations/phase278-20261015-mac-validation/runtime-receipts/first90-runtime-validation/README.md) retains all **416** actual source
inputs, the **37-path** map, supported compiler/libraries, six exact inventories
and genuine focused **99 / 90** outcomes with actual opened ELF/argv/environment
proof. The original Integration tree is unchanged; Daemon preserves its original
prefix and appends the same three shared generic cases. Their live bodies remain
unexecuted. The complete selected CPU/Metal backend lanes, including the new
arena fixture, pass on those historical inputs; their full inventories each contain **100** leaves.

The [51-file compact checkpoint](attestations/phase278-20261015-mac-validation/runtime-receipts/compact-unit-wire-validation/README.md)
retains its **403** inputs, genuine full negative pass and full-unit eighteen
failures at `46a79d…`. The [05ad predecessor](attestations/phase278-20261015-mac-validation/runtime-receipts/compact-invocation-validation/README.md)
retains its genuine negative pass and 21-failure unit diagnostic. No old producer
record is promoted to the runtime checkpoint.

### Shared Local Gate

Whole local families preserve the original executable leaves and order. The
[9142 checkpoint](attestations/phase278-20261015-mac-validation/runtime-receipts/local-gate-validation/README.md)
passes **990 / 990** before the compact implementation; `46a79d…` then passes
**1,114 / 1,114** unfiltered. The runtime source's six whole new families pass
**90 / 90** in their focused negative invocation. These registration controls establish
local gate coverage, not Phase `279`'s separate behavioral scaffold detector.

### On-Policy Evaluation and Time-Limit Repair

[The on-policy evidence](attestations/phase278-20261015-mac-validation/runtime-receipts/on-policy-cpu-gates/README.md)
binds selected-device evaluation and terminal/truncated bootstrap behavior.
The [identity proof](attestations/phase278-20261015-mac-validation/runtime-receipts/on-policy-identity/README.md)
changes exactly **66 / 165** projections for the two recipe fields, preserving
**99** unrelated plans and report-only digests at that scope. The separate
compiled compact projection proof (`attestations/phase278-20261015-mac-validation/runtime-receipts/compact-final-validation/objects/7a6bb96bd866c738118185e7020efa4f304d1c3514a1bbe8f8ffb80483c80dab.txt`; local historical payload unavailable)
records **33 changed SL PlanIds / 33 changed SL report digests**, with **132**
unrelated projections unchanged for that isolated SL change. The current
native-generated browser file proves PlanId changes only.

### TRPO Fisher Repair

[The fixed-direction operator evidence](attestations/phase278-20261015-mac-validation/focused-rl/trpo-fisher-repair/README.md)
retains real Metal and aligned Float32 controls, the producer-owned recipe token
and every historical full-budget failure. A bounded operator proof establishes
its own arithmetic scope and does not assign the cause of earlier lane rewards.

### Current Mac Work

This phase executes on the M1 Max with real host Metal and container oneDNN.
The historical `59872c11…` / **586** checkpoint, native `cc5fa74c…` and synchronized
helper/CPU CLI `4699e46f…` share that accepted source epoch. The Apple full55
and CPU diagnostic/full55/lane-registration helpers compile; compilation supplies
no acquisition or registered lane evidence. CPU **42 / 42** and Apple **29 / 29**
backends pass on that epoch, while unfiltered CPU negatives fail **3 / 2,683**.
Those original failures remain preserved; repaired-source validation is recorded below.

Historical Source `c33dd96c…` / **603** passes unfiltered CPU negatives **2,683 / 2,683**,
CPU backends **42 / 42** and Apple backends **29 / 29**. Supported CPU bootstrap
and all twelve canonical raw dataset GET/SHA checks now pass at that scope.
Normal CPU DOWN/UP and full code-quality also pass at that epoch. AFTER twelve
raw GETs and the original MinIO/Pulsar witness pass; remaining fault controls stay
open. The current backend-identity correction requires fresh source-bound gates.
The restore evidence and literal earlier monitor/resume failures remain below.
A genuine Apple context and its twelve verified datasets, actual five-run/full55
qualification, eleventh Store-loaded replay, complete journals/registration,
owned daemon and remaining standing/quality gates stay open. Remaining Work
keeps every obligation.

### Linux Hardware Boundary

The historical Linux hardware audit records a different host's NVIDIA context.
Its raw probes, journal inspection and plan-scan output are preserved locally
under ignored `.build/commit-hygiene-20261018/`. They supply no current Mac CUDA run.

### Mac Hardware Boundary

[The Mac audit](attestations/phase278-20261015-mac-review/README.md)
records real Apple and container CPU availability and absent NVIDIA execution.
Phase `278` retains CPU/Apple execution; Phase `279` owns the fresh CUDA lane.
Unavailable CUDA cannot be reported as passing/skipped or block this phase
backward; Phase `280` consumes the three earlier lanes on CPU.

### Historical Linux Execution Checkpoint

[The retained generic CLI/daemon evidence](attestations/phase278-20261014-linux-cpu/)
has its original focused scope. It does not replace current source/device
coherence, complete physical proof or a standing unfiltered gate.

Repository cleanup preserves curated summaries and selected criterion/validation
data while excluding raw receipts, logs, checkpoint archives and caches from Git
and Docker contexts. The original Linux raw scope is backed up under ignored
`.build/commit-hygiene-20261018/local-attestations/`; newer raw receipt payloads
remain local and ignored. Historical links to these payloads are local diagnostic
references, not committed validation evidence. Phase `278` remains Active and
all Remaining Work obligations still apply.

### External Anchor Review

The [compact review](attestations/phase278-20261015-mac-validation/compact-criterion-review/README.md)
justifies the selected finite claim independently of the qualifying final
scores. Historical floors retain their disclosed measured-calibrated or
unproven origins and remain additional restrictions. The reviewed RL criterion
still requires its actual five-run evidence and machine-observable context resolution.

## Historical Sprint 278.1: External Bars, No-Self-Referential-Gate Lint, and Exact Served-Byte Provenance [🔄 Active]

**Status**: Active
**Implementation**: `src/JitML/Bootstrap.hs`,
`src/JitML/Checkpoint/NativePhase/Codec.hs`,
`src/JitML/Checkpoint/NativePhase/Context.hs`,
`src/JitML/Checkpoint/NativePhase/Failure.hs`,
`src/JitML/Checkpoint/NativePhase/Projection.hs`,
`src/JitML/Product/LearningSignal.hs`,
`src/JitML/Product/SupervisedCohortPlan.hs`,
`src/JitML/Product/SupervisedQualificationPolicy.hs`,
`src/JitML/Product/SupervisedQualification.hs`,
`src/JitML/Product/SupervisedQualificationReceipt.hs`,
`src/JitML/Product/QualificationObjects.hs`,
`src/JitML/Product/Publisher/SourceAuthority.hs`,
`src/JitML/Product/DeviceWitness.hs`,
`src/JitML/Product/NativeRlExecution.hs`,
`src/JitML/Product/Publisher/Native.hs`,
`src/JitML/Test/Command.hs`, `src/JitML/Test/LivePlan.hs`,
`src/JitML/Test/ProductScenarioRunner.hs`,
`src/JitML/RL/RewardShaping.hs`,
`src/JitML/RL/Algorithms/DqnTrainer.hs`,
`src/JitML/RL/Algorithms/QrDqnTrainer.hs`,
`test/shared/DeviceWitnessCoordinate.hs`, `test/unit/OnPolicyHorizon.hs`,
`test/unit/NativeRlExecution.hs`, `test/unit/NativeParentExecution.hs`,
`test/unit/NativeParentAttemptRetention.hs`, `test/e2e/Main.hs`,
`test/shared/StatefulPvProjection.hs`, `test/daemon-lifecycle/Main.hs`,
`test/integration/Main.hs`,
`src/JitML/SL/InitialComparison.hs`, `src/JitML/SL/Regression.hs`,
`test/unit/RegressionTrainingOrder.hs`,
`src/JitML/Test/Report.hs`, `test/unit/LearningSignal.hs`,
`src/JitML/SL/TinyImageNet.hs`, `src/JitML/Product/Matrix.hs`,
`test/sl-canonicals/Main.hs`, `test/unit/ProductAggregation.hs`,
`src/JitML/Product/ExternalBars.hs`,
`src/JitML/Product/Convergence.hs`, `src/JitML/Product/Matrix.hs`,
`src/JitML/Product/PhaseStatus.hs`, `test/unit/JournalDerivedStatus.hs`,
`src/JitML/Product/ServedMetric.hs`, `src/JitML/Training/Budget.hs`,
`src/JitML/RL/Command.hs`, `src/JitML/Engines/Engine.hs`,
`src/JitML/Engines/Loader.hs`, `src/JitML/Lint/ProductTruth.hs`,
`src/JitML/Lint/ProductTruthBars.hs`, `src/JitML/Lint/HaskellTokens.hs`,
`src/JitML/Checkpoint/Store.hs`, `src/JitML/Checkpoint/Format.hs`,
`src/JitML/Product/Publisher/Supervised.hs`,
`src/JitML/RL/Algorithms/PpoTrainer.hs`, `test/unit/CheckpointV1Admission.hs`, `test/unit/Main.hs`,
`test/unit/SupervisedCheckpointV2.hs`, `test/unit/ServedMetricVerification.hs`,
`test/unit/ProductBarProvenance.hs`, `test/unit/ProductTruthScanner.hs`,
`test/unit/ProtocolCodec.hs`, `test/backends/Main.hs`, `jitml.cabal`
**Docs to update**: `../documents/engineering/product_completion_contract.md`,
`../documents/engineering/checkpoint_format.md`,
`../documents/engineering/jit_codegen_architecture.md`,
`../documents/engineering/determinism_contract.md`,
`../documents/engineering/training_metrics_and_splits.md`,
`../documents/engineering/unit_testing_policy.md`,
`../documents/engineering/code_quality.md`,
`../documents/engineering/training_workloads.md`, `system-components.md`

### Objective

Acceptance constants and comparison procedures are fixed independently of the
qualifying final result. Compact supervised rows use the independently reviewed
five-run predictive-learning contract, with unchanged historical floors and
explicit provenance; RL retains separately justified cohort bars. A lint bans
numeric thresholds derived from the value they grade. Persisted artifact binding is
implemented by Sprints `127.1`/`133.1`; this sprint owns the independent
external-truth predicates and exact served-byte proofs for its CPU/Apple rows
and both complete lane journals. Phase `279` owns the corresponding CUDA lane;
Phase `280` owns the three-lane aggregate and unchanged full CPU unit/integration
validation. The dependency sequence remains `278 → 279 → 280`.

### Deliverables

- `src/JitML/Product/ExternalBars.hs` verifies structural consistency against the
  unchanged canonical numeric tables; field names alone establish no external
  provenance. Compact SL acceptance additionally requires the versioned five-run
  learning procedure. Historical floors retain their actual origin and cannot
  stand in for that independent criterion. Dataset SHAs and arena baselines
  retain their canonical registries.
- A lint (`ProductTruth.hs`) statically rejects the `mkConvergenceBar … measuredValue 0.0`
  / `threshold = measured` pattern anywhere on a product path.
- The external-bar predicate re-derives `coPassed` from finite measurements
  rather than trusting a stored boolean. Current served-weight, manifest, blob,
  and dataset binding is not minted here; Sprint `133.1` exposes only an opaque
  admitted artifact for this harness to challenge.
- Bind each completed ProductRow claim to that opaque admitted manifest address
  and its exact served `supervised.weights` bytes, recompute the reported metric
  through the admitted runtime, and reject metadata-consistent byte
  substitution.
- Additional learning-signal predicates grade actual admitted serving outputs:
  classification beats every held-out constant and an exact uniform-binomial
  control; regression strictly beats the held-out mean. The supervised report
  contract versions this policy independently of metric-match tolerances.
- Compact qualification trains canonical base plus `0..4` in order, retains all
  five complete finite outcomes, requires at least three joint initialization
  improvements and reference-control successes, and grades the full five-run
  median against unchanged floors. Index `0` is independently eligible and
  remains the served artifact. Exact initial descriptors/bytes, final artifacts,
  actual counters, split/data/device identities and separate cohort statistics
  are replayable and authenticated by the producer/report/lane journal.
- Tiny ImageNet bounded training interleaves canonical class queues before
  splitting gradient and selection-validation prefixes. The selection contract
  participates in ProductRow `PlanId`; evaluation annotation order is preserved.
  These input repairs do not replace the independent learning qualification.
- Device TRPO Fisher products use fixed unit-direction central differences and
  host magnitude restoration to avoid tiny-direction Float32 collapse. The
  producer-owned numerical recipe versions all four TRPO PlanIds per lane;
  pure/real-device controls challenge curvature, scaling, and old-checkpoint
  completed admission. Full fixed-budget reward failures remain failures.
- On-policy final reward rollouts use the same selected `MlpDevice` as training,
  fail closed on invalid device output or execution failure, and retain the
  declared environment, masks, greedy tie rule, episode count, and horizon.
  A producer-owned evaluation recipe versions every affected ProductRow plan;
  old completed checkpoints cannot satisfy current publication by reuse.
- On-policy GAE distinguishes true termination from time-limit truncation.
  True termination has zero bootstrap; truncation uses the old policy/value
  parameters on the actual pre-reset successor, and both boundaries stop GAE
  recursion into the reset episode. Extra value forwards are not environment
  transitions. A separate rollout-recipe version binds the changed training
  semantics into the affected plans. Scalar and vectorized controls cover
  boundary precedence, reset leakage, and device bootstrap failures.
- Shared potential shaping uses zero successor potential at true termination.
  Continuations and time-limit truncations retain the actual pre-reset successor
  potential and bootstrap. DQN, QR-DQN and both PPO collectors use the environment
  termination flag; raw evaluation rewards and all qualification criteria remain
  unchanged. Fresh training is required after this correctness repair.
- Execution witnesses mint and hash the canonical physical artifact coordinate,
  retaining strict equality of all six witness fields. Separate real processes
  challenge shared-cache identity across working directories and independent-cache
  distinction. Bounded refusal diagnostics retain actual typed child findings and
  finer parent-evaluation detail without changing acceptance or failure classes.

### Lane Acquisition Commands

These complete 55-row acquisitions satisfy the owned lane-journal requirements
using the exact ProductScenario subtree. They are not unfiltered integration
standing passes. Each requires its selected live cluster and all twelve staged
datasets; full integration remains an unchanged Phase `280` obligation.

```bash
docker compose run --rm jitml jitml test jitml-integration --linux-cpu --test-options='-p "Phase 261 ProductRow contract-driven integration matrix"'
jitml test jitml-integration --apple-silicon --test-options='-p "Phase 261 ProductRow contract-driven integration matrix"'
```

### Validation

The unfiltered daemon gate owns the actual CPU GenericRL CLI/daemon workflow,
physical checkpoint/readback and current image/source/executable proof before
cleanup. The following commands retain their complete unfiltered gate scope.

**Execution doctrine (9 November; standards
[O](development_plan_standards.md#o-incremental-failure-remediation-and-gate-execution)).**
The complete gate below is unchanged and remains the only closure evidence. It is
reached incrementally: after each fix, rerun only the failing test first; then run
every other previously failing or unrun test individually, in order; do not rerun
a test that has passed against the current source until all failing and unrun
tests pass; run the full gate once, last, when each individual test has passed.
Per-test results are readiness evidence only and are never adopted as, or spliced
into, the complete gate. The per-test ledger lives under ignored `.build/`.

```bash
docker compose run --rm jitml jitml test jitml-negative-controls --linux-cpu
docker compose run --rm jitml jitml test jitml-daemon-lifecycle --linux-cpu
docker compose run --rm jitml jitml test jitml-backends --linux-cpu
jitml test jitml-backends --apple-silicon
docker compose run --rm jitml jitml docs check
docker compose run --rm jitml jitml check-code
```

Both lane journals retain actual qualification under the current row contracts,
all-attempt history, exact admitted index-zero artifacts and authenticated
qualification objects. The full unit and integration suites retain all original
cases, assertions and standing requirements; Phase `280` owns their passing CPU
transcripts after the earlier CUDA lane and three-lane aggregate exist. No
filtered command or known-failure allowlist is a standing pass.

### Current Mac Diagnostic Commands

The Mac continuation exercises the changed implementation with real Apple
runtime availability. These diagnostic invocations produce scoped evidence;
they do not replace the required unfiltered owned gate transcripts, complete
fresh lane journals, or the independent criterion and qualification review.
A failed full Mac unit invocation remains failed even when its focused
controls pass:

```bash
jitml test jitml-unit --apple-silicon
jitml test jitml-unit --apple-silicon --test-options='-p "Additional supervised learning signal"'
jitml test jitml-unit --apple-silicon --test-options='-p "Served-metric verification"'
jitml test jitml-unit --apple-silicon --test-options='-p "learning-signal policy"'
jitml test jitml-sl-canonicals --apple-silicon --test-options='-p "Tiny ImageNet"'
jitml test jitml-backends --apple-silicon
```

### Historical Closure Evidence

The preserved preceding narrative above records every historical gate, recipe,
source scope and audit result. Those records establish only their original
surface; current qualification and final-source validation remain open.

### Current Partial Validation

**Historical checkpoint (2026-10-21).** The following evidence retains its
original source scope. [Current Continuation](#current-continuation) owns the
latest source, validation results and pending work.

Current Source `c2f8ed6a…` / **603** adopts the five-file offline-fixture family
correction after Source75's actual CPU negative failure. Classification fixtures
now mint the exact layer-training backend for each lane; generic MLP/regression
identities remain unchanged. Production qualification, numerical recipes, budgets,
bars and seeds are unchanged. Actual public SourceDigest and fresh **110**-contract
export return **0**, with both complete **55-row** vectors unchanged. Supported
native build returns **0 / 79.635356 s** through the same signed `7929f007…` CLI.
Real unfiltered Metal returns **0 / 81.735960 s**, **29 / 29** (**63.41 s** body).
Four new prospective judgments, create-only materialization/installation and
actual public four-scope capture return **0**. The **56** selected files preserve
profiles **14 / 5 / 14 / 15**; all **52** nonselectors are verified before the
**4** selectors. Source603 and **336** older criterion files remain exact; Git
and Docker expose only the current56 criterion closure. Canonical image build
returns **0 / 2,489.334722 s**, including `check-code: ok`, and exports `24a9ccae…`.
Baked-package/helper coherence returns **0**, preserving its fresh protected frame.
Raw build-monitor/outer **1** remains literal: the displaced Source75 image lookup
required metadata-only restoration of its exact immutable ID, Config and RootFS.
The optional old provenance blob remains unavailable; full old OCI exportability
is not claimed.

A separate read-only BuildKit history query triggers a Docker daemon panic and
automatic restart. The same Kind nodes retain their original `/var` data but lose
eight transient PV bind overlays. Controlled quiescence and same-node remounting
restore all ten original controller UIDs/specs/replica counts and actual readiness.
The first recovery guard refuses a valid SGID mode before any bind; that failure
is retained, and the continuation preserves the original mode. All twelve original
datasets pass HTTP 200 and full SHA-256 checks; the original MinIO sentinel/ETag
and unacknowledged Pulsar message `CEcQADAA` survive. The new daemon/runtime epoch
is recorded explicitly; pre-crash PID continuity is not claimed. This incident
recovery supplies no model qualification or lifecycle-fault-test pass.
Canonical CPU build returns **0 / 98.993578 s**; strict whole-file image/CLI
comparison returns **0 / 1.239123 s**. Actual unfiltered CPU negatives pass
**2,685 / 2,685** (**0 / 967.791924 s**) and real CPU backends pass **42 / 42**
(**0 / 11.000732 s**). All **7** receipts/**14** output streams join, with fresh
functional bodies and typed candidate hashes. The final package readback passes;
Source603, eligible1301, current56/history336, helpers, PV records and the **28**
container/**11** image preservation frame remain exact. Candidates are not yet
promoted. A separate exact cleanup removes **33** superseded ignored HOST build
leaves and measures **2,020,581,376 bytes** more HOST free space; protected HOST
files, native889 and all three native DB memberships remain exact.
The current-source public cluster refresh returns **255 / 487.963087 s** after
its unchanged **14 GiB** Docker guest early floor triggers one verified owned-PID1
interrupt. Raw guardian/outer **1** remains retained. The owned process exits,
the claim is released, and neither original node retains a `ctr` importer. All
**28** protected contexts, **11** volumes, immutable images, source/review/native
inputs, snapshot selection and daemon identity remain exact. The intended demo
alias moves to the current image; publication components remain reconciling with
null evidence. That failed attempt supplies no genuine Ready refresh, lifecycle
pass or data-payload readback; the later accepted refresh is recorded below.
Exact duplicate cleanup removes two obsolete AFTER19 tensor/index files, releasing
**8,469,876,736 allocated bytes** while retaining the fully rehashed identical
OLD19 originals and all **198** case-metadata entries. The archive-only size-cap
refusal is retained; it removed no originals, and its incomplete gzip is removed.
Single-filesystem free-block trimming measures **27,197,612,032 bytes** more HOST
space; protected **29-context** projections pass with Destination-sorted mounts.
Only container `6263c98a…`'s healthy-log rollover changes; the first comparator
refusal remains retained. The **11** images/volumes and protected HOST/native/PV
inputs remain exact. At that checkpoint, capacity and a genuine refresh remain open.
Exact removal of **225** obsolete copied libraries/CLIs/test executables releases
**47,291,822,080 allocated bytes** in the idle container. All **200** affected
parents lose only selected entries; **75** siblings, original tensor bytes, case
metadata and protected inputs remain exact. The completed owned read-only hash
probe's ExecID transition is reconciled against its exact command and exit **0**;
the first full-inspect comparator refusal remains retained. A second free-block
trim measures **47,237,029,888 bytes** more HOST space without a restart.
Fresh full-20-GiB admission and **15** recorded baseline queries pass. The next
actual public refresh returns **0 / 719.084188 s**, executes **101** rollout steps
and publishes eight Ready components. Raw guardian/outer **1** and resultfalse
remain literal: the canonical CLI prints the step count while the wrapper demands
an internal successful-step label. Independent source-bound execution review
joins both mandatory production reuse guards to six fresh leased commands, the
current CLI/image, original nodes and unchanged selected p1/epoch0/completed
restore; it accepts actual same-node reuse without repeating UP or inventing a
standalone guard transcript. Current-source original-data readback returns **0**:
all **12** HTTP200 bodies match full original hashes (**629,581,277 bytes**),
including independent Root rehashes. The original **74-byte** MinIO sentinel
and opaque ETag remain exact. The sole original Pulsar message `CEcQADAA` is
read with one permit and no ACK/NACK/unsubscribe; durable backlog stays **1**,
with a clean **1000** close. Protected HOST1301/Source603/current56/history336,
native889/three DBs and publication remain exact across that Ready readback.
Actual public Mode B now passes with guardian/outer **0** and expected public
**2 / 44.332908 s**: the client-only read-only snapshot mount causes exclusive
reserve `mkdirat` to return EROFS. The current-C2 canonical CLI is observed as
PID1 under its fresh lease; no signal is sent. All **18** original controllers
are UID/replica-tested, quiesced to zero and compensated to their exact originals.
The original **30** contexts, **11** images/**11** volumes, Source603/current56/
history336, package, snapshot p1/epoch0/complete, archives and protected files stay
exact. The production typed validator accepts the **495-byte** canonical STOPPING
publication `af240318…`; it carries no readiness evidence.
After-B STOPPING readback has **9** actual receipts returning **0**. All twelve
HTTP200 raw bodies match full original SHA-256 values (**629,581,277 bytes**),
with independent rehashes. The original **74-byte** MinIO sentinel and opaque ETag
remain exact with zero PUT. An actual uncapped Linux client on image `24a9ccae…`
reads original Pulsar `CEcQADAA` with one permit, no ACK/NACK/unsubscribe and a
clean **1000** close. The sole original durable subscription retains backlog **1**
and zero acknowledgement/mark-delete timestamps. Observed type **None** before
and **Failover** after is retained literally. HOST1301 and native889/three DB
memberships remain exact. Local control review `0bc11f…`, independent control
review `8dd1421a…` and data review `8b3af4bd…` retain these scopes.
Post-B genuine Reuse returns public **0 / 620.357084 s**, guardian/outer **0**.
All **32** original contexts remain exact; the owned `cd2c7ef2…` client is
retained as the **33rd**. The current canonical CLI is PID1 under its fresh lease.
Two authenticated mandatory-guard discovery groups contain six exact command
events. Actual source-bound public success proves both fail-closed POSIX guards
returned; the command journal is not a pure guard certificate. The fresh
**483-byte** publication carries eight Ready components. All **11** images,
**11** volumes, **3,686** protected inputs, Source603/current56/history336,
native889/three DBs, package and selected p1/epoch0/complete archives stay exact.
No signals or resource failures occur. The **1,265** clean resource rows measure
minimum HOST **76,087,468,032 bytes**, minimum guest **70,521,307,136 bytes** and
maximum TMP **7,200,501,760 bytes**, with final TMP **0**. Review `99a585d4…` and
independent review accept this operation; earlier raw guardian **1**, public
**255** and expected Mode B public **2** retain their original outcomes.
Fresh after-Reuse Ready readback has **7** receipts returning **0**. Twelve raw
HTTP200 bodies match the original full SHA-256 values (**629,581,277 bytes**).
The original **74-byte** MinIO sentinel and opaque ETag remain exact, with zero
PUT. Pulsar `CEcQADAA` is read with one permit, no ACK/NACK/unsubscribe and clean
**1000** close; the sole original Failover subscription retains backlog **1**
and zero acknowledgement/mark-delete timestamps. HOST1301 and native889/three
DBs stay exact. Combined review `73d2c818…` and independent review accept these
fresh Ready readbacks separately from the prior STOPPING readbacks.
Current-source native A1 DOWN with the explicit wrong Apple substrate returns
expected **2 / 0.086683 s**, naming the publication/substrate conflict. Its full
before/after **33-context / 11-image / 11-volume / 3,686-input** frame, source,
criteria, native/package/PV/runtime controls, Ready publication, lock/event
membership and boot identity stay exact. The final claim is absent. Root review
`332b05b0…` and independent artifact review accept this refusal-only scope.
Actual C cancellation returns guardian/outer **0 / 28.232154 s** and expected
public **255 / 8.108284 s**. One verified owned-PID1 INT API call returns **0**;
actual `user interrupt` occurs during a UID/replica-tested controller patch.
This is partial-quiescence entry before generation reservation or capture,
not interruption of an archive helper or an all-18-zero state. Exact compensation
restores **13** controllers and verifies **5** already at their original replicas;
all **18** original controller UIDs/specs/replicas match. The prior **33** contexts,
**11** images/**11** volumes, **3,686** inputs, **22** lane records, selected p1/
epoch0/complete archives, controls, package and native frame stay exact. The
owned `05ce4e7b…` client is retained as the **34th** context. The journal retains
**82** events; **40** resource rows and **29** probes record no resource problems.
Minimum HOST is
**89,293,266,944 bytes**, minimum guest **79,455,051,776 bytes**, and TMP stays **0**.
Typed STOPPING is **495 bytes**, `af240318…`, with new inode **480422979** and no
readiness evidence; its authority is **2,088 bytes**, `240ed36d…`. Root control
review `f66ef682…` and independent actual review accept this cancellation scope.
After-C STOPPING data has **8** actual receipts/**16** streams returning **0**;
no new Node-binary probe is claimed. All twelve HTTP200 bodies match the original
full SHA-256 values (**629,581,277 bytes**). MinIO retains the original **74-byte**
sentinel and opaque ETag with zero PUT. Pulsar `CEcQADAA` is read with one permit,
no ACK/NACK/unsubscribe and clean **1000** close; the sole original Failover
subscription has backlog **1** and zero acknowledgement/mark-delete timestamps
before and after. HOST observations are byte-identical and native889/three DBs
remain exact. The actual same-image Linux Node client `02e97ad9…` exits **0** and
is retained as the **35th** context. Root data review `25f43d8e…` accepts these
readbacks; independent data review accepts this scope.
Separate post-C genuine Reuse returns public **0 / 626.755331 s** and
guardian/outer **0**, with no signals or failures. The current C2 canonical CLI
is PID1 on image `24a9ccae…` under its fresh lease. The original **35** full context
projections stay exact; its owned `acbb3a0a…` client exits **0** and is retained
as the **36th**. All **11** images/**11** volumes, **3,686** inputs, **22** lane
records, selected p1/epoch0/complete archives, controls, package and native frame
stay exact. Two authenticated leased discovery groups supply six command events.
Actual source-bound public success proves both mandatory fail-closed POSIX reuse
guards returned; the journal itself is not a pure guard certificate. Fresh
**483-byte** publication `ab850ce4…`, inode **480441051**, has eight Ready components.
All **1,277** resource rows record no resource problems: minimum HOST is
**66,748,968,960 bytes**, minimum guest **70,614,454,272 bytes**, maximum TMP
**7,206,432,768 bytes** and final TMP **0**. Publication/runtime-image stamp change;
kubeconfig metadata refreshes with identical content; registry credentials stay
exact. Root review `5501d362…` and independent actual review accept this Reuse;
all **6** receipts/**12** streams join.
Fresh after-Reuse Ready data has **7** actual receipts/**14** streams returning
**0**. Independent Root rehashes join all twelve ordered original HTTP200 bodies
and full SHA-256 values (**629,581,277 bytes**). The original **74-byte** MinIO
sentinel/opaque ETag stay exact with zero PUT. Pulsar `CEcQADAA` is read with one
permit, no ACK/NACK/unsubscribe and clean **1000** close; the sole original durable
Failover subscription has backlog **1**, no clients and zero acknowledgement/
mark-delete timestamps before and after. HOST observations are byte-identical;
Root separately observes native889/three DB membership equality. The HOST Node
receiver creates no **37th** container. Combined Root review `55c70d9b…` and
independent data review accept these seven readbacks/current Ready identity,
with the fixed **36-context** frame. The separate native889/DB observation retains
its Root-only scope. All previous raw outcomes remain literal.
A2 is optional under approved PLANv2. Historical C33 normal **12 + 375** restore
and unchanged-program nonempty/tamper component applicability keep their original
scopes. The separate current-source unfiltered daemon gate passes **59 / 59**;
all five inner stages and outer return **0** (**7,015.585215 s** outer). Exact
ordered functional bodies, typed candidate `3dea8f48…` (**671 bytes**, not yet
promoted), initial/final strict package and independent external preservation
are captured. The **36-context / 11-volume / native889 / three-DB** frame and
Source603/HOST1301/current56/history336 remain exact, with no signals or abort.
The earlier **7,200 s** limit, daemon **130** and guardian/outer **1** remain
literal; its original final stages stay NotRun despite separate strict closure.
Snapshot 2026-10-21 20:43:05 UTC: the original CPU **55-row** acquisition is **Running**
under its prospective allocation, with **41** closed rows: **10** returned cohorts /
**50** SL DATA outcomes and **31** production refusals, with **0** observer exceptions.
At this snapshot, current041+ remains untouched; these are acquisition counts,
not qualification or percentage completion.
Recorded PPO/MountainCar DATA fails the unchanged population-quality floor.
Ten recorded path-only mismatches are now confirmed: rows `011`, `013`–`018`,
`020`, `021` and `023`. A2C/LunarLander and TRPO/MountainCar DATA fail necessary
recorded return predicates; their exact Candidate causes remain unproven. California's held-out cause remains unresolved;
its selected loop/wrapper audit identifies no concrete defect in its scope.
The DeviceWitness fix/three-process regression and shared true-terminal reward
correction/four unit regressions remain HELD and unrun. California causal diagnosis,
fresh initial-prediction replay and typed Store/Lane readmission remain pending.
Snapshot 2026-10-21 18:11:29 UTC: Apple's **270** seeds/tuning remain **NotRun**;
both complete journals/admissions and owned final quality remain pending. Retain
every attempt without splicing. After CPU closure, validate CPU DOWN and establish genuine Apple
context/twelve datasets before Apple **55**. Phase 278 remains Active.
Registration payloads contain built executables/raw streams; the modified canonical unit record contains raw logs.
HELD: transport/policy and raw-unit cleanup; C2 gate payloads become historical after source fixes.
After final source edits, require actual fresh canonical-gate receipts for the derived identity.
Review a record-excluding retention successor before adopting cleanup.
The exact ignored **307306-byte / a453401a…** unit backup retains historical **Failed / 1**, source `a145173f…`,
**18 of 1,569** failed cases. Its canonical deletion, unit Git deny and unit Docker-literal removal stay HELD.
Record/source reviews `67b5c0ab…` and `ae245d98…` group the historical failures as
**9** aggregation, **7** bar-provenance, **1** status and **1** report case, all stopped
by stale retained-journal contracts/plans rather than a reported missing cluster.
Their regressions over real current evidence stay intact: no fixture patch or relabeling.
Fresh CUDA remains with `279`; the unchanged full CPU suites/aggregate stay with
`280`, without a backward CUDA dependency on `278`.
Root's isolated composed smoke passes **5 patches / 10 administrative Git commands / 17 Git patterns**
(**12** targets: **11** present, **1** unit deletion; no index). Source, policies and all gate records remain unchanged.
The byte-exact Python pair keeps **20 / 20** existing synthetic passes/ignored-scratch instructions; no rerun,
Docker-filter or new admission proof follows. Durable destination, real pack/hydration/upload/retrieval,
clean-checkout and Store/Lane admission remain pending. Metadata alone closes nothing; original readers stay unchanged.

The closed row `000`, `mnist-shallow-mlp`, retains five separate seed outcomes and
returns for **1001–1005**, each recording **10 epochs / 70,000 examples / 550 updates**,
the exact `linux-cpu-onednn` witness and changed initialization/final weight bytes.
On the shared **1,000-member** evaluation, accuracies are
**0.907 / 0.914 / 0.908 / 0.909 / 0.905**, median **0.908**. Closed DATA reviews
`d5ab34d0…` and `0eb28e19…` join **13** objects/**66,889,730 bytes**; the producer's
qualified record binds Source `c2f8ed6a…`, CLI `b499522a…`, selected supervised
review `e566ba86…` and contract `555aa3ad…`. These are closed DATA joins only;
fresh initial-prediction replay and typed Store/Lane readmission remain pending.
They supply no complete **55-row** journal/admission or phase closure.

Snapshot 2026-10-21 02:01 UTC: the aggregate acquisition counts referenced by the retained
passive diagnostic below are scoped to this snapshot; its actual receipt timing
and scientific findings remain unchanged.

The separate passive California recorded-DATA inspection returns **0 / 0.137097416 s**
(outer **0 / 0.226646292 s**). Root review `c120a8f1…` and independent actual review
`97e2854d…` join the exact retained qualification, context, five seeds/work,
all ten JMW1 byte identities, passive arithmetic and four captured streams.
All five unchanged final MSEs, **0.21317923187985036–0.22260216881183653**,
beat the fitted-training-mean constant **0.25006936956174486**, but all remain
worse than the best-held-out-mean constant **0.18694728532780203**. Every one of
**321** global parameters is finite and numerically changed in each seed.
Held-out feature columns **0 / 1** have standard deviations only
**0.037903 / 0.027169** of their training-fitted scales. The source inventory
records the first **7,000** rows for training, the next **1,000** for evaluation
and repeated ordered minibatches. These are distribution/parameter clues,
not a causal explanation, actual-initial metric, strict initial quality gain,
model/prediction replay, current-device execution or typed admission.
No new training occurs; the original refusal, recipes, bars, budgets and seeds
remain unchanged, as do the **10 cohorts / 50 training DATA outcomes**.

The separate source-only training-loop audit `42569421…` inspects the selected
Regression, Mlp and MlpDevice sources. The loop threads updated parameters, Adam
moments/step and the successful-update counter through batches and epochs; final
training evaluation/return uses the final parameters. The wrapper takes current
parameters and actual batch length, returns the raw summed-gradient ABI groups,
and Regression divides once by the actual nonempty batch size, including the tail.
No concrete reset, stale-capture, incorrect-step, initial-model return or wrapper
batch-scaling defect is identified in this scope. This is not new native numerical
or external-persistence validation and does not establish California's causal
failure, actual-initial metric, learning gain or admission. Actual prediction
diagnosis remains HELD until original-run terminal/finally and preservation closure.

Root source/coverage closure `0fc57bac…` confirms that the existing **42** CPU
backend definitions already cover forward intermediates/output, all four analytic
gradient blocks, summed batches, batch forward/input gradients and selected
repeat-run equality. Their **4/6/3**, seed **5** fixtures use an absolute **1e-3**
comparison; this is no universal retained-model bound or learning criterion.
No duplicate generic test or new test execution follows. Actual California
**8/32/1**, **321**-parameter model/data-specific parity remains unmeasured.

The ignored California caller has Root and independent static closure
`366950d9…` / `1ba7f2e0…` for **17** source/control members only. Its configuration
is false, and it is uncompiled and unexecuted. The finite design uses one retained
seed's actual initial/final bytes, full graph/parameter association, common-upstream
summed native/pure gradients and separate canonical served-graph comparisons.
Canonical raw extraction, concrete configuration, real project compile/link and
outer identity/Stock selection remain **NotSelected** until original-run
terminal/finally and preservation closure. This supplies no prediction result,
quality gain, causal explanation, current-device qualification or admission.

Closed row `015`, PPO/KeyDoorGrid, adds the sixth production refusal. Root
review `d2b21398…` and independent review `71ce6d16…` join the whole
**29,328-byte** qualification metadata and actual **1,032-byte**
`child0.device-observation`, ordinal **7**, with allocation/predecessor and
**42** ordered references. The selected **16,384-byte** parent-report tail at
offset **944,261,604**, partial SHA `4eba76d7…`, records `actual parent witness
lane or all six recorded artifact identity fields differ`. Of all six fields,
only `artifact_path` differs; the other five match, and the two spellings have
the same absolute lexical coordinate under their original working directories.
The **944,277,988-byte** report outside that tail remains unread and its whole
SHA unproven. No current artifact stat/resolve, loaded-FD/device, main-child
exit-code, learning, raw-claim/other-phase or admission proof follows. Retain
the original refusal and private diagnostic errors. The witness correction and
its real three-process regression remain HELD and unrun; all scientific
criteria, recipes, budgets and seed allocations remain unchanged.

Closed row `016`, PPO/GridworldDeterministic, retains the seventh production
refusal; rows `017`, A2C/CartPole, and `018`, A2C/MountainCar, retain their separate
`actual native parent refused at ParentExecutionEvaluation` outcomes. Their
initial small-control reviews `8c787002…` / `b57ae9b7…` retain no completion,
released placement and no cleanup issue. Later Root review `97100673…` and
independent evidence `b8bfb6a2…` join each whole qualification metadata and actual
**1,032-byte** `child0.device-observation`, ordinal **7**, with the allocation,
predecessor, publication semantics and **42** ordered references.
Each selected **16,384-byte** report tail contains a complete unique parent
witness and the literal six-field comparison refusal. Only `artifact_path`
differs; the other five identities match, and the two spellings name the same
absolute lexical coordinate under the original working directories. This
establishes the recorded path-only refusal class for these three rows. It adds
no child-exit, current-artifact/device, learning-quality, replay or admission
proof; the large report remainders remain unread and their whole SHAs unproven.
The same DeviceWitness correction/three-process regression remains HELD and unrun.

Closed row `019`, A2C/LunarLander, retains the public Runner refusal at
`ParentExecutionAfterChild`. Root whole-control review `f2533bb6…`, independent
process join `f28fd2fe…` and Root/peer join `dd2bf745…` agree on five original
controls (**13,101 bytes**), including the entire **10,423-byte** report
(`eb51948d…`). The actual child **PID 52675 / PPID 23** returns **ExitFailure 2 /
476.176654778 s**; captured stdout **347 bytes** and stderr **185 bytes** exactly
join the process transcript. Recorded Source C2 and CLI `b499522a…` match before
and after the child. Its stdout reports **eligible 0 / errors 1** and an internal
`NativeExecutionCandidate` refusal; the parent witness evaluation was not reached.
Those process controls do not expose the failed Candidate criterion or scientific
cause; recorded metrics are inspected separately below.
This is not evidence of the same quality failure as PPO/MountainCar or a path-only
mismatch. Retain the actual failed attempt without retry or changed criteria.
The separately selected passive recorded-DATA inspection returns **0 / 1.430400958 s**
(outer **0 / 1.521655417 s**). Root actual review `14fb51f1…` and independent retained-DATA
review `8782c8b9…` join the one selected Stock invocation, four captured streams and
**11** retained inputs / **8,923,482 bytes**. No training or model execution occurs.
For its source-bound necessary return comparisons, only **1 / 5** retained seed
records succeeds jointly, below the required **3**; the whole-five legacy median is
**58.46507002755335 < 140**, with the floor unchanged. Served index **0** passes only
its own passive mathematical checks. The other four fail the reference and quality
checks; seed **44** also fails strict improvement over its recorded initial median.
These are necessary recorded-DATA predicate failures, not the exact original
`NativeExecutionCandidate` cause, full equality to the canonical Lunar declaration,
or full comparator/refinement equivalence. Observed evaluation counters are not
observed training-budget work. No actual-five-training completion, current
artifact/device, prediction replay, SourceJournal or typed Store/Lane admission
is established. Preserve the failed production attempt, private preparation errors,
recipes, budgets, bars and seeds; no diagnostic retry is a training result.

The separate passive raw-counter/curve inspection returns **0 / 0.090958916 s**
(outer **0 / 0.177078375 s**). Root `813175a5…`, independent `cf6869c0…` and
closure join `ae40c83c…` agree on the one invocation, four streams and five
retained raw records (**480,352 bytes**). Each recorded seed **42–46** has
**2,400,000** environment transitions, **37,500** optimizer updates and **150**
ordered iteration summaries (**0–149**). Across all **750** summaries, no
zero-episode summary or nonfinite reward field occurs. The transition count
numerically equals the configured **16 × 1,000 × 150** product; this supplies
no budget completion, runtime/device authentication, admission or exact Candidate
cause. Training rollout summaries remain separate from fixed-case evaluations;
no model or training is rerun.

Closed TRPO/MountainCar row `022` has one passive Stock return **0**. Root `0eb57e6c…`,
independent `b8bd047d…` and closure join `fffe038f…` agree on **11** retained inputs
(**7,143,327 bytes**) and **260** ordered evaluation episodes (result `5a25973e…`).
Seeds **42–46** have recorded initial medians **-200 / -200 / -200 / -200 / -124**,
finals **-122 / -200 / -200 / -200 / -127** and three fixed-reference medians of
**-200**. Joint gains are **1 / 5 < 3**; the whole-five median **-200 < -145** fails the
unchanged TRPO floor. Served index **0** passes its own passive mathematical checks.
These are necessary recorded-DATA failures; exact Candidate cause, full canonical
spec/comparator equivalence, training-budget actuality, authentication, current device
and admission remain unproved. Source-only audit `61ee1302…` finds no new concrete TRPO
update defect; actual native numerical parity and model diagnosis remain HELD, with the
existing shaping issue separate. Later closed `023`, TRPO/LunarLander, controls
`8152d20f…` / `270af922…` confirm only recorded `artifact_path` differs, with equal
absolute lexical coordinates; no current artifact/device or qualification upgrade
follows.

A separate passive raw022 inspection returns **0 / 0.091488334 s** (outer
**0 / 0.179758084 s**). Root `ba19a51f…`, independent `f9f3f7af…` and closure join
`9a1898d9…` agree on the five retained records. Each seed **42–46** records
**1,228,800** transitions, update count **192,150** and **150** ordered summaries
(**0–149**); all **750** rows and **2,360** selected F64 channels join, with no empty
summary or nonfinite curve field. Final training-curve medians are
**-47.5 / -46 / -49 / -46.5 / -47**. Equality with **16 × 512 × 150** is numerical
only; the update channel is final Adam step plus changed-actor count, not decomposed
here. This supplies no completed budget, authentication, admission or exact refusal
cause and does not change the failed fixed-evaluation predicates.

Frozen Source review `b8bf705a…` distinguishes the populations: training uses random
valley/momentum starts, sampled actions and evolving policies; fixed evaluation
uses **(-0.5, 0)**, frozen parameters and greedy actions. Both return channels sum
raw **-1** simulator rewards; shaping/count bonuses enter only the learning rewards.
These differences prove no scientific cause or new source defect; no model,
simulator or training is rerun.

Root encoder-source closure `3a876db4…` confirms that training and fixed evaluation
share the same observation encoder: physical position and **15 × physical velocity**.
Training forwards that observation without a second normalization. No encoder
mismatch or source patch is identified; no trace-coordinate conversion/arithmetic
or new model/device execution follows from this source interpretation.

The separate seed **43** retained final-callback inspection returns
**0 / 0.234472458 s** (outer **0 / 0.317570458 s**). Root `b6c6e3c1…`, independent
`424373a7…` with selection/config supplement `82698a32…`, and closure `bc6da324…`
join one **798,765-byte** retained wrapper plus six metadata controls (**236,802 bytes**).
All **4,000** callbacks return success with **0** errors; the **24,000** captured
coordinates are finite (**23,980** nonzero / **20** positive zero). There are **200**
distinct two-coordinate input vectors and **200** four-coordinate output vectors;
all **20** cases retain byte-identical ordered **200-step** input/output sequences,
each with reward **-200**, **200** steps and `terminated=False`. Parameters remain
opaque. These recorded callbacks contain no consumed-action field; no action/rank,
softmax, model or simulator replay, exact Candidate cause, source defect, current
device, budget authentication, admission or qualification is proved. The original
failed attempt and fixed-evaluation predicates remain unchanged.

The cached actor-reader decision `d77739e5…` leaves that reader **NotSelected**;
no worker or new trace-body inspection is prepared. Already-closed first/last
actor triples differ in every coordinate, disproving global actor constancy.
Raw-logit ranks do not generally determine the rounded-softmax/earliest-tie
choice, and the callbacks record no consumed action. Actual validated probabilities
and the selected action at the existing argmax/envStep boundary remain a separately
reviewed real-lane diagnostic after original terminal/finally and preservation;
no action or exact refusal cause is reconstructed here.

Content-hygiene review `d6dd750f…` covers **302** changed source/test/config contents
and **104** text roles. The known **307,306-byte** raw unit record still awaits the HELD
removal; keep attestations selectively versioned. The pinned attestation README's
Source75 label is stale; its correction already belongs to the eight-target HELD
retention successor. This is no blanket approval of all **870** changed paths, semantic
correctness or safe commit. No cleanup, source/ignore edit or staging occurs here.

Closed row `020`, A2C/KeyDoorGrid, retains
`actual native parent refused at ParentExecutionEvaluation`. Its earlier
small-control reviews `4da7011e…` / `f9aac56e…` retain no completion, released
placement and no cleanup issue. The later Root cause review `fadca010…` joins
its actual qualification metadata, **42** ordered references and whole
**1,032-byte** `child0.device-observation`, ordinal **7**, including the
allocation, predecessor and normalized publication. The unique complete
parent witness in the selected **16,384-byte** tail differs only at
`artifact_path`; the other five recorded fields match, and both path spellings
have the same absolute lexical coordinate under their original working directories.
The original refusal remains failed; no current artifact/device, child-exit,
learning, replay or admission proof follows. The same mint-coordinate correction
and real three-process regression remain HELD and unrun.

Closed row `021`, TRPO/CartPole, retains its separate Evaluation-stage refusal,
with no completion, released placement and no cleanup issue. Actual recorded
six-field review `c91599dc…` and independent Root join `fadca010…` agree on the
whole **29,452-byte** metadata and **1,032-byte** device record, ordinal **7**,
with allocation/predecessor, **42** ordered descriptors and normalized publication.
The complete unique parent witness in its selected **16,384-byte** report tail
again differs only at `artifact_path`; the other five fields match and both
spellings have the same absolute lexical coordinate. This establishes a recorded
path-spelling failure, without proving current artifact/FD/device execution,
child exit, learning-quality, replay or admission. Retain the original failure
and strict six-field comparison; no source fix has been applied or tested.

Closed row `022`, TRPO/MountainCar, retains a separate `ParentExecutionAfterChild`
refusal. Peer whole-process control review `bf143739…` joins the **10,435-byte**
whole parent report and selected process controls: the actual child returns
**ExitFailure 2** and reports a generic `NativeExecutionCandidate` refusal.
The precise failed criterion and scientific cause remain unproven. These controls
establish no learning-quality values, shared path-only cause, same PPO/MountainCar
or A2C/LunarLander failure, current device, replay or admission. Retain the original
failed attempt without retry or changed recipe, budget, bar or seed allocation.

Closed row `024`, TRPO/KeyDoorGrid, retains the public `LiveTimedOut` with
`ProductScenarioMissing "completed product-row evidence"`. Root control closure
`9750f6f8…` joins only the **3,380 + 193-byte** terminal/scheduler controls:
completion `Nothing`, cleanup issues `[]` and recorded placement release.
`CommandPublicationStarted` is a journal event, not an observed child launch,
PID, exit or native report. The separate six-source timeout/retention contract has
independent Source closure `f0e4f12d…`; its conditional `issued.cbor` path was
**UNSELECTED / UNPROBED** at the frozen **13:24 UTC** snapshot. Runner revalidation and criterion review precede native
reservation; reservation precedes native source/pin/process capture. No actual
cancellation site, process-leak, path-only or learning-quality cause is established.

A later bounded availability-control traversal for `024`, independently closed
under Root review `eb0316ca…`, observed `ENOENT` (**2**) at the exact `result`
component. The availability leaf metadata and body were not acquired, and no
other entries were searched. This is a scoped absence observation; it proves no
child launch/cancellation site, retention completion, raw presence, training
failure, OS cleanup or scientific cause.

Closed rows `025`–`030` add six public refusal stages under Root control closure
`f6b78a84…`: `026`, MaskablePPO/MountainCar, is `ParentExecutionAfterChild`;
MaskablePPO rows `025`, `027`, `028` and RecurrentPPO rows `029`, `030` are
`ParentExecutionEvaluation`. The exact **12** small controls total **22,700 bytes**;
all **26** retained control/proof members are independently joined. Each retains
completion `Nothing`, cleanup issues `[]` and recorded placement release. These
public stages establish no deeper child/PID/exit, witness-path, quality or budget
cause; deeper native/scientific evidence remains unselected.

The public-control batch through `037` retains Root reviews `fd26159e…`,
`d43521d2…` and `3fdd9985…` for `031`–`034`, and producer reviews `f7cf49b3…`,
`5751361c…` and `0f424ac4…` for `035`–`037`. RecurrentPPO/LunarLander (`031`),
DQN/CartPole (`033`), DQN/MountainCar (`034`), DQN/KeyDoorGrid (`035`) and
QR-DQN/CartPole and MountainCar (`036`–`037`) record `ParentExecutionEvaluation`;
RecurrentPPO/KeyDoorGrid (`032`) records `ParentExecutionAfterChild`. Each retains
completion `Nothing`, cleanup issues `[]` and a recorded placement-release event.
These public controls alone establish no deeper process, witness-path, quality or
cleanup cause.

For `032`, separately closed request/availability and retained-report reviews
`d2cd48f3…` / `d7f6feb7…`, with independent lexical review `c958d2c0…`, bind the
**10,534-byte** retained parent report. Its exact **3,551-character** spawn field
records `ProcessFailed` / `ExitFailure 2`; `LaunchDiagnostic` is `Nothing`.
The captured human-readable text reports a native canonical child-pipeline refusal
at `NativeExecutionCandidate`. That generic message establishes no exact failed
Candidate criterion or scientific cause. Request fields **7 / 8 / 11** remain
opaque and unparsed; serving-plan/path-namespace literals do not become native request,
loaded-identity, quality, budget-completion, cleanup or admission authority. No raw
stdio FILE join or nested scientific decoding is claimed by the lexical review.

The separately selected retained `032` outer and inner-control inspections are
Root-and-peer closed (`74b1c2eb…` / `ec4cc082…`). The **11,232-byte** outer array9
records `cohort-terminal`, ordinal **41**; its **10,524-byte** inner control records
child indices **0–4**, each with disposition **0** (`NativeChildCompleted`) and
**eight** ordered object references, **40** in total. These are coarse producer
controls; they establish no learning quality, completed budget, authenticated
publication, device truth, Candidate verdict or original **55-row** finally closure.

A separately selected **1,032-byte** retained wrapper records
`child0.device-observation`, ordinal **7**. Its **314-byte** payload records
`NativeDeviceReturned Just` and six device strings, including `linux-cpu` / `onednn`
(Root device proof `f2fc76ca…`; Root-and-peer closure `a13d0def…`).
The diagnostic records returned data only; it did not access an artifact or
compare expected witness fields. It proves neither attachment nor the exact
Candidate failure.

The separately reviewed Source closures (`8a209d48…` / `f1a445b6…`) keep Candidate
learning findings first. The selected modules retain detailed Candidate findings
in memory and expose no dedicated small persisted verdict; that is not a claim
about every imported caller or logger. Local Evidence attachment binds absent
provenance or rejects prohibited/unequal prior provenance; it does not compare an
expected backend, kernel, artifact identity or path.

The independently closed imported-helper Source review (`c0f97bab…`, **33** peer
verdicts) follows the conditional successful neural route: `strictArtifact`, then
the recorded refiner, then fresh Evidence with `StoredNeuralExecution Nothing`,
then Candidate attachment of the produced witness. This closes that selected
Source seam; it proves no actual `032` branch, loaded-code identity or failure
cause. The `MlpDevice` import remains unread. Neither coarse completion nor recorded
device fields establish the returned Candidate branch; no referenced object is
followed automatically and no model/training is rerun.

A separate one-target held proposal for `src/JitML/Product/Publisher/Native.hs`
(manifest `f77b8d6c…`; report `968ac18f…`; Root static review `235f2f96…`)
retains actual Candidate failure detail through the existing diagnostic capture API,
with fallback to the existing captured outer diagnostic, then the stage-only
message. Checks, attempts, refusal/success decisions and the asynchronous boundary
are unchanged. Root-and-peer static review is closed (`ddb94dba…`); the proposal remains **UNAPPLIED,
UNCOMPILED and UNTESTED**. That one-file proposal is part of the **19** file targets
now held. It supplies no retroactive cause for earlier controls, and absent
detailed failure text alone does not justify a larger claim read.

The separately selected `038` public controls are Root-and-peer closed
(`2c97eab6…`, **41** peer checks): two original controls totaling **3,758 bytes**
were read once. They record `QR-DQN/key-door-grid` and
`ParentExecutionEvaluation`; no deeper cause, child completion, OS cleanup state
or learning quality follows from that public stage.

Source review locates the public error emitter at
`src/JitML/Test/ProductScenarioRunner.hs:708–715`, which drops captured
parent/evaluation detail. A distinct one-file proposal (manifest `0fb59be3…`;
proposal `1110e027…`) preserves status, prefixes and qualification checks, preferring
captured nested diagnostics/refusals, then the parent fallback with finer stage.
It uses the existing diagnostic capture API and does not render the full report.
The evaluation-stage suffix appears whenever an evaluation report exists, even
without detail; the exact old stage-only text remains when evaluation and all
detail are absent. Root-and-peer static review is closed (`22e5f373…`). All **19** file targets, including raw-unit
cleanup, remain **HELD**; the Source proposals are **UNAPPLIED, UNCOMPILED and
UNTESTED**. Source control flow does not establish an actual failed-row cause.
After original terminal/finally and preservation, inspect actual failed-parent
retention/report evidence before deeper cause, fix or integration decisions.

Previous Source `75aad7e7…` / **603** adds only the minimum-16 comment clarification
to the validated ad8d correction. Actual public SourceDigest and fresh **110**
contracts return **0**; both complete **55-row** vectors remain unchanged. The
supported final-source native build returns **0 / 11.254410 s**, with signed CLI
`7929f007…` measured unchanged after the normal build. Real unfiltered Metal
returns **0 / 77.862621 s**, **29 / 29** (**62.71 s** body). Four new independent
prospective judgments materialize and install **56** exact criterion files from
profiles **14 / 5 / 14 / 15**; eight canonical CBOR records and actual public
four-scope FILE capture pass. All **280** historical files and Source603 remain
exact; both ignore policies retain the current source's complete criterion FILE
closure. The first private materializer refuses a dotted output slug before
creating a candidate; a hyphen-only fresh successor passes. Root's installation
preflight placeholder assertion also precedes any installer launch. Both failures
remain retained. The canonical image build returns **0 / 2,503.474540 s** and
exports `a4df5bbd12083d0374382fa0d3321a3c05eb896cc86a1b6d5723ad236fbe91fe`.
Raw monitor/outer **1** remains literal: the stable-row comparator rejects only
the old demo alias's digest display changing from none to its existing digest.
Independent read-only review accepts the intended local-tag move with all
**1,301** frozen inputs, **26** protected containers and **9** old immutable image
contents preserved. Two coherence harness failures remain retained: missing
baseline status before client creation, then folded package-field padding before
any helper GHC. The corrected same-client continuation returns **0**: all six
private GHC roles and both compiled source/program probes pass. All **34** actual
command receipts and **68** streams join; the earliest baked package, **27**
containers and protected HOST/image state remain exact. Installed CLI is
**234,190,880 bytes** / `b499522a…`. Its normal canonical build returns
**0 / 18.67 s** and strict full-file image/CLI comparison returns **0 / 1.16 s**.
Unfiltered negatives return **1**: **119** of **2,685** cases fail (**304.96 s**
body); CPU backends are **NotRun**. The failures are traced to synthetic
classification-fixture identities; the five-file correction above awaits its own
CPU validation. No later preservation failure is recorded. All remaining gates,
**540** training seeds and **2** tuning workflows stay open. The unchanged
image-build policy requires **32 GiB guest / 12 GiB HOST** at admission and
**12 GiB guest / 8 GiB HOST** during execution. Exact cleanup removes
**10,433** unused historical compiler objects and measures **5,822,672,896 bytes**
more Docker guest space, to **36,254,076,928 bytes**. Source603, selected56,
historical280, native CLI, snapshots, publication, 26 container projections,
nine images and eleven volumes remain exact; no host-space gain is claimed for
that operation. A later exact cleanup removes **8,024** older guest objects and
measures **4,444,327,936 bytes** more guest space. Separate HOST cleanup removes
**4,456** old objects and measures **2,802,896,896 bytes** more HOST space. Its raw
outer **1** remains retained: independent read-only reconciliation proves the
**236** APFS parent-directory link-count decreases equal **4,456** direct deleted
children, with other protected file/directory identities and source/data frames
exact. The earlier zero-delete refusal remains retained. Neither cleanup changes
runtime or model-validation status.
Two actual context transfers refuse an unreadable ignored diagnostic lock.
Literal Docker attestation exceptions restore directory pruning; the next
transfer returns **0** and exposes a separately Git-ignored frontend result file.
Docker exclusions now also cover the existing frontend ignore families.
Fresh context export matches all **1,301** paths and **26,459,944** bytes before
the canonical build. The actual native public wrong-substrate DOWN control A1
returns expected **2** with `explicit substrate conflicts with cluster publication`;
protected state and the production lease remain intact. This is one public refusal,
not the complete lifecycle fault suite. Native stopping-coordinate observers
compile and pass loader/signature checks only; no GET invocation is claimed.
The reviewed attempt ledger retains prior failed/incomplete and legacy runs and
predeclares distinct fresh MNIST5 and full55 work with producer-owned fixed seeds
and namespaces. Runtime allocation bindings remain pending; no old outcome may
be reused or spliced. No qualification or phase closure follows.

Intermediate Source `ad8d6ef4…` / **603** changes four C33 files: the layer-training
backend identity, supervised family-specific witness admission and their unit
and backend assertions. Classification uses exact projected-lane layer-training
identity; regression keeps exact MLP identity. Static implementation review
passes. Actual public SourceDigest confirmation and ordinary **110**-contract
export return **0**; both complete **55-row** vectors remain identical to C33.
All four renewed independent prospective criterion judgments are complete.
Canonical materialization, installation and source-bound readback remain held.
A canonical container docs check returns **0 / 9.064151 s**. The first full
container Haskell lint returns **1**
(**231.34 s**) on new unit-fixture formatting; targeted container formatting
returns **0**. Repeat full Haskell lint returns **0 / 241.428188 s**, with all
**603** source files exact before/after. Ordinary retained-DIST compilation of
the CLI, unit and backend targets returns **0 / 2,667.156152 s**. All **520**
resource observations clear the floors; Source603 remains exact and the owned
client exits naturally. The supported native build
returns **0 / 367.630509 s**; codesign verification returns **0** for the
**213,180,480-byte** signed CLI, whole SHA-256
`7929f007eff61448a7e170fee95a0e74ef850200301320044ae768b4758d8dd5`.
Unfiltered real Metal returns **0 / 112.580445 s**, **29 / 29** (**66.16 s** body),
including the new graph/MLP witness assertions. Source603 is exact before/after;
the signed CLI remains exact through Metal. This supplies no training or
qualification pass. Scoped qualification **21 / 21**, lifecycle **100 / 100**
and real CPU backends **42 / 42** now pass at ad8d. Exact actual listings prove
**21** and **100** membership before functional execution; bodies take **0.61 s**,
**3.28 s** and **3.31 s** respectively. All seven commands return **0**, all
fourteen streams join, **54** resource observations clear the floors, and
Source603 plus the **234,190,880-byte** CLI `b499522a…` remain exact. No abort
occurs. Auto-written CLI candidates are observed verbatim, not promoted. These
checks supply no full-unit, daemon, training or final-source standing claim.
The later comment-only final cut is `75aad7e7…`; its actual current-source
criterion/native/Metal results are recorded above. Image, remaining owned gates
and full55 qualification are still required.
Existing C33 receipts remain historical; no new journal, qualification or
admission is claimed. Scientific bars, recipes, budgets, work and seeds remain
unchanged.


Two scoped CPU harness attempts remain literal failures before functional
tests. The first readback returns **1** because it incorrectly restricts the
legitimate image-supplied `/usr/local/cuda/lib64` FFI directory to DIST. A fresh
readback distinguishes that exact observed CUDA directory from owned imports/
libraries and returns **0**, measuring canonical CLI **234,190,880 bytes**,
SHA-256 `b499522ae4362579102fa346c6682b2ca8c4b718b63e649eb079edd2c6386dd5`.
Its qualification listing returns **1** at Tasty option parsing: Cabal treats
the supplied single quotes literally. No functional case runs in either attempt.
The corrected double-quote transport subsequently passes the actual scoped
checks recorded above. The appended global `test-show-details: always` field is
reported unrecognized and ignored on the first listing; it supplies no output
or behavior-setting authority. The actual lists and all leaf results establish
the observed scopes. Future invocations use the original **112-byte** config.
No product source, assertion or training policy changes for these harness fixes. Private receipts
stay under ignored `.build/phase278-mac-validation/`; these are retained harness
failures, not product failures or qualification evidence.

Historical Source `c33dd96c…` / **603** changes only the two Cabal compiler settings
and a source-digest comment from `eff02fb7…`. The source algorithm, model recipes,
budgets and bars remain unchanged. A forced-unique-seed LLVM fixture reproduces
name-only symbol differences; `-fobject-determinism` makes its LLVM, object and
whole executable bytes equal. Ordinary and warning-flag pairs also match, while
`-fno-expose-internal-symbols` preserves the mismatch. All **12** compile/link
cases return **0**. This bounded fixture does not prove full-project identity.
Container Cabal formatting and targeted Fourmolu/HLint return **0**. Fresh typed
**110**-contract export returns **0**, with both complete **55-row** vectors exact;
independent reviews install **56** source-bound files, and public four-scope
FILE readback returns **0** with exact identities. Older **224** files remain
local and ignored. The literal canonical Docker build returns **0 / 2,532.85 s**
and exports immutable image
`2d3abb01ccbc2f53171c5dafb079ce8a55bfbc0754b33fef26722acf5ddb4ecf`.
Its image-local `check-code`, frontend bundle, Compose capability and export pass.
All **145** resource/input samples preserve the frozen **1,301** inputs;
all final preservation checks pass for the eleven existing containers, five
protected image references, native/helpers and retained evidence metadata.
A read-only preflight first returns **1** because `ps` renders the daemon start
time one second differently. That receipt remains failed. The corrected
preflight returns **0** using exact kernel PID/start ticks/boot identity matched
by two independent raw observations; the actual image build runs once.
A fresh image-owned client returns **0** across **21** outer stages and **11**
nested guest captures. Baked source603, current56 reviews, CLI, compiler, three
package databases and package8 remain exact across **5** direct-GHC helper
compilations and four read-only API coherence scopes. Installed and image-local
CLIs both contain **234,189,208 bytes**, SHA-256 `8e1d2a9d…`. HOST/native/helpers
and all eleven prior containers remain exact; the new client is retained as the
twelfth context. All five helper ELFs are copied back and whole-SHA checked.
This establishes baked-package/helper coherence, with no training or qualification.
The normal repository-root `cabal build -fcuda exe:jitml` returns **0** in
**1,981.353648 s**. Strict readback returns **0 / 2.095141 s**: installed and
canonical executables both contain **234,189,208 bytes**, whole SHA-256
`8e1d2a9db3db499e3c1f32e19ecf3a525d12b0d15ae65bb6ffeb25a7ed980a6f`.
All **151** raw receipts and **302** streams verify, with **130** resource samples.
Source, review, HOST, native and helper files, twelve contexts, images and selected
authority remain exact before/finally. That invocation establishes executable
identity. The original EFF whole-file comparison failure below remains failed.

Subsequent unfiltered current-source CPU negatives pass **2,683 / 2,683**
(**867.01 s** test body; **2,803.37 s** whole command including compilation).
The complete real CPU backend lane passes **42 / 42** (**3.41 s** test body;
**12.79 s** whole command). Captured HOST/source/review/helper, twelve-context,
image and selected-authority records match before/finally. A fresh read-only
canonical executable measurement still matches **234,189,208 bytes** /
`8e1d2a9d…`. Both CLI-written validation records are retained verbatim for
current Source `c33dd96c…` / **603**.

The supported current-source native build returns **0 / 1,663.630556 s**. The
unfiltered real Metal backend lane returns **0**, **29 / 29** (**62.82 s** body;
**82.156054 s** whole command), through the signed ARM64 Mach-O CLI containing
**213,179,248 bytes**, SHA-256
`860a60a86f179401976f4d0220278fe9df5e7ed7a31674bdb58e44ebc12448d7`.
All **18** driver receipts plus the outer receipt retain their **38** streams.
The fixed source603/current56/HOST1301/helpers18, twelve protected contexts,
old C0d, images, toolchain and selected-authority records remain exact; native
CLI/package outputs are the declared owned changes. Actual native9 and three
package-database observations are retained, and the new signed CLI stays exact
through Metal and finally. Independent review passes, and the Apple record is
promoted verbatim. These build/backend receipts establish no administrative
lease, bootstrap, daemon, lifecycle or five-run qualification result.

Separate native full55 and administrative-lease helpers then compile **0** using
the installed current library and its exact direct dependency unit IDs. All
**9** receipts and **18** streams verify; selected native9/three databases,
compiler, source603/current56/HOST1301/helper18 and signed CLI remain exact.
The initial generic-package administrative compile fails because its Aeson unit
differs from the library's; the private outer reader also uses the wrong receipt
path. Both failures remain literal. Fresh isolated exact-unit compiles pass with
unchanged helper sources. Full55 remains uninvoked; later administrative holder
execution is recorded below.

The exact **216** historical linked-test cleanup returns **0**. Guest availability
rises by **47,612,456,960 bytes**, to **85,164,957,696 bytes**, with **216** more
available inodes. All **36** historical CLIs and **37** shared libraries match
before/after, as do current HOST/native/helper files, eleven protected containers,
image catalogue, portable retention metadata and selected/failed snapshot guards.
The outer observer initially returns **1** because two Docker mount arrays change
order; a separate closed destination-keyed comparison proves every full mount
record equal. That observer failure remains literal; no cleanup is retried.
This supplies no model qualification, selected restore or lifecycle pass.

After native validation, a separate guarded discard removes exactly those **73**
unused historical CLIs/shared libraries. Full SHA and physical-file checks
precede every unlink; all **18** receipts and **36** streams return **0**.
After all held descriptors close, guest availability rises **14,063,349,760
bytes**, to **93,529,485,312 bytes**, with **73** additional inodes. Current
source/review/native9/three-database/helper, twelve-context, image and selected
snapshot guards stay exact. These obsolete derived bodies are deliberately
discarded; the earlier portable export does not archive them. A single bounded
filesystem trim then returns **0**: net HOST availability rises
**65,131,622,400 bytes**, from **50,206,593,024** to **115,338,215,424**;
backing-file allocation falls **65,229,242,368 bytes**. Guest availability stays
unchanged. The trim's **79,663,288,320-byte** discard report is a separate measure;
none of these figures is added to another scope. Boot/backing identities and all
three raw trim/observation receipts verify. Independent cleanup/trim reviews pass.

The current native administrative holder subsequently admits the selected
archives under the actual production HOST lease. Fresh external guards join
exactly the two stopped original CIDs to the Kind cluster label, their original
volumes, never-started read-only keepers and retained rootfs images. One Kind
delete returns **1** after removing both nodes: creation of the private bind-mounted
kubeconfig lock fails. No deletion is retried or relabeled as passing. All **23**
driver receipts and the outer receipt retain their outcomes; the final boundary
proves exactly **12 → 10** containers, no target cluster labels, keeper-only
original-volume references and unchanged other contexts, images, canonical
publication/kubeconfig, source/reviews/helpers and selected snapshot authority.
This is a reference/preservation check, not a new full PV payload readback.
Fresh post-delete `CHECK`, `FINISH` and `RELEASED` complete with holder exit **0**,
selected/source checks exact and the production claim absent. The initial
launcher EOF and preflight keeper-path errors remain failed local attempts.
Supported bootstrap already writes Kind's create-time kubeconfig inside the
container. The subsequent single current-source bootstrap returns **0** in
**1,028.083669 s**, reporting **97** completed steps. Production restores the
selected control-plane **12** and worker **352** records into fresh empty roots
before overlays and releases. Durable restore `complete`, live-readiness
publication with **8** ready components and the matching image/reconcile stamp
are retained.

The monitor remains **1**: its closed pre-abort fixed views differ only by the
new `jitml-demo@sha256:2d3abb01…` RepoDigest alias. Its local comparison allowed
the demo tag but omitted that digest alias. Late abort pauses only the two
verified new nodes; Compose and the retained bootstrap container exit **0**.
Two subsequent bulk commands return **0**: restore both restart policies, then
unpause both nodes. Their envelope retains **1** on raw mount-array order;
independent destination-keyed comparison proves every complete mount equal.
No mutation or bootstrap is retried. Fresh read-only closure preserves all
**13** contexts and fixed source/review/native/helper/image/snapshot guards;
both nodes retain their PIDs and start times. The observed pod set has **29**
Running/Ready and **3** Succeeded initialization/provisioning pods.

One bounded native read returns **0 / 6.687149 s**. All twelve canonical dataset
GETs have genuine successful process outcomes, HTTP **200** and exact expected
raw SHA across **629,581,277** bytes. Source and publication stay unchanged;
**9** resource samples record no abort and peak allocated output **629,829,632**
bytes below the **1 GiB** working cap. Independent readback passes before any
upload, repair or sentinel write at that observation. This establishes restored
dataset-byte survival, not normal down/up, worker/daemon proof, five-run
qualification or full55 execution.

A subsequent isolated **BEFORE** witness passes all **11** receipts and **22**
streams. One conditional MinIO PUT and GET match **74** raw bytes (`fed1ea47…`)
and the opaque ETag; one Pulsar publish returns message ID `CEcQADAA`. The
one-permit observer matches that ID/payload without ACK, NACK or unsubscribe.
The durable cursor's backlog is **0 → 1 → 1**, with no clients left attached.
Only the isolated `jitml-pv-probe-20261019t064000z` bucket/topic and `-retain`
subscription are used. These probe writes follow the earlier twelve dataset
reads. Supported normal CPU DOWN then returns **0 / 110.444255 s**, with bounded
outer **0**, no abort and both target nodes absent. Production quiesces the **18**
controller UIDs, verifies source and Linux scratch manifests for **12 + 375**
records, and selects generation `p1-1036972197663813` at epoch **0** before the
successful Kind deletion. The stopped publication and released claim are retained;
old generation/failed snapshots, original keeper-volume references, fixed
contexts, source and reviews remain exact. Supported normal UP then returns
**0 / 1,035.960171 s**, with bounded outer **0**, no abort and all **1,043**
resource samples safe. Fresh control-plane/worker nodes restore the selected
**12 + 375** records with complete portable metadata/hardlink equality before
PV overlays; pending and complete records bind the same generation/epoch/SHA
and actual fresh CIDs. The **8**-component live-readiness publication is ready.

AFTER twelve raw GETs return **0**, HTTP **200** and all expected whole SHAs
across **629,581,277** bytes, before any repair or upload. Four subsequent
AFTER commands return **0**: GET-only MinIO read retains the original **74**
bytes and opaque ETag, while Pulsar retains message ID `CEcQADAA` and payload.
The durable subscription has backlog **1** with no clients both before and after
the one-permit observer; no ACK, NACK or unsubscribe is sent. This proves that
isolated byte/message witness survived normal down/up. It supplies no standing
lifecycle test, full55, worker/daemon or qualification pass. Independent UP,
raw-GET and AFTER witness reviews pass; prepared focused controls remain unrun.

A separate isolated primitive fixture returns **1 / 10.69 s** after production
tar returns **2** and fills its **128 KiB** tmpfs. The harness requires an
English ENOSPC substring that tar does not emit; OS errno is unmeasured and
cancellation is **NotRun**. Source before/final manifests and the fifteen
protected contexts remain exact. A fresh corrected fixture then returns **0 / 14.268 s**:
tar **2** fills the isolated **128 KiB** tmpfs, and an independent one-byte write
returns actual ENOSPC **28**. One owned archive helper receives KILL;
start/wait return **137** after **61,440** partial bytes. All **32** receipts reconcile with their
expected outcomes; source before/final manifests and nineteen protected contexts
remain exact. These are isolated archive-primitive controls, with no public
lifecycle failure-edge or standing unit pass inferred.

A separate current-source focused100 attempt fails before compilation. Both
baked-package observations return **0** and match, but the `ghc-pkg` base-unit
query returns **1**: `cannot find package base-4.21.2.0-2d90`. Compilation and
tests are **NotRun**, with no current100 pass. The exact owned client is stopped
with actual **0**; a deprecated `--time` warning triggers a secondary output
guard, and the missing-ELF retention guard records secondary **NotRun**. An
isolated read-only query explicitly selecting `--global` resolves all **12**
unchanged unit IDs; that probe exits **0** and is removed. The corrected harness
remains held, with compilation/tests **NotRun**. No production defect or
current100 pass is inferred.

Pinned C33 CPU full55 acquisition completes its first real five-seed cohort:
row **000**, `mnist-shallow-mlp`, finishes all five actual training runs in
**331.470430 s**, then the CLI returns **2** and the Runner refuses qualification
with `qualification device witness backend mismatch`. The gate expects `onednn`;
the actual graph artifact reports `linux-cpu-onednn`. This production
backend-label contract mismatch makes full55 qualification impossible for this
generation. Budgets, executed work and scientific acceptance bars stay unchanged.
Row **001** had already started when the refusal was observed. **0** qualified
rows and no full55 journal are claimed. Corrective qualification requires a
fresh source-bound generation and complete new attempts, with no reuse or
splicing of these retained attempts. All **540** scheduled seed executions still
await accepted completion.

Operator settlement stops only the exact owned batch client with **0 / 20.197 s**.
Acquisition returns **137** after operator interruption; the outer retains
**1 / 586.806 s**. Complete before/final Source603, criterion56, CLI/helper,
**25** protected-context, **9** image, snapshot and publication views match,
with no later failures. Row **001** is interrupted; the remaining **53** rows
are **NotRun**. All completed/open physical attempts remain retained, with no
`SourceJournal`, `Lane` or admission. C33 gates remain pinned historical evidence;
the pending code correction requires fresh source-bound validation and supplies
no new pass. Scientific bars, training budgets, work and seeds remain unchanged.


The separate canonical container `jitml check-code` returns **0 / 2,162.904200 s**
with literal `check-code: ok`. The legitimate Linux build changes the shared
build-cache context; no post-build native-cache identity is claimed. This quality
result supplies no worker/daemon, lifecycle-survival, training or qualification evidence.

#### Prior EFF Validation

Source `eff02fb7…` / **603** changes only the backend custom-cache expected handle
path from `c4ebec2c…`, matching the production loader's existing cwd-relative
contract. Physical artifact, content, cold/warm and oneDNN assertions remain.
Private container formatting, repeated byte equality and HLint pass, as does
full container Haskell lint. Unfiltered CPU negatives return **0**, **2,683 /
2,683** in **873.68 s**; complete CPU backends return **0**, **42 / 42** in
**3.21 s**. All four before and four finally guards return **0**, preserving
source603, criterion168, native/helpers, ten original containers, image catalogue
and selected snapshot authority. The real Metal lane returns **0**, **29 / 29**
in **66.36 s**, with matching source/runtime/toolchain readbacks. Its initial
compilation failure cannot find `opt`; prepending the already installed,
GHC-compatible LLVM **19.1.7** directory supplies the documented toolchain path.
No source, code-generation flag or installed tool changes for that retry.
Independent raw receipt and stream-hash joins validate all three verbatim
structured records now retained under `attestations/validation/`. Current-source
criterion review installation and public four-scope readback also return **0**.
The canonical build completes **0** in **3,899.42 s**, including image-local
`check-code`, frontend and Compose checks, and exports immutable image
`acc0368da120fd0d87264afb6db099db2ee6b0e07d3e8a6a4ed21882bdc3d4d2`.
A fresh image-owned client returns **0** for all **21** stages and the outer
receipt: **603** source inputs, **56** review files and baked CLI
**237,658,304 bytes** / `18ef74c6…`,
compiler/package/helpers and snapshot programs match while HOST/original10
remain preserved. Canonical Compose at the repository root subsequently builds
`-fcuda` CLI **0** in **2,043.55 s**, but strict baked-CLI comparison returns **1**.
The actual dist CLI is **237,658,512 bytes** / `621a829a…`, versus baked
**237,658,304 bytes** / `18ef74c6…`: a **208-byte** size difference. All **154** raw
receipts and stream joins validate; before/finally preservation guards return
**0** with source, criteria, native/helpers, eleven protected containers, images
and selected authority exact. Diagnose this mismatch before daemon, worker or
lifecycle progression; no identity waiver or retry is claimed. Full55 acquisition
and qualification remain open; C4 outcomes retain their original scope.

The fixture-only `ca7a3f18…` source passes the whole checkpoint group **19 / 19**
and real Metal backends **29 / 29**. Its first full Haskell lint returns **1** for
three layout headers. The stable private layout passes container Fourmolu,
repeated byte equality and HLint, then is adopted as `c4ebec2c…` / **603**.
All other source inputs remain exact. Full Haskell lint passes on the stable
source. Its real Metal lane returns **0**, **29 / 29**, and unfiltered CPU
negatives return **0**, **2,683 / 2,683** in **871.10 s**. The complete CPU backend
lane returns **1**, **41 / 42**: the custom-cache test compares an absolute shared
temporary path with a project-relative path at `test/backends/Main.hs:868`.
The combined CPU envelope remains failed. All four before and four finally
guards return **0**, with source/criterion/native/helper files, original ten
containers, images and selected authority unchanged. Verbatim candidates and
failure streams remain local; no records are promoted. A repaired backend pass,
canonical image build and all remaining live/qualification gates remain open.

The earlier Source `57cf61d1…` / **603** unfiltered CPU negative-control gate
returns **1** after **864.90 s**: **5 / 2,683** tests fail and **2,678** pass.
The five fixtures read ambient stale publication; the complete CPU backend lane
is **NotRun** under fail-fast ordering. All guest, HOST and runtime finally
checks return **0**: source603, criterion168, native/helper files, image references
and all **10** existing containers retain their checked identities. The fresh
failure candidate and raw streams remain local; no old pass is promoted or
current-source gate declared passed.

A separate unfrozen native `O_NOATIME` readback returns **0** and matches all
**364** selected manifest records (**12** control-plane / **352** worker), including
**716,375,376** logical regular-file bytes and complete recorded metadata and
same-domain identities. Its wrapper retains an outer **1** for mount-array order;
independent destination-sorted comparison confirms unchanged node/keeper fields.
This is a point-in-time readback, not quiescence, administrative recovery or
supported down/up validation; the later administrative operation has its own proof.

Explicit Source `57cf61d1…` administrative preservation then completes **0**
under the production lifecycle lease. All **364** selected, frozen and stopped
PV records match, covering **716,375,376** logical bytes. All **47** original
native process identities terminate and both cgroups report populated **0**.
Both original containers remain retained, stopped with exit **137** and restart
policy `no`; rootfs images, full configurations, original volumes and the two
never-started read-only keepers remain available. All eight other containers,
selected/failed snapshots, archive hashes and source remain exact. Lease release
returns **0** and the claim is absent. No node removal, restore, bootstrap,
application recovery or normal down/up pass follows.

After the failed CPU window closes with preservation intact, separate unused
unshared build-cache cleanup returns **0** and removes **30** records. Measured
guest availability rises **22,182,195,200 bytes**, from **62,732,599,296** to
**84,914,794,496 bytes**; Docker's **29.35 GB** logical report is not the measured
filesystem delta. HOST availability decreases **5,431,296 bytes** across this
window. Source/criteria, selected/failed
snapshots, image catalogue and all ten container/configuration/state/mount
projections remain exact. A separate subsequent trim returns **0** and increases
measured macOS availability **22,164,873,216 bytes** (**82,697,932,800 →
104,862,806,016**); guest availability stays **84,910,493,696 bytes**. These
measurements are separate from Docker's logical sizes and the earlier trim.
Cleanup establishes no test or lifecycle pass.

Historical Source `4f593f2b…` / **586** passes the unfiltered CPU negative-control
gate **2,683 / 2,683** (**874.22 s** body) and complete CPU backends **42 / 42**.
Source `57cf61d1…` / **603** passes real Metal backends **29 / 29**
(**65.89 s** body), through the supported native CLI `0b9a2ef7…`.
Their actual structured validation records bind each lane executable and its
respective source. These gates supply no five-run
qualification, complete journal, current-worker or daemon result.

The reviewed **32-file** durability implementation is now applied to the working
tree. It includes concrete snapshot/store/backend integration, exact CLI/wrapper
targets, pending-restore refusal, evidence-free lifecycle transitions and
purge-owned snapshots. **100** clean-checkout controls pass across the protocol,
store/claim, target, purge, publication and wrapper groups. Real cross-domain
claim, helper ownership and isolated Compose cleanup probes pass in their stated
scopes. Container formatting, Haskell lint and file hygiene pass; the repaired
production CPU controls pass **100 / 100** with unchanged execution inputs.
The checkpoint retains an earlier unexplained wrapper exit 126 separately.
The supported host-native build passes without compiler warnings. The canonical
image build, supported application recovery and all final-source gates remain
pending; the prior source-bound records above are not relabelled for this changed
source.

An isolated real Docker snapshot-resource run on Source `15c6dbda…` archives
and extracts successfully, but its complete portable manifest comparison fails:
the restored `.` directory has a different nanosecond modification time. All
530 records, payload hashes, hardlink groups and other compared metadata match;
the read-only source remains unchanged. Adding `--overwrite-dir` to the same
`--keep-old-files` invocation fails with GNU tar's option-conflict error. Earlier
strict archive-identity failures remain unexplained and retained separately;
later passes do not repair or supersede them. Root metadata restoration and
fresh full conformance/fault checks remain required before application recovery.
The original nodes and PV trees are intact. At that failed fixture checkpoint,
no incident snapshot selection or original-node deletion had occurred.

The independently reviewed two-pass correction is applied as Source
`57cf61d1…` / **603**, changing only `PVSnapshotPrograms.hs`; the other **602**
inputs remain exact. Payload extraction retains `--keep-old-files`; a second
nonrecursive pass restores only the uniquely validated literal root directory.
Private actual comparisons pass all portable fields for the **18**-record
root-metadata fixture, **530**-record fixture, **352**-record worker backup and
**12**-record control-plane backup, including ownership, SGID/mode, ACLs/xattrs,
nanosecond mtime, sparse content and hardlink groups where present. Nonempty and
tampered-archive refusal checks pass. The original private bookkeeping exit **1**
remains retained alongside the separate successful readback continuation; all
**30** real-backup fixture commands return **0**. Container formatting and HLint
pass for the applied module. The supported native build passes without compiler
warnings, and explicit generated-doc production returns its expected unchanged
exit **3**. A fresh Haskell/native-package export returns **110** exact contracts;
both ordered **55-row** arrays remain identical and its source/package/helper
before/after identity window closes successfully. Final-source CPU and remaining
standing/live gates remain pending. These extraction results are not a supported
down/up pass.

A fresh Source `57cf61d1…` CPU lifecycle-control compile returns **0**, but the
actual run passes **99 / 100**. One stub-only CUDA-wrapper case expects the
fixture CLI's exit **17** and receives **2** at the Docker-info preflight.
That probe suppresses its underlying child error, so no cause or real
Docker/CUDA availability failure is established. All **603** source inputs,
the **39** selected HOST/guest inputs and **272** compiler/package files retain
their complete identities and hashes. The raw container comparison reports
false because its two mount rows reverse order; independent destination-sorted
comparison confirms unchanged identities, image, start time and mounts. The
original failed result remains literal and is not retried as a passing gate.

A separately declared guest-native filesystem acquisition compiles and passes
the same unchanged **100 / 100** CPU controls (**0.40 s** body), with fresh
overlayfs `/tmp` objects, executable and temporary fixture home. Source603,
selected HOST/guest39, compiler/package272 and executable before/after identities
and hashes remain exact. A predeclared shared/native diagnostic executes **512**
fresh stubs in each filesystem without error. It establishes no cause for the
earlier shared-filesystem failures, which remain unresolved; the native pass
does not waive or relabel them.

The four independently authored current-source criterion reviews are installed
as **52** exact DATA files from declared **13 / 4 / 13 / 14** artifact profiles.
All **44** original artifact joins and **8** canonical CBOR records are verified;
the create-only application preserves the old **116** DATA files. Fresh public
four-scope capture exits **0**, and its actual parsed result matches all expected
identities. Complete source603/native9/installed168/helper identities remain
exact across the closed capture window. No image, training or qualification
result follows from this criterion-data installation.

A root-owned production-API incident import fails **1** before selection: the
freshly copied worker archive's ctime changes during the strict complete-file
read. The failed generation retains its reservation and two archive files;
the claim is released, selection and restore marker remain absent, and no
original node/data or readiness publication changes. Independent diagnosis
matches Colima's inotify log for that exact file and timestamp to its
same-mode `chmod` forwarding. Its version-pinned implementation is recorded in
the [durability checkpoint](attestations/phase278-20261015-mac-validation/runtime-receipts/durable-lifecycle-implementation-validation/README.md).
The root-owned daemon-only stop succeeds after confirming that daemon has no
network-forwarding role or listeners. Fresh before/after checks retain the same
VM boot identity, Docker/Lima processes, all **7** running container identities
and states, public TCP observations, both configuration hashes and the live
canonical-build client. The inotify daemon is absent; its saved configuration
is unchanged and can re-enable it on a future normal VM start. No identity check
is relaxed or failed attempt promoted; a fresh current-source import remains
required at that checkpoint.

After the metadata mutator is stopped, a freshly compiled current-source helper
uses the same production reserve/copy/verify/stage/CAS/readback APIs and a new
exclusive generation. Root-owned preverification, import and independent
postverification each return **0**. The actual selected generation is
`incident-import-20261019t051500z`, with **207,487** selector bytes and SHA-256
`439b9059b3b4eaaca6f5da350cf601523bda940cb8cbd7028570b1ae4676fe88`.
Both archive and manifest bytes, private ownership/modes, epoch/reservation and
immutable selection readback match; the previous failed generation's **3** files
remain exact. The claim is released, restore marker is absent, readiness and
kubeconfig are unchanged, and neither original node is deleted or restored.
The control-plane CRI remains unavailable and unqualified. This is a verified
point-in-time incident backup import, not normal down/up or application recovery.

The separately reviewed incident keeper step now returns **0** under the actual
production lifecycle lease. Two actual never-started containers retain one exact
original anonymous `/var` volume each, read-only with no-copy and no network.
Under-lease post-inspection and independent after-release verification return
**0**. Both selected archives, all **7** generation files, the failed generation's
**3** files, original nodes/binds, **18** original controller UIDs at zero replicas,
publication and kubeconfig remain exact. The lease is released and the keepers
remain in `created` state. No original deletion, restore, bootstrap, application
resume or normal lifecycle qualification is inferred.

Exact compiler-only cleanup removes **66,713** old object/interface files from
**37** dated build copies in an inactive test client. Actual guest available
space increases by **25,770,172,416 bytes** to **42,845,106,176 bytes**. Independent
absence and preservation checks return **0**: all **9** container identities,
states, images and mounts, VM/Docker identities, selected/failed snapshot files,
original nodes and controller quiescence remain unchanged. No image/cache-chain
prune occurs. A first read-only guard fails before any unlink because its soft
descriptor limit is too low; the corrected guard raises only its own soft limit
within the unchanged hard limit, retains all held-directory checks and verifies
successfully before the single actual cleanup. Reclaimed storage establishes no
functional pass.

The separate current-source canonical image build subsequently completes **0**
in **2,811.68 s**, with `check-code: ok`, frontend bundling, Compose installation
and export complete. Independent root checks join both raw streams, the exact
command/result, all frozen **603** source, **168** criterion and **642** other
context inputs, and unchanged **9** container projections. Image `83d5b0d3…`
has a separate durable tag; its actual source/program/CLI/package/helper probe
remains pending. Docker reports **7,192,753,918 bytes** of arm64 content and
**19,452,313,600 bytes** unpacked. Two fresh node imports need at least
**57,585,102,332 bytes** including the **4 GiB** reserve, before other writes;
the final **16,431,992,832-byte** guest availability is insufficient.

A pre-cleanup preservation check then fails **1** because Docker no longer
resolves the previous `1588d8df…` image catalogue entry after the tag changes.
Existing container image identities and retained volumes remain present. Native
containerd retains the exact manifest/configuration and all **12** descriptor-sized
layer blobs; no fresh full-layer hash is claimed. The protected **5.738 GB** TAR
is a source snapshot and cannot restore an image catalogue entry. An independently
reviewed metadata-only OCI import then exits **0**, restoring the old image's
exact descriptor, configuration and root filesystem identities without copying
or unpacking layers. Both new image references, all **9** original container
projections and the closed **1,413-input** host window remain exact. The unchanged
full preservation verifier subsequently exits **1** at a Kubernetes API server
timeout while reading controller state; a separate bounded diagnostic exits
**124**. Neither result is a preservation pass. The separate compiler-only
cleanup then passes its independently reviewed physical noninterference envelope:
the unchanged guard removes exactly **37** static archives, absence verification
exits **0**, and both physical observations exit **0** with every checked record
equal. Actual guest available space increases by **8,799,813,632 bytes**, from
**16,432,496,640** to **25,232,310,272 bytes**; available inodes increase by **37**.
The selected allocation is **8,799,817,728 bytes**, distinct from the measured
filesystem delta. Source **603**, criterion **168**, all **1,413** context files,
native CLI/package/compiler files, original helpers, selected/failed snapshots,
authority files, all **9** containers, both never-started keepers and all checked
image references remain exact. These checks read no live PV tree or controller
state and do not replace the failed cluster preservation gate. Bootstrap still
needs separately checked capacity before admission.
An independent read-only scan hashes **5,128** files in old copied attestation
trees. The accepted merged binding and a fresh full-byte verification pass
before exactly **4,713** redundant copies are unlinked. Fresh absence and
retained-file verification pass; **415** counterparts preserve all **349** unique
hashes. Both physical observations pass with every protected record equal.
Measured guest availability increases **40,019,578,880 bytes**, from
**25,232,216,064** to **65,251,794,944 bytes**, with **4,713** additional available
inodes. This differs from the selected **40,019,591,168-byte** allocation total.
An online trim of unused filesystem blocks then exits **0** without changing
guest availability or protected resources. The backing disk's allocation falls
**64,553,230,336 bytes**; measured macOS available space increases
**64,538,238,976 bytes**, to **86,682,034,176 bytes**. No original node deletion or
restore follows, and no live lifecycle qualification is inferred.
Its first merged capture exits **1** before the candidate payload pass because
the guard rejects historical read-only mounts elsewhere under `/jitml`.
Native metadata verification and both physical observations exit **0**. The
actual **70-line** mount table contains **44** such mounts, with no overlap in
either direction against any of the **14** target roots. A separately reviewed
successor pins that entire table and rejects target-root overlap. Its fresh
capture passes, and the independently reviewed actual binding supplies the
subsequent verification and cleanup identity; the original failed capture
remains literal.

A fresh `83d5b0d3…` image-owned client completes baked-package and helper
coherence with **32** complete actual-zero receipts: **21** outer stages and
**11** guest commands, including **five** direct-GHC compilations. Its Linux CLI
is **237,658,304 bytes**, SHA `18ef74c6…`; both embedded snapshot-program
descriptors match the current source. Source **603**, criterion **168**, compiler,
package databases, loaders and CLI remain exact through the compiled probes.
The host's **1,413** files, **18** original helper files, earlier client package
and all **9** original container projections remain unchanged. The new client
has one read-only review-assets mount; it supplies no live HOST runtime,
qualification, worker, restore or CPU gate pass.

Two bounded read-only diagnostic samples retain the API health timeouts at both
the published endpoint and control-plane localhost. Etcd status and alarm-list
queries exit **0**; its applied Raft index matches the reported index and the
alarm list is empty. Guest clocks agree with host receipts, while component logs
end at **02:22 UTC**. API and etcd threads are observed in `pipe_write` with
blocking stderr pipes. A further bounded metadata observation confirms both
sampled ARM64 `write` syscalls target FD `2`; the corresponding read-capable
FD `15` belongs to each process's original containerd shim. The **28-process**,
**835-FD** observation reads no pipe payload and preserves all checked host/runtime
records. This narrows logging backpressure; why the shim readers stall and a
causal repair remain unproven. No service restart, pipe consumption, API/CRI
qualification or normal lifecycle pass is inferred.

A subsequent bounded two-shim observation passes with **13 / 14** threads and
stable FD `15` readers; it samples no blocked shim write or open operation.
Decoding previously unreported `read` calls in a separate finite observation
records shim `280` threads `284 / 2161` in read calls requesting **160** bytes
from FDs `3 / 24`.
That observation then exits **1** at its descriptor check before reporting a
target; all ten-container, host, protected-file and image checks remain exact.
The failed observation is retained, and neither reader targets nor a repair
are inferred from it.

The pre-adoption read-only CPU preflight on **2026-10-19 UTC** confirms
Source `4f593f2b…` / **586** on HOST and the existing image-owned client, installed
CLI `df1173ac…`, all **42** then-selected review files, the accepted package
files and three compiled helpers. The two real CPU Kind nodes are running, with
about **60.65 GB** available on their shared Docker backing filesystem. Existing
coordinator/demo pods still report the historical `b2e7…` image configuration;
current-worker admission therefore remains unproven. The subsequent supported
monitored CPU reconcile fails: CLI and transport both exit **1** during Kind's
control-plane image import with an EOF. Its containerd journal records a BoltDB
page assertion; no disk-floor breach, OOM kill or monitor cancellation was
observed. Guest helper inode changes fail a separate preservation comparison;
HOST helper identities and bytes remain exact. Runtime recovery, current-worker
admission, fresh twelve-object readback and fresh qualification remain open.
The first observer attempt fails on an incorrect private-record path and is
retained as failed; the corrected preflight passes. A supplemental capture
checks the actual four configuration paths, all absent in the client. No
bootstrap, training, journal or phase pass follows from these observations.
Raw evidence remains local under ignored `.build/phase278-mac-validation/`;
the [attestation retention policy](attestations/README.md) governs promotion.

Offline official bbolt validation reproduces the core metadata failure; its
two retained roots reach the same two zeroed pages, so a one-transaction
rollback does not repair the observed damage. The overlay database passes its
check. The failed restart loop is stopped. A live etcd snapshot passes official
snapshot inspection, and both node-local PV archives pass complete Linux scratch
restores with exact file content and restorable metadata. Original PV manifests
remain unchanged before/after capture. Platform writers are quiesced and both
nodes remain intact. The fresh twelve-dataset test refuses the incomplete
readiness publication; it is retained as a failure, without a storage or training
pass. A private lifecycle implementation passes finite compilation, protocol,
filesystem and backend controls. The real cross-domain probe disproves shared
`flock` serialization; an additive exclusive-directory claim passes both
directions. An isolated full-purge fixture exposes the missing container Compose
plugin, then verifies natural one-off completion and actual fixture service and
volume cleanup with the plugin installed. Canonical image
capability validation and supported application down/up remain open; see the
[implementation checkpoint](attestations/phase278-20261015-mac-validation/runtime-receipts/durable-lifecycle-implementation-validation/README.md).

Historical source `b8e4f896…` passes private **99-unit / 90-negative** controls,
real CPU **42 / 42** and Metal **29 / 29** backends, supported compilation/build,
idempotent generation and fresh frozen container docs/code quality. Genuine
backend candidates remain outside canonical validation. The `46a79d…` unfiltered
negative pass and full-unit **18** failures retain their historical scope. Other
owned gates, live bodies and qualification remain open; inventories do not replace
execution. Private `135b…` passes both **158**-leaf scopes; `2b5c…` retains its
362/365 unit failure and negative NotRun. Adopted `39547f58…` passes both
whole-365 focused scopes and Report's 2-unit/1-SL checks. The
[prepared evidence](attestations/phase278-20261015-mac-validation/runtime-receipts/native-prepared-validation/README.md)
also retains the constructor diagnostic, test-only style and descriptor-only
profile; no initialization, qualification or whole-standing-gate pass follows.
The supported native395 build and literal unchanged generation3 pass their
checks. The reviewed canonical sizing model fits the unchanged resource caps;
actual encoded capture remains separate. The bounded codec/projector now passes its genuine private **114** controls
in both suites; the source/identity/ownership evidence above retains all
intermediate compiler, fixture and harness failures. Concrete native producer,
physical replay and authenticated five-run qualification were still open at
that historical codec checkpoint. The 514-input diagnostic above now supplies actual
ARS acquisition and ten matching replays; final integrated authentication and
qualification remain open.

On 2026-10-17 UTC, private source `3dbde273…` / **577** inputs passes its
supported library/CLI/six-stanza build (**0 / 89.204 s**, no compiler warnings),
two byte-identical formatter check0 pairs and full HLint (**0 / 283.519 s**,
`No hints`). Actual inventories are **3,193 / 40 / 2,612 / 200 / 59 / 100**
unit/SL/negative/Integration/Daemon/backend leaves. The inventory
stage accepts exact old raw-byte recovery and **855** selected leaves per
unit/negative stanza. Enumeration supplies no body pass.

The actual unit body exits **1**: **852 / 855** pass and three fail
(**167.39 s** body). The failures are the cold taxonomy fixture's five-family
versus six-row count, a positive metadata label containing prohibited spaces,
and an unregistered ARS experiment that reaches the generic refusal before the
intended canonical binding check. The reviewed corrections retain the original
test cases and production policy: explicit six canonical rows/five algorithm
families, a valid ASCII label, and a different genuine canonical ARS experiment.
The corrections are included in the later unadopted source and are rerun in
the 926-case unit scope recorded below. The negative scope of **855**, focused
legacy **1** / registry **13**, new live bodies and that attempt's docs check
remain **NotRun**. Failed terminal `0378f5d8…` retains actual streams,
opened-process evidence, source/DIST bytes and clean preservation guards.

Later private source `2509f347…` / **586** reaches two exact formatter check0
pairs after one retained check100. Its supported library/CLI/six-stanza compiler
exits **0 / 1,506.562 s** with four genuine name-shadowing warnings. The first
strict DIST preservation exits **1** before the warning assertion, so the main
stage fails and its HLint, lists, inventory and bodies are **NotRun**. The final
second preservation exits **0**, retaining an exact **2,449**-entry tree with
**3,043,866,052** regular-file bytes. Read-only comparison finds one CLI mode
difference in the first copy (**0644** versus current/second **0755**), with all
file bytes matching; no temporal cause is inferred. The original failed copy
stays unchanged. Main terminal `a76f93e8…` remains unaccepted with clean
preservation guards; successful final copying does not upgrade its stage.

A separate read-only full HLint diagnosis on the same 2509 source exits
**1 / 220.568 s** with **16** hints, complete stdout and empty stderr.
Its diagnostic capture and preservation guards succeed; it supplies neither a
main-stage HLint pass nor permission to continue failed lists or bodies.
The combined candidate `4c9b4b68…` / **586** addresses four warning binders and
sixteen lint hints through equivalent, bounded changes across **11** files;
**575** source files stay exact to 2509. Actual formatting changes one test
record-update layout, producing source `69d98b4e…` / **586**. All test names,
assertions, wire, criteria, recipes and budgets remain.

The same owned run accepts prepare on `4c9b4b68…`; formatting produces
`69d98b4e…`, whose build and inventory stages are accepted.
The supported library/CLI/six-stanza compiler exits **0 / 641.403 s** with empty
stderr and no warnings; full HLint exits **0 / 259.026 s**, exactly `No hints`.
Both formatter checks exit 0 with identical complete source maps. All six
inventories recover their historical raw names/order exactly and establish the
**926** unit/negative scopes, legacy **1**, registry **13** and status **253**.
The unit body exits **1 / 194.450 s**: **925** cases pass and the genuine
supervised fixture's native-certificate attachment test fails on a demanded
poison certificate. The fourth stage and complete generation therefore fail.
Negative controls, focused extras, status and docs are **NotRun**; new live
bodies and the sole committed-CUDA status case remain outside this scope.
The final strict physical copy exits **0**, preserving **2,449** DIST entries
and **3,044,005,161** regular-file bytes. All preservation guards pass with
empty postflight errors. Failed terminal `d7761b84…` remains unaccepted;
accepted partial stages and exact retention do not upgrade the generation.

The next owned run accepts prepare on `f8269e4f…` / **586**; formatter layout
changes only JournalDerivedStatus, yielding stable source `cd5f424c…` / **586**.
All four write/check maps are exact. Supported library/CLI/six-stanza compilation
exits **0 / 635.374 s** without warnings; full HLint exits **0 / 214.025 s**,
exactly `No hints`. Exact six-list inventory stages pass with **3,273 / 40 /
2,683 / 200 / 59 / 100** leaves and unchanged historical raw names/order.
Both focused **926 / 926** bodies pass: unit **194.844944 s**, negative
**184.195849 s**. Focused legacy **1** then exits **1 / 10.655 s** at Main1703,
whose assertion expects the native reference/certificate refusal boundary; its
actual Left was not printed. Registry **13**, status **253** and docs are
**NotRun**. Final main manifest `6de3efbc…` retains **2,147** files totaling
**526,217,150** bytes; every member was independently rehashed. Controls remain unaccepted
with `AssertionError()` and empty postflight errors. Final strict physical copy
exits **0 / 25.689 s**, retaining **2,449** DIST entries and **3,044,217,582**
regular-file bytes. These partial passes do not make the complete generation pass.

Startup attempt `054217` remains separately retained in raw `6a930230…`: it
exits **1** before an owned output/project exists. No replacement success or
project generation is assigned to that failure. The earlier 69d98b **925 / 926**
failure and all its partial stages above remain unchanged.

Reviewed retry `91e58dcf…` / **586** changes only Main's legacy-refusal fixture:
isolated real runner/worker execution retains both missing-review/no-launch
and original native reference/certificate refusal boundaries. It is prospective
and unaccepted. Its actual new validation, final accepted source, adoption,
governed retention and native/helper transition remain pending.

A later owned run accepts prepare on `91e58dcf…` / **586**. Only Main's
formatter layout changes, producing stable `6dcab6c8…` / **586** with four exact
write/check maps and two check0 results. The supported build invocation exits
**1 / 36.957048 s** with exactly three GHC type errors and no warnings: Main's
fixture argv at 1704–1706 supplies String/FilePath where `subprocess` requires
`[Text]`. HLint, lists, inventory and controls are **NotRun**. This source
inherits neither the earlier cd5f focused passes nor its later legacy result.

The failed BUILD_LIST outer receipt exits **125 / 523.083106 s**, capture
complete. Its stage is unaccepted with `AssertionError()`, actual result null
and empty postflight errors. Final main manifest `722f7f2f…` retains **1,518**
files totaling **301,679,171** bytes, all independently rehashed. Terminal source
map `598c814e…` and source tar `5fa2bbb7…` preserve the actual complete 586 files.
Final strict physical copy exits **0 / 26.015910 s**, retaining **2,448** DIST
entries and **3,044,212,528** regular-file bytes. All preservation guards pass;
no failed generation, partial copy or receipt is deleted or normalized.

The reviewed `59872c11…` / **586** retry adapts only those three argv expressions:
pack the canonical executable/workdir paths and retain the digest as Text.
Original fixture assertions, worker body, names/order, criteria, budgets and
all gate scopes remain unchanged. It is prospective and unaccepted; new complete
validation, final accepted source, governed retention, adoption and native/helper
transition remain pending.

The later owned validation of `59872c11…` / **586** accepts prepare, build-list
and inventory. All four formatter maps are byte-exact to the reviewed candidate,
with two actual check0 results and no source formatting delta. The supported
compiler exits **0 / 224.309 s** without warnings; full HLint exits
**0 / 208.093 s** with no hints. All six raw inventories match their exact
expected scopes, including **3,273 / 40 / 2,683 / 200 / 59 / 100** leaves and
the unchanged focused selection of both **926** scopes, legacy **1**, registry
**13** and status **253**.

Both focused **926 / 926** bodies actually pass, unit **193.337799 s** and
negative **183.543273 s**, with original opened-process observations. Legacy
**1 / 1** passes in **14.842281 s** and registry **13 / 13** in **10.726872 s**;
these two short groups retain supported-CLI/exact-ELF FILE proof, not an
opened-process observation. Status253's supported invocation then exits
**1 / 10.083562 s** before any selected body: Cabal splits the test-options
pattern at the literal spaces in the excluded historical CUDA title, and Tasty
reports that the truncated pattern ending `&&!(/the` cannot be parsed. This is
a harness failure, not a status253 assertion failure or a CUDA test run. Its
253-name direct-ELF preselection and the historical CUDA exclusion remain
unchanged. The final shadow docs check is **NotRun**.

The failed controls outer receipt exits **125 / 869.328100 s**, capture
complete. Stage acceptance is false with `AssertionError()`, actual result null
and empty postflight errors. Final manifest `7079f7c4…` retains **2,316** files
and **568,525,528** bytes, independently rehashed in full. Source map
`19494584…` and tar `1ba598f0…` preserve all **586** actual source files.
Final strict physical copy exits **0 / 24.910728 s**; map `9a091aae…` retains
**2,449** DIST entries and **3,044,583,178** regular-file bytes. All ten actual
artifact FILEs, **2,157,971,922** bytes, also verify physically; all preservation
guards pass. No failed generation, partial copy or receipt is deleted or normalized.

The quoting/history9 harness successor remains prospective and unaccepted.
No source criterion, recipe, budget, test name or selected scope changes are
implied. Complete validation, governed retention, final-source adoption,
native/helper transition, review DATA/export and real qualification remain pending.

On 2026-10-17 UTC, the later owned `59872c11…` / **586** validation accepts all
four stages. Two formatter check0 results retain the same actual source;
supported compilation exits **0 / 226.523429 s** without warnings and full HLint
exits **0 / 214.061571 s** with no hints. All six complete raw inventories remain
**3,273 / 40 / 2,683 / 200 / 59 / 100** leaves. These inventories enumerate bodies;
they do not execute full stanzas.

Both selected **926 / 926** bodies actually pass, unit **194.020681 s** and
negative **183.150787 s**. Focused legacy **1 / 1** and registry **13 / 13** pass
in **14.904472 s / 10.151714 s**. Status **253 / 253** now actually passes in
**23.101061 s**, and the final shadow docs check exits **0 / 2.999652 s**.
The two **926** groups and status **253** retain opened-process observations; the two
short groups retain supported-CLI/exact-ELF FILE proof only. The single existing
committed-CUDA actual-journal body remains **NotRun**. No CUDA or full-stanza
pass follows from that scoped selection.

The current controls outer exits **0 / 928.815941 s**, capture complete. All four
stage results are accepted with no failure and empty postflight errors. Main
manifest `cdc7b33a…` retains **2,385** files and **589,565,944** bytes; the
independent Root decision `6c112cba…` records the actual accepted scope. Final
strict physical copy exits **0 / 29.386942 s** and preserves **2,449** DIST
entries / **3,044,580,813** regular bytes. Earlier failed generations, partial
copies and original receipts above remain unchanged; later success does not
replace their outcomes.

The subsequent standalone ordinary contract export also completes with no
failure or postflight error. Its direct GHC compile exits **0 / 9.724793 s**
without warnings; export exits **0 / 2.640913 s**. `contracts.json` `42ba51e7…`
contains the actual ordered full **55** CPU and full **55** Apple triples, **110** total,
with both lane digests. Export manifest `d1adffa6…` retains **229** files and
**121,866,420** bytes, binding the accepted source, original inputs/outputs,
compiler/ELF FILE lineage and preservation guards. Exported DATA is input for
independent semantic review; it does not itself approve a criterion or create
review selections, a qualification capability or a training result.

Independent source-bound criterion reviews now cover the actual complete **55**
ordered contracts in each lane. The supervised review `9a20b426…` and independent
peer `f0b36451…` assess the unchanged **11** supervised criteria and tuning metadata;
the selected native review `70aa0387…` preserves the original `fdabce0a…` review
and assesses all **43** native criteria with their finite and inherited-quality
limits. Four CPU/Apple supervised/native artifacts are independently selected in
`b0b0c136…`, alongside the separately pinned full **110** reviewed-input JSON
`8a8abc42…`. These criterion judgments supply no successful training outcome,
hardware execution, qualification or source adoption. Candidate materialization
and installation retain separate actual receipts.

The subsequent ordinary review candidate materialization completes with no
failure, interruption or postflight error. Its materialize-only body exits
**0 / 2.685594 s**; outer capture exits **0 / 472.857247 s**. Manifest
`1fc208b7…` retains **259** proof files / **122,614,261** bytes. Candidate manifest
`29de7594…` lists **35** ordinary files, or **36** raw files / **737,844** bytes
including that manifest. All four source/lane/scope selection and receipt pairs
bind the reviewed full **55** contracts per lane and original review artifacts;
the four identity records are derived ordinary metadata, with no raw identity
file. Independent CBOR check `beef245d…` confirms that DATA shape and binding.
Materialization neither installs the review DATA nor supplies source adoption,
registration, training, Store admission or qualification.

The original private `39547f58…` / **471** generation is now physically preserved
on HOST. The direct producer-to-receiver pipeline records both actual exits
**0** with capture complete; outer capture exits **0 / 489.385556 s**. The fresh
primary reference `18f326e3…` binds **471** source files, **1,995** DIST entries,
**10** artifacts and all **4** raw candidates. Readback records **2,343** regular
files / **2,672,777,879** bytes with separate HOST inodes. Final manifest
`fe9f5c47…` retains **221** proof files / **124,967,685** bytes and an accepted
result with no failure or postflight error. This preserves the historical
primary generation; it performs no source adoption or native/helper transition.

At this drafting checkpoint the integrated source is privately validated;
governed source adoption and review DATA installation remain separate future
steps. Native/helper still binds the historical `39547f58…` / **471** generation. Canonical
CPU/Apple qualification, complete journals, live CLI/daemon/backend gates and
standing full-stanza validation remain open. Review DATA remains an unadopted
candidate until the separately controlled installation.

The subsequent controlled installation now passes **0 / 39.268845 s**, completed
with no failure, postflight error or interruption. Actual manifest `d0c9c5fb…`
retains the exact **163-file** delta: **123** source, **8** documents and **32**
ordinary fixed review DATA files, comprising **104** additions and **59** replacements.
Source is the accepted `59872c11…` / **586**; governed byte archive `e939…` retains
the reviewed milestone. The supported native build then exits **0 / 904.103058 s**
without warnings and produces `cc5fa74c…` / **210,395,328** bytes. Its separate
docs generation exits **3 / 1.846002 s**, with empty stdout and the exact documented
`docs generate: no changes` stderr terminated by LF; no source or governed file changes. Native manifest `467fa8fd…`
and independent peer `44fc7d49…` retain that scope. Source remains **586** and the
**38,447-file** full-host snapshot remains exact around build/generation. Helper
state `006b8d49…` still binds historical `39547f58…` / **471**; rebind/sync is **NotRun**.
These installation/native milestones supply no bootstrap, dataset staging,
backend/live test, training, current journal or qualification pass.

The subsequent actual helper transition rebinds native `cc5fa74c…` and freshly
synchronizes the helper to adopted `59872c11…` / **586**. The supported CPU CLI
build exits **0**, with empty inner stderr and no warnings, producing `4699e46f…`.
Apple full55 and CPU diagnostic/full55/lane-registration direct GHC compiles
also exit **0**; these are compile/link results, not execution or qualification.
The actual owned backend lanes pass CPU **42 / 42** and Apple **29 / 29** on
this source. The unfiltered CPU negative gate on that earlier source exits **1**, with
**3 / 2,683** failed bodies (**858.50 s**). Its stale version expectation,
legacy-native reuse expectation and host-versus-neural diagnostic fixture each
have reviewed isolated corrections; their actual repaired-source results follow below.
Original failure streams and earlier Apple LLVM pre-body failure remain retained.
The [retained helper/gate receipt home](attestations/phase278-20261015-mac-validation/runtime-receipts/native-resolution586-helper-owned-gates-validation/README.md)
contains those original results. The later test-only source is `53ab7f12…` / **586**;
container formatting/fixed-point and scoped HLint pass after the recorded
initial HLint hint is corrected. Other **583** source inputs remain exact.
At that checkpoint new criterion DATA and stanza results were pending; no actual five-run
qualification, Store-loaded eleventh replay, complete current journal,
registration, owned daemon or remaining quality pass is inferred.

The actual repaired-source export retains all **110** original contracts and both
full55 digests unchanged. Four independently reviewed source/lane/scope records
materialize **32** canonical DATA files for `53ab7f12…` / **586** and are installed
after full byte and independent eight-CBOR checks. The old **32** review files
remain byte-exact. Actual current-source stanza validation is recorded next;
training and qualification remain open.

The repaired-source native build exits **0**, explicit generation returns its exact
unchanged **3**, and fresh CPU synchronization/build pass. All **3** scoped repaired
fixtures pass; the separate unfiltered CPU negative gate passes **2,683 / 2,683**
(**850.59 s** body), with expected rejected-fixture diagnostics retained. Current CPU
**42 / 42** and real Metal **29 / 29** backend gates pass. Independent review joins
each raw inner stream to its authentic current-source candidate. Apple/CPU-negative
execution overlapped; no serial or blanket immutable-cache claim is made. The
[current runtime receipt archive](attestations/phase278-20261015-mac-validation/runtime-receipts/source53ab-native-owned-gates-validation/README.md)
retains six exact views and both original manifests. No live daemon, actual current
five-run qualification, complete journal, registration or phase closure follows.

### Remaining Work


- **Source edits, review keying and the first reruns (10 November).** Three
  `src/` edits are built into image `fdb74c9d…` (it passes `jitml docs check` and
  `jitml check-code` in the build): `selectMiniBatch` replaces the whole-dataset
  `miniBatches` in `JitML.SL.Architecture`; `HeldOutExamples` stores rows as
  unboxed vectors behind pattern synonyms; the native-return quality-floor
  refusal now states the median and per-seed values. The source stamp changed to
  `0698180a…`. **Criterion DATA is keyed to the exact source stamp**
  (`CriterionReviewData.reviewRoot`), so the new stamp has no reviewed criterion
  DATA: every product row stops at once with `CriterionReviewMissingFile`. This
  also corrects the earlier claim that `criterion-reviews/` is unused: it is a
  required runtime gate input, and `.dockerignore` must keep it in the image even
  if Git stops tracking it (restored as one negation after the
  `attestations/**` exclusion; verified with a throwaway build). Independent
  review and reissue for the final source are still required before the complete
  gate and must not be self-attested. For readiness reruns only, a local copy of
  the `bca776a5…` tree re-keyed to the experimental stamp is bind-mounted from
  `.build/phase278-row-runs/cr-0698/`; it is never evidence. Findings: the
  tuning row at `-M2G` now exits **251** after about **30 s** (previously
  **8,353 s**) with only about **550 MB** residency but about **1.1 GB lost to
  fragmentation**; the faster update loop reaches the cohort-wide
  evaluation/array churn that previously took hours, so the allocation pattern
  there, not the dataset lists, is the open memory defect. The `tiny-imagenet-resnet50`
  and `PPO/mountain-car` reruns are in progress.

- **`PPO/mountain-car` per-seed result (10 November).** Rerun under the gate
  container limits (1,666 s, exit **2**) with the new diagnostics: ordered per-seed
  quality **[-154, -168, -158, -164, -163]**, whole-five median **-163.0** against
  the unchanged floor **-155** (target **-110** with slack **45**). Every seed
  improves from an initial exact median of **-200** (seed 4: **-124**) to between
  **-154** and **-168**, so the policy learns but stops about **8** return units
  short; one seed (-154) clears the floor alone. This is a convergence shortfall,
  not a pipeline failure; the next experiment is a controlled budget/learning
  curve study with bars, seeds and recipes unchanged except the already approved
  iteration budget.

- **`tiny-imagenet-resnet50` fixed and verified (11 November).** With the
  unboxed `HeldOutExamples` the row exits **0** and is `eligible` after
  **13,209 s** at the pinned **`-M2G`** under the gate container limits (image
  `fdb74c9d…`, re-keyed readiness reviews only). A further tuning edit bounds
  trial concurrency by the runtime capability count in
  `JitML.Tune.Catalog.mapConcurrentlyBounded` (cohort width and results are
  unchanged); it is verified by a targeted `hyperparameter-tuning` rerun, which
  fails within about 30 s if the heap still exhausts.

- **`hyperparameter-tuning` heap death: what is and is not established (11
  November).** On images `fdb74c9d…` and `427bed3d…` (stamp `ffc1e5b3…`, readiness
  reviews only) the row exits **251** with `Heap exhausted` at **`-M2G`** after
  **31-41 s**, with **61 GB** allocated, only **~500 MB** maximum residency and
  **~1.1 GB** reported lost to fragmentation. Gen-1 collections recur every
  0.1-0.3 s while live data oscillates **310 <-> 530 MB**, i.e. a dataset-sized
  (~210 MB) large array is allocated and freed per optimizer update. The previous
  image (`9a4e488c…`) survives the same window at **190-400 MB** live. Ruled out:
  dropping `-c` (still dies), trial concurrency (`experiments/mnist-tune.dhall`
  and the bounding edit in `mapConcurrentlyBounded` both give width 1), the
  held-out lists (not on this path). Not yet established: which allocation is
  ~210 MB per update (the device batch-gradient path
  `LayerGraphDevice.classifierBatchGradientDevice` and `graphAdamBatchStep` are
  the candidates) and why the new image's loop reaches the limit sooner than the
  old one. Next: allocation attribution (a profiled or info-table-mapped build, or
  an instrumented single-update harness), then an allocation-bounded update; a
  heap-budget change would be a pinned gate-recipe decision and is not assumed.

- **`hyperparameter-tuning` fixed and verified (11 November).** Root cause was
  mine: `selectMiniBatch` stopped visiting every example on the first update, so
  example feature vectors materialised batch by batch, interleaved with the
  ~200 MB per-update transient arrays, fragmenting the heap (3 GiB also failed:
  650 MB live, 1.9 GiB lost). `initialiseExactArchitectureTraining` now settles
  every train/validation feature vector once at trial initialisation (values
  unchanged). Image `0a7b530f…`, pinned **`-M2G`**, gate container limits: exit
  **0**, `eligible`, **1,005 s** (previously **13,793 s** with a larger heap),
  promoted artifact `3d8572ea…` identical to the earlier larger-heap run, **0 MiB**
  lost to fragmentation. Individually passing rows: **40 of 55**.

- **Per-seed diagnostics of learning refusals (11 November; readiness reruns on
  image `0a7b530f…`, re-keyed local reviews, not evidence).**
  `SAC/pendulum` (241 s): initial and final exact medians are equal to about five
  digits for every seed (e.g. -378.1126 -> -378.1129; -1046.65 -> -1046.18), so
  the served policy is effectively unchanged by training; seeds 0-1 already sit at
  the floor (-380) and seeds 2-4 at about -1000. The product step floor for this
  row is `continuousStepFloor "sac" "pendulum" = 2_000` against 50,000 for the
  other continuous rows, and a pendulum warm-start recipe exists, so the first
  hypothesis is a budget-starved update schedule (unverified). `A2C/lunar-lander`
  (462 s): per-seed final quality [252.6, 9.8, 30.6, 58.5, 72.7] from initial
  [-200, -178132, 252, -10, -225]; high variance, median 58.5 below the floor.
  `connect4`: final arena score does not exceed the initial observation for the
  served seed and fewer than three joint successes. These are algorithm/budget
  investigations, each needing a source or recipe change, a re-keyed readiness
  review, an image rebuild and a targeted rerun.

- **Per-row doctrine pass result (10 November).** The individual-row driver
  finished all 55 CPU rows in the CPU55 container lane (1 CPU, 4 GiB, no swap,
  256 pids, `-M2G`): 38 passed and 17 are unresolved. Ledger and logs are local
  under `.build/phase278-row-runs/`. Unresolved rows: `tiny-imagenet-resnet50`
  and `hyperparameter-tuning` (heap exhausted at `-M2G`); `TRPO/key-door-grid`
  (passed the 14,400 s row deadline with an empty log); and 14 learning
  refusals with unchanged bars (`NativeServingLearningRefusal`): `PPO/mountain-car`,
  `PPO/key-door-grid`, `A2C/lunar-lander`, `A2C/key-door-grid`,
  `MaskablePPO/mountain-car`, `MaskablePPO/key-door-grid`,
  `RecurrentPPO/mountain-car`, `RecurrentPPO/key-door-grid`,
  `QR-DQN/mountain-car`, `DQN/key-door-grid`, `SAC/pendulum`,
  `CrossQ/lunar-lander`, `connect4` and `hex`. Passing rows are not rerun until
  these are fixed. Bars, recipes and seeds stay unchanged. The complete gate
  stays the unchanged closing criterion and runs only after every row passes
  individually. Next: per-row remediation in the order memory, deadline, then
  learning, each proven by a targeted single-row rerun.
- **Apply the user’s updated resource policy.** On 8 November the user directed
  that low CPU headroom must no longer delay, pause or stop jitML. The governed
  `AGENTS.md` policy now makes CPU idle diagnostic only while retaining CPU
  quotas and memory, swap and disk safeguards. A successor operator variant
  passed local containment, low-idle handoff, automatic handoff, namespace
  and stream controls. Post-interruption recovery confirms the original twelve
  application objects and eight components match the pre-run summary
  (readback (`../.build/phase278-bca-f-recovery-readback-a/result.json`)); the
  original 120 cache users are unchanged and three known stopped users from the
  interrupted attempt are retained (inventory (`../.build/phase278-bca-f-recovery-cache-a/result.json`)).
  The local preservation frame also matches. Historical CPU thresholds
  below describe past attempts, not current authorization. The latest CPU55
  attempt ended after **3,160.8 s** with supervisor/guardian exit **125** and
  the VM stopped; a disappearing `/proc` entry was observed and the independent
  guardian saw peer EOF. The cause of the owner exit is not yet established.
  No complete qualification or phase closure is claimed.

  The successor obtained live binding and ran the complete CPU55 subtree for
  **52,357.9 s**; its CLI exited **1**, while the guardian exited **0** and
  reported no safety failure (supervisor (`../.build/phase278-bca-full55-g/runtime/result.json`),
  guardian (`../.build/phase278-bca-full55-g/runtime/guardian-result.json`),
  owner (`../.build/phase278-bca-full55-g/result-a.json`)). The test record reports
  60 failures and identifies a timeout in `cifar100-wide-resnet`. Those tests
  share the matrix aggregate acquisition; the failures do not establish 60
  independent row failures. The workflow timeout is four hours; the record does
  not establish why this row failed to finish within it. The successful earlier
  ViT five-run diagnostic used a **1-CPU** client, whereas this matrix caller
  was limited to **0.5 CPU**. That difference is a plausible contributor to the
  timeout, not proof of its cause or of convergence. Of **25,509** whole-run
  resource samples, **3,851** recorded caller memory at least 95% of its 4-GiB
  limit; that accounting alone does not prove memory pressure caused the timeout.
  The sampled host availability stayed at least **84%**, with zero swap. A
  metadata-only inventory of the retained attempt found four CIFAR-100 seed
  return and outcome files, at approximately **49–50-minute** intervals, and
  no final qualification file. The attempt marker is timestamped **03:03:56 UTC**
  and the fourth outcome **06:21:38 UTC**; the body ended about **07:03:57 UTC**.
  This supports a deadline/throughput explanation, but file presence alone
  establishes neither the individual outcomes' quality nor a completed fifth run.
  Seven preceding row directories each contain five seed-outcome files; those
  files alone are not a complete-matrix qualification or admission. All
  closing roles ran successfully, the
  before/after application readback summaries have identical hashes, and the
  protected comparison passed. The post-stop local frame matches source, image,
  approved hashes, records, criterion identities, native metadata and private
  trees. A subsequent bounded metadata-only cache inventory confirmed all
  **123** previously retained users unchanged and four inactive users from this
  run, for **127** total (inventory (`../.build/phase278-bca-g-recovery-cache-a/result.json`));
  it started no nodes or training, and stopped the named VM. Investigate the
  timeout and remaining retained state before selecting any subsequent qualification.
  A separate operator draft (`../.build/phase278-bca-full55-h/DRAFT_NOT_RUNNABLE`)
  explores the existing one-CPU numerical client slot while retaining the
  half-CPU lifecycle helpers. Its Python files parse, and synthetic checks pass
  **47** caller/host containment cases and **16** numerical quota/decoder and
  helper-isolation cases, plus **37** handoff, **11** automatic handoff,
  **6** compact-admission, **32** namespace and **5** stream-capture cases,
  without starting a VM or training. Bounded output checks cover six variants
  and four refusals. A prepared proposal (`../.build/phase278-bca-full55-h/preparation-result.json`)
  pins the current source, original contracts, local controls and 127-user
  baseline; the separate static binding preparation (`../.build/phase278-bca-full55-h/binding-preparation-a/result.json`)
  passed without starting a VM. A subsequent guarded startup found a missing
  execution-binding manifest before starting cluster nodes; the startup guard
  stopped the explicitly started VM successfully, and no training started
  (guard (`../.build/phase278-bca-full55-h/startup-guard-result.json`)).
  A fresh successor repeats the local controls, has **70** verified execution
  bindings and a successful local prelaunch frame matching the prior post-stop
  source and protected metadata (preparation (`../.build/phase278-bca-full55-i/binding-preparation-a/result.json`)).
  Its live readiness, binding and guardian probe passed, but the owner refused
  the numerical container before start: its creation command still requested
  **0.5 CPU** while the new guard expected **1 CPU**. The observed container
  remained in `created` state with no start timestamp. The guardian stopped
  the VM (supervisor (`../.build/phase278-bca-full55-i/runtime/result.json`),
  guardian (`../.build/phase278-bca-full55-i/runtime/guardian-result.json`));
  no numerical training started. The post-stop local frame matches the
  preowner source, image and protected metadata. Correct the actual creation
  command and test it before preparing a fresh successor. The subsequent
  metadata-only cache inventory (`../.build/phase278-bca-i-recovery-cache-a/result.json`)
  retained all **127** prior users unchanged and identified **3** inactive users
  from that attempt, for **130** total; the VM was stopped. A fresh operator
  now requests **1 CPU** in the actual numerical container creation arguments;
  its namespace control checks those arguments for all six roles and passes.
  The new static binding (`../.build/phase278-bca-full55-j/binding-preparation-a/result.json`)
  passes with the 130-user baseline, and the local prelaunch frame matches the
  preceding post-stop protected metadata. No live binding or training is claimed.
  Fresh live bindings and admission are not yet validated; it has no launch inputs and
  is not authority to run. No CPU admission or
  phase closure is claimed from this failed run.

- **Per-row runs expose two real failures (9 November).** With 13 of 55 rows
  passed individually (`mnist-*`, `fashion-mnist-*`, `cifar10-*`,
  `cifar100-wide-resnet` and the first RL rows), two rows fail and are retained
  literally in the ledger. **(1) `tiny-imagenet-resnet50`** exits **251** after
  **2,689 s**: training completes (15 epochs, test accuracy 0.041) and the process
  then reports `Heap exhausted` at the gate's **`-M2G`** per-process heap, so the
  post-training evaluation/publication step does not fit; this is a memory-fit
  defect, not a quality result, and any change to the heap budget or to that
  step's allocation must keep recipes, seeds and bars unchanged. **(2)
  `PPO/mountain-car`** exits **2** after **1,647 s** with
  `NativeServingLearningRefusal`: the whole-five median fails the unchanged
  quality floor (target **-110**, slack **45**) under the approved 300-iteration
  budget. This is the retained 28 October scientific refusal, still unresolved;
  the further convergence investigation the user already approved applies. Both
  fixes are source changes that re-key the source stamp, so they are made after
  the remaining rows finish, each verified by a targeted single-row rerun first
  (standards O), before one complete gate.

- **Decisions for the two row failures (9 November; unverified hypotheses).**
  `tiny-imagenet-resnet50` is fixed by reducing the post-training allocation, not
  by raising the pinned **`-M2G`** heap. Suspect: `runDeviceMnistTraining…` builds
  `tmHeldOutExamples` as `HeldOutClassification [([Double], Int)]` via
  `VU.toList` per held-out image (**12,288** values each; about **40 B** per boxed
  element, roughly **490 KB** per example), and the same boxed list feeds
  `RawClassificationEvaluation` in the publisher and receipt; an unboxed
  representation is the candidate fix. This is unmeasured: confirm peak residency
  with `+RTS -s` on a single-row run before and after. `PPO/mountain-car` gets a
  read-only analysis now and experiments after the cluster workload ends, because
  the compiler job is not run beside cluster-resident rows. Neither fix is applied
  yet; each is verified by a targeted single-row rerun before the complete gate.

- **Make version-controlled paths Windows-portable (9 November; standards
  [P](development_plan_standards.md#p-windows-portable-version-controlled-paths)).**
  A Windows checkout failed because **516** tracked paths, all under
  `attestations/phase278-20261015-mac-validation/criterion-reviews/`, were
  **179-249** characters repo-relative; no other tracked path exceeds **106**.
  `bootstrap/check-path-lengths.sh` now reports them. Both ignore files no longer
  admit that tree, so its fourteen source trees (including the current
  `bca776a5…` files) are local-only, and links into it became code spans. The
  human must run `git rm -r --cached
  DEVELOPMENT_PLAN/attestations/phase278-20261015-mac-validation/criterion-reviews`
  once; local copies stay. No tracked code or test names those source hashes and
  no tracked registration or journal requires them from a clean checkout. The
  source digest covers only `app`, `gen`, `src`, `test` and the cabal files, so
  none of this changes source **bca776a5… / 617** or the in-flight preparation.
  **Remaining:** before Phase 278 can claim criterion data is retained in a clean
  checkout, land a short-root layout (`reviewRoot` in `CriterionReviewData.hs`, its
  test constants, and regenerated selection/receipt data with new pinned
  identities, at most 160 characters per path). That is a source change and
  re-keys the source stamp, so it is sequenced with the next source change and the
  complete gate, not applied to this gate's frozen source. The literal Git/Docker
  retention check for the current criterion files is deferred to that layout.

- **Operate under the incremental doctrine; run `full55-m` stopped.** On 9
  November the user directed the doctrine above and the in-flight `full55-m`
  CPU55 attempt was stopped by SIGTERM after about **2.5 h** (launcher exit
  **143**), with the guardian retiring it and stopping the VM. It had completed
  `mnist-lenet` and `mnist-deep-mlp` (five seeds each) and was inside
  `fashion-mnist-resnet`. It is a retained interrupted attempt, not qualification.
  Remaining CPU55 work proceeds per row under the doctrine, starting with the
  known failing row `cifar100-wide-resnet`, then the other unrun rows, then the
  single complete gate.

- **Targeted rerun of the one known failure passes (9 November).** The single
  failing row `cifar100-wide-resnet` was rerun alone with
  `jitml internal train-and-publish-product-rows --linux-cpu --row
  cifar100-wide-resnet` in the gate's limits (**1 CPU / 4 GiB / no swap**, 256 pids,
  `-M2G -c -Fd1` RTS, original **14,400 s** row deadline): exit **0** in
  **7,208 s**, no OOM, manifest admitted. One earlier attempt exited 1 after 21 s
  when the MinIO edge was not yet ready after cluster restart; it is retained in
  the ledger. This is readiness evidence only, not gate evidence. The remaining
  54 rows now run individually (two single-CPU lanes, skipping any row already
  passed) from the ignored per-row ledger
  `.build/phase278-row-runs/ledger.jsonl`;
  the complete gate runs once afterward.

- **Record the `full55-j` interruption (9 November).** The CPU55 body ran
  **23,879 s** and was then killed (`colima-jitml start` exit **137**) when its
  Codex launcher session ended after a Codex usage-limit error (09:58Z) and the
  session was torn down (14:09Z). The guardian saw private peer EOF, exited
  **125**, and stopped the VM. This is an operator-session loss, not a test
  verdict: the last sample showed 86% host memory available, zero swap and zero
  node OOM events (result (`../.build/phase278-bca-full55-j/result-a.json`),
  guardian (`../.build/phase278-bca-full55-j/runtime/guardian-result.json`)).
  No outcome files from the run are present on the host, the issuer cannot resume
  a partial prefix, and no partial result is adopted. Qualification requires a
  fresh attempt launched from a session that survives the full duration.

- **Recover and requalify the interrupted current-source CPU55.** The current
  attempt's supervisor and guardian exit **125** after a host CPU sample of
  **24.55% idle** breached the 30% running reserve while numerical work was
  already paused. The owner was retired; no full CPU55 result or partial
  qualification is admitted. The local review (`../.build/phase278-bca-full55-b/postretirement-local-review.json`)
  verifies the selected local preservation frame. A later bounded original-data
  readback returned **12 objects / 629,581,277 bytes**, eight components, no
  rebaseline, and the same structured summary as before; the named VM was
  explicitly stopped. The subsequent guest runtime comparison (`../.build/phase278-bca-postinterrupt-frame-b/comparison.json`)
  verifies source, compiler artifacts, criteria, canonical records, context,
  images, volume identities and node configurations; node process timestamps
  changed during recovery, and the documented plan update is not claimed equal.
  Review resource supervision before the next genuine full qualification. Real Metal,
  Apple55, admission and final maintenance remain open.

- **Qualify full CPU55 after the certified current daemon pass.**
  Current source **bca776a5… /617**, canonical image **9a4e488c…** and installed
  CLI **ca2b9b2d…** pass supported unfiltered
  `jitml test jitml-daemon-lifecycle --linux-cpu`: **75/75**, CLI0 in
  **14,367.0353s**. All nine original environment/local/frame/DATA/body/closing
  roles pass0, with owner/guardian/supervisor0. The
  actual bounded closure (`../.build/phase278-bca-full-daemon-b/closure.json`)
  binds these completed invocations; the fresh post-stop frame and safe thaw
  verify all eight selected local domains,975 frozen references and two Root
  metadata files. Original before/after DATA summaries are identical:
  **12 objects /629,581,277 bytes**, with no reseed or rebaseline. Source,
  criterion20, all2237 original native metadata entries, private metadata,
  five existing canonical records and compiled artifacts retain their selected
  identities. No Haskell compile/relink occurs. Peak caller memory is
  **2,323,644,416 bytes** under0.5CPU/3GiB/no swap, with zero OOM events.
  The guardian records10,322 observations and minimum host CPU idle37.896%.
  The named **4CPU/16GiB/288GiB** VM is explicitly stopped after completion.

  The bounded post-daemon certification passes: all110 predecessor cache users
  remain exact, four stopped daemon helpers and one certification helper have
  verified provenance, and the115-user/four-group snapshot is retained. The six
  compiled software artifacts and package cache remain exact; the full60-case
  integration selection is listed without test execution. The guest verifies the
  completed daemon producer record and preserves the historical failed unit
  literally. Exact one-record canonical daemon adoption passes, retaining its
  predecessor and the other four canonical records. The first post-adoption
  verifier's strict whole-metadata equality fails on that intentional record
  replacement; the completed successor proves exactly that one path and its
  approved bytes/metadata changed. Source, criteria, native2237 and all remaining
  private metadata stay exact. The certification closure (`../.build/phase278-bca-post-daemon-certification-a/closure.json`)
  and adoption closure (`../.build/phase278-bca-post-daemon-certification-a/adoption-closure.json`)
  retain these actual scopes. All96 host samples preserve at least72.892% CPU
  idle,85% memory availability and zero swap; VM stop and safe thaw pass.
  The current run reuses the verified cached image, compiled artifacts and
  original capped nodes. Prior startup/disk/metadata/cache refusals remain literal
  in the continuation (`../.build/phase278-ppo-retention-fix-a/resume.json`),
  including the original pre-body failure and its exact retained helpers. The
  approved disk resize changes no CPU/RAM limit; original108 cache users remain
  represented in the certified115-user/four-group successor baseline, with
  exact provenance for the retained owned validation helpers.
  Do not repeat the completed daemon75, backend43, negative2712, compilation or
  image payload loading absent new evidence. Complete full CPU55 five-run
  cohorts, bounded CPU down/snapshot/DATA/native restoration, native build/real
  Metal/Apple55, FILE/replay/journals and final quality/documentation gates.
  The isolated current full CPU55 proposal now prepares the complete60-test/
  55-row selection with all110 ordered contracts and original cohorts, RTS,
  scientific deadlines and host budgets unchanged. Namespace32, handoff37,
  startup-observer11, output6+4 and stream-capture5 controls pass. The full caller
  retains0.5CPU/4GiB/no swap/2GiB per-process heap; the serial DATA helper uses
  64PIDs. Current source/artifact/criterion/canonical dependencies and cache115/
  four groups are explicit. The initial control-result filename and source-shape
  assertions remain retained refusals. This is
  source/control preparation (`../.build/phase278-bca-full55-a/preparation-result.json`),
  with no runnable inputs, VM startup, training or full working-set-fit claim.
  Current metadata prerequisite validation and48 direct containment controls now
  pass. They detect and correct the inherited owner-directory and DATA-observer
  PID references before any runtime action; the current daemon status is bound
  to its actual producer metadata. The retained warmup class/identity functions
  remain AST-exact, with explicit original numerical/hook/node-volume ownership.
  Complete current live binding, fresh cache/stopped-node/
  retained-stack admission, three full70%-idle guards, preowner preservation,
  actual guardian startup probe and final admission before the original full
  invocation. The first auxiliary observer refuses1 before VM/node/training start:
  the complete110,796-byte admission metadata exceeds its unchanged65,536-byte
  parser limit. All original nine roles remain NotRun. Fresh local preservation
  and frozen2Root/70docs/66runtime references pass0; VMStopped/safe thaw pass.
  Full observations are retained separately. A1,562-byte compact summary passes
  six actual replay/size-refusal controls without changing guard limits; fresh
  current metadata prerequisite bindingD passes0. Repeat fresh admission and
  startup with this representation. Fresh admission and explicit VM start pass,
  but retained startup refuses before either node starts because a protected
  cache user's metadata differs from the certified snapshot. The exact field is
  identified by a bounded read-only comparison: the exact owned certification
  helper's `HostConfig.Dns` changes from null to an empty list after Docker
  restart. All other fields and115 users/four volume records match. Preserve the
  literal difference. A prospective snapshot changes only that exact owned
  helper's observed DNS representation; four negative controls reject other
  DNS values, resource changes, other-user changes and removal. Fresh live cache
  comparison and successor admission remain required. A separate successor
  passes current metadata binding, namespace32, containment48, handoff37,
  observer11 and stream5 controls, with the original warmup primitives AST-exact.
  These controls start no VM or training and do not replace fresh live admission.
  The VM and owned startup observer are stopped; local eight-
  domain and frozen2Root/70docs/68runtime preservation pass. All nine CPU55 roles
  remain NotRun. Validate a successor against the diagnosed difference before a new admission.
  Phase278 remains Active; the human NVIDIA279 handoff follows its closure.

- **Complete scientific gates after the current negative and daemon passes.**
  Supported unfiltered `jitml test jitml-negative-controls --linux-cpu` now passes
  **2712/2712**, actual CLI/container0, on current bca617 runtime-cache image
  dc5162f6. Guest payload time800.799s and host controller time791.270s are distinct
  actual clock measurements. Source617, criterion20, CLI/library/four test
  executables and package cache remain exact; no Haskell compile/relink output.
  The full test uses1 CPU/6 GiB/no swap and a3-GiB heap, reaching2,148,438,016 bytes
  with zero limit/OOM events. The first same-cache1-GiB attempt fails1/5.819s:
  Cabal's ephemeral test target still invokes GHC, which panics on heap overflow.
  Retain that failure and the earlier configuration-change failure. Dry-run
  readiness does not prove the smaller compiler heap sufficient. AGENTS and the
  test policy now distinguish this full-test budget from small scoped checks and
  the cluster-running client slot. No training budget, contract or test deadline
  changes. All462 frozen references, three extra script bindings, two Root files,
  106 cache users/three volumes and five local domains verify. Across924 monitor
  observations, minimum CPU idle63.36%, memory available83%, swap0. VM explicitly
  stopped and safe thaw passes. The exact producer record is adopted afterwards,
  retaining the previous canonical record. Receipts remain under ignored
  `.build/phase278-strict-scalar-negative-controls-b/`. Current backend43 is reused.
  The subsequent current daemon75 and all nine roles now pass as recorded above.
  Its subsequent certification/adoption also passes. Keep canonical app image9a4e and current
  compiler cache roles explicit, preserve original12 DATA, derive image-proof
  counts from the current graph, and retain the lifecycle caller/helper limits.
  The daemon result supplies no scientific admission. Complete CPU55, native
  restoration, Metal/Apple55, FILE/replay/
  journals and final quality/docs gates. Phase278 remains Active.

- **Continue repaired-source runtime validation.** Current bca776a5/617 image
  9a4e488c passes the real supported `jitml test jitml-backends --linux-cpu`
  command:43/43 tests, actual CLI/container exit0 in30.215s. Source617,
  criterion20, installed/cached CLI, library, four test executables and package
  cache match before/after; no Haskell compilation or relinking occurs. The exact
  producer validation record is adopted after preservation/thaw, with its prior
  record retained locally. The1-CPU/3-GiB/no-swap container reaches3,221,225,472
  bytes and records978 limit events, with zero OOM events. All106 protected cache
  users/three volumes, five local domains,430 frozen references, two extra
  script bindings and two Root files verify. Minimum observed host idle is71.43%,
  memory available83%, swap0; the VM is explicitly stopped. The first wrapper
  fails before test invocation on relative criterion paths; the corrected wrapper
  succeeds. A first closure comparison fails on Docker Mounts list ordering;
  canonical per-destination comparison verifies exact preservation. Both failures
  remain recorded. Receipts live under ignored
  `.build/phase278-strict-scalar-runtime-engineering-a/`. The full current
  negative-control gate now passes as recorded above; next is the full daemon
  gate with all original closings. Full CPU55 and native/Metal/Apple55 qualification remain open; no
  scientific pass or full-phase closure follows from this backend result.

- **Complete current-source qualification after V's heap failure.** Preserve
  original session45247 exit1/7,368.5776s, literal CLI1, complete writer0/fsync,
  guardian0 and all eight surrounding checks0. No forced scientific retirement
  or caller OOM occurs; peak is3,526,426,624 bytes under4 GiB. Original12 DATA,
  all102 cache contracts/three volumes, the original closing comparisons and
  independent five-domain local preservation pass. The VM is stopped; all
  original supervision PIDs are absent and safe thaw verifies2 Root/70 document/
  90 runtime references. The bounded guest-side classification now identifies
  fashion-mnist-resnet shared acquisition and heap exhaustion under the configured
  2-GiB Haskell heap. Repeated framework failures are shared-resource observations,
  not55 independently failed executions. The diagnostic's actual half-CPU/512-MiB/
  no-swap/64-PID unit passes; no raw stream is exported or training/container
  started. Its first invocation's Python import collision is retained; isolated
  mode resolves it before the successful projection. Prior102 cache contracts and
  three volumes match; four new compiler-cache callers yield106 users, and all
  six V callers are inactive. Independent five-domain preservation and safe thaw
  pass, with minimum72.55% host CPU idle and explicit VM stop. Determine required
  live working set versus unintended retention before changing resource policy
  or rerunning. The bounded nontraining canonical-ResNet control now compiles
  only its new Main against the retained617 library and passes ten serial pilots.
  Loss/accuracy bits match at8/32/128 examples, with empty/shape error checks
  matching. At128 examples, held loss-result live heap falls from15,598,768 to
  1,457,368 bytes, and accuracy from15,597,840 to1,455,416 bytes. The old excess
  scales fourfold from32 to128 examples; strict scalar demand removes the retained
  forward tapes. No limit/OOM events occur; all106 cache contracts/three volumes
  and five local domains remain exact. VM stop and safe thaw pass. The production
  edit now forces each predicted class index/loss before the next example while
  retaining arithmetic, order and final reductions. Only Architecture.hs changes
  against the617 source manifest; the other616 files remain exact. The edited
  production module now passes container Fourmolu/HLint, direct compilation with
  the diagnostic Main and six synthetic regressions. Production loss/accuracy
  bits match pre-repair results at32/128 examples;128-example held loss/accuracy
  results are1,457,944/1,455,992 bytes. All eight jobs record zero limit/OOM events.
  The retained library is read-only throughout. All106 cache contracts/three
  volumes and five local domains match; VM stop and safe thaw pass. The initial
  617-only frame correctly refuses the edited source; a new local-preservation
  format explicitly binds the authorized Architecture overlay and retains all
  other source/private checks without fabricating a current source stamp.
  Coherent library/CLI/four-test compilation now passes in1,188.0373s. The
  canonical source-stamp API confirms **bca776a5… /617**, with rebuilt library and
  CLI, four verified test ELFs and matching installed CLI. A distinct retained
  compilation seed passes its default command under half-CPU/512-MiB/no-swap
  limits. Its metadata-only launch correction preserves identical filesystem
  layers. The earlier post-compile RTS/helper cleanup failure remains sealed;
  six fault-injection checks protect successful compilation on later failure.
  A byte-identical metadata alias accommodates this run's internal compiler-label
  typo without creating another invocation or changing its result. The1-CPU/
  6-GiB build records3,462 memory-ceiling events and zero OOM events. Separate
  sampled maxima for anonymous/file memory do not identify simultaneous or
  kernel-peak composition. Host CPU idle stays at least65.46%, memory availability
  83%, swap0. Cache106/three volumes and all five local domains remain exact;
  explicit VM stop,229 frozen-reference checks and safe thaw pass. Current build
  receipts remain under ignored `.build/phase278-strict-scalar-coherent-build-c/`.
  The current read-only DATA export now preserves both complete ordered55
  vectors exactly and leaves the library/CLI/four-test artifacts unchanged.
  Its bounded helper compiles only Main; no training or criterion files are
  written. Cache106/three volumes, all five local domains,244 frozen references
  and Root metadata checks pass; VM stop and safe thaw pass. Both independent
  reviewers accept all four prospective criterion scopes, with a validated-input
  limitation: malformed/partial scalars may observe different exception timing.
  Draft capsules retain the exact prior scientific11/43 subsets,55-row vectors,
  finite limits and original provenance; both independent assembly checks accept
  this criterion DATA only. Real typed planning/materialization and isolated
  production FILE capture pass for20 files; create-only host publication installs
  those exact bytes, with selectors last. Canonical production FILE capture then
  confirms all four expected identities. Original cache106/three volumes, all
  five local domains,308 frozen references and Root metadata remain exact; the
  VM is stopped and safe thaw passes. Literal Git and real Docker filter guards
  now retain all20 selected files and reject five controls. The first Docker
  guard admits three synthetic markers; its failure remains sealed. The corrected
  namespace deny plus exact leaf exceptions pass, with383 frozen references,
  Root metadata, all five local domains and cache106/three volumes exact. The
  VM is stopped after validation; no training or compilation runs in these
  criterion operations. The first current canonical plan/postproof passes; its
  real quality run fails1 because plan Closure Status has129 lines against the
  60-line cap. The prior body is retained below a linked historical heading and
  the current summary is reduced below the cap. Fresh canonical B then passes
  the maintained build/check-code/frontend/plugin stages in336.5345s, followed by
  real docs check and current source617/criterion20/library/CLI/four-test
  postproof. Image9a4e488c… is adopted as jitml:local, with the previous image
  retained under a separate tag. Its cache handoff reuses2,389 identical entries
  and copies six changed entries; no full recompilation or training occurs.
  Host CPU idle stays at least49.30%, memory availability83%, swap0. Original
  cache106/three volumes, all five local domains,420 frozen refs and Root metadata
  remain exact; the VM is stopped and safe thaw passes. Quality evidence covers
  those frozen B inputs; final maintenance checks follow later status updates.
  Complete current
  engineering gate bindings and full qualification.
  Compilation does not replace those gates. The synthetic mechanism proof
  establishes no full55 fit or convergence; cached617 passes do not validate the
  edit. Local control/repair receipts remain under ignored
  `.build/phase278-current4958-served-evaluation-retention-a/`.
  Preserve scientific contracts and do not adopt checkpoint prefixes.
  Reuse completed engineering evidence. Native resource
  fixtures do not authorize native compilation, Metal or Apple55 after this
  failed CPU prerequisite. Local sealed receipts remain under ignored
  `.build/phase278-current4958-full55-v/`. The retained U failure and handoff
  preparation below keep their historical scopes. U's
  original session16043 returns125 after the owned auxiliary observer's borrowed
  600-second startup deadline expires. The actual launcher handle uses `started`;
  the handoff expected `started_monotonic`, and no handoff marker was written.
  The observer stops only the named jitml VM. This is an orchestration failure,
  not evidence that the2-GiB scientific candidate failed. Preserve original
  owner1/guardian125, all four before-roles0, body `UnsafeIncomplete`, all four
  after-roles `NotRun`, and unobserved scientific exit/convergence. Last successful
  caller counters show1,918,136,320-byte peak and zero limit/OOM events; partial
  observation cannot establish memory fit. VMStopped, absent original host
  supervisors/writer, independent five-domain local preservation and safe thaw
  of2 Root/70 document/77 runtime pins pass; missing guest/DATA-after roles are
  not reconstructed. The new automatic observer accepts the actual handle schema,
  treats incomplete handoff as pending while checking unchanged host reserves,
  and bounds startup by its admitted stages (1,380 seconds). It changes no
  scientific deadline, five-second guardian lease or resource budget. Its37
  validator controls and11 observer-loop controls pass using owned non-training
  local fixtures, including delayed/partial records, automatic transfer with the
  fixture guardian still alive, wrong-schema recovery, bounded timeout, reserve
  failures and bounded input reads. These fixtures do not constitute real
  qualification or hardware admission. Recheck actual retained caller/cache
  continuity after U, then fresh successor admission, actual guardian probe and
  automatic handoff before relying on another full55. Original U sources and
  receipts remain immutable. Local operational evidence lives under ignored
  `.build/phase278-current4958-full55-u/` and
  `.build/phase278-current4958-lifecycle-handoff-control-a/`.
  The hardened successor lives under
  `.build/phase278-current4958-lifecycle-handoff-control-b/`; its37 validator and11
  observer-loop controls also reject non-object JSON as pending. The original
  fixture's timestamp-order refusal remains literal; the corrected fixture
  restores its original start without changing production supervision semantics.
  V's core/observer source preparation and32 namespace/API controls pass without
  training at that preparation cutoff; V later completes lifecycle binding and
  automatic handoff before its ordinary qualification failure above. A finite metadata-only post-U
  interval now verifies all99 prior cache contracts exactly and accounts for the
  three new U cache users. Their original creation comparison fails literally:
  `Dns` changes from null to an empty list and `OomKillDisable` from false to null.
  The new callers' first actual post-shutdown baseline records these differences;
  all remaining configuration, limits, image and mounts match creation metadata.
  All102 retained contracts match exactly across the new before/after interval.
  The whole55 caller is exited137 with `OOMKilled=false`; this is container
  metadata after VM shutdown, not an observed scientific CLI exit. Node identities,
  limits and mounts remain exact and both nodes stay stopped. The finite host
  guard returns0 with minimum73.18% CPU idle. Explicit VM stop, strict five-domain
  local preservation and safe thaw of225 public references/two Root metadata
  identities pass. No node, training or compiler is started. This later interval
  supplies no missing original after-role. Reuse its102-user baseline, then obtain
  fresh CLI/library/four-ELF proof, current lifecycle binding and actual guardian
  admission before a successor qualification. Evidence remains local under
  `.build/phase278-current4958-post-U-continuity-a/`.
  Fresh post-U artifact revalidation now passes0/4.8807s: two serial read-only
  half-core/3-GiB/no-swap helpers verify the CLI, library, four test ELFs and exact
  selected Cabal component bindings, then both are retired and removed. All102
  cache contracts and five raw local domains remain exact; minimum host idle is
  68.75%, VM stop and safe thaw of229 public references/two Root metadata identities
  pass. No precondition, compiler or training is repeated. The first closure
  validator's raw Mounts-order comparison failure is retained; the existing
  canonical contract comparison passes without dropping any field. V lifecycle102
  source preparation,14 archived node-metadata fault controls and its proposed-input
  audit pass, retaining all54 prior required results and62 actual-zero results in
  total. The scientific policy is byte-identical to U. V later completes102
  hardware continuity, readiness, exact binding and real guardian/automatic
  handoff; these no longer remain unrun. Local artifact evidence is under
  `.build/phase278-current4958-post-U-artifact-revalidation-a/`.
- **Remediate T's aggregate caller-memory failure before fresh qualification.**
  Preserve original session52418's **125 / 30,753.2994 s**, owner-9 with missing
  owner result, complete55 `UnsafeIncomplete`, recovered original CLI exit1 and
  writer0/fsync, unverified convergence and all four original after-roles `NotRun`. The original numerical query's OOM
  refusal is now joined to retained kernel history for the exact caller: the
  kernel kills `jitml` PID1312708 at3.326-GiB RSS, while the integration runner
  holds0.628-GiB RSS alongside another `jitml`, Cabal and two Python processes.
  Anonymous memory is4,269,678,592 bytes, file memory53,248 bytes, and delayed-free
  counters zero. Do not sum shared RSS as unique physical memory or infer live
  heap from RSS. The3-GiB per-process heap allowance does not fit this aggregate
 4-GiB family. Host CPU idle68.26%, memory availability87% and zero swap distinguish
  this from host saturation. Retained CPU accounting measures14,903 seconds over
 30,753 wall seconds, about0.485 of one core against the0.5-core quota; completed
  safety holds total about1,028 seconds. This explains elapsed time without
  proving row progress.
  The diagnostic starts no containers or training. Its fresh before/after local
  comparison passes all five domains, including native2237/private620 metadata;
 144 frozen public references and two Root metadata/byte identities remain exact
  before safe thaw. The VM is explicitly stopped. Earlier diagnostic refusals
  remain literal: the128-MiB diagnostic address-space cap prevents the Go Docker
  client from reserving virtual memory and also prevents journal mapping.
  Host Docker metadata checks and a separately bounded512-MiB/half-core kernel
  reader retrieve the exact OOM record. Keep original T receipts immutable and
  retain the distinction between later diagnosis and original missing after-roles.
  A guest-only canonical-label projection identifies `cifar10-resnet56` as the
  shared acquisition failure. All55 framework row tests consume one shared
  acquisition; repeated framework failure labels are not55 independent scientific
  failures or completion evidence. The reader verifies actual half-core/512-MiB/
  no-swap/64-PID limits before inspecting the retained capture, returns no raw
  transcript or metrics, and starts no training. Its fresh interval preserves all
  five domains and frozen Root/docs/runtime; the VM is stopped. The stop command's
  terminal exit is unobserved because its later tool handle is unavailable;
  stopped inventory and independent preservation remain actual evidence.
  Target that supervised path's aggregate memory use before another full55.
  The2-GiB per-process heap candidate preserves scientific source, recipes,
  work, outcomes, deadlines and caller/VM budgets. Its real reused production
  freshness/pinning/revalidation control passes **0 / 14.1973 s**, with byte-verified
  precompiled helper reuse,1,103,134,720-byte container peak and zero memory-limit,
  OOM or kill counters. No compilation or training occurs. CLI/library/four-ELF
  identity passes before/after, as do all99 retained cache-user contracts/three
  volumes and all five raw local domains. The VM is stopped and safe thaw passes.
  U core preparation preserves the protocol modulo its task coordinate, changes
  only the policy's RTS heap maximum, and passes32 namespace/API-retention cases.
  U's current99 stopped-node/cache continuity, readiness, exact binding,
  fresh frozen/local baselines and actual guardian/final launch checks pass on
  their original scope. U's subsequent interruption is retained above. Prepare
  fresh successor continuity/admission after the monitor repair before another
  full55. The precondition control cannot prove scientific
  fit; a smaller heap may instead expose heap exhaustion. No automatic retry,
  standalone memory-only training, scientific reduction or VM-budget increase
  is admitted.
  Current96 cache/node/volume continuity, warm readiness, binding and the
  independent guardian probe all pass before T's original launch; retain those
  literal scopes. Diagnose the aggregate scientific working set without
  retraining or relaxing work, recipes, seeds, bars, outcomes, served index0,
  deadlines or host reserves. The finite numerical-only CPU recovery control
  remains0/295.9742s with freeze/fresh recheck within5s, three-Ready resume,
  capture/fsync/retirement and original DATA/cache/local preservation; its
  small fixture does not prove scientific memory fit. The earlier fresh
  CLI/library/four-ELF proof remains pre-T evidence; T's artifact-after scope
  is unobserved. Keep the VM stopped until a separately bounded diagnostic
  step has fresh host admission. No automatic retry or prefix adoption.
- **Qualify the complete CPU55 after memory-fit admission.** Execute one genuinely
  fresh full55 ProductScenario selection, including inventory/aggregate assertions
  and every original before/after preservation and full12 DATA operation. The
  failed configuration used **0.5 CPU / 4 GiB / no swap** and a **3-GiB per-process
  heap** with compaction; those separate heaps did not establish joint container
  fit. The measured eager-return/external-reader correction preserves these
  limits, but its actual coupled scientific fit must pass in the existing VM/cluster/host budget and
  preserve numerical-only suspension, finite process/output budgets, original
  row deadlines, **30%** CPU reserve, **40%** memory reserve and zero swap.
  Preserve original work, recipes, seeds, bars, five outcomes and served index0;
  no prefix splicing, automatic retraining or standalone memory-only training.
- **Admit qualifying CPU evidence through production APIs.** Prove exact portable
  closure, served-byte recomputation, Store/replay and authenticated qualification/
  journal joins before the current compiled caller's typed plan/materialize/
  readmission with selector last. Preserve every failed attempt and the literal
  failed full-unit record; a compiler, filtered control or metadata-only result
  supplies no missing scientific/admission authority.
- **Establish current Apple context after CPU admission.** Use supported bounded
  CPU shutdown/snapshot retention and readback, explicit named-VM stop and verified
  native2237 restoration. Build/certify current native CLI and evidence helper,
  bind source617/current110/selected20 criteria, prove real Metal availability and
  verify all12 original dataset objects (**629,581,277 bytes**) in Apple context.
  Native restoration/build uses the stopped VM; genuine Apple platform validation
  then needs a separately admitted, explicitly started named VM with the mac16
  profile. Admit combined VM/node/helper and native-process budgets before that
  stage. Compose limits do not constrain a native bootstrap CLI.
  Historical Source605 preparation and CPU context are not current Apple evidence.
- **Qualify and admit Apple55.** Complete real Metal backend validation and the
  original full55/five-run/index0/Store/replay/journal and typed lane admission.
  Admit a separate native CPU/heap/RSS/output and host-pressure supervision budget
  before long host execution; VM/container limits do not constrain native Metal.
  The prepared host-only reader's real probe and query-retirement controls validate
  that component only. Existing native spawn/identity/capture and codec preflight
  checks do not constitute aggregate OS-resource enforcement; preserve their
  scientific execution semantics while validating the external operator.
  Retain every failure and keep scientific allocations and acceptance unchanged.
- **Complete owned FILE and standing evidence.** Through production FILE loaders
  verify Apple execution, both supervised/native criterion contexts and live
  GenericRL daemon context against their original admitted source epochs. Curate
  the exact selected portable qualification/registration/gate closure and retain
  all failed full-unit and historical attempt evidence.
- **Finish current documentation and quality validation.** Align governed and
  generated docs; run container docs status/check and check-code, the three named
  phasing guards and zero backward/dual-accelerator/missing-gate/aggregation scan
  arrays. After native restoration, use a verified derived image or a separately
  serialized Linux transition; avoid unreviewed CPU Cabal writes over native state.
- **Close Phase278 only on its complete evidence.** Every retained owned
  obligation above must pass before marking Done and handing NVIDIA279 to the
  human. Phase280 owns unchanged full CPU unit/integration and three-lane
  aggregation; Phase285 owns standalone convergence. They are downstream owners,
  not additional upstream gates for this phase.

### Retained previous remaining-work narrative

The following records retain earlier source scopes and decisions. The current
remaining obligations are listed above.

- **Validate actual numerical Job and process admission.** Retained
  **225a927a… / 617**, canonical image **63961359…**, completes helper engineering,
  criterion reviews/DATA and CPU negatives **2,711 / 2,711** plus real backends
  **43 / 43**. Its cached recovery/readback, quiet **4 / 4** observation and real
  environment check **0 / 11.3685 s** pass: owner/guardian **0**, exact live
  context/source/cache and **4 / 4** running-caller cycles, worst age
  **2.8698 s < 5 s**. Both reviewers reconcile that prerequisite scope.
  The exact focused placement returns **1 / 704.7821 s** with its Pod observed
  Pending/Unschedulable; owner/guardian **0**, no forced cleanup, guest postcheck
  **0**, compiled artifacts exact. Caller peak is **1,450,348,544 bytes**, with
  zero memory-limit/OOM events; minimum host idle **56.55%**, no new node OOM.
  The worker has only **25m CPU / about 910 MiB** request headroom against the
  unchanged **250m / 1-GiB requests; 1-CPU / 1536-MiB limits**. Both reviewers
  independently identify the omitted Pulsar `initContainer.resources` overlay:
  ordinary init requests retain **100m / 256 MiB** in effective Pod reservations.
  Current **92b7eec1… / 617** narrows the correction to exactly four StatefulSets:
  the authenticated prepared chart redirects six equal-length resource references
  to typed `statefulInit` **25m / 64-MiB** requests and **250m / 512-MiB** limits.
  Initialization Job templates keep their original bounded fields and remain in
  Helm's target; no adoption/deletion/reinitialization or new lifecycle API applies.
  All **614** other original source rows remain exact. Application code compiles
  at Source48 **0 / 79.0497 s**; Source92 changes only its test fixture to remove
  rejected partial functions, and actual Cabal dry-run/build reports up to date
  with **616** other rows and compiled bytes/file frames exact. Fresh formatting,
  **70 / 70** scoped controls, complete **110** contract equality and actual pinned
  Helm install/upgrade comparisons pass. Both whole initialization Job targets,
  all non-resource StatefulSet fields and every other tar byte/header/padding
  match the retained225 prepared archive/resource overlay. Four test components
  relink **0 / 142.9776 s**, without app rewrite, large unit Main or training.
  Effective old limits supplied by the unchanged LimitRange remain **250m /
  512 MiB**. Rendered worker savings are **225m / 576 MiB**; this proves prospective
  request fit, not measured workload margin, actual admission or convergence.
  The broader BDD44 global-init variant remains engineering-only and was never
  deployed; its code/scoped/export/Helm passes retain that scope. Source48's
  scoped compiler warning failure and comparison/invocation failures stay literal.
  Both independent reviewers now accept all four exact-source prospective
  scopes. Typed plan, materialization, create-only publication of **20** deliberate
  criterion files and production FILE capture return **0**, reusing the compiled
  EvidenceHelper without training or compilation. The initial plan invocation
  returns **128** before payload start because its read-only workspace lacks
  nested mountpoints; a fresh invocation passes after creating empty mountpoints.
  Source **617**, native **2,237** metadata and original stopped nodes/volumes
  remain exact; explicit VM shutdown returns **0 / 3.1961 s**, with `Stopped`
  verified. The current continuation (`../.build/phase278-pulsar-stateful-init-fix-a/resume.json`)
  records the completed reviews/DATA rather than leaving reviews pending.
  Canonical image **d64edf86…** now builds **0 / 254.4716 s**, reusing the saved
  compiled-cache layer. All three canonical stages complete; guest-decoded
  metadata contains no Haskell compilation lines. Read-only baked verification
  returns **0 / 2.1034 s** over **617** source files, **1,226** public inputs,
  current **20** criterion files, exact CLI/library and all four test executables;
  `docs check` returns **0**, then the verified image is adopted as `jitml:local`.
  The previous image remains explicitly tagged. Initial import/invocation and
  intermediate-image entrypoint-check failures stay literal; the final recipe
  explicitly clears that inherited entrypoint and reuses the saved cache image.
  Current-source supported CPU negatives pass **2,711 / 2,711** at CLI **0**
  (**821.9240 s** payload; **823.5496 s** supervisor), and real CPU backends pass
  **43 / 43** at CLI/supervisor **0 / 24.6865 s**, with the real oneDNN preflight.
  Both use **1 CPU / 3 GiB / no swap**, with source/artifacts unchanged and no
  Haskell compile/link output. Negatives reach the **3-GiB** cgroup cap and record
  **1,673** memory-limit events but zero OOM events; minimum host idle is
  **49.16%**, memory-pressure indicator **86%**, swap **0**. Backend peak is
  **637,386,752 bytes**, with zero limit/OOM events. Exact two-record adoption
  preserves the other three records; the stale-source publisher refusal remains
  literal and neither suite is repeated. Fresh current evidence binds all four
  recovery specs, including actual **2,237** native metadata equality. Three
  terminal owned failed cache-copy containers are retired without removing any
  image/volume; its order-sensitive Mounts postcondition remains a failure, and
  fresh read-only normalized comparison confirms the original nodes match the
  retained pre-batch receipt. Guest Docker free space is **58,481,754,112 bytes**.
  Current92 supported cached bootstrap returns **0 / 537.9449 s**, followed by
  full original-data readback **0 / 6.0613 s**. Actual all-four StatefulSet init
  requests are **25m / 64 MiB**, confirming the fix applies. Stable before/after
  readback census nevertheless shows **1100m / 3122 MiB** on the worker: bootstrap
  reschedules the unrestricted frontend there, adding **100m / 512 MiB** to the
  corrected platform roster. With the unchanged numerical request, **1350m /
  4146 MiB** exceeds actual **1250m / 4096 MiB** Allocatable. There are no active
  Jobs and no new numerical attempt. Both independent read-only reviewers agree
  on a narrow durable frontend selector governed by `scheduleOnControlPlane`.
  The actual untainted, schedulable control plane has the expected empty marker
  value and **1000m / 482 MiB** reservations; adding the frontend fits at
  **1100m / 994 MiB**. Removing it from the worker restores prospective numerical
  fit at **1250m / 3634 MiB**, with zero CPU request margin. This remains
  scheduling arithmetic, not measured workload fit or scientific success.
  Current **dc00da8b… / 617** changes only two raw source rows from92:
  the demo overlay emits the control-plane selector only for explicitly enabled
  profiles, and a regression covers True/False policy plus unchanged other
  overlays/budgets. The demo chart honors the selector with default `{}`;
  profiles with the policy False preserve their previous PodSpec. Custom True
  profiles intentionally acquire the same frontend placement semantics. Schema
  and Mac-profile comments document that rule; no budget, numerical selector,
  storage or scientific parameter changes. Current container formatting/HLint,
  incremental application compilation **0 / 76.2995 s**, scoped **71 / 71** and
  both complete **55**-row contract vectors pass. Real Helm executes **84**
  render invocations over **42** install/upgrade target comparisons: default/False
  full objects match the verified92 chart, enabled/custom targets differ only by
  the frontend selector, and True-to-False targets remove it. All other policy
  overlays remain exact; the actual typed production upgrade plan supplies the
  profile values and no reuse flag. No live stored-release transition is claimed.
  Four test components relink **0 / 143.7182 s** without rewriting application
  bytes/file frames or compiling the large unit entry; the initial wrapper's
  stale92 CLI-pin refusal stays literal and occurs before Cabal. The current
  exact-source four-scope reviews are accepted independently by both reviewers;
  typed plan/materialization/create-only publication/FILE capture of **20**
  criterion files pass. Canonical image **4025a46c…** builds **0 / 255.6179 s**
  from the saved current compiled-cache image, without another cache copy.
  Baked verification returns **0 / 2.0018 s** over **617** source files,
  **1,246** public inputs, current **20** criterion files, exact CLI/library and
  all four test executables; `docs check` returns **0** and image adoption **0**.
  The previous image stays tagged. Supported current-source CPU negatives pass
  **2,711 / 2,711**, CLI **0 / 825.4637 s**, supervisor **0 / 825.5847 s**;
  real CPU backends pass **43 / 43**, CLI **0 / 22.4741 s**, supervisor
  **0 / 24.7616 s**. Both use **1 CPU / 3 GiB / no swap**, with exact source and
  compiled artifacts and no compile/link output. Negatives reach the **3-GiB**
  cap with **1,053** memory-limit events and zero OOM events; minimum host idle
  is **51.13%**, memory-pressure indicator **82%**, swap **0**. Backend peak is
  **634,556,416 bytes**, with zero limit/OOM events. Two-record adoption returns
  **0**, preserving the other three records exactly. The status inspection
  follows the existing process/container without repeating either suite and
  corrects the continuation's stale completed-build pointer.
  Current recovery bindings verify all **617** source files and **2,237** native
  metadata coordinates. Initial binding preparation refuses the retained
  generated-service-values order transition; its successor verifies the existing
  exact before/after allowance without changing those values. The first actual
  tool preflight returns **1 / 12.2817 s** at its protected-control ownership
  assertion, before node startup; guest-only decoding identifies the frame.
  Explicit VM retirement returns **0**. After a separate headroom check and
  explicit VM start, all three controls' current in-container **0:0** ownership
  and **0600 / 0700 / 0700** modes match; host metadata remains **501:20**.
  No ownership/mode/body is changed. The second preflight also returns **1 /
  12.5221 s**. A controlled before/after experiment reproduces the shared
  control-directory UID/GID view changing **0:0 → 501:1000 → 0:0** after an
  ordinary-user guest marker hash and then a guest-root hash. The successor
  uses `sudo -n sha256sum` in the guest, keeping the same complete digest,
  deadline and strict ownership/mode checks. Corrected actual tool preflight
  returns **0 / 6.7820 s**; both prior failures remain literal. Original failing
  invocation metadata values were not captured and no old pass is reconstructed.
  Current recovery (`../.build/phase278-currentdc00-live-recovery-c/preparation.json`)
  reuses the completed CPU gates/current image. Explicit original-node start
  passes **0 / 50.3826 s**; cached bootstrap is interrupted at **130 / 166.2488 s**
  when guest Docker free disk reaches **34,018,377,728 bytes**, below the unchanged
  **32-GiB** reserve. Minimum host idle is **50.43%**, memory-pressure indicator
  **83%**, swap **0**; this is a disk-reserve stop, not a CPU/RAM reserve failure.
  VM retirement returns **0**; original-data readback remains `NotRun`.
  One exact terminal **2,550,292,480-byte** writable cache-import container is
  retired only after verifying its saved cache image, canonical image and retained
  compiled volume. All image tags/IDs, volumes, original stopped nodes, **617**
  source files and **2,237** native metadata coordinates remain exact. Guest free
  disk increases from **43,352,580,096** to **45,902,438,400 bytes**.
  The successor directs `TMPDIR` to an exact ignored host-backed scratch directory;
  all CPU/RAM/swap caps stay unchanged. Exact old-image layer/history prefix
  equality bounds two-node added-layer import at **6,476,523,338 bytes**, with an
  additional **2 GiB** operating allowance above the **32-GiB** reserve. Host
  archive admission allows full unpacked image history plus **1 GiB**
  (**29,429,841,920 bytes**) above the unchanged **200-GiB** host reserve.
  Its tool preflight passes **0 / 6.6435 s**, node start **0 / 39.9441 s**, but
  bootstrap returns **1 / 41.5559 s** before archive creation. Guest-only error
  decoding and source inspection identify the exclusive lifecycle claim retained
  by the interrupted C invocation; the temporary directory is not established as
  the cause. The exact claim's creation window, container PID-namespace init
  token, absent original container and terminated original VM establish its owner
  has ended. Deliberate recovery holds both host and guest permanent-file locks
  and retains the same claim inode/exact owner file in ignored quarantine, leaving
  the permanent lock and all data/selectors intact. Both supervisor and guest
  return **0**; no PID-only automatic reclaim or original pass is reconstructed.
  Latest recovery (`../.build/phase278-currentdc00-live-recovery-e/preparation.json`)
  adds canonical-claim absence to the pre-node tool checks. Its actual preflight
  passes **0 / 6.8918 s**; original-node settling and supported cached recovery/
  original-data readback precede numerical admission and training.
  That E bootstrap later stops **130 / 362.2072 s**, with guest free disk
  **33,830,957,056 bytes**, below the same **32-GiB** reserve. Minimum host idle
  is **43.99%**, memory-pressure indicator **85%**, swap **0**; explicit VM stop
  returns **0**. Actual host-backed export reaches the complete approximately
  **9-GB** archive, but the incremental-only node-import allowance is insufficient.
  Readback remains `NotRun`; the prospective disk model is not promoted to a pass.
  Exact source92 redundant cache-container retirement frees **2,549,784,576 bytes**
  while all retained Docker images, volume identities, original-node metadata,
  **617** source files and **2,237** native metadata coordinates remain exact.
  Actual node-cache inspection identifies nine unused, untagged, unpinned image
  versions on each node whose exact configuration identities have retained Docker
  copies. Supported CRI removal checks zero container references afresh before
  each exact ID, preserves all other images and running containers, and frees
  **20,804,034,560 bytes**. No containerd store files are deleted directly; derived
  image snapshot garbage collection is distinct from original PV snapshot archives
  and application data. Volume preservation here means retained volume identities,
  not unchanged image-cache contents. The full original-data readback remains owned.
  Both current image copies are actually complete and unpacked. The frontend cache
  alias is moved to that same **4025a46c… / d0d36788…** image without changing any
  running container. Exact interrupted E claim recovery again retains the same
  inode/owner in quarantine under both host and guest locks, after proving the old
  whole VM and exact owner container terminated; supervisor and guest return **0**.
  The running-node successor (`../.build/phase278-currentdc00-running-recovery-a/preparation.json`)
  reuses the current running originals instead of restarting them. Fresh source/
  native preflight and its actual tool preflight **0 / 6.5627 s** pass. Its disk
  admission requires complete/unpacked current images on both nodes, a full
  archive-sized transient plus **64 MiB** per node and **2 GiB** operating slack,
  above the unchanged **32-GiB** reserve. Supported cached bootstrap subsequently
  stops **130 / 185.6567 s**: the sequential observer leaves only **2.6249 s**
  for its guest disk-space probe within the shared **5-second** deadline, and that
  probe times out. Explicit emergency VM stop returns **0**. The last complete
  sample has **56,639,401,984 bytes** guest free, **54.2%** CPU idle, memory-pressure
  indicator **86%** and zero swap. This attempt establishes an observation timeout;
  no CPU/RAM/disk reserve breach is recorded. Readback remains `NotRun`.
  Observer recovery (`../.build/phase278-currentdc00-observer-recovery-a/observer-preparation.json`)
  reuses the already validated native CPU-counter observer, overlapping its fresh
  CPU interval with independent checks without changing the common deadline or
  any reserve. Three actual complete quiet cycles return **0**, maximum
  **1.0819 s**. This proves quiet integration only; recovery under load remains
  unvalidated. Exact interrupted F claim recovery retains its inode and owner
  under both kernel locks after proving the original invocation has ended;
  guest and bounded supervisor return **0**, without data/selector mutation.
  Fresh selected Docker metadata verifies both original nodes stopped with exact
  caps and volume identities, the current cached image and zero running containers.
  The idle VM is explicitly stopped at **0**. No passed suite is repeated and no
  training starts; recovery/readback, live admission and science remain open.
  The first four-step native-observer wrapper refuses its binder before child
  launch because a copied task-directory constant still names E. Its **0.5499-s**
  failure and emergency VM stop **0** remain literal. The corrected
  successor (`../.build/phase278-currentdc00-native-recovery-b/operator-preparation.json`)
  derives that directory from its actual script, validates the watcher/binder/
  receipt home before launch and repeats no passed test suite. Fresh pre-start
  admission has **92.29%** CPU idle, memory-pressure indicator **86%**, zero swap;
  the VM is started as a separate explicit operator step. Fresh disk admission
  retains **57,271,115,776 bytes**, projecting **37,012,172,800 bytes** after full
  duplicate-import allowance/slack, above the unchanged **32-GiB** reserve.
  Mapped tools pass **0 / 4.6351 s**; original-node startup passes **0 / 14.8338 s**,
  with fresh complete/unpacked current application/frontend aliases on both nodes.
  Maximum startup monitoring cycle is **1.1403 s**. Supported cached bootstrap
  subsequently passes **0 / 475.6403 s**, with **232** monitoring cycles and
  maximum cycle **1.7914 s** under the unchanged shared **5-second** deadline.
  Minimum host CPU idle is **31.74%**, memory-pressure indicator **82%**, swap
  **0**, guest disk free **51,549,982,720 bytes**. Closing admission rechecks the
  same original nodes/caps/volume identities and current source/native bindings.
  The unchanged V3 original readback passes **0 / 6.3419 s**: **8 Ready / 12
  original objects / 629,581,277 bytes** and original fixtures, without reseed,
  acknowledgement rebaseline or historical DOWN inference. Raw child streams
  remain opaque on the host. Selected host process metadata also reports the
  owned Virtualization process physical footprint **16.0G**, matching the VM
  envelope; its larger RSS is a separate measurement, and profile-matched RSS
  coverage remains incomplete. No workload physical-fit or scientific pass follows.
  Fresh production Ready settlement passes **0 / 4.9476 s** over three complete
  observations, minimum idle **75.93%**, memory-pressure indicator **83%**.
  Actual both-node admission (`../.build/phase278-production-caller-currentdc00-a/actual-both-node-admission-a.json`)
  passes **0 / 1.1864 s**, including assigned terminating/surge Pods and ordinary
  init maxima. Exactly one nonterminal Ready current-image frontend runs on the
  control plane with the intended selector; the unchanged numerical request
  fits the actual worker at **1250m / 3634 MiB**, leaving **0m / 462 MiB** request
  margin. This establishes scheduler fit, not physical workload memory/time or
  convergence. Exact production caller environment preflight subsequently passes:
  caller/owner/guardian/child exits **0**, unchanged artifact frame, successful
  context join and four running-caller lease observations, maximum age
  **2.8693 s** under the unchanged **5-second** bound. No compile or training is
  requested by that preflight. The original focused placement invocation is now
  running; independent selected metadata observes its numerical Job active and
  its Pod Running on the worker. It subsequently passes: literal test, owner
  transport and guardian exits **0**, **207** completed guardian observations,
  minimum host idle **66.21%**, clean final observer join and no forced child
  retirement. The offline guest postcheck passes **0 / 5.5997 s**, verifying the
  exact terminal stream hashes, **1 / 1** test, unchanged source/artifact frame
  and no Haskell compile/link output. This remains a filtered diagnostic, not
  the full daemon stanza or a scientific cohort qualification.
  Fresh pre-convergence Ready settlement passes **0 / 4.5907 s** over three
  qualifying observations, minimum idle **79.74%**, memory-pressure indicator
  **83%**; repeated actual request admission passes **0 / 1.2010 s** with the same
  one Ready frontend/control-plane and worker request fit. The original focused
  convergence invocation starts: seed **42**, **150 × 2048 × 16** training
  transitions and all **200** evaluation episodes, with the original threshold
  and strict comparison. No seed/work/bar reduction or score-selected retry is
  authorized by these diagnostics. That attempt subsequently terminates at
  supervisor/guardian **125** after **290** completed observations. A successful
  **3,612-byte** two-node inspection is followed by an empty pre-node admission
  assertion after **0.0432 s**, before concurrent host/Kubernetes/kernel probes;
  this is not a five-second timeout. Its exact failing caps/running predicate is
  not retained by the original assertion and must not be reconstructed. The
  guardian kills the caller, whose actual attachment/state exit is **137** with
  `OOMKilled=False`, then explicitly stops the VM at **0**. Missing caller
  `terminal.json` is a consequence of retirement and supplies no scientific exit.
  Last complete host idle is **69.69%**, memory-pressure indicator **84%**, swap
  **0** and guest disk free **62,537,056,256 bytes**. Last worker cgroup current
  is **4,634,853,376 bytes**, peak **5,369,090,048 bytes**, memory-limit events
  **16,364**, with sampled OOM/kill counts **0**. These preceding values cannot
  establish the later node state. Preserve the exact attempt and inspect retained
  stopped-node metadata before any node restart; do not retry convergence or
  loosen a budget/predicate while its cause is unknown. Full convergence and
  its guest postcheck remain incomplete. A concrete current unfiltered nine-role
  daemon preparation packet is retained locally, unbound and unlaunched; old
  SourceJ image/failed-preflight chains and top-based monitoring cannot be reused
  unchanged for the current source/image.
  Subsequent metadata-only diagnosis starts the VM explicitly after a fresh
  **90.6%** idle / memory-pressure indicator **85%** / zero-swap admission, leaving
  both nodes stopped. Before any node restart, retained Docker metadata shows
  unchanged caps and `OOMKilled=True` on the worker only. The exact failed
  VM boot's persisted kernel journal proves the convergence Pod
  `ee874c82-3a16-4852-a91e-12673e5180de` hits **1,572,864 kB / 1536 MiB** usage/
  limit and kills its `jitml` process, PID **66298**. The OOM constraint names that
  Pod cgroup, not the VM or whole worker cgroup. This establishes pod memory
  exhaustion; the empty original pre-inspection assertion still retains no
  exact failed-row bytes. No budget/predicate is loosened and no convergence
  attempt is repeated.
  A bounded probe of the unchanged **7d814513… / 279,389,442-byte** production
  library returns **0 / 4.4328 s** under **1 CPU / 3 GiB / no swap**, with a
  **512-MiB** diagnostic heap. The synthetic **12 × 128 × 4** transition fixture
  measures eleven between-iteration boundaries after major GC. Live heap grows
  **1,210,792 → 12,754,208 bytes**, while previous parameter roots remain live
  after the first boundary. The exact synthetic result is **13,650 bytes /
  e8327540…**; no model payload is read on the host. The new behavioral lifetime
  regression against that unchanged old library fails at the exact retained-root
  assertion, as expected; its negative-control harness returns **0 / 4.3712 s**.
  This is actual lifetime evidence, not a product cohort or hardware-lane pass.
  Candidate **495822c9… / 617** changes only `PpoTrainer.hs` and
  `OnPolicyHorizon.hs`: both scalar and device loops force completed actor/
  transition counters and strict iteration summaries before proceeding, with a
  regression that checks release of prior parameter roots during production-loop
  continuation. Product arithmetic/recipes/seeds/work/bars and all resource
  budgets are unchanged; exact paired output and fresh contract export remain
  required. Initial style fails on one tuple-section hint; the correction passes
  container Fourmolu/check/HLint at **0 / 4.2519 s**. A fresh private cache copy
  passes **0 / 3.4472 s** at **0.5 CPU / 512 MiB / no swap**. Incremental library/
  CLI compilation passes **0 / 132.9347 s** at **1 CPU / 6 GiB / no swap**, one
  Cabal job and **3-GiB** GHC heap with disk scratch. Actual CLI is
  **238,108,400 bytes / 5d2682b7…**, library **279,355,458 bytes / 58503c9c…**.
  The identical device-seam probe passes **0 / 4.4409 s**: live heap remains
  **59,392–65,256 bytes**, previous parameter roots are released, and the complete
  **13,650-byte / e8327540…** synthetic result is exact. This supports a concrete
  retention mechanism; it does not prove that no other full-size memory cause
  exists. Scalar fixture outputs are also exact at **13,649 bytes / cb66093a…**;
  that comparison measures no scalar heap. All **12 / 12** scoped on-policy
  boundary/lifetime tests pass, including the new regression; no full unit-entry
  or standing stanza runs. Fresh compiled export verifies both full ordered
  **55**-contract vectors unchanged. Four test components rebuild **0 / 219.4245 s**
  without rewriting CLI/library bytes or their file frame. Both independent
  reviewers accept all four exact finite prospective criterion scopes; their
  complete authored JSON is retained verbatim and its source/subject pins verified.
  This does not approve full-size memory fit or scientific execution. Post-development source **617**, native **2,237** lstat
  coordinates and exact stopped-node metadata pass; the historical worker OOM
  flag is retained. The VM is explicitly stopped at **0**. No new image, full-size
  memory fit, original convergence result, post-OOM DATA readback or phase pass
  follows from these controls. This offline build exception does not admit an
  unhealthy running node; current-source standing/scientific gates remain open.
  Current-source typed review-data planning, materialization and capture each
  return **0**. All **20** deliberate criterion files are published create-only
  and verified, preserving the exact two authored reviews and both unchanged
  contract vectors. Capture completes in **2.2909 s** under **1 CPU / 3 GiB /
  no swap**, with zero OOM events; source **617** remains exact. Both original
  nodes stay stopped with their known historical state, and no training runs.
  These data operations supply no image, hardware-lane or scientific pass.
  Cached-artifact import subsequently passes **0 / 9.8004 s**, preserving CLI,
  library, four executables and source **617**, without invoking a compiler.
  The first cache-save supervisor returns **1**, with its failing assertion and
  Docker response unretained; it establishes no saved image or cause. A fresh
  diagnostic save returns actual Docker/supervisor **0 / 69.7970 s**, retaining
  bounded command responses. Canonical image assembly reuses that saved cache
  and returns **0 / 253.2093 s**, including the exact code-quality, frontend and
  Compose stages. Image **09ccbf91…** passes baked source **617**, public inputs
  **1,266**, current review data **20**, four executables and exact CLI/library
  verification; baked `jitml docs check` returns **0**. Canonical image adoption
  returns **0**, retaining old image **4025a46c…** separately. These checks have
  their frozen public-input cutoff before this status update. Complete supported
  current-source CPU negatives pass **2,712 / 2,712 / 822.0044 s**, and real
  oneDNN backends pass **43 / 43 / 22.6269 s**, at **1 CPU / 3 GiB / no swap**.
  Counts match each actual selected executable's pre-run enumeration; the
  supported CLI invocation remains unfiltered except for the required backend
  substrate lane. Neither run compiles or links Haskell. Negative peak reaches
  the **3-GiB** cgroup cap, with **1,697** limit events and zero OOM/kill events;
  backend peak is **617,709,568 bytes**, with zero limit/OOM events. Both complete
  current Passed records are adopted at **0**, preserving the other three records
  and all earlier evidence. Image/CPU host observations retain minimum idle
  **45.60%**, memory-pressure indicator **85%**, swap **0**, and maximum complete
  cycle **1.1526 s**, within the unchanged **5-second** deadline.
  The exact redundant cache-import container is retired after saved-image and
  baked-artifact verification, reclaiming **2,550,038,528 bytes** without deleting
  images, volumes or nodes. Its first order-sensitive postcheck returns **1**;
  fresh comparison proves only mount-array ordering differs, with identical
  mount mappings, states, caps, images, volumes and native/source metadata.
  A quarter-CPU / **512-MiB** guest measures all six additional image-layer
  descriptors at **0 / 33.8998 s**: **536,636,473 compressed bytes** and
  **2,640,222,720 unpacked bytes**, with exact compressed and uncompressed digests.
  The initial helper fails before container/payload creation; its spec repeats
  the shared empty-blob mount. The corrected spec mounts each blob once
  while measuring all ordered descriptors. This is image metadata, not training.
  A fresh **56,455,618,560-byte** guest-free observation supports a prospective
  one-node-at-a-time import budget, retaining a full **9,592,333,785-byte** archive
  allowance, both nodes' new compressed/unpacked content, **2-GiB** operating slack
  and the unchanged **32-GiB** reserve, with **4,002,344,373 bytes** margin. The
  simultaneous two-archive alternative misses that budget by **5,589,989,412 bytes**.
  These are conditional projections; fresh retained-base cache completeness,
  actual archive bounds, serial imports and measured runtime disk fit remain
  required. The prepared serial Kind wrapper passes actual cached **v0.27.0**
  capability, exact retained-node targeting, passthrough and refusal controls;
  no import or bootstrap executes. Its current recovery packet remains unbound.
  Post-block source **617**, native **2,237** lstat coordinates and exact original
  stopped-node states pass, preserving historical worker OOM evidence. No runtime
  container or build remains; explicit VM stop returns **0**. Full-size memory
  fit, original-data recovery/readback, convergence, full daemon75, current CPU55/
  Apple55 and remaining standing/final gates remain open.
  Current continuation (`../.build/phase278-ppo-retention-fix-a/resume.json`)
  records the active container and result locations. Live validation remains open.
  Current-source recovery subsequently binds the exact completed image, two CPU
  gates, criterion data, native observer and original-data consumer. Its first
  mapped preflight returns **1** before node startup: guest-only diagnosis proves
  the new Docker wrapper names an absent `/usr/local/bin/docker`; actual
  `/usr/bin/docker` client/server probing passes. The corrected preflight passes.
  A control-only metadata audit returns **0** and refuses worker startup: original
  Pod **ee874c82…** is **Failed / OOMKilled / 137**, while Job **839e23a4…** still
  reports active work, `backoffLimit: 6` and `suspend: false`. That startup returns
  **1**, with guarded node stop and VM retirement **0**; it starts no worker or
  new training. Later preconditions retain literal refusals over Docker's
  stopped-control exit/timestamp transition and a stale copied state-file path.
  The accepted state frame records the observed **137 → 255** control exit-code
  and finish-time change after daemon restart, preserving control start time,
  clear OOM, every worker coordinate, caps and original volumes. Operator-relative
  state-file lookup retains exact stopped-state and strict running-node checks.
  Final mapped preflight passes **0 / 4.6362 s**. Control-first startup applies
  an atomic UID-tested suspension to only the exact interrupted Job, observes
  `Suspended: True`, failed count **1**, no active owned Pods and retained original
  failed-Pod metadata, then starts the worker. Startup and its closing admission
  pass **0 / 45.9388 s**, with three consecutive unchanged launch-reserve samples
  and both old **4025a46c…** image aliases complete/unpacked on both original nodes.
  The worker OOM flag clears through normal Docker startup; the original kernel
  and stopped-state evidence remains retained. No recipe, seed, budget, threshold
  or original scientific outcome changes. Supported current-image bootstrap uses
  per-node serial imports, explicit image-build reuse and a guest archive-size
  check before each import. The installed
  [Kind v0.27.0 implementation](https://raw.githubusercontent.com/kubernetes-sigs/kind/v0.27.0/pkg/cmd/kind/load/docker-image/docker-image.go)
  saves a complete archive before importing selected nodes concurrently; separate
  one-node invocations bound that staging concurrency. All four required imports
  return **0**: `jitml:local` and `jitml-demo:local`, each on both original nodes.
  Each actual whole archive is **9,525,264,384 bytes**, below the verified
  **9,592,333,785-byte** bound. Fourteen optional third-party host-cache imports
  return **1**; their causes remain unestablished and they do not count as passes.
  Bootstrap itself returns **2 / 763.3739 s** because the existing admitted-Pod
  resource guard rejects the exact old OOM-failed test Pod still in `platform`.
  Its **357** complete observations hold CPU idle at least **33.10%**,
  memory-pressure availability at least **80%**, swap **0** and guest free disk at
  least **45,359,398,912 bytes**. Observer and resource-stop reasons are null;
  controlled node stop and explicit VM retirement both return **0**, with both
  node OOM flags clear. A separate explicit diagnostic VM start keeps both nodes
  stopped. Guest-only error classification and read-only exact failed-Pod CRI
  preservation return **0**. The sole CRI log is literally **0 bytes**; its
  verbatim archive is retained without inventing missing training output.
  Only ConfigMap and projected Pod volumes are observed; no Pod/Job deletion or
  writable-layer retention is claimed. Exact owned failed-Pod cleanup now passes
  **0 / 34.7527 s**. Its **0.5 CPU / 512 MiB / no swap / 64 PIDs** helper
  verifies the retained CRI archive, archives and byte-verifies the exact raw
  Job/Pod/RunConfig objects in the guest, then deletes only that spent test Pod
  using its UID precondition. Pod absence is verified; the original Job remains
  suspended and RunConfig remains present. The worker never starts. Source
  **617** and native **2,237** metadata entries match before and after; the
  helper peaks at **61,415,424 bytes**, with zero limit/OOM events. Across **28**
  complete observations, minimum CPU idle is **67.51%**, memory-pressure
  availability **85%**, and swap **0**. Control-node stop and explicit VM stop
  return **0**. The original failure remains a failure and the failed-Pod guard
  remains intact. Post-cleanup recovery must freshly verify both current image
  aliases complete/unpacked on both nodes before admitting the warm serial
  archive budget, with unchanged **2-GiB** slack and **32-GiB** reserve.
  Post-cleanup successor preflight passes **0 / 4.7928 s**, and control-first
  startup passes **0 / 22.9732 s**. Its owner audit is read-only: the exact Job
  remains suspended, its spent Pod is absent, and no owned Pods exist before
  worker startup. Both current **09ccbf91…** aliases are **complete (52/52)** and
  unpacked on both original nodes. Fresh guest free space **50,089,893,888 bytes**
  exceeds the warm serial archive/slack/reserve requirement
  **46,099,555,801 bytes** by **3,990,338,087 bytes**; already imported node layers
  are not charged twice. Supported bootstrap passes **0 / 686.7251 s** with the
  original hard resource limits, guest archive-size checks and real serial Kind
  commands; all four required application imports return **0**. Its **336**
  complete observations retain minimum CPU idle **44.84%**, memory-pressure
  availability **80%**, swap **0**, guest free disk **45,580,476,416 bytes** and
  maximum cycle **1.1503 s**. Original V3 DATA readback passes **0 / 6.5292 s**:
  **8 Ready / 12 original objects / 629,581,277 bytes** and original fixtures,
  without reseeding or a new acknowledgement baseline. The original suspended
  ephemeral Job is quiescent but not terminal; the strict live-validation guard
  therefore requires ordinary final cleanup of that exact archived Job and its
  unchanged unused RunConfig before establishing a fresh caller baseline. Do
  not weaken the terminal-Job predicate. Final owner cleanup then passes
  **0 / 3.5607 s**: the original archive digest is verified in the guest, live
  Job spec and unused RunConfig data remain exact, and only those two exact UIDs
  are deleted; absence is verified. The helper peaks at **20,262,912 bytes**
  with zero limit/OOM events. No original platform data is removed.
  The mechanically rebound current caller preserves the exact focused commands,
  walls, owner role vocabulary and resource requests. Fresh readiness passes
  **0 / 4.6641 s**, with three launch-reserve samples; both-node scheduler
  admission passes **0 / 1.0836 s**, with current frontend placement verified.
  Worker request margins are **0 mCPU / 484,442,112 bytes**; these scheduler
  figures do not prove physical workload fit. Environment caller creation
  returns **125** before creating a caller: its baseline argument names the
  output directory instead of the actual `baseline.json` file within it.
  Offline exact-path refusal reproduces the failure, while the same retained
  baseline passes its unchanged tracking predicate. The operator now checks for
  a regular baseline file explicitly. Its safety retirement leaves the VM
  **Stopped** and no training starts. After a separately admitted restart, reuse
  cached current images/compiled artifacts, establish fresh node/counter/context
  and DATA observations, and continue caller environment/placement validation.
  Do not reuse pre-restart live baselines or repeat build/CPU/criterion passes.
  Separately admitted warm resume now passes **0 / 165.6175 s** with the same
  retained nodes, caps and original volumes. Both current image aliases remain
  complete **52/52** and unpacked on both nodes; no build/import occurs. Fresh
  readiness takes **147.1760 s**, and original V3 DATA readback passes
  **0 / 3.4194 s** with all original objects and fixtures. Its **147** complete
  observations retain minimum CPU idle **55.21%**, memory-pressure availability
  **83%**, swap **0** and maximum cycle **1.1515 s**. With the actual baseline
  file, the environment caller is created and passes: literal child, owner
  transport and independent guardian all return **0**. Source, installed/plan
  CLI, library and four compiled tests match current evidence; real Cabal
  dry-runs leave artifact authority unchanged. Four running caller observations
  have maximum lease age **2.8913 s**. No training is requested by this role.
  Fresh both-node admission passes **0 / 1.2041 s**. The unchanged focused
  placement test passes **1 / 1**, with owner duration **274.9389 s**; literal
  child, owner transport and independent guardian return **0**. The actual
  numerical Pod is observed Running then Succeeded with zero restarts; no child
  is forcibly retired. Its **209** complete observations retain minimum CPU idle
  **55.58%**. Bounded guest postcheck passes **0 / 5.4329 s**, verifying complete
  raw-stream hashes, the literal one-test pass, no Haskell compilation and exact
  current source/CLI/library/four-test/package-cache authority. This is the
  placement case only, not the full unfiltered daemon75 or scientific cohort.
  The unchanged original focused convergence command subsequently runs under the
  same independently supervised owner/guardian, fixed **5-second** observations,
  caller **0.5 CPU / 3 GiB / no swap**, and original numerical workload budget.
  Its actual terminal result and guest postcheck now pass. The exact live
  Pod was independently resource-observed at **399.74 s**, Running with zero
  restarts; its kernel peak-so-far is **189.16 MiB** against the original
  **1536-MiB** cap, with zero limit/OOM events. The sampled effective swap cap is
  **0**, inherited from the capped node. Host CPU idle is **78.08%**,
  memory-pressure availability **84%**, and swap **0**. This point observation
  is not a full-lifetime peak, terminal result or scientific pass.
  The unchanged original focused convergence test then passes **1 / 1**, owner
  duration **787.1300 s**; literal child, owner transport and independent guardian
  all return **0**, with no forced child cleanup. Its **588** complete observations
  retain minimum CPU idle **44.25%**. The caller peaks at **1,115,279,360 bytes**
  against its **3-GiB** cap, with zero limit/OOM events. Guest postcheck passes
  **0 / 5.3308 s**: complete raw-stream hashes, literal one-test pass, no Haskell
  compilation and exact source/CLI/library/four-test/package-cache authority.
  This closes that original focused diagnostic; it does not establish the
  unfiltered daemon75, complete canonical five-run cohorts or phase closure.
  The separate post-convergence preservation operator returns **1** at its
  active-roster assertion during asynchronous readback startup, then stops the
  VM at **0**. The rejected roster was not appended and is not reconstructed.
  The wrapper's pre-sample caller lookup and later active-roster check admit a
  startup race; subsequent preservation uses explicit create/resource verification
  before start, with a known CID. The focused convergence and postcheck are not
  rerun or reclassified. Fresh original-DATA preservation, current image/context
  observation and explicit shutdown must complete before the full current
  nine-role daemon sequence is bound. The separately admitted warm successor
  then passes **0 / 244.0108 s**, including fresh readiness **227.1641 s** and
  unchanged original DATA **0 / 3.4387 s**. The post-block successor references
  that actual post-training DATA invocation instead of repeating it. Its exact
  guest observer is created and resource-verified before start at
  **0.25 CPU / 512 MiB / no swap / 64 PIDs**; current node-graph/context evidence
  passes **0 / 1.1209 s**, with **2** hash-checked descriptor/config records on
  each node. No raw context body is returned to the host. Post-block preservation
  passes **0 / 40.3993 s**, including source **617** and native **2,237** metadata
  equality before and after shutdown. Both original nodes stop at **0**, with
  clear OOM flags, followed by explicit VM stop **0 / Stopped**. No training or
  image build/import is repeated. The concrete current full-daemon packet now
  binds these completed evidence references but remains unbound/unlaunched as
  an execution workflow. Its required next work is the complete nine-role
  protocol, multi-Job/helper resource tracking, current full test-list proof and
  refreshed semantic proof-count basis: the retained count audit's `Main.hs`
  and `GenericRlLiveControls.hs` source hashes differ. Do not reuse stale proof
  counts, failed SourceJ prerequisite chains or its top-based monitor.
  Current full-suite preparation now includes a nine-role owner, an independent
  fixed-Mach observer and an explicit created-CID/start-permit handoff. Its
  metadata protocol checks pass **13 / 13**, including serial PPO/ARS ownership,
  resource escalation/restart refusal, protected status preservation and exact
  ordinary/systemd PV-fixture identities. These are synthetic checks, not daemon
  test passes. A bounded cached-artifact preflight verifies the actual complete
  **75-test** list, exact CLI/library/four ELFs and an ephemeral-target-only
  Cabal dry run with no compiled-artifact change. That preflight returns **1**
  because its additional assertion incorrectly requires every stored validation
  record to be Passed. The retained unit record is historically **Failed / 1**
  with raw streams; its original hash remains exact. A separate guest-only
  classification passes **0**, preserving that failure and the other four
  Passed/null-stream records without repeating compilation or the test list.
  The new preservation protocol hashes all five records in its guest before
  and after the body, and uses host lstat metadata for all five; only the four
  Passed/null-stream records may also be hashed on the host. Both small
  preflight blocks stop the VM at **0**, with no cluster startup or training.
  The current graph fixes the independently source-derived success-path proof
  count at **61** before the full body. Fresh retained-stack readiness, final
  input binding and the actual nine-role invocation remain open.
  Fresh retained-stack readiness then passes **0 / 175.9083 s**, with cached
  aliases retained and no training or duplicate DATA readback. The first bound
  sequence returns supervisor **125 / owner 1** before all nine roles, during
  its cache-user check; no stage container or training starts. Its guardian
  retires the VM at **0**. A guest-only projection of the saved operator error
  confirms `protected cache user metadata changed`. Subsequent selected metadata
  comparison finds **45** reordered mount lists across the same protected cache
  users; every complete mount mapping, all other selected fields, all three
  volume records and the cache-user rosters are exact. The successor compares
  complete mount mappings independently of list order and retains the literal
  first failure. Its **14 / 14** metadata checks include these actual records
  and refusal of writable-mount or state changes. No scientific test is repeated.
  The corrected comparison also passes against the live daemon: **48** cache-user
  rows / **3** volumes, all complete mount mappings and other selected fields
  exact. Successor readiness passes **0 / 178.0440 s**, and its four before-body
  roles each return **0**: environment, local-before, guest-frame-before and the
  unchanged original-DATA readback. The full body starts under a fresh verified
  caller permit, then the observer refuses an unsuccessful helper inspection
  while the active roster still contains that CID. The supervisor returns **125**,
  owner retirement **-9**, guardian **125**, and VM retirement **0**. The literal
  test-body exit is unobserved; no full-stanza result is inferred. All four
  closing roles remain `NotRun` after the unsafe observation. Its **37** complete
  observations retain minimum CPU idle **65.2%**. The failing query wrapper keeps
  exit **1** but not that helper's CID or API stderr, so the underlying Docker
  error remains unavailable and must not be reconstructed from later state.
  A separate post-abort local preservation check returns **0**, with approved
  hashes, all **2,237** native metadata entries, criterion identities, all five
  canonical-record metadata rows and every protected private-tree metadata row
  exact. This recovery evidence does not replace the missing closing roles.
  The retained fixture directory permits an exact-name, read-only Docker query
  reproduction with the cluster stopped; no next full launch is yet admitted.
  That exact stopped-fixture query reproduces a concrete API-template error:
  Docker omits the optional `HostConfig.Tmpfs` field, and direct template field
  access returns **1**. This later reproduction is not relabelled as the missing
  original query stderr. An indexed optional-field lookup returns `null` and
  passes the same real fixture's complete source-owned identity/resource checks
  at **0**. Both read-only diagnostic blocks stop the VM at **0**, without
  starting a container, cluster or training. Successor operators contain this
  correction and pass **14 / 14** metadata regressions. Before their full launch,
  extend cache preservation with the exact three newly stopped prior-attempt
  cache users, preserve all original users and volume metadata, obtain fresh
  retained-stack readiness and bind all nine roles again. No full daemon,
  qualification or phase-closure pass follows from the diagnostic correction.
  The successor's cache extension now passes **0 / 4.8638 s**, preserving all
  **48** original cache-user rows and all **3** volume records, then admitting
  only the exact **3** stopped prior-attempt users (**51** rows total). Initial
  extension refusals remain literal. The create-to-stopped comparison for those
  three new users recognizes only empty DNS `null`/`[]` and unset OOM-kill-disable
  `false`/`null` defaults; **3** targeted metadata checks reject nonempty DNS
  changes and actual OOM-kill disabling. Original-user comparisons are unchanged.
  Fresh retained-stack readiness passes **0 / 165.8990 s**, with both current
  aliases complete and unpacked on the original nodes. No build, training or
  duplicate DATA readback occurs. Current full-stanza and closing-role results
  still require the next actual nine-role invocation.
  That invocation passes all four before-body roles and starts the unchanged
  full body. The corrected optional-field query permits **8** distinct sampled
  PV-fixture helpers. It completes **674** guarded observations, with minimum
  recorded CPU idle **59.65%**, before an observer assertion triggers supervisor
  **125 / owner -9 / guardian 125** and VM retirement **0**. The literal test
  exit remains unobserved and all four closing roles remain `NotRun`. The last
  complete caller sample is **2,268,438,528 bytes** current /
  **2,268,917,760 bytes** peak-so-far against **3 GiB**, with zero limit/OOM events;
  the last host sample has **85%** memory availability and zero swap. These last
  successful observations do not supply the missing failed sample or its cause.
  The wrapper omitted the failing assertion location and context, so the exact
  criterion is unavailable. A separate post-abort local preservation check again
  passes **0**, with approved hashes, native metadata, criterion identities,
  canonical-record metadata and all protected private-tree metadata exact.
  The successor preserves explicit criterion messages, assertion frames and
  selected public host/API/kernel failure context. **10** synthetic refusal and
  boundary checks confirm that the original resource rules are unchanged and
  failed values/locations survive; **14** metadata protocol checks also pass.
  These diagnostics are not a hardware, scientific, full-stanza or closure pass.
  Successor cache preservation passes **0 / 5.1420 s**, retaining all **51**
  prior rows / **3** volume records and admitting only the exact **3** stopped
  preceding-attempt users (**54** rows total). Their actual stopped flags are
  preserved without inferring a child-test outcome. Fresh readiness passes
  **0 / 166.3865 s** on the same capped nodes and retained image aliases, with
  no image build, training or extra DATA reader. The next complete invocation
  retains the original command, nine roles, deadlines and resource rules.
  That invocation passes all four before-body roles, then completes **2,504**
  guarded observations before a fresh **3.607756-s** Mach interval records
  **1.745152%** global CPU idle, below the unchanged **30%** reserve. The failed
  sample retains **85%** host memory availability and zero swap; the caller
  peaks at **2,274,443,264 bytes** against **3 GiB**, with zero limit/OOM events.
  Both nodes record zero OOM events; their memory-limit events are retained
  separately and are not described as OOMs. Supervisor **125 / owner -9 /
  guardian 125** follows **3,422.7713 s**, with explicit VM retirement **0**.
  The body test exit is unobserved and all four closing roles remain `NotRun`.
  Independent post-abort local preservation passes **0** before checkpoint or
  documentation edits, covering approved hashes, native metadata, criterion
  identities, canonical-record metadata and protected private-tree metadata.
  This does not replace the missing guest/DATA closing roles. A later quiet
  process snapshot cannot attribute the earlier saturation; add bounded process
  CPU metadata to the existing host sample before another long run. The earlier
  **674**-observation attempt still has an unknown trigger. The saved continuation
  is reconciled to the actual terminal result and stopped VM; completed focused
  convergence and controls remain reusable, with no full-suite or phase pass.
  The successor adds bounded CPU percentages, cumulative CPU time and executable
  identity to the existing host process query, without another subprocess or
  publishing arguments/environment. Native Mach acquisition and resource rules
  are unchanged. Protocol **14**, refusal/boundary **10** and synthetic CPU
  failure-context propagation checks pass. Explicit VM start passes **0** under
  host reserve monitoring. Exact cache extension passes **0 / 4.6324 s**,
  preserving all **54** prior rows / **3** volumes and adding only **3** stopped
  prior users (**57** total). Fresh retained-stack readiness passes
  **0 / 171.6919 s**, with no build, training or duplicate DATA readback. Three
  complete idle host/Docker/Kubernetes/two-node observations pass
  **0 / 3.5782 s**, retaining process CPU metadata under the original five-second
  deadline. These are operator admission checks; the full nine-role invocation,
  its original-DATA before/after checks and all closing roles remain required.
  That invocation passes all four before-body roles, then stops after **9,893**
  complete observations and **13,461.7411 s**. Its exact selected API snapshot
  reports the numerical container **Completed / exit 0 / ready false**, while
  its Pod phase remains **Running**. The monitor's unconditional readiness
  assertion rejects that completion state. The failed sample records **70.09%**
  global CPU idle, **85%** memory availability and zero swap; caller peak is
  **2,317,008,896 bytes** against **3 GiB**, with zero limit/OOM events. Supervisor
  **125 / owner -9 / guardian 125** and VM retirement **0 / 14.1306 s** remain
  literal. The body exit is unobserved and all four closing roles are `NotRun`.
  Independent post-abort local preservation passes **0 / 5.3576 s**, including
  approved hashes, native **2,237** metadata entries, criterion identities,
  canonical-record metadata and protected private trees, before checkpoint or
  documentation edits. This does not replace the missing guest/DATA closings.
  The successor reproduces the exact old assertion and accepts the saved
  successful-container completion witness, while still counting the Pod and
  Job as active until their actual terminal metadata arrives. Unready live
  processes, nonzero/OOM exits, incomplete completion metadata, restarts,
  ownership/node changes, resource escalation and overlapping work remain
  refusals. Targeted **26**, existing protocol **14** and resource-boundary
  **10** checks pass without starting a VM or training. Native Mach acquisition
  and all host/container/scientific budgets are unchanged. Kubernetes documents
  Pod phase as a high-level summary rather than a complete container-state
  rollup; the recorded completion state, rather than a guessed whole-suite
  result, defines this correction ([Kubernetes 1.34 Pod lifecycle](https://v1-34.docs.kubernetes.io/docs/concepts/workloads/pods/pod-lifecycle/#pod-phase)).
  Explicit supervised VM start passes **0 / 16.8298 s**, after a fresh host
  sample records **83.35%** CPU idle, **85%** memory availability and zero swap.
  Exact stopped-cache preservation passes **0 / 4.9759 s**, retaining all **57**
  prior records / **3** volumes and adding only the interrupted invocation's
  **3** actual stopped users (**60** total). A read-only control-only audit passes
  **0 / 35.1357 s** under a **0.5 CPU / 512 MiB / no swap / 64 PID** helper, with
  the original worker stopped throughout. Its exact Job is **Complete** and Pod
  **Succeeded**, with zero restarts; no Job/Pod mutation, suspension, deletion,
  retry or training occurs. The container finished at **19:53:02 UTC** and Job
  completion is recorded at **19:53:04 UTC**. Available raw API and **1,400** CRI
  log bytes are retained in a guest-verified **42,733-byte** opaque archive; the
  host reads no raw API/config/log body. This is not a whole writable-layer or
  scientific-pass claim. Public source **617** and native **2,237** metadata
  checks pass before and after the audit. Control stop and VM stop return **0**,
  with `Stopped` rechecked. A separate fresh host preflight records **92.86%**
  CPU idle, **85%** memory availability and zero swap. Explicit warm VM startup
  passes **0 / 15.8554 s**. Fresh stopped-node states match the audit's exact
  final states, and the original terminal Job/Pod are rechecked through selected
  live API metadata before worker startup. Fresh same-node/counter/context/Ready
  admission passes **0 / 171.8925 s**, retaining both verified complete current
  image aliases, without image build/import, training or a duplicate DATA reader.
  Three complete host/Docker/Kubernetes/two-node observations then pass
  **0 / 3.6104 s**, with CPU attribution retained and no resource rule relaxed.
  Preserve the terminal owner objects and validate the complete unfiltered daemon
  and all nine roles again; original full DATA must pass before the test body.
  Reuse current compiled controls,
  scoped convergence and reviews. No full daemon, CPU55, Apple55 or phase pass
  follows from these observer regressions.
  The subsequent full unfiltered invocation passes all four before-body roles
  and its supported CLI returns **0 / 14,484.9867 s**. Saved output, checked in a
  read-only Linux guest, contains exactly **75** passed tests, the Cabal PASS
  footer, the current Passed/null-stream validation record and matching inner
  stream hashes. The payload then fails at its finite proof-count assertion:
  expected **61**, actual **64**. All original non-node label counts and the
  **18** node-content records/identities match. The remaining **3** entries map
  exactly to the public `image-proof-helper-before-start` label emitted by
  `GenericRlLiveControls.hs`; the current production test validates the helper's
  actual image, ownership, isolation and resource limits before start.
  This is an operator inventory omission, not an inferred test failure.
  The original payload/owner/supervisor outcomes **1 / 1 / 125** remain literal,
  with all four after-operations `NotRun`. The guardian records **10,714**
  complete observations, minimum sampled CPU idle **38.15%**, and a final
  successful host sample of **79.47%** idle / **85%** memory availability /
  zero swap. Caller peak is **2,441,621,504 bytes** against **3 GiB**, with zero
  caller limit/OOM events. VM retirement returns **0 / 13.7268 s**, and `Stopped`
  is rechecked. Independent post-abort local preservation returns
  **0 / 5.7216 s** before checkpoint/document edits.
  The first read-only inspection refuses during startup, before creating a
  container; its exact assertion is unavailable and its VM stop is **0**.
  The corrected inspection records assertion frames and compares mounts by
  mapping rather than serialization order. It returns **0 / 6.9351 s**, with
  both cluster nodes stopped throughout, a **0.5 CPU / 512 MiB / no-swap /
  64-PID** helper, no training and VM stop **0 / Stopped**. Local preservation
  then returns **0 / 4.9131 s**, retaining source **617**, native **2,237** metadata
  entries, criteria, canonical-record metadata and protected private trees.
  The successor recognises the exact additional label and requires finite
  **64 / 18** proof counts. **8** operator checks cover the original refusal,
  exact acceptance, missing/extra/renamed records, corrupt hashes, changed node
  identity and the actual guest-decoded saved metadata. No training contract,
  bar, row, seed, compiled artifact or physical budget changes. Preparation is
  unbound/unlaunched; no failed owner/supervisor receipt is adopted as a pass,
  and the complete original before/body/after closing obligations remain open.
  The successor additionally classifies only a finite-inventory refusal after
  literal CLI **0**, exact **75** tests, current source/artifacts and complete
  inner-stream hash verification. Fresh original closing-safety proofs remain
  mandatory. This classified outcome stays body **1** while all four closing
  operations execute; unknown/resource/API/hash failures still fail closed.
  **22** generated/saved-metadata operator checks pass, including the actual
  owner role loop, failed-closing continuation, before-role refusal and unknown
  body refusal. Existing protocol **14**, completion-state **26** and resource
  boundary **10** checks also pass. Host Docker inspections select the needed
  fields without `Config.Env`; native Mach acquisition and all physical and
  scientific limits remain unchanged.
  Exact stopped-cache extension passes **0 / 9.6660 s**, retaining all **60**
  prior records / **3** volumes and adding only the **3** actual stopped F users
  (**63** total). The failed body container's literal payload exit **1** is
  preserved separately from its supported CLI **0**. VM stop and stopped-status
  verification pass. A separate host sample records **93.77%** CPU idle,
  **86%** memory availability and zero swap before explicit VM startup
  **0 / 14.7510 s**. Retained-node readiness passes **0 / 173.5631 s**, with
  original nodes/caps/volumes and both complete **52 / 52** image aliases exact.
  The retained terminal Job/Pod are rechecked before worker startup; no build,
  training or duplicate DATA reader runs. Three fresh complete host/Docker/
  Kubernetes/two-node observations pass **0 / 3.3303 s** under the unchanged
  five-second deadline. Static nine-role input validation passes **0**. These
  preparation results do not replace the complete current daemon invocation,
  original-DATA before/after checks or any closing result.
  The corrected complete invocation passes all four before-body roles,
  including original-DATA readback. Its independent guardian then refuses a
  genuine **1.514175-s** host CPU interval: global ticks **769 user / 568 system /
  169 idle**, giving **11.22178%** idle against the unchanged **30%** reserve.
  The guardian records **2,848** successful observations, with minimum successful
  idle **51.99%**, before this failed observation. Source frames identify
  `common.py:host_safe`; this is a resource refusal, not a test/convergence result.
  Supervisor/owner/guardian remain **125 / -9 / 125**, at **3,876.9389 s**; no
  supported CLI/body exit is observed and all four closing operations are
  `NotRun`. At failure, memory availability is **86%**, swap is zero, and the
  actual caller remains **0.5 CPU / 3 GiB / no swap**. Its captured peak is
  **2,275,229,696 bytes**, with all limit/OOM counters zero. The process snapshot
  contains averaged CPU percentages acquired before the second Mach endpoint;
  it does not establish exact attribution for the failed interval. No individual
  application is blamed from those averages.
  Owned VM retirement returns **0 / 18.1650 s**, and `Stopped` is independently
  rechecked. Independent post-abort local preservation returns **0 / 5.3799 s**
  before checkpoint/document edits: approved hashes, native **2,237** metadata,
  criterion identities, canonical-record metadata and protected private trees
  are exact. This does not replace missing guest/DATA closings. The VM remains
  stopped; bounded same-interval process-attribution evidence precedes a fresh
  heavy admission. The **30%** reserve, real one-second Mach interval,
  five-second complete-observation bound and all scientific/physical limits
  remain unchanged. Reuse completed controls, convergence, reviews and compiled
  artifacts; do not repeat standalone training or native calibration.
  A separately prepared read-only process-CPU endpoint diagnostic passes **21**
  checks. It queries process cumulative CPU counters at two native endpoints,
  uses the actual **125 / 3** Mach timebase and seals PID birth/executable UUID
  before associating a path. The real self-CPU control measures **0.0400269 s**
  against **0.0400030 s** from the process clock. Actual snapshot acquisitions
  take **0.0034923 s / 0.0209864 s**, bracketing the unchanged real one-second
  Mach acquisition within a five-second standalone budget. The probe records
  **571** matched processes / **334** unavailable endpoints; new, missing,
  denied and executable-changed processes remain unaccounted. Staggered process
  intervals are not exhaustive attribution of global CPU, and this probe does
  not identify the past spike. It starts no VM, Docker or training. Complete
  observer/ACK composition and fresh full resource admission remain unvalidated;
  the prior native ten-case calibration is not repeated.
  The integrated successor passes **8** generated composition checks, retains
  protocol **14**, completion **26**, resource-boundary **10** and safe-closing
  **22** passes, and pins the native diagnostic as a supervised dependency.
  A fresh explicit VM start follows **94.18%** host CPU idle / **86%** memory /
  zero swap. Stopped-cache preservation passes **0 / 9.4686 s**, retaining all
  **63** prior records and adding only the **3** actual stopped G users
  (**66** total / **3** volumes). The interrupted wrapper's observed exit is
  **137**, with `OOMKilled=false`; its scientific CLI/body result remains
  unobserved. No node/container is started or deleted by the cache check, and
  its explicit VM stop returns **0 / Stopped**. Static input validation passes.
  A separate headroom sample records **87.21%** CPU idle / **86%** memory /
  zero swap before explicit warm VM start **0 / 16.5501 s**. Same-node readiness
  passes **0 / 161.3579 s**, preserving original node caps/volumes and both
  complete **52 / 52** aliases. The retained terminal Job/Pod are rechecked before
  worker start; no image build/import, training or duplicate DATA readback runs.
  All **142** warm host samples retain the new process deltas; minimum idle is
  **55.58%**, memory availability **86%** and swap zero. The maximum host cycle
  is **1.1819 s**; native endpoint acquisition peaks at **0.0067 s / 0.0422 s**.
  Three complete host/Docker/Kubernetes/two-node guards pass **0 / 3.5622 s**,
  with a **1.2332-s** maximum complete cycle and **93,894** maximum selected API
  bytes under the unchanged five-second / one-MiB bounds. Initial idle is
  **82.48%**; subsequent samples are **75.67% / 71.80%**, all at **86%** memory
  availability / zero swap. New partial process metadata is present in every
  sample; original Mach, resource and guardian ACK/common-lease code remains
  exact. These are live idle-guard/readiness passes, not a daemon, closing,
  scientific or phase pass. Final binding and the complete original nine-role
  invocation remain required, with the named VM explicitly running at **4 / 16**.
  That successor's actual launch stops in environment preflight at **1**, before
  any local-before/DATA acquisition or training. The captured owner create-plan
  and self-container variable both use the new `-h` name, while the copied
  payload `own_container` regex still requires `-g`. Direct execution of that
  exact public function with the captured name reproduces the assertion before
  Docker inspection. The original payload result has no stack frames, so the
  reproduction is not relabelled as a saved historical traceback. Full
  daemon/CLI and the other **8** roles are `NotRun`; owner/supervisor/guardian
  remain **1 / 125 / 125**, at **18.2688 s**. The guardian's private-peer EOF is
  secondary; it reports no unsafe resource observation. VM retirement returns
  **0 / 13.1383 s**, and `Stopped` is rechecked. The environment caller's captured
  peak is **29,794,304 bytes**, with zero limit/OOM events.
  Independent local collection returns **0**. Since this invocation never reaches
  local-before, comparison uses the previous independent post-abort protected
  baseline, with only the intentional prelaunch checkpoint change accepted after
  exact bytes/size/mtime comparison to its frozen copy. Source/criterion hashes,
  native **2,237** metadata, criterion identities and all five canonical-record
  metadata remain exact; all **70** bound document pins match and no private
  metadata change is unaccounted. The absent before-frame and guest/DATA closing
  passes remain absent. Only then are checkpoints/documents thawed.
  A separate successor corrects the strict attempt-name mapping and includes
  selected basename/function/line traceback metadata without locals or source
  lines. Its **16** direct owner/payload identity checks cover all four actual
  payload roles, exact create-name/self-variable/label agreement, the captured
  refusal, prior/malformed names, wrong Docker name/owner label and sanitized
  failure frames. They pass without Docker/VM/training, alongside protocol **14**,
  completion **26**, resource **10**, safe-closing **22** and interval-integration
  **8** checks. The real native **21** checks and full live diagnostic evidence
  remain scoped and reusable; no native calibration or training is repeated.
  Fresh stopped-cache preservation, static binding, same-node readiness and
  complete live guards still precede a new original nine-role invocation.
  That corrected preparation's separate explicit cache VM start follows
  **86.76%** CPU idle / **86%** memory / zero swap. Stopped-cache preservation
  returns **0 / 9.9106 s**, retaining all **66** existing records and only the
  actual failed environment user (**67** total / **3** volumes). Its literal
  exit **1** remains a failure; no container/node is started or deleted, and
  explicit VM stop/status readback returns **0 / Stopped**. Static input
  validation passes with the **16** self-identity checks required before launch.
  A new headroom sample records **87.06%** CPU idle / **86%** memory / zero swap
  before explicit warm VM start **0 / 15.8549 s**. Fresh retained-node readiness
  passes **0 / 176.2658 s**, preserving original nodes/caps/volumes, terminal
  owner inventory and both **52 / 52** current image aliases, without image
  build/import, training or duplicate DATA readback. All **155** warm host samples
  contain the partial endpoint diagnostic; minimum CPU idle is **55.89%**,
  memory availability **86%**, swap zero and maximum host cycle **1.1829 s**.
  Three complete live host/Docker/Kubernetes/two-node guards return
  **0 / 3.5555 s**, with a **1.1957-s** maximum and **94,050** maximum selected
  API bytes under the unchanged bounds. Their idle samples are
  **83.05% / 80.82% / 85.23%**, all at **86%** memory availability / zero swap.
  All guard source pins remain exact at that cutoff. Final binding then passes,
  and the single original nine-role invocation passes ENV/local/frame/DATA-before.
  Its host CPU guard stops the body at **29.66% idle** over **1.0179 s**, with
  global tick deltas **361 user / 353 system / 301 idle** across **10** processors.
  The guard remains **30%**; this is a real reserve failure, not a test or
  convergence result. Supervisor/owner/guardian return **125 / 1 / 125** after
  **10,001.1621 s**; the owner records signal **15**, body `UnsafeIncomplete`,
  unobserved CLI/test result and four `NotRun` closings. Its **7,282** successful
  observations have minimum idle **46.03%**, excluding the failed interval.
  Caller peak is **2,275,299,328 bytes / 3 GiB**, with actual **0.5 CPU / no swap**,
  zero limit/OOM events, **86%** host memory availability and zero swap.
  Partial per-process interval metadata is retained for **576** matched PIDs,
  with **325** unavailable pairs. VM and Chrome are observed using CPU; security/
  installation-service averages are not exact interval measurements and no sole
  culprit is proved. Explicit VM retirement returns **0 / 18.8568 s**; named
  **4-CPU / 16-GiB / Stopped** status and all three owned PIDs gone are rechecked.
  Fresh independent local preservation returns **0 / 8.1078 s** across approved
  hashes, native **2,237** metadata, criterion identities, canonical-five metadata
  and private trees. Frozen root/resume copies and all **70** bound documents are
  exact before thaw. Guest/DATA-after and complete invocation success remain
  absent. The literal terminal summary (`../.build/phase278-current4958-full-daemon-i/attempt-summary.json`)
  is authoritative; no failed receipt is adopted. Keep the VM stopped and
  investigate the CPU event before any new attempt. Future full55 preparation
  remains unadmitted; its **28** integrated and **17** diagnostic/identity
  preparation checks start no hardware and grant no scientific pass.
  The separately prepared successor then passes protocol **14**, completion
  **26**, resource **10**, finite-proof/safe-closing **22**, owner/payload identity
  **16** and observer-composition **15** cases, reusing native **21** and the new
  supplementary **24** actual checks. Its common/guardian code is byte-exact;
  Mach acquisition and **30%** reserve remain exact. The only full-observer call
  change charges both supplementary streams to the unchanged **1-MiB** budget.
  The two saved CPU failures still refuse, and native/PS process estimates remain
  separate with explicit coarse identity, rounding and partial-coverage limits.
  After fresh **93.78%** idle / **86%** memory / zero swap, explicit cache VM
  start returns **0 / 17.1418 s**. Cache preservation returns **0 / 9.5550 s**,
  retaining all **67** users and the actual **3** interrupted-run compiler users
  (**70** total / **3** volumes), with no node/container startup/deletion, build
  or training. The two completed role wrappers remain **0**; the interrupted
  wrapper is observed **137 / OOM false**, not a CLI result. Explicit VM stop /
  `Stopped` and static binding return **0**.
  Separate warm admission records **95.69%** idle / **86%** memory / zero swap,
  then explicit VM start **0 / 16.2342 s**. Same-node readiness returns
  **0 / 171.0747 s**, preserving nodes/caps/volumes, the exact retained terminal
  owner before worker start, and both **52 / 52** aliases without image build/
  import, DATA reread or training. All **147** warm samples include the new
  diagnostic; minimum idle **55.69%**, memory **86%**, swap zero and maximum
  host cycle **1.2422 s**. Three complete guards return **0 / 3.5722 s**,
  with maximum cycle **1.2329 s** and **211,740** selected metadata bytes;
  supplementary raw reads are charged and never expand the allowance.
  Exact idle values **83.99% / 83.21% / 81.28%** accompany **86%** memory /
  zero swap. Current guard-source pins are sealed exact. The named VM is
  explicitly running within **4 CPUs / 16 GiB** for the checked invocation;
  final binding and the original full nine-role execution still remain. No new
  test-body/closing/scientific success follows from these idle admissions.
  The stale bootstrap-running continuation is reconciled to the actual failed
  result, no active session and exact pending cleanup. The idle diagnostic VM
  is explicitly stopped at **0**, after verifying both stopped node states,
  caps and original volume mappings; no Docker containers are running.
  Current original-data readback, physical training fit and convergence remain open.
  The earlier
  quiesce helper remains **1**, with its explicit VM stop **0**; fresh host
  source/native checks and fresh stopped-node/cap/original-volume checks now
  return **0** after a separate guarded engineering VM start. The earlier helper
  did not retain the failing assertion location. These fresh proofs do not
  reconstruct its missing pass. Both original nodes remain stopped during builds.
  Validate the new correction, reconcile through the supported lifecycle and
  verify original data, both-node census and one Ready frontend on the control
  plane before retrying focused placement. Convergence follows placement success and fresh
  reserves; both affected RL cases precede another complete daemon gate.
  Reuse the **10 / 10** isolated owner/guardian calibration and completed caches;
  do not repeat toy calibration or unrelated training for the operator change.
  Preserve invocation A **125 / NotRun**, Source J's **2 / 75** OOM failures/four
  missing closings and all prior failures. After the failed focused run, native
  **2,237** metadata, original nodes/volumes and pre-edit source **617** remain
  exact; explicit node/VM stop returns **0**, with `Stopped` verified. Current
  runtime correction validation and final documentation validation remain open.

- **Complete aggregate memory admission after lossless qualification retention.** The worktree replaces
  retained boxed held-out feature lists with packed vectors behind the existing
  opaque qualification type and copies retained snapshot/review byte slices.
  Raw DTOs, version-one encoding, public projections, predictions, work and
  qualification rules retain their existing contracts. Added classification and
  regression checks cover exact bytes, hashes, decisions, signed zero, rendering
  and release of original lists/shared backing memory. Scoped container Fourmolu
  and HLint pass **0 / 15.3439 s**, at **242,835,456 bytes** peak with zero
  limit/OOM events. Formatted Source J **19d1739f… / 617** compiles its library
  and CLI in the private warm-cache fork; all **25 / 25** qualification cases
  and the three unchanged phase guards pass **0 / 306.4428 s** under
  **1 CPU / 6 GiB / no swap**. Peak is **3,650,580,480 bytes**, with zero
  limit/OOM events. Exact bytes, predictions, decisions and original-list/shared
  backing release are covered; this is not a full-unit or production qualification
  pass. The same genuine historical ViT qualification passes paired old/new
  library observations at **0 / 32.7796 s** and **0 / 30.6988 s**, each under
  **1 CPU / 3 GiB / no swap**, without repeating training. Two independently
  decoded opaque qualified roots retain **309,498,488 → 75,321,928 bytes** above
  baseline after explicit major GC and a ten-second hold: **75.66%** less live
  heap, with exact public bytes and equality retained. Both observations have
  zero memory-limit/OOM events, host swap `0` and minimum host idle **72.89%**.
  Their container peaks include compilation and file cache; the live-heap delta
  is not a whole-process memory reduction or a full55 fit proof. Producer identity
  remains historical H-c. The eleven-row aggregate observation passes
  **0 / 529.1880 s** with all **22 / 22** public qualification checks, paired
  equality, GC and a ten-second hold. Two independent sets retain
  **740,721,624 bytes** of live heap above baseline. It preserves the same
  artifact order, **1 CPU / 3 GiB / no swap**, **2-GiB heap** and deadlines,
  with explicit compacting GC (`-c`). Container peak reaches **3 GiB**, with
  **3,550** memory-limit events but zero OOM events; minimum host CPU idle is
  **55.46%**, memory-pressure availability **91%**, and swap `0`. This proves
  the completed-SL root component under that configuration, not spare container
  margin or full55 fit. The prior default-collector attempt remains **1** with
  a generic exception during the second Tiny ImageNet decode; its exception
  category is unproven. Producer identity for the aggregate remains historical
  Source **8af7549a…**. Current primary-run overlap, native/tuning transients and
  aggregate full55 memory admission remain open; no further representation
  change is yet proved mandatory.

- **Complete current standing engineering gates.**
  The subsequent five-component prebuild returns **1 / 112.7213 s** because
  `subprocessArguments` is used but absent from the integration test's import
  list. No test body runs; peak is **2,463,256,576 bytes**, with zero limit/OOM
  events, and the supervisor stops the VM. Candidate I **5f7a6ec3… / 617** changes
  only that import. Scoped container Fourmolu and HLint checks return `0`.
  The incremental compile then reaches LLVM output but returns **1 / 55.7714 s**
  because the helper's **128-MiB `/tmp` tmpfs** fills. Peak is
  **4,043,952,128 bytes**, with zero limit/OOM events; this is not exhaustion of
  the measured **99.97-GB** guest free space. Move compiler scratch to a bounded
  disk directory without raising CPU/RAM limits. The cached H1 continuation
  uses **1 CPU / 6 GiB / no swap**, one Cabal job and a **3-GiB GHC heap**.
  Integration and negative-control link stages complete, but H1 returns
  **1 / 1,114.4677 s** when GHC exhausts that heap compiling the large unit
  `Main` module. Peak is **6,423,887,872 bytes**, with zero limit/OOM events;
  compiler scratch peaks at **330,476,533 bytes** and is removed. Across **535**
  host samples, minimum memory-pressure availability is **97%** and swap stays
  **0**. The supervisor stops the owned VM at `0`; this is a compiler failure,
  not a qualifying test pass. Preserve all warm objects and completed diagnostic
  evidence. Investigate a truthful, bounded execution of the existing three
  phase guards without compiling the unrelated full unit entry module owned
  by Phase `280`. The first scoped runner returns **1 / 42.6560 s**: GHC
  identifies the cached home unit as `jitml-0.1.0.0-inplace-jitml-unit`, whereas
  the tiny caller requests the default `main` unit. Cached interface inspection
  completes at `0`; that attempt reaches no linking or guard execution. Peak
  is **1,978,998,784 bytes**, with zero limit/OOM events, and VM stop returns
  `0`. Corrected B reuses that checked interface with its observed unit identity.
  It compiles only the tiny caller, links the retained test object and lists/runs
  exactly the three unchanged guards: **3 / 3**, **0 / 15.4808 s**, at
  **2,649,473,024 bytes** peak with zero limit/OOM events. All **617** current
  source rows, four cached test ELFs and unchanged library/whole CLI
  **5778730a…** pass before/after verification. The cache is read-only; no
  library, CLI or large unit entry module rebuild occurs. This is a scoped
  guard/artifact result, not a full-unit standing transcript or an H1 pass.
  Preserve those artifacts for the unfiltered negative-control, backend and
  daemon gates and the current immutable-image proof.

  The nontraining pure shape census passes **0 / 13.8313 s**, at
  **2,056,904,704 bytes** peak with zero limit/OOM events. It resolves **11 SL /
  43 native / 1 tuning** rows: **730,779** SL and **347,268** native served
  parameters, **1,738,816** ARS trace coordinates across the four primary plans,
  and **242,513,920 bytes** of configured packed initial/final tuning slots.
  These are logical counts, not measured retained heap or a complete wire-size
  bound. Caller execution takes **0.8441 s**, without dataset/model/key reads,
  training or JIT. Both jobs retain full current source and library/CLI proof;
  the explicit post-batch VM stop returns **0 / 2.0062 s**. Host swap remains
  **0**. Do not raise RAM or repeat completed training/build work. The subsequent
  compacting-GC aggregate observation establishes the completed-SL retained-root
  component, while primary overlap and native/tuning transients remain unmeasured.
  No further source repair is yet proved mandatory. Current Source J criterion
  materialization, real-Root capture, derived-image build, baked-image coherence
  and canonical alias adoption now pass as recorded above. Current Source J
  four-component compilation and the separate original three guards also pass,
  with their exact scopes recorded in Current Continuation. The
  supported unfiltered CPU negative-control and backend gates using those
  artifacts are now complete at **2,710 / 2,710** and **43 / 43**, with exact
  current-source records adopted. The daemon gate follows current-stack recovery
  and original-data readback; current Apple Metal validation also remains open.
  Remaining standing engineering and normal-stack/scientific
  execution remain open. Neither scoped success establishes full55 fit or
  qualification; H1 and the first scoped runner remain recorded failures.
  The H-c cohort result remains genuine evidence at its recorded source; the
  import fix neither changes its numerical work nor supplies new qualification.

- **Preserve the recovered normal stack through remaining qualifying runs.**
  Current Source J recovery and full original-data readback pass as recorded
  above. Repeat the owned before/after preservation checks around daemon and
  scientific execution; the required later DOWN/snapshot/native restoration
  remains separate. The following recovery history retains its original cutoff.
  VM lifecycle is explicit: the named `jitml` profile has **4 CPUs / 16 GiB /
  256 GiB**, and generic autostart is removed/disabled. Cluster-stopped runtime
  builds/tests use **2 CPUs / 6 GiB / no swap**; the separate image builder has
  the VM outer limit. Normal training uses **1 CPU / 4 GiB / no swap**. Lifecycle callers use **0.5 CPU / 3 GiB**, sharing the client slot
  with one serial **0.5-CPU / 512-MiB** snapshot helper. Both retained nodes have
  **1.5-CPU / 5-GiB / no-swap** caps. Actual Pod admission, node Allocatable,
  placement and VM overhead must fit the live envelope; VM limits alone do not
  prove that fit. Follow the [explicit VM contract](../AGENTS.md#explicit-local-vm-management).
  Keep both retained C nodes Stopped during helper or test-stanza builds in
  the explicitly started named VM. The generic VM is retired; its data
  disk and private OS/settings recovery copy remain offline.
  The canonical build completes
  within the VM outer bound, reusing all seven pre-copy toolchain RUNs.
  No qualifying workload has resumed. Keep `restart=no`,
  lifecycle **0.5 CPU / 3 GiB / no swap** and cluster-stopped engineering
  **2 CPUs / 6 GiB / no swap** limits.

  **Validate runtime reserves and storage recovery against the retained baseline.**
  Source **da2c5f03… / 616** remains retained engineering evidence. Retained storage
  Source **46adae07… / 617** passes scoped container formatting/HLint and the
  complete **12 / 12** storage regression tree, including real bind
  mounts and systemd cold-start ordering, in **60.06 s** at **1.77 GiB** peak
  without limit/OOM events. The exact affected integration case passes **1 / 1**;
  the current library exports the four startup files and compiles a read-only
  consumer verifier in **19.09 s**. These retain their Source46 scope.
  Frozen Source **c1b4de98… / 617** derives runtime reserves from live per-node
  capacity without changing profiles, application jobs, hard caps, recipes or
  bars. Scoped style **J** returns `0`. Its combined bounded engineering check
  passes **0 / 169.0123 s** over all five resource trees (**120 / 120**, including
  seven calibration cases), signal controls (**6 / 6**) and PV storage (**12 / 12**).
  Parent peak is **3,046,715,392 bytes / 2.84 GiB**, with zero limit/OOM events
  and no host-watcher error or stop. The exact affected integration check now
  passes **1 / 1**, and the current four-file bundle exports successfully. Its
  contents, registry and profile match installed Source46 except the JSON source
  field: reuse the installation and restoration, without repeating either.
  The corrected ignored consumer/calibrator V2 compiles **0 / 10.6636 s**, at
  **1,039,831,040 bytes** peak, under **0.5 CPU / 3 GiB / no swap**, using exact
  current integration dependency IDs. Retain the earlier ownership-preflight
  and inert-launch socket refusals; the corrected launcher uses daemon-side
  `/var/run/docker.sock` without changing SourceE or the helper. Reuse library,
  executable and test proofs. Compilation and preparation prove no actual
  calibration, consumer readback, new canonical image, qualification, full-stanza
  or phase pass. The actual V2 operation refuses before any reservation write:
  `findLine` examines Kind's first `ExecStartPre` (`modprobe`) and overlooks the
  appended verifier. Read-only effective-property capture passes **0 / 2.1925 s**;
  both dependency tokens and the second exact, non-ignored verifier are present,
  and both pre-start commands exit `0`. No bundle reinstall is needed.
  Retained Source **62447d4e… / 617** validates all pre-start records through one
  pure production validator. Four parser regressions and the real systemd fixture
  with a preceding harmless hook cover the defect before and after cold restart.
  Scoped container style passes. The complete focused check passes
  **0 / 177.2641 s**: **120 / 120** resource, **6 / 6** signal and **16 / 16** PV
  cases, at **3,013,693,440 bytes / 2.81 GiB** peak with zero limit/OOM events,
  zero host swap and no watcher fault. Full **617** source rows, current CLI
  (**237,824,128 bytes / f9419915…**) and actual mounts are verified. The
  current engineering checkpoint (`../.build/phase278-stateful-pv-fix-20261101-a/focused-f-terminal.json`)
  retains that scope. The actual current-F stage-one continuation passes
  **0 / 25.11179 s**, at **2,067,865,600 bytes / 1.93 GiB** peak: exact integration
  **1 / 1**, four-file bundle export, current consumer and direct two-argument
  calibrator compilation. Bundle contents remain identical to the installation;
  reuse it without reinstalling or restoring. Source F remains unchanged.
  The subsequent official calibration and independent read-only consumer proofs
  below complete stage one only. Source F's canonical image is independently
  proved below at its own scope; neither stage establishes Ready publication, application DATA,
  full-stanza, qualification or phase closure.
  Reuse the same private Linux cache, with its current seven selected bytes
  observed before each incremental build; no new clone is claimed. The chart
  and serial, bounded admin-process corrections pass **31 / 31** resource and
  **6 / 6** signal checks under exact component dependencies. The entire public
  chart tar and all **32** rendered documents differ by only the intended
  `BOOKIE_MEM` → `PULSAR_MEM` word. The
  V6 engineering result (`../.build/phase278-normal-rollout-20261031-a/pulsar-focused-v6/focused-output-v6/focused-summary.json`)
  and independent comparison (`../.build/phase278-normal-rollout-20261031-a/pulsar-focused-v6/independent-compare-a-result.json`)
  retain those scopes. The retained canonical Source-F build passes
  **0 / 2,273.20052 s** (**37.89 min**), selecting immutable image **4058012e…**.
  The same Dockerfile reuses all seven toolchain RUNs; source code-quality,
  frontend and Compose-plugin steps complete. All **617** Root source rows,
  seven selected native/cache controls and the same C nodes/restore marker
  remain unchanged. The host watcher records minimum memory availability
  **97%**, zero swap and no pressure stop. A read-only **0.5-CPU / 512-MiB**
  post-image observer passes **0 / 2.06769 s**, verifying all **617** raw Source-F
  inputs and whole installed/plan CLI equality: **237,824,320 bytes / 428cecd9…**.
  That canonical CLI has its own identity, distinct from the retained private
  engineering **f9419915…**; binary reproducibility is not inferred. Historical
  **01006871…** and earlier image proofs remain retained at their actual scopes.
  Immutable normal Source-F templates V2 materialize at `0`; mapped-tool identity
  preflight passes **0 / 2.184 s**, without Root/native-cache writes. These are
  image/tooling proofs, not Ready publication, DATA or qualification.

  **Reuse and validate the restored stack.** Selected generation
  **cold-pv-20261031-c** and normal fresh-CID filesystem restoration already
  pass. Reuse the same **6dd5… / c1c9…** nodes and completed **78cd…** restore
  marker; do not recapture, recreate or restore them again. The
  fresh-restore checkpoint (`../.build/phase278-cold-recovery-20261031-a/fresh-restore-summary.json`)
  is filesystem evidence, not application health. The bounded rollout exits
  **1 / 1,238.89 s** at Pulsar's **900-second** readiness wait. The corrected broker
  init uses its bounded heap, but the running ZooKeeper Pod reads the separate
  host-backed home rather than the populated restored node-local home. The
  actual mount inspection (`../.build/phase278-normal-rollout-20261031-a/normal-execution-d/zookeeper-live-mount-inspection-c-result.json`)
  retains both identities and directory inventories; original metadata remains
  retained. Project storage before node containerd/kubelet startup and verify
  actual consumer-root identity before reuse/convergence. The four generated
  startup files are installed in both retained nodes with eight independent
  content/metadata readbacks. Their actual cold start completes projection
  before both containerd and kubelet; node-side projection verification passes.
  Official Source-F operation **C** passes **0 / 4.23084 s**. Lease/reuse and
  physical-origin guards pass before any reservation write; both node reservations
  are reconciled, and strict live Ready/cap validation returns true with both nodes
  at **1,250m / 4 GiB Allocatable**. Fresh post-calibration metadata **E** returns `0`,
  observing Running/Ready regular-container coverage for all four PVs, the retained
  ZooKeeper UID and true within-budget flags. The observer itself makes no budget
  claim: the official production helper supplies that proof. Independent read-only
  current-F consumer verification passes **0 / 2.19519 s**, with actual PID-root
  guards and identical Source-F observations before and after. Earlier metadata
  and SourceE failures retain their recorded scopes. This completes the required
  pre-canonical calibration/budget/positive-four/physical-consumer stage using the
  retained image as a runtime container; it proves no current-image qualification
  or Ready publication.
  After the Source-F canonical build, the same C nodes start at `0`. Warm metadata
  **F** using that immutable image passes **0 / 2.166 s**: all four PVs have
  Running/Ready consumers, ZooKeeper's UID is preserved and both nodes report
  **4 GiB Allocatable**. This is metadata evidence, not full-stack readiness or
  original application-DATA readback.

  Ordinary Source-F bootstrap's managed operation returns **1 / 805.781127417 s**,
  including **32.449 s** of shutdown. Its **78-step** plan fails at the explicit
  **300-second** coordinator rollout wait. Previous coordinator logs show exit
  **2**: topic-family `kubectl` targets `http://localhost:8080`. This is not an
  observed OOM. Other final applications and monitoring are ready at that cutoff;
  an earlier network-pull timeout recovers. Across **369** watcher samples,
  memory availability stays at least **97%**, swap stays `0`, and neither a
  stop reason nor observer error is recorded. The watcher stops the same two
  nodes with Docker stop `0`; node exit **137** follows the **30-second** grace
  interval, which supplies no clean application-shutdown proof. Named-VM stop
  returns `0`. Source F and image **4058012e…** build/coherence proofs remain retained.

  The actual installed-tool A/B passes **0 / 0.498812292 s**, at **77,463,552 bytes**
  peak without OOM, using `network=none` and only a synthetic dummy service account.
  Both kubectl calls return **1** as expected: without the global flag the URL is
  `https://127.0.0.1:443`, while valid literal `--request-timeout=23s` selects
  `http://localhost:8080`. This proves the scoped endpoint-fallback defect under
  the installed tool. No real credentials are read; authentication, API readiness
  and Ready publication remain unproved.
  Frozen Source G **593abb1a… / 617** changes exactly the production argument helper
  and its regression test. Only empty-kubeconfig calls omit the global flag;
  explicit host **23s**, local **25s**, remote **17s + 3s kill**, shared `flock`
  admission and admin **5s** remain unchanged. Scoped container style L passes
  **0 / 2.191743833 s**. The complete focused G check passes **0 / 188.184199125 s**:
  **121 / 121** resource, **6 / 6** signal and **16 / 16** PV cases, with
  **3,082,276,864 bytes / 2.8706 GiB** peak, zero `max`/`oom_kill` counters, minimum
  memory availability **97%**, zero host swap and no observer fault. All **617**
  source rows remain equal before/after/at Root; the private CLI is
  **237,824,584 bytes / d937a756…**, and all **14** actual mounts are verified.
  The focused G result (`../.build/phase278-stateful-pv-fix-20261101-a/focused-g-terminal.json`)
  retains this engineering scope. The G canonical build now passes
  **0 / 2,289.0563 s**, selecting image **29f0d143…**; code-quality, frontend and
  Compose-plugin steps finish, with all seven toolchain RUNs cached. Whole
  **617** Root rows, the seven selected native/cache controls and retained
  C-node state/volumes/marker remain unchanged, with minimum host memory
  availability **97%**, zero swap and no watcher fault. Post-image observation
  passes **0 / 1.2429 s**, proving all **617** baked rows and whole installed/plan
  CLI equality: **237,824,768 bytes / 80d3d23c…**. The canonical CLI has its own
  identity; private **d937a756…** bit reproduction is not assumed. Normal V2
  materialization returns `0` for **11** actual G specs after correcting an
  ignored receipt-order check; the first refusal remains retained. The unchanged
  full-ViT driver compiles once against the baked library at **0 / 6.3517 s**,
  with **1,146,675,200 bytes** peak and zero limit/OOM events, using exact current
  integration component dependencies plus its explicit Unix supplement. No
  library/executable or integration stanza rebuild is requested. Driver ELF is
  **173,116,064 bytes / c4439e55…**. This proves compilation only. The later
  actual G coordinator reaches service-account API/remote execution, resolving
  the old localhost fallback failure; whole-stack Ready, original DATA, learning
  and qualification remain unproved.

  Preserve F's failed operation and image/coherence proofs at their actual scopes.
  Reuse the unchanged F storage-bundle/guard installation and completed restoration;
  do not reinstall or restore merely for the new source. Use the verified
  canonical G image and its installed CLI for the ordinary bootstrap retry.
  G mapped preflight and same-node startup return `0`. Read-only warm metadata
  returns **0 / 70.842 s** after **14** attempts, preserving the original
  ZooKeeper UID and positive Running/Ready coverage for all four claims. Its
  unchanged F bundle supplies registry provenance only; literal Allocatable
  comparisons do not establish calibration or current-G guard compliance.
  Ordinary G bootstrap returns **1 / 798.6314 s** after **78** steps,
  exhausting the coordinator's **300s** rollout wait. Its actual new G image
  reaches remote execution, but the first Java topic-admin call reaches the
  **17s** remote watchdog with literal exit **124**. The supervisor stops both
  nodes successfully as an operation, with node exit codes **137**, then stops
  the VM. This is not a clean application shutdown claim. Sampled host memory
  availability remains **97%**, with zero swap and no pressure/observer fault.
  Explicit VM restart and same-node startup return `0`; neither recreates nodes
  nor restores/reseeds data. A passive diagnostic returns **0 / 21.2613 s**:
  broker/proxy exact first-topic stats answer in about **0.052s**. The Toolset
  retains **250m CPU / 512 MiB / no swap**. Each sampled Java process holds the
  shared lock beneath its own live watchdog and uses almost the entire CPU
  quota; replacement is observed without accumulated old Java processes. Peak
  Toolset memory is **156,450,816 bytes**, with zero limit/OOM events or memory
  pressure. This strongly implicates per-invocation JVM work, but does not
  identify a specific startup, GC or request stage. One longer, read-only admin
  stats call at the same verified caps returns **0 / 24.1872 s**, with **5.921266
  CPU-seconds** (about **97.9%** of the quarter-CPU quota) and **159,132 KiB**
  maximum RSS. It returns a JSON stats object with no forced cleanup or error.
  Toolset peak is then **170,098,688 bytes**, still without limit/OOM events.
  This establishes the **17s** deadline mismatch at the retained CPU budget;
  it does not justify larger CPU/RAM caps. Actual Toolset `/usr/bin/curl`
  **7.81.0** is present and its version probe succeeds. A lightweight exact-topic
  HTTP correction passes independent static review, preserving serial
  create/stats operations, strict response checks, remote watchdogs, shared lock
  and existing caps. The diagnostic supervisor returns
  **0 / 25.3402 s**, with host availability **97%** and zero swap. Afterwards,
  node stop returns `0` with both node exit codes **137**; explicit VM stop
  returns **0 / 4.2429 s**, and all VMs are verified Stopped. Do not repeat full
  bootstrap until the correction is validated.

  Retained Source H-a **a5e7719f… / 617** is frozen across exactly five changed source
  paths. Scoped container formatting/HLint D returns **0 / 6.5142 s**, with all
  five steps successful, host availability **97%** and zero swap. Earlier A/B
  formatting/lint nonpasses remain literal in the local continuation checkpoint;
  no failed receipt is reused as a pass. Current Root bytes equal all five
  verified formatted shadows. It replaces per-topic JVM administration with the canonical internal
  chart's HTTP endpoint. Both callers require exact-topic stats with **HTTP200 +
  a JSON object** after **PUT204 or409**, so partitioned-name conflicts cannot
  acquire family evidence. Process failures, partial responses, malformed status
  framing and other HTTP statuses remain failures. The accepted portable test
  proposal exercises real curl against a native loopback server; its fixture
  validates and strips Linux admission arguments, so actual remote watchdog/
  lock/protocol execution still needs a real Pulsar smoke check. The same
  candidate enables explicit CLI/test RTS limits with positive/negative
  acceptance controls, preserving default runtime settings and all numerical
  recipes/bars. The actual inert H parent passes all **21** checks, including
  full coverage of **15** mounts, exact source/caps/fixture images, stopped
  retained nodes and the restore marker. H-a focused compilation returns
  **1 / 13.2147 s**: the library build reports only an unused
  `ObservedProcessOutcome` import in Bootstrap after the HTTP change. The
  resource/signal/PV trees remain **NotRun**. Peak is **1,839,546,368 bytes**,
  with zero OOM events, host availability **97%**, zero swap and no observer
  fault. The supervisor stops the VM successfully; the cluster was stopped
  throughout. Preserve the H-a freeze, both failure streams and partially
  compiled cache. H-b removes only that import, retaining the same numerical
  recipes and exact five-path G delta. Formatted candidate **e412b100… / 617**
  passes scoped style E at **0 / 6.3947 s**, with all five steps successful.
  H-b is frozen and passes all **21** actual inert checks, including **15**
  full mounts. Its complete focused invocation returns **1 / 156.7677 s**.
  Library/CLI build succeeds in **101.0605 s**, producing private CLI
  **237,836,136 bytes / 985ff025…**; all **122 / 122** resource cases pass,
  including actual curl protocol and exact-topic controls. Three of six signal
  cases pass, including the new CLI/self RTS acceptance controls; three
  Coordinator cases time out waiting for readiness. The PV tree remains
  **NotRun**. Code review identifies the old fake-kubectl fallback `items: []`
  instead of the new strict HTTP response; detailed temporary daemon logs were
  not retained, so this is a code-derived diagnosis. An affected integration
  assertion also still expects the old Java command text. The proposed H-c test
  correction retains all 34 exact GET addresses, strict protocol semantics and
  existing shutdown deadlines; it adds that existing test file as a sixth
  changed G path without changing production behavior or numerical recipes.
  Current-cache lineage must preserve both H-a and H-b nonpasses and the actual
  H-b build/resource successes. Peak is **3,114,713,088 bytes**, with zero
  limit/OOM events, host availability **97%**, zero swap and no observer fault.
  The supervisor stops the VM; all VMs and retained nodes are Stopped. A fresh
  complete H-c focused invocation remains mandatory before canonical image/
  coherence or actual normal-runtime proof. That correction is now applied and
  frozen as **9b407084… / 617**, with exactly six changed G paths. Six-file
  container formatting/HLint F passes **0 / 17.0117 s**, all five steps successful.
  The new H-c inert parent passes all **21** checks and **15** full mounts;
  the complete focused invocation returns **0 / 95.3234 s**, passing **122 / 122**
  resource, **6 / 6** signal and **16 / 16** PV cases. Peak is **2,141,011,968
  bytes**, with all limit/OOM counters zero, host availability **97%**, zero swap
  and no observer fault. All **617** source rows match before/after/at Root.
  The whole private CLI remains **237,836,136 bytes / 985ff025…**, proving actual
  incremental reuse. This is not a full-stanza or live-stack pass. Actual V7
  canonical file gates then return `0`; Root and independent reviews accept the
  bound pinset, exact raw-mount view and seven-file preservation scope. The
  canonical H-c build returns **0 / 2,266.2241 s**, selecting immutable image
  **61b0ffca…**. All seven pre-copy toolchain RUNs are cached; code-quality,
  frontend and Compose-plugin stages finish. The source/preservation/node
  controls pass, with host availability **97%**, zero swap and no watcher or
  cleanup fault. Post-image verification returns **0 / 1.3336 s**, proving all
  **617** baked rows and whole installed/within-image-plan CLI equality at
  **237,836,328 bytes / 5778730a…**. Private **985ff025…** bit reproduction is
  not assumed. Actual canonical RTS acceptance then returns **0 / 0 / 1** for
  baseline, valid N1/M3G and invalid controls, with identical valid/baseline
  output, **104,882,176 bytes** peak and no OOM/retirement issue. No 3-GiB
  allocation, training, API, Ready, DATA or qualification pass is implied.
  The unchanged full-ViT harness compiles against that actual image at
  **0 / 6.0035 s**, producing **173,194,360 bytes / f74e68db…**, with
  **1,146,515,456 bytes** peak and zero limit/OOM events. This proves compilation
  only; training remains unrun. The retained cluster stays stopped, and fresh
  EvidenceHelper compilation also passes **0 / 6.2983 s**, producing
  **206,145,728 bytes / 014c30a3…**, with **1,136,418,816 bytes** peak and zero
  limit/OOM events. Both compiles finish before any H-c node start. The mapped
  startup tools/caps/stopped-node preflight passes **0 / 2.1916 s**; it starts
  no services and establishes no Ready or DATA pass.
  Fresh current-linked export passes **0 / 1.3958 s**: all **617** physical
  source rows match before/after, and both complete **55**-row contract vectors
  equal the approved f138 vectors. Peak is **236,167,168 bytes**, with zero
  limit/OOM events. New source-bound criterion judgments remain separately
  reviewed; numerical approval and execution do not transfer from an export.
  Both retained nodes then start at **0 / 2.0686 s**. The bounded read-only warm
  observer passes **0 / 32.9323 s**, confirming two Ready nodes, positive running/
  Ready coverage of all four PVCs and the original ZooKeeper UID. This is
  pre-calibration metadata only. Ordinary H-c bootstrap then passes
  **0 / 533.2197 s**, reporting **120** executed steps and all **eight** components
  Ready. The first unchanged V3 original-data readback passes **0 / 4.3005 s**,
  checking all **12 / 629,581,277 bytes**, whole membership/full hashes, live
  health/readiness and the original fixture. No reseed or rebaseline occurs.
  Host availability stays **97%** with zero swap. The ordered cold sequence
  then passes: node stop **0 / 30.3853 s**, explicit VM stop **0 / 4.2788 s**,
  explicit VM start **0 / 16.9415 s**, and same-node start **0 / 2.0419 s**.
  Both node exit codes **137** remain literal; no clean application shutdown is
  inferred. After VM boot, the nodes are verified Stopped with `restart=no`
  before the separate start. Cold bootstrap passes **0 / 343.8475 s / 114 steps**,
  with eight Ready components, followed by the second unchanged V3 full
  original-data check at **0 / 4.2008 s**. Both checks retain the full original
  objects, fixtures and zero-ACK expectations without restore or reseed.

  Four genuine current-source prospective criterion judgments and distinct
  principal/peer assessments are bound to the actual **110**-contract export.
  Typed plan/materialize/real-Root FILE capture pass **0 / 1.6472 s**,
  **0 / 2.4372 s** and **0 / 1.6082 s**. The complete curated closure is
  **60 files / 8,832,806 bytes**, profiles **15 / 6 / 15 / 16**; publication is
  create-only, with nonselectors verified before selectors. All **617** source
  rows stay exact, peaks remain below **245 MB**, and limit/OOM events are zero.
  Exact retention exceptions cover only these deliberate files. The existing
  image keeps its historical baked metadata; the current physical-Root read-only
  FILE view is independently captured, without a code/image rebuild. These
  approvals and DATA plumbing establish no scientific or hardware result.
  A fresh inventory reports **29** Running/Ready Pods and **3** completed Pods.
  Effective requests fit each node's **1,250m / 4 GiB** Allocatable; individual
  Pod limits can overcommit that capacity, while the parent **1.5 CPU / 5 GiB**
  ceilings remain binding. Full live memory fit and new nested OOM/restarts
  still require the bounded diagnostic/cohort observations.
  G evidence remains at its original source; no Ready/DATA/qualification claim
  transfers to H.
  Any conditional pending-install repair still requires actual
  public Helm history. The earlier names-only observation and pre-canonical V4
  health/edge full-DATA plan retain their cutoffs, with V4 **NotRun**; do not repeat
  the old-image full bootstrap. Current H-c Ready and first V3 original full DATA
  now pass at the scopes above, including the ordered cold cycle and second
  full-DATA readback. Current-source engineering and scientific qualification,
  plus complete old-default state retention, remain separate obligations. During container engineering, keep the
  retained cluster and all other VMs stopped. The exact retained nodes now use
  `restart=no`: starting the named VM alone must not restart the cluster.
  Through normal bounded
  bootstrap, verify live node caps/Allocatable, effective regular/init/sidecar
  budgets and namespace defaults, aggregate requests/limits, control-plane
  placement, operator-generated Pods, all eight ready components, and new
  OOM/restart observations. Inspect actual public Helm history before any
  conditional pending-install repair. The Service-proxy observer must retain
  unknown or late backlog observations; inherited broker traffic may replay.
  The guarded rollout plan (`../.build/phase278-normal-rollout-20261031-a/normal-execution-d/plan.json`)
  preserves the required image proofs and ordinary CLI sequence.

  **Complete original application-data readback after current-image Ready.**
  The Ready-required V3 readback verifies all original
  **12 objects / 629,581,277 bytes**, whole-bucket membership and original
  sentinel/message/ACK expectations without reseeding or rebaselining. This
  first readback and the ordered cold cycle with second full-DATA readback
  now pass. Neither readback was waived by the pre-canonical endpoint absence. The generic default VM is now soft-deleted without deleting its Docker
  data disk. All **15** OS/settings files have private kernel COW recovery
  copies; the original **512-GiB** runtime disk and named jitml configuration/
  data disk retain their full stat identities. Only `jitml` remains configured,
  at **4 CPUs / 16 GiB / 256 GiB**, with explicit start/stop. Keep offline legacy data and recovery
  copies until complete state migration is verified; no data purge is claimed.
  Automatic startup jobs remain disabled and their plist/wrapper files absent.
  Preserve later host FILE/native-inventory continuity at its actual cutoff;
  neither cold capture nor this readback reconstructs the four missing original
  CPU55 closing operations.

  **Preserve evidence boundaries and the remaining qualification order.**
  Keep full-unit OOM, failed cache-image/stream preservation, ownership and
  prefix-preparation nonpasses literal in the
  local continuation checkpoint (`../.build/phase278-current/continuation-checkpoint.json`).
  Earlier source-specific passes remain historical. The focused **37 / 37**
  result does not replace a full-unit result or this phase's unfiltered
  standing gates; the existing full-unit failure remains literal. Refresh required engineering, criterion and
  qualification evidence for the changed source, then follow the CPU diagnosis,
  complete fresh CPU qualification/admission, verified native restoration and
  genuine Apple context/Apple55 obligations below. Keep recipes, seeds, bars,
  original FILE scopes and failed journals unchanged. This is Phase278's
  operational prerequisite; it adds no later-phase blocker or model-quality
  gate and establishes no full-stack, qualification or phase-closure pass.

- **Retain actual RTS acceptance and apply it to fresh qualification.**
  Historical G's isolated observer returns `0` while its children return
  **0 / 1 / 1**; canonical G refuses the proposed runtime controls. That
  nonpass remains literal. H-c enables explicit CLI/test controls without
  changing numerical recipes or bars. Its actual canonical CLI acceptance
  returns **0 / 0 / 1** for baseline, N1/M3G and invalid options; focused signal
  cases also pass. The unchanged diagnostic below uses its separately linked
  threaded RTS-enabled binary. The fresh full55 launcher must bind the actual
  current executable, explicit thread/heap limits and its own finite supervisor;
  neither the old uncapped launcher nor a help-command check is a memory-fit proof.

- **Retain the completed ViT child and whole-cohort diagnostics.**
  The unchanged index **0 / seed1009** child returns `0`: production training
  takes **553.2228 s**, PID1 ownership **555.1960 s**, and outer supervision
  **557.3797 s**. Actual counters are **40 epochs / 640 optimizer updates /
  80,000 gradient-example visits**, with **1,000** held-out examples and
  accuracy **0.283**. Train/validation losses are **1.49348 / 2.15875**; real
  `linux-cpu-onednn` device/parity evidence is present. This is one diagnostic
  child, with no own-initial metric, five-run completion, cohort selection,
  publication, qualification or lane-admission claim.

  The **1 CPU / 4 GiB / no-swap** child runs with **N1 / M3G** and all four
  numerical thread controls at `1`. Peak cgroup memory is **2,250,633,216
  bytes**, with every limit/OOM event zero. Maximum sampled live Haskell heap
  is **731,764,584 bytes**; **1,484,315,835,072** cumulatively allocated bytes
  are recycled allocation volume, not simultaneous RAM. GC consumes about
  **27.5%** of CPU time. Driver cleanup needs no forced kill; observer exit
  **143** is its recorded normal TERM after the driver returns `0`.
  Host availability stays **97%** and swap stays zero. Both API snapshots
  contain the same **32** Pod UIDs, unchanged container IDs/restart counts,
  no new recorded OOM states and all **29** Running Pods Ready. The subsequent
  unchanged V3 full original-data check passes **0 / 2.0563 s**. Snapshot scope
  does not establish a continuous global absence of OOMs or reconstruct the
  four missing historical closing operations.

  Do not repeat the completed prefix or this standalone child. The subsequent
  genuine production-path cohort diagnostic (`../.build/phase278-stateful-pv-fix-20261101-a/full5-current-diagnostic-summary-a.json`)
  completes all five original runs, report refinement, publication and an
  authenticated reread at **0 / 2,847.1074 s**. The production-scenario interval
  is **2,808.0429 s**; authenticated reread takes **25.1319 s**, followed by
  **10.5562 s** with both genuine report roots held and equal. The shared
  **1-CPU / 4-GiB / no-swap** client preserves N1/M3G, all four thread controls,
  original work/seeds/bars and the unchanged four-hour row deadline.
  It reaches the **4-GiB** ceiling and records **2,008** cap/reclaim events,
  with **zero OOM/kill events**. Driver exit `0` precedes cleanup; only the
  sampler receives TERM (`143`). All **1,379** host samples record availability
  **97%** and swap zero. This proves successful containment, with no spare
  headroom or whole55-fit claim.

  Post-reread current memory is **1,950,527,488 bytes**; parent maximum observed
  live Haskell heap is **478,226,552 bytes**. Its **231,139,201,896** cumulatively
  allocated bytes are recycled allocation volume, not simultaneous RAM.
  Before/after snapshots retain all **32** Pod UIDs and **48** container/restart
  records, with **29** Running/Ready and **3** Succeeded Pods. The unchanged
  original V3 full-DATA/fixture readback passes afterward at **0 / 2.0809 s**.
  Explicit node stop and named-VM stop return `0`; that diagnostic ends with
  all VMs Stopped.
  This one-row diagnostic establishes neither full55 qualification/admission
  nor the initiating cause of the historical timeout or host panic. Establish
  accumulated full55 parent/report/native/serialization and authenticated-reread
  fit before the fresh matrix acquisition below.

- **Bind fresh CPU55 resource supervision before acquisition.** The retained
  historical sequence uses plain Compose commands without the current explicit
  context, bounded overrides or thread/heap controls; prepare a fresh launcher.
  The maintenance watcher's **5,400 s** ceiling cannot supervise the unchanged
  **4 h** row envelope or the full cohort. Use finite whole-cohort supervision
  with bounded-memory observation and retirement of descendants on failure.
  The aggregate retains checkpoint/cohort evidence across rows. Establish actual
  retained payload and joint parent/child memory fit through cohort refinement
  and publication before the full **55-row / five-run** invocation; serial rows,
  an RTS heap limit and a standalone ViT peak alone do not prove that fit.
  Preserve original seeds, joint-success grading, full-five coverage, served
  index **0** and every existing recipe/bar. The payload-fit audit remains open;
  historical parent RSS alone does not establish a minimum live heap.

- **Investigate the failed wholeCPU55 attempt and resource incident while qualifying runtime remains stopped.** Preserve
  original indices **0..4**, each row's canonical base-plus-index seeds, served **0**, fixed model/optimizer/
  resets/evaluation/bars and all other row allocations, including California100.
  Sourcef138606/approved production **5d33151e…**, native engineering gates,
  Apple8149, helper/caller compilation and public110 export are actual passes.
  Actual two-object public110/three-variant generated PPO metadata deltas,
  **108** unchanged objects/all110 report digests and all11 C2 policy FILE pins
  are independently reviewed. Two distinct reviewers assess all four scopes;
  final assembly/materialization/capture/retention return `0`, selecting **60 files /
  8,189,443 bytes**, profiles **15 / 6 / 15 / 16**. Sourcef138 native backup
  **2,237 = 2,223 + saved14** is accepted. Canonical V2 Docker build returns `0`
  (**2,578.934067375 s**), including check-code/frontend; Compose plugin verification
  and actual image inspect pass, selecting **773e5c10…**. Bounded image FILE proof `0`
  is independently accepted; stopped staging/old-Linux retention and V4 history pass
  with original504b/27370 preserved. All **7** supported Linux preparation operations
  return `0`: all **10** ELF test executables **built**, two whole Root/image CLI
  checks pass, actual Root CLI is **234,007,416 / fd86f0ea…**.
  **No test was executed by this preparation.**
  Current Linux helper/caller compilation and public110/selected60 whole-native parity
  return `0`, independently accepted **87af25f2…**. Finite PRE_RECOVERY Scope/
  34,906-row first-frame mapping is accepted **c6418248…**; first capture/reference check return `0`.
  CPU negatives **2,706 / 2,706** and backends **43 / 43** return `0`;
  reviewed two-record adoption now returns `0`, preserving other three/all prior-five
  literals. Accepted current Scope capture/reference check and all34,908 expected full-row
  assertions within34,944 rows pass. Recovery FILE finalization/seven-file allocation/
  read-only transport parity return `0`; before-frame passes (**139.199399291 s /
  de0bc586…**) and independent packet/allocation review **217c1539…** is accepted.
  Genuine recovery is accepted **21d6c392…**: UP/restored/original readback/after-frame
  return `0`; all **12 / 629,581,277 bytes**, original fixtures and **8 Ready** pass.
  Raw comparison `1` stays literal for only the supported owned image alias **931a→773e**;
  post-recovery guard returns `0` over the same **34,944** rows without rebaseline.
  The unfiltered daemon target passes **64 / 64** (**7,704.399605708 s**, Tasty body
  **7,692.72 s**); all nine original roles/all four after-operations return `0`.
  Safe-reader70 proof-integrity checks/corrected v3 inspection/same-Scope replay pass;
  comparison records19 protected checks/owned preservation true. Keep broad raw external
  `false`/failed marker literal. Independent semantic/owned-preservation reviews and
  one-path daemon adoption are accepted; only current daemon **951526ba…** changes,
  with other four/all prior-five literals exact, including Failed full-unit. Actual
  `POST_DAEMON_ADOPTION` capture/check return `0` over **36,192** rows, mapping all
  **34,944** predecessors exactly and verifying the new daemon. The fresh post-adoption
  observer/monotonic extension capture/check return `0`; peer **d647…** accepts current
  Scope **20c7…** / checker **72a7…** / baseline **253c…**, **36,500** rows. Criterion423
  old/71 authenticated append rows are physically accepted. CPU55 six-copy DATA allocation,
  independent binding review (**47** keys / **1,364** pins / **676** roots) and strict
  **1,438-FILE** preflight pass. All336 original roots/13,040 recorded history rows are
  closed; retain v7 raw `1` and two-fixture addendum `0`. FILE preparation `0` and the
  distinct history/packet reviews are accepted. All four before-operations return `0`;
  the one wholeCPU55 exits **1 / 57,832.582448375 s**, finishing **2026-10-30 09:24:33 UTC**.
  All **60 / 60** assertions share the **cifar10-vit** workflow timeout; sequential
  execution stops at supervised row **9 / 11**, before PPO300. Preserve both full
  streams and the original failed receipt; no retry/splicing or PPO quality claim.
  All four closing labels/receipts are absent. Keep qualifying runtime and the original
  closing operations stopped; bounded infrastructure diagnostics use only the explicitly
  managed VM and job envelopes. Their original order and preservation obligations
  remain unverified.
  Colima is stopped and its automatic startup job is disabled/unloaded. The later
  host panic's initiating cause remains unresolved; retain the measured resource and
  diagnostic limits in the local analysis (`../.build/phase278-resource-incident-20261030-a/analysis.json`).
  The named `jitml` profile is created/verified and stopped (**4 CPUs / 16 GiB**);
  the diagnostic job override enforces **2 CPUs / 6 GiB / zero swap** with the cluster
  stopped. The full-stack candidate uses a separate **4 GiB** client limit. Sourcef138
  matches its **606** inputs at the retained cutoff; the resource fix changes current
  source and requires new validation. Preserve its accepted image/binaries/caches/engineering gates,
  native backup, datasets and criterion DATA. Do not rebuild/regenerate for VM setup.
  The later host guard is CPU-budget-cancelled/inconclusive; complete current-state
  continuity incrementally without rebaselining or replacing missing original closings.
  Selected-FILE verification passes **1,971 / 1,971**; the later full host check
  passes baseline **36,500** and native **2,223 + saved14** membership/FILE continuity,
  **34,620 unique files / 26.763 GB**. Runtime/PV reconciliation and the original
  missing closing window remain open. Retain the first cloned-daemon failure and
  distinguish actual container State/PID/task proofs from stale Docker info counters.
  Reuse the verified cached images and completed C restore; keep the same fresh CIDs.
  Retain the retired default VM's offline data disk and private recovery copy
  until complete state migration is verified.
  Fit the explicit node/pod/client budgets within the named **4-CPU / 16-GiB** VM;
  the old two-node **12-GiB per node** configuration must not be started unchanged.
  Retain the completed 16-update diagnostic and
  driver analysis (`../.build/phase278-cold-recovery-20261031-a/fresh-restore/bounded-driver-next-analysis.json`).
  The later admission decision (`../.build/phase278-stateful-pv-fix-20261101-a/full55-current-j-next-admission-path-a.json`)
  selects one genuinely fresh complete55 attempt after current engineering,
  original-DATA, preservation and operational prerequisites; do not repeat
  standalone training diagnostics solely to investigate memory. The current
  unfiltered daemon75 and all nine roles pass, followed by explicit retirement,
  cached-artifact certification and guest-certified daemon adoption. Complete
  retained-node warmup and fresh final binding before that attempt. The complete55 caller remains **1 CPU / 4 GiB /
  no swap**, with **3-GiB per-process GHC heap**, compaction and one numerical thread.
  Physical containment does not prove the coupled complete workflow will finish
  within those limits. Actual complete55 fit and qualification remain unobserved;
  retain host CPU/memory/swap reserves and the exact original row deadlines,
  work, recipes, five outcomes, seeds, bars and served index0.
  Current acquisition is fresh-only; it cannot adopt the partial eight-row prefix as a
  complete journal. Complete a fresh bounded aggregate after diagnosis/fix or implement
  a reviewed durable resumable issuer without invented provenance. Source inspection
  confirms the present integration issuer refuses an existing workspace, traverses all
  projections in memory, and writes its authenticated journal only after the complete
  traversal (`test/integration/Main.hs`, `acquireProductScenarioIntegrationAggregate`).
  Thus the interrupted partial work is not a resumable authenticated journal. A durable
  issuer would require a separately validated provenance and recovery design and would
  change the SourceStamp; do not treat saved artifacts alone as completed rows. The
  CPU guard also correctly refused a second stop when numerical work was already
  paused: weakening the 30-percent host reserve is not an acceptable retry fix.
  A subsequent bounded, metadata-only cache inventory (result (`../.build/phase278-bca-postinterrupt-cache-a/result.json`))
  verified all four protected volume records and all **115** original cache-user
  records unchanged and inactive. Four additional users of the current-source cache
  are the interrupted run’s preflight, before-frame and CPU caller plus the recovery
  frame helper; their exact identities are retained. No nodes or training started,
  and the explicitly started named VM was stopped. This is cache continuity evidence,
  not a new qualification or authorization to ignore later changes. A separate
  attempt to capture a new 119-user baseline did not complete its startup checks
  (result (`../.build/phase278-bca-successor-cache-a/result.json`)); it started no
  nodes or training and stopped the VM. It supplies no successor baseline. A
  subsequent separately bounded capture (result (`../.build/phase278-bca-successor-cache-b/result.json`),
  baseline (`../.build/phase278-bca-successor-cache-b/cache-baseline.json`))
  succeeded with all **119** expected users inactive and the same four volume
  records; no nodes or training started and the VM was stopped. This is a
  point-in-time baseline, not a substitute for live checks at launch. A separate
  successor preparation (result (`../.build/phase278-bca-full55-c/binding-preparation-a/result.json`))
  now passes static binding against that baseline, after retaining and correcting
  an initial missing baseline-schema flag. Local controls pass for containment
  (48), handoff (37), automatic observer (11), namespace construction (32),
  output interpretation and stream capture. No live binding, guardian admission,
  training or qualification is claimed; the unchanged reserve and fresh readiness
  checks still apply before any real attempt. A fresh local preservation frame
  (result (`../.build/phase278-bca-full55-c/prelaunch-local-before.json`))
  passes and matches the post-interruption frame for approved hashes, canonical
  records, criterion identities, native metadata and all checked private trees;
  it reads no private bodies. The successor subsequently passed retained-cluster
  readiness, live binding, preowner preservation, the guardian probe and final
  launch admission. Its guardian then observed **21.32%** host CPU idle during
  environment preflight, below the unchanged **30%** running reserve, and retired
  the VM successfully (supervisor (`../.build/phase278-bca-full55-c/runtime/result.json`),
  guardian (`../.build/phase278-bca-full55-c/runtime/guardian-result.json`)).
  Only the environment-preflight container had been permitted; the CPU55 numerical
  acquisition did not start. A post-retirement local frame matches the preowner
  frame for approved hashes, canonical records, criterion identities, native
  metadata and private trees; no private bodies were read. This is an interrupted
  preflight, not qualification or phase closure. In that rejected interval the
  matched-process diagnostic attributed about **1.25 CPU cores** to the VM process,
  while the host snapshot also saw short-lived GHC/Cabal processes. The process
  interval had **336 unavailable endpoints** and cannot account for the entire
  host-wide idle drop or establish those processes’ ownership; do not attribute
  the whole dip to either source. Available memory was **84%**, with zero swap.
  A subsequent bounded cache inventory (result (`../.build/phase278-bca-successor-cache-c/result.json`),
  baseline (`../.build/phase278-bca-successor-cache-c/cache-baseline.json`))
  found the prior **119** cache-user records unchanged and the single new
  preflight user inactive, for **120** total. No cluster nodes or training
  started during this check; the explicitly started VM was stopped. A further
  isolated successor is prepared against those **120** users. Its local controls
  pass and its final admission additionally requires **30 consecutive** host
  observations at or above **70%** idle, with the existing **30%** running
  reserve unchanged; lower non-failing observations reset the streak. This
  strengthens launch admission only and does not guarantee a later interruption
  cannot occur. The first stopped-host admission for that successor failed its
  existing **70%** initial-idle assertion; no VM, live binding or qualification
  started. A later stopped-host admission passed, but the independent startup
  monitor observed **26.15%** idle during VM startup and successfully stopped
  the VM (result (`../.build/phase278-bca-full55-d/startup-guard-result.json`)).
  Cluster startup and training did not begin. The post-stop local frame matches
  the prelaunch frame for approved hashes, records, criterion identities, native
  metadata and private trees. A later 30-sample host-only observation with the
  VM stopped had one sample below 70% idle (minimum **46.65%**), 84% available
  memory and no swap. This is an observation, not launch admission. Fresh pins
  and live admission remain required. A fresh successor passed readiness, live
  binding and the **30 consecutive** high-headroom observations, but a later
  preowner frame observed **15.45%** CPU idle and the independent startup guard
  saw **18.11%**, stopped the VM successfully, and admitted no qualification
  (guard (`../.build/phase278-bca-full55-e/startup-guard-result.json`),
  preowner (`../.build/phase278-bca-full55-e/preowner-baseline-result.json`)).
  Post-stop local approved hashes and checked metadata match the prelaunch frame.
  This demonstrates that even the longer admission window cannot guarantee
  sustained reserve; no scientific run was started.
  Any src/test fix changes
  SourceStamp and needs the corresponding refreshed gates/qualification; retain earlier
  records truthfully. Native Metal later needs its own host resource supervision.
  Container docs QA remains deferred; no scientific rerun is authorized by VM setup.
  Retain Root's truncated-SHA auxiliary `1`, full fd86 CLI, original v2 APFS nonpass,
  Nativef138 nonshared2223/saved14 restoration target and Linux shared state. Recovery/
  DATA preparation is no new normal, fault, scientific or qualification pass. Retain
  V1's Phase-State-token failure, local preflight/store-probe nonpasses, Source8af's
  authentic scientific failure and all prior attempts/CFA85/86/warning/NotRun/failed
  full-unit evidence. Approved criterion DATA and its frozen prose cutoff stay literal.
  State is **FAILED_CPU55_RUNTIME_STOPPED**; no complete-matrix qualification/admission
  or phase closure. Fixed bars/seeds/served0, adaptivity and no success guarantee remain.
- **Complete current-source CPU qualification.** The Source8af 100-epoch failure
  is distinct from the retained Source9b90 10-epoch California failure. No complete
  new CPU candidate or qualification exists, and no automatic retry/search follows.
  The owned complete CPU55 ProductRow subtree, all prescribed five-run
  outcomes/work/initial/final artifacts and exact index-0 serving remain unmet;
  retain every attempt/key-erasure result. Unchanged bars, strict own-initial gain,
  same-original joint-success membership and the full-five statistic remain binding.
  No row reuse/splicing, adaptive protocol change, score retry or Phase285 gate added.
- **Admit complete CPU evidence only when it qualifies.** Exact portable closure,
  serving replay/Store and an authenticated complete journal precede the compiled
  current caller's typed production plan/materialize/readmission with selector last.
  Compiler success is not execution or admission. Resolve no guard by hand.
- **Establish fresh Apple context only after CPU qualification/admission.**
  Actual qualifying CPU admission and independently verified native restoration
  precede genuine Apple context and verification/upload of all twelve dataset
  objects before Apple55. A CPU publication, historical context or backend-only
  pass cannot substitute. No new Mac scientific work follows this failed CPU trial.
- **Acquire and admit the complete Apple55.** Execute the same frozen approved
  recipe and original allocations/bars in the real Metal lane. Verify all
  five-run/physical/index-0/Store/qualification/journal joins and complete typed
  lane admission. Preserve every failure; no inferred CUDA or aggregate pass.
- **Resolve actual evidence and final quality.** Through production FILE loaders
  confirm Apple execution, both supervised/native criterion contexts and live
  GenericRL daemon context against original admitted source epochs. Deliberately
  curate exact selected portable qualification/registration/gate closure while
  preserving failed full-unit data. Align governed/generated docs; run docs
  status/check and container check-code plus three named phasing unit guards
  and zero backward/dual-accelerator/missing-gate/aggregation scan arrays. Final
  current-worktree QA uses an independently verified derived image or a separate
  serialized Linux transition, never unreviewed CPU Cabal after Mac restoration.
- **Close only this owner.** Mark Phase278 Done only when every retained owned
  obligation has actual accepted evidence. Then hand NVIDIA to the human.
  Phase279 owns CUDA; Phase280 owns full CPU unit/integration and three-lane
  aggregate; Phase285 owns standalone convergence grading. None is an upstream
  blocker or work to execute here before Phase278 closes.

## Historical Documentation Requirements

**Engineering docs to create/update:**

- `documents/engineering/checkpoint_format.md` — nested completion-plan binding
  and compatibility with the single checkpoint envelope.
- `documents/engineering/product_completion_contract.md` — exact generic RL
  cohort grading and independent canonical namespace checks.
- `documents/engineering/training_metrics_and_splits.md` — shared metric policy
  ownership and the boundary between published targets and project policy.
- `documents/engineering/jit_codegen_architecture.md` — configured cache roots
  for runtime source, compiler inputs, artifacts, staging, and toolchain sidecars.
- The other governed documents listed under `Docs to update` retain their
  external-bar, determinism, and code-quality contracts; reconcile any changed
  claims before closure.

**Product docs to create/update:**

- None.

**Cross-references to add:**

- None.

## Documentation Requirements

**Engineering docs to create/update:**

- [Validation execution](../documents/engineering/validation_execution.md),
  [execution resources](../documents/engineering/execution_resources.md),
  [run contract](../documents/engineering/run_contract.md), and
  [testing policy](../documents/engineering/unit_testing_policy.md).

**Product docs to create/update:**

- [Plan](README.md#validation-foundation-refactor), [overview](00-overview.md),
  [component inventory](system-components.md), and the corresponding lane
  report/portable evidence after actual qualification.

**Cross-references to add:**

- The current typed catalogue and [legacy removal ledger](legacy-tracking-for-deletion.md)
  name every changed owner and deprecated active path; original evidence is retained.
