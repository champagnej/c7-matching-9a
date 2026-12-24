import C7.Blocks

/-! Trees, stated as "a system with these weights exists". Each constructor of a tree is one theorem here. -/

namespace C7
open C9aShannon Lab

set_option linter.unusedSectionVars false
variable {c : Cls} {k h : ℕ} {t : ℝ}

section parity
variable {α κ : Type} [Fintype α] [Fintype κ] [DecidableEq α] [DecidableEq κ]

theorem prod_lift {α' κ' : Type} (f : α' ↪ α) (g : κ' ↪ κ) (u : PartialWord α') (v : PartialWord κ') :
    prodPW (lift f u) (lift g v) = lift (f.sumMap g) (prodPW u v) := by
  funext x
  rcases x with a | b
  · by_cases h : ∃ a', f a' = a
    · obtain ⟨a', rfl⟩ := h
      exact (lift_apply f u a').trans (lift_apply (f.sumMap g) (prodPW u v) (Sum.inl a')).symm
    · refine (lift_none f u h).trans (lift_none _ _ ?_).symm
      rintro ⟨a' | b', h'⟩
      · exact h ⟨a', Sum.inl.inj h'⟩
      · cases h'
  · by_cases h : ∃ b', g b' = b
    · obtain ⟨b', rfl⟩ := h
      exact (lift_apply g v b').trans (lift_apply (f.sumMap g) (prodPW u v) (Sum.inr b')).symm
    · refine (lift_none g v h).trans (lift_none _ _ ?_).symm
      rintro ⟨a' | b', h'⟩
      · cases h'
      · exact h ⟨b', Sum.inr.inj h'⟩

/-- The groups of a node are the groups of its two children. -/
def joinEmb (f : Blk k ↪ α) (g : Blk h ↪ κ) : Blk (k + h) ↪ α ⊕ κ :=
  (blkEquiv k h).symm.toEmbedding.trans (f.sumMap g)

theorem par_node (f : Blk k ↪ α) (g : Blk h ↪ κ) {a b : ZMod 2} {u : PartialWord (Blk k)}
    {v : PartialWord (Blk h)} (hu : Par c k a u) (hv : Par c h b v) :
    ∃ w, Par c (k + h) (a + b) w ∧ prodPW (lift f u) (lift g v) = lift (joinEmb f g) w := by
  refine ⟨_, par_join hu hv, ?_⟩
  rw [prod_lift, lift_lift]
  congr 1
  ext x
  simp [joinEmb]

/-- `L` has ordinary words of the right parity under `N`, `A`, `D`. -/
def ParOK (c : Cls) (f : Blk k ↪ α) (L : Lab → Finset (PartialWord α)) : Prop :=
  (∀ w ∈ L N, ∃ v, Par c k 0 v ∧ w = lift f v) ∧
    ∀ a, a = A ∨ a = D → ∀ w ∈ L a, ∃ v, Par c k 1 v ∧ w = lift f v

