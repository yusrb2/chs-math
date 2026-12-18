import "./constants.chs"
import "./core.chs"
import "./exp_log.chs"

# Computes greatest common divisor gcd(|a|, |b|) using Euclidean algorithm.
# @param a First integer
# @param b Second integer
# @return Non-negative GCD, or NaN if inputs are non-finite
# @pure
task gcd(a: NUMBER, b: NUMBER) -> NUMBER:
    if not call is_finite([a]) or not call is_finite([b]):
        return [NAN]
    mut x: NUMBER = call abs(call trunc([a]))
    mut y: NUMBER = call abs(call trunc([b]))
    repeat 128 times:
        break if [y] == 0
        rem: [x] % [y]
        x = [y]
        y = [rem]
    return [x]

# Computes least common multiple lcm(a, b), guarding against overflow.
# @param a First integer
# @param b Second integer
# @return Non-negative LCM, or 0 if either input is 0
# @pure
task lcm(a: NUMBER, b: NUMBER) -> NUMBER:
    if not call is_finite([a]) or not call is_finite([b]):
        return [NAN]
    ax: call abs(call trunc([a]))
    ay: call abs(call trunc([b]))
    if [ax] == 0 or [ay] == 0:
        return 0
    g: call gcd([ax], [ay])
    return ([ax] / [g]) * [ay]

# Returns true if integer n is even.
# @param n Integer value
# @return True if n is even
# @pure
task is_even(n: NUMBER) -> FLAG:
    if not call is_finite([n]):
        return false
    t: call trunc([n])
    if [t] != [n]:
        return false
    return [t] % 2 == 0

# Returns true if integer n is odd.
# @param n Integer value
# @return True if n is odd
# @pure
task is_odd(n: NUMBER) -> FLAG:
    if not call is_finite([n]):
        return false
    t: call trunc([n])
    if [t] != [n]:
        return false
    return [t] % 2 != 0

# Tests primality via 6k +/- 1 trial division.
# @param n Integer candidate
# @return True if n is prime
# @pure
task is_prime(n: NUMBER) -> FLAG:
    if not call is_finite([n]) or [n] < 2:
        return false
    if call trunc([n]) != [n]:
        return false
    if [n] == 2 or [n] == 3:
        return true
    if [n] % 2 == 0 or [n] % 3 == 0:
        return false
    limit: call floor(call sqrt([n]))
    mut d: NUMBER = 5
    repeat [limit] times:
        break if [d] > [limit]
        if [n] % [d] == 0 or [n] % ([d] + 2) == 0:
            return false
        d += 6
    return true

# Finds the smallest prime >= n.
# @param n Starting value
# @return Next prime >= n
# @pure
task next_prime(n: NUMBER) -> NUMBER:
    if not call is_finite([n]):
        return [NAN]
    mut cand: NUMBER = call ceil([n])
    if [cand] <= 2:
        return 2
    if [cand] % 2 == 0:
        cand += 1
    repeat 1000000 times:
        if call is_prime([cand]):
            return [cand]
        cand += 2
    return [NAN]

# Finds the largest prime <= n, or NaN if n < 2.
# @param n Upper bound
# @return Previous prime <= n, or NaN if none
# @pure
task prev_prime(n: NUMBER) -> NUMBER:
    if not call is_finite([n]) or [n] < 2:
        return [NAN]
    mut cand: NUMBER = call floor([n])
    if [cand] == 2:
        return 2
    if [cand] % 2 == 0:
        cand = [cand] - 1
    repeat 1000000 times:
        break if [cand] < 2
        if call is_prime([cand]):
            return [cand]
        cand = [cand] - 2
    return 2

# Computes (a * b) % m without overflowing 53-bit integer precision.
# @param a First operand
# @param b Second operand
# @param m Positive modulus
# @return (a * b) mod m
# @pure
task mul_mod(a: NUMBER, b: NUMBER, m: NUMBER) -> NUMBER:
    if [m] <= 94906265.0:
        return ([a] * [b]) % [m]
    mut res: NUMBER = 0
    mut x: NUMBER = [a] % [m]
    mut y: NUMBER = [b]
    repeat 64 times:
        break if [y] <= 0
        if [y] % 2 == 1:
            res = ([res] + [x]) % [m]
        x = ([x] + [x]) % [m]
        y = call floor([y] * 0.5)
    return [res]

# Computes (base ^ exp_val) % mod_val via binary modular exponentiation.
# @param base Integer base
# @param exp_val Non-negative integer exponent
# @param mod_val Positive integer modulus (> 0)
# @return (base ^ exp_val) mod mod_val, or NaN on invalid domain
# @pure
task mod_pow(base: NUMBER, exp_val: NUMBER, mod_val: NUMBER) -> NUMBER:
    if not call is_finite([base]) or not call is_finite([exp_val]) or not call is_finite([mod_val]):
        return [NAN]
    if [mod_val] <= 0 or [exp_val] < 0:
        return [NAN]
    m: call trunc([mod_val])
    if [m] == 1:
        return 0
    mut b: NUMBER = call trunc([base]) % [m]
    if [b] < 0:
        b = [b] + [m]
    mut e: NUMBER = call trunc([exp_val])
    mut res: NUMBER = 1
    repeat 64 times:
        break if [e] <= 0
        if [e] % 2 == 1:
            res = call mul_mod([res], [b], [m])
        b = call mul_mod([b], [b], [m])
        e = call floor([e] * 0.5)
    return [res]

# Computes the n-th Fibonacci number iteratively in O(n) time (n <= 78 exact in f64).
# @param n Non-negative integer index
# @return F(n), or NaN if n < 0 or n > 78
# @pure
task fibonacci(n: NUMBER) -> NUMBER:
    if not call is_finite([n]) or [n] < 0 or call trunc([n]) != [n] or [n] > 78:
        return [NAN]
    if [n] == 0:
        return 0
    if [n] == 1:
        return 1
    mut a: NUMBER = 0
    mut b: NUMBER = 1
    mut i: NUMBER = 2
    repeat [n] times:
        break if [i] > [n]
        next_v: [a] + [b]
        a = [b]
        b = [next_v]
        i += 1
    return [b]

# Computes the sum of all positive divisors of positive integer n.
# @param n Positive integer
# @return Sum of divisors, or NaN if n < 1
# @pure
task sum_divisors(n: NUMBER) -> NUMBER:
    if not call is_finite([n]) or [n] < 1 or call trunc([n]) != [n]:
        return [NAN]
    if [n] == 1:
        return 1
    limit: call floor(call sqrt([n]))
    mut total: NUMBER = 1 + [n]
    mut d: NUMBER = 2
    repeat [limit] times:
        break if [d] > [limit]
        cur_d: [d]
        d += 1
        skip if [n] % [cur_d] != 0
        other: [n] / [cur_d]
        total += [cur_d]
        if [other] != [cur_d]:
            total += [other]
    return [total]

# Returns true if n is a positive integer power of two.
# @param n Integer candidate
# @return True if n == 2^k for k >= 0
# @pure
task is_power_of_two(n: NUMBER) -> FLAG:
    if not call is_finite([n]) or [n] < 1 or call trunc([n]) != [n]:
        return false
    mut v: NUMBER = [n]
    repeat 64 times:
        break if [v] <= 1
        if [v] % 2 != 0:
            return false
        v = [v] * 0.5
    return [v] == 1
