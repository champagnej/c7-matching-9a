import C7.Capacity
import Mathlib.Tactic

/-! One node of a private tree. Left and right families carry labels. A rule sends an output label to a list of
(left label, right label) products. If the formal table check `Safe` passes, the outputs are codes, separate as
required, and their weights are the sums of the products. This is the only step the tree induction needs. -/

namespace C7
open C9aShannon

set_option linter.unusedSectionVars false
variable {ι κ : Type} [Fintype ι] [Fintype κ] [DecidableEq ι] [DecidableEq κ]

/-- Every word of `X` separates from every word of `Y`. -/
def Sep (X Y : Finset (PartialWord ι)) : Prop := ∀ u ∈ X, ∀ v ∈ Y, PWSeparated u v

/-- All concatenations of a word of `X` with a word of `Y`. -/
def boxW (X : Finset (PartialWord ι)) (Y : Finset (PartialWord κ)) : Finset (PartialWord (ι ⊕ κ)) :=
  (X ×ˢ Y).image fun p => prodPW p.1 p.2

variable {Λ M O : Type} [DecidableEq Λ] [DecidableEq M]

/-- The union of the products listed for one output label. -/
def out (L : Λ → Finset (PartialWord ι)) (R : M → Finset (PartialWord κ)) (terms : List (Λ × M)) :
    Finset (PartialWord (ι ⊕ κ)) :=
  terms.toFinset.biUnion fun x => boxW (L x.1) (R x.2)

/-- Two products are formally safe if a left pair or a right pair is known to separate. -/
def safe (A : Λ → Λ → Bool) (B : M → M → Bool) (x y : Λ × M) : Bool := A x.1 y.1 || B x.2 y.2

