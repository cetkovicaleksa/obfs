// The thesis layout, applied once with `#show: thesis` at the top of the
// main file. For now it only sets what the results need; the full layout
// goes here later, so the chapters do not change.
#let thesis(body) = {
  import "@preview/zero:0.6.1": set-num

  set text(lang: "sr")
  // Decimal comma, in tables and chart ticks alike.
  set-num(decimal-separator: ",")

  // Tables: caption above, rules above and below the header and at the end.
  show figure.where(kind: table): set figure.caption(position: top)
  set table(
    stroke: (_, y) => (
      top: if y == 0 { 0.8pt } else if y == 1 { 0.4pt },
    ),
    inset: (x: 0.5em, y: 0.4em),
  )
  show table: set text(size: 0.9em, hyphenate: false)
  show table: set par(justify: false)
  show table: it => box(stroke: (bottom: 0.8pt), it)

  body
}
