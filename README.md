# Mutual-information interoperability experiments

These two Lean proofs use LeanInfoTheory v0.3.0 to compare the mutual information defined by the Courtade–Kumar formalization and the mutual information used in the rate-distortion formalization of Yan, Dong, Shi, Wang and Shum. A third theorem evaluates both definitions on the same joint law.

| File | Result |
| --- | --- |
| `CourtadeKumar.lean` | For every dimension, Boolean function and crossover probability in `[0, 1]`, the original joint masses form a PMF. The original mutual information in bits equals LeanInfoTheory's mutual information on that PMF divided by `Real.log 2`. |
| `RateDistortionBridge.lean` | For every finite joint PMF, the rate-distortion KL objective equals `ENNReal.ofReal` of LeanInfoTheory's mutual information in nats. The proof establishes finiteness of KL even when some joint or marginal atoms have zero mass. A corollary covers the joint law induced by a source and test channel. |
| `InteroperabilityExperiments.lean` | Applying the rate-distortion objective to the Courtade–Kumar joint law gives the Courtade–Kumar mutual information multiplied by `Real.log 2` and embedded into `ENNReal`. |
| `Audit.lean` | Checks the four principal theorems against the exact expected axiom set: `propext`, `Classical.choice`, and `Quot.sound`. |

### Upstream definitions

**Courtade–Kumar.** The experiment imports the complete, unmodified `GeneralCK.Statement` module. Its definitions describe the law of the pair consisting of the Boolean output and the noisy cube observation. The experiment supplies a PMF with precisely those atom masses. The proof includes dimension zero, constant functions and both crossover endpoints. [Pinned statement module](https://github.com/dpwoodru/general-courtade-kumar-lean/blob/2c59c3d9fa660e214af7f8372f4130d48c0b403a/GeneralCK/Statement.lean)

**Rate-distortion.** The authors' source uses Lean 4.28.0. The experiment brings six original definitions into Lean 4.33.1. The preparation script checks the SHA-256 digest of the entire upstream file and extracts the declaration bytes with their original names, signatures and bodies. It supplies the focused imports and the surrounding Lean section. The single-letter joint and the entropy expression agree with their LeanInfoTheory counterparts by definitional equality (`rfl`). The comparison with KL uses LeanInfoTheory's finite KL theorem. The authors also prove their own KL/entropy identity at line 1730. [Pinned definitions](https://github.com/fubinyan/rate_distortion_lean4/blob/6ebee5bca945015ec2964ea94148e6de3857959d/RateDistortion.lean#L713-L750) · [Authors' identity](https://github.com/fubinyan/rate_distortion_lean4/blob/6ebee5bca945015ec2964ea94148e6de3857959d/RateDistortion.lean#L1730-L1735)

### Build from the source archive

Use Python 3, Git and elan. From the extracted project directory run the following commands. The first command retrieves the two pinned source files. The lockfile selects LeanInfoTheory v0.3.0 at commit `d12af2d34d49ee493f55c8924cebff815b2953be` and mathlib at `0df444a360eaa60ab8c11dca51a86af692955474`.

```text
python prepare_sources.py
lake exe cache get
lake build
```

With an existing compiled Lake consumer of this release, run `python verify_cached.py PATH_TO_CONSUMER` after preparing the sources. The verifier checks dependency revisions, compiles each local module into a fresh temporary directory with warnings treated as errors, and runs the axiom audit. It reads the dependency project and writes only in this experiment directory.

To use previously downloaded upstream source bytes, supply `--ck-source PATH_TO_STATEMENT` and `--rd-source PATH_TO_RATE_DISTORTION` to `prepare_sources.py`.

### Reusing the authors' rate-distortion proof

`AuthorsProof.lean` takes a second route. It imports the original rate-distortion source through its KL/entropy theorem and applies that theorem to LeanInfoTheory's mutual information. The original file by itself fails on Lean 4.33.1 at line 1760, in a rewrite about expected distortion. That proof occurs after the mutual-information theorem.

After the ordinary build, run the following commands. The second command uses the package dependencies already compiled in this directory. You can substitute the path of another built consumer of v0.3.0 for the dot.

```text
python prepare_sources.py --authors-proof
python verify_cached.py . --authors-proof
```

This check compiles an unmodified copy of upstream lines 1–1735 with a closing section delimiter, followed by the downstream caller. Lean 4.33.1 reports style warnings in the older upstream source. The caller is compiled with warnings treated as errors and checks its theorem's axioms.
