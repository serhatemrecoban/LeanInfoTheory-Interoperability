/-
Copyright © 2026 ECOLE POLYTECHNIQUE FEDERALE DE LAUSANNE (EPFL),
Switzerland, Mathematics of Information Laboratory (MIL).
All rights reserved.

Licensed under the Apache License, Version 2.0.
See the LICENSE file for details.

Author: Serhat Emre Coban
-/

import PinnedRateDistortion
import LeanInfoTheory.Shannon.InfoMeasures

/-! Reuse the original rate-distortion project's proof of its KL-to-entropy identity. -/

namespace Interoperability.AuthorsProof

/-- The original theorem specializes to LeanInfoTheory's real mutual information by
definitional equality of the two finite entropy formulas. -/
theorem mutual_information_eq_ofReal_mutualInfo
    {X Y : Type*} [Fintype X] [Fintype Y] (q : PMF (X × Y)) :
    _root_.mutual_information q = ENNReal.ofReal (LeanInfoTheory.Shannon.mutualInfo q) := by
  classical
  exact _root_.mutual_information_eq_ofReal_entropy q

/--
info: 'Interoperability.AuthorsProof.mutual_information_eq_ofReal_mutualInfo' depends on axioms: [propext, Classical.choice, Quot.sound]
-/
#guard_msgs (whitespace := lax) in
#print axioms Interoperability.AuthorsProof.mutual_information_eq_ofReal_mutualInfo

end Interoperability.AuthorsProof
