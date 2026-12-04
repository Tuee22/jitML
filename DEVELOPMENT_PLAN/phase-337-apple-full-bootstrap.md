# Phase 337: Apple complete bootstrap validation

**Status**: Authoritative source
**Supersedes**: No historical result; the complete bootstrap assertion is transferred from [273.2](phase-273-contract-driven-apple-lane-revalidation.md).
**Referenced by**: [ordered execution plan](ordered-execution-plan.md), [transfer register](ordered-plan-transfers.md), [README](README.md)
**Generated sections**: none

> **Purpose**: Retain the actual unfiltered apple-silicon bootstrap test after its real aggregate inputs exist.

## Phase State

**Blocked; validation is open.** No hardware execution is implied by this assignment.

**Validation hardware**: macOS Apple Silicon host + linux-cpu.
**Change boundary**: Frozen-candidate acceptance.

## Documentation Requirements

Record the exact invocation, source and executable identity, actual input and
terminal evidence in this phase and reconcile the ordered index. Review the
[execution contract](../documents/engineering/validation_execution.md) and
[resource contract](../documents/engineering/execution_resources.md) without
changing frozen source, schemas, numerical work or criteria. A defect reopens
its earliest implementation owner and invalidates affected downstream evidence.

## Sprint 337.1: Complete unfiltered apple-silicon bootstrap test

**Status**: Blocked
**Implementation**: Execute the existing `bootstrap/apple-silicon.sh` and `jitml test` paths against the frozen candidate; do not edit executable source.
**Docs to update**: `phase-337-apple-full-bootstrap.md`, `ordered-execution-plan.md`, `ordered-plan-transfers.md`.
**Blocked by**: Sprint `336.1`.
**Effort**: 2–4 engineer-days; compute duration is separately admitted.
**Validation hardware**: macOS Apple Silicon host + linux-cpu.

### Objective

Run and retain the original complete apple-silicon bootstrap test with all of its
actual prerequisites, without changing the earlier independent lane seal.

### Deliverables

- Admit the actual selected host, runtime, toolchain, frozen source, executable,
  datasets, services, real 55-row scenario inputs and effective resource budget.
- Consume already retained CPU, CUDA and Apple lane records and the real aggregate
  where the full unit and convergence stanzas require them; do not fabricate or
  replace inputs, skip assertions, or train another accelerator as a prerequisite.
- Preserve every stanza result, exact terminal and capture outcome, original-data
  readback and owned cleanup. Missing hardware or any required input refuses.

### Validation

1. After the preceding owners close, run `./bootstrap/apple-silicon.sh test --live` in its admitted real
   apple-silicon environment, without test filters or skipped selected-substrate tests.
2. Retain the complete ten-stanza transcript and source/device/input bindings;
   distinguish a failed, interrupted or not-run stanza from a passing run. The
   live scope must be recorded: an ordinary non-live E2E result is incomplete.
3. Verify preservation and finite cleanup, and explicitly stop any owned VM.
   Linux CPU support checks and retained other-lane records do not replace
   execution on this phase's declared device.

### Remaining Work

Reissue this sprint's owned source-bound controls and records on `66e6032c…` in numerical order. Earlier records retain their exact source scope. Complete the required quality and documentation checks before closure.
