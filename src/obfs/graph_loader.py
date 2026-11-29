import gzip
import io
from importlib.resources.abc import Traversable
from typing import TYPE_CHECKING

from .bfs_plain import bfs
from .domain import Adjacency, Edge, GraphStats, Vertex

if TYPE_CHECKING:
    from .datasets import SnapGraph


# Spec §4.2, algorithm UCITAJ_I_PRIPREMI_GRAF.
def load_graph(path: Traversable, dataset: "SnapGraph") -> tuple[Adjacency, GraphStats]:
    # Spec §4.2, steps 1-2. Normalizing to (min, max) makes duplicates and
    # reversed copies of the same undirected edge collapse in the set.
    edges: set[Edge] = set()
    # SNAP distributes both datasets gzipped (Spec §5.1).
    with path.open("rb") as raw:
        data = gzip.GzipFile(fileobj=raw) if path.name.endswith(".gz") else raw
        for line in io.TextIOWrapper(data, encoding="utf-8"):
            line = line.strip()
            if not line or line.startswith("#"):
                continue
            u, v = _parse_edge(line, dataset)
            if u == v:
                continue
            edges.add((min(u, v), max(u, v)))
    if not edges:
        raise ValueError(f"{path} contains no edges")

    # Spec §4.2, step 3.
    neighbors: dict[Vertex, set[Vertex]] = {}
    for u, v in edges:
        neighbors.setdefault(u, set()).add(v)
        neighbors.setdefault(v, set()).add(u)

    # Spec §4.2, step 4.
    component = _largest_component(neighbors)

    # Spec §4.2, step 5.
    new_id = {original: index for index, original in enumerate(sorted(component))}

    # Spec §4.2, step 6. All neighbors of a component vertex are in the same
    # component, so this is the induced subgraph.
    adjacency: Adjacency = [[] for _ in new_id]
    for original, u in new_id.items():
        adjacency[u] = sorted(new_id[v] for v in neighbors[original])

    # Spec §4.2, steps 7-8.
    return adjacency, GraphStats.from_adjacency(adjacency)


# Spec §5.4, algorithm IZDVOJI_PODGRAF, steps 1-2: the vertex whose degree is
# closest to the average degree; ties go to the smallest ID.
def subgraph_center(adjacency: Adjacency) -> Vertex:
    avg_degree = GraphStats.from_adjacency(adjacency).avg_degree
    return min(
        range(len(adjacency)), key=lambda v: (abs(len(adjacency[v]) - avg_degree), v)
    )


# Spec §5.4, algorithm IZDVOJI_PODGRAF.
def extract_subgraph(adjacency: Adjacency, k: int) -> tuple[Adjacency, GraphStats]:
    if k < 1:
        raise ValueError(f"subgraph size must be at least 1, got {k}")

    # Spec §5.4, steps 1-4. BFS processes the vertices in the order it
    # discovers them.
    chosen = bfs(adjacency, subgraph_center(adjacency)).order[:k]

    # Spec §5.4, step 6. Same remapping as the loader, by sorted original ID
    # (Spec §4.2, step 5).
    new_id = {original: index for index, original in enumerate(sorted(chosen))}

    # Spec §5.4, steps 5-6.
    subgraph: Adjacency = [[] for _ in new_id]
    for original, u in new_id.items():
        subgraph[u] = sorted(new_id[v] for v in adjacency[original] if v in new_id)

    # Spec §5.4, step 7. Stats too, as the loader returns them: level B takes
    # the budget B from the subgraph (Spec §5.5).
    return subgraph, GraphStats.from_adjacency(subgraph)


def _parse_edge(line: str, dataset: "SnapGraph") -> Edge:
    match dataset:
        case "bitcoin_alpha":
            # SOURCE,TARGET,RATING,TIME. Rating and time are ignored
            # (Spec §4.2, Bitcoin Alpha).
            u, v, _rating, _time = line.split(",")
        case "facebook":
            u, v = line.split()
        case _:
            raise ValueError(f"unknown dataset {dataset!r}")
    return int(u), int(v)


def _largest_component(neighbors: dict[Vertex, set[Vertex]]) -> set[Vertex]:
    # Spec §4.2, step 4 does not say which component wins a tie. Trying start
    # vertices in sorted order and replacing only on a strictly larger size
    # keeps the one with the smallest original ID.
    largest: set[Vertex] = set()
    seen: set[Vertex] = set()
    for start in sorted(neighbors):
        if start in seen:
            continue
        component = {start}
        stack = [start]
        while stack:
            for v in neighbors[stack.pop()]:
                if v not in component:
                    component.add(v)
                    stack.append(v)
        seen |= component
        if len(component) > len(largest):
            largest = component
    return largest
