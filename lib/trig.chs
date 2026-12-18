import "./constants.chs"
import "./core.chs"
import "./exp_log.chs"

# Converts degrees to radians.
# @param deg Angle in degrees
# @return Angle in radians
# @pure
task deg_to_rad(deg: NUMBER) -> NUMBER:
    return [deg] * [DEG_TO_RAD]

# Converts radians to degrees.
# @param rad Angle in radians
# @return Angle in degrees
# @pure
task rad_to_deg(rad: NUMBER) -> NUMBER:
    return [rad] * [RAD_TO_DEG]

# Python math-style alias for rad_to_deg(rad).
# @param rad Angle in radians
# @return Angle in degrees
# @pure
task degrees(rad: NUMBER) -> NUMBER:
    return call rad_to_deg([rad])

# Python math-style alias for deg_to_rad(deg).
# @param deg Angle in degrees
# @return Angle in radians
# @pure
task radians(deg: NUMBER) -> NUMBER:
    return call deg_to_rad([deg])

# Wraps an angle in radians to the half-open interval [-PI, PI].
# @param rad Angle in radians
# @return Normalized angle in [-PI, PI]
# @pure
task wrap_angle_rad(rad: NUMBER) -> NUMBER:
    if not call is_finite([rad]):
        return [NAN]
    mut x: NUMBER = call fmod([rad] + [PI], [TAU])
    if [x] < 0:
        x = [x] + [TAU]
    return [x] - [PI]

# Wraps an angle in degrees to [-180, 180].
# @param deg Angle in degrees
# @return Normalized angle in [-180, 180]
# @pure
task wrap_angle_deg(deg: NUMBER) -> NUMBER:
    if not call is_finite([deg]):
        return [NAN]
    mut x: NUMBER = call fmod([deg] + 180.0, 360.0)
    if [x] < 0:
        x = [x] + 360.0
    return [x] - 180.0

# Evaluates sin(r) on reduced argument |r| <= PI/4.
# @param r Reduced angle in radians
# @return sin(r)
# @pure
task sin_kernel(r: NUMBER) -> NUMBER:
    r2: [r] * [r]
    mut term: NUMBER = [r]
    mut sum: NUMBER = [r]
    mut k: NUMBER = 2
    repeat 8 times:
        term = -[term] * [r2] / ([k] * ([k] + 1.0))
        sum = [sum] + [term]
        k += 2
    return [sum]

# Evaluates cos(r) on reduced argument |r| <= PI/4.
# @param r Reduced angle in radians
# @return cos(r)
# @pure
task cos_kernel(r: NUMBER) -> NUMBER:
    r2: [r] * [r]
    mut term: NUMBER = 1.0
    mut sum: NUMBER = 1.0
    mut k: NUMBER = 1
    repeat 8 times:
        term = -[term] * [r2] / ([k] * ([k] + 1.0))
        sum = [sum] + [term]
        k += 2
    return [sum]

# Computes sine of x (radians).
# @param x Angle in radians
# @return sin(x)
# @pure
task sin(x: NUMBER) -> NUMBER:
    if not call is_finite([x]):
        return [NAN]
    q: call round([x] / [HALF_PI])
    r: [x] - [q] * [HALF_PI]
    qm: call floor(call fmod([q], 4.0))
    mut quad: NUMBER = [qm]
    if [quad] < 0:
        quad = [quad] + 4.0
    if [quad] == 0:
        return call sin_kernel([r])
    if [quad] == 1:
        return call cos_kernel([r])
    if [quad] == 2:
        return -call sin_kernel([r])
    return -call cos_kernel([r])

# Computes cosine of x (radians).
# @param x Angle in radians
# @return cos(x)
# @pure
task cos(x: NUMBER) -> NUMBER:
    if not call is_finite([x]):
        return [NAN]
    q: call round([x] / [HALF_PI])
    r: [x] - [q] * [HALF_PI]
    qm: call floor(call fmod([q], 4.0))
    mut quad: NUMBER = [qm]
    if [quad] < 0:
        quad = [quad] + 4.0
    if [quad] == 0:
        return call cos_kernel([r])
    if [quad] == 1:
        return -call sin_kernel([r])
    if [quad] == 2:
        return -call cos_kernel([r])
    return call sin_kernel([r])

# Computes tangent of x (radians). Returns NaN on non-finite input or Inf near poles.
# @param x Angle in radians
# @return tan(x)
# @pure
task tan(x: NUMBER) -> NUMBER:
    if not call is_finite([x]):
        return [NAN]
    c: call cos([x])
    if call abs([c]) < 0.0000000000000001:
        s: call sin([x])
        if [s] >= 0:
            return [POS_INF]
        return [NEG_INF]
    return call sin([x]) / [c]

# Computes arctangent of x on [0, 1] via range reduction to [0, tan(PI/12)].
# @param x Input >= 0
# @return atan(x) in [0, PI/2]
# @pure
task atan_pos(x: NUMBER) -> NUMBER:
    if [x] > 1.0:
        return [HALF_PI] - call atan_pos(1.0 / [x])
    tan_pi_12: 0.2679491924311227
    sqrt3: 1.7320508075688772
    pi_6: 0.5235987755982988
    mut u: NUMBER = [x]
    mut offset: NUMBER = 0.0
    if [u] > [tan_pi_12]:
        u = ([sqrt3] * [u] - 1.0) / ([sqrt3] + [u])
        offset = [pi_6]
    u2: [u] * [u]
    mut term: NUMBER = [u]
    mut sum: NUMBER = [u]
    mut denom: NUMBER = 3
    repeat 11 times:
        term = -[term] * [u2]
        sum = [sum] + [term] / [denom]
        denom += 2
    return [offset] + [sum]

