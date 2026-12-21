# Thesis

A thesis on top of the [`obfs`](https://github.com/cetkovicaleksa/obfs)
Typst package, which brings the layout, the cover and forms of the
Faculty of Technical Sciences, and the drawings, tables, charts and
algorithms of the base thesis.

```sh
typst watch main.typ                              # preview while writing
typst compile main.typ                            # screen layout
typst compile --input print=true main.typ         # two-sided printout
typst compile --input copy-for=student main.typ   # copy named on the assignment
```

The compiled starter text is the guide: chapter 1 covers the files and
the build, chapter 2 every element of the text with its source.

| File | Holds |
|---|---|
| `main.typ` | settings of the thesis, order of chapters and appendices |
| `thesis.yml` | data of the cover and forms |
| `prelude.typ` | import of the package, helpers of every chapter |
| `chapters/`, `appendices/` | one file per chapter or appendix |
| `figures.typ` | drawings and charts of this thesis |
| `frontmatter/` | dedication, list of symbols |
| `backmatter/` | biography |
| `thesis.bib` | sources |
| `results/` | results files that tables and charts read |
| `AGENTS.md` | conventions for coding agents that add figures or help with the layout |

To start: fill in `thesis.yml`, replace the two starter chapters, the
appendix, `figures.typ`, `thesis.bib` and the files of the front and back
matter, and edit or drop the list of symbols.
