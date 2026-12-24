import C7.Q1Data

/-! The q1 data passes the certificate check. This is a computation, run by `native_decide`, so it trusts the Lean
compiler and adds the axiom `Lean.ofReduceBool`. The soundness theorem `Cert.sound` itself does not. -/

namespace C7

theorem q1_check : q1.check = true := by native_decide

end C7
#print axioms C7.q1_check
