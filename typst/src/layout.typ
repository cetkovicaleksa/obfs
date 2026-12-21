// Layout of the text of the thesis: pages, fonts, numbering, headings,
// figures, tables, lists and the bibliography, then the dedication, the
// front matter and the appendices. `thesis` (thesis.typ) puts them together
// with the forms of the faculty.
//
// `cfg` is the settings of the document, `(print: .., fonts: ..)`, as
// stored in `config`.
#import "@preview/marginalia:0.3.1" as marginalia
#import "@preview/zero:0.6.1": set-num
#import "config.typ": appendix-letter, chart-kind, config, in-lists, part

// Space added around a large operator with limits in a displayed
// equation, for a math font that sets the limits too close to it. `none`
// leaves the operator as it is.
#let operator-inset = (top: 0.2em, bottom: 0.4em, x: 0.2em)
#let large-operators = ("∑", "∏", "⋃", "⋂")

// Line spacing, also the distance between paragraphs: these are told
// apart by the indent of the first line alone.
#let leading = 0.72em
// Space above and below a list.
#let list-gap = 1.25em
// Weight of headings, of the chapter lines in the contents and of the
// labels of captions.
#let strong-weight = "semibold"
// Dots that lead to the page number in the lists of the front matter.
#let leader-dot = text(fill: luma(120))[.]
#let leader-gap = 0.5em
#let leaders = repeat(gap: leader-gap, leader-dot)
// Running header: smaller than the text and grey, in the cut of the text
// font drawn for small sizes, so that it stays behind the text.
#let header-size = 8.5pt
#let header-fill = luma(100)

// Small capitals, slightly spaced out, for chapter titles and the running
// header. A font without small capitals shows ordinary letters.
#let spaced-caps(body) = {
  set text(tracking: 0.05em)
  smallcaps(body)
}

// Chapter titles, in the cut of the title font drawn for their size.
#let chapter-title(fonts, body) = {
  set text(size: 18pt, font: fonts.title, weight: strong-weight)
  spaced-caps(body)
}

// Start of a chapter: a new page, in the print layout an odd one. The two
// markers let the footer recognise a page that was left empty for that.
#let chapter-break(print) = {
  [#metadata(none) <chapter-end>]
  pagebreak(weak: true, to: if print { "odd" } else { none })
  [#metadata(none) <chapter-start>]
}

// Number of an equation: in the text font, as in a reference to it.
#let equation-number(body) = context text(
  font: config.get().fonts.body,
  number-type: "lining",
  number-width: "tabular",
  body,
)

// Space around a large operator with limits in a displayed equation, see
// `operator-inset`. The operator is set again at display size inside a
// box; without leading, because an equation in a line of text is
// otherwise cut down to the height of the line.
#let operator-spacing(body) = {
  if operator-inset == none { return body }
  show math.equation.where(block: true): eq => {
    show math.attach: it => {
      let base = it.base
      let done = it.has("label") and it.label == <operator-spacing>
      if done or not (base.has("text") and base.text in large-operators) { return it }
      let limits = (:)
      for name in ("t", "b", "tl", "bl", "tr", "br") {
        if it.has(name) and it.at(name) != none { limits.insert(name, it.at(name)) }
      }
      let spaced = math.class("large", math.limits(box(inset: operator-inset, {
        set par(leading: 0pt)
        math.equation(math.display(base))
      })))
      [#math.attach(spaced, ..limits)<operator-spacing>]
    }
    eq
  }
  body
}

// A figure that floats to the top or the bottom of a page is located
// where it is written in the source, which may be lower on the page or on
// the page before. A link to it would lead there, so a marker is put at
// the top of every floated figure and links lead to the marker.
#let figure-top = metadata("figure-top")
#let mark-floats(body) = {
  show figure: it => {
    if it.placement == none { return it }
    show place.where(float: true): p => {
      if p.body.has("children") and p.body.children.first() == figure-top { return p }
      place(p.alignment, float: true, scope: p.scope, clearance: p.clearance, dx: p.dx, dy: p.dy, figure-top + p.body)
    }
    it
  }
  body
}

