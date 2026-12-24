import C7.Rounds

/-! Concrete five-letter words from the certificate, the seed families at a leaf, and the starting lists. A group is
an integer whose five base-seven digits, least significant first, are its letters. -/

namespace C7
open C9aShannon Lab

set_option linter.unusedSectionVars false

/-- Letter `i` of an encoded group. -/
def digit (x : ℕ) (i : Fin 5) : Fin 7 := ⟨(x / 7 ^ (i : ℕ)) % 7, Nat.mod_lt _ (by norm_num)⟩

/-- Two letters are far apart in `C₇`. -/
def far (a b : Fin 7) : Bool := !decide (adjC7 a b)

/-- Two encoded groups separate. -/
def sepNat (x y : ℕ) : Bool := (List.finRange 5).any fun i => far (digit x i) (digit y i)

/-- The group as a word on five letters. -/
def grp (x : ℕ) : PartialWord (Fin 5) := fun i => some (digit x i)

/-- The group as a word on one group of five letters. -/
def leafW (x : ℕ) : PartialWord (Blk 1) := fun p => some (digit x p.2)

theorem sepNat_grp {x y : ℕ} (h : sepNat x y = true) : PWSeparated (grp x) (grp y) := by
  obtain ⟨i, _, hi⟩ := List.any_eq_true.mp h
  refine ⟨i, digit x i, digit y i, rfl, rfl, ?_⟩
  simpa [far] using hi

theorem sepNat_leaf {x y : ℕ} (h : sepNat x y = true) : PWSeparated (leafW x) (leafW y) := by
  obtain ⟨i, _, hi⟩ := List.any_eq_true.mp h
  refine ⟨(0, i), digit x i, digit y i, rfl, rfl, ?_⟩
  simpa [far] using hi

theorem sepNat_irrefl (x : ℕ) : sepNat x x = false := by
  unfold sepNat
  rw [List.any_eq_false]
  intro i _
  simp [far, adjC7_refl]

/-- The words of a list of groups, on one group. -/
def wset (l : List ℕ) : Finset (PartialWord (Blk 1)) := (l.map leafW).toFinset

/-- The same words on five letters. -/
def gset (l : List ℕ) : Finset (PartialWord (Fin 5)) := (l.map grp).toFinset

abbrev SepL (l m : List ℕ) : Prop := ∀ x ∈ l, ∀ y ∈ m, sepNat x y = true

theorem wset_code {l : List ℕ} (h : l.Pairwise fun x y => sepNat x y = true) : IsPartialCode (wset l) := by
  intro u hu v hv hne
  simp only [wset, List.mem_toFinset, List.mem_map] at hu hv
  obtain ⟨x, hx, rfl⟩ := hu
  obtain ⟨y, hy, rfl⟩ := hv
  rcases pairwise_or h hx hy (fun e => hne (by rw [e])) with h1 | h1
  · exact sepNat_leaf h1
  · exact pwSeparated_symm (sepNat_leaf h1)

theorem wset_sep {l m : List ℕ} (h : SepL l m) : Sep (wset l) (wset m) := by
  intro u hu v hv
  simp only [wset, List.mem_toFinset, List.mem_map] at hu hv
  obtain ⟨x, hx, rfl⟩ := hu
  obtain ⟨y, hy, rfl⟩ := hv
  exact sepNat_leaf (h x hx y hy)

theorem gset_sep {l m : List ℕ} (h : SepL l m) : ∀ u ∈ gset l, ∀ v ∈ gset m, PWSeparated u v := by
  intro u hu v hv
  simp only [gset, List.mem_toFinset, List.mem_map] at hu hv
  obtain ⟨x, hx, rfl⟩ := hu
  obtain ⟨y, hy, rfl⟩ := hv
  exact sepNat_grp (h x hx y hy)

theorem specCount_leafW (x : ℕ) : specCount (leafW x) = 5 := by
  simp [specCount, leafW]

