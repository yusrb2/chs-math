import "./constants.chs"
import "./core.chs"
import "./exp_log.chs"

# Computes n! for integer 0 <= n <= 170. Returns NaN for negative/non-integer, +Inf for n > 170.
# @param n Non-negative integer
# @return n!
# @pure
task factorial(n: NUMBER) -> NUMBER:
    if not call is_finite([n]) or [n] < 0 or call trunc([n]) != [n]:
        return [NAN]
    if [n] > 170:
        return [POS_INF]
    mut res: NUMBER = 1.0
    mut i: NUMBER = 2
    repeat [n] times:
        break if [i] > [n]
        res = [res] * [i]
        i += 1
    return [res]

# Computes k-permutations of n (nPk). Returns 0 if k > n, NaN on invalid inputs.
# @param n Total items (>= 0)
# @param k Chosen items (>= 0)
# @return nPk
# @pure
task permutations(n: NUMBER, k: NUMBER) -> NUMBER:
    if not call is_finite([n]) or not call is_finite([k]) or [n] < 0 or [k] < 0:
        return [NAN]
    if call trunc([n]) != [n] or call trunc([k]) != [k]:
        return [NAN]
    if [k] > [n]:
        return 0
    mut res: NUMBER = 1.0
    mut i: NUMBER = 0
    repeat [k] times:
        res = [res] * ([n] - [i])
        if call is_inf([res]):
            return [POS_INF]
        i += 1
    return [res]

# Python math-style alias for permutations(n, k).
# @param n Total items (>= 0)
# @param k Chosen items (>= 0)
# @return nPk
# @pure
task perm(n: NUMBER, k: NUMBER) -> NUMBER:
    return call permutations([n], [k])
# @param n Total items (>= 0)
# @param k Chosen items (>= 0)
# @return nCk
# @pure
task combinations(n: NUMBER, k: NUMBER) -> NUMBER:
    if not call is_finite([n]) or not call is_finite([k]) or [n] < 0 or [k] < 0:
        return [NAN]
    if call trunc([n]) != [n] or call trunc([k]) != [k]:
        return [NAN]
    if [k] > [n]:
        return 0
    mut kk: NUMBER = [k]
    if [kk] > [n] - [kk]:
        kk = [n] - [kk]
    if [kk] == 0:
        return 1
    mut res: NUMBER = 1.0
    mut i: NUMBER = 1
    repeat [kk] times:
        res = ([res] * ([n] - [kk] + [i])) / [i]
        i += 1
    return call round([res])

# Python math-style alias for combinations(n, k).
# @param n Total items (>= 0)
# @param k Chosen items (>= 0)
# @return nCk
# @pure
task comb(n: NUMBER, k: NUMBER) -> NUMBER:
    return call combinations([n], [k])
# @param n Number of trials (>= 0)
# @param k Number of successes (0 <= k <= n)
# @param p Success probability in [0, 1]
# @return Binomial PMF
# @pure
task binomial_pmf(n: NUMBER, k: NUMBER, p: NUMBER) -> NUMBER:
    if not call is_finite([n]) or not call is_finite([k]) or not call is_finite([p]):
        return [NAN]
    if [n] < 0 or [k] < 0 or [p] < 0 or [p] > 1:
        return [NAN]
    if [k] > [n]:
        return 0
    c: call combinations([n], [k])
    if [p] == 0:
        if [k] == 0:
            return 1
        return 0
    if [p] == 1:
        if [k] == [n]:
            return 1
        return 0
    return [c] * call pow([p], [k]) * call pow(1.0 - [p], [n] - [k])

# Computes Poisson probability mass function P(X = k) for rate lambda > 0.
# @param k Event count (>= 0)
# @param lambda Expected rate (> 0)
# @return Poisson PMF
# @pure
task poisson_pmf(k: NUMBER, lambda: NUMBER) -> NUMBER:
    if not call is_finite([k]) or not call is_finite([lambda]) or [k] < 0 or [lambda] < 0:
        return [NAN]
    if call trunc([k]) != [k]:
        return [NAN]
    if [lambda] == 0:
        if [k] == 0:
            return 1
        return 0
    if [k] > 170:
        log_p: [k] * call ln([lambda]) - [lambda] - ([k] * call ln([k]) - [k])
        return call exp([log_p])
    return (call pow([lambda], [k]) * call exp(-[lambda])) / call factorial([k])
