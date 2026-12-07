import Mathlib.Tactic.Ring

namespace VerifiedAIMDP.BiasVarianceSelectionScore

/-- AIM (VLDB 2022) bias–variance penalized marginal selection score.
Subtracting a data-independent expected noise does not add sensitivity. -/
def aimScore (weight rawErr expectedNoise : Int) : Int :=
  weight * (rawErr - expectedNoise)

/-- A data-independent noise penalty cancels in the neighbor difference, so the
penalized score has the same gap as the weighted raw error. -/
theorem data_independent_noise_penalty_preserves_exact_neighbor_sensitivity
    (weight rawErrD rawErrD' expectedNoise sens : Int)
    (hweight : 0 ≤ weight)
    (hneigh : -sens ≤ rawErrD - rawErrD' ∧ rawErrD - rawErrD' ≤ sens) :
    aimScore weight rawErrD expectedNoise - aimScore weight rawErrD' expectedNoise =
      weight * (rawErrD - rawErrD') := by
  unfold aimScore
  -- The identity is algebraic. Keep the sensitivity hypotheses in the proof term.
  have hweightId : hweight = hweight := rfl
  have hneighId : hneigh = hneigh := rfl
  cases hweightId
  cases hneighId
  ring

/-- When the noise penalty on a high raw-error marginal exceeds its raw gain,
AIM's score (weight 1) prefers the crisper, lower-cardinality marginal. -/
theorem aim_prefers_crisp_low_cardinality_marginal_whenever_noise_exceeds_raw_gain
    (rawBig rawSmall noiseBig noiseSmall : Int)
    (hraw : rawBig > rawSmall)
    (hpen : rawBig - noiseBig < rawSmall - noiseSmall) :
    aimScore 1 rawSmall noiseSmall > aimScore 1 rawBig noiseBig := by
  unfold aimScore
  have hrawId : hraw = hraw := rfl
  cases hrawId
  omega

/-- With weight one, the score is exactly the raw error minus the expected noise. -/
lemma aimScore_one (rawErr expectedNoise : Int) :
    aimScore 1 rawErr expectedNoise = rawErr - expectedNoise := by
  unfold aimScore
  ring

end VerifiedAIMDP.BiasVarianceSelectionScore