theorem wset_weight {l : List ℕ} (h : l.Pairwise fun x y => sepNat x y = true) (t : ℝ) :
    pwWeight t (wset l) = l.length * (t⁻¹) ^ 5 := by
  have nd : (l.map leafW).Nodup := by
    refine List.Nodup.map_on ?_ ?_
    · intro x hx y hy e
      by_contra hne
      rcases pairwise_or h hx hy hne with h1 | h1
      · exact pwSeparated_ne (sepNat_leaf h1) e
      · exact pwSeparated_ne (sepNat_leaf h1) e.symm
    · exact h.imp fun {x y} hxy => fun e => by rw [e, sepNat_irrefl] at hxy; exact Bool.false_ne_true hxy
  unfold pwWeight wset
  rw [List.sum_toFinset _ nd, List.map_map]
  have e : ((fun u => (t⁻¹) ^ specCount u) ∘ leafW) = fun _ => (t⁻¹) ^ 5 :=
    funext fun x => by simp only [Function.comp_apply, specCount_leafW]
  rw [e]
  clear h nd e
  induction l with
  | nil => simp
  | cons x l ih => simp only [List.map_cons, List.sum_cons, ih, List.length_cons]; push_cast; ring

/-- The six seed lists of the certificate. -/
structure Seed where
  sB : List ℕ
  sN : List ℕ
  sA : List ℕ
  sD : List ℕ
  sH : List ℕ
  sV : List ℕ
  deriving Repr

/-- Orientation `b` (`true`) exchanges `A` with `D` and `H` with `V`. -/
def Seed.orient (s : Seed) (o : Bool) : Seed := if o then ⟨s.sB, s.sN, s.sD, s.sA, s.sV, s.sH⟩ else s

/-- The groups of each label at a leaf. -/
def Seed.lab (s : Seed) : Lab → List ℕ
  | .B => s.sB | .N => s.sN | .A => s.sA | .D => s.sD | .H => s.sH | .V => s.sV
  | .T => s.sN | .I => s.sA | .G => s.sD | .X => s.sN ++ s.sD | .L => s.sN | .R => s.sD | .J => s.sN ++ s.sA
  | .K => s.sD | .Y => s.sA | .Z => s.sN | .W => s.sN ++ s.sD | .P => [] | .Q => [] | .free => []

/-- The seed check: every leaf label is a code, related leaf labels separate, and the ordinary words are a code. -/
def Seed.ok (s : Seed) : Bool :=
  (s.sN ++ s.sA ++ s.sD).Pairwise (fun x y => sepNat x y = true) &&
  [false, true].all fun o =>
    allLab.all fun a => ((s.orient o).lab a).Pairwise (fun x y => sepNat x y = true) &&
      allLab.all fun b => !(full a b || plain a b) ||
        ((s.orient o).lab a).all fun x => ((s.orient o).lab b).all fun y => sepNat x y

/-- Even words on one group are `N`, odd words are `A` and `D`. -/
def Seed.cls (s : Seed) : Cls := fun b => if b = 0 then gset s.sN else gset (s.sA ++ s.sD)

/-- Leaf weights at rate `t`: each group fixes five letters. -/
noncomputable def Seed.w (s : Seed) (o : Bool) (t : ℝ) (a : Lab) : ℝ := ((s.orient o).lab a).length * (t⁻¹) ^ 5

theorem lift_refl {α : Type} (u : PartialWord α) : lift (Function.Embedding.refl α) u = u := by
  funext a; exact lift_apply (Function.Embedding.refl α) u a

theorem par_leaf {s : Seed} {x : ℕ} {b : ZMod 2} (h : grp x ∈ s.cls b) : Par s.cls 1 b (leafW x) :=
  ⟨fun _ => b, fun _ => h, by simp⟩

section seed
variable {s : Seed} (hs : s.ok = true)
include hs

