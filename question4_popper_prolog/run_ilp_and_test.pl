% =============================================================================
% COSC 631 Final Project - Question 4: Popper-Style ILP Search & Evaluation
% =============================================================================
% Run: swipl -q -s run_ilp_and_test.pl -g main -t halt
% =============================================================================

:- ['bk_common.pl'].

% -----------------------------------------------------------------------------
% Examples (from sphenic/exs.pl, semiprime/exs.pl, prime_power/exs.pl)
% -----------------------------------------------------------------------------
task_examples(sphenic,
    [30, 42, 66, 70, 105],
    [7, 12, 15, 16, 27, 36, 49, 60, 77, 121]).

task_examples(semiprime,
    [15, 49, 77, 121],
    [7, 12, 16, 27, 30, 36, 42, 60, 66, 70, 105]).

task_examples(prime_power,
    [7, 16, 27, 49, 121],
    [12, 15, 30, 36, 42, 60, 66, 70, 77, 105]).

% -----------------------------------------------------------------------------
% Hypothesis Space (matching bias.pl: length 1 to 2 feature constraints)
% Each literal is feature(FeaturePred, ConstraintPred)
% -----------------------------------------------------------------------------
feature_pred(distinct_primes).
feature_pred(total_exponents).
feature_pred(max_exponent).

constraint_pred(eq_one).
constraint_pred(eq_two).
constraint_pred(eq_three).
constraint_pred(geq_one).

single_condition(cond(F, C)) :-
    feature_pred(F),
    constraint_pred(C).

candidate_hypothesis([C1]) :-
    single_condition(C1).
candidate_hypothesis([C1, C2]) :-
    single_condition(C1),
    single_condition(C2),
    C1 @< C2.

eval_cond(N, cond(F, C)) :-
    call(F, N, Val),
    call(C, Val).

eval_hypothesis(N, Conds) :-
    forall(member(C, Conds), eval_cond(N, C)).

consistent_hypothesis(Pos, Neg, Conds) :-
    forall(member(P, Pos), eval_hypothesis(P, Conds)),
    forall(member(N, Neg), \+ eval_hypothesis(N, Conds)).

learn_rule(Task, LearnedConds) :-
    task_examples(Task, Pos, Neg),
    once((
        candidate_hypothesis(LearnedConds),
        consistent_hypothesis(Pos, Neg, LearnedConds)
    )).

format_cond(Idx, cond(F, C), Str) :-
    format(atom(Str), '~w(N, V~w), ~w(V~w)', [F, Idx, C, Idx]).

print_learned_rule(Task, Conds) :-
    length(Conds, Len),
    numlist(1, Len, Indices),
    maplist(format_cond, Indices, Conds, Strs),
    atomic_list_concat(Strs, ', ', BodyStr),
    format('~w(N) :- ~w.~n', [Task, BodyStr]).

% -----------------------------------------------------------------------------
% Unseen Test Integers (Part e)
% -----------------------------------------------------------------------------
% 2   = 2^1              -> prime_power
% 9   = 3^2              -> prime_power, semiprime
% 18  = 2^1 * 3^2        -> (none)
% 21  = 3^1 * 7^1        -> semiprime
% 25  = 5^2              -> prime_power, semiprime
% 64  = 2^6              -> prime_power
% 110 = 2^1 * 5^1 * 11^1 -> sphenic
% 130 = 2^1 * 5^1 * 13^1 -> sphenic
% 169 = 13^2             -> prime_power, semiprime

unseen_fact(2,   [(2, 1)]).
unseen_fact(9,   [(3, 2)]).
unseen_fact(18,  [(2, 1), (3, 2)]).
unseen_fact(21,  [(3, 1), (7, 1)]).
unseen_fact(25,  [(5, 2)]).
unseen_fact(64,  [(2, 6)]).
unseen_fact(110, [(2, 1), (5, 1), (11, 1)]).
unseen_fact(130, [(2, 1), (5, 1), (13, 1)]).
unseen_fact(169, [(13, 2)]).

expected_unseen(2,   [prime_power]).
expected_unseen(9,   [semiprime, prime_power]).
expected_unseen(18,  []).
expected_unseen(21,  [semiprime]).
expected_unseen(25,  [semiprime, prime_power]).
expected_unseen(64,  [prime_power]).
expected_unseen(110, [sphenic]).
expected_unseen(130, [sphenic]).
expected_unseen(169, [semiprime, prime_power]).

assert_unseen_facts :-
    forall(
        unseen_fact(N, Factors),
        (
            assertz(integer_num(N)),
            forall(member((P, E), Factors), assertz(prime_factor(N, P, E)))
        )
    ).

predict_classes(N, Rules, Predicted) :-
    findall(Task, (member(Task-Conds, Rules), eval_hypothesis(N, Conds)), Predicted).

main :-
    writeln('=== Question 4: Popper Prolog ILP Learning & Evaluation ==='),
    nl,
    writeln('--- d. Learned Classification Rules ---'),
    findall(Task-Conds, (
        member(Task, [sphenic, semiprime, prime_power]),
        learn_rule(Task, Conds),
        print_learned_rule(Task, Conds)
    ), LearnedRules),
    nl,
    writeln('--- e. Testing Learned Rules on Unseen Integers ---'),
    assert_unseen_facts,
    writeln('  N  | Expected                 | Predicted                | Match'),
    writeln('-----+--------------------------+--------------------------+------'),
    findall(Match, (
        expected_unseen(N, Expected),
        predict_classes(N, LearnedRules, Predicted),
        (Expected == Predicted -> Match = pass ; Match = fail),
        format('~|~t~w~4+ | ~w~t~32| | ~w~t~59| | ~w~n', [N, Expected, Predicted, Match])
    ), Matches),
    include(==(pass), Matches, Passes),
    length(Matches, Total),
    length(Passes, PassCount),
    nl,
    format('Unseen Test Accuracy: ~w / ~w passed.~n', [PassCount, Total]).
