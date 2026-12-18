#ifndef CHS_MATH_H
#define CHS_MATH_H

#include <stdbool.h>
#include <stdint.h>

#ifdef __cplusplus
extern "C" {
#endif

/* IEEE-754 classification and bit-level helpers */
bool chs_is_nan(double x);
bool chs_is_inf(double x);
bool chs_is_finite(double x);
int chs_signbit(double x);
double chs_nan_value(void);
double chs_pos_inf_value(void);
double chs_neg_inf_value(void);

/* C99 libm wrappers */
double chs_sin(double x);
double chs_cos(double x);
double chs_tan(double x);
double chs_asin(double x);
double chs_acos(double x);
double chs_atan(double x);
double chs_atan2(double y, double x);

double chs_sinh(double x);
double chs_cosh(double x);
double chs_tanh(double x);
double chs_asinh(double x);
double chs_acosh(double x);
double chs_atanh(double x);

double chs_exp(double x);
double chs_exp2(double x);
double chs_expm1(double x);
double chs_log(double x);
double chs_log10(double x);
double chs_log2(double x);
double chs_log1p(double x);
double chs_pow(double base, double exp_val);
double chs_sqrt(double x);
double chs_cbrt(double x);
double chs_hypot(double x, double y);
double chs_fma(double a, double b, double c);
double chs_erf(double x);
double chs_erfc(double x);

/* Deterministic 64-bit PRNG primitives */
uint64_t chs_splitmix64(uint64_t *state);
uint64_t chs_xorshift64star(uint64_t *state);
double chs_u64_to_unit_f64(uint64_t x);

#ifdef __cplusplus
}
#endif

#endif /* CHS_MATH_H */
