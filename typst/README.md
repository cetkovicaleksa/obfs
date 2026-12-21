# obfs (Typst)

The thesis on private BFS over Path ORAM as a Typst package: its layout
(with the cover and forms of the Faculty of Technical Sciences), the
helpers of its chapters and its drawings, tables, charts and algorithms.
It is meant for a thesis that extends this work or starts from it: one
`#show: thesis` gives the same look, and the components are there to
reuse or to ignore.

```typ
#import "@local/obfs:0.2.0": *

#show: thesis.with(
  ..yaml("thesis.yml"),
  bibliography: bibliography("thesis.bib"),
)

= Увод <ch:intro>

#figure(fig.encoding(), caption: [Кодирање графа]) <fig:encoding>
#figure(tbl.privacy(path("results/level-a/privacy_results.csv")), caption: [Приватност]) <tbl:privacy>
#plot(plt.top1(path("results/level-a/privacy_results.csv")), caption: [Успешност напада]) <plt:top1>
#alg.path() <alg:path>
```

## Install

The package is local: it is not on Typst Universe. Link (or copy) the
folder `typst/` of the repository into the local package folder once.
Run the commands from the root of the repository, the folder that holds
`typst/`:

```sh
git clone https://github.com/cetkovicaleksa/obfs
cd obfs
mkdir -p ~/.local/share/typst/packages/local/obfs
ln -sfn "$PWD/typst" ~/.local/share/typst/packages/local/obfs/0.2.0
ls ~/.local/share/typst/packages/local/obfs/0.2.0/typst.toml
```

The last command must print the path; "No such file" means the link is
broken, because `ln -s` stores its target as written and does not check
it. The target has to be the absolute path of `typst/`, so `$PWD` must be
the root of the repository when the link is made. `-n` replaces a link
left from an earlier attempt instead of making a new one inside it.

