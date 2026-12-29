// Build:  typst compile --root . paper/proof.typ paper/proof.pdf
#let data = json("/letters.json")
#let title = "A function that draws the alphabet"
#set document(title: title, author: "Ramiz Arda Ünal", date: datetime(year: 2026, month: 12, day: 30))
#set page(paper: "a4", margin: (x: 2.9cm, top: 2.5cm, bottom: 2.6cm), numbering: "1")
#set text(font: "New Computer Modern", size: 10.5pt, lang: "en")
#set par(justify: true, leading: .62em, spacing: .62em, first-line-indent: 1.4em)
#set heading(numbering: "1.")
#show heading: it => block(above: 1.7em, below: .85em, text(size: 12pt, it))
#set math.equation(numbering: "(1)")
#show link: it => text(fill: rgb("#1a3f7a"), it)
#show raw: set text(font: "DejaVu Sans Mono", size: 8.8pt)

#show ref: it => {
  let e = it.element
  if e != none and e.func() == math.equation {
    link(e.location(), numbering("(1)", ..counter(math.equation).at(e.location())))
  } else { it }
}
#let plain(body) = math.equation(block: true, numbering: none, body)

#let theorems = counter("theorem")
#let theorem(body) = {
  theorems.step()
  block(above: 1.15em, below: 1.15em, width: 100%, { set par(first-line-indent: 0em); [*Theorem #context theorems.display().* #emph(body)] })
}
#let lemmas = counter("lemma")
#let lemma(body) = {
  lemmas.step()
  block(above: 1.15em, below: 1.15em, width: 100%, { set par(first-line-indent: 0em); [*Lemma #context lemmas.display().* #emph(body)] })
}
#let proof(body) = block(above: 1em, below: 1.2em, width: 100%, { set par(first-line-indent: 0em); [_Proof._ #body #h(1fr) $square$] })

#align(center)[
  #text(size: 17pt)[#title]
  #v(.5em)
  Ramiz Arda Ünal
  #v(-.1em)
  30 December 2026
]
#v(.9em)
#pad(x: 1.1cm)[
  #set text(size: 9.5pt)
  #set par(first-line-indent: 0em)
  *Abstract.* We give a function of a number $n$ and a time $t$ that contains one constant $K$ of 91 digits. For $n = 0, 1, dots, 25$ it moves a pen along the capital letters A to Z. We prove this with exact integer arithmetic. We also prove that changing any single digit of $K$ changes a letter, how many digits each letter needs, and that no shorter number in the interval around $K$ draws the alphabet.
]

= The function

Let
#block(above: .9em, below: .9em, width: 100%, align(center, {
  set par(first-line-indent: 0em, justify: false)
  $K = #data.K.slice(0, 48)$
  linebreak()
  h(4.35em)
  $#data.K.slice(48).$
}))
For $n = 0, 1, dots, 25$ and $0 <= t <= 7$ let
$ z_n (t) = integral_t^(t+1) (ceil(K^(n-i) dot 4^(ceil(s))) mod 3) dif s. $ <f>
Here $K^(n-i) = K^n (cos ln K - i sin ln K)$. The ceiling and the remainder are taken separately on the real part and on the imaginary part, and the remainder is $0$, $1$ or $2$. The real part of $z_n (t)$ is how far across the pen is at time $t$, and the imaginary part is how far up.

For $k = 1, dots, 8$ put
$ v_(n,k) = ceil(K^(n-i) dot 4^k) mod 3. $ <v>
Each $v_(n,k)$ is one of nine points, and we write it as two digits, across and then up.

#lemma[For $m = 0, 1, dots, 6$ and $0 <= theta <= 1$,
#plain($z_n (m + theta) = (1 - theta) v_(n,m+1) + theta v_(n,m+2).$)
So the pen starts at $v_(n,1)$ and visits $v_(n,2), dots, v_(n,8)$ along straight lines.]
#proof[For $m < s <= m+1$ we have $ceil(s) = m+1$, so the integrand in @f is $v_(n,m+1)$. The interval from $m + theta$ to $m + 1 + theta$ has length $1 - theta$ in $(m, m+1]$ and length $theta$ in #box($(m+1, m+2]$).]

#theorem[For every $n = 0, 1, dots, 25$ the points $v_(n,1), dots, v_(n,8)$ are the ones in @table.] <t1>

#let glyph(w) = {
  let p = w.split(" ").map(q => (int(q.at(0)), int(q.at(1))))
  let xs = p.map(q => q.at(0))
  let u = 7.4pt
  let r = 1.45pt
  let off = (2 - calc.max(..xs) - calc.min(..xs)) / 2
  let at(q) = ((q.at(0) + off) * u + r, (2 - q.at(1)) * u + r)
  box(width: 2 * u + 2 * r, height: 2 * u + 2 * r, {
    for (a, b) in p.zip(p.slice(1)) {
      place(line(start: at(a), end: at(b), stroke: (thickness: 1.4pt, cap: "round")))
    }
    for q in p { let (x, y) = at(q); place(dx: x - r, dy: y - r, circle(radius: r, fill: black)) }
  })
}
#let rows = data.letters.pairs().enumerate().map(((i, (l, w))) => (
  $#i$, glyph(w), text(size: 7.8pt, w),
))
#figure(
  {
    set par(first-line-indent: 0em, justify: false)
    let half(r) = table(
      columns: (auto, auto, auto), align: (right + horizon, center + horizon, left + horizon),
      stroke: none, inset: (x: 3.6pt, y: 2.3pt),
      table.hline(stroke: .6pt),
      table.header($n$, [path], [$v_(n,1) space dots space v_(n,8)$]),
      table.hline(stroke: .4pt),
      ..r.flatten(),
      table.hline(stroke: .6pt),
    )
    set text(size: 9pt)
    grid(columns: 3, column-gutter: 1fr, half(rows.slice(0, 9)), half(rows.slice(9, 18)), half(rows.slice(18)))
  },
  caption: [The eight points of each letter, and the path through them.],
  kind: table,
) <table>