theorem Seed.ok_ord : (s.sN ++ s.sA ++ s.sD).Pairwise (fun x y => sepNat x y = true) := by
  unfold Seed.ok at hs
  exact of_decide_eq_true ((Bool.and_eq_true _ _).mp hs).1

theorem Seed.ok_lab (o : Bool) (a : Lab) : ((s.orient o).lab a).Pairwise (fun x y => sepNat x y = true) := by
  unfold Seed.ok at hs
  have h := List.all_eq_true.mp ((Bool.and_eq_true _ _).mp hs).2 o (by cases o <;> simp)
  have h2 := List.all_eq_true.mp h a (mem_allLab a)
  exact of_decide_eq_true ((Bool.and_eq_true _ _).mp h2).1

theorem Seed.ok_sep (o : Bool) {a b : Lab} (hab : (full a b || plain a b) = true) :
    SepL ((s.orient o).lab a) ((s.orient o).lab b) := by
  unfold Seed.ok at hs
  have h := List.all_eq_true.mp ((Bool.and_eq_true _ _).mp hs).2 o (by cases o <;> simp)
  have h2 := List.all_eq_true.mp h a (mem_allLab a)
  have h3 := List.all_eq_true.mp ((Bool.and_eq_true _ _).mp h2).2 b (mem_allLab b)
  rw [hab, Bool.not_true, Bool.false_or] at h3
  intro x hx y hy
  exact List.all_eq_true.mp (List.all_eq_true.mp h3 x hx) y hy

/-- The leaf as a labelled system for any relation contained in `full` or `plain`. -/
def Seed.fam (o : Bool) (S : Lab → Lab → Bool) (hS : ∀ a b, S a b = true → (full a b || plain a b) = true) :
    Fam S (Blk 1) where
  fam a := wset ((s.orient o).lab a)
  code a := wset_code (Seed.ok_lab hs o a)
  sep a b h := wset_sep (Seed.ok_sep hs o (hS a b h))

theorem Seed.fam_weight (o : Bool) (S : Lab → Lab → Bool) (hS) (t : ℝ) (a : Lab) :
    pwWeight t ((Seed.fam hs o S hS).fam a) = s.w o t a := wset_weight (Seed.ok_lab hs o a) t

/-- The leaf with its ordinary labels on its one group. -/
def Seed.blk (o : Bool) (S : Lab → Lab → Bool) (hS : ∀ a b, S a b = true → (full a b || plain a b) = true) :
    BlkFam s.cls S 1 (Blk 1) where
  toFam := Seed.fam hs o S hS
  emb := Function.Embedding.refl _
  even := by
    intro w hw
    simp only [Seed.fam, wset, List.mem_toFinset, List.mem_map] at hw
    obtain ⟨x, hx, rfl⟩ := hw
    refine ⟨leafW x, par_leaf ?_, (lift_refl _).symm⟩
    have : (s.orient o).lab Lab.N = s.sN := by cases o <;> rfl
    rw [this] at hx
    show grp x ∈ (if (0 : ZMod 2) = 0 then gset s.sN else gset (s.sA ++ s.sD))
    rw [if_pos rfl]
    exact List.mem_toFinset.mpr (List.mem_map.mpr ⟨x, hx, rfl⟩)
  odd := by
    intro a ha w hw
    simp only [Seed.fam, wset, List.mem_toFinset, List.mem_map] at hw
    obtain ⟨x, hx, rfl⟩ := hw
    refine ⟨leafW x, par_leaf ?_, (lift_refl _).symm⟩
    have h1 : (1 : ZMod 2) ≠ 0 := by decide
    show grp x ∈ (if (1 : ZMod 2) = 0 then gset s.sN else gset (s.sA ++ s.sD))
    rw [if_neg h1]
    refine List.mem_toFinset.mpr (List.mem_map.mpr ⟨x, ?_, rfl⟩)
    rcases ha with rfl | rfl <;> cases o <;> simp_all [Seed.orient, Seed.lab]

