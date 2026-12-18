# chs-math

`chs-math` is a pure, deterministic mathematics library for `chant-lang` (`.chs`), accompanied by a thin C99 + `libm` runtime helper (`runtime/chs_math.c`). Every public function in `lib/*.chs` is annotated with `# @pure` and verified against `chant check --strict`, `chant check --audit`, and `chant test --sanitize`.

---

## Design Principles

- **Zero-Bloat and Low Magic:** Explicit inputs, explicit outputs, and zero hidden global mutable state (including explicit-state PRNGs in `lib/random.chs`).
- **Purity-First:** All computational tasks in `lib/*.chs` carry `# @pure`, ensuring zero I/O side effects (`[E014]`).
- **Numerically Sound:** Explicit IEEE-754 edge-case handling for `NaN`, `POS_INF`, `NEG_INF`, `-0.0`, division by zero, invalid domains (`sqrt(-1)`, `ln(0)`), overflow-safe combinations/modular exponentiation, Welford variance, and `approx_eq` tolerances.
- **C99 Reference Runtime:** `runtime/chs_math.h` and `runtime/chs_math.c` wrap standard C99 `<math.h>` (`-lm`) and 64-bit SplitMix64/xorshift64* primitives into `chs_math_rt` for C-native cross-validation or `capture exec` integration.

---

## Module Overview

| Module | Scope | Key Functions |
| :--- | :--- | :--- |
| `lib/constants.chs` | Mathematical & IEEE-754 constants | `PI`, `TAU`, `HALF_PI`, `E`, `LN2`, `LN10`, `SQRT2`, `INV_SQRT2`, `PHI`, `EPSILON`, `EPSILON_F64`, `POS_INF`, `NEG_INF`, `NAN` |
| `lib/core.chs` | Basic & floating-point utilities | `abs`, `sign`, `min`, `max`, `clamp`, `floor`, `ceil`, `round`, `trunc`, `frac`, `lerp`, `inv_lerp`, `remap`, `smoothstep`, `fmod`, `is_nan`, `is_inf`, `is_finite`, `approx_eq`, `approx_eq_rel` |
| `lib/trig.chs` | Trigonometry & hyperbolics | `deg_to_rad`, `rad_to_deg`, `wrap_angle_rad`, `wrap_angle_deg`, `sin`, `cos`, `tan`, `asin`, `acos`, `atan`, `atan2`, `sinh`, `cosh`, `tanh`, `asinh`, `acosh`, `atanh` |
| `lib/exp_log.chs` | Exponentials, logs, roots & `erf` | `exp`, `exp2`, `expm1`, `ln`, `log10`, `log2`, `log_base`, `log1p`, `pow`, `sqrt`, `cbrt`, `hypot`, `erf` |
| `lib/number_theory.chs` | Discrete & integer math | `gcd`, `lcm`, `is_even`, `is_odd`, `is_prime`, `next_prime`, `prev_prime`, `mod_pow`, `fibonacci`, `sum_divisors`, `is_power_of_two` |
| `lib/combinatorics.chs` | Counting & discrete distributions | `factorial`, `permutations`, `combinations`, `binomial_pmf`, `poisson_pmf` |
| `lib/stats.chs` | Descriptive & inferential statistics | `sum`, `mean`, `weighted_mean`, `median`, `mode`, `min_list`, `max_list`, `range`, `variance_pop`, `variance_sample`, `stddev_pop`, `stddev_sample`, `percentile`, `covariance`, `pearson_corr`, `normal_pdf`, `normal_cdf`, `z_score` |
| `lib/linalg.chs` | N-D vectors & flat row-major matrices | `vec_add`, `vec_sub`, `vec_scale`, `vec_dot`, `vec_norm`, `vec_normalize`, `vec_distance`, `vec_cosine_sim`, `vec3_cross`, `mat_zeros`, `mat_identity`, `mat_get`, `mat_set`, `mat_add`, `mat_sub`, `mat_scale`, `mat_transpose`, `mat_mul`, `mat2_det`, `mat2_inv`, `mat3_det` |
| `lib/geometry.chs` | 2D/3D analytic geometry | `dist_2d`, `dist_3d`, `manhattan_dist_2d`, `chebyshev_dist_2d`, `angle_between_vecs`, `point_in_circle`, `point_in_aabb`, `polygon_area_shoelace`, `segment_intersection_2d` |
| `lib/numerical.chs` | Numerical calculus & regression | `poly_eval` (Horner), `diff_central_samples`, `diff_central_poly`, `integrate_trapezoid`, `integrate_simpson`, `linear_regression`, `moving_average` |
| `lib/random.chs` | Explicit-state deterministic PRNG | `rng_seed`, `rng_next_u64`, `rng_next_f64`, `rng_range_int`, `rng_range_f64` |

---

## Installation & Linking

Build the optional C99 `libm` runtime helper (`-lm`) and verify all Chant modules:

```bash
make runtime
make check audit test
```

---

## Quickstart Example

```chant
import "./lib/constants.chs"
import "./lib/trig.chs"
import "./lib/stats.chs"

angle: call deg_to_rad(60.0)
c: call cos([angle])
m: call mean([10.0, 20.0, 30.0])
show "cos(60)=[c] mean=[m]"
```

Run the full example:

```bash
chant run examples/quickstart.chs
```

---

## Numerical Stability & Edge Cases

- **No Function Pointers in Chant:** `lib/numerical.chs` provides `diff_central_samples(y_minus, y_plus, h)` and `diff_central_poly(coeffs, x, h)` in place of higher-order callbacks.
- **No Division by Zero Traps:** All divisors are guarded explicitly and return `NAN` or `POS_INF`/`NEG_INF` as appropriate; `POS_INF`, `NEG_INF`, and `NAN` are constructed without `1.0 / 0.0` so binaries remain clean under `-fsanitize=undefined`.
- **Single-Pass Stability:** `stats.chs` uses Welford's algorithm for variance and standard deviation, and `median`/`percentile` sort into new lists without mutating caller inputs.

---

## Verification

```bash
make fmt
make check
make audit
make test-sanitize
make bench
```

---

## License

Licensed under the MIT License. See [LICENSE](./LICENSE).
