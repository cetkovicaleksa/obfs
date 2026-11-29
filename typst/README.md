# obfs (Typst)

Tables and charts of the thesis, drawn from the files the runner writes
under `results/` (Spec §5.7, §5.8), and the thesis layout. Nothing is
copied by hand: every table and chart reads the file it shows when the
document compiles.

## Install

`typst/` is a package (`typst.toml`, `obfs:0.1.0`). Link it into the local
package folder once:

```sh
mkdir -p ~/.local/share/typst/packages/local/obfs
ln -s "$PWD/typst" ~/.local/share/typst/packages/local/obfs/0.1.0
```

(on macOS `~/Library/Application Support/typst/packages/local/...`).

## Use

```typ
#import "@local/obfs:0.1.0": tables, charts, thesis
#show: thesis

#figure(
  tables.privacy(path("/results/level-a/privacy_results.csv")),
  caption: [Приватност по режиму],
)
#figure(
  charts.top1(path("/results/level-a/privacy_results.csv")),
  caption: [Top-1 успјешност напада],
)
```

Every table and chart takes its results file as the first argument, and
it must be a `path(..)` made in the document: a package cannot read the
project's files through a string, but it can through a `path`. There are
no default files, so the thesis decides where its results live (e.g. a
copy of `results/` in the thesis repository). `path("/...")` is from the
`--root`, `path("...")` from the file that writes it.

`thesis` sets only what the results need (language, decimal comma, table
rules, table captions above). The full layout will go there later, so
the chapters do not change.

The showcase compiles every table and chart. Level A comes from
`results/level-a/`. Until the runner writes the examples and level B
folders, the showcase reads format samples in `showcase/samples/`: the
examples from an earlier run, level B with made-up time, stash,
correctness and path values. The sections say which is which.

```sh
typst compile --root . typst/showcase/showcase.typ
```

## Tables and charts

| Call | File (folder of `results/`) | Shows |
|---|---|---|
| `tables.graph(f)` | `examples/` or `level-a/graph_stats.csv`, `level-b/subgraph_stats.csv` | \|V\|, \|E\|, average and maximum degree (and the center) |
| `tables.tree(f)` | `level-a/` or `level-b/tree_params.csv` | blocks, leaves, depth L, bucket and access bytes |
| `tables.correctness(f)` | `examples/correctness.csv`, `level-b/physical_summary.csv` | queries, identical dist and order (%), bursts (%), errors |
| `tables.privacy(f)` | `examples/` or `level-a/privacy_results.csv` | top-1, 1/\|V\|, tie size, unique share (%) |
| `tables.groups(f)` | `examples/tie_groups.json` | every tie group: fingerprint and its sources |
| `tables.cost(f)` | `level-a/cost_results.csv` | accesses, dummy ratio (%), bytes (B), bandwidth (auto) |
| `tables.physical(f)` | `level-b/physical_summary.csv`, `level-b/physical_sources.csv` | median time (s), average and maximum stash, errors; per source also its degree |
| `tables.run(f)` | any `run.json` | command, start, duration, obfs, Python and cryptography versions, platform, processor |
| `tables.config(f)` | any `run.json` | Appendix A configuration and block format |
| `charts.top1(f)` | `examples/` or `level-a/privacy_results.csv` | top-1 per mode, 1/\|V\| dashed, log scale |
| `charts.accesses(f)` | `level-a/cost_results.csv` | logical accesses per mode, log scale |
| `charts.bandwidth(f)` | `level-a/cost_results.csv` | bandwidth per mode, log scale, one unit (auto) |
| `charts.bursts(f)` | `level-a/trace_samples.json` | burst lengths of one query, naive and mitigated |
| `charts.ties(f)` | `level-a/tie_sizes.csv` | tie size against candidate count, log-log |
| `charts.credit(f)` | `level-a/attack_queries.csv` | top-1 credit of every query against source degree, log-log |
| `charts.time(f)` | `level-b/physical_results.csv` | time per run, naive and mitigated, box plots |
| `charts.stash(f)` | `level-b/stash_trace.json` | stash size after every access of one query |
| `charts.paths(f)` | `level-b/path_samples.json` | leaf of every access, naive and mitigated |

A table that reads files of several experiments picks the schema by the
file's columns. `bursts` takes `dataset:` and `query:` (`query_id` of a trace
sample); `stash` takes `subgraph:` and `vertex:`, `paths` takes
`subgraph:` (`auto` is the first in the file); `ties` and `credit` take
`mode:` (`naive`). `run` takes `fields:` to show only some rows (keys of
`labels.run`).

Tables return a plain `table` and charts a Lilaq diagram; captions and
labels belong to the document's `#figure`.

Table options: `columns` (which and in what order), `units`,
`digits` (one value or per column), `fraction`, `labels`, `align`, and any
`table` argument. Chart options: `unit`, `ylabel`, `labels`,
`width`, `height`, and any `lq.diagram` argument; `bursts`, `stash` and
`paths` also take `modes` and `yscale`.

## Schemas and units

`src/core/schema.typ` lists the columns of every results file with a
kind. Loading checks that the columns match exactly, so a renamed column
fails the build with its name instead of showing a wrong table.

| Kind | Shown as | Units |
|---|---|---|
| `key` | its label (`labels.values`), on one line | |
| `count` | grouped digits | |
| `number` | rounded to `digits` (2) | |
| `probability` | rounded, or `1/n` below `fraction` (0.01) | |
| `ratio` | rounded | `""`, `"%"` |
| `bytes` | grouped or rounded, with a unit | `B`, `kB`, `MB`, `GB`, `TB`, `KiB`, `MiB`, `GiB`, `TiB` |
| `duration` (ms) | rounded, with a unit | `ms`, `s`, `min` |
| `flag` | `labels.flags` (да, не) | |
| `text` | as is, `—` when empty | |
| `sequence` | `(a, b, c)` | |
| `set` | `{a, b, c}` | |

`auto` picks a unit per value and writes it after the number
(`19,54 GB`). A fixed unit converts the whole column and moves the unit
to the header (`Bandwidth по упиту (GB)`). Each table has its own default
units, and `units:` is merged over them:

```typ
#tables.cost(path("/results/level-a/cost_results.csv"), units: (query_bandwidth: "GB"))
#charts.bandwidth(path("/results/level-a/cost_results.csv"), unit: "MB")
```

On a chart `auto` picks one unit for the whole axis, from the largest
value.

## Labels

Names, headers, axis titles and colours are in `src/core/labels.typ`
(Serbian, ijekavian, Cyrillic). Every function takes `labels:`, merged
over the defaults one level deep:

```typ
#tables.privacy(f, labels: (values: (naive: "Наивни ORAM")))
```

## Layout and dependencies

```
lib.typ              tables, charts, thesis
src/tables.typ       public tables (imports inside the functions)
src/charts.typ       public charts
src/thesis.typ       the thesis show rule
src/core/            schema, loading, formatting, labels, drawing
```

Dependencies: Typst 0.15, `@preview/lilaq:0.6.0` and `@preview/zero:0.6.1`
(the zero version Lilaq uses, so one `set-num` covers tables and chart
ticks). Imports always use the `@preview/...` names, so vendoring changes
no code: copy the packages to `<dir>/preview/<name>/<version>` (Lilaq also
needs `elembic:1.1.1`, `tiptoe:0.4.0` and, for box plots, `komet:0.1.0`)
and this package to `<dir>/local/obfs/0.1.0`, then compile with
`--package-path <dir>`.
