import "./constants.chs"
import "./core.chs"

# Normalizes an initial seed into a non-zero 32-bit PRNG state.
# @param seed Integer seed
# @return Deterministic initial RNG state
# @pure
task rng_seed(seed: NUMBER) -> NUMBER:
    if not call is_finite([seed]):
        return 1
    mut s: NUMBER = call abs(call trunc([seed])) % 4294967296.0
    if [s] == 0:
        return 2654435769.0
    return [s]

# Advances explicit RNG state using exact 32-bit LCG (1664525 * state + 1013904223 mod 2^32).
# @param state Current RNG state
# @return Two-element list [next_state, value_u32]
# @pure
task rng_next_u64(state: NUMBER) -> LIST<NUMBER>:
    s0: call rng_seed([state])
    s1: (1664525.0 * [s0] + 1013904223.0) % 4294967296.0
    # Mix upper and lower bits via Weyl-offset second step for improved spectral quality
    s2: (1664525.0 * [s1] + 1013904223.0) % 4294967296.0
    hi: call floor([s1] / 65536.0)
    lo: [s2] % 65536.0
    val: [hi] * 65536.0 + [lo]
    return [[s2], [val]]

# Generates a uniform floating-point number in [0, 1) and returns [next_state, value].
# @param state Current RNG state
# @return Two-element list [next_state, unit_f64]
# @pure
task rng_next_f64(state: NUMBER) -> LIST<NUMBER>:
    step: call rng_next_u64([state])
    get [step][0] or 1 -> [next_s]
    get [step][1] or 0 -> [u]
    return [[next_s], [u] / 4294967296.0]

# Generates a uniform integer in [min_val, max_val] and returns [next_state, int_val].
# @param state Current RNG state
# @param min_val Lower integer bound (inclusive)
# @param max_val Upper integer bound (inclusive)
# @return Two-element list [next_state, int_val]
# @pure
task rng_range_int(state: NUMBER, min_val: NUMBER, max_val: NUMBER) -> LIST<NUMBER>:
    lo: call ceil([min_val])
    hi: call floor([max_val])
    if [lo] > [hi]:
        return [[state], [NAN]]
    step: call rng_next_f64([state])
    get [step][0] or 1 -> [next_s]
    get [step][1] or 0 -> [u]
    span: ([hi] - [lo]) + 1.0
    v: [lo] + call floor([u] * [span])
    return [[next_s], call clamp([v], [lo], [hi])]

# Generates a uniform floating-point number in [min_val, max_val) and returns [next_state, f64_val].
# @param state Current RNG state
# @param min_val Lower bound (inclusive)
# @param max_val Upper bound (exclusive)
# @return Two-element list [next_state, f64_val]
# @pure
task rng_range_f64(state: NUMBER, min_val: NUMBER, max_val: NUMBER) -> LIST<NUMBER>:
    if [min_val] > [max_val]:
        return [[state], [NAN]]
    step: call rng_next_f64([state])
    get [step][0] or 1 -> [next_s]
    get [step][1] or 0 -> [u]
    return [[next_s], [min_val] + ([max_val] - [min_val]) * [u]]
