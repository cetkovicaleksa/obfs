# Results

Saved outputs of the experiments (Spec §5.7). Every table and chart of the
thesis is drawn from these files by the Typst package in `typst/`; no
number is copied by hand (Spec §6.5).

## Layout

`results/` holds this README and one folder per experiment. A folder is
the output of one runner command, which rewrites all of its files.

| Folder | Command | Spec | State |
|---|---|---|---|
| `examples/` | `python -m obfs.runner examples` | §6.2 steps 2–3, Appendix B | written |
| `level-a/` | `python -m obfs.runner level-a` | §5.3, §6.2 steps 4–5 | written |
| `level-b/` | `python -m obfs.runner level-b` | §5.4–5.5, §6.2 step 6 | planned (C8) |

`--out DIR` writes elsewhere. The configuration is Spec Appendix A
(`Config` in `obfs.runner`) and is saved in `run.json`.

```
results/
├── README.md
├── examples/
│   ├── run.json
│   ├── graph_stats.csv
│   ├── correctness.csv
│   ├── privacy_results.csv
│   └── tie_groups.json
├── level-a/
│   ├── run.json
│   ├── graph_stats.csv
│   ├── tree_params.csv
│   ├── privacy_results.csv
│   ├── cost_results.csv
│   ├── attack_queries.csv
│   ├── tie_sizes.csv
│   └── trace_samples.json
└── level-b/
    ├── run.json
    ├── subgraph_stats.csv
    ├── tree_params.csv
    ├── physical_results.csv
    ├── physical_summary.csv
    ├── stash_trace.json
    └── path_samples.json
```

The five results Spec §5.7 requires are `graph_stats`, `privacy_results`,
`cost_results`, `physical_results` and `trace_samples`, with at least the
fields it lists. The other files hold what the tables and charts of Spec
§5.8 need and what the averages are taken over.

Charts are drawn by Typst, not stored.

## Conventions

- **CSV:** a header row, comma separated, CRLF line ends (RFC 4180, as
  `.gitattributes` checks them out), one row per record.
- **JSON:** a list of flat records, one per line.
- **Columns:** exactly those listed below, in that order.
  `typst/src/core/schema.typ` checks them on every build, so a renamed
  column fails the build instead of showing a wrong table.
- **Keys:** `dataset` is `chain`, `star`, `cycle`, `bitcoin_alpha` or
  `facebook`; level B names a `subgraph` by the dataset it comes from;
  `mode` is `plaintext`, `naive` or `mitigated`.
- **Vertices** are 0..n-1: the original IDs of the largest component,
  sorted and renumbered (Spec §4.2). The Appendix B chain 1–2–3–4–5 is
  therefore 0–4. Level B subgraphs are renumbered again (Spec §5.4), and
  their `center` is a vertex of the full graph.
- **Values:** shares and probabilities are fractions in [0, 1], not
  percentages; sizes are bytes; times are milliseconds; flags are `true`
  or `false`. Numbers are written in full precision; rounding and units
  are chosen in the thesis.
- **Computed, not displayed:** medians, shares and error counts are
  computed by the tested Python code and saved here; Typst only formats
  and draws them.

## run.json

Every folder has one. It says how the files next to it were made.

| Field | Content |
|---|---|
| `experiment`, `command` | folder name and the runner command |
| `started`, `duration_s` | UTC start and wall time of the whole run |
| `config` | the Appendix A configuration the run used |
| `block_format` | `block_id_bytes`, `payload_bytes`, `nonce_bytes`, `tag_bytes` |
| `environment` | versions of `obfs`, `python` and `cryptography`, and the `platform` string |

## examples

The three engines and the attack on the Appendix B graphs, with every
vertex as a source (Spec §6.2, steps 2–3). A naive or mitigated query runs
the real engine on a freshly initialized, encrypted Path ORAM that holds
the encoded graph and checks the invariant after every access. The budget
B is the maximum degree of the graph.

`graph_stats.csv`: same columns as in `level-a/`.

`correctness.csv`: per graph and mode.

| Column | Meaning |
|---|---|
| `dataset`, `mode` | graph and mode |
| `query_count` | sources run |
| `correct_share` | share with dist and order identical to the reference BFS |
| `burst_share` | share with bursts 1 + deg(u) (plaintext, naive) or 1 + B (mitigated) |
| `errors` | queries stopped by an ORAM error (invariant, stash overflow) |

A valid run has both shares 1 and `errors` 0 in every row (Spec §5.5,
step 6, §5.8).

`privacy_results.csv`: same columns as in `level-a/`. The fingerprint
database is built from the graph (Spec §4.13); the attack gets the bursts
the engines returned. A query stopped by an error is not attacked.

`tie_groups.json`: one record per fingerprint of the database and the
sources that share it, naive and mitigated. These are the tie groups of
Appendix B.

| Field | Meaning |
|---|---|
| `dataset`, `mode` | graph and mode |
| `fingerprint` | the burst lengths the server sees, in order |
| `sources` | the sources that produce it |

## level-a

Full graphs on the logical level: attack and analytic cost, no physical
ORAM (Spec §5.3, step 8).

`graph_stats.csv`: largest connected component of each dataset.

| Column | Meaning |
|---|---|
| `dataset` | dataset |
| `num_vertices`, `num_edges` | \|V\| and \|E\| (undirected) |
| `avg_degree` | 2\|E\| / \|V\| |
| `max_degree` | largest degree, the budget B |

