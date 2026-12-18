import "../lib/constants.chs"
import "../lib/core.chs"
import "../lib/exp_log.chs"
import "../lib/trig.chs"

test "exp_log precision checks":
    assert call approx_eq(call sqrt(2.0), [SQRT2], 0.000000000001)
    assert call approx_eq(call cbrt(27.0), 3.0, 0.000000000001)
    assert call approx_eq(call cbrt(-8.0), -2.0, 0.000000000001)
    assert call approx_eq(call hypot(3.0, 4.0), 5.0, 0.000000000001)
    assert call approx_eq(call exp(1.0), [E], 0.000000000001)
    assert call approx_eq(call exp2(10.0), 1024.0, 0.000000001)
    assert call approx_eq(call expm1(0.00001), 0.00001000005000016667, 0.000000000001)
    assert call approx_eq(call ln([E]), 1.0, 0.000000000001)
    assert call approx_eq(call log10(1000.0), 3.0, 0.000000000001)
    assert call approx_eq(call log2(256.0), 8.0, 0.000000000001)
    assert call approx_eq(call log_base(81.0, 3.0), 4.0, 0.000000000001)
    assert call approx_eq(call log1p(0.00001), 0.00000999995000033333, 0.000000000001)
    assert call approx_eq(call pow(2.0, 10.0), 1024.0, 0.000000001)
    assert call approx_eq(call pow(-2.0, 3.0), -8.0, 0.000000001)
    assert call approx_eq(call erf(0.0), 0.0, 0.000000000001)
    assert call approx_eq(call erf(1.0), 0.8427007929497149, 0.00000000001)

test "trig and hyperbolic precision checks":
    assert call approx_eq(call deg_to_rad(180.0), [PI], 0.000000000001)
    assert call approx_eq(call rad_to_deg([PI]), 180.0, 0.000000000001)
    assert call approx_eq(call wrap_angle_deg(270.0), -90.0, [EPSILON])
    assert call approx_eq(call wrap_angle_rad(2.5 * [PI]), [HALF_PI], 0.000000000001)
    assert call approx_eq(call abs(call wrap_angle_rad(3.0 * [PI])), [PI], 0.000000000001)
    assert call approx_eq(call sin([HALF_PI]), 1.0, 0.000000000001)
    assert call approx_eq(call cos([PI]), -1.0, 0.000000000001)
    assert call approx_eq(call tan([PI] / 4.0), 1.0, 0.000000000001)
    assert call approx_eq(call asin(0.5), [PI] / 6.0, 0.000000000001)
    assert call approx_eq(call acos(0.5), [PI] / 3.0, 0.000000000001)
    assert call approx_eq(call atan(1.0), [PI] / 4.0, 0.000000000001)
    assert call approx_eq(call atan2(-1.0, -1.0), -3.0 * [PI] / 4.0, 0.000000000001)
    assert call approx_eq(call sinh(0.0), 0.0, 0.000000000001)
    assert call approx_eq(call cosh(0.0), 1.0, 0.000000000001)
    assert call approx_eq(call tanh(1.0), 0.7615941559557649, 0.000000000001)
    assert call approx_eq(call asinh(call sinh(1.5)), 1.5, 0.000000000001)
    assert call approx_eq(call acosh(call cosh(1.5)), 1.5, 0.000000000001)
    assert call approx_eq(call atanh(call tanh(0.5)), 0.5, 0.000000000001)
