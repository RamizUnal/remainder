#!/usr/bin/env python3
"""The same four theorems, checked again with other software.

Run:  pip install python-flint && python3 independent.py

This file shares no code with verify.py. Logarithm, cosine, sine and powers come
from Arb, which returns a ball that is guaranteed to contain the true value.
"""
import json
import sys
from pathlib import Path

from flint import arb, ctx, fmpq, fmpz

ctx.prec = 1000
NEEDED = [6, 10, 14, 18, 21, 25, 28, 32, 36, 39, 43, 47,
          51, 54, 58, 61, 65, 69, 73, 76, 80, 83, 87, 91]      # A to X
DATA = json.loads(Path(__file__).with_name("letters.json").read_text())
WORDS = list(DATA["letters"].values())
K = DATA["K"].replace(".", "")


def draw(a, n):
    """Letter n for the ball a, or None if a ceiling is not certain."""
    angle, size, out = a.log(), a ** n, []
    for k in range(1, 9):
        parts = [(size * f * 4 ** k).ceil().unique_fmpz() for f in (angle.cos(), -angle.sin())]
        if None in parts:
            return None
        out.append("".join(str(int(p % 3)) for p in parts))
    return " ".join(out)


def number(digits):
    """The real number with these digits, four of them before the point."""
    return arb(fmpq(fmpz(int(digits)), fmpz(10) ** (len(digits) - 4)))


def alphabet(digits):
    """True or False if it is certain whether these digits draw the alphabet."""
    a = number(digits)
    for n in range(25, -1, -1):
        w = draw(a, n)
        assert w is not None, "more precision needed"
        if w != WORDS[n]:
            return False
    return True


def fixed_on(lo, hi, n, depth=16):
    """True if every number in [lo, hi] draws letter n."""
    w = draw(arb((lo + hi) / 2, (hi - lo) / 2), n)
    if w is not None or depth == 0:
        return w == WORDS[n]
    mid = (lo + hi) / 2
    return fixed_on(lo, mid, n, depth - 1) and fixed_on(mid, hi, n, depth - 1)


def not_fixed(n, d):
    """True if some number that starts with the first d digits of K draws letter n wrongly."""
    return any(draw(number(K[:d] + c * (100 - d)), n) not in (None, WORDS[n]) for c in "09")


def theorem_3():
    for n, d in enumerate(NEEDED):
        scale = fmpz(10) ** (d - 4)
        lo, hi = fmpq(int(K[:d]), scale), fmpq(int(K[:d]) + 1, scale)
        if not (fixed_on(lo, hi, n) and not_fixed(n, d - 1)):
            return False
    return not_fixed(24, 90) and not_fixed(25, 90)


def main():
    results = {
        "Theorem 1": alphabet(K),
        "Theorem 2": not any(alphabet(K[:i] + c + K[i + 1:])
                             for i in range(91) for c in "0123456789" if c != K[i]),
        "Theorem 3": theorem_3(),
        "Theorem 4": not any(alphabet(str(int(K[:-1]) + j)) for j in (0, 1)),
    }
    for name, ok in results.items():
        print("PASS" if ok else "FAIL", name)
    return 0 if all(results.values()) else 1


if __name__ == "__main__":
    sys.exit(main())
