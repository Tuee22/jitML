# CLAUDE.md

**Status**: Governed entry document
**Supersedes**: N/A
**Canonical homes**: [documents/documentation_standards.md](documents/documentation_standards.md), [DEVELOPMENT_PLAN/README.md](DEVELOPMENT_PLAN/README.md), [README.md](README.md)

> **Purpose**: Governed entry rules for Claude/LLM agents working in jitML; summarizes and links the canonical documentation and plan homes.

## Git policy

LLMs (including Claude) are **not allowed** to perform any of the following git operations in this repository:

- `git add`
- `git commit`
- `git push`

These operations are the **exclusive domain of the human user**. The human is the sole authority for staging, committing, and publishing changes to this repository.

### What you may do

- Read files and inspect repository state (`git status`, `git diff`, `git log`, etc.).
- Edit, create, and delete files in the working tree.
- Suggest commit messages or staging strategies for the human to execute.

### What you must not do

- Stage changes (`git add`, `git add -A`, `git add .`, etc.).
- Create commits (`git commit`, `git commit --amend`, etc.).
- Push to any remote (`git push`, `git push --force`, etc.).
- Invoke any wrapper, alias, script, or tool that ultimately performs the above operations.

If the user explicitly asks you to commit or push, decline and remind them of this policy. The user will perform these operations themselves.

## Authoritative entrypoints

- Development plan: [`DEVELOPMENT_PLAN/README.md`](DEVELOPMENT_PLAN/README.md) — single execution-ordered plan and sprint status.
- CLI doctrine: [README.md](README.md) — binding contract for the CLI surface.

## Well-ordered phase execution

Implement and validate open phases in numerical order, and sprints in their
declared order within each phase. An earlier phase's owned validation must be
executable using its own deliverables and completed predecessors; incomplete
future implementations, journals, qualification records or hardware lanes
cannot block it. A later phase extends the completed contracts and preserves
their acceptance criteria; it must not undo them, contradict them or silently
enlarge an earlier closure gate. If a defect disproves an earlier promise,
reopen its actual owner and identify the affected downstream evidence.

