// Dialect of the words the package brings: labels of tables and charts,
// text in drawings, static tables and algorithms. They are written once,
// in ijekavian. For an ekavian thesis `thesis(dialect: "ekavian")` applies
// one show rule that rewrites the words in which the two differ.
//
// A show rule, and not a second set of labels, because tables must stay
// plain `table`s for `figure` to recognise them, so they cannot look a
// setting up from the document, and because nine words in ten are the
// same in both dialects.
//
// The rule covers the whole text of the thesis. An ekavian text has none
// of these forms, so only the words of the package change; an ijekavian
// quotation with one of them would change too.
#let dialects = ("ijekavian", "ekavian")

// Ijekavian stems and their ekavian forms, in lower case. Every word of
// the package in which the dialects differ contains one of them; a new
// such word in a label, drawing, table or algorithm needs its stem here.
#let stems = (
  "вриједно": "вредно", // вриједност
  "ријеме": "реме", // вријеме
  "гдје": "где",
  "дијел": "дел", // додијели, дијелу
  "дијељ": "дељ", // додијељен
  "додјељ": "додељ", // додјељује
  "мијен": "мен", // замијени
  "мијењ": "мењ", // замијењен
  "захтјев": "захтев",
  "звијезд": "звезд", // звијезда
  "коријен": "корен",
  "мјест": "мест", // мјесто, премјести
  "мјешт": "мешт", // премјештен
  "овјер": "овер", // провјера, повјерење, неповјерљиви
  "росјеч": "росеч", // просјечан
  "ослијед": "ослед", // редослијед
  "сусјед": "сусед",
  "смјер": "смер", // усмјерени
  "спје": "спе", // успјешност, успјех
  "мјер": "мер", // мјера
  "зумијева": "зумева", // подразумијевани
  "ријетк": "ретк", // ријетко
  "ријеч": "реч",
  "посјет": "посет",
  "иљеж": "ележ", // забиљежи
  "иљеш": "елеш", // биљешка
  "цијел": "цел", // цијела
)
// Whole words, so that they are not found inside other words.
#let words = (
  "дио": "део",
  "удио": "удео",
  "смије": "сме",
  "прије": "пре",
)

#let pattern = regex("(?i)\\b(" + words.keys().join("|") + ")\\b|(" + stems.keys().join("|") + ")")

// The ekavian form of a match, with the capital of the original.
#let ekavian(match) = {
  let key = lower(match)
  let form = words.at(key, default: none)
  if form == none { form = stems.at(key) }
  if match.clusters().first() == key.clusters().first() { form } else {
    upper(form.clusters().first()) + form.clusters().slice(1).join()
  }
}

// Show rule of the dialect, applied by `thesis`.
#let in-dialect(dialect, body) = {
  if dialect != "ekavian" { return body }
  show pattern: it => ekavian(it.text)
  body
}
