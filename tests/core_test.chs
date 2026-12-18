import "../lib/constants.chs"
import "../lib/core.chs"

test "core basic operations and rounding":
    assert call abs(-42.5) is 42.5
    assert call abs(0) is 0
    assert call sign(-5) is -1
    assert call sign(0) is 0
    assert call sign(99) is 1
    assert call min(3, 7) is 3
    assert call max(3, 7) is 7
    assert call clamp(15, 0, 10) is 10
    assert call clamp(-2, 0, 10) is 0
    assert call floor(3.9) is 3
    assert call floor(-3.1) is -4
    assert call ceil(3.1) is 4
    assert call ceil(-3.9) is -3
    assert call round(2.5) is 3
    assert call round(-2.5) is -3
    assert call trunc(-3.9) is -3
    assert call approx_eq(call frac(3.25), 0.25, [EPSILON])

test "core interpolation, smoothstep, fmod, and approx_eq":
    assert call approx_eq(call lerp(10, 20, 0.25), 12.5, [EPSILON])
    assert call approx_eq(call inv_lerp(10, 20, 12.5), 0.25, [EPSILON])
    assert call approx_eq(call remap(5, 0, 10, 100, 200), 150, [EPSILON])
    assert call smoothstep(0, 1, -1) is 0
    assert call smoothstep(0, 1, 2) is 1
    assert call approx_eq(call smoothstep(0, 1, 0.5), 0.5, [EPSILON])
    assert call approx_eq(call fmod(5.3, 2.0), 1.3, [EPSILON])
    assert call approx_eq_rel(1000000.0, 1000000.0001, 0.000001, 0.000000001)

test "python math aliases, fsum, frexp, ldexp":
    assert call fabs(-12.5) is 12.5
    assert call isfinite(42.0)
    assert not call isfinite([INF])
    assert call isinf([INF])
    assert call isnan([NAN])
    assert call approx_eq(call fsum([10000000000000000.0, 1.0, -10000000000000000.0]), 1.0, [EPSILON])
    fx: LIST<NUMBER> = call frexp(12.0)
    get [fx][0] -> [mant] or stop "missing mantissa"
    get [fx][1] -> [exp_v] or stop "missing exponent"
    assert call approx_eq([mant], 0.75, [EPSILON])
    assert [exp_v] is 4
    assert call approx_eq(call ldexp(0.75, 4), 12.0, [EPSILON])
    assert call approx_eq(call ldexp(0.0, 5), 0.0, [EPSILON])
