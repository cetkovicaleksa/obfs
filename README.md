# OBFS

Private BFS over a graph stored in Path ORAM: a plaintext, a naive ORAM and
a mitigated (fixed budget) ORAM engine, the fingerprint attack on the
bursts the server sees, and the experiments that measure privacy and cost.

## Install

In order to respect the project lockfile it is recommended to build from source using [uv](https://docs.astral.sh/uv/).

If you haven't already clone the repo from github:

```sh
git repo clone https://github.com/cetkovicaleksa/obfs
cd obfs
```

Then install all dependencies and the obfs package:

```sh
uv sync --dev --locked
```

Activate the venv (under .venv) and you are ready to go.

If you want to use this package as a library you can add it as a git dependency, datasets extra is required for the snap datasets which are used for level a and b experiments:

```sh
uv add "obfs[datasets] @ git+https://github.com/cetkovicaleksa/obfs.git"
# or use pip install instead
```

## Tests

```sh
# unit tests
uv run pytest
# static checks
uv run ruff check .
uv run ruff format --check .
uv run ty check .
```

## Experiments

Each command writes one folder of `results/` and rewrites all of its
files; `--out DIR` writes elsewhere. `results/README.md` describes every
file.

### Demo

The three engines and the attack on the chain, star and cycle of Spec
Appendix B, with every vertex as a source. The naive and mitigated
queries run on a real encrypted Path ORAM. Takes about a second and
writes `results/examples/`.

```sh
python -m obfs.runner examples
```

### Level A

The attack and the analytic cost on the full Bitcoin Alpha and Facebook
graphs, without running the physical ORAM (Spec §5.3). Takes about a
minute and writes `results/level-a/`.

```sh
python -m obfs.runner level-a
```

The datasets are downloaded from SNAP on the first run (to the os cache directory under obfs) and checked
against their SHA-256. 

### Level B

Naive and mitigated BFS on a real encrypted Path ORAM that holds a
connected subgraph of 200 vertices of each dataset: time, stash,
correctness and ORAM errors (Spec §5.4–5.5). Takes about ten minutes,
depending on the machine, and writes `results/level-b/`.

```sh
python -m obfs.runner level-b
```

## Configuration

Without a file the experiments use the values of Spec Appendix A. A
file is given with `--config`, or, without the flag, by the environment
variable `OBFS_CONFIG`:

```sh
python -m obfs.runner level-b --config config.toml
```

The file is TOML and is the whole configuration: it gives every
parameter, as a whole number, and nothing else. With the Appendix A
values:

```toml
master_seed = 2027
z = 4
dummy_pool_size = 64
stash_limit = 256
full_graph_sources = 100
physical_subgraph_size = 200
physical_sources = 10
measured_repetitions = 3
```

`full_graph_sources` is 10 to 100 (Spec §5.2); the others, apart from
the seed, are at least 1. The configuration a run used is saved in its
`run.json`.

## Tables and charts

The tables and charts are drawn from the files in `results/` by the
Typst package in `typst/`; see `typst/README.md`.
