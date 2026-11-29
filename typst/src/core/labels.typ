// Default names, column titles and colours, in Serbian (ijekavian,
// Cyrillic). Every table and chart takes `labels: (..)`, merged over these
// one level deep, so
//   labels: (values: (naive: "Наивни ORAM"))
// renames one mode and keeps the rest.

#let defaults = (
  // Values of key columns: datasets (and the subgraphs taken from them) and modes.
  values: (
    bitcoin_alpha: "Bitcoin Alpha",
    facebook: "Facebook",
    chain: "Ланац",
    star: "Звијезда",
    cycle: "Циклус",
    plaintext: "Plaintext",
    naive: "Naive ORAM",
    mitigated: "Mitigated ORAM",
  ),
  // Values of flag columns.
  flags: (
    "true": "да",
    "false": "не",
  ),
  // Table headers.
  columns: (
    dataset: "Скуп података",
    subgraph: "Подграф из",
    mode: "Режим",
    num_vertices: $abs(V)$,
    num_edges: $abs(E)$,
    avg_degree: "Просјечан степен",
    max_degree: [Највећи степен $B$],
    query_count: "Број упита",
    top1: "Top-1",
    random_baseline: $1 slash abs(V)$,
    average_tie_size: "Просјечна tie група",
    unique_share: "Удио јединствених",
    logical_accesses: "Логички приступи",
    dummy_accesses: "Dummy приступи",
    dummy_ratio: "Удио dummy приступа",
    bytes_per_access: "Бајтова по приступу",
    query_bandwidth: "Bandwidth по упиту",
    query_id: "Упит",
    burst_lengths: "Burst",
    source: "Извор",
    repetition: "Понављање",
    elapsed_ms: "Вријеме",
    correctness: "Исправно",
    error: "Грешка",
    correct_share: "Исти dist и order",
    median_elapsed_ms: "Медијана времена",
    avg_stash: "Просјечан stash",
    max_stash: "Највећи stash",
    errors: "Грешке",
    num_blocks: [Блокови $N$],
    num_leaves: "Листови",
    depth: [Дубина $L$],
    bucket_record_bytes: "Бајтова по bucket-у",
    tie_size: "Величина tie групе",
    group_count: "Број група",
    candidate_count: "Број кандидата",
    fingerprint: "Fingerprint",
    sources: "Извори",
    stash_sizes: "Stash",
    center: "Центар",
    burst_share: "Исправни burst-ови",
    degree: "Степен",
    top1_credit: "Top-1 кредит",
    leaves: "Листови путања",
  ),
  // Chart axes and legend entries; a missing entry falls back to `columns`.
  axes: (
    top1: "top-1 успјешност напада",
    random_baseline: [насумично погађање $1 slash abs(V)$],
    logical_accesses: "логички приступи по упиту",
    query_bandwidth: "bandwidth по упиту",
    burst_lengths: "дужина burst-а",
    step: "редни број обрађеног чвора",
    elapsed_ms: "вријеме упита",
    stash_sizes: "величина stash-а",
    access: "редни број ORAM приступа",
    tie_size: "величина tie групе",
    candidate_count: "број кандидата у групама те величине",
    degree: "степен извора",
    top1_credit: "top-1 кредит упита",
    leaves: "лист прочитане и уписане путање",
  ),
  // Rows of the run and config tables (run.json).
  run: (
    field: "Ставка",
    value: "Вриједност",
    parameter: "Параметар",
    experiment: "Експеримент",
    command: "Команда",
    started: "Покренуто",
    duration: "Трајање",
    obfs: "obfs",
    python: "Python",
    cryptography: "cryptography",
    platform: "Платформа",
    processor: "Процесор",
  ),
  // Colours of datasets and modes in charts.
  colors: (
    bitcoin_alpha: rgb("#ff7f0e"),
    facebook: rgb("#1f77b4"),
    chain: rgb("#9467bd"),
    star: rgb("#8c564b"),
    cycle: rgb("#e377c2"),
    plaintext: rgb("#7f7f7f"),
    naive: rgb("#d62728"),
    mitigated: rgb("#2ca02c"),
  ),
)

#let merge(overrides) = {
  let out = defaults
  for (group, entries) in overrides {
    assert(group in defaults, message: "obfs: no label group " + repr(group) + "; use one of " + repr(defaults.keys()))
    out.insert(group, out.at(group) + entries)
  }
  out
}

#let axis-label(labels, column) = labels.axes.at(column, default: labels.columns.at(column, default: column))
