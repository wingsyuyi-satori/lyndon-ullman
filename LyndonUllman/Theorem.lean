module

public import LyndonUllman.Step
public import LyndonUllman.Grid
public import LyndonUllman.Initial
public import LyndonUllman.Rational
public import LyndonUllman.FreeGroupQ

@[expose] public section

namespace LU

/-- Absence of a relation forces injectivity on formal reduced words. -/
theorem reduced_inj {q : ℝ}
    (hno : ¬ ∃ w : Word, Reduced w ∧ w ≠ [] ∧ eval q w = 1)
    {u v : Word} (hu : Reduced u) (hv : Reduced v) (he : eval q u = eval q v) : u = v := by
  by_contra hne
  obtain ⟨hred, hne'⟩ := common_cut hu hv hne
  refine hno ⟨_, hred, hne', ?_⟩
  rw [eval_append, eval_invWord, ← cut_common q (common_take u v),
    he, adj_times (det_eval _ _)]

/-- Under freeness, the four integer coordinates of each scaled matrix
    bound the size of any table. -/
theorem table_cap {s t g c k n : ℕ} (ht : 0 < t) (hn : 0 < n)
    (hno : ¬ ∃ w : Word, Reduced w ∧ w ≠ [] ∧ eval ((s:ℝ)/t) w = 1)
    (htab : Table s t g c k n) : k ≤ (4*(g+t+2))*n := by
  obtain ⟨d, C, _, hC, hN, hCp⟩ := htab
  obtain ⟨f, hf⟩ := grid_cap t n (2^g) ht (by positivity)
  apply cap_numeric c g k t n hn
  rw [← hN]
  let F : Word → Fin ((2*2^g*t^n+1)^4) := fun u => f (eval ((s:ℝ)/t) u)
  have hi : Set.InjOn F (↑C : Set Word) := by
    intro u hu v hv he
    apply reduced_inj hno (hC u hu).2.1 (hC v hv).2.1
    exact hf _ _ (hCp u hu).1 (hCp v hv).1 (hCp u hu).2 (hCp v hv).2 he
  have hb := Finset.card_le_card_of_injOn F (s := C) (t := Finset.univ)
    (fun x _ => Finset.mem_univ _) hi
  simpa only [Finset.card_univ, Fintype.card_fin] using hb

/-- The positive rational case. No primality or coprimality is needed. -/
theorem positive_relation (s t : ℕ) (hs : 0 < s) (ht : 0 < t) (hq : (s:ℝ)/t < 4) :
    ∃ w : Word, Reduced w ∧ w ≠ [] ∧ eval ((s:ℝ)/t) w = 1 := by
  by_contra hno
  obtain ⟨c, e, D, hc, _, hD, hB, hDp⟩ := integer_table s t ht
  let g := 2*(s+1)*32
  have hg : 2*(s+1)*32 ≤ 2^g := (Nat.lt_two_pow_self (n := g)).le
  let k₀ := 8*(g+1)
  obtain ⟨n₀, d, C, hn₀, hd, hC, hN, hCp⟩ :=
    initial_table s t (8*(c+1)*k₀) hs ht hq
  have hp₀ : Table s t g c k₀ n₀ := by
    refine ⟨d, C, hd, hC, hN, fun w hw => ⟨(hCp w hw).1, (hCp w hw).2.mono ?_⟩⟩
    omega
  exact numeric_impossible g c (4*(g+t+2)) k₀ n₀ (Table s t g c) le_rfl hn₀ hp₀
    (fun _ _ _ hn h => table_cap ht hn hno h)
    (fun _ _ hk _ h => table_step ht hg hc hD hB hDp hk h)

/-- Nontrivial reduced relation, in the four-letter alphabet. -/
theorem lyndon_ullman_relation (q : ℚ) (hq : q ≠ 0) (hb : |q| < 4) :
    ∃ w : Word, Reduced w ∧ w ≠ [] ∧ eval (q:ℝ) w = 1 :=
  rational_transfer positive_relation q hq hb

/-- A nonidentity element of the free group maps to the identity over ℚ. -/
theorem lyndon_ullman_kernel (q : ℚ) (hq : q ≠ 0) (hb : |q| < 4) :
    ∃ g : FreeGroup Bool, g ≠ 1 ∧ representationQ q g = 1 :=
  kernelQ_of_relation (lyndon_ullman_relation q hq hb)

/-- The rational two-parabolic representation is not faithful. -/
theorem lyndon_ullman (q : ℚ) (hq : q ≠ 0) (hb : |q| < 4) :
    ¬ Function.Injective (representationQ q) :=
  not_injectiveQ_of_relation (lyndon_ullman_relation q hq hb)

theorem lyndon_ullman_real (q : ℚ) (hq : q ≠ 0) (hb : |q| < 4) :
    ¬ Function.Injective (representation (q:ℝ)) :=
  not_injective_of_relation (lyndon_ullman_relation q hq hb)

/-- Stated using only mathlib objects in the hypotheses and conclusion.
    The generator values determine the homomorphism uniquely. -/
theorem lyndon_ullman_explicit (q : ℚ) (h : 0 < |q|) (b : |q| < 4)
    (f : FreeGroup Bool →* Matrix.SpecialLinearGroup (Fin 2) ℚ)
    (hA : (f (FreeGroup.of false) : Matrix (Fin 2) (Fin 2) ℚ) = !![1, 0; q, 1])
    (hB : (f (FreeGroup.of true) : Matrix (Fin 2) (Fin 2) ℚ) = !![1, 1; 0, 1]) :
    ∃ g : FreeGroup Bool, g ≠ 1 ∧ f g = 1 := by
  have e : f = LU.representationQ q := by
    apply FreeGroup.ext_hom
    intro x
    apply Matrix.SpecialLinearGroup.ext
    intro i j
    cases x
    · exact congrArg (fun M : Matrix (Fin 2) (Fin 2) ℚ => M i j)
        (hA.trans (LU.representationQ_lower q).symm)
    · exact congrArg (fun M : Matrix (Fin 2) (Fin 2) ℚ => M i j)
        (hB.trans (LU.representationQ_upper q).symm)
  rw [e]
  exact LU.lyndon_ullman_kernel q (abs_pos.mp h) b

end LU
