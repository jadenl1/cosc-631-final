% =============================================================================
% Popper Prolog Background Knowledge (bk.pl)
% Shared across sphenic, semiprime, and prime_power learning tasks
% =============================================================================

:- dynamic integer_num/1.
:- dynamic prime_factor/3.
:- discontiguous integer_num/1.
:- discontiguous prime_factor/3.

% 15 Common Test Integers
integer_num(7).   prime_factor(7, 7, 1).
integer_num(12).  prime_factor(12, 2, 2).  prime_factor(12, 3, 1).
integer_num(15).  prime_factor(15, 3, 1).  prime_factor(15, 5, 1).
integer_num(16).  prime_factor(16, 2, 4).
integer_num(27).  prime_factor(27, 3, 3).
integer_num(30).  prime_factor(30, 2, 1).  prime_factor(30, 3, 1).  prime_factor(30, 5, 1).
integer_num(36).  prime_factor(36, 2, 2).  prime_factor(36, 3, 2).
integer_num(42).  prime_factor(42, 2, 1).  prime_factor(42, 3, 1).  prime_factor(42, 7, 1).
integer_num(49).  prime_factor(49, 7, 2).
integer_num(60).  prime_factor(60, 2, 2).  prime_factor(60, 3, 1).  prime_factor(60, 5, 1).
integer_num(66).  prime_factor(66, 2, 1).  prime_factor(66, 3, 1).  prime_factor(66, 11, 1).
integer_num(70).  prime_factor(70, 2, 1).  prime_factor(70, 5, 1).  prime_factor(70, 7, 1).
integer_num(77).  prime_factor(77, 7, 1).  prime_factor(77, 11, 1).
integer_num(105). prime_factor(105, 3, 1). prime_factor(105, 5, 1). prime_factor(105, 7, 1).
integer_num(121). prime_factor(121, 11, 2).

% Derived properties of integers from their prime factorisation
distinct_primes(N, C) :-
    integer_num(N),
    findall(P, prime_factor(N, P, _), Ps),
    length(Ps, C).

total_exponents(N, T) :-
    integer_num(N),
    findall(E, prime_factor(N, _, E), Es),
    sum_list(Es, T).

max_exponent(N, M) :-
    integer_num(N),
    findall(E, prime_factor(N, _, E), Es),
    max_list(Es, M).

% Value predicates for Popper hypothesis space
eq_one(1).
eq_two(2).
eq_three(3).
geq_one(X) :- integer(X), X >= 1.
