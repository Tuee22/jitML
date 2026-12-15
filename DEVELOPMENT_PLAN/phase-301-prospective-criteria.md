# Phase 301: Prospective criteria

**Status**: Authoritative source
**Supersedes**: Current execution ownership for the mapped obligations; historical evidence remains scoped to its original source.
**Referenced by**: [ordered execution plan](ordered-execution-plan.md), [transfer register](ordered-plan-transfers.md), [README](README.md)
**Generated sections**: none

> **Purpose**: Engineering implementation for prospective criteria in the current numerical sequence.

## Phase State

**Current execution: Blocked.** The existing scientific criteria and seeds stay fixed. Record the operational policy version separately in candidate inputs.
Numerical revalidation follows [Phase 295](phase-295-host-resource-admission.md).

**Retained validation on the previous policy**: On `2d24fcd3…`, All owned selections passed and their exact source-bound records are retained. The actual inventory contains 7,500 cases across ten stanzas. Fresh typed status derives this phase Done and the frontier at 302.1. Full quality passed on this unchanged executable source. Final documentation passed; this phase is closed on this source. Earlier evidence retains its original source scope.

**Retained validation**: On `01056c9e…`, All owned selections passed and their exact source-bound records are retained. The actual inventory contains 7,463 cases across ten stanzas. Fresh typed status derives this phase Done and the frontier at 305.1. Full quality passed on this unchanged executable source. Final documentation passed; this phase is closed on this source. Earlier evidence retains its original source scope.

**Retained `be5d2eac…` validation**: On `be5d2eac…`, All three prospective-criteria selections passed with their exact source-bound records. The actual inventory contains 7,433 cases across ten stanzas. The typed report derives this phase Done and the frontier at 305.1. Full quality passed on this unchanged source. Final documentation validation passed; this phase is closed on this source. Earlier evidence retains its original source scope.

**Historical validation**: On `bac99960…`, seven criterion-policy controls, 99 ProductTruth scanner controls, seven canonical-table controls, two production-reader controls and four review-method controls passed in sprint order. The actual inventory contains 7,418 cases across ten stanzas. Literal generated files remain in the validation home with exact source/selection bindings. The typed report derives this phase Done; the next frontier is 302.1. The full quality gate passed on this unchanged source. Final phase documentation alignment passed. Earlier results retain their exact original scope.

**Current-source controls.** On `bac99960…`, seven criterion-policy controls,
the complete 99-case ProductTruth bar scanner, seven canonical-table controls,
two production-reader controls and four review-method controls passed in sprint
order. Six literal source-bound and executable-bound phase records are retained.
Typed status and final documentation alignment remain pending. These selected
controls validate policy and review machinery; exact final-source review and
scientific qualification retain their later owners.

### Current source repair

Review found that the five-run procedure used only a below-threshold comparison,
which accepted `NaN` and positive infinity. The procedure now refuses non-finite
thresholds and any non-finite seed value before grading. The existing provenance
control checks all five seed positions with `NaN` and both infinities, plus exact
finite-threshold equality. Registered case identities, seeds and acceptance bars
are unchanged. Frozen source `66e6032c…` passed the warning-clean build,
formatting, lint and full container quality gate, followed by the refreshed
290–300 owned prefix. The three supported-CLI selections passed in sprint
order: seven criterion-policy, two production-reader and four review-method
controls. Their six fresh source-bound and executable-bound records are
retained, and typed status derives all three sprints Done. Final documentation
alignment precedes Phase 302. The completed `bbff9692…` prefix through Phase
300 retains its original source scope.

**Historical validation, not current-source closure.** `JitML.Product.Prospective`
admits a criterion only with an independent origin and rationale, fixed before the
qualifying observations it grades, never derived from the metric it grades, and never
fitted to a failed value; a historical floor is not an origin. A revision is a new epoch
with its own rationale, and the observations retained from before keep their epoch and
outcome. Development and held-out data stay disjoint, and already-inspected or
repeatedly observed data is never labelled unseen. Canonical tables keep their registered
origin and digest, and compact acceptance is an independent five-run procedure over five
distinct seeds. Reviews are keyed to the exact subject, source, evaluator and recipe;
missing, foreign, stale, re-keyed, changed-evaluator, changed-recipe, non-independent and
diagnostic reviews are each refused, and earlier failed or incomplete observations must
survive later status. Required criterion inputs are read through the production file
reader (missing, wrong-digest, malformed and unknown-origin files refused). Thirteen
controls ran five consecutive times without a failure before the scoped selections
(`/Phase 301.1/`, `/Phase 301.2/`, `/Phase 301.3/`) recorded their evidence on the current
source after a fresh inventory capture. This supplies the acceptance policy only: no
qualifying observation is graded here and later phases own those runs.