theorem out_par {f : Blk k ↪ α} {g : Blk h ↪ κ} {L : Lab → Finset (PartialWord α)}
    {R : Lab → Finset (PartialWord κ)} (hL : ParOK c f L) (hR : ParOK c g R) :
    ParOK c (joinEmb f g) fun a => out L R (std a) := by
  have mem : ∀ l w, w ∈ out L R l → ∃ x ∈ l, ∃ p ∈ L x.1, ∃ q ∈ R x.2, w = prodPW p q := by
    intro l w hw
    obtain ⟨x, hx, hw⟩ := Finset.mem_biUnion.mp hw
    obtain ⟨p, hp, rfl⟩ := Finset.mem_image.mp hw
    exact ⟨x, List.mem_toFinset.mp hx, p.1, (Finset.mem_product.mp hp).1, p.2, (Finset.mem_product.mp hp).2, rfl⟩
  have two : ∀ {x y : Lab} {a b : ZMod 2} {p q}, (∃ v, Par c k a v ∧ p = lift f v) →
      (∃ v, Par c h b v ∧ q = lift g v) → ∃ v, Par c (k + h) (a + b) v ∧ prodPW p q = lift (joinEmb f g) v := by
    rintro _ _ a b _ _ ⟨u, hu, rfl⟩ ⟨v, hv, rfl⟩
    exact par_node f g hu hv
  constructor
  · intro w hw
    obtain ⟨x, hx, p, hp, q, hq, rfl⟩ := mem _ w hw
    have e : (1 : ZMod 2) + 1 = 0 := by decide
    simp only [std, List.mem_cons, List.not_mem_nil, or_false] at hx
    rcases hx with rfl | rfl | rfl | rfl | rfl
    · simpa using two (x := N) (y := N) (hL.1 p hp) (hR.1 q hq)
    all_goals
      rw [← e]
      exact two (x := N) (y := N) (hL.2 _ (by simp) p hp) (hR.2 _ (by simp) q hq)
  · rintro a (rfl | rfl) w hw <;> obtain ⟨x, hx, p, hp, q, hq, rfl⟩ := mem _ w hw <;>
      simp only [std, List.mem_cons, List.not_mem_nil, or_false] at hx <;> rcases hx with rfl | rfl
    · simpa using two (x := N) (y := N) (hL.2 _ (by simp) p hp) (hR.1 q hq)
    · simpa using two (x := N) (y := N) (hL.1 p hp) (hR.2 _ (by simp) q hq)
    · simpa using two (x := N) (y := N) (hL.2 _ (by simp) p hp) (hR.1 q hq)
    · simpa using two (x := N) (y := N) (hL.1 p hp) (hR.2 _ (by simp) q hq)

end parity

def FamOK (S : Lab → Lab → Bool) (t : ℝ) (w : Lab → ℝ) : Prop :=
  ∃ (ι : Type) (_ : Fintype ι) (_ : DecidableEq ι) (F : Fam S ι), ∀ a, pwWeight t (F.fam a) = w a

def BlkOK (c : Cls) (S : Lab → Lab → Bool) (k : ℕ) (t : ℝ) (w : Lab → ℝ) : Prop :=
  ∃ (ι : Type) (_ : Fintype ι) (_ : DecidableEq ι) (F : BlkFam c S k ι), ∀ a, pwWeight t (F.fam a) = w a

def PrevOK (c : Cls) (k : ℕ) (t p q : ℝ) : Prop :=
  ∃ (R : Type) (_ : Fintype R) (_ : DecidableEq R) (V : Prev c k R), pwWeight t V.P = p ∧ pwWeight t V.Q = q

/-- Weights of a node from the weights of its children. -/
def tblW (T : Table) (u v : Lab → ℝ) (a : Lab) : ℝ := ((T a).map fun x => u x.1 * v x.2).sum

theorem prev_empty : PrevOK c k t 0 0 :=
  ⟨Empty, inferInstance, inferInstance,
    ⟨∅, ∅, by simp [IsPartialCode], by simp [IsPartialCode], by simp [Sep], by simp⟩, by simp [pwWeight], by simp [pwWeight]⟩

theorem join_node {u v : Lab → ℝ} (hu : FamOK full t u) (hv : FamOK full t v) : FamOK full t (tblW join u v) := by
  obtain ⟨ι, _, _, F, hF⟩ := hu
  obtain ⟨κ, _, _, E, hE⟩ := hv
  refine ⟨ι ⊕ κ, inferInstance, inferInstance, node join join_lawful F E, fun a => ?_⟩
  rw [node_weight _ _ _ _ _ (nodup_tables.1 a).2]
  simp only [hF, hE, tblW]

