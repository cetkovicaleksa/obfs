// Results charts (Spec §5.8). Like the tables, each takes the results file
// it shows as a `path`, made in the document:
//   #charts.top1(path("/results/level-a/privacy_results.csv"))
//
// Options: unit, ylabel, labels, width, height, plus any `lq.diagram`
// argument (see core/chart.typ).
//
// Imports are inside the functions, so this module exports only the charts.

// Level A: full graphs (Spec §5.3).

// top-1 per mode, log scale, 1/|V| dashed across each bar (privacy_results.csv).
#let top1(source, ..args) = {
  import "core/chart.typ": mode-bars
  import "core/schema.typ"
  mode-bars(source, schema.privacy-results, "top1", baseline: "random_baseline", decimal: true, ..args)
}

// Logical accesses per query and mode, log scale (cost_results.csv).
#let accesses(source, ..args) = {
  import "core/chart.typ": mode-bars
  import "core/schema.typ"
  mode-bars(source, schema.cost-results, "logical_accesses", ..args)
}

// Bandwidth per query and mode, log scale, one unit for the axis
// (auto, or unit: "MB", ...) (cost_results.csv).
#let bandwidth(source, ..args) = {
  import "core/chart.typ": mode-bars
  import "core/schema.typ"
  mode-bars(source, schema.cost-results, "query_bandwidth", decimal: true, ..args)
}

// Burst lengths of one query, step by step, naive and mitigated
// (trace_samples.json).
//   dataset: auto (the first in the file), "bitcoin_alpha" or "facebook"
//   query:   query_id of a saved query; auto is the first in the file
//   modes, yscale: lines drawn, "linear" or "log"
#let bursts(source, dataset: auto, query: auto, ..args) = {
  import "core/chart.typ": sequence-lines
  import "core/schema.typ"
  sequence-lines(
    source,
    schema.trace-samples,
    "burst_lengths",
    query: (dataset: dataset, query_id: query),
    xlabel: "step",
    ..args,
  )
}

// How many candidates share a naive fingerprint with t - 1 others, per
// tie size t, log-log (tie_sizes.csv).
//   mode: "naive" or "mitigated"
#let ties(source, mode: "naive", ..args) = {
  import "core/chart.typ": group-points
  import "core/schema.typ"
  group-points(source, schema.tie-sizes, "tie_size", "candidate_count", where: (mode: mode), ..args)
}

// top-1 credit of every attacked query against the degree of its source,
// log-log (attack_queries.csv).
//   mode: "naive" or "mitigated"
#let credit(source, mode: "naive", ..args) = {
  import "core/chart.typ": group-points
  import "core/schema.typ"
  group-points(source, schema.attack-queries, "degree", "top1_credit", where: (mode: mode), ..args)
}

// Level B: real Path ORAM on the subgraphs (Spec §5.5).

// Time of every measured run, naive and mitigated, box plots per subgraph,
// log scale, one unit for the axis (physical_results.csv).
#let time(source, ..args) = {
  import "core/chart.typ": mode-boxes
  import "core/schema.typ"
  mode-boxes(source, schema.physical-results, "elapsed_ms", ..args)
}

// Stash size after every access of one query, naive and mitigated
// (stash_trace.json).
//   subgraph: auto (the first in the file), "bitcoin_alpha" or "facebook"
//   vertex:   auto (the first source vertex for that subgraph) or a vertex
#let stash(source, subgraph: auto, vertex: auto, ..args) = {
  import "core/chart.typ": sequence-lines
  import "core/schema.typ"
  sequence-lines(
    source,
    schema.stash-trace,
    "stash_sizes",
    query: (subgraph: subgraph, source: vertex),
    xlabel: "access",
    ..args,
  )
}

// Leaf of the path read and written by each of the first accesses of one
// query, naive and mitigated (path_samples.json).
//   subgraph: auto (the first in the file), "bitcoin_alpha" or "facebook"
#let paths(source, subgraph: auto, ..args) = {
  import "core/chart.typ": sequence-lines
  import "core/schema.typ"
  sequence-lines(
    source,
    schema.path-samples,
    "leaves",
    query: (subgraph: subgraph),
    xlabel: "access",
    marks: true,
    ..args,
  )
}
