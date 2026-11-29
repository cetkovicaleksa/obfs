import argparse
import csv
import json
import os
import platform
import random
import sys
import time
import tomllib
from collections.abc import Iterable
from dataclasses import asdict, dataclass, fields
from datetime import UTC, datetime
from importlib.metadata import version
from pathlib import Path
from statistics import fmean, median
from typing import Any

from .attack import (
    attack_query,
    build_fingerprint_database,
    compute_attack_metrics,
    count_tie_sizes,
    select_test_sources,
)
from .bfs_engines import mitigated_oram_bfs, naive_oram_bfs, plaintext_bfs
from .bfs_plain import bfs
from .block_codec import BLOCK_ID_BYTES, PAYLOAD_BYTES, POSITION_BYTES, encode_graph
from .crypto import NONCE_BYTES, TAG_BYTES
from .datasets import ExampleGraph, SnapGraph, example, snap
from .domain import (
    Adjacency,
    AttackMetrics,
    BfsResult,
    Burst,
    CostMetrics,
    FingerprintDatabase,
    GraphStats,
    Mode,
    Vertex,
)
from .graph_loader import extract_subgraph, subgraph_center
from .path_oram import (
    InvariantError,
    PathORAM,
    StashOverflowError,
    bucket_record_bytes,
    bytes_per_access,
    tree_shape,
)

MODES: tuple[Mode, ...] = ("plaintext", "naive", "mitigated")

# Small graphs of the demo, in the order they are run (Spec §6.2, steps 2-3,
# Appendix B).
EXAMPLE_GRAPHS: tuple[ExampleGraph, ...] = ("chain", "star", "cycle")

# Full graphs of Level A, in the order they are run (Spec §6.2, steps 4-5).
FULL_GRAPHS: tuple[SnapGraph, ...] = ("bitcoin_alpha", "facebook")

# Queries of each graph whose traces are saved (Spec §5.7, trace_samples).
TRACE_SAMPLES = 3

# Modes that run on the physical ORAM of Level B (Spec §5.5).
ORAM_MODES: tuple[Mode, ...] = ("naive", "mitigated")

# Runs of every source and mode that are not recorded (Spec §5.5, step 3).
WARM_UP_RUNS = 1

# Accesses of a sampled query whose paths are saved (Spec §5.7, trace_samples).
PATH_SAMPLE_ACCESSES = 500

# One record of a results file, and the records of every file by its name.
type Row = dict[str, Any]
type Tables = dict[str, list[Row]]


# Spec Appendix A. payload_bytes and block_id_bytes are fixed by the block
# format (block_codec).
@dataclass(frozen=True)
class Config:
    master_seed: int = 2027
    z: int = 4
    dummy_pool_size: int = 64
    stash_limit: int = 256
    full_graph_sources: int = 100
    physical_subgraph_size: int = 200
    physical_sources: int = 10
    measured_repetitions: int = 3


# Environment variable that names the configuration file when --config is
# not given.
CONFIG_ENV = "OBFS_CONFIG"


# A configuration file: TOML with the parameters of Spec Appendix A by the
# names of Config. The file is the whole configuration, so it has to give
# every parameter; nothing is filled in from the defaults.
def load_config(path: Path) -> Config:
    try:
        data = tomllib.loads(path.read_text(encoding="utf-8"))
    except tomllib.TOMLDecodeError as error:
        raise ValueError(f"{path}: {error}") from error

    names = [field.name for field in fields(Config)]
    if missing := [name for name in names if name not in data]:
        raise ValueError(f"{path}: missing {', '.join(missing)}")
    if unknown := [name for name in data if name not in names]:
        raise ValueError(f"{path}: unknown {', '.join(unknown)}")

    for name, value in data.items():
        if type(value) is not int:
            raise ValueError(f"{path}: {name} must be a whole number, got {value!r}")
        if name != "master_seed" and value < 1:
            raise ValueError(f"{path}: {name} must be at least 1, got {value}")
    # Spec §5.2: ten degree groups, up to ten sources from each.
    if not 10 <= data["full_graph_sources"] <= 100:
        raise ValueError(
            f"{path}: full_graph_sources must be in 10..100, "
            f"got {data['full_graph_sources']}"
        )
    return Config(**data)


