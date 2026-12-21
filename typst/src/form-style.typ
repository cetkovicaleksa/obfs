// Style of the cover and the forms: that of the ftn77-thesis template,
// with the fonts of the document (`fonts.form`) and one change for the
// print layout. There the forms are narrower and the name of the faculty
// in the heading of the assignment does not fit in one line, so the text
// of the form headings is set slightly smaller.
//
// The components of the template take their style as a module, so this
// file is passed to them whole and reads the settings from `config`.
//
// The template is imported here alone. The published version is used; a
// copy installed from its repository is used by changing `@preview` to
// `@local`.
#import "@preview/ftn77-thesis:0.2.0" as ftn77
#import ftn77.style: *
#import "config.typ": config

// The form font has no ballot boxes, so the two that the assignment uses
// come from a symbol font (`fonts.symbols`), the first one installed.
// `covers` keeps that font from setting anything else.
#let ballots = regex("[\u{2610}\u{2612}]")
#let form-fonts(fonts) = (
  ..fonts.form,
  ..fonts.symbols.map(name => (name: name, covers: ballots)),
)

#let cover(..args) = context {
  let font = form-fonts(config.get().fonts)
  ftn77.style.cover(body-font: font, sans-font: font, ..args)
}

#let form(..args) = context ftn77.style.form(body-font: form-fonts(config.get().fonts), ..args)

#let form-heading(body) = context {
  let cfg = config.get()
  ftn77.style.form-heading(body-font: form-fonts(cfg.fonts), {
    set text(size: if cfg.print { 92% } else { 100% } * 1em)
    body
  })
}
