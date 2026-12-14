# Question 2: Integer Classification Using Datalog

## Files

- [`integer_classification.dl`](integer_classification.dl) — Soufflé-compatible Datalog program with EDB relations, stratified IDB rules, and output queries
- [`run_datalog.py`](run_datalog.py) — Python bottom-up stratified Datalog evaluator that parses [`integer_classification.dl`](integer_classification.dl) and runs the rules
- [`output.txt`](output.txt) — Captured execution output for all 15 test integers

## How to Run

### Using Soufflé Datalog (if installed)
```bash
souffle -D - integer_classification.dl
```

### Using the included Python Datalog evaluator
```bash
python3 run_datalog.py
```

## Storing Facts vs. Deriving Classifications (Part e)

In Datalog, relations are divided into two distinct layers:

1. **Extensional Database (EDB — Stored Facts)**:
   `num(n)` and `prime_factor(n, p, e)` are base facts stored explicitly in the database. They represent raw, ground observations (e.g., `prime_factor(49, 7, 2)`). Storing classifications as EDB facts would be redundant, error-prone, and would require manually updating every category whenever a new integer is added.

2. **Intensional Database (IDB — Derived Relations)**:
   `is_prime(n)`, `is_prime_power(n)`, `is_semiprime(n)`, `is_sphenic(n)`, and `is_square_free(n)` are **not stored**; they are **derived** declaratively via bottom-up fixed-point evaluation of stratified Datalog rules:
   - **Stratum 1** computes helper predicates (`has_exponent_gt1`, `has_two_distinct_primes`, etc.) directly from EDB facts.
   - **Stratum 2** applies stratified negation (`!`) over Stratum 1 to derive `is_square_free` and `is_prime_power`.
   - **Stratum 3** composes Stratum 2 relations to derive `is_prime`, `is_semiprime`, and `is_sphenic`.

   Because IDB relations are computed from rules, adding a new integer's `num` and `prime_factor` facts automatically derives all of its mathematical classifications without modifying any rules or storing redundant labels.
