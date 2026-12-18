import "../lib/constants.chs"
import "../lib/core.chs"
import "../lib/trig.chs"
import "../lib/exp_log.chs"
import "../lib/stats.chs"
import "../lib/linalg.chs"
import "../lib/random.chs"

# Geometry and trigonometry
angle_rad: call deg_to_rad(60.0)
cos_60: call cos([angle_rad])
dist: call hypot(3.0, 4.0)
show "cos(60 deg)=[cos_60] hypot(3,4)=[dist]"

# Descriptive statistics (Welford + percentile)
samples: LIST<NUMBER> = [12.0, 15.0, 18.0, 21.0, 24.0, 30.0]
avg: call mean([samples])
sd: call stddev_sample([samples])
p90: call percentile([samples], 90)
show "mean=[avg] stddev_sample=[sd] p90=[p90]"

# Linear algebra
vec_a: LIST<NUMBER> = [1.0, 2.0, 3.0]
vec_b: LIST<NUMBER> = [4.0, 5.0, 6.0]
dot: call vec_dot([vec_a], [vec_b])
show "dot(a, b)=[dot]"

# Deterministic explicit-state PRNG
s0: call rng_seed(1337)
r1: call rng_range_int([s0], 1, 100)
get [r1][1] or 0 -> [roll]
show "deterministic_roll=[roll]"
