import "./constants.chs"
import "./core.chs"
import "./exp_log.chs"

# Computes the sum of all elements in xs. Returns 0 for an empty list.
# @param xs Input list of numbers
# @return Sum of elements
# @pure
task sum(xs: LIST<NUMBER>) -> NUMBER:
    mut total: NUMBER = 0
    each x in [xs]:
        total += [x]
    return [total]

# Computes the arithmetic mean of xs. Returns NaN if xs is empty.
# @param xs Input list of numbers
# @return Arithmetic mean
# @pure
task mean(xs: LIST<NUMBER>) -> NUMBER:
    n: count of xs
    if [n] == 0:
        return [NAN]
    return call sum([xs]) / [n]

# Computes the weighted arithmetic mean of xs with weights.
# @param xs Values list
# @param weights Non-negative weights list of equal length
# @return Weighted mean, or NaN on mismatch / zero weight sum
# @pure
task weighted_mean(xs: LIST<NUMBER>, weights: LIST<NUMBER>) -> NUMBER:
    n: count of xs
    nw: count of weights
    if [n] == 0 or [n] != [nw]:
        return [NAN]
    mut num: NUMBER = 0
    mut den: NUMBER = 0
    mut i: NUMBER = 0
    repeat [n] times:
        get [xs][i] or 0 -> [x]
        get [weights][i] or 0 -> [w]
        if [w] < 0:
            return [NAN]
        num += [x] * [w]
        den += [w]
        i += 1
    if [den] == 0:
        return [NAN]
    return [num] / [den]

# Inserts val into an already-sorted ascending list without mutating the input list.
# @param sorted Sorted ascending list
# @param val Value to insert
# @return New sorted list containing val
# @pure
task insert_sorted(sorted: LIST<NUMBER>, val: NUMBER) -> LIST<NUMBER>:
    mut out: LIST<NUMBER> = []
    mut inserted: FLAG = false
    each item in [sorted]:
        if not [inserted] and [val] <= [item]:
            add [val] to out
            inserted = true
        add [item] to out
    if not [inserted]:
        add [val] to out
    return [out]

# Returns a sorted ascending copy of xs without mutating xs.
# @param xs Input list
# @return Sorted copy of xs
# @pure
task sort_asc(xs: LIST<NUMBER>) -> LIST<NUMBER>:
    mut sorted: LIST<NUMBER> = []
    each x in [xs]:
        sorted = call insert_sorted([sorted], [x])
    return [sorted]

# Returns the minimum value in xs, or NaN if empty or any element is NaN.
# @param xs Input list
# @return Minimum value
# @pure
task min_list(xs: LIST<NUMBER>) -> NUMBER:
    n: count of xs
    if [n] == 0:
        return [NAN]
    get [xs][0] or 0 -> [first]
    mut best: NUMBER = [first]
    each x in [xs]:
        if call is_nan([x]):
            return [NAN]
        if [x] < [best]:
            best = [x]
    return [best]

# Returns the maximum value in xs, or NaN if empty or any element is NaN.
# @param xs Input list
# @return Maximum value
# @pure
task max_list(xs: LIST<NUMBER>) -> NUMBER:
    n: count of xs
    if [n] == 0:
        return [NAN]
    get [xs][0] or 0 -> [first]
    mut best: NUMBER = [first]
    each x in [xs]:
        if call is_nan([x]):
            return [NAN]
        if [x] > [best]:
            best = [x]
    return [best]

# Returns max(xs) - min(xs), or NaN if xs is empty.
# @param xs Input list
# @return Range of xs
# @pure
task range(xs: LIST<NUMBER>) -> NUMBER:
    if count of xs == 0:
        return [NAN]
    return call max_list([xs]) - call min_list([xs])

# Computes the median of xs without mutating the input list.
# @param xs Input list
# @return Median value, or NaN if empty
# @pure
task median(xs: LIST<NUMBER>) -> NUMBER:
    n: count of xs
    if [n] == 0:
        return [NAN]
    s: call sort_asc([xs])
    mid: call floor([n] * 0.5)
    if [n] % 2 == 1:
        get [s][mid] or 0 -> [v]
        return [v]
    get [s][mid - 1] or 0 -> [lo_val]
    get [s][mid] or 0 -> [hi_val]
    return ([lo_val] + [hi_val]) * 0.5

# Returns the most frequent value in xs (first seen on ties), or NaN if empty.
# @param xs Input list
# @return Mode value
# @pure
task mode(xs: LIST<NUMBER>) -> NUMBER:
    n: count of xs
    if [n] == 0:
        return [NAN]
    s: call sort_asc([xs])
    get [s][0] or 0 -> [first]
    mut best_val: NUMBER = [first]
    mut best_cnt: NUMBER = 1
    mut cur_val: NUMBER = [first]
    mut cur_cnt: NUMBER = 0
    each v in [s]:
        if [v] == [cur_val]:
            cur_cnt += 1
        else:
            cur_val = [v]
            cur_cnt = 1
        if [cur_cnt] > [best_cnt]:
            best_cnt = [cur_cnt]
            best_val = [cur_val]
    return [best_val]

# Computes Welford sum of squared deviations M2 for numerical stability.
# @param xs Input list
# @return Sum of squared deviations from the mean
# @pure
task welford_m2(xs: LIST<NUMBER>) -> NUMBER:
    mut n: NUMBER = 0
    mut m: NUMBER = 0
    mut m2: NUMBER = 0
    each x in [xs]:
        n += 1
        delta: [x] - [m]
        m += [delta] / [n]
        delta2: [x] - [m]
        m2 += [delta] * [delta2]
    return [m2]

