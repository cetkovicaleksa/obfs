# OBFS

[![PyPI](https://img.shields.io/pypi/v/obfs)](https://pypi.org/project/obfs/)
[![CI](https://github.com/cetkovicaleksa/obfs/actions/workflows/ci.yaml/badge.svg)](https://github.com/cetkovicaleksa/obfs/actions/workflows/ci.yaml)
[![License](https://img.shields.io/github/license/cetkovicaleksa/obfs)](https://github.com/cetkovicaleksa/obfs/blob/main/LICENSE)

Private breadth-first search (BFS) over a graph stored in
[Path ORAM](https://eprint.iacr.org/2013/280).

Path ORAM hides which block of the graph is read, but not how many
blocks BFS reads for each vertex. These bursts of accesses are a
fingerprint that can give away the source of the search. OBFS has:

- three BFS engines: plaintext, naive ORAM, and mitigated ORAM, which
  pads every vertex to a fixed budget of accesses
- the fingerprint attack on the bursts that the server sees
- the experiments that measure the privacy and the cost of each engine

> **Research prototype.** OBFS is the code of a bachelor thesis, made
> for students and researchers. It is not audited and not meant for
> production use.

## Installation

OBFS needs Python 3.12 or newer.

```sh
pip install obfs
```

## Usage

Run the demo, which takes about a second and writes its results to
`results/examples/`:

```sh
python -m obfs.runner examples
```

Or use the engines as a library:

```python
import random

from obfs.bfs_engines import mitigated_oram_bfs, naive_oram_bfs
from obfs.block_codec import encode_graph
from obfs.datasets import star
from obfs.path_oram import PathORAM

DUMMY_POOL_SIZE = 64

# A star: vertex 0 in the center and four leaves.
adjacency, stats = star()
rng = random.Random(2027)
oram = PathORAM(encode_graph(adjacency, DUMMY_POOL_SIZE), rng)

# Naive: the bursts follow the degrees, so they differ by source.
print(naive_oram_bfs(oram, 0).burst_lengths)  # [5, 2, 2, 2, 2]
print(naive_oram_bfs(oram, 1).burst_lengths)  # [2, 5, 2, 2, 2]

# Mitigated: every burst is 1 + the maximum degree, for every source.
first_dummy = stats.num_vertices + 2 * stats.num_edges
dummy_pool = range(first_dummy, first_dummy + DUMMY_POOL_SIZE)
budget = stats.max_degree
print(mitigated_oram_bfs(oram, 0, budget, dummy_pool, rng).burst_lengths)
print(mitigated_oram_bfs(oram, 1, budget, dummy_pool, rng).burst_lengths)
# [5, 5, 5, 5, 5] both times
```

## Experiments

| Command | Runs | Time |
|---|---|---|
| `python -m obfs.runner examples` | the engines and the attack on a chain, a star and a cycle, on an encrypted Path ORAM | about a second |
| `python -m obfs.runner level-a` | the attack and the analytic cost on the full Bitcoin Alpha and Facebook graphs | about a minute |
| `python -m obfs.runner level-b` | naive and mitigated BFS on an encrypted Path ORAM that holds a connected subgraph of 200 vertices of each graph | about ten minutes |

Each command writes `results/<experiment>/`, or the folder given with
`--out`.
[`results/README.md`](https://github.com/cetkovicaleksa/obfs/blob/main/results/README.md)
describes every file. The two graphs are downloaded from
[SNAP](https://snap.stanford.edu/data/) on the first run and checked
against their SHA-256.

### Configuration

The parameters are read from a TOML file given with `--config`, or
named in the environment variable `OBFS_CONFIG`. The file has to give
every parameter. Without a file these values are used:

```toml
master_seed = 2027
z = 4
dummy_pool_size = 64
stash_limit = 256
full_graph_sources = 100    # 10 to 100
physical_subgraph_size = 200
physical_sources = 10
measured_repetitions = 3
```

The configuration of a run is saved in its `run.json`.

## Tables and charts

The tables and charts of the thesis are drawn from the result files by
the Typst package in
[`typst/`](https://github.com/cetkovicaleksa/obfs/blob/main/typst/README.md).
Every [release](https://github.com/cetkovicaleksa/obfs/releases) has it
as `obfs-typst-<version>.zip`.

## Reproducing the results

Run from source at the tag of a release. The lockfile there pins every
dependency, and [uv](https://docs.astral.sh/uv/) installs exactly
those:

```sh
git clone https://github.com/cetkovicaleksa/obfs
cd obfs
git switch --detach <tag>
uv sync --locked
uv run python -m obfs.runner level-a
```

## Contributing

See
[CONTRIBUTING.md](https://github.com/cetkovicaleksa/obfs/blob/main/CONTRIBUTING.md)
for the setup, the checks and how a release is made.

## License

[MIT](https://github.com/cetkovicaleksa/obfs/blob/main/LICENSE)
