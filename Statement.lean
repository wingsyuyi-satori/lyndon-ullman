module

public import Mathlib.Basic.Complex.Basic
public import Mathlib.GroupTheory.FreeGroup.IsFreeGroup
public import Mathlib.LinearAlgebra.Matrix.SpecialLinearGroup

@[expose] public section

/- These propositions use only mathlib. Audit.lean supplies their proofs. -/

/-- Kim–Koberda convention, with the two matrices in SL₂(ℂ). -/
def Statement.kimKoberda : Prop :=
  ∀ q : ℚ, 0 < |q| → |q| < 4 →
    ¬ IsFreeGroup (Subgroup.closure
      ({⟨!![1, 0; 1, 1], by simp [Matrix.det_fin_two]⟩,
        ⟨!![1, (q : ℂ); 0, 1], by simp [Matrix.det_fin_two]⟩} :
        Set (Matrix.SpecialLinearGroup (Fin 2) ℂ)))

/-- Rational convention used in the paper, with the two matrices in SL₂(ℚ). -/
def Statement.rational : Prop :=
  ∀ q : ℚ, 0 < |q| → |q| < 4 →
    ¬ IsFreeGroup (Subgroup.closure
      ({⟨!![1, 0; q, 1], by simp [Matrix.det_fin_two]⟩,
        ⟨!![1, 1; 0, 1], by simp [Matrix.det_fin_two]⟩} :
        Set (Matrix.SpecialLinearGroup (Fin 2) ℚ)))

/-- The associated homomorphism from the free group has a nontrivial kernel. -/
def Statement.kernel : Prop :=
  ∀ q : ℚ, 0 < |q| → |q| < 4 →
    ∀ f : FreeGroup Bool →* Matrix.SpecialLinearGroup (Fin 2) ℚ,
      (f (FreeGroup.of false) : Matrix (Fin 2) (Fin 2) ℚ) = !![1, 0; q, 1] →
      (f (FreeGroup.of true) : Matrix (Fin 2) (Fin 2) ℚ) = !![1, 1; 0, 1] →
      ∃ g : FreeGroup Bool, g ≠ 1 ∧ f g = 1
