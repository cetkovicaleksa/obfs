// Drawings of the thesis. Each returns content for a `figure` in the text,
// a `notefigure` in the note column or a `wideblock`, and is named as its
// label in the thesis:
//   #figure(fig.encoding(), caption: [Кодирање графа]) <fig:encoding>
//
// The functions with arguments (`chain`, `oram-tree`, `oram-access`,
// `burst-columns`, `small-graph`) are the parts the others are drawn from,
// for drawings of other examples in the same style.
#import "fig/theory.typ": burst-columns, bursts, chain, chain-bfs, oram-access, oram-accesses, oram-structure, oram-tree
#import "fig/model.typ": small-graph, system-model
#import "fig/design.typ": encoding, example-graph, trace
