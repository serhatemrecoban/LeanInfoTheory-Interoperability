/-
Copyright © 2026 ECOLE POLYTECHNIQUE FEDERALE DE LAUSANNE (EPFL),
Switzerland, Mathematics of Information Laboratory (MIL).
All rights reserved.

Licensed under the Apache License, Version 2.0.
See the LICENSE file for details.

Author: Serhat Emre Coban
-/
import RateDistortionInterface
import LeanInfoTheory.Probability.FiniteChannel
import LeanInfoTheory.Shannon.SemanticBridge.KL

/-! Equality with the finite joint-law and test-channel interfaces of Yan et al. -/

namespace Interoperability.RateDistortion

open LeanInfoTheory.Shannon

variable {X Y : Type*}

/-- The external entropy expression and LeanInfoTheory's mutual information in nats agree
by unfolding their finite sums. -/
theorem entropyExpression_eq_mutualInfo [Fintype X] [Fintype Y] (q : PMF (X × Y)) :
    mutualInformationEntropy q = mutualInfo q := rfl

/-- The KL-based objective agrees on every finite joint PMF, including those with null atoms. -/
theorem mutual_information_eq_ofReal_mutualInfo [Fintype X] [Fintype Y] (q : PMF (X × Y)) :
    mutual_information q = ENNReal.ofReal (mutualInfo q) := by
  let : MeasurableSpace (X × Y) := ⊤
  change InformationTheory.klDiv q.toMeasure
    (indepProd (fstMarginal q) (sndMarginal q)).toMeasure = _
  rw [mutualInfo_eq_toReal_klDiv_joint_indepProd, ENNReal.ofReal_toReal]
  exact InformationTheory.klDiv_ne_top
    (joint_toMeasure_absolutelyContinuous_indepProd_marginals q) MeasureTheory.Integrable.of_finite

/-- Both projects construct definitionally the same source/test-channel joint PMF. -/
theorem induced_joint_eq_channelJoint (p : PMF X) (W : X → PMF Y) :
    induced_joint p W = PMF.channelJoint p W := rfl

/-- The rate-distortion objective expressed directly on LeanInfoTheory's joint law. -/
theorem mutual_information_induced_joint_eq [Fintype X] [Fintype Y] (p : PMF X) (W : X → PMF Y) :
    mutual_information (induced_joint p W) = ENNReal.ofReal (mutualInfo (PMF.channelJoint p W)) :=
  mutual_information_eq_ofReal_mutualInfo (induced_joint p W)

end Interoperability.RateDistortion
