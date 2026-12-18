import "../lib/constants.chs"
import "../lib/trig.chs"
import "../lib/exp_log.chs"
import "../lib/number_theory.chs"
import "../lib/stats.chs"
import "../lib/linalg.chs"

# Benchmark 1: Trigonometry (10,000 sin/cos pairs)
t0: timestamp
mut trig_acc: NUMBER = 0
mut i: NUMBER = 0
repeat 10000 times:
    x: [i] * 0.001
    trig_acc += call sin([x]) + call cos([x])
    i += 1
t1: timestamp
trig_ms: ([t1] - [t0]) * 1000.0
show "trig_10k: acc=[trig_acc] elapsed_ms=[trig_ms]"

# Benchmark 2: Vector dot product (1,000 iterations of 64-element vectors)
mut va: LIST<NUMBER> = []
mut vb: LIST<NUMBER> = []
mut k: NUMBER = 0
repeat 64 times:
    add [k] * 0.5 to va
    add ([k] + 1.0) * 0.25 to vb
    k += 1

t2: timestamp
mut dot_acc: NUMBER = 0
repeat 1000 times:
    dot_acc += call vec_dot([va], [vb])
t3: timestamp
dot_ms: ([t3] - [t2]) * 1000.0
show "vec_dot_64x1k: acc=[dot_acc] elapsed_ms=[dot_ms]"

# Benchmark 3: 4x4 Matrix multiplication (500 iterations)
m1: call mat_identity(4)
m2: call mat_scale([m1], 2.0)
t4: timestamp
mut mat_acc: NUMBER = 0
repeat 500 times:
    prod: call mat_mul([m1], [m2], 4, 4, 4)
    mat_acc += call mat_get([prod], 4, 0, 0)
t5: timestamp
mat_ms: ([t5] - [t4]) * 1000.0
show "mat_mul_4x4x500: acc=[mat_acc] elapsed_ms=[mat_ms]"

# Benchmark 4: Welford sample variance (500 iterations on 16-element sample)
sample: LIST<NUMBER> = [2, 4, 4, 4, 5, 5, 7, 9, 10, 11, 13, 15, 16, 18, 20, 22]
t6: timestamp
mut var_acc: NUMBER = 0
repeat 500 times:
    var_acc += call variance_sample([sample])
t7: timestamp
stats_ms: ([t7] - [t6]) * 1000.0
show "stats_var_500: acc=[var_acc] elapsed_ms=[stats_ms]"

# Benchmark 5: Primes up to 2,000
t8: timestamp
mut prime_cnt: NUMBER = 0
mut p: NUMBER = 2
repeat 1999 times:
    if call is_prime([p]):
        prime_cnt += 1
    p += 1
t9: timestamp
prime_ms: ([t9] - [t8]) * 1000.0
show "primes_2k: count=[prime_cnt] elapsed_ms=[prime_ms]"
