// =============================================================================
// COSC 631 Final Project - Question 3: Cypher Classification & Visualization Queries
// =============================================================================

// -----------------------------------------------------------------------------
// c. Cypher Queries to Identify Each Classification
// -----------------------------------------------------------------------------

// 1. Prime numbers: 1 distinct prime factor with exponent 1
MATCH (i:Integer)-[r:HAS_FACTOR]->(:Prime)
WITH i, count(r) AS distinctPrimes, sum(r.exponent) AS totalExp
WHERE distinctPrimes = 1 AND totalExp = 1
RETURN i.value AS PrimeInteger ORDER BY PrimeInteger;

// 2. Prime power numbers: 1 distinct prime factor with exponent >= 1
MATCH (i:Integer)-[r:HAS_FACTOR]->(:Prime)
WITH i, count(r) AS distinctPrimes, sum(r.exponent) AS totalExp
WHERE distinctPrimes = 1 AND totalExp >= 1
RETURN i.value AS PrimePowerInteger ORDER BY PrimePowerInteger;

// 3. Semiprime numbers: sum of exponents = 2
MATCH (i:Integer)-[r:HAS_FACTOR]->(:Prime)
WITH i, sum(r.exponent) AS totalExp
WHERE totalExp = 2
RETURN i.value AS SemiprimeInteger ORDER BY SemiprimeInteger;

// 4. Sphenic numbers: 3 distinct prime factors and sum of exponents = 3
MATCH (i:Integer)-[r:HAS_FACTOR]->(:Prime)
WITH i, count(r) AS distinctPrimes, sum(r.exponent) AS totalExp
WHERE distinctPrimes = 3 AND totalExp = 3
RETURN i.value AS SphenicInteger ORDER BY SphenicInteger;

// 5. Square-free numbers: maximum exponent across all prime factors is 1
MATCH (i:Integer)-[r:HAS_FACTOR]->(:Prime)
WITH i, max(r.exponent) AS maxExp
WHERE maxExp = 1
RETURN i.value AS SquareFreeInteger ORDER BY SquareFreeInteger;

// -----------------------------------------------------------------------------
// Link Integers to Category Nodes via BELONGS_TO Relationships
// -----------------------------------------------------------------------------

MATCH (i:Integer)-[r:HAS_FACTOR]->(:Prime)
WITH i, count(r) AS omega, sum(r.exponent) AS Omega, max(r.exponent) AS maxExp
FOREACH (_ IN CASE WHEN omega = 1 AND Omega = 1 THEN [1] ELSE [] END |
  MERGE (c:Category {name: 'Prime'})
  MERGE (i)-[:BELONGS_TO]->(c)
)
FOREACH (_ IN CASE WHEN omega = 1 AND Omega >= 1 THEN [1] ELSE [] END |
  MERGE (c:Category {name: 'Prime Power'})
  MERGE (i)-[:BELONGS_TO]->(c)
)
FOREACH (_ IN CASE WHEN Omega = 2 THEN [1] ELSE [] END |
  MERGE (c:Category {name: 'Semiprime'})
  MERGE (i)-[:BELONGS_TO]->(c)
)
FOREACH (_ IN CASE WHEN omega = 3 AND Omega = 3 THEN [1] ELSE [] END |
  MERGE (c:Category {name: 'Sphenic'})
  MERGE (i)-[:BELONGS_TO]->(c)
)
FOREACH (_ IN CASE WHEN maxExp = 1 THEN [1] ELSE [] END |
  MERGE (c:Category {name: 'Square-Free'})
  MERGE (i)-[:BELONGS_TO]->(c)
);

// -----------------------------------------------------------------------------
// d. Tabular Output Queries
// -----------------------------------------------------------------------------

// Table 1: All 15 integers with their prime factorisation and classifications
MATCH (i:Integer)-[r:HAS_FACTOR]->(p:Prime)
WITH i, collect(toString(p.value) + '^' + toString(r.exponent)) AS factorisation
OPTIONAL MATCH (i)-[:BELONGS_TO]->(c:Category)
RETURN i.value AS Integer,
       factorisation AS PrimeFactorisation,
       collect(c.name) AS Classifications
ORDER BY Integer;

// Table 2: All integers grouped by classification category
MATCH (c:Category)<-[:BELONGS_TO]-(i:Integer)
WITH c, i ORDER BY i.value
RETURN c.name AS Classification,
       collect(i.value) AS Integers
ORDER BY Classification;

// -----------------------------------------------------------------------------
// e. Graph Visualization Query (6 Selected Integers: 7, 12, 15, 30, 49, 60)
// -----------------------------------------------------------------------------
MATCH (i:Integer)-[r:HAS_FACTOR]->(p:Prime)
WHERE i.value IN [7, 12, 15, 30, 49, 60]
OPTIONAL MATCH (i)-[b:BELONGS_TO]->(c:Category)
RETURN i, r, p, b, c;
