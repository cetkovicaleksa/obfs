// Drawings of the theory: BFS on a chain, the Path ORAM tree and bursts
// without and with padding. Each function returns content that goes into
// `figure(..)` or `notefigure(..)`; `fig.typ` lists the public ones.
#import "@preview/cetz:0.5.3"
#import "../config.typ": config

#let ink = black
#let line-thin = 0.6pt
#let line-thick = 1.5pt
#let shade-path = luma(225) // buckets on the path that was read
#let shade-head = luma(70) // access to the vertex record
#let shade-real = luma(185) // access to a neighbour

// --- Figure 2.1: BFS on a chain -------------------------------------------

/// The chain 0-1-...-(n-1) with the source vertex filled.
///
/// ```typ
/// #figure(fig.chain(n: 7, source: 3), caption: [Ланац са седам чворова])
/// ```
#let chain(n: 5, source: 1, unit: 1cm) = cetz.canvas(length: unit, {
  import cetz.draw: *
  let gap = 1.7
  for v in range(1, n) {
    line(((v - 1) * gap, 0), (v * gap, 0), stroke: line-thin + ink)
  }
  for v in range(n) {
    let is-source = v == source
    circle(
      (v * gap, 0),
      radius: 0.33,
      fill: if is-source { shade-head } else { white },
      stroke: line-thin + ink,
    )
    content((v * gap, 0), text(fill: if is-source { white } else { ink }, $#v$))
  }
})

/// BFS from vertex 1 on the chain of five vertices: the order of
/// processing and the burst sizes.
///
/// ```typ
/// #figure(fig.chain-bfs(), caption: [Претрага у ширину из чвора 1]) <fig:chain-bfs>
/// ```
#let chain-bfs() = {
  let order = (1, 0, 2, 3, 4)
  let degree = (2, 1, 2, 2, 1)
  let cells(values) = values.map(v => $#v$)
  set text(size: 0.9em)
  stack(
    spacing: 1.3em,
    chain(),
    grid(
      columns: 6,
      align: (x, _) => if x == 0 { left } else { center },
      inset: (x: 0.7em, y: 0.38em),
      stroke: (_, y) => if y > 0 { (top: 0.4pt) },
      [корак $i$], ..cells(range(5)),
      [обрађени чвор $v_i$], ..cells(order),
      [степен $deg(v_i)$], ..cells(degree),
      [приступа $1 + deg(v_i)$], ..cells(degree.map(d => d + 1)),
    ),
  )
}

// --- Figures 2.2 and 2.3: Path ORAM tree with four leaves -----------------

/// A Path ORAM tree with four leaves. `buckets` maps a bucket (R, A, B,
/// L0 to L3) to the blocks it holds, `path` lists the buckets of the path
/// that is read, drawn shaded and with thick edges; `z` is the number of
/// places in a bucket.
///
/// ```typ
/// #figure(
///   fig.oram-tree(buckets: (R: ($b_1$,), L3: ($b_2$,)), path: ("R", "B", "L3")),
///   caption: [Стабло послије приступа блоку $b_2$],
/// )
/// ```
#let oram-tree(buckets: (:), path: (), z: 2, unit: 1cm) = cetz.canvas(length: unit, {
  import cetz.draw: *
  let slot-w = 0.62
  let slot-h = 0.52
  let positions = (
    R: (3, 2.7),
    A: (1, 1.35),
    B: (5, 1.35),
    L0: (0, 0),
    L1: (2, 0),
    L2: (4, 0),
    L3: (6, 0),
  )
  let names = (
    R: $R$,
    A: $A$,
    B: $B$,
    L0: $L_0$,
    L1: $L_1$,
    L2: $L_2$,
    L3: $L_3$,
  )
  let edges = (("R", "A"), ("R", "B"), ("A", "L0"), ("A", "L1"), ("B", "L2"), ("B", "L3"))

  for (parent, child) in edges {
    let (px, py) = positions.at(parent)
    let (cx, cy) = positions.at(child)
    let on-path = parent in path and child in path
    line(
      (px, py - slot-h / 2),
      (cx, cy + slot-h / 2),
      stroke: if on-path { line-thick + ink } else { line-thin + luma(110) },
    )
  }

  for (name, (x, y)) in positions {
    let on-path = name in path
    let blocks = buckets.at(name, default: ())
    let left = x - z * slot-w / 2
    for k in range(z) {
      rect(
        (left + k * slot-w, y - slot-h / 2),
        (left + (k + 1) * slot-w, y + slot-h / 2),
        fill: if on-path { shade-path } else { white },
        stroke: (if on-path { 1pt } else { line-thin }) + ink,
      )
      if k < blocks.len() {
        content((left + (k + 0.5) * slot-w, y), blocks.at(k))
      }
    }
    if name.starts-with("L") {
      content((x, y - slot-h / 2 - 0.12), anchor: "north", names.at(name))
    } else {
      content((left - 0.14, y), anchor: "east", names.at(name))
    }
  }
})

#let b(i) = $b_#i$

