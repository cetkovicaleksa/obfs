from .domain import CostMetrics, GraphStats, Mode

MODES: tuple[Mode, ...] = ("plaintext", "naive", "mitigated")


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
