// The thesis as one show rule: the forms of the faculty around the text,
// and the front matter in front of it.
#import "config.typ": print-input, resolve-fonts
#import "meta.typ": resolve
#import "forms.typ": end-forms, front-forms
#import "config.typ": chart-kind, config, part
#import "layout.typ": bibliography-part, dedication as dedication-page, frontmatter, layout
#import "dialect.typ": dialects, in-dialect

// A list of the front matter that is left out while nothing is listed in
// it, so that a thesis without, say, algorithms has no empty list.
// The heading carries `label`, the anchor of the list in the PDF.
#let list-of(title, label, target, listed: auto, ..args) = context {
  if query(if listed == auto { target } else { listed }).len() == 0 { return }
  [#heading(title) #label]
  outline(title: none, target: target, ..args)
}

/// The lists `thesis` puts in the front matter unless it is given others:
/// contents, then the lists of figures, tables, charts, algorithms,
/// listings and equations. A list with nothing in it is left out, with its
/// entry in the contents. An equation is listed if it has a title
/// (`eqtitle`).
///
/// Anything can be added to them, an `outline` or a page with a heading,
/// such as a list of symbols:
///
/// ```typ
/// #show: thesis.with(
///   outlines: (
///     ..outlines,
///     outline(title: [Списак скраћеница], target: <abbreviation>),
///     include "frontmatter/oznake.typ",
///   ),
/// )
/// ```
///
/// A new page starts where `pagebreak(weak: true)` is put between two of
/// them.
#let outlines = (
  list-of([Садржај], <contents>, heading, depth: 2),
  pagebreak(weak: true),
  list-of([Списак слика], <figures>, figure.where(kind: image)),
  list-of([Списак табела], <tables>, figure.where(kind: table)),
  list-of([Списак графика], <charts>, figure.where(kind: chart-kind)),
  pagebreak(weak: true),
  list-of([Списак алгоритама], <algorithms>, figure.where(kind: "algorithm")),
  list-of([Списак листинга], <listings>, figure.where(kind: raw)),
  list-of([Списак израза], <equations>, math.equation.where(block: true), listed: <eq-title>),
)

/// The layout of the thesis, applied once at the top of the main file. It
/// sets the cover and the assignment, the dedication, the lists, the text,
/// the bibliography, the appendices, the biography and, at the end, the
/// key words documentation in Serbian and in English and the statement on
/// the conflict of interest.
///
/// ```typ
/// #import "@local/obfs:0.2.0": *
///
/// #show: thesis.with(
///   ..yaml("thesis.yml"),
///   dedication: [Мојој породици.],
///   outlines: (..outlines, include "frontmatter/oznake.typ"),
///   bibliography: bibliography("thesis.bib"),
///   bio: [Рођен је ...],
/// )
///
/// #include "chapters/01-uvod.typ"
///
/// #show: appendices
/// #include "appendices/a-postupci.typ"
/// ```
///
/// - dedication: text of the dedication, alone on its page; none leaves
///   the page out.
/// - outlines: what follows the dedication, see `outlines`.
/// - bibliography: the sources, `bibliography("thesis.bib")`. It is set
///   under the heading Литература after the last chapter, in front of the
///   appendices; none leaves it out.
/// - bio: biography of the author, after the appendices, under the
///   heading Биографија; none leaves it out.
/// - print: true lays the document out for a two-sided printout (binding
///   margin, chapters on right-hand pages); auto takes it from
///   `--input print=true`.
/// - dialect: "ijekavian" or "ekavian", the dialect of the words that the
///   tables, charts, drawings and algorithms of the package bring.
/// - fonts: families that replace the default ones, by their role, e.g.
///   `(body: "Libertinus Serif", math: "Libertinus Math")`. The roles are
///   body, title, small, dedication, math, raw, form and symbols.
/// - meta: every other named argument is data for the cover and the forms
///   (title, author, mentor, assignment, abstract, keywords, defense, en,
///   ...), with the names of the ftn77-thesis template; `src/meta.typ`
///   lists them with their defaults. `copy-for` ticks the box of the copy
///   on the assignment ("student" or "mentor"); by default it comes from
///   `--input copy-for=student`.
#let thesis(
  dedication: none,
  outlines: outlines,
  bibliography: none,
  bio: none,
  print: auto,
  dialect: "ijekavian",
  fonts: (:),
  ..meta,
  body,
) = {
  assert(meta.pos() == (), message: "obfs: thesis takes named arguments only")
  assert(dialect in dialects, message: "obfs: dialect must be one of " + repr(dialects) + ", not " + repr(dialect))
  let meta = resolve(meta.named())
  let cfg = (
    print: if print == auto { print-input } else { print },
    fonts: resolve-fonts(fonts),
    bibliography: bibliography,
  )

  set document(
    title: meta.title,
    author: meta.author.name,
    description: meta.description,
    keywords: meta.keywords + meta.en.keywords,
  )

  // Cover and assignment in front, outside the rules of the text.
  front-forms(cfg, meta)

  {
    show: layout.with(cfg)
    show: in-dialect.with(dialect)

    frontmatter(cfg, {
      if dedication != none { dedication-page(cfg, dedication) }
      outlines.sum(default: none)
    })

    body

    // In a thesis with appendices `appendices` has set the bibliography.
    context if part.get() != "appendix" { bibliography-part(bibliography) }

    if bio != none {
      [#heading(numbering: none)[Биографија] <biography>]
      bio
    }
  }

  end-forms(cfg, meta)
}
