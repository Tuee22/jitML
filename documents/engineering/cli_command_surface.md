# CLI Command Surface

**Status**: Supporting reference
**Supersedes**: N/A
**Referenced by**: README.md, ../documentation_standards.md, [legacy-to-new phase map](../../DEVELOPMENT_PLAN/README.md#legacy-to-new-phase-map), [Phase 5](../../DEVELOPMENT_PLAN/phase-5-commandspec-registry-and-generated-parser.md), [Phase 20](../../DEVELOPMENT_PLAN/phase-20-typed-numeric-cli-parsing-and-generated-only-command-referen.md), ../../DEVELOPMENT_PLAN/phase-262-contract-driven-live-execution-browser-and-playwright.md
**Generated sections**: cli-commands.help-blocks

> **Purpose**: Reference mirror of the README-owned CLI command matrix for the
> one supported executable, `jitml`; defers to the doctrine for parser,
> generated artifact, introspection, output, and standard-flag patterns.

## Doctrine Deferrals

This doc defers to [../../README.md](../../README.md) for:

- **Command Topology** — commands as ordinary Haskell ADTs.
- **CommandSpec** — record fields (`name`, `summary`, `description`,
  `children`, `options`, `examples`, `longName`, `shortName`, `metavar`,
  `required`); the parser is a renderer of the spec, not the source of truth.
- **Progressive Introspection** — `jitml commands [--tree|--json]`,
  `jitml help <subcommand>`.
- **Standard Flag Families** — Plan/Apply (`--dry-run`, `--plan-file`),
  Daemon (`--config`, `--no-daemon`), Output (`--format`, `--color`,
  `--no-color`), Dhall Overrides (Sprint 1.12; on `train` / `rl train`:
  `--substrate`, `--seed`; on `tune`: `--sampler`, `--scheduler`,
  `--pruner`, `--trials`, `--parallelism`) — overrides substitute on the
  named axis only and never replace the surrounding Dhall record, per
  [../../README.md → Why this exists](../../README.md#why-this-exists)
  pillar 2 and
  [../../README.md → Hyperparameter tuning, first-class](../../README.md#hyperparameter-tuning-first-class).
  Substrate-name values reject bare `cpu` / `cuda` aliases
  (canonical identifiers `apple-silicon` / `linux-cpu` / `linux-cuda`
  only). Implementation: `JitML.Experiment.Overrides.applyOverrides`.
- **Output Rules** — stdout primary, stderr diagnostics; default `table` on
  TTY else `plain`.
- **Generated Artifacts** — paired `jitml docs check` /
  `jitml docs generate`; `GeneratedSectionRule` registry;
  `trackingGeneratedPaths`.

This doc does not duplicate the doctrine's prose. The authoritative command
snapshot lives in [../../README.md → CLI command topology, typed](../../README.md#cli-command-topology-typed);
the tree below is the engineering reference mirror.

## Current Implementation Status

Sprint `1.1` has landed the Cabal package, the `jitml` shim, and the
`src/JitML/App.hs` composition root. Sprint `11.10` folded the old demo shim into
the `jitml service` Webapp role. Sprint `1.2` has landed the
`CommandSpec` registry, generated parser, command tree, `commands --json`, and
focused `help <subcommand>` surfaces. Sprint `1.3` has landed the generated CLI
reference, help blocks, manpage, shell completions, and paired docs
check/generate reconciler. Sprint `1.4` has landed the lint surface and the
container-exclusive Haskell style/code-quality gate: runtime lint and
`check-code` execute only inside `jitml:local`. Sprints
`1.5` through `1.9` have landed Plan/Apply flags, typed subprocess boundary,
prerequisite registry, `Env` runner, global output flags, and structured error
rendering. Sprint `2.1`
has added `jitml bootstrap`, `jitml doctor`, `internal materialize-substrate`,
generated CLI docs for the expanded command surface, and the stage-0 script
handoff into `jitml bootstrap --<substrate>`. Sprint `2.2` has landed typed
toolchain/container/cluster prerequisite nodes, `jitml doctor --remediate`,
Homebrew remediation apply with postcondition validation. The current Apple
cache-miss prerequisite root uses the host Metal runtime and fixed bridge;
`swiftc` and macOS SDK probes apply only to optional generated Swift modules.
The former `container.tart` node was removed by Phase 2 Sprint `2.10`. The
`bootstrap` parser leaf validates substrate selection. Later sprints have
landed the cluster apply, daemon, training, inference, and substrate execution
surfaces on the same `jitml` command tree.
Sprint `1.17` closes the residual numeric parsing gap: malformed user-facing
integers on `service --consume-once`, `rl rollout --seed`, and AlphaZero
self-play budget flags return typed `InvalidConfig` instead of being silently
coerced by helper defaults.

## Command Reference Ownership

The exact command syntax is generated from `CommandSpec` into the marker pair
below and into [../cli/commands.md](../cli/commands.md). This engineering doc
does not maintain a second hand-written flag list; prose here describes intent
only so the generated command mirror remains the single exact reference.

`JitML.CLI.Spec.commandRegistry` supplies the command specification consumed by
the renderers. `JitML.Generated.Registry` registers the root `command-tree` and
`command-registry` marker pairs and this document's `cli-commands.help-blocks`.
`JitML.Generated.Paths` registers the whole-file Markdown reference, manpage,
and Bash, Zsh and Fish completions. `jitml docs check` compares those registered
outputs; `jitml docs generate` writes their rendered replacements.

The root README remains the binding project and CLI doctrine, including the
non-generated prose and the `cli-command-topology-typed` anchor. Generated
parity alone does not transfer that authority or validate every parser behavior.
The [phase 291 review](../../DEVELOPMENT_PLAN/phase-291-governed-authority.md#cli-authority-and-generated-reference-review)
records the observed consumers and the conditions for a future transfer.

### Webapp Workload

The Kubernetes workload named `jitml-demo` runs the one supported executable:
`jitml service --config /etc/jitml/BootConfig.dhall` with
`activeRole = Webapp`. There is no separate `jitml-demo` command in the current
CLI surface.

## Linux Compose Path Visibility

Paths accepted by `jitml internal upload-dataset --path` are local to the
running `jitml` process. The Linux Compose service mounts the repository but
does not automatically mount the host's `/tmp`; therefore a generated help
example that names `/tmp/file` refers to container-local `/tmp/file`. To upload
a host file from `/tmp`, pass an explicit read-only Compose volume such as
`--volume /tmp/jitml-datasets:/datasets:ro` before the `jitml` service name and
pass the corresponding container path under `/datasets` to `--path`. Dataset
upload remains manual and fail-closed: it requires a live publication and
verifies the canonical SHA before writing.

## Generated Help Blocks

The full `--help` text for each leaf is regenerated by `jitml docs generate`
into the marker pair below. Hand edits fail `jitml docs check`.

<!-- jitml:cli-commands.help-blocks:start -->
### `jitml bootstrap`

```text
jitml bootstrap

Bootstrap a substrate stack.

Plans and applies full substrate bootstrap: generated Dhall, Kind, registry-first rollout, platform services, cluster daemon, demo, and Apple host-daemon handoff.

Usage:
  jitml bootstrap [--apple-silicon] [--linux-cpu] [--linux-cuda] [--dry-run] [--plan-file <path>]

Options:
  --apple-silicon     Select the Apple Silicon substrate.
  --linux-cpu         Select the Linux CPU substrate.
  --linux-cuda        Select the Linux CUDA substrate.
  --dry-run           Print the plan without applying it.
  --plan-file <path>  Write the plan to a file.


Examples:
  jitml bootstrap --apple-silicon
      Bootstrap the Apple Silicon stack.
  jitml bootstrap --linux-cpu
      Bootstrap the Linux CPU stack.
  jitml bootstrap --linux-cuda
      Bootstrap the Linux CUDA stack.
```

### `jitml doctor`

```text
jitml doctor

Check host prerequisites.

Checks the typed prerequisite registry for the selected scope.

Usage:
  jitml doctor [--scope <toolchain|container|cluster>] [--remediate]

Options:
  --scope <toolchain|container|cluster>  Prerequisite scope to reconcile.
  --remediate                            Apply typed remediation actions for missing prerequisites.


Examples:
  jitml doctor --scope toolchain
      Check toolchain prerequisites.
```

### `jitml service`

```text
jitml service

Run the jitML daemon.

Runs the long-lived daemon using Dhall boot and live configuration.

Usage:
  jitml service [--config <path>] [--consume-once <n>] [--dry-run] [--plan-file <path>]

Options:
  -c, --config <path>  Path to the daemon Dhall config.
  --consume-once <n>   Acquire daemon subscriptions, drain n messages per subscription, dispatch them, and exit.
  --dry-run            Print the plan without applying it.
  --plan-file <path>   Write the plan to a file.


Examples:
  jitml service --config ./.build/conf/host/apple-silicon.dhall
      Run the host daemon using the Apple Silicon host config.
  jitml service --config /etc/jitml/BootConfig.dhall --consume-once 1
      Run one bounded daemon consumer batch from a service pod.
```

### `jitml cluster up`

```text
jitml cluster up

Bring the cluster up.

Materializes the selected substrate and reconciles the local cluster.

Usage:
  jitml cluster up [--substrate <substrate>] [--dry-run] [--plan-file <path>]

Options:
  --substrate <substrate>  apple-silicon, linux-cpu, or linux-cuda.
  --dry-run                Print the plan without applying it.
  --plan-file <path>       Write the plan to a file.


Examples:
  jitml cluster up --substrate apple-silicon
      Start the Apple Silicon substrate cluster.
```

### `jitml cluster down`

```text
jitml cluster down

Bring the cluster down.

Verifies and preserves stateful data before stopping the exact local cluster.

Usage:
  jitml cluster down [--substrate <substrate>]

Options:
  --substrate <substrate>  Exact lifecycle target; must match a retained publication when present.


Examples:
  jitml cluster down
      Stop the local cluster.
```

### `jitml cluster status`

```text
jitml cluster status

Report cluster status.

Prints the publication state and health of the local cluster.

Usage:
  jitml cluster status



Examples:
  jitml cluster status
      Inspect the local cluster publication.
```

### `jitml cluster reset`

```text
jitml cluster reset

Destructively reset cluster state.

Removes local cluster state after an explicit confirmation flag.

Usage:
  jitml cluster reset --yes [--substrate <substrate>] [--full]

Options:
  --yes                    Confirm destructive reset.
  --substrate <substrate>  Exact lifecycle target; must match a retained publication when present.
  --full                   Also remove .build; Linux additionally runs Compose cleanup.


Examples:
  jitml cluster reset --yes
      Reset all local cluster state.
```

### `jitml train`

```text
jitml train

Run a supervised training job.

Plans and applies a training job described by an experiment Dhall file.

Usage:
  jitml train <experiment-dhall> [--resume <checkpoint-id>] [--substrate <substrate>] [--seed <word64>] [--dry-run] [--plan-file <path>]

Options:
  <experiment-dhall>        Experiment Dhall file.
  --resume <checkpoint-id>  Checkpoint identifier to resume from.
  --substrate <substrate>   Select the execution substrate (apple-silicon, linux-cpu, or linux-cuda).
  --seed <word64>           Override the experiment Dhall's seed.
  --dry-run                 Print the plan without applying it.
  --plan-file <path>        Write the plan to a file.


Examples:
  jitml train experiments/mnist.dhall
      Run a supervised training experiment.
  jitml train experiments/mnist.dhall --substrate linux-cpu --seed 42
      Run with a CLI substrate/seed override of the experiment Dhall.
```

### `jitml eval`

```text
jitml eval

Run deterministic evaluation.

Evaluates a trained model or policy against a deterministic cohort.

Usage:
  jitml eval <experiment-dhall> [--checkpoint <checkpoint-id>]

Options:
  <experiment-dhall>            Experiment Dhall file.
  --checkpoint <checkpoint-id>  Checkpoint identifier to evaluate.


Examples:
  jitml eval experiments/mnist.dhall --checkpoint latest
      Evaluate the latest checkpoint.
```

### `jitml tune`

```text
jitml tune

Run a hyperparameter sweep.

Plans and applies a hyperparameter sweep described by a tuning Dhall file.

Usage:
  jitml tune <tune-dhall> [--resume <sweep-id>] [--sampler <name>] [--scheduler <name>] [--pruner <name>] [--trials <natural>] [--parallelism <natural>] [--dry-run] [--plan-file <path>]

Options:
  <tune-dhall>             Tuning Dhall file.
  --resume <sweep-id>      Sweep identifier to resume.
  --sampler <name>         Override the tuning sampler axis (Grid, Sobol, Random, TPE, GPBO, GeneticAlgorithm, NSGA2, MuLambdaES, CMAES, EvolutionStrategies, PBT).
  --scheduler <name>       Override the tuning scheduler axis (Fifo, SuccessiveHalving, Hyperband, ASHA).
  --pruner <name>          Override the tuning pruner axis (NoPruner, MedianPruner, PercentilePruner).
  --trials <natural>       Override the tuning trial budget.
  --parallelism <natural>  Override the tuning parallelism.
  --dry-run                Print the plan without applying it.
  --plan-file <path>       Write the plan to a file.


Examples:
  jitml tune experiments/mnist-tune.dhall
      Run a tuning sweep.
  jitml tune experiments/mnist-tune.dhall --sampler Sobol --trials 64 --parallelism 8
      Override sampler, trial budget, and parallelism from the CLI.
  jitml tune experiments/mnist-tune.dhall --sampler TPE --scheduler ASHA --pruner MedianPruner
      Override every tuning axis from the CLI.
```

### `jitml rl train`

```text
jitml rl train

Train an RL policy.

Plans and applies an RL training job.

Usage:
  jitml rl train <rl-experiment-dhall> [--resume <checkpoint-id>] [--substrate <substrate>] [--seed <word64>] [--algorithm <algorithm>] [--dry-run] [--plan-file <path>]

Options:
  <rl-experiment-dhall>     RL experiment Dhall file.
  --resume <checkpoint-id>  Checkpoint identifier to resume from.
  --substrate <substrate>   Override the RL experiment Dhall's substrate (apple-silicon, linux-cpu, or linux-cuda).
  --seed <word64>           Override the RL experiment Dhall's seed.
  --algorithm <algorithm>   Override the RL experiment Dhall's algorithm.
  --dry-run                 Print the plan without applying it.
  --plan-file <path>        Write the plan to a file.


Examples:
  jitml rl train experiments/cartpole.dhall
      Train an RL policy.
  jitml rl train experiments/cartpole.dhall --substrate apple-silicon --seed 1729
      Train with a CLI substrate/seed override of the RL Dhall.
```

### `jitml rl eval`

```text
jitml rl eval

Evaluate an RL policy.

Runs deterministic policy evaluation.

Usage:
  jitml rl eval <rl-experiment-dhall> [--checkpoint <checkpoint-id>]

Options:
  <rl-experiment-dhall>         RL experiment Dhall file.
  --checkpoint <checkpoint-id>  Checkpoint identifier to evaluate.


Examples:
  jitml rl eval experiments/cartpole.dhall --checkpoint latest
      Evaluate an RL policy.
```

### `jitml rl rollout`

```text
jitml rl rollout

Run a fixed-seed rollout.

Runs a deterministic rollout cohort for an RL experiment.

Usage:
  jitml rl rollout <rl-experiment-dhall> [--seed <word64>]

Options:
  <rl-experiment-dhall>  RL experiment Dhall file.
  --seed <word64>        Rollout seed.


Examples:
  jitml rl rollout experiments/cartpole.dhall --seed 42
      Run a fixed-seed rollout.
```

### `jitml rl alphazero self-play`

```text
jitml rl alphazero self-play

Run AlphaZero self-play.

Runs a bounded AlphaZero self-play generation through the selected substrate MLP device.

Usage:
  jitml rl alphazero self-play [--substrate <substrate>] [--seed <word64>] [--game <game>] [--games <n>] [--generations <n>] [--sims <n>] [--max-plies <n>] [--updates <n>] [--arena-games <n>]

Options:
  --substrate <substrate>  Override the self-play substrate (apple-silicon, linux-cpu, or linux-cuda).
  --seed <word64>          Self-play seed.
  --game <game>            AlphaZero game (connect4, othello, hex, or gomoku).
  --games <n>              Number of self-play games.
  --generations <n>        Number of self-play training generations.
  --sims <n>               MCTS simulations per move.
  --max-plies <n>          Maximum plies per self-play game.
  --updates <n>            Policy/value gradient updates.
  --arena-games <n>        Arena games for win-rate reporting.


Examples:
  jitml rl alphazero self-play --substrate linux-cpu --seed 31
      Run a bounded AlphaZero generation through the Linux CPU device.
```

### `jitml inference run`

```text
jitml inference run

Run inference at any point.

Runs inference against the latest live MinIO checkpoint for an experiment hash.

Usage:
  jitml inference run [<experiment-dhall>] [--experiment-hash <experiment-hash>]

Options:
  <experiment-dhall>                   Experiment Dhall file.
  --experiment-hash <experiment-hash>  Override the experiment hash directly (live MinIO lookup).


Examples:
  jitml inference run experiments/mnist.dhall --experiment-hash abc123
      Run live-MinIO inference using the latest checkpoint for the experiment.
  jitml inference run --experiment-hash abc123
      Live-MinIO inference run against a known experiment hash.
```

### `jitml test all`

```text
jitml test all

Run all test stanzas.

Runs every test-only Cabal stanza and renders the report card. With a substrate flag, substrate-backed ML stanzas preflight that runtime and receive JITML_SUBSTRATE; backend tests run only that substrate's tasty lane, and linux-cuda builds with -fcuda.

Usage:
  jitml test all [--live] [--apple-silicon] [--linux-cpu] [--linux-cuda] [--test-options <text>] [--dry-run] [--plan-file <path>]

Options:
  --live                 Collect live report-card measurements after the Cabal stanzas pass.
  --apple-silicon        Select the Apple Silicon substrate.
  --linux-cpu            Select the Linux CPU substrate.
  --linux-cuda           Select the Linux CUDA substrate.
  --test-options <text>  Forward an opaque argument string to cabal test (e.g. -p linux-cuda).
  --dry-run              Print the plan without applying it.
  --plan-file <path>     Write the plan to a file.


Examples:
  jitml test all --dry-run
      Print the aggregate test plan.
  jitml test all --linux-cuda
      Run the linux-cuda lane (auto -fcuda) with substrate-backed ML tests bound to linux-cuda.
  jitml test all --linux-cpu
      Run the linux-cpu lane.
  jitml test all --live
      Run the stanzas and append live report-card measurements.
```

### `jitml test jitml-unit`

```text
jitml test jitml-unit

Run jitml-unit.

Runs the jitml-unit Cabal test stanza; substrate flags preflight substrate-backed ML stanzas and partition backend lanes where applicable.

Usage:
  jitml test jitml-unit [--apple-silicon] [--linux-cpu] [--linux-cuda] [--test-options <text>]

Options:
  --apple-silicon        Select the Apple Silicon substrate.
  --linux-cpu            Select the Linux CPU substrate.
  --linux-cuda           Select the Linux CUDA substrate.
  --test-options <text>  Forward an opaque argument string to cabal test (e.g. -p linux-cuda).


Examples:
  jitml test jitml-unit
      Run jitml-unit.
  jitml test jitml-unit --linux-cuda
      Run with linux-cuda selected (backend stanzas filter to that lane; linux-cuda adds -fcuda).
```

### `jitml test jitml-integration`

```text
jitml test jitml-integration

Run jitml-integration.

Runs the jitml-integration Cabal test stanza; substrate flags preflight substrate-backed ML stanzas and partition backend lanes where applicable.

Usage:
  jitml test jitml-integration [--apple-silicon] [--linux-cpu] [--linux-cuda] [--test-options <text>]

Options:
  --apple-silicon        Select the Apple Silicon substrate.
  --linux-cpu            Select the Linux CPU substrate.
  --linux-cuda           Select the Linux CUDA substrate.
  --test-options <text>  Forward an opaque argument string to cabal test (e.g. -p linux-cuda).


Examples:
  jitml test jitml-integration
      Run jitml-integration.
  jitml test jitml-integration --linux-cuda
      Run with linux-cuda selected (backend stanzas filter to that lane; linux-cuda adds -fcuda).
```

### `jitml test jitml-sl-canonicals`

```text
jitml test jitml-sl-canonicals

Run jitml-sl-canonicals.

Runs the jitml-sl-canonicals Cabal test stanza; substrate flags preflight substrate-backed ML stanzas and partition backend lanes where applicable.

Usage:
  jitml test jitml-sl-canonicals [--apple-silicon] [--linux-cpu] [--linux-cuda] [--test-options <text>]

Options:
  --apple-silicon        Select the Apple Silicon substrate.
  --linux-cpu            Select the Linux CPU substrate.
  --linux-cuda           Select the Linux CUDA substrate.
  --test-options <text>  Forward an opaque argument string to cabal test (e.g. -p linux-cuda).


Examples:
  jitml test jitml-sl-canonicals
      Run jitml-sl-canonicals.
  jitml test jitml-sl-canonicals --linux-cuda
      Run with linux-cuda selected (backend stanzas filter to that lane; linux-cuda adds -fcuda).
```

### `jitml test jitml-rl-canonicals`

```text
jitml test jitml-rl-canonicals

Run jitml-rl-canonicals.

Runs the jitml-rl-canonicals Cabal test stanza; substrate flags preflight substrate-backed ML stanzas and partition backend lanes where applicable.

Usage:
  jitml test jitml-rl-canonicals [--apple-silicon] [--linux-cpu] [--linux-cuda] [--test-options <text>]

Options:
  --apple-silicon        Select the Apple Silicon substrate.
  --linux-cpu            Select the Linux CPU substrate.
  --linux-cuda           Select the Linux CUDA substrate.
  --test-options <text>  Forward an opaque argument string to cabal test (e.g. -p linux-cuda).


Examples:
  jitml test jitml-rl-canonicals
      Run jitml-rl-canonicals.
  jitml test jitml-rl-canonicals --linux-cuda
      Run with linux-cuda selected (backend stanzas filter to that lane; linux-cuda adds -fcuda).
```

### `jitml test jitml-hyperparameter`

```text
jitml test jitml-hyperparameter

Run jitml-hyperparameter.

Runs the jitml-hyperparameter Cabal test stanza; substrate flags preflight substrate-backed ML stanzas and partition backend lanes where applicable.

Usage:
  jitml test jitml-hyperparameter [--apple-silicon] [--linux-cpu] [--linux-cuda] [--test-options <text>]

Options:
  --apple-silicon        Select the Apple Silicon substrate.
  --linux-cpu            Select the Linux CPU substrate.
  --linux-cuda           Select the Linux CUDA substrate.
  --test-options <text>  Forward an opaque argument string to cabal test (e.g. -p linux-cuda).


Examples:
  jitml test jitml-hyperparameter
      Run jitml-hyperparameter.
  jitml test jitml-hyperparameter --linux-cuda
      Run with linux-cuda selected (backend stanzas filter to that lane; linux-cuda adds -fcuda).
```

### `jitml test jitml-backends`

```text
jitml test jitml-backends

Run jitml-backends.

Runs the jitml-backends Cabal test stanza; substrate flags preflight substrate-backed ML stanzas and partition backend lanes where applicable.

Usage:
  jitml test jitml-backends [--apple-silicon] [--linux-cpu] [--linux-cuda] [--test-options <text>]

Options:
  --apple-silicon        Select the Apple Silicon substrate.
  --linux-cpu            Select the Linux CPU substrate.
  --linux-cuda           Select the Linux CUDA substrate.
  --test-options <text>  Forward an opaque argument string to cabal test (e.g. -p linux-cuda).


Examples:
  jitml test jitml-backends
      Run jitml-backends.
  jitml test jitml-backends --linux-cuda
      Run with linux-cuda selected (backend stanzas filter to that lane; linux-cuda adds -fcuda).
```

### `jitml test jitml-daemon-lifecycle`

```text
jitml test jitml-daemon-lifecycle

Run jitml-daemon-lifecycle.

Runs the jitml-daemon-lifecycle Cabal test stanza; substrate flags preflight substrate-backed ML stanzas and partition backend lanes where applicable.

Usage:
  jitml test jitml-daemon-lifecycle [--apple-silicon] [--linux-cpu] [--linux-cuda] [--test-options <text>]

Options:
  --apple-silicon        Select the Apple Silicon substrate.
  --linux-cpu            Select the Linux CPU substrate.
  --linux-cuda           Select the Linux CUDA substrate.
  --test-options <text>  Forward an opaque argument string to cabal test (e.g. -p linux-cuda).


Examples:
  jitml test jitml-daemon-lifecycle
      Run jitml-daemon-lifecycle.
  jitml test jitml-daemon-lifecycle --linux-cuda
      Run with linux-cuda selected (backend stanzas filter to that lane; linux-cuda adds -fcuda).
```

### `jitml test jitml-e2e`

```text
jitml test jitml-e2e

Run jitml-e2e.

Runs the jitml-e2e Cabal test stanza; substrate flags preflight substrate-backed ML stanzas and partition backend lanes where applicable. `jitml test jitml-e2e --live --<substrate>` also runs the live Playwright matrix against that substrate's edge; its integration producer always runs as the standing invocation, so `--test-options` reaches only the e2e stanza.

Usage:
  jitml test jitml-e2e [--apple-silicon] [--linux-cpu] [--linux-cuda] [--live] [--test-options <text>]

Options:
  --apple-silicon        Select the Apple Silicon substrate.
  --linux-cpu            Select the Linux CPU substrate.
  --linux-cuda           Select the Linux CUDA substrate.
  --live                 Run the live Playwright matrix after selecting the live substrate.
  --test-options <text>  Forward an opaque argument string to cabal test (e.g. -p linux-cuda).


Examples:
  jitml test jitml-e2e
      Run jitml-e2e.
  jitml test jitml-e2e --linux-cuda
      Run with linux-cuda selected (backend stanzas filter to that lane; linux-cuda adds -fcuda).
```

### `jitml test jitml-negative-controls`

```text
jitml test jitml-negative-controls

Run jitml-negative-controls.

Runs the jitml-negative-controls Cabal test stanza; substrate flags preflight substrate-backed ML stanzas and partition backend lanes where applicable.

Usage:
  jitml test jitml-negative-controls [--apple-silicon] [--linux-cpu] [--linux-cuda] [--test-options <text>]

Options:
  --apple-silicon        Select the Apple Silicon substrate.
  --linux-cpu            Select the Linux CPU substrate.
  --linux-cuda           Select the Linux CUDA substrate.
  --test-options <text>  Forward an opaque argument string to cabal test (e.g. -p linux-cuda).


Examples:
  jitml test jitml-negative-controls
      Run jitml-negative-controls.
  jitml test jitml-negative-controls --linux-cuda
      Run with linux-cuda selected (backend stanzas filter to that lane; linux-cuda adds -fcuda).
```

### `jitml test jitml-model-convergence`

```text
jitml test jitml-model-convergence

Run jitml-model-convergence.

Runs the jitml-model-convergence Cabal test stanza; substrate flags preflight substrate-backed ML stanzas and partition backend lanes where applicable.

Usage:
  jitml test jitml-model-convergence [--apple-silicon] [--linux-cpu] [--linux-cuda] [--test-options <text>]

Options:
  --apple-silicon        Select the Apple Silicon substrate.
  --linux-cpu            Select the Linux CPU substrate.
  --linux-cuda           Select the Linux CUDA substrate.
  --test-options <text>  Forward an opaque argument string to cabal test (e.g. -p linux-cuda).


Examples:
  jitml test jitml-model-convergence
      Run jitml-model-convergence.
  jitml test jitml-model-convergence --linux-cuda
      Run with linux-cuda selected (backend stanzas filter to that lane; linux-cuda adds -fcuda).
```

### `jitml lint files`

```text
jitml lint files

Run file hygiene checks.

Run file hygiene checks.

Usage:
  jitml lint files [--write]

Options:
  --write  Rewrite files for checks that support it.


Examples:
  jitml lint files
      Run file hygiene checks.
```

### `jitml lint docs`

```text
jitml lint docs

Run the documentation checks that docs check runs.

Run the documentation checks that docs check runs.

Usage:
  jitml lint docs [--write]

Options:
  --write  Rewrite files for checks that support it.


Examples:
  jitml lint docs
      Run the documentation checks that docs check runs.
```

### `jitml lint proto`

```text
jitml lint proto

Run protobuf schema lint checks.

Run protobuf schema lint checks.

Usage:
  jitml lint proto [--write]

Options:
  --write  Rewrite files for checks that support it.


Examples:
  jitml lint proto
      Run protobuf schema lint checks.
```

### `jitml lint chart`

```text
jitml lint chart

Run Helm chart shape checks.

Run Helm chart shape checks.

Usage:
  jitml lint chart [--write]

Options:
  --write  Rewrite files for checks that support it.


Examples:
  jitml lint chart
      Run Helm chart shape checks.
```

### `jitml lint haskell`

```text
jitml lint haskell

Run Haskell lint configuration and primitive checks.

Run Haskell lint configuration and primitive checks.

Usage:
  jitml lint haskell [--write]

Options:
  --write  Rewrite files for checks that support it.


Examples:
  jitml lint haskell
      Run Haskell lint configuration and primitive checks.
```

### `jitml lint purescript`

```text
jitml lint purescript

Run PureScript contract and format checks.

Run PureScript contract and format checks.

Usage:
  jitml lint purescript [--write]

Options:
  --write  Rewrite files for checks that support it.


Examples:
  jitml lint purescript
      Run PureScript contract and format checks.
```

### `jitml lint all`

```text
jitml lint all

Run every currently implemented lint check.

Runs every current lint target.

Usage:
  jitml lint all [--write]

Options:
  --write  Rewrite files for checks that support it.


Examples:
  jitml lint all --write
      Run every current lint target and apply supported rewrites.
```

### `jitml docs check`

```text
jitml docs check

Check generated docs and plan status.

Fails if generated documentation has drifted, a governed document breaks the documentation standards, or the plan's status headers, structure, or closure claims disagree with the evidence-derived status.

Usage:
  jitml docs check



Examples:
  jitml docs check
      Check generated documentation drift and plan status.
```

### `jitml docs generate`

```text
jitml docs generate

Generate docs.

Updates tracked generated documentation.

Usage:
  jitml docs generate



Examples:
  jitml docs generate
      Regenerate tracked documentation.
```

### `jitml docs status`

```text
jitml docs status

Print the evidence-derived phase status.

Projects the phase status catalogue over the committed validation evidence and prints the sprint tally, the open chain, and every unmet obligation with its evidence pointer. Read-only; use docs check as the gate.

Usage:
  jitml docs status



Examples:
  jitml docs status
      Print derived phase status and unmet obligations.
```

### `jitml check-code`

```text
jitml check-code

Run the code quality gate.

Runs the current in-repo hygiene, generated-doc drift, forbidden-path, chart, and Haskell primitive checks.

Usage:
  jitml check-code



Examples:
  jitml check-code
      Run the aggregate code quality gate.
```

### `jitml build`

```text
jitml build

Build inside the substrate container.

Builds the inner binary and renders the selected substrate JIT compile plan.

Usage:
  jitml build [--substrate <substrate>] [--dry-run] [--plan-file <path>]

Options:
  --substrate <substrate>  apple-silicon, linux-cpu, or linux-cuda.
  --dry-run                Print the plan without applying it.
  --plan-file <path>       Write the plan to a file.


Examples:
  jitml build --substrate linux-cpu
      Build the inner binary.
  jitml build --dry-run --substrate linux-cuda
      Render the CUDA generated-source build plan.
```

### `jitml project init`

```text
jitml project init

Generate a default jitml.dhall durable-state config.

Writes a self-contained, self-validating jitml.dhall (the closed StoreRegistry of MinIO buckets + Pulsar topics, the typed RetentionPolicy, and an assert : contractOK self === True that rejects an over-budget / over-quota / write-to-Retired / malformed-retention topology). Refuses to overwrite an existing file unless --force is given.

Usage:
  jitml project init [--output <path>] [--force]

Options:
  --output <path>  Output path for the generated config (default ./jitml.dhall).
  --force          Overwrite an existing config file.


Examples:
  jitml project init
      Write a default ./jitml.dhall.
  jitml project init --output cfg.dhall --force
      Overwrite cfg.dhall with the default durable-state config.
```

### `jitml internal materialize-substrate`

```text
jitml internal materialize-substrate

Materialize substrate files.

Internal helper that materializes substrate-specific bootstrap files.

Usage:
  jitml internal materialize-substrate [--substrate <substrate>]

Options:
  --substrate <substrate>  Substrate to materialize.


Examples:
  jitml internal materialize-substrate --substrate linux-cpu
      Materialize Linux CPU substrate files.
```

### `jitml internal list-prereqs`

```text
jitml internal list-prereqs

List prerequisite checks.

Prints the prerequisite registry for the current substrate.

Usage:
  jitml internal list-prereqs



Examples:
  jitml internal list-prereqs
      List prerequisite checks.
```

### `jitml internal install-metal-bridge`

```text
jitml internal install-metal-bridge

Build the fixed Apple Metal bridge.

Builds the process-stable Apple Metal bridge dylib from jitML-generated source under ./.build/host/apple-silicon/.

Usage:
  jitml internal install-metal-bridge



Examples:
  jitml internal install-metal-bridge
      Build and probe the fixed Apple Metal bridge.
```

### `jitml internal upload-dataset`

```text
jitml internal upload-dataset

Upload a real dataset blob to MinIO.

Sprint 13.4 / 8.12 — reads a local file, verifies its SHA-256 against the canonical SHA from JitML.SL.Dataset, and uploads it to jitml-datasets/<name>/<split>/{data.bin,labels.bin,archive.tar.gz} via the routed MinIOSubprocess. The canonical SHA is the one returned by `JitML.SL.Dataset.canonicalArtifactSha256For`; mismatches abort the upload. --artifact selects images (data.bin), labels (labels.bin), or archive (archive.tar.gz).

Usage:
  jitml internal upload-dataset [--name <name>] [--split <split>] [--artifact <artifact>] [--path <path>] [--dry-run] [--plan-file <path>]

Options:
  --name <name>          Dataset name (e.g., MNIST).
  --split <split>        Dataset split (train/validation/test).
  --artifact <artifact>  Artifact kind (images/labels/archive); defaults to images.
  --path <path>          Local file path to upload.
  --dry-run              Print the plan without applying it.
  --plan-file <path>     Write the plan to a file.


Examples:
  jitml internal upload-dataset --name MNIST --split train --path /tmp/train-images-idx3-ubyte.gz
      Upload the canonical MNIST training images to the live MinIO bucket.
  jitml internal upload-dataset --name MNIST --split train --artifact labels --path /tmp/train-labels-idx1-ubyte.gz
      Upload the canonical MNIST training labels alongside the images.
  jitml internal upload-dataset --name CIFAR-10 --split train --artifact archive --path /tmp/cifar-10-binary.tar.gz
      Upload the canonical CIFAR-10 binary archive for later train/test materialization.
```

### `jitml internal seed-demo-checkpoints`

```text
jitml internal seed-demo-checkpoints

Retired legacy fixture checkpoint seeder.

Fails closed. Product-row demo artifacts are produced by `jitml internal train-and-publish-product-rows`; the historical fixture seeder no longer writes inference-eligible artifacts.

Usage:
  jitml internal seed-demo-checkpoints



Examples:
  jitml internal seed-demo-checkpoints
      Return a typed error explaining that product-row publishing is the supported path.
```

### `jitml internal train-and-publish-product-rows`

```text
jitml internal train-and-publish-product-rows

Train and publish product row checkpoints.

Trains the ProductRow matrix on the selected substrate, writes inference-eligible checkpoints into the local product-row artifact namespace, and mirrors them to live MinIO when a live publication is present.

Usage:
  jitml internal train-and-publish-product-rows [--apple-silicon] [--linux-cpu] [--linux-cuda] [--row <row-id>]

Options:
  --apple-silicon  Select the Apple Silicon substrate.
  --linux-cpu      Select the Linux CPU substrate.
  --linux-cuda     Select the Linux CUDA substrate.
  --row <row-id>   Execute exactly one ProductRow. If JITML_PRODUCT_ROW_FILTER is also set, it must select the same single row.


Examples:
  jitml internal train-and-publish-product-rows --linux-cpu
      Train and publish product-row artifacts for the Linux CPU lane.
  jitml internal train-and-publish-product-rows --linux-cpu --row mnist-shallow-mlp
      Train and publish exactly one projected ProductRow.
```

### `jitml internal benchmark-product-row-wall-clock`

```text
jitml internal benchmark-product-row-wall-clock

Benchmark ProductRow CPU/CUDA wall-clock.

Runs the Phase 29.4 ProductRow timing gate by measuring the linux-cpu and linux-cuda MLP devices for every ProductRow through the same public device API. The command fails unless linux-cuda is strictly faster than linux-cpu for every measured row. JITML_PRODUCT_ROW_FILTER narrows rows; JITML_PRODUCT_TIMING_BATCH and JITML_PRODUCT_TIMING_REPETITIONS override the timing workload.

Usage:
  jitml internal benchmark-product-row-wall-clock



Examples:
  jitml internal benchmark-product-row-wall-clock
      Measure the linux-cuda ProductRow speedup table against the linux-cpu baseline.
```

### `jitml internal dhall-schema`

```text
jitml internal dhall-schema

Print the reflected Dhall config schema.

Sprint 5.12 (Pulsar ML-Workflow convergence) — prints the binary's own reflected Dhall schema for each daemon config surface (BootConfig, LiveConfig, TrainingRunConfig, TuneRunConfig, RlRunConfig). The schema is read back off the live FromDhall decoder via Dhall.expected, so it cannot drift from the decoder types. With --config NAME it prints one surface; otherwise it prints every surface. With --catalog numerics|rl|all it instead prints the reflected numerics/RL catalog Dhall leaves, emitted from the Haskell catalogs so the checked-in dhall/numerics and dhall/rl leaves cannot drift.

Usage:
  jitml internal dhall-schema [--config <config>] [--catalog <catalog>]

Options:
  --config <config>    Config surface to print (BootConfig/LiveConfig/TrainingRunConfig/TuneRunConfig/RlRunConfig); defaults to all.
  --catalog <catalog>  Catalog surface to print (numerics/rl/all) emitted from the Haskell catalogs; prints catalog Dhall instead of the config schema.


Examples:
  jitml internal dhall-schema
      Print the reflected Dhall schema for every daemon config surface.
  jitml internal dhall-schema --config BootConfig
      Print only the reflected BootConfig schema.
  jitml internal dhall-schema --catalog numerics
      Print the reflected numerics catalog Dhall leaves.
```

### `jitml internal third-party-images`

```text
jitml internal third-party-images

Print the third-party chart image list.

Sprint 2.13 (Docker Hub credential path) — prints the third-party chart images (MinIO, Pulsar, registry, etc.) the bootstrap loads into the Kind cluster, one per line. The stage-0 bootstrap scripts pipe this list into an authenticated host `docker pull` before `kind load`, so the cluster never pulls these images anonymously from Docker Hub (avoiding the 429 rate limit on a cold host). This is jitML's own self-contained Docker Hub credential path.

Usage:
  jitml internal third-party-images



Examples:
  jitml internal third-party-images
      Print the third-party chart image list.
```

### `jitml internal gc`

```text
jitml internal gc

Apply checkpoint retention.

Reconciles one experiment's registry-sourced retention policy against the checkpoint store. With a live cluster publication it accepts only committed snapshot-scoped checkpoints; consumes complete, globally ordered MinIO listings with exact continuation-token echo; brackets revalidation of every recovered and new deletion intent against manifests, mutable pointers, archival and intrinsic roots, writer reservations, ready records, and permanent published tombstones with the experiment fence's monotonic writer/root epoch; converges that whole view in at most 4,096 attempts; and permits Open or Cancelled work to become Planned only from that exact epoch. Epoch churn, a newly persisted fresh-plan intent, or late ready/published-transient recovery restarts the entire view. Whole-intent cancellation retains byte-stable semantic intent and cancellation artifacts, while the latest exact fence generation determines which is active, so delayed helpers cannot mutate a re-arm. Opaque Executing authorization and permanent Reaped state gate every snapshot-owned physical deletion. An already-absent target can resume only when the latest fence decision binds the byte-identical intent in Executing or Reaped; absence alone is cancelled. Exact completions promote through a durable ready outbox with published-tombstone checks before and after promotion, publish on the substrate stored in the ready record, and acknowledge only an exact durable ready record backed by permanent Reaped state before persisting the tombstone and cleaning transient state. Publication replays the versioned lowercase protobuf-hex payload byte-for-byte on the ready record's stored substrate. Strict experiment, key, manifest, and event-id validation fails closed. Without a live publication it reports the deterministic local plan and performs no deletion. Live success prints `gc: <experiment-hash> kept=<n> reaped=<n> reaped-objects=<n>`; offline success omits `reaped-objects`. Exit 3 means the converged plan was already current and no recovery work existed.

Usage:
  jitml internal gc <experiment-hash> [--dry-run] [--plan-file <path>]

Options:
  <experiment-hash>   Experiment hash.
  --dry-run           Print the plan without applying it.
  --plan-file <path>  Write the plan to a file.


Examples:
  jitml internal gc exp123
      Apply retention to an experiment.
```

### `jitml internal cache stat`

```text
jitml internal cache stat

Print JIT cache stats.

Prints the current manifest-entry count, cache-file count, and artifact bytes under `.build/jit`.

Usage:
  jitml internal cache stat



Examples:
  jitml internal cache stat
      Print JIT cache stats.
```

### `jitml internal cache list`

```text
jitml internal cache list

List JIT cache entries.

Lists manifest entries with artifact presence and any unowned cache files under `.build/jit`.

Usage:
  jitml internal cache list



Examples:
  jitml internal cache list
      List JIT cache entries.
```

### `jitml internal cache evict`

```text
jitml internal cache evict

Evict a JIT cache hash.

Deletes cache artifact files whose basename starts with the requested hash and removes matching manifest entries.

Usage:
  jitml internal cache evict <hash>

Options:
  <hash>  JIT cache hash.


Examples:
  jitml internal cache evict 0123456789abcdef0123456789abcdef0123456789abcdef0123456789abcdef
      Evict a JIT cache hash.
```

### `jitml commands`

```text
jitml commands

Print the command registry.

Prints a flat list, tree rendering, or JSON schema for the command registry.

Usage:
  jitml commands [--tree] [--json]

Options:
  --tree  Render the command tree.
  --json  Render the JSON command schema.


Examples:
  jitml commands --tree
      Print the command tree.
```

### `jitml help`

```text
jitml help

Print focused command help.

Prints the same help text as passing --help to a subcommand.

Usage:
  jitml help [-- <subcommand...>]

Options:
  -- <subcommand...>  Subcommand path to show help for.


Examples:
  jitml help cluster up
      Print help for cluster up.
```
<!-- jitml:cli-commands.help-blocks:end -->

## Cross-References

- [../../README.md](../../README.md)
- [../../DEVELOPMENT_PLAN/phase-1-haskell-cli-surface.md](../../DEVELOPMENT_PLAN/README.md#legacy-to-new-phase-map)
- [../../DEVELOPMENT_PLAN/system-components.md](../../DEVELOPMENT_PLAN/system-components.md)
