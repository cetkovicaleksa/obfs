// Results tables (Spec §5.8). Each takes the results file it shows as a
// `path`, made in the document:
//   #tables.privacy(path("/results/level-a/privacy_results.csv"))
//
// Options of every table: columns, units, digits, fraction, labels, align,
// plus any `table` argument (see core/table.typ). Units and digits given
// here are merged over the defaults below.
//
// Imports are inside the functions, so this module exports only the tables.

// |V|, |E|, average and maximum degree (graph_stats.csv of examples or
// level A; subgraph_stats.csv of level B, with the center).
#let graph(source, ..args) = {
  import "core/table.typ": results-table
  import "core/schema.typ"
  results-table(source, (schema.graph-stats, schema.subgraph-stats), ..args)
}

// Path ORAM tree: blocks N, leaves, depth L, bytes per access
// (tree_params.csv of level A or B).
#let tree(source, units: (:), ..args) = {
  import "core/table.typ": results-table
  import "core/schema.typ"
  results-table(
    source,
    (schema.tree-params, schema.subgraph-tree-params),
    units: (bucket_record_bytes: "B", bytes_per_access: "B") + units,
    ..args,
  )
}

// Queries and share with identical dist and order (examples/correctness.csv,
// also with the burst check and errors; level-b/physical_summary.csv).
#let correctness(source, units: (:), ..args) = {
  import "core/table.typ": results-table
  import "core/schema.typ"
  results-table(
    source,
    (schema.correctness, schema.physical-summary),
    columns: s => s.keys().filter(c => c in ("dataset", "subgraph", "mode", "query_count", "correct_share", "burst_share", "errors")),
    units: (correct_share: "%", burst_share: "%") + units,
    ..args,
  )
}

// top-1, 1/|V|, average tie size and unique share (privacy_results.csv of
// examples or level A).
#let privacy(source, units: (:), digits: (:), ..args) = {
  import "core/table.typ": results-table
  import "core/schema.typ"
  results-table(
    source,
    schema.privacy-results,
    units: (unique_share: "%") + units,
    digits: (top1: 4) + digits,
    ..args,
  )
}

// Every tie group: fingerprint and the sources sharing it
// (examples/tie_groups.json).
#let groups(source, ..args) = {
  import "core/table.typ": results-table
  import "core/schema.typ"
  results-table(source, schema.tie-groups, json: true, ..args)
}

// Accesses, dummy ratio, bytes per access and bandwidth
// (level-a/cost_results.csv).
#let cost(source, units: (:), ..args) = {
  import "core/table.typ": results-table
  import "core/schema.typ"
  results-table(
    source,
    schema.cost-results,
    units: (dummy_ratio: "%", bytes_per_access: "B") + units,
    ..args,
  )
}

// Median time, average and maximum stash, errors: per subgraph and mode
// (level-b/physical_summary.csv), or per source with its degree
// (level-b/physical_sources.csv).
#let physical(source, units: (:), ..args) = {
  import "core/table.typ": results-table
  import "core/schema.typ"
  results-table(
    source,
    (schema.physical-summary, schema.physical-sources),
    columns: s => s.keys().filter(c => c not in ("query_count", "correct_share")),
    units: (median_elapsed_ms: "s") + units,
    ..args,
  )
}

// Where and with what a run was made (run.json of any experiment).
//   fields: names from labels.run, in order; auto shows all of them
#let run(source, fields: auto, labels: (:), ..args) = {
  import "core/run.typ": run-table
  run-table(source, fields: fields, labels: labels, ..args)
}

// The configuration and block format a run used (run.json).
#let config(source, labels: (:), ..args) = {
  import "core/run.typ": config-table
  config-table(source, labels: labels, ..args)
}
