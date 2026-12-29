#!/usr/bin/env python3
"""Checks every computed claim in paper/proof.pdf.  Run:  python3 verify.py

Only Python integers are used. There are no floats and no packages.

A real number x is held as a pair of integers (lo, hi) with lo <= x * 2**P <= hi,
and every operation rounds lo down and hi up. The function of the paper is

    v(n, k) = ceil(K**(n - i) * 4**k) mod 3,     n = 0..25,  k = 1..8,

with ceil and mod taken separately on the real and the imaginary part. A ceiling
is accepted only when lo and hi have the same one, so each accepted value is exact.
"""
import json
import sys
from pathlib import Path

P = 640                 # bits after the binary point
ONE = 1 << P
LETTERS = "ABCDEFGHIJKLMNOPQRSTUVWXYZ"

# Theorem 3: letters A to X are fixed by this many leading digits of K, and by no fewer.
DIGITS_NEEDED = [6, 10, 14, 18, 21, 25, 28, 32, 36, 39, 43, 47,
                 51, 54, 58, 61, 65, 69, 73, 76, 80, 83, 87, 91]


class Undecided(Exception):
    """The two bounds have different ceilings, so nothing is claimed."""


# ---------------------------------------------------------------- intervals

def mul(a, b):
    """Product of two intervals, rounded outwards."""
    ends = [x * y for x in a for y in b]
    return min(ends) >> P, -(-max(ends) >> P)


