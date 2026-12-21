// Pages of the faculty, set with the components of the ftn77-thesis
// template and in its order:
//   in front of the text: cover, assignment;
//   after the appendices: key words documentation in Serbian and in
//                         English, statement on the conflict of interest.
// The fonts and sizes come from `form-style.typ`, which also names the
// version of the template.
#import "form-style.typ" as style
#import style.ftn77: assignment, conflict, cover, kwd
#import "config.typ": chart-kind, config

// Margins of the cover and of the forms. They have no note column; in
// print the inner margin is that of the text.
#let form-margin(print) = if print { (inside: 30mm, outside: 20mm, y: 25mm) } else { (x: 20mm, y: 25mm) }

// A new page, in print a right-hand one. A page left empty for that is
// marked for the page count of the key words documentation.
#let form-break(print) = {
  set page(header: metadata("empty-page"), footer: none)
  pagebreak(weak: true, to: if print { "odd" } else { none })
}

// An abstract as shown in the key words documentation: without its
// heading and its list of key words.
#let plain-abstract(abstract) = {
  set heading(outlined: false, bookmarked: false)
  show heading.where().or(terms): none
  abstract
}

// Physical description of the thesis for the key words documentation:
// chapters, pages, sources, tables, figures, charts and appendices. Counted
// as in the template, by the markers set in `layout.typ`, except for the
// sources: the template counts the citations that differ in any way, here
// each source is counted once.
#let physical-description = context {
  let marked(value) = query(metadata.where(value: value))
  let pages = (
    counter(page).final().first()
      + marked("page-count-reset").map(m => counter(page).at(m.location()).first() - 1).sum(default: 0)
      - marked("empty-page").len()
  )
  (
    marked("h:chapter").len(),
    pages,
    query(cite).map(c => c.key).dedup().len(),
    query(figure.where(kind: table)).len(),
    query(figure.where(kind: image)).len(),
    query(figure.where(kind: chart-kind)).len(),
    marked("h:appendix").len(),
  ).map(str).join("/")
}

// Pages of a group of forms. Their number is not printed, but it is the
// label of the page in a PDF viewer: i, ii, ... from the cover on, as in
// the front matter, and the numbers of the text continued at the end.
#let form-pages(cfg, numbering: "1", body) = {
  set page(paper: "a4", margin: form-margin(cfg.print), numbering: numbering, header: none, footer: none)
  set text(lang: "sr", region: "RS")
  // First on the page, so that the forms read the settings as well.
  config.update(cfg)
  body
}

// Cover and assignment. `meta` is the data of the thesis (meta.typ).
#let front-forms(cfg, meta) = form-pages(cfg, numbering: "i", {
  cover(title: meta.title, author: meta.author, date: meta.date, degree: meta.degree, style: style)
  form-break(cfg.print)
  // Wording of the faculty's form in the note above the table, where the
  // template has "предменти професор".
  show "предменти професор": [предметни наставник]
  // This item of the template's text is not hyphenated.
  show "начин решавања проблема и начин практичне провере резултата рада, ако је таква провера неопходна;": set text(
    hyphenate: false,
  )
  assignment(
    meta.assignment,
    // Words of the title are not divided.
    title: text(hyphenate: false, meta.title),
    program: meta.program,
    degree: meta.degree,
    field: meta.field,
    author: meta.author,
    mentor: meta.mentor,
    copy-for: meta.copy-for,
    date: meta.assignment-date,
    number: meta.assignment-number,
    style: style,
  )
  form-break(cfg.print)
})

// Key words documentation in Serbian and in English, and the statement on
// the conflict of interest.
#let end-forms(cfg, meta) = form-pages(cfg, {
  let en = meta.en
  let physical = if meta.physical == auto { physical-description } else { meta.physical }
  form-break(cfg.print)
  kwd(
    lang: "sr",
    ..meta,
    physical: physical,
    abstract: plain-abstract(meta.abstract),
    defense: (mentor: meta.mentor.name, ..meta.defense),
    style: style,
  )
  form-break(cfg.print)
  kwd(
    lang: "en",
    ..en,
    physical: physical,
    publication: (year: meta.publication.year, ..en.publication),
    abstract: plain-abstract(en.abstract),
    defense: (mentor: en.mentor.name, date: meta.defense.date, ..en.defense),
    style: style,
  )
  form-break(cfg.print)
  conflict(style: style)
})
