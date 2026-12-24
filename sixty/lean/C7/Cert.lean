import C7.Public

/-! The certificate format, its check, the weight recurrence, and the soundness theorem: for every data file
that passes `Cert.check`, a weight above one at rate `t ≥ 1` proves `t < Θ(C₇)`. -/

namespace C7
open C9aShannon Lab

set_option linter.unusedSectionVars false

/-! Trees. -/

/-- A private tree: a leaf in orientation `a` (`false`) or `b` (`true`), a two-entry node, or a four-entry node with
its call bits. -/
inductive Tree
  | leaf (o : Bool)
  | two (l r : Tree)
  | four (l r : Tree) (i j : Bool)
  deriving Repr

def Tree.width : Tree → ℕ
  | .leaf _ => 1
  | .two l r => l.width + r.width
  | .four l r _ _ => l.width + r.width

/-- Where a subtree sits: a main tree, the left spine of a four-entry node, or under that spine on the right. -/
inductive Side | main | spine | plain

/-- A main system with the free label added: the single empty partial word, weight one. Join nodes read their left
operand this way, as `iter_check.py` does (`u['*'] = U` at every node). -/
noncomputable def freeX (w : Lab → ℝ) : Lab → ℝ := fun a => if a = Lab.free then 1 else w a

theorem freeOK {t : ℝ} {w : Lab → ℝ} (h : FamOK full t w) : FamOK full t (freeX w) := by
  obtain ⟨ι, _, _, F, hF⟩ := h
  refine ⟨ι, inferInstance, inferInstance,
    ⟨fun a => if a = Lab.free then {fun _ => none} else F.fam a, ?_, ?_⟩, fun a => ?_⟩
  · intro a
    by_cases ha : a = Lab.free
    · rw [if_pos ha]
      intro u hu v hv hne
      exact absurd ((Finset.mem_singleton.mp hu).trans (Finset.mem_singleton.mp hv).symm) hne
    · rw [if_neg ha]; exact F.code a
  · intro a b hab
    have ha : a ≠ Lab.free := by rintro rfl; revert hab; cases b <;> decide
    have hb : b ≠ Lab.free := by rintro rfl; revert hab; cases a <;> decide
    show Sep (if a = Lab.free then _ else _) (if b = Lab.free then _ else _)
    rw [if_neg ha, if_neg hb]; exact F.sep a b hab
  · by_cases ha : a = Lab.free
    · subst ha; simp [freeX, pwWeight, specCount]
    · show pwWeight t (if a = Lab.free then _ else _) = freeX w a
      rw [if_neg ha]; simp only [freeX, if_neg ha]; exact hF a

/-- Weights of a tree, given the previous round's list weights `pq`. A shape the format does not allow gets weight
zero, which is always sound. -/
noncomputable def treeW (s : Seed) (yz : ℕ) (t : ℝ) (pq : ℕ → ℝ × ℝ) : Side → Tree → Lab → ℝ
  | _, .leaf o => s.w o t
  | .main, .two l r => tblW join (freeX (treeW s yz t pq .main l)) (treeW s yz t pq .main r)
  | .main, .four l r i j => tblW (call i j (i && decide (yz < l.width)))
      (extW (treeW s yz t pq .spine l) (pq l.width).1 (pq l.width).2) (treeW s yz t pq .main r)
  | .spine, .four l r i j => tblW (spine i j (i && decide (yz < l.width)))
      (extW (treeW s yz t pq .spine l) (pq l.width).1 (pq l.width).2) (treeW s yz t pq .plain r)
  | .plain, .four l r false false => tblW std (treeW s yz t pq .plain l) (treeW s yz t pq .plain r)
  | _, _ => fun _ => 0

theorem famOK_zero {S : Lab → Lab → Bool} {t : ℝ} : FamOK S t fun _ => 0 :=
  ⟨Empty, inferInstance, inferInstance, ⟨fun _ => ∅, fun _ => by simp [IsPartialCode], fun _ _ _ => by simp [Sep]⟩,
    fun _ => by simp [pwWeight]⟩

theorem blkOK_zero {c : Cls} {S : Lab → Lab → Bool} {k : ℕ} {t : ℝ} : BlkOK c S k t fun _ => 0 :=
  ⟨Blk k, inferInstance, inferInstance,
    ⟨⟨fun _ => ∅, fun _ => by simp [IsPartialCode], fun _ _ _ => by simp [Sep]⟩, Function.Embedding.refl _,
      fun _ h => by simp at h, fun _ _ _ h => by simp at h⟩, fun _ => by simp [pwWeight]⟩