theorem Seed.famOK (o : Bool) (t : ℝ) : FamOK full t (s.w o t) :=
  ⟨Blk 1, inferInstance, inferInstance, Seed.fam hs o full (fun a b h => by simp [h]),
    Seed.fam_weight hs o _ _ t⟩

theorem Seed.blkOK (o : Bool) (t : ℝ) (S : Lab → Lab → Bool)
    (hS : ∀ a b, S a b = true → (full a b || plain a b) = true) : BlkOK s.cls S 1 t (s.w o t) :=
  ⟨Blk 1, inferInstance, inferInstance, Seed.blk hs o S hS, Seed.fam_weight hs o S hS t⟩

end seed

/-! Ordinary words of different parity separate. -/

theorem cls_sep {s : Seed} (hs : s.ok = true) : ∀ u ∈ s.cls 0, ∀ v ∈ s.cls 1, PWSeparated u v := by
  have h1 : (1 : ZMod 2) ≠ 0 := by decide
  simp only [Seed.cls, if_pos rfl, if_neg h1]
  apply gset_sep
  intro x hx y hy
  have h := Seed.ok_ord hs
  rw [List.append_assoc, List.pairwise_append] at h
  exact h.2.2 x hx y hy

theorem par_sep {s : Seed} (hs : s.ok = true) {k : ℕ} {u v : PartialWord (Blk k)} (hu : Par s.cls k 0 u)
    (hv : Par s.cls k 1 v) : PWSeparated u v := by
  obtain ⟨a, ha, hsa⟩ := hu
  obtain ⟨b, hb, hsb⟩ := hv
  have : ∃ j, a j ≠ b j := by
    by_contra hne
    have : a = b := funext fun j => Classical.byContradiction fun h => hne ⟨j, h⟩
    rw [this, hsb] at hsa
    exact absurd hsa (by decide)
  obtain ⟨j, hj⟩ := this
  have key : ∀ x : ZMod 2, x = 0 ∨ x = 1 := by decide
  have sep : PWSeparated (fun i => u (j, i)) (fun i => v (j, i)) := by
    rcases key (a j) with h0 | h0 <;> rcases key (b j) with h1 | h1
    · exact absurd (h0.trans h1.symm) hj
    · have hu' := ha j; have hv' := hb j
      rw [h0] at hu'; rw [h1] at hv'
      exact cls_sep hs _ hu' _ hv'
    · have hu' := ha j; have hv' := hb j
      rw [h0] at hu'; rw [h1] at hv'
      exact pwSeparated_symm (cls_sep hs _ hv' _ hu')
    · exact absurd (h0.trans h1.symm) hj
  obtain ⟨i, x, y, h1, h2, h3⟩ := sep
  exact ⟨(j, i), x, y, h1, h2, h3⟩

/-! The starting lists: the even and odd ordinary words, from the `std` comb of leaves. -/

theorem sep_of_lift {α β : Type} (f : α ↪ β) {u v : PartialWord α} (h : PWSeparated (lift f u) (lift f v)) :
    PWSeparated u v := by
  obtain ⟨b, x, y, h1, h2, h3⟩ := h
  by_cases hb : ∃ a, f a = b
  · obtain ⟨a, rfl⟩ := hb
    rw [lift_apply] at h1 h2
    exact ⟨a, x, y, h1, h2, h3⟩
  · rw [lift_none f u hb] at h1; cases h1

variable {c : Cls} {k : ℕ} {ι : Type} [Fintype ι] [DecidableEq ι]

/-- Keep the named groups of a word and free a new private part. -/
noncomputable def pull (F : BlkFam c plain k ι) (w : PartialWord ι) : PartialWord (Blk k ⊕ ι) :=
  Sum.elim (w ∘ F.emb) fun _ => none

