import "./constants.chs"
import "./core.chs"

# Computes principal square root sqrt(x) via binary range reduction and Newton-Raphson.
# @param x Input value (>= 0)
# @return Square root of x, or NaN if x < 0
# @pure
task sqrt(x: NUMBER) -> NUMBER:
    if call is_nan([x]) or [x] < 0:
        return [NAN]
    if [x] == 0 or call is_inf([x]):
        return [x]
    mut m: NUMBER = [x]
    mut scale: NUMBER = 1
    repeat 1024 times:
        break if [m] >= 0.5 and [m] < 2.0
        if [m] >= 2.0:
            m = [m] * 0.25
            scale = [scale] * 2.0
        else:
            m = [m] * 4.0
            scale = [scale] * 0.5
    mut g: NUMBER = 0.5 + 0.5 * [m]
    repeat 7 times:
        g = 0.5 * ([g] + [m] / [g])
    return [g] * [scale]

# Computes cube root cbrt(x) via octant reduction and Halley/Newton iteration.
# @param x Input value
# @return Cube root of x
# @pure
task cbrt(x: NUMBER) -> NUMBER:
    if not call is_finite([x]) or [x] == 0:
        return [x]
    sgn: call sign([x])
    mut m: NUMBER = call abs([x])
    mut scale: NUMBER = 1
    repeat 512 times:
        break if [m] >= 0.125 and [m] < 1.0
        if [m] >= 1.0:
            m = [m] * 0.125
            scale = [scale] * 2.0
        else:
            m = [m] * 8.0
            scale = [scale] * 0.5
    mut g: NUMBER = 0.5 + 0.5 * [m]
    repeat 8 times:
        g = (2.0 * [g] + [m] / ([g] * [g])) / 3.0
    return [sgn] * [g] * [scale]

# Computes Euclidean distance sqrt(x^2 + y^2) without intermediate overflow or underflow.
# @param x First leg
# @param y Second leg
# @return sqrt(x^2 + y^2)
# @pure
task hypot(x: NUMBER, y: NUMBER) -> NUMBER:
    if call is_inf([x]) or call is_inf([y]):
        return [POS_INF]
    if call is_nan([x]) or call is_nan([y]):
        return [NAN]
    ax: call abs([x])
    ay: call abs([y])
    hi: call max([ax], [ay])
    lo: call min([ax], [ay])
    if [hi] == 0:
        return 0
    r: [lo] / [hi]
    return [hi] * call sqrt(1.0 + [r] * [r])

# Scales v by 2^k for integer k.
# @param v Mantissa
# @param k Integer power of 2
# @return v * 2^k
# @pure
task scale_pow2(v: NUMBER, k: NUMBER) -> NUMBER:
    if [k] == 0:
        return [v]
    mut out: NUMBER = [v]
    if [k] > 0:
        repeat [k] times:
            out = [out] * 2.0
        return [out]
    neg_k: -[k]
    repeat [neg_k] times:
        out = [out] * 0.5
    return [out]

# Computes e^x using Cody-Waite range reduction and Taylor polynomial.
# @param x Exponent
# @return e^x
# @pure
task exp(x: NUMBER) -> NUMBER:
    if call is_nan([x]):
        return [NAN]
    if [x] > 709.782712893384:
        return [POS_INF]
    if [x] < -745.1332191019412:
        return 0
    k: call round([x] / [LN2])
    ln2_hi: 0.6931471803691238
    ln2_lo: 0.00000000019082149292705877
    r: ([x] - [k] * [ln2_hi]) - [k] * [ln2_lo]
    mut sum: NUMBER = 1.0
    mut term: NUMBER = 1.0
    mut i: NUMBER = 1
    repeat 16 times:
        term = [term] * [r] / [i]
        sum = [sum] + [term]
        i += 1
    return call scale_pow2([sum], [k])

# Computes 2^x.
# @param x Exponent
# @return 2^x
# @pure
task exp2(x: NUMBER) -> NUMBER:
    if call is_nan([x]):
        return [NAN]
    return call exp([x] * [LN2])

# Computes exp(x) - 1 accurately for x near zero.
# @param x Exponent
# @return e^x - 1
# @pure
task expm1(x: NUMBER) -> NUMBER:
    if call is_nan([x]):
        return [NAN]
    if call abs([x]) < 0.0001:
        x2: [x] * [x]
        return [x] + [x2] * (0.5 + [x] * (0.16666666666666666 + [x] * (0.041666666666666664 + [x] * 0.008333333333333333)))
    return call exp([x]) - 1.0

# Computes natural logarithm ln(x) for x > 0.
# @param x Positive input
# @return ln(x), -Inf for 0, NaN for x < 0
# @pure
task ln(x: NUMBER) -> NUMBER:
    if call is_nan([x]) or [x] < 0:
        return [NAN]
    if [x] == 0:
        return [NEG_INF]
    if call is_inf([x]):
        return [POS_INF]
    mut m: NUMBER = [x]
    mut k: NUMBER = 0
    repeat 1080 times:
        break if [m] >= [INV_SQRT2] and [m] <= [SQRT2]
        if [m] > [SQRT2]:
            m = [m] * 0.5
            k += 1
        else:
            m = [m] * 2.0
            k = [k] - 1
    u: ([m] - 1.0) / ([m] + 1.0)
    u2: [u] * [u]
    mut sum: NUMBER = [u]
    mut term: NUMBER = [u]
    mut denom: NUMBER = 3
    repeat 9 times:
        term = [term] * [u2]
        sum = [sum] + [term] / [denom]
        denom += 2
    return 2.0 * [sum] + [k] * [LN2]

