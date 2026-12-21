// Tables of the thesis, each named as its label in the thesis. All return
// a plain `table`, so the caption and the label belong to the `figure` in
// the document and `#set table(..)` applies as usual:
//   #figure(tbl.privacy(path("/results/level-a/privacy_results.csv")), caption: [..]) <tbl:privacy>
//   #figure(tbl.modes(), caption: [Три режима]) <tbl:modes>
//
// Results tables take the results file they show as a `path`, made in the
// document. Their options: columns, units, digits, fraction, labels,
// align, plus any `table` argument (see core/table.typ). Units and digits
// given to a table are merged over its defaults.
//
// Imports are inside the functions, so this module exports only the tables.

// Tables of the text.

/// The kinds of records a graph is encoded into: header, slot, dummy and
/// the empty record.
///
/// ```typ
/// #figure(tbl.records(), caption: [Врсте записа]) <tbl:records>
/// ```
#let records(..args) = {
  import "prelude.typ": en
  table(
    columns: (auto, 1.25fr, 1fr),
    align: left,
    ..args,
    table.header[Врста записа][Садржај][Улога],
    [#en[header]],
    [чвор $u$, степен $deg(u)$, идентификатор првог #en[slot] блока $f(u)$],
    [описује чвор и почетак низа његових сусједа],

    [#en[slot]], [власник $u$, сусјед $v$], [један усмјерени запис $u -> v$],
    [#en[dummy]], [без података], [циљ лажних приступа],
    [празан запис], [резервисани идентификатор, садржај од нула], [попуњава слободно мјесто у #en[bucket]-у],
  )
}

/// Parameters of Path ORAM in the prototype. `dummy` is the number of
/// dummy blocks and `stash` the limit of the stash, as the run was
/// configured.
///
/// ```typ
/// #figure(tbl.parameters(dummy: 128), caption: [Параметри Path ORAM-а]) <tbl:parameters>
/// ```
#let parameters(dummy: 64, stash: 256, ..args) = {
  import "prelude.typ": en
  table(
    columns: 3,
    align: (left, right, left),
    ..args,
    table.header[Параметар][Вриједност][Напомена],
    [$Z$], [4], [број мјеста у једном #en[bucket]-у],
    [идентификатор блока], [8 бајтова], [дио сваког мјеста],
    [садржај блока], [64 бајта], [исти за све врсте записа],
    [#en[nonce]], [12 бајтова], [нов при сваком упису],
    [#en[tag]], [16 бајтова], [ознака за провјеру аутентичности],
    [$D$], [#dummy], [број #en[dummy] блокова],
    [ограничење за $S$], [#stash блокова], [прекорачење прекида упит],
  )
}

/// The three modes of the search: how each reads the graph, what the
/// server sees and what the mode is for. Wider than the text.
///
/// ```typ
/// #wideblock[
///   #figure(tbl.modes(), caption: [Три режима извршавања претраге]) <tbl:modes>
/// ]
/// ```
#let modes(..args) = {
  import "prelude.typ": en
  table(
    columns: (auto, 1fr, 1fr, 1fr),
    align: left,
    ..args,
    table.header[Режим][Како чита граф][Шта сервер види][Улога],
    [#en[plaintext]],
    [записе о чвору и сусједима чита непосредно, без ORAM-а],
    [који се чвор обрађује и колико се записа чита],
    [провјера исправности и горња граница цурења],

    [#en[naive]],
    [сваки #en[header] и #en[slot] блок чита једним приступом Path ORAM-у],
    [насумичне путање и #en[burst] величине $1 + deg(u)$],
    [показује да ORAM сакрива који се блок чита, али не и број приступа],

    [#en[mitigated]],
    [као #en[naive], уз лажне приступе до буџета $B$],
    [насумичне путање и #en[burst] величине $1 + B$ за сваки чвор],
    [заштита која уклања цурење степена],
  )
}

/// What each layer of protection hides and what it does not: encryption,
/// Path ORAM and the fixed budget.
///
/// ```typ
/// #figure(tbl.hides(), caption: [Шта сакрива сваки слој заштите]) <tbl:hides>
/// ```
#let hides(..args) = table(
  columns: (auto, 1fr, 1fr),
  align: left,
  ..args,
  table.header[Механизам][Сакрива][Не сакрива],
  [Шифровање], [садржај блока], [која се локација чита и колико често],
  [Path ORAM], [везу логичког блока и физичке локације], [укупан број логичких приступа],
  [Фиксни буџет $B$], [разлику у броју приступа по чвору], [број обрађених чворова и укупно трајање упита],
)

/// Tie groups and fingerprints without padding for a chain, a star and a
/// cycle of five vertices, each graph drawn in its row.
///
/// ```typ
/// #figure(tbl.ties(), caption: [#en[Tie] групе без допуне]) <tbl:ties>
/// ```
#let ties() = {
  import "fig/model.typ": tie-table
  tie-table()
}

// Tables of the results (Spec §5.8).

/// |V|, |E|, average and maximum degree (graph_stats.csv of examples or
/// level A; subgraph_stats.csv of level B, with the center).
///
/// ```typ
/// #figure(tbl.graph(path("/results/level-a/graph_stats.csv")), caption: [Графови]) <tbl:graphs>
/// ```
#let graph(source, ..args) = {
  import "core/table.typ": results-table
  import "core/schema.typ"
  results-table(source, (schema.graph-stats, schema.subgraph-stats), ..args)
}

/// Path ORAM tree: blocks N, leaves, depth L, bytes per access
/// (tree_params.csv of level A or B).
///
/// ```typ
/// #figure(tbl.tree(path("/results/level-a/tree_params.csv")), caption: [Стабло]) <tbl:tree>
/// ```
#let tree(source, units: (:), ..args) = {
  import "core/table.typ": results-table
  import "core/schema.typ"
  results-table(
    source,
    (schema.tree-params, schema.subgraph-tree-params),
    units: (bucket_record_bytes: "B", bytes_per_access: "B") + units,
    ..args,
  )
}

/// Queries and share with identical dist and order (examples/correctness.csv,
/// also with the burst check and errors; level-b/physical_summary.csv).
///
/// ```typ
/// #figure(tbl.correctness(path("/results/level-b/physical_summary.csv")), caption: [Исправност]) <tbl:correctness>
/// ```
#let correctness(source, units: (:), ..args) = {
  import "core/table.typ": results-table
  import "core/schema.typ"
  results-table(
    source,
    (schema.correctness, schema.physical-summary),
    columns: s => s.keys().filter(c => c in ("dataset", "subgraph", "mode", "query_count", "correct_share", "burst_share", "errors")),
    units: (correct_share: "%", burst_share: "%") + units,
    ..args,
  )
}

/// top-1, 1/|V|, average tie size and unique share (privacy_results.csv of
/// examples or level A).
///
/// ```typ
/// #figure(tbl.privacy(path("/results/level-a/privacy_results.csv"), digits: (top1: 3)), caption: [Приватност]) <tbl:privacy>
/// ```
#let privacy(source, units: (:), digits: (:), ..args) = {
  import "core/table.typ": results-table
  import "core/schema.typ"
  results-table(
    source,
    schema.privacy-results,
    units: (unique_share: "%") + units,
    digits: (top1: 4) + digits,
    ..args,
  )
}

/// Every tie group: fingerprint and the sources sharing it
/// (examples/tie_groups.json).
///
/// ```typ
/// #figure(tbl.groups(path("/results/examples/tie_groups.json")), caption: [Tie групе]) <tbl:groups>
/// ```
#let groups(source, ..args) = {
  import "core/table.typ": results-table
  import "core/schema.typ"
  results-table(source, schema.tie-groups, json: true, ..args)
}

/// Accesses, dummy ratio, bytes per access and bandwidth
/// (level-a/cost_results.csv).
///
/// ```typ
/// #figure(tbl.cost(path("/results/level-a/cost_results.csv"), units: (query_bandwidth: "GB")), caption: [Трошак]) <tbl:cost>
/// ```
#let cost(source, units: (:), ..args) = {
  import "core/table.typ": results-table
  import "core/schema.typ"
  results-table(
    source,
    schema.cost-results,
    units: (dummy_ratio: "%", bytes_per_access: "B") + units,
    ..args,
  )
}

/// Median time, average and maximum stash, errors: per subgraph and mode
/// (level-b/physical_summary.csv), or per source with its degree
/// (level-b/physical_sources.csv).
///
/// ```typ
/// #figure(tbl.physical(path("/results/level-b/physical_summary.csv")), caption: [Вријеме и stash]) <tbl:physical>
/// ```
#let physical(source, units: (:), ..args) = {
  import "core/table.typ": results-table
  import "core/schema.typ"
  results-table(
    source,
    (schema.physical-summary, schema.physical-sources),
    columns: s => s.keys().filter(c => c not in ("query_count", "correct_share")),
    units: (median_elapsed_ms: "s") + units,
    ..args,
  )
}

/// Where and with what a run was made (run.json of any experiment).
///   fields: names from labels.run, in order; auto shows all of them
///
/// ```typ
/// #figure(tbl.run(path("/results/level-b/run.json"), fields: ("started", "python", "processor")), caption: [Окружење]) <tbl:run>
/// ```
#let run(source, fields: auto, labels: (:), ..args) = {
  import "core/run.typ": run-table
  run-table(source, fields: fields, labels: labels, ..args)
}

/// The configuration and block format a run used (run.json).
///
/// ```typ
/// #figure(tbl.config(path("/results/level-a/run.json")), caption: [Конфигурација]) <tbl:config>
/// ```
#let config(source, labels: (:), ..args) = {
  import "core/run.typ": config-table
  config-table(source, labels: labels, ..args)
}
