// What every chapter imports:
//   #import "../prelude.typ": *
//
// The package is named here alone, so its version changes in one place. It
// brings the helpers of the text (`en`, `note`, `plot`, `algorithm`, ...)
// and the modules `fig`, `tbl`, `plt` and `alg` with the drawings, tables,
// charts and algorithms of the base thesis. Helpers of this thesis that
// every chapter needs go below.
#import "@local/obfs:0.2.0": *

// A results file of the prototype, for the tables and charts of the
// package: `tbl.graph(results("level-a/graph_stats.csv"))`. The files are
// read from `results/`; change this one line if they live elsewhere.
#let results(name) = path("results/" + name)