Without a clone, download `obfs-typst-0.2.0.zip` from a
[release](https://github.com/cetkovicaleksa/obfs/releases) and extract
it into the local package folder. The archive holds `obfs/0.2.0/`:

```sh
mkdir -p ~/.local/share/typst/packages/local
unzip obfs-typst-0.2.0.zip -d ~/.local/share/typst/packages/local
```

The folder is `{data-dir}/typst/packages/local/obfs/0.2.0`, where
`{data-dir}` is `$XDG_DATA_HOME` or `~/.local/share` on Linux,
`~/Library/Application Support` on macOS and `%APPDATA%` on Windows. The
packages it depends on are downloaded by Typst on the first compilation.

## Start a thesis

```sh
typst init @local/obfs:0.2.0 my-thesis
cd my-thesis
typst watch main.typ
```

The new project compiles as it is. Its starter text is the guide to
writing: the first chapter covers the files and the build, the second
every element of the text next to its source. `AGENTS.md` there holds the
conventions for coding agents that add figures or help with the layout.

| File | Holds |
|---|---|
| `main.typ` | `thesis` with its settings, the order of chapters and appendices |
| `thesis.yml` | data of the cover and forms |
| `prelude.typ` | the one import of the package, helpers of every chapter (`results`) |
| `chapters/`, `appendices/` | one file per chapter or appendix |
| `figures.typ` | drawings and charts of the new thesis |
| `frontmatter/`, `backmatter/` | dedication, list of symbols, biography |
| `thesis.bib`, `results/` | sources, results files |

```sh
typst compile main.typ                            # screen layout
typst compile --input print=true main.typ         # two-sided printout
typst compile --input copy-for=student main.typ   # copy named on the assignment
```

## `thesis`

`#show: thesis.with(..)` at the top of the main file sets, in order: the
cover, the assignment, the dedication, the contents and the lists, the
chapters, the bibliography, the appendices, the biography, the key words
documentation in Serbian and English and the statement on the conflict
of interest. Pages are numbered in Roman numerals from the cover and in
Arabic from the first chapter.

| Argument | Default | Meaning |
|---|---|---|
| `dedication` | `none` | text of the dedication, alone on its page |
| `outlines` | `outlines` | lists of the front matter, see below |
| `bibliography` | `none` | `bibliography("thesis.bib")`; set under Литература after the last chapter, in front of the appendices |
| `bio` | `none` | biography of the author, after the appendices |
| `print` | `auto` | `true` for the two-sided layout; `auto` reads `--input print=true` |
| `dialect` | `"ijekavian"` | or `"ekavian"`, see Dialect |
| `fonts` | `(:)` | families by role, see Fonts |
| anything else | | data of the cover and forms, see Metadata |

`#show: appendices` goes in front of the first appendix. From there
chapters are lettered (Додатак А) and so is everything in them
(Алгоритам А.1).

### Metadata

Every other named argument is a field of the cover and forms, with the
names of the [ftn77-thesis](https://github.com/cetkovicaleksa/ftn77-thesis)
template, so one YAML file serves: `..yaml("thesis.yml")`. A field left
out, or named without a value, takes its default from `src/meta.typ`.

| Field | Meaning |
|---|---|
| `title`, `author` (`name`, `id`), `mentor` (`name`) | cover and forms |
| `degree`, `program`, `field`, `discipline` | cover and key words documentation |
| `assignment`, `assignment-number`, `assignment-date` | the assignment form |
| `copy-for` | `"student"` or `"mentor"`: the box ticked on the assignment; by default from `--input copy-for=..`, otherwise both empty |
| `abstract`, `subject-keywords`, `uc`, `note`, `holding-data`, `accepted-date` | key words documentation |
| `defense` (`date`, `president`, `member1`, `member2`) | the board |
| `publication` (`publisher`, `country`, `locality`, `place`, `year`) | `year` is the current year by default |
| `keywords`, `description` | properties of the PDF |
| `physical` | the physical description; counted from the document unless given |
| `en` | the same fields in English, for the English form |

The physical description (chapters / pages / sources / tables / figures
/ charts / appendices) is counted from the document. Charts are the
figures set with `plot`.

### Lists

`outlines` is an array: contents, then the lists of figures, tables,
charts, algorithms, listings and equations. A list with nothing to show
is left out, with its entry in the contents, so a thesis without, say,
listings has no empty Списак листинга. Anything can be appended, an
`outline` or a page with a heading:

```typ
#show: thesis.with(
  outlines: (
    ..outlines,
    outline(title: [Списак скраћеница], target: <abbreviation>),
    include "frontmatter/oznake.typ", // = Ознаке <symbols>, then a table
  ),
)
```

`pagebreak(weak: true)` between two of them starts a new page. An
equation is listed when it has a title (`eqtitle`).

| List | Holds | Made with |
|---|---|---|
| Списак слика | figures | `figure(..)` with a drawing or image, `notefigure(..)` |
| Списак табела | tables | `figure(..)` with a `table` |
| Списак графика | charts | `plot(..)` |
| Списак алгоритама | algorithms | `algorithm(..)`, `procedure(..)`, the module `alg` |
| Списак листинга | listings | `figure(..)` with a block of code |
| Списак израза | equations | a displayed equation after `eqtitle[..]` |

A listing is captioned „Листинг“ above the code, ruled like an algorithm
and continued on the next page when it does not fit:

````typ
#figure(
  ```py
  def bfs(adj, s): ...
  ```,
  caption: [Претрага у ширину],
) <lst:bfs>
````

### Dialect

The words that the package brings (headers of tables, labels of charts,
text of drawings and algorithms) are written once, in ijekavian.
`dialect: "ekavian"` applies one show rule that rewrites the words in
which the two dialects differ (`src/dialect.typ`). The rule covers the
whole document; an ekavian text has none of those forms, so only the
words of the package change. A new ijekavian word in the package needs
its stem in that file. The template sets `"ekavian"`.

### Fonts

`fonts:` replaces families by role; a value is one name or a list, of
which the first installed is used.

| Role | Default | Used for |
|---|---|---|
| `body` | Minion 3, Times New Roman, Liberation Serif | text |
| `title` | `auto` | chapter titles |
| `small` | `auto` | running header, labels in the note column |
| `dedication` | `auto` | Arno Pro, then the title font |
| `math` | Minion Math, New Computer Modern Math | math |
| `raw` | Source Code Pro, Courier New, Liberation Mono | code |
| `form` | Liberation Sans | cover and forms |
| `symbols` | Noto Sans Symbols 2, Noto Sans Symbols2, DejaVu Sans, DejaVu Sans Mono | ballot boxes of the assignment |

`auto` follows the text font: with Minion 3 its optical sizes (Minion 3
Subhead, Minion 3 Caption), otherwise the text font itself. Typst warns
of every family in a list that is not installed, so on a machine without
Minion the fallbacks are used and named in warnings. To silence them,
name the installed families alone:

```typ
fonts: (body: "Libertinus Serif", math: "Libertinus Math", symbols: "Noto Sans Symbols 2")
```

## Helpers

All are exported from the package directly; each has a doc comment with
an example in `src/prelude.typ`.

| Name | Use |
|---|---|
| `en[..]` | English term kept in the text |
| `note[..]` | note in the margin, numbered like a footnote |
| `notefigure(..)` | figure in the note column, takes the arguments of `figure` |
| `wideblock[..]` | block over the text and the note column, for a wide figure or table |
| `plot(..)` | a chart: `figure` of the kind „График“, listed and counted apart |
| `algorithm(caption:, io)[..]` | pseudocode, lines as a numbered list |
| `procedure(caption:, io, ..steps)` | steps in words; `step(<label>)[..]` for a step that is referenced |
| `line-label(<label>)` | label of a line of pseudocode |
| `eqtitle[..]` | title of the next displayed equation, for the list of equations |
| `noindent` | continues a sentence after a displayed equation |
| `only-in-text[..]` | part of a caption left out of the lists (a citation) |
| `dist`, `Access`, `pos` | names in math: `$dist[v]$`, `$Access("read", b)$`, `$pos[b]$` |
| `placeholder[..]`, `todo[..]` | unfinished parts, see Warnings |

The project's `prelude.typ` imports the package with `*` and is imported
by every chapter, so the version of the package is named in one place.

## Components

The modules are named as the labels of what they hold.

### `fig`: drawings

Each returns the drawing alone, for `figure(..)` or `notefigure(..)`.

| Function | Shows |
|---|---|
| `fig.chain(n:, source:, unit:)` | a chain with the source filled |
| `fig.chain-bfs()` | BFS from vertex 1 on a chain: order and burst sizes |
| `fig.oram-tree(buckets:, path:, z:, unit:)` | a Path ORAM tree, one path stressed |
| `fig.oram-structure()` | tree, position map and stash |
| `fig.oram-access(buckets:, path:, note:)`, `fig.oram-accesses()` | one access; two accesses in a row (wide) |
| `fig.burst-columns(order, degree, budget:, unit:)`, `fig.bursts()` | bursts without and with padding (note column) |
| `fig.system-model()` | client, server and the trust boundary |
| `fig.small-graph(positions, edges, unique)` | a small graph with the uniquely identified vertices filled |
| `fig.example-graph()`, `fig.encoding()` | the example graph and its encoding into blocks |
| `fig.trace()` | what the server sees, naive and mitigated (wide) |

### `tbl`: tables

Each returns a bare `table` for `figure(..)` and takes the arguments of
`table`. The first five are static; the others read a results file.

| Function | File (folder of `results/`) | Shows |
|---|---|---|
| `tbl.records()` | | kinds of records: header, slot, dummy, empty |
| `tbl.parameters(dummy:, stash:)` | | parameters of Path ORAM in the prototype |
| `tbl.modes()` | | the three modes of the search (wide) |
| `tbl.hides()` | | what each layer of protection hides |
| `tbl.ties()` | | tie groups of a chain, a star and a cycle |
| `tbl.graph(f)` | `examples/` or `level-a/graph_stats.csv`, `level-b/subgraph_stats.csv` | \|V\|, \|E\|, average and maximum degree (and the center) |
| `tbl.tree(f)` | `level-a/` or `level-b/tree_params.csv` | blocks, leaves, depth L, bucket and access bytes |
| `tbl.correctness(f)` | `examples/correctness.csv`, `level-b/physical_summary.csv` | queries, identical dist and order (%), bursts (%), errors |
| `tbl.privacy(f)` | `examples/` or `level-a/privacy_results.csv` | top-1, 1/\|V\|, tie size, unique share (%) |
| `tbl.groups(f)` | `examples/tie_groups.json` | every tie group: fingerprint and its sources |
| `tbl.cost(f)` | `level-a/cost_results.csv` | accesses, dummy ratio (%), bytes, bandwidth |
| `tbl.physical(f)` | `level-b/physical_summary.csv`, `level-b/physical_sources.csv` | median time, average and maximum stash, errors |
| `tbl.run(f)` | any `run.json` | command, start, duration, versions, platform |
| `tbl.config(f)` | any `run.json` | configuration and block format |

### `plt`: charts

Each returns a Lilaq diagram for `plot(..)`.

| Function | File | Shows |
|---|---|---|
| `plt.top1(f)` | `examples/` or `level-a/privacy_results.csv` | top-1 per mode, 1/\|V\| dashed, log scale |
| `plt.accesses(f)` | `level-a/cost_results.csv` | logical accesses per mode, log scale |
| `plt.bandwidth(f)` | `level-a/cost_results.csv` | bandwidth per mode, log scale, one unit |
| `plt.bursts(f, dataset:, query:)` | `level-a/trace_samples.json` | burst lengths of one query, naive and mitigated |
| `plt.ties(f, mode:)` | `level-a/tie_sizes.csv` | tie size against candidate count, log-log |
| `plt.credit(f, mode:)` | `level-a/attack_queries.csv` | top-1 credit of every query against source degree |
| `plt.time(f)` | `level-b/physical_results.csv` | time per run, box plots |
| `plt.stash(f, subgraph:, vertex:)` | `level-b/stash_trace.json` | stash size after every access of one query |
| `plt.paths(f, subgraph:)` | `level-b/path_samples.json` | leaf of every access |

### `alg`: algorithms

Each is a whole figure with its caption: `#alg.path() <alg:path>`. They
take `caption:` (another caption) and `placement:` (`top` to float).

`alg.access` (one logical access, in words), `alg.oram-bfs` (BFS over
Path ORAM, naive and mitigated), `alg.load`, `alg.bfs`, `alg.encode`,
`alg.encrypt`, `alg.path`, `alg.evict`, `alg.access-exact`, `alg.init`,
`alg.invariant`, `alg.attack`, `alg.sources`, `alg.subgraph`. Some carry
labels of lines and steps that the text may reference
(`<line:pad-first>`, `<step:read-path>`, ...); the doc comments in
`src/alg.typ` list them. A reference from one algorithm to another is
printed only if the other one is in the document.

### Results files

A table or chart of results takes its file as the first argument, and it
must be a `path(..)` made in the document: a package cannot read the
files of a project through a string, but it can through a `path`. The
template defines `results(name) = path("results/" + name)` for that.
Nothing is copied by hand: the file is read when the document compiles.

`src/core/schema.typ` lists the columns of every results file with a
kind. Loading checks that the columns match exactly, so a renamed column
fails the build with its name instead of showing a wrong table. A table
that reads files of several experiments picks the schema by the columns
of the file.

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

Table options: `columns` (which and in what order), `units`, `digits`
(one value or per column), `fraction`, `labels`, `align` and any argument
of `table`; `tbl.run` takes `fields:` to show only some rows. Chart
options: `unit`, `ylabel`, `labels`, `width`, `height` and any argument
of `lq.diagram`; `bursts`, `stash` and `paths` also take `modes` and
`yscale`.

`auto` picks a unit per value and writes it after the number
(`19,54 GB`). A fixed unit converts the whole column and moves the unit
to the header. On a chart `auto` picks one unit for the whole axis.

```typ
#figure(
  tbl.cost(results("level-a/cost_results.csv"), units: (query_bandwidth: "GB")),
  caption: [Трошак],
) <tbl:cost>
#plot(plt.bandwidth(results("level-a/cost_results.csv"), unit: "MB"), caption: [Саобраћај]) <plt:bandwidth>
```

Names, headers, axis titles and shades are in `src/core/labels.typ`.
Every function takes `labels:`, merged over the defaults one level deep:

```typ
#tbl.privacy(f, labels: (values: (naive: "Наивни ORAM")))
```

## Labels and anchors

A label is `<prefix:name>`; a reference carries its noun in the case the
sentence needs, and the number is printed after it.

| Prefix | For | Reference |
|---|---|---|
| `ch`, `sec`, `app` | chapter, section, appendix | `@ch:theory[поглављу]` |
| `fig`, `tbl`, `plt` | figure, table, chart | `@fig:trace[слици]`, `@tbl:cost[табеле]`, `@plt:top1[графику]` |
| `alg`, `line`, `step` | algorithm, its line, its step | `@alg:path[алгоритам]`, `@line:pad-first[реду]` |
| `lst` | listing | `@lst:bfs[листингу]` |
| `eq` | equation | `@eq:num-blocks[израза]` |

A label on a heading is also a named destination of the PDF, so
`thesis.pdf#ch:theory` opens that chapter. The parts that `thesis` sets
have plain anchors: `contents`, `figures`, `tables`, `charts`,
`algorithms`, `listings`, `equations`, `dedication`, `bibliography`,
`biography`. A
list of one's own gets one by its heading (`= Ознаке <symbols>`). The
forms of the faculty have none: their headings are set by ftn77-thesis.

## Warnings

Typst has no function that warns, but it warns of a font that is not
installed, so `todo` and `placeholder` name their text as a font of an
empty text. Each one compiles to a warning, in lower case:

```
warning: unknown font family: todo: заменити почетни текст поглављима рада.
warning: unknown font family: placeholder: биографија аутора.
```

`typst query main.typ "<todo>" --field value` lists the notes as well. A
finished thesis compiles with neither.

## Without `thesis`

The helpers and components work in any document; the settings then keep
their defaults (screen layout, default fonts), and the style of tables
and captions is that of the document.

```typ
#import "@local/obfs:0.2.0": fig, plot, tbl
#figure(fig.oram-structure(), caption: [Path ORAM])
```

## Source and dependencies

```
lib.typ               what the package exports
src/thesis.typ        thesis, outlines
src/layout.typ        page, text, headings, figures, lists, appendices
src/forms.typ         cover and forms, with src/form-style.typ and src/meta.typ
src/config.typ        fonts, print and copy-for inputs, state of the document
src/dialect.typ       the ekavian show rule
src/prelude.typ       helpers of the text
src/fig.typ           drawings, drawn in src/fig/{theory,model,design}.typ
src/tbl.typ           tables
src/plt.typ           charts
src/alg.typ           algorithms
src/core/             schemas, loading, formatting, labels, table and chart drawing
assets/csl/           IEEE citation style with Serbian terms
template/             the starter project of `typst init`
```

Typst 0.15, and from Typst Universe `ftn77-thesis:0.2.0` (cover and
forms), `marginalia:0.3.1` (note column), `lovelace:0.3.0` (pseudocode),
`cetz:0.5.3` (drawings), `lilaq:0.6.0` (charts) and `zero:0.6.1`
(numbers; the version Lilaq uses, so one setting covers tables and chart
ticks). Imports always use the `@preview/...` names, so vendoring changes
no code: copy the packages to `<dir>/preview/<name>/<version>` and this
one to `<dir>/local/obfs/0.2.0`, then compile with `--package-path <dir>`.
