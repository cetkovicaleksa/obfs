// run.json as two-column tables: what a run used, and its configuration.
#import "load.typ": load-run
#import "format.typ": format-value
#import "labels.typ": merge

// Content of each row of the run table.
#let run-values(info) = {
  let env = info.environment
  (
    experiment: raw(info.experiment),
    command: raw(info.command),
    started: info.started.replace("T", " ").replace("Z", " UTC"),
    duration: format-value(info.duration_s * 1000, "duration", unit: auto),
    obfs: env.obfs,
    python: env.python,
    cryptography: env.cryptography,
    platform: env.platform,
    // Written since level B, whose times depend on it.
    processor: env.at("processor", default: "—"),
  )
}

#let two-columns(header, rows, ..args) = table(
  columns: 2,
  align: (left, left),
  ..args,
  table.header(..header),
  ..rows.flatten(),
)

//   fields: keys of labels.run to show, in order; auto shows all of them
#let run-table(source, fields: auto, labels: (:), ..args) = {
  let labels = merge(labels)
  let info = load-run(source)
  let values = run-values(info)
  let shown = if fields == auto { values.keys() } else { fields }
  for f in shown { assert(f in values, message: "obfs: no run field " + repr(f) + "; use one of " + repr(values.keys())) }
  two-columns(
    (labels.run.field, labels.run.value),
    shown.map(f => (labels.run.at(f, default: f), values.at(f))),
    ..args,
  )
}

// Appendix A parameters, then the fixed block format, by their names.
#let config-table(source, labels: (:), ..args) = {
  let labels = merge(labels)
  let info = load-run(source)
  let entries = info.config.pairs() + info.block_format.pairs()
  two-columns(
    (labels.run.parameter, labels.run.value),
    entries.map(((name, value)) => (raw(name), if type(value) == int { format-value(value, "count") } else { str(value) })),
    ..args,
  )
}