/-- Every tree gives a labelled system with its weights, on each side. -/
theorem tree_ok {s : Seed} (hs : s.ok = true) (yz : ℕ) {t : ℝ} {pq : ℕ → ℝ × ℝ}
    (hpq : ∀ k, PrevOK s.cls k t (pq k).1 (pq k).2) : ∀ T : Tree,
    FamOK full t (treeW s yz t pq .main T) ∧ BlkOK s.cls ext0 T.width t (treeW s yz t pq .spine T) ∧
      BlkOK s.cls plain T.width t (treeW s yz t pq .plain T)
  | .leaf o => ⟨Seed.famOK hs o t, Seed.blkOK hs o t ext0 (fun a b h => h),
      Seed.blkOK hs o t plain (fun a b h => by simp [h])⟩
  | .two l r => by
      obtain ⟨l1, -, -⟩ := tree_ok hs yz hpq l
      obtain ⟨r1, -, -⟩ := tree_ok hs yz hpq r
      exact ⟨join_node (freeOK l1) r1, blkOK_zero, blkOK_zero⟩
  | .four l r i j => by
      obtain ⟨-, l2, l3⟩ := tree_ok hs yz hpq l
      obtain ⟨r1, -, r3⟩ := tree_ok hs yz hpq r
      refine ⟨call_node i j _ l2 r1 (hpq l.width), spine_node i j _ l2 r3 (hpq l.width), ?_⟩
      cases i <;> cases j
      · exact plain_node l3 r3
      all_goals exact blkOK_zero

theorem seq_ok {t : ℝ} : ∀ {ws : List (Lab → ℝ)}, (∀ w ∈ ws, FamOK full t w) → SeqOK t ws
  | [], _ => seq_nil
  | w :: ws, h => seq_cons (h w (List.mem_cons_self ..)) (seq_ok fun v hv => h v (List.mem_cons_of_mem _ hv))

theorem getD_big {α : Type} {l : List α} {k : ℕ} {d : α} (h : l.length ≤ k) : l.getD k d = d := by
  rw [List.getD_eq_getElem?_getD, List.getElem?_eq_none h]; rfl

/-! The certificate. -/

structure Cert where
  seed : Seed
  pub : List PNode
  /-- Claimed separations between public nodes. -/
  sp : List (ℕ × ℕ)
  /-- `rows[k]` are the rows of width `k + 1`: a public node and one label per private tree. -/
  rows : List (List (ℕ × List Lab))
  /-- `(times, tables)`: apply these tree tables `times` rounds; `tables[k]` are the trees of width `k + 1`. -/
  sched : List (ℕ × List (List Tree))
  /-- Final patterns over the final forest. -/
  pats : List (List Lab)
  forest : List Tree
  yz : ℕ

/-- The tables in the order the rounds use them. -/
def Cert.tables (D : Cert) : List (List (List Tree)) := D.sched.flatMap fun e => List.replicate e.1 e.2

/-- The rows of every width are pairwise separated, in the public node or in one of the given trees. -/
def rowsOK (D : Cert) (tbs : List (List Tree)) : Bool :=
  (List.range D.rows.length).all fun k => (D.rows.getD k []).Pairwise fun a b =>
    (D.sp.contains (a.1, b.1) || seqSep (tbs.getD k []).length a.2 b.2) = true

def Cert.check (D : Cert) : Bool :=
  D.seed.ok && pubOK D.pub D.sp &&
  ((List.range D.rows.length).all fun k => (D.rows.getD k []).all fun r => psize D.pub r.1 == k + 1) &&
  (D.sched.all fun e => rowsOK D e.2) &&
  D.pats.Pairwise fun a b => seqSep D.forest.length a b = true

/-- One round: each width's rows times its trees give the new `P`, `Q` weights. -/
noncomputable def Cert.round (D : Cert) (t : ℝ) (tbs : List (List Tree)) (pq : ℕ → ℝ × ℝ) : ℕ → ℝ × ℝ
  | 0 => (0, 0)
  | k + 1 =>
    let ws := (tbs.getD k []).map (treeW D.seed D.yz t pq .main)
    (((D.rows.getD k []).map fun r =>
        (pcw D.seed D.pub t r.1 (true, true) + pcw D.seed D.pub t r.1 (true, false)) * seqW ws r.2).sum,
      ((D.rows.getD k []).map fun r =>
        (pcw D.seed D.pub t r.1 (false, true) + pcw D.seed D.pub t r.1 (false, false)) * seqW ws r.2).sum)

/-- The list weights after all rounds. -/
noncomputable def Cert.lists (D : Cert) (t : ℝ) : ℕ → ℝ × ℝ :=
  D.tables.foldl (fun pq tbs => D.round t tbs pq) (p0 D.seed t)

/-- The final weight: the patterns over the final forest. -/
noncomputable def Cert.weight (D : Cert) (t : ℝ) : ℝ :=
  (D.pats.map (seqW (D.forest.map (treeW D.seed D.yz t (D.lists t) .main)))).sum

section sound
variable {D : Cert} (hD : D.check = true)
include hD

theorem Cert.check_parts : D.seed.ok = true ∧ pubOK D.pub D.sp = true ∧
    (∀ k < D.rows.length, ∀ r ∈ D.rows.getD k [], psize D.pub r.1 = k + 1) ∧
    (∀ e ∈ D.sched, rowsOK D e.2 = true) ∧ D.pats.Pairwise fun a b => seqSep D.forest.length a b = true := by
  unfold Cert.check at hD
  simp only [Bool.and_eq_true, List.all_eq_true, List.mem_range, beq_iff_eq, decide_eq_true_eq] at hD
  exact ⟨hD.1.1.1.1, hD.1.1.1.2, hD.1.1.2, hD.1.2, hD.2⟩

