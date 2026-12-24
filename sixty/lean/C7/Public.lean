import C7.Words

/-! Public nodes from the certificate. A leaf is a list of encoded groups. An internal node is a list of ordered
products of earlier nodes; a negative index `-m` stands for `m` free groups. Every word carries a class
`(e, o)`: `e = false` promises it separates from every even ordinary word, `o = false` from every odd one.
`pubSep` lists pairs of nodes claimed to separate; each claim is checked one level down. -/

namespace C7
open C9aShannon Lab

set_option linter.unusedSectionVars false

section lunion
variable {ι : Type} [Fintype ι] [DecidableEq ι] {β : Type}

/-- Union over a list. -/
def lunion (l : List β) (f : β → Finset (PartialWord ι)) : Finset (PartialWord ι) :=
  l.foldr (fun b acc => f b ∪ acc) ∅

theorem mem_lunion {l : List β} {f : β → Finset (PartialWord ι)} {w : PartialWord ι} :
    w ∈ lunion l f ↔ ∃ b ∈ l, w ∈ f b := by
  induction l with
  | nil => simp [lunion]
  | cons b l ih =>
    simp only [lunion, List.foldr_cons, Finset.mem_union, List.mem_cons] at *
    rw [ih]
    constructor
    · rintro (h | ⟨a, ha, h⟩)
      · exact ⟨b, Or.inl rfl, h⟩
      · exact ⟨a, Or.inr ha, h⟩
    · rintro ⟨a, rfl | ha, h⟩
      · exact Or.inl h
      · exact Or.inr ⟨a, ha, h⟩

theorem sep_lunion_left {l : List β} {f : β → Finset (PartialWord ι)} {Y : Finset (PartialWord ι)}
    (h : ∀ b ∈ l, Sep (f b) Y) : Sep (lunion l f) Y := by
  intro u hu v hv
  obtain ⟨b, hb, hu⟩ := mem_lunion.mp hu
  exact h b hb u hu v hv

theorem sep_lunion_right {l : List β} {f : β → Finset (PartialWord ι)} {X : Finset (PartialWord ι)}
    (h : ∀ b ∈ l, Sep X (f b)) : Sep X (lunion l f) := by
  intro u hu v hv
  obtain ⟨b, hb, hv⟩ := mem_lunion.mp hv
  exact h b hb u hu v hv

theorem lunion_code {l : List β} {f : β → Finset (PartialWord ι)} (hc : ∀ b ∈ l, IsPartialCode (f b))
    (hp : l.Pairwise fun a b => Sep (f a) (f b)) (t : ℝ) :
    IsPartialCode (lunion l f) ∧ pwWeight t (lunion l f) = (l.map fun b => pwWeight t (f b)).sum := by
  induction l with
  | nil => simp [lunion, IsPartialCode, pwWeight]
  | cons b l ih =>
    obtain ⟨h1, h2⟩ := List.pairwise_cons.mp hp
    obtain ⟨c1, c2⟩ := ih (fun a ha => hc a (List.mem_cons_of_mem _ ha)) h2
    have hs : Sep (f b) (lunion l f) := sep_lunion_right fun a ha => h1 a ha
    have hb := hc b (List.mem_cons_self ..)
    refine ⟨union_code hb c1 hs, ?_⟩
    show pwWeight t (f b ∪ lunion l f) = _
    rw [union_weight hb c1 hs, c2, List.map_cons, List.sum_cons]

end lunion

/-! Classes and their product rule. -/

abbrev Cl := Bool × Bool

/-- The class of a product: it touches an even word if both parts touch words of equal parity. -/
def comb (c d : Cl) : Cl := ((c.1 && d.1) || (c.2 && d.2), (c.1 && d.2) || (c.2 && d.1))

def allCl : List Cl := [(false, false), (false, true), (true, false), (true, true)]

theorem mem_allCl (c : Cl) : c ∈ allCl := by
  rcases c with ⟨_ | _, _ | _⟩ <;> decide

def pairsFor (c : Cl) : List (Cl × Cl) := (allCl.product allCl).filter fun p => comb p.1 p.2 == c

theorem mem_pairsFor {c : Cl} {p : Cl × Cl} : p ∈ pairsFor c ↔ comb p.1 p.2 = c := by
  rcases p with ⟨a, b⟩
  simp [pairsFor, List.mem_product, mem_allCl]

theorem pairsFor_nodup (c : Cl) : (pairsFor c).Nodup := by
  rcases c with ⟨_ | _, _ | _⟩ <;> decide

/-! The data. -/

inductive PNode
  | leaf (ws : List ℕ)
  | prod (ts : List (ℤ × ℤ))
  deriving Repr

/-- Number of groups of a node, read from its first product. Later children count zero. -/
def psize (pub : List PNode) (n : ℕ) : ℕ :=
  match pub[n]? with
  | some (.leaf _) => 1
  | some (.prod ((a, b) :: _)) =>
      (if a < 0 then (-a).toNat else if h : a.toNat < n then psize pub a.toNat else 0) +
      (if b < 0 then (-b).toNat else if h : b.toNat < n then psize pub b.toNat else 0)
  | _ => 0
termination_by n
decreasing_by all_goals omega

/-- Size of a child index. -/
def zsize (pub : List PNode) (z : ℤ) : ℕ := if z < 0 then (-z).toNat else psize pub z.toNat

/-- Left and right sizes of a node's first product. -/
def splitL (pub : List PNode) : List (ℤ × ℤ) → ℕ
  | (a, _) :: _ => zsize pub a
  | [] => 0

def splitR (pub : List PNode) : List (ℤ × ℤ) → ℕ
  | (_, b) :: _ => zsize pub b
  | [] => 0

/-- Class of a leaf group: does it touch an even, an odd ordinary group. -/
def leafCl (s : Seed) (x : ℕ) : Cl := (s.sN.any fun y => !sepNat x y, (s.sA ++ s.sD).any fun y => !sepNat x y)

