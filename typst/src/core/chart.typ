// Charts drawn with Lilaq. Each returns the diagram only; captions come
// from the document's `#figure(..)`.
#import "@preview/lilaq:0.6.0" as lq
#import "@preview/zero:0.6.1"
#import "load.typ": load-csv, load-json
#import "format.typ": units as unit-table, pick-unit, check-unit, with-unit
#import "labels.typ": merge, axis-label

#let log-range(values) = (
  calc.floor(calc.log(calc.min(..values)) + 1e-9),
  calc.ceil(calc.log(calc.max(..values)) - 1e-9),
)

// Tick labels 1, 0.1, 0.01, ... (or 1, 10, 100, ...) for decades of a log axis.
#let decimal-ticks(low, high) = range(low, high + 1).map(k => {
  let v = calc.pow(10.0, k)
  (v, zero.num(if k >= 0 { str(int(v)) } else { str(calc.round(v, digits: -k)) }))
})

// The unit of a column on an axis and the factor that divides its values.
// auto picks one unit for the whole axis, from the largest value.
#let axis-unit(kind, unit, values) = {
  if kind not in unit-table { return ("", 1) }
  let name = if unit == auto { pick-unit(kind, calc.max(..values)) } else { unit }
  check-unit(kind, name)
  (name, unit-table.at(kind).at(name))
}

// The legend in one row above the plot.
#let legend-above = (position: bottom + center, dy: -100% - 0.5em)

// Grouped bars on a log y axis: one group per mode, one bar per value of
// `group` (dataset or subgraph).
//   baseline: column drawn as a dashed mark across each bar
#let mode-bars(
  source,
  schema,
  column,
  group: "dataset",
  baseline: none,
  unit: auto,
  ylabel: auto,
  decimal: false,
  labels: (:),
  width: 12cm,
  height: 7.5cm,
  ..args,
) = {
  let labels = merge(labels)
  let rows = load-csv(source, schema)
  let groups = rows.map(r => r.at(group)).dedup()
  let modes = rows.map(r => r.mode).dedup()
  let (unit, scale) = axis-unit(schema.at(column), unit, rows.map(r => r.at(column)))
  let value(g, m, c) = rows.find(r => r.at(group) == g and r.mode == m).at(c) / scale

  let x = range(modes.len())
  let bar-width = 0.8 / groups.len()
  let offset(i) = (i - (groups.len() - 1) / 2) * bar-width
  let values = rows.map(r => r.at(column) / scale)
  if baseline != none { values += rows.map(r => r.at(baseline) / scale) }
  let (low, high) = log-range(values)

  let bars = groups.enumerate().map(((i, g)) => lq.bar(
    x,
    modes.map(m => value(g, m, column)),
    offset: offset(i),
    width: bar-width,
    base: calc.pow(10.0, low),
    fill: labels.colors.at(g, default: auto),
    label: labels.values.at(g, default: g),
  ))
  let marks = if baseline == none { () } else {
    groups.enumerate().map(((i, g)) => x.map(m => lq.hlines(
      value(g, modes.at(m), baseline),
      min: m + offset(i) - bar-width / 2,
      max: m + offset(i) + bar-width / 2,
      stroke: (dash: "dashed", paint: black),
      label: if i == 0 and m == 0 { axis-label(labels, baseline) },
    ))).flatten()
  }

  show lq.selector(lq.legend): set grid(columns: 2 * (groups.len() + int(baseline != none)))
  lq.diagram(
    width: width,
    height: height,
    ylabel: if ylabel == auto { with-unit(axis-label(labels, column), unit) } else { ylabel },
    yscale: "log",
    ylim: (calc.pow(10.0, low), calc.pow(10.0, high)),
    xaxis: (ticks: x.zip(modes.map(m => labels.values.at(m, default: m))), subticks: none),
    yaxis: if decimal { (ticks: decimal-ticks(low, high)) } else { (:) },
    legend: legend-above,
    ..args,
    ..bars,
    ..marks,
  )
}

// One line per mode of a sequence column (bursts, stash sizes) from a JSON
// file, for the records that match `query`, e.g. (dataset: "facebook",
// query_id: 0). A key set to auto takes the value of the first record.
//   marks: draw each value as a point instead of joining them
#let sequence-lines(
  source,
  schema,
  column,
  query: (:),
  xlabel: "step",
  modes: ("naive", "mitigated"),
  yscale: "linear",
  marks: false,
  labels: (:),
  width: 12cm,
  height: 7.5cm,
  ..args,
) = {
  let labels = merge(labels)
  let records = load-json(source, schema)
  // Resolve auto keys in order, each from the records matching the ones before.
  let resolved = (:)
  for (k, v) in query {
    let matching = records.filter(r => resolved.pairs().all(((rk, rv)) => r.at(rk) == rv))
    assert(matching != (), message: "obfs: no records for " + repr(resolved) + " in " + repr(source))
    resolved.insert(k, if v == auto { matching.first().at(k) } else { v })
  }
  let query = resolved
  let lines = modes.map(m => {
    let r = records.find(r => r.mode == m and query.pairs().all(((k, v)) => r.at(k) == v))
    assert(r != none, message: "obfs: no " + column + " for " + repr(query) + ", mode " + m + " in " + repr(source))
    lq.plot(
      range(1, r.at(column).len() + 1),
      r.at(column),
      mark: if marks { "o" } else { none },
      mark-size: 1.5pt,
      stroke: if marks { none } else { 0.6pt + labels.colors.at(m, default: black) },
      color: labels.colors.at(m, default: black),
      label: labels.values.at(m, default: m),
    )
  })
  // Long sequences have wide tick labels, so keep about five x ticks.
  let shown = records.filter(r => r.mode in modes and query.pairs().all(((k, v)) => r.at(k) == v))
  let n = calc.max(..shown.map(r => r.at(column).len()))
  let unit = calc.pow(10, calc.max(0, calc.floor(calc.log(calc.max(n, 1) / 5))))
  let step = (1, 2, 5, 10).map(f => f * unit).find(d => n / d <= 6)
  // The values are whole numbers; a small range, such as a stash that stays
  // near empty, would otherwise get ticks at halves.
  let top = calc.max(0, ..shown.map(r => r.at(column)).flatten())
  let whole = if yscale == "linear" and top <= 10 { (tick-distance: 1) } else { (:) }
  show lq.selector(lq.legend): set grid(columns: 2 * modes.len())
  lq.diagram(
    width: width,
    height: height,
    xlabel: axis-label(labels, xlabel),
    ylabel: axis-label(labels, column),
    yscale: yscale,
    xaxis: (exponent: 0, tick-distance: step),
    yaxis: (exponent: 0) + whole,
    legend: legend-above,
    ..args,
    ..lines.rev(),
  )
}

