// Drawings of the design: the encoding of a graph into blocks and the
// accesses of one query as the client and the server record them. Each
// function returns content that goes into `figure(..)`; `fig.typ` lists
// the public ones.
#import "@preview/cetz:0.5.3"
#import "../prelude.typ": en

#let ink = black
#let line-thin = 0.6pt
#let dashed = (paint: ink, thickness: line-thin, dash: "densely-dashed")
#let shade-head = luma(70) // header block, access to a header
#let shade-real = luma(185) // slot block, access to a slot
#let shade-server = luma(225) // an access as the server sees it

// The example graph of the chapter: vertex 0 is adjacent to 1 and 2.
#let example-adjacency = ((1, 2), (0,), (0,))

// --- Figure 4.1: encoding of the example graph ----------------------------

// One shade per vertex, so a header and the slots it owns look the same.
#let owner-shade = (luma(150), luma(195), luma(232))

/// The example graph of the design: vertex 0 adjacent to 1 and 2, each
/// vertex in its own shade.
///
/// ```typ
/// #figure(fig.example-graph(), caption: [Граф примјера])
/// ```
#let example-graph() = cetz.canvas(length: 1cm, {
  import cetz.draw: *
  let at = ((1.3, 0), (0, 0), (2.6, 0))
  line(at.at(1), at.at(0), stroke: line-thin + ink)
  line(at.at(0), at.at(2), stroke: line-thin + ink)
  for (v, position) in at.enumerate() {
    circle(position, radius: 0.3, fill: owner-shade.at(v), stroke: line-thin + ink)
    content(position, $#v$)
  }
})

