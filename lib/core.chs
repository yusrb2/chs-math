import "./constants.chs"

# Returns true if x is IEEE-754 NaN.
# @param x Input number
# @return True if x is NaN
# @pure
task is_nan(x: NUMBER) -> FLAG:
    return [x] != [x]

# Returns true if x is +Inf or -Inf.
# @param x Input number
# @return True if x is infinite
# @pure
task is_inf(x: NUMBER) -> FLAG:
    if call is_nan([x]):
        return false
    return [x] == [POS_INF] or [x] == [NEG_INF]

# Returns true if x is neither NaN nor infinite.
# @param x Input number
# @return True if x is finite
# @pure
task is_finite(x: NUMBER) -> FLAG:
    if call is_nan([x]):
        return false
    if call is_inf([x]):
        return false
    return true

# Returns the absolute value of x, preserving NaN.
# @param x Input number
# @return |x|
# @pure
task abs(x: NUMBER) -> NUMBER:
    if call is_nan([x]):
        return [NAN]
    if [x] < 0:
        return -[x]
    if [x] == 0:
        return 0
    return [x]

# Returns the sign of x (-1, 0, or 1), propagating NaN.
# @param x Input number
# @return Sign of x
# @pure
task sign(x: NUMBER) -> NUMBER:
    if call is_nan([x]):
        return [NAN]
    if [x] > 0:
        return 1
    if [x] < 0:
        return -1
    return 0

# Returns the smaller of a and b, propagating NaN.
# @param a First number
# @param b Second number
# @return Minimum value
# @pure
task min(a: NUMBER, b: NUMBER) -> NUMBER:
    if call is_nan([a]) or call is_nan([b]):
        return [NAN]
    if [a] < [b]:
        return [a]
    return [b]

# Returns the larger of a and b, propagating NaN.
# @param a First number
# @param b Second number
# @return Maximum value
# @pure
task max(a: NUMBER, b: NUMBER) -> NUMBER:
    if call is_nan([a]) or call is_nan([b]):
        return [NAN]
    if [a] > [b]:
        return [a]
    return [b]

# Clamps x to the closed interval [lo, hi]. Returns NaN if bounds are inverted or NaN.
# @param x Value to clamp
# @param lo Lower bound
# @param hi Upper bound
# @return Clamped value
# @pure
task clamp(x: NUMBER, lo: NUMBER, hi: NUMBER) -> NUMBER:
    if call is_nan([x]) or call is_nan([lo]) or call is_nan([hi]):
        return [NAN]
    if [lo] > [hi]:
        return [NAN]
    if [x] < [lo]:
        return [lo]
    if [x] > [hi]:
        return [hi]
    return [x]

# Truncates x toward zero.
# @param x Input number
# @return Integer part toward zero
# @pure
task trunc(x: NUMBER) -> NUMBER:
    if not call is_finite([x]):
        return [x]
    if call abs([x]) >= 4503599627370496.0:
        return [x]
    t: [x] % 9007199254740992
    if [t] == 0:
        return 0
    return [t]

# Returns the largest integer less than or equal to x.
# @param x Input number
# @return Floor of x
# @pure
task floor(x: NUMBER) -> NUMBER:
    if not call is_finite([x]):
        return [x]
    t: call trunc([x])
    if [x] < 0 and [t] > [x]:
        return [t] - 1
    return [t]

# Returns the smallest integer greater than or equal to x.
# @param x Input number
# @return Ceiling of x
# @pure
task ceil(x: NUMBER) -> NUMBER:
    if not call is_finite([x]):
        return [x]
    t: call trunc([x])
    if [x] > 0 and [t] < [x]:
        return [t] + 1
    return [t]

# Rounds x to the nearest integer, ties away from zero.
# @param x Input number
# @return Rounded integer
# @pure
task round(x: NUMBER) -> NUMBER:
    if not call is_finite([x]):
        return [x]
    if [x] >= 0:
        return call floor([x] + 0.5)
    return call ceil([x] - 0.5)

# Returns the fractional part x - trunc(x).
# @param x Input number
# @return Fractional part
# @pure
task frac(x: NUMBER) -> NUMBER:
    if call is_nan([x]) or call is_inf([x]):
        return [NAN]
    return [x] - call trunc([x])

# Linearly interpolates between a and b by t.
# @param a Start value
# @param b End value
# @param t Interpolation factor
# @return a + (b - a) * t
# @pure
task lerp(a: NUMBER, b: NUMBER, t: NUMBER) -> NUMBER:
    return [a] + ([b] - [a]) * [t]

# Computes the interpolation factor t for v in [a, b]. Returns NaN if a == b.
# @param a Start value
# @param b End value
# @param v Target value
# @return (v - a) / (b - a)
# @pure
task inv_lerp(a: NUMBER, b: NUMBER, v: NUMBER) -> NUMBER:
    if [a] == [b]:
        return [NAN]
    return ([v] - [a]) / ([b] - [a])

# Remaps v from [in_min, in_max] to [out_min, out_max].
# @param v Input value
# @param in_min Input range start
# @param in_max Input range end
# @param out_min Output range start
# @param out_max Output range end
# @return Remapped value
# @pure
task remap(v: NUMBER, in_min: NUMBER, in_max: NUMBER, out_min: NUMBER, out_max: NUMBER) -> NUMBER:
    t: call inv_lerp([in_min], [in_max], [v])
    if call is_nan([t]):
        return [NAN]
    return call lerp([out_min], [out_max], [t])

