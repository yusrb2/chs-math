import "../lib/constants.chs"
import "../lib/core.chs"
import "../lib/number_theory.chs"
import "../lib/combinatorics.chs"

test "number theory operations":
    assert call gcd(48, 18) is 6
    assert call gcd(-48, 18) is 6
    assert call lcm(12, 18) is 36
    assert call is_even(42)
    assert call is_odd(-7)
    assert call is_prime(2)
    assert call is_prime(997)
    assert not call is_prime(1)
    assert not call is_prime(1001)
    assert call next_prime(14) is 17
    assert call prev_prime(14) is 13
    assert call mod_pow(2, 10, 1000) is 24
    assert call mod_pow(3, 13, 1000000007) is 1594323
    assert call fibonacci(0) is 0
    assert call fibonacci(10) is 55
    assert call fibonacci(20) is 6765
    assert call sum_divisors(12) is 28
    assert call is_power_of_two(64)
    assert not call is_power_of_two(63)

test "combinatorics operations":
    assert call factorial(0) is 1
    assert call factorial(6) is 720
    assert call permutations(5, 3) is 60
    assert call perm(10, 3) is 720
    assert call combinations(52, 5) is 2598960
    assert call comb(52, 5) is 2598960
    assert call comb(30, 15) is 155117520
    assert call approx_eq(call binomial_pmf(10, 5, 0.5), 0.24609375, 0.000000001)
    assert call approx_eq(call poisson_pmf(3, 2.0), 0.1804470443154836, 0.000000001)