# Computes population variance (dividing by N) via Welford's algorithm.
# @param xs Input list
# @return Population variance, or NaN if empty
# @pure
task variance_pop(xs: LIST<NUMBER>) -> NUMBER:
    n: count of xs
    if [n] == 0:
        return [NAN]
    return call welford_m2([xs]) / [n]

# Computes sample variance (dividing by N - 1) via Welford's algorithm.
# @param xs Input list (length >= 2)
# @return Sample variance, or NaN if fewer than 2 elements
# @pure
task variance_sample(xs: LIST<NUMBER>) -> NUMBER:
    n: count of xs
    if [n] < 2:
        return [NAN]
    return call welford_m2([xs]) / ([n] - 1)

# Computes population standard deviation.
# @param xs Input list
# @return Population standard deviation
# @pure
task stddev_pop(xs: LIST<NUMBER>) -> NUMBER:
    return call sqrt(call variance_pop([xs]))

# Computes sample standard deviation.
# @param xs Input list (length >= 2)
# @return Sample standard deviation
# @pure
task stddev_sample(xs: LIST<NUMBER>) -> NUMBER:
    return call sqrt(call variance_sample([xs]))

# Computes linear-interpolated percentile p in [0, 100] without mutating xs.
# @param xs Input list
# @param p Percentile in [0, 100]
# @return Percentile value, or NaN on invalid domain
# @pure
task percentile(xs: LIST<NUMBER>, p: NUMBER) -> NUMBER:
    n: count of xs
    if [n] == 0 or call is_nan([p]) or [p] < 0 or [p] > 100:
        return [NAN]
    s: call sort_asc([xs])
    if [n] == 1:
        get [s][0] or 0 -> [only]
        return [only]
    pos: ([p] / 100.0) * ([n] - 1)
    lo: call floor([pos])
    hi: call ceil([pos])
    frac_p: [pos] - [lo]
    get [s][lo] or 0 -> [lo_val]
    get [s][hi] or 0 -> [hi_val]
    return call lerp([lo_val], [hi_val], [frac_p])

# Computes sample covariance between xs and ys (length >= 2).
# @param xs First variable observations
# @param ys Second variable observations
# @return Sample covariance, or NaN on mismatch / length < 2
# @pure
task covariance(xs: LIST<NUMBER>, ys: LIST<NUMBER>) -> NUMBER:
    n: count of xs
    ny: count of ys
    if [n] < 2 or [n] != [ny]:
        return [NAN]
    mx: call mean([xs])
    my: call mean([ys])
    mut acc: NUMBER = 0
    mut i: NUMBER = 0
    repeat [n] times:
        get [xs][i] or 0 -> [x]
        get [ys][i] or 0 -> [y]
        acc += ([x] - [mx]) * ([y] - [my])
        i += 1
    return [acc] / ([n] - 1)

# Computes Pearson correlation coefficient r in [-1, 1].
# @param xs First variable observations
# @param ys Second variable observations
# @return Pearson r, or NaN if variance is zero or lengths mismatch
# @pure
task pearson_corr(xs: LIST<NUMBER>, ys: LIST<NUMBER>) -> NUMBER:
    cov: call covariance([xs], [ys])
    if call is_nan([cov]):
        return [NAN]
    sx: call stddev_sample([xs])
    sy: call stddev_sample([ys])
    denom: [sx] * [sy]
    if [denom] == 0:
        return [NAN]
    return call clamp([cov] / [denom], -1.0, 1.0)

# Computes Normal probability density function N(mu, sigma^2) at x.
# @param x Evaluation point
# @param mu Mean
# @param sigma Standard deviation (> 0)
# @return PDF value, or NaN if sigma <= 0
# @pure
task normal_pdf(x: NUMBER, mu: NUMBER, sigma: NUMBER) -> NUMBER:
    if call is_nan([x]) or call is_nan([mu]) or call is_nan([sigma]) or [sigma] <= 0:
        return [NAN]
    z: ([x] - [mu]) / [sigma]
    inv_sqrt_2pi: 0.3989422804014327
    return ([inv_sqrt_2pi] / [sigma]) * call exp(-0.5 * [z] * [z])

# Computes Normal cumulative distribution function N(mu, sigma^2) at x via erf.
# @param x Evaluation point
# @param mu Mean
# @param sigma Standard deviation (> 0)
# @return CDF value in [0, 1], or NaN if sigma <= 0
# @pure
task normal_cdf(x: NUMBER, mu: NUMBER, sigma: NUMBER) -> NUMBER:
    if call is_nan([x]) or call is_nan([mu]) or call is_nan([sigma]) or [sigma] <= 0:
        return [NAN]
    z: ([x] - [mu]) / ([sigma] * [SQRT2])
    return 0.5 * (1.0 + call erf([z]))

# Computes standard score (x - mu) / sigma.
# @param x Observation
# @param mu Mean
# @param sigma Standard deviation (> 0)
# @return Z-score, or NaN if sigma <= 0
# @pure
task z_score(x: NUMBER, mu: NUMBER, sigma: NUMBER) -> NUMBER:
    if [sigma] <= 0 or call is_nan([sigma]):
        return [NAN]
    return ([x] - [mu]) / [sigma]
