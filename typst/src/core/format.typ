// Display of values by kind (see schema.typ). Numbers go through zero, so
// digit grouping and the decimal separator follow `zero.set-num` and
// `zero.set-group` (the `thesis` show rule sets them).
#import "@preview/zero:0.6.1"

// Units a kind can be shown in, as value per unit. "" is the plain value.
#let units = (
  bytes: (
    "B": 1,
    "kB": 1e3, "MB": 1e6, "GB": 1e9, "TB": 1e12,
    "KiB": calc.pow(2, 10), "MiB": calc.pow(2, 20), "GiB": calc.pow(2, 30), "TiB": calc.pow(2, 40),
  ),
  ratio: ("": 1, "%": 0.01),
  duration: ("ms": 1, "s": 1e3, "min": 6e4),
)

// Units picked by `auto`, smallest first.
#let auto-units = (
  bytes: ("B", "kB", "MB", "GB", "TB"),
  duration: ("ms", "s", "min"),
)

// Largest automatic unit that keeps the value at 1 or more.
#let pick-unit(kind, value) = {
  let names = auto-units.at(kind, default: none)
  if names == none { return "" }
  let table = units.at(kind)
  names.filter(u => calc.abs(value) >= table.at(u)).at(-1, default: names.first())
}

#let check-unit(kind, unit) = {
  let known = units.at(kind, default: ("": 1))
  assert(unit in known, message: "obfs: unit " + repr(unit) + " is not one of " + repr(known.keys()) + " for " + kind)
}

// Rounded number through zero, trailing zeros dropped.
#let decimal(value, digits) = zero.num(
  str(calc.round(float(value), digits: digits)),
  round: (mode: "places", precision: digits, pad: false),
)

// One value as content.
//   unit:     auto (per value, unit written after it), a unit name (no unit
//             written, it goes in the header) or none (plain value)
//   digits:   decimal places for real numbers
//   fraction: show a probability below this as 1/n when 1/p is a whole
//             number; none never does
#let format-value(value, kind, labels: (:), unit: auto, digits: 2, fraction: 0.01) = {
  // Names stay on one line; headers wrap instead.
  if kind == "key" {
    let name = labels.values.at(value, default: value)
    return if type(name) == str { name.replace(" ", "\u{a0}") } else { name }
  }
  if kind == "text" { return if value == "" [—] else { value } }
  if kind == "flag" { return labels.flags.at(repr(value)) }
  if kind == "count" { return zero.num(str(value)) }
  if kind == "sequence" { return "(" + value.map(str).join(", ") + ")" }
  if kind == "set" { return "{" + value.map(str).join(", ") + "}" }
  if kind == "probability" and fraction != none and value > 0 and value < fraction {
    let n = calc.round(1 / value)
    if calc.abs(n * value - 1) < 1e-9 { return $1 slash #zero.num(str(int(n)))$ }
  }
  if kind in units and unit != none {
    let name = if unit == auto { pick-unit(kind, value) } else { unit }
    check-unit(kind, name)
    let scaled = value / units.at(kind).at(name)
    let shown = if kind == "bytes" and name == "B" { zero.num(str(int(value))) } else { decimal(scaled, digits) }
    return if unit == auto and name != "" [#shown~#name] else { shown }
  }
  if kind == "bytes" { return zero.num(str(value)) }
  decimal(value, digits)
}

// A label with "(unit)" after it when the unit is fixed.
#let with-unit(label, unit) = {
  if type(unit) == str and unit != "" [#label (#unit)] else { label }
}
