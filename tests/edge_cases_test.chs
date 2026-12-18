import "../lib/constants.chs"
import "../lib/core.chs"
import "../lib/exp_log.chs"
import "../lib/trig.chs"
import "../lib/number_theory.chs"
import "../lib/combinatorics.chs"
import "../lib/stats.chs"
import "../lib/linalg.chs"

test "edge cases: NaN, Inf, -0.0, division by zero, domain errors, overflow":
    assert call is_nan([NAN])
    assert not call is_finite([NAN])
    assert call is_inf([POS_INF])
    assert call is_inf([NEG_INF])
    assert not call is_finite([POS_INF])

    # -0.0 handling
    neg_zero: -0.0
    assert call abs([neg_zero]) == 0
    assert call sign([neg_zero]) == 0

    # Division by zero / domain errors yield NaN or Inf cleanly without crashing
    assert call is_nan(call fmod(5.0, 0.0))
    assert call is_nan(call inv_lerp(5.0, 5.0, 5.0))
    assert call is_nan(call sqrt(-1.0))
    assert call is_nan(call ln(-1.0))
    assert call ln(0.0) == [NEG_INF]
    assert call is_nan(call log1p(-2.0))
    assert call is_nan(call asin(1.5))
    assert call is_nan(call acos(-1.5))
    assert call is_nan(call acosh(0.5))
    assert call is_nan(call atanh(2.0))
    assert call atanh(1.0) == [POS_INF]
    assert call atanh(-1.0) == [NEG_INF]

    # Integer overflow / invalid domain guards
    assert call is_nan(call factorial(-1))
    assert call factorial(171) == [POS_INF]
    assert call is_nan(call fibonacci(79))
    assert call is_nan(call mod_pow(2, 3, 0))

    # Empty / singular collections
    empty_xs: LIST<NUMBER> = []
    assert call is_nan(call mean([empty_xs]))
    assert call is_nan(call median([empty_xs]))
    assert call is_nan(call variance_sample([1]))
    sing_inv: call mat2_inv([1, 2, 2, 4])
    assert count of sing_inv is 0
    assert call is_nan(call vec_cosine_sim([0, 0], [1, 0]))