# Computes principal arctangent atan(x) in [-PI/2, PI/2].
# @param x Input value
# @return atan(x)
# @pure
task atan(x: NUMBER) -> NUMBER:
    if call is_nan([x]):
        return [NAN]
    if [x] == [POS_INF]:
        return [HALF_PI]
    if [x] == [NEG_INF]:
        return -[HALF_PI]
    if [x] < 0:
        return -call atan_pos(-[x])
    return call atan_pos([x])

# Computes two-argument arctangent atan2(y, x) in [-PI, PI].
# @param y Y coordinate
# @param x X coordinate
# @return Angle in radians
# @pure
task atan2(y: NUMBER, x: NUMBER) -> NUMBER:
    if call is_nan([x]) or call is_nan([y]):
        return [NAN]
    if [x] > 0:
        return call atan([y] / [x])
    if [x] < 0 and [y] >= 0:
        return call atan([y] / [x]) + [PI]
    if [x] < 0 and [y] < 0:
        return call atan([y] / [x]) - [PI]
    if [x] == 0 and [y] > 0:
        return [HALF_PI]
    if [x] == 0 and [y] < 0:
        return -[HALF_PI]
    return 0

# Computes arcsine asin(x) for x in [-1, 1].
# @param x Input in [-1, 1]
# @return asin(x) in [-PI/2, PI/2], or NaN outside domain
# @pure
task asin(x: NUMBER) -> NUMBER:
    if call is_nan([x]) or [x] < -1.0 or [x] > 1.0:
        return [NAN]
    if [x] == 1.0:
        return [HALF_PI]
    if [x] == -1.0:
        return -[HALF_PI]
    return call atan2([x], call sqrt(1.0 - [x] * [x]))

# Computes arccosine acos(x) for x in [-1, 1].
# @param x Input in [-1, 1]
# @return acos(x) in [0, PI], or NaN outside domain
# @pure
task acos(x: NUMBER) -> NUMBER:
    if call is_nan([x]) or [x] < -1.0 or [x] > 1.0:
        return [NAN]
    return [HALF_PI] - call asin([x])

# Computes hyperbolic sine sinh(x).
# @param x Input value
# @return sinh(x)
# @pure
task sinh(x: NUMBER) -> NUMBER:
    if call is_nan([x]) or call is_inf([x]):
        return [x]
    if call abs([x]) < 0.0001:
        x3: [x] * [x] * [x]
        return [x] + [x3] / 6.0
    return 0.5 * (call exp([x]) - call exp(-[x]))

# Computes hyperbolic cosine cosh(x).
# @param x Input value
# @return cosh(x)
# @pure
task cosh(x: NUMBER) -> NUMBER:
    if call is_nan([x]):
        return [NAN]
    if call is_inf([x]):
        return [POS_INF]
    return 0.5 * (call exp([x]) + call exp(-[x]))

# Computes hyperbolic tangent tanh(x) in [-1, 1].
# @param x Input value
# @return tanh(x)
# @pure
task tanh(x: NUMBER) -> NUMBER:
    if call is_nan([x]):
        return [NAN]
    if [x] > 20.0:
        return 1.0
    if [x] < -20.0:
        return -1.0
    e2x: call exp(2.0 * [x])
    return ([e2x] - 1.0) / ([e2x] + 1.0)

# Computes inverse hyperbolic sine asinh(x).
# @param x Input value
# @return asinh(x)
# @pure
task asinh(x: NUMBER) -> NUMBER:
    if call is_nan([x]) or call is_inf([x]):
        return [x]
    sgn: call sign([x])
    ax: call abs([x])
    if [ax] < 0.0001:
        return [x] - ([x] * [x] * [x]) / 6.0
    return [sgn] * call ln([ax] + call sqrt([ax] * [ax] + 1.0))

# Computes inverse hyperbolic cosine acosh(x) for x >= 1.
# @param x Input value (>= 1)
# @return acosh(x), or NaN if x < 1
# @pure
task acosh(x: NUMBER) -> NUMBER:
    if call is_nan([x]) or [x] < 1.0:
        return [NAN]
    if call is_inf([x]):
        return [POS_INF]
    return call ln([x] + call sqrt(([x] - 1.0) * ([x] + 1.0)))

# Computes inverse hyperbolic tangent atanh(x) for |x| <= 1.
# @param x Input value in [-1, 1]
# @return atanh(x), +/-Inf at +/-1, NaN outside [-1, 1]
# @pure
task atanh(x: NUMBER) -> NUMBER:
    if call is_nan([x]) or [x] < -1.0 or [x] > 1.0:
        return [NAN]
    if [x] == 1.0:
        return [POS_INF]
    if [x] == -1.0:
        return [NEG_INF]
    return 0.5 * (call log1p([x]) - call log1p(-[x]))
