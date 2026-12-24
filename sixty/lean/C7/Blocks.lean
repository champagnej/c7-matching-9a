import C7.Lift

/-! Ordinary words on `k` groups of five letters, their parity, and tree nodes with calls. The predicates `BlkOK`
and `PrevOK` say that a system with the given weights exists, so index types never appear in later statements. -/

namespace C7
open C9aShannon Lab

abbrev Blk (k : ℕ) := Fin k × Fin 5
/-- Even (`0`) and odd (`1`) ordinary words on one group. -/
abbrev Cls := ZMod 2 → Finset (PartialWord (Fin 5))

/-- `w` is an ordinary word on `k` groups with parity `b`. -/
def Par (c : Cls) (k : ℕ) (b : ZMod 2) (w : PartialWord (Blk k)) : Prop :=
  ∃ s : Fin k → ZMod 2, (∀ j, (fun i => w (j, i)) ∈ c (s j)) ∧ ∑ j, s j = b

def blkEquiv (k h : ℕ) : Blk k ⊕ Blk h ≃ Blk (k + h) :=
  (Equiv.sumProdDistrib _ _ _).symm.trans (finSumFinEquiv.prodCongr (Equiv.refl _))

set_option linter.unusedSectionVars false
variable {c : Cls} {k h : ℕ}

theorem par_join {a b : ZMod 2} {u : PartialWord (Blk k)} {v : PartialWord (Blk h)} (hu : Par c k a u)
    (hv : Par c h b v) : Par c (k + h) (a + b) (lift (blkEquiv k h).toEmbedding (prodPW u v)) := by
  obtain ⟨s, hs, rfl⟩ := hu
  obtain ⟨r, hr, rfl⟩ := hv
  refine ⟨Fin.append s r, ?_, by rw [Fin.sum_univ_add]; simp⟩
  intro j
  refine Fin.addCases (fun j => ?_) (fun j => ?_) j
  · have : (fun i => lift (blkEquiv k h).toEmbedding (prodPW u v) (Fin.castAdd h j, i)) = fun i => u (j, i) := by
      funext i
      exact lift_apply (blkEquiv k h).toEmbedding (prodPW u v) (Sum.inl (j, i))
    rw [this, Fin.append_left]; exact hs j
  · have : (fun i => lift (blkEquiv k h).toEmbedding (prodPW u v) (Fin.natAdd k j, i)) = fun i => v (j, i) := by
      funext i
      exact lift_apply (blkEquiv k h).toEmbedding (prodPW u v) (Sum.inr (j, i))
    rw [this, Fin.append_right]; exact hr j

/-- A labelled system whose ordinary labels `N`, `A`, `D` live on `k` named groups, with the right parity. -/
structure BlkFam (c : Cls) (S : Lab → Lab → Bool) (k : ℕ) (ι : Type) [Fintype ι] extends Fam S ι where
  emb : Blk k ↪ ι
  even : ∀ w ∈ fam N, ∃ v, Par c k 0 v ∧ w = lift emb v
  odd : ∀ a, a = A ∨ a = D → ∀ w ∈ fam a, ∃ v, Par c k 1 v ∧ w = lift emb v

/-- The two lists supplied by the previous round on `k` public groups and a private space `R`. -/
structure Prev (c : Cls) (k : ℕ) (R : Type) [Fintype R] where
  P : Finset (PartialWord (Blk k ⊕ R))
  Q : Finset (PartialWord (Blk k ⊕ R))
  codeP : IsPartialCode P
  codeQ : IsPartialCode Q
  sepPQ : Sep P Q
  sepQ : ∀ q ∈ Q, ∀ v, Par c k 0 v → PWSeparated q (lift Function.Embedding.inl v)

variable {ι κ R : Type} [Fintype ι] [Fintype κ] [Fintype R] [DecidableEq ι] [DecidableEq κ] [DecidableEq R]

abbrev ext0 : Lab → Lab → Bool := orRel full plain

