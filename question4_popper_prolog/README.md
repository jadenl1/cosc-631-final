# Question 4: Integer Classification Using Popper Prolog (ILP)

## Files

- [`bk_common.pl`](bk_common.pl) — Shared background knowledge (`integer_num/1`, `prime_factor/3`, `distinct_primes/2`, `total_exponents/2`, `max_exponent/2`, and value constraints)
- [`sphenic/`](sphenic/bias.pl) — Popper task directory (`bias.pl`, `bk.pl`, `exs.pl`) for learning `sphenic(N)`
- [`semiprime/`](semiprime/bias.pl) — Popper task directory (`bias.pl`, `bk.pl`, `exs.pl`) for learning `semiprime(N)`
- [`prime_power/`](prime_power/bias.pl) — Popper task directory (`bias.pl`, `bk.pl`, `exs.pl`) for learning `prime_power(N)`
- [`run_ilp_and_test.pl`](run_ilp_and_test.pl) — SWI-Prolog hypothesis search & unseen-integer evaluation script
- [`output.txt`](output.txt) — Captured learned rules and unseen test evaluation (`9 / 9 passed`)

## How to Run

### Using Popper (if `popper` / `clingo` is installed)
```bash
python3 -m popper sphenic
python3 -m popper semiprime
python3 -m popper prime_power
```

### Using SWI-Prolog ILP Search & Verification
```bash
cd question4_popper_prolog
swipl -q -s run_ilp_and_test.pl -g main -t halt
```

## How Popper Learns vs. Deductive Prolog & Datalog (Part f)

1. **How Popper Learns Rules (Learning from Failures / Generate–Test–Constrain)**:
   - **Generate**: An Answer Set Programming (ASP) solver searches the hypothesis space defined by `bias.pl` (`max_vars`, `max_body`, `head_pred`, `body_pred`, `type`, `direction`) to propose a candidate Prolog program $H$.
   - **Test**: Popper tests $H$ against the background knowledge (`bk.pl`) and positive/negative examples (`exs.pl`) using Prolog.
   - **Constrain**: If $H$ fails to cover a positive example (too specific), Popper adds a *specialisation constraint* pruning all more-specific hypotheses. If $H$ covers a negative example (too general), Popper adds a *generalisation constraint* pruning all more-general hypotheses. This loop repeats until a minimal, consistent hypothesis is found.

2. **Inductive (Popper) vs. Deductive (Prolog & Datalog)**:
   - **Prolog & Datalog (Deductive)**: The human programmer *writes the classification rules* (`is_sphenic`, `is_semiprime`, etc.) and the engine deduces which integers satisfy them from facts.
   - **Popper Prolog (Inductive)**: The human provides *examples* (`pos`/`neg`) and *background knowledge*, and the system **induces the general rules** automatically. Once learned, those induced rules can classify previously unseen integers (`2, 9, 18, 21, 25, 64, 110, 130, 169`) with 100% accuracy.
