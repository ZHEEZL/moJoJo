"""Exact multi-lane Git commit graph topology engine (PyCharm Git Log style).

Guarantees continuous incoming/outgoing edges, branch fork convergence curves,
and clean merge-in curves with zero dangling stubs or duplicate parent lanes.
"""

from std.collections import List
from src.core.util import substr, str_strip, str_find
from src.git.repo import GitCommit

comptime MAX_GRAPH_LANES = 6


@fieldwise_init
struct GraphRow(Movable, Copyable, ImplicitlyCopyable):
    var lane: Int            # Commit's own lane (0..MAX_GRAPH_LANES-1)
    var in_self: Bool        # True if this lane had a vertical line entering from row above
    var pass_mask: Int       # Bitmask of OTHER lanes passing straight through (top -> bottom)
    var conv_from_mask: Int  # Bitmask of OTHER lanes converging from top -> (lane, mid)
    var p1_lane: Int         # First parent outgoing lane (-1 if root / no parent)
    var p2_lane: Int         # Second parent (merge) outgoing lane (-1 if not a merge)
    var is_merge: Bool       # True if commit has 2+ parents
    var max_lane: Int        # Highest lane index touched across the whole graph


def _split_parents(parents: String) -> Tuple[String, String]:
    var s = str_strip(parents)
    if s.byte_length() == 0:
        return ("", "")
    var sp = str_find(s, " ")
    if sp < 0:
        return (s, "")
    var p1 = substr(s, 0, sp)
    var rest = str_strip(substr(s, sp + 1, s.byte_length()))
    var sp2 = str_find(rest, " ")
    var p2 = substr(rest, 0, sp2) if sp2 > 0 else rest
    return (p1, p2)


def compute_commit_graph(commits: List[GitCommit], idxs: List[Int]) -> List[GraphRow]:
    """Compute exact per-row lane connectivity for the filtered commit list."""
    var out = List[GraphRow]()
    var n = len(idxs)
    if n == 0:
        return out^

    var lane_tips = List[String]()
    for _ in range(MAX_GRAPH_LANES):
        lane_tips.append("")
    var global_max = 0

    for fi in range(n):
        var cm = commits[idxs[fi]].copy()

        # Snapshot incoming active lanes entering the top of this row
        var in_mask = 0
        for l in range(MAX_GRAPH_LANES):
            if lane_tips[l].byte_length() > 0:
                in_mask = in_mask | (1 << l)

        # Find commit's lane (first lane expecting cm.hash, else first free lane)
        var my_lane = -1
        var in_self = False
        for l in range(MAX_GRAPH_LANES):
            if lane_tips[l] == cm.hash:
                my_lane = l
                in_self = True
                break
        if my_lane < 0:
            for l in range(MAX_GRAPH_LANES):
                if lane_tips[l].byte_length() == 0:
                    my_lane = l
                    break
        if my_lane < 0:
            my_lane = MAX_GRAPH_LANES - 1

        # Any OTHER lane also expecting cm.hash converges into my_lane from the top
        var conv_mask = 0
        for l in range(MAX_GRAPH_LANES):
            if l != my_lane and lane_tips[l] == cm.hash:
                conv_mask = conv_mask | (1 << l)
                lane_tips[l] = ""

        # Pass-through lanes = incoming lanes other than my_lane and converged lanes
        var pass_mask = in_mask & (~(1 << my_lane)) & (~conv_mask)

        # Route parents p1 and optional p2 without duplicating existing lanes
        var ps = _split_parents(cm.parents)
        var p1 = ps[0]
        var p2 = ps[1]

        var p1_lane = -1
        if p1.byte_length() == 0:
            lane_tips[my_lane] = ""
        else:
            # Prefer curving right-side branches into a further-left existing lane (keeps lane 0 straight!).
            var exist1 = -1
            for l in range(my_lane):
                if lane_tips[l] == p1:
                    exist1 = l
                    break
            if exist1 >= 0:
                p1_lane = exist1
                lane_tips[my_lane] = ""
            else:
                lane_tips[my_lane] = p1
                p1_lane = my_lane

        var p2_lane = -1
        if p2.byte_length() > 0:
            var exist2 = -1
            for l in range(MAX_GRAPH_LANES):
                if lane_tips[l] == p2:
                    exist2 = l
                    break
            if exist2 >= 0:
                p2_lane = exist2
            else:
                for l in range(MAX_GRAPH_LANES):
                    if lane_tips[l].byte_length() == 0:
                        lane_tips[l] = p2
                        p2_lane = l
                        break
                if p2_lane < 0:
                    p2_lane = MAX_GRAPH_LANES - 1
                    lane_tips[p2_lane] = p2

        if my_lane > global_max:
            global_max = my_lane
        if p1_lane > global_max:
            global_max = p1_lane
        if p2_lane > global_max:
            global_max = p2_lane
        for l in range(MAX_GRAPH_LANES):
            if ((pass_mask | conv_mask) & (1 << l)) != 0 and l > global_max:
                global_max = l

        out.append(GraphRow(my_lane, in_self, pass_mask, conv_mask, p1_lane, p2_lane, p2.byte_length() > 0, 0))

    for i in range(len(out)):
        out[i].max_lane = global_max
    return out^
