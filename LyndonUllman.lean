module

public import LyndonUllman.Normalization

@[expose] public section

/-!
# Non-freeness of rational two-parabolic groups

The exact complex matrix statement is `LU.kim_koberda`, and the rational
matrix statement is `LU.lyndon_ullman_matrices`. For a statement about the kernel using only mathlib
definitions, see `LU.lyndon_ullman_explicit`.
-/

namespace LU

/-- The image of the rational two-parabolic representation is not a free group. -/
theorem lyndon_ullman_not_free (q : ℚ) (hq : q ≠ 0) (hb : |q| < 4) :
    ¬ IsFreeGroup (representationQ q).range :=
  not_isFreeGroup_rangeQ hq (lyndon_ullman q hq hb)

/-- The full subgroup statement, with both matrices written out. The
    statement uses only standard mathematical objects from mathlib. -/
theorem lyndon_ullman_matrices (q : ℚ) (h : 0 < |q|) (hb : |q| < 4) :
    ¬ IsFreeGroup (Subgroup.closure
      ({⟨!![1, 0; q, 1], by simp [Matrix.det_fin_two]⟩,
        ⟨!![1, 1; 0, 1], by simp [Matrix.det_fin_two]⟩} :
        Set (Matrix.SpecialLinearGroup (Fin 2) ℚ))) :=
  not_isFreeGroup_closureQ (abs_pos.mp h) (lyndon_ullman q (abs_pos.mp h) hb)

end LU
