// Warnings of the compiler from `todo` and `placeholder`.

// Text of content, as far as it can be read from it, for the message of
// a warning.
#let plain-text(body) = {
  if type(body) == str { return body }
  if type(body) != content { return "" }
  if body.has("text") { return body.text }
  if body.has("children") { return body.children.map(plain-text).sum(default: "") }
  if body.has("body") { return plain-text(body.body) }
  if body.func() in (parbreak, linebreak) or repr(body.func()) == "space" { return " " }
  ""
}

// A warning of the compiler: `kind: message`, cut to one line. Typst has
// no function for a warning, but warns of a font that is not installed,
// so the message is given as the name of a font to a text with nothing
// in it. Typst prints the name in small letters.
#let warn(kind, body) = {
  let message = plain-text(body).replace(regex("\\s+"), " ").trim()
  if message.clusters().len() > 70 { message = message.clusters().slice(0, 70).join() + "…" }
  text(font: kind + ": " + message)[]
}
