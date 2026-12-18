import "../lib/constants.chs"
import "../lib/core.chs"
import "../lib/numerical.chs"
import "../lib/random.chs"

test "numerical calculus, regression, and moving average":
    # P(x) = 2x^2 + 3x + 1 => P(2) = 15, P'(2) = 11
    coeffs: LIST<NUMBER> = [2, 3, 1]
    assert call poly_eval([coeffs], 2) is 15
    assert call approx_eq(call diff_central_poly([coeffs], 2, 0.0001), 11.0, 0.00001)

    # Integral of x^2 on [0, 2] with dx = 0.5 => exact = 8/3 = 2.6666666666666665
    ys: LIST<NUMBER> = [0.0, 0.25, 1.0, 2.25, 4.0]
    assert call approx_eq(call integrate_trapezoid([ys], 0.5), 2.75, [EPSILON])
    assert call approx_eq(call integrate_simpson([ys], 0.5), 2.6666666666666665, [EPSILON])

    # y = 2x + 1
    fit: call linear_regression([1, 2, 3, 4], [3, 5, 7, 9])
    get [fit][0] or 0 -> [slope]
    get [fit][1] or 0 -> [intercept]
    get [fit][2] or 0 -> [r2]
    assert call approx_eq([slope], 2.0, [EPSILON])
    assert call approx_eq([intercept], 1.0, [EPSILON])
    assert call approx_eq([r2], 1.0, [EPSILON])

    ma: call moving_average([1, 2, 3, 4, 5], 3)
    assert count of ma is 3
    get [ma][0] or 0 -> [m0]
    get [ma][2] or 0 -> [m2]
    assert [m0] is 2
    assert [m2] is 4

test "random deterministic explicit-state PRNG":
    s0: call rng_seed(42)
    step1: call rng_next_f64([s0])
    get [step1][0] or 0 -> [s1]
    get [step1][1] or -1 -> [v1]
    assert [v1] >= 0 and [v1] < 1

    # Same seed reproduces identical sequence
    s0b: call rng_seed(42)
    step1b: call rng_next_f64([s0b])
    get [step1b][1] or -2 -> [v1b]
    assert [v1] == [v1b]

    rint: call rng_range_int([s1], 10, 20)
    get [rint][1] or 0 -> [ri]
    assert [ri] >= 10 and [ri] <= 20
