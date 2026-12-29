// Build:  typst compile --root . paper/proof.typ paper/proof.pdf
//
// Every figure and table is drawn from letters.json, the table that verify.py checks.
// The letter shapes in Figure 1 come from alphabet.svg.

#let data = json("/letters.json")
#let names = data.letters.keys()
#let words = data.letters.values().map(w => w.split(" ").map(q => (int(q.at(0)), int(q.at(1)))))
#let digits = data.K.replace(".", "").clusters()
#let needed = (6, 10, 14, 18, 21, 25, 28, 32, 36, 39, 43, 47, 51, 54, 58, 61, 65, 69, 73, 76, 80, 83, 87, 91)

#let title = "A function that draws the alphabet"
#let author = "Ramiz Arda Ünal"

// ------------------------------------------------------------------ style

#let gray = luma(72%)
#let rule = .5pt
#let small = 9.2pt

#set document(title: title, author: author, date: datetime(year: 2026, month: 12, day: 30),
  keywords: ("alphabet", "computer-assisted proof", "interval arithmetic"))
#set page(
  paper: "a4", margin: (x: 3.1cm, top: 3.1cm, bottom: 2.9cm), header-ascent: 38%,
  header: context {
    let p = counter(page).get().first()
    set text(size: 8.6pt)
    if p > 1 {
      if calc.even(p) [#p #h(1fr) #smallcaps(author) #h(1fr) #hide[#p]]
      else [#hide[#p] #h(1fr) #smallcaps(title) #h(1fr) #p]
    }
  },
  footer: context if counter(page).get().first() == 1 { align(center, text(size: 8.6pt)[1]) },
)
#set text(font: "New Computer Modern", size: 10.8pt, lang: "en", overhang: false)
#set par(justify: true, leading: .64em, spacing: .64em, first-line-indent: 1.5em)
#set heading(numbering: "1.")
#show heading: it => block(above: 2em, below: 1em, width: 100%, align(center, text(
  size: 10.8pt, weight: "regular", smallcaps[#if it.numbering != none [#counter(heading).display() #h(.35em)]#it.body],
)))
#set math.equation(numbering: "(1)")
#show math.equation.where(block: true): set block(above: 1.05em, below: 1.05em)
#show raw: set text(font: "DejaVu Sans Mono", size: 8.6pt)

#set figure(gap: 1.1em)
#show figure.caption: it => block(width: 88%, {
  set text(size: small)
  set par(first-line-indent: 0em, leading: .56em)
  [#smallcaps[#it.supplement #context it.counter.display(it.numbering).]#h(.45em)#it.body]
})
#show figure.where(kind: table): set figure.caption(position: top)
#show figure.where(kind: image): set block(above: 1.9em, below: 1.9em)
#show figure.where(kind: table): set block(above: 1.9em, below: 1.9em)

// Theorems and lemmas are figures, so that they can be referred to.
#let statement(kind) = body => figure(kind: kind, supplement: kind, numbering: "1", body)
#let theorem = statement("Theorem")
#let lemma = statement("Lemma")
#let as-statement(it) = {
  set align(left)
  block(above: 1.25em, below: 1.25em, width: 100%, breakable: false, sticky: true, {
    set par(first-line-indent: 0em)
    [*#it.supplement #context it.counter.display(it.numbering).*#h(.45em)#emph(it.body)]
  })
}
#show figure.where(kind: "Theorem"): as-statement
#show figure.where(kind: "Lemma"): as-statement
#let qed = [#h(1fr)#box[#h(1em)$square$]]
#let proof(of: none, body) = block(above: 1.1em, below: 1.35em, width: 100%, {
  set par(first-line-indent: (amount: 1.5em, all: false))
  [#emph(if of == none [Proof.] else [Proof of #of.])#h(.45em)#body#qed]
})
#show ref: it => {
  let e = it.element
  if e != none and e.func() == math.equation {
    link(e.location(), numbering("(1)", ..counter(math.equation).at(e.location())))
  } else { it }
}
#let plain(body) = math.equation(block: true, numbering: none, body)

// --------------------------------------------------------------- pictures

#let shapes = {
  let found = (:)
  for g in xml("/paper/alphabet.svg").first().children.filter(c => type(c) == dictionary and c.tag == "g") {
    for p in g.children { found.insert(p.attrs.id, (width: int(p.attrs.data-width), d: p.attrs.d)) }
  }
  found
}
#let letter(name, unit) = {
  let g = shapes.at(name)
  image(bytes("<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 " + str(g.width)
    + " 860'><path transform='translate(0 790) scale(1 -1)' d='" + g.d + "'/></svg>"),
    format: "svg", width: g.width * unit, height: 860 * unit, alt: "The letter " + name)
}

