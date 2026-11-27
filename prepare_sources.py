"""Prepare pinned Lean interfaces from upstream bytes (or local copies of those bytes)."""
import argparse
from hashlib import sha256
from pathlib import Path
from urllib.request import urlopen

ROOT = Path(__file__).resolve().parent
CK_REPO = "dpwoodru/general-courtade-kumar-lean"
CK_REV = "2c59c3d9fa660e214af7f8372f4130d48c0b403a"
CK_HASH = "698272477382649febc3cd331c9c15f0e036285e1d8180f6107f76b115479342"
RD_REPO = "fubinyan/rate_distortion_lean4"
RD_REV = "6ebee5bca945015ec2964ea94148e6de3857959d"
RD_HASH = "4249cf42ccdbd2e4b37457c2812e9c58c92a8c43d6caa5ccce79dde468f1c06e"


def source(repo, revision, filename, expected, local_file):
    if local_file:
        data = local_file.read_bytes()
    else:
        url = f"https://raw.githubusercontent.com/{repo}/{revision}/{filename}"
        with urlopen(url, timeout=60) as response:
            data = response.read()
    actual = sha256(data).hexdigest()
    if actual != expected:
        raise ValueError(f"{filename}: expected SHA-256 {expected}, received {actual}")
    return data


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--ck-source", type=Path, help="original GeneralCK/Statement.lean")
    parser.add_argument("--rd-source", type=Path, help="original RateDistortion.lean")
    parser.add_argument("--authors-proof", action="store_true",
                        help="also prepare the original source through its KL/entropy theorem")
    args = parser.parse_args()
    ck = source(CK_REPO, CK_REV, "GeneralCK/Statement.lean", CK_HASH, args.ck_source)
    rd = source(RD_REPO, RD_REV, "RateDistortion.lean", RD_HASH, args.rd_source)

    # The original file uses CRLF. Keep the bytes inside each copied declaration.
    lines = rd.splitlines(keepends=True)
    intervals = [(27, 30), (380, 381), (713, 715), (735, 736),
                 (740, 744), (748, 750), (769, 770)]
    chunks = [b"".join(lines[first - 1:last]) for first, last in intervals]
    header = (
        "-- Definitions extracted from Yan et al.; see prepare_sources.py for source and ranges.\r\n"
        "import Mathlib.InformationTheory.KullbackLeibler.Basic\r\n"
        "import Mathlib.Probability.ProbabilityMassFunction.Constructions\r\n\r\n"
        "open PMF MeasureTheory Finset BigOperators\r\n\r\n"
    ).encode()
    interface = header + b"\r\n".join(chunks) + b"\r\nend RateDistortion\r\n"
    (ROOT / "GeneralCK").mkdir(exist_ok=True)
    (ROOT / "GeneralCK/Statement.lean").write_bytes(ck)
    (ROOT / "RateDistortionInterface.lean").write_bytes(interface)
    print("Verified both upstream SHA-256 hashes and prepared both Lean modules.")
    if args.authors_proof:
        prefix = b"".join(lines[:1735]) + b"\nend RateDistortion\n"
        (ROOT / "PinnedRateDistortion.lean").write_bytes(prefix)
        print("Prepared upstream lines 1 through 1735, including their original proof.")


if __name__ == "__main__":
    main()
