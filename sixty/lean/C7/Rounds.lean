import C7.Trees

/-! Several trees side by side, the final patterns, and one round of lists. -/

namespace C7
open C9aShannon Lab

set_option linter.unusedSectionVars false
variable {c : Cls} {k : ℕ} {t : ℝ}

/-- Two label sequences separate if one of the first `n` trees separates them. -/
def seqSep : ℕ → List Lab → List Lab → Bool
  | n + 1, a :: s, b :: r => full a b || seqSep n s r
  | _, _, _ => false

/-- Weight of a label sequence. `free` leaves its tree empty. -/
def seqW : List (Lab → ℝ) → List Lab → ℝ
  | [], _ => 1
  | w :: ws, a :: s => (if a = free then 1 else w a) * seqW ws s
  | _ :: ws, [] => seqW ws []

def SeqOK (t : ℝ) (ws : List (Lab → ℝ)) : Prop :=
  ∃ (ι : Type) (_ : Fintype ι) (_ : DecidableEq ι) (X : List Lab → Finset (PartialWord ι)),
    (∀ s, IsPartialCode (X s)) ∧ (∀ s r, seqSep ws.length s r = true → Sep (X s) (X r)) ∧
    ∀ s, pwWeight t (X s) = seqW ws s

theorem code_none {ι : Type} : IsPartialCode ({fun _ => none} : Finset (PartialWord ι)) := fun _ hu _ hv hne =>
  absurd ((Finset.mem_singleton.mp hu).trans (Finset.mem_singleton.mp hv).symm) hne

theorem weight_none {ι : Type} [Fintype ι] : pwWeight t ({fun _ => none} : Finset (PartialWord ι)) = 1 := by
  simp [pwWeight, specCount]

theorem seq_nil : SeqOK t [] :=
  ⟨Empty, inferInstance, inferInstance, fun _ => {fun _ => none}, fun _ => code_none,
    fun s r h => by simp [seqSep] at h, fun _ => weight_none⟩

theorem seq_cons {w : Lab → ℝ} {ws : List (Lab → ℝ)} (hw : FamOK full t w) (hs : SeqOK t ws) :
    SeqOK t (w :: ws) := by
  obtain ⟨ι, _, _, F, hF⟩ := hw
  obtain ⟨κ, _, _, X, h1, h2, h3⟩ := hs
  let G : Lab → Finset (PartialWord ι) := fun a => if a = free then {fun _ => none} else F.fam a
  have g1 : ∀ a, IsPartialCode (G a) := by
    intro a; by_cases h : a = free
    · simp only [G, h, ite_true]; exact code_none
    · simp only [G, h, ite_false]; exact F.code a
  have g2 : ∀ a b, full a b = true → Sep (G a) (G b) := by
    intro a b hab
    have : a ≠ free ∧ b ≠ free := by revert hab; cases a <;> cases b <;> decide
    simp only [G, this.1, this.2, ite_false]
    exact F.sep a b hab
  have g3 : ∀ a, pwWeight t (G a) = if a = free then 1 else w a := by
    intro a; by_cases h : a = free
    · simp only [G, h, ite_true]; exact weight_none
    · simp only [G, h, ite_false]; exact hF a
  refine ⟨ι ⊕ κ, inferInstance, inferInstance, fun s => match s with
    | a :: s => boxW (G a) (X s)
    | [] => boxW {fun _ => none} (X []), ?_, ?_, ?_⟩
  · rintro (_ | ⟨a, s⟩)
    · exact (isPartialCode_prod code_none (h1 [])).1
    · exact (isPartialCode_prod (g1 a) (h1 s)).1
  · rintro (_ | ⟨a, s⟩) (_ | ⟨b, r⟩) h
    · simp [seqSep] at h
    · simp [seqSep] at h
    · simp [seqSep] at h
    · rcases (Bool.or_eq_true _ _).mp h with h | h
      · exact sep_box_left _ _ (g2 a b h)
      · exact sep_box_right _ _ (h2 s r h)
  · rintro (_ | ⟨a, s⟩)
    · refine ((isPartialCode_prod code_none (h1 [])).2 t).trans ?_
      rw [weight_none, h3, one_mul]; rfl
    · refine ((isPartialCode_prod (g1 a) (h1 s)).2 t).trans ?_
      rw [g3, h3]; rfl