// The blocks of the example graph in the order of their identifiers.
#let block-strip() = cetz.canvas(length: 1cm, {
  import cetz.draw: *
  let small = text.with(size: 0.9em)
  let w = 1.38
  let h = 1.45
  let group-gap = 0.35
  let n = example-adjacency.len()

  // A block: its ID above, lines of content inside.
  let cell(x, id, fill, stroke, width: w, ..lines) = {
    rect((x, 0), (x + width, h), fill: fill, stroke: stroke)
    content((x + width / 2, h + 0.28), small(id))
    let rows = lines.pos()
    for (i, body) in rows.enumerate() {
      content((x + width / 2, h / 2 + ((rows.len() - 1) / 2 - i) * 0.4), small(body))
    }
  }
  // A label under a group of blocks.
  let group(from, to, body) = {
    line((from, -0.18), (to, -0.18), stroke: 0.4pt + ink)
    content(((from + to) / 2, -0.45), small(body))
  }

  // Headers: block u describes vertex u.
  let slot-cursor = n
  for (u, neighbours) in example-adjacency.enumerate() {
    cell(
      u * w,
      $#u$,
      owner-shade.at(u),
      line-thin + ink,
      [чвор $#u$],
      $deg = #neighbours.len()$,
      $f = #slot-cursor$,
    )
    slot-cursor += neighbours.len()
  }
  group(0, n * w, [#en[header] блокови])

  // Slots: one per neighbour, grouped by owner.
  let slots-x = n * w + group-gap
  let k = 0
  for (u, neighbours) in example-adjacency.enumerate() {
    for v in neighbours {
      cell(slots-x + k * w, $#(n + k)$, owner-shade.at(u), line-thin + ink, $#u -> #v$)
      k += 1
    }
  }
  group(slots-x, slots-x + k * w, [#en[slot] блокови])

  // Dummy pool: IDs 7 .. 6 + D.
  let pool-x = slots-x + k * w + group-gap
  let pool-w = 0.95
  let dots-w = 0.6
  cell(pool-x, $#(n + k)$, white, dashed, width: pool-w)
  content((pool-x + pool-w + dots-w / 2, h / 2), $dots.c$)
  cell(pool-x + pool-w + dots-w, $#(n + k - 1) + D$, white, dashed, width: pool-w)
  group(pool-x, pool-x + 2 * pool-w + dots-w, [#en[dummy] блокови])
})

/// The example graph and, under it, the header, slot and dummy blocks it
/// is encoded into.
///
/// ```typ
/// #figure(fig.encoding(), caption: [Кодирање графа у блокове]) <fig:encoding>
/// ```
#let encoding() = stack(
  spacing: 1.3em,
  example-graph(),
  block-strip(),
)

// --- Figure 4.2: what the client and the server record --------------------

// One row of unit cells per burst. `bursts` is a list of bursts, each a
// list of cells `(fill, stroke, label)`.
#let access-row(bursts, unit: 0.52, gap: 0.4) = {
  import cetz.draw: *
  let x = 0
  for burst in bursts {
    for (fill, stroke, label) in burst {
      rect((x, 0), (x + unit, unit), fill: fill, stroke: stroke)
      content((x + unit / 2, unit / 2), text(size: 0.9em, label))
      x += unit
    }
    x += gap
  }
}

// The accesses of BFS from vertex 0 on the example graph. With a budget,
// every burst is filled with dummy accesses up to `1 + budget`.
#let trace-bursts(budget: none, server: false) = {
  let n = example-adjacency.len()
  let first-slot = n
  let bursts = ()
  // The BFS order from vertex 0 is 0, 1, 2.
  for (u, neighbours) in example-adjacency.enumerate() {
    let burst = ((shade-head, line-thin + ink, text(fill: white, $#u$)),)
    for i in range(neighbours.len()) {
      burst.push((shade-real, line-thin + ink, $#(first-slot + i)$))
    }
    if budget != none {
      for _ in range(budget - neighbours.len()) {
        burst.push((white, dashed, []))
      }
    }
    if server {
      burst = burst.map(_ => (shade-server, line-thin + ink, []))
    }
    bursts.push(burst)
    first-slot += neighbours.len()
  }
  bursts
}

// The three rows of one mode: accesses as the client sees them, as the
// server sees them, and the burst sizes. `labels` adds the row labels.
#let trace-panel(budget: none, labels: false) = {
  let unit = 0.52
  let gap = 0.4
  let bursts = trace-bursts(budget: budget)
  let sizes = bursts.map(burst => burst.len())
  cetz.canvas(length: 1cm, {
    import cetz.draw: *
    let small = text.with(size: 0.9em)
    let rows = (vertex: 2.15, client: 1.4, server: 0.7, size: 0.2)
    if labels {
      let label-x = -0.2
      content((label-x, rows.vertex), anchor: "east", small[обрађени чвор])
      content((label-x, rows.client + unit / 2), anchor: "east", small[клијент])
      content((label-x, rows.server + unit / 2), anchor: "east", small[сервер])
      content((label-x, rows.size), anchor: "east", small[величина #en[burst]-а])
    }
    let x = 0
    for (i, size) in sizes.enumerate() {
      let middle = x + size * unit / 2
      content((middle, rows.vertex), small($v_#i = #i$))
      content((middle, rows.size), small($#size$))
      x += size * unit + gap
    }
    // Client: which block every access reads.
    group({
      translate((0, rows.client))
      access-row(bursts, unit: unit, gap: gap)
    })
    // Server: one path read and one path write per access.
    group({
      translate((0, rows.server))
      access-row(trace-bursts(budget: budget, server: true), unit: unit, gap: gap)
    })
  })
}

/// The accesses of BFS from vertex 0 over the example graph, as the
/// client and as the server see them, naive and mitigated side by side.
///
/// ```typ
/// #figure(fig.trace(), caption: [Приступи током претраге из чвора 0]) <fig:trace>
/// ```
#let trace() = {
  let key(fill, stroke, body) = box(grid(
    columns: 2,
    column-gutter: 0.45em,
    align: horizon,
    box(width: 0.32cm, height: 0.32cm, fill: fill, stroke: stroke), body,
  ))
  set text(size: 0.9em)
  stack(
    spacing: 1.2em,
    grid(
      columns: 2,
      column-gutter: 1.6em,
      row-gutter: 0.8em,
      align: (right + bottom, left + bottom),
      trace-panel(labels: true), trace-panel(budget: 2),
      // The subcaptions are centred under the cells, not under the labels.
      align(right, box(width: 3.9cm, align(center)[(а) #en[naive]])),
      align(left, box(width: 5.6cm, align(center)[(б) #en[mitigated], $B = 2$])),
    ),
    [#key(shade-head, line-thin + ink)[#en[header]] #h(1.1em) #key(shade-real, line-thin + ink)[#en[slot]] #h(1.1em) #key(white, dashed)[#en[dummy]] #h(1.1em) #key(shade-server, line-thin + ink)[читање и упис једне путање]],
  )
}
