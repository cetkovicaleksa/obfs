// Drawings of the model: the two parties with the trust boundary, and the
// tie groups of three small graphs. Each function returns content that
// goes into `figure(..)`; `fig.typ` and `tbl.typ` list the public ones.
#import "@preview/cetz:0.5.3"
#import "../prelude.typ": Access, dist, en

#let ink = black
#let line-thin = 0.6pt
#let shade-unique = luma(70) // source identified uniquely, t = 1
#let shade-tie = luma(215) // source hidden in a tie group, t > 1

// --- Figure 3.1: both parties, the trust boundary and the server's view ---

/// The client and the server, the trust boundary between them and what
/// the server sees of a query.
///
/// ```typ
/// #figure(fig.system-model(), caption: [Модел система]) <fig:system-model>
/// ```
#let system-model() = cetz.canvas(length: 1cm, {
  import cetz.draw: *
  let small = text.with(size: 0.9em)
  let tiny = text.with(size: 0.9em)
  let dashed = (paint: ink, thickness: line-thin, dash: "densely-dashed")
  let arrow = (stroke: line-thin + ink, mark: (end: "stealth", fill: ink, scale: 0.7))
  let fill = luma(240)

  let zone-h = 5.9
  let client-w = 5.0
  let server-x = 8.0
  let server-w = 5.0
  let boundary-x = (client-w + server-x) / 2
  let pad = 0.35 // between a zone and the components inside it
  let comp-h = 1.75
  let title-h = 0.62
  let upper-y = zone-h - 0.85 - comp-h
  let lower-y = pad

  // A party: a zone with its name on top.
  let zone(x, w, title) = {
    rect((x, 0), (x + w, zone-h), stroke: line-thin + ink, radius: 3pt)
    content((x + w / 2, zone-h - 0.4), small(strong(title)))
  }
  // A component: its name above a rule, the body area below.
  let component(x, y, w, title) = {
    rect((x, y), (x + w, y + comp-h), stroke: line-thin + ink, fill: fill)
    content((x + w / 2, y + comp-h - title-h / 2), small(title))
    line((x, y + comp-h - title-h), (x + w, y + comp-h - title-h), stroke: 0.4pt + ink)
  }
  // What a component keeps, one line under the other.
  let keeps(x, y, ..lines) = {
    for (i, body) in lines.pos().enumerate() {
      content((x + 0.2, y + comp-h - title-h - 0.34 - i * 0.42), anchor: "west", tiny(body))
    }
  }

  zone(0, client-w, [Повјерљиви клијент])
  zone(server-x, server-w, [Неповјерљиви сервер])

  let cw = client-w - 2 * pad
  component(pad, upper-y, cw, [претрага у ширину])
  keeps(pad, upper-y, [извор $s$], [ред, $dist$])
  component(pad, lower-y, cw, [Path ORAM])
  keeps(pad, lower-y, [кључ], [#en[position map], #en[stash] $S$])

  // Logical access between the two client components.
  let down-x = pad + cw * 0.54
  let up-x = pad + cw * 0.66
  let mid-y = (upper-y + lower-y + comp-h) / 2
  line((down-x, upper-y), (down-x, lower-y + comp-h), ..arrow)
  line((up-x, lower-y + comp-h), (up-x, upper-y), ..arrow)
  content((down-x - 0.12, mid-y), anchor: "east", tiny[$Access("op", b)$])
  content((up-x + 0.12, mid-y), anchor: "west", tiny[блок $b$])

  // Server: the encrypted tree with one path marked.
  let sx = server-x + pad
  let sw = server-w - 2 * pad
  component(sx, lower-y, sw, [шифровано стабло])
  let tx = sx + sw / 2
  let ty = lower-y + comp-h - title-h - 0.27
  let nodes = (
    r: (tx, ty),
    a: (tx - 0.8, ty - 0.28),
    b: (tx + 0.8, ty - 0.28),
    l0: (tx - 1.2, ty - 0.56),
    l1: (tx - 0.4, ty - 0.56),
    l2: (tx + 0.4, ty - 0.56),
    l3: (tx + 1.2, ty - 0.56),
  )
  let path = ("r", "b", "l2")
  for (p, q) in (("r", "a"), ("r", "b"), ("a", "l0"), ("a", "l1"), ("b", "l2"), ("b", "l3")) {
    let on-path = p in path and q in path
    line(nodes.at(p), nodes.at(q), stroke: if on-path { 1.3pt + ink } else { 0.4pt + luma(110) })
  }
  for (name, at) in nodes {
    rect(
      (at.at(0) - 0.13, at.at(1) - 0.075),
      (at.at(0) + 0.13, at.at(1) + 0.075),
      fill: if name in path { luma(120) } else { white },
      stroke: 0.4pt + ink,
    )
  }

  // What crosses the trust boundary.
  let read-y = lower-y + comp-h * 0.72
  let write-y = lower-y + comp-h * 0.25
  line((sx, read-y), (pad + cw, read-y), ..arrow)
  line((pad + cw, write-y), (sx, write-y), ..arrow)
  content((boundary-x, read-y + 0.2), box(fill: white, inset: (x: 2pt), tiny[читање $P(x)$]))
  content((boundary-x, write-y + 0.2), box(fill: white, inset: (x: 2pt), tiny[упис $P(x)$]))
  line((boundary-x, -0.25), (boundary-x, write-y - 0.12), stroke: dashed)
  line((boundary-x, read-y + 0.42), (boundary-x, zone-h + 0.25), stroke: dashed)
  content((boundary-x, zone-h + 0.5), tiny[граница повјерења])

  // The server's view.
  let view-y = upper-y + comp-h
  content((sx, view-y - 0.18), anchor: "west", tiny(strong[види]))
  content((sx, view-y - 0.6), anchor: "west", tiny[лист $x$, шифровану путању,])
  content((sx, view-y - 1.0), anchor: "west", tiny[редослијед и тренутак])
  content((sx, view-y - 1.4), anchor: "west", tiny[захтјева])
  content((sx, view-y - 1.9), anchor: "west", tiny(strong[не види]))
  content((sx, view-y - 2.32), anchor: "west", tiny[кључ, блок $b$, извор $s$])
})

