// References from one component of the package to another. They are
// printed only if the document has an element with that label, so a
// document can use any subset of the components.

// " (supplement number)" for a label that exists, nothing otherwise.
#let see(label, supplement: [алгоритам]) = context {
  if query(label).len() > 0 [ (#ref(label, supplement: supplement))]
}

// `body` if a label exists.
#let if-used(label, body) = context if query(label).len() > 0 { body }
