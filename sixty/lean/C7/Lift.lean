import C7.Rules

/-! Moving a partial word into a larger coordinate space, with the new coordinates left free. -/

namespace C7
open C9aShannon

set_option linter.unusedSectionVars false
variable {α β : Type}

/-- Put `u` on the coordinates in the range of `f` and leave every other coordinate free. -/
noncomputable def lift (f : α ↪ β) (u : PartialWord α) : PartialWord β := Function.extend f u fun _ => none

theorem lift_apply (f : α ↪ β) (u : PartialWord α) (a : α) : lift f u (f a) = u a :=
  f.injective.extend_apply _ _ _

theorem lift_none (f : α ↪ β) (u : PartialWord α) {b : β} (h : ¬ ∃ a, f a = b) : lift f u b = none :=
  Function.extend_apply' _ _ _ h

theorem lift_injective (f : α ↪ β) : Function.Injective (lift f) := by
  intro u v h
  funext a
  rw [← lift_apply f u a, h, lift_apply]

theorem lift_sep (f : α ↪ β) {u v : PartialWord α} (h : PWSeparated u v) :
    PWSeparated (lift f u) (lift f v) := by
  obtain ⟨i, a, b, hu, hv, hn⟩ := h
  exact ⟨f i, a, b, by rw [lift_apply, hu], by rw [lift_apply, hv], hn⟩

theorem lift_lift {γ : Type} (f : α ↪ β) (g : β ↪ γ) (u : PartialWord α) :
    lift g (lift f u) = lift (f.trans g) u := by
  funext c
  by_cases h : ∃ b, g b = c
  · obtain ⟨b, rfl⟩ := h
    rw [lift_apply]
    by_cases h' : ∃ a, f a = b
    · obtain ⟨a, rfl⟩ := h'
      rw [lift_apply]
      exact (lift_apply (f.trans g) u a).symm
    · rw [lift_none f u h', lift_none]
      rintro ⟨a, ha⟩
      exact h' ⟨a, g.injective ha⟩
  · rw [lift_none g _ h, lift_none]
    rintro ⟨a, ha⟩
    exact h ⟨f a, ha⟩

variable [Fintype α] [Fintype β] [DecidableEq α] [DecidableEq β]

theorem specCount_lift (f : α ↪ β) (u : PartialWord α) : specCount (lift f u) = specCount u := by
  unfold specCount
  rw [← Finset.card_map f]
  congr 1
  ext b
  simp only [Finset.mem_filter, Finset.mem_univ, true_and, Finset.mem_map]
  constructor
  · intro h
    by_cases h' : ∃ a, f a = b
    · obtain ⟨a, rfl⟩ := h'
      exact ⟨a, by rwa [lift_apply] at h, rfl⟩
    · rw [lift_none f u h'] at h
      simp at h
  · rintro ⟨a, h, rfl⟩
    rwa [lift_apply]

noncomputable def liftW (f : α ↪ β) (C : Finset (PartialWord α)) : Finset (PartialWord β) :=
  C.image (lift f)

theorem liftW_sep (f : α ↪ β) {X Y : Finset (PartialWord α)} (h : Sep X Y) : Sep (liftW f X) (liftW f Y) := by
  intro u hu v hv
  obtain ⟨u, hu1, rfl⟩ := Finset.mem_image.mp hu
  obtain ⟨v, hv1, rfl⟩ := Finset.mem_image.mp hv
  exact lift_sep f (h u hu1 v hv1)

theorem liftW_code (f : α ↪ β) {X : Finset (PartialWord α)} (h : IsPartialCode X) :
    IsPartialCode (liftW f X) := by
  intro u hu v hv hne
  obtain ⟨u, hu1, rfl⟩ := Finset.mem_image.mp hu
  obtain ⟨v, hv1, rfl⟩ := Finset.mem_image.mp hv
  exact lift_sep f (h u hu1 v hv1 fun e => hne (by rw [e]))

theorem liftW_weight (f : α ↪ β) (X : Finset (PartialWord α)) (t : ℝ) :
    pwWeight t (liftW f X) = pwWeight t X := by
  unfold pwWeight liftW
  rw [Finset.sum_image fun _ _ _ _ h => lift_injective f h]
  exact Finset.sum_congr rfl fun u _ => by rw [specCount_lift]

end C7
