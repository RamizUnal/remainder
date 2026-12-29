# A function that draws the alphabet

[![verify](https://github.com/RamizUnal/remainder/actions/workflows/verify.yml/badge.svg)](https://github.com/RamizUnal/remainder/actions/workflows/verify.yml)

![The letters A to Z drawn by the function](paper/alphabet.svg)

$$z_n(t)=\int_t^{t+1}\Big(\big\lceil K^{\,n-i}\cdot 4^{\lceil s\rceil}\big\rceil \bmod 3\Big)\,ds$$

```text
K = 4213.015824079791182708132792176383127891133571473763894918600880645064319679567728223023031
```

Put in n from 0 to 25. As t goes from 0 to 7, the point z moves along the n-th letter of the alphabet.
You can watch it at [ramizunal.com/remainder](https://ramizunal.com/remainder).

**[Read the proof (PDF)](paper/proof.pdf)**

## What is proved

1. The function draws exactly the 26 letters above.
2. Changing any one of the 91 digits of K changes at least one letter.
3. The first digits of K fix the first letters: A needs 6 digits, B needs 10, and so on up to X, which needs all 91. Y and Z also need all 91.
4. K cannot be shortened: in the interval around K where the alphabet stays the same, every number has at least 91 digits.

## Check it

```sh
git clone https://github.com/RamizUnal/remainder
cd remainder
python3 verify.py
```

This takes a few seconds and needs Python 3.9 or newer, with no packages. It uses only integers. Every real number is held between two bounds, and a value is accepted only when both bounds give the same result.

A second program checks the same four theorems with [Arb](https://arblib.org) and shares no code with the first:

```sh
pip install -r requirements-dev.txt
python3 independent.py
```

The tests check that the bounds hold and that a wrong number or a wrong table is rejected:

```sh
python3 -m unittest discover -s tests
```

## Files

| File | What it is |
|---|---|
| [`paper/proof.pdf`](paper/proof.pdf) | the paper, built from [`paper/proof.typ`](paper/proof.typ) |
| [`verify.py`](verify.py) | checks every theorem with integers only |
| [`independent.py`](independent.py) | checks them again with Arb |
| [`letters.json`](letters.json) | K and the eight points of each letter |
| [`tests/`](tests) | tests of the checker |

## What is not claimed

We do not claim that this is the shortest function that draws the alphabet, or that no shorter constant exists elsewhere. K was found by a computer search, and the proof does not depend on that search.

## License

[MIT](LICENSE)