theorem call_node {u v : Lab → ℝ} {p q : ℝ} (i j r : Bool) (hu : BlkOK c ext0 k t u) (hv : FamOK full t v)
    (hp : PrevOK c k t p q) : FamOK full t (tblW (call i j r) (extW u p q) v) := by
  obtain ⟨ι, _, _, F, hF⟩ := hu
  obtain ⟨κ, _, _, E, hE⟩ := hv
  obtain ⟨R, _, _, V, rfl, rfl⟩ := hp
  refine ⟨(ι ⊕ R) ⊕ κ, inferInstance, inferInstance, node (call i j r) (call_lawful i j r) (F.ext V) E, fun a => ?_⟩
  rw [node_weight _ _ _ _ _ (nodup_tables.2 i j r a).1]
  simp only [ext_weight, hF, hE, tblW]

theorem plain_node {u v : Lab → ℝ} (hu : BlkOK c plain k t u) (hv : BlkOK c plain h t v) :
    BlkOK c plain (k + h) t (tblW std u v) := by
  obtain ⟨ι, _, _, F, hF⟩ := hu
  obtain ⟨κ, _, _, E, hE⟩ := hv
  have hp := out_par (c := c) (f := F.emb) (g := E.emb) ⟨F.even, F.odd⟩ ⟨E.even, E.odd⟩
  refine ⟨ι ⊕ κ, inferInstance, inferInstance,
    ⟨node std std_lawful F.toFam E.toFam, joinEmb F.emb E.emb, hp.1, hp.2⟩, fun a => ?_⟩
  refine (node_weight _ std_lawful _ _ _ (nodup_tables.1 a).1 _).trans ?_
  simp only [hF, hE, tblW]

theorem spine_node {u v : Lab → ℝ} {p q : ℝ} (i j r : Bool) (hu : BlkOK c ext0 k t u) (hv : BlkOK c plain h t v)
    (hp : PrevOK c k t p q) : BlkOK c ext0 (k + h) t (tblW (spine i j r) (extW u p q) v) := by
  obtain ⟨ι, _, _, F, hF⟩ := hu
  obtain ⟨κ, _, _, E, hE⟩ := hv
  obtain ⟨R, _, _, V, rfl, rfl⟩ := hp
  have up : ∀ (b : ZMod 2) w, (∃ v, Par c k b v ∧ w = lift F.emb v) →
      ∃ v, Par c k b v ∧ lift Function.Embedding.inl w = lift (F.emb.trans (Function.Embedding.inl (β := R))) v := by
    rintro b _ ⟨v, hv, rfl⟩
    exact ⟨v, hv, lift_lift _ _ _⟩
  have hL : ParOK c (F.emb.trans (Function.Embedding.inl (β := R))) (F.ext V).fam := by
    constructor
    · intro w hw
      obtain ⟨w, hw1, rfl⟩ := Finset.mem_image.mp hw
      exact up 0 w (F.even w hw1)
    · rintro a (rfl | rfl) w hw <;> obtain ⟨w, hw1, rfl⟩ := Finset.mem_image.mp hw
      · exact up 1 w (F.odd _ (by simp) w hw1)
      · exact up 1 w (F.odd _ (by simp) w hw1)
  have hq := out_par (c := c) hL (g := E.emb) ⟨E.even, E.odd⟩
  refine ⟨(ι ⊕ R) ⊕ κ, inferInstance, inferInstance,
    ⟨node (spine i j r) (spine_lawful i j r) (F.ext V) E.toFam, joinEmb _ E.emb, hq.1, ?_⟩, fun a => ?_⟩
  · rintro a (rfl | rfl)
    · exact hq.2 A (by simp)
    · exact hq.2 D (by simp)
  refine (node_weight _ (spine_lawful i j r) _ _ _ (nodup_tables.2 i j r a).2 _).trans ?_
  simp only [ext_weight, hF, hE, tblW]

end C7
#print axioms C7.join_node
#print axioms C7.call_node
#print axioms C7.plain_node
#print axioms C7.spine_node
