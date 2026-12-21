// Data of the thesis for the cover and the forms of the faculty. The
// fields have the names of the arguments of `thesis` in the ftn77-thesis
// template, so one `thesis.yml` serves both.
#import "config.typ": copy-input

// Fields a document may leave out. `auto` is worked out in `resolve`.
#let defaults = (
  title: "Наслов рада",
  keywords: (),
  // Description in the properties of the PDF; auto puts it together from
  // the degree, the programme and the year.
  description: auto,
  abstract: none,
  degree: "Основне академске студије",
  program: "Софтверско инжењерство и информационе технологије",
  field: "Електротехничко и рачунарско инжењерство",
  discipline: "Примењене рачунарске науке и информатика",
  author: (name: "Име Презиме", id: "sv00/2000"),
  mentor: (name: "др Име Презиме, доцент"),
  assignment: none,
  assignment-number: none,
  assignment-date: none, // Content or `datetime(year: .., month: .., day: ..)`.
  // The box ticked on the assignment: none, "student" or "mentor"; auto
  // takes it from `--input copy-for=..`.
  copy-for: auto,
  // Year on the cover; auto is the year of publication.
  date: auto,
  accession-number: none,
  identification-number: none,
  document-type: "Монографска документација",
  type-of-record: "Текстуални штампани материјал",
  contents-code: "Дипломски - бечелор рад",
  text-lang: "српски/ћирилица",
  abstract-lang: "српски/енглески",
  publication: (
    publisher: "Ауторски репринт",
    country: "Република Србија",
    locality: "Војводина",
    place: "Нови Сад, трг Доситеја Обрадовића 6",
    year: datetime.today().year(),
  ),
  // Counted from the document; content replaces the counts.
  physical: auto,
  subject-keywords: none,
  uc: none,
  holding-data: "У библиотеци Факултета техничких наука, Нови Сад",
  note: none,
  accepted-date: none,
  defense: (date: none, president: none, member1: none, member2: none),
  en: (
    title: "Thesis title",
    keywords: (),
    abstract: none,
    degree: "Bachelor of Science",
    program: "Software Engineering and Information Technology",
    field: "Electrical and Computer Engineering",
    discipline: "Applied Computer Science and Informatics",
    author: (name: "Name Surname"),
    mentor: (name: "Name Surname, PhD, assist. professor"),
    accession-number: none,
    identification-number: none,
    document-type: "Monographic documentation",
    type-of-record: "Textual printed material",
    contents-code: "Bachelor thesis",
    text-lang: "Serbian/Cyrillic",
    abstract-lang: "Serbian/English",
    publication: (
      publisher: "Author's reprint",
      country: "Republic of Serbia",
      locality: "Vojvodina",
      place: "Novi Sad, Dositeja Obradovića 6",
    ),
    subject-keywords: none,
    uc: none,
    holding-data: "The Library of Faculty of Technical Sciences, Novi Sad",
    note: none,
    accepted-date: none,
    defense: (president: none, member1: none, member2: none),
  ),
)

// `over` merged over `base`; dictionaries are merged field by field.
#let deep-merge(base, over) = {
  let out = base
  for (key, value) in over {
    let both = type(value) == dictionary and type(base.at(key, default: none)) == dictionary
    out.insert(key, if both { deep-merge(base.at(key), value) } else { value })
  }
  out
}

// The fields given to `thesis` over the defaults.
#let resolve(given) = {
  let named(person) = if type(person) == dictionary { person } else { (name: person) }
  let given = given
  for who in ("author", "mentor") {
    if who in given { given.insert(who, named(given.at(who))) }
  }
  // A field that a YAML file names without a value keeps its default.
  if given.at("en", default: none) == none { given.insert("en", (:)) }
  let meta = deep-merge(defaults, given)
  if meta.keywords == none { meta.keywords = () }
  if meta.en.keywords == none { meta.en.keywords = () }
  if meta.date == auto { meta.date = meta.publication.year }
  if meta.copy-for == auto { meta.copy-for = copy-input }
  assert(meta.copy-for in (none, "student", "mentor"), message: "obfs: copy-for must be student or mentor")
  if meta.description == auto {
    let known = type(meta.degree) == str and type(meta.program) == str
    meta.description = if not known { none } else {
      (
        "Завршни рад. ",
        meta.degree,
        ", ",
        meta.program,
        ". Факултет техничких наука, Универзитет у Новом Саду, ",
        str(meta.publication.year),
        ".",
      ).join()
    }
  }
  meta
}
