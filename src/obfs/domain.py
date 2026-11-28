from dataclasses import dataclass
from typing import Literal, Self

# Vertex ID. In a dataset file it is the original ID; after loading it is
# remapped to 0..n-1 (Spec §4.2, step 5).
type Vertex = int

# Undirected edge {u, v}.
type Edge = tuple[Vertex, Vertex]

# adjacency[u] is the sorted list of neighbors of vertex u (Spec §4.2, step 6).
type Adjacency = list[list[Vertex]]

# Number of logical accesses while BFS processes one vertex: one header read
# plus one read per neighbor slot, 1 + deg(u) (Spec §2.1).
type Burst = int


@dataclass(frozen=True)
class GraphStats:
    num_vertices: int
    num_edges: int
    avg_degree: float
    max_degree: int

    @classmethod
    def from_adjacency(cls, adjacency: Adjacency) -> Self:
        # Spec §4.2, step 7.
        degrees = [len(neighbors) for neighbors in adjacency]
        return cls(
            num_vertices=len(adjacency),
            num_edges=sum(degrees) // 2,
            avg_degree=sum(degrees) / len(adjacency),
            max_degree=max(degrees),
        )


@dataclass(frozen=True)
class BfsResult:
    # Spec §4.3 output.
    dist: dict[Vertex, int]
    order: list[Vertex]
    burst_lengths: list[Burst]


# Ordered burst sizes the server sees for one source (Spec §3.2).
type Fingerprint = tuple[Burst, ...]

# Fingerprint -> candidate sources that produce it (Spec §4.13).
type FingerprintDatabase = dict[Fingerprint, list[Vertex]]


@dataclass(frozen=True)
class AttackResult:
    # Spec §4.13, NAPADNI_UPIT output.
    candidates: list[Vertex]
    tie_size: int
    top1_credit: float


@dataclass(frozen=True)
class AttackMetrics:
    # Spec §4.13, IZRAČUNAJ_METRIKE_NAPADA output, as privacy_results reports
    # it (Spec §5.7): top1 is the average top-1 credit over query_count
    # queries, random_baseline is 1/|C| (Spec §3.4).
    query_count: int
    top1: float
    random_baseline: float
    average_tie_size: float
    unique_share: float


# How the graph is stored and read (Spec §1.2).
type Mode = Literal["plaintext", "naive", "mitigated"]


@dataclass(frozen=True)
class CostMetrics:
    # Spec §5.7, cost_results: the cost of one query by the formulas of §5.6.
    logical_accesses: int
    dummy_accesses: int
    dummy_ratio: float
    bytes_per_access: int
    query_bandwidth: int


# ID of a logical ORAM block. HEADER blocks use the vertex ID, SLOT and DUMMY
# blocks follow them (Spec §2.8).
type BlockId = int


# Spec §2.7, HEADER: describes vertex_id and where its slots start.
@dataclass(frozen=True)
class Header:
    vertex_id: Vertex
    degree: int
    first_slot_id: BlockId


# Spec §2.7, SLOT: one directed record owner -> neighbor.
@dataclass(frozen=True)
class Slot:
    owner_id: Vertex
    neighbor_id: Vertex


# Spec §2.7, DUMMY: only adds an access, carries nothing BFS uses.
@dataclass(frozen=True)
class Dummy:
    pass


# Content of a logical block, before it is encoded into a payload.
type Record = Header | Slot | Dummy


# One position in a bucket: a block ID and a fixed-size payload (Spec §4.4).
@dataclass(frozen=True)
class Block:
    block_id: BlockId
    payload: bytes