/// The tree of the example in its initial state, with the state of the
/// client next to it.
///
/// ```typ
/// #figure(fig.oram-structure(), caption: [Path ORAM са четири листа]) <fig:oram-structure>
/// ```
#let oram-structure() = {
  set text(size: 0.9em)
  let title(body) = align(center, text(size: 0.95em, body))
  grid(
    columns: (auto, auto),
    column-gutter: 2.2em,
    row-gutter: 0.9em,
    align: (center + bottom, center + horizon),
    oram-tree(buckets: (R: (b(4),), A: (b(3),), L1: (b(1),), L3: (b(2),))),
    stack(
      spacing: 1em,
      grid(
        columns: 2,
        align: center,
        inset: (x: 0.7em, y: 0.34em),
        stroke: (_, y) => if y > 0 { (top: 0.4pt) },
        [блок], [лист],
        b(1), $1$,
        b(2), $3$,
        b(3), $0$,
        b(4), $2$,
      ),
      $S = emptyset$,
    ),

    title[сервер: стабло, $L = 2$, $Z = 2$], title[клијент],
  )
}

/// One panel of an example: the tree after an access (arguments of
/// `oram-tree`), with a `note` under it.
///
/// ```typ
/// #fig.oram-access(buckets: (R: ($b_1$,)), path: ("R", "A", "L1"), note: [(а) први приступ])
/// ```
#let oram-access(buckets: (:), path: (), note: none) = stack(
  spacing: 0.9em,
  oram-tree(buckets: buckets, path: path),
  align(center, text(size: 0.9em, note)),
)

/// Two consecutive accesses to block b1 in the tree of `oram-structure`,
/// side by side. Wider than the text, so it goes into a `wideblock`.
///
/// ```typ
/// #wideblock[
///   #figure(fig.oram-accesses(), caption: [Два узастопна приступа блоку $b_1$]) <fig:oram-accesses>
/// ]
/// ```
#let oram-accesses() = grid(
  columns: (1fr, 1fr),
  column-gutter: 1.5em,
  align: center + top,
  oram-access(
    buckets: (R: (b(1), b(4)), A: (b(3),), L3: (b(2),)),
    path: ("R", "A", "L1"),
    note: [(а) први приступ: прочитана путања $P(1)$, \ блок $b_1$ премјештен са листа 1 на лист 3],
  ),
  oram-access(
    buckets: (R: (b(1),), A: (b(3),), B: (b(4),), L3: (b(2),)),
    path: ("R", "B", "L3"),
    note: [(б) други приступ: прочитана путања $P(3)$, \ блок $b_1$ премјештен са листа 3 на лист 0],
  ),
)

// --- Figure 2.4: bursts without and with padding --------------------------

/// One column of unit boxes per processed vertex: one for the vertex
/// record, `degree` for its neighbours, and dummy accesses up to `budget`.
/// `order` is the vertices in the order of processing, `degree` their
/// degrees.
///
/// ```typ
/// #fig.burst-columns((1, 0, 2), (2, 1, 1), budget: 2)
/// ```
#let burst-columns(order, degree, budget: none, unit: 0.42cm) = cetz.canvas(length: unit, {
  import cetz.draw: *
  let gap = 1.45
  for (i, d) in degree.enumerate() {
    let x = i * gap
    let total = if budget == none { 1 + d } else { 1 + budget }
    for k in range(total) {
      let (fill, stroke) = if k == 0 {
        (shade-head, line-thin + ink)
      } else if k <= d {
        (shade-real, line-thin + ink)
      } else {
        (white, (paint: ink, thickness: line-thin, dash: "densely-dashed"))
      }
      rect((x, k), (x + 1, k + 1), fill: fill, stroke: stroke)
    }
    content((x + 0.5, -0.25), anchor: "north", text(size: 8pt, $#order.at(i)$))
  }
})

/// Bursts of BFS from vertex 1 on the chain, without padding and padded
/// to 1 + B, with a key. Sized for the note column.
///
/// ```typ
/// #notefigure(fig.bursts(), caption: [Приступи по обрађеном чвору]) <fig:bursts>
/// ```
#let bursts() = context {
  let order = (1, 0, 2, 3, 4)
  let degree = (2, 1, 2, 2, 1)
  let key(fill, stroke, body) = grid(
    columns: 2,
    column-gutter: 0.5em,
    align: horizon,
    box(width: 0.42cm, height: 0.42cm, fill: fill, stroke: stroke), body,
  )
  set text(size: 8pt, font: config.get().fonts.small)
  set align(left)
  grid(
    columns: 1,
    row-gutter: (0.6em, 1.4em, 0.6em, 1.4em, 0.5em, 0.5em),
    [без допуне],
    burst-columns(order, degree),
    [са допуном, $B = 2$],
    burst-columns(order, degree, budget: 2),
    key(shade-head, line-thin + ink)[податак о чвору],
    key(shade-real, line-thin + ink)[сусјед],
    key(white, (paint: ink, thickness: line-thin, dash: "densely-dashed"))[лажни приступ],
  )
}
