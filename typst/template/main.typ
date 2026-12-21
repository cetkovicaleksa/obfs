// Entry point of the thesis. Everything is compiled from here:
//
//   typst watch main.typ                              preview while writing
//   typst compile main.typ                            screen layout
//   typst compile --input print=true main.typ         two-sided printout
//   typst compile --input copy-for=student main.typ   ticks the box of the
//                                                     copy on the assignment
//                                                     (student or mentor)
//
// The first chapter of the starter text explains the rest.
#import "prelude.typ": *

// Layout, cover and forms of the faculty. The data of the forms is in
// `thesis.yml`; a field left out has a default in the package.
#show: thesis.with(
  ..yaml("thesis.yml"),
  // Abstract, in Serbian and in English, for the key words documentation.
  // abstract: [..],
  // en: (..yaml("thesis.yml").en, abstract: [..]),

  // Dialect of the words that the package brings (labels of tables and
  // charts, text of drawings and algorithms): "ekavian" or "ijekavian".
  dialect: "ekavian",
  // Alone on its page; remove the line to leave the page out.
  dedication: include "frontmatter/posveta.typ",
  // Contents and the lists of figures, tables, charts, algorithms and
  // equations (a list with nothing to show is left out), then the lists
  // of this thesis.
  outlines: (..outlines, include "frontmatter/oznake.typ"),
  // Set after the last chapter, in front of the appendices.
  bibliography: bibliography("thesis.bib"),
  // Set after the appendices; remove the line to leave it out.
  bio: include "backmatter/biografija.typ",
  // Other font families, by role: body, title, small, dedication, math,
  // raw, form, symbols. The default is Minion 3 with Minion Math, then
  // Times New Roman or Liberation Serif with New Computer Modern Math.
  // fonts: (body: "Libertinus Serif", math: "Libertinus Math"),
)

// Chapters, one file each.
#include "chapters/01-uvod.typ"
#include "chapters/02-pisanje.typ"

// Appendices, lettered А, Б, ... Remove both lines if there are none.
#show: appendices
#include "appendices/a-dodatak.typ"
