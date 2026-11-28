// A results CSV as a plain `table`, so `#set table(..)` and `#figure(..)`
// in the document apply as usual.
#import "load.typ": load-csv, load-json, schema-of
#import "format.typ": format-value, with-unit
#import "labels.typ": merge

#let per-column(option, column, default) = {
  if type(option) == dictionary { option.at(column, default: default) } else { option }
}

//   schema:   one schema, or a list of them for files of several experiments
//   columns:  columns to show, in order; auto shows all of them, a function
//             gets the matching schema and returns them
//   units:    unit per column, e.g. (query_bandwidth: "GB"); auto per value
//   digits:   decimal places, one number or one per column
//   fraction: see format-value; one value or one per column
//   align:    table alignment; auto puts keys, text and lists left, numbers right
//   json:     the file is a JSON list of records instead of a CSV
#let results-table(
  source,
  schema,
  columns: auto,
  units: (:),
  digits: 2,
  fraction: 0.01,
  labels: (:),
  align: auto,
  json: false,
  ..args,
) = {
  let labels = merge(labels)
  let schema = schema-of(source, schema, json: json)
  let rows = if json { load-json(source, schema) } else { load-csv(source, schema) }
  let shown = if columns == auto { schema.keys() } else if type(columns) == function { columns(schema) } else { columns }
  for c in shown { assert(c in schema, message: "obfs: no column " + repr(c) + " in " + repr(source)) }
  let unit(c) = units.at(c, default: auto)
  let left-kinds = ("key", "text", "sequence", "set")
  table(
    columns: shown.len(),
    align: if align == auto { shown.map(c => if schema.at(c) in left-kinds { left } else { right }) } else { align },
    ..args,
    table.header(..shown.map(c => with-unit(labels.columns.at(c, default: c), unit(c)))),
    ..rows
      .map(r => shown.map(c => format-value(
        r.at(c),
        schema.at(c),
        labels: labels,
        unit: unit(c),
        digits: per-column(digits, c, 2),
        fraction: per-column(fraction, c, 0.01),
      )))
      .flatten(),
  )
}
