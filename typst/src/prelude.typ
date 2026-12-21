// Helpers for the text of the chapters. Every name defined here is part
// of the package:
//   #import "@local/obfs:0.2.0": *
//
// Imports are inside the functions, so this file exports only the helpers.

/// Block that extends over the note column, for a figure or table wider
/// than the text. It keeps the distance of a figure from the text.
///
/// ```typ
/// #wideblock[
///   #figure(fig.oram-accesses(), caption: [Два узастопна приступа]) <fig:oram-accesses>
/// ]
/// ```
#let wideblock(..args, body) = {
  import "@preview/marginalia:0.3.1"
  v(1.4em, weak: true)
  marginalia.wideblock(..args, body)
  v(1.4em, weak: true)
}

/// A chart, as a figure of its own kind: it is captioned „График“,
/// numbered and listed apart from the drawings (Списак графика) and
/// counted as a chart in the key words documentation. Takes the arguments
/// of `figure`. The charts of the base thesis are in the module `plt`; a
/// chart of one's own is any drawing, such as a Lilaq diagram.
///
/// ```typ
/// #plot(
///   plt.top1(results("level-a/privacy_results.csv")),
///   caption: [Успешност напада по режимима],
/// ) <plt:top1>
/// ```
#let plot(..args) = {
  import "config.typ": chart-kind
  figure(kind: chart-kind, supplement: [График], ..args)
}

/// Figure in the note column, numbered and listed like a figure in the
/// text. Takes the arguments of `figure`.
///
/// ```typ
/// #notefigure(fig.bursts(), caption: [Приступи по обрађеном чвору]) <fig:bursts>
/// ```
#let notefigure(..args) = {
  import "@preview/marginalia:0.3.1"
  marginalia.notefigure(
    // The label of the caption is set like that of a figure in the text.
    show-caption: (number, caption) => {
      number
      strong({
        caption.supplement
        [~]
        caption.counter.display(caption.numbering)
      })
      caption.separator
      caption.body
    },
    ..args,
  )
}

/// Note in the margin, numbered like a footnote. For content that can be
/// skipped, never for a definition that is used later.
///
/// ```typ
/// ... највећег степена.#note[У пракси је довољна и горња граница степена.]
/// ```
#let note(..args, body) = {
  import "@preview/marginalia:0.3.1"
  marginalia.note(
    numbering: (..i) => super(numbering("1", ..i)),
    ..args,
    {
      set par(first-line-indent: 0pt, justify: false)
      body
    },
  )
}

/// English term kept in the text, in italics and hyphenated as English.
/// The same as `en` of the ftn77-thesis template.
///
/// ```typ
/// величина #en[burst]-а
/// ```
#let en = text.with(lang: "en", region: "UK", style: "italic")

/// Part of a caption that is left out of the lists in the front matter,
/// such as a citation: a citation printed there would be the first one in
/// the document and would change the numbers of the bibliography.
///
/// ```typ
/// caption: [Један логички приступ#only-in-text[ @stefanovRetrospectivePathORAM2020]]
/// ```
#let only-in-text(body) = context {
  import "config.typ": in-lists
  if not in-lists.get() { body }
}

/// Title of the displayed equation that follows, for the list of equations
/// in the front matter. It is not shown in the text, and an equation
/// without a title is left out of the list.
///
/// ```typ
/// #eqtitle[Укупан број логичких блокова]
/// $ N = abs(V) + 2 abs(E) + D, $ <eq:num-blocks>
/// ```
#let eqtitle(body) = [#metadata(body) <eq-title>]

/// Put in front of text that continues a sentence after a displayed
/// equation. Typst starts a new paragraph there, and with every paragraph
/// indented the line would be indented too.
///
/// ```typ
/// $ N = abs(V) + 2 abs(E) + D, $ <eq:num-blocks>
/// #noindent гдје је $D$ број ...
/// ```
#let noindent = context {
  let indent = par.first-line-indent
  h(-(if type(indent) == dictionary { indent.amount } else { indent }))
}

/// Names used in math, set upright and spaced as operators. Defined once,
/// so that they are written the same everywhere: `$dist[v]$` is the
/// distance from the source, `$Access("read", b)$` one logical access to
/// a block and `$pos[b]$` the leaf that the position map gives a block.
/// The arguments of `Access` stay strings.
///
/// ```typ
/// $v <- Access("read", f(u) + i)$, а затим $x <- pos[b]$ и $dist[v] <- dist[u] + 1$
/// ```
#let dist = math.op("dist")
#let Access = math.op("Access")
#let pos = math.op("pos")

