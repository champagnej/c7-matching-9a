import C7.Node

/-! The label tables of the construction, as in `iter_check.py`, and the finite check that every rule keeps
the required separations. `Fam S ι` is a labelled system of partial codes in which related labels separate. -/

namespace C7
open C9aShannon

inductive Lab | N | A | D | B | H | V | T | I | G | X | L | R | J | K | Y | Z | W | P | Q | free
  deriving DecidableEq, Repr
open Lab

def allLab : List Lab := [N, A, D, B, H, V, T, I, G, X, L, R, J, K, Y, Z, W, P, Q, free]
theorem mem_allLab (a : Lab) : a ∈ allLab := by cases a <;> decide

def both (l : List (Lab × Lab)) (a b : Lab) : Bool := l.contains (a, b) || l.contains (b, a)
/-- Separations among ordinary labels. -/
def plain : Lab → Lab → Bool := both [(B,H),(B,V),(N,H),(N,V),(N,A),(N,D),(A,D),(A,H),(D,V)]
/-- Separations among the extended labels. -/
def full : Lab → Lab → Bool := both
  [(B,H),(B,V),(T,H),(T,V),(T,I),(T,G),(I,G),(I,H),(G,V),(I,X),(X,V),(J,H),(K,V),(J,G),(K,I),(J,K),(L,H),(L,R),
   (L,I),(L,V),(R,I),(R,V),(G,L),(J,R),(K,L),(Y,H),(Y,K),(Y,R),(Y,Z),(Y,W),(Z,H),(Z,V),(Z,K),(Z,R),(W,V)]
def orRel (r s : Lab → Lab → Bool) (a b : Lab) : Bool := r a b || s a b
/-- Left operand at a node with calls: ordinary and extended labels, and the two lists `P`, `Q`. -/
def callRel : Lab → Lab → Bool := orRel (orRel full plain) (both [(P,Q),(Q,N)])

abbrev Table := Lab → List (Lab × Lab)
/-- Ordinary node. -/
def std : Table
  | B => [(B,B),(H,D),(V,A),(D,V),(A,H)] | H => [(H,N),(N,V)] | V => [(V,N),(N,H)]
  | N => [(N,N),(A,A),(A,D),(D,A),(D,D)] | A => [(A,N),(N,D)] | D => [(D,N),(N,A)] | _ => []
/-- Node with calls. `i`, `j` switch the two calls on, `r` the renewed rule for `Y`, `Z`. -/
def call (i j r : Bool) : Table :=
  let p := if i then [(P,G)] else [(N,G)]
  let q := if i then [(Q,G)] else [(A,G),(D,G)]
  let u := if j then [(P,I)] else [(N,I)]
  let v := if j then [(Q,I)] else [(A,I),(D,I)]
  let y := (Y,T) :: if r then [(P,G)] else [(N,G)]
  let z := (Z,T) :: if r then [(Q,G)] else [(A,G),(D,G)]
  fun
  | B => [(B,B),(H,G),(V,I),(D,V),(A,H)] | H => [(H,T),(N,V)] | V => [(V,T),(N,H)]
  | I => (I,T) :: p | G => (G,T) :: u | T => (T,T) :: q ++ v | X => (X,T) :: q ++ [(free,I)]
  | L => (L,T) :: q | R => [(R,T),(free,I)] | J => [(J,T),(free,G)] | K => [(K,T),(free,I)]
  | Y => y | Z => z | W => z ++ [(K,T),(free,I)] | _ => []
/-- Ordinary letters read as extended ones. -/
def up : Lab → Lab | N => T | A => I | D => G | x => x
/-- Extended letters read as ordinary ones. -/
def down : Lab → Lab | T => N | I => A | G => D | x => x
/-- Node without calls: ordinary left letters are replaced by `T`, `I`, `G`. -/
def join : Table := fun a => (call false false false a).map fun x => (up x.1, x.2)
/-- Left-spine node: an ordinary right operand, extended and ordinary outputs together. -/
def spine (i j r : Bool) : Table
  | N => std N | A => std A | D => std D | a => (call i j r a).map fun x => (x.1, down x.2)

/-- Every product list is internally safe, and related outputs are safe against each other. -/
def lawful (t : Table) (A B C : Lab → Lab → Bool) : Bool :=
  allLab.all fun a => (t a).all fun x => (t a).all (fun y => x == y || safe A B x y) &&
    allLab.all fun b => !C a b || (t b).all fun y => safe A B x y

theorem std_lawful : lawful std plain plain plain = true := by decide
theorem join_lawful : lawful join full full full = true := by decide
theorem call_lawful : ∀ i j r, lawful (call i j r) callRel full full = true := by decide
theorem spine_lawful : ∀ i j r, lawful (spine i j r) callRel plain (orRel full plain) = true := by decide
theorem nodup_tables : (∀ a, (std a).Nodup ∧ (join a).Nodup) ∧
    ∀ i j r a, (call i j r a).Nodup ∧ (spine i j r a).Nodup := by
  constructor
  · intro a; cases a <;> decide
  · intro i j r a; cases i <;> cases j <;> cases r <;> cases a <;> decide

/-- A labelled system of partial codes in which related labels separate. -/
structure Fam (S : Lab → Lab → Bool) (ι : Type) [Fintype ι] where
  fam : Lab → Finset (PartialWord ι)
  code : ∀ a, IsPartialCode (fam a)
  sep : ∀ a b, S a b = true → Sep (fam a) (fam b)

variable {ι κ : Type} [Fintype ι] [Fintype κ] [DecidableEq ι] [DecidableEq κ]
variable {A B C : Lab → Lab → Bool}

theorem lawful_sep {t : Table} (h : lawful t A B C = true) {a b : Lab} (hab : C a b = true) :
    ∀ x ∈ t a, ∀ y ∈ t b, safe A B x y = true := by
  intro x hx y hy
  have h1 := List.all_eq_true.mp (List.all_eq_true.mp h a (mem_allLab a)) x hx
  have h2 := List.all_eq_true.mp ((Bool.and_eq_true _ _).mp h1).2 b (mem_allLab b)
  rw [hab, Bool.not_true, Bool.false_or] at h2
  exact List.all_eq_true.mp h2 y hy

theorem lawful_code {t : Table} (h : lawful t A B C = true) (a : Lab) :
    ∀ x ∈ t a, ∀ y ∈ t a, x ≠ y → safe A B x y = true := by
  intro x hx y hy hne
  have h1 := List.all_eq_true.mp (List.all_eq_true.mp h a (mem_allLab a)) x hx
  have h2 := List.all_eq_true.mp ((Bool.and_eq_true _ _).mp h1).1 y hy
  simpa [hne] using h2

/-- One tree node. -/
def node (t : Table) (h : lawful t A B C = true) (F : Fam A ι) (E : Fam B κ) : Fam C (ι ⊕ κ) where
  fam a := out F.fam E.fam (t a)
  code a := out_code F.sep E.sep F.code E.code (lawful_code h a)
  sep _ _ hab := out_sep F.sep E.sep (lawful_sep h hab)

theorem node_weight (t : Table) (h : lawful t A B C = true) (F : Fam A ι) (E : Fam B κ) (a : Lab)
    (nd : (t a).Nodup) (q : ℝ) :
    pwWeight q ((node t h F E).fam a) =
      ((t a).map fun x => pwWeight q (F.fam x.1) * pwWeight q (E.fam x.2)).sum :=
  out_weight F.sep E.sep F.code E.code nd (lawful_code h a) q

end C7
#print axioms C7.node
#print axioms C7.node_weight
#print axioms C7.spine_lawful
