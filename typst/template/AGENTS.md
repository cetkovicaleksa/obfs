# Guide for coding agents

This is a thesis written in Typst on top of the `obfs` package
(`@local/obfs:0.2.0`). The package owns the layout, the cover, the forms
of the faculty and a set of drawings, tables, charts and algorithms. This
project holds the content. Read this file before adding a figure or
touching the layout.

## Ground rules

- Language of the thesis text: Serbian, Cyrillic, impersonal. Keep the
  dialect of the existing chapters (`dialect:` in `main.typ` says which).
  Comments in the source are in plain English.
- Do not restyle. Fonts, margins, headings, captions, table rules and
  numbering come from the package. If something looks wrong, find the
  cause in the content first; a `set`/`show` rule in a chapter is the last
  resort and needs a comment that says why.
- Do not invent data. A table or chart of results reads a file under
  `results/`; if the file is missing, say so and stop.
- Do not commit or push unless asked.
- The source of the package is in the Typst package folder
  (`{data-dir}/typst/packages/local/obfs/0.2.0`, where `{data-dir}` is
  `~/.local/share` on Linux, `~/Library/Application Support` on macOS and
  `%APPDATA%` on Windows). `README.md` there documents every function;
  `src/fig/*.typ` and `src/core/chart.typ` are the reference for style.
  Change the package only when asked to; it is shared by other theses.

## Where things go

| What | Where |
|---|---|
| chapter | `chapters/NN-name.typ`, plus an `#include` in `main.typ` |
| appendix | `appendices/x-name.typ`, included after `#show: appendices` |
| drawing or chart of this thesis | a function in `figures.typ` |
| helper used by several chapters | `prelude.typ` |
| list of the front matter | a file in `frontmatter/`, added to `outlines:` in `main.typ` |
| metadata of the cover and forms | `thesis.yml` |
| source of the bibliography | `thesis.bib` (BibLaTeX) |
| results file | `results/<experiment>/<file>`, read with `results("..")` |

Every chapter starts with `#import "../prelude.typ": *`.

## Labels

Everything referenced has a label `<prefix:name>`, lower case, words
joined by hyphens. The function that draws a thing is named as its label
(`own.ring()` and `<fig:ring>`).

| Prefix | For | Reference |
|---|---|---|
| `ch` | chapter | `@ch:intro[поглављу]` |
| `sec` | section | `@sec:text[потпоглавље]` |
| `app` | appendix | `@app:procedures[додатку]` |
| `fig` | figure | `@fig:ring[слици]` |
| `tbl` | table | `@tbl:graphs[табеле]` |
| `plt` | chart | `@plt:path-length[графику]` |
| `alg` | algorithm, procedure | `@alg:sum[алгоритам]` |
| `lst` | listing | `@lst:bfs[листингу]` |
| `eq` | equation | `@eq:height[израза]` |
| `line` | line of an algorithm | `@line:add[реду]` |
| `step` | step of a procedure | `@step:write[кораку]` |

A reference always carries its noun in the case the sentence needs; the
number alone is printed after it. Labels are also anchors of the PDF
(`main.pdf#sec:text`), so they must be unique and stable. Parts outside
the chapters have plain anchors: `contents`, `figures`, `tables`,
`charts`, `algorithms`, `listings`, `equations`, `dedication`,
`bibliography`, `biography`.

## Adding a drawing

1. Check the module `fig` of the package first (`fig.oram-tree`,
   `fig.chain`, `fig.small-graph`, ...); a drawing with other arguments
   may be enough.
2. Otherwise add a function to `figures.typ` that returns the drawing
   alone, with no `figure` around it. Use CeTZ 0.5.3. Give it a `///`
   comment: what it shows and a short `typ` example.
3. Show it in the chapter:

   ```typ
   #figure(own.ring(), caption: [Циклус са шест чворова]) <fig:ring>
   ```

Style of a drawing, as in `src/fig/*.typ` of the package:

- black lines, 0.6 pt (`line-thin`); 1.5 pt only to stress one path;
- shades of grey and no colour: `luma(70)` for what the drawing is about
  (white text on it), `luma(185)` and `luma(225)` for lighter classes,
  dashed outline (`dash: "densely-dashed"`) for what is absent or fake;
- text in the font of the document at `0.9em`; math in `$..$`, so that a
  symbol in a drawing is the symbol of the text;
- sizes as named variables at the top of the function, positions computed
  from them, no magic coordinates repeated;
- a `unit` (the canvas length) argument when the drawing may be scaled for
  the margin;
- a key inside the drawing only when the caption cannot say it.

Widths: the text column is about 124 mm on screen and 120 mm in print; a
`wideblock` adds the note column (about 48 mm and 40 mm); a `notefigure`
has the note column only (42 mm and 34 mm). A drawing must fit the
narrower of the two layouts.

## Adding a table

