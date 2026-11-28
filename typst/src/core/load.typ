// Reading results files against a schema. A file whose columns differ from
// the schema is an error, so a renamed or missing column fails the build
// instead of showing a wrong table.
//
// `source` must be a `path`, made with `path(..)` in the document: a plain
// string would be read from inside this package, not from the project.

#let check-source(source) = {
  assert(
    type(source) == path,
    message: "obfs: pass the results file as path(\"..\") from the document, not " + repr(source),
  )
}

#let parse(value, kind, column, source) = {
  if kind in ("key", "text") { return str(value) }
  if kind in ("sequence", "set") {
    assert(type(value) == array, message: "obfs: " + column + " in " + repr(source) + " is not a list")
    return value.map(int)
  }
  if kind == "flag" {
    if type(value) == bool { return value }
    let v = lower(str(value))
    assert(v in ("true", "false", "1", "0"), message: "obfs: " + column + " in " + repr(source) + " is not true or false: " + repr(value))
    return v in ("true", "1")
  }
  if kind in ("count", "bytes") { return int(value) }
  if kind in ("number", "probability", "ratio", "duration") { return float(value) }
  panic("obfs: unknown kind " + repr(kind) + " of column " + column)
}

#let check-columns(found, schema, source) = {
  let expected = schema.keys()
  let missing = expected.filter(c => c not in found)
  let unknown = found.filter(c => c not in expected)
  assert(
    missing == () and unknown == (),
    message: "obfs: columns of " + repr(source) + " do not match the schema"
      + if missing != () { "; missing " + missing.join(", ") }
      + if unknown != () { "; unknown " + unknown.join(", ") },
  )
}

#let convert(row, schema, source) = {
  let out = (:)
  for (column, kind) in schema { out.insert(column, parse(row.at(column), kind, column, source)) }
  out
}

// The schema whose columns the file has. `schema` is one schema or a list
// of them, for a table that shows files of several experiments.
#let pick(found, schema, source) = {
  if type(schema) == dictionary { return schema }
  let match = schema.find(s => s.keys().sorted() == found.sorted())
  assert(
    match != none,
    message: "obfs: columns of " + repr(source) + " (" + found.join(", ") + ") match none of: "
      + schema.map(s => "(" + s.keys().join(", ") + ")").join("; "),
  )
  match
}

#let csv-header(source) = {
  check-source(source)
  csv(source).first()
}

#let json-header(source) = {
  check-source(source)
  let records = json(source)
  assert(type(records) == array and records != (), message: "obfs: " + repr(source) + " is not a list of records")
  records.first().keys()
}

// The schema a file matches, from one schema or a list of them.
#let schema-of(source, schema, json: false) = {
  pick(if json { json-header(source) } else { csv-header(source) }, schema, source)
}

// Rows of a CSV results file as dictionaries with typed values.
#let load-csv(source, schema) = {
  check-source(source)
  let (header, ..rows) = csv(source)
  let schema = pick(header, schema, source)
  check-columns(header, schema, source)
  rows.map(r => convert(header.zip(r).to-dict(), schema, source))
}

// Records of a JSON results file (a list of objects) with typed values.
#let load-json(source, schema) = {
  check-source(source)
  let records = json(source)
  assert(type(records) == array, message: "obfs: " + repr(source) + " is not a list of records")
  records.map(r => {
    let schema = pick(r.keys(), schema, source)
    check-columns(r.keys(), schema, source)
    convert(r, schema, source)
  })
}

// Fields every run.json has (results/README.md).
#let run-fields = ("experiment", "command", "started", "duration_s", "config", "block_format", "environment")

// A run.json as a dictionary, its top-level fields checked.
#let load-run(source) = {
  check-source(source)
  let info = json(source)
  assert(type(info) == dictionary, message: "obfs: " + repr(source) + " is not a run.json")
  check-columns(info.keys(), run-fields.map(f => (f, "")).to-dict(), source)
  info
}
