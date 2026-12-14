# System Components

**Status**: Authoritative source
**Supersedes**: N/A
**Referenced by**: [README.md](README.md), [development_plan_standards.md](development_plan_standards.md), [00-overview.md](00-overview.md), [legacy-tracking-for-deletion.md](legacy-tracking-for-deletion.md), [../README.md](../README.md), [phase-1-canonical-plan-suite-bootstrap.md](phase-1-canonical-plan-suite-bootstrap.md), [phase-2-doctrine-driven-scheduling-audit.md](phase-2-doctrine-driven-scheduling-audit.md), [phase-3-governed-document-metadata-enforcement.md](phase-3-governed-document-metadata-enforcement.md), [phase-4-toolchain-pin-and-library-first-cabal-project.md](phase-4-toolchain-pin-and-library-first-cabal-project.md), [phase-5-commandspec-registry-and-generated-parser.md](phase-5-commandspec-registry-and-generated-parser.md), [phase-6-generated-sections-and-tracking-generated-paths.md](phase-6-generated-sections-and-tracking-generated-paths.md), [phase-7-lint-stack-fourmolu-hlint-cabal-format-forbiddenpathregistry.md](phase-7-lint-stack-fourmolu-hlint-cabal-format-forbiddenpathregistry.md), [phase-8-plan-apply-boundary-with-dry-run-and-plan-file.md](phase-8-plan-apply-boundary-with-dry-run-and-plan-file.md), [phase-9-subprocess-typed-values-runstreaming-capture-interpreter.md](phase-9-subprocess-typed-values-runstreaming-capture-interpreter.md), [phase-10-prerequisite-registry-as-typed-effects.md](phase-10-prerequisite-registry-as-typed-effects.md), [phase-11-env-record-and-readert-env-io-runner.md](phase-11-env-record-and-readert-env-io-runner.md), [phase-12-apperror-adt-rendererror-output-rules.md](phase-12-apperror-adt-rendererror-output-rules.md), [phase-13-scoped-allow-newer-retirement-gate.md](phase-13-scoped-allow-newer-retirement-gate.md), [phase-14-ghc-9-12-4-baseline-and-dependency-helper-retirement.md](phase-14-ghc-9-12-4-baseline-and-dependency-helper-retirement.md), [phase-15-cli-dhall-overrides.md](phase-15-cli-dhall-overrides.md), [phase-16-remove-verify-cross-backend-add-jitml-test-test-options-pass.md](phase-16-remove-verify-cross-backend-add-jitml-test-test-options-pass.md), [phase-17-reinstate-the-jitml-internal-vm-build-vm-command-surface.md](phase-17-reinstate-the-jitml-internal-vm-build-vm-command-surface.md), [phase-18-retire-vm-lifecycle-commands-for-fixed-bridge-apple-metal.md](phase-18-retire-vm-lifecycle-commands-for-fixed-bridge-apple-metal.md), [phase-19-remove-placeholder-top-level-cli-groups.md](phase-19-remove-placeholder-top-level-cli-groups.md), [phase-20-typed-numeric-cli-parsing-and-generated-only-command-referen.md](phase-20-typed-numeric-cli-parsing-and-generated-only-command-referen.md), [phase-21-structured-subprocess-outcomes.md](phase-21-structured-subprocess-outcomes.md), [phase-22-stage-0-bootstrap-gates-and-delegation.md](phase-22-stage-0-bootstrap-gates-and-delegation.md), [phase-23-populated-prerequisiteregistry-and-lazy-remediation.md](phase-23-populated-prerequisiteregistry-and-lazy-remediation.md), [phase-24-jit-cache-layout-and-content-addressing.md](phase-24-jit-cache-layout-and-content-addressing.md), [phase-25-outer-container-linux-builds-and-jitml-local-image.md](phase-25-outer-container-linux-builds-and-jitml-local-image.md), [phase-26-superseded-apple-silicon-vm-scaffold.md](phase-26-superseded-apple-silicon-vm-scaffold.md), [phase-27-bootstrap-script-wrappers-and-status.md](phase-27-bootstrap-script-wrappers-and-status.md), [phase-28-bootstrap-down-and-purge.md](phase-28-bootstrap-down-and-purge.md), [phase-29-dhall-cluster-resource-profile-kind-node-cap-and-host-ram-pr.md](phase-29-dhall-cluster-resource-profile-kind-node-cap-and-host-ram-pr.md), [phase-30-reconciler-sh-c-control-flow-typed-haskell.md](phase-30-reconciler-sh-c-control-flow-typed-haskell.md), [phase-31-retire-the-tart-prerequisite-and-jitml-internal-vm-commands.md](phase-31-retire-the-tart-prerequisite-and-jitml-internal-vm-commands.md), [phase-32-reinstate-the-tart-build-vm-prerequisite-and-lifecycle.md](phase-32-reinstate-the-tart-build-vm-prerequisite-and-lifecycle.md), [phase-33-replace-tart-prerequisites-with-fixed-bridge-apple-cache-pre.md](phase-33-replace-tart-prerequisites-with-fixed-bridge-apple-cache-pre.md), [phase-34-authenticated-third-party-image-pre-pull-before-kind-load.md](phase-34-authenticated-third-party-image-pre-pull-before-kind-load.md), [phase-35-in-cluster-docker-hub-imagepullsecret-authenticated-pod-pull.md](phase-35-in-cluster-docker-hub-imagepullsecret-authenticated-pod-pull.md), [phase-36-durable-state-dhall-dsl-foundation-and-jitml-project-init.md](phase-36-durable-state-dhall-dsl-foundation-and-jitml-project-init.md), [phase-37-per-substrate-kind-configs-and-extramounts.md](phase-37-per-substrate-kind-configs-and-extramounts.md), [phase-38-kubernetes-io-no-provisioner-storage-and-manual-pvs.md](phase-38-kubernetes-io-no-provisioner-storage-and-manual-pvs.md), [phase-39-envoy-gateway-and-single-127-0-0-1-edge-port-listener.md](phase-39-envoy-gateway-and-single-127-0-0-1-edge-port-listener.md), [phase-40-typed-route-registry-and-generated-httproute-manifests.md](phase-40-typed-route-registry-and-generated-httproute-manifests.md), [phase-41-cluster-lifecycle-reconciler-and-phased-deploy.md](phase-41-cluster-lifecycle-reconciler-and-phased-deploy.md), [phase-42-ha-kind-node-and-manual-pv-topology.md](phase-42-ha-kind-node-and-manual-pv-topology.md), [phase-43-live-cluster-lifecycle-and-publication-truth.md](phase-43-live-cluster-lifecycle-and-publication-truth.md), [phase-44-harbor-subchart-and-bootstrap-phase-install.md](phase-44-harbor-subchart-and-bootstrap-phase-install.md), [phase-45-percona-pg-operator-and-patroni-managed-service-postgres.md](phase-45-percona-pg-operator-and-patroni-managed-service-postgres.md), [phase-46-minio-subchart-bucket-provisioning-conditional-write-server.md](phase-46-minio-subchart-bucket-provisioning-conditional-write-server.md), [phase-47-apache-pulsar-ha-and-topic-bootstrap.md](phase-47-apache-pulsar-ha-and-topic-bootstrap.md), [phase-48-kube-prometheus-stack-and-provisioned-dashboards.md](phase-48-kube-prometheus-stack-and-provisioned-dashboards.md), [phase-49-tensorboard-with-minio-event-storage-and-checkpoint-sidecar.md](phase-49-tensorboard-with-minio-event-storage-and-checkpoint-sidecar.md), [phase-50-nvidia-runtimeclass-for-linux-cuda.md](phase-50-nvidia-runtimeclass-for-linux-cuda.md), [phase-51-per-pod-resource-limits-and-right-sized-replicas-from-the-dh.md](phase-51-per-pod-resource-limits-and-right-sized-replicas-from-the-dh.md), [phase-52-project-the-durable-state-storeregistry-over-minio-buckets.md](phase-52-project-the-durable-state-storeregistry-over-minio-buckets.md), [phase-53-ha-platform-service-topology.md](phase-53-ha-platform-service-topology.md), [phase-54-jitml-service-entry-point-and-lifecycle-summary.md](phase-54-jitml-service-entry-point-and-lifecycle-summary.md), [phase-55-bootconfig-liveconfig-dhall-and-hot-reload-schema-surface.md](phase-55-bootconfig-liveconfig-dhall-and-hot-reload-schema-surface.md), [phase-56-healthz-readyz-metrics-and-structured-logging.md](phase-56-healthz-readyz-metrics-and-structured-logging.md), [phase-57-retrypolicy-and-service-error-surface.md](phase-57-retrypolicy-and-service-error-surface.md), [phase-58-at-least-once-pulsar-consumer-with-message-hash-deduplicatio.md](phase-58-at-least-once-pulsar-consumer-with-message-hash-deduplicatio.md), [phase-59-stateless-deployment-pod-anti-affinity-per-substrate-dhall.md](phase-59-stateless-deployment-pod-anti-affinity-per-substrate-dhall.md), [phase-60-typed-dhall-runconfig-and-bootconfig-mounted-worker-dispatch.md](phase-60-typed-dhall-runconfig-and-bootconfig-mounted-worker-dispatch.md), [phase-61-retire-tart-vm-lifecycle-from-the-daemon.md](phase-61-retire-tart-vm-lifecycle-from-the-daemon.md), [phase-62-reinstate-the-dhall-configured-build-vm-block-and-daemon-acq.md](phase-62-reinstate-the-dhall-configured-build-vm-block-and-daemon-acq.md), [phase-63-replace-daemon-build-vm-acquire-with-metal-bridge-acquire.md](phase-63-replace-daemon-build-vm-acquire-with-metal-bridge-acquire.md), [phase-64-workload-placement-planner-and-apple-host-workload-dispatch.md](phase-64-workload-placement-planner-and-apple-host-workload-dispatch.md), [phase-65-reflected-dhall-schema.md](phase-65-reflected-dhall-schema.md), [phase-66-coordinator-topic-algebra.md](phase-66-coordinator-topic-algebra.md), [phase-67-one-binary-engine-coordinator-webapp-role-model.md](phase-67-one-binary-engine-coordinator-webapp-role-model.md), [phase-68-reconcile-the-pulsar-topic-family-with-the-storeregistry.md](phase-68-reconcile-the-pulsar-topic-family-with-the-storeregistry.md), [phase-69-one-numerical-worker-per-kubernetes-node.md](phase-69-one-numerical-worker-per-kubernetes-node.md), [phase-70-fail-closed-mounted-worker-runconfig.md](phase-70-fail-closed-mounted-worker-runconfig.md), [phase-71-receipt-bound-delivery-and-total-settlement.md](phase-71-receipt-bound-delivery-and-total-settlement.md), [phase-72-layer-catalog.md](phase-72-layer-catalog.md), [phase-73-activations-real-and-complex.md](phase-73-activations-real-and-complex.md), [phase-74-spectral-frequency-domain-operations.md](phase-74-spectral-frequency-domain-operations.md), [phase-75-optimizers-and-schedulers.md](phase-75-optimizers-and-schedulers.md), [phase-76-loss-functions.md](phase-76-loss-functions.md), [phase-77-dhall-schemas-and-cross-type-audit.md](phase-77-dhall-schemas-and-cross-type-audit.md), [phase-78-kernelspec-cache-key-inputs-ffi-loader-surface.md](phase-78-kernelspec-cache-key-inputs-ffi-loader-surface.md), [phase-79-engine-abi-and-engines-module-skeleton.md](phase-79-engine-abi-and-engines-module-skeleton.md), [phase-80-linux-cpu-engine-and-onednn-codegen-driver.md](phase-80-linux-cpu-engine-and-onednn-codegen-driver.md), [phase-81-linux-cuda-engine-and-cuda-codegen-driver.md](phase-81-linux-cuda-engine-and-cuda-codegen-driver.md), [phase-82-apple-silicon-engine-metal-codegen-host-forwarding-scaffoldi.md](phase-82-apple-silicon-engine-metal-codegen-host-forwarding-scaffoldi.md), [phase-83-hardware-auto-tuning-within-the-determinism-contract.md](phase-83-hardware-auto-tuning-within-the-determinism-contract.md), [phase-84-haskell-owned-runtime-jit-source-generation.md](phase-84-haskell-owned-runtime-jit-source-generation.md), [phase-85-headless-apple-metal-jit-runtime-compilation-host-swift-buil.md](phase-85-headless-apple-metal-jit-runtime-compilation-host-swift-buil.md), [phase-86-compose-gpu-service-split.md](phase-86-compose-gpu-service-split.md), [phase-87-route-the-apple-swift-build-through-the-tart-vm.md](phase-87-route-the-apple-swift-build-through-the-tart-vm.md), [phase-88-fixed-host-metal-bridge-and-source-metadata-apple-cache.md](phase-88-fixed-host-metal-bridge-and-source-metadata-apple-cache.md), [phase-89-local-supervised-canonical-summaries.md](phase-89-local-supervised-canonical-summaries.md), [phase-90-jitml-train-local-cli-summary.md](phase-90-jitml-train-local-cli-summary.md), [phase-91-rl-catalog-hook-for-canonical-tests.md](phase-91-rl-catalog-hook-for-canonical-tests.md), [phase-92-rl-metadata-primitives.md](phase-92-rl-metadata-primitives.md), [phase-93-rl-cli-summaries-and-report-hooks.md](phase-93-rl-cli-summaries-and-report-hooks.md), [phase-94-rl-training-plan-surface.md](phase-94-rl-training-plan-surface.md), [phase-95-rlrunlifecycle-gadt-retrofit.md](phase-95-rlrunlifecycle-gadt-retrofit.md), [phase-96-ale-boundary-and-rom-policy.md](phase-96-ale-boundary-and-rom-policy.md), [phase-97-copyright-free-visual-rl-demo-environment.md](phase-97-copyright-free-visual-rl-demo-environment.md), [phase-98-sl-substrate-backed-training-real-eval.md](phase-98-sl-substrate-backed-training-real-eval.md), [phase-99-rl-framework-substrate-routing.md](phase-99-rl-framework-substrate-routing.md), [phase-100-no-caveat-sl-rl-framework-runtime.md](phase-100-no-caveat-sl-rl-framework-runtime.md), [phase-101-real-sl-loss-validation-driven-selection-and-convergence-per.md](phase-101-real-sl-loss-validation-driven-selection-and-convergence-per.md), [phase-102-fixed-budget-training-witness-and-inference-ineligible-parti.md](phase-102-fixed-budget-training-witness-and-inference-ineligible-parti.md), [phase-103-typed-fail-closed-rl-device-errors.md](phase-103-typed-fail-closed-rl-device-errors.md), [phase-104-validated-runplan-and-pure-contract-algebra.md](phase-104-validated-runplan-and-pure-contract-algebra.md), [phase-105-on-policy-algorithm-metadata.md](phase-105-on-policy-algorithm-metadata.md), [phase-106-off-policy-algorithm-metadata.md](phase-106-off-policy-algorithm-metadata.md), [phase-107-specialised-algorithm-metadata.md](phase-107-specialised-algorithm-metadata.md), [phase-108-local-rl-canonical-tests.md](phase-108-local-rl-canonical-tests.md), [phase-109-alphazero-connect-4-transcript-surface.md](phase-109-alphazero-connect-4-transcript-surface.md), [phase-110-connect-4-local-game-surface.md](phase-110-connect-4-local-game-surface.md), [phase-111-hyperparameter-tuning-sampler-scheduler-pruner.md](phase-111-hyperparameter-tuning-sampler-scheduler-pruner.md), [phase-112-copyright-free-rl-matrix-retargeting.md](phase-112-copyright-free-rl-matrix-retargeting.md), [phase-113-real-rl-eval-rollout-and-per-algorithm-on-device-rollouts.md](phase-113-real-rl-eval-rollout-and-per-algorithm-on-device-rollouts.md), [phase-114-real-mcts-tree-search-with-substrate-backed-leaf-evaluation.md](phase-114-real-mcts-tree-search-with-substrate-backed-leaf-evaluation.md), [phase-115-real-hyperparameter-tuning-objective-executor.md](phase-115-real-hyperparameter-tuning-objective-executor.md), [phase-116-no-caveat-rl-alphazero-and-tuning-runtime.md](phase-116-no-caveat-rl-alphazero-and-tuning-runtime.md), [phase-117-real-rl-convergence-performance-metrics-and-the-alphazero-ar.md](phase-117-real-rl-convergence-performance-metrics-and-the-alphazero-ar.md), [phase-118-all-rl-fixed-budget-convergence-metrics.md](phase-118-all-rl-fixed-budget-convergence-metrics.md), [phase-119-typed-tuning-resume-decode-failures.md](phase-119-typed-tuning-resume-decode-failures.md), [phase-120-tuning-override-and-worker-axis-fidelity.md](phase-120-tuning-override-and-worker-axis-fidelity.md), [phase-121-resolved-alphazero-and-tuning-plans.md](phase-121-resolved-alphazero-and-tuning-plans.md), [phase-122-storage-layout-and-split-blob-schema.md](phase-122-storage-layout-and-split-blob-schema.md), [phase-123-jmw1-wire-format-and-manifest-cbor.md](phase-123-jmw1-wire-format-and-manifest-cbor.md), [phase-124-bit-determinism-contract-and-retention-reconciler.md](phase-124-bit-determinism-contract-and-retention-reconciler.md), [phase-125-inference-only-read-path.md](phase-125-inference-only-read-path.md), [phase-126-remove-the-synthetic-inference-offset.md](phase-126-remove-the-synthetic-inference-offset.md), [phase-127-exact-v2-supervised-runtime-artifact.md](phase-127-exact-v2-supervised-runtime-artifact.md), [phase-128-async-work-inference-workflow-and-ready-readiness-gate.md](phase-128-async-work-inference-workflow-and-ready-readiness-gate.md), [phase-129-typed-retentionpolicy-replaces-the-lastn-5-literal.md](phase-129-typed-retentionpolicy-replaces-the-lastn-5-literal.md), [phase-130-real-trained-demo-checkpoints-delete-the-synthetic-weight-ra.md](phase-130-real-trained-demo-checkpoints-delete-the-synthetic-weight-ra.md), [phase-131-inference-eligible-checkpoints-and-convergence-statistics.md](phase-131-inference-eligible-checkpoints-and-convergence-statistics.md), [phase-132-typed-checkpoint-object-key-validation.md](phase-132-typed-checkpoint-object-key-validation.md), [phase-133-persisted-checkpoint-proof-admission.md](phase-133-persisted-checkpoint-proof-admission.md), [phase-134-minimal-purescript-application-scaffold.md](phase-134-minimal-purescript-application-scaffold.md), [phase-135-browser-contract-adts-and-local-contract-rendering.md](phase-135-browser-contract-adts-and-local-contract-rendering.md), [phase-136-jitml-lint-purescript-generated-contract-smoke-target.md](phase-136-jitml-lint-purescript-generated-contract-smoke-target.md), [phase-137-interactive-endpoint-contract-surface.md](phase-137-interactive-endpoint-contract-surface.md), [phase-138-webapp-route-and-deployment-surface.md](phase-138-webapp-route-and-deployment-surface.md), [phase-139-playwright-e2e-suite.md](phase-139-playwright-e2e-suite.md), [phase-140-spa-portals-home-and-shared-header.md](phase-140-spa-portals-home-and-shared-header.md), [phase-141-demo-endpoints-render-real-substrate-output.md](phase-141-demo-endpoints-render-real-substrate-output.md), [phase-142-full-interactive-demo-surface.md](phase-142-full-interactive-demo-surface.md), [phase-143-webapp-role-and-websocket-driven-inference-panels.md](phase-143-webapp-role-and-websocket-driven-inference-panels.md), [phase-144-all-model-trained-artifact-ui-and-admin-navigation.md](phase-144-all-model-trained-artifact-ui-and-admin-navigation.md), [phase-145-jitml-unit-stanza.md](phase-145-jitml-unit-stanza.md), [phase-146-jitml-integration-stanza-subprocess-boundary-determinism.md](phase-146-jitml-integration-stanza-subprocess-boundary-determinism.md), [phase-147-jitml-sl-canonicals-stanza.md](phase-147-jitml-sl-canonicals-stanza.md), [phase-148-jitml-rl-canonicals-stanza.md](phase-148-jitml-rl-canonicals-stanza.md), [phase-149-jitml-hyperparameter-stanza.md](phase-149-jitml-hyperparameter-stanza.md), [phase-150-jitml-cross-backend-stanza.md](phase-150-jitml-cross-backend-stanza.md), [phase-151-jitml-daemon-lifecycle-stanza.md](phase-151-jitml-daemon-lifecycle-stanza.md), [phase-152-jitml-e2e-stanza-and-live-plan-orchestrator.md](phase-152-jitml-e2e-stanza-and-live-plan-orchestrator.md), [phase-153-jitml-test-all-orchestrator-and-report-card.md](phase-153-jitml-test-all-orchestrator-and-report-card.md), [phase-154-substrate-partitioned-test-lanes-remove-the-cross-substrate.md](phase-154-substrate-partitioned-test-lanes-remove-the-cross-substrate.md), [phase-155-dry-real-workflow-matrix-fail-closed.md](phase-155-dry-real-workflow-matrix-fail-closed.md), [phase-156-live-job-failure-observation-and-apple-placement-assertions.md](phase-156-live-job-failure-observation-and-apple-placement-assertions.md), [phase-157-playwright-no-caveat-e2e-matrix.md](phase-157-playwright-no-caveat-e2e-matrix.md), [phase-158-common-shape-workflow-topic-algebra-and-websocket-coverage.md](phase-158-common-shape-workflow-topic-algebra-and-websocket-coverage.md), [phase-159-per-model-integration-and-e2e-matrix.md](phase-159-per-model-integration-and-e2e-matrix.md), [phase-160-functional-core-live-workflow-interpreter.md](phase-160-functional-core-live-workflow-interpreter.md), [phase-161-full-canonical-model-matrix-runtime.md](phase-161-full-canonical-model-matrix-runtime.md), [phase-162-re-attest-the-no-caveat-runtime-with-real-losses-metrics.md](phase-162-re-attest-the-no-caveat-runtime-with-real-losses-metrics.md), [phase-163-fixed-budget-all-model-runtime-gate-linux-cpu.md](phase-163-fixed-budget-all-model-runtime-gate-linux-cpu.md), [phase-164-full-workflow-control-surface.md](phase-164-full-workflow-control-surface.md), [phase-165-playwright-no-caveat-product-matrix.md](phase-165-playwright-no-caveat-product-matrix.md), [phase-166-real-demo-inference-full-width-multi-layer-forward-real-inpu.md](phase-166-real-demo-inference-full-width-multi-layer-forward-real-inpu.md), [phase-167-all-model-browser-and-playwright-trained-artifact-matrix.md](phase-167-all-model-browser-and-playwright-trained-artifact-matrix.md), [phase-168-ephemeral-kind-helm-rollout.md](phase-168-ephemeral-kind-helm-rollout.md), [phase-169-live-capability-class-validation-minio-pulsar-harbor.md](phase-169-live-capability-class-validation-minio-pulsar-harbor.md), [phase-170-daemon-training-rl-tune-handlers-on-live-broker.md](phase-170-daemon-training-rl-tune-handlers-on-live-broker.md), [phase-171-live-sl-training-e2e-with-real-datasets.md](phase-171-live-sl-training-e2e-with-real-datasets.md), [phase-172-real-rl-environment-simulators-and-daemon-env-loop.md](phase-172-real-rl-environment-simulators-and-daemon-env-loop.md), [phase-173-live-rl-training-e2e-with-statistical-convergence-assertions.md](phase-173-live-rl-training-e2e-with-statistical-convergence-assertions.md), [phase-174-live-minio-checkpoint-round-trip-and-retention.md](phase-174-live-minio-checkpoint-round-trip-and-retention.md), [phase-175-real-cuda-rl-algorithm-losses-through-jit-engine.md](phase-175-real-cuda-rl-algorithm-losses-through-jit-engine.md), [phase-176-alphazero-with-real-network-priors.md](phase-176-alphazero-with-real-network-priors.md), [phase-177-live-tuning-sweep-with-minio-trial-persistence.md](phase-177-live-tuning-sweep-with-minio-trial-persistence.md), [phase-178-cuda-and-linux-cpu-production-weight-loading.md](phase-178-cuda-and-linux-cpu-production-weight-loading.md), [phase-179-live-jitml-inference-run-and-legacy-replay-helper.md](phase-179-live-jitml-inference-run-and-legacy-replay-helper.md), [phase-180-live-api-ws-websocket-proxy-and-compiled-halogen-bundle.md](phase-180-live-api-ws-websocket-proxy-and-compiled-halogen-bundle.md), [phase-181-live-playwright-on-demo-edge-route.md](phase-181-live-playwright-on-demo-edge-route.md), [phase-182-linux-cpu-full-tensor-benchmark-payloads-and-first-cache-mis.md](phase-182-linux-cpu-full-tensor-benchmark-payloads-and-first-cache-mis.md), [phase-183-re-validate-the-linux-cuda-lane-runs-for-real-with-the-skip.md](phase-183-re-validate-the-linux-cuda-lane-runs-for-real-with-the-skip.md), [phase-184-live-linux-cpu-exercise-of-the-reopened-workflows.md](phase-184-live-linux-cpu-exercise-of-the-reopened-workflows.md), [phase-185-live-linux-cuda-exercise-of-the-reopened-workflows.md](phase-185-live-linux-cuda-exercise-of-the-reopened-workflows.md), [phase-186-live-cluster-closure-of-the-reopened-workflows.md](phase-186-live-cluster-closure-of-the-reopened-workflows.md), [phase-187-linux-no-caveat-runtime-and-browser-lane.md](phase-187-linux-no-caveat-runtime-and-browser-lane.md), [phase-188-linux-cuda-all-model-trained-artifact-lane.md](phase-188-linux-cuda-all-model-trained-artifact-lane.md), [phase-189-linux-cuda-ha-cluster-revalidation.md](phase-189-linux-cuda-ha-cluster-revalidation.md), [phase-190-host-swift-toolchain-and-first-cache-miss-headless-build.md](phase-190-host-swift-toolchain-and-first-cache-miss-headless-build.md), [phase-191-metal-ffi-loading-and-host-kernel-launch.md](phase-191-metal-ffi-loading-and-host-kernel-launch.md), [phase-192-metal-benchmark-candidate-runner-live-execution.md](phase-192-metal-benchmark-candidate-runner-live-execution.md), [phase-193-apple-host-cluster-pulsar-rpc-live-flow.md](phase-193-apple-host-cluster-pulsar-rpc-live-flow.md), [phase-194-apple-metal-production-weight-loading.md](phase-194-apple-metal-production-weight-loading.md), [phase-195-re-validate-the-apple-silicon-lane-runs-for-real-with-the-sk.md](phase-195-re-validate-the-apple-silicon-lane-runs-for-real-with-the-sk.md), [phase-196-re-validate-the-apple-silicon-lane-through-the-tart-vm-built.md](phase-196-re-validate-the-apple-silicon-lane-through-the-tart-vm-built.md), [phase-197-retired-vm-path-apple-silicon-workflow-attempt.md](phase-197-retired-vm-path-apple-silicon-workflow-attempt.md), [phase-198-live-fixed-bridge-apple-silicon-workflow-closure.md](phase-198-live-fixed-bridge-apple-silicon-workflow-closure.md), [phase-199-live-apple-host-resident-workload-closure.md](phase-199-live-apple-host-resident-workload-closure.md), [phase-200-apple-no-caveat-runtime-and-browser-lane.md](phase-200-apple-no-caveat-runtime-and-browser-lane.md), [phase-201-apple-silicon-all-model-trained-artifact-lane.md](phase-201-apple-silicon-all-model-trained-artifact-lane.md), [phase-202-apple-silicon-ha-cluster-revalidation.md](phase-202-apple-silicon-ha-cluster-revalidation.md), [phase-203-cross-substrate-cohort-runs-and-in-code-tolerance-bands.md](phase-203-cross-substrate-cohort-runs-and-in-code-tolerance-bands.md), [phase-204-live-jitml-test-all-report-card-with-measured-metrics.md](phase-204-live-jitml-test-all-report-card-with-measured-metrics.md), [phase-205-empty-legacy-ledger-and-final-handoff.md](phase-205-empty-legacy-ledger-and-final-handoff.md), [phase-206-remove-the-cross-substrate-parity-surface-reframe-the-determ.md](phase-206-remove-the-cross-substrate-parity-surface-reframe-the-determ.md), [phase-207-cross-substrate-real-workflow-confirmation.md](phase-207-cross-substrate-real-workflow-confirmation.md), [phase-208-real-workflow-ledger-walk-down-and-final-handoff.md](phase-208-real-workflow-ledger-walk-down-and-final-handoff.md), [phase-209-apple-placement-ledger-walk-down-and-final-handoff.md](phase-209-apple-placement-ledger-walk-down-and-final-handoff.md), [phase-210-expanded-no-caveat-report-card-and-ledger-handoff.md](phase-210-expanded-no-caveat-report-card-and-ledger-handoff.md), [phase-211-expanded-all-model-lane-fragment-handoff.md](phase-211-expanded-all-model-lane-fragment-handoff.md), [phase-212-ha-topology-aggregation.md](phase-212-ha-topology-aggregation.md), [phase-213-three-substrate-no-caveat-handoff.md](phase-213-three-substrate-no-caveat-handoff.md), [phase-214-re-aggregate-the-no-caveat-handoff-after-the-durable-state-d.md](phase-214-re-aggregate-the-no-caveat-handoff-after-the-durable-state-d.md), [phase-215-re-aggregate-the-no-caveat-handoff-after-the-real-sl-rl-chai.md](phase-215-re-aggregate-the-no-caveat-handoff-after-the-real-sl-rl-chai.md), [phase-216-re-aggregate-after-fixed-budget-all-model-closure.md](phase-216-re-aggregate-after-fixed-budget-all-model-closure.md), [phase-217-ha-topology-product-handoff.md](phase-217-ha-topology-product-handoff.md), [phase-218-re-aggregate-after-typed-failure-and-docs-governance-remedia.md](phase-218-re-aggregate-after-typed-failure-and-docs-governance-remedia.md), [phase-219-re-aggregate-after-real-cluster-tuning-runconfig-remediation.md](phase-219-re-aggregate-after-real-cluster-tuning-runconfig-remediation.md), [phase-220-product-matrix-authority.md](phase-220-product-matrix-authority.md), [phase-221-phase-status-registry.md](phase-221-phase-status-registry.md), [phase-222-status-truth-enforcement.md](phase-222-status-truth-enforcement.md), [phase-223-product-registry-plan-and-admitted-evidence-projection.md](phase-223-product-registry-plan-and-admitted-evidence-projection.md), [phase-224-remove-fossils.md](phase-224-remove-fossils.md), [phase-225-scaffold-lint-reachability.md](phase-225-scaffold-lint-reachability.md), [phase-226-non-fabricable-training-evidence.md](phase-226-non-fabricable-training-evidence.md), [phase-227-type-state-pipeline-haskell.md](phase-227-type-state-pipeline-haskell.md), [phase-228-dhall-boundary-fail-closed-decode.md](phase-228-dhall-boundary-fail-closed-decode.md), [phase-229-phase-specific-product-evidence-payloads.md](phase-229-phase-specific-product-evidence-payloads.md), [phase-230-matrix-parity.md](phase-230-matrix-parity.md), [phase-231-per-row-runnable-dhall.md](phase-231-per-row-runnable-dhall.md), [phase-232-read-time-dataset-sha.md](phase-232-read-time-dataset-sha.md), [phase-233-typed-layer-ir-reverse-mode-autodiff.md](phase-233-typed-layer-ir-reverse-mode-autodiff.md), [phase-234-onednn-layer-kernels-for-training.md](phase-234-onednn-layer-kernels-for-training.md), [phase-235-one-self-describing-checkpoint-envelope.md](phase-235-one-self-describing-checkpoint-envelope.md), [phase-240-layer-graph-checkpoints-inference.md](phase-240-layer-graph-checkpoints-inference.md), [phase-241-onednn-device-training-kernels-for-correct-operators.md](phase-241-onednn-device-training-kernels-for-correct-operators.md), [phase-242-literal-architectures-dense-mlp-lenet.md](phase-242-literal-architectures-dense-mlp-lenet.md), [phase-243-literal-architectures-resnet-family.md](phase-243-literal-architectures-resnet-family.md), [phase-244-literal-architectures-vision-transformer.md](phase-244-literal-architectures-vision-transformer.md), [phase-245-convergence-and-evidence.md](phase-245-convergence-and-evidence.md), [phase-246-completedtraining-sl-manifests.md](phase-246-completedtraining-sl-manifests.md), [phase-247-real-environments.md](phase-247-real-environments.md), [phase-248-distinct-algorithms.md](phase-248-distinct-algorithms.md), [phase-249-per-row-convergence-and-evidence.md](phase-249-per-row-convergence-and-evidence.md), [phase-250-typed-rl-cohort-and-action-domain-compatibility.md](phase-250-typed-rl-cohort-and-action-domain-compatibility.md), [phase-251-trainingplan-evaluationplan-compiler-and-trainer-migration.md](phase-251-trainingplan-evaluationplan-compiler-and-trainer-migration.md), [phase-252-typed-measured-counters-and-evidence-separation.md](phase-252-typed-measured-counters-and-evidence-separation.md), [phase-253-per-game-self-play.md](phase-253-per-game-self-play.md), [phase-254-arena-convergence-evidence.md](phase-254-arena-convergence-evidence.md), [phase-255-train-and-publish-artifact-selectors.md](phase-255-train-and-publish-artifact-selectors.md), [phase-256-row-specific-renderers.md](phase-256-row-specific-renderers.md), [phase-257-browser-fail-closed.md](phase-257-browser-fail-closed.md), [phase-258-row-keyed-integration-matrix.md](phase-258-row-keyed-integration-matrix.md), [phase-259-row-complete-playwright.md](phase-259-row-complete-playwright.md), [phase-260-linux-cpu-report-card.md](phase-260-linux-cpu-report-card.md), [phase-261-contract-driven-live-execution-integration-journal.md](phase-261-contract-driven-live-execution-integration-journal.md), [phase-262-contract-driven-live-execution-browser-and-playwright.md](phase-262-contract-driven-live-execution-browser-and-playwright.md), [phase-263-contract-driven-live-execution-fragment-issuance.md](phase-263-contract-driven-live-execution-fragment-issuance.md), [phase-264-real-cudnn-cublas-kernels.md](phase-264-real-cudnn-cublas-kernels.md), [phase-265-cuda-row-device-evidence.md](phase-265-cuda-row-device-evidence.md), [phase-266-cuda-integration-e2e-and-attestation.md](phase-266-cuda-integration-e2e-and-attestation.md), [phase-267-gpu-performance-and-persistent-device-buffers.md](phase-267-gpu-performance-and-persistent-device-buffers.md), [phase-268-contract-driven-cuda-lane-revalidation.md](phase-268-contract-driven-cuda-lane-revalidation.md), [phase-270-real-metal-kernels.md](phase-270-real-metal-kernels.md), [phase-271-metal-row-device-evidence.md](phase-271-metal-row-device-evidence.md), [phase-272-apple-integration-e2e-and-attestation.md](phase-272-apple-integration-e2e-and-attestation.md), [phase-273-contract-driven-apple-lane-revalidation.md](phase-273-contract-driven-apple-lane-revalidation.md), [phase-274-attestation-join.md](phase-274-attestation-join.md), [phase-275-no-caveat-closure-guard.md](phase-275-no-caveat-closure-guard.md), [phase-276-journal-derived-product-aggregation.md](phase-276-journal-derived-product-aggregation.md), [phase-277-negative-control-suite.md](phase-277-negative-control-suite.md), [phase-278-external-bars-no-self-referential-gate-lint-and-exact-served.md](phase-278-external-bars-no-self-referential-gate-lint-and-exact-served.md), [phase-279-measured-declared-type-split-behavioral-scaffold-lint.md](phase-279-measured-declared-type-split-behavioral-scaffold-lint.md), [phase-280-runcontract-negative-controls-request-and-event-fixtures.md](phase-280-runcontract-negative-controls-request-and-event-fixtures.md), [phase-281-runcontract-negative-controls-journal-fixtures-and-reducer-p.md](phase-281-runcontract-negative-controls-journal-fixtures-and-reducer-p.md), [phase-282-runcontract-negative-controls-lifecycle-and-per-row-registra.md](phase-282-runcontract-negative-controls-lifecycle-and-per-row-registra.md), [phase-283-per-model-measured-convergence.md](phase-283-per-model-measured-convergence.md), [phase-284-inference-performance-determinism.md](phase-284-inference-performance-determinism.md), [phase-285-contract-driven-per-model-evidence.md](phase-285-contract-driven-per-model-evidence.md), [phase-286-evidence-derived-closure-guard.md](phase-286-evidence-derived-closure-guard.md), [phase-287-standing-adversarial-audit-thin-plan.md](phase-287-standing-adversarial-audit-thin-plan.md), [phase-288-journal-derived-status-registry.md](phase-288-journal-derived-status-registry.md), [phase-289-evidence-typed-report-measurements.md](phase-289-evidence-typed-report-measurements.md)
**Generated sections**: none

