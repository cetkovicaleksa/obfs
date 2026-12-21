// Frame shared by `algorithm` and `procedure`: a figure of kind
// "algorithm", ruled above and below, with the input and output first.
#let algorithm-frame(caption, placement, io, body) = figure(
  kind: "algorithm",
  supplement: [Алгоритам],
  caption: caption,
  placement: placement,
  align(left, block(
    width: 100%,
    stroke: (top: 0.8pt, bottom: 0.8pt),
    inset: (y: 0.7em),
    {
      set par(first-line-indent: 0pt, justify: false)
      io
      v(0.7em, weak: true)
      line(length: 100%, stroke: 0.4pt)
      v(0.7em, weak: true)
      body
    },
  )),
)
