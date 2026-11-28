// Every results table and chart, for review before the thesis.
// From the repository root:
//   typst compile --root . typst/showcase/showcase.typ
#import "../lib.typ": tables, charts, thesis

#show: thesis

#set document(title: [Приватна BFS анализа графа уз Path ORAM: преглед резултата])
#set page(paper: "a4", margin: 2.5cm, numbering: "1")
#set text(font: ("Times New Roman", "Liberation Serif"), size: 11pt)
#set par(justify: true)
#set heading(numbering: "1.")
#show figure: set block(breakable: false)

#let examples(file) = path("samples/examples/" + file)
#let level-a(file) = path("/results/level-a/" + file)
#let level-b(file) = path("samples/level-b/" + file)

#let sample(body) = block(width: 100%, inset: 0.8em, stroke: 0.6pt + red)[*Примјер формата, не мјерење.* #body]

#align(center)[
  #text(16pt, weight: "bold")[Приватна BFS анализа графа уз Path ORAM]

  #text(13pt)[Преглед резултата]
]

Ово је радни преглед свих табела и графикона из поглавља о резултатима.
Сваки број се чита из сачуваних резултата у тренутку превођења документа;
ниједна вриједност није преписана руком.

= Примјери из Додатка Б

#sample[Табеле у овом поглављу су из ранијег покретања примјера и показују
формат; фасцикла `results/examples/` још није направљена овим кодом.]

Ланац 1–2–3–4–5, звијезда са центром 0 и циклус од пет чворова, сваки
извор као упит, сваки ORAM упит из свјеже иницијализованог ORAM-а.
Чворови су нумерисани од 0, редом оригиналних ознака.

#figure(tables.graph(examples("graph_stats.csv")), caption: [Графови из Додатка Б])

#figure(
  tables.correctness(examples("correctness.csv"), columns: auto),
  caption: [Коректност: исти dist и order као референтни BFS, burst-ови $1 + deg(u)$ односно $1 + B$],
)

#figure(tables.privacy(examples("privacy_results.csv")), caption: [Напад на малим графовима])

#figure(tables.groups(examples("tie_groups.json")), caption: [Tie групе: извори са истим fingerprint-ом])

#figure(tables.run(examples("run.json")), caption: [Покретање примјера])

= Ниво А: пуни реални графови

Приватност из напада на fingerprint и аналитички трошак сваког режима, без
извршавања стварног Path ORAM-а (подразумијевана конфигурација, seed 2027,
100 тест извора по графу).

#figure(tables.graph(level-a("graph_stats.csv")), caption: [Највеће повезане компоненте скупова података])

#figure(tables.tree(level-a("tree_params.csv")), caption: [Path ORAM стабло за пуни граф ($D = 64$, $Z = 4$)])

#figure(tables.privacy(level-a("privacy_results.csv")), caption: [Приватност по режиму])

#figure(tables.cost(level-a("cost_results.csv")), caption: [Трошак по упиту])

#figure(
  tables.cost(level-a("cost_results.csv"), units: (query_bandwidth: "MB"), columns: ("dataset", "mode", "logical_accesses", "query_bandwidth")),
  caption: [Исти трошак, bandwidth у MB],
)

#figure(
  charts.top1(level-a("privacy_results.csv")),
  caption: [Top-1 успјешност напада по режиму; испрекидана линија је насумично погађање $1 slash abs(V)$],
)

#figure(charts.accesses(level-a("cost_results.csv")), caption: [Логички приступи по упиту])

#figure(charts.bandwidth(level-a("cost_results.csv")), caption: [Bandwidth по упиту])

#figure(
  charts.bursts(level-a("trace_samples.json"), dataset: "bitcoin_alpha"),
  caption: [Дужине burst-ова једног тест упита на графу Bitcoin Alpha],
)

#figure(
  charts.bursts(level-a("trace_samples.json"), dataset: "facebook"),
  caption: [Дужине burst-ова једног тест упита на графу Facebook],
)

#figure(
  charts.ties(level-a("tie_sizes.csv")),
  caption: [Величине tie група у naive режиму: колико кандидата дијели fingerprint са још $t - 1$ других],
)

#figure(
  charts.credit(level-a("attack_queries.csv")),
  caption: [Top-1 кредит сваког naive тест упита према степену извора],
)

#figure(tables.run(level-a("run.json")), caption: [Покретање Нивоа А])

#figure(tables.config(level-a("run.json")), caption: [Конфигурација (Додатак А) и формат блока])

= Ниво Б: стварни Path ORAM на подграфу

#sample[Вријеме, stash, коректност и путање у овом поглављу су измишљене
вриједности које само показују како ће табеле и графикони Нивоа Б
изгледати. Подграфови, њихови центри и стабла су стварни.]

Повезан подграф од 200 чворова из сваког графа, 10 извора, по три мјерена
покретања по извору и режиму.

#figure(tables.graph(level-b("subgraph_stats.csv")), caption: [Подграфови за Ниво Б; $B$ је највећи степен подграфа])

#figure(tables.tree(level-b("tree_params.csv")), caption: [Path ORAM стабло подграфа])

#figure(tables.correctness(level-b("physical_summary.csv")), caption: [Коректност: удио упита са истом мапом удаљености и редослиједом као референтни BFS])

#figure(tables.physical(level-b("physical_summary.csv")), caption: [Физички Path ORAM: вријеме, stash и грешке])

#figure(charts.time(level-b("physical_results.csv")), caption: [Вријеме упита, сва мјерена покретања])

#figure(
  charts.stash(level-b("stash_trace.json"), subgraph: "bitcoin_alpha"),
  caption: [Величина stash-а послије сваког приступа једног упита на подграфу Bitcoin Alpha],
)

#figure(
  charts.paths(level-b("path_samples.json"), subgraph: "bitcoin_alpha"),
  caption: [Листови путања првих 500 приступа једног упита на подграфу Bitcoin Alpha],
)

#figure(tables.run(level-b("run.json")), caption: [Покретање Нивоа Б])