Each phase declares Linux CPU validation and at most one additional specific
host/hardware profile, such as macOS with Apple Metal or native Linux with an
NVIDIA GPU. Split work requiring both profiles into separately ordered phases;
aggregation consumes retained evidence without rerunning both accelerators.
Keep implementation scope, dependencies, hardware and validation aligned with
[plan standards M](DEVELOPMENT_PLAN/development_plan_standards.md#m-forward-only-single-accelerator-numerically-ordered-phases).

## Local artifacts

Write build outputs, raw command receipts/logs, checkpoints, downloaded datasets,
and caches under ignored `.build/` or the existing data/cache homes. Never add
them to Git or Docker build contexts. Keep curated review summaries, deliberate
test/criterion data, structured validation records, and registered generated
source in their canonical homes. Do not create new dated raw-receipt trees under
`DEVELOPMENT_PLAN/attestations/`; see the [plan standards](DEVELOPMENT_PLAN/development_plan_standards.md#n-evidence-derived-product-status-and-thin-closure-narrative).

Keep version-controlled paths reasonably short and free of names that are invalid
on common filesystems (the historical limits were 160 characters repo-relative and
100 per component). `bootstrap/check-path-lengths.sh` reports offenders and is
advisory: its findings never block a phase, and no host-filesystem portability
proof is required. Agents are responsible for keeping builds up to date with code
changes and for propagating changes correctly. Evidence whose layout cannot
comply stays local under ignored paths. Owner:
[plan standards P](DEVELOPMENT_PLAN/development_plan_standards.md#p-windows-portable-version-controlled-paths).

## Explicit local VM management

When Linux container work is next needed on macOS, create a dedicated,
project-owned Colima profile named `jitml` as an explicit operator step.
Right-size and verify its actual CPU, RAM and storage budget for the admitted
workload, including Docker, Kind nodes, image builders, compilers and helpers,
while retaining host memory, swap and disk reserves. Do not infer a new profile's
capacity from an old VM's configuration. Creation/provisioning, start and stop
are separate explicit operator steps; never start a VM implicitly from a
test/build command or enable boot/login startup. Keep Colima's embedded
Kubernetes and mount inotify disabled.

Create or verify the matching Docker context `colima-jitml`; inspect its endpoint
and socket to confirm they belong to this `jitml` profile. Colima normally
registers the context on start and removes it on stop, so inspect actual state
instead of retaining a stale context. Keep global/default-context autoactivation
disabled and select `docker --context colima-jitml ...` explicitly. Do not use
the generic `default` VM or context as an automatic fallback.

Use the bounded Compose and process limits in
[AGENTS.md](AGENTS.md#explicit-local-vm-management) only after verifying that
they and any concurrent cluster fit the new profile's actual budget. Run one
heavy workload at a time and stop the owned VM after the authorized work ends.
Retain the retired default VM's offline Docker data and private OS/settings
recovery copy until replacement retention and restoration are verified; creating
a project VM does not authorize deleting recovery data. Apple Metal runs on the
Mac host and has its own native process and memory budget.

## Code-quality execution

Linting and `jitml check-code` are container-only workflows. Lack of host-level
formatters, linters, Haskell style tools, PureScript tools, Node tooling, or
similar code-quality utilities is **never** a blocker and must not trigger host
tool installation. For code-quality work, the only host prerequisite is Docker.

Use the project container instead:

- `docker compose build jitml`
- `docker compose run --rm jitml jitml check-code`
- `docker compose run --rm jitml jitml lint <target>`

## VirtualBox Linux CPU validation

A host may supply the `linux-cpu` lane through a dedicated VirtualBox VM only when
all of the following conditions are satisfied:

- Create a dedicated jitML VirtualBox VM and manage its start and stop explicitly.
  Right-size and verify its effective CPU, RAM and storage budget for the admitted
  workload, including Docker, Kind nodes, compilers and helpers, while retaining
  host memory and disk reserves.
- Install and verify all required Linux dependencies inside the VM, including
  Docker, Compose, Kind and the toolchain needed by the selected workflow. Use the
  project containers for code quality and Linux tests.
- Run `linux-cpu` only. Do not perform NVIDIA/CUDA validation or other NVIDIA work
  in the VM; the `linux-cuda` lane requires its declared native Linux NVIDIA host.
  Apple Metal remains a macOS host lane.
- Share the host repository into the VM (a VirtualBox shared folder or equivalent)
  and expose that same worktree to the project containers. Agents cannot push a
  separate guest checkout back to the host, so a guest-only clone is not the
  working copy for agent changes. Preserve the human-only staging, commit and push
  policy.

Record the host path, guest mount path and container path. A VirtualBox Linux CPU
result is Linux validation; no host-filesystem portability proof is required.
Missing dependencies, insufficient resources or an unsuitable mount fail
readiness. Do not start the VM implicitly from a test/build command or enable
automatic startup. Stop the owned VM after the authorized work finishes.

## Test execution

Each substrate's tests run **for real in their own lane**, against real hardware
and a real toolchain. There are **no skipped substrate tests**: a lane is only
run where its hardware/toolchain is real, and running a lane without its hardware
**fails by design** — it does not vacuously pass. Select a lane with the explicit
substrate flag — `jitml test <stanza|all> --<substrate>`. The orchestrator
restricts the substrate-partitioned stanza (`jitml-backends`) to that lane, runs
the non-backend stanzas in full, binds canonical SL/RL/tuning device cases to the
selected substrate through `JITML_SUBSTRATE`, adds `-fcuda` automatically on
`linux-cuda`, and aborts up front if the substrate's runtime is absent.
`bootstrap/<substrate>.sh test` already passes the right flag, so it is the
supported one-shot path. (The lower-level `--test-options='-p <substrate>'`
tasty passthrough still works.)

- **apple-silicon** runs on the **Mac host**: Metal kernels are JIT-compiled
  in-process by the fixed host Metal bridge (`MTLDevice.makeLibrary(source:)`)
  and execute on the host GPU, so the apple-silicon backend lane plus the
  non-backend stanzas run on the Mac; canonical SL/RL/tuning device cases use
  the Metal device selected by `JITML_SUBSTRATE`:
  `jitml test <stanza> --apple-silicon`.
- **linux-cpu** runs in the `jitml` container, where oneDNN (`libdnnl`,
  `oneapi/dnnl/dnnl.hpp`) is present:
  `docker compose run --rm jitml jitml test <stanza> --linux-cpu`. A host may
  supply this lane through the dedicated VirtualBox setup above.
- **linux-cuda** runs in the `jitml-cuda` GPU container (the `jitml-cuda` service
  attaches the GPU via the NVIDIA Container Runtime); the `--linux-cuda` flag
  builds with `-fcuda` so the real cuBLAS/cuDNN bindings link and the CUDA
  toolkit, cuDNN, and attached GPU are all exercised:
  `docker compose run --rm jitml-cuda jitml test <stanza> --linux-cuda`.

The 18 `jitml-integration` `-p Live` tests additionally need a running cluster
(`jitml bootstrap --<substrate>`); without it they fail fast naming the missing
`cluster-publication.json`. As with code-quality, the only host prerequisite for
tests is Docker (Apple Silicon is the exception: its Metal lane runs on the Mac
host, which must expose a Metal-capable GPU to jitML's execution context; the
core JIT path needs no Tart VM, full Xcode, `swiftc`, the offline `metal`
compiler, or login-keychain state).

## Apple Silicon Metal builds

All Apple Silicon Metal execution runs through a **fixed host Metal bridge** —
there is no Tart VM, SwiftPM build, or full Xcode on the core path. On a JIT
cache miss the Haskell `jitml` binary renders the Metal Shading Language plus
launch metadata into a content-addressed `<hash>.metal.json` source artifact,
and the fixed bridge (`src/JitML/Engines/MetalBridge.hs`) calls
`MTLDevice.makeLibrary(source:options:)` (the OS Metal runtime compiler) with
fast-math disabled, compiling the shader in-process and dispatching on the
host's Metal GPU.

The core training/inference cache-miss path does **not** start Tart, require an
unlocked login keychain, invoke SwiftPM, require the offline `metal` compiler,
or install full Xcode on the host. The only host prerequisite is a
Metal-capable GPU visible to jitML's execution context. Optional generated
Swift modules, if ever enabled, are a separate capability gated by explicit
`swiftc` + macOS SDK probes and are not the cache-miss path. Full detail:
[documents/engineering/jit_codegen_architecture.md](documents/engineering/jit_codegen_architecture.md#apple-silicon-fixed-bridge-metal-jit)
and
[documents/engineering/apple_silicon_metal_headless_builds.md](documents/engineering/apple_silicon_metal_headless_builds.md).
