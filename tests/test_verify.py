"""Tests of the checker itself: its bounds must hold, and it must reject wrong input."""
import sys
import unittest
from decimal import ROUND_CEILING, ROUND_FLOOR, Decimal, localcontext
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
import verify as v

DIGITS, POINT, TABLE = v.load()


class Bounds(unittest.TestCase):
    def test_logarithm_against_decimal(self):
        for num, den in [(2, 1), (1, 1), (4, 3), (213, 1), (int(DIGITS), 10 ** 87), (99999, 7)]:
            lo, hi = v.ln(num, den)
            with localcontext() as c:
                c.prec = 260
                x = (Decimal(num) / Decimal(den)).ln() * v.ONE
                slop = Decimal(10) ** -20
                self.assertLessEqual(lo, (x + slop).to_integral_value(ROUND_CEILING))
                self.assertGreaterEqual(hi, (x - slop).to_integral_value(ROUND_FLOOR))
            self.assertLess(hi - lo, 1 << 20)

    def test_cosine_and_sine(self):
        for angle in (0, v.ONE, 7 * v.ONE // 3, 9 * v.ONE):
            c, s = v.cos_sin((angle, angle))
            cc, ss = v.mul(c, c), v.mul(s, s)
            self.assertLessEqual(cc[0] + ss[0], v.ONE)
            self.assertGreaterEqual(cc[1] + ss[1], v.ONE)
            self.assertLess(c[1] - c[0], 1 << 40)
        # cos 1 and sin 1, thirty digits
        c, s = v.cos_sin((v.ONE, v.ONE))
        self.assertEqual(c[0] * 10 ** 30 >> v.P, 540302305868139717400936607442)
        self.assertEqual(s[0] * 10 ** 30 >> v.P, 841470984807896506652502321630)

    def test_product_rounds_outwards(self):
        third = v.ONE // 3, v.ONE // 3 + 1
        minus = -third[1], -third[0]
        for a, sign_a in ((third, 1), (minus, -1)):
            for b, sign_b in ((third, 1), (minus, -1)):
                lo, hi = v.mul(a, b)
                self.assertLessEqual(9 * lo, sign_a * sign_b * v.ONE)
                self.assertGreaterEqual(9 * hi, sign_a * sign_b * v.ONE)

    def test_undecided_is_not_accepted(self):
        with self.assertRaises(v.Undecided):
            v.word(int(DIGITS), 10 ** 87, 25, spread=(1, 1))


class Rejects(unittest.TestCase):
    def test_wrong_number(self):
        wrong = DIGITS[:-1] + "2"
        self.assertFalse(v.theorem_1(wrong, POINT, TABLE)[0])

    def test_wrong_table(self):
        for n in range(26):
            table = list(TABLE)
            table[n] = "00" + table[n][2:] if table[n][:2] != "00" else "11" + table[n][2:]
            self.assertFalse(v.theorem_1(DIGITS, POINT, table)[0])

    def test_one_digit_too_few_or_too_many(self):
        original = v.DIGITS_NEEDED
        try:
            for n in (0, 6, 22):
                for step in (-1, 1):
                    v.DIGITS_NEEDED = original[:n] + [original[n] + step] + original[n + 1:]
                    self.assertFalse(v.theorem_3(DIGITS, POINT, TABLE)[0], (n, step))
        finally:
            v.DIGITS_NEEDED = original


class Claims(unittest.TestCase):
    def test_all_theorems(self):
        for name, _, check in v.CLAIMS:
            with self.subTest(name):
                self.assertTrue(check(DIGITS, POINT, TABLE)[0])


if __name__ == "__main__":
    unittest.main()
