import C7.Cert

/-! A downward-rounded integer evaluator for `Cert.weight`. Every real number of the recurrence is replaced by a
natural number at scale `U`, rounding down after each product, so the result is a proved lower bound for `U` times
the real weight. Running it is a computation; this file only proves the bound. -/

namespace C7
open C9aShannon Lab

set_option linter.unusedSectionVars false

/-- `a` is a lower bound for `x` at scale `U`. -/
def Lo (U a : ℕ) (x : ℝ) : Prop := (a : ℝ) ≤ U * x

variable {U : ℕ}

theorem Lo.add {a b : ℕ} {x y : ℝ} (h1 : Lo U a x) (h2 : Lo U b y) : Lo U (a + b) (x + y) := by
  unfold Lo at *; push_cast; linarith

theorem Lo.zero : Lo U 0 0 := by simp [Lo]

theorem Lo.one : Lo U U 1 := by simp [Lo]

theorem Lo.ite {p : Prop} [Decidable p] {a b : ℕ} {x y : ℝ} (h1 : Lo U a x) (h2 : Lo U b y) :
    Lo U (if p then a else b) (if p then x else y) := by
  split_ifs <;> assumption

/-- Product, rounded down. -/
def mulD (U a b : ℕ) : ℕ := a * b / U

theorem Lo.mul {a b : ℕ} {x y : ℝ} (h1 : Lo U a x) (h2 : Lo U b y) : Lo U (mulD U a b) (x * y) := by
  unfold Lo mulD at *
  rcases Nat.eq_zero_or_pos U with hU | hU
  · simp [hU]
  · have hU' : (0 : ℝ) < U := by exact_mod_cast hU
    have ha : (0 : ℝ) ≤ a := Nat.cast_nonneg _
    have hb : (0 : ℝ) ≤ b := Nat.cast_nonneg _
    have key : (a : ℝ) * b ≤ (U * x) * (U * y) := mul_le_mul h1 h2 hb (ha.trans h1)
    have hc : ((a * b / U : ℕ) : ℝ) ≤ ((a * b : ℕ) : ℝ) / U := Nat.cast_div_le
    calc ((a * b / U : ℕ) : ℝ) ≤ ((a * b : ℕ) : ℝ) / U := hc
      _ ≤ U * (x * y) := by
        rw [div_le_iff₀ hU']; push_cast; nlinarith [key]

theorem Lo.nmul (n : ℕ) {a : ℕ} {x : ℝ} (h : Lo U a x) : Lo U (n * a) (n * x) := by
  unfold Lo at *; push_cast
  have : (0 : ℝ) ≤ n := Nat.cast_nonneg _
  nlinarith

theorem Lo.sum {β : Type} {f : β → ℕ} {g : β → ℝ} : ∀ {l : List β}, (∀ x ∈ l, Lo U (f x) (g x)) →
    Lo U (l.map f).sum (l.map g).sum
  | [], _ => by simp [Lo]
  | x :: l, h => by
      simp only [List.map_cons, List.sum_cons]
      exact (h x (List.mem_cons_self ..)).add (Lo.sum fun y hy => h y (List.mem_cons_of_mem _ hy))

/-- `t⁻⁵` at `t = num / den`, rounded down. -/
def zN (U num den : ℕ) : ℕ := U * den ^ 5 / num ^ 5

theorem zN_lo {num den : ℕ} (hn : 0 < num) : Lo U (zN U num den) (((num : ℝ) / den)⁻¹ ^ 5) := by
  unfold Lo zN
  have hc : ((U * den ^ 5 / num ^ 5 : ℕ) : ℝ) ≤ ((U * den ^ 5 : ℕ) : ℝ) / ((num ^ 5 : ℕ) : ℝ) := Nat.cast_div_le
  refine hc.trans (le_of_eq ?_)
  push_cast
  rw [inv_div, div_pow]
  ring

/-! Tables of labels, so a tree's values are computed once. -/

def labIdx : Lab → ℕ
  | .N => 0 | .A => 1 | .D => 2 | .B => 3 | .H => 4 | .V => 5 | .T => 6 | .I => 7 | .G => 8 | .X => 9 | .L => 10
  | .R => 11 | .J => 12 | .K => 13 | .Y => 14 | .Z => 15 | .W => 16 | .P => 17 | .Q => 18 | .free => 19

/-- Evaluate `f` once on every label. -/
def memo (f : Lab → ℕ) : Lab → ℕ :=
  let v := allLab.map f
  fun a => v.getD (labIdx a) 0

theorem memo_eq (f : Lab → ℕ) : memo f = f := by
  funext a; cases a <;> rfl

/-- Evaluate `f` once below `K`. -/
def memoK (K : ℕ) (f : ℕ → ℕ × ℕ) : ℕ → ℕ × ℕ :=
  let v := (List.range K).map f
  fun k => if k < K then v.getD k (0, 0) else f k

theorem memoK_eq (K : ℕ) (f : ℕ → ℕ × ℕ) : memoK K f = f := by
  funext k
  unfold memoK
  split_ifs with h
  · simp [List.getD_eq_getElem?_getD, h]
  · rfl

/-! The integer recurrence, mirroring `Cert.weight`. -/

def tblN (U : ℕ) (T : Table) (u v : Lab → ℕ) (a : Lab) : ℕ := ((T a).map fun x => mulD U (u x.1) (v x.2)).sum

def extN (U : ℕ) (w : Lab → ℕ) (p q : ℕ) : Lab → ℕ
  | .P => p | .Q => q | .free => U | a => w a

def seedN (s : Seed) (z : ℕ) (o : Bool) (a : Lab) : ℕ := ((s.orient o).lab a).length * z

def freeN (U : ℕ) (w : Lab → ℕ) (a : Lab) : ℕ := if a = Lab.free then U else w a

def treeN (U : ℕ) (s : Seed) (yz z : ℕ) (pq : ℕ → ℕ × ℕ) : Side → Tree → Lab → ℕ
  | _, .leaf o => seedN s z o
  | .main, .two l r => memo (tblN U join (freeN U (treeN U s yz z pq .main l)) (treeN U s yz z pq .main r))
  | .main, .four l r i j => memo (tblN U (call i j (i && decide (yz < l.width)))
      (extN U (treeN U s yz z pq .spine l) (pq l.width).1 (pq l.width).2) (treeN U s yz z pq .main r))
  | .spine, .four l r i j => memo (tblN U (spine i j (i && decide (yz < l.width)))
      (extN U (treeN U s yz z pq .spine l) (pq l.width).1 (pq l.width).2) (treeN U s yz z pq .plain r))
  | .plain, .four l r false false => memo (tblN U std (treeN U s yz z pq .plain l) (treeN U s yz z pq .plain r))
  | _, _ => fun _ => 0

def seqN (U : ℕ) : List (Lab → ℕ) → List Lab → ℕ
  | [], _ => U
  | w :: ws, a :: s => mulD U (if a = free then U else w a) (seqN U ws s)
  | _ :: ws, [] => seqN U ws []

def clIdx : Cl → ℕ
  | (false, false) => 0 | (false, true) => 1 | (true, false) => 2 | (true, true) => 3

theorem allCl_getD {f : Cl → ℕ} (c : Cl) : (allCl.map f).getD (clIdx c) 0 = f c := by
  rcases c with ⟨_ | _, _ | _⟩ <;> rfl

/-- Class weights of one node from the table of earlier nodes. -/
def pentry (U : ℕ) (s : Seed) (pub : List PNode) (z n : ℕ) (tab : List (List ℕ)) : List ℕ :=
  let cz : ℤ → Cl → ℕ := fun y d => if y < 0 then (if d = (true, true) then U else 0) else
    if y.toNat < n then (tab.getD y.toNat []).getD (clIdx d) 0 else 0
  match pub[n]? with
  | some (.leaf ws) => allCl.map fun c => (ws.filter fun x => leafCl s x == c).length * z
  | some (.prod ts) => allCl.map fun c =>
      (ts.map fun x => ((pairsFor c).map fun p => mulD U (cz x.1 p.1) (cz x.2 p.2)).sum).sum
  | none => allCl.map fun _ => 0

def ptab (U : ℕ) (s : Seed) (pub : List PNode) (z : ℕ) : ℕ → List (List ℕ)
  | 0 => []
  | n + 1 => ptab U s pub z n ++ [pentry U s pub z n (ptab U s pub z n)]

theorem ptab_length (s : Seed) (pub : List PNode) (z : ℕ) : ∀ n, (ptab U s pub z n).length = n
  | 0 => rfl
  | n + 1 => by simp [ptab, ptab_length s pub z n]

theorem ptab_getD (s : Seed) (pub : List PNode) (z : ℕ) {m n : ℕ} (h : m < n) :
    (ptab U s pub z n).getD m [] = pentry U s pub z m (ptab U s pub z m) := by
  induction n with
  | zero => omega
  | succ n ih =>
    simp only [ptab, List.getD_eq_getElem?_getD]
    rcases Nat.lt_succ_iff_lt_or_eq.mp h with h' | rfl
    · rw [List.getElem?_append_left (by rw [ptab_length]; exact h')]
      rw [← List.getD_eq_getElem?_getD, ih h']
    · rw [List.getElem?_append_right (by rw [ptab_length]), ptab_length]; simp

theorem pentry_lo (s : Seed) (pub : List PNode) {t : ℝ} {z : ℕ} (hz : Lo U z ((t⁻¹) ^ 5)) :
    ∀ n c, Lo U ((pentry U s pub z n (ptab U s pub z n)).getD (clIdx c) 0) (pcw s pub t n c) := by
  intro n
  induction n using Nat.strong_induction_on with
  | _ n ih =>
    intro c
    have cz : ∀ (y : ℤ) (d : Cl), Lo U (if y < 0 then (if d = (true, true) then U else 0) else
        if y.toNat < n then ((ptab U s pub z n).getD y.toNat []).getD (clIdx d) 0 else 0)
        (if y < 0 then (if d = (true, true) then 1 else 0) else
          if h : y.toNat < n then pcw s pub t y.toNat d else 0) := by
      intro y d
      by_cases h0 : y < 0
      · rw [if_pos h0, if_pos h0]; exact Lo.ite Lo.one Lo.zero
      · rw [if_neg h0, if_neg h0]
        by_cases h1 : y.toNat < n
        · rw [if_pos h1, dif_pos h1, ptab_getD s pub z h1]; exact ih _ h1 d
        · rw [if_neg h1, dif_neg h1]; exact Lo.zero
    unfold pentry
    rw [pcw]
    rcases h : pub[n]? with _ | ⟨ws | ts⟩
    · simp only [allCl_getD]; exact Lo.zero
    · simp only [allCl_getD]
      exact Lo.nmul _ hz
    · simp only [allCl_getD]
      exact Lo.sum fun x _ => Lo.sum fun p _ => (cz x.1 p.1).mul (cz x.2 p.2)

/-- Public class weights, looked up from the finished table. -/
def pubN (tab : List (List ℕ)) (u : ℕ) (c : Cl) : ℕ := (tab.getD u []).getD (clIdx c) 0

theorem pubN_lo (s : Seed) (pub : List PNode) {t : ℝ} {z : ℕ} (hz : Lo U z ((t⁻¹) ^ 5)) (u : ℕ) (c : Cl) :
    Lo U (pubN (ptab U s pub z pub.length) u c) (pcw s pub t u c) := by
  unfold pubN
  by_cases hu : u < pub.length
  · rw [ptab_getD s pub z hu]; exact pentry_lo s pub hz u c
  · rw [getD_big (l := ptab U s pub z pub.length) (by rw [ptab_length]; omega)]
    rw [pcw, List.getElem?_eq_none (by omega)]
    simp only [List.getD_nil]
    exact Lo.zero

def combN (U : ℕ) (s : Seed) (z : ℕ) : ℕ → Lab → ℕ
  | 0 => seedN s z false
  | k + 1 => memo (tblN U std (combN U s z k) (seedN s z false))

def p0N (U : ℕ) (s : Seed) (z : ℕ) : ℕ → ℕ × ℕ
  | 0 => (0, 0)
  | k + 1 => (combN U s z k .N, combN U s z k .A + combN U s z k .D)

def Cert.roundN (D : Cert) (U z : ℕ) (tab : List (List ℕ)) (tbs : List (List Tree)) (pq : ℕ → ℕ × ℕ) : ℕ → ℕ × ℕ
  | 0 => (0, 0)
  | k + 1 =>
    let ws := (tbs.getD k []).map (treeN U D.seed D.yz z pq .main)
    (((D.rows.getD k []).map fun r => mulD U (pubN tab r.1 (true, true) + pubN tab r.1 (true, false))
        (seqN U ws r.2)).sum,
      ((D.rows.getD k []).map fun r => mulD U (pubN tab r.1 (false, true) + pubN tab r.1 (false, false))
        (seqN U ws r.2)).sum)

def Cert.listsN (D : Cert) (U z : ℕ) : ℕ → ℕ × ℕ :=
  let tab := ptab U D.seed D.pub z D.pub.length
  let K := D.rows.length + 1
  D.tables.foldl (fun pq tbs => memoK K (D.roundN U z tab tbs pq)) (memoK K (p0N U D.seed z))

/-- The integer lower estimate of `U` times the weight at `t = num / den`. -/
def Cert.weightN (D : Cert) (U num den : ℕ) : ℕ :=
  let z := zN U num den
  let pq := D.listsN U z
  (D.pats.map (seqN U (D.forest.map (treeN U D.seed D.yz z pq .main)))).sum

/-! The bound. -/

section lo
variable {s : Seed} {yz z : ℕ} {t : ℝ} (hz : Lo U z ((t⁻¹) ^ 5))
include hz

/-- Lower bounds for every label. -/
def LoL (U : ℕ) (u : Lab → ℕ) (w : Lab → ℝ) : Prop := ∀ a, Lo U (u a) (w a)

theorem seedN_lo (o : Bool) : LoL U (seedN s z o) (s.w o t) := fun _ => Lo.nmul _ hz

omit hz in
theorem tblN_lo {T : Table} {u v : Lab → ℕ} {x y : Lab → ℝ} (h1 : LoL U u x) (h2 : LoL U v y) :
    LoL U (memo (tblN U T u v)) (tblW T x y) := by
  rw [memo_eq]; intro a; exact Lo.sum fun p _ => (h1 p.1).mul (h2 p.2)

omit hz in
theorem extN_lo {u : Lab → ℕ} {w : Lab → ℝ} {p q : ℕ} {p' q' : ℝ} (h : LoL U u w) (hp : Lo U p p')
    (hq : Lo U q q') : LoL U (extN U u p q) (extW w p' q') := by
  intro a
  cases a
  case P => exact hp
  case Q => exact hq
  case free => exact Lo.one
  all_goals exact h _

omit hz in
theorem freeN_lo {u : Lab → ℕ} {w : Lab → ℝ} (h : LoL U u w) : LoL U (freeN U u) (freeX w) := by
  intro a
  by_cases ha : a = Lab.free
  · simp only [freeN, freeX, if_pos ha]; exact Lo.one
  · simp only [freeN, freeX, if_neg ha]; exact h a

theorem treeN_lo {pq : ℕ → ℕ × ℕ} {pr : ℕ → ℝ × ℝ} (hpq : ∀ k, Lo U (pq k).1 (pr k).1 ∧ Lo U (pq k).2 (pr k).2) :
    ∀ (side : Side) (T : Tree), LoL U (treeN U s yz z pq side T) (treeW s yz t pr side T)
  | _, .leaf o => seedN_lo hz o
  | .main, .two l r => tblN_lo (freeN_lo (treeN_lo hpq .main l)) (treeN_lo hpq .main r)
  | .main, .four l r i j => tblN_lo (extN_lo (treeN_lo hpq .spine l) (hpq _).1 (hpq _).2) (treeN_lo hpq .main r)
  | .spine, .four l r i j => tblN_lo (extN_lo (treeN_lo hpq .spine l) (hpq _).1 (hpq _).2) (treeN_lo hpq .plain r)
  | .plain, .four l r false false => tblN_lo (treeN_lo hpq .plain l) (treeN_lo hpq .plain r)
  | .plain, .four _ _ false true => fun _ => Lo.zero
  | .plain, .four _ _ true _ => fun _ => Lo.zero
  | .spine, .two _ _ => fun _ => Lo.zero
  | .plain, .two _ _ => fun _ => Lo.zero

omit hz in
theorem seqN_lo : ∀ {ws : List (Lab → ℕ)} {vs : List (Lab → ℝ)}, List.Forall₂ (LoL U) ws vs →
    ∀ s, Lo U (seqN U ws s) (seqW vs s)
  | [], [], .nil, _ => Lo.one
  | w :: ws, v :: vs, .cons h hs, a :: s => (Lo.ite Lo.one (h a)).mul (seqN_lo hs s)
  | w :: ws, v :: vs, .cons _ hs, [] => seqN_lo hs []

omit hz in
theorem forall₂_map {β : Type} {f : β → Lab → ℕ} {g : β → Lab → ℝ} (h : ∀ x, LoL U (f x) (g x)) :
    ∀ l : List β, List.Forall₂ (LoL U) (l.map f) (l.map g)
  | [] => .nil
  | x :: l => .cons (h x) (forall₂_map h l)

theorem combN_lo : ∀ k, LoL U (combN U s z k) (combW s t k)
  | 0 => seedN_lo hz false
  | k + 1 => tblN_lo (combN_lo k) (seedN_lo hz false)

theorem p0N_lo : ∀ k, Lo U (p0N U s z k).1 (p0 s t k).1 ∧ Lo U (p0N U s z k).2 (p0 s t k).2
  | 0 => ⟨Lo.zero, Lo.zero⟩
  | k + 1 => ⟨combN_lo hz k _, (combN_lo hz k _).add (combN_lo hz k _)⟩

end lo

theorem Cert.roundN_lo (D : Cert) {z : ℕ} {t : ℝ} (hz : Lo U z ((t⁻¹) ^ 5)) (tbs : List (List Tree))
    {pq : ℕ → ℕ × ℕ} {pr : ℕ → ℝ × ℝ} (hpq : ∀ k, Lo U (pq k).1 (pr k).1 ∧ Lo U (pq k).2 (pr k).2) (k : ℕ) :
    Lo U (D.roundN U z (ptab U D.seed D.pub z D.pub.length) tbs pq k).1 (D.round t tbs pr k).1 ∧
      Lo U (D.roundN U z (ptab U D.seed D.pub z D.pub.length) tbs pq k).2 (D.round t tbs pr k).2 := by
  rcases k with _ | k
  · exact ⟨Lo.zero, Lo.zero⟩
  · have hw := forall₂_map (treeN_lo (yz := D.yz) (s := D.seed) hz hpq .main) (tbs.getD k [])
    constructor
    · exact Lo.sum fun r _ => (((pubN_lo D.seed D.pub hz r.1 _).add (pubN_lo D.seed D.pub hz r.1 _))).mul
        (seqN_lo hw r.2)
    · exact Lo.sum fun r _ => (((pubN_lo D.seed D.pub hz r.1 _).add (pubN_lo D.seed D.pub hz r.1 _))).mul
        (seqN_lo hw r.2)

theorem Cert.weightN_lo (D : Cert) {num den : ℕ} (hn : 0 < num) :
    Lo U (D.weightN U num den) (D.weight ((num : ℝ) / den)) := by
  have hz := zN_lo (U := U) (den := den) hn
  unfold Cert.weightN Cert.weight Cert.listsN Cert.lists
  simp only [memoK_eq]
  have : ∀ (l : List (List (List Tree))) (pq : ℕ → ℕ × ℕ) (pr : ℕ → ℝ × ℝ),
      (∀ k, Lo U (pq k).1 (pr k).1 ∧ Lo U (pq k).2 (pr k).2) →
      ∀ k, Lo U ((l.foldl (fun pq tbs => D.roundN U (zN U num den)
          (ptab U D.seed D.pub (zN U num den) D.pub.length) tbs pq) pq) k).1
          ((l.foldl (fun pq tbs => D.round ((num : ℝ) / den) tbs pq) pr) k).1 ∧
        Lo U ((l.foldl (fun pq tbs => D.roundN U (zN U num den)
          (ptab U D.seed D.pub (zN U num den) D.pub.length) tbs pq) pq) k).2
          ((l.foldl (fun pq tbs => D.round ((num : ℝ) / den) tbs pq) pr) k).2 := by
    intro l
    induction l with
    | nil => intro pq pr h; exact h
    | cons tbs l ih => intro pq pr h; exact ih _ _ (D.roundN_lo hz tbs h)
  have hl := this D.tables _ _ (p0N_lo (s := D.seed) hz)
  exact Lo.sum fun p _ => seqN_lo (forall₂_map (treeN_lo (yz := D.yz) (s := D.seed) hz hl .main) D.forest) p

/-- The bound from a passing check and an integer estimate above `U`. -/
theorem Cert.bound {D : Cert} (hD : D.check = true) (hU : 0 < U) {num den : ℕ} (hn : 0 < num) (hle : den ≤ num)
    (hd : 0 < den) (hw : U < D.weightN U num den) : ((num : ℝ) / den) < shannonCapacityC7 := by
  have hlo := D.weightN_lo (U := U) (den := den) hn
  unfold Lo at hlo
  have hU' : (0 : ℝ) < U := by exact_mod_cast hU
  have h1 : (U : ℝ) < U * D.weight ((num : ℝ) / den) := lt_of_lt_of_le (by exact_mod_cast hw) hlo
  have h2 : 1 < D.weight ((num : ℝ) / den) := by nlinarith
  refine D.sound hD ?_ h2
  rw [le_div_iff₀ (by exact_mod_cast hd), one_mul]
  exact_mod_cast hle

/-! Fast evaluation. Compiled code may recompute a closure on every call, so `memo` and `memoK` do not share work.
`weightF` keeps every intermediate value as a list, never as a function, and is proved equal to `weightN`. -/

def look (v : List ℕ) (a : Lab) : ℕ := v.getD (labIdx a) 0
def vec (f : Lab → ℕ) : List ℕ := allLab.map f

theorem look_vec (f : Lab → ℕ) : look (vec f) = f := by
  funext a; cases a <;> rfl

theorem look_nil : look [] = fun _ => 0 := by
  funext a; simp [look]

def treeV (U : ℕ) (s : Seed) (yz z : ℕ) (pq : ℕ → ℕ × ℕ) : Side → Tree → List ℕ
  | _, .leaf o => vec (seedN s z o)
  | .main, .two l r =>
      vec (tblN U join (freeN U (look (treeV U s yz z pq .main l))) (look (treeV U s yz z pq .main r)))
  | .main, .four l r i j => vec (tblN U (call i j (i && decide (yz < l.width)))
      (extN U (look (treeV U s yz z pq .spine l)) (pq l.width).1 (pq l.width).2) (look (treeV U s yz z pq .main r)))
  | .spine, .four l r i j => vec (tblN U (spine i j (i && decide (yz < l.width)))
      (extN U (look (treeV U s yz z pq .spine l)) (pq l.width).1 (pq l.width).2) (look (treeV U s yz z pq .plain r)))
  | .plain, .four l r false false =>
      vec (tblN U std (look (treeV U s yz z pq .plain l)) (look (treeV U s yz z pq .plain r)))
  | _, _ => []

theorem treeV_eq (U : ℕ) (s : Seed) (yz z : ℕ) (pq : ℕ → ℕ × ℕ) (T : Tree) :
    ∀ side, look (treeV U s yz z pq side T) = treeN U s yz z pq side T := by
  induction T with
  | leaf o => intro side; cases side <;> simp only [treeV, treeN, look_vec]
  | two l r ihl ihr =>
    intro side; cases side
    · simp only [treeV, treeN, look_vec, memo_eq, ihl, ihr]
    all_goals (simp only [treeV, treeN, look_nil])
  | four l r i j ihl ihr =>
    intro side; cases side
    · simp only [treeV, treeN, look_vec, memo_eq, ihl, ihr]
    · simp only [treeV, treeN, look_vec, memo_eq, ihl, ihr]
    · cases i <;> cases j
      · simp only [treeV, treeN, look_vec, memo_eq, ihl, ihr]
      all_goals (simp only [treeV, treeN, look_nil])

def combV (U : ℕ) (s : Seed) (z : ℕ) : ℕ → List ℕ
  | 0 => vec (seedN s z false)
  | k + 1 => vec (tblN U std (look (combV U s z k)) (seedN s z false))

theorem combV_eq (U : ℕ) (s : Seed) (z : ℕ) : ∀ k, look (combV U s z k) = combN U s z k
  | 0 => by simp only [combV, combN, look_vec]
  | k + 1 => by simp only [combV, combN, look_vec, memo_eq, combV_eq U s z k]

def p0F (U : ℕ) (s : Seed) (z : ℕ) : ℕ → ℕ × ℕ
  | 0 => (0, 0)
  | k + 1 => let c := look (combV U s z k); (c .N, c .A + c .D)

theorem p0F_eq (U : ℕ) (s : Seed) (z : ℕ) : p0F U s z = p0N U s z := by
  funext k; cases k <;> simp only [p0F, p0N, combV_eq]

def Cert.roundF (D : Cert) (U z : ℕ) (tab : List (List ℕ)) (tbs : List (List Tree)) (pq : ℕ → ℕ × ℕ) :
    ℕ → ℕ × ℕ
  | 0 => (0, 0)
  | k + 1 =>
    let ws := ((tbs.getD k []).map (treeV U D.seed D.yz z pq .main)).map look
    (((D.rows.getD k []).map fun r => mulD U (pubN tab r.1 (true, true) + pubN tab r.1 (true, false))
        (seqN U ws r.2)).sum,
      ((D.rows.getD k []).map fun r => mulD U (pubN tab r.1 (false, true) + pubN tab r.1 (false, false))
        (seqN U ws r.2)).sum)

theorem look_treeV (U : ℕ) (s : Seed) (yz z : ℕ) (pq : ℕ → ℕ × ℕ) (side : Side) :
    look ∘ treeV U s yz z pq side = treeN U s yz z pq side :=
  funext fun T => treeV_eq U s yz z pq T side

theorem Cert.roundF_eq (D : Cert) (U z : ℕ) (tab : List (List ℕ)) (tbs : List (List Tree)) (pq : ℕ → ℕ × ℕ) :
    D.roundF U z tab tbs pq = D.roundN U z tab tbs pq := by
  funext k; cases k with
  | zero => rfl
  | succ k => simp only [Cert.roundF, Cert.roundN, List.map_map, look_treeV]

/-- Lookup in a stored table, falling back to the function past its end. -/
def lkF (v : List (ℕ × ℕ)) (f : ℕ → ℕ × ℕ) (k : ℕ) : ℕ × ℕ := if k < v.length then v.getD k (0, 0) else f k

theorem lkF_eq (K : ℕ) (f : ℕ → ℕ × ℕ) : lkF ((List.range K).map f) f = f := by
  funext k
  unfold lkF
  split_ifs with h
  · simp at h; simp [List.getD_eq_getElem?_getD, h]
  · rfl

def Cert.stepF (D : Cert) (U z : ℕ) (tab : List (List ℕ)) (K : ℕ) (st : List (ℕ × ℕ) × (ℕ → ℕ × ℕ))
    (tbs : List (List Tree)) : List (ℕ × ℕ) × (ℕ → ℕ × ℕ) :=
  let f := D.roundF U z tab tbs (lkF st.1 st.2)
  ((List.range K).map f, f)

def Cert.listsSt (D : Cert) (U z : ℕ) : List (ℕ × ℕ) × (ℕ → ℕ × ℕ) :=
  let tab := ptab U D.seed D.pub z D.pub.length
  let K := D.rows.length + 1
  let f0 := p0F U D.seed z
  D.tables.foldl (D.stepF U z tab K) ((List.range K).map f0, f0)

/-- Fast integer estimate, equal to `weightN`. -/
def Cert.weightF (D : Cert) (U num den : ℕ) : ℕ :=
  let z := zN U num den
  let st := D.listsSt U z
  let pq := lkF st.1 st.2
  let fs := (D.forest.map (treeV U D.seed D.yz z pq .main)).map look
  (D.pats.map (seqN U fs)).sum

theorem Cert.foldF (D : Cert) (U z : ℕ) (tab : List (List ℕ)) (K : ℕ) :
    ∀ (l : List (List (List Tree))) (st : List (ℕ × ℕ) × (ℕ → ℕ × ℕ)) (g : ℕ → ℕ × ℕ), lkF st.1 st.2 = g →
      lkF (l.foldl (D.stepF U z tab K) st).1 (l.foldl (D.stepF U z tab K) st).2 =
        l.foldl (fun pq tbs => memoK K (D.roundN U z tab tbs pq)) g
  | [], _, _, h => h
  | tbs :: l, st, g, h => by
    simp only [List.foldl_cons]
    apply Cert.foldF D U z tab K l
    simp only [Cert.stepF, lkF_eq, memoK_eq, h, Cert.roundF_eq]

theorem Cert.weightF_eq (D : Cert) (U num den : ℕ) : D.weightF U num den = D.weightN U num den := by
  have hl : lkF (D.listsSt U (zN U num den)).1 (D.listsSt U (zN U num den)).2 = D.listsN U (zN U num den) := by
    unfold Cert.listsSt Cert.listsN
    apply Cert.foldF
    simp only [lkF_eq, memoK_eq, p0F_eq]
  unfold Cert.weightF Cert.weightN
  simp only [hl, List.map_map, look_treeV]

/-- The bound, using the fast estimate. -/
theorem Cert.boundF {D : Cert} (hD : D.check = true) (hU : 0 < U) {num den : ℕ} (hn : 0 < num) (hle : den ≤ num)
    (hd : 0 < den) (hw : U < D.weightF U num den) : ((num : ℝ) / den) < shannonCapacityC7 :=
  Cert.bound hD hU hn hle hd (D.weightF_eq U num den ▸ hw)

end C7
#print axioms C7.Cert.bound
#print axioms C7.Cert.boundF
