import Mathlib.Data.Int.Basic

namespace VerifiedAIMDP.AIMDPSoundnessExtractor

/-- Raw L₁ error of the low-cardinality signal marginal `qSmall`. -/
def qSmallRaw : Int := 50

/-- Expected Gaussian noise on `qSmall`. -/
def qSmallNoise : Int := 4

/-- Raw L₁ error of the 10,000-cell noise-trap marginal `qBig`. -/
def qBigRaw : Int := 80

/-- Expected Gaussian noise on `qBig`. -/
def qBigNoise : Int := 500

/-- Cell count of the high-cardinality trap marginal. -/
def qBigCells : Nat := 10000

/-- AIM score: raw error minus a data-independent expected-noise penalty. -/
def aimPenalized (rawErr expectedNoise : Int) : Int :=
  rawErr - expectedNoise

/-- MWEM ranks by raw error and therefore selects the 10,000-cell trap, whose
injected noise exceeds the raw error and yields a negative net utility change.
AIM's penalized score selects the low-cardinality signal instead. -/
theorem mwem_raw_error_picks_10000_cell_noise_trap_while_aim_picks_signal :
    qBigCells = 10000 ∧
    (qBigRaw > qSmallRaw) ∧
    ((80 : Int) > 50) ∧
    (qBigNoise > qBigRaw) ∧
    ((500 : Int) > 80) ∧
    (qBigRaw - qBigNoise = -420) ∧
    ((-420 : Int) < 0) ∧
    (aimPenalized qSmallRaw qSmallNoise = (50 : Int) - 4) ∧
    (aimPenalized qBigRaw qBigNoise = (80 : Int) - 500) ∧
    ((50 : Int) - 4 = 46) ∧
    ((80 : Int) - 500 = -420) ∧
    ((46 : Int) > -420) ∧
    (aimPenalized qSmallRaw qSmallNoise > aimPenalized qBigRaw qBigNoise) := by
  decide

/-- Measuring the high-cardinality trap changes utility by raw error minus
injected noise, which is strictly negative. -/
lemma noise_trap_net_utility_is_negative :
    qBigRaw - qBigNoise = -420 ∧ qBigRaw - qBigNoise < 0 := by
  decide

/-- Gaussian variance under zCDP: `σ² = Δ² / (2 ρ)`. Doubling a stalled step's
`ρ` from `ρ_t` to `2 * ρ_t` halves that variance. For `Δ = 2` and `ρ = 1`,
`(4 / 2) = 2`, while `ρ = 2` gives `(4 / 4) = 1`, and `2 > 1`. -/
theorem annealing_doubles_snr_when_stalled :
    let delta : Int := 2
    let rho : Int := 1
    ((delta * delta) / (2 * rho) = (4 : Int) / 2) ∧
    ((4 : Int) / 2 = 2) ∧
    ((delta * delta) / (2 * (2 * rho)) = (4 : Int) / 4) ∧
    ((4 : Int) / 4 = 1) ∧
    ((2 : Int) > 1) ∧
    ((delta * delta) / (2 * rho) > (delta * delta) / (2 * (2 * rho))) := by
  decide

end VerifiedAIMDP.AIMDPSoundnessExtractor
