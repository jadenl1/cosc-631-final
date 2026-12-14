// =============================================================================
// COSC 631 Final Project - Question 3: Neo4j Graph Schema & Data
// =============================================================================

// Clear existing graph (optional for fresh load)
MATCH (n) DETACH DELETE n;

// Constraints for uniqueness
CREATE CONSTRAINT integer_value_unique IF NOT EXISTS
FOR (i:Integer) REQUIRE i.value IS UNIQUE;

CREATE CONSTRAINT prime_value_unique IF NOT EXISTS
FOR (p:Prime) REQUIRE p.value IS UNIQUE;

CREATE CONSTRAINT category_name_unique IF NOT EXISTS
FOR (c:Category) REQUIRE c.name IS UNIQUE;

// -----------------------------------------------------------------------------
// a. Create Category Nodes
// -----------------------------------------------------------------------------
UNWIND ['Prime', 'Prime Power', 'Semiprime', 'Sphenic', 'Square-Free'] AS catName
MERGE (:Category {name: catName});

// -----------------------------------------------------------------------------
// a. Create Prime Nodes
// -----------------------------------------------------------------------------
UNWIND [2, 3, 5, 7, 11] AS pVal
MERGE (:Prime {value: pVal});

// -----------------------------------------------------------------------------
// a & b. Create Integer Nodes and HAS_FACTOR Relationships with Exponents
// -----------------------------------------------------------------------------
UNWIND [
  {n: 7,   factors: [{p: 7, e: 1}]},
  {n: 12,  factors: [{p: 2, e: 2}, {p: 3, e: 1}]},
  {n: 15,  factors: [{p: 3, e: 1}, {p: 5, e: 1}]},
  {n: 16,  factors: [{p: 2, e: 4}]},
  {n: 27,  factors: [{p: 3, e: 3}]},
  {n: 30,  factors: [{p: 2, e: 1}, {p: 3, e: 1}, {p: 5, e: 1}]},
  {n: 36,  factors: [{p: 2, e: 2}, {p: 3, e: 2}]},
  {n: 42,  factors: [{p: 2, e: 1}, {p: 3, e: 1}, {p: 7, e: 1}]},
  {n: 49,  factors: [{p: 7, e: 2}]},
  {n: 60,  factors: [{p: 2, e: 2}, {p: 3, e: 1}, {p: 5, e: 1}]},
  {n: 66,  factors: [{p: 2, e: 1}, {p: 3, e: 1}, {p: 11, e: 1}]},
  {n: 70,  factors: [{p: 2, e: 1}, {p: 5, e: 1}, {p: 7, e: 1}]},
  {n: 77,  factors: [{p: 7, e: 1}, {p: 11, e: 1}]},
  {n: 105, factors: [{p: 3, e: 1}, {p: 5, e: 1}, {p: 7, e: 1}]},
  {n: 121, factors: [{p: 11, e: 2}]}
] AS item
MERGE (i:Integer {value: item.n})
WITH i, item
UNWIND item.factors AS f
MATCH (p:Prime {value: f.p})
MERGE (i)-[:HAS_FACTOR {exponent: f.e}]->(p);