// Where a link to an element leads: the top of a floated figure, the
// element itself otherwise. Requires context.
#let link-target(el) = {
  let loc = el.location()
  if el.func() != figure or el.placement == none { return loc }
  let tops = query(selector(metadata.where(value: "figure-top")).after(loc))
  if tops.len() == 0 { loc } else { tops.first().location() }
}

// Number of a figure, as its numbering gives it: the number of the
// chapter or the letter of the appendix, then the number within it.
// Requires context.
#let figure-number(el) = {
  let loc = el.location()
  let unit = counter(heading).at(loc).first()
  let n = counter(figure.where(kind: el.kind)).at(loc).first()
  (if part.at(loc) == "appendix" { appendix-letter(unit) } else { str(unit) }) + "." + str(n)
}
#let empty-page-marker = metadata("empty-page")

#let layout(cfg, body) = {
  let print = cfg.print
  let fonts = cfg.fonts
  // The text block is 130 mm wide in both layouts, so lines break the same.
  //   screen: every page alike, note column on the right, number centred.
  //   print:  30 mm binding margin on the inner side, note column and page
  //           number on the outer side, chapters open on odd pages.
  set page(paper: "a4", numbering: "1")
  // A page left empty so that the next chapter opens on an odd page has
  // neither header nor number: it is the page between the end of one
  // chapter and the heading of the next when these are two pages apart.
  let blank-page(page) = {
    let ends = query(<chapter-end>).map(m => m.location().page())
    let starts = query(<chapter-start>).map(m => m.location().page())
    ends.zip(starts).any(((e, s)) => s - e == 2 and e + 1 == page)
  }
  // Number and title of a heading, as shown in the running header.
  let heading-line(it) = {
    if it.numbering != none {
      numbering(it.numbering, ..counter(heading).at(it.location()))
      h(0.6em)
    }
    it.body
  }
  set page(
    // Running header: the chapter and the section the page belongs to.
    // Only chapters and appendices have one, so not the lists in front or
    // the bibliography, and not the page that opens a chapter.
    //   screen: chapter on the left, section on the right.
    //   print:  chapter on left pages, section on right pages, both on
    //           the outer side.
    header: context {
      let page = here().page()
      let chapters = query(heading.where(level: 1))
      if blank-page(page) { return empty-page-marker }
      if chapters.any(h => h.location().page() == page) { return }
      let before = chapters.filter(h => h.location().page() < page)
      if before.len() == 0 { return }
      let chapter = before.last()
      if chapter.numbering == none { return }
      // The section that is open at the top of the page: the last one
      // that began on an earlier page of the chapter, or the one whose
      // heading is the first thing on this page.
      let sections = query(heading.where(level: 2)).filter(h => {
        let at = h.location().page()
        let at-top = at == page and h.location().position().y < 30mm
        chapter.location().page() <= at and (at < page or at-top)
      })
      let chapter-line = heading-line(chapter)
      let section-line = if sections.len() > 0 { heading-line(sections.last()) } else { chapter-line }
      set text(size: header-size, font: fonts.small, fill: header-fill, number-type: "lining")
      spaced-caps(if print {
        if calc.odd(counter(std.page).get().first()) { align(right, section-line) } else { align(left, chapter-line) }
      } else {
        // The chapter is left out when the two do not fit in one line.
        std.layout(size => {
          let fits = measure(chapter-line).width + measure(section-line).width + 2em.to-absolute() <= size.width
          if sections.len() == 0 {
            chapter-line
          } else if fits {
            chapter-line + h(1fr) + section-line
          } else {
            align(right, section-line)
          }
        })
      })
    },
    header-ascent: 35%,
    // Page number, always at the bottom: centred on a screen, on the
    // outer side in print.
    footer: context {
      let page = here().page()
      // A page marked as bare, such as the dedication, has no number.
      if blank-page(page) or query(<bare-page>).any(m => m.location().page() == page) { return }
      let n = counter(std.page).get().first()
      set text(number-type: "lining", number-width: "tabular")
      align(
        if not print { center } else if calc.odd(n) { right } else { left },
        counter(std.page).display(std.page.numbering),
      )
    },
  )
  show: marginalia.setup.with(
    ..if print {
      (
        inner: (far: 30mm, width: 0mm, sep: 0mm),
        outer: (far: 10mm, width: 34mm, sep: 6mm),
        book: true,
      )
    } else {
      (
        inner: (far: 20mm, width: 0mm, sep: 0mm),
        outer: (far: 12mm, width: 42mm, sep: 6mm),
        book: false,
      )
    },
    top: 25mm,
    bottom: 25mm,
  )
  // Citation styles of the ftn77-thesis template (copies in `assets/csl/`): IEEE
  // with Serbian terms for the bibliography, and its short form for
  // citations, so `#cite(<key>, form: "prose")` gives the family name and
  // "и др." by the rules of the style.
  // The heading of the bibliography is set by `bibliography-part`.
  set bibliography(style: "../assets/csl/ieee.xml", title: none)
  set cite(style: "../assets/csl/ieee-cite.xml")
  // Numbers of sources in figures of equal width, in the text and in the
  // bibliography, so that [1] and [8] are equally wide.
  show cite: set text(number-type: "lining", number-width: "tabular")
  // Bibliography as in the template: smaller, not justified, less space
  // between entries, links without the scheme.
  show bibliography: set text(size: 0.9em)
  show bibliography: set par(justify: false, spacing: 1em)
  show bibliography: it => {
    show link: l => {
      show regex("^\\w+://"): none
      l
    }
    show regex("\\[\\d+\\]"): set text(number-type: "lining", number-width: "tabular")
    it
  }
  // Decimal comma, in tables and in the ticks of charts alike.
  set-num(decimal-separator: ",")

  // Lining figures of their own width in the text; tables and numbers in
  // lists use figures of equal width.
  set text(
    size: 11pt,
    font: fonts.body,
    lang: "sr",
    region: "RS",
    number-type: "lining",
    number-width: "proportional",
  )
  // Minion 3: stylistic set 3 gives the trapezoid forms of the Cyrillic д
  // and л, and small capitals of Cyrillic letters come only when the text
  // is shaped with the Latin script.
  set text(stylistic-set: 3) if fonts.minion
  show smallcaps: set text(script: if fonts.minion { "latn" } else { auto })
  // Bold in the text is the weight of the headings.
  set strong(delta: 200)
  // Regular weight is named so that the regular weight of the math font
  // is taken; the default math weight (450) lies between Regular and
  // Medium.
  show math.equation: set text(font: fonts.math, weight: "regular")
  show: operator-spacing
  show raw: set text(size: 9.5pt, font: fonts.raw)
  // Code in a block: set off from the text like a figure, indented as a
  // paragraph and slightly smaller, so that a line holds about 70 letters.
  show raw.where(block: true): set text(size: 8.5pt)
  show raw.where(block: true): set par(justify: false, leading: 0.55em)
  // In points: an em here is that of the code, not of the text around it.
  // Kept on one page; a listing longer than a page needs
  // `#show raw.where(block: true): set block(breakable: true)`.
  show raw.where(block: true): set block(above: 13pt, below: 13pt, inset: (left: 16pt), breakable: false)

  set par(
    justify: true,
    leading: leading,
    spacing: leading,
    first-line-indent: (amount: 1.5em, all: true),
  )
  show figure.caption: set par(first-line-indent: 0pt)

  // Lists: set in by the indent of a paragraph, with the text of an item
  // further in, and with space above and below, so that the paragraph
  // that follows is told apart from the last item.
  set enum(indent: 1.5em, body-indent: 0.6em)
  set list(indent: 1.5em, body-indent: 0.6em)
  show enum: set block(above: list-gap, below: list-gap)
  show list: set block(above: list-gap, below: list-gap)

  // A reference to a floated figure leads to the figure, not to the place
  // in the text where it is written; see `mark-floats`. The reference is
  // put together here as Typst does it: supplement and number.
  show: mark-floats
  show ref: it => {
    let el = it.element
    if el == none or el.func() != figure or el.placement == none { return it }
    let supplement = if it.supplement == auto { el.supplement } else { it.supplement }
    link(link-target(el), {
      if supplement not in (none, []) {
        supplement
        sym.space.nobreak
      }
      figure-number(el)
    })
  }

  // Numbering: chapters and sections 1.1, figures, tables and equations
  // per chapter.
  set heading(numbering: "1.1", supplement: [потпоглавље])
  show heading.where(level: 1): set heading(supplement: [поглавље])
  show heading.where(level: 1): it => {
    chapter-break(print)
    counter(figure.where(kind: image)).update(0)
    counter(figure.where(kind: table)).update(0)
    counter(figure.where(kind: raw)).update(0)
    counter(figure.where(kind: "algorithm")).update(0)
    counter(figure.where(kind: chart-kind)).update(0)
    counter(math.equation).update(0)
    block(below: 1.6em, chapter-title(fonts, it))
    if it.numbering != none { context metadata("h:" + part.get()) }
  }
  // Sections: more space above than below, so the heading belongs to the
  // text that follows.
  show heading: set text(weight: strong-weight, number-type: "lining")
  show heading.where(level: 2): set block(above: 2em, below: 1em)
  show heading.where(level: 3): set block(above: 1.6em, below: 0.8em)
  set figure(numbering: n => numbering("1.1", counter(heading).get().first(), n))
  // No supplement: references give their own (`@eq:x[израза]`) and the
  // list of equations shows the number alone.
  set math.equation(
    numbering: n => equation-number(numbering("(1.1)", counter(heading).get().first(), n)),
    supplement: none,
  )
  // Listings: a figure with a block of code in it. Caption above, the
  // code over the whole width between two rules, as an algorithm, and
  // continued on the next page when it does not fit.
  show figure.where(kind: raw): set figure(supplement: [Листинг])
  show figure.where(kind: raw): set figure.caption(position: top)
  show figure.where(kind: raw): set block(breakable: true)
  show figure.where(kind: raw): it => {
    show raw.where(block: true): set align(left)
    show raw.where(block: true): set block(
      width: 100%,
      stroke: (top: 0.8pt, bottom: 0.8pt),
      inset: (x: 0pt, y: 7.5pt),
      breakable: true,
    )
    it
  }

  // Tables: caption above, rules above and below the header and at the
  // end.
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.where(kind: "algorithm"): set figure.caption(position: top)
  set table(
    stroke: (_, y) => (
      top: if y == 0 { 0.8pt } else if y == 1 { 0.4pt },
    ),
    inset: (x: 0.5em, y: 0.4em),
  )
  show table: set text(size: 0.9em, hyphenate: false, number-width: "tabular")
  show table: set par(justify: false)
  show table: it => box(stroke: (bottom: 0.8pt), it)

  show figure: set block(above: 1.4em, below: 1.4em)
  show figure.caption: set text(size: 0.9em)
  show figure.caption: set par(justify: false)
  // "Слика 2.1" and the like in the weight of the headings.
  show figure.caption: it => {
    strong({
      it.supplement
      [~]
      context it.counter.display(it.numbering)
    })
    it.separator
    it.body
  }

  body
}

