// obfs: tables and charts of the obfs results, and the thesis layout.
//
//   #import "@local/obfs:0.1.0": tables, charts, thesis
//   #show: thesis
//   #figure(tables.privacy(path("/results/level-a/privacy_results.csv")), caption: [..])
//   #figure(charts.top1(path("/results/level-a/privacy_results.csv")), caption: [..])
//
// Every table and chart takes its results file as a `path`, made with
// `path(..)` in the document, so it resolves from the document and the
// package can read it.
#import "src/tables.typ"
#import "src/charts.typ"
#import "src/thesis.typ": thesis
