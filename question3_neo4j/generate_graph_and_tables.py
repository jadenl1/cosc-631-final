"""
Question 3: Graph Model Verification & Visualization
Models the exact Neo4j property graph (Integer, Prime, Category nodes with
HAS_FACTOR {exponent} and BELONGS_TO relationships), computes the tabular
classification results, and renders graph_visualization.png for 6 integers.
"""

from pathlib import Path
import matplotlib.pyplot as plt
import networkx as nx

DATASET = {
    7:   [(7, 1)],
    12:  [(2, 2), (3, 1)],
    15:  [(3, 1), (5, 1)],
    16:  [(2, 4)],
    27:  [(3, 3)],
    30:  [(2, 1), (3, 1), (5, 1)],
    36:  [(2, 2), (3, 2)],
    42:  [(2, 1), (3, 1), (7, 1)],
    49:  [(7, 2)],
    60:  [(2, 2), (3, 1), (5, 1)],
    66:  [(2, 1), (3, 1), (11, 1)],
    70:  [(2, 1), (5, 1), (7, 1)],
    77:  [(7, 1), (11, 1)],
    105: [(3, 1), (5, 1), (7, 1)],
    121: [(11, 2)],
}

CATEGORIES = ["Prime", "Prime Power", "Semiprime", "Sphenic", "Square-Free"]


def build_graph():
    G = nx.DiGraph()
    for cat in CATEGORIES:
        G.add_node(f"C:{cat}", label=cat, node_type="Category")

    primes = sorted({p for factors in DATASET.values() for p, _ in factors})
    for p in primes:
        G.add_node(f"P:{p}", label=f"p={p}", node_type="Prime")

    for n, factors in DATASET.items():
        i_node = f"I:{n}"
        G.add_node(i_node, label=str(n), node_type="Integer")
        for p, e in factors:
            G.add_edge(i_node, f"P:{p}", rel="HAS_FACTOR", exponent=e)

        # Cypher-equivalent graph aggregation over outgoing HAS_FACTOR edges
        exps = [G[i_node][nbr]["exponent"] for nbr in G.successors(i_node) if G[i_node][nbr]["rel"] == "HAS_FACTOR"]
        omega = len(exps)
        Omega = sum(exps)
        max_exp = max(exps)

        if omega == 1 and Omega == 1:
            G.add_edge(i_node, "C:Prime", rel="BELONGS_TO")
        if omega == 1 and Omega >= 1:
            G.add_edge(i_node, "C:Prime Power", rel="BELONGS_TO")
        if Omega == 2:
            G.add_edge(i_node, "C:Semiprime", rel="BELONGS_TO")
        if omega == 3 and Omega == 3:
            G.add_edge(i_node, "C:Sphenic", rel="BELONGS_TO")
        if max_exp == 1:
            G.add_edge(i_node, "C:Square-Free", rel="BELONGS_TO")

    return G


def format_tables(G):
    lines = []
    lines.append("=== Question 3: Neo4j Graph Classification Results ===")
    lines.append("Integer | Prime Factorisation       | Classifications")
    lines.append("--------+---------------------------+------------------------------------------")
    for n in sorted(DATASET):
        i_node = f"I:{n}"
        facs = [
            f"{nbr.split(':')[1]}^{G[i_node][nbr]['exponent']}"
            for nbr in sorted(G.successors(i_node), key=lambda x: int(x.split(':')[1]) if x.startswith('P:') else 9999)
            if G[i_node][nbr]["rel"] == "HAS_FACTOR"
        ]
        cats = [
            nbr.split(":")[1]
            for nbr in G.successors(i_node)
            if G[i_node][nbr]["rel"] == "BELONGS_TO"
        ]
        cats_ordered = [c for c in CATEGORIES if c in cats]
        lines.append(f"{n:>7} | {' * '.join(facs):<25} | {cats_ordered}")

    lines.append("\n=== Tabular Summary by Category ===")
    lines.append("Classification | Integers")
    lines.append("---------------+--------------------------------------------------")
    for cat in CATEGORIES:
        c_node = f"C:{cat}"
        members = sorted(int(u.split(":")[1]) for u in G.predecessors(c_node))
        lines.append(f"{cat:<14} | {members}")
    return "\n".join(lines)


