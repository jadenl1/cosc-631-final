# Question 3: Integer Classification Using Neo4j

## Files

- [`schema_and_data.cypher`](schema_and_data.cypher) — Creates uniqueness constraints, `:Category`, `:Prime`, and `:Integer` nodes, and `[:HAS_FACTOR {exponent}]` relationships for all 15 test integers
- [`classification_queries.cypher`](classification_queries.cypher) — Cypher queries for all 5 classifications, `[:BELONGS_TO]` edge materialization, tabular reports, and subgraph visualization
- [`generate_graph_and_tables.py`](generate_graph_and_tables.py) — Local Python/NetworkX verification script that executes the same property-graph logic and generates [`graph_visualization.png`](graph_visualization.png)
- [`output.txt`](output.txt) — Tabular classification results for all 15 integers
- [`graph_visualization.png`](graph_visualization.png) — Graph visualization of 6 integers (`7, 12, 15, 30, 49, 60`)

## How to Run

### In Neo4j Browser / AuraDB / `cypher-shell`
1. Run [`schema_and_data.cypher`](schema_and_data.cypher) to populate the graph.
2. Run [`classification_queries.cypher`](classification_queries.cypher) to classify integers, materialize `BELONGS_TO` edges, view tabular results, and visualize the subgraph.

### Local Verification & Visualization (Python)
```bash
MPLBACKEND=Agg python3 generate_graph_and_tables.py
```

## How Graph Relationships Support Classification (Part e)

In the Neo4j property graph:
- **Nodes**:
  - `:Integer {value}` represents each test integer.
  - `:Prime {value}` represents each distinct prime factor (`2, 3, 5, 7, 11`).
  - `:Category {name}` represents the five mathematical classes.
- **Relationships**:
  - `(:Integer)-[:HAS_FACTOR {exponent: e}]->(:Prime)` encodes the prime factorisation directly in the graph topology and edge properties.
  - `(:Integer)-[:BELONGS_TO]->(:Category)` links each integer to its derived mathematical categories.

Because every integer's prime factors are outgoing edges from its `:Integer` node, Cypher classifies an integer in a single local neighborhood traversal:
- **Degree of `HAS_FACTOR`** gives $\omega(n)$ (`count(r)`), the number of distinct prime factors.
- **Sum of `r.exponent`** gives $\Omega(n)$ (`sum(r.exponent)`), the total number of prime factors with multiplicity.
- **Max of `r.exponent`** (`max(r.exponent)`) immediately tests square-freeness (`maxExp = 1`).

For example, in [`graph_visualization.png`](graph_visualization.png):
- `30` has 3 `HAS_FACTOR` edges (`2^1`, `3^1`, `5^1`), so `count(r) = 3`, `sum(r.exponent) = 3`, and `max(r.exponent) = 1`, connecting it to **Sphenic** and **Square-Free**.
- `49` has 1 `HAS_FACTOR` edge (`7^2`), so `count(r) = 1` and `sum(r.exponent) = 2`, connecting it to **Prime Power** and **Semiprime**.
- `12` (`2^2 * 3^1`) and `60` (`2^2 * 3^1 * 5^1`) have `max(r.exponent) = 2` and `count(r) >= 2`, so they connect to none of the five categories.
