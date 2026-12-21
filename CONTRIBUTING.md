# Contributing

OBFS is the code of a bachelor thesis. Students who build on it are
welcome to open issues and pull requests.

## Setup

You need git and [uv](https://docs.astral.sh/uv/). uv installs the
right Python and every dependency from the lockfile:

```sh
git clone https://github.com/<you>/obfs    # your fork
cd obfs
uv sync --locked
```

## Layout

| Path | Holds |
|---|---|
| `src/obfs/domain.py` | types shared by every module |
| `src/obfs/graph_loader.py`, `datasets.py` | loading graphs, the example graphs and the SNAP downloads |
| `src/obfs/bfs_plain.py` | the reference BFS |
| `src/obfs/block_codec.py`, `crypto.py` | a graph as fixed-size blocks, encryption of buckets |
| `src/obfs/path_oram.py` | the Path ORAM client and the server tree |
| `src/obfs/bfs_engines.py` | the plaintext, naive and mitigated engines |
| `src/obfs/attack.py` | the fingerprint attack and its metrics |
| `src/obfs/runner.py` | the experiments and their command line |
| `tests/` | unit tests |
| `results/` | output of the experiments, see its README |
| `typst/` | the Typst package of the thesis, see its README |

## Making a change

1. Create a branch from `main`.
2. Make the change and add tests for it.
3. Run the checks. CI runs the same ones on every push and pull
   request:

   ```sh
   uv run pytest
   uv run ruff check .
   uv run ruff format --check .
   uv run ty check .
   ```

   `uv run ruff format .` fixes the formatting.
4. Commit with a [Conventional Commits](https://www.conventionalcommits.org/)
   message, for example `fix(attack): count ties once`.
5. Push the branch and open a pull request to `main`.

Dependencies are changed with `uv add` and `uv add --dev`, and
`uv.lock` is committed with `pyproject.toml`.

## Releasing

Releases are made by the maintainer, from `main`. The Python package
and the Typst package have their own versions, in `pyproject.toml` and
in `typst/typst.toml`.

1. Set the version and push it:

   ```sh
   uv version 0.1.0rc1
   git commit -am "chore: release 0.1.0rc1"
   git push
   ```

2. When CI has passed, push the tag `v<version>`:

   ```sh
   git tag v0.1.0rc1
   git push origin v0.1.0rc1
   ```

The [Release workflow](https://github.com/cetkovicaleksa/obfs/blob/main/.github/workflows/release.yaml)
then builds the package, publishes it to PyPI and creates the GitHub
release with the wheel, the source distribution and
`obfs-typst-<version>.zip`. An `a`, `b` or `rc` version becomes a
pre-release. PyPI trusts the workflow itself (trusted publishing), so
there is no token.

Releases are immutable: a published release and its tag cannot be
changed, so do not create the release by hand.

A version can be published to PyPI only once, so a release that fails
after the upload is fixed with a new version. To try the build without
publishing, run the workflow by hand from the Actions tab.
