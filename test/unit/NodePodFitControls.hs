{-# LANGUAGE OverloadedStrings #-}

-- | Controls for generated node and pod arithmetic (Phase 297.1). The group and
-- case names are the independently listed identities of the planned routes; the
-- fixtures are independent of the code under test.
module NodePodFitControls
  ( arithmeticRefusals
  , profileDerivation
  , workloadPeaks
  )
where

import Data.Either (isLeft, isRight)
import Data.Text (Text)
import Data.Text qualified as Text
import Test.Tasty (TestTree, testGroup)
import Test.Tasty.HUnit (assertBool, assertFailure, testCase, (@?=))

import JitML.Cluster.ResourceBudget
  ( ResourceEnvelope (..)
  , RuntimeCapacity (..)
  , WorkloadBudget (..)
  , WorkloadPlacement (..)
  , validateResourceEnvelope
  , validateWorkloadRequests
  )
import JitML.Cluster.Resources
  ( ClusterResources (..)
  , ComponentBudget (..)
  , defaultClusterResources
  )

mib, gib :: Integer
mib = 1048576
gib = 1024 * mib

runtime16 :: RuntimeCapacity
runtime16 = RuntimeCapacity 4 (16 * gib)

small16 :: ClusterResources
small16 =
  defaultClusterResources
    { nodeMemoryMiB = 5120
    , nodeCpus = "1.5"
    , workerCount = 1
    , jobMemoryMiB = 4096
    , jobCpus = "1"
    , systemReserveMiB = 1536
    , nodeSystemMemoryMiB = 1024
    , nodeSystemCpus = "250m"
    , scheduleOnControlPlane = True
    , registry = ComponentBudget 1 "50m" "500m" "128Mi" "512Mi"
    , minio = ComponentBudget 1 "100m" "500m" "256Mi" "1Gi"
    , pulsar = ComponentBudget 1 "50m" "500m" "128Mi" "1Gi"
    , prometheus = ComponentBudget 1 "50m" "500m" "256Mi" "1Gi"
    , grafana = ComponentBudget 1 "25m" "250m" "128Mi" "512Mi"
    , jitmlService = ComponentBudget 1 "200m" "2" "512Mi" "2Gi"
    , jitmlDemo = ComponentBudget 1 "100m" "2" "512Mi" "3Gi"
    , tensorboard = ComponentBudget 1 "25m" "250m" "128Mi" "512Mi"
    , supporting = ComponentBudget 1 "25m" "250m" "64Mi" "512Mi"
    , gateway = ComponentBudget 1 "25m" "500m" "128Mi" "1Gi"
    , numericalWorkload = ComponentBudget 1 "250m" "1" "1Gi" "1536Mi"
    }

accepted :: Either Text value -> IO value
accepted = either (assertFailure . Text.unpack) pure

arithmeticRefusals :: TestTree
arithmeticRefusals =
  testGroup
    "Phase 297.1 51.2.v1.arithmetic"
    [ testCase "retained assertion control" $ do
        assertBool "the sound profile is admitted" (isRight (validateResourceEnvelope runtime16 small16))
        -- Rendered and effective mismatch: a smaller observed runtime refuses the plan.
        assertBool
          "a runtime smaller than the plan is refused"
          (isLeft (validateResourceEnvelope (RuntimeCapacity 4 (8 * gib)) small16))
        -- Missing limits.
        assertBool
          "a missing CPU limit is refused"
          ( isLeft
              ( validateResourceEnvelope
                  runtime16
                  small16 {jitmlService = (jitmlService small16) {budgetCpuLimit = ""}}
              )
          )
        -- Excessive replicas for the worker count.
        assertBool
          "replicas above the worker count are refused"
          ( isLeft
              ( validateResourceEnvelope
                  runtime16
                  small16 {jitmlService = (jitmlService small16) {budgetReplicas = 2}}
              )
          )
        -- An inherited limit cannot consume the node-system reserve.
        assertBool
          "a pod limit that consumes the reserve is refused"
          ( isLeft
              ( validateResourceEnvelope
                  runtime16
                  small16 {jitmlDemo = (jitmlDemo small16) {budgetMemoryLimit = "5Gi"}}
              )
          )
        -- Helper overlap: a reserve that leaves no application capacity.
        assertBool
          "a reserve that consumes the node is refused"
          (isLeft (validateResourceEnvelope runtime16 small16 {nodeSystemMemoryMiB = 5120}))
    ]

profileDerivation :: TestTree
profileDerivation =
  testGroup
    "Phase 297.1 51.2.d1.profile"
    [ testCase "retained assertion control" $ do
        envelope <- accepted (validateResourceEnvelope runtime16 small16)
        -- Requests, limits, replicas and node caps are derived from the profile.
        envelopeNodeCount envelope @?= 2
        envelopeHardMemoryBytes envelope @?= 15872 * mib
        envelopeHardCpuMilli envelope @?= 4000
        envelopeNodeApplicationMemoryBytes envelope @?= 4096 * mib
        envelopeNodeApplicationCpuMilli envelope @?= 1250
        -- Over-budget capacity is refused rather than silently clamped.
        assertBool
          "an over-budget node is refused"
          (isLeft (validateResourceEnvelope runtime16 small16 {nodeMemoryMiB = 12288}))
        assertBool
          "a double-reserved node is refused"
          (isLeft (validateResourceEnvelope runtime16 small16 {systemReserveMiB = 20000}))
    ]

workloadPeaks :: TestTree
workloadPeaks =
  testGroup
    "Phase 297.1 51.2.d3.peaks"
    [ testCase "retained assertion control" $ do
        envelope <- accepted (validateResourceEnvelope runtime16 small16)
        let service = WorkloadBudget "service" AnySchedulableNode (ComponentBudget 1 "100m" "500m" "512Mi" "1Gi")
            startup = WorkloadBudget "startup" AnySchedulableNode (ComponentBudget 1 "100m" "500m" "512Mi" "1Gi")
            helper =
              WorkloadBudget "lifecycle-helper" AnySchedulableNode (ComponentBudget 1 "100m" "500m" "512Mi" "1Gi")
            client = WorkloadBudget "client" AnySchedulableNode (ComponentBudget 1 "100m" "500m" "512Mi" "1Gi")
        -- Startup, services, the lifecycle helper and the client all count together.
        validateWorkloadRequests envelope [service, startup, helper, client] @?= Right ()
        let hugeHelper = helper {workloadResources = ComponentBudget 1 "100m" "500m" "7Gi" "7Gi"}
        assertBool
          "a helper peak that does not fit is refused"
          (isLeft (validateWorkloadRequests envelope [service, startup, hugeHelper, client]))
        -- A historical node count is not evidence: the count follows the present profile.
        wide <- accepted (validateResourceEnvelope (RuntimeCapacity 8 (32 * gib)) small16 {workerCount = 2})
        envelopeNodeCount wide @?= 3
        envelopeNodeCount envelope @?= 2
    ]
