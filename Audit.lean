import LyndonUllman

/-!
Run with `lake env lean Audit.lean` after `lake build`.
The first three statements use only mathlib objects. The following checks
show how the named representation agrees with the two matrix literals.
-/

-- Restate the three main interfaces without any project-specific definitions
-- in the types. A change of matrix convention or hypotheses must typecheck here.
example : ∀ q : ℚ, 0 < |q| → |q| < 4 →
    ¬ IsFreeGroup (Subgroup.closure
      ({⟨!![1, 0; 1, 1], by simp [Matrix.det_fin_two]⟩,
        ⟨!![1, (q : ℂ); 0, 1], by simp [Matrix.det_fin_two]⟩} :
        Set (Matrix.SpecialLinearGroup (Fin 2) ℂ))) :=
  LU.kim_koberda

example : ∀ q : ℚ, 0 < |q| → |q| < 4 →
    ¬ IsFreeGroup (Subgroup.closure
      ({⟨!![1, 0; q, 1], by simp [Matrix.det_fin_two]⟩,
        ⟨!![1, 1; 0, 1], by simp [Matrix.det_fin_two]⟩} :
        Set (Matrix.SpecialLinearGroup (Fin 2) ℚ))) :=
  LU.lyndon_ullman_matrices

example : ∀ q : ℚ, 0 < |q| → |q| < 4 →
    ∀ f : FreeGroup Bool →* Matrix.SpecialLinearGroup (Fin 2) ℚ,
      (f (FreeGroup.of false) : Matrix (Fin 2) (Fin 2) ℚ) = !![1, 0; q, 1] →
      (f (FreeGroup.of true) : Matrix (Fin 2) (Fin 2) ℚ) = !![1, 1; 0, 1] →
      ∃ g : FreeGroup Bool, g ≠ 1 ∧ f g = 1 :=
  LU.lyndon_ullman_explicit

#check LU.kim_koberda
#check LU.lyndon_ullman_matrices
#check LU.lyndon_ullman_explicit
#print LU.generatorsQ
#print LU.representationQ
#check LU.representationQ_lower
#check LU.representationQ_upper
#check LU.lyndon_ullman_kernel
#check LU.lyndon_ullman_relation
#check LU.lyndon_ullman
#check LU.lyndon_ullman_not_free
#check LU.lyndon_ullman_real

#print axioms LU.representationQ_lower
#print axioms LU.representationQ_upper
#print axioms LU.representationQ_range_eq_closure
#print axioms LU.integer_table
#print axioms LU.initial_table
#print axioms LU.boxes
#print axioms LU.quot_den
#print axioms LU.quot_fiber_card
#print axioms LU.select_many
#print axioms LU.table_step
#print axioms LU.table_cap
#print axioms LU.numeric_impossible
#print axioms LU.positive_relation
#print axioms LU.FreeSeparation.hopfian
#print axioms LU.lyndon_ullman_relation
#print axioms LU.lyndon_ullman_kernel
#print axioms LU.lyndon_ullman
#print axioms LU.lyndon_ullman_real
#print axioms LU.lyndon_ullman_not_free
#print axioms LU.lyndon_ullman_explicit
#print axioms LU.lyndon_ullman_matrices
#print axioms LU.kim_koberda