= Proof of Theorem 1

By @v there are $26 dot 8 dot 2 = 416$ real numbers to round up:
$ K^n 4^k cos ln K quad "and" quad -K^n 4^k sin ln K. $ <x>
The power $K^n$ is an exact fraction. So we need bounds for $cos ln K$ and $sin ln K$ that are close enough to decide every ceiling.

#lemma[(a) If $abs(z) <= 1\/3$, then $ln (1+z)/(1-z) = 2 sum_(j>=0) z^(2j+1)/(2j+1)$, and $sum_(j>=J) abs(z)^(2j+1)/(2j+1) <= 2 abs(z)^(2J+1)$ for every $J >= 0$. #linebreak()
(b) If $0 <= x <= 1\/64$, then $sum_(j>=J) x^j \/ j! <= 2 x^J \/ J!$ for every $J >= 0$. This bounds the terms left out of the series of $cos x$ and $sin x$.]
#proof[The sum in (a) is at most $abs(z)^(2J+1) (1 + 1\/9 + 1\/81 + dots.c)$, and the sum in (b) is at most $x^J \/ J! dot (1 + 1\/64 + 1\/64^2 + dots.c)$.]

The program holds every real number $x$ as two integers $ell <= 2^640 x <= h$. Each operation rounds $ell$ down and $h$ up. It takes $ln K$ from (a), written as $ln (K\/2^12) + 12 ln 2$. It takes the cosine and sine of $2^(-10) ln K$ from (b), and doubles the angle ten times with $cos 2x = cos^2 x - sin^2 x$ and $sin 2x = 2 sin x cos x$. Multiplying by the exact number $K^n 4^k$ gives two bounds for each number in @x. If both bounds have the same ceiling, that is the ceiling of the number.

This happens for all 416 numbers, and the remainders are those in @table. None of the 416 numbers is closer than $0.00019$ to an integer. #h(1fr) $square$

= The digits of $K$

#theorem[If any one of the 91 digits of $K$ is replaced by a different digit, at least one letter changes.]
#proof[There are $91 dot 9 = 819$ such numbers. For each one the program finds an $n$ and certifies, as in Section 2, eight points that differ from those in @table.]

#theorem[For $n = 0, dots, 23$ let $d_n$ be
#align(center)[$6, 10, 14, 18, 21, 25, 28, 32, 36, 39, 43, 47, 51, 54, 58, 61, 65, 69, 73, 76, 80, 83, 87, 91.$]
Every real number that starts with the first $d_n$ digits of $K$ draws letter $n$ as in @table. The first $d_n - 1$ digits are not enough. For the letters Y and Z the first 90 digits are not enough.]
#proof[The numbers that start with given digits lie in an interval $[a, b]$. For $A$ in this interval
#plain($abs(dif / (dif A) A^(n-i)) = abs(n - i) A^(n-1) <= (n+1) A^(n-1),$)
so between $a$ and $b$ neither part of $A^(n-i)$ moves by more than $(n+1) (b - a) max(a^(n-1), b^(n-1))$. The program adds this to the bounds at $a$ and decides the ceilings, and it halves the interval where the bounds are too wide. This proves the first statement. For the other two, it continues the shorter list of digits with only zeros or only nines, and one of these two numbers gives a different letter.]

#theorem[Let $I$ be the largest interval that contains $K$ and in which every number draws the alphabet of @table. Every number in $I$ has at least 91 digits.]
#proof[Let $K^- = 4213.015 dots 302303$ and $K^+ = K^- + 10^(-86)$ be the two neighbours of $K$ with 90 digits. The program certifies that neither of them draws the alphabet. So $I$ lies strictly between them. A number there has four digits before the point, and with 90 digits or fewer it would be a multiple of $10^(-86)$. There is none between $K^-$ and $K^+$.]

#pagebreak(weak: true)
= Checking the proof

The code is at #link("https://github.com/RamizUnal/remainder")[github.com/RamizUnal/remainder]. The command
#align(center, block(above: .9em, below: .9em, raw("python3 verify.py")))
checks all four theorems in a few seconds. It needs only Python and no packages. A second program, `independent.py`, checks them again with the interval library Arb @arb and shares no code with the first.

= What is not claimed

That the paths look like letters is for the reader to judge from @table. We do not claim that @f is the shortest function that draws the alphabet, or that no shorter constant exists outside $I$. The constant was found by a computer search, and nothing here depends on that search.

#bibliography("references.bib", title: "References", style: "ieee")