// --- Table 3.1: tie groups, with each graph drawn in its row --------------

/// A small graph with its vertices as numbered circles. `positions` maps
/// a vertex to its coordinates, `edges` is a list of pairs, and `unique`
/// lists the vertices drawn dark: those identified uniquely as a source.
///
/// ```typ
/// #fig.small-graph(("0": (0, 0), "1": (1, 0), "2": (2, 0)), ((0, 1), (1, 2)), (1,))
/// ```
#let small-graph(positions, edges, unique) = cetz.canvas(length: 0.78cm, {
  import cetz.draw: *
  for (a, b) in edges {
    line(positions.at(str(a)), positions.at(str(b)), stroke: line-thin + ink)
  }
  for (name, at) in positions {
    let is-unique = int(name) in unique
    circle(
      at,
      radius: 0.27,
      fill: if is-unique { shade-unique } else { shade-tie },
      stroke: line-thin + ink,
    )
    content(at, text(fill: if is-unique { white } else { ink }, $#name$))
  }
})

#let on-circle(k, n, radius) = (
  radius * calc.cos(90deg - k * 360deg / n),
  radius * calc.sin(90deg - k * 360deg / n),
)

// Table of the tie groups, `tbl.ties`.
#let tie-table() = {
  let radius = 0.8
  let named(graph, name) = pad(y: 0.35em, stack(spacing: 0.5em, graph, name))
  let chain = small-graph(
    range(5).map(v => (str(v), (v * 0.78, 0))).to-dict(),
    range(4).map(v => (v, v + 1)),
    (1, 2, 3),
  )
  let star = small-graph(
    (("0", (0, 0)),).to-dict() + range(1, 5).map(v => (str(v), on-circle(v - 1, 4, radius))).to-dict(),
    range(1, 5).map(v => (0, v)),
    (0,),
  )
  let cycle = small-graph(
    range(5).map(v => (str(v), on-circle(v, 5, radius))).to-dict(),
    range(5).map(v => (v, calc.rem(v + 1, 5))),
    (),
  )
  table(
    columns: 4,
    align: (center + horizon, left + horizon, center + horizon, center + horizon),
    inset: (x: 0.9em, y: 0.4em),
    table.header[Граф][#en[Tie] група][$F_"naive"$][$t$],
    table.cell(rowspan: 4, named(chain)[ланац]),
    ${0, 4}$, $(2, 3, 3, 3, 2)$, $2$,
    ${1}$, $(3, 2, 3, 3, 2)$, $1$,
    ${2}$, $(3, 3, 3, 2, 2)$, $1$,
    ${3}$, $(3, 3, 2, 3, 2)$, $1$,
    table.hline(stroke: 0.4pt),
    table.cell(rowspan: 2, named(star)[звијезда]),
    ${0}$, $(5, 2, 2, 2, 2)$, $1$,
    ${1, 2, 3, 4}$, $(2, 5, 2, 2, 2)$, $4$,
    table.hline(stroke: 0.4pt),
    named(cycle)[циклус], ${0, 1, 2, 3, 4}$, $(3, 3, 3, 3, 3)$, $5$,
  )
}