`tree_params.csv`: the Path ORAM tree the full graph would need
(Spec §5.6).

| Column | Meaning |
|---|---|
| `dataset` | dataset |
| `num_blocks` | \|V\| + 2\|E\| + D: headers, slots and the dummy pool |
| `num_leaves` | the smallest power of two ≥ `num_blocks` |
| `depth` | L = log2(`num_leaves`) |
| `bucket_record_bytes` | one encrypted bucket: nonce + Z positions + tag |
| `bytes_per_access` | 2 (L + 1) `bucket_record_bytes`: the path read and written back |

`privacy_results.csv`: the attack, per dataset and mode.

| Column | Meaning |
|---|---|
| `dataset`, `mode` | dataset and mode |
| `query_count` | test sources attacked |
| `top1` | average top-1 credit, 1/t per query |
| `random_baseline` | 1 / \|V\| |
| `average_tie_size` | average t, candidates sharing the query's fingerprint |
| `unique_share` | share of all candidates whose fingerprint is unique |

`cost_results.csv`: analytic cost of one query (Spec §5.6).

| Column | Meaning |
|---|---|
| `dataset`, `mode` | dataset and mode |
| `logical_accesses` | block accesses of one BFS, dummy reads included |
| `dummy_accesses` | dummy reads padding the bursts |
| `dummy_ratio` | dummy reads over slot accesses, `dummy / (2|E| + dummy)` |
| `bytes_per_access` | bytes per access: one record in plaintext, a path with ORAM |
| `query_bandwidth` | `logical_accesses * bytes_per_access` |

`attack_queries.csv`: one row per test source and attacked mode (`naive`,
`mitigated`), the values the privacy averages are taken over. Plaintext
is not attacked: the server sees the vertices, so its row in
`privacy_results.csv` is fixed (Spec §5.3).

| Column | Meaning |
|---|---|
| `dataset`, `mode` | dataset and mode |
| `query_id` | index of the test source, as in `trace_samples.json` |
| `source`, `degree` | the test source and its degree |
| `tie_size` | t, candidates with the same fingerprint |
| `top1_credit` | 1 / t |

`tie_sizes.csv`: how the fingerprints group all candidates, one row per
tie size that occurs. Mitigated has one row, a single group of all
\|V\| candidates.

| Column | Meaning |
|---|---|
| `dataset`, `mode` | dataset and mode (`naive`, `mitigated`) |
| `tie_size` | t |
| `group_count` | fingerprints shared by exactly t candidates |
| `candidate_count` | `tie_size * group_count` |

`trace_samples.json`: what the server sees for three test sources, of
the lowest, the middle and the highest degree group (Spec §5.7).

| Field | Meaning |
|---|---|
| `dataset`, `mode` | dataset and mode |
| `query_id` | index of the test source, as in `attack_queries.csv` |
| `burst_lengths` | accesses per processed vertex, in BFS order |
| `vertices` | plaintext: the processed vertices in that order (Spec §4.12); empty for the ORAM modes, which hide them |

## level-b

Planned: the runner does not write this folder yet. The format below is
the one the Typst package reads.

Physical Path ORAM on a connected subgraph of each dataset (Spec
§5.4–5.5): encrypted buckets, at least 10 sources, one warm-up and three
measured runs per source and mode, the ORAM reinitialized before each run
and the initialization not timed.

`subgraph_stats.csv`: the subgraphs.

| Column | Meaning |
|---|---|
| `subgraph` | dataset it is taken from |
| `center` | the BFS start in the full graph (Spec §5.4, step 2) |
| `num_vertices`, `num_edges`, `avg_degree`, `max_degree` | as in `graph_stats.csv`; `max_degree` is the level B budget B |

`tree_params.csv`: the ORAM actually built, same columns as in `level-a/`
with `subgraph` for `dataset`.

`physical_results.csv`: one row per measured run; warm-up runs are not
written.

| Column | Meaning |
|---|---|
| `subgraph`, `mode` | subgraph and mode |
| `source` | source vertex |
| `repetition` | measured run, from 0 |
| `logical_accesses` | ORAM accesses counted during the run, against Spec §5.6 |
| `elapsed_ms` | wall time of the query |
| `avg_stash`, `max_stash` | stash size over the run's accesses |
| `correctness` | `true` if dist and order match the reference BFS |
| `error` | empty, or the ORAM error that stopped the run |

`physical_summary.csv`: computed from `physical_results.csv`, per
subgraph and mode.

| Column | Meaning |
|---|---|
| `subgraph`, `mode` | subgraph and mode |
| `query_count` | measured runs |
| `correct_share` | share of runs with `correctness` true |
| `median_elapsed_ms` | median of `elapsed_ms` |
| `avg_stash` | mean of `avg_stash` |
| `max_stash` | largest `max_stash` |
| `errors` | runs with an `error` |

`stash_trace.json`: stash size during one measured run per subgraph and
mode.

| Field | Meaning |
|---|---|
| `subgraph`, `mode` | subgraph and mode |
| `source` | source vertex |
| `stash_sizes` | stash size after every ORAM access |

`path_samples.json`: what the server sees of the ORAM, the first 500
accesses of one measured run per subgraph and mode (Spec §5.7). Every
access reads one path and writes the same path back, so a path is given
by its leaf.

| Field | Meaning |
|---|---|
| `subgraph`, `mode` | subgraph and mode |
| `source` | source vertex |
| `num_leaves` | leaves of the tree |
| `leaves` | leaf of the read_path and write_path of every access, in order |
