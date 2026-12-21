// obfs: the thesis as a package. The layout of the thesis, the helpers of
// its chapters and its drawings, tables, charts and algorithms, for a
// thesis that extends it or starts from it.
//
//   #import "@local/obfs:0.2.0": *
//
//   #show: thesis.with(..yaml("thesis.yml"))
//
//   = Увод
//   #figure(fig.encoding(), caption: [Кодирање графа]) <fig:encoding>
//   #figure(tbl.privacy(path("/results/level-a/privacy_results.csv")), caption: [..]) <tbl:privacy>
//   #plot(plt.top1(path("/results/level-a/privacy_results.csv")), caption: [..]) <plt:top1>
//   #alg.path() <alg:path>
//
// `typst init @local/obfs:0.2.0` starts a thesis from the template.

// The layout: `thesis` at the top of the main file, `appendices` in front
// of the appendices, `outlines` to add a list to the front matter.
#import "src/thesis.typ": outlines, thesis
#import "src/layout.typ": appendices

// Helpers for the text: en, note, notefigure, wideblock, plot, algorithm,
// procedure, step, line-label, eqtitle, noindent, only-in-text, dist,
// Access, pos, placeholder, todo.
#import "src/prelude.typ": *

// Components, in modules named as the labels of what they hold:
// <fig:..> drawings, <tbl:..> tables, <plt:..> charts, <alg:..>
// algorithms. A listing, <lst:..>, is a `figure` with a block of code.
#import "src/fig.typ"
#import "src/tbl.typ"
#import "src/plt.typ"
#import "src/alg.typ"
