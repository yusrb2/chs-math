#define _POSIX_C_SOURCE 200809L
#include "chs_math.h"

#include <math.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

bool chs_is_nan(double x) {
    return isnan(x) != 0;
}

bool chs_is_inf(double x) {
    return isinf(x) != 0;
}

bool chs_is_finite(double x) {
    return isfinite(x) != 0;
}

int chs_signbit(double x) {
    return signbit(x) != 0 ? 1 : 0;
}

double chs_nan_value(void) {
    return (double)NAN;
}

double chs_pos_inf_value(void) {
    return (double)INFINITY;
}

double chs_neg_inf_value(void) {
    return -(double)INFINITY;
}

double chs_sin(double x) { return sin(x); }
double chs_cos(double x) { return cos(x); }
double chs_tan(double x) { return tan(x); }
double chs_asin(double x) { return asin(x); }
double chs_acos(double x) { return acos(x); }
double chs_atan(double x) { return atan(x); }
double chs_atan2(double y, double x) { return atan2(y, x); }

double chs_sinh(double x) { return sinh(x); }
double chs_cosh(double x) { return cosh(x); }
double chs_tanh(double x) { return tanh(x); }
double chs_asinh(double x) { return asinh(x); }
double chs_acosh(double x) { return acosh(x); }
double chs_atanh(double x) { return atanh(x); }

double chs_exp(double x) { return exp(x); }
double chs_exp2(double x) { return exp2(x); }
double chs_expm1(double x) { return expm1(x); }
double chs_log(double x) { return log(x); }
double chs_log10(double x) { return log10(x); }
double chs_log2(double x) { return log2(x); }
double chs_log1p(double x) { return log1p(x); }
double chs_pow(double base, double exp_val) { return pow(base, exp_val); }
double chs_sqrt(double x) { return sqrt(x); }
double chs_cbrt(double x) { return cbrt(x); }
double chs_hypot(double x, double y) { return hypot(x, y); }
double chs_fma(double a, double b, double c) { return fma(a, b, c); }
double chs_erf(double x) { return erf(x); }
double chs_erfc(double x) { return erfc(x); }

uint64_t chs_splitmix64(uint64_t *state) {
    uint64_t z = (*state += UINT64_C(0x9e3779b97f4a7c15));
    z = (z ^ (z >> 30)) * UINT64_C(0xbf58476d1ce4e5b9);
    z = (z ^ (z >> 27)) * UINT64_C(0x94d049bb133111eb);
    return z ^ (z >> 31);
}

uint64_t chs_xorshift64star(uint64_t *state) {
    uint64_t x = *state;
    if (x == 0) {
        x = UINT64_C(0x9e3779b97f4a7c15);
    }
    x ^= x >> 12;
    x ^= x << 25;
    x ^= x >> 27;
    *state = x;
    return x * UINT64_C(0x2545F4914F6CDD1D);
}

double chs_u64_to_unit_f64(uint64_t x) {
    return (double)(x >> 11) * (1.0 / 9007199254740992.0);
}

#ifdef CHS_MATH_CLI
static int parse_f64(const char *s, double *out) {
    char *end = NULL;
    double v = strtod(s, &end);
    if (!s || *s == '\0' || (end && *end != '\0')) {
        return 0;
    }
    *out = v;
    return 1;
}

int main(int argc, char **argv) {
    if (argc < 3) {
        fprintf(stderr, "Usage: chs_math_rt <op> <arg1> [arg2] [arg3]\n");
        return 2;
    }
    const char *op = argv[1];
    double a = 0.0, b = 0.0, c = 0.0;
    if (!parse_f64(argv[2], &a)) {
        fprintf(stderr, "Invalid number: %s\n", argv[2]);
        return 2;
    }
    if (argc >= 4 && !parse_f64(argv[3], &b)) {
        fprintf(stderr, "Invalid number: %s\n", argv[3]);
        return 2;
    }
    if (argc >= 5 && !parse_f64(argv[4], &c)) {
        fprintf(stderr, "Invalid number: %s\n", argv[4]);
        return 2;
    }

    if (strcmp(op, "sin") == 0) printf("%.17g\n", chs_sin(a));
    else if (strcmp(op, "cos") == 0) printf("%.17g\n", chs_cos(a));
    else if (strcmp(op, "tan") == 0) printf("%.17g\n", chs_tan(a));
    else if (strcmp(op, "asin") == 0) printf("%.17g\n", chs_asin(a));
    else if (strcmp(op, "acos") == 0) printf("%.17g\n", chs_acos(a));
    else if (strcmp(op, "atan") == 0) printf("%.17g\n", chs_atan(a));
    else if (strcmp(op, "atan2") == 0 && argc >= 4) printf("%.17g\n", chs_atan2(a, b));
    else if (strcmp(op, "exp") == 0) printf("%.17g\n", chs_exp(a));
    else if (strcmp(op, "expm1") == 0) printf("%.17g\n", chs_expm1(a));
    else if (strcmp(op, "log") == 0) printf("%.17g\n", chs_log(a));
    else if (strcmp(op, "log1p") == 0) printf("%.17g\n", chs_log1p(a));
    else if (strcmp(op, "pow") == 0 && argc >= 4) printf("%.17g\n", chs_pow(a, b));
    else if (strcmp(op, "sqrt") == 0) printf("%.17g\n", chs_sqrt(a));
    else if (strcmp(op, "cbrt") == 0) printf("%.17g\n", chs_cbrt(a));
    else if (strcmp(op, "hypot") == 0 && argc >= 4) printf("%.17g\n", chs_hypot(a, b));
    else if (strcmp(op, "fma") == 0 && argc >= 5) printf("%.17g\n", chs_fma(a, b, c));
    else if (strcmp(op, "erf") == 0) printf("%.17g\n", chs_erf(a));
    else if (strcmp(op, "splitmix64") == 0) {
        uint64_t st = (uint64_t)a;
        uint64_t r = chs_splitmix64(&st);
        printf("%llu %.17g\n", (unsigned long long)st, chs_u64_to_unit_f64(r));
    } else {
        fprintf(stderr, "Unknown operation or missing args: %s\n", op);
        return 2;
    }
    return 0;
}
#endif
