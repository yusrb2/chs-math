# High-precision IEEE-754 mathematical constants.

# Archimedes' constant (pi).
PI: NUMBER = 3.14159265358979323846

# Circle constant (2 * pi).
TAU: NUMBER = 6.28318530717958647692

# Half of pi (pi / 2).
HALF_PI: NUMBER = 1.57079632679489661923

# Euler's number (e).
E: NUMBER = 2.71828182845904523536

# Natural logarithm of 2.
LN2: NUMBER = 0.69314718055994530942

# Natural logarithm of 10.
LN10: NUMBER = 2.30258509299404568402

# Principal square root of 2.
SQRT2: NUMBER = 1.41421356237309504880

# Reciprocal of square root of 2 (1 / sqrt(2)).
INV_SQRT2: NUMBER = 0.70710678118654752440

# Golden ratio ((1 + sqrt(5)) / 2).
PHI: NUMBER = 1.61803398874989484820

# Degrees to radians multiplier (pi / 180).
DEG_TO_RAD: NUMBER = 0.01745329251994329577

# Radians to degrees multiplier (180 / pi).
RAD_TO_DEG: NUMBER = 57.29577951308232087680

# Default floating-point comparison tolerance (1e-9).
EPSILON: NUMBER = 0.000000001

# IEEE-754 binary64 machine epsilon (2^-52).
EPSILON_F64: NUMBER = 0.0000000000000002220446049250313

# Large finite constant (10^100) used to construct IEEE-754 Inf/NaN without division by zero.
HUGE_1E100: NUMBER = 10000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000.0

# IEEE-754 positive infinity (+Inf).
POS_INF: NUMBER = [HUGE_1E100] * [HUGE_1E100] * [HUGE_1E100] * [HUGE_1E100]

# Python math-style alias for positive infinity (+Inf).
INF: NUMBER = [POS_INF]

# IEEE-754 negative infinity (-Inf).
NEG_INF: NUMBER = -[POS_INF]

# IEEE-754 quiet NaN.
NAN: NUMBER = [POS_INF] - [POS_INF]