/-- A group as a word on `k` groups (used at `k = 1`). -/
def leafK (k : ℕ) (x : ℕ) : PartialWord (Blk k) := fun p => some (digit x p.2)

/-- `m` free groups. -/
def freeW (m k : ℕ) (c : Cl) : Finset (PartialWord (Blk k)) :=
  if k = m ∧ c = (true, true) then {fun _ => none} else ∅

/-- Placement of a product of `L` and `R` groups on `k = L + R` groups. -/
def jemb {L R k : ℕ} (h : L + R = k) : Blk L ⊕ Blk R ↪ Blk k :=
  ((blkEquiv L R).trans ((finCongr h).prodCongr (Equiv.refl _))).toEmbedding

/-- The words of a product node with split `L`, `R`, given the words of the children. -/
abbrev CF (m : ℕ) := Cl → Finset (PartialWord (Blk m))
abbrev ZF := ℤ → (m : ℕ) → CF m

/-- One product of two classes of two children. -/
noncomputable def piece (F : ZF) {L R k : ℕ} (h : L + R = k) (x : ℤ × ℤ) (p : Cl × Cl) :
    Finset (PartialWord (Blk k)) := liftW (jemb h) (boxW (F x.1 L p.1) (F x.2 R p.2))

/-- All products of one term that land in class `c`. -/
noncomputable def term (F : ZF) {L R k : ℕ} (h : L + R = k) (c : Cl) (x : ℤ × ℤ) : Finset (PartialWord (Blk k)) :=
  lunion (pairsFor c) (piece F h x)

/-- The words of a product node with split `L`, `R`, given the words of the children. -/
noncomputable def pnode (F : ZF) (ts : List (ℤ × ℤ)) (L R k : ℕ) (c : Cl) : Finset (PartialWord (Blk k)) :=
  if h : L + R = k then lunion ts (term F h c) else ∅

/-- The words of each public node on `k` groups, by class. -/
noncomputable def pw (s : Seed) (pub : List PNode) (n : ℕ) (k : ℕ) (c : Cl) : Finset (PartialWord (Blk k)) :=
  match pub[n]? with
  | some (.leaf ws) => if k = 1 then ((ws.filter fun x => leafCl s x == c).map (leafK k)).toFinset else ∅
  | some (.prod ts) =>
      pnode (fun z m d => if z < 0 then freeW (-z).toNat m d else
        if h : z.toNat < n then pw s pub z.toNat m d else ∅) ts (splitL pub ts) (splitR pub ts) k c
  | none => ∅
termination_by n
decreasing_by omega

/-- Class weights of each public node, the recurrence of `iter_check.py`'s mass profile. -/
noncomputable def pcw (s : Seed) (pub : List PNode) (t : ℝ) (n : ℕ) (c : Cl) : ℝ :=
  match pub[n]? with
  | some (.leaf ws) => ((ws.filter fun x => leafCl s x == c).length : ℝ) * (t⁻¹) ^ 5
  | some (.prod ts) =>
      (ts.map fun x => ((pairsFor c).map fun p =>
        (if x.1 < 0 then (if p.1 = (true, true) then 1 else 0) else
          if h : x.1.toNat < n then pcw s pub t x.1.toNat p.1 else 0) *
        (if x.2 < 0 then (if p.2 = (true, true) then 1 else 0) else
          if h : x.2.toNat < n then pcw s pub t x.2.toNat p.2 else 0)).sum).sum
  | none => 0
termination_by n
decreasing_by all_goals omega


/-! Properties of class systems. -/

/-- All classes together form a code, and different classes are disjoint. -/
def CodeAll {m : ℕ} (X : CF m) : Prop :=
  ∀ c c', ∀ u ∈ X c, ∀ v ∈ X c', (c ≠ c' ∨ u ≠ v) → PWSeparated u v

def SepAll {m : ℕ} (X Y : CF m) : Prop := ∀ c c', Sep (X c) (Y c')

/-- The class promises: `e = false` avoids even ordinary words, `o = false` odd ones. -/
def Miss (cls : Cls) {m : ℕ} (X : CF m) : Prop := ∀ c, ∀ w ∈ X c,
  (c.1 = false → ∀ v, Par cls m 0 v → PWSeparated w v) ∧ (c.2 = false → ∀ v, Par cls m 1 v → PWSeparated w v)

theorem CodeAll.code {m : ℕ} {X : CF m} (h : CodeAll X) (c : Cl) : IsPartialCode (X c) :=
  fun u hu v hv hne => h c c u hu v hv (Or.inr hne)