/-- Extend a system by the previous round's lists, placed on its named groups. -/
noncomputable def BlkFam.extFam (F : BlkFam c ext0 k ι) (V : Prev c k R) : Lab → Finset (PartialWord (ι ⊕ R))
  | P => liftW (F.emb.sumMap (Function.Embedding.refl R)) V.P
  | Q => liftW (F.emb.sumMap (Function.Embedding.refl R)) V.Q
  | free => {fun _ => none}
  | a => liftW Function.Embedding.inl (F.fam a)

theorem sep_symm {X Y : Finset (PartialWord ι)} (h : Sep X Y) : Sep Y X :=
  fun u hu v hv => pwSeparated_symm (h v hv u hu)

theorem ext_QN (F : BlkFam c ext0 k ι) (V : Prev c k R) : Sep (F.extFam V Q) (F.extFam V N) := by
  intro u hu v hv
  obtain ⟨q, hq, rfl⟩ := Finset.mem_image.mp hu
  obtain ⟨w, hw, rfl⟩ := Finset.mem_image.mp hv
  obtain ⟨v, hv1, rfl⟩ := F.even w hw
  have := lift_sep (F.emb.sumMap (Function.Embedding.refl R)) (V.sepQ q hq v hv1)
  rw [lift_lift] at this ⊢
  exact this

theorem ext_code (F : BlkFam c ext0 k ι) (V : Prev c k R) (a : Lab) : IsPartialCode (F.extFam V a) := by
  cases a
  case P => exact liftW_code _ V.codeP
  case Q => exact liftW_code _ V.codeQ
  case free =>
    intro u hu v hv hne
    exact absurd ((Finset.mem_singleton.mp hu).trans (Finset.mem_singleton.mp hv).symm) hne
  all_goals exact liftW_code _ (F.code _)

theorem ext_sep (F : BlkFam c ext0 k ι) (V : Prev c k R) (a b : Lab) (h : callRel a b = true) :
    Sep (F.extFam V a) (F.extFam V b) := by
  have key : ext0 a b = true ∨ (a = P ∧ b = Q) ∨ (a = Q ∧ b = P) ∨ (a = Q ∧ b = N) ∨ (a = N ∧ b = Q) := by
    revert h; cases a <;> cases b <;> decide
  rcases key with h | ⟨rfl, rfl⟩ | ⟨rfl, rfl⟩ | ⟨rfl, rfl⟩ | ⟨rfl, rfl⟩
  · have hn : (a ≠ P ∧ a ≠ Q ∧ a ≠ free) ∧ (b ≠ P ∧ b ≠ Q ∧ b ≠ free) := by
      revert h; cases a <;> cases b <;> decide
    have e : ∀ x, x ≠ P ∧ x ≠ Q ∧ x ≠ free → F.extFam V x = liftW Function.Embedding.inl (F.fam x) := by
      rintro x ⟨h1, h2, h3⟩; cases x <;> first | rfl | contradiction
    rw [e a hn.1, e b hn.2]
    exact liftW_sep _ (F.sep a b h)
  · exact liftW_sep _ V.sepPQ
  · exact liftW_sep _ (sep_symm V.sepPQ)
  · exact ext_QN F V
  · exact sep_symm (ext_QN F V)

noncomputable def BlkFam.ext (F : BlkFam c ext0 k ι) (V : Prev c k R) : Fam callRel (ι ⊕ R) :=
  ⟨F.extFam V, ext_code F V, ext_sep F V⟩

/-- Weights of the extended system. -/
def extW (w : Lab → ℝ) (p q : ℝ) : Lab → ℝ
  | P => p | Q => q | free => 1 | a => w a

theorem ext_weight (F : BlkFam c ext0 k ι) (V : Prev c k R) (t : ℝ) (a : Lab) :
    pwWeight t ((F.ext V).fam a) = extW (fun a => pwWeight t (F.fam a)) (pwWeight t V.P) (pwWeight t V.Q) a := by
  cases a
  case free => simp [BlkFam.ext, BlkFam.extFam, extW, pwWeight, specCount]
  all_goals exact liftW_weight _ _ _

end C7
#print axioms C7.ext_weight
#print axioms C7.par_join