/-- A pairwise separated list of codes has a code as its union, and the weights add. -/
theorem union_list {ι β : Type} [Fintype ι] [DecidableEq ι] (X : β → Finset (PartialWord ι))
    (h1 : ∀ b, IsPartialCode (X b)) : ∀ l : List β, l.Pairwise (fun a b => Sep (X a) (X b)) →
      ∃ C : Finset (PartialWord ι), (∀ w, w ∈ C ↔ ∃ b ∈ l, w ∈ X b) ∧ IsPartialCode C ∧
        pwWeight t C = (l.map fun b => pwWeight t (X b)).sum := by
  intro l
  induction l with
  | nil => intro _; exact ⟨∅, by simp, by simp [IsPartialCode], by simp [pwWeight]⟩
  | cons b l ih =>
    intro h
    obtain ⟨hb, hl⟩ := List.pairwise_cons.mp h
    obtain ⟨C, c1, c2, c3⟩ := ih hl
    obtain ⟨_, u2, u3⟩ := isPartialCode_union (h1 b) c2 fun u hu v hv => by
      obtain ⟨a, ha, hv⟩ := (c1 v).mp hv
      exact hb a ha u hu v hv
    exact ⟨X b ∪ C, by simp [c1], u2, by rw [u3, c3]; simp⟩

/-- The final patterns: weight above one proves the bound. -/
theorem final {ws : List (Lab → ℝ)} (hs : SeqOK t ws) (ht : 1 ≤ t) (pats : List (List Lab))
    (hp : pats.Pairwise fun a b => seqSep ws.length a b = true) (hw : 1 < (pats.map (seqW ws)).sum) :
    t < shannonCapacityC7 := by
  obtain ⟨ι, _, _, X, h1, h2, h3⟩ := hs
  obtain ⟨C, _, c2, c3⟩ := union_list (t := t) X h1 pats (hp.imp fun h => h2 _ _ h)
  have hC : 1 < pwWeight t C := by rw [c3]; simpa only [h3] using hw
  rcases isEmpty_or_nonempty ι with he | hn
  · exfalso
    have : pwWeight t C ≤ 1 := by
      have hc : C.card ≤ 1 := Finset.card_le_one.mpr fun a _ b _ => Subsingleton.elim a b
      calc pwWeight t C = ∑ u ∈ C, (1 : ℝ) := Finset.sum_congr rfl fun u _ => by simp [specCount]
        _ = C.card := by simp
        _ ≤ 1 := by exact_mod_cast hc
    linarith
  · exact capacity_gt ht c2 hC