> **Purpose**: Authoritative target component inventory for the jitML Haskell CLI, the
> three substrates, the bootstrap reconciler, the cluster substrate, the stateful
> platform services, the `jitml service` daemon, the numerical core, the JIT codegen
> drivers, the SL/RL/AlphaZero/tuning surfaces, the checkpoint format, the PureScript
> frontend, and the Cabal test stanzas.

**Current implementation work**: Sprint 304.1 implements separately typed A2C RMSProp with a fixed 0.5 mean-gradient norm bound. Source `7f065da1…` passed the all-component warning-as-error build, 25 owned controls, 142 shared controls, four canonical controls and actual A2C/LunarLander publication/physical replay (whole-five median and fixed served seed `259.2811`, floor `140`). Complete sprint and candidate-source inventory/status/quality acceptance remain open; the 290.3 source boundary requires fresh source-bound evidence. The next implementation separately versions the KeyDoorGrid first-visit/fade and mountain-car entropy trials, and registers the complete four-gate readiness conjunction. Its build and actual-row acceptance are pending. All prior results below retain their original source. No prototype is qualification or phase closure.

**Current candidate validation**: Last validated candidate `2d24fcd3…` passed the full warning-as-error build and lossless inventory capture (7,500 actual cases across ten stanzas). Phases 290–303 passed owned controls, typed status, unchanged-source full quality and final documentation. The typed frontier is 304.1. Both affected supervised rows passed all five prescribed outcomes and exact Store/serving replay on this candidate; this is engineering readiness, not sealed qualification. Earlier failures and other-source receipts retain their actual scopes.
[Sprint 304.1](phase-304-rl-readiness.md#sprint-3041-on-policy-failure-cohort)
retains direct Linux CPU publication passes for PPO and MaskablePPO KeyDoorGrid.
Three unresolved on-policy rows and the full readiness gate remain open.
The `c8853c51…` records retain nine passing Phase 305 controls and 24 passing
Phase 306 controls at their original source and scope.

## Current execution authority

The [ordered plan](ordered-execution-plan.md) defines current phases290–338;
[ownership transfers](ordered-plan-transfers.md) preserve all prior unmet work.
Numerical dependencies point only backward;
earlier gates need no future implementation or evidence. Later phases preserve
completed contracts and reopen the earliest affected owner on a defect.
Every phase uses CPU plus at most one specific OS/device set. All engineering
precedes the320 shared freeze; later qualification/admission changes no source.
No implementation or hardware pass follows from this planning edit.

## Historical overview and component record

Everything below retains its original phase IDs, source and dated scope. Old
current-sounding status, dependency and launch statements are historical; use
the current index above. Component contracts remain useful where consistent
with current doctrine; ownership transfers do not erase promises or failures.

## Current Status

Current delivery state and execution order live in
[Closure Status](README.md#closure-status) and
[Validation Foundation Refactor](README.md#validation-foundation-refactor).
The refactor reopens the named foundations, scientific-readiness, campaign,
hardware-lane and aggregation owners; historical Done counts and first-owner
claims are not current execution authority. Source-based projection has not yet
implemented this target graph; Sprint `221.2` owns the transition.

The target separates durable process ownership, whole-host resource admission,
scientific readiness, atomic completed-row evidence and independent real-hardware
qualification. The canonical contracts are
[execution resources](../documents/engineering/execution_resources.md) and
[validation execution](../documents/engineering/validation_execution.md).
These are target obligations, not evidence that the implemented runner is safe
or a hardware lane qualified. The explicit named VM remains stopped at this
refactor's read-only runtime check. Root-entry/source/tool changes are deferred
to their owners; this change edits documentation only.

### Historical status narrative before the foundation refactor

The following narrative retains dated original scope and evidence. Its older
numerical ordering, CPU-idle guards, source stamps and current-sounding statuses
are historical, superseded by the linked current graph.


Current execution status is maintained in [README.md → Closure Status](README.md#closure-status).
The explicit Mac-local VM is `jitml`, **4 CPUs / 16 GiB RAM / 256 GiB disk**,
with separate operator start/stop steps and cluster-stopped engineering. The generic default VM and automatic startup entries are
retired; its separate Docker data disk and private OS/settings recovery copy
remain offline. Current-source normal/cold original-data readbacks, the single
ViT child and its genuine five-run production-path cohort/refinement/publication/
authenticated-reread diagnostic pass. The latter reaches the 4-GiB client ceiling
without OOM; accumulated full55 memory fit and complete CPU/Apple qualification
remain open. Original DATA also passes after the cohort.
The dated continuation narrative below retains each historical cutoff.

The 2026-10-22 continuation recreates native and container artifacts from a
checkout without prior local state. For Source `79bbe30b…`, Apple stage-0 doctor,
the supported native,
canonical container and Linux root builds, all test-stanza prebuilds, exact
image/root CLI comparisons, focused CPU regression/browser-plan gates and
unfiltered CPU negative/backend gates pass. Initial genuine CPU Ready and all
twelve uploads, complete dataset GET/bucket checks and original fixture
readbacks before down pass. The normal down attempt is interrupted and supplies
no pass. Docker's exit-event rejection is confirmed; its timestamp-order trigger
remains unproved. Controllers and original PV data are preserved; Ready recovery
and original-data readback pass. The strict preservation comparison remains
Failed on two Docker resource differences. A separate preparatory shutdown and
full selected-snapshot readback pass, leaving the cluster stopped before the
upgrade. The Docker **29.6.1** upgrade approved on **2026-10-24** is applied and
verified. The shared restart interrupted the unrelated validation, which returned
container exit **143**; no foreign preservation pass is claimed. Source `79bbe30b…`
CPU recovery passes actual Ready, pre-service restoration manifests and all
original-data readbacks. A subsequent supported down leaves the cluster stopped
with data retained; no complete Source `79bbe30b…` normal-cycle pass follows. Bootstrap's
permission-preservation repair is implemented: the old producer fails the metadata
counterexample, and the repaired producer passes **5 / 5** Linux projection
regressions plus **1 / 1** rollout renderer case. Four-file HLint and test-module
formatter checks pass;
native shared state was restored and verified before the supported native build
passed. The retained Source605 helper export identifies Source `576d3731…` with
**605 inputs** and confirms all **110** ordered CPU/Apple contract objects are
unchanged. Fresh scoped native controls pass **61 / 61**, the typed browser-plan
case passes **1 / 1**, and the full Metal backend lane passes **30 / 30**. The
post-gate native build state is preserved and verified. Four independently
assessed prospective criterion scopes are installed and production FILE-captured
as **60 files** with unchanged **15 / 6 / 15 / 16** artifact profiles. Prior
selections remain retained. The canonical successor build and independent image
adoption pass for `4c413561…`: all **605** source files, the selected **60-file**
set and whole installed/baked CLI match. The supported Linux root CLI build and
all **10** test-stanza prebuilds pass, with whole root/image CLI equality after
both builds. Independent review verifies the complete Linux transition and
preservation. Fresh CPU focused controls pass **61 / 61**, the typed browser-plan
case **1 / 1**, and unfiltered negative/backend gates **2,703 / 2,703** and
**43 / 43**; each returns `0` within its stated scope. At that earlier boundary, shared Cabal state is Linux;
native backup `2d4166f3…` remains preserved for restoration after terminal CPU work.
Supported Source `576d3731…` recovery completes with actual Ready, checked
pre-service restoration, all twelve original object and sentinel/message
readbacks, and the closing frame. Independent scoped recovery assessment passes;
the complete fresh normal cycle returns `0`, including public up, checked
restoration, original-data and fixture readbacks, and strict preservation with
all **11** checks true. Independent assessment accepts normal closure and A1's
public wrong-target refusal; A1's guardian `1`/result `false` from an immediate-exit
observer race remains literal. B's compensated STOPPING data/preservation and Ready recovery are accepted.
The material C-only case's strict patch witness, compensation, STOPPING data and
genuine Ready recovery, plus all three isolated snapshot component controls, are
independently accepted. Prior B observer nonpasses and the original C timing miss
remain literal. Current **02777** roots without
xattrs show no observed loss.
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

Approved `705610b2…`/`reg-ord1` is implemented. Linked public export returns `0`
for Source `9b90cf0f…`/**606 inputs**: exactly two California PlanId/report pairs
change across the CPU/Apple vectors and the other **108 / 110** objects stay exact.
Focused Linux groups **4 / 4**, **11 / 11**, **8 / 8**, six-file format/HLint and
supported root CLI build pass; retained engineering CLI is **234,010,400 bytes**,
`d35c826a…`. Helper compile/export pass with eight selected packages/GHC9.12.4.
Four fresh prospective review scopes are installed and production-FILE-captured:
**60 files / 8,641,074 bytes**, profiles **15 / 6 / 15 / 16**; old Source605's
**60** files remain retained. These reviews qualify no training; all four evidence
guards stay Pending and both lane journals remain absent.

Approved `reg-ord1` is bound to public Source `9b90cf0f…` / **606 inputs**,
current **60** prospective criterion files and image `7700205c…`. Image/adoption,
all **10** test-stanza prebuilds, whole CLI/libraries and coherent **183-unit**
Linux plan/configuration pass. Scoped CPU controls **61 / 61**, typed browser
**1 / 1**, unfiltered negatives **2,705 / 2,705** and backends **43 / 43** return
`0`. The inspected negative/backend and daemon records are adopted literally.
CPU-epoch guard `35e941eb…` retains its closed cutoff; subsequent native build
and Apple-record changes are recorded separately. Linux caller compilation returns `0` (`8553b5c6…`); it is uninvoked.

Source9b90 recovery UP, checked restoration and full original twelve-object/
fixture readback return `0`. Review `ca54c703…` accepts only that recovery and
specific protected-state/noninterference scope. Raw strict comparison **1**
retains the own demo alias/digest move and an unattributed Repertoire v66 container
departure; actor, mechanism and exit remain unknown. No whole-Docker or fresh
normal-cycle pass follows. Fresh owned normal down/snapshot/up, pre-service restoration and full twelve-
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
user takes the NVIDIA handoff after it finishes. Current progress is owned by
[Closure Status](README.md#closure-status).

The inventory documents the authoritative target end state and the present
checked-in implementation. Phase `261` has re-closed after retaining and
admitting its exact 55-row typed `linux-cpu` journal, and Phase `268` closed on
2026-09-12 after its real RTX 5090 lifecycle retained and admitted the
equivalent 55-row typed `linux-cuda` journal. Phase `273` re-closed on
2026-09-17 after its full Apple lifecycle retained and admitted the exact
55-row portable journal. Phase `276` closed the CPU-only journal aggregation:
`JitML.Test.ProductAggregation` refines the three pinned inputs and joins by
row identity; its **55-row / 165-cell** report passed **39 / 39** focused
adversarial tests and full live CPU integration **198 / 198**. See
[Phase 276 → Closure Evidence](phase-276-journal-derived-product-aggregation.md#closure-evidence).
The Phase `19`–`34` product-sprint checkpoint is
**62 Done / 1 Active / 0 Planned / 7 Blocked**, counted from the typed registry.
The exact open chain is
`278 → 279 → 280 → 281 → 282 → 285 → 288 → 289`.
Phase `279` is reopened Blocked under rule `C`: the source scanner still matches
fossil names rather than establishing output dependence on trained weights.
The [Phase 278 hardware handoff](phase-278-external-bars-no-self-referential-gate-lint-and-exact-served.md#linux-hardware-boundary)
records the earlier Linux host's RTX 3090 visibility and unavailable Apple
execution. The current Mac continuation supplies real Metal and Docker CPU
execution, while NVIDIA execution remains unavailable. On-policy final evaluation
and time-limit successor values now use the selected device; reset boundaries
stop GAE recursion. Earlier source-bound unit/backend and focused CPU TRPO
500 / Metal 497 results retain their original scopes, including physical and
Store readmission against the unchanged 400 bar. They do not close current-source
independent-anchor, complete-journal or final-gate obligations.
### Historical Checkpoint Notes

The following checkpoints retain their original source scopes. Current state
and open work remain owned by [Closure Status](README.md#closure-status) and
[Phase 278 current validation](phase-278-external-bars-no-self-referential-gate-lint-and-exact-served.md#current-partial-validation).

The shared local controls preserve original executable leaves and order. The
historical runtime checkpoint `b8e4f896…` / **416** inputs adds selected-device final scoring,
raw numerical observations and verified configured publication while preserving
compact SL. Actual private focused controls pass **99 / 99** units and **90 / 90**
negatives. Complete compiled inventories are **1,784 / 40 / 1,204 / 198 / 57 / 100**
in unit/SL/negative/Integration/Daemon/backend order; their enumeration is not a
standing or hardware pass. Actual complete CPU/Metal selected backends now pass
**42 / 42** and **29 / 29** (body **2.35 s / 62.86 s**; CLI **11.3584 s / 69.63995 s**),
with exact process/inventory proof and unpromoted producer candidates. No project
shared-library mapping was observed; core-library file hashes stayed exact. The older
`46a79d…` full negative pass and full-unit eighteen failures retain that source scope. Supported Apple build **0 / 588.30 s**
binds the prior 416-input native `bbd0e0…`; native generation **3** is the documented no-op
with unchanged `66236f…` contracts. Its original wrapper **125** and separate
classification remain retained. The private generated producer changes only
**42 RL PlanIds / 123 unchanged**, including all **33 SL** identities; compiled
report identities remain unchanged. Fresh frozen host-synchronized docs/check-code
pass **0 / 0** (**0.6908 s / 164.7476 s**), stderr empty. The original outer125
and literal private equality failure remain; only two ignored Spago files appear,
with timestamp-only differences in the same eighteen successful specs. The separate
classification preserves all other paths/bytes/modes. [Backend/quality evidence](attestations/phase278-20261015-mac-validation/runtime-receipts/first90-backend-quality-validation/README.md) and current exact
[source-bound evidence](attestations/phase278-20261015-mac-validation/runtime-receipts/first90-runtime-validation/README.md)
keep all scopes separate. [Closure Status](README.md#closure-status) and the
[prepared checkpoint](attestations/phase278-20261015-mac-validation/README.md#prepared-native-checkpoint)
retain historical `39547f58…` prepared/data APIs, private focused passes and
supported native `2dc13331…` build0/generation3. Fresh helper/sync and
container docs/quality pass, as do real CPU **42 / 42** and Metal **29 / 29**
backends on this source. [Current evidence](attestations/phase278-20261015-mac-validation/runtime-receipts/native-prepared-quality-backend-validation/README.md)
preserves the original quality wrapper125 and exact timestamp classification. The 514-input producer checkpoint supplies warning-free private compilation,
both 256-test focused scopes and actual fixed-five ARS/cartpole acquisition:
all five initial medians **8**, final medians **500**, ten matching replays and **48**-object
physical readback. [Producer evidence](attestations/phase278-20261015-mac-validation/runtime-receipts/native-rl-producer-high-validation/README.md)
retains exact source and authentic failures. Store-loaded replay, authenticated
qualification/publication, current complete journals and final standing gates
remain open. Earlier [codec/identity evidence](attestations/phase278-20261015-mac-validation/runtime-receipts/native-codec-identity-ownership-validation/README.md)
retains its494 scope; external guards remain binding.
The 514-input component checkpoint remains retained. Validated `59872c11…` /
**586** passes all four private stages: warning-free build/HLint, both **926**
scopes, legacy **1**, registry **13**, status **253** and docs. The reviewed
**110**-contract export and governed retention support controlled adoption of
**163** source/docs/review files, including **32** installed fixed review DATA
files. Supported native `cc5fa74c…`, fresh helper rebind/sync and supported CPU
CLI `4699e46f…` now bind this source. Four standalone helper compiles pass;
actual backend lanes pass CPU **42 / 42** and Apple **29 / 29**. The unfiltered
CPU negative gate fails **3 / 2,683**; its three reviewed fixture corrections
and their actual later-source rerun are recorded below. Prior failures retain their source scope.
Real bootstrap, datasets, five-run qualification, eleventh Store-loaded replay,
complete journals/registration and remaining daemon/quality gates are open.
[Phase 278](phase-278-external-bars-no-self-referential-gate-lint-and-exact-served.md#current-partial-validation)
owns exact evidence and [Closure Status](README.md#closure-status) owns status.

The retained validated code epoch is `53ab7f12…` / **586** after the three test-only fixture repairs; all
other **583** inputs remain byte-identical to the validated checkpoint. `53ab`-bound review DATA is
retained. The supported native build, explicit generated-doc no-op, fresh CPU synchronization and
incremental build pass. All **3** focused repaired cases, unfiltered CPU negatives **2,683 /
2,683**, CPU backends **42 / 42** and real Metal backends **29 / 29** pass on this source ([current
runtime evidence](attestations/phase278-20261015-mac-validation/runtime-receipts/source53ab-native-owned-gates-validation/README.md)). The original source59872 failures remain failed historical
evidence. Genuine qualification, complete journals/registration, owned daemon and remaining
docs/quality gates stay open. The later canonical image attempt **FAILED** with controlled exit **130** at the **4 GiB** availability floor before application COPY; endpoint guards pass, while a current image, bootstrap and qualification remain open ([image and engineering checkpoint](attestations/phase278-20261015-mac-validation/runtime-receipts/source53ab-image-engineering-validation/README.md)). The later cold-storage operation preserves the original paths through read-only HOST mirrors and retires one pilot holding plus all **27** frozen duplicate holdings; batch VM available bytes rise from **21,060,104,192** to **98,611,441,664** (**77,551,337,472**), with three real global full guards and fresh per-root recovery proofs ([cold-storage evidence](attestations/phase278-20261015-mac-validation/runtime-receipts/source53ab-cold-storage-validation/README.md)). This supplies no new image, bootstrap, training or qualification result.

Historical Source `4f593f2b…` / **586** passes unfiltered CPU negatives **2,683 / 2,683**, the complete CPU backend lane **42 / 42**, and real Metal backends **29 / 29**. Current bootstrap remains failed after a containerd metadata panic. Both node-local PV trees have verified archives and full Linux scratch restores, while nodes remain intact and platform writers are quiesced. Phase `278` owns the newly exposed state-preserving lifecycle repair from the historical Phase `28`/`43` surfaces before final-source qualification. Fresh CPU/Apple **55-row** qualification, authenticated journals/registration, current-worker admission, the unfiltered CPU daemon proof and final standing/quality gates remain open.
`53ab7f12…` and **578** remain byte-identical. The changes format constructor
patterns and review-fixture layouts, route unit diagnostics through the CLI output boundary, and move the
fixed criterion-review root to the Phase `278` attestation home with strict
source/lane/scope checks. The supported native build exits **0** (`Up to date`), with all **19** native pins unchanged; full canonical Fourmolu and HLint checks pass ([native/style evidence](attestations/phase278-20261015-mac-validation/runtime-receipts/source6ca-native-style-validation/README.md)). The canonical `53ab` image retry **FAILED** with ordinary
exit **1** in `jitml check-code`: **15** rendered findings represent **9** distinct
metadata, taxonomy, terminal-output and formatting failures. The frontend and
image do not complete. Its original four-service guard also fails because a
historical stopped Portal test container is absent; the three surviving running
services and protected bytes are unchanged, and the removal cause is unobserved.
The [failed image and intermediate static repairs](attestations/phase278-20261015-mac-validation/runtime-receipts/source53ab-image-failure-repair-validation/README.md)
remain distinct from passing runtime evidence. Those retained repairs bind
`be58a591…`; the current formatting and style checks have separate receipts. The metadata successor preserves
the original cold-storage evidence bytes. Historical review DATA relocation preserves all **64** original files / **1,448,988** bytes locally at the [historical home](attestations/phase278-20261015-mac-validation/criterion-review-history/quality-repair-20261017/README.md); only its summary remains versioned, and `documents/validation` is absent. The actual **110**-contract export matches both prior complete **55**-row sets; four independently selected current-source reviews now bind **32** installed DATA files, and one public four-scope FILE capture exits **0** with exact expected identities ([criterion DATA evidence](attestations/phase278-20261015-mac-validation/runtime-receipts/source6ca-criterion-data-validation/README.md)). Apple full55 helper compilation exits **0**, without acquisition. Current CPU rebind/synchronization/build and three helper compilations are accepted. Unfiltered CPU negatives **2,683 / 2,683**, CPU backends **42 / 42** and real Metal backends **29 / 29** pass on Source `6ca12a83…`. That batch stops at Docs **1** on **24** stale empty private directories; HOST has no `documents/validation` category. A separate continuation removes exactly those **24** empty directories and no files, then passes docs, `check-code` and three plan scans with empty finding arrays and Closure Status at **60** lines. The original Docs failure and failed observer preflight remain retained. The Dockerfile repair persists CUDA configuration and recopies the final CLI ([owned-gates evidence](attestations/phase278-20261015-mac-validation/runtime-receipts/source6ca-cpu-owned-gates-validation/README.md)). The subsequent canonical universal image build exits **0** on Source `6ca12a83…` / Gov**58**, including `check-code`; **611** frontend modules compile with **0** errors and two retained generated-code warnings. Immutable-image checks bind the installed/default/CUDA CLI bytes, full source and current/historical DATA; image-owned docs and diagnostic plan scans exit **0** ([canonical image evidence](attestations/phase278-20261015-mac-validation/runtime-receipts/source6ca-canonical-image-validation/README.md)). A retained image-owned CPU client selection and one real streamed image-save measurement exit **0**. Four parser fixtures preserve expected exits **0 / 1 / 1 / 1**; the real stream’s **50** retained command captures all exit **0**. The full stream measures **11,231,578,112** bytes and establishes a `b2e7…` config distinct from image-target/manifest `dbb4…`, without retaining a full archive ([image-save/capacity observations](attestations/phase278-20261015-mac-validation/runtime-receipts/source6ca-image-save-capacity-observations/README.md)). The first storage preflight fails **1** before size walks; fresh read-only inventory exits **0**. The logical comparison `T + 2P + 2U + 4 GiB` is **87,642,323,062** bytes versus observed VM availability **79,029,026,816** bytes; it is not a physical minimum/peak, sufficient bound, recovery estimate or capacity approval. Node-base/platform/runtime growth remains unsized; observed Kind nodes are **0**, with the node base and **18** platform tags absent. Later Gov**60** metadata is outside baked image58 docs. Its actual client projection completed, but Docs exits **1** on four wrapper headers; scans and `check-code` are NotRun in that failed receipt. The earlier ordering-assertion failure remains failed. A metadata-only header correction retains all four original README bytes, four original manifests and both runtime entries through explicit inverse maps. A separate Gov**61** client followup copies exactly **26** metadata files and passes docs, three diagnostic plan scans and `check-code`; all **18** retained command captures exit **0**, with Source `6ca12a83…` and protected domains preserved. This pass belongs to the writable client; the immutable image remains baked Gov**58**. An independently accepted **16**-root cold-storage batch finishes at exit **0** with **2** new verified mirrors, **14** reuses, and actual per-root HOST-only recovery before controlled retirement. The original pre-mirror attempt remains failed; both narrow controller corrections and all raw failures are retained. Separate post-cold capacity and publication facts are accepted. The independently reviewed monitored canonical CPU bootstrap command exits **0** after **97** rollout steps. Separate accepted Source `6ca12a83…` observations establish the CPU context, and the image-owned test-component build, current CLI/package rebind and three helper certifications pass. All **12** canonical dataset uploads and exact live SHA readback pass. The first ARS launch fails on its absent output parent. A corrected fresh launch retains all five original seeds **42..46** and **47** phase objects, but fails completed-checkpoint publication: the admitted canonical wire orders the same metrics differently from the prepared typed manifest, and the strict Store-mirror readback refuses it. Neither failure becomes a passing qualification. The separately reviewed three-file correction was applied as historical Source `31285ae2…` / **586**, with **3** changed inputs and **583** byte-identical. Preparation retains the canonical typed manifest decoded from its exact prepared wire, with pure and filesystem-Store regressions added. This source-application/archive scope alone establishes no compiler, test, style, image or runtime pass. [Source-transition evidence](attestations/phase278-20261015-mac-validation/runtime-receipts/source31285-checkpoint-transition-validation/README.md) retains this finite source-transition scope and the literal failed attempts. A separate Source `31285ae2…` native build exits **0** and generated-doc production returns the expected **3** no-change result. The first fresh helper link fails **1** on ENOSPC, with nine finally launches failing before child start; a later independent preservation diagnostic and fresh native helper compile/export pass. Both complete **55**-row contract sets remain exact. Four newly reviewed criterion scopes bind **42** installed DATA files, and one public four-scope FILE capture exits **0** with exact expected identities ([native and criterion evidence](attestations/phase278-20261015-mac-validation/runtime-receipts/source31285-criterion-validation/README.md)). A later targeted Source `31285ae2…` style preflight retains Fourmolu **100**, with HLint **0** and protected domains unchanged. Two separately captured formatter-only changes are applied as current Source `4f593f2b…` / **586**, with **584** other inputs unchanged and no criterion-provider change. The final three-file Fourmolu/HLint checks pass; a separate current native build exits **0** and generated-doc production returns its defined **3** no-change result. A fresh **110**-contract export exactly matches both prior complete **55**-row sets, and four new independent current-source criterion reviews are selected. Separate materialization and create-only installation each retain **19** actual zero command captures and install **42** exact new DATA files; one direct public four-scope FILE capture exits **0** with **3,664** stdout bytes and exact expected identities ([current-source criterion checkpoint](attestations/phase278-20261015-mac-validation/runtime-receipts/source4f593-criterion-validation/README.md)). A fresh post-cleanup Source `4f593f2b…` / **586** identity preflight passes on HOST and the current CPU client, including CLI `df1173ac…`, selected review DATA, package files and three helpers. Current-worker rollout, current-source standing/live validation, fresh full **55-row** CPU and Apple qualification, authenticated journals/registration and the unfiltered CPU generic/daemon proof remain open.

Validation evidence lives in
[Phase 273 → Closure Evidence](phase-273-contract-driven-apple-lane-revalidation.md#closure-evidence).

### Historical Apple Validation Chronicle

Before the evidence-retention audit, Phase `273` closed after its **10 / 10**
stanza Apple lifecycle, authenticated **55 / 55** row journal, exact
committed-fragment comparator, and successful teardown. The historical Apple
validation chronology leading to that result follows.
Phase `272`'s final-source explicit
live Apple e2e gate is green; its final-source complete ten-stanza Apple lane is
still open after a user-interrupted attempt produced no terminal status, and the
remaining closure gates are still open. The clean-host Apple bootstrap and real
Metal daemon reached readiness after the formatter remediation and container
code-quality gate passed. The ensuing complete-lane rerun passed `jitml-unit`
but exited `1` in `jitml-integration`: the rebuilt cluster's canonical-dataset
inventory was empty, so live workflow and product assertions failed closed. The
continuation restored and focused-live-verified all twelve objects, returned the
four-consumer Metal daemon to readiness, and started a fresh complete lane. That
lane passed `jitml-unit`, completed the first five ProductScenario rows, and
reached `cifar10-resnet20` before it was intentionally interrupted at the user's
stop request without a terminal status. The lane, daemon, and Kind cluster are
stopped; this attempt is not closing evidence. The latest continuation rebuilt
the immutable image, passed all **111** bootstrap steps, restaged and
focused-live-verified all twelve objects, and restored the ready Metal daemon.
Its fresh complete lane passed `jitml-unit`, completed eight ProductScenario
rows, and reached `cifar10-vit` before the user's stop request. It was
intentionally interrupted without a terminal status; the lane, daemon, and Kind
cluster are stopped, and the attempt is not closing evidence. A fresh full-lane
rerun remained open. The final continuation used immutable image
`sha256:55975f2ec4db8eaf9dacee5b125ea1ed4dfb028c88a44b78a1ee232a1189ea6f`:
all **111** bootstrap steps passed, the exact twelve-object focused gate passed,
and the four-consumer real-Metal daemon reached readiness. Its fresh complete
lane passed `jitml-unit`, completed eight ProductScenario rows through
`cifar100-wide-resnet`, and reached `cifar10-vit` before the user's stop
request. The intentional interrupt produced terminal status `2`; the attempt is
not closing evidence. The lane and daemon are stopped, the Kind cluster is
deleted, and a fresh full-lane rerun remains open. The latest continuation used immutable image
`sha256:2365ac55ef5fc8accee708acba8243d95d6d8248b6a52a11d92ce19ec51f66d7`:
bootstrap passed all **111** steps, the exact twelve-object focused gate passed
**1 / 1** in 5.74 seconds, and the four-consumer real-Metal daemon reached
readiness. The fresh complete lane passed `jitml-unit`, completed eight
ProductScenario rows through `cifar100-wide-resnet`, and reached `cifar10-vit`.
The user's stop request intentionally interrupted it there with terminal status
`2`; it is not closing evidence. The lane and daemon are stopped, the Kind
cluster is deleted, and the complete ten-stanza rerun remains open. The final
continuation ran on immutable image
`sha256:d4094b5ac0a70b2aa7bf3748e987e48516b237394521cbf7c0effdbfd550f27e`:
the clean host build compiled **305 / 305** modules, bootstrap passed all
**111** steps, the exact twelve-object focused gate passed **1 / 1** in 5.72
seconds, and the four-consumer real-Metal daemon reached readiness. The fresh
complete lane passed `jitml-unit`; `jitml-integration` completed
the first eight ProductScenario rows through `cifar100-wide-resnet`, then
advanced to `cifar10-vit`. The user's stop request intentionally interrupted it
there with terminal status `2`; it is not closing evidence. The lane and daemon
are stopped, the Kind cluster is deleted, and the complete ten-stanza rerun
remains open. A subsequent continuation rebuilt immutable image
`sha256:e06058d13cdc208ab3f2625fad23319c8cc1b43dd203a5a76b97ad7da204c91e`
in 45m18s, completed all **111** rollout steps, passed the exact twelve-object
focused live gate **1 / 1** in 5.70 seconds, and restored the ready
four-consumer Metal daemon. The fresh complete lane passed `jitml-unit`;
`jitml-integration` completed all ten supervised ProductScenario rows,
including the 1h49m `cifar10-vit` and 1h12m `tiny-imagenet-resnet50` rows, plus
`PPO/cartpole`, `PPO/mountain-car`, and `PPO/acrobot`, then advanced to
`PPO/lunar-lander`. The user's stop request intentionally interrupted the lane
before that row returned; the wrapper recorded terminal status `2`, so neither
the partial integration stanza nor the invocation is closing evidence. The
lane and daemon are stopped, the Kind cluster is deleted, and a fresh
complete-lane rerun remains required. At the user's subsequent direction, work
resumed from the preserved Apple host build tree as the `resume7` lifecycle. It
ran from the same final source and exited `0`: all **55 / 55** ProductScenario
rows returned, the authenticated journal re-minted the exact committed
fragment, and all ten stanzas passed with `0` failed and `0` not-run in
116,396.918861 seconds. The standalone Apple backend gate passed **25 / 25** and
non-live e2e passed **30 / 30**. The final container documentation,
code-quality, and focused **6 / 6** phase-status gates passed; the aggregation
no-rerun scan inspected **20 / 20** mapped CPU-only validation blocks with **0**
accelerator invocations. Phase `272` is Done. Phase `273` subsequently closed
Done on 2026-09-08; Phase `268` has since retained the preceding CUDA
projection, and Phase `273` re-closed on 2026-09-17 with its retained Apple
journal. Phase `276` consumed all three inputs in its validated CPU-only join.

### Current Implementation

The current worktree carries the one-worker Kind topology, single-instance
platform, and profile-driven Engine count described in the affected rows below. The
target is one worker, one instance of every local platform role, and one Linux
Engine. Positive worker counts remain supported, with at-least-once Pulsar
delivery and at most one numerical worker per scope per node, but no explicit
multi-worker or node-failover acceptance lane.

The current checkpoint wire is the one self-describing
`RawCheckpointEnvelope` established by Phase `235`. Every checkpoint addresses
its exact outer bytes; the envelope carries a payload-variant tag, the raw
SHA-256 of the exact canonical body bytes, and those body bytes. The typed
`RawCheckpointBody` selects `RawWeightOnlyBody` for non-supervised rows or
`RawSupervisedGraphBody` for supervised rows. `checkpointWireVersion`,
`checkpointWireVersionV2`, and `RawCheckpointBodyV2` remain internal names for
the variant tags and supervised body DTO; they are not separate checkpoint
architectures. The frozen-V1 encoder/golden, legacy decoder cascade, dead V3
encoder, and parallel canonicalizer were deleted by Phase `235`.

The supervised-graph payload binds one physical `supervised.weights` JMW1 blob
to the trained typed graph. Its required closed origin is either the
authoritative ProductRow projection or
`RawGenericSupervisedExecutionOrigin(rowId, canonicalPlanTransport)`; the
generic composite requires origin row = payload row = canonical
problem/ProductRow and rebinds substrate, experiment, budget, and seed during
refinement. The addressed composite origin, not `PlanId` alone, binds canonical
row semantics, and generic identity cannot occupy a ProductRow experiment hash.
Opaque persisted-address admission uses `P1` to select and bind the exact
addressed envelope, requires exact `P2` equality, and independently fetches and
binds blobs afterward; known-address admission skips the pointer reads.
Candidate/completed writers and results are distinct, immutable create
conflicts adopt only exact byte identity, and Store is the lower persistence
layer consumed by Product Pipeline. Publisher eligibility and report evidence
require the exact re-admitted manifest address, projected
row/experiment/`PlanId`, and full completion identity. Supervised ProductRows
use the Product-origin supervised-graph payload. Canonical non-supervised
ProductRows use the weight-only payload only after Store verifies the exact
already-written trajectory, AlphaZero, or tuning-v2 transcript pointer;
generic/non-product weight-only payloads and supervised rows encoded as
weight-only cannot become Product completed evidence.

Canonical ProductRow classification now permutes only the complete training
partition once per one-based epoch. `JitML.SL.Architecture` draws one SplitMix
word per example from
`deriveSplitMixSeed (SplitMixSeed (fromIntegral clfSeed)) (fromIntegral epoch)`,
stable-sorts whole examples by `(word, originalIndex)`, and then forms the same
authoritative mini-batches. Validation/test ordering, example and batch
quantities, examples-processed evidence, and the trainer-owned update count do
not change; tuning retains its fixed-order exact-update path. The fresh
pre-permutation `cifar10-vit` current-image run used 16×16/four-token patches,
processed **5,000** examples, and measured `train_acc=0.199` /
`test_accuracy=0.173`. The same topology with deterministic permutation
measured `0.227` / `0.181`; the permuted 8×8/16-token diagnostic measured
`0.321` / `0.227`; the permuted 4×4/64-token diagnostic measured `0.308` /
`0.237`. Those four diagnostics remained below the unchanged **0.25** bar and
published no artifact. The 2026-07-19 then-current-source train-only RGB-normalized
4×4/64-token run then measured `train_loss=1.7352672695605809`,
`val_loss=2.024846793637071`, `train_acc=0.392`, and
`test_accuracy=0.266`, clearing the bar without changing the five-epoch,
1,000-training-example, batch-128, 5,000-example, 40-update plan. Its one-row
publisher reported **1** eligible row, **0** unsupported, and **0** errors and
wrote V2 manifest SHA-256
`8622315fa0bcf3ea969f8f8da065f09ec75948e2d415bd091aee171d8fdf4663`.
That artifact predates the phase-order algebra restoration and is diagnostic,
not the current literal graph. Sprint `10.6` closed on immutable descriptor
`sha256:0147b37fafd53c01669705a5723ce91482d0fd545da4b9da523df8dacc3e9ba8`.
The final frozen Sprint-`10.6` Mixer recipe used 2,000 training examples, five
epochs, batch size 128, 10,000 processed examples, 80 successful updates, and
learning rate `1.5e-3`. Its **156-step** reconcile, **11 / 11** then-current V2 publications,
focused pointer proof **1 / 1**, unit **711 / 711**, SL **36 / 36**, integration
**155 / 155**, negative controls **3 / 3**, model convergence **111 / 111**,
docs, code-quality, whitespace, and Rule-M gates all passed. That frozen
current-Mixer evidence was subsequently superseded by the closed typed-graph,
checkpoint, and literal-architecture work through Phases `233`–`246`; it
remains diagnostic rather than current architectural evidence.

Earlier structured process, receipt-bound delivery, resolved-plan, and refined
completion gates remain historical evidence for the surfaces they exercised;
they do not prove this reopened persisted-byte boundary. The current tree now
carries canonical traditional-RL `CompiledRlPlan` values and trainer-owned
opaque measured transition/update counters; Phase `252` closed Done after its
RL-canonical, unit, model-convergence, integration-build, documentation, and
code-quality gates passed. The post-test report
probes, the metadata-only convergence stanza, the pure-gate-only negative
controls, and the hand-maintained phase-status registry are replaced in the
worktree by Phases `289`, `285`, `280`–`282`, and `288`; their closure is blocked
behind Sprint `278.1`. See
[README.md → Closure Status](README.md#closure-status) and
[legacy-tracking-for-deletion.md → Pending Removal](legacy-tracking-for-deletion.md#pending-removal).

**Historical Sprint `3.7` evidence.** Its owner [43.1](phase-43-live-cluster-lifecycle-and-publication-truth.md#reopened-finding) was reopened after a status-truth regression and has been revalidated on Linux CPU. Exact retained-`linux-cpu` acceptance recovered the
published edge before mutation, reconciled the live stack, and then proved that
all **34** fully qualified topics returned exact `pulsar-admin topics stats`
objects after more than **60s**, with broker inactive-topic deletion disabled.
For each application tag, every Kind node target descriptor equalled the host
top-level OCI descriptor and every application Pod `imageID` equalled the
uniform node config digest. Only after live publication did the reconciler
write its schema/substrate/edge/fingerprint/image-descriptor stamp. A second
identical `cluster up` exited `3` without changing publication, stamp, edge,
Helm revisions, Pod identities, PVCs, nodes, node images, or broker state.

**Historical Sprint `12.16` evidence.** It closed on immutable descriptor
`sha256:6e0d57971bf8e6a7c996530a4b434a575237a570c745710f2a150a501da42aa0`,
Linux/amd64 manifest
`sha256:8c3c2bb3319b18e1b927cb5e73c88e8ffc55ff756806d7a8a795844975135899`,
and config
`sha256:d647ab711f7ff277121ac82390a6b4406cedd93c80422d86b3bf360d9bead432`.
Its canonical block passed unit **544 / 544**, integration **155 / 155**
including **18 / 18** Live, e2e Playwright **72 / 72** plus Haskell **29 /
29**, aggregate reporter invocations **11 / 11** with **11 Passed**, **0
Failed**, and **0 NotRun**, docs, and code quality. The aggregate stanza counts
were Playwright **72**, unit **544**, integration **155**, SL **31**, RL **40**,
hyperparameter **21**, backends **24**, daemon lifecycle **51**, e2e **29**,
negative controls **3**, and model convergence **111**. Independent checks
retained all **5 / 5** application Pods Ready with zero restarts, all **34**
topics, and zero scoped residue. The 2026-07-18 immutable-image publisher
diagnostic is also historical evidence only: it traversed all **55** rows with
**54 eligible**, **0 unsupported**, and **1** error, but the ten apparently
eligible supervised rows were generic V1 snapshots with no executable
supervised runtime payload. It therefore does not close Sprint `10.6`, `10.12`,
or any later ProductRow owner.

**Historical Sprint `12.16` diagnostic chronology (superseded by the closure
above).** The sprint was Active while its implementation accumulated the
shared live interpreter, exact supervised/RL evidence,
resource-scoped lifecycle, live Coordinator and Apple-host role behavior,
closed role-indexed daemon clients, event-bound keyed Stop receipts, dynamic
runtime consumers, inference batching, and journal-derived invocation results.
The warning-clean combined build, unit **535 / 535**, daemon lifecycle
**50 / 50**, and e2e **28 / 28** pre-gates are green. The first exact-budget
producer traversal replaced the original **55** rejected retained ProductRow
manifests but stopped at **53** eligible rows, two honest TRPO convergence
failures, and four AlphaZero manifests whose checkpoint step used sample count
instead of generation count. Subsequent AlphaZero and selective TRPO evidence
below supersedes those six first-pass failures. The AlphaZero writer now
uses completed generations on every production path. The current TRPO trainer
performs one actor trust-region step followed by **10** separate
value-head-only critic passes over configured minibatches per rollout. Every
critic minibatch recomputes its gradient at current critic parameters, threads
Adam at the TRPO-specific **0.001** learning rate, and cannot mutate actor
parameters; actor and critic counts are independent of PPO epochs. The actor
path gates strict improvement with exact categorical KL, uses policy Fisher
curvature, and rolls back failed searches. Its focused scope passes **17 / 17**,
the full `jitml-unit` stanza passes **517 / 517**, Fourmolu is clean for the
changed scope, and focused HLint reports no hints. The container
`jitml-rl-canonicals` lane with `JITML_SUBSTRATE=linux-cpu` passes **40 / 40**
in **225.43s**. The corrected immutable image
`jitml:local@sha256:30eb596380d9e939ae5bd5e0a87757d557576ef7a32614e156953057eba8b813`
passed embedded code quality and a **611 / 611**, zero-warning frontend build;
all five application pods are Ready with zero restarts on config image ID
`sha256:560d1b72153a6d8acdf232facc986089c3a0a7f178cfb85627c2e25b34a0253a`,
and retained publication/storage checks pass. Its exact no-publish
TRPO/CartPole run completed **1,228,800** transitions and scored **500.0** in
all **20** evaluation episodes, passing the unchanged **185** bar. Lunar Lander
completed **2,400,000** transitions and scored **271.16021982** in all **20**
evaluation episodes, passing the unchanged **155** bar. The installed publisher
then regenerated both rows with **2** eligible, **0** unsupported, and **0**
errors. Their focused artifact-refinement slice passes **2 / 2**, and each
row's local/live pointers and manifest content SHAs agree. The installed
immutable unfiltered publisher then traversed all **55** rows and exited `0`:
**55** rows, **55** eligible, **0** unsupported, and **0** errors, reproducing
the corrected TRPO and AlphaZero manifest SHAs. The exact
`integration.product` selection then passed **55 / 55** in **0.01s** and exited
`0`. The four-way verifier also exited `0` with `canonical_rows=55`,
`local_namespaces=55`, `live_namespaces=55`, `local_pointers=55`,
`live_pointers=55`, `local_manifests=55`, `live_manifests=55`,
`four_way_matches=55`, `missing=0`, `extra=0`, `duplicates=0`, and
`mismatches=0`. The first unfiltered integration rerun then failed closed at
the live supervised request: **5** epochs × **4,096** training examples with
**1,024** evaluation examples produced `test_accuracy=0.8935546875`, below the
unchanged **0.90** bar, so it could not mint `CompletedTraining` and timed out
incomplete. The test request now uses the existing registered
ProductRow/publisher MNIST schedule of **10** epochs × **7,000** training
examples with **1,000** evaluation examples; no bar changed. The focused live
`StartTraining` case passes **1 / 1** in **32.54s**, exits `0`, and cleans up.
The next full unfiltered integration pre-gate passed **140 / 144** before four
scoped failures: two inference cases exposed an under-capacity batch waiting
through its whole **25ms** captured handler/publication-entry window, the
duplicate-Start log selector included a still-creating training pod, and the
tiny Tune request measured
`best_objective=0.5` below the unchanged **1.0** target with **0.05** slack.
Sparse inference collection now closes after the smaller of **1ms** or one
tenth of the captured latency budget. The first admission captures an immutable
monotonic handler/publication-entry deadline: an undecided handler is cancelled
and every admitted receipt is Nacked at expiry, while the Engine refuses to
start a new publication at or after the same deadline. A decision already
returned is settled without a retroactive Nack. The shared deadline/policy
tests pass **6 / 6**, and the under-capacity, cancellation-settlement, and real
Node drain-race regressions are included in the green **31 / 31** Pulsar
transport scope; container Haskell lint is clean. Short-lived CLI
reply consumers now cancel and join, use a bounded cancellation-safe owned
DELETE, preserve normal and exceptional primary identity, and are covered by
**4 / 4** lifecycle regressions plus a live broker-inventory assertion. Their
replies require matching `callId` and experiment hash; live transport failures
remain `PulsarFailed`. Their supervisor is isolated in
`JitML.Service.InferenceReplyScope` with non-inlining entrypoints. A correlated
request is published only against an opaque `ReplyCursor`, minted from an
acknowledged Pulsar admin subscription CREATE and carrying both the request
topic and the reply-topic name, so publishing before the broker has created the
reply cursor — or naming a reply topic the subscription does not cover — is
unrepresentable; `ConsumerSessionConnected` is diagnostic and gates nothing.
Phase `262` owns that contract by transfer from Phase `71`. The first
immutable-image build exposed a binding GHC **2 GiB** heap-cap overflow in
`JitML.App` at module **251 / 261**; the extracted ordinary container build and
Haskell lint pass. The supported retry then completed all
**17 / 17** steps in **31m37s**, including both heap-capped App compiles,
embedded `check-code`, and PureScript **611 / 611** with zero warnings/errors;
its immutable index is `sha256:0d86d6db...32228d4`. Both shared tags now resolve
to config image `sha256:33fe6dd03a7d...79ce5` on all four retained nodes.
Sequential app rollouts converged with zero jitML restarts; namespace readiness,
public edge, **9 / 9** publication, and all **20** PVC identities remain green.
The scoped broker residue was gone with `jitml-engine` preserved at three
consumers and zero backlog, and workload Job/ConfigMap residue was empty. At
that checkpoint, rebuilt live proof remained open. A subsequent broker trace proved that the repaired
collection cutoff reached the handler but the inherited **25ms** absolute
window still caused an endless cold-path Nack loop. The checked-in operational
default is now a **5,000ms** captured handler/publication-entry deadline with
the same **1ms** collection cap. The focused source gate passes unit **535 /
535**, daemon lifecycle **50 / 50**, chart/materialization integration **2 /
2**, Haskell lint, and docs check. At that checkpoint the non-Live integration
enumeration was **125** and its unfiltered pre-gate remained open. Three Engines applied the
five-second value by SIGHUP without restarting; two exact unique-checkpoint
calls passed in **1.20s** and **1.14s**, with zero request backlog/unacked and
no retained reply cursor.
The retained-cluster/image reconciliation prerequisite is now closed by Sprint
`3.7`. The duplicate smoke uses the exact app-and-role daemon selector; its
structural case passes **1 / 1** and the direct live selector exits `0`. The
Tune fixture derives the registered TPE/ASHA/MedianPruner schedule (**128**
trials, seed **1729**, a **1000**-update ceiling allocated through measured
eta-derived rungs, parallelism **1**) without changing the
**1.0** target or **0.05** slack; its non-Live regression passes **1 / 1**.
At that checkpoint the unfiltered integration pre-gate, the six canonical
validation commands, and the three authorized Pending-Removal ledger moves
remained open, so Sprint `12.16` remained Active. The public-CLI
WorkflowMatrix is deliberately typed executable-outcome
coverage, while exact Apple forwarding/placement and duplicate-delivery checks
are deliberately scoped non-completion smokes outside the evidence interpreter.
The post-test report measurement probes are deleted in the worktree (Phase `289`); closure is blocked behind Sprint `278.1`.

The target chain is the functional-core / imperative-shell boundary specified
by [Typed Run Contract](../documents/engineering/run_contract.md): raw request →
validated `RunPlan` → running protocol → `CompletedRunEvidence`, with a
pure total `Contract` reducer and one resource-safe interpreter. Component rows
that contribute to product closure are complete only when their executed
journals show measured convergence and inference performance, their
production-path negative controls reject known fakes, and the Pending Removal
ledger is empty.

Historical closure evidence remains in the phase files and attestation files as
dated record. The 2026-06-28 `linux-cuda` HA attestation, the 2026-06-29
`apple-silicon` HA attestation, and the 2026-06-29 `linux-cpu` aggregation are
the HA evidence set that Sprint `18.6` consumes alongside the 2026-06-30
typed-failure/docs-governance re-aggregation.

Per-row component cells below describe current worktree state. A component row
is `✅ Done` only when every current Exit-Definition obligation that the row
contributes to is met in the worktree.

## Substrates

| Substrate | Identifier | Codegen | Container Shape | Daemon Topology | Status | Owning Phase |
|-----------|------------|---------|-----------------|-----------------|--------|--------------|
| Apple Silicon | `apple-silicon` | Haskell renders canonical MSL plus launch metadata, persists `./.build/jit/apple-silicon/<hash>.metal.json`, and calls a fixed host Metal bridge that invokes `MTLDevice.makeLibrary(source:options:)` with fast math disabled before dispatching on the host GPU. Core cache misses require `apple.metal-runtime` + `apple.metal-bridge`, not Tart, SwiftPM, full Xcode, the offline `metal` compiler, or keychain state. MLP forward/backward/batch kernels use the same fixed bridge ABI. | partial — cluster services in Kind; second `jitml service` runs host-native (Metal cannot be containerized) | two instances of one binary, distinguished by Dhall: one `Cluster + ForwardToHost` Coordinator/orchestrator and one `Host + SelfInference` Engine. The host consumes Training/RL/Tune starts through `training.host-command.apple-silicon`, `rl.host-command.apple-silicon`, and `tune.host-command.apple-silicon`, has `httpListener = None`, and uses Pulsar/MinIO only. | ✅ Fixed-bridge/runtime and host-forwarding surfaces remain Done. The Sprint `16.14` replicated-cluster run is historical evidence only; Phases `42`/`53` own the target one-worker/single-instance cluster and Phase `69` retains zero clustered Engines plus one host Engine. | [Phase 5](README.md#legacy-to-new-phase-map) / [Phase 7](README.md#legacy-to-new-phase-map) / [Phase 16](README.md#legacy-to-new-phase-map) / Phases 42, 53, 69 |
| Linux CPU | `linux-cpu` | generated libdnnl-linked oneDNN C++ source under `./.build/jit-src/linux-cpu/<hash>/`, plus local identity/reorder, reduction, dense/matmul, convolution, normalization, attention/matmul, and embedding/reorder compile/load/run through `JitML.Engines.Loader` and `JitML.Engines.Local` with exported `jitml_kernel_family_name` and `jitml_kernel_output_count` verification; local cache keys include `artifact-abi=<os>-<arch>` and `reduction-block=256` in the toolchain fingerprint; `JitML.Engines.CpuFeatures` probes AVX2/AVX-512 through typed subprocesses for the oneDNN micro-kernel knob; `JitML.Engines.OneDnnRuntime` probes `pkg-config`, readable oneDNN headers, and dynamic-linker `libdnnl` visibility through typed subprocesses; `jitml service` routes `linux-cpu` + `SelfInference` requests through `loadInferenceCheckpointWithWeights` and `runLinuxCpuWeightedCheckpointInference` after MinIO latest-pointer/manifest/weight loading | fully containerized target: `jitml:local` | one clustered `Cluster + SelfInference` Engine plus one non-compute Coordinator; Phase `69` makes the count profile-driven in every output | ✅ oneDNN runtime retained Done; 🔄 profile-driven Engine count Active | [Phase 7](README.md#legacy-to-new-phase-map) / Phase 69 |
| Linux CUDA | `linux-cuda` | generated CUDA C source under `./.build/jit-src/linux-cuda/<hash>/`; host SplitMix64 RNG surface, generated no-curand metadata, deterministic reduction source with no `atomicAdd`, generated host-callable `jitml_kernel(float*, const float*, size_t)` wrapper that allocates device buffers / launches / synchronizes / copies output back, generated family/output-count metadata symbols, guarded local CUDA loader in `JitML.Engines.CudaLocal`, `LocalCudaEngine` `HasEngine` dispatch, host reduction partial-count/finalization helpers, and typed CUDA runtime probes for `nvcc`, `nvidia-smi`, and dynamic-linker visibility; Phase `15` adds live per-family weighted CUDA bodies plus nvcc forward/backward MLP kernels, and Phase `29` routes generated Dense/MHA through cuBLAS and Conv2D/Conv3D/BatchNorm/LayerNorm through cuDNN on the product lane; the MLP CUDA seam keeps persistent device weight buffers during fixed-parameter phases, evicts cached buffers on allocation pressure, and uses per-weight batch-gradient kernels for CUDA throughput | fully containerized target: `jitml:local` (CUDA activates at runtime when scheduled to `runtimeClassName: nvidia`) | one profile-driven `Cluster + SelfInference` Engine plus one non-compute Coordinator, with scoped service/workload anti-affinity. Positive expansion remains expressible but is outside explicit multi-worker acceptance. | ✅ CUDA runtime/product and profile-driven Engine count Done; Sprint `29.5` remains Blocked in the later product chain. | [Phase 7](README.md#legacy-to-new-phase-map) / [Phase 15](README.md#legacy-to-new-phase-map) / [Phase 29](README.md#legacy-to-new-phase-map) / Phase 69 |

The `✅ Done` substrate cells retain their kernel/runtime meaning. They do not
assert closure of the reopened typed-evidence lanes: Sprint `29.5` re-emits the
`linux-cuda` lane as a contract journal, Sprint `30.4` does the same for
`apple-silicon`, and Sprint `31.3` joins those journals on `linux-cpu`.

A fourth substrate `linux-opencl` (Intel GPU) is admitted as a future extension and
is not in the current support matrix.

## Haskell CLI Surface

| Surface | Command | Purpose | Status | Owning Sprint |
|---------|---------|---------|--------|---------------|
| Bootstrap | `jitml bootstrap --apple-silicon\|--linux-cpu\|--linux-cuda` | Plan/Apply substrate bootstrap surface; non-dry-run apply is a live reconciler. It probes the exact Kind cluster and recovers its published edge before materialization or mutation, then runs `JitML.Bootstrap.liveExecutePhasedRollout` through typed `kind` / Helm / Docker build, explicit Kind image load, repo-owned manifest apply, role readiness, public-edge `/readyz`, and exact Pulsar-topic subprocesses with no process-environment gate. Publication is written only from measured live Helm, Engine/Coordinator, edge, image, and topic evidence. Repo-owned images are rebuilt when required; for each application tag, every node target descriptor must equal the host top-level OCI descriptor and every application Pod `imageID` must equal the uniform node config digest. Only a fully published convergence writes the reconcile stamp, and an exact retained match exits `3` without mutation. Phase `42` supplies the target one-worker Kind shape; Sprint `2.13`/`2.14` retain the authenticated third-party image paths. | 🔄 Target topology Active in Phase 42; Sprint `43.1` was revalidated on Linux CPU after the status-truth correction. | Phase 42; Sprints 2.1–2.14, 3.5–3.7 / Sprint 12.12 |
| Service daemon | `jitml service` | Retains the proven BootConfig/LiveConfig, endpoint, role, scoped placement, retry, deduplication, and at-least-once settlement surfaces. The consumer accepts an opaque typed subscription, yields receipt-bearing deliveries on one persistent connection, obtains one `Disposition` from the handler, and owns acknowledgement, negative acknowledgement, reconnect, and scoped cleanup. Strict decoded commands produce a non-empty indexed effect program or a decode failure; daemon readiness is derived from a closed runtime state rather than an independent Boolean. Sprint `12.16` completed live Coordinator reconciliation, namespace RBAC, operational readers, batching, and the Apple host registry. Phase `69` closed the profile-driven one-Engine Linux count. | ✅ Done. | Phase 69; Sprint `5.18`; closure Sprint `12.16` |
| Cluster lifecycle | `jitml cluster up`, `jitml cluster down`, `jitml cluster status`, `jitml cluster reset` | `up` retains the exact Kind/Helm, source/image, role, edge and topic readiness chain before publication; an exact retained match exits `3`. A whole-operation lease and shared exclusive claim serialize bootstrap/down/reset. Node-local `down` clears readiness, drains writers and verifies every registered node PV archive through scratch restoration before selecting a durable generation and deleting Kind. Fresh creation restores only into proved-empty roots before overlays/Helm; pending or unproven partial restores refuse reuse/down. `status` fails closed on invalid publication. Guarded reset invalidates selections before descriptor-scoped data cleanup. | 🔄 Sprint `43.1` was revalidated on Linux CPU after the status-truth correction; historical Sprint `3.7` evidence retains its original scope. | Sprint 3.7; Phase 278 |
| Train | `jitml train` | Retains staged-dataset SHA verification and substrate-backed training. Raw Dhall/CLI input refines to a positive, unit-indexed `SupervisedPlan`; that plan alone drives execution and event expectations, including execution of its one exact seed. Local generic experiment identity hashes the Dhall path plus canonical row/dataset/model, substrate, seed, and every epoch/training/evaluation/batch budget (therefore the derived update budget). Completion can enter checkpoint eligibility only after exact persisted-byte admission. | ✅ Resolved-plan transport, exact supervised-graph payload construction, and persisted-checkpoint admission are Done through Sprint `10.12` and Phases `235`–`240`. | Sprint `8.16` / Sprint `10.6` / Sprint `10.12`; Phases `235`–`240` |
| Eval | `jitml eval` | Current command accepts a checkpoint selector and prints a deterministic summary; deeper checkpoint-backed evaluation is not an Exit-Definition-owned surface beyond the inference read path | ✅ Done for current CLI surface | Sprint 8.2 |
| Tune | `jitml tune` | Retains real objective measurement, transcript persistence, promotion, and Apple/Linux placement. The hidden tuning plan contains positive trial, parallel-trial, promotion, and per-trial-update quantities, validated axes, and a `PlanId`; producer, worker, and exact completion reducer consume that same value. | ✅ Done in Sprint `9.17`: local, Linux worker, and Apple host routes consume the canonical resolved plan; `TuneRunConfig` contains only that transport, its identity, and the operational Pulsar endpoint. | Sprint `9.17` |
| RL lifecycle | `jitml rl train`, `jitml rl eval`, `jitml rl rollout`, `jitml rl alphazero self-play` | Retains the real trainer/device and environment catalog. A compiled training/evaluation plan separates environment-transition budget, per-environment rollout ticks, vector-environment count, evaluation episodes, and episode horizon; it intentionally has no heterogeneous planned optimizer-update field. Every traditional trainer returns opaque measured transition/update counters and one closed trained artifact containing a non-empty ordered `LearningCurve` plus an exact keyed `EvaluationSet`. Measured training transitions, not evaluation steps, supply checkpoint/completion progress. | ✅ Done through Phase `252`; the prescribed validation and documentation gates passed. | Phases `251` / `252` (generic boundary Sprint `8.16`) |
| CLI Dhall override surface | `jitml train --substrate <s> --seed <n>`, `jitml rl train --substrate <s> --seed <n>`, `jitml tune --sampler <s> --scheduler <s> --pruner <p> --trials <n> --parallelism <n>` | Parser and pure resolver surface: `JitML.Experiment.Overrides.applyOverrides` substitutes CLI values into the parsed experiment Dhall before validation; overrides act on the named axis only and never replace the whole record per [../README.md → Why this exists](../README.md#why-this-exists) pillar 2 and [../README.md → Hyperparameter tuning, first-class](../README.md#hyperparameter-tuning-first-class). Substrate-name parsing rejects bare `cpu` / `cuda` aliases; canonical identifiers `apple-silicon` / `linux-cpu` / `linux-cuda` only. Sprint `1.17` extends the same typed-parse discipline to remaining numeric CLI values such as `service --consume-once`, `rl rollout --seed`, and AlphaZero self-play budgets. Sprint `9.16` applies parsed tune overrides to actual local tune artifacts and worker selection before closure. | ✅ Done for parser/validation and tuning execution fidelity | Sprint 1.12 / Sprint 1.17 / Sprint 9.16 |
| Inference | `jitml inference run` | With a live publication, publishes a topology-derived `InferenceRequest` to the Engine and joins a correlated `InferenceResult`; the CLI does not compute. The retained request/reply cleanup and weighted runner hooks are validated. Engine dispatch consumes Store's opaque `AdmittedCompletedCheckpoint`, injects the one physical `supervised.weights` JMW1 blob into the admitted trained graph, and rejects a weight-only payload on the supervised path. Pointer selection verifies exact envelope bytes between exact `P1`/`P2` body reads, then binds blobs; known-address selection skips only the pointer reads. | ✅ Retained transport/runner evidence, strict supervised-graph reload, and persisted admission are Done through Sprints `10.6`/`10.12`/`12.16` and Phases `235`–`240`. | Sprint 10.4 / Sprint `10.6` / Sprint `10.12` / Sprint 15.12 / Sprint `12.16`; Phases `235`–`240` |
| Test runner | `jitml test all` / `jitml test <stanza>` | Runs the ten registered stanzas in the selected substrate lane. Each planned Cabal subprocess becomes `Passed`, `Failed`, or `NotRun`; suite status/count/duration derive from that append-only journal. Evidence-bearing Linux cluster scenarios run through scoped `runLiveWorkflow` and retain typed protocol, placement, workload-observation, delivery, diagnostics, cleanup, and completion events. WorkflowMatrix cells retain typed public-CLI process outcomes, and exact Apple forwarding/dedup checks are non-completion transport/placement smokes. ProductRow report admission ultimately consumes exact persisted checkpoint evidence for each row and lane; declaration-only rows cannot render as completed. | ✅ Historical Sprint `12.16` runner evidence is retained; ✅ Sprint `19.4`'s exact publisher/report gate and Phase `252` validation are Done. Generic `--live` secondary probes remain owned by Blocked Sprint `34.3`. | Sprint `1.18` / Sprint `12.16` / Sprint `19.4` / Phase `252` / Sprint `34.3` |
| Lint stack | `jitml lint files\|docs\|proto\|chart\|haskell\|purescript\|all` | In-repo hygiene, config, forbidden-path, generated-doc, chart-shape, forbidden-primitive, static-JIT-artifact, ProductTruth scaffold/reachability, Fourmolu, HLint, and `cabal format` checks are implemented and execute only inside `jitml:local`; host lint execution fails before linting rather than discovering or bootstrapping style tools | ✅ Done | Sprint 1.4 / Sprint 20.2 |
| Docs generation | `jitml docs check` / `jitml docs generate` | Paired generated-section check and write per the `GeneratedSectionRule` registry | ✅ Done | Sprint 1.3 |
| Command introspection | `jitml commands [--tree\|--json]` | Flat list, tree rendering, or JSON command schema from the `CommandSpec` registry | ✅ Done | Sprint 1.2 |
| Focused help | `jitml help <subcommand>` | Equivalent to `<subcommand> --help`; same renderer | ✅ Done | Sprint 1.2 |
| Code quality gate | `jitml check-code` | Delegates to `jitml lint all` and adds the warning-clean `cabal build all --ghc-options=-Werror` gate; `docker/Dockerfile` runs it during `jitml:local` image construction, and runtime use is supported only inside `jitml:local` | ✅ Done | Sprint 1.4 |
| Build | `jitml build` | Build-plan surface for substrate JIT artifacts: `--dry-run` renders selected tuning metadata plus generated-source and compile plans; non-dry-run routes the selected artifact through `JitML.Engines.Loader`. The Docker image build owns installing the `jitml` binary inside the container. | ✅ Done | Sprints 2.4, 7.1 |
| Prerequisite doctor | `jitml doctor [--scope toolchain\|container\|cluster] [--remediate]` | In-process prerequisite registry reconciliation and typed remediation apply/postcondition validation | ✅ Done | Sprint 2.2 |
| Internal prerequisite listing | `jitml internal list-prereqs` | Prints the typed prerequisite registry from the current Haskell process | ✅ Done | Sprint 1.7 |
| Internal substrate materialization | `jitml internal materialize-substrate` | Validates the supported substrate identifier and renders Kind config, chart templates, publication metadata, and per-substrate Dhall | ✅ Done | Sprint 2.1 / Sprint 3.1 |
| Internal ProductRow publisher | `jitml internal train-and-publish-product-rows --<substrate> [--row <rowId>]` | Refines the selected registry slice through the opaque `projectProductRows` batch, preserves its substrate/order/denominator/identity, and executes each row's resolved plan directly in-process. A stored write receipt never counts as eligible: the exact stored address is re-admitted, then checked against projected `rowId`, experiment, `PlanId`, full completion, canonical row, and family provenance. Supervised rows require the Product-origin supervised-graph payload. RL/AlphaZero/tuning write their companion evidence first and bind one exact pointer into the canonical weight-only payload. The batch requires unique admitted inventory plus exactly one tuning-v2 transcript. | ✅ Done in Sprint `19.4`: the exact 55-row/44-pointer aligned-image inventory and tuning-v2 gate passed. | Sprint `19.4` / Phase `235` |
| Internal VM lifecycle (Apple) | retired Tart VM surface | Deleted from the supported Apple path. The target Apple path has no VM lifecycle command or runtime prerequisite; fixed-bridge diagnostics flow through `doctor` / `internal list-prereqs` and `jitml internal install-metal-bridge`. | ✅ Done; Sprint `1.15` removed the command surface, Sprint `2.12` removed core prerequisite/bootstrap cleanup, Sprint `5.10` removed daemon build-VM acquire/config, and Sprint `7.11` removed the generated Swift/Tart cache-miss code path. Historical Tart evidence remains in dated phase notes only. | Sprints 1.15 / 2.12 / 5.10 / 7.11 |
| Internal cache inspection | `jitml internal cache stat\|list\|evict` | Reads the local `.build/jit` manifest and artifact tree. `stat` reports real manifest-entry/file/byte counts, `list` renders manifest entries plus unowned files, and `evict <hash>` deletes matching artifact files and removes matching manifest entries. | ✅ Done for local cache inspection and eviction | Sprint 7.1 / Sprint 17.2 |
| Internal reflected Dhall schema | `jitml internal dhall-schema [--config <surface>] [--catalog numerics\|rl\|all]` | Prints the binary's own reflected Dhall schema — daemon config surfaces (`BootConfig`/`LiveConfig`/`RunConfig`) off the live `FromDhall` decoders via `Dhall.expected` (Sprint 5.12), and the numerics/RL catalog `.dhall` leaves rendered from the Haskell catalogs (`JitML.Service.CatalogSchema`, Phase 5, 2026-06-23). Parity-tested in `jitml-unit` against the checked-in files | ✅ Done | Sprint 5.12 / Phase 5 |
| Internal GC | `jitml internal gc <experiment-hash>` | Explicit operator/external-scheduler reconciler; trainers do not invoke it. Offline it reports a deterministic local plan without deleting. Live it accepts only committed snapshot-scoped checkpoints; consumes exact-token-echo, globally ordered complete listings; applies canonical retention with intrinsic ProductRow, catalogue, every extant per-attempt marker, and every active full reservation in `gc/coordination-fence.txt` as roots; and converges the complete fresh root view in a bounded loop with matching monotonic writer/root-activity epoch observations. Epoch churn restarts the view; an epoch-stable fresh plan that discovers an absent exact durable intent persists it and restarts the entire view; late ready publication or published-transient cleanup also counts as work and restarts the view. Only the converged plan supplies `kept` and the no-op decision, and exact initial/fresh intent creation counts as work. GC authorizes exact-epoch `Open`/`Cancelled` → generation-bound `Planned` → `Executing` only without overlap, while sibling GC-only revisions leave the witness valid. Writer-raced planned work moves through helpable `Cancelling`, byte-identical immutable cancellation-artifact persistence, and complete `Cancelled` before re-arm without deleting the semantic intent; the latest exact fence phase determines logical activity across generations, authorization never retires the artifact, and semantic-intent cleanup occurs only after `Reaped` during ready/published terminal handling. Help is permitted only after an exact executing re-read; `executeAuthorizedGcIntents` is Store's sole destructive execution API and no plan/raw-intent compatibility execution export remains; an absent target is recoverable only with the latest byte-identical `Executing`/`Reaped` fence decision; `Reaped` is permanent; every deletion key is scoped to its snapshot owner; the global manifest barrier applies; exact successes promote despite unrelated failures; canonical protobuf-hex replays on the ready record's stored substrate; a permanent published tombstone follows broker success and precedes transient cleanup; the summary prints `kept`/`reaped`/`reaped-objects`; and exit `3` means a converged steady state with no reconciliation or recovery work. Every event names one snapshot and exactly one `committed.cbor` plus its payload-object keys. For a zero-payload-object logical manifest, the exact commit at the snapshot id derived from `jitml-snapshot-v1`, the exact logical manifest, and `[]` is its sole GC-owned key and contributes `reaped-objects=1`; without that commit, a legacy empty manifest is protected and ineligible. | ✅ Done through Phase `262`, including protocol remediation and aligned-image live gates. | Phase `124` / Phase `174` / Phase `262` |
| Webapp workload (`jitml-demo`) | `chart/local/jitml-demo`; runs the Webapp role and retains the frontend/API route, compiled-bundle, WebSocket proxy, publish-only command, fail-closed publication, and tokenless/non-compute surfaces. Target model-facing routes consume only an exact admitted supervised-graph payload from Engine dispatch. | ✅ Retained Webapp transport/UI evidence, strict supervised-graph reload, and persisted eligibility are Done through Sprint `10.12` and Phases `235`–`240`. | Sprint 11.5 / 11.8 / 15.13 / 17.3 / Sprint `10.6` / Sprint `10.12` / Sprint 11.9 / Sprint 11.10 / Phase 14 / Sprint 12.16; Phases `235`–`240` |

## Typed Run Contract Components

The implementation/status cells below retain their original validated component
surfaces. Expanded process, resource and campaign duties are target obligations
of the [current sprint graph](README.md#validation-foundation-refactor), not
inherited Done results. In particular, the current command-owned journal does
not implement durable atomic row recovery. New dependency/status projection
remains owned by `221.2` and final projection by `288.2`.


[Typed Run Contract](../documents/engineering/run_contract.md) is the
authoritative engineering design for this table. “Current” describes the
checked-in boundary; “Target” is the only state that can close the owning
sprint. Phase `278` retains complete CPU/Apple qualification and journals plus
its genuine local, backend and live daemon gates. Phase `279` owns the fresh
CUDA journal/backend and behavioral detector. Phase `280` owns the three-lane
aggregate plus unchanged full CPU unit/integration; no global standing gate,
original test, independent criterion or execution guard is removed.

| Component | Target | Current worktree | Status | Owning sprint |
|-----------|--------|------------------|--------|---------------|
| Structured process outcome | `ProcessSucceeded ProcessTranscript` or `ProcessFailed ProcessFailure`; failure contains a nonzero exit plus command, stdout, stderr, working directory, and monotonic duration. | `JitML.Sub.Outcome` owns the closed outcome and opaque failure; `runStreaming` / `capture` return `ProcessOutcome`, `SubprocessFailed` retains the failure, and production/test failure rendering preserves the complete transcript. Validation passes **284 / 284**, `docs check` exit `0`, and `check-code` exit `0`. | ✅ Done | Sprint `1.18` |
| Raw request refinement | `RawRunRequest` is untrusted; a total refinement returns a validated `RunPlan` or accumulated non-empty validation errors. Invalid zero/empty/non-finite/unit-confused values cannot enter the core, and execution placement is the closed `RunPlacement = ClusterRun \| HostRun \| InProcessRun` sum. | `JitML.Plan.Plan.resolveRun` validates the version, identities, substrate/placement, non-empty unique seed cohort, and every positive budget quantity before minting the hidden `RunPlan` and content-derived `PlanId`. `InProcessRun` names direct exact execution such as the ProductRow publisher; production worker adoption remains separate. | ✅ Done for the shared boundary | Sprint `8.16` / Sprint `19.4` |
| Resolved worker plan identity | The producer serializes one versioned resolved plan with `PlanId`; the worker executes it without reinterpreting command/Dhall fields, and every event/evidence value carries the same identity. | `JitML.Plan.Workload` / `JitML.Plan.Command` retain this boundary for supervised training, tuning, and AlphaZero. `JitML.RL.ProductBudget` now supplies the corresponding content-addressed `CompiledRlPlan`; `RlRunConfig` carries its canonical transport and id, and Linux/Apple `IterationSummary` and `EvaluationOutcome` events carry that id. Supervised execution consumes exact epoch, training-example, evaluation-example, batch-example, derived optimizer-update, and finite-positive learning-rate quantities. The rate recipe is `3e-3` for `fashion-mnist-resnet`, `1.1e-3` for `cifar10-resnet20`, `1.5e-3` for `cifar10-vit`, and `1e-3` for the other eight supervised rows; it participates in semantic `PlanId` identity and passes unchanged into classification or California regression training. The current ViT plan fixes 2,000 training examples, forty epochs, batch size 128, 80,000 processed examples, and 640 successful optimizer updates. | ✅ Done through Phase `252`, including validated traditional-RL identity propagation. | Sprints `9.17` / `10.12`; Phases `251` / `252` |
| Unit-indexed quantities | Positive `Quantity unit` distinguishes epochs, environment transitions, rollout ticks per environment, vector environments, optimizer updates, evaluation episodes, episode steps, trials, and self-play generations. | `Quantity unit` has a hidden positive `Word64` representation. Traditional RL plans use transition/rollout/vector/horizon/evaluation quantities but no optimizer-update quantity; opaque `MeasuredEnvironmentTransitions` and `MeasuredOptimizerUpdates` are successful trainer outputs, preventing a declared schedule field from masquerading as observed work. | ✅ The Phase `252` RL split is implemented and validated. | Sprint `8.16` / Sprint `19.4`; Phase `252` |
| Pure protocol contract | `RunProtocol` associates command, event, progress, and evidence types; `Contract.ingest` is a pure total fold and `finish` returns complete evidence or a non-empty set of exact missing/invalid facts. | `JitML.Run.Contract` implements the hidden pure reducer plus mapping, selection, product, exactly-one, at-least-one, and exact-keyed combinators. `JitML.Test.LiveEvidence` consumes the exact keyed, plan-bound `EvaluationOutcome` cohort together with metric/checkpoint evidence. Plan-bound `IterationSummary` values are published separately as telemetry; strict learning-curve order is enforced by the local `LearningCurve` smart constructor, not reconstructed by this live reducer from broker arrival. | ✅ The retained protocol base and Phase `252` RL extension are validated. | Sprint `8.16` / Sprint `12.16`; Phase `252` |
| Placement and workload observation | Run-plan execution uses `RunPlacement = ClusterRun \| HostRun \| InProcessRun`. Separately, the live interpreter owns resource handles through `JitML.Test.LiveWorkflow.Placement = ClusterJob JobHandle \| HostRun HostRunHandle \| RequestReply RequestHandle`; `WorkloadObservation` distinguishes missing, pending, running, succeeded, failed, and probe failure. Independent workloads join terminal success with complete protocol evidence in either arrival order; typed executable success and a validated request reply are distinct terminal facts. | `RunPlan` records semantic execution placement without resource handles. `JitML.Test.LiveWorkflow` exposes the separate opaque handle-owning placement, a closed workload observation, and `LiveTerminalFact`. Its concurrent independent-workload join keeps consuming after the first complete evidence state until terminal success, while executable publication succeeds only from the real process outcome and request/reply completion does not invent a host run. Diagnostics precede cleanup, and cleanup cannot hide a primary failure. Apple forwarding and daemon-dedup cases remain explicitly non-completion smokes outside this scope. | ✅ Done through Sprint `12.16`; Sprint `19.4` uses the distinction for exact in-process ProductRow execution. | Sprint `12.16` / Sprint `19.4` |
| Receipt-bound delivery | Opaque `Delivery event` separates semantic `EventId` from broker `DeliveryReceipt`; the handler returns one `Disposition` and the persistent interpreter settles exactly once. | `HasPulsar.pulsarConsumeUntil` yields opaque decoded deliveries; private bridge receipts settle exactly once, reconnect preserves pending settlement, and owned cleanup is scoped. Plan-bound semantic identity is now independently closed. | ✅ Done | Sprint `5.18` / Sprint `8.16` identity |
| Resource-safe live interpreter | `runLiveWorkflow` scopes subscribe-before-publish, persistent consume/decode/reduce, completion-mode observation, diagnostics, settlement, and cleanup with explicit ownership. | `JitML.Test.LiveWorkflow.runLiveWorkflow` opens the typed subscription before publication, consumes and settles through one persistent transport, keeps consuming independently observed workloads until terminal/evidence join, journals every decision, renders diagnostics before cleanup, and preserves primary plus every cleanup failure. Each Linux placement owns both its Job and derived `runconfig-<jobName>` ConfigMap; direct MinIO fixtures and the duplicate-Start smoke have matching outer scopes. Evidence-bearing Linux Training/RL/Tune/AlphaZero plus GC and inference scenarios use it. The uniform WorkflowMatrix remains typed public-CLI executable-outcome coverage; exact Apple forwarding and dedup checks are deliberately scoped smokes rather than fabricated completion scenarios. | ✅ Done in Sprint `12.16`; canonical resource checks found zero scoped residue. | Sprint `12.16` |
| Refined completion proof | Versioned raw completion DTOs revalidate into hidden positive budgets, finite measurements, passed criteria, measured counters, and training evidence. A completed persisted checkpoint additionally requires exact address/byte admission. | The retained `TrainingBudget`, `MetricCriterion`, `FiniteMeasurement`, `PassedMeasurement`, and `CompletedTraining` refinements reject forged units/verdicts and separate proof-free candidate events from mandatory-proof completion events. Traditional RL now exact-checks trainer-measured transitions against the plan, checks measured updates against `TrainingEvidence`, computes final metrics from the complete `EvaluationSet`, and uses measured training transitions as checkpoint/completion progress. Store remains the persisted-byte admission boundary. | ✅ Historical completion/admission foundations and Phase `252` RL integration are validated. | Sprints `10.6` / `10.12`; Phase `252`; product typestate Sprint `21.4` |
| Product plan/evidence projection | Every `ProductRow` refines totally to one kind-indexed validated plan and evidence requirement; one opaque batch owns substrate, order, denominator, and row identity. Publisher eligibility and report admission require Store's opaque `AdmittedCompletedCheckpoint` for that exact row, experiment, `PlanId`, full completion, manifest SHA, and family provenance. | `projectProductRow` / `projectProductRows`, Publisher known-address re-admission, and `Test.Report.productScenarioCompletion` implement the boundary. The closed independent integration inventory requires exactly 55 unique admitted rows (11 supervised-graph payloads; 39 RL, four AlphaZero, and one tuning weight-only payloads), exactly 44 unique family companion pointers, and one independently parsed tuning-v2 header. | ✅ Done through Sprints `19.4` and `21.4` and retained by the Phase `235` single-envelope consolidation. | Sprint `19.4` / Sprint `21.4` / Phase `235` |
| Append-only evidence journal | Scenario and lane journals record decoded events, observations, diagnostics, cleanup, and opaque completion evidence. `InvocationResult = Passed \| Failed \| NotRun`; suite/report/status values are pure projections. | `JitML.Test.LiveWorkflow` retains an append-only scenario journal. `JitML.Test.Report` now records every planned stanza as `Passed`, `Failed`, or `NotRun`, retains exact subprocess evidence/planned commands, and derives suite status, counts, and duration from that journal. The post-test measurement probes (Phase `289`) and the literal phase-status registry (Phase `288`) are deleted in the worktree: report measurements are the typed `Measurement` values projected from the journals, and `PhaseStatus` is a catalogue whose statuses `jitml docs status` derives from committed evidence; prose ProductRow evidence was replaced by the pinned-journal aggregation (Phase `276`). | ✅ Done for Sprint `12.16` scenario/invocation journals and Phase `276` lane aggregation; the retained report/status projection is implemented; new campaign scopes, graph and final evidence remain open under `221.2`, `260.2`, `288.2` and `289.2`. | Sprint `12.16` / Phase `276` / Phases `288`–`289` |
| Authenticated cross-process ProductScenario journal | Only the selected integration child receives a command-owned current run, exclusive `0600` key-file capability, journal path, and canonical executable identity. Startup consumes and clears the capability before Tasty; every projected row must execute through the local workflow, publish an invocation-bound completion, survive exact Store admission, and enter one projection-ordered authenticated aggregate. | `JitML.Test.Command` creates and scopes the opaque environment; `test/integration/Main.hs` validates and clears startup before acquiring the 55-row resource; `ProductScenarioRunner`, `Report`, and `ProductScenarioJournal` bind execution, the invocation-bound version-2 `RawCompletedTraining` DTO (not a checkpoint-envelope version), checkpoint scope, executable SHA, HMAC-authenticated row material, chronology, and parent-side Store re-admission. After that authentication, `ProductLaneJournal` issues canonical content-addressed JSON retaining the refined completion and row identities at `.build/runtime/product-lane-journals/<substrate>.json`. Missing, partial, stale, reordered, wrong-HMAC, wrong pinned digest, green-exit-only, and artifact-only paths fail closed. | ✅ Phase `261` re-closed after the immutable-image run retained and admitted the exact 55-row CPU journal (historical SHA-256 `f1bdb6d7941327e44ab9045c45d6f73dfaa96aa37e01234eb4f3969f8e5eb273`); Phase `278` replaced it on 2026-09-30 with a fresh run under the tightened bars, and the tracked 175,168-byte artifact is now pinned by SHA-256 `438931ad8c49e1e7365e441ae519fc02df4443895416c80b599c50f89dac05ff`. | Phase `261` / Sprint `28.4` |
| Contract properties and production negative controls | Permutation, duplicate, gap, malformed, cross-run, timeout, settlement, cleanup, and workload/evidence ordering properties exercise the pure reducer; every ProductRow mutation runs through the production path. | Phase `277`'s hand-built pure gate fixtures are rejected, and the stanza now also registers **122** request controls and **105** event controls (Phase `280`), **37** journal controls plus **19** reducer properties (Phase `281`), and **58** lifecycle controls plus **165** per-ProductRow controls (three for each of the 55 rows) with a four-way registration guard (Phase `282`); each asserts the specific rejection, and the pending-production list is empty. | Retained controls keep their original evidence; new campaign negatives and complete clean transcripts remain open under `277.2` and `280.2`–`282.2`. | Phase `277`; Phases `280`–`282` (legacy Sprints `32.1`, `32.4`–`32.6`) |
| Contract-driven per-model evidence | Each ProductRow run trains from its validated plan and returns measured convergence plus inference evidence in a journal; metadata coverage cannot satisfy the gate. | Phase `261` closed the authenticated integration-journal execution boundary, and `jitml-model-convergence` now admits the selected lane's pinned retained journal and grades every ProductRow's completed evidence against a criterion re-derived from the canonical tables, typed learning telemetry, committed deterministic performance bounds, and plan/manifest binding (**390** historical cases; the additional supervised policy makes eleven contracts stale in every retained journal, the Fisher version changes four TRPO PlanIds per lane, and Apple additionally retains stale PPO/A2C contracts). The journals retain no curve, evaluation set, or inference measurement, so none is claimed. | Expanded per-model admission remains blocked on the current `283.2`–`285.2` evidence dependencies | Phase `261` / Phase `285` (legacy Sprints `28.4` / `33.3`) |
| Current qualification ownership (target) | Explicit acyclic sprint dependencies replace numerical scheduling; machine projection is pending `221.2`. | CPU `261.3`/`263.3`, CUDA `268.2`, Apple `273.2`; common protocol `261.2`/`262.2`/`263.2`; independent audit `278.3`, CPU-only joins `274.2`/`276.2`. | Unimplemented expanded obligations; no inherited hardware pass. | [Validation foundation refactor](README.md#validation-foundation-refactor) |

## Bootstrap Stage-0 Script Surface

The shell scripts are stage-0 entrypoints, not broad package reconcilers. They
fail fast with installation instructions, then delegate to the Haskell
`jitml bootstrap --<substrate>` command.

| Verb | Purpose | Status | Owning Sprint |
|------|---------|--------|---------------|
| `help` | Print supported subcommands | ✅ Done | Sprint 2.1 |
| `doctor` | Run only stage-0 host gates: Apple macOS/arm64/Xcode CLT/Homebrew; Linux Docker without `sudo`; CUDA NVIDIA runtime and compute capability | ✅ Done | Sprint 2.1 |
| `build` | Apple convenience to build `./.build/jitml`; on Darwin it exposes a GHC 9.12.4-compatible LLVM `opt`/`llc` pair by accepting PATH tools in `[13,20)` or prepending an installed Homebrew `llvm@19` ... `llvm@13` keg; Linux builds the one-service `jitml:local` Compose image | ✅ Done | Sprint 2.1 / Sprint 2.4 |
| `up` | Apple builds `./.build/jitml` and delegates to `jitml bootstrap --apple-silicon`; Linux calls the intended Compose handoff, with the actual `compose.yaml` target delivered by Sprint 2.4 | ✅ Done | Sprint 2.1 |
| `status` | Report bootstrap-side stack health from `./.build/runtime/cluster-publication.json` | ✅ Done | Sprint 2.6 |
| `test` | Thin wrapper for `jitml test all` from outside the container | ✅ Done | Sprint 2.6 |
| `down` | Build the current CLI and delegate exact-substrate `cluster down`; node-local lanes require durable verified PV preservation before deletion and retain data/build homes | 🔄 Durability validation Active | Sprint 2.7; Phase 278 |
| `purge` | Build the current CLI and delegate guarded exact-substrate `cluster reset --yes`; invalidate snapshot authority, clear readiness, detach owned data into private quarantine and clean by held descriptors; preserve `.build` | 🔄 Durability validation Active | Sprint 2.7 / Sprint 2.12; Phase 278 |
| `purge --full` | Delegate reset with `--full`; remove `.build` after data cleanup and perform scoped Compose cleanup; fixed lifecycle guards survive both removals | 🔄 Durability validation Active | Sprint 2.7; Phase 278 |

## Cluster Substrate Components

| Component | Implementation | Status | Owning Sprint |
|-----------|----------------|--------|---------------|
| Per-substrate Kind config | `JitML.Cluster.Kind` renders one control-plane plus the one-worker default from `dhall/cluster/resources.dhall` for every substrate, while preserving one public edge socket on the control-plane and accepting a positive operator-selected count. Checked-in `kind/cluster-*.yaml` fixtures are materialized from that renderer. | 🔄 Validation active | Phase 42 / Sprint 3.6 |
| Kind node labels (CUDA) | Linux CUDA worker nodes carry `jitml.node-role/compute=true` and `jitml.runtime/gpu=true` so the `nvidia` RuntimeClass binds to compute-capable workers; the control-plane carries only the substrate label. | ✅ Done | Sprint 3.1 / Sprint 3.6 |
| Kubeconfig home | `./.build/jitml.kubeconfig`; retained bootstrap refreshes this derived file before the stateful-PV consumer guard, and `~/.kube/config` is never touched. | Existing home retained; new guard ordering is covered by the pending startup-projection validation below. | Sprint 3.5 / Phase 278 |
| `extraMounts` of `./.build/` | The target Kind topology bind-mounts required repo-local state consistently on the control-plane and one worker; a positive expanded profile mounts every additional materialized worker. | 🔄 Active for target fixtures; mount mechanism retained Done | Phase 42 / Sprint 3.6 |
| `dhall/cluster/` resource profile | Typed `ClusterResources` Dhall (`dhall/cluster/Schema.dhall` + concrete values) decoded via `Dhall.inputFile` in `JitML.Cluster.Resources`, materialized to `./.build/conf/cluster/Resources.dhall`; single source of truth for the kind-node cap and the per-pod budgets/replica counts. The checked-in concrete profile still carries the superseded replicated counts. | 🔄 Active across target topology chain | Phases 42, 53, 69 |
| Kind-node resource cap (host safety) | Bootstrap applies typed memory/CPU caps to every materialized Kind node from the profile, including the target control-plane and one worker. | 🔄 Target cap/materialization revalidation owned here; earlier mechanism retained Done. | Phase 42 / Sprint 2.8 |
| `jitml-manual` StorageClass | `kubernetes.io/no-provisioner`; the only StorageClass in the chart | ✅ Done | Sprint 3.2 |
| Manual PV templates | Phase `42` makes the renderer profile-driven and proves a synthetic target profile covering replica zero for standalone MinIO, Pulsar ZooKeeper/BookKeeper state, one Percona Postgres instance, and pgBackRest: six stateful PVs total. Phase `53` changes the actual platform counts, regenerates that checked-in set, and removes higher-index PVs. Docker-backed `linux-cpu` and Apple Silicon retain the node-local `/var/local/jitml-stateful-pv/...` overlay; Linux CUDA uses host `.data` directly. | 🔄 Active renderer work; target materialization then Blocked | Phases 42, 53 |
| HostPath layout | The naming rule remains `./.data/<namespace>/<workload>/pv_<replica-int>/`; the target local profile materializes only replica zero for its six stateful stores after Phase `53`. The Docker-backed live overlay changes the Kind node's backing directory, not the checked-in PV identity or linted hostPath shape. | 🔄 Active/Blocked for target inventory; naming/overlay retained Done | Phases 42, 53 / Sprint 28.3 |
| Durable node-local PV startup and consumer origin | [`JitML.Cluster.StatefulPV`](../src/JitML/Cluster/StatefulPV.hs) renders the projection script, bounded systemd oneshot and `Requires`/`After` plus verification drop-ins for both containerd and kubelet. Fresh bootstrap installs the bundle after strict restore and before calibration/Helm; startup requires existing physical backing and refuses wrong binds. Reuse matches namespaced registered claims to actual node/Pod UID/container ID/CRI PID and backing/mount inode, including safe static directory `subPath`; dynamic expressions fail closed. The exported bundle permits an explicit stopped same-CID repair and whole-node restart while preserving original bytes, Pod node assignments and PV/PVC, Pod and Job objects. Existing metadata and the CUDA path remain unchanged. [Cluster topology](../documents/engineering/cluster_topology.md#storage-discipline-kubernetesiono-provisioner-only) owns the durable contract; hostname-`Exists` affinity remains a separate placement risk. | 🔄 Scoped container storage regressions 12/12 and affected integration planning case 1/1 pass; retained-node live rollout, readiness and original-data readback pending. | Phase 278 |
| `GatewayClass/jitml-gateway` + `Gateway/jitml-edge` | Single localhost listener at `127.0.0.1:<edge-port>`; GatewayClass attaches `EnvoyProxy/jitml-edge` via `parametersRef` | ✅ Done | Sprint 3.3 |
| `EnvoyProxy/jitml-edge` | NodePort service, `externalTrafficPolicy: Cluster`, Gateway listener port pinned to NodePort 30090. The local profile keeps exactly one public localhost edge socket; an operator-selected expanded backend profile remains expressible. | ✅ Done on retained routing surface | Sprint 3.3 / Sprint 12.11 |
| Route registry | `src/JitML/Routes.hs` — single source of truth for every HTTPRoute resource; Phase `4` routes target the actual Helm release services, send Harbor's public portal/API/registry/token paths through the chart's public `harbor` service, and send `/pulsar/ws` to the broker's embedded WebSocket service on `pulsar-broker:8080` | ✅ Done | Sprint 3.4 |
| Generated HTTPRoute manifests | `chart/templates/httproute-*.yaml`, rendered from the route registry; hand edits fail `jitml lint chart` | ✅ Done | Sprint 3.4 |
| Cluster publication | `./.build/runtime/cluster-publication.json` — `edge_port`, Pulsar URL, MinIO URL, component health; retained reconciliation recovers its matching edge before mutation, then replaces recovery coordinates only with freshly measured Helm, application-role, public-edge, image-identity, and topic evidence. Publication precedes reconcile-stamp persistence. | 🔄 Sprint `43.1` was revalidated on Linux CPU; historical Sprint `3.7` established retained recovery and two-run byte-stable publication for its recorded source. | Sprint 2.9 / Sprint 3.5 / Sprint 3.7 |
| Phased deploy | Order is storage first (retry-hardened MinIO bucket readiness) → registry → local image build/load into Kind → final services; code renders the ordered plan, materializes local inputs, emits typed image subprocesses, installs external Helm dependencies from generated `.tgz` archives with typed per-release values, installs jitML-owned charts, and stops at the first failed subprocess. Phase `53` proved the clean single-instance rollout in 135 live steps. | ✅ Done | Phase 53 / Sprint 3.5 |
| Helm dependency build | `src/JitML/Cluster/Helm.hs` renders the typed dependency-build step before live apply; live execution skips the build when every expected `.tgz` already exists under `chart/charts/`, otherwise it invokes `helm dependency build chart`; `jitml lint chart` treats `chart/charts/` as Helm's generated archive cache and only decodes YAML manifests as text | ✅ Done; canonical command rendering, idempotent archive detection, archive-cache-safe chart lint, and live bootstrap execution are validated | Sprint 3.5 |

## Stateful Platform Services

| Component | Helm Subchart | Routing | Status | Owning Sprint |
|-----------|---------------|---------|--------|---------------|
| Image registry (`registry:2`) | `chart/templates/deployment-registry.yaml` renders one Deployment plus its Service, storing layers in the MinIO S3 bucket Harbor previously used so no blob migration was needed; it serves the Docker Registry v2 API at `/v2` and runs unauthenticated on the local stack | Sprint `269.1` |
| Percona PG operator | Removed with Harbor, which was its only consumer. `JitML.Cluster.PostgresRegistry` retains the `PerconaPGCluster` type, an empty registry, and the `jitml lint chart` guard so a future Postgres-backed service is one row rather than a rebuild | Sprint `269.1` |
| Helm values ownership | `chart/templates/` is manifest-only; subchart values belong under `chart/values.yaml` unless a typed Helm invocation passes a separate values file; `jitml lint chart` rejects values files under `chart/templates/` | ✅ Done | Sprint 4.3 |
| MinIO (object store) | Standalone MinIO uses 1 replica and the documented bucket set projected from `JitML.Storage.Buckets`. `JitML.Cluster.Readiness.minioBucketReadinessSubprocess` and `JitML.Service.MinIOSubprocess` retain their typed readiness and S3 contracts. Existing distributed data requires destructive `bootstrap/<substrate>.sh purge` before the first target-shape `up`. | `/minio/console`, `/minio/s3` | ✅ Done | Phase 53 / Sprint 4.10 |
| Apache Pulsar | The local topology uses 1 ZooKeeper, 1 BookKeeper, 1 Broker, and 1 Proxy with single-node ledger quorums. WebSocket, inactive-topic policy, exact 34-topic authority, per-topic stats, at-least-once delivery, deduplication, and total settlement remain unchanged. `Failover` subscriptions are stable single-active coordination, not a platform-HA claim. | `/pulsar/admin`, `/pulsar/ws` (`pulsar-broker:8080`, rewrite `/ws`) | ✅ Done | Phase 53 / Sprints 4.4, 5.18 |
| Envoy Gateway controller | `gateway-helm` | (controller — dispatches the GatewayClass) | ✅ Done; live Linux CPU validation programmed the Gateway and served `/api` through the single localhost listener | Sprint 3.3 |
| kube-prometheus-stack | `kube-prometheus-stack` values plus Grafana/Prometheus renderers | `/grafana`, `/prometheus` | ✅ Done; live Prometheus + Grafana rollout readiness is validated, Grafana serves all seven generated jitML dashboards, and Prometheus reports `jitml-service` `/metrics` as an `up` target | Sprint 4.5 |
| TensorBoard | TensorBoard scalar-event codec (`JitML.Proto.TensorBoard`), TFRecord/shard writer (`JitML.Observability.TensorBoard`), checkpoint sidecar dispatcher (`JitML.Observability.TbSidecar`), and local chart; `chart/local/tensorboard` runs native `python:3.11-slim` with pinned TensorBoard and a Bitnami MinIO-client sidecar mirroring `jitml-tensorboard` into `/tensorboard/logs` | `/tensorboard` | ✅ Done; live Linux CPU validation confirms TensorBoard serves through Envoy, reads a mirrored MinIO TFRecord shard via the scalars API, live `dispatchCheckpointDone` writes the CBOR sidecar through routed MinIO, and a Haskell-written scalar shard reaches TensorBoard through routed `JitML.Service.MinIOSubprocess` | Sprint 4.6 |
| `jitml-service` Deployment | The profile renders one Linux Engine pinned to its worker with required hostname anti-affinity and hard topology spread; Apple renders zero clustered Engines and one non-compute Coordinator/forwarder while the host runs one Engine. A positive expanded profile remains supported and at most one Engine per node is preserved. Phase `69` removed the independent literal and threaded the profile through every render path. | ✅ Done | Phase 69 / Sprint 5.16 |
| `jitml-demo` Deployment | `chart/local/jitml-demo/templates/deployment.yaml`; runs the one-binary Webapp role with typed Dhall config (`activeRole = Webapp`) | `/`, `/api`, `/api/inference`, `/api/inference/generic`, `/api/images`, `/api/checkpoints/compare`, `/api/connect4/move`, `/api/ws`, `/api/ws/training`, `/api/ws/tune`, `/api/ws/rl` route family, compiled bundle serving, and live WebSocket proxy. Current product closure requires Phase `27` to render every product row from real inference-eligible artifacts and Phase `28` to prove every row through e2e coverage. | 🔄 Product incomplete; deployment/readiness/proxy mechanics are historical evidence, while all-row artifact-backed demo proof is owned by Phases `27`, `28`, `29`, `30`, and `31`. | Sprint 11.5 / Sprint 11.8 / Sprint 11.10 / Sprint 15.13 / Sprint 17.3 / Phase 14 / Phases 27-31 |
| Local resource budgets + replica topology | The target keeps resource budgets explicit with one worker, MinIO 1, Pulsar roles 1, service Postgres 1, and Linux Engine 1. Checked-in values still carry MinIO 4, Pulsar 3, Postgres 3, and Engine 3. MinIO/Pulsar readiness keeps explicit bounded typed-Haskell loops over leaf subprocess outcomes; it does not use or claim the daemon `RetryPolicy` reader. | 🔄 Active/Blocked across owning chain | Phases 42, 53, 69 |
| NVIDIA RuntimeClass (CUDA) | `chart/templates/runtimeclass-nvidia.yaml`; `JitML.Cluster.Kind` renders the Linux CUDA worker's containerd `nvidia` runtime handler, repo-owned NVIDIA runtime config, read-only `/run/nvidia/driver` host driver-root mount, and toolkit support mounts; daemon-rendered `linux-cuda` service pods and worker Jobs request `runtimeClassName: nvidia` and NVIDIA visibility / driver-capability env vars | (RuntimeClass — selected by the Linux CUDA Deployment podSpec and CUDA worker Jobs) | ✅ Runtime path retained; target one-worker cardinality revalidation is owned by Phase 42. | Sprint 4.7 / Phase 42 |

## MinIO Bucket Layout

| Bucket | Purpose | Owning Sprint |
|--------|---------|---------------|
| `harbor-registry` | The image registry's S3 backend. The bucket name is deliberately unchanged from the Harbor era so previously pushed layers stay addressable; renaming it is cosmetic and tracked in the removal ledger | Sprint 4.3 |
| `jitml-checkpoints` | Training checkpoints; one prefix per experiment hash; deterministic snapshot-owned payload objects and commits, content-addressed manifests, one revisioned experiment-scoped writer/GC CAS record, durable GC records, and ETag-guarded pointers | Sprint 10.1 / Phase 262 |
| `jitml-datasets` | Pinned source datasets (MNIST, Fashion-MNIST, CIFAR-10/CIFAR-100 binary archives, Tiny ImageNet Zip64 archive, California Housing archive); SHA-256 verified against canonical pins on upload and again at product read time before decode | Sprint 8.1 / Sprint 22.3 |
| `jitml-transcripts` | RL trajectory transcripts | Sprint 8.4 |
| `jitml-trials` | Hyperparameter trial transcripts; content-addressed by `sha256(resolved-dhall || trial-seed)` | Sprint 9.7 |
| `jitml-tensorboard` | TensorBoard event files; the TB pod is stateless | Sprint 4.6 |
| `jitml-artifacts` | Large inference outputs when the demo is in inference mode | Sprint 11.4 |

## Pulsar Topic Family

`<mode>` ∈ `apple-silicon`, `linux-cpu`, `linux-cuda`. The current derived
family has 34 topics: ten substrate-scoped workflow/phase topics across three
substrates, plus Apple-only inference forwarding and host-command topics.

| Topic | Direction | Carrying | Owning Sprint |
|-------|-----------|----------|---------------|
| `training.command.<mode>` | control plane → daemon | `StartTraining`, `StopTraining`, `ResumeFromCheckpoint`, `AbortTraining` | Sprint 8.2 |
| `training.event.<mode>` | daemon → control plane / frontend | `StepDone`, `EpochDone`, `EvalDone`, `CheckpointDone`, `MetricUpdate`, `TrainingFinished`, `TrainingFailed` | Sprint 8.2 |
| `tune.command.<mode>` | control plane → daemon | `RunTrial`, `StopTrial` | Sprint 9.7 |
| `tune.event.<mode>` | daemon → control plane / frontend | `TrialStarted`, `TrialMetricUpdate`, `TrialFinished`, `TrialFailed` | Sprint 9.7 |
| `rl.command.<mode>` | control plane → daemon | `StartRLRun`, `StopRLRun` | Sprint 8.5 |
| `rl.event.<mode>` | daemon → control plane / frontend | plan-bound `IterationSummary`, keyed `EvaluationOutcome`, and `MetricUpdate`; candidate `CheckpointDoneRL`; proof-bearing `CompletedCheckpointDoneRL`; replay/animation; and AlphaZero generation/arena events | Sprint 8.5 / Phase `252` |
| `inference.request.<mode>` | demo frontend → daemon | inference requests (when demo is in inference mode) | Sprint 11.4 |
| `inference.result.<mode>` | daemon → demo frontend | inference results | Sprint 11.4 |
| `workflow.status.<mode>` | daemon → control plane / frontend | normalized workflow status projections | Sprint 11.9 / Sprint 5.18 |
| `inference.command.apple-silicon` (Apple only) | cluster orchestrator → host daemon | forwarded raw inference-domain command payloads; the host Engine publishes results directly to each request's reply topic | Sprint 7.5 / Sprint 16.12 |
| `training.host-command.apple-silicon`, `tune.host-command.apple-silicon`, `rl.host-command.apple-silicon` (Apple only) | cluster orchestrator → host daemon | typed host-resident Training/RL/Tune command envelopes; the host daemon publishes the normal domain event topics after completion | Sprint 5.11 |
| `gc.event.<mode>` | explicit `jitml internal gc` reconciler → audit / observability | Durable-outbox `GcReapedEvent` envelopes (`event_id`, `experiment_hash`, `manifest_sha`, repeated exact `reaped_object_keys`, `step_at_reap`, stored `substrate`, `timestamp_ns`); the sorted key set belongs to one snapshot and contains exactly one `committed.cbor` plus its payload objects; wire text is versioned lowercase canonical-protobuf hex, broker retries are byte-stable, and broker success is followed by permanent exact published-tombstone persistence before post-`Reaped` ready/intent cleanup | Phases `174` and `262` Done |

## `jitml service` Daemon Surface

| Component | Doctrine Section | Status | Owning Sprint |
|-----------|------------------|--------|---------------|
| `BootConfig` Dhall (start-time only; restart-required) | Long-Running Daemons in the Same Binary → BootConfig; loader refinement accepts only Linux `Cluster + SelfInference`, Apple `Cluster + ForwardToHost`, or Apple host-Engine `Host + SelfInference`, validates listener/port and Webapp-only WS ownership before runtime construction, and role selection prevents non-Engine compute subscriptions/dispatch | ✅ Done. Engine, Coordinator, and Webapp paths are selected exhaustively. The live Coordinator path reconciles its derived topics and publishes readiness only from closed topic evidence; Sprint `12.16` canonical validation passed. | Sprint 5.2 / Sprint 5.14 / Sprint `12.16` |
| Live Coordinator role interpreter | `JitML.Service.RoleLifecycle` capability profile plus `JitML.Coordinator.Topology`; acquire reconciles the exact derived topic family, constructs readiness evidence, serves routing/fan-in loops without Engine compute, and drains scoped resources. `DaemonRuntime` retains a closed `DaemonRoleClientSettings`: Engine gets opaque MinIO/Pulsar settings and an interpreter with no Harbor/kubectl instances, Coordinator alone gets the full orchestration client, and Webapp gets none. Linux Coordinator consumes Training/Tune/RL command families while Linux Engines consume inference; Apple cluster Coordinator forwards the inference family and coordinates Training/Tune/RL host placement; Apple host Engine owns host command execution. | ✅ Done; exact topic evidence gates readiness and full Sprint `12.16` live validation passed. | Sprint `12.16` (retained typed profile/topology: Sprints `5.13`/`5.14`) |
| `LiveConfig` Dhall (hot-reloadable on SIGHUP) | Long-Running Daemons in the Same Binary → LiveConfig; adjacent config is loaded at startup, checked Naturals cannot overflow `Int`, and the atomic last-good snapshot contains log level, retry policy, positive inference batch size/maximum latency, dedup cache size/TTL, and drain deadline; unsupported no-op and Tart/build-VM fields are absent | ✅ Done. Changed valid snapshots increment once; unchanged/malformed input retains the prior generation; immutable BootConfig changes drain then exit restart-required. The logger reads the active level for every emission, retry scheduling and newly admitted inference batches read the active policy, dedup reads current bounds, and shutdown reads the active deadline. The current inference default captures a five-second monotonic handler-completion/publication-entry deadline with a one-millisecond sparse-collection cap; it does not impose a broker-ack completion deadline. The rebuilt live Sprint `12.16` gate passed. | Sprint 5.2 / Sprint 5.10 / Sprint `5.18` / Sprint `12.16` |
| `RunConfig` Dhall transport input | Application Environment; Typed Run Contracts | ✅ Supervised/Tune/AlphaZero retain their validated canonical plan/`PlanId` transports. Traditional `RlRunConfig` carries the canonical `CompiledRlPlan` transport and content-derived id rather than primitive semantic budget fields; Phase `252` validation passed. | Sprint `10.12`; Phases `251` / `252` (tuning/AlphaZero: `9.17`; shared refinement: `8.16`; retained surfaces: `5.7` / `5.17`) |
| SIGHUP hot reload handler | Long-Running Daemons in the Same Binary | ✅ Done for Phase `5`: the actual service rereads BootConfig/LiveConfig, applies valid changed live snapshots atomically, preserves last-good on malformed live input, and drains with `InvalidConfig` on restart-required BootConfig changes; actual-process coverage exercises every branch | Sprint 5.2 / Sprint `5.18` validation |
| `/healthz` endpoint | Long-Running Daemons → /healthz | ✅ Done as `EndpointResponse` served by `JitML.Service.Runtime.daemonHttpRoutes` | Sprint 5.3 |
| `/readyz` endpoint | Long-Running Daemons → /readyz | ✅ Done as `EndpointResponse` served by `JitML.Service.Runtime.daemonHttpRoutes` | Sprint 5.3 |
| `/metrics` endpoint | Long-Running Daemons → /metrics | ✅ Done as Prometheus text served by `JitML.Service.Runtime.daemonHttpRoutes` | Sprint 5.3 |
| Structured JSON stderr logging | Long-Running Daemons → structured logging | ✅ Done: every emission reads the atomic `LiveConfig` snapshot, filters against its current log level, and renders the structured JSON event to stderr; Sprint `12.16` validation passed. | Sprint `12.16` (retained renderer: Sprint 5.3) |
| Recoverable-vs-fatal error kinds | Long-Running Daemons → error classification | ✅ Done through `ServiceError` → `AppError` retry mapping | Sprint 5.3 |
| `HasMinIO` capability class (`minioPutIfAbsent`, `minioReadObject`, `minioReadBytes`, atomic `minioReadBytesWithETag`, `putBlobIfAbsent`, `putBlobBytesIfAbsent`, `casPointer`, `listObjects`, `deleteObject`) plus `ETag` newtype; filesystem-backed instance `JitML.Service.FilesystemMinIO`, subprocess-backed HTTP S3 instance `JitML.Service.MinIOSubprocess`, role-projected daemon acquisition settings and Engine/Coordinator interpreters in `JitML.Service.Clients`, and `JitML.Service.Workload` checkpoint blob/pointer plus RunInference read effects through parsed dispatcher routing | Capability Classes and Service Errors | ✅ Done for the standalone capability path and BootConfig-derived settings; 2026-05-19 live Linux CPU validation confirms `If-None-Match: *` and `If-Match` conflicts map to `SEConflict` against the routed MinIO edge; 2026-05-20 live service-pod validation confirms the acquired daemon client lists `jitml-checkpoints`; local workload payloads invoke MinIO write/CAS and RunInference reads through the capability class; 2026-05-21 live service-pod validation routes `WriteCheckpointBlob` workload effects through `daemonWorkloadDispatcher`, reads the written objects back from MinIO, and routes `RunInference` through a seeded latest checkpoint in MinIO | Sprint 5.4 / Sprint 12.16 |
| `HasPulsar` capability and WebSocket interpreter | Capability Classes and Service Errors | Typed publication and opaque topology-derived subscriptions use one persistent interpreter; broker ids and settlement remain private, and only owned subscriptions are deleted. Caller-owned reply tasks cancel and join before return; their DELETE is finite and cancellation-safe, normal primaries retain typed cleanup context, and exceptional primaries retain identity after the cleanup issue is observed. The batch form retains every opaque receipt while one handler owns the batch. If no decision returns by the captured deadline, the transport cancels that handler and Nacks every member with `RetryRequested`; if a decision has returned, the interpreter settles it without retroactive deadline reclassification. Cancellation cannot hide settlement or drain failure. A delivery admitted during a batch-drain race is privately Nacked and its socket write flushed before `Drained`; unsolicited single deliveries are rejected. ✅ Done through Sprints `5.18` and `12.16`; rebuilt live validation passed with zero retained broker residue. | Sprint `5.18` / Sprint `12.16` |
| `HasImageRegistry` capability class (`registryImageExists`, `registryPromoteImage`, `registryPushImage`, `registryPullImage`, `registryListImages`) | Capability Classes and Service Errors; subprocess-backed explicit local settings live in `JitML.Service.RegistrySubprocess`; the Coordinator-only settings projection derives registry settings from `BootConfig.imageRegistry`; `JitML.Service.Workload` invokes image promotion through parsed Coordinator dispatcher routing | ✅ Done against the Docker Registry v2 API: catalogue via `GET /v2/_catalog`, existence via `HEAD /v2/{repo}/manifests/{ref}`, and same-repository promotion by re-`PUT`ting the source manifest under the target tag, which moves no blobs. Push/pull/tag/manifest-inspect remain registry-agnostic `docker` calls. Engine/Webapp settings contain no registry credentials, and the registry runs unauthenticated so none exist | Sprint 5.4 / Sprint 12.16 / Sprint `269.1` |
| `HasKubectl` capability class (`kubectlApply` with stdin-piped YAML via `subprocessWithStdin`, `kubectlStatus`, `kubectlGet`, `kubectlDelete`); subprocess-backed instance `JitML.Service.KubectlSubprocess` pins `./.build/jitml.kubeconfig` for host clients and omits `--kubeconfig` for in-cluster service-account clients; only the Coordinator projection carries those settings into `DaemonRuntime`; `JitML.Service.Workload` invokes apply/status/delete through parsed Coordinator dispatcher routing and maps Linux Training/RL/Tune command envelopes into Kubernetes Job apply/delete effects | Capability Classes and Service Errors | ✅ Done for Phase `5`; typed command shape and daemon settings are validated, Linux CPU/CUDA command envelopes still dispatch to Jobs, and Sprint `5.11` removes Apple Metal-backed Training/RL/Tune starts from the kubectl Job path. Engine pods have no workload Role and disable token automounting; Sprint `12.12` owns live no-Apple-Metal-Job assertions. | Sprint 5.4 / Sprint 5.11 / Sprint 12.16 |
| `RetryPolicy` typed value and scheduler | Retry Policy as First-Class Values | ✅ Done: `Once`, `LinearN`, `ExponentialN`, and `RetryUntil` drive real monotonic sleeps. `LinearN`/`ExponentialN` attempts count total attempts, and each newly scheduled operation reads the active `LiveConfig` policy. Sprint `12.16` validation passed. | Sprint 5.4 / Sprint `12.16` |
| Inference batch/SLO coordinator | At-Least-Once Event Processing plus dynamic `LiveConfig`: the first admitted delivery captures one immutable size/latency policy and monotonic handler-completion/publication-entry deadline. A batch flushes on size, compatibility-key change, or a sparse-collection cutoff equal to the smaller of one millisecond and one tenth of the captured latency budget. Before each command dispatch and immediately before an Engine publication begins, the shared predicate rejects expiry. Each completed command commits its semantic dedup ID independently, so later cancellation preserves earlier commits. If the batch handler has not returned by expiry, the transport cancels it and Nacks all receipts; a returned decision is settled as returned. The compatibility key binds `RunInference` to experiment/checkpoint identity plus input length and isolates other inference command kinds. No receipt is exposed during the batching window. These controls provide bounded semantic idempotency while Pulsar delivery remains at-least-once. | ✅ Done: shared deadline/sparse-batch policy **6 / 6**, complete Pulsar transport **31 / 31**, and rebuilt live Sprint `12.16` validation passed. | Sprint `12.16` |
| Apple host workload registry | Resource-scoped daemon lifecycle: host Training/Tune/RL/AlphaZero starts are keyed by workload family plus experiment hash and registered before their async body runs. Duplicate/reused keys fail; Stop cancels and joins exactly one live handle; unknown and terminal Stops fail; tombstones prevent reuse; bounded drain cancels and joins remaining work. | ✅ Done in Sprint `12.16`; full canonical validation passed. | Sprint `12.16` |
| At-least-once Pulsar consumer | At-Least-Once Event Processing | ✅ Done: opaque delivered receipts receive one handler disposition on one persistent scoped session; reconnect, drain, owned/borrowed cleanup, and plan-bound semantic deduplication are typed and tested. Returned decisions may precede broker acknowledgement and therefore are never retroactively Nacked merely because the deadline later passes. Semantic deduplication suppresses replayed external effects within its configured bounds; broker delivery remains at-least-once. | Sprints `5.18` / `8.16` (retained surface: `5.5`) |
| Semantic event identity | At-Least-Once Event Processing → idempotency | ✅ Done: after strict typed decode, `daemonCommandPlanId` canonicalizes the decoded domain/substrate/command and `daemonCommandEventId` derives opaque identity from that plan, command kind, and logical key. Alternate encodings agree; payload-byte hashing and public unwrapping are removed. | Sprint `8.16` (legacy helper from `5.5`) |
| Stateless `Deployment` (not `StatefulSet`) | Long-Running Daemons | ✅ The stateless Deployment, scoped one-numerical-worker-per-node placement, and profile-driven one-Engine Linux default are Done; positive expansion remains expressible. | Sprint 5.6 / Phase 69 |
| Required pod anti-affinity (`topologyKey: kubernetes.io/hostname`) | Long-Running Daemons | ✅ Done; service Engine pods use `jitml.compute-scope=service` and daemon-spawned Linux workload Jobs use `jitml.compute-scope=workload`, with required hostname anti-affinity and hard topology spread scoped to each selector. | Sprint 5.6 / Sprint 5.16 |

## Numerical Core Inventory

| Component | Implementation | Status | Owning Sprint |
|-----------|----------------|--------|---------------|
| Product truth registry and matrix floor | `src/JitML/Product/Matrix.hs` retains ProductRow identity, family/class/device claims, integration/e2e ids, demo panels, projection, and matrix-floor implementation. The exact publisher consumes the total opaque projection and Store-admitted evidence; no raw handle or declaration-derived row proves execution. | ✅ Done through Sprints `19.4` and `21.4`, including exact publisher/report admission and phase-specific non-fabricable ProductRow evidence. | Sprint `19.4` (retained identity surface Sprint `19.1`; payload closure Sprint `21.4`) |
| Product phase-status registry | `src/JitML/Product/PhaseStatus.hs` is a catalogue of the 70 product sprints (62 frozen legacy attestations, 8 evidenced sprints with declared obligations); `jitml docs status` derives each sprint's status, the open chain, and the unmet obligations from committed lane journals, the aggregate, validation records, the pending-control list, and the deletion ledger. | Implemented; ⏸️ Blocked only for closure behind Sprint `285.1`: a missing transcript or stale journal is `Unproven`, never Done. | Phase `288` (retained parser surface Sprint `19.2`) |
| Product closure-claim docs guard | `src/JitML/Lint/Docs.hs` retains closure-language scanning. The target guard consumes journal-derived phase state, production-path negative controls, per-model completed evidence, and an empty Pending Removal ledger. | Implemented: `src/JitML/Docs/Check.hs` consumes a `ClosureVerdict` projected from committed lane journals, the aggregate, validation records, the pending-control list, and the deletion ledger, so a hand edit cannot authorize a claim; ⏸️ Blocked only for closure behind Sprint `285.1`. | Phase `288` (retained scanner surface Sprint `19.3`) |
| Layer catalog (16: Dense, Embedding, Conv1D, Conv2D, Conv3D, ConvTranspose, ComplexDense, ComplexConv2D, BatchNorm, LayerNorm, GroupNorm, Dropout, ResidualBlock, ScaledDotProductAttention, MultiHeadAttention, RotaryPositionalEmbedding) | `src/JitML/Numerics/Catalog.hs`; rendered through `renderNumericalCatalog` | ✅ Done | Sprint 6.1 |
| Typed layer graph + pure reverse-mode autodiff | `src/JitML/Numerics/LayerGraph.hs` (enriched `LayerNode` with a `layerNodeOp :: LayerOp` carrying real per-node geometry — `ConvSpec`, `SpatialShape`/`PoolSpec`, `NormSpec`, `AttentionSpec`, `GeGLUSpec`, `AffineSpec`/`Shortcut`, `BlockSpec`, `PatchSpec` — plus correct forward + `backward_data` + `backward_weights` per node and the `maxInputFiniteDifferenceError` input-gradient oracle), `JitML.Numerics.Autodiff`. Multi-tensor params pack into the flat `layerWeights`/`layerBias` via `opWeightSegments`/`opBiasSegments`. | ✅ Done through Phases `233`–`241`: finite-difference-validated graph operations, device kernels, the single checkpoint/admission path, and graph-backed training/serving are closed. Literal row architectures and their evidence then closed in Phases `242`–`246`. | Sprints `23.1` / `23.2` / `23.3`; Phases `236`–`246` |
| Real-valued activations (8: Relu, LeakyRelu, Elu, Silu, Gelu, Tanh, Sigmoid, Softmax) | `src/JitML/Numerics/Catalog.hs` | ✅ Done | Sprint 6.2 |
| Complex-valued activations (3: ComplexModRelu, ComplexCardioid, ComplexZRelu) | `src/JitML/Numerics/Catalog.hs` | ✅ Done | Sprint 6.2 |
| Spectral / frequency-domain ops (10: FFT, FFTAlongAxis, IFFT, IFFTAlongAxis, RFFT, IRFFT, STFT, DCT, ComplexConjugate, ComplexMatMul) | `src/JitML/Numerics/Catalog.hs` | ✅ Done | Sprint 6.3 |
| Optimizers (13: SGD, MomentumSGD, NesterovSGD, RMSProp, Adagrad, Adadelta, Adam, AdamW, LAMB, LARS, Lion, AdaFactor, Shampoo) | `src/JitML/Numerics/Catalog.hs` | ✅ Done | Sprint 6.4 |
| Schedulers (9: Constant, Linear, Cosine, CosineWithWarmup, Exponential, Polynomial, OneCycle, Piecewise, ReduceOnPlateau) | `src/JitML/Numerics/Catalog.hs` | ✅ Done | Sprint 6.4 |
| Loss functions (10: CrossEntropy, BinaryCrossEntropy, SparseCrossEntropy, Focal, MSE, Huber, IoU, Dice, KLDiv, Contrastive) | `src/JitML/Numerics/Catalog.hs` | ✅ Done | Sprint 6.5 |
| Dhall numerical mirror and cross-type audit | `dhall/numerics/`, `src/JitML/Numerics/Schema.hs`, `src/JitML/Lint/DhallNumerics.hs`; reflected emission via `src/JitML/Service/CatalogSchema.hs` (`jitml internal dhall-schema --catalog numerics\|rl\|all`) with a `jitml-unit` file ≡ emitted parity case | ✅ Done; reflected catalog emission landed 2026-06-23 (numerics + RL leaves emitted from the Haskell catalogs, drift fails in both directions) | Sprint 6.6 / Phase 5 |
| Experiment Dhall fixtures that exercise the catalog | `experiments/mnist.dhall`, `experiments/mnist-tune.dhall`, `experiments/cartpole.dhall` | ✅ Done | Sprint 6.6 |

## JIT Codegen Components

| Component | Implementation | Status | Owning Sprint |
|-----------|----------------|--------|---------------|
| Apple Silicon engine (Metal codegen + fixed bridge) | `src/JitML/Engines/{MetalBridge,MetalRuntime,MetalLocal,HasEngine,Loader}.hs` plus `src/JitML/Codegen/{RuntimeSource,Metal,MlpMetal}.hs`; Haskell renders MSL + launch metadata, persists `./.build/jit/apple-silicon/<hash>.metal.json`, and the fixed bridge compiles/dispatches through `MTLDevice.makeLibrary(source:options:)` with fast math off. MLP forward/backward/batch entrypoints route generated MSL through the same bridge ABI. No generated Swift package, Tart `swift build`, generated dylib copy-out, or per-kernel Apple `dlopen` path remains in the core cache miss. | ✅ Done; Sprint `7.11` landed the fixed bridge and Sprint `16.9` live-validated it on Apple Silicon | Sprints 7.5, 7.11, 16.2, 16.5, 16.9 |
| Linux CPU engine (oneDNN codegen + local FFI fixture) | `src/JitML/Engines/{CpuFeatures,Engine,HasEngine,Loader,Local,OneDnnRuntime,TuningBenchmark}.hs`, `src/JitML/Codegen/{RuntimeSource,OneDnn}.hs`; generated oneDNN C++ inputs under `./.build/jit-src/linux-cpu/<hash>/`; local identity/reorder, reduction, dense/matmul, convolution, normalization, attention/matmul, and embedding/reorder kernels compile with `g++ ... -ldnnl` through the shared cache artifact loader, load with `dlopen`, run through the Haskell FFI, report the loaded `jitml_kernel_family_name` plus `jitml_kernel_output_count`, dispatch generated-family requests through the local Linux CPU `HasEngine` interpreter, include `artifact-abi=<os>-<arch>` and `reduction-block=256` in the local toolchain fingerprint, probe AVX2/AVX-512 through typed subprocesses for the oneDNN micro-kernel knob, probe `libdnnl` package/header/link visibility through typed subprocesses, and measure Linux CPU benchmark candidates through generated FFI output digests | ✅ Done for Sprint 7.3; Sprint 7.6 owns first-cache-miss benchmark invocation and within-substrate run-to-run equality | Sprints 7.3, 7.6, 7.7 |
| Linux CUDA engine (CUDA C codegen) | `src/JitML/Engines/{CudaLocal,CudaRuntime,Engine,HasEngine,Rng}.hs`, `src/JitML/Codegen/{RuntimeSource,Cuda}.hs`; generated CUDA inputs under `./.build/jit-src/linux-cuda/<hash>/`; host SplitMix64 RNG, generated no-curand metadata, deterministic no-atomic reduction source, host-callable CUDA `jitml_kernel` wrapper with device-buffer launch/copyback, guarded CUDA local loader, `LocalCudaEngine` metadata-checking dispatch, host reduction partial-count/finalization helpers, typed `nvcc` / `nvidia-smi` / `ldconfig` CUDA runtime probes, generated family/output-count metadata, cuBLAS Dense/MHA generated-family calls, cuDNN Conv2D/Conv3D/BatchNorm/LayerNorm generated-family calls, weighted CUDA family bodies for Conv2D / Conv3D / BatchNorm / LayerNorm / Embedding / MHA, and nvcc forward/backward MLP network kernels (`src/JitML/Codegen/MlpCuda.hs` + `src/JitML/Numerics/MlpCuda.hs`), whose `src/JitML/Codegen/MlpCuda.hs` MLP device seam holds persistent CUDA device weight buffers and uses per-weight batch-gradient kernels — weights are uploaded to the device once per fixed-parameter phase rather than per call, hoisting the per-batch `cudaMalloc` and host-to-device weight copy out of the per-call kernel path | ✅ Done (Phase 7 code surface; live CUDA path re-validated on the RTX 5090). The current Phase `29` product lane validates the generated cuBLAS/cuDNN family source, MLP forward/backward kernels, weighted families, product-row publisher, integration/e2e, live Playwright, and every-row speedup table on the RTX 5090: `jitml-backends --linux-cuda` **22 / 22**, `jitml test all --linux-cuda` **10 / 10**, live Playwright **71 / 71**, and **55 / 55** ProductRows eligible and faster than `linux-cpu` (withdrawn 2026-08-16; the measured lane run reported `eligible: 50`, `errors: 5` and Exit item `29` is unmet). | Sprints 7.4, 7.7, 15.11, 15.12 / Phase 29 |
| Haskell-owned runtime JIT source generation | `src/JitML/Codegen/{RuntimeSource,Cuda,MlpCuda,OneDnn,Metal,SourceFile}.hs`; every general-family, MLP, and typed-layer-graph device compiler input is rendered by Haskell into the content-addressed build/cache tree, with no checked-in generated compiler-input directories. The deleted `RuntimeOperations{Cpu,Cuda,Metal}` structural renderers are not part of the current source inventory. | ✅ Renderer discipline is retained; current device kernels are generated from Haskell-owned source renderers. | Sprint 7.7 / Phases `237`–`241` |
| Kernel handle, cache hit/miss, artifact loader, and engine envelope surface | `src/JitML/Engines/{Engine,Loader}.hs`; `KernelHandle`, `JitCacheStatus`, `KernelArtifact`, `KernelInputs`, `KernelOutputs`, `EngineEnvelope` | ✅ Done | Sprints 7.1, 7.2 |
| Content-addressed cache key shape | `src/JitML/Cache/Key.hs`; `KernelSpec` hashes `(canonical payload, kind, substrate, toolchain-fingerprint, rendered-source payload, tuning choice)` | ✅ Done | Sprints 2.3, 7.7 |
| Cache root layout | `src/JitML/Cache/Layout.hs`; default `./.build/jit/<substrate>/<hash>.<ext>` plus `manifest.json` path resolution | ✅ Done | Sprint 2.3 |
| Cache manifest index | `src/JitML/Cache/Manifest.hs`; JSON round-trip, lookup, upsert, read, and atomic write helpers | ✅ Done | Sprint 2.3 |
| Apple generated-dylib symlink surface | Deleted (`src/JitML/Cache/Symlink.hs` removed). Apple uses the process-stable fixed bridge plus `.metal.json` source metadata; Linux shared-object loading is unchanged. | ✅ Deleted by Sprint `7.11` | Sprint 7.11 |
| Hardware auto-tuning | `src/JitML/Engines/{Tuning,TuningBenchmark,TuningStore,TuningCache}.hs`; `TuningChoice` is a cache-key input and generated-source metadata string; per-substrate knob spaces, deterministic defaults, deterministic-only cuDNN choices, stable benchmark candidate plans, pure measured-result selection/ranking, generic measurement collection with SHA-256 output digests, Linux CPU oneDNN FFI candidate measurement, guarded CUDA/Metal runtime-preflight runner boundaries, JSON persistence of selected measured choices by substrate/base hash, and persisted-choice cache-key derivation are checked in | ✅ Done; Linux CPU / CUDA / Metal candidate runners are guarded by runtime probes, and live CUDA/Metal candidate execution is validated when the matching device is visible | Sprint 7.6 / Sprint 15.15 / Sprint 16.3 |
| Apple Silicon host↔cluster inference contract | `src/JitML/Proto/Inference.hs`, `src/JitML/Service/Runtime.hs`, and `proto/jitml/inference.proto` define the values-model forward: the cluster forwards raw `RunInference` / `CheckpointCompareCommand` / `AdversarialMoveCommand` payloads to `inference.command.apple-silicon`, and the host Engine publishes the matching result directly to the request's reply topic. Sprint `5.11` adds the parallel host-command topic family for Metal-backed Training/RL/Tune starts. | ✅ Done; the superseded Apple refs/event RPC is removed by Sprint `16.12`, the values-model forward is live-validated, Sprint `5.11` extends the contract to Apple host-resident Training/RL/Tune command starts, and Sprint `16.10` validates the full Apple lane through those host-command subscriptions. | Sprint 7.5 / Sprint 16.4 / Sprint 5.11 / Sprint 16.10 / Sprint 16.12 |
| Apple host workload cancellation | `JitML.Service.HostWorkloadRegistry` refines workload-family/experiment-hash keys, registers supervised handles before their bodies run, rejects duplicate/reused Starts and unknown/stopping/terminal Stops, and retains tombstones. Stop cancels and joins exactly one claimed live action before success; bounded drain closes admission and cancels/joins all remaining actions. | ✅ Done in Sprint `12.16`; successful host cancellation and bounded drain passed the full validation gate. | Sprint `12.16` (safe boundary: Sprint `5.18`) |

## Training Workload Surfaces

| Component | Implementation | Status | Owning Sprint |
|-----------|----------------|--------|---------------|
| Supervised training summaries | `src/JitML/SL/{Canonicals,Classifier,Architecture,Dataset,Regression,TrainingExecution}.hs`; the command surface in `src/JitML/App.hs` delegates staged-byte decoding, exact partitioning, row-specific `ArchitectureSpec` resolution, and training to `TrainingExecution`, which runs the canonical `LayerGraph` through the selected substrate via `trainClassifierGraphAllEpochs`. `TrainingMetrics` carries the trained graph, and that same graph is persisted, admitted, reloaded, and served. The former parallel `[LayerSpec]` / `[LayerState]` program and decorative `archLayerGraph` description are historical, superseded by Phases `233`–`246`. Dense, DeepDense, Conv2D/LeNet, residual, wide-residual, ResNet-50, ViT, and California regression rows retain substrate-backed coverage, and the live linux-cpu Sprint `8.12` matrix materialized every canonical row from SHA-pinned staged MinIO bytes. | ✅ Done through Phase `246`: the canonical LayerGraph owns training, checkpoint construction/admission, reload, serving, literal architectures, convergence, and completion evidence. | Sprint 8.1 / Sprint 8.12 / Sprint 8.14 / Sprint 15.4 / Phase 13 / Sprints `10.6`, `10.12`, `23.1`–`24.5` |
| Exact supervised runtime evidence | `TrainingMetrics` requires the exact training-returned trained graph/runtime artifact, initial JMW1 bytes, final JMW1 bytes, verified dataset-at-read digest, observed optimizer-update count, and one finite dimension-checked held-out input/output probe produced by the training-returned model. The count is recorded only after every epoch/batch loop succeeds and is carried through Writer and Product Publisher; both require equality with the origin-bound `SupervisedPlan`, completion, and manifest rather than re-minting it. Generic execution requires and actually uses its one exact plan seed for initialization and epoch ordering; local generic identity includes canonical row/dataset/model, substrate, seed, and every budget. Product publication uses the authoritative projection origin; public/daemon training embeds the canonical composite execution origin. A finite below-bar generic run succeeds without an eligible checkpoint/completed event, and absent optional legacy weight lists do not gate that miss; a passing generic supervised-graph payload remains outside ProductRow reporting. Product Publisher requires exact processed examples and the canonical four finite metric rows. Supervised-graph refinement requires runtime/manifest/completion dataset digests to equal the canonical pinned training/evaluation read digest and binds manifest convergence rows plus TensorBoard run/prefix/tags to `CompletedTraining`. Mounted Linux workers write passing envelope bytes directly through in-cluster MinIO and publish only after the current-ETag CAS returns `PointerWritten` for the exact manifest. The frozen Sprint-`10.6` `cifar10-vit` V2 contract recorded patch size/stride `4/4` over `32×32×3` with token-mixing count `64`; its exact plan used 2,000 training examples, five epochs, batch size 128, 10,000 processed examples, 80 successful optimizer updates, and the typed `1.5e-3` learning rate. It fit RGB means and positive scales from the raw training partition only, applied them unchanged to train/validation/test model inputs, retained the raw `[0,1]` parity probe, and persisted the repeated elementwise transform. That exact frozen-Mixer identity was not a literal-architecture claim and is not the current architecture. MNIST/Fashion digest the exact verified train and test image/label objects actually read; archive-backed rows digest the exact verified archive from which their used partitions are materialized. California Housing splits raw rows first, fits hidden `RegressionStandardization` values on the raw training partition only, applies them unchanged to held-out data, persists the feature transform plus target inverse-transform in `median-house-value` units, and probes the trained model with a raw held-out row. | ✅ The Sprint `10.6` evidence boundary remains current inside the single-envelope trained-graph design closed by Phases `235`–`246`. | Sprint `10.6`; Phases `235`–`246` |
| Deterministic canonical classification epoch order | `JitML.SL.Architecture.trainCanonicalArchitectureWithDeviceSelected` keeps the fixed-order selected trainer as a separate path, but canonical ProductRow execution derives one SplitMix stream from `(clfSeed, one-based epoch)`, emits one word per complete training example, and stable-sorts ascending on `(word, originalIndex)` before batching. Only training is permuted; validation/test remain fixed. The authoritative example/batch quantities, batch geometry, examples-processed total, and actual successful-update count are unchanged. `JitML.Tune.Catalog` continues to use the fixed-order selected trainer for exact-update trial/rung replay. | ✅ Done in Sprint `10.6`; the final immutable-image typed ViT recipe passed the unchanged **0.25** bar at `test_accuracy=0.275`. The earlier **0.173 → 0.181 → 0.227 → 0.237 → 0.266** chronology remains diagnostic. | Sprint `10.6` |
| Canonical SL problem set | `src/JitML/SL/Canonicals.hs`; deterministic coverage in `test/sl-canonicals/Main.hs`; `trainableCanonicalCohort` covers all eleven rows and is the product cohort; live MNIST data staging/training is exercised through `jitml internal upload-dataset`, `jitml train`, and the live SL canonical case; Fashion-MNIST image/label pins, CIFAR-10/CIFAR-100 archive pins plus archive-backed binary-batch parser coverage, California Housing archive pin plus archive-backed regression-row parser/device-MSE-trainer coverage, and Tiny ImageNet archive pin plus Zip64/JPEG tensor materialization coverage are present; the focused linux-cpu live 8.12 matrix fetched all staged artifacts from MinIO and ran bounded train/eval for every row | ✅ Done; the product cohort, real artifacts, completed fixed-budget trained artifacts, and model-owned convergence statistics are closed for the `linux-cpu` baseline | Sprint 8.1 / Sprint 8.12 / Sprint 8.14 / Sprint 15.4 / Phase 13 |
| Canonical RL environments (cartpole, mountain-car, lunar-lander, KeyDoorGrid; optional atari-subset) | `src/JitML/RL/Environments.hs`; `src/JitML/RL/Simulator.hs`; `src/JitML/RL/ALE.hs`; catalog metadata and native simulator dynamics for canonical environments. Canonical environments now run vectorized through the real, product-reachable `JitML.RL.VecEnv`, which steps ~16 parallel environment instances per rollout and batches their observations through the network in a single device call per step. `KeyDoorGrid-v0` is the repo-owned visual discrete-control environment for default demos and required canonical examples, with deterministic seeded maps, legal-action masks, vector/grid observations, generated render frames, and checked-in `experiments/key-door-grid.dhall` coverage. `atari-subset` remains optional runtime support only when a generated or externally supplied ALE runtime shim is available, with ROMs supplied explicitly through `RunConfig.atariRomPath`, `JITML_ATARI_ROM`, or `JITML_ALE_ROM`; local ROM files belong under ignored `./.roms/`. The repository has no checked-in C/C++ ALE adapter source; all project-owned native/JIT compiler inputs are Haskell-generated into the build/cache tree. | ✅ Done for native canonical environments and default copyright-free visual demo coverage; optional ALE execution remains manual/runtime-only. | Sprint 8.3 / Sprint 8.8 / Sprint 8.9 |
| RL Algorithm catalog and local rollout surface | `src/JitML/RL/Algorithms.hs`; `dhall/rl/Schema.dhall` mirror/audit; measured command summaries in `src/JitML/App.hs`; typed runtime primitives in `src/JitML/RL/{Policy,Buffer,AsyncBuffer,EpisodeEnvelope,Framework}.hs`. Traditional trainers return opaque positive measured transition/update counters and a closed artifact containing an ordered finite learning curve plus exact keyed final evaluation. Linux and Apple publication emit plan-bound `IterationSummary` telemetry and `EvaluationOutcome` evidence events; `EpisodeEnvelope` remains a trajectory/animation projection rather than evidence identity. | ✅ The retained algorithm/runtime baseline and Phase `252` evidence separation are validated. | Sprint 8.4 / Sprint 9.12 / Sprint 9.14 / Sprint 15.5 / Phase 13 / Phase `252` |
| Replay/rollout trajectory determinism | `jitml-rl-canonicals` compares fresh same-seed real trainer rollouts over named environment dynamics, live RL events exercise real stepping through the daemon path, and typed replay payloads are consumable by browser animations | ✅ Done for product closure; the browser replays trajectories produced by completed fixed-budget trained artifacts in the full model matrix | Sprint 8.4 / Sprint 11.9 / Sprint 15.5 / Phase 14 |
| Schedules, action distributions, action noise, target networks, GAE, callbacks, logger, evaluator | `src/JitML/RL/Framework.hs`; typed framework catalog, run plan, evaluator, and callback surfaces | ✅ Done | Sprint 8.5 |
| Training loops as typed pipelines | Plan/Apply command rendering in `src/JitML/Plan/Plan.hs` and `src/JitML/App.hs`; `JitML.RL.TrainerExecution` routes compiled RL plans to real trainers and keeps evaluation-only ALE separate from proof-bearing trained artifacts. Traditional completion exact-checks trainer-measured transitions against the plan, carries trainer-measured updates into `TrainingEvidence`, derives final metrics from the complete keyed `EvaluationSet`, and uses measured training transitions as checkpoint/completion progress. `JitML.SL.Classifier` owns IDX/CIFAR decode and the classifier primitive, `JitML.SL.TinyImageNet` owns Zip64/JPEG materialization, `JitML.SL.Regression` owns California Housing standardization and MSE training, and `JitML.SL.Architecture` owns all-row device-backed classifier training over decoded examples. `JitML.Training.Budget` defines the pure budget/completion witness: SL, RL, and tuning protocols separate proof-free candidate events from completion variants that carry mandatory `CompletedTraining`; no completed event represents that proof as `Maybe`. | ✅ Retained typed-loop, supervised-graph payload, admission, and Phase `252` RL foundations are validated. | Sprints 8.6, 8.12, 8.14, 15.4 / Phase 13 / Sprints `10.6`, `10.12`; Phases `235`–`246` / Phase `252` |
| Train/test/validation splits + convergence-and-performance metrics | `src/JitML/SL/Architecture.hs` (`trainArchitectureWithDeviceSelected`, `crossEntropyArchitectureWithDevice`, `SlRunMetrics`), `src/JitML/SL/TrainingExecution.hs` (`TrainingMetrics`, exact classification materialization/partitioning, trainer-owned observed-update projection), `src/JitML/SL/Regression.hs` (raw train/held-out split followed by train-only `RegressionStandardization` fitting), `src/JitML/SL/ConvergenceThresholds.hs`, `src/JitML/RL/ConvergenceThresholds.hs` (`FixedBudgetRlConvergenceRow`, `HerGoalMetric`, `AlphaZeroGameConvergenceRow`), and the SSoT `documents/engineering/training_metrics_and_splits.md`; classification uses training, selection-validation, and held-out test data, while California Housing splits raw rows before fitting any feature/target statistics. Losses are real cross-entropy/MSE values, and `examples_processed` is a non-wall-clock throughput metric; RL has pure fixed-budget rows for all advertised algorithms, HER goal metrics, and per-game AlphaZero arena/legal-move/MCTS metrics. | ✅ Done for retained split/metric definitions and the training-returned exact supervised-graph evidence/binding gate. | Sprint 8.13 / Sprint 8.14 / Sprint 9.13 / Sprint 9.14 / Sprint 13.2 / Sprint 13.3 / Sprint `10.6`; Phases `235`–`246` |
| RL algorithm catalog (15 entries: 5 OnPolicy — PPO, A2C, TRPO, MaskablePPO, RecurrentPPO; 5 OffPolicy — DQN, QR-DQN, DDPG, TD3, SAC; 4 Specialized — CrossQ, TQC, ARS, HER; 1 SelfPlay — AlphaZero) | `src/JitML/RL/Algorithms.hs` (catalog); one module per algorithm under `src/JitML/RL/Algorithms/{Ppo,A2c,Trpo,MaskablePpo,RecurrentPpo,Dqn,QrDqn,Ddpg,Td3,Sac,CrossQ,Tqc,Ars,Her}.hs` aggregated by `Registry.algorithmModuleRegistry`. The algorithmic seam includes `JitML.Numerics.Mlp`, real on-policy/off-policy/continuous/ARS/HER trainers, `PolicyValueNet` for AlphaZero, `jitml rl train` dispatch through `App.runTrainerEpisodes`, `.jmw1` checkpoint writes for trained weights, replay/transcript artifact writes, nvcc forward/backward CUDA kernels for the `JitML.Numerics.Mlp` interface, and live daemon-dispatched RL / AlphaZero validation; Sprint `9.12` removes remaining reward-derived projection helpers while Phase `13` consumes trained-policy artifacts for train/eval/rollout/self-play | ✅ Done; per-algorithm fixed-budget convergence, checkpoint eligibility, and UI/e2e consumption evidence are present in the `linux-cpu` baseline | Sprints 9.1–9.5, 9.12, 9.14, 15.8, 15.9 / Phase 13 |
| Substrate MLP device seam (`mlpDeviceForSubstrate` / `rlDeviceForSubstrate`) | `src/JitML/Numerics/MlpDeviceSelect.hs` resolves the CLI `--substrate` to the JIT-compiled `MlpDevice` (`oneDnnMlpDevice` / `cudaMlpDevice` / `metalMlpDevice`); `rlDeviceForSubstrate` is the single DRY seam the 13 MLP-backed RL trainers route through. **ARS is the lone no-MLP exception** (finite-difference random search, no network forward/backward). `App.runTrainerEpisodes` probes the device (`probeMlpDevice`) and fails closed before dispatch; SL architecture training, device-backed AlphaZero MCTS leaf evaluation, and device-backed tuning trials route through the same seam. `JitML.SL.Architecture` composes batched forward, batch-gradient, and input-gradient calls so the full canonical SL cohort is no longer gated by `denseMlpCohort`. | ✅ Done for the device-selection seam, exact supervised-graph artifact validation, and persisted admission. | Sprints 8.10 / 8.11 / 8.12 / 9.10 / 9.11 / Phase 13 / Sprints `10.6`, `10.12`; Phases `235`–`246` |
| RL correctness checks (run-to-run determinism + statistical convergence + property tests) | deterministic local tests in `test/rl-canonicals/Main.hs` compare two fresh runs against each other on the same substrate/seed plus property assertions; live PPO/cartpole convergence and `RunConfig` step/eval episode consumption are validated through daemon-dispatched jobs (no committed trajectory or reward-distribution files per [../README.md → Snapshot targets → Numerical-fixture prohibition](../README.md#snapshot-targets)); Sprint `9.12` broadens this to every algorithm and game workflow without synthetic helpers | ✅ Done; deterministic/property foundations, RL fixed-budget convergence coverage, and infer-before-complete negative checks are validated for the `linux-cpu` baseline | Sprint 9.4 / Sprint 9.12 / Sprint 9.14 / Sprint 12.15 / Sprint 15.6 / Phase 13 |
| AlphaZero-style self-play and persistent MCTS state | `src/JitML/RL/AlphaZero.hs` provides game state/move helpers, `GameOutcome` terminal/winner/draw rules for Connect 4/Othello/Hex/Gomoku, and arena summaries; `src/JitML/RL/AlphaZero/{Mcts,SelfPlay,PolicyValueNet}.hs` carry the recursive PUCT search tree (visit-count + transposition table), self-play buffer with `bufferTranscriptHash` and CBOR round-trip, arena win-rate promotion measurement, the two-headed policy/value network (`networkPolicyValue`, `mctsVisitDistribution`, `mctsVisitDistributionWithDevice`, `trainPolicyValueNetOnSamples`), position-aware pure `PriorOracle` wiring from the real network forward pass via `runSelfPlayWithOracleFactory`, effectful `PriorOracleIO` wiring for substrate-backed leaf evaluation, `.jmw1` checkpoint writes from `jitml rl alphazero self-play`, and `alphazero-transcript` artifacts containing sampled states, MCTS visit distributions, and outcome labels. Phase `19` hardening on 2026-07-15 makes each declared optimizer update evaluate the complete ordered sample batch against one immutable parameter snapshot, average its gradients, and perform exactly one Adam step; `policyValueTrainingSamplesSha256` content-addresses every ordered state, visit distribution, and outcome so completion evidence binds the samples actually optimized. `StartAlphaZeroRun` carries a versioned resolved `AlphaZeroPlan` / `PlanId` through Linux Jobs and Apple host commands; exact `GenerationCompleted` plus `ArenaCompleted` evidence enters `JitML.Run.WorkloadContract`. | ✅ Done in Sprint `9.17`; the plan route and retained game/runtime/product surfaces are validated. | Sprint 9.5 / Sprint 9.10 / Sprint 9.12 / Sprint 9.14 / Sprint `9.17` / Sprint 15.9 / Phase 14 |
| Perfect-information game, two-headed network, and arena summary surface | `src/JitML/RL/AlphaZero.hs`; canonical game catalog, per-game terminal/winner/draw evaluators, Connect 4 two-headed network metadata, policy/value network training, and arena summary helpers; Sprint `14.1` requires MCTS/value traces and interactive replay payloads for every adversarial game | ✅ Done for product closure; value/MCTS traces render from completed per-game trained artifacts | Sprint 9.5 / Sprint 9.12 / Sprint 17.2 / Phase 14 |
| Canonical adversarial games (Connect 4, Othello, Hex, Gomoku) | `src/JitML/RL/AlphaZero.hs` `canonicalGames` lists all four; `initialConnect4`, `initialOthello`, `initialHex`, `initialGomoku` plus per-game `applyMove` rules, `GameOutcome` terminal/winner/draw evaluators, pass-aware Othello replay, and per-game two-headed network metadata (`connect4Network`, `othelloNetwork`, `hexNetwork`, `gomokuNetwork`); the typeclass `PerfectInformation` admits all four games; per-game self-play and terminal evaluation are exercised by `jitml-rl-canonicals` as run-to-run determinism plus rule-conformance properties; Sprint `14.1` adds browser render/replay/step controls for all four games | ✅ Done for no-caveat closure; rules/typeclass coverage, completed fixed-budget self-play artifacts, and UI/e2e proof are present for all four games | Sprint 9.6 / Sprint 9.12 / Sprint 9.14 / Sprint 14.1 / Sprint 14.4 |
| Hyperparameter tuning (sampler × scheduler × pruner) | `src/JitML/Tune/Catalog.hs` covers the full target sampler catalog (`Grid`, `Sobol`, `Random`, `TPE`, `GPBO`, `GeneticAlgorithm`, `NSGA2`, `MuLambdaES`, `CMAES`, `EvolutionStrategies`, `PBT`), Fifo/SuccessiveHalving/Hyperband/ASHA, and none/median/percentile catalogs; `experiments/mnist-tune.dhall` decodes to the local TPE / ASHA / MedianPruner ADT and drives the current `jitml tune` renderer; `trialObjectiveResultWithDevice` trains each sampled trial through the selected JIT `MlpDevice` and returns checkpointable weights; local `jitml tune` promotes the best preview trial into `.jmw1`, emits a `tune-trials` artifact, and live worker Jobs promote measured trial weights into `jitml-checkpoints` while retaining `jitml-trials` transcripts. The canonical versioned `TuningPlan` plus `PlanId` is the sole semantic input to local, Linux worker, and Apple host execution. The exact executor retains optimizer state across measured rungs, shares ASHA rung history across arrivals, records every terminal disposition and actual update count, and promotes only measured trials that reach the plan ceiling. The product live-completion fixture derives the registered `hyperparameter-tuning` row and Catalog schedule: TPE/ASHA/MedianPruner, seed `1729`, `128` trials, a 1000-optimizer-update ceiling allocated through eta-derived rungs, parallelism one, one promotion, target `1.0`, and slack `0.05`; a reduced transport smoke cannot mint product completion. `JitML.Proto.Tune` carries the plan-correlated command/event byte contract. Apple trials are host-resident after Sprint `5.11`; Phase `14` owns browser sweep control/visualization. | ✅ Done through Sprint `12.16`; rebuilt live completion proof passed in the canonical integration block. | Sprint 9.7 / 9.11 / 9.12 / Sprint `9.17` / Sprint 10.10 / 15.10 / 16.10 / Phase 14 / Sprint `12.16` |
| Trial storage and resume summary surface | `src/JitML/Tune/Catalog.hs` (key/summary helpers) + `src/JitML/Tune/Resume.hs` (`persistTrialTranscript`, `replaySweep` over `HasMinIO`) | ✅ Done; resume round-trip is validated against filesystem-backed `HasMinIO` and live MinIO persistence/replay is validated by `jitml-integration` | Sprint 9.7 / Sprint 15.10 |

## Checkpoint and Inference Components

Phase `278` implements `JitML.Product.ServedMetric` at supervised publication:
the held-out set read from pinned dataset bytes is replayed through Store's
opaque admitted manifest and physical `supervised.weights` tensor before a
ProductRow becomes eligible. Coherently readdressed manifest and weight
substitution controls and fresh lane journals remain required for closure.
The same replay applies `JitML.Product.LearningSignal`: actual classification
correct counts must beat the exact held-out majority and uniform-binomial
controls; actual regression predictions must strictly beat the held-out mean.
`JitML.Test.Report` binds the policy version into supervised scenario contract
digests. The independent convergence-anchor obligation remains with Phase `278`.

| Component | Implementation | Status | Owning Sprint |
|-----------|----------------|--------|---------------|
| Self-describing checkpoint envelope | `JitML.Checkpoint.Format` serializes every checkpoint through one `RawCheckpointEnvelope`: a payload-variant tag, raw 32-byte `sha256(exact canonical body bytes)`, and those body bytes. The object address is `sha256(exact outer bytes)`. One canonical decode verifies both byte identities, then the typed `RawCheckpointBody` selects `RawWeightOnlyBody` or `RawSupervisedGraphBody`; there is no decoder cascade or fall-through. `checkpointWireVersion`, `checkpointWireVersionV2`, and `RawCheckpointBodyV2` remain internal tag/DTO names only. The former 134-byte frozen-V1 golden, legacy decoder, dead V3 encoder, and parallel canonicalizer are deleted. `StoredCheckpoint` exposes the outer SHA and retains a `Maybe` supervised-body SHA (`Just` only for the supervised-graph payload). | ✅ Phase `235` closed the one-envelope migration and deletion gates. | Phase `235` (superseding the Sprint `10.6` multi-version design) |
| Exact supervised-graph writer and runtime binding | `RawSupervisedRuntimeOrigin` is closed over `RawProductRowProjectionOrigin` and `RawGenericSupervisedExecutionOrigin(rowId, canonicalPlanTransport)`. Product refinement binds the addressed payload row/`PlanId` to exactly one substrate projection and the ProductRow experiment hash. Generic refinement requires origin row = payload row = authoritative canonical problem/ProductRow, reparses and canonicalizes the exact `SupervisedPlan`, binds substrate/experiment/budget/executed seed, and rejects a ProductRow experiment identity. The addressed composite origin, not `PlanId` alone, authorizes the row semantics. `completedSupervisedRuntimeForTraining` owns the strict ProductRow path; `attemptGenericSupervisedRuntimeForTraining` returns either a typed finite below-bar miss with no eligible checkpoint/event or a passing generic completion that remains non-product. Optional legacy weight lists never gate an absent-list miss. Both bind exact initial/final JMW1 hashes and the canonical pinned training/evaluation read digest to runtime/manifest/completion; manifest convergence rows and TensorBoard run/prefix/tags bind `CompletedTraining`. `writeLocalCompletedSupervisedCheckpoint` / `writeMinIOCompletedSupervisedCheckpoint` require non-optional completion plus that refined artifact. Mounted/Apple-host writers read the current pointer ETag, CAS with that expectation, require `PointerWritten` for the exact stored manifest, and only then publish the completed event; conflict is a typed non-publication. Generic weight-only writers remain only for non-supervised use and reject authoritative supervised rows, supervised completion budgets, and reserved supervised tensor names. | ✅ The Sprint `10.6` binding remains current inside the one-envelope, trained-graph design closed by Phases `235`–`240`. | Sprint `10.6`; Phases `235`–`240` |
| Supervised physical/virtual weight layout | A supervised-graph payload binds its exact typed graph and graph-ordered parameter count to exactly one physical `supervised.weights` JMW1 blob and one graph-ordered `FlatWeightLayout` spec of that full length. Per-node operator metadata owns the packed weight/bias segment geometry; redundant per-layer physical blobs are not persisted. | ✅ Done through Phases `239`–`240`. | Sprint `10.6` / Phases `239`–`240` |
| `.jmw1` dense weight blob format | `JitML.Checkpoint.WeightCodec` retains the `JMW1` magic, CBOR `F64`/element-count header, and exact little-endian dense payload. Decode rejects truncation, trailing bytes, non-finite values, and count mismatches. Supervised-graph refinement requires the decoded vector length to equal the trained graph's parameter count and the one full-length graph-ordered `FlatWeightLayout`. | ✅ Retained physical codec and strict supervised-graph binding are Done through Sprint `10.6` and Phases `239`–`240`. | Sprints `10.2` / `10.6`; Phases `239`–`240` |
| Typed-graph supervised execution | `src/JitML/SL/Architecture.hs` trains the canonical `LayerGraph` through the selected device-backed classifier path; `[LayerSpec]` / `[LayerState]` remain only as the Dense-family initialization adapter. `RawCheckpointBodyV2` and `RawSupervisedRuntimePayload` remain current internal DTO names, but the supervised body carries task/transforms alongside trained graph metadata rather than a structural-operation program. `JitML.Checkpoint.Store` reconstructs the admitted graph, injects `supervised.weights`, refines the reloaded structure, applies transforms outside the graph, and serves through the shared pure `LayerGraph.runLayerGraph`; Apple Silicon and Linux CUDA supervised serving delegate to that same deterministic path. The former `RuntimeBackendExecutor` and generated/engine `RuntimeOperations*` modules are deleted and cannot act as an executor or fallback. | ✅ Done through Phases `237`–`246`: typed-graph training, checkpointing, reload, literal architectures, and serving are closed. | Phases `237`–`246` |
| Persisted-address admission | `JitML.Checkpoint.Store` starts from an opaque manifest address, fetches exact envelope bytes, and verifies the outer/body identities. It derives the required snapshot id from the scoped graph or, for zero payload objects, canonical CBOR over `jitml-snapshot-v1`, the exact logical manifest, and `[]`; requires exactly one matching immutable commit; validates its sorted canonical-original → exact-scoped → payload-SHA descriptor; reverses that mapping to reconstruct the logical manifest and re-derive the snapshot id; and fetches/hashes every scoped object. Only then does it return opaque `AdmittedCheckpoint`, after which `requireAdmittedCompletedCheckpoint` may perform final completion refinement. A structural completion precheck cannot mint persisted proof. Legacy unscoped non-empty manifests and commitless legacy empty manifests remain decode/inspection-only and cannot satisfy committed-snapshot admission. | ✅ Done, including the Phase `262` committed-snapshot extension and live validation. | Sprint `10.12` / Phase `236` / Phase `262` |
| Stable pointer-selected reads | `admitLatestCheckpoint` reads pointer body `P1`, verifies the exact addressed manifest, reads body `P2`, and requires exact `P1 == P2` before requiring the commit/descriptor and independently fetching/binding scoped objects. A pointer naming the completed writer's pre-commit interval fails closed; retry succeeds after commit. ETags are writer-CAS tokens only. `admitCheckpointAt` performs the same commit/manifest/object admission without pointer reads. | ✅ Done, including Phase `262` committed-snapshot admission. | Sprint `10.12` / Phase `262` |
| Candidate and completed writers | Both split writers derive `snapshot-id = sha256(canonical-CBOR("jitml-snapshot-v1", exact logical manifest, sorted(original-key,payload-sha)))`. The versioned `ExperimentGcFence` at `gc/coordination-fence.txt` binds its experiment, monotonic CAS revision, separate monotonic writer/root-activity epoch, canonical full active reservation set, and contiguous `GcFenceDecision` histories: absence is `Open`; recorded phases are generation-bound `Planned`/`Cancelling`/complete `Cancelled`/`Executing` or permanent `Reaped`; all prior generations are complete cancelled, and only the latest may be nonterminal/destructive. Every reservation register/unregister advances the epoch; GC-only revisions do not. Experiment scope preserves child `parentManifestSha` overlap with another snapshot's target. Each attempt CAS-registers its full reservation, atomically moves overlapping planned events to `Cancelling`, helps persist the byte-identical immutable cancellation artifact and complete `Cancelled` without deleting the semantic intent before mutation, and rejects executing/reaped overlap before marker creation. The stable intent/artifact may span generations and the latest exact fence phase determines logical activity. It then allocates a fixed-width lowercase-hex marker by absent-only create, increments on every conflict even for identical bytes, and owns only that `reservations/<attempt-id>.cbor`; the marker embeds the sorted canonical-original → exact-scoped → payload-SHA descriptor, precedes all payload writes, and uses no RNG/lease. A conflict cannot prove ownership of the existing marker, so the conflicted entry stays as conservative protection while a fresh registration advances. Candidate commits after objects/manifest; completed performs latest CAS then the attempt-independent commit. Success deletes only its own marker and then CAS-unregisters only its entry. Exact retry acquires a fresh marker. A leaked entry or marker remains a root forever beside a matching commit, which never overrides it. For a zero-payload-object manifest, the binding list is `[]` and the exact derived commit is the sole GC-owned key. No completed boundary accepts `Maybe CompletedTraining`. | ✅ Done, including Phase `262` per-attempt reservation/commit protocol, zero-object validation, and crash matrix. | Sprint `10.12` / Phase `262` |
| Exact immutable-write conflict and mutable-CAS rule | Snapshot objects, per-attempt reservation markers, the attempt-independent commit, and manifests use `If-None-Match: *`; conflict triggers GET and succeeds only on exact byte identity except marker allocation, where every conflict advances to a new counter so attempts never share a marker and leaves the conflicted reservation entry protective. Local immutable writes use atomic hard-link creation and the same rules. MinIO pointers use exact expected-ETag `If-Match`; `ExperimentGcFence` uses an atomic byte-plus-ETag read and CAS at `gc/coordination-fence.txt`. Its CAS revision covers all changes, while its separate writer/root-activity epoch advances only on reservation register/unregister; matching epoch observations bracket the complete GC root view and gate `Open`/`Cancelled` → `Planned`, so sibling GC-only revisions do not invalidate a witness. Local compare/replacement is locked and atomic, but the durable CAS state machine rather than a process-local lock or pre/post scan is the cross-process exclusion proof. Exact already-final pointer is idempotent repair, while any other final address is a typed conflict. | ✅ Done, including Phase `262` scoped transaction validation. | Sprint `10.12` / Phase `262` |
| Store/Pipeline dependency direction and namespace ownership | `JitML.Checkpoint.Store` is the lower persistence layer and imports no `JitML.Product.Pipeline`; Product Pipeline accepts `AdmittedCompletedCheckpoint` and derives its model reference above Store. Generic weighted/unweighted `JitML.Service.Workload` mutations reject checkpoint `manifests/`, `pointers/`, `snapshots/`, and `gc/` prefixes before `HasMinIO`, so only Store may mutate transaction, selection, or GC state. | ✅ Implemented and validated. | Sprint `10.12` / Phase `262` |
| Inference-only read path | The strict supervised branch consumes opaque `AdmittedCompletedCheckpoint`, validates the exact envelope/body identity and addressed composite origin, canonical pinned dataset-read digest, completed/manifest convergence and TensorBoard bindings, loads the one physical `supervised.weights` blob with its exact bytes/content key, reconstructs and refines the trained graph, validates the selected substrate against the origin-bound plan, and runs the shared graph executor. A passing generic-origin supervised-graph payload can be admitted for non-product inference but remains distinct from ProductRow reporting; `PlanId` alone is insufficient, and weight-only, pre-origin retired bytes, candidates, and below-bar generic runs fail closed before the runner. | ✅ Strict graph reload, single-envelope decode, and persisted admission are Done. | Sprint `10.6` / Sprint `10.12`; Phases `235`–`240` |
| Retention reconciler (`jitml internal gc <experiment-hash>`) | The no-publication branch reports a deterministic local plan without deleting. Live GC admits only exact committed snapshots and reads all ListObjectsV2 pages with exact requested-token echo and globally strict key order. It ranks by `(step descending, SHA ascending)` and protects completed canonical ProductRows, append-only BrowserCatalogue roots, mutable pointer bodies, immediate parents, every extant attempt marker, and every active full writer reservation; commit never overrides a leak. The versioned per-experiment `ExperimentGcFence` at `gc/coordination-fence.txt` provides atomic cross-snapshot coordination because child `parentManifestSha` can overlap another snapshot's reap event. It binds the experiment, monotonic CAS revision, separate monotonic writer/root-activity epoch, canonical reservation set, and contiguous decision histories; prior generations are complete cancelled and only the latest may be nonterminal/destructive. Every reservation register/unregister advances the epoch. A writer CAS-inserts its full reservation before marker creation, moves all overlapping planned events to `Cancelling`, helps durably persist the immutable cancellation artifact and complete `Cancelled` without deleting the semantic intent before mutation, and rejects executing/reaped overlap. Intent and artifact may remain physical across generations; the latest exact fence phase decides logical activity and delayed helpers repeat only byte-identical PUTs. After persisting exact initial-plan intents, GC converges a complete fresh manifests/pointers/roots/markers/coordination/outbox view in a bounded loop with matching epoch observations. Epoch churn restarts the whole view; an epoch-stable plan that discovers an absent exact durable intent persists it and also restarts the whole view before authorization. Only the converged plan supplies `kept` and no-op, and exact initial/fresh intent creation counts as work. GC then CASes exact-epoch absent `Open` or complete `Cancelled` to `Planned(g,event)` and onward to `Executing(g,event)` only without overlap; GC-only sibling revisions do not invalidate the witness. `Cancelled(g,event)` re-arms at `g+1` only after complete cancellation and after roots/markers disappear; helpers re-read exact executing state and consume opaque authorization through `executeAuthorizedGcIntents`, Store's sole destructive execution API; no plan/raw-intent compatibility execution export remains. Complete execution becomes permanent `Reaped`. Authorization never physically retires cancellation artifacts or deletes semantic intents; semantic-intent cleanup occurs only after `Reaped` during ready/published terminal handling. A local lock or repeated scan is not this exclusion proof. Each event's sorted `reaped_object_keys` belongs to exactly one snapshot and contains exactly one `committed.cbor` plus its payload-object keys; the namespace scopes authorized keys, and a global manifest barrier precedes idempotent deletion. Promotion checks permanent published state before and after ready PUT. Broker success on the stored-substrate topic is followed by exact published-tombstone persistence before post-`Reaped` ready/intent cleanup; wire text is versioned lowercase canonical-protobuf hex with strict key/id validation. A zero-payload-object manifest derives its snapshot id from the exact logical manifest plus `[]`; the exact commit is its sole GC-owned key and therefore contributes `reaped-objects=1`, while a commitless legacy empty remains protected, inspection-only, and ineligible. | ✅ Done through Phase `262`, including protocol remediation, adversarial regressions, the aligned image, and full live gates. | Phase `124` / Phase `174` / Phase `262` |
| Within-substrate bit-determinism contract | [../documents/engineering/determinism_contract.md](../documents/engineering/determinism_contract.md); same-substrate exact-byte identity remains binding, while cross-substrate equivalence is out of contract. Canonical classification adds the exact seed/one-based-epoch SplitMix `(word, originalIndex)` training-only permutation; validation/test and tuning's fixed-order exact-update path are unchanged. | ✅ Retained evidence | Sprint 10.3 / 17.4 |
| TensorBoard checkpoint sidecar (`<step>-<manifest-sha>.cbor` under `jitml-tensorboard/<experiment-hash>/checkpoints/`) | The retained sidecar publishes completion counters and metadata. Supervised-graph refinement requires `CompletedTraining` TensorBoard run id to equal the manifest experiment, log prefix to equal `jitml-tensorboard/<experiment>`, and ordered scalar tags to equal the completed convergence metric names. Any inference-eligibility marker consumes Store's opaque `AdmittedCompletedCheckpoint`, never a merely decoded or unadmitted manifest; an admitted passing generic-origin supervised-graph payload remains permitted for non-product inference. | ✅ Retained sidecar surface and single-path Store admission are validated. | Sprint 4.6 / Sprint 10.10 / Sprint 14.4 / Sprint `10.12`; Phases `235`–`236` |

## Frontend Components

| Component | Implementation | Status | Owning Sprint |
|-----------|----------------|--------|---------------|
| Minimal PureScript application | `web/src/Main.purs` | ✅ Done | Sprint 11.1 |
| Browser-contract source ADTs | `src/JitML/Web/Contracts.hs` remains the sole renderer for `web/src/Generated/Contracts.purs`. Phase `262` adds the exact `CheckpointList`/`ProductRowSelector`/`CheckpointSummary` contract and a strict `Either` parser: unique frozen fields, 55 rows selected from a 165-row three-substrate matrix, exact ordinal/row/`PlanId`/experiment/manifest/family/demo-panel identity, all-`Passed` source evidence, positive tensor count, complete budget, measured result, TensorBoard prefix, and `ready` global state. Unknown, partial, duplicate, orphaned, reordered, wrong-lane, non-canonical, or identity-mismatched input fails closed. | ✅ Done through Phase `262`, including final live validation. | Sprint 11.2 / Sprint 11.9 / Sprint 11.11 / Phase 14 / Phase `262` |
| Generated PureScript contracts | `web/src/Generated/Contracts.purs` is regenerated only from the Haskell contract renderer and checked by `jitml docs check`, `purs-tidy`, and `spago test`. Its Phase `262` matrix has exactly 55 rows for each of `linux-cpu`, `linux-cuda`, and `apple-silicon`; the live parser chooses the response substrate and carries the full publication/selector/summary identity rather than convergence-shaped placeholder fields. | ✅ Done through Phase `262`; generated source, local PureScript gates, and the final live gate passed. | Sprint 11.2 / Sprint 11.9 / Sprint 11.11 / Phase 14 / Phase `262` |
| Product browser catalogue and archival roots | `src/JitML/Product/BrowserCatalogue.hs`; a parent-authenticated Phase `261` report is exact-joined to the current projection, every manifest is independently Store-admitted, the immutable version-`1` catalogue is written, one append-only per-row browser-catalogue GC root is written, and only then the substrate selector is changed by CAS. Every authenticated/live-admitted attempt is archival: roots deliberately override `LastN` and survive selector changes or failed CAS attempts. Independently, GC treats every completed canonical ProductRow manifest as intrinsic live, closing the completion-to-catalogue-publication race; the append-only root remains the durable audit/index and protects against later registry drift. Inline root moves/deletes are forbidden; any future bounded retention belongs to an independently synchronized external lifecycle policy. | ✅ Done through the Phase `262` consumer boundary and final live gate. | Phase `262` |
| Checkpoint browse panel | `web/src/Panels/Checkpoints.purs`; the panel issues the real `/api/checkpoints` request, accepts only the generated strict `Either CheckpointList` refinement, renders exact publication identity and aggregate `Passed`/`Failed`/`NotRun` counts, uses stable ordinal-based DOM ids, exact-joins selectors and summaries, and renders supervised, RL, AlphaZero, and tuning artifact cards with full metadata. Static declarations are explicit `NotRun` and never display a substrate `PlanId`. | ✅ Done through Phase `262`; local PureScript, Playwright contract, and final live validation passed. | Phase `262` |
| PureScript lint checks | `web/test/`, `web/spago.yaml`, `src/JitML/Lint/Stack.hs`; current lint target checks generated-contract presence, recursive checked-in source whitespace shape, panel-contract coverage, explicit typed `spago test` + `purs-tidy check` command shapes, and the `spec-node` `purescript-spec` smoke suite | ✅ Done; 2026-06-04 `spago test` passed 7 / 7 with zero PureScript warnings after replacing the deprecated `runSpec` alias | Sprint 11.3 |
| Playwright scaffold | `playwright/jitml-demo.spec.ts`, `playwright/playwright.config.ts`, and `playwright/jitml-browser-evidence-reporter.ts`; Phase `262` reads the exact mounted live publication and parent-published catalogue, performs one authenticated real API/panel load in serial setup without route mocks, and creates one exact-title assertion from each of the 55 `e2e_test` identities over that shared refined DOM. Each case asserts its exact row/plan/experiment/manifest/measured-result/status/reason/family surface. Complete route fixtures are confined to negative contract cases. The retry-aware reporter consumes a separate `0600` key and atomically publishes all 55 final outcomes under the cross-language UTF-8 length-delimited HMAC contract. | ✅ Done through Phase `262`; local contract, typecheck, structural, and prescribed live `linux-cpu` gates passed. | Sprint 11.6 / Sprint 11.7 / Sprint 12.13 / Phase 14 / Phase `262` |
| Bundle output | `src/JitML/Web/Bundle.hs`; typed bundle asset manifest and full demo route manifest for the generated PureScript bundle output paths; `src/JitML/Web/Server.hs` serves `web/dist/Main/bundle.js` as `/bundle/main.js` when the file exists and routes `/api/ws`, `/api/ws/training`, `/api/ws/rl`, and `/api/ws/tune` through the WebSocket bridge | ✅ Done; `jitml-e2e` covers the bundle route and plain HTTP stream 503s, and 2026-06-04 live Playwright validated the baked bundle through the edge route | Sprint 11.4 / Sprint 15.13 / Sprint 17.3 |
| MNIST live inference panel | `src/JitML/Web/Bundle.hs`; panel metadata bound to `InferenceRun`; `web/src/Panels/Mnist.purs` posts `Generated.Contracts.renderBrowserInferenceRequest` to `/api/inference` and parses `Generated.Contracts.InferenceResult` with model id, checkpoint SHA, latency, probabilities, and output instead of `prediction:` markers; `JitML.Web.Server` routes that envelope through an injected checkpoint runtime handler when present | ✅ Done; the panel rejects non-eligible checkpoints and displays fixed-budget convergence/completion evidence from the selected trained artifact | Sprint 11.4 / Sprint 11.8 / Sprint 11.9 / Sprint 11.11 / Sprint 15.14 / Phase 14 |
| Generic tensor inference panel | `src/JitML/Web/Bundle.hs`; panel metadata bound to `GenericInference`; `web/src/Panels/GenericInference.purs` posts `Generated.Contracts.renderBrowserGenericInferenceRequest` to `/api/inference/generic` and parses `Generated.Contracts.GenericInferenceResult` with checkpoint SHA, latency, output tensor, and status; `JitML.Web.Server` routes that envelope through the injected checkpoint runtime handler when present | ✅ Done; live endpoint wiring is driven from completed fixed-budget artifacts and surfaces eligibility/convergence metadata | Sprint 11.9 / Sprint 11.11 / Phase 14 |
| CIFAR/ImageNet upload panel | `src/JitML/Web/Bundle.hs`; panel metadata bound to `UploadImage`; `web/src/Panels/Cifar.purs` posts `Generated.Contracts.renderBrowserImageRequest` to `/api/images` and parses `Generated.Contracts.ImageInferenceResult` with checkpoint SHA, top-k, probability, preprocessing, and inference timing fields instead of `image:` markers; `JitML.Web.Server` routes that envelope through an injected checkpoint runtime handler when present | ✅ Done; image-model output comes from eligible trained artifacts for the relevant SL rows | Sprint 11.4 / Sprint 11.8 / Sprint 11.9 / Sprint 11.11 / Sprint 15.14 / Phase 14 |
| Checkpoint compare panel | `src/JitML/Web/Bundle.hs`; panel metadata bound to `CheckpointCompare`; `web/src/Panels/CheckpointCompare.purs` posts `Generated.Contracts.renderBrowserCheckpointCompareRequest` to `/api/checkpoints/compare` and parses `Generated.Contracts.CheckpointCompareResult` with baseline/candidate checkpoint SHAs, output tensors, max absolute delta, mean absolute delta, latency, and status; `JitML.Web.Server` performs two injected checkpoint runtime calls and computes deltas from the returned tensors | ✅ Retained panel surface; each runtime side originates from Store's opaque `AdmittedCompletedCheckpoint` with visible budget/convergence provenance | Sprint 11.9 / Sprint 11.11 / Phase 14 / Sprint `10.12` |
| AlphaZero adversarial-game panel | `src/JitML/Web/Bundle.hs`; panel metadata bound to `Connect4Move`; `web/src/Panels/Connect4.purs` posts `Generated.Contracts.renderBrowserAdversarialMoveRequest` to `/api/connect4/move`, parses `Generated.Contracts.AdversarialMoveResult`, selects Connect 4/Othello/Hex/Gomoku, and renders the selected board from the move transcript plus legal moves, visit counts, policy priors, value estimate, transcript id, game-over state, per-game rule summaries, legal-action counts, and local transcript prev/next scrub controls instead of a `move:` marker; `JitML.Web.Server` routes that envelope through an injected checkpoint runtime handler and derives MCTS priors/value from its weighted output when present | ✅ Done; Othello/Hex/Gomoku/Connect 4 use completed self-play artifacts rather than seeded policy/value stand-ins | Sprint 11.4 / Sprint 11.8 / Sprint 11.9 / Sprint 11.11 / Sprint 15.14 / Phase 14 |
| RL trajectory render panel | `src/JitML/Web/Bundle.hs`; panel metadata bound to `RlStream`; `web/src/Panels/Rl.purs` subscribes to `/api/ws/rl`, parses incoming frames with `Generated.Contracts.parseRlAnimationFrame` and `parseRlReplayFrame`, renders reward/action/probability bars plus a prev/next replay scrub summary, exposes daemon-protocol start/stop command controls through `/api/runs/rl-demo/command`, and renders generated queued/running/failed/done `WorkflowStatus`; `web/src/Panels/Stream.{purs,js}` reports socket failures through typed actions and returns the idempotent cleanup used automatically by Halogen disposal | ✅ Done; frame/control/replay mechanics animate/evaluate trajectories from completed fixed-budget RL artifacts across the model catalog | Sprint 11.4 / Sprint 11.8 / Sprint 11.9 / Sprint 11.11 / Sprint 15.13 / Phase 14 / Sprint 12.16 |
| Training metrics panel | `src/JitML/Web/Bundle.hs`; `web/src/Panels/Training.purs` subscribes to `/api/ws/training`, parses incoming frames with `Generated.Contracts.parseTrainingEventFrame`, renders loss/throughput/device/checkpoint/TensorBoard metadata, exposes daemon-protocol start/stop plus kill-as-non-draining-stop command controls through `/api/runs/training-demo/command`, and renders generated queued/running/failed `WorkflowStatus` | ✅ Done; charting shows fixed-budget counters, convergence stats, readiness, and TensorBoard links for each model | Sprint 11.4 / Sprint 11.8 / Sprint 11.9 / Sprint 11.11 / Sprint 15.13 / Phase 14 |
| Tuning frontier panel | `src/JitML/Web/Bundle.hs`; `web/src/Panels/Tune.purs` subscribes to `/api/ws/tune`, parses `Generated.Contracts.TuneTrialFrame` and `TuneSweepDoneFrame`, renders trial heatmap/frontier/promoted-checkpoint summaries, exposes daemon-protocol start/stop controls through `/api/runs/tune-demo/command`, and renders generated queued/running/failed/done `WorkflowStatus` | ✅ Done; frontier controls show fixed trial budgets, promoted-checkpoint eligibility, convergence/objective stats, and TensorBoard/checkpoint links | Sprint 11.4 / Sprint 11.8 / Sprint 11.9 / Sprint 11.11 / Sprint 15.13 / Phase 14 |
| Admin-portal emitter | `src/JitML/Web/AdminPortals.hs` renders `web/src/Generated/AdminPortals.purs` from the `routeAdminPortalLabel` metadata on the `JitML.Routes.Route` record via the local bridge-compatible emitter shape | ✅ Done; drift is gated by `jitml docs check` | Sprint 11.7 |
| Generated admin portals | `web/src/Generated/AdminPortals.purs`; tracked path `web.admin-portals.purescript` in `JitML.Generated.Paths.trackingGeneratedPaths`; `jitml docs check` gates drift | ✅ Done | Sprint 11.7 |
| Shared chrome header | `web/src/Chrome/Header.purs`; pure render of the `jitML` wordmark plus `[home]` link to `#portals`, prepended to every panel's render tree | ✅ Done; live Playwright validates the header on every panel route | Sprint 11.7 |
| SPA panel registry | `web/src/PanelRegistry.purs`; single hand-maintained list of demo panels consumed by `Main.purs` and `Panels.Portals`; panel mounts return Halogen disposers consumed by the hash dispatcher, and every stream subscription carries a socket cleanup that runs during disposal | ✅ Done; the live hash-navigation regression passed repaired-image validation under Sprint `12.16`. | Sprint 11.7 / Sprint 12.16 |
| Portals home panel | `web/src/Panels/Portals.purs`; default empty-hash landing rendering the header plus a two-column directory composing `PanelRegistry.panels` with `Generated.AdminPortals.adminPortals` | ✅ Done; live Playwright validates the empty-hash home and portal hrefs | Sprint 11.7 |
| Webapp role (`jitml-demo` workload) | `src/JitML/App.hs` `runWebappRole`; `chart/local/jitml-demo` starts the threaded `jitml service --config /etc/jitml/BootConfig.dhall`; the role serves the full API route family and exposes `/bundle/main.js` from the `web/dist/Main/bundle.js` bundle baked into `jitml:local`; server-push sockets race their handler against peer close/EOF and join cleanup | ✅ Done through Sprint `12.16`; repaired-image validation passed with **5 / 5** application Pods Ready, zero restarts, and no offline DOM fallback. | Sprint 11.5 / Sprint 11.10 / Sprint 15.13 / Sprint 17.3 / Sprint 12.16 |

## CLI Doctrine Components

Components introduced by the doctrine adoption sprints scheduled in
[phase-1-haskell-cli-surface.md](README.md#legacy-to-new-phase-map) and the surfaces
that consume them. Citations name the doctrine sections they implement per
standards rule L.

| Component | Doctrine Section | Status | Owning Sprint |
|-----------|------------------|--------|---------------|
| `CommandSpec` registry as implementation source | Automatically Generated Documentation; Command Topology | ✅ Done | Sprint 1.2 |
| `OptionSpec` record fields (`longName`, `shortName`, `metavar`, `description`, `required`) | Automatically Generated Documentation | ✅ Done | Sprint 1.2 |
| Per-leaf `Example` entries on every `CommandSpec` | Automatically Generated Documentation | ✅ Done | Sprint 1.2 |
| Parser generated from the registry (parser is a renderer, not the source of truth) | Command Topology | ✅ Done | Sprint 1.2 |
| Parser-test category via `execParserPure` | Testing Doctrine → Parser Tests | ✅ Done | Sprint 1.2 |
| `jitml commands --tree` and `jitml commands --json` introspection | Progressive Introspection | ✅ Done | Sprint 1.2 |
| `Subprocess` ADT, pure `renderSubprocess`, and structured process outcome interpreter | Architecture → Subprocesses as Typed Values | ✅ Done: `JitML.Sub.Outcome` and `JitML.Sub.Stream` provide the closed success/failure result and complete transcript boundary; validation passes **284 / 284**, `docs check` exit `0`, and `check-code` exit `0`. | Sprint `1.18` (retained value surface Sprint 1.6) |
| Forbidden subprocess primitives (`callProcess`, `readCreateProcess`, `System.Process` constructors, `typed-process` smart constructors) | Architecture → Subprocesses as Typed Values | ✅ Done | Sprint 1.6 |
| `Plan` / `apply` boundary with `--dry-run` and `--plan-file <path>` | Plan / Apply | ✅ Done | Sprint 1.5 |
| `prerequisiteRegistry` with `nodeId`, `nodeDescription`, remedy hint, transitive closure | Prerequisites as Typed Effects | ✅ Done | Sprint 1.7 |
| `cluster.host-memory` preflight node | Prerequisites as Typed Effects | ✅ Done — `jitml doctor --scope cluster` fails when host `MemTotal` is below the `dhall/cluster/` node cap + reserve so bootstrap refuses to run uncapped on an undersized host; returns pass when `/proc/meminfo` is absent (non-Linux) | Sprint 2.8 |
| Single `Env` record threaded via `ReaderT Env IO` | Application Environment | ✅ Done | Sprint 1.8 |
| Single `AppError` ADT with structured `ProcessFailure` rather than a command/exit/stderr triple | Error Handling | ✅ Done: `SubprocessFailed` owns the opaque nonzero `ProcessFailure` and renders its complete transcript; validation passes **284 / 284**, `docs check` exit `0`, and `check-code` exit `0`. | Sprint `1.18` (retained union Sprint 1.9) |
| `renderError :: AppError -> Text` boundary | Error Handling | ✅ Done | Sprint 1.9 |
| Exit code `3` for reconciler no-op-on-match | Error Handling | ✅ Done | Sprint 1.9 |
| HLint rule config and in-repo primitive scan cover terminal output primitives, `exitFailure`, and subprocess constructors outside their approved modules | Error Handling | ✅ Done | Sprint 1.4 |
| `--format json\|table\|plain` (default `table` on TTY else `plain`) | Output Rules | ✅ Done | Sprint 1.9 |
| `--color auto\|always\|never` plus `--no-color` | Output Rules | ✅ Done | Sprint 1.9 |
| `fourmolu.yaml` 13-setting list at repo root | Lint, Format, and Code-Quality Stack → Pinned fourmolu.yaml | ✅ Done | Sprint 1.4 |
| Container-exclusive style-tools bootstrap and Haskell code-quality gate | Lint, Format, and Code-Quality Stack → Tool bootstrap | ✅ Done; `docker/Dockerfile` installs the style GHC/tools, stamps the `jitml:local` code-quality domain, and runs `jitml check-code`; host lint/check-code execution is rejected before linting | Sprint 1.4 |
| `cabal format` temp-file round-trip byte-equality check | Lint, Format, and Code-Quality Stack | ✅ Done | Sprint 1.4 |
| `forbiddenPathRegistry` (`.github/workflows/`, `.husky/`, `.githooks/`, `.pre-commit-config.yaml`, root `Makefile`/`justfile`/`Taskfile.yml`) | Lint, Format, and Code-Quality Stack → Forbidden Surfaces | ✅ Done | Sprint 1.4 |
| `GeneratedSectionRule` registry for marker-delimited generated regions | Generated Artifacts → The generated-section registry | ✅ Done | Sprint 1.3 |
| `trackingGeneratedPaths` registry for active fully-generated files (`documents/cli/commands.md`, `share/man/man1/jitml.1`, shell completions, PureScript contracts, chart HTTPRoutes, Grafana dashboards, Prometheus scrape config) | Generated Artifacts → Two categories of generation | ✅ Done | Sprint 1.3 |
| `futureTrackingGeneratedPathPatterns` registry for later generated artefacts (`share/man/man1/jitml-*.1`) | Generated Artifacts → Two categories of generation | ✅ Done | Sprint 1.3 |
| Workload-indexed `RunPlan` / `RunProtocol` / `CompletedRunEvidence`, retaining the useful workload-local lifecycle witnesses | GADT-Indexed State Machines | ✅ Retained shared plan/protocol/live-join evidence from Sprints `8.16`, `9.17`, `10.12`, and `12.16`, including exact supervised-graph payload construction and persisted checkpoint admission. Traditional RL consumes `CompiledRlPlan`, trainer-owned measured counters, distinct local learning/final-evaluation evidence, and an exact keyed live evaluation contract; Phase `252` validation passed. | Sprints `8.16` / `9.17` / `10.6` / `10.12` / `12.16`; Phases `235`–`240`, `251` / `252` |
| Capability classes (`HasMinIO`, receipt-bound `HasPulsar`, `HasImageRegistry`, `HasKubectl`) | Capability Classes and Service Errors | ✅ Done for Phase `5`: all retained classes are typed; Pulsar exposes opaque subscriptions/deliveries and interpreter-owned settlement with no split acknowledge capability. | Sprint `5.18` |
| `RetryPolicy` typed value with named strategies | Retry Policy as First-Class Values | ✅ Done | Sprint 5.4 |
| At-least-once Pulsar consumer with semantic `EventId`, broker `DeliveryReceipt`, and total settlement | At-Least-Once Event Processing | ✅ Done: the transport owns one returned handler disposition for each opaque delivered receipt, while strict typed decode derives a separate plan/kind/key semantic identity. A typed per-command deadline mode participates in batch compatibility: inference batches retain their captured forward-pass fence, while isolated catalogue, comparison, adversarial, and transcript controls run under their request/retry/drain bounds. Settlement ownership and bounded semantic deduplication do not claim exactly-once broker delivery. | Sprints `5.18` / `8.16`; Phase `272` |
| Long-running daemon shape (`BootConfig` / `LiveConfig`, SIGHUP, `/healthz`, `/readyz`, `/metrics`, structured JSON stderr logging) | Long-Running Daemons in the Same Binary | ✅ Done through Sprint `12.16` and Phase `69` for lifecycle, endpoints, signal/drain, scoped compute placement, logging, retry, inference batch/SLO policy, Coordinator role, Apple host registry, and profile-driven one-Engine cardinality. Phase `272` added typed per-command deadline selection without reopening those retained surfaces. | Sprints 5.2, 5.3, 5.6; Phase 69; closure Sprint `12.16`; Phase `272` |
| Implemented reconciler discipline (`jitml docs generate`, `jitml lint --write`, `jitml bootstrap`, `jitml cluster up`, `--dry-run` / `--plan-file` plan rendering, no-op exit code `3`) | Reconcilers: Idempotent Mutation as a Single Command; Plan / Apply | 🔄 Sprint `43.1` was revalidated on Linux CPU; its historical Sprint `3.7` run established retained edge recovery, live convergence, post-publication stamp authority and an unchanged exit-`3` repeat for its recorded source. | Sprints 1.3, 1.4, 1.5, 1.9, 2.1, 2.9, 3.5, 3.7 |
| Mutating reconciler effects (`jitml bootstrap` live Kind/Helm apply, explicit `jitml internal gc` live MinIO deletion/outbox recovery) | Reconcilers: Idempotent Mutation as a Single Command | ✅ Bootstrap topology is Done through Phase `69`; Phase `262` GC remediation and its adversarial, aligned-image, and live gates are Done. | Phase 42; Sprint 3.5; Phases `124`, `174`, `262` |
| Cabal-manifest toolchain pin (`tested-with: ghc ==9.12.4` in `jitml.cabal`, `with-compiler: ghc-9.12.4` in `cabal.project`; CUDA/NVCC/cuDNN, Node, Playwright, ALE, Metal bridge/runtime, Kind node image, LLVM, and oneDNN ownership documented at their package/probe surfaces) with no `allow-newer` override and no dependency helper pins | Toolchain pinning | ✅ Done; Sprint `1.11` keeps one GHC `9.12.4` baseline for the project and style tools, while codegen toolchains are documented/probed according to the reality captured in README toolchain pinning. | Sprint 1.1 / Sprint 1.11 |
| Library-first layout audit (thin `app/Main.hs`, role logic in `src/JitML/`) | Project Structure | ✅ Done | Sprint 1.1 / Sprint 11.10 |
| Durable CLI documentation artefacts (`documents/cli/commands.md`, `share/man/man1/jitml*.1`, `share/completion/{bash,zsh,fish}/`) | Automatically Generated Documentation | ✅ Done | Sprint 1.3 |
| Standardized library set audit in `jitml.cabal` (`optparse-applicative`, `text`, `bytestring`, `aeson`, `prettyprinter*`, `ansi-terminal`, `path`, `path-io`, `typed-process`, `safe-exceptions`, `dhall`, `tasty*`, `temporary`) | Overview → standardized stack | ✅ Done | Sprint 1.1 |

## Test Stanzas

Per doctrine `Test Organization`, each tier is a separate Cabal `test-suite` with
`type: exitcode-stdio-1.0` and `tasty` as the in-stanza runner. A single `tasty`
tree spanning all tiers is forbidden. Ten report-card stanza declarations
exist today. Their current bodies remain useful, but a stanza contributes to
closure only through structured invocation outcomes and the typed evidence
journals named below.

The test runner now executes one Cabal invocation per selected stanza and
records `Passed`, `Failed`, or `NotRun` with exact subprocess evidence or the
planned blocked command. Report status, counts, and duration derive from that
append-only journal. ProductRow report admission separately consumes the opaque
ordered projection batch and fails closed unless every row has matching opaque
kind-indexed Store-admitted completion for its exact manifest, row, plan, and
lane; report evidence retains that admitted manifest SHA. The `--live`
measurement layer launches no post-test probes: report measurements are typed
`Measurement` values projected from the journals, and the two edge observations
render `unavailable (not journaled: …)` until a phase journals them (Phase `289`).

| Stanza | Current body | Target expansion | Status | Owning Sprint |
|--------|--------------|------------------|--------|---------------|
| `jitml-unit` | `test/unit/Main.hs` covers the retained parser, docs, prerequisite, env, app-error, plan, subprocess, bootstrap-script, cache, runtime-source, daemon-surface, checkpoint, frontend, Grafana fixture, and catalog helpers. Current checkpoint cases exercise the one self-describing envelope and its weight-only/supervised-graph body variants. At its historical boundary, Sprint `19.4` added exact non-supervised Product V1 admission/transcript-tamper cases, Publisher projection-substitution checks, separately versioned `tuning-v2` transcript semantics, and report admission from real filesystem Store-admitted fixtures with manifest identity/provenance rejection. | The frozen-V1/V2 runtime-artifact, persisted-address, pointer-stability, exact-write, and dependency-direction results from Sprints `10.6` and `10.12` remain historical closure evidence. Phase `235` subsequently consolidated current checkpoint tests onto one envelope with no version-fall-through decoder; Sprint `19.4` closed the publisher/report gates and full aligned-image validation. | ✅ Sprints `10.6`, `10.12`, and `19.4` Done. | Sprint `10.6` / Sprint `10.12` / Sprint `19.4`; Phase `235` |
| `jitml-integration` | `test/integration/Main.hs` retains renderer, subprocess, storage, checkpoint, real-binary, and live service coverage. Sprint `19.4` independently loads and Store-admits every published ProductRow and audits the exact 55-row/44-pointer family inventory. Phase `261` consumes one complete command-owned startup bundle before Tasty, acquires one full projection-batch resource, executes every row through `ProductScenarioRunner` and the local `runLiveWorkflow` interpreter, and atomically writes the version-`3` authenticated aggregate. The parent authenticates the exact current run, re-admits every recorded manifest, and now issues the canonical portable lane journal before the temporary authority disappears. WorkflowMatrix public-command cells remain typed executable-outcome coverage; Apple forwarding and duplicate-delivery cases remain scoped non-completion smokes. | Retain the authenticated aggregate boundary and the exact emitted `.build/runtime/product-lane-journals/<substrate>.json` candidate as a tracked, digest-pinned lane input. | ✅ Phase `261` re-closed: the fresh full `linux-cpu` validation passed and its byte-identical typed artifact is retained. Phase `268` now applies the same boundary to CUDA. | Phase `261` / legacy Sprint `28.4` |
| `jitml-sl-canonicals` | `test/sl-canonicals/Main.hs` retains canonical `(dataset, model)` properties over the typed lifecycle, verified staged bytes, command codecs, experiment resolution, dataset parsers/materialization, real selected-device training, and convergence. At its historical Sprint `10.6` boundary, the gate added all eleven authoritative ProductRows with exact `TrainingExecution`, trainer-owned successful mini-batch count, training-returned held-out probe, Writer → filesystem Store then-V2 reload, selected real `linux-cpu` engine execution, exact row/`PlanId`/weights/transforms/slices binding, and `1e-9` output parity. The current lane writes and reloads the supervised-graph body of the one checkpoint envelope and executes the retained typed `LayerGraph`; no per-substrate numerical fixtures are committed per [../README.md → Snapshot targets → Numerical-fixture prohibition](../README.md#snapshot-targets). | Sprint `10.6`'s all-eleven exact-V2 parity and Sprint `10.12`'s addressed-loader gate remain historical closure evidence. Phases `235`–`246` own the current single-envelope, typed-graph checkpoint and serving path. | ✅ Sprints `10.6` and `10.12` Done. | Sprint `10.6` / Sprint `10.12`; Phases `235`–`246` (retained: Sprint 12.3 / Sprint 8.12 / Sprint 8.14 / Sprint 12.15 / Sprint 15.4 / Phase 13) |
| `jitml-rl-canonicals` | `test/rl-canonicals/Main.hs` covers algorithm metadata, real-trainer run-to-run trajectory determinism, rule-conformance property tests for canonical AlphaZero games, `RlCommand` text/proto3 byte round-trips, and live/statistical RL surfaces through Phase `15`; `test/rl-canonicals/Support/` owns the `scaffolding:`-prefixed deterministic-loop support checks relocated by Sprint `20.1`; no trajectory or AlphaZero-transcript files are committed per [../README.md → Snapshot targets → Numerical-fixture prohibition](../README.md#snapshot-targets) | Every RL algorithm and AlphaZero game trains/evaluates/rolls out from fixed-budget eligible policy artifacts and rejects incomplete checkpoints in the `linux-cpu` baseline | ✅ Done | Sprint 12.4 / Sprint 9.12 / Sprint 9.14 / Sprint 12.15 / Phase 15 / Phase 13 |
| `jitml-hyperparameter` | `test/hyperparameter/Main.hs` covers the full target sampler catalog, scheduler / pruner axes including TPE, sampler-state-purity property tests, TPE worked-example Dhall decode, sampler-label parsing, report-card knob consumption, checkpointable trained weights for measured trial objectives, `TuneCommand` text/proto3 byte round-trips, and live trial persist/replay through Phase `15`; no per-sampler trial-value fixtures are committed per [../README.md → Snapshot targets → Numerical-fixture prohibition](../README.md#snapshot-targets) | Resume-from-partial-sweep equality, best-checkpoint promotion, fixed trial-budget completion, eligible promoted checkpoints, and browser-visible sweep controls/frontiers | ✅ Done; tuning coverage includes completion/eligibility metadata and promoted-checkpoint trained-artifact proof | Sprint 12.5 / Sprint 9.12 / Sprint 10.10 / Sprint 12.15 / Sprint 15.10 / Phase 14 |
| `jitml-backends` | `test/backends/Main.hs` covers generated Linux CPU oneDNN identity/reorder, reduction, matmul, convolution, normalization, attention, and embedding kernel compile/load/run (within-substrate run-to-run bit-identity), loaded family/output-count symbol checks, local Linux CPU `HasEngine` dispatch over a generated family kernel, the Phase `29.1` generated CUDA source assertion for real cuBLAS/cuDNN entry points, the Phase `29.4` persistent CUDA MLP buffer/per-weight-gradient source guard, and the analogous within-substrate linux-cuda and apple-silicon weighted-kernel determinism cases (the two substrate-agnostic cases — engine determinism flags, backend-independent manifest reads — relocated to `jitml-unit` in Sprint 12.10). Each substrate's cases run for real in that substrate's lane through `jitml test jitml-backends --<substrate>`, which synthesizes `-p <substrate>` and adds `-fcuda` on `linux-cuda`; there are no skipped tests and no cross-substrate comparison | Per-substrate run-to-run bit-identity plus within-lane pure-oracle correctness for weighted families and MLP/device trainer paths; no cross-substrate cohort and no per-tensor stored fixtures per [../README.md → Snapshot targets](../README.md#snapshot-targets) | ✅ Done (Sprint 12.10 removed the `CrossSubstrate` drift group + skip guards, landed 2026-06-09; Phase `29` revalidated `linux-cuda` **22 / 22** on the RTX 5090 with generated cuBLAS/cuDNN source assertions, persistent MLP buffer/per-weight-gradient guards, and real device execution) | Sprint 12.6 / 12.10 / Phase 29 |
| `jitml-daemon-lifecycle` | `test/daemon-lifecycle/{Main,SigtermRegression}.hs` covers opaque receipts, equal-payload distinct delivery, one disposition, ack/nack/settlement failure, reconnect, owned/borrowed cleanup, derived readiness, exact Coordinator topic/readiness state, role/domain dispatch separation, adjacent LiveConfig loading, dedup resize/expiry, the actual production-binary `+RTS -N1` threaded-runtime probe, and actual Engine/Webapp SIGHUP/SIGTERM processes with configured deadline and orphan-free forced cleanup. Companion unit groups cover operational log/retry/batch/SLO policy, multi-receipt settlement, and the keyed Apple host registry including exact Stop and bounded drain. | Retain the validated daemon/runtime and shared live-interpreter boundary. | ✅ Done through Sprint `12.16`; canonical daemon lifecycle passed **51 / 51**, and the repaired-image resource/ledger gates closed. | Sprint `5.18` / Sprint `12.16` |
| `jitml-e2e` | `test/e2e/Main.hs`, `src/JitML/Test/LivePlan.hs`, `src/JitML/Test/LiveE2EScope.hs`, `src/JitML/Test/BrowserEvidenceJournal.hs`, and Playwright own a staged live scope: one fresh integration producer; parent authentication, Store re-admission, catalogue publication, and parent-only signed fallback; isolated read-only inputs plus browser-only key/output scope; catalogue-driven Playwright; final HMAC/exact-row refinement; then Haskell e2e and any remaining stanzas only after an all-passed refinement. Rejected proof boundaries produce `NotRunAfterRefinement`; authenticated `Failed`/`NotRun` rows remain measurable through `LiveE2ERefinedWithIssue` while blocking later work. | Every one of the 55 ProductRow browser cells must consume the authenticated executed-row catalogue and exact live artifact; declared IDs, a structural fake runtime, or a zero process exit cannot satisfy the cell. | ✅ Phase `262`'s prescribed live `linux-cpu` gate passed; Phase `272`'s final-source live Apple gate also passed at integration **197 / 197**, Playwright **77 / 77**, and Haskell e2e **30 / 30**. | Phase `262` / Phase `272` / legacy Sprint `28.5` |
| `jitml-negative-controls` | `test/negative-controls/Main.hs` preserves all **578** known-invalid fixture/harness cases in six categories and adds **399** shared local controls plus **13** structural registration guards through `LocalGateRegistry`; the unfiltered stanza has **990** cases. Every original category remains registered; `pendingProductionControls` is empty. | Phase `278` validates its complete local families without importing retained-lane positive fixtures. Phase `280` owns request/event controls, Phase `281` journal/reducer controls, and Phase `282` lifecycle and per-row registration; their existing implementations and closure dependencies remain. | Phase `278` local gate passes; later phase closure remains ⏸️ Blocked behind its numerical prerequisites. The retained Phase `277` pure scope is ✅ Done. | Phases `277`–`282` (legacy Sprints `32.1`–`32.6`) |
| `jitml-model-convergence` | `test/model-convergence/Main.hs` reads `JITML_SUBSTRATE`, admits that lane's pinned retained journal, and grades every ProductRow's opaque completed evidence (independent criterion, learning telemetry, committed performance bounds, plan/manifest binding) with mutation controls. | Retain and grade more evidence (a per-iteration curve, the keyed evaluation set, a served-artifact inference receipt) once the journals carry it; today it trains and infers nothing. | ⏸️ Blocked only for closure behind Sprint `282.1` and the `apple-silicon` journal; **390 / 390** on the `linux-cuda` and `linux-cpu` journals. | Phase `285` (legacy Sprint `33.3`) |

## Test Categories Mapping (Doctrine → Stanza)

| Doctrine Test Category | Owning Stanza |
|------------------------|---------------|
| Pure Logic | `jitml-unit` |
| Parser | `jitml-unit` |
| Property | `jitml-unit`, `jitml-negative-controls` |
| Snapshot (pure-renderer output only) | `jitml-unit` |
| Integration | `jitml-integration`, `jitml-sl-canonicals`, `jitml-rl-canonicals`, `jitml-hyperparameter`, `jitml-backends`, `jitml-model-convergence` (the canonicals/HPO/backend/model rows are project-specific Integration per doctrine §Test Organization → project-specific stanzas) |
| Daemon Lifecycle | `jitml-daemon-lifecycle` |
| Ephemeral-Cluster Infrastructure | `jitml-e2e` |

## POC Report-Card Knobs

Pinned in `cabal.project` for reproducibility across hosts; see
[phase-12-test-stanzas-and-cross-cluster.md](README.md#legacy-to-new-phase-map).

| Knob | Value | Purpose |
|------|-------|---------|
| `sl_epochs` | `5` | Report-card SL convergence knob; ProductRow fixed schedules are row-specific execution contracts of `10`, `15`, or `40` epochs |
| `sl_batch` | `64` | Canonical SL minibatch size for the convergence-check budget |
| `rl_steps` | `100_000` | Report-card RL convergence knob; ProductRow transition budgets come from the row's real trainer schedule, not this value |
| `rl_eval_episodes` | `25` | Per-eval episode count for the RL Evaluator |
| `az_games` | `200` | Self-play game count per AlphaZero generation in the convergence-check suite |
| `az_sims` | `400` | MCTS simulation budget per move in the AlphaZero convergence-check suite |
| `tune_trials` | `64` | Trial count for the report-card tuning workload |
| `tune_budget_per_trial` | `1_000` | Per-trial step budget for the report-card tuning workload |
| `xcluster_kind_nodes` | `2` | Future cross-cluster e2e stack node-count knob; it does not control the local profile, whose checked-in worker count is still 3 and whose Phase `42` target is 1 |

The report-card knobs parameterize their canonical measurement stanzas. They
are not ProductRow registry budgets and cannot mint ProductRow completion.
Supervised ProductRows execute their registered `10`-, `15`-, or `40`-epoch schedule;
traditional RL ProductRows execute the aggregate environment-transition count
derived by `JitML.RL.ProductBudget`, including vector-environment and indivisible
rollout/episode granularity.

## Toolchain

| Component | Pinned Version | Purpose | Status | Owning Sprint |
|-----------|----------------|---------|--------|---------------|
| GHC | `9.12.4` | Haskell compiler for the CLI binary, the daemon, and every library module | ✅ Done | Sprint 1.1 |
| Cabal | `3.16.1.0` | Haskell build tool; per-stanza `type: exitcode-stdio-1.0` | ✅ Done | Sprint 1.1 |
| Haskell dependency helper pins | _removed_ | The project now solves from plain Hackage under GHC `9.12.4` / `base-4.21`; `cabal.project` has no `allow-newer`, no `source-repository-package` entries, and no local dependency packages | ✅ Removed | Sprint 1.11 / Sprint 17.3 |
| LLVM / Clang | Ubuntu 24.04 `llvm` + `clang` packages in `docker/Dockerfile`; host LLVM/Clang come from the host toolchain used to build `jitml`. On Apple stage-0 builds, `bootstrap/_lib.sh` accepts PATH `opt`/`llc` in GHC 9.12.4's supported `[13,20)` range or prepends an installed Homebrew `llvm@19` ... `llvm@13` keg before invoking Cabal. | Shared by GHC `-fllvm` and JIT codegen; `clang` is the assembler GHC invokes for the LLVM backend | ✅ Done | Sprint 1.1 |
| NVCC | CUDA package family pinned in `docker/Dockerfile`; the determinism arguments live in `Engine.engineCompileFlagSpecs` (`--fmad=false`, no fast-math argument, baseline `sm_70`) and the cache key reads them off that one list | CUDA kernel codegen for `linux-cuda` | ✅ Done | Sprint 7.4 / Sprint 78.1 |
| ALE | upstream `v0.12.0` commit `94c24368664b8539c53857522e50652ddcc44b20` library/runtime prerequisite in `docker/Dockerfile` | Optional Arcade Learning Environment runtime for `atari-subset`; Haskell loads `JitML.RL.ALE` only when an explicit ROM path is supplied, and any native adapter must be generated into the build/cache tree or supplied externally via `JITML_ALE_SHIM_PATH`. Default examples and required canonical tests use copyright-free environments. | ✅ Done for no-ROM fail-closed policy and static C++ shim removal; real ALE smoke is optional/manual and requires generated/external adapter support | Sprint 8.8 |
| Metal (Apple) | host OS Metal framework + fixed jitML Metal bridge; bridge ABI and Metal runtime policy are cache-key inputs | `apple-silicon` Metal kernel codegen: Haskell-rendered MSL source metadata at `<hash>.metal.json` + fixed bridge runtime `MTLDevice.makeLibrary(source:options:)` shader compilation. No core Tart, SwiftPM, full Xcode, offline `metal`, or keychain dependency. | ✅ Done; fixed bridge installed/probed and live Apple backend/e2e/workflow lanes passed on 2026-06-12 | Sprint 7.11 / Sprint 16.9 |
| oneDNN | `libdnnl-dev` installed in `docker/Dockerfile`; AVX2 baseline, AVX-512 detected at JIT time | CPU kernel codegen and local FFI execution for `linux-cpu` | ✅ Done | Sprint 7.3 |
| `kindest/node` | pinned in `./kind/cluster-<substrate>.yaml`; mirrored as a comment in `cabal.project` | Kind node image; the comment-mirror is a single-source-of-toolchain-truth record (`jitml lint chart` rejects drift) | ✅ Done | Sprint 3.1 |
| `tart` | legacy Apple build-VM tool | No longer part of the supported core Apple Metal JIT path. The command surface, prerequisite/bootstrap cleanup, daemon acquire/config, and generated Swift/Tart cache-miss code path are removed; only dated historical validation notes mention it. | ✅ Retired from the supported path | Sprint 7.11 |
| `kind` | Haskell prerequisite DAG | Kubernetes-in-Docker | ✅ Done | Sprint 2.2 |
| `kubectl` | Haskell prerequisite DAG | k8s API client invoked through the typed `Subprocess` boundary | ✅ Done | Sprint 2.2 |
| `helm` | Haskell prerequisite DAG | Helm CLI invoked through the typed `Subprocess` boundary | ✅ Done | Sprint 2.2 |
| `docker` | stage-0 Linux gate plus Haskell prerequisite DAG | Container runtime; the only host runtime touched on Linux | ✅ Done | Sprint 2.2 |
| Node.js | Haskell prerequisite DAG | Required by the PureScript toolchain (`spago`, `purescript`) | ✅ Done | Sprint 2.2 |
| Poetry | Haskell prerequisite DAG | Required for ancillary Python tooling (none on the supported runtime path; only present for codegen support tools) | ✅ Done | Sprint 2.2 |
| Haskell style tools | built with GHC `9.12.4` | Container-exclusive lint stack built with the same pinned compiler as the project; host lint/check-code execution is unsupported | ✅ Done | Sprint 1.4 / Sprint 1.11 |
| PureScript contract generator | local renderer in `src/JitML/Web/Contracts.hs` | Bridge-compatible endpoint renderer for `web/src/Generated/Contracts.purs`; no external `purescript-bridge` package is required for the current implementation | ✅ Done | Sprint 11.2 |
| Target platforms | `arm64` macOS (Apple Silicon), `amd64` Linux, optional `arm64` Linux | Three substrates × supported host arches | ✅ Done | Phases 3, 7 |

## State Locations

| State Class | Authority | Durable Home | Notes |
|-------------|-----------|--------------|-------|
| Build artefacts | `cabal` (Apple) or `docker compose run` (Linux) | `./.build/` (gitignored, dockerignored) | The only host folder holding compiled artefacts |
| Generated JIT compiler inputs | `jitml` Haskell runtime source renderers | `./.build/jit-src/<substrate>/<hash>/` | CUDA, oneDNN C++, and Apple MSL inputs are generated on demand; optional Swift inputs are separate non-core capability work. The local Linux CPU oneDNN primitive paths compile and load from this tree, then validate exported family and output-count metadata; CUDA inputs expose a host-callable wrapper and guarded loader boundary. |
| JIT cache | `jitml service` and `jitml build` | Default Linux: `./.build/jit/<substrate>/<hash>.so`; default Apple target: `./.build/jit/apple-silicon/<hash>.metal.json` | Survives `purge`; only `purge --full` removes it; local Linux CPU fingerprints include `artifact-abi=<os>-<arch>` so host and container artifacts do not collide; Apple cache keys include bridge ABI, Metal runtime policy, MSL source, launch metadata, determinism options, and tuning choice |
| Apple fixed bridge | `jitml service` (host-native instance) and `jitml internal install-metal-bridge` | fixed bridge under `./.build/host/apple-silicon/`; per-kernel Apple source metadata under `./.build/jit/apple-silicon/<hash>.metal.json` | The fixed bridge is process-stable and not generated per kernel; per-model generated-dylib symlinks are deleted |
| Kubeconfig | `jitml bootstrap --<substrate>` | `./.build/jitml.kubeconfig` | The CLI never touches `~/.kube/config` |
| Generated Dhall and runtime metadata | `jitml bootstrap --<substrate>` / `jitml cluster up --substrate <substrate>` | `./.build/conf/`, `./.build/conf/cluster/Resources.dhall`, `./.build/runtime/cluster-publication.json`, `./.build/runtime/cluster-reconcile-stamp.json`, `./.build/kind/<substrate>/` | Host Dhall exists only on Apple; Linux uses only the cluster ConfigMap Dhall. `Resources.dhall` is the decoded materialized resource profile. The reconcile stamp is written only after live publication and binds its schema, substrate, recovered edge, deterministic source fingerprint, and host top-level OCI descriptor for each application tag; convergence separately proves every node target equals that host descriptor and every application Pod `imageID` equals the uniform node config digest. An exact retained match leaves both publication and stamp byte-stable and exits `3`. |
| Kind hostPath PV state | per-StatefulSet PVs; `JitML.Cluster.StatefulPV` startup projection | `./.data/<namespace>/<StatefulSet>/pv_<replica-int>/`; Docker-backed `linux-cpu` and Apple Silicon bind the in-node paths to `/var/local/jitml-stateful-pv/...` before containerd and kubelet start | `.data` remains the checked-in PV identity and linted hostPath layout. The authoritative node-local bytes live in each retained node's `/var` volume; the exported startup bundle lives in its node filesystem. Startup ordering and actual consumer-origin checks are implemented with scoped container validation passed and retained-node live rollout pending as recorded above. Linux CUDA retains its direct `.data` path and Postgres ownership normalization. |
| Checkpoint store | `jitml service` (training path); local interpreter and `HasMinIO` writer in `JitML.Checkpoint.Store` | MinIO `jitml-checkpoints/<experiment-hash>/{blobs,artifacts,manifests,pointers}`; local tests use a filesystem object root with the same key layout | Mounted workers resolve in-cluster MinIO from `BootConfig`. Candidate/completed writers return distinct opaque results; only the completed writer takes mandatory completion, CASes the current ETag, and can return `PointerWritten` for event publication. Immutable MinIO conflicts GET and accept only exact bytes; the local interpreter uses atomic hard-link create and byte equality. Latest admission performs `P1` → one exact canonical envelope and typed payload variant → exact `P2` equality before physical binding; known-address admission skips pointer reads. Non-supervised Product publication resolves each already-written companion pointer before the weight-only manifest write, and Store verifies the fetched artifact against its exact pointer SHA. Both payload variants yield Store's opaque admission types in their permitted scope, and Product Pipeline consumes `AdmittedCompletedCheckpoint` above Store. A supervised row encoded as weight-only and a non-product weight-only payload remain outside completed Product admission. ✅ Sprints `10.6`, `10.12`, and `19.4` remain closed across the Phase `235` single-envelope and Phase `236` single-admission-path migrations. |
| Trial store | `jitml tune` | MinIO `jitml-trials/<sha256(resolved-dhall \|\| trial-seed)>/` | Trial transcripts content-addressed |
| TensorBoard events | `jitml service` writers | MinIO `jitml-tensorboard/<experiment-hash>/shards/*.tfevents` plus checkpoint sidecars | Stateless TB pod reads from MinIO |
| RL transcripts | `jitml rl train` / `jitml rl rollout` | MinIO `jitml-transcripts/` | Analog of MCTS's `.mcts-cache/transcripts/` |
| Plan suite | repository worktree | `DEVELOPMENT_PLAN/` | This document set |
| Doctrine | repository worktree | `README.md` (root) | Authoritative CLI doctrine |
| Governed engineering docs | repository worktree | `documents/engineering/` | Project-specific elaborations of the doctrine and project-owned content |
| Generated-section registry and docs metadata lint | code | `src/JitML/Generated/Registry.hs`, `src/JitML/Docs/Check.hs` | Authoritative for `jitml docs check` and `jitml docs generate`. ✅ Done for Sprint `0.3`: the checker enforces the governed-document metadata contract (`Status`, `Supersedes`, `Referenced by`, `Generated sections`, and `Purpose`) and reconciles generated-section metadata with physical markers and the registry. |
| Tracking-generated-paths registry | code | `src/JitML/Generated/Paths.hs` | Authoritative for `jitml lint files` drift detection |

## Artefact Locations

This table is the local artefact inventory for the implemented plan surfaces.
Current phase status is not inferred from that inventory; see
[00-overview.md → Status Authority](00-overview.md#status-authority).

| Type | Location | Purpose |
|------|----------|---------|
| Haskell application entrypoint | `app/Main.hs` | Thin shim into `App.main` per the library-first layout; Webapp serving is selected by `BootConfig.activeRole` |
| Haskell source modules | `src/JitML/` | CLI, cluster, daemon, runtime, SL/RL/AlphaZero/tuning, proto, engines, codegen, numerics, storage, inference, web, observability, generated-artifact tracking, checkpointing, `Test.{LivePlan,Report}`, bootstrap live rollout, and typed `Subprocess` support |
| Cabal package definition | `jitml.cabal` | Build, test, and dependency definition with `tested-with: ghc ==9.12.4`; declares the threaded `jitml` production executable and the ten report-card test-suite stanzas. |
| Cabal project definition | `cabal.project` | Repository-wide Cabal package-set definition with `with-compiler: ghc-9.12.4`, the codegen-toolchain pins, and the report-card knobs |
| Formatter config | `fourmolu.yaml` | Pinned 13 doctrine-mandated settings at repo root |
| Per-substrate Kind configs | `./kind/cluster-{apple-silicon,linux-cpu,linux-cuda}.yaml` rendered by `JitML.Cluster.Kind` | Checked-in configs use one `control-plane` plus one worker for every substrate; every materialized node bind-mounts `./.build/` and `./.data/` via `extraMounts`; Linux CUDA wires its worker containerd `nvidia` runtime handler and read-only host driver-root mounts for `RuntimeClass/nvidia`. |
| Bootstrap scripts | `./bootstrap/{apple-silicon,linux-cpu,linux-cuda}.sh` | Stage-0 idempotent reconcilers |
| Docker assets | `docker/Dockerfile`, `compose.yaml` | One Dockerfile producing one image (`jitml:local`) with the `jitml` executable and the style-tool/code-quality gate; the live rollout retags it as `jitml-demo:local` for the Webapp workload. Two host-networked compose service wrappers run over that image: headless `jitml` for bootstrap/code-quality/non-GPU command runs, and GPU-enabled `jitml-cuda` for direct live CUDA validation |
| Helm umbrella chart | `chart/Chart.yaml`, `chart/values.yaml`, `chart/values/`, `chart/templates/`, `chart/local/` | Subchart deps for Harbor, Pulsar, MinIO, Postgres, Envoy Gateway, Prometheus; checked-in local charts for TensorBoard, `jitml-service`, and `jitml-demo`; typed per-release values for direct dependency installs; templates for GatewayClass / Gateway / HTTPRoutes / EnvoyProxy / manual PVs / Deployments / RuntimeClass / dashboards; umbrella values live in `chart/values.yaml` unless a typed Helm subprocess passes a file from `chart/values/` |
| JIT source generation | `src/JitML/Codegen/{RuntimeSource,Cuda,MlpCuda,OneDnn,Metal,SourceFile}.hs`, `src/JitML/Engines/{CudaLocal,HasEngine,Local,MetalBridge}.hs`, `./.build/jit-src/<substrate>/<hash>/` | Haskell-generated compiler inputs for CUDA, oneDNN C++, and Apple MSL; target Apple cache writes `.metal.json` source metadata consumed by the fixed bridge. Local Linux CPU oneDNN primitive compile/load/run plus family/output-count symbol validation, local Linux CPU `HasEngine` dispatch, guarded CUDA local loader / `LocalCudaEngine` preflight dispatch, and host/container artifact ABI separation in the Linux CPU fingerprint remain unchanged |
| Protobuf contracts | `proto/tensorboard/event.proto`, `proto/jitml/{training,rl,tune,inference}.proto` | TensorBoard scalar Event schema plus jitML command/event envelopes |
| PureScript frontend | `web/package.json`, `web/spago.yaml`, `web/src/`, `web/test/`, `playwright/` | PureScript shell, generated contract file, `spec-node` smoke tests, Halogen panels, live-only Playwright scaffold, and `jitml-demo` route surface |
| Experiments | `experiments/` | Canonical experiment Dhall files (the "configuration is code" surface) |
| Cluster + run config Dhall | `dhall/cluster/` (resource budgets: kind-node cap + per-pod limits/replicas), `dhall/run/` (worker transport records) | Dhall remains an untrusted input boundary. Sprint `8.16` supplies the unit-safe raw-to-validated refinement core. Supervised training, tuning, and AlphaZero records carry a canonical versioned resolved plan / `PlanId`; their workers re-refine before effects. Traditional `RlRunConfig` now carries the canonical content-addressed `CompiledRlPlan` transport and id rather than primitive semantic budget fields. |
| Tests | `test/` | Per-stanza test trees (`test/unit/`, `test/integration/`, `test/sl-canonicals/`, `test/rl-canonicals/`, `test/hyperparameter/`, `test/backends/`, `test/daemon-lifecycle/`, `test/e2e/`, `test/negative-controls/`, `test/model-convergence/`) and pure-renderer snapshot fixtures under `test/snapshots/{cache,cli,cluster,observability,prerequisite}/`. The target adds typed scenario/lane journals, not numerical golden fixtures. No `test/golden/` directory — per-substrate curves, trajectories, transcripts, backend deltas, and sampler trial values remain forbidden per [../README.md → Snapshot targets → Numerical-fixture prohibition](../README.md#snapshot-targets). |
| Development plan | `DEVELOPMENT_PLAN/` | This plan suite |
| Doctrine | `README.md` | Authoritative CLI doctrine at repo root |
| Project README | `README.md` | Project intent, command surface, doctrine scope, build instructions |
| Agent guardrails | `AGENTS.md`, `CLAUDE.md` | Git-command restrictions and doctrine pointers for LLM agents |
| Generated CLI artefacts | `documents/cli/commands.md`, `share/man/man1/jitml*.1`, `share/completion/{bash,zsh,fish}/` | Fully-generated; tracked by `trackingGeneratedPaths`; hand edits fail `jitml lint files` |

## Related Documents

- [README.md](README.md)
- [00-overview.md](00-overview.md)
- [development_plan_standards.md](development_plan_standards.md)
- [legacy-tracking-for-deletion.md](legacy-tracking-for-deletion.md)
- [../README.md](../README.md)
