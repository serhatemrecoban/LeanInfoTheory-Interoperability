/-
Copyright © 2026 ECOLE POLYTECHNIQUE FEDERALE DE LAUSANNE (EPFL),
Switzerland, Mathematics of Information Laboratory (MIL).
All rights reserved.

Licensed under the Apache License, Version 2.0.
See the LICENSE file for details.

Author: Serhat Emre Coban
-/
import CourtadeKumar
import RateDistortionBridge

/-!
# Comparing both external definitions on one joint law

Fix a Boolean function and a crossover probability. Feed the very same
Courtade–Kumar joint law to the rate-distortion mutual-information objective.
The value in nats is the value in bits times the natural logarithm of two.
-/

namespace Interoperability

/-- Equality of both external mutual-information values on the law of `(f(X), Y)`. -/
theorem rateDistortion_eq_courtadeKumar {n : ℕ} (f : GeneralCK.Cube n → Bool)
    (p : ℝ) (hp0 : 0 ≤ p) (hp1 : p ≤ 1) :
    mutual_information (CourtadeKumar.jointLaw f p hp0 hp1) =
      ENNReal.ofReal (GeneralCK.mutualInformation f p * Real.log 2) := by
  rw [RateDistortion.mutual_information_eq_ofReal_mutualInfo,
    CourtadeKumar.mutualInformation_eq_mutualInfo_div_log_two f p hp0 hp1,
    div_mul_cancel₀ _ GeneralCK.log_two_pos.ne']

end Interoperability
