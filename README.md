# COSC 631 Final Project — Integer Classification Using Prime Factorisation

This repository contains implementations of Questions 1 through 4 from the COSC 631 Final Project Assignment. Each implementation classifies positive integers greater than 1 according to their prime factorisation into five mathematical classes:

- **Prime**: $n = p^1$ (exactly one prime factor with exponent 1)
- **Prime Power**: $n = p^k$ for some prime $p$ and integer $k \ge 1$ (note: every prime is also a prime power with $k = 1$)
- **Semiprime**: $n = p \cdot q$ where $p, q$ are primes, not necessarily distinct ($\Omega(n) = 2$, i.e., sum of exponents is 2)
- **Sphenic**: $n = p \cdot q \cdot r$ where $p, q, r$ are three distinct primes ($\omega(n) = 3$ and $\Omega(n) = 3$)
- **Square-free**: no prime factor has an exponent greater than 1

## Project Structure

- [`question1_prolog/`](question1_prolog/README.md) — **Question 1**: SWI-Prolog deductive classification system
- [`question2_datalog/`](question2_datalog/README.md) — **Question 2**: Datalog rule-based classification system (Soufflé Datalog + Python Datalog evaluator)
- [`question3_neo4j/`](question3_neo4j/README.md) — **Question 3**: Neo4j Cypher graph database model, queries, and graph visualization
- [`question4_popper_prolog/`](question4_popper_prolog/README.md) — **Question 4**: Popper Prolog Inductive Logic Programming (ILP) system

## Common Test Dataset (15 Integers)

All four implementations use the same 15 suggested test integers so their outputs are directly comparable:

| Integer | Prime Factorisation | Prime | Prime Power | Semiprime | Sphenic | Square-Free |
|--------:|---------------------|:-----:|:-----------:|:---------:|:-------:|:-----------:|
| **7**   | $7^1$               | Yes   | Yes         | No        | No      | Yes         |
| **12**  | $2^2 \cdot 3^1$     | No    | No          | No        | No      | No          |
| **15**  | $3^1 \cdot 5^1$     | No    | No          | Yes       | No      | Yes         |
| **16**  | $2^4$               | No    | Yes         | No        | No      | No          |
| **27**  | $3^3$               | No    | Yes         | No        | No      | No          |
| **30**  | $2^1 \cdot 3^1 \cdot 5^1$ | No | No       | No        | Yes     | Yes         |
| **36**  | $2^2 \cdot 3^2$     | No    | No          | No        | No      | No          |
| **42**  | $2^1 \cdot 3^1 \cdot 7^1$ | No | No       | No        | Yes     | Yes         |
| **49**  | $7^2$               | No    | Yes         | Yes       | No      | No          |
| **60**  | $2^2 \cdot 3^1 \cdot 5^1$ | No | No       | No        | No      | No          |
| **66**  | $2^1 \cdot 3^1 \cdot 11^1$ | No | No      | No        | Yes     | Yes         |
| **70**  | $2^1 \cdot 5^1 \cdot 7^1$ | No | No       | No        | Yes     | Yes         |
| **77**  | $7^1 \cdot 11^1$    | No    | No          | Yes       | No      | Yes         |
| **105** | $3^1 \cdot 5^1 \cdot 7^1$ | No | No       | No        | Yes     | Yes         |
| **121** | $11^2$              | No    | Yes         | Yes       | No      | No          |

### Integers Belonging to Multiple Categories

- **7**: Prime, Prime Power, Square-Free
- **15, 77**: Semiprime, Square-Free
- **30, 42, 66, 70, 105**: Sphenic, Square-Free
- **49, 121**: Prime Power, Semiprime
- **12, 36, 60**: None of the five classes (composite numbers with repeated prime factors and at least two distinct primes)
