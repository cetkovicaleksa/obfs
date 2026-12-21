// Settings of a document and their defaults. `thesis` stores the settings
// in `config`, where the components that need them read them: the drawings
// their small font, the forms their font and the print layout.

// Print layout, for a two-sided printout:
//   typst compile --input print=true main.typ
#let print-input = sys.inputs.at("print", default: "false") in ("true", "1", "yes")

// The box ticked on the assignment form, none unless a copy is named:
//   typst compile --input copy-for=student main.typ     (or mentor)
#let copy-input = {
  let copy = sys.inputs.at("copy-for", default: none)
  assert(copy in (none, "student", "mentor"), message: "obfs: copy-for must be student or mentor, not " + repr(copy))
  copy
}

// Font families. Of each list the first family that is installed is used;
// the names must be those printed by `typst fonts`.
//
// Minion 3 comes as one family per optical size, and Typst does not choose
// among them by text size, so each size has its own entry. `auto` follows
// the text font: its cut for that size when the text is set in the default
// font, the text font itself otherwise.
#let default-fonts = (
  // Text: 9 to 14 pt.
  body: ("Minion 3", "Times New Roman", "Liberation Serif"),
  // Chapter titles: 14 to 24 pt.
  title: auto,
  // Text of 9 pt and less: running header, labels of a figure in the margin.
  small: auto,
  // Dedication: Arno Pro italic with its swash capitals, then the title font.
  dedication: auto,
  // Only the family is named and Typst picks the font. If the PDF embeds a
  // cut of Minion Math other than the text one, put the files of the text
  // cut alone in a folder and pass it with `--font-path`.
  math: ("Minion Math", "New Computer Modern Math"),
  raw: ("Source Code Pro", "Courier New", "Liberation Mono"),
  // Cover and forms of the faculty: one family that has the Serbian forms
  // of the Cyrillic letters.
  form: ("Liberation Sans",),
  // Ballot boxes of the assignment form, which the form font lacks. The
  // family is named with and without the space, as different systems
  // install it; name the installed one alone to silence the warning for
  // the other. DejaVu Sans Mono is built into Typst, so the boxes are
  // always there.
  symbols: ("Noto Sans Symbols 2", "Noto Sans Symbols2", "DejaVu Sans", "DejaVu Sans Mono"),
)

// `fonts` of `thesis` merged over the defaults, every entry a list.
#let resolve-fonts(overrides) = {
  for name in overrides.keys() {
    assert(name in default-fonts, message: "obfs: no font " + repr(name) + "; use one of " + repr(default-fonts.keys()))
  }
  let list(value) = if type(value) == array { value } else { (value,) }
  let fonts = default-fonts + overrides
  let body = list(fonts.body)
  // Minion 3 is the text font: its optical sizes, its stylistic set and
  // its small capitals are used (see `layout`).
  let minion = body == default-fonts.body
  let pick(name, optical) = if fonts.at(name) != auto { list(fonts.at(name)) } else if minion { (optical, ..body) } else { body }
  let title = pick("title", "Minion 3 Subhead")
  (
    body: body,
    title: title,
    small: pick("small", "Minion 3 Caption"),
    dedication: if fonts.dedication == auto { ("Arno Pro", ..title) } else { list(fonts.dedication) },
    math: list(fonts.math),
    raw: list(fonts.raw),
    form: list(fonts.form),
    symbols: list(fonts.symbols),
    minion: minion,
  )
}

// Settings of the document. The defaults hold for a document that does
// not use `thesis`, so the components work there as well.
#let config = state("obfs-config", (print: print-input, fonts: resolve-fonts((:)), bibliography: none))

// Kind of a figure that holds a chart, as in the ftn77-thesis template,
// whose key words documentation counts the charts by it.
#let chart-kind = "график"

// Whether headings are those of chapters or of appendices; `appendices`
// changes it.
#let part = state("obfs-part", "chapter")

// True inside the lists of the front matter; see `only-in-text` in
// `prelude.typ`.
#let in-lists = state("obfs-in-lists", false)

// Letters of the Serbian alphabet that number the appendices.
#let appendix-letter(n) = "АБВГДЂЕЖЗИЈКЛЉМНЊОПРСТЋУФХЦЧЏШ".clusters().at(n - 1)