#let alphabet = {
  let cell(n) = stack(spacing: .5em, letter(names.at(n), .036pt), text(size: 8pt, fill: luma(35%), $#n$))
  let row(ns) = grid(columns: ns.map(_ => auto), column-gutter: 1fr, align: center + bottom, ..ns.map(cell))
  stack(spacing: 1.5em, row(range(13)), row(range(13, 26)))
}

// The pen of letter n at time t: the integrand on the left, the path on the right.
#let pen(n, t) = {
  let w = words.at(n)
  let m = calc.floor(t)
  let f = t - m
  let z = (0, 1).map(j => (1 - f) * w.at(m).at(j) + f * w.at(m + 1).at(j))
  let (u, v) = (1cm, .74cm)           // one unit of s, one unit of height
  let x0 = 1.05cm
  let height = 2 * v
  let line(a, b, ..s) = place(std.line(start: a, end: b, ..s))
  let plot(j, name) = box(width: x0 + 8 * u + .35cm, height: height + .15cm, {
    let at(s, y) = (x0 + s * u, height - y * v)
    for y in (0, 1, 2) {
      line(at(0, y), at(8, y), stroke: .35pt + luma(82%))
      place(dx: x0 - 1em, dy: height - y * v - .32em, text(size: 8pt, $#y$))
    }
    for s in (t, t + 1) {
      line((x0 + s * u, -.18cm), (x0 + s * u, height + .62cm), stroke: (paint: luma(45%), thickness: .6pt, dash: "dashed"))
    }
    for (a, b, k) in ((t, m + 1, m), (m + 1, t + 1, m + 1)) {
      let y = w.at(k).at(j)
      if y > 0 { place(dx: x0 + a * u, dy: height - y * v, rect(width: (b - a) * u, height: y * v, fill: gray)) }
    }
    for k in range(8) {
      let y = w.at(k).at(j)
      line(at(k, y), at(k + 1, y), stroke: 1.3pt)
      let (x, yy) = at(k + 1, y)
      place(dx: x - 1.7pt, dy: yy - 1.7pt, circle(radius: 1.7pt, fill: black))
    }
    place(dx: 0cm, dy: height / 2 - .5em, text(size: small, name))
  })
  let axis = box(width: x0 + 8 * u + .35cm, height: .85cm, {
    for s in range(9) { place(dx: x0 + s * u - .5cm, dy: 0pt, box(width: 1cm, align(center, text(size: 8pt, $#s$)))) }
    place(dx: x0 + 8 * u + .2cm, dy: 0pt, text(size: small, $s$))
    for (s, l) in ((t, $t$), (t + 1, $t + 1$)) {
      place(dx: x0 + s * u - .5cm, dy: 1.4em, box(width: 1cm, align(center, text(size: small, l))))
    }
  })
  let g = 1.62cm
  let path = box(width: 2 * g + .5cm, height: 2 * g + .5cm, {
    let at(p) = (p.at(0) * g + .25cm, (2 - p.at(1)) * g + .25cm)
    let dot(p, r, ..s) = { let (x, y) = at(p); place(dx: x - r, dy: y - r, circle(radius: r, ..s)) }
    for (a, b) in w.zip(w.slice(1)) { line(at(a), at(b), stroke: (paint: gray, thickness: 1.2pt)) }
    for x in range(3) { for y in range(3) { dot((x, y), 1.5pt, fill: gray) } }
    let done = w.slice(0, m + 1) + (z,)
    for (a, b) in done.zip(done.slice(1)) { line(at(a), at(b), stroke: (thickness: 2.4pt, cap: "round")) }
    dot(z, 4.2pt, fill: white, stroke: 1.6pt)
    let (x, y) = at(z)
    place(dx: x + .32cm, dy: y - .3cm, text(size: small, $z_#n (t)$))
  })
  grid(columns: (auto, auto), column-gutter: 1fr, align: (left + top, right + top),
    pad(top: .2cm, stack(plot(0, [Re]), .7cm, plot(1, [Im]), .55cm, axis)),
    path)
}

// The digits of K, with each letter above the last digit that it needs.
#let ruler = {
  let per = 31
  let last = needed + (91, 91)
  let cell(i) = {
    let here = range(26).filter(n => last.at(n) == i + 1).map(n => names.at(n)).join()
    let mark = here != none
    stack(spacing: .42em,
      box(height: .8em, align(bottom, if mark { box(width: 0pt, align(center, box(width: 3em, text(size: 8.6pt, weight: "bold", here)))) })),
      std.line(length: .32em, angle: 90deg, stroke: if mark { .7pt } else { 0pt + white }),
      text(size: 10pt, fill: if mark { black } else { luma(42%) }, digits.at(i) + if i == 3 { box(width: 0pt, text(fill: black)[#h(.42em).]) }))
  }
  stack(spacing: 1.15em, ..range(0, 91, step: per).map(a => grid(
    columns: (1fr,) * per, align: center + bottom,
    ..range(a, calc.min(a + per, 91)).map(cell))))
}

// ------------------------------------------------------------------- text

#v(.2cm)
#align(center)[
  #set par(first-line-indent: 0em, justify: false)
  #text(size: 17.5pt, title)
  #v(.75em)
  #text(size: 11pt, smallcaps(author))
  #v(.15em)
  #text(size: small)[30 December 2026]
]
#v(1.1em)
#pad(x: 1.15cm)[
  #set text(size: small)
  #set par(first-line-indent: 0em, leading: .58em)
  #smallcaps[Abstract.]#h(.45em) We give a function of a number $n$ and a time $t$ that contains one constant $K$ of 91 digits. For $n = 0, 1, dots, 25$ it moves a pen along the capital letters A to Z. We prove this with exact integer arithmetic. We also prove that changing any single digit of $K$ changes a letter, how many digits each letter needs, and that no shorter number in the interval around $K$ draws the alphabet.
]

#figure(alphabet, caption: [The letters for $n = 0, 1, dots, 25$. A dot is larger where the pen stops more often.]) <letters>

= The function

Let
#plain($
  K = & #data.K.slice(0, 48) \
  & #data.K.slice(48).
$)
For $n = 0, 1, dots, 25$ and $0 <= t <= 7$ let
$ z_n (t) = integral_t^(t+1) (ceil(K^(n-i) dot 4^(ceil(s))) mod 3) dif s. $ <f>
Here $K^(n-i) = K^n (cos ln K - i sin ln K)$. The ceiling and the remainder are taken separately on the real part and on the imaginary part, and the remainder is $0$, $1$ or $2$. The real part of $z_n (t)$ is how far across the pen is at time $t$, and the imaginary part is how far up. @letters shows the paths.

For $k = 1, dots, 8$ put
$ v_(n,k) = ceil(K^(n-i) dot 4^k) mod 3. $ <v>
Each $v_(n,k)$ is one of nine points, and we write it as two digits, across and then up.

#lemma[For $m = 0, 1, dots, 6$ and $0 <= theta <= 1$,
#plain($ z_n (m + theta) = (1 - theta) v_(n,m+1) + theta v_(n,m+2). $)
So the pen starts at $v_(n,1)$ and visits $v_(n,2), dots, v_(n,8)$ along straight lines.] <lines>
#proof[For $m < s <= m+1$ we have $ceil(s) = m+1$, so the integrand in @f is $v_(n,m+1)$. The interval from $m + theta$ to $m + 1 + theta$ has length $1 - theta$ in $(m, m+1]$ and length $theta$ in #box($(m+1, m+2]$). @window shows an example.]

#figure(pen(17, 6.4), kind: image, caption: [@lines for $n = 17$ and $t = 6.4$. The integrand is constant between whole numbers. The two grey areas are $0.4$ and $0.6$, so the pen is at $z_17 (t) = 0.4 + 0.6 i$.]) <window>

#theorem[For every $n = 0, 1, dots, 25$ the points $v_(n,1), dots, v_(n,8)$ are the ones in @table.] <draws>

#figure({
  set text(size: small)
  set par(first-line-indent: 0em, justify: false)
  let part(a, b) = table(
    columns: (1.5em, 1.7em, 1fr), align: (right, center, left), stroke: none,
    inset: (x: 2.5pt, y: 3.6pt),
    table.hline(stroke: .9pt),
    table.header($n$, [], $v_(n,1) med dots.c med v_(n,8)$),
    table.hline(stroke: rule),
    ..range(a, b).map(n => ($#n$, strong(names.at(n)), text(size: 8.7pt, box(data.letters.at(names.at(n)))))).flatten(),
    ..if b == 26 { ([], [], hide[0]) },
    table.hline(stroke: .9pt),
  )
  grid(columns: (1fr,) * 3, column-gutter: .55cm, part(0, 9), part(9, 18), part(18, 26))
}, caption: [The eight points of each letter.], kind: table) <table>

= Proof of @draws

By @v there are $26 dot 8 dot 2 = 416$ real numbers to round up:
$ K^n 4^k cos ln K quad "and" quad -K^n 4^k sin ln K. $ <x>
The power $K^n$ is an exact fraction. So we need bounds for $cos ln K$ and $sin ln K$ that are close enough to decide every ceiling.

#lemma[
  #set enum(numbering: "(a)", indent: 0em, body-indent: .5em, spacing: 1.2em)
  #v(-.2em)
  + If $abs(z) <= 1\/3$, then $display(ln (1+z)/(1-z) = 2 sum_(j>=0) z^(2j+1)/(2j+1))$, and $display(sum_(j>=J) abs(z)^(2j+1)/(2j+1) <= 2 abs(z)^(2J+1))$ for every $J >= 0$.
  + If $0 <= x <= 1\/64$, then $display(sum_(j>=J) x^j/j! <= 2 x^J/J!)$ for every $J >= 0$. This bounds the terms left out of the series of $cos x$ and $sin x$.
] <tails>
#proof[The sum in (a) is at most $abs(z)^(2J+1) (1 + 1\/9 + 1\/81 + dots.c)$, and the sum in (b) is at most $x^J \/ J! dot (1 + 1\/64 + 1\/64^2 + dots.c)$.]

#proof(of: [@draws])[The program holds every real number $x$ as two integers $ell$ and $h$ with $ell <= 2^640 x <= h$, and each operation rounds $ell$ down and $h$ up. This is interval arithmetic @tucker. It takes $ln K$ from @tails (a), written as $ln (K\/2^12) + 12 ln 2$. It takes the cosine and sine of $2^(-10) ln K$ from @tails (b), and doubles the angle ten times with $cos 2x = cos^2 x - sin^2 x$ and $sin 2x = 2 sin x cos x$. Multiplying by the exact number $K^n 4^k$ gives two bounds for each number in @x. If both bounds have the same ceiling, that is the ceiling of the number.

This happens for all 416 numbers, and the remainders are those in @table. None of the 416 numbers is closer than $0.00019$ to an integer.]

= The digits of $K$

#theorem[If any one of the 91 digits of $K$ is replaced by a different digit, at least one letter changes.] <change>
#proof[There are $91 dot 9 = 819$ such numbers. For each one the program finds an $n$ and certifies, as in the proof of @draws, eight points that differ from those in @table.]

#theorem[Let $d_n$ be the numbers below.
#v(.2em)
#align(center, {
  set text(size: 8.6pt)
  table(columns: 25, stroke: none, inset: (x: 2.35pt, y: 3pt), align: center,
    table.hline(stroke: rule),
    [], ..names.slice(0, 24).map(l => strong(text(style: "normal", l))),
    $d_n$, ..needed.map(d => $#d$),
    table.hline(stroke: rule))
})
#v(.2em)
Every real number that starts with the first $d_n$ digits of $K$ draws letter $n$ as in @table. The first $d_n - 1$ digits are not enough. For the letters Y and Z the first 90 digits are not enough.] <need>

@ruler marks these places in $K$.

#figure(ruler + v(.3em), kind: image, caption: [The 91 digits of $K$. Each letter stands above the last digit that it needs.]) <ruler>

#proof(of: [@need])[The numbers that start with given digits lie in an interval $[a, b]$. For $A$ in this interval
#plain($ abs(dif / (dif A) A^(n-i)) = abs(n - i) A^(n-1) <= (n+1) A^(n-1), $)
so between $a$ and $b$ neither part of $A^(n-i)$ moves by more than
#plain($ (n+1) (b - a) max(a^(n-1), b^(n-1)). $)
The program adds this to the bounds at $a$ and decides the ceilings, and it halves the interval where the bounds are too wide. This proves the first statement. For the other two, it continues the shorter list of digits with only zeros or only nines, and one of these two numbers gives a different letter.]

#theorem[Let $I$ be the largest interval that contains $K$ and in which every number draws the alphabet of @table. Every number in $I$ has at least 91 digits.] <short>
#proof[Let $K^- = 4213.015 dots 302303$ and $K^+ = K^- + 10^(-86)$ be the two neighbours of $K$ with 90 digits. The program certifies that neither of them draws the alphabet. So $I$ lies strictly between them. A number there has four digits before the point, and with 90 digits or fewer it would be a multiple of $10^(-86)$. There is none between $K^-$ and $K^+$.]

= Checking the proof

The code is at #link("https://github.com/RamizUnal/remainder")[github.com/RamizUnal/remainder]. The command
#align(center, block(above: 1em, below: 1em, raw("python3 verify.py")))
checks all four theorems in a few seconds. It needs only Python and no packages. A second program, `independent.py`, checks them again with the interval library Arb @arb and shares no code with the first.

= What is not claimed

That the paths look like letters is for the reader to judge from @letters. We do not claim that @f is the shortest function that draws the alphabet, or that no shorter constant exists outside $I$. The constant was found by a computer search, and nothing here depends on that search. Tupper's formula also reads a picture from one long number @tupper.

#show bibliography: set text(size: small)
#show bibliography: set heading(numbering: none)
#bibliography("references.bib", title: "References", style: "ieee")