# Spec §5.3, steps 4-7, and §5.6: the cost of one query. bytes_per_access is
# what one logical access moves in this mode.
def query_cost(stats: GraphStats, mode: Mode, bytes_per_access: int) -> CostMetrics:
    v, e, b = stats.num_vertices, stats.num_edges, stats.max_degree
    if mode == "mitigated":
        # Spec §5.3, steps 5-6.
        logical_accesses = v * (1 + b)
        dummy_accesses = v * b - 2 * e
    else:
        # Spec §5.3, step 4. Plaintext reads the same records directly.
        logical_accesses = v + 2 * e
        dummy_accesses = 0
    # Spec §5.3, step 7.
    return CostMetrics(
        logical_accesses=logical_accesses,
        dummy_accesses=dummy_accesses,
        dummy_ratio=dummy_accesses / (2 * e + dummy_accesses),
        bytes_per_access=bytes_per_access,
        query_bandwidth=logical_accesses * bytes_per_access,
    )


# The bursts the server sees for a query whose reference BFS is given, without
# running the ORAM (Spec §5.3, step 8): the engines read 1 + deg(u) blocks per
# processed vertex, or 1 + B with the budget (Spec §4.12).
def observed_bursts(reference: BfsResult, mode: Mode, budget: int) -> list[Burst]:
    if mode == "mitigated":
        return [1 + budget] * len(reference.order)
    return reference.burst_lengths


# Plaintext shows the server the vertices themselves, so the source is known
# without an attack (Spec §3.4, §5.3 table).
def plaintext_privacy(query_count: int, num_vertices: int) -> AttackMetrics:
    return AttackMetrics(query_count, 1.0, 1 / num_vertices, 1.0, 1.0)


# Spec §4.11 and §4.8: the graph encoded and loaded into a fresh ORAM.
def build_oram(
    adjacency: Adjacency, config: Config, rng: random.Random, debug: bool = False
) -> PathORAM:
    blocks = encode_graph(adjacency, config.dummy_pool_size)
    return PathORAM(blocks, rng, config.z, config.stash_limit, debug)


# Spec §4.12: one query on an ORAM that holds the graph with these stats, by
# the naive engine or by the mitigated one with the budget B = max degree.
def oram_bfs(
    mode: Mode,
    oram: PathORAM,
    source: Vertex,
    stats: GraphStats,
    config: Config,
    rng: random.Random,
) -> BfsResult:
    match mode:
        case "naive":
            return naive_oram_bfs(oram, source)
        case "mitigated":
            # Spec §4.11, step 5: the dummy pool follows the headers and slots.
            first_dummy = stats.num_vertices + 2 * stats.num_edges
            dummy_pool = range(first_dummy, first_dummy + config.dummy_pool_size)
            return mitigated_oram_bfs(oram, source, stats.max_degree, dummy_pool, rng)
        case _:
            raise ValueError(f"{mode} does not run on an ORAM")


# Spec §5.5, step 4: dist and order identical to the reference BFS.
def matches_reference(result: BfsResult, reference: BfsResult) -> bool:
    return result.dist == reference.dist and result.order == reference.order


# Spec §5.6: the Path ORAM tree that holds num_blocks blocks.
def tree_row(num_blocks: int, z: int) -> Row:
    num_leaves, depth = tree_shape(num_blocks)
    return {
        "num_blocks": num_blocks,
        "num_leaves": num_leaves,
        "depth": depth,
        "bucket_record_bytes": bucket_record_bytes(z),
        "bytes_per_access": bytes_per_access(num_blocks, z),
    }