# Computes base-10 logarithm log10(x).
# @param x Positive input
# @return log10(x)
# @pure
task log10(x: NUMBER) -> NUMBER:
    return call ln([x]) / [LN10]

# Computes base-2 logarithm log2(x).
# @param x Positive input
# @return log2(x)
# @pure
task log2(x: NUMBER) -> NUMBER:
    return call ln([x]) / [LN2]

# Computes logarithm of x with given positive base != 1.
# @param x Positive input
# @param base Positive base != 1
# @return log_base(x)
# @pure
task log_base(x: NUMBER, base: NUMBER) -> NUMBER:
    if call is_nan([x]) or call is_nan([base]) or [base] <= 0 or [base] == 1:
        return [NAN]
    return call ln([x]) / call ln([base])

# Python math-style alias for log_base(x, base). Use ln(x) for natural logarithm.
# @param x Positive input
# @param base Positive base != 1
# @return log_base(x)
# @pure
task log(x: NUMBER, base: NUMBER) -> NUMBER:
    return call log_base([x], [base])

# Computes ln(1 + x) accurately for x near zero.
# @param x Input value (> -1)
# @return ln(1 + x)
# @pure
task log1p(x: NUMBER) -> NUMBER:
    if call is_nan([x]) or [x] < -1:
        return [NAN]
    if [x] == -1:
        return [NEG_INF]
    if call abs([x]) < 0.0001:
        return [x] * (1.0 - [x] * (0.5 - [x] * (0.3333333333333333 - [x] * (0.25 - [x] * 0.2))))
    return call ln(1.0 + [x])

# Computes integer power by binary exponentiation.
# @param base Base value
# @param n Non-negative integer exponent
# @return base^n
# @pure
task pow_int(base: NUMBER, n: NUMBER) -> NUMBER:
    mut b: NUMBER = [base]
    mut e: NUMBER = [n]
    mut res: NUMBER = 1.0
    repeat 64 times:
        break if [e] <= 0
        if [e] % 2 == 1:
            res = [res] * [b]
        e = call floor([e] * 0.5)
        b = [b] * [b]
    return [res]

# Raises base to exp_val with IEEE-754 edge-case handling.
# @param base Base value
# @param exp_val Exponent
# @return base^exp_val
# @pure
task pow(base: NUMBER, exp_val: NUMBER) -> NUMBER:
    if [exp_val] == 0 or [base] == 1:
        return 1.0
    if call is_nan([base]) or call is_nan([exp_val]):
        return [NAN]
    if [base] == 0:
        if [exp_val] > 0:
            return 0
        return [POS_INF]
    is_int_exp: call floor([exp_val]) == [exp_val] and call abs([exp_val]) < 9007199254740992.0
    if [is_int_exp] and call abs([exp_val]) <= 1024:
        if [exp_val] > 0:
            return call pow_int([base], [exp_val])
        denom: call pow_int([base], -[exp_val])
        if [denom] == 0:
            return [POS_INF]
        return 1.0 / [denom]
    if [base] < 0:
        return [NAN]
    return call exp([exp_val] * call ln([base]))

# Computes the Gauss error function erf(x).
# @param x Input value
# @return erf(x) in [-1, 1]
# @pure
task erf(x: NUMBER) -> NUMBER:
    if call is_nan([x]):
        return [NAN]
    if [x] >= 6.0:
        return 1.0
    if [x] <= -6.0:
        return -1.0
    sgn: call sign([x])
    ax: call abs([x])
    if [ax] < 2.2:
        x2: [ax] * [ax]
        mut term: NUMBER = [ax]
        mut sum: NUMBER = [ax]
        mut n: NUMBER = 1
        repeat 32 times:
            term = -[term] * [x2] / [n]
            sum = [sum] + [term] / (2.0 * [n] + 1.0)
            n += 1
        two_over_sqrt_pi: 1.1283791670955126
        return [sgn] * [two_over_sqrt_pi] * [sum]
    # Rational approximation for |x| >= 2.2 (continued fraction for erfc)
    mut b: NUMBER = [ax] + 0.5
    mut c: NUMBER = 1000000000000000.0
    mut d: NUMBER = 1.0 / [b]
    mut h: NUMBER = [d]
    mut i: NUMBER = 1
    repeat 28 times:
        an: -([i] * ([i] - 0.5))
        b = [b] + 2.0
        d = [an] * [d] + [b]
        if call abs([d]) < 0.000000000000000000000000000001:
            d = 0.000000000000000000000000000001
        c = [b] + [an] / [c]
        if call abs([c]) < 0.000000000000000000000000000001:
            c = 0.000000000000000000000000000001
        d = 1.0 / [d]
        del: [d] * [c]
        h = [h] * [del]
        i += 1
    inv_sqrt_pi: 0.5641895835477563
    erfc_val: call exp(-([ax] * [ax])) * [h] * [inv_sqrt_pi]
    return [sgn] * (1.0 - [erfc_val])
