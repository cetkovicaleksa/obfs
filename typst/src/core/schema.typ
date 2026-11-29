// Columns of every results file, as results/README.md lists them. Each
// column has a kind; the kind decides how a value is parsed and how it can
// be shown (see format.typ):
//   key          a name such as a dataset or mode, shown through labels
//   count        a whole number
//   number       a real number, rounded for display
//   probability  a number in [0, 1]; very small ones can be shown as 1/n
//   ratio        a share in [0, 1]; can be shown in percent
//   bytes        a whole number of bytes; can be shown in kB, MB, GB, ...
//   duration     a time in milliseconds; can be shown in ms, s, min
//   flag         true or false
//   text         free text, empty when there is nothing to say
//   sequence     an ordered list of whole numbers, shown as (a, b, ..) (JSON only)
//   set          an unordered list of whole numbers, shown as {a, b, ..} (JSON only)
// run.json is not a list of records; load.typ checks its fields.

#let stats = (
  num_vertices: "count",
  num_edges: "count",
  avg_degree: "number",
  max_degree: "count",
)

#let tree = (
  num_blocks: "count",
  num_leaves: "count",
  depth: "count",
  bucket_record_bytes: "bytes",
  bytes_per_access: "bytes",
)

// examples/ and level-a/.

#let graph-stats = (dataset: "key") + stats

#let privacy-results = (
  dataset: "key",
  mode: "key",
  query_count: "count",
  top1: "probability",
  random_baseline: "probability",
  average_tie_size: "number",
  unique_share: "ratio",
)

// examples/.

#let correctness = (
  dataset: "key",
  mode: "key",
  query_count: "count",
  correct_share: "ratio",
  burst_share: "ratio",
  errors: "count",
)

#let tie-groups = (
  dataset: "key",
  mode: "key",
  fingerprint: "sequence",
  sources: "set",
)

// level-a/.

#let tree-params = (dataset: "key") + tree

#let cost-results = (
  dataset: "key",
  mode: "key",
  logical_accesses: "count",
  dummy_accesses: "count",
  dummy_ratio: "ratio",
  bytes_per_access: "bytes",
  query_bandwidth: "bytes",
)

#let attack-queries = (
  dataset: "key",
  mode: "key",
  query_id: "count",
  source: "count",
  degree: "count",
  tie_size: "count",
  top1_credit: "probability",
)

#let tie-sizes = (
  dataset: "key",
  mode: "key",
  tie_size: "count",
  group_count: "count",
  candidate_count: "count",
)

// vertices is the BFS order in plaintext, where the server sees it, and
// empty for the ORAM modes.
#let trace-samples = (
  dataset: "key",
  query_id: "count",
  mode: "key",
  burst_lengths: "sequence",
  vertices: "sequence",
)

// level-b/. A subgraph is named by the dataset it comes from.

#let subgraph-stats = (subgraph: "key", center: "count") + stats

#let subgraph-tree-params = (subgraph: "key") + tree

#let physical-results = (
  subgraph: "key",
  source: "count",
  mode: "key",
  repetition: "count",
  logical_accesses: "count",
  elapsed_ms: "duration",
  avg_stash: "number",
  max_stash: "count",
  correctness: "flag",
  error: "text",
)

// Per source: the median of its measured runs.
#let physical-sources = (
  subgraph: "key",
  source: "count",
  degree: "count",
  mode: "key",
  median_elapsed_ms: "duration",
  avg_stash: "number",
  max_stash: "count",
  errors: "count",
)

#let physical-summary = (
  subgraph: "key",
  mode: "key",
  query_count: "count",
  correct_share: "ratio",
  median_elapsed_ms: "duration",
  avg_stash: "number",
  max_stash: "count",
  errors: "count",
)

#let stash-trace = (
  subgraph: "key",
  source: "count",
  mode: "key",
  stash_sizes: "sequence",
)

#let path-samples = (
  subgraph: "key",
  source: "count",
  mode: "key",
  num_leaves: "count",
  leaves: "sequence",
)
