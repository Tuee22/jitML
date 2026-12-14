{-# LANGUAGE OverloadedStrings #-}

-- | Phase 305 hermetic controls for the fixed nine-case arena measurement.
-- A saturated initial observation is named as measurement saturation, distinct
-- from insufficient learning, and exact counts are rendered for diagnosis. None
-- of these controls changes an opponent, seed, budget, bar or decision, and
-- none fabricates a real arena result.
module ArenaMeasurementControls (connect4SaturationTests, hexUnsaturatedTests) where

import Data.Text qualified as Text
import Test.Tasty (TestTree, testGroup)
import Test.Tasty.HUnit (assertBool, assertFailure, testCase, (@?=))

import JitML.Product.NativeArenaLearningPolicy qualified as Policy

counts :: Int -> Int -> Int -> IO Policy.NativeArenaScoreCounts
counts wins draws losses =
  either (assertFailure . Text.unpack) pure (Policy.mkNativeArenaScoreCounts wins draws losses)

connect4SaturationTests :: TestTree
connect4SaturationTests =
  testGroup
    "Phase 305.1 Connect4 saturated initial"
    [ testCase "an untrained initial score at the structural maximum is named measurement saturation" $ do
        maximal <- counts 9 0 0
        let finding = Policy.nativeArenaSaturatedInitialFinding [(index, maximal) | index <- [0 .. 4]]
        finding
          @?= Just
            "native arena initial observation already at the structural maximum for seeds 0,1,2,3,4: strict initial gain is unattainable (measurement saturation, not insufficient learning)"
    , testCase "only the seeds whose initial score is maximal are named" $ do
        maximal <- counts 9 0 0
        below <- counts 8 0 1
        Policy.nativeArenaSaturatedInitialFinding
          [(0, below), (1, maximal), (2, below), (3, maximal), (4, below)]
          @?= Just
            "native arena initial observation already at the structural maximum for seeds 1,3: strict initial gain is unattainable (measurement saturation, not insufficient learning)"
    , testCase "an initial score below the maximum is never labelled saturation" $ do
        below <- counts 8 1 0
        other <- counts 6 0 3
        Policy.nativeArenaSaturatedInitialFinding [(index, below) | index <- [0 .. 3]] @?= Nothing
        Policy.nativeArenaSaturatedInitialFinding [(4, other)] @?= Nothing
    , testCase "a saturated initial score cannot be strictly exceeded by any nine-case result" $ do
        maximal <- counts 9 0 0
        results <-
          sequence [counts wins draws (9 - wins - draws) | wins <- [0 .. 9], draws <- [0 .. 9 - wins]]
        assertBool
          "a nine-case result strictly exceeded the structural maximum"
          ( all
              (\final -> Policy.nativeArenaCountsExactScore final <= Policy.nativeArenaCountsExactScore maximal)
              results
          )
    , testCase "the saturation label is data only and leaves the exact score and counts unchanged" $ do
        maximal <- counts 9 0 0
        Policy.nativeArenaCountsExactScore maximal @?= 1
        Policy.renderNativeArenaScoreCounts maximal @?= "9/0/0"
    ]

hexUnsaturatedTests :: TestTree
hexUnsaturatedTests =
  testGroup
    "Phase 305.2 Hex unsaturated initial"
    [ testCase "noisy unsaturated initial observations are never labelled saturation" $ do
        first <- counts 6 0 3
        second <- counts 8 0 1
        Policy.nativeArenaSaturatedInitialFinding
          [(0, first), (1, second), (2, first), (3, second), (4, first)]
          @?= Nothing
    , testCase "a final score below or equal to an unsaturated initial score is not a gain" $ do
        initial <- counts 8 0 1
        worse <- counts 6 0 3
        same <- counts 8 0 1
        assertBool
          "a worse final score counted as a gain"
          (Policy.nativeArenaCountsExactScore worse <= Policy.nativeArenaCountsExactScore initial)
        assertBool
          "an unchanged final score counted as a gain"
          (Policy.nativeArenaCountsExactScore same <= Policy.nativeArenaCountsExactScore initial)
    , testCase "a strict gain from an unsaturated initial score remains attainable" $ do
        initial <- counts 6 0 3
        better <- counts 7 0 2
        assertBool
          "an improved final score was not a gain"
          (Policy.nativeArenaCountsExactScore better > Policy.nativeArenaCountsExactScore initial)
    , testCase "arena counts render exactly as wins draws losses of the nine cases" $ do
        mixed <- counts 5 1 3
        Policy.renderNativeArenaScoreCounts mixed @?= "5/1/3"
        Text.length (Policy.renderNativeArenaScoreCounts mixed) @?= 5
    ]
