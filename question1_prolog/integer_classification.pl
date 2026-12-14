% =============================================================================
% COSC 631 Final Project - Question 1: Integer Classification Using Prolog
% =============================================================================
% Run interactively: swipl -s integer_classification.pl
% Run all tests:     swipl -q -s integer_classification.pl -g run_tests -t halt
% =============================================================================

:- discontiguous integer_num/1.
:- discontiguous prime_factor/3.

% -----------------------------------------------------------------------------
% a. Prime Factorisation Facts for the 15 Common Test Integers (> 1)
%    prime_factor(Integer, Prime, Exponent).
% -----------------------------------------------------------------------------

% 7 = 7^1
integer_num(7).
prime_factor(7, 7, 1).

% 12 = 2^2 * 3^1
integer_num(12).
prime_factor(12, 2, 2).
prime_factor(12, 3, 1).

% 15 = 3^1 * 5^1
integer_num(15).
prime_factor(15, 3, 1).
prime_factor(15, 5, 1).

% 16 = 2^4
integer_num(16).
prime_factor(16, 2, 4).

% 27 = 3^3
integer_num(27).
prime_factor(27, 3, 3).

% 30 = 2^1 * 3^1 * 5^1
integer_num(30).
prime_factor(30, 2, 1).
prime_factor(30, 3, 1).
prime_factor(30, 5, 1).

% 36 = 2^2 * 3^2
integer_num(36).
prime_factor(36, 2, 2).
prime_factor(36, 3, 2).

% 42 = 2^1 * 3^1 * 7^1
integer_num(42).
prime_factor(42, 2, 1).
prime_factor(42, 3, 1).
prime_factor(42, 7, 1).

% 49 = 7^2
integer_num(49).
prime_factor(49, 7, 2).

% 60 = 2^2 * 3^1 * 5^1
integer_num(60).
prime_factor(60, 2, 2).
prime_factor(60, 3, 1).
prime_factor(60, 5, 1).

% 66 = 2^1 * 3^1 * 11^1
integer_num(66).
prime_factor(66, 2, 1).
prime_factor(66, 3, 1).
prime_factor(66, 11, 1).

% 70 = 2^1 * 5^1 * 7^1
integer_num(70).
prime_factor(70, 2, 1).
prime_factor(70, 5, 1).
prime_factor(70, 7, 1).

% 77 = 7^1 * 11^1
integer_num(77).
prime_factor(77, 7, 1).
prime_factor(77, 11, 1).

% 105 = 3^1 * 5^1 * 7^1
integer_num(105).
prime_factor(105, 3, 1).
prime_factor(105, 5, 1).
prime_factor(105, 7, 1).

% 121 = 11^2
integer_num(121).
prime_factor(121, 11, 2).

% -----------------------------------------------------------------------------
% Helper Predicates
% -----------------------------------------------------------------------------

% factor_list(N, Factors): list of P-E pairs for integer N
factor_list(N, Factors) :-
    integer_num(N),
    findall(P-E, prime_factor(N, P, E), Factors).

% distinct_prime_count(N, Count): omega(N) - number of distinct prime factors
distinct_prime_count(N, Count) :-
    factor_list(N, Factors),
    length(Factors, Count).

% total_prime_exponents(N, Total): Omega(N) - sum of exponents in prime factorisation
total_prime_exponents(N, Total) :-
    integer_num(N),
    findall(E, prime_factor(N, _, E), Exponents),
    sum_list(Exponents, Total).

% -----------------------------------------------------------------------------
% b. Classification Rules
% -----------------------------------------------------------------------------

% Prime: exactly one distinct prime factor with exponent 1
is_prime(N) :-
    integer_num(N),
    N > 1,
    distinct_prime_count(N, 1),
    prime_factor(N, _, 1).

% Prime power: n = p^k for a single prime p and exponent k >= 1
is_prime_power(N) :-
    integer_num(N),
    N > 1,
    distinct_prime_count(N, 1),
    prime_factor(N, _, K),
    K >= 1.

% Semiprime: product of two primes (not necessarily distinct), so sum of exponents = 2
is_semiprime(N) :-
    integer_num(N),
    N > 1,
    total_prime_exponents(N, 2).

% Sphenic: product of three distinct primes (3 distinct primes, total exponents = 3)
is_sphenic(N) :-
    integer_num(N),
    N > 1,
    distinct_prime_count(N, 3),
    total_prime_exponents(N, 3).

% Square-free: no prime factor has an exponent greater than 1
is_square_free(N) :-
    integer_num(N),
    N > 1,
    \+ (prime_factor(N, _, E), E > 1).

% -----------------------------------------------------------------------------
% c. User Classification Queries
% -----------------------------------------------------------------------------

% classify_one(N, ClassName): true if N belongs to ClassName
classify_one(N, prime)       :- is_prime(N).
classify_one(N, prime_power) :- is_prime_power(N).
classify_one(N, semiprime)   :- is_semiprime(N).
classify_one(N, sphenic)     :- is_sphenic(N).
classify_one(N, square_free) :- is_square_free(N).

% classify(N, Classes): returns all classifications for integer N
classify(N, Classes) :-
    integer_num(N),
    findall(Class, classify_one(N, Class), Classes).

% members_of(Class, Integers): returns all test integers in a given class
members_of(Class, Integers) :-
    findall(N, classify_one(N, Class), Integers).

% -----------------------------------------------------------------------------
% d. Test Runner for All 15 Integers
% -----------------------------------------------------------------------------

print_factorisation(N) :-
    factor_list(N, Factors),
    format_factors(Factors, Str),
    write(Str).

format_factors([P-E], Str) :-
    format(atom(Str), '~w^~w', [P, E]).
format_factors([P-E|Rest], Str) :-
    Rest \= [],
    format_factors(Rest, RestStr),
    format(atom(Str), '~w^~w * ~w', [P, E, RestStr]).

print_classification(N) :-
    classify(N, Classes),
    format('~|~t~w~4+ | ', [N]),
    print_factorisation(N),
    format('~t~30| | ~w~n', [Classes]).

run_tests :-
    writeln('=== Question 1: Prolog Integer Classification Results ==='),
    writeln('  N  | Prime Factorisation       | Classifications'),
    writeln('-----+---------------------------+----------------------------------------'),
    forall(integer_num(N), print_classification(N)),
    nl,
    writeln('=== Summary by Classification ==='),
    forall(
        member(C, [prime, prime_power, semiprime, sphenic, square_free]),
        (
            members_of(C, Ms),
            format('~w: ~w~n', [C, Ms])
        )
    ).
