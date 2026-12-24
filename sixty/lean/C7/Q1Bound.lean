import C7.Q1Check
import C7.Bound

/-! The q1 weight estimate at the cutoff 32588576710968 / 10^13. The integer evaluation is run by `native_decide`, so
`q1_weight` trusts the Lean compiler (axiom `Lean.ofReduceBool`), like `q1_check`. The step from both to the capacity
bound (`Cert.boundF`, via `weightF = weightN` and `Cert.bound`) is kernel-checked with the standard axioms only. -/

namespace C7

-- Excess of the downward-rounded weight over 1, in units of 10^-60 (must be positive).
#eval (q1.weightF (10 ^ 60) 32588576710968 (10 ^ 13) : Int) - 10 ^ 60

theorem q1_weight : 10 ^ 60 < q1.weightF (10 ^ 60) 32588576710968 (10 ^ 13) := by native_decide

theorem q1_bound : (32588576710968 / 10 ^ 13 : ℝ) < C9aShannon.shannonCapacityC7 := by
  have h := Cert.boundF q1_check (by norm_num) (by norm_num) (by norm_num) (by norm_num) q1_weight
  convert h using 1
  norm_num

end C7
#print axioms C7.q1_check
#print axioms C7.q1_weight
#print axioms C7.q1_bound