def two_atanh(num, den):
    """2 * atanh(num / den) for |num / den| <= 1/3, from its power series."""
    if num < 0:
        lo, hi = two_atanh(-num, den)
        return -hi, -lo
    z = (num << P) // den, -(-(num << P) // den)
    square, power, lo, hi, j = mul(z, z), z, 0, 0, 1
    while power[1] > 1:
        lo += power[0] // j
        hi += -(-power[1] // j)
        power = mul(power, square)
        j += 2
    # The terms left out are at most power * (1 + 1/9 + 1/81 + ...) < 2 * power.
    return 2 * lo, 2 * (hi + 2 * power[1])


LN2 = two_atanh(1, 3)


def ln(num, den):
    """Natural logarithm of num / den >= 1."""
    m = 0
    while 3 * num > 4 * den << m:       # leaves num / (den * 2**m) in (2/3, 4/3]
        m += 1
    den <<= m
    lo, hi = two_atanh(num - den, num + den)
    return lo + m * LN2[0], hi + m * LN2[1]


def cos_sin(angle):
    """Cosine and sine of an angle in [0, 16): Taylor series at angle / 2**10, then doubling."""
    assert 0 <= angle[0] and angle[1] < 16 * ONE
    x = angle[0] >> 10, -(-angle[1] >> 10)
    sums = [[0, 0], [0, 0]]             # [cos, sin], each [lo, hi]
    term, j = (ONE, ONE), 0
    while term[1] > 1:
        s = sums[j % 2]
        if j % 4 < 2:
            s[0] += term[0]
            s[1] += term[1]
        else:
            s[0] -= term[1]
            s[1] -= term[0]
        j += 1
        a, b = mul(term, x)
        term = a // j, -(-b // j)
    # The terms left out are at most term * (1 + 1/64 + ...) < 2 * term, and term <= 1.
    c, s = [(lo - 2, hi + 2) for lo, hi in sums]
    for _ in range(10):
        cc, ss, cs = mul(c, c), mul(s, s), mul(c, s)
        c, s = (cc[0] - ss[1], cc[1] - ss[0]), (2 * cs[0], 2 * cs[1])
    return c, s


# ------------------------------------------------------------- the function

def direction(num, den):
    """K**(-i) = cos(ln K) - i sin(ln K) for K = num / den."""
    c, s = cos_sin(ln(num, den))
    return c, (-s[1], -s[0])


def word(num, den, n, unit=None, spread=(0, 1), margins=None):
    """The eight stops of letter n for K = num / den, for example '22 12 02 01 00 10 20 21'.

    With spread = (p, q), both parts of K**(n - i) may be off by up to p / q.
    """
    unit = unit or direction(num, den)
    p, q = spread
    top, bottom = num ** n, den ** n * q << P
    slack = p * den ** n << P
    out = []
    for k in range(1, 9):
        digits = ""
        for lo, hi in unit:
            lo = (lo * top * q - slack) << 2 * k
            hi = (hi * top * q + slack) << 2 * k
            up = -(-lo // bottom)
            if up != -(-hi // bottom):
                raise Undecided
            if margins is not None:     # distance to the nearest integer, times 2**P, rounded down
                margins.append(min((up * bottom - hi << P) // bottom,
                                   (lo - (up - 1) * bottom << P) // bottom))
            digits += str(up % 3)
        out.append(digits)
    return " ".join(out)


def constant_on(num, den, width, n, want, depth=14):
    """True if letter n is `want` for every K in [num / den, (num + width) / den].

    |d/dK K**(n - i)| = |n - i| K**(n - 1) <= (n + 1) K**(n - 1), so over the interval
    neither part moves by more than (n + 1) * K_max**(n - 1) * width / den.
    If that is not enough to decide, the interval is cut in half.
    """
    top = num + width
    spread = ((n + 1) * top ** (n - 1) * width, den ** n) if n else (width, num)
    try:
        return word(num, den, n, spread=spread) == want
    except Undecided:
        if depth == 0:
            return False
        return all(constant_on(2 * num + shift, 2 * den, width, n, want, depth - 1)
                   for shift in (0, width))


# --------------------------------------------------------------- the claims

def load():
    data = json.loads(Path(__file__).with_name("letters.json").read_text())
    whole, fraction = data["K"].split(".")
    return whole + fraction, len(whole), [data["letters"][c] for c in LETTERS]


def differs(num, den, table, order=range(25, -1, -1)):
    """The index of a letter that num / den does not draw as in the table, or None."""
    unit = direction(num, den)
    for n in order:
        if word(num, den, n, unit) != table[n]:
            return n
    return None


def theorem_1(digits, point, table):
    """The formula gives exactly the 26 words of the table."""
    num, den = int(digits), 10 ** (len(digits) - point)
    margins = []
    for n in range(26):
        if word(num, den, n, margins=margins) != table[n]:
            return False, f"letter {LETTERS[n]} differs"
    thousandths = min(margins) * 10 ** 6 >> P
    return len(margins) == 416, (f"{len(margins)} ceilings certified; none of the numbers is "
                                 f"within {thousandths}/1000000 of an integer")


def theorem_2(digits, point, table):
    """Every change of one digit of K changes a letter."""
    den, count = 10 ** (len(digits) - point), 0
    for i, old in enumerate(digits):
        for new in "0123456789":
            if new != old:
                if differs(int(digits[:i] + new + digits[i + 1:]), den, table) is None:
                    return False, f"digit {i + 1} can be {new}"
                count += 1
    return count == 9 * len(digits), f"{count} changed numbers, and each one breaks a letter"


def theorem_3(digits, point, table):
    """A to X are fixed by the first d(n) digits of K and not by d(n) - 1. Y and Z need all 91."""

    def fixed(n, d):
        """Every number that starts with the first d digits of K draws letter n."""
        return constant_on(int(digits[:d]), 10 ** (d - point), 1, n, table[n])

    def not_fixed(n, d):
        """Some number that starts with the first d digits of K does not draw letter n."""
        tails = (digits[:d] + c * (100 - d) for c in "09")
        return any(word(int(t), 10 ** (100 - point), n) != table[n] for t in tails)

    for n, d in enumerate(DIGITS_NEEDED):
        if not fixed(n, d):
            return False, f"{LETTERS[n]} is not fixed by {d} digits"
        if not not_fixed(n, d - 1):
            return False, f"{LETTERS[n]} may need fewer than {d} digits"
    for n in (24, 25):
        if not not_fixed(n, len(digits) - 1):
            return False, f"{LETTERS[n]} may need fewer than all digits"
    return len(DIGITS_NEEDED) == 24, ("A to X need " + " ".join(map(str, DIGITS_NEEDED))
                                      + "; Y and Z need all 91")


def theorem_4(digits, point, table):
    """No number with fewer digits lies in the interval around K that draws the alphabet."""
    den = 10 ** (len(digits) - 1 - point)
    below = int(digits[:-1])
    broken = [differs(below + j, den, table) for j in (0, 1)]
    if None in broken:
        return False, "a neighbour with 90 digits also draws the alphabet"
    return True, ("the 90-digit numbers just below and above K break "
                  + " and ".join(LETTERS[n] for n in broken))


CLAIMS = [
    ("Theorem 1", "the function draws the 26 letters", theorem_1),
    ("Theorem 2", "every digit of K matters", theorem_2),
    ("Theorem 3", "how many digits each letter needs", theorem_3),
    ("Theorem 4", "K cannot be shortened", theorem_4),
]


def main():
    data = load()
    good = True
    for name, title, check in CLAIMS:
        ok, detail = check(*data)
        good &= ok
        print(f"{'PASS' if ok else 'FAIL'}  {name}: {title}\n      {detail}")
    print("\nAll four theorems are verified." if good else "\nVERIFICATION FAILED")
    return 0 if good else 1


if __name__ == "__main__":
    sys.exit(main())
