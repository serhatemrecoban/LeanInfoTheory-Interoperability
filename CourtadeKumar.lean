/-
Copyright © 2026 ECOLE POLYTECHNIQUE FEDERALE DE LAUSANNE (EPFL),
Switzerland, Mathematics of Information Laboratory (MIL).
All rights reserved.

Licensed under the Apache License, Version 2.0.
See the LICENSE file for details.

Author: Serhat Emre Coban
-/
import GeneralCK.Statement
import LeanInfoTheory.Shannon.SemanticBridge.FiniteSums

/-!
# Mutual information in the Courtade–Kumar statement

The external definitions come from `dpwoodru/general-courtade-kumar-lean`,
release v1.2, module `GeneralCK.Statement`. We prove that the real masses
used there form a PMF and compute LeanInfoTheory's mutual information on it.
-/

namespace Interoperability.CourtadeKumar

open scoped BigOperators
open LeanInfoTheory.Shannon
open GeneralCK (Cube)

noncomputable section

private theorem sum_noiseKernel {n : ℕ} (p : ℝ) (x : Cube n) :
    ∑ y, GeneralCK.noiseKernel p x y = 1 := by
  classical
  unfold GeneralCK.noiseKernel
  rw [← Fintype.prod_sum (fun (i : Fin n) (bit : Bool) => if x i = bit then 1 - p else p)]
  apply Finset.prod_eq_one
  intro i _
  cases x i <;> simp

private theorem jointMass_nonneg {n : ℕ} (f : Cube n → Bool) (p : ℝ)
    (hp₀ : 0 ≤ p) (hp₁ : p ≤ 1) (b : Bool) (y : Cube n) :
    0 ≤ GeneralCK.jointMass f p b y := by
  classical
  unfold GeneralCK.jointMass
  apply mul_nonneg (by positivity)
  apply Finset.sum_nonneg
  intro x _
  split
  · apply Finset.prod_nonneg
    intro i _
    split
    · exact sub_nonneg.mpr hp₁
    · exact hp₀
  · exact le_rfl

private theorem sum_jointMass {n : ℕ} (f : Cube n → Bool) (p : ℝ) :
    ∑ z : Bool × Cube n, GeneralCK.jointMass f p z.1 z.2 = 1 := by
  classical
  rw [Fintype.sum_prod_type]
  simp only [GeneralCK.jointMass, ← Finset.mul_sum]
  have collapse : (∑ b : Bool, ∑ y : Cube n, ∑ x : Cube n,
      if f x = b then GeneralCK.noiseKernel p x y else 0) =
      ∑ x : Cube n, ∑ y : Cube n, GeneralCK.noiseKernel p x y := by
    rw [Finset.sum_comm, Finset.sum_comm (s := (Finset.univ : Finset (Cube n)))
      (t := (Finset.univ : Finset (Cube n))) (f := fun x y => GeneralCK.noiseKernel p x y)]
    apply Finset.sum_congr rfl
    intro y _
    rw [Finset.sum_comm]
    simp
  rw [collapse]
  simp [sum_noiseKernel, GeneralCK.Cube, Fintype.card_pi, zpow_neg]

/-- Joint PMF of the Boolean output and the noisy observation, at every valid crossover. -/
def jointLaw {n : ℕ} (f : Cube n → Bool) (p : ℝ) (hp₀ : 0 ≤ p) (hp₁ : p ≤ 1) :
    PMF (Bool × Cube n) :=
  PMF.ofFintype (fun z => ENNReal.ofReal (GeneralCK.jointMass f p z.1 z.2)) (by
    rw [← ENNReal.ofReal_sum_of_nonneg (fun z _ => jointMass_nonneg f p hp₀ hp₁ z.1 z.2),
      sum_jointMass, ENNReal.ofReal_one])

/-- The PMF recovers the project's original atom at every outcome. -/
theorem jointLaw_apply_toReal {n : ℕ} (f : Cube n → Bool) (p : ℝ)
    (hp₀ : 0 ≤ p) (hp₁ : p ≤ 1) (z : Bool × Cube n) :
    (jointLaw f p hp₀ hp₁ z).toReal = GeneralCK.jointMass f p z.1 z.2 := by
  exact ENNReal.toReal_ofReal (jointMass_nonneg f p hp₀ hp₁ z.1 z.2)

/-- The authors' bit-valued mutual information equals LeanInfoTheory's MI in nats divided
by the natural logarithm of two, including all dimensions and both crossover endpoints. -/
theorem mutualInformation_eq_mutualInfo_div_log_two {n : ℕ} (f : Cube n → Bool) (p : ℝ)
    (hp₀ : 0 ≤ p) (hp₁ : p ≤ 1) :
    GeneralCK.mutualInformation f p = mutualInfo (jointLaw f p hp₀ hp₁) / Real.log 2 := by
  simp only [GeneralCK.mutualInformation, GeneralCK.entropy, mutualInfo, entropy_eq_sum,
    fstMarginal_toReal_apply, sndMarginal_toReal_apply, jointLaw_apply_toReal,
    sub_div, add_div]

end
end Interoperability.CourtadeKumar
