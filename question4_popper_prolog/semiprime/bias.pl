% Popper Language Bias for: semiprime(N)
max_vars(4).
max_body(4).
max_clauses(1).

head_pred(semiprime, 1).
body_pred(distinct_primes, 2).
body_pred(total_exponents, 2).
body_pred(max_exponent, 2).
body_pred(eq_one, 1).
body_pred(eq_two, 1).
body_pred(eq_three, 1).
body_pred(geq_one, 1).

type(semiprime, (int,)).
type(distinct_primes, (int, count)).
type(total_exponents, (int, count)).
type(max_exponent, (int, count)).
type(eq_one, (count,)).
type(eq_two, (count,)).
type(eq_three, (count,)).
type(geq_one, (count,)).

direction(semiprime, (in,)).
direction(distinct_primes, (in, out)).
direction(total_exponents, (in, out)).
direction(max_exponent, (in, out)).
direction(eq_one, (in,)).
direction(eq_two, (in,)).
direction(eq_three, (in,)).
direction(geq_one, (in,)).