// Points of y against x, one series per value of `group`, log-log, for the
// rows that match `where`, e.g. (mode: "naive"). Points with x or y at 0
// cannot be drawn on log axes and are left out.
#let group-points(
  source,
  schema,
  x,
  y,
  group: "dataset",
  where: (:),
  labels: (:),
  width: 12cm,
  height: 7.5cm,
  ..args,
) = {
  let labels = merge(labels)
  let rows = load-csv(source, schema).filter(r => where.pairs().all(((k, v)) => r.at(k) == v) and r.at(x) > 0 and r.at(y) > 0)
  assert(rows != (), message: "obfs: no rows for " + repr(where) + " in " + repr(source))
  let groups = rows.map(r => r.at(group)).dedup()
  let series = groups.map(g => {
    let rs = rows.filter(r => r.at(group) == g)
    let color = labels.colors.at(g, default: black)
    lq.plot(
      rs.map(r => r.at(x)),
      rs.map(r => r.at(y)),
      stroke: none,
      mark: "o",
      mark-size: 4pt,
      color: color,
      label: labels.values.at(g, default: g),
    )
  })
  let (xlow, xhigh) = log-range(rows.map(r => r.at(x)))
  let (ylow, yhigh) = log-range(rows.map(r => r.at(y)))
  show lq.selector(lq.legend): set grid(columns: 2 * groups.len())
  lq.diagram(
    width: width,
    height: height,
    xlabel: axis-label(labels, x),
    ylabel: axis-label(labels, y),
    xscale: "log",
    yscale: "log",
    xlim: (calc.pow(10.0, xlow) * 0.8, calc.pow(10.0, xhigh) * 1.25),
    ylim: (calc.pow(10.0, ylow) * 0.8, calc.pow(10.0, yhigh) * 1.25),
    xaxis: (ticks: decimal-ticks(xlow, xhigh)),
    yaxis: (ticks: decimal-ticks(ylow, yhigh)),
    legend: legend-above,
    ..args,
    ..series,
  )
}

// Box plots of one column over all measured runs: one group per mode, one
// box per value of `group`, on a log y axis.
#let mode-boxes(
  source,
  schema,
  column,
  group: "subgraph",
  unit: auto,
  ylabel: auto,
  labels: (:),
  width: 12cm,
  height: 7.5cm,
  ..args,
) = {
  let labels = merge(labels)
  let rows = load-csv(source, schema)
  let groups = rows.map(r => r.at(group)).dedup()
  let modes = rows.map(r => r.mode).dedup()
  let (unit, scale) = axis-unit(schema.at(column), unit, rows.map(r => r.at(column)))
  let box-width = 0.8 / groups.len()
  let offset(i) = (i - (groups.len() - 1) / 2) * box-width
  let values = rows.map(r => r.at(column) / scale)
  let (low, high) = log-range(values)

  let boxes = groups.enumerate().map(((i, g)) => {
    let color = labels.colors.at(g, default: gray)
    lq.boxplot(
      ..modes.map(m => rows.filter(r => r.at(group) == g and r.mode == m).map(r => r.at(column) / scale)),
      x: range(modes.len()).map(m => m + offset(i)),
      width: 0.8 * box-width,
      fill: color.lighten(60%),
      stroke: 0.8pt + color.darken(20%),
      median: 1.2pt + color.darken(40%),
      label: labels.values.at(g, default: g),
    )
  })

  show lq.selector(lq.legend): set grid(columns: 2 * groups.len())
  lq.diagram(
    width: width,
    height: height,
    ylabel: if ylabel == auto { with-unit(axis-label(labels, column), unit) } else { ylabel },
    yscale: "log",
    ylim: (calc.pow(10.0, low), calc.pow(10.0, high)),
    xaxis: (ticks: range(modes.len()).zip(modes.map(m => labels.values.at(m, default: m))), subticks: none),
    yaxis: (ticks: decimal-ticks(low, high)),
    legend: legend-above,
    ..args,
    ..boxes,
  )
}
