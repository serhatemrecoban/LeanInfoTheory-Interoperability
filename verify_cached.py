"""Compile the experiments from source using an existing Lake consumer's pinned dependencies."""
import argparse
import json
import os
from pathlib import Path
import subprocess
import tempfile

ROOT = Path(__file__).resolve().parent
MODULES = ("GeneralCK/Statement", "RateDistortionInterface", "CourtadeKumar",
           "RateDistortionBridge", "InteroperabilityExperiments", "Audit")
LEAN = "leanprover/lean4:v4.33.1"


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("consumer", type=Path, help="Lake project with v0.3.0 installed and built")
    parser.add_argument("--authors-proof", action="store_true",
                        help="check the original rate-distortion proof and its LeanInfoTheory caller")
    args = parser.parse_args()
    consumer = args.consumer.resolve()
    manifest = json.loads((consumer / "lake-manifest.json").read_text(encoding="utf-8"))
    cache = consumer / manifest["packagesDir"]
    local_lock = json.loads((ROOT / "lake-manifest.json").read_text(encoding="utf-8"))
    expected = {pkg["name"]: pkg["rev"] for pkg in local_lock["packages"]}
    installed = {pkg["name"]: pkg["rev"] for pkg in manifest["packages"]}
    dirs = []
    for name, rev in expected.items():
        if installed.get(name) != rev:
            raise ValueError(f"{name} must be installed at {rev}")
        dep = cache / name
        actual = subprocess.check_output(
            ["git", "--no-optional-locks", "-C", str(dep), "rev-parse", "HEAD"], text=True
        ).strip()
        if actual != rev:
            raise ValueError(f"{name} has checkout {actual}, expected {rev}")
        lib = dep / ".lake/build/lib/lean"
        if lib.is_dir():
            dirs.append(str(lib))

    # A fresh output/search directory prevents stale experiment oleans from masking failures.
    with tempfile.TemporaryDirectory(prefix="interop-build-", dir=ROOT) as output:
        env = dict(os.environ, ELAN_TOOLCHAIN=LEAN, LEAN_PATH=os.pathsep.join([output, *dirs]))
        subprocess.run(["lean", "--version"], cwd=ROOT, env=env, check=True)
        modules = ("PinnedRateDistortion", "AuthorsProof") if args.authors_proof else MODULES
        for module in modules:
            obj = Path(output) / (module + ".olean")
            obj.parent.mkdir(exist_ok=True, parents=True)
            print(f"Compiling {module}.lean", flush=True)
            options = [] if module == "PinnedRateDistortion" else ["-DwarningAsError=true"]
            subprocess.run(["lean", "-j2", *options, "-o", str(obj), module + ".lean"],
                           cwd=ROOT, env=env, check=True)
            if not obj.is_file():
                raise RuntimeError(f"No compiled module at {obj}")
    if args.authors_proof:
        print("Original rate-distortion theorem and its caller compiled from source.")
    else:
        print("All six modules compiled from source.")


if __name__ == "__main__":
    main()