// Dedication: alone on its page and centred on it, without a page number.
// Its heading is not shown, but it gives the page a bookmark and a line
// in the contents. Used inside `frontmatter`.
#let dedication(cfg, body) = {
  [#metadata(none) <bare-page>]
  place(hide[#heading(level: 1)[Посвета] <dedication>])
  v(1fr)
  context {
    // The centre of the page, not of the text block, which has the note
    // column beside it: moved by half the difference of the two margins.
    let margin(side) = side.far + side.width + side.sep
    let shift = (margin(marginalia.get-right()) - margin(marginalia.get-left())) / 2
    align(center, move(dx: shift, block(width: 70%, {
      set par(justify: false, first-line-indent: 0pt)
      // Swash capitals of Arno Pro italic; the feature does nothing in a
      // font that lacks it.
      set text(size: 1.3em, font: cfg.fonts.dedication, style: "italic", features: ("swsh",))
      body
    })))
  }
  v(1fr)
  chapter-break(cfg.print)
}

// Front matter: dedication, contents, lists and symbols, on pages
// numbered i, ii, ... Its headings are not numbered and do not start a
// new page on their own; `#pagebreak(weak: true)` is put where a new page
// is wanted. They are listed in the contents, the lists included. The
// text that follows starts on page 1.
#let frontmatter(cfg, body) = {
  {
    set page(numbering: "i")
    set heading(numbering: none, bookmarked: true)
    show outline: set heading(outlined: true)
    // See `only-in-text` in `prelude.typ`.
    in-lists.update(true)
    show heading.where(level: 1): it => block(
      above: 2.4em,
      below: 1.2em,
      sticky: true,
      chapter-title(cfg.fonts, it.body),
    )
    // Entries of all lists: light dots lead to a page number that is set
    // flush right in a column of its own. An equation is listed with the
    // title given with `eqtitle`, and only if it has one.
    set outline.entry(fill: leaders)
    show outline: set text(number-width: "tabular")
    show outline: set par(justify: false)
    show outline.entry: it => {
      let loc = it.element.location()
      // A form of the faculty and a part of the front matter are listed
      // as ordinary lines; those that follow one another stay together.
      let plain(h) = h.supplement == [Формулар] or h.location().page-numbering() == "i"
      let unit = it.element.func() == heading and it.level == 1
      let chapter = unit and not plain(it.element)
      let after-plain = unit and not chapter and {
        let earlier = query(heading.where(outlined: true).before(loc, inclusive: false))
        earlier.len() > 0 and plain(earlier.last())
      }
      set text(weight: "regular") if unit and not chapter
      set block(above: leading) if after-plain
      // A chapter is not divided from its sections by a page break.
      let with-next = it.element.func() == heading and {
        let later = query(heading.where(outlined: true).after(loc, inclusive: false)).filter(h => h.level <= 2)
        later.len() > 0 and later.first().level == 2
      }
      set block(sticky: true) if with-next
      let body = if it.element.func() == math.equation {
        let titles = query(selector(<eq-title>).before(loc))
        if titles.len() == 0 { return none }
        let title = titles.last()
        let next = query(math.equation.where(block: true).after(title.location())).first()
        if next.location() != loc { return none }
        title.value
      } else {
        it.body()
      }
      // The page number ends the last line, flush right. What leads to it
      // is joined to it (word joiners), so the number is never left alone
      // at the start of a line: a title that fills its last line sends
      // the dots to a new line together with the number. Two dots are
      // set in any case, the rest fill what is left of the line.
      let joined = sym.wj
      link(link-target(it.element), it.indented(it.prefix(), {
        body
        // Chapters and appendices have no dots.
        if chapter {
          box(width: 1fr)
        } else {
          box(inset: (left: leader-gap), leader-dot + h(leader-gap) + leader-dot)
          joined
          box(width: 1fr, inset: (left: leader-gap), it.fill)
        }
        joined
        box(width: 1.8em, align(right, it.page()))
      }))
    }
    // Contents: chapters and appendices stand out, with space above.
    show outline.where(target: selector(heading)): it => {
      show outline.entry.where(level: 1): set block(above: 1.4em)
      show outline.entry.where(level: 1): set text(weight: strong-weight)
      it
    }
    body
    in-lists.update(false)
    // Inside the block, so that a page left empty in front of the text
    // belongs to the front matter and stays without a number.
    chapter-break(cfg.print)
  }
  metadata("page-count-reset")
  counter(page).update(1)
}

// The bibliography given to `thesis`, under its heading. It is set once:
// in front of the appendices, or at the end of a text without them.
#let bibliography-part(bibliography) = {
  if bibliography == none { return }
  [#heading(numbering: none)[Литература] <bibliography>]
  bibliography
}

/// Appendices: what follows is numbered with letters of the Serbian
/// alphabet (А, А.1, figure А.1), as in the ftn77-thesis template. The
/// bibliography given to `thesis` is set in front of them.
///
/// ```typ
/// #include "chapters/08-zakljucak.typ"
///
/// #show: appendices
/// #include "appendices/a-postupci.typ"
/// ```
#let appendices(body) = {
  let letter = appendix-letter
  context bibliography-part(config.get().bibliography)
  counter(heading).update(0)
  part.update("appendix")
  set heading(
    numbering: (first, ..rest) => (letter(first), ..rest.pos().map(str)).join("."),
    supplement: [додатку],
  )
  show heading.where(level: 1): set heading(supplement: [додатку])
  set figure(numbering: n => letter(counter(heading).get().first()) + "." + str(n))
  set math.equation(
    numbering: n => equation-number("(" + letter(counter(heading).get().first()) + "." + str(n) + ")"),
  )
  body
}
