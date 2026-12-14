# Question 1: Integer Classification Using Prolog

## Files

- [`integer_classification.pl`](integer_classification.pl) — SWI-Prolog knowledge base, classification rules, user queries, and test suite
- [`output.txt`](output.txt) — Captured execution output for all 15 test integers

## How to Run

### Run the full test suite (non-interactive)
```bash
swipl -q -s integer_classification.pl -g run_tests -t halt
```

### Interactive queries
```bash
swipl -s integer_classification.pl
```
Example queries inside SWI-Prolog:
```prolog
?- classify(49, Classes).
% Classes = [prime_power, semiprime].

?- is_sphenic(30).
% true.

?- members_of(square_free, List).
% List = [7, 15, 30, 42, 66, 70, 77, 105].
```

## How Facts and Rules Work Together (Part e)

1. **Extensional Facts (`integer_num/1`, `prime_factor/3`)**:
   Each test integer $N > 1$ is declared with `integer_num(N)` and its prime factorisation is stored as `prime_factor(N, Prime, Exponent)` tuples (e.g., `prime_factor(12, 2, 2)` and `prime_factor(12, 3, 1)` represent $12 = 2^2 \cdot 3^1$).

2. **Aggregation Helpers (`distinct_prime_count/2`, `total_prime_exponents/2`)**:
   Using `findall/3`, Prolog collects all matching `prime_factor/3` facts for a given `N` to compute $\omega(N)$ (number of distinct prime factors) and $\Omega(N)$ (sum of exponents).

3. **Deductive Classification Rules (`is_prime/1`, `is_prime_power/1`, `is_semiprime/1`, `is_sphenic/1`, `is_square_free/1`)**:
   When a query such as `classify(49, Classes)` is invoked, Prolog uses **backward chaining** (SLD resolution) and **unification**:
   - `classify/2` calls `findall(Class, classify_one(49, Class), Classes)`.
   - `classify_one/2` backtracks across all five classification predicates.
   - `is_prime_power(49)` unifies `49` with `integer_num(49)`, finds 1 distinct prime (`7`) with exponent `2 >= 1`, and succeeds.
   - `is_semiprime(49)` sums exponents to `2`, and succeeds.
   - `is_square_free(49)` uses negation-as-failure (`\+`) to check if any `prime_factor(49, _, E)` has `E > 1`; since `E = 2 > 1` succeeds, `\+` fails.
   - Thus `Classes` unifies with `[prime_power, semiprime]`.