# Spec §5.3: Level A on one full graph. Returns the records of every Level A
# file (results/README.md).
def level_a(
    dataset: str, adjacency: Adjacency, stats: GraphStats, config: Config
) -> Tables:
    key: Row = {"dataset": dataset}
    v, budget = stats.num_vertices, stats.max_degree

    # Spec §5.3, step 1.
    graph_stats = [key | asdict(stats)]

    # Spec §5.6: the tree the full graph would need.
    num_blocks = v + 2 * stats.num_edges + config.dummy_pool_size
    tree_params = [key | tree_row(num_blocks, config.z)]

    # Spec §5.3, step 2. The mitigated database is built the same way from
    # F_mitigated (Spec §3.2).
    databases: dict[Mode, FingerprintDatabase] = {
        "naive": build_fingerprint_database(adjacency),
        "mitigated": build_fingerprint_database(adjacency, budget),
    }

    # Spec §5.3, step 3.
    rng = random.Random(config.master_seed)
    sources = select_test_sources(adjacency, rng, config.full_graph_sources)
    references = [bfs(adjacency, s) for s in sources]
    samples = sorted({0, len(sources) // 2, len(sources) - 1})[:TRACE_SAMPLES]

    privacy_results = [
        key | {"mode": "plaintext"} | asdict(plaintext_privacy(len(sources), v))
    ]
    attack_queries: list[Row] = []
    tie_sizes: list[Row] = []
    trace_samples: list[Row] = [
        # Spec §4.12, PLAINTEXT_BFS, step 3: the plaintext trace also has the
        # identity of every processed vertex.
        key
        | {
            "query_id": query_id,
            "mode": "plaintext",
            "burst_lengths": references[query_id].burst_lengths,
            "vertices": references[query_id].order,
        }
        for query_id in samples
    ]

    for mode, database in databases.items():
        observed = [
            observed_bursts(reference, mode, budget) for reference in references
        ]
        results = [attack_query(bursts, database) for bursts in observed]
        privacy_results.append(
            key | {"mode": mode} | asdict(compute_attack_metrics(results, database))
        )
        attack_queries += [
            key
            | {
                "mode": mode,
                "query_id": query_id,
                "source": s,
                "degree": len(adjacency[s]),
                "tie_size": result.tie_size,
                "top1_credit": result.top1_credit,
            }
            for query_id, (s, result) in enumerate(zip(sources, results, strict=True))
        ]
        tie_sizes += [
            key
            | {
                "mode": mode,
                "tie_size": t,
                "group_count": groups,
                "candidate_count": t * groups,
            }
            for t, groups in count_tie_sizes(database).items()
        ]
        # The server does not see which vertices an ORAM engine processes.
        trace_samples += [
            key
            | {
                "query_id": query_id,
                "mode": mode,
                "burst_lengths": observed[query_id],
                "vertices": [],
            }
            for query_id in samples
        ]

    # Spec §5.3, steps 4-7. A plaintext access reads one record directly, an
    # ORAM access a path.
    oram_bytes = bytes_per_access(num_blocks, config.z)
    access_bytes: dict[Mode, int] = {
        "plaintext": POSITION_BYTES,
        "naive": oram_bytes,
        "mitigated": oram_bytes,
    }
    cost_results = [
        key | {"mode": mode} | asdict(query_cost(stats, mode, access_bytes[mode]))
        for mode in MODES
    ]

    return {
        "graph_stats.csv": graph_stats,
        "tree_params.csv": tree_params,
        "privacy_results.csv": privacy_results,
        "cost_results.csv": cost_results,
        "attack_queries.csv": attack_queries,
        "tie_sizes.csv": tie_sizes,
        "trace_samples.json": trace_samples,
    }


# Spec §6.2, steps 2-3: the demo on one small graph. Every vertex is a source
# in every mode. An ORAM query runs the real engine on a freshly initialized
# ORAM that checks its invariant after every access; the attack gets the
# bursts the engine returned. Returns the records of every examples file
# (results/README.md).
def examples(
    dataset: str, adjacency: Adjacency, stats: GraphStats, config: Config
) -> Tables:
    key: Row = {"dataset": dataset}
    v, budget = stats.num_vertices, stats.max_degree
    rng = random.Random(config.master_seed)
    references = [bfs(adjacency, s) for s in range(v)]
    databases: dict[Mode, FingerprintDatabase] = {
        "naive": build_fingerprint_database(adjacency),
        "mitigated": build_fingerprint_database(adjacency, budget),
    }

    correctness: list[Row] = []
    privacy_results = [key | {"mode": "plaintext"} | asdict(plaintext_privacy(v, v))]
    tie_groups: list[Row] = []

    for mode in MODES:
        completed: list[BfsResult] = []
        correct = expected_bursts = 0
        for source, reference in enumerate(references):
            try:
                if mode == "plaintext":
                    result = plaintext_bfs(adjacency, source)
                else:
                    oram = build_oram(adjacency, config, rng, debug=True)
                    result = oram_bfs(mode, oram, source, stats, config, rng)
            except (InvariantError, StashOverflowError):
                # Spec §5.5, step 6: the query is invalid, it only counts as
                # an error.
                continue
            completed.append(result)
            correct += matches_reference(result, reference)
            # Spec §6.5: 1 + deg(u), or 1 + B, for every processed vertex.
            expected = observed_bursts(reference, mode, budget)
            expected_bursts += result.burst_lengths == expected
        correctness.append(
            key
            | {
                "mode": mode,
                "query_count": v,
                "correct_share": correct / v,
                "burst_share": expected_bursts / v,
                "errors": v - len(completed),
            }
        )

        database = databases.get(mode)
        if database is None:
            continue
        results = [attack_query(result.burst_lengths, database) for result in completed]
        if results:
            metrics = compute_attack_metrics(results, database)
            privacy_results.append(key | {"mode": mode} | asdict(metrics))
        tie_groups += [
            key | {"mode": mode, "fingerprint": list(fingerprint), "sources": sources}
            for fingerprint, sources in database.items()
        ]

    return {
        "graph_stats.csv": [key | asdict(stats)],
        "correctness.csv": correctness,
        "privacy_results.csv": privacy_results,
        "tie_groups.json": tie_groups,
    }


# Spec §5.5, step 1: count sources at evenly spaced positions of the vertices
# sorted by (degree, id), from the lowest degree to the highest.
def select_physical_sources(adjacency: Adjacency, count: int) -> list[Vertex]:
    ranked = sorted(range(len(adjacency)), key=lambda v: (len(adjacency[v]), v))
    count = min(count, len(ranked))
    if count < 2:
        return ranked[:count]
    last = len(ranked) - 1
    return [ranked[i * last // (count - 1)] for i in range(count)]


# Spec §5.5, steps 2, 4 and 6: one query on a freshly initialized ORAM, as a
# record of what was measured, and the ORAM it ran on (None if it could not
# be initialized). Only the engine call is timed.
def physical_run(
    mode: Mode,
    adjacency: Adjacency,
    stats: GraphStats,
    source: Vertex,
    reference: BfsResult,
    config: Config,
    rng: random.Random,
) -> tuple[Row, PathORAM | None]:
    oram = None
    elapsed_ms = 0.0
    correct = False
    error = ""
    try:
        oram = build_oram(adjacency, config, rng)
        clock = time.perf_counter()
        try:
            result = oram_bfs(mode, oram, source, stats, config, rng)
        finally:
            elapsed_ms = 1000 * (time.perf_counter() - clock)
        # Spec §4.10: no block was lost or duplicated during the query.
        oram.check_invariant()
        correct = matches_reference(result, reference)
    except (InvariantError, StashOverflowError) as exception:
        error = f"{type(exception).__name__}: {exception}"

    # The stash size is recorded once per access (Spec §4.9, step 11).
    stash_sizes = oram.stash_sizes if oram else []
    run: Row = {
        "logical_accesses": len(stash_sizes),
        "elapsed_ms": elapsed_ms,
        "avg_stash": fmean(stash_sizes) if stash_sizes else 0.0,
        "max_stash": max(stash_sizes, default=0),
        "correctness": correct,
        "error": error,
    }
    return run, oram


# Spec §5.5, step 5: the median time, the average and the largest stash of
# some runs, and how many of them an ORAM error stopped.
def summarize_runs(runs: list[Row]) -> Row:
    return {
        "median_elapsed_ms": median(run["elapsed_ms"] for run in runs),
        "avg_stash": fmean(run["avg_stash"] for run in runs),
        "max_stash": max(run["max_stash"] for run in runs),
        "errors": sum(run["error"] != "" for run in runs),
    }


# Spec §5.5: Level B on one subgraph, which adjacency and stats describe;
# center is the vertex of the full graph it was grown from. Returns the
# records of every Level B file (results/README.md).
def level_b(
    subgraph: str,
    adjacency: Adjacency,
    stats: GraphStats,
    center: Vertex,
    config: Config,
) -> Tables:
    key: Row = {"subgraph": subgraph}
    num_blocks = stats.num_vertices + 2 * stats.num_edges + config.dummy_pool_size
    rng = random.Random(config.master_seed)

    # Spec §5.5, step 1.
    sources = select_physical_sources(adjacency, config.physical_sources)

    physical_results: list[Row] = []
    physical_sources: list[Row] = []
    stash_trace: list[Row] = []
    path_samples: list[Row] = []

    for position, source in enumerate(sources, start=1):
        print(
            f"level-b: {subgraph} source {source} ({position}/{len(sources)})",
            file=sys.stderr,
        )
        reference = bfs(adjacency, source)
        for mode in ORAM_MODES:
            runs: list[Row] = []
            # Spec §5.5, steps 2-3: every run starts from a new ORAM; the
            # warm-up run is not recorded.
            for repetition in range(-WARM_UP_RUNS, config.measured_repetitions):
                run, oram = physical_run(
                    mode, adjacency, stats, source, reference, config, rng
                )
                if repetition < 0:
                    continue
                runs.append(run)
                physical_results.append(
                    key
                    | {"source": source, "mode": mode, "repetition": repetition}
                    | run
                )

                # Spec §5.7: the first measured run of the first source is the
                # sample of what the stash and the server saw.
                if position > 1 or repetition > 0 or oram is None:
                    continue
                sample = key | {"source": source, "mode": mode}
                stash_trace.append(sample | {"stash_sizes": oram.stash_sizes})
                # An access reads one path and writes the same path back.
                leaves = [
                    path[-1] - (oram.num_leaves - 1)
                    for event, path in oram.server.events
                    if event == "read_path"
                ]
                path_samples.append(
                    sample
                    | {
                        "num_leaves": oram.num_leaves,
                        "leaves": leaves[:PATH_SAMPLE_ACCESSES],
                    }
                )

            # Spec §5.5, step 5, for this source and mode.
            physical_sources.append(
                key
                | {"source": source, "degree": len(adjacency[source]), "mode": mode}
                | summarize_runs(runs)
            )

    # Per mode over all its sources: the time is the median of the medians
    # of the sources.
    physical_summary: list[Row] = []
    for mode in ORAM_MODES:
        runs = [run for run in physical_results if run["mode"] == mode]
        medians = [
            row["median_elapsed_ms"] for row in physical_sources if row["mode"] == mode
        ]
        physical_summary.append(
            key
            | {
                "mode": mode,
                "query_count": len(runs),
                "correct_share": fmean(run["correctness"] for run in runs),
            }
            | summarize_runs(runs)
            | {"median_elapsed_ms": median(medians)}
        )

    return {
        "subgraph_stats.csv": [key | {"center": center} | asdict(stats)],
        "tree_params.csv": [key | tree_row(num_blocks, config.z)],
        "physical_results.csv": physical_results,
        "physical_sources.csv": physical_sources,
        "physical_summary.csv": physical_summary,
        "stash_trace.json": stash_trace,
        "path_samples.json": path_samples,
    }


# A CSV results file: a header row, then one row per record (RFC 4180).
# Flags are written as true or false (results/README.md).
def write_csv(path: Path, rows: list[Row]) -> None:
    def cell(value: Any) -> Any:
        return str(value).lower() if isinstance(value, bool) else value

    with path.open("w", newline="", encoding="utf-8") as file:
        writer = csv.DictWriter(file, fieldnames=list(rows[0]), lineterminator="\r\n")
        writer.writeheader()
        writer.writerows(
            {name: cell(value) for name, value in row.items()} for row in rows
        )


# A JSON results file: a list of flat records, one per line.
def write_json(path: Path, rows: list[Row]) -> None:
    lines = ",\n".join("  " + json.dumps(row) for row in rows)
    path.write_text(f"[\n{lines}\n]\n", encoding="utf-8")


# The processor model, which the times of Level B depend on (Spec §5.5).
def processor() -> str:
    try:
        cpuinfo = Path("/proc/cpuinfo").read_text(encoding="utf-8")
    except OSError:
        cpuinfo = ""
    for line in cpuinfo.splitlines():
        name, _, value = line.partition(":")
        if name.strip() == "model name":
            return value.strip()
    return platform.processor() or platform.machine()


# run.json: how the files next to it were made (results/README.md).
def run_info(
    experiment: str, started: datetime, duration_s: float, config: Config
) -> Row:
    return {
        "experiment": experiment,
        "command": f"python -m obfs.runner {experiment}",
        "started": started.strftime("%Y-%m-%dT%H:%M:%SZ"),
        "duration_s": duration_s,
        "config": asdict(config),
        "block_format": {
            "block_id_bytes": BLOCK_ID_BYTES,
            "payload_bytes": PAYLOAD_BYTES,
            "nonce_bytes": NONCE_BYTES,
            "tag_bytes": TAG_BYTES,
        },
        "environment": {
            "obfs": version("obfs"),
            "python": platform.python_version(),
            "cryptography": version("cryptography"),
            "platform": platform.platform(),
            "processor": processor(),
        },
    }


# Writes one experiment folder: its results files and run.json.
def write_results(out: Path, tables: Tables, info: Row) -> None:
    out.mkdir(parents=True, exist_ok=True)
    for name, rows in tables.items():
        write = write_json if name.endswith(".json") else write_csv
        write(out / name, rows)
    (out / "run.json").write_text(json.dumps(info, indent=2) + "\n", encoding="utf-8")


# The records of several graphs put together, file by file.
def merge(parts: Iterable[Tables]) -> Tables:
    tables: Tables = {}
    for part in parts:
        for name, rows in part.items():
            tables.setdefault(name, []).extend(rows)
    return tables


# Spec §6.2, steps 2-3: the demo on the chain, the star and the cycle.
def run_examples(config: Config) -> Tables:
    return merge(examples(name, *example(name), config) for name in EXAMPLE_GRAPHS)


# Spec §6.2, steps 4-5: Level A for Bitcoin Alpha, then Facebook.
def run_level_a(config: Config) -> Tables:
    def run(dataset: SnapGraph) -> Tables:
        print(f"level-a: {dataset}", file=sys.stderr)
        return level_a(dataset, *snap(dataset), config)

    return merge(run(dataset) for dataset in FULL_GRAPHS)


# Spec §6.2, step 6: a subgraph of each full graph, then Level B on it.
def run_level_b(config: Config) -> Tables:
    def run(dataset: SnapGraph) -> Tables:
        adjacency, _ = snap(dataset)
        center = subgraph_center(adjacency)
        subgraph, stats = extract_subgraph(adjacency, config.physical_subgraph_size)
        return level_b(dataset, subgraph, stats, center, config)

    return merge(run(dataset) for dataset in FULL_GRAPHS)


EXPERIMENTS = {
    "examples": run_examples,
    "level-a": run_level_a,
    "level-b": run_level_b,
}


def main(argv: list[str] | None = None) -> None:
    parser = argparse.ArgumentParser(prog="python -m obfs.runner")
    parser.add_argument("experiment", choices=sorted(EXPERIMENTS))
    parser.add_argument(
        "--out", type=Path, help="folder to write, results/<experiment> by default"
    )
    parser.add_argument(
        "--config",
        type=Path,
        help=f"TOML file with the whole configuration, else the file named in "
        f"{CONFIG_ENV}, else Spec Appendix A",
    )
    args = parser.parse_args(argv)
    out = args.out or Path("results") / args.experiment

    config = Config()
    if path := args.config or os.environ.get(CONFIG_ENV):
        try:
            config = load_config(Path(path))
        except (OSError, ValueError) as error:
            parser.error(f"configuration: {error}")
    started = datetime.now(UTC)
    clock = time.perf_counter()
    tables = EXPERIMENTS[args.experiment](config)
    info = run_info(args.experiment, started, time.perf_counter() - clock, config)
    write_results(out, tables, info)
    print(f"{args.experiment}: wrote {out}", file=sys.stderr)


if __name__ == "__main__":
    main()