def render_visualization(G, out_path: Path):
    selected_ints = [7, 12, 15, 30, 49, 60]
    keep_nodes = {f"I:{n}" for n in selected_ints}
    for n in selected_ints:
        for nbr in G.successors(f"I:{n}"):
            keep_nodes.add(nbr)

    sub = G.subgraph(keep_nodes).copy()

    # Layered layout: Primes (left), Integers (center), Categories (right)
    pos = {}
    primes = sorted([n for n in sub if sub.nodes[n]["node_type"] == "Prime"], key=lambda x: int(x.split(":")[1]))
    ints = sorted([n for n in sub if sub.nodes[n]["node_type"] == "Integer"], key=lambda x: int(x.split(":")[1]))
    cats = [f"C:{c}" for c in CATEGORIES if f"C:{c}" in sub]

    for idx, node in enumerate(primes):
        pos[node] = (0.0, (len(primes) - 1) / 2 - idx)
    for idx, node in enumerate(ints):
        pos[node] = (1.5, (len(ints) - 1) / 2 - idx * 0.9)
    for idx, node in enumerate(cats):
        pos[node] = (3.0, (len(cats) - 1) / 2 - idx * 1.1)

    fig, ax = plt.subplots(figsize=(13, 8))
    color_map = {"Prime": "#4C78A8", "Integer": "#F58518", "Category": "#54A24B"}
    node_colors = [color_map[sub.nodes[n]["node_type"]] for n in sub.nodes]
    node_sizes = [1800 if sub.nodes[n]["node_type"] != "Category" else 2600 for n in sub.nodes]

    nx.draw_networkx_nodes(sub, pos, node_color=node_colors, node_size=node_sizes, alpha=0.92, ax=ax)
    labels = {n: sub.nodes[n]["label"] for n in sub.nodes}
    nx.draw_networkx_labels(sub, pos, labels=labels, font_size=9, font_weight="bold", font_color="white", ax=ax)

    factor_edges = [(u, v) for u, v, d in sub.edges(data=True) if d["rel"] == "HAS_FACTOR"]
    belongs_edges = [(u, v) for u, v, d in sub.edges(data=True) if d["rel"] == "BELONGS_TO"]

    nx.draw_networkx_edges(sub, pos, edgelist=factor_edges, edge_color="#333333", arrows=True, arrowsize=14, width=1.6, ax=ax)
    nx.draw_networkx_edges(sub, pos, edgelist=belongs_edges, edge_color="#54A24B", style="dashed", arrows=True, arrowsize=14, width=1.6, ax=ax)

    edge_labels = {(u, v): f"exp={d['exponent']}" for u, v, d in sub.edges(data=True) if d["rel"] == "HAS_FACTOR"}
    nx.draw_networkx_edge_labels(sub, pos, edge_labels=edge_labels, font_size=8, label_pos=0.35, ax=ax)

    ax.set_title("Neo4j Property Graph Visualization: Prime Factors & Classifications (6 Integers)", fontsize=13, fontweight="bold")
    ax.text(0.0, -3.2, "Prime (:Prime)", ha="center", fontsize=10, fontweight="bold", color="#4C78A8")
    ax.text(1.5, -3.2, "Integer (:Integer)", ha="center", fontsize=10, fontweight="bold", color="#F58518")
    ax.text(3.0, -3.2, "Category (:Category)", ha="center", fontsize=10, fontweight="bold", color="#54A24B")
    ax.axis("off")
    plt.tight_layout()
    plt.savefig(out_path, dpi=180)
    plt.close()


def main():
    G = build_graph()
    table_text = format_tables(G)
    print(table_text)

    out_dir = Path(__file__).parent
    (out_dir / "output.txt").write_text(table_text + "\n")
    render_visualization(G, out_dir / "graph_visualization.png")
    print(f"\nSaved visualization to {out_dir / 'graph_visualization.png'}")


if __name__ == "__main__":
    main()
