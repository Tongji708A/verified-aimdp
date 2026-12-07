import Mathlib.Data.Int.Basic

namespace VerifiedAIMDP.AnnealedZCDPBudgetFilter

/-- AIM allocates at most the remaining zCDP budget on one adaptive step. -/
def aimAllocStep (rhoTotal spent proposed : ℕ) : ℕ :=
  min proposed (rhoTotal - spent)

/-- Fold the step allocator over an adaptive sequence of proposed zCDP spends. -/
def aimRunFilter (rhoTotal : ℕ) : List ℕ → ℕ → ℕ
  | [], spent => spent
  | p :: ps, spent =>
    let step := aimAllocStep rhoTotal spent p
    aimRunFilter rhoTotal ps (spent + step)

/-- A single step is capped by the remaining zCDP budget. -/
lemma aimAllocStep_le_remaining :
    ∀ rhoTotal spent p : ℕ, spent ≤ rhoTotal →
      aimAllocStep rhoTotal spent p ≤ rhoTotal - spent := by
  intros
  unfold aimAllocStep
  omega

/-- One allocation never pushes cumulative spend past the total zCDP budget. -/
theorem aimAllocStep_never_overshoots_remaining_zcdp :
    ∀ rhoTotal spent p : ℕ, spent ≤ rhoTotal → spent + aimAllocStep rhoTotal spent p ≤ rhoTotal := by
  intros
  unfold aimAllocStep
  omega

/-- Arbitrary adaptive proposal sequences stay inside the total zCDP budget. -/
theorem aimRunFilter_respects_rhoTotal_under_arbitrary_adaptive_doublings :
    ∀ (proposals : List ℕ) (rhoTotal spent : ℕ),
      spent ≤ rhoTotal → aimRunFilter rhoTotal proposals spent ≤ rhoTotal := by
  intro ps
  induction ps with
  | nil =>
    intros
    simpa [aimRunFilter]
  | cons p rest ih =>
    intros rhoTotal spent hs
    simp only [aimRunFilter]
    exact ih rhoTotal _ (aimAllocStep_never_overshoots_remaining_zcdp rhoTotal spent p hs)

end VerifiedAIMDP.AnnealedZCDPBudgetFilter