theorem CodeAll.sep {m : ℕ} {X : CF m} (h : CodeAll X) {c c' : Cl} (hc : c ≠ c') : Sep (X c) (X c') :=
  fun u hu v hv => h c c' u hu v hv (Or.inl hc)

section boxes
variable {α β : Type} [Fintype α] [Fintype β] [DecidableEq α] [DecidableEq β]

theorem boxW_code' {X : Finset (PartialWord α)} {Y : Finset (PartialWord β)} (hX : IsPartialCode X)
    (hY : IsPartialCode Y) : IsPartialCode (boxW X Y) := by
  unfold boxW; convert (isPartialCode_prod hX hY).1

theorem boxW_weight' {X : Finset (PartialWord α)} {Y : Finset (PartialWord β)} (hX : IsPartialCode X)
    (hY : IsPartialCode Y) (t : ℝ) : pwWeight t (boxW X Y) = pwWeight t X * pwWeight t Y := by
  unfold boxW; convert (isPartialCode_prod hX hY).2 t

theorem prod_sep_l {u u' : PartialWord α} (v v' : PartialWord β) (h : PWSeparated u u') :
    PWSeparated (prodPW u v) (prodPW u' v') := by
  obtain ⟨i, a, b, h1, h2, h3⟩ := h; exact ⟨Sum.inl i, a, b, h1, h2, h3⟩

theorem prod_sep_r (u u' : PartialWord α) {v v' : PartialWord β} (h : PWSeparated v v') :
    PWSeparated (prodPW u v) (prodPW u' v') := by
  obtain ⟨i, a, b, h1, h2, h3⟩ := h; exact ⟨Sum.inr i, a, b, h1, h2, h3⟩

end boxes

theorem sep_union_l {k : ℕ} {X Y Z : Finset (PartialWord (Blk k))} (h1 : Sep X Z) (h2 : Sep Y Z) :
    Sep (X ∪ Y) Z := fun u hu v hv => (Finset.mem_union.mp hu).elim (h1 u · v hv) (h2 u · v hv)

theorem sep_union_r {k : ℕ} {X Y Z : Finset (PartialWord (Blk k))} (h1 : Sep X Y) (h2 : Sep X Z) :
    Sep X (Y ∪ Z) := fun u hu v hv => (Finset.mem_union.mp hv).elim (h1 u hu v ·) (h2 u hu v ·)

/-! Product nodes. -/

theorem term_sep {F G : ZF} {L R k : ℕ} {h h' : L + R = k} {x y : ℤ × ℤ} {c c' : Cl}
    (H : SepAll (F x.1 L) (G y.1 L) ∨ SepAll (F x.2 R) (G y.2 R)) : Sep (term F h c x) (term G h' c' y) := by
  apply sep_lunion_left; intro p _
  apply sep_lunion_right; intro q _
  apply liftW_sep
  rcases H with H | H
  · exact sep_box_left _ _ (H _ _)
  · exact sep_box_right _ _ (H _ _)

theorem pnode_sep {F G : ZF} {ts us : List (ℤ × ℤ)} {L R k : ℕ}
    (H : ∀ x ∈ ts, ∀ y ∈ us, SepAll (F x.1 L) (G y.1 L) ∨ SepAll (F x.2 R) (G y.2 R)) (c c' : Cl) :
    Sep (pnode F ts L R k c) (pnode G us L R k c') := by
  unfold pnode
  by_cases hk : L + R = k
  · rw [dif_pos hk, dif_pos hk]
    apply sep_lunion_left; intro x hx
    apply sep_lunion_right; intro y hy
    exact term_sep (H x hx y hy)
  · rw [dif_neg hk]; intro u hu; simp at hu

theorem term_code {F : ZF} {L R k : ℕ} (h : L + R = k) (c : Cl) (x : ℤ × ℤ)
    (h1 : CodeAll (F x.1 L)) (h2 : CodeAll (F x.2 R)) (t : ℝ) :
    IsPartialCode (term F h c x) ∧
      pwWeight t (term F h c x) = ((pairsFor c).map fun p => pwWeight t (F x.1 L p.1) * pwWeight t (F x.2 R p.2)).sum := by
  have hp : (pairsFor c).Pairwise fun p q => Sep (piece F h x p) (piece F h x q) := by
    refine (pairsFor_nodup c).imp fun {p q} hpq => ?_
    apply liftW_sep
    by_cases e : p.1 = q.1
    · exact sep_box_right _ _ (h2.sep fun e2 => hpq (Prod.ext e e2))
    · exact sep_box_left _ _ (h1.sep e)
  obtain ⟨c1, c2⟩ := lunion_code (fun p _ => liftW_code _ (boxW_code' (h1.code _) (h2.code _))) hp t
  refine ⟨c1, c2.trans ?_⟩
  congr 1
  apply List.map_congr_left
  intro p _
  show pwWeight t (liftW _ _) = _
  rw [liftW_weight, boxW_weight' (h1.code _) (h2.code _)]

theorem pnode_code {F : ZF} {ts : List (ℤ × ℤ)} {L R k : ℕ}
    (hc : ∀ x ∈ ts, CodeAll (F x.1 L) ∧ CodeAll (F x.2 R))
    (hp : ts.Pairwise fun x y => SepAll (F x.1 L) (F y.1 L) ∨ SepAll (F x.2 R) (F y.2 R)) :
    CodeAll (pnode F ts L R k) := by
  intro c c' u hu v hv hne
  unfold pnode at hu hv
  by_cases hk : L + R = k
  · rw [dif_pos hk] at hu hv
    obtain ⟨x, hx, hu⟩ := mem_lunion.mp hu
    obtain ⟨y, hy, hv⟩ := mem_lunion.mp hv
    by_cases hxy : x = y
    · subst hxy
      obtain ⟨p, hp', hu⟩ := mem_lunion.mp hu
      obtain ⟨q, hq', hv⟩ := mem_lunion.mp hv
      obtain ⟨h1, h2⟩ := hc x hx
      by_cases hpq : p = q
      · subst hpq
        have hne' : u ≠ v := by
          rcases hne with h | h
          · exact absurd ((mem_pairsFor.mp hp').symm.trans (mem_pairsFor.mp hq')) h
          · exact h
        exact liftW_code _ (boxW_code' (h1.code _) (h2.code _)) u hu v hv hne'
      · have : Sep (piece F hk x p) (piece F hk x q) := by
          apply liftW_sep
          by_cases e : p.1 = q.1
          · exact sep_box_right _ _ (h2.sep fun e2 => hpq (Prod.ext e e2))
          · exact sep_box_left _ _ (h1.sep e)
        exact this u hu v hv
    · rcases pairwise_or hp hx hy hxy with h | h
      · exact term_sep h u hu v hv
      · exact pwSeparated_symm (term_sep h v hv u hu)
  · rw [dif_neg hk] at hu; simp at hu

theorem pnode_weight {F : ZF} {ts : List (ℤ × ℤ)} {L R : ℕ} (wf : ℤ → Cl → ℝ) (t : ℝ)
    (hc : ∀ x ∈ ts, CodeAll (F x.1 L) ∧ CodeAll (F x.2 R))
    (hp : ts.Pairwise fun x y => SepAll (F x.1 L) (F y.1 L) ∨ SepAll (F x.2 R) (F y.2 R))
    (hw : ∀ x ∈ ts, ∀ d, pwWeight t (F x.1 L d) = wf x.1 d ∧ pwWeight t (F x.2 R d) = wf x.2 d) (c : Cl) :
    pwWeight t (pnode F ts L R (L + R) c) =
      (ts.map fun x => ((pairsFor c).map fun p => wf x.1 p.1 * wf x.2 p.2).sum).sum := by
  unfold pnode
  rw [dif_pos rfl]
  have hp' : ts.Pairwise fun x y => Sep (term F (rfl : L + R = L + R) c x) (term F rfl c y) :=
    hp.imp fun h => term_sep h
  obtain ⟨_, c2⟩ := lunion_code (fun x hx => (term_code rfl c x (hc x hx).1 (hc x hx).2 t).1) hp' t
  rw [c2]
  congr 1
  apply List.map_congr_left
  intro x hx
  rw [(term_code rfl c x (hc x hx).1 (hc x hx).2 t).2]
  congr 1
  apply List.map_congr_left
  intro p _
  rw [(hw x hx p.1).1, (hw x hx p.2).2]

/-! Parity across a product. -/

theorem jemb_inl {L R : ℕ} (j : Fin L) (i : Fin 5) :
    jemb (rfl : L + R = L + R) (Sum.inl (j, i)) = (Fin.castAdd R j, i) := rfl

theorem jemb_inr {L R : ℕ} (j : Fin R) (i : Fin 5) :
    jemb (rfl : L + R = L + R) (Sum.inr (j, i)) = (Fin.natAdd L j, i) := rfl

theorem par_split {cls : Cls} {L R k : ℕ} (h : L + R = k) {b : ZMod 2} {v : PartialWord (Blk k)}
    (hv : Par cls k b v) : ∃ p, Par cls L p (fun q => v (jemb h (Sum.inl q))) ∧
      Par cls R (b - p) (fun q => v (jemb h (Sum.inr q))) := by
  subst h
  obtain ⟨s, hs, rfl⟩ := hv
  refine ⟨∑ j : Fin L, s (Fin.castAdd R j), ⟨fun j => s (Fin.castAdd R j), fun j => ?_, rfl⟩,
    ⟨fun j => s (Fin.natAdd L j), fun j => ?_, ?_⟩⟩
  · exact hs (Fin.castAdd R j)
  · exact hs (Fin.natAdd L j)
  · rw [Fin.sum_univ_add]; ring

theorem lift_jemb {L R k : ℕ} (h : L + R = k) (v : PartialWord (Blk k)) :
    v = lift (jemb h) (prodPW (fun q => v (jemb h (Sum.inl q))) (fun q => v (jemb h (Sum.inr q)))) := by
  funext b
  have e : jemb h (((blkEquiv L R).trans ((finCongr h).prodCongr (Equiv.refl _))).symm b) = b :=
    Equiv.apply_symm_apply _ b
  rw [← e, lift_apply]
  rcases ((blkEquiv L R).trans ((finCongr h).prodCongr (Equiv.refl _))).symm b with q | q <;> rfl

theorem pnode_miss {cls : Cls} {F : ZF} {ts : List (ℤ × ℤ)} {L R k : ℕ}
    (hm : ∀ x ∈ ts, Miss cls (F x.1 L) ∧ Miss cls (F x.2 R)) : Miss cls (pnode F ts L R k) := by
  intro c w hw
  unfold pnode at hw
  by_cases hk : L + R = k
  · rw [dif_pos hk] at hw
    obtain ⟨x, hx, hw⟩ := mem_lunion.mp hw
    obtain ⟨p, hp, hw⟩ := mem_lunion.mp hw
    obtain ⟨y, hy, rfl⟩ := Finset.mem_image.mp hw
    obtain ⟨⟨u, u'⟩, huu, rfl⟩ := Finset.mem_image.mp hy
    obtain ⟨hu, hu'⟩ := Finset.mem_product.mp huu
    have hcomb := mem_pairsFor.mp hp
    obtain ⟨m1, m2⟩ := hm x hx
    have key : ∀ z : ZMod 2, z = 0 ∨ z = 1 := by decide
    have go : ∀ (b : ZMod 2) (v : PartialWord (Blk k)), Par cls k b v →
        (∀ q, Par cls L q (fun r => v (jemb hk (Sum.inl r))) → Par cls R (b - q) (fun r => v (jemb hk (Sum.inr r))) →
          PWSeparated u (fun r => v (jemb hk (Sum.inl r))) ∨ PWSeparated u' (fun r => v (jemb hk (Sum.inr r)))) →
        PWSeparated (lift (jemb hk) (prodPW u u')) v := by
      intro b v hv H
      obtain ⟨q, h1, h2⟩ := par_split hk hv
      rw [lift_jemb hk v]
      apply lift_sep
      rcases H q h1 h2 with H | H
      · exact prod_sep_l _ _ H
      · exact prod_sep_r _ _ H
    constructor
    · intro hc v hv
      refine go 0 v hv fun q h1 h2 => ?_
      rw [← hcomb] at hc
      simp only [comb, Bool.or_eq_false_iff, Bool.and_eq_false_iff] at hc
      rcases key q with rfl | rfl
      · rw [sub_zero] at h2
        rcases hc.1 with e | e
        · exact Or.inl ((m1 _ u hu).1 e _ h1)
        · exact Or.inr ((m2 _ u' hu').1 e _ h2)
      · have : (0 : ZMod 2) - 1 = 1 := by decide
        rw [this] at h2
        rcases hc.2 with e | e
        · exact Or.inl ((m1 _ u hu).2 e _ h1)
        · exact Or.inr ((m2 _ u' hu').2 e _ h2)
    · intro hc v hv
      refine go 1 v hv fun q h1 h2 => ?_
      rw [← hcomb] at hc
      simp only [comb, Bool.or_eq_false_iff, Bool.and_eq_false_iff] at hc
      rcases key q with rfl | rfl
      · rw [sub_zero] at h2
        rcases hc.1 with e | e
        · exact Or.inl ((m1 _ u hu).1 e _ h1)
        · exact Or.inr ((m2 _ u' hu').2 e _ h2)
      · have : (1 : ZMod 2) - 1 = 0 := by decide
        rw [this] at h2
        rcases hc.2 with e | e
        · exact Or.inl ((m1 _ u hu).2 e _ h1)
        · exact Or.inr ((m2 _ u' hu').1 e _ h2)
  · rw [dif_neg hk] at hw; simp at hw


/-! Leaves and free groups. -/

def leafSet (s : Seed) (ws : List ℕ) (k : ℕ) (c : Cl) : Finset (PartialWord (Blk k)) :=
  if k = 1 then ((ws.filter fun x => leafCl s x == c).map (leafK k)).toFinset else ∅

theorem leafK_sep {x y : ℕ} (h : sepNat x y = true) : PWSeparated (leafK 1 x) (leafK 1 y) := sepNat_leaf h

theorem leaf_code (s : Seed) {ws : List ℕ} (h : ws.Pairwise fun x y => sepNat x y = true) (k : ℕ) :
    CodeAll (leafSet s ws k) := by
  intro c c' u hu v hv hne
  unfold leafSet at hu hv
  by_cases hk : k = 1
  · subst hk
    rw [if_pos rfl] at hu hv
    simp only [List.mem_toFinset, List.mem_map, List.mem_filter, beq_iff_eq] at hu hv
    obtain ⟨x, ⟨hx, hcx⟩, rfl⟩ := hu
    obtain ⟨y, ⟨hy, hcy⟩, rfl⟩ := hv
    by_cases hxy : x = y
    · subst hxy
      rcases hne with h' | h'
      · exact absurd (hcx.symm.trans hcy) h'
      · exact absurd rfl h'
    · rcases pairwise_or h hx hy hxy with h1 | h1
      · exact leafK_sep h1
      · exact pwSeparated_symm (leafK_sep h1)
  · rw [if_neg hk] at hu; simp at hu

theorem leaf_miss (s : Seed) (ws : List ℕ) (k : ℕ) : Miss s.cls (leafSet s ws k) := by
  intro c w hw
  unfold leafSet at hw
  by_cases hk : k = 1
  · subst hk
    rw [if_pos rfl] at hw
    simp only [List.mem_toFinset, List.mem_map, List.mem_filter, beq_iff_eq] at hw
    obtain ⟨x, ⟨_, hcx⟩, rfl⟩ := hw
    have one : ∀ (b : ZMod 2) (l : List ℕ), (s.cls b = gset l) → (l.any fun y => !sepNat x y) = false →
        ∀ v, Par s.cls 1 b v → PWSeparated (leafK 1 x) v := by
      intro b l hl hany v hv
      obtain ⟨f, hf, hsum⟩ := hv
      have hf0 : f 0 = b := by simpa using hsum
      have := hf 0
      rw [hf0, hl] at this
      simp only [gset, List.mem_toFinset, List.mem_map] at this
      obtain ⟨y, hy, hyv⟩ := this
      have hs : sepNat x y = true := by
        have := List.any_eq_false.mp hany y hy
        simpa using this
      obtain ⟨i, _, hi⟩ := List.any_eq_true.mp hs
      refine ⟨(0, i), digit x i, digit y i, rfl, ?_, by simpa [far] using hi⟩
      have := congrFun hyv i
      simp only [grp] at this
      exact this.symm
    have h1 : (1 : ZMod 2) ≠ 0 := by decide
    constructor
    · intro e
      rw [← hcx] at e
      exact one 0 s.sN (by simp [Seed.cls]) e
    · intro e
      rw [← hcx] at e
      exact one 1 (s.sA ++ s.sD) (by simp [Seed.cls, h1]) e
  · rw [if_neg hk] at hw; simp at hw

theorem leaf_weight (s : Seed) {ws : List ℕ} (h : ws.Pairwise fun x y => sepNat x y = true) (t : ℝ) (c : Cl) :
    pwWeight t (leafSet s ws 1 c) = ((ws.filter fun x => leafCl s x == c).length : ℝ) * (t⁻¹) ^ 5 := by
  unfold leafSet
  rw [if_pos rfl]
  exact wset_weight (h.filter _) t

theorem free_code (m k : ℕ) : CodeAll (freeW m k) := by
  intro c c' u hu v hv hne
  unfold freeW at hu hv
  split_ifs at hu hv with h1 h2
  · rw [Finset.mem_singleton] at hu hv
    rcases hne with e | e
    · exact absurd (h1.2.trans h2.2.symm) e
    · exact absurd (hu.trans hv.symm) e
  all_goals simp at hu hv

theorem free_miss (cls : Cls) (m k : ℕ) : Miss cls (freeW m k) := by
  intro c w hw
  unfold freeW at hw
  split_ifs at hw with h
  · rw [h.2]; exact ⟨fun e => absurd e (by decide), fun e => absurd e (by decide)⟩
  · simp at hw

theorem free_weight (m : ℕ) (t : ℝ) (c : Cl) :
    pwWeight t (freeW m m c) = if c = (true, true) then 1 else 0 := by
  unfold freeW
  by_cases h : c = (true, true)
  · rw [if_pos ⟨rfl, h⟩, if_pos h]; exact weight_none
  · rw [if_neg (fun e => h e.2), if_neg h]; simp [pwWeight]

/-! The check on the public data, and the induction. -/

/-- A claimed separation between children. -/
def zsep (sp : List (ℕ × ℕ)) (a b : ℤ) : Bool := decide (0 ≤ a) && decide (0 ≤ b) && sp.contains (a.toNat, b.toNat)

/-- A claim that nodes `i` and `j` separate, checked one level down. -/
def claimOK (pub : List PNode) (sp : List (ℕ × ℕ)) (i j : ℕ) : Bool :=
  match pub[i]?, pub[j]? with
  | some (.leaf u), some (.leaf v) => u.all fun x => v.all fun y => sepNat x y
  | some (.prod ts), some (.prod us) =>
      splitL pub ts == splitL pub us && splitR pub ts == splitR pub us &&
      (ts.all fun x => decide (x.1 < i) && decide (x.2 < i)) &&
      (us.all fun y => decide (y.1 < j) && decide (y.2 < j)) &&
      ts.all fun x => us.all fun y => zsep sp x.1 y.1 || zsep sp x.2 y.2
  | _, _ => false

/-- A node is a code with aligned products of earlier nodes. -/
def nodeOK (pub : List PNode) (sp : List (ℕ × ℕ)) (n : ℕ) : Bool :=
  match pub[n]? with
  | some (.leaf ws) => ws.Pairwise fun x y => sepNat x y = true
  | some (.prod ts) =>
      (ts.all fun x => decide (x.1 < n) && decide (x.2 < n) && zsize pub x.1 == splitL pub ts &&
        zsize pub x.2 == splitR pub ts) &&
      ts.Pairwise fun x y => (zsep sp x.1 y.1 || zsep sp x.2 y.2) = true
  | none => true

def pubOK (pub : List PNode) (sp : List (ℕ × ℕ)) : Bool :=
  (List.range pub.length).all (nodeOK pub sp) && sp.all fun p => claimOK pub sp p.1 p.2

/-- The children of node `n`. -/
noncomputable def Fz (s : Seed) (pub : List PNode) (n : ℕ) : ZF := fun z m d =>
  if z < 0 then freeW (-z).toNat m d else if h : z.toNat < n then pw s pub z.toNat m d else ∅

theorem pw_leaf {s : Seed} {pub : List PNode} {n : ℕ} {ws : List ℕ} (h : pub[n]? = some (.leaf ws)) :
    pw s pub n = leafSet s ws := by
  funext k c; rw [pw, h]; rfl

theorem pw_prod {s : Seed} {pub : List PNode} {n : ℕ} {ts : List (ℤ × ℤ)} (h : pub[n]? = some (.prod ts)) :
    pw s pub n = pnode (Fz s pub n) ts (splitL pub ts) (splitR pub ts) := by
  funext k c; rw [pw, h]; rfl

theorem pw_none {s : Seed} {pub : List PNode} {n : ℕ} (h : pub[n]? = none) (k : ℕ) (c : Cl) :
    pw s pub n k c = ∅ := by
  rw [pw, h]

variable {s : Seed} {pub : List PNode} {sp : List (ℕ × ℕ)}

theorem nodeOK_all (hp : pubOK pub sp = true) (n : ℕ) : nodeOK pub sp n = true := by
  by_cases hn : n < pub.length
  · exact List.all_eq_true.mp ((Bool.and_eq_true _ _).mp hp).1 n (List.mem_range.mpr hn)
  · unfold nodeOK
    rw [List.getElem?_eq_none (by omega)]

theorem claimOK_mem (hp : pubOK pub sp = true) {i j : ℕ} (h : (i, j) ∈ sp) : claimOK pub sp i j = true :=
  List.all_eq_true.mp ((Bool.and_eq_true _ _).mp hp).2 (i, j) h

theorem Fz_pos {n : ℕ} {z : ℤ} (h0 : 0 ≤ z) (h : z < n) : Fz s pub n z = pw s pub z.toNat := by
  funext m d
  unfold Fz
  rw [if_neg (by omega), dif_pos (by omega)]

theorem Fz_neg {n : ℕ} {z : ℤ} (h0 : z < 0) : Fz s pub n z = freeW (-z).toNat := by
  funext m d
  unfold Fz
  rw [if_pos h0]

theorem zsep_spec {a b : ℤ} (h : zsep sp a b = true) : 0 ≤ a ∧ 0 ≤ b ∧ (a.toNat, b.toNat) ∈ sp := by
  simp only [zsep, Bool.and_eq_true, decide_eq_true_eq, List.contains_iff_mem] at h
  exact ⟨h.1.1, h.1.2, h.2⟩

/-- Every claimed separation holds. -/
theorem claim_sep (hp : pubOK pub sp = true) : ∀ N i j, i + j < N → (i, j) ∈ sp →
    ∀ k c c', Sep (pw s pub i k c) (pw s pub j k c') := by
  intro N
  induction N with
  | zero => intro i j h; omega
  | succ N ih =>
    intro i j hij hmem k c c'
    have hc := claimOK_mem hp hmem
    unfold claimOK at hc
    rcases hi : pub[i]? with _ | ⟨u | ts⟩ <;> rcases hj : pub[j]? with _ | ⟨v | us⟩ <;>
      simp only [hi, hj, Bool.false_eq_true] at hc
    · rw [pw_leaf hi, pw_leaf hj]
      intro w hw w' hw'
      unfold leafSet at hw hw'
      by_cases hk : k = 1
      · subst hk
        rw [if_pos rfl] at hw hw'
        simp only [List.mem_toFinset, List.mem_map, List.mem_filter] at hw hw'
        obtain ⟨x, ⟨hx, _⟩, rfl⟩ := hw
        obtain ⟨y, ⟨hy, _⟩, rfl⟩ := hw'
        exact leafK_sep (List.all_eq_true.mp (List.all_eq_true.mp hc x hx) y hy)
      · rw [if_neg hk] at hw; simp at hw
    · simp only [Bool.and_eq_true, beq_iff_eq, List.all_eq_true, decide_eq_true_eq] at hc
      obtain ⟨⟨⟨⟨eL, eR⟩, oi⟩, oj⟩, hc⟩ := hc
      rw [pw_prod hi, pw_prod hj, ← eL, ← eR]
      apply pnode_sep
      intro x hx y hy
      have side : ∀ (a b : ℤ) (m : ℕ), a < i → b < j → zsep sp a b = true →
          SepAll (Fz s pub i a m) (Fz s pub j b m) := by
        intro a b m ha hb hz
        obtain ⟨h0, h1, h2⟩ := zsep_spec hz
        rw [Fz_pos h0 ha, Fz_pos h1 hb]
        intro d d'
        exact ih _ _ (by omega) h2 m d d'
      rcases (Bool.or_eq_true _ _).mp (hc x hx y hy) with h | h
      · exact Or.inl (side _ _ _ (oi x hx).1 (oj y hy).1 h)
      · exact Or.inr (side _ _ _ (oi x hx).2 (oj y hy).2 h)

theorem claim_sep' (hp : pubOK pub sp = true) {i j : ℕ} (h : (i, j) ∈ sp) (k : ℕ) :
    SepAll (pw s pub i k) (pw s pub j k) := fun c c' => claim_sep hp _ i j (Nat.lt_succ_self _) h k c c'

/-- What the node check gives about the children of a product node. -/
theorem prod_facts (hp : pubOK pub sp = true) {n : ℕ} {ts : List (ℤ × ℤ)} (h : pub[n]? = some (.prod ts)) :
    (∀ x ∈ ts, x.1 < n ∧ x.2 < n ∧ zsize pub x.1 = splitL pub ts ∧ zsize pub x.2 = splitR pub ts) ∧
      ts.Pairwise fun x y => (zsep sp x.1 y.1 || zsep sp x.2 y.2) = true := by
  have := nodeOK_all hp n
  unfold nodeOK at this
  rw [h] at this
  simp only [Bool.and_eq_true, beq_iff_eq, List.all_eq_true, decide_eq_true_eq] at this
  exact ⟨fun x hx => ⟨(this.1 x hx).1.1.1, (this.1 x hx).1.1.2, (this.1 x hx).1.2, (this.1 x hx).2⟩, this.2⟩

theorem child_sepAll (hp : pubOK pub sp = true) {n : ℕ} {ts : List (ℤ × ℤ)} (h : pub[n]? = some (.prod ts))
    (L R : ℕ) : ts.Pairwise fun x y => SepAll (Fz s pub n x.1 L) (Fz s pub n y.1 L) ∨
      SepAll (Fz s pub n x.2 R) (Fz s pub n y.2 R) := by
  obtain ⟨f1, f2⟩ := prod_facts hp h
  have side : ∀ (a b : ℤ) (m : ℕ), a < n → b < n → zsep sp a b = true →
      SepAll (Fz s pub n a m) (Fz s pub n b m) := by
    intro a b m ha hb hz
    obtain ⟨h0, h1, h2⟩ := zsep_spec hz
    rw [Fz_pos h0 ha, Fz_pos h1 hb]
    exact claim_sep' hp h2 m
  refine List.Pairwise.imp_of_mem ?_ f2
  intro x y hx hy hxy
  rcases (Bool.or_eq_true _ _).mp hxy with e | e
  · exact Or.inl (side _ _ _ (f1 x hx).1 (f1 y hy).1 e)
  · exact Or.inr (side _ _ _ (f1 x hx).2.1 (f1 y hy).2.1 e)

/-- Every node is a code, with disjoint classes, and keeps its class promises. -/
theorem node_code (hp : pubOK pub sp = true) : ∀ n k, CodeAll (pw s pub n k) ∧ Miss s.cls (pw s pub n k) := by
  intro n
  induction n using Nat.strong_induction_on with
  | _ n ih =>
    intro k
    rcases h : pub[n]? with _ | ⟨ws | ts⟩
    · have e : pw s pub n k = fun _ => ∅ := funext fun c => pw_none h k c
      rw [e]
      exact ⟨fun c c' u hu => by simp at hu, fun c w hw => by simp at hw⟩
    · rw [pw_leaf h]
      have := nodeOK_all hp n
      unfold nodeOK at this
      rw [h] at this
      exact ⟨leaf_code s (of_decide_eq_true this) k, leaf_miss s ws k⟩
    · rw [pw_prod h]
      obtain ⟨f1, _⟩ := prod_facts hp h
      have child : ∀ (z : ℤ) (m : ℕ), z < n → CodeAll (Fz s pub n z m) ∧ Miss s.cls (Fz s pub n z m) := by
        intro z m hz
        by_cases h0 : z < 0
        · rw [Fz_neg h0]; exact ⟨free_code _ m, free_miss _ _ m⟩
        · rw [Fz_pos (by omega) hz]; exact ih _ (by omega) m
      refine ⟨pnode_code (fun x hx => ⟨(child _ _ (f1 x hx).1).1, (child _ _ (f1 x hx).2.1).1⟩)
        (child_sepAll hp h _ _), pnode_miss fun x hx => ⟨(child _ _ (f1 x hx).1).2, (child _ _ (f1 x hx).2.1).2⟩⟩

theorem psize_prod {n : ℕ} {ts : List (ℤ × ℤ)} (h : pub[n]? = some (.prod ts))
    (ho : ∀ x ∈ ts, x.1 < n ∧ x.2 < n) : psize pub n = splitL pub ts + splitR pub ts := by
  rw [psize, h]
  rcases ts with _ | ⟨⟨a, b⟩, ts⟩
  · rfl
  · have := ho (a, b) (List.mem_cons_self ..)
    obtain ⟨h1, h2⟩ := this
    simp only [splitL, splitR, zsize]
    by_cases ha : a < 0 <;> by_cases hb : b < 0
    · simp [ha, hb]
    · have e2 : b.toNat < n := by omega
      simp [ha, hb, e2]
    · have e1 : a.toNat < n := by omega
      simp [ha, hb, e1]
    · have e1 : a.toNat < n := by omega
      have e2 : b.toNat < n := by omega
      simp [ha, hb, e1, e2]

/-- Class weights of every node at its own size. -/
theorem pub_weight (hp : pubOK pub sp = true) (t : ℝ) : ∀ n c, pwWeight t (pw s pub n (psize pub n) c) = pcw s pub t n c := by
  intro n
  induction n using Nat.strong_induction_on with
  | _ n ih =>
    intro c
    rcases h : pub[n]? with _ | ⟨ws | ts⟩
    · rw [pw_none h, pcw, h]; simp [pwWeight]
    · rw [pw_leaf h, pcw, h]
      have := nodeOK_all hp n
      unfold nodeOK at this
      rw [h] at this
      have e : psize pub n = 1 := by rw [psize, h]
      rw [e]
      exact leaf_weight s (of_decide_eq_true this) t c
    · obtain ⟨f1, _⟩ := prod_facts hp h
      rw [psize_prod h fun x hx => ⟨(f1 x hx).1, (f1 x hx).2.1⟩, pw_prod h, pcw, h]
      have child : ∀ (z : ℤ) (m : ℕ), z < n → zsize pub z = m → ∀ d,
          pwWeight t (Fz s pub n z m d) = (if z < 0 then (if d = (true, true) then 1 else 0) else
            if h : z.toNat < n then pcw s pub t z.toNat d else 0) := by
        intro z m hz hm d
        by_cases h0 : z < 0
        · rw [Fz_neg h0, if_pos h0]
          have : m = (-z).toNat := by rw [← hm]; simp [zsize, h0]
          rw [this]; exact free_weight _ t d
        · rw [Fz_pos (by omega) hz, if_neg h0, dif_pos (by omega)]
          have : m = psize pub z.toNat := by rw [← hm]; simp [zsize, h0]
          rw [this]; exact ih _ (by omega) d
      have hc : ∀ x ∈ ts, CodeAll (Fz s pub n x.1 (splitL pub ts)) ∧ CodeAll (Fz s pub n x.2 (splitR pub ts)) := by
        intro x hx
        have cz : ∀ (z : ℤ) (m : ℕ), z < n → CodeAll (Fz s pub n z m) := by
          intro z m hz
          by_cases h0 : z < 0
          · rw [Fz_neg h0]; exact free_code _ m
          · rw [Fz_pos (by omega) hz]; exact (node_code hp _ m).1
        exact ⟨cz _ _ (f1 x hx).1, cz _ _ (f1 x hx).2.1⟩
      exact pnode_weight (fun z d => if z < 0 then (if d = (true, true) then 1 else 0) else
          if h : z.toNat < n then pcw s pub t z.toNat d else 0) t hc (child_sepAll hp h _ _)
        (fun x hx d => ⟨child _ _ (f1 x hx).1 (f1 x hx).2.2.1 d, child _ _ (f1 x hx).2.1 (f1 x hx).2.2.2 d⟩) c

/-! The public words of one width, as `Rounds.Pub`. -/

/-- Words of node `u` that may touch an even ordinary word go to `P`, the others to `Q`. -/
noncomputable def mkPub (hs : s.ok = true) (hp : pubOK pub sp = true) (k : ℕ) :
    Pub s.cls k ℕ (fun u v => sp.contains (u, v)) where
  e u := pw s pub u k (true, true) ∪ pw s pub u k (true, false)
  o u := pw s pub u k (false, true) ∪ pw s pub u k (false, false)
  codeE u := union_code ((node_code hp u k).1.code _) ((node_code hp u k).1.code _)
    ((node_code hp u k).1.sep (by decide))
  codeO u := union_code ((node_code hp u k).1.code _) ((node_code hp u k).1.code _)
    ((node_code hp u k).1.sep (by decide))
  sepEO u := by
    have h := (node_code (s := s) hp u k).1
    exact sep_union_l (sep_union_r (h.sep (by decide)) (h.sep (by decide)))
      (sep_union_r (h.sep (by decide)) (h.sep (by decide)))
  sep u v huv := by
    have h := claim_sep' (s := s) hp (List.contains_iff_mem.mp huv) k
    exact ⟨sep_union_l (sep_union_r (h _ _) (h _ _)) (sep_union_r (h _ _) (h _ _)),
      sep_union_l (sep_union_r (h _ _) (h _ _)) (sep_union_r (h _ _) (h _ _)),
      sep_union_l (sep_union_r (h _ _) (h _ _)) (sep_union_r (h _ _) (h _ _)),
      sep_union_l (sep_union_r (h _ _) (h _ _)) (sep_union_r (h _ _) (h _ _))⟩
  miss u q hq v hv := by
    have m := (node_code (s := s) hp u k).2
    rcases Finset.mem_union.mp hq with hq | hq
    · exact (m _ q hq).1 rfl v hv
    · exact (m _ q hq).1 rfl v hv

theorem mkPub_weight (hs : s.ok = true) (hp : pubOK pub sp = true) (t : ℝ) (u : ℕ) :
    pwWeight t ((mkPub hs hp (psize pub u)).e u) = pcw s pub t u (true, true) + pcw s pub t u (true, false) ∧
    pwWeight t ((mkPub hs hp (psize pub u)).o u) = pcw s pub t u (false, true) + pcw s pub t u (false, false) := by
  have h := (node_code (s := s) hp u (psize pub u)).1
  constructor
  · show pwWeight t (_ ∪ _) = _
    rw [union_weight (h.code _) (h.code _) (h.sep (by decide)), pub_weight hp, pub_weight hp]
  · show pwWeight t (_ ∪ _) = _
    rw [union_weight (h.code _) (h.code _) (h.sep (by decide)), pub_weight hp, pub_weight hp]

end C7
#print axioms C7.mkPub_weight
#print axioms C7.mkPub