theorem pairwise_or {β : Type} {R : β → β → Prop} {l : List β} (h : l.Pairwise R) {a b : β} (ha : a ∈ l)
    (hb : b ∈ l) (hab : a ≠ b) : R a b ∨ R b a := by
  induction l with
  | nil => simp at ha
  | cons x l ih =>
    obtain ⟨h1, h2⟩ := List.pairwise_cons.mp h
    rcases List.mem_cons.mp ha with rfl | ha' <;> rcases List.mem_cons.mp hb with rfl | hb'
    · exact absurd rfl hab
    · exact Or.inl (h1 _ hb')
    · exact Or.inr (h1 _ ha')
    · exact ih h2 ha' hb'

/-- Public words on `k` groups, split by whether they touch an even ordinary word. -/
structure Pub (c : Cls) (k : ℕ) (U : Type) (S : U → U → Bool) where
  e : U → Finset (PartialWord (Blk k))
  o : U → Finset (PartialWord (Blk k))
  codeE : ∀ u, IsPartialCode (e u)
  codeO : ∀ u, IsPartialCode (o u)
  sepEO : ∀ u, Sep (e u) (o u)
  sep : ∀ u v, S u v = true → Sep (e u) (e v) ∧ Sep (e u) (o v) ∧ Sep (o u) (e v) ∧ Sep (o u) (o v)
  miss : ∀ u, ∀ q ∈ o u, ∀ v, Par c k 0 v → PWSeparated q v

/-- One round at width `k`: rows of public words times private label sequences give the next two lists. -/
theorem round_step {U : Type} {S : U → U → Bool} (H : Pub c k U S) {ws : List (Lab → ℝ)} (hs : SeqOK t ws)
    (rows : List (U × List Lab)) (hr : rows.Pairwise fun a b => (S a.1 b.1 || seqSep ws.length a.2 b.2) = true) :
    PrevOK c k t (rows.map fun r => pwWeight t (H.e r.1) * seqW ws r.2).sum
      (rows.map fun r => pwWeight t (H.o r.1) * seqW ws r.2).sum := by
  obtain ⟨ι, _, _, X, h1, h2, h3⟩ := hs
  have sepRow : ∀ a b : U × List Lab, (S a.1 b.1 || seqSep ws.length a.2 b.2) = true →
      Sep (boxW (H.e a.1) (X a.2)) (boxW (H.e b.1) (X b.2)) ∧ Sep (boxW (H.e a.1) (X a.2)) (boxW (H.o b.1) (X b.2)) ∧
      Sep (boxW (H.o a.1) (X a.2)) (boxW (H.e b.1) (X b.2)) ∧ Sep (boxW (H.o a.1) (X a.2)) (boxW (H.o b.1) (X b.2)) := by
    intro a b h
    rcases (Bool.or_eq_true _ _).mp h with h | h
    · obtain ⟨p, q, r, s⟩ := H.sep _ _ h
      exact ⟨sep_box_left _ _ p, sep_box_left _ _ q, sep_box_left _ _ r, sep_box_left _ _ s⟩
    · have := h2 _ _ h
      exact ⟨sep_box_right _ _ this, sep_box_right _ _ this, sep_box_right _ _ this, sep_box_right _ _ this⟩
  obtain ⟨C, c1, c2, c3⟩ := union_list (t := t) (fun r : U × List Lab => boxW (H.e r.1) (X r.2))
    (fun r => (isPartialCode_prod (H.codeE r.1) (h1 r.2)).1) rows (hr.imp fun h => (sepRow _ _ h).1)
  obtain ⟨D, d1, d2, d3⟩ := union_list (t := t) (fun r : U × List Lab => boxW (H.o r.1) (X r.2))
    (fun r => (isPartialCode_prod (H.codeO r.1) (h1 r.2)).1) rows (hr.imp fun h => (sepRow _ _ h).2.2.2)
  have cd : Sep C D := by
    intro u hu v hv
    obtain ⟨a, ha, hu⟩ := (c1 u).mp hu
    obtain ⟨b, hb, hv⟩ := (d1 v).mp hv
    by_cases hab : a = b
    · subst hab
      exact sep_box_left _ _ (H.sepEO a.1) u hu v hv
    · rcases pairwise_or hr ha hb hab with h | h
      · exact (sepRow _ _ h).2.1 u hu v hv
      · exact sep_symm (sepRow _ _ h).2.2.1 u hu v hv
  refine ⟨ι, inferInstance, inferInstance, ⟨C, D, c2, d2, cd, ?_⟩, ?_, ?_⟩
  · intro q hq v hv
    obtain ⟨b, _, hq⟩ := (d1 q).mp hq
    obtain ⟨⟨x, y⟩, hx, rfl⟩ := Finset.mem_image.mp hq
    obtain ⟨i, a, b', h, h', hn⟩ := H.miss b.1 x (Finset.mem_product.mp hx).1 v hv
    exact ⟨Sum.inl i, a, b', h, (lift_apply Function.Embedding.inl v i).trans h', hn⟩
  · rw [c3]; congr 1; apply List.map_congr_left; intro r _
    rw [← h3]; exact (isPartialCode_prod (H.codeE r.1) (h1 r.2)).2 t
  · rw [d3]; congr 1; apply List.map_congr_left; intro r _
    rw [← h3]; exact (isPartialCode_prod (H.codeO r.1) (h1 r.2)).2 t

end C7
#print axioms C7.final
#print axioms C7.seq_cons
#print axioms C7.round_step
