// Drawings and charts of this thesis. A chapter imports them as a module,
//   #import "../figures.typ" as own
// and shows one with a caption and a label of its own:
//   #figure(own.ring(), caption: [..]) <fig:ring>
//   #plot(own.path-length(), caption: [..]) <plt:path-length>
//
// Each function returns the drawing alone and is named as its label. The
// look follows the drawings of the package: black lines of 0.6 pt, shades
// of grey and no colour, so that a printout reads the same; text in the
// font of the document, slightly smaller. Split the file by chapter when
// it grows.
#import "prelude.typ": *
#import "@preview/cetz:0.5.3"
#import "@preview/lilaq:0.6.0" as lq

#let ink = black
#let line-thin = 0.6pt
#let shade-dark = luma(70) // what the drawing is about
#let shade-light = luma(225) // what it is compared with

/// A cycle of `n` vertices with the vertex `source` filled.
///
/// ```typ
/// #figure(own.ring(n: 6, source: 0), caption: [Циклус са шест чворова]) <fig:ring>
/// ```
#let ring(n: 6, source: 0, radius: 1.2, unit: 1cm) = cetz.canvas(length: unit, {
  import cetz.draw: *
  let at(k) = (radius * calc.cos(90deg - k * 360deg / n), radius * calc.sin(90deg - k * 360deg / n))
  for k in range(n) {
    line(at(k), at(calc.rem(k + 1, n)), stroke: line-thin + ink)
  }
  for k in range(n) {
    let is-source = k == source
    circle(at(k), radius: 0.3, fill: if is-source { shade-dark } else { white }, stroke: line-thin + ink)
    content(at(k), text(size: 0.9em, fill: if is-source { white } else { ink }, $#k$))
  }
})

/// Number of buckets on a path of the Path ORAM tree, L + 1 with
/// L = ceil(log2 N), against the number of blocks N. Computed from the
/// expression, not measured.
///
/// ```typ
/// #plot(own.path-length(), caption: [Дужина путање]) <plt:path-length>
/// ```
#let path-length(width: 9cm, height: 5.5cm) = {
  let blocks = range(1, 7).map(k => (1, 2, 5).map(f => f * calc.pow(10, k))).flatten()
  let buckets = blocks.map(n => calc.ceil(calc.log(n, base: 2)) + 1)
  lq.diagram(
    width: width,
    height: height,
    xscale: "log",
    xlabel: [број блокова $N$],
    ylabel: [чворова на путањи, $L + 1$],
    lq.plot(blocks, buckets, mark: "o", mark-size: 3pt, stroke: line-thin + ink, color: ink),
  )
}