/// Label of a line of pseudocode, from the lovelace package. The line is
/// then referenced as `@line:pad-first[реду]`.
///
/// ```typ
/// + #line-label(<line:pad-first>) *за* $i = deg(u), ..., B - 1$
/// ```
#let line-label(label) = {
  import "@preview/lovelace:0.3.0"
  lovelace.line-label(label)
}

/// Algorithm in pseudocode, a figure listed in Списак алгоритама. The first
/// content is the input and output, the second a numbered list with one
/// item per line and nested items for blocks. `placement: top` floats it
/// to the top of a page.
///
/// ```typ
/// #algorithm(
///   caption: [Путања до листа],
///   [
///     / Улаз: лист $x$
///     / Излаз: индекси чворова путање $P(x)$
///   ],
/// )[
///   + $n <- 2^L - 1 + x$
///   + *док* је $n != 0$
///     + #line-label(<line:parent>) $n <- floor((n - 1) slash 2)$
///   + *врати* $P$
/// ] <alg:path>
///
/// У @line:parent[реду] @alg:path[алгоритма] ...
/// ```
#let algorithm(caption: none, placement: none, io, body) = {
  import "@preview/lovelace:0.3.0": pseudocode-list
  import "frame.typ": algorithm-frame
  algorithm-frame(caption, placement, io, pseudocode-list(hooks: 0.5em, line-number-supplement: "ред", body))
}

/// A step of a `procedure` that is referenced: `@step:remap[кораку]`.
#let step(label, body) = (label: label, body: body)

/// A procedure given as steps in words, framed and listed like an
/// `algorithm`. Every argument after the input and output is one step:
/// content, or `step(<label>)[..]` for a step that is referenced.
///
/// ```typ
/// #procedure(
///   caption: [Један логички приступ],
///   [
///     / Улаз: блок $b$
///     / Излаз: садржај блока $b$
///   ],
///   [#en[Position map] даје лист $x$.],
///   step(<step:read-path>)[Са сервера се чита путања $P(x)$.],
/// ) <alg:access>
///
/// У @step:read-path[кораку] ...
/// ```
#let procedure(caption: none, placement: none, io, ..steps) = {
  import "frame.typ": algorithm-frame
  algorithm-frame(caption, placement, io, grid(
    columns: (auto, 1fr),
    column-gutter: 0.7em,
    row-gutter: 0.75em,
    ..steps
      .pos()
      .enumerate(start: 1)
      .map(((n, item)) => {
        let (label, body) = if type(item) == dictionary { (item.label, item.body) } else { (none, item) }
        (
          {
            // The reference shows the number of a hidden figure, which is
            // set to the number of the step.
            counter(figure.where(kind: "step")).update(n - 1)
            [#n.]
            if label != none {
              box[#figure(kind: "step", supplement: [корак], numbering: "1", none)#label]
            }
          },
          body,
        )
      })
      .flatten(),
  ))
}

/// Text that stands in for a part that is not written yet. Each one is
/// also a warning of the compiler, `unknown font family: placeholder: ..`
/// with its text, so that none is left in by oversight.
///
/// ```typ
/// #placeholder[Биографија аутора.]
/// ```
#let placeholder(body) = block(
  width: 100%,
  inset: (y: 0.6em),
  {
    import "core/warn.typ": warn
    warn("placeholder", body)
    set par(first-line-indent: 0pt)
    set text(style: "italic", fill: luma(90))
    body
  },
)

/// A visible note on what is left to do; remove them before submission.
/// Each one is also a warning of the compiler, `unknown font family:
/// todo: ..` with its text, and
/// `typst query main.typ "<todo>" --field value` lists their texts.
///
/// ```typ
/// #todo[Check the values against the final run.]
/// ```
#let todo(body) = block(
  width: 100%,
  fill: luma(240),
  inset: 0.6em,
  radius: 2pt,
  {
    import "core/warn.typ": plain-text, warn
    warn("todo", body)
    [#metadata(plain-text(body)) <todo>]
    set par(first-line-indent: 0pt, justify: false)
    set text(size: 0.9em, lang: "en")
    [*TODO.* #body]
  },
)
