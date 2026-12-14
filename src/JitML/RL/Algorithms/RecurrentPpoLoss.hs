-- | Sprint 13.8 — real RecurrentPPO loss math.
--
-- RecurrentPPO is PPO with an LSTM/GRU policy. The loss math is
-- identical to PPO; what differs is the *backpropagation through time*
-- (BPTT) window — the trainer cuts the trajectory into BPTT-windowed
-- sub-sequences and computes the surrogate per window. This module
-- exposes the windowing helper plus the per-window loss alias.
module JitML.RL.Algorithms.RecurrentPpoLoss
  ( LstmState (..)
  , LstmStep
  , bpttWindows
  , initialLstmState
  , lstmBackward
  , lstmForward
  , lstmNextState
  , recurrentSurrogateLoss
  )
where

import Data.Vector.Unboxed (Vector)
import Data.Vector.Unboxed qualified as VU

import JitML.RL.Algorithms.PpoLoss (clippedSurrogateLoss)

-- | The carried policy memory. Both values are zero at episode start.
data LstmState = LstmState
  { lstmHidden :: !(Vector Double)
  , lstmCell :: !(Vector Double)
  }
  deriving stock (Eq, Show)

data LstmStep = LstmStep
  { lstmPreviousCell :: !(Vector Double)
  , lstmInputGate :: !(Vector Double)
  , lstmForgetGate :: !(Vector Double)
  , lstmOutputGate :: !(Vector Double)
  , lstmCandidate :: !(Vector Double)
  , lstmNextState :: !LstmState
  }

initialLstmState :: Int -> LstmState
initialLstmState width = LstmState zero zero
 where
  zero = VU.replicate width 0.0

-- | The learned affine output supplies four equal-width gate blocks in
-- input, forget, output and candidate order.
lstmForward :: LstmState -> Vector Double -> LstmStep
lstmForward previous gateLogits =
  LstmStep previousCell inputGate forgetGate outputGate candidate (LstmState hidden cell)
 where
  previousCell = lstmCell previous
  width = VU.length previousCell
  block offset = VU.slice (offset * width) width gateLogits
  inputGate = VU.map sigmoid (block 0)
  forgetGate = VU.map sigmoid (block 1)
  outputGate = VU.map sigmoid (block 2)
  candidate = VU.map tanh (block 3)
  cell =
    VU.zipWith
      (+)
      (VU.zipWith (*) forgetGate previousCell)
      (VU.zipWith (*) inputGate candidate)
  hidden = VU.zipWith (*) outputGate (VU.map tanh cell)
  sigmoid input
    | input >= 0 = 1.0 / (1.0 + exp (-input))
    | otherwise = let expInput = exp input in expInput / (1.0 + expInput)

-- | Differentiate the gates and previous cell. The device's input gradient
-- through the gate-producing affine supplies the previous hidden derivative.
lstmBackward
  :: LstmStep
  -> LstmState
  -- ^ Adjoints of the next hidden and cell values.
  -> (Vector Double, Vector Double)
lstmBackward step (LstmState hiddenAdjoint cellAdjoint) =
  (VU.concat [dInput, dForget, dOutput, dCandidate], dPreviousCell)
 where
  inputGate = lstmInputGate step
  forgetGate = lstmForgetGate step
  outputGate = lstmOutputGate step
  candidate = lstmCandidate step
  previousCell = lstmPreviousCell step
  tanhCell = VU.map tanh (lstmCell (lstmNextState step))
  tanhDerivative value = 1.0 - value * value
  combinedCell =
    VU.zipWith
      (+)
      cellAdjoint
      (VU.zipWith3 (\dh out th -> dh * out * tanhDerivative th) hiddenAdjoint outputGate tanhCell)
  sigmoidGradient = VU.zipWith (\g d -> d * g * (1.0 - g))
  dInput = sigmoidGradient inputGate (VU.zipWith (*) combinedCell candidate)
  dForget = sigmoidGradient forgetGate (VU.zipWith (*) combinedCell previousCell)
  dOutput = sigmoidGradient outputGate (VU.zipWith (*) hiddenAdjoint tanhCell)
  dCandidate = VU.zipWith3 (\dc gate value -> dc * gate * tanhDerivative value) combinedCell inputGate candidate
  dPreviousCell = VU.zipWith (*) combinedCell forgetGate

-- | Split a trajectory into BPTT windows of length @windowLen@. The
-- last window may be shorter than @windowLen@. The trainer detaches
-- the LSTM hidden state at the start of each window.
bpttWindows :: Int -> [a] -> [[a]]
bpttWindows windowLen xs
  | windowLen <= 0 = [xs]
  | null xs = []
  | otherwise =
      let (window, rest) = splitAt windowLen xs
       in window : bpttWindows windowLen rest

-- | RecurrentPPO surrogate per window: same shape as PPO's
-- 'clippedSurrogateLoss'. The trainer averages per-window losses
-- across the trajectory before applying the gradient step.
recurrentSurrogateLoss
  :: Double -> [Double] -> [Double] -> [Double] -> Double
recurrentSurrogateLoss = clippedSurrogateLoss
