"""
Bottom-up stratified Datalog evaluator for Question 2.
Reads EDB facts (`num` and `prime_factor`) directly from `integer_classification.dl`,
evaluates the IDB rules via bottom-up fixed-point derivation, and prints the results.
"""

from pathlib import Path
import re


def load_edb(dl_path: Path):
    text = dl_path.read_text()
    nums = {int(m) for m in re.findall(r"num\((\d+)\)\.", text)}
    prime_factors = {
        (int(n), int(p), int(e))
        for n, p, e in re.findall(r"prime_factor\((\d+),\s*(\d+),\s*(\d+)\)\.", text)
    }
    return nums, prime_factors


def evaluate_datalog(nums, prime_factors):
    # Stratum 1: Helper relations (no negation)
    has_exponent_gt1 = {n for (n, _, e) in prime_factors if e > 1}

    has_two_distinct_primes = {
        n
        for (n, p1, _) in prime_factors
        for (n2, p2, _) in prime_factors
        if n == n2 and p1 < p2
    }

    has_three_distinct_primes = {
        n
        for (n, p1, _) in prime_factors
        for (n2, p2, _) in prime_factors
        for (n3, p3, _) in prime_factors
        if n == n2 == n3 and p1 < p2 < p3
    }

    has_four_distinct_primes = {
        n
        for (n, p1, _) in prime_factors
        for (n2, p2, _) in prime_factors
        for (n3, p3, _) in prime_factors
        for (n4, p4, _) in prime_factors
        if n == n2 == n3 == n4 and p1 < p2 < p3 < p4
    }

    # Stratum 2: Core classification IDB relations (stratified negation over Stratum 1)
    is_square_free = {n for n in nums if n not in has_exponent_gt1}

    is_prime_power = {
        n
        for (n, _, e) in prime_factors
        if n in nums and e >= 1 and n not in has_two_distinct_primes
    }

    # Stratum 3: Derived classifications depending on Stratum 2
    is_prime = {
        n for (n, _, e) in prime_factors if n in is_prime_power and e == 1
    }

    is_semiprime = {
        n for (n, _, e) in prime_factors if n in is_prime_power and e == 2
    } | {
        n
        for (n, p1, e1) in prime_factors
        for (n2, p2, e2) in prime_factors
        if n == n2
        and e1 == 1
        and e2 == 1
        and p1 < p2
        and n not in has_three_distinct_primes
        and n not in has_exponent_gt1
    }

    is_sphenic = {
        n
        for (n, p1, e1) in prime_factors
        for (n2, p2, e2) in prime_factors
        for (n3, p3, e3) in prime_factors
        if n == n2 == n3
        and e1 == 1
        and e2 == 1
        and e3 == 1
        and p1 < p2 < p3
        and n not in has_four_distinct_primes
        and n in is_square_free
    }

    return {
        "prime": sorted(is_prime),
        "prime_power": sorted(is_prime_power),
        "semiprime": sorted(is_semiprime),
        "sphenic": sorted(is_sphenic),
        "square_free": sorted(is_square_free),
    }


def main():
    dl_path = Path(__file__).parent / "integer_classification.dl"
    nums, prime_factors = load_edb(dl_path)
    results = evaluate_datalog(nums, prime_factors)

    factors_by_n = {}
    for n, p, e in sorted(prime_factors):
        factors_by_n.setdefault(n, []).append(f"{p}^{e}")

    print("=== Question 2: Datalog Integer Classification Results ===")
    print("  N  | Prime Factorisation       | Derived Classifications")
    print("-----+---------------------------+----------------------------------------")
    for n in sorted(nums):
        fac_str = " * ".join(factors_by_n[n])
        classes = [cls for cls, members in results.items() if n in members]
        print(f"{n:>4} | {fac_str:<25} | {classes}")

    print("\n=== Query Results by Classification ===")
    for cls, members in results.items():
        print(f"is_{cls}(n): {members}")


if __name__ == "__main__":
    main()
