import C9a.PartialCode

/-! For any `t ≥ 1`: a partial code of weight above one at rate `t` gives `t < Θ(C₇)`. -/

namespace C7
open C9aShannon

theorem capacity_gt_of_partialCode {n : ℕ} (hn : 0 < n) {t : ℝ} (ht : 1 ≤ t)
    {C : Finset (PartialWord (Fin n))} (hC : IsPartialCode C) (hW : 1 < pwWeight t C) :
    t < shannonCapacityC7 := by
  obtain ⟨d, hd, S, hS, hlt⟩ := exists_indepSet_of_partialCode hn ht hC hW
  have h0 : (0 : ℝ) ≤ t := le_trans zero_le_one ht
  have hd' : (0 : ℝ) < d := Nat.cast_pos.mpr hd
  have hmax : t ^ d < (maxIndepSet d : ℝ) :=
    lt_of_lt_of_le hlt (by exact_mod_cast card_le_maxIndepSet hS)
  have hroot := Real.rpow_lt_rpow (pow_nonneg h0 d) hmax (inv_pos.mpr hd')
  rw [← Real.rpow_natCast, ← Real.rpow_mul h0, mul_inv_cancel₀ hd'.ne', Real.rpow_one] at hroot
  exact lt_of_lt_of_le hroot (le_ciSup shannonCapacityC7_bddAbove ⟨d, hd⟩)

/-- The same on any finite index type. -/
theorem capacity_gt {ι : Type} [Fintype ι] [Nonempty ι] {t : ℝ} (ht : 1 ≤ t)
    {C : Finset (PartialWord ι)} (hC : IsPartialCode C) (hW : 1 < pwWeight t C) :
    t < shannonCapacityC7 := by
  classical
  obtain ⟨h1, h2⟩ := isPartialCode_reindex (Fintype.equivFin ι) hC
  exact capacity_gt_of_partialCode Fintype.card_pos ht h1 (by rw [h2]; exact hW)

end C7
#print axioms C7.capacity_gt