theorem pull_lift (F : BlkFam c plain k ι) (v : PartialWord (Blk k)) :
    pull F (lift F.emb v) = lift Function.Embedding.inl v := by
  funext x
  rcases x with b | i
  · exact (lift_apply F.emb v b).trans (lift_apply Function.Embedding.inl v b).symm
  · refine (lift_none _ v ?_).symm
    rintro ⟨a, h⟩; cases h

/-- Words of a labelled ordinary system in their named-group form. -/
def Ordy (F : BlkFam c plain k ι) (X : Finset (PartialWord ι)) : Prop := ∀ w ∈ X, ∃ v, w = lift F.emb v

theorem pull_sep (F : BlkFam c plain k ι) {X Y : Finset (PartialWord ι)} (hX : Ordy F X) (hY : Ordy F Y)
    (h : Sep X Y) : Sep (X.image (pull F)) (Y.image (pull F)) := by
  intro u hu v hv
  obtain ⟨w, hw, rfl⟩ := Finset.mem_image.mp hu
  obtain ⟨w', hw', rfl⟩ := Finset.mem_image.mp hv
  have h1 := h w hw w' hw'
  obtain ⟨a, rfl⟩ := hX w hw
  obtain ⟨b, rfl⟩ := hY w' hw'
  rw [pull_lift, pull_lift]
  exact lift_sep _ (sep_of_lift _ h1)

theorem pull_code (F : BlkFam c plain k ι) {X : Finset (PartialWord ι)} (hX : Ordy F X) (h : IsPartialCode X) :
    IsPartialCode (X.image (pull F)) := by
  intro u hu v hv hne
  obtain ⟨w, hw, rfl⟩ := Finset.mem_image.mp hu
  obtain ⟨w', hw', rfl⟩ := Finset.mem_image.mp hv
  have h1 := h w hw w' hw' (fun e => hne (by rw [e]))
  obtain ⟨a, rfl⟩ := hX w hw
  obtain ⟨b, rfl⟩ := hX w' hw'
  rw [pull_lift, pull_lift]
  exact lift_sep _ (sep_of_lift _ h1)

theorem pull_weight (F : BlkFam c plain k ι) {X : Finset (PartialWord ι)} (hX : Ordy F X) (t : ℝ) :
    pwWeight t (X.image (pull F)) = pwWeight t X := by
  unfold pwWeight
  rw [Finset.sum_image]
  · refine Finset.sum_congr rfl fun w hw => ?_
    obtain ⟨a, rfl⟩ := hX w hw
    rw [pull_lift, specCount_lift, specCount_lift]
  · intro w hw w' hw' e
    obtain ⟨a, rfl⟩ := hX w hw
    obtain ⟨b, rfl⟩ := hX w' hw'
    rw [pull_lift, pull_lift] at e
    rw [lift_injective _ e]

theorem ordy_N (F : BlkFam c plain k ι) : Ordy F (F.fam N) := fun w hw => by
  obtain ⟨v, _, rfl⟩ := F.even w hw; exact ⟨v, rfl⟩

theorem ordy_AD (F : BlkFam c plain k ι) : Ordy F (F.fam A ∪ F.fam D) := fun w hw => by
  rcases Finset.mem_union.mp hw with hw | hw
  · obtain ⟨v, _, rfl⟩ := F.odd A (Or.inl rfl) w hw; exact ⟨v, rfl⟩
  · obtain ⟨v, _, rfl⟩ := F.odd D (Or.inr rfl) w hw; exact ⟨v, rfl⟩

theorem union_code {X Y : Finset (PartialWord ι)} (hX : IsPartialCode X) (hY : IsPartialCode Y) (h : Sep X Y) :
    IsPartialCode (X ∪ Y) := (isPartialCode_union hX hY h).2.1

theorem union_weight {X Y : Finset (PartialWord ι)} (hX : IsPartialCode X) (hY : IsPartialCode Y) (h : Sep X Y)
    (t : ℝ) : pwWeight t (X ∪ Y) = pwWeight t X + pwWeight t Y := (isPartialCode_union hX hY h).2.2 t