theorem Cert.round_ok {t : ℝ} {tbs : List (List Tree)} (htb : tbs ∈ D.tables) {pq : ℕ → ℝ × ℝ}
    (hpq : ∀ k, PrevOK D.seed.cls k t (pq k).1 (pq k).2) :
    ∀ k, PrevOK D.seed.cls k t (D.round t tbs pq k).1 (D.round t tbs pq k).2 := by
  obtain ⟨hs, hp, hsz, hrows, -⟩ := D.check_parts hD
  intro k
  rcases k with _ | k
  · exact prev_empty
  · let ws := (tbs.getD k []).map (treeW D.seed D.yz t pq .main)
    have hws : SeqOK t ws := seq_ok fun w hw => by
      obtain ⟨T, -, rfl⟩ := List.mem_map.mp hw
      exact (tree_ok hs D.yz hpq T).1
    have hr : (D.rows.getD k []).Pairwise fun a b => ((fun u v => D.sp.contains (u, v)) a.1 b.1 ||
        seqSep ws.length a.2 b.2) = true := by
      obtain ⟨e, he, rfl⟩ : ∃ e ∈ D.sched, tbs = e.2 := by
        obtain ⟨e, he, h⟩ := List.mem_flatMap.mp htb
        exact ⟨e, he, (List.eq_of_mem_replicate h)⟩
      by_cases hk : k < D.rows.length
      · have := List.all_eq_true.mp (hrows e he) k (List.mem_range.mpr hk)
        simpa [ws] using this
      · rw [getD_big (by omega)]; exact List.Pairwise.nil
    have := round_step (mkPub hs hp (k + 1)) hws (D.rows.getD k []) hr
    have hw : ∀ r ∈ D.rows.getD k [], psize D.pub r.1 = k + 1 := by
      intro r hr'
      by_cases hk : k < D.rows.length
      · exact hsz k hk r hr'
      · rw [getD_big (by omega)] at hr'; simp at hr'
    have e1 : ((D.rows.getD k []).map fun r => pwWeight t ((mkPub hs hp (k + 1)).e r.1) * seqW ws r.2) =
        (D.rows.getD k []).map fun r =>
          (pcw D.seed D.pub t r.1 (true, true) + pcw D.seed D.pub t r.1 (true, false)) * seqW ws r.2 := by
      apply List.map_congr_left
      intro r hr'
      rw [← hw r hr', (mkPub_weight hs hp t r.1).1]
    have e2 : ((D.rows.getD k []).map fun r => pwWeight t ((mkPub hs hp (k + 1)).o r.1) * seqW ws r.2) =
        (D.rows.getD k []).map fun r =>
          (pcw D.seed D.pub t r.1 (false, true) + pcw D.seed D.pub t r.1 (false, false)) * seqW ws r.2 := by
      apply List.map_congr_left
      intro r hr'
      rw [← hw r hr', (mkPub_weight hs hp t r.1).2]
    rw [e1, e2] at this
    exact this

theorem Cert.lists_ok (t : ℝ) : ∀ k, PrevOK D.seed.cls k t (D.lists t k).1 (D.lists t k).2 := by
  obtain ⟨hs, -⟩ := D.check_parts hD
  unfold Cert.lists
  have : ∀ (l : List (List (List Tree))), (∀ tbs ∈ l, tbs ∈ D.tables) → ∀ pq : ℕ → ℝ × ℝ,
      (∀ k, PrevOK D.seed.cls k t (pq k).1 (pq k).2) →
      ∀ k, PrevOK D.seed.cls k t ((l.foldl (fun pq tbs => D.round t tbs pq) pq) k).1
        ((l.foldl (fun pq tbs => D.round t tbs pq) pq) k).2 := by
    intro l
    induction l with
    | nil => intro _ pq h; exact h
    | cons tbs l ih =>
      intro hl pq h
      exact ih (fun x hx => hl x (List.mem_cons_of_mem _ hx)) _
        (D.round_ok hD (hl tbs (List.mem_cons_self ..)) h)
  exact this _ (fun _ h => h) _ (p0_ok hs t)

/-- Soundness of the certificate format. -/
theorem Cert.sound {t : ℝ} (ht : 1 ≤ t) (hw : 1 < D.weight t) : t < shannonCapacityC7 := by
  obtain ⟨hs, -, -, -, hpats⟩ := D.check_parts hD
  have hseq : SeqOK t (D.forest.map (treeW D.seed D.yz t (D.lists t) .main)) := seq_ok fun w hw => by
    obtain ⟨T, -, rfl⟩ := List.mem_map.mp hw
    exact (tree_ok hs D.yz (D.lists_ok hD t) T).1
  refine final hseq ht D.pats ?_ hw
  simpa using hpats

end sound

end C7
#print axioms C7.Cert.sound
