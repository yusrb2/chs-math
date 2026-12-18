import "./constants.chs"
import "./core.chs"
import "./stats.chs"

# Evaluates a polynomial a_0*x^n + a_1*x^(n-1) + ... + a_n using Horner's scheme.
# @param coeffs Coefficients ordered from highest degree to constant term
# @param x Evaluation point
# @return P(x), or 0 for empty coefficient list
# @pure
task poly_eval(coeffs: LIST<NUMBER>, x: NUMBER) -> NUMBER:
    mut acc: NUMBER = 0
    each c in [coeffs]:
        acc = [acc] * [x] + [c]
    return [acc]

# Computes central finite difference (y_plus - y_minus) / (2 * h).
# Note: Chant does not support function pointers/closures; pass f(x - h) and f(x + h) explicitly.
# @param y_minus Value of f(x - h)
# @param y_plus Value of f(x + h)
# @param h Step size (> 0)
# @return Central difference derivative estimate, or NaN if h <= 0
# @pure
task diff_central_samples(y_minus: NUMBER, y_plus: NUMBER, h: NUMBER) -> NUMBER:
    if [h] <= 0 or call is_nan([h]):
        return [NAN]
    return ([y_plus] - [y_minus]) / (2.0 * [h])

# Computes central finite difference of polynomial P(x) with step h > 0.
# @param coeffs Polynomial coefficients (highest degree first)
# @param x Evaluation point
# @param h Step size (> 0)
# @return Estimated derivative P'(x), or NaN if h <= 0
# @pure
task diff_central_poly(coeffs: LIST<NUMBER>, x: NUMBER, h: NUMBER) -> NUMBER:
    if [h] <= 0 or call is_nan([h]):
        return [NAN]
    ym: call poly_eval([coeffs], [x] - [h])
    yp: call poly_eval([coeffs], [x] + [h])
    return call diff_central_samples([ym], [yp], [h])

# Integrates uniformly spaced samples ys with spacing dx using the composite trapezoidal rule.
# @param ys Sample values (length >= 2)
# @param dx Sample spacing (> 0)
# @return Definite integral estimate, or NaN if fewer than 2 samples or dx <= 0
# @pure
task integrate_trapezoid(ys: LIST<NUMBER>, dx: NUMBER) -> NUMBER:
    n: count of ys
    if [n] < 2 or [dx] <= 0 or call is_nan([dx]):
        return [NAN]
    get [ys][0] or 0 -> [y0]
    get [ys][n - 1] or 0 -> [yn]
    mut interior: NUMBER = 0
    mut i: NUMBER = 1
    repeat [n] - 2 times:
        get [ys][i] or 0 -> [yi]
        interior += [yi]
        i += 1
    return [dx] * (0.5 * ([y0] + [yn]) + [interior])

# Integrates uniformly spaced samples ys with spacing dx using Simpson's 1/3 rule.
# Requires an odd number of samples (even number of subintervals >= 2).
# @param ys Sample values (odd length >= 3)
# @param dx Sample spacing (> 0)
# @return Definite integral estimate, or NaN on invalid sample count or dx <= 0
# @pure
task integrate_simpson(ys: LIST<NUMBER>, dx: NUMBER) -> NUMBER:
    n: count of ys
    if [n] < 3 or [n] % 2 == 0 or [dx] <= 0 or call is_nan([dx]):
        return [NAN]
    get [ys][0] or 0 -> [y0]
    get [ys][n - 1] or 0 -> [yn]
    mut odd_sum: NUMBER = 0
    mut even_sum: NUMBER = 0
    mut i: NUMBER = 1
    repeat [n] - 2 times:
        get [ys][i] or 0 -> [yi]
        if [i] % 2 == 1:
            odd_sum += [yi]
        else:
            even_sum += [yi]
        i += 1
    return ([dx] / 3.0) * ([y0] + [yn] + 4.0 * [odd_sum] + 2.0 * [even_sum])

# Fits ordinary least-squares line y = slope * x + intercept and returns [slope, intercept, r2].
# @param xs Predictor values (length >= 2)
# @param ys Response values (same length as xs)
# @return List [slope, intercept, r2], or empty list if degenerate or mismatched
# @pure
task linear_regression(xs: LIST<NUMBER>, ys: LIST<NUMBER>) -> LIST<NUMBER>:
    mut out: LIST<NUMBER> = []
    n: count of xs
    if [n] < 2 or [n] != count of ys:
        return [out]
    vx: call variance_sample([xs])
    if [vx] == 0 or call is_nan([vx]):
        return [out]
    cov: call covariance([xs], [ys])
    slope: [cov] / [vx]
    mx: call mean([xs])
    my: call mean([ys])
    intercept: [my] - [slope] * [mx]
    r: call pearson_corr([xs], [ys])
    mut r2: NUMBER = 1.0
    if not call is_nan([r]):
        r2 = [r] * [r]
    add [slope] to out
    add [intercept] to out
    add [r2] to out
    return [out]

# Computes simple moving average of xs with window size w (1 <= w <= len(xs)).
# @param xs Input series
# @param window Window size (>= 1)
# @return Moving average series of length len(xs) - window + 1, or empty on invalid window
# @pure
task moving_average(xs: LIST<NUMBER>, window: NUMBER) -> LIST<NUMBER>:
    mut out: LIST<NUMBER> = []
    n: count of xs
    w: call floor([window])
    if [w] < 1 or [w] > [n] or [w] != [window]:
        return [out]
    mut win_sum: NUMBER = 0
    mut i: NUMBER = 0
    repeat [w] times:
        get [xs][i] or 0 -> [xi]
        win_sum += [xi]
        i += 1
    add [win_sum] / [w] to out
    steps: [n] - [w]
    mut j: NUMBER = 0
    repeat [steps] times:
        get [xs][j] or 0 -> [old_v]
        get [xs][j + [w]] or 0 -> [new_v]
        win_sum = ([win_sum] - [old_v]) + [new_v]
        add [win_sum] / [w] to out
        j += 1
    return [out]