/-- An ordinary system gives the even and odd lists. -/
noncomputable def BlkFam.prev {s : Seed} (hs : s.ok = true) (F : BlkFam s.cls plain k ι) : Prev s.cls k ι where
  P := (F.fam N).image (pull F)
  Q := (F.fam A ∪ F.fam D).image (pull F)
  codeP := pull_code F (ordy_N F) (F.code N)
  codeQ := pull_code F (ordy_AD F) (union_code (F.code A) (F.code D) (F.sep A D (by decide)))
  sepPQ := by
    refine pull_sep F (ordy_N F) (ordy_AD F) ?_
    intro u hu v hv
    rcases Finset.mem_union.mp hv with hv | hv
    · exact F.sep N A (by decide) u hu v hv
    · exact F.sep N D (by decide) u hu v hv
  sepQ := by
    intro q hq v hv
    obtain ⟨w, hw, rfl⟩ := Finset.mem_image.mp hq
    have : ∃ v', Par s.cls k 1 v' ∧ w = lift F.emb v' := by
      rcases Finset.mem_union.mp hw with hw | hw
      · exact F.odd A (Or.inl rfl) w hw
      · exact F.odd D (Or.inr rfl) w hw
    obtain ⟨v', hv', rfl⟩ := this
    rw [pull_lift]
    exact lift_sep _ (pwSeparated_symm (par_sep hs hv hv'))

theorem BlkFam.prev_weight {s : Seed} (hs : s.ok = true) (F : BlkFam s.cls plain k ι) (t : ℝ) :
    pwWeight t (F.prev hs).P = pwWeight t (F.fam N) ∧
      pwWeight t (F.prev hs).Q = pwWeight t (F.fam A) + pwWeight t (F.fam D) := by
  refine ⟨pull_weight F (ordy_N F) t, ?_⟩
  refine (pull_weight F (ordy_AD F) t).trans ?_
  exact union_weight (F.code A) (F.code D) (F.sep A D (by decide)) t

theorem prev_of_blk {s : Seed} (hs : s.ok = true) {t : ℝ} {w : Lab → ℝ} (h : BlkOK s.cls plain k t w) :
    PrevOK s.cls k t (w N) (w A + w D) := by
  obtain ⟨ι, _, _, F, hF⟩ := h
  obtain ⟨h1, h2⟩ := F.prev_weight hs t
  exact ⟨ι, inferInstance, inferInstance, F.prev hs, by rw [h1, hF], by rw [h2, hF, hF]⟩

/-- Weights of the ordinary comb on `k + 1` groups. -/
noncomputable def combW (s : Seed) (t : ℝ) : ℕ → Lab → ℝ
  | 0 => s.w false t
  | k + 1 => tblW std (combW s t k) (s.w false t)

theorem comb_ok {s : Seed} (hs : s.ok = true) (t : ℝ) : ∀ k, BlkOK s.cls plain (k + 1) t (combW s t k)
  | 0 => Seed.blkOK hs false t plain (fun a b h => by simp [h])
  | k + 1 => plain_node (comb_ok hs t k) (Seed.blkOK hs false t plain (fun a b h => by simp [h]))

/-- The starting lists `P₀`, `Q₀` on `k` groups. -/
noncomputable def p0 (s : Seed) (t : ℝ) : ℕ → ℝ × ℝ
  | 0 => (0, 0)
  | k + 1 => (combW s t k N, combW s t k A + combW s t k D)

theorem p0_ok {s : Seed} (hs : s.ok = true) (t : ℝ) : ∀ k, PrevOK s.cls k t (p0 s t k).1 (p0 s t k).2
  | 0 => prev_empty
  | k + 1 => prev_of_blk hs (comb_ok hs t k)

end C7
#print axioms C7.p0_ok
#print axioms C7.Seed.famOK
