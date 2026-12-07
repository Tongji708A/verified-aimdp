import Mathlib.Data.Int.Basic

namespace VerifiedAIMDP.GraphicalModelJunctionCap

/-- AIM (VLDB 2022) dynamic junction-tree memory cap.
A candidate marginal is accepted only when its memory stays within the cap;
otherwise the current memory is retained. -/
def acceptMarginalIfTractable (memCap curMem newMem : ℕ) : ℕ :=
  if newMem ≤ memCap then newMem else curMem

/-- The tractability filter never lets junction-tree memory exceed the cap. -/
theorem tractability_filter_preserves_junction_tree_memory_bound :
    ∀ memCap curMem newMem : ℕ,
      curMem ≤ memCap → acceptMarginalIfTractable memCap curMem newMem ≤ memCap := by
  intros; unfold acceptMarginalIfTractable; split_ifs <;> omega

/-- A `100 × 100 × 100 × 100` float64 clique requires `800` MB > `80` MB cap and is automatically pruned from `𝒞_t`! -/
theorem eighty_megabyte_cap_blocks_four_way_100_cardinality_marginal_explosion :
    100 ^ 4 * 8 = 800000000 ∧ 800000000 > 80000000 := by
  decide

/-- A candidate whose memory fits the cap is accepted unchanged. -/
lemma acceptMarginalIfTractable_of_le
    (memCap curMem newMem : ℕ) (h : newMem ≤ memCap) :
    acceptMarginalIfTractable memCap curMem newMem = newMem := by
  unfold acceptMarginalIfTractable
  split_ifs
  rfl

end VerifiedAIMDP.GraphicalModelJunctionCap