# Evaluates smooth Hermite interpolation between edge0 and edge1.
# @param edge0 Lower edge
# @param edge1 Upper edge
# @param x Input value
# @return Smooth value in [0, 1]
# @pure
task smoothstep(edge0: NUMBER, edge1: NUMBER, x: NUMBER) -> NUMBER:
    if [edge0] == [edge1]:
        return [NAN]
    raw_t: ([x] - [edge0]) / ([edge1] - [edge0])
    t: call clamp([raw_t], 0, 1)
    return [t] * [t] * (3 - 2 * [t])

# Computes floating-point remainder of x / y. Returns NaN when y == 0 or non-finite.
# @param x Dividend
# @param y Divisor
# @return Floating-point remainder
# @pure
task fmod(x: NUMBER, y: NUMBER) -> NUMBER:
    if call is_nan([x]) or call is_nan([y]) or call is_inf([x]) or [y] == 0:
        return [NAN]
    if call is_inf([y]):
        return [x]
    q: call trunc([x] / [y])
    return [x] - [q] * [y]

# Checks whether |a - b| <= eps.
# @param a First value
# @param b Second value
# @param eps Absolute tolerance (>= 0)
# @return True if within tolerance
# @pure
task approx_eq(a: NUMBER, b: NUMBER, eps: NUMBER) -> FLAG:
    if call is_nan([a]) or call is_nan([b]) or call is_nan([eps]) or [eps] < 0:
        return false
    if [a] == [b]:
        return true
    if call is_inf([a]) or call is_inf([b]):
        return false
    return call abs([a] - [b]) <= [eps]

# Checks approximate equality using both relative and absolute tolerances.
# @param a First value
# @param b Second value
# @param rel_tol Relative tolerance (>= 0)
# @param abs_tol Absolute tolerance (>= 0)
# @return True if within combined tolerance
# @pure
task approx_eq_rel(a: NUMBER, b: NUMBER, rel_tol: NUMBER, abs_tol: NUMBER) -> FLAG:
    if call is_nan([a]) or call is_nan([b]) or [rel_tol] < 0 or [abs_tol] < 0:
        return false
    if [a] == [b]:
        return true
    if call is_inf([a]) or call is_inf([b]):
        return false
    diff: call abs([a] - [b])
    scale: call max(call abs([a]), call abs([b]))
    tol: call max([abs_tol], [rel_tol] * [scale])
    return [diff] <= [tol]

# Python math-style alias for abs(x).
# @param x Input number
# @return |x|
# @pure
task fabs(x: NUMBER) -> NUMBER:
    return call abs([x])

# Python math-style alias for is_finite(x).
# @param x Input number
# @return True if x is finite
# @pure
task isfinite(x: NUMBER) -> FLAG:
    return call is_finite([x])

# Python math-style alias for is_inf(x).
# @param x Input number
# @return True if x is infinite
# @pure
task isinf(x: NUMBER) -> FLAG:
    return call is_inf([x])

# Python math-style alias for is_nan(x).
# @param x Input number
# @return True if x is NaN
# @pure
task isnan(x: NUMBER) -> FLAG:
    return call is_nan([x])

# Computes an accurate floating-point sum using Neumaier compensated summation.
# @param xs Input list of numbers
# @return Compensated sum (0 for empty list)
# @pure
task fsum(xs: LIST<NUMBER>) -> NUMBER:
    mut sum: NUMBER = 0.0
    mut comp: NUMBER = 0.0
    each x in [xs]:
        t: [sum] + [x]
        if call abs([sum]) >= call abs([x]):
            comp += ([sum] - [t]) + [x]
        else:
            comp += ([x] - [t]) + [sum]
        sum = [t]
    return [sum] + [comp]

# Decomposes x into [mantissa, exponent] such that x = mantissa * 2^exponent and 0.5 <= |mantissa| < 1.
# Returns [x, 0] for zero, +/-Inf, or NaN.
# @param x Input number
# @return Two-element list [mantissa, exponent]
# @pure
task frexp(x: NUMBER) -> LIST<NUMBER>:
    if [x] == 0 or not call is_finite([x]):
        return [[x], 0]
    sgn: call sign([x])
    mut m: NUMBER = call abs([x])
    mut e: NUMBER = 0
    repeat 1080 times:
        break if [m] >= 0.5 and [m] < 1.0
        if [m] >= 1.0:
            m = [m] * 0.5
            e += 1
        else:
            m = [m] * 2.0
            e = [e] - 1
    return [[sgn] * [m], [e]]

# Computes m * 2^exp_val (inverse of frexp).
# @param m Mantissa
# @param exp_val Integer power of 2
# @return m * 2^exp_val
# @pure
task ldexp(m: NUMBER, exp_val: NUMBER) -> NUMBER:
    if [m] == 0 or not call is_finite([m]):
        return [m]
    if not call is_finite([exp_val]) or call trunc([exp_val]) != [exp_val]:
        return [NAN]
    if [exp_val] > 2098:
        return call sign([m]) * [POS_INF]
    if [exp_val] < -2098:
        return 0
    mut out: NUMBER = [m]
    if [exp_val] >= 0:
        repeat [exp_val] times:
            out = [out] * 2.0
        return [out]
    neg_e: -[exp_val]
    repeat [neg_e] times:
        out = [out] * 0.5
    return [out]