**Validation hardware**: linux-cpu.
**Change boundary**: Engineering implementation.
**Inherited obligations**: [278.1](phase-278-external-bars-no-self-referential-gate-lint-and-exact-served.md), [278.2](phase-278-external-bars-no-self-referential-gate-lint-and-exact-served.md).

The [execution contract](ordered-execution-plan.md#validation-contract) and
[transfer register](ordered-plan-transfers.md) define this phase's complete scope.
It closes before Phase 302 begins. Historical source receipts do not close it.

## Documentation Requirements

These requirements define the phase's documentation acceptance. Current
validation and evidence are recorded in Phase State above.

**Engineering docs to create/update:**

- [training_metrics_and_splits.md](../documents/engineering/training_metrics_and_splits.md) — document independent prospective review, calibration separation and criterion identity.
- [training_workloads.md](../documents/engineering/training_workloads.md) — align exact row recipes and accepted criterion inputs.
- [run_contract.md](../documents/engineering/run_contract.md) — bind criterion registration and portable evidence provenance.

**Product docs to create/update:**

- None.

**Cross-references to add:**

- Reconcile this phase in the [ordered execution index](ordered-execution-plan.md) and [obligation transfer register](ordered-plan-transfers.md).
- Add or verify the relevant current-owner link from [training_metrics_and_splits.md](../documents/engineering/training_metrics_and_splits.md); retain historical source/evidence links with their original scope.

## Sprint sizing

Every sprint targets **2–4 engineer-days**, with compute time recorded separately.
A sprint has one reviewable boundary and its own passing positive and negative
controls. If discovery makes it more than twice the peer median, split its
remaining scope prospectively before execution; never lower scientific budgets,
seed counts, assertions or acceptance bars to meet an effort estimate.


## Sprint 301.1: Independent provenance and prospective policy

**Status**: Blocked
**Implementation**: `src/JitML/Product/Prospective.hs` and `test/unit/ProspectiveControls.hs`, including the production criterion-file reader and independent review-method controls.
**Docs to update**: `phase-301-prospective-criteria.md`, `ordered-execution-plan.md`, `ordered-plan-transfers.md`, and the governed owners listed in this phase's Documentation Requirements.
**Blocked by**: Sprint `300.2`.
**Effort**: 2–4 engineer-days; one bounded acceptance unit.
**Validation hardware**: linux-cpu.

### Objective

Implement and verify independent provenance and prospective policy, preserving all earlier completed contracts.

### Deliverables

- Define external anchors, project calibration, development/held-out evidence separation and independent review roles before qualifying observations.
- Preserve the product-path prohibition on thresholds derived from the values
  they grade, with independent self-derived negatives and prospective positives.
- Boundary: Prospective acceptance provenance.
- Implement this package and its independently enumerated selectable controls, including a real positive path and rejection of missing, malformed or misleading inputs.
- Update the maintained source, generated references and documentation together. Use independent fixture credentials and bounded runtime probes where applicable; preserve all original cases in the gate inventory.

### Validation

**Required result:** Diagnostic copied/re-keyed reviews and threshold fitting to failed runs cannot issue authority.

1. Run the owned selectable hermetic controls and bounded real runtime observations on the declared hardware, after publishing their exact inventory and selectors in the existing command machinery.
2. Verify a positive implementation path and independent negative controls for this work package; a fixture cannot satisfy a real-hardware or scientific assertion.
3. Pass phase-scoped documentation, generated-source, lint/build and gate-inventory checks. Planned future owners may remain unimplemented; none of their real lane records or complete aggregate suites is a prerequisite here.

The scoped gate must be implemented in Phase 290 before it is invoked. Existing
`jitml test <stanza> --<substrate> --test-options=...` selectors remain the test
boundary; this plan does not invent an already-supported CLI flag. A scoped pass
never becomes a full-stanza pass. Every deferred assertion has an explicit later
owner in the transfer register, rather than a skip, allowlist or deleted case.

### Remaining Work

Reissue provenance and prospective-policy controls on the candidate with declared operational policy and unchanged scientific criteria.

## Sprint 301.2: Portable criterion-data/runtime layout

**Status**: Blocked
**Implementation**: `src/JitML/Product/Prospective.hs` and `test/unit/ProspectiveControls.hs`, including the production criterion-file reader and independent review-method controls.
**Docs to update**: `phase-301-prospective-criteria.md`, `ordered-execution-plan.md`, `ordered-plan-transfers.md`, and the governed owners listed in this phase's Documentation Requirements.
**Blocked by**: Sprint `301.1`.
**Effort**: 2–4 engineer-days; one bounded acceptance unit.
**Validation hardware**: linux-cpu.

### Objective

Implement and verify portable criterion-data/runtime layout, preserving all earlier completed contracts.

### Deliverables

- Use the portable data/reader layout already migrated in 292, bind exact data/policy identities and preserve schema/source mismatch refusals.
- Boundary: Runtime criterion-reader integrity.
- Implement this package and its independently enumerated selectable controls, including a real positive path and rejection of missing, malformed or misleading inputs.
- Update the maintained source, generated references and documentation together. Use independent fixture credentials and bounded runtime probes where applicable; preserve all original cases in the gate inventory.

### Validation

**Required result:** Tampered/foreign/missing criterion bytes fail through production readers; no new physical path repair is deferred here from 292.

1. Run the owned selectable hermetic controls and bounded real runtime observations on the declared hardware, after publishing their exact inventory and selectors in the existing command machinery.
2. Verify a positive implementation path and independent negative controls for this work package; a fixture cannot satisfy a real-hardware or scientific assertion.
3. Pass phase-scoped documentation, generated-source, lint/build and gate-inventory checks. Planned future owners may remain unimplemented; none of their real lane records or complete aggregate suites is a prerequisite here.

The scoped gate must be implemented in Phase 290 before it is invoked. Existing
`jitml test <stanza> --<substrate> --test-options=...` selectors remain the test
boundary; this plan does not invent an already-supported CLI flag. A scoped pass
never becomes a full-stanza pass. Every deferred assertion has an explicit later
owner in the transfer register, rather than a skip, allowlist or deleted case.

### Remaining Work

Verify the existing portable criterion-data layout and runtime readers on the candidate.

## Sprint 301.3: Review method and tamper/source mismatch negatives

**Status**: Blocked
**Implementation**: `src/JitML/Product/Prospective.hs` and `test/unit/ProspectiveControls.hs`, including the production criterion-file reader and independent review-method controls.
**Docs to update**: `phase-301-prospective-criteria.md`, `ordered-execution-plan.md`, `ordered-plan-transfers.md`, and the governed owners listed in this phase's Documentation Requirements.
**Blocked by**: Sprint `301.2`.
**Effort**: 2–4 engineer-days; one bounded acceptance unit.
**Validation hardware**: linux-cpu.

### Objective

Implement and verify review method and tamper/source mismatch negatives, preserving all earlier completed contracts.

### Deliverables

- Specify frozen-candidate review inputs, recipe-change policy and complete tamper/source/provenance negative inventory.
- Boundary: Independent review method.
- Implement this package and its independently enumerated selectable controls, including a real positive path and rejection of missing, malformed or misleading inputs.
- Update the maintained source, generated references and documentation together. Use independent fixture credentials and bounded runtime probes where applicable; preserve all original cases in the gate inventory.

### Validation

**Required result:** Review method can be qualified on independent fixtures now; exact final source review belongs to 320, not a future prerequisite of 301.

1. Run the owned selectable hermetic controls and bounded real runtime observations on the declared hardware, after publishing their exact inventory and selectors in the existing command machinery.
2. Verify a positive implementation path and independent negative controls for this work package; a fixture cannot satisfy a real-hardware or scientific assertion.
3. Pass phase-scoped documentation, generated-source, lint/build and gate-inventory checks. Planned future owners may remain unimplemented; none of their real lane records or complete aggregate suites is a prerequisite here.

The scoped gate must be implemented in Phase 290 before it is invoked. Existing
`jitml test <stanza> --<substrate> --test-options=...` selectors remain the test
boundary; this plan does not invent an already-supported CLI flag. A scoped pass
never becomes a full-stanza pass. Every deferred assertion has an explicit later
owner in the transfer register, rather than a skip, allowlist or deleted case.

### Remaining Work

Reissue the existing review, tamper and source-mismatch controls on the candidate.

## Required inherited detail

292.2 owns the earlier mechanical criterion-path/data/reader/Docker migration and complete path guard. This phase owns prospective criterion policy, review provenance and method; 320 binds the final reviewed candidate source. Human-only Git staging remains enforced. Prospective independent criteria and development/calibration studies must precede qualifying observations; diagnostic re-keying cannot issue authority.