theorem sep_box_left {X X' : Finset (PartialWord ι)} (Y Y' : Finset (PartialWord κ)) (h : Sep X X') :
    Sep (boxW X Y) (boxW X' Y') := by
  intro w₁ hw₁ w₂ hw₂
  unfold boxW at hw₁ hw₂
  rcases Finset.mem_image.mp hw₁ with ⟨⟨u₁, v₁⟩, h₁, rfl⟩
  rcases Finset.mem_image.mp hw₂ with ⟨⟨u₂, v₂⟩, h₂, rfl⟩
  rcases Finset.mem_product.mp h₁ with ⟨hu₁, _⟩
  rcases Finset.mem_product.mp h₂ with ⟨hu₂, _⟩
  rcases h u₁ hu₁ u₂ hu₂ with ⟨i, a, b, ha, hb, hna⟩
  exact ⟨Sum.inl i, a, b, ha, hb, hna⟩

theorem sep_box_right (X X' : Finset (PartialWord ι)) {Y Y' : Finset (PartialWord κ)} (h : Sep Y Y') :
    Sep (boxW X Y) (boxW X' Y') := by
  intro w₁ hw₁ w₂ hw₂
  unfold boxW at hw₁ hw₂
  rcases Finset.mem_image.mp hw₁ with ⟨⟨u₁, v₁⟩, h₁, rfl⟩
  rcases Finset.mem_image.mp hw₂ with ⟨⟨u₂, v₂⟩, h₂, rfl⟩
  rcases Finset.mem_product.mp h₁ with ⟨_, hv₁⟩
  rcases Finset.mem_product.mp h₂ with ⟨_, hv₂⟩
  rcases h v₁ hv₁ v₂ hv₂ with ⟨k, a, b, ha, hb, hna⟩
  exact ⟨Sum.inr k, a, b, ha, hb, hna⟩

private lemma sep_box_of_safe {L : Λ → Finset (PartialWord ι)} {R : M → Finset (PartialWord κ)}
    {A : Λ → Λ → Bool} {B : M → M → Bool}
    (hA : ∀ a b, A a b = true → Sep (L a) (L b)) (hB : ∀ a b, B a b = true → Sep (R a) (R b))
    {x y : Λ × M} (h : safe A B x y = true) :
    Sep (boxW (L x.1) (R x.2)) (boxW (L y.1) (R y.2)) := by
  cases h1 : A x.1 y.1 with
  | false =>
    simp only [safe, h1, Bool.false_or] at h
    exact sep_box_right (L x.1) (L y.1) (hB x.2 y.2 h)
  | true =>
    exact sep_box_left (R x.2) (R y.2) (hA x.1 y.1 h1)

private lemma boxW_code {X : Finset (PartialWord ι)} {Y : Finset (PartialWord κ)}
    (hX : IsPartialCode X) (hY : IsPartialCode Y) :
    IsPartialCode (boxW X Y) := by
  unfold boxW
  convert (isPartialCode_prod hX hY).1

private lemma boxW_weight {X : Finset (PartialWord ι)} {Y : Finset (PartialWord κ)}
    (hX : IsPartialCode X) (hY : IsPartialCode Y) (t : ℝ) :
    pwWeight t (boxW X Y) = pwWeight t X * pwWeight t Y := by
  unfold boxW
  convert (isPartialCode_prod hX hY).2 t

/-- Outputs whose terms are pairwise safe across two lists separate. -/
theorem out_sep {L : Λ → Finset (PartialWord ι)} {R : M → Finset (PartialWord κ)}
    {A : Λ → Λ → Bool} {B : M → M → Bool}
    (hA : ∀ a b, A a b = true → Sep (L a) (L b)) (hB : ∀ a b, B a b = true → Sep (R a) (R b))
    {s t : List (Λ × M)} (h : ∀ x ∈ s, ∀ y ∈ t, safe A B x y = true) :
    Sep (out L R s) (out L R t) := by
  intro u hu v hv
  unfold out at hu hv
  rcases Finset.mem_biUnion.mp hu with ⟨x, hx, hux⟩
  rcases Finset.mem_biUnion.mp hv with ⟨y, hy, hvy⟩
  rw [List.mem_toFinset] at hx hy
  exact sep_box_of_safe hA hB (h x hx y hy) u hux v hvy

/-- An output whose distinct terms are pairwise safe is a partial code. -/
theorem out_code {L : Λ → Finset (PartialWord ι)} {R : M → Finset (PartialWord κ)}
    {A : Λ → Λ → Bool} {B : M → M → Bool}
    (hA : ∀ a b, A a b = true → Sep (L a) (L b)) (hB : ∀ a b, B a b = true → Sep (R a) (R b))
    (cL : ∀ a, IsPartialCode (L a)) (cR : ∀ b, IsPartialCode (R b))
    {s : List (Λ × M)} (h : ∀ x ∈ s, ∀ y ∈ s, x ≠ y → safe A B x y = true) :
    IsPartialCode (out L R s) := by
  intro u hu v hv hne
  unfold out at hu hv
  rcases Finset.mem_biUnion.mp hu with ⟨x, hx, hux⟩
  rcases Finset.mem_biUnion.mp hv with ⟨y, hy, hvy⟩
  rw [List.mem_toFinset] at hx hy
  by_cases hxy : x = y
  · rw [← hxy] at hvy
    exact boxW_code (cL x.1) (cR x.2) u hux v hvy hne
  · exact sep_box_of_safe hA hB (h x hx y hy hxy) u hux v hvy

/-- The weight of an output is the sum of its products. -/
theorem out_weight {L : Λ → Finset (PartialWord ι)} {R : M → Finset (PartialWord κ)}
    {A : Λ → Λ → Bool} {B : M → M → Bool}
    (hA : ∀ a b, A a b = true → Sep (L a) (L b)) (hB : ∀ a b, B a b = true → Sep (R a) (R b))
    (cL : ∀ a, IsPartialCode (L a)) (cR : ∀ b, IsPartialCode (R b))
    {s : List (Λ × M)} (nd : s.Nodup) (h : ∀ x ∈ s, ∀ y ∈ s, x ≠ y → safe A B x y = true) (t : ℝ) :
    pwWeight t (out L R s) = (s.map fun x => pwWeight t (L x.1) * pwWeight t (R x.2)).sum := by
  have hdisj : (s.toFinset : Set (Λ × M)).PairwiseDisjoint fun x => boxW (L x.1) (R x.2) := by
    intro x hx y hy hxy
    rw [Finset.mem_coe, List.mem_toFinset] at hx hy
    apply Finset.disjoint_left.mpr
    intro w hw₁ hw₂
    exact pwSeparated_ne (sep_box_of_safe hA hB (h x hx y hy hxy) w hw₁ w hw₂) rfl
  calc
    pwWeight t (out L R s)
        = ∑ w ∈ s.toFinset.biUnion (fun x => boxW (L x.1) (R x.2)), (t⁻¹) ^ specCount w := rfl
    _ = ∑ x ∈ s.toFinset, ∑ w ∈ boxW (L x.1) (R x.2), (t⁻¹) ^ specCount w :=
          Finset.sum_biUnion hdisj
    _ = ∑ x ∈ s.toFinset, pwWeight t (L x.1) * pwWeight t (R x.2) := by
          refine Finset.sum_congr rfl fun x _ => ?_
          exact boxW_weight (cL x.1) (cR x.2) t
    _ = (s.map fun x => pwWeight t (L x.1) * pwWeight t (R x.2)).sum := by
          simp only [List.sum_toFinset, nd]

end C7