A table is a bare `table` inside `figure` (a wrapper around it would turn
it into a figure of another kind). Rules, text size and the caption above
are set by the layout: give only `columns`, `align`, a `table.header` and
the cells. Numbers are right aligned, text left.

```typ
#figure(
  table(
    columns: (auto, 1fr),
    align: left,
    table.header[Ознака][Значење],
    [$Z$], [број блокова у чвору стабла],
  ),
  caption: [Параметри],
) <tbl:parameters>
```

Tables of results come from the module `tbl` (`tbl.graph`, `tbl.privacy`,
`tbl.cost`, ...) and take the file as `results("level-a/..")`. They
accept the arguments of `table` and options such as `units:` and
`digits:`; see the README of the package.

## Adding a chart

A chart goes in `plot(..)`, not `figure(..)`: it is then captioned
„График“, numbered and listed apart from the figures and counted as a
chart in the form of the faculty.

```typ
#plot(plt.top1(results("level-a/privacy_results.csv")), caption: [..]) <plt:top1>
#plot(own.path-length(), caption: [..]) <plt:path-length>
```

Charts of the base thesis are in the module `plt`. A new chart is a
function in `figures.typ` that returns a Lilaq 0.6.0 diagram: black and
grey, lines of 0.6 pt, axis labels in lower case with the symbol or unit
after a comma, the legend above the plot when there are several series,
log scale when the values span decades. Read the data from a results
file with `csv(..)` or `json(..)`; never type measured values in.

## Adding an algorithm

`algorithm(caption:, io)[list]` for pseudocode, `procedure(caption:, io,
..steps)` for steps in words; both are listed in Списак алгоритама. Key
words of pseudocode are bold and in the language of the thesis (*за*,
*док*, *ако*, *врати*). A line that is referenced gets
`#line-label(<line:name>)`, a step `step(<step:name>)[..]`. The
algorithms of the base thesis are in the module `alg` and take
`caption:` and `placement:`.

## Adding a listing

Code that is referenced is a `figure` with a fenced block of code in it;
it is captioned „Листинг“, ruled like an algorithm, listed in Списак
листинга and may continue on the next page. Code that only illustrates a
sentence is a fenced block in the text, with no figure. Keep lines under
about 70 characters, name the language of the block, and show the part
that the text discusses, not a whole file.

````typ
#figure(
  ```py
  def bfs(adj, s): ...
  ```,
  caption: [Претрага у ширину],
) <lst:bfs>
````

## Equations, notes, other helpers

- `#eqtitle[..]` in front of a displayed equation lists it in Списак
  израза; `#noindent` starts the text that continues the sentence after
  it.
- `#en[..]` for an English term kept in the text.
- `dist`, `Access` and `pos` are names for math (`$Access("read", b)$`,
  `$pos[b]$`); write them without quotes. Their arguments stay strings.
- `#note[..]` for a margin note; use them sparingly, never for a
  definition that is used later.
- `#only-in-text[ @key]` for a citation inside a caption, so that the
  lists of the front matter do not change the numbering of the sources.
- `#todo[..]` and `#placeholder[..]` for unfinished parts. Each one is a
  compiler warning (`unknown font family: todo: ..`); a finished thesis
  compiles without them.

## Layout help

- A figure stays where it is written; `placement: top` floats it to the
  top of a page. Float a figure when it leaves a large gap at the bottom
  of a page or splits a paragraph badly; keep it in place when the text
  right after it reads it step by step.
- A figure wider than the text goes in `#wideblock[..]`; a small one that
  only illustrates goes in `#notefigure(..)`. Two notes or note figures
  next to the same lines push each other down: move one a paragraph away.
- A heading must not end a page and a figure must not come before the
  first reference to it. Fix both by moving the figure in the source, not
  with `#pagebreak()` or `#v(..)`.
- A wide table: shorten the header cells, use `1fr` for the text column,
  then `wideblock`; do not shrink the text.
- A long outline entry is the caption itself: keep captions to one
  sentence without a full stop.

## Build and check

```sh
typst compile main.typ                                   # screen layout
typst compile --input print=true main.typ print.pdf      # print layout
typst query main.typ "<todo>" --field value              # open notes
```

After every change to a figure or to the layout:

1. Compile both layouts. No errors, and no new warnings: warnings of
   fonts that are not installed are expected on a machine without them,
   `todo:` and `placeholder:` warnings list what is unfinished.
2. Render the pages that changed and look at them, in both layouts:
   `pdftoppm -r 80 -png -f 12 -l 13 main.pdf page`. Check that nothing is
   clipped or overlaps, that text in a drawing is not smaller than the
   caption, that the figure is on or after the page of its first
   reference, and that the page count did not change by accident.
3. Check the lists of the front matter when a caption or heading
   changed. A list appears with the first figure of its kind and is left
   out when there is none.
4. Report what changed and on which pages, and what could not be
   checked.
