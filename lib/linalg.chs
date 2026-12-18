import "./constants.chs"
import "./core.chs"
import "./exp_log.chs"

# Adds two equal-length vectors elementwise. Returns empty list on length mismatch.
# @param a First vector
# @param b Second vector
# @return a + b
# @pure
task vec_add(a: LIST<NUMBER>, b: LIST<NUMBER>) -> LIST<NUMBER>:
    n: count of a
    nb: count of b
    mut out: LIST<NUMBER> = []
    if [n] != [nb]:
        return [out]
    mut i: NUMBER = 0
    repeat [n] times:
        get [a][i] or 0 -> [va]
        get [b][i] or 0 -> [vb]
        add [va] + [vb] to out
        i += 1
    return [out]

# Subtracts vector b from vector a elementwise. Returns empty list on length mismatch.
# @param a First vector
# @param b Second vector
# @return a - b
# @pure
task vec_sub(a: LIST<NUMBER>, b: LIST<NUMBER>) -> LIST<NUMBER>:
    n: count of a
    nb: count of b
    mut out: LIST<NUMBER> = []
    if [n] != [nb]:
        return [out]
    mut i: NUMBER = 0
    repeat [n] times:
        get [a][i] or 0 -> [va]
        get [b][i] or 0 -> [vb]
        add [va] - [vb] to out
        i += 1
    return [out]

# Scales vector v by scalar s.
# @param v Input vector
# @param s Scalar factor
# @return s * v
# @pure
task vec_scale(v: LIST<NUMBER>, s: NUMBER) -> LIST<NUMBER>:
    mut out: LIST<NUMBER> = []
    each x in [v]:
        add [x] * [s] to out
    return [out]

# Computes dot product of equal-length vectors a and b. Returns NaN on mismatch.
# @param a First vector
# @param b Second vector
# @return a . b
# @pure
task vec_dot(a: LIST<NUMBER>, b: LIST<NUMBER>) -> NUMBER:
    n: count of a
    nb: count of b
    if [n] != [nb]:
        return [NAN]
    mut acc: NUMBER = 0
    mut i: NUMBER = 0
    repeat [n] times:
        get [a][i] or 0 -> [va]
        get [b][i] or 0 -> [vb]
        acc += [va] * [vb]
        i += 1
    return [acc]

# Computes Euclidean L2 norm of vector v.
# @param v Input vector
# @return ||v||_2
# @pure
task vec_norm(v: LIST<NUMBER>) -> NUMBER:
    mut acc: NUMBER = 0
    each x in [v]:
        acc += [x] * [x]
    return call sqrt([acc])

# Normalizes vector v to unit length. Returns empty list if norm is zero.
# @param v Input vector
# @return Unit vector v / ||v||_2
# @pure
task vec_normalize(v: LIST<NUMBER>) -> LIST<NUMBER>:
    nrm: call vec_norm([v])
    if [nrm] == 0 or not call is_finite([nrm]):
        empty_v: LIST<NUMBER> = []
        return [empty_v]
    return call vec_scale([v], 1.0 / [nrm])

# Computes Euclidean distance between vectors a and b.
# @param a First vector
# @param b Second vector
# @return ||a - b||_2
# @pure
task vec_distance(a: LIST<NUMBER>, b: LIST<NUMBER>) -> NUMBER:
    if count of a != count of b:
        return [NAN]
    diff: call vec_sub([a], [b])
    return call vec_norm([diff])

# Computes cosine similarity between non-zero vectors a and b in [-1, 1].
# @param a First vector
# @param b Second vector
# @return Cosine similarity, or NaN if zero-norm or length mismatch
# @pure
task vec_cosine_sim(a: LIST<NUMBER>, b: LIST<NUMBER>) -> NUMBER:
    if count of a != count of b or count of a == 0:
        return [NAN]
    na: call vec_norm([a])
    nb: call vec_norm([b])
    if [na] == 0 or [nb] == 0:
        return [NAN]
    d: call vec_dot([a], [b])
    return call clamp([d] / ([na] * [nb]), -1.0, 1.0)

# Computes 3D cross product a x b. Returns empty list if either vector length != 3.
# @param a 3D vector [ax, ay, az]
# @param b 3D vector [bx, by, bz]
# @return 3D cross product [cx, cy, cz]
# @pure
task vec3_cross(a: LIST<NUMBER>, b: LIST<NUMBER>) -> LIST<NUMBER>:
    mut out: LIST<NUMBER> = []
    if count of a != 3 or count of b != 3:
        return [out]
    get [a][0] or 0 -> [ax]
    get [a][1] or 0 -> [ay]
    get [a][2] or 0 -> [az]
    get [b][0] or 0 -> [bx]
    get [b][1] or 0 -> [by]
    get [b][2] or 0 -> [bz]
    add [ay] * [bz] - [az] * [by] to out
    add [az] * [bx] - [ax] * [bz] to out
    add [ax] * [by] - [ay] * [bx] to out
    return [out]

# Creates a rows x cols flat row-major zero matrix.
# @param rows Number of rows (>= 0)
# @param cols Number of columns (>= 0)
# @return Flat matrix of zeros
# @pure
task mat_zeros(rows: NUMBER, cols: NUMBER) -> LIST<NUMBER>:
    mut out: LIST<NUMBER> = []
    if [rows] <= 0 or [cols] <= 0:
        return [out]
    total: call floor([rows]) * call floor([cols])
    repeat [total] times:
        add 0 to out
    return [out]

# Creates an n x n identity matrix in flat row-major order.
# @param n Matrix dimension (>= 0)
# @return Flat n x n identity matrix
# @pure
task mat_identity(n: NUMBER) -> LIST<NUMBER>:
    mut out: LIST<NUMBER> = []
    if [n] <= 0:
        return [out]
    nn: call floor([n])
    total: [nn] * [nn]
    mut i: NUMBER = 0
    repeat [total] times:
        r: call floor([i] / [nn])
        c: [i] % [nn]
        if [r] == [c]:
            add 1 to out
        else:
            add 0 to out
        i += 1
    return [out]

# Reads element (r, c) from a flat row-major matrix of width cols.
# @param m Flat matrix
# @param cols Column count
# @param r Row index (0-based)
# @param c Column index (0-based)
# @return Element m[r, c], or NaN if out of bounds
# @pure
task mat_get(m: LIST<NUMBER>, cols: NUMBER, r: NUMBER, c: NUMBER) -> NUMBER:
    if [cols] <= 0 or [r] < 0 or [c] < 0 or [c] >= [cols]:
        return [NAN]
    idx: [r] * [cols] + [c]
    if [idx] >= count of m:
        return [NAN]
    get [m][idx] or 0 -> [v]
    return [v]

# Returns a copy of flat matrix m with m[r, c] replaced by val.
# @param m Flat matrix
# @param cols Column count
# @param r Row index
# @param c Column index
# @param val New value
# @return Updated flat matrix
# @pure
task mat_set(m: LIST<NUMBER>, cols: NUMBER, r: NUMBER, c: NUMBER, val: NUMBER) -> LIST<NUMBER>:
    target: [r] * [cols] + [c]
    mut out: LIST<NUMBER> = []
    mut i: NUMBER = 0
    each elem in [m]:
        if [i] == [target] and [r] >= 0 and [c] >= 0 and [c] < [cols]:
            add [val] to out
        else:
            add [elem] to out
        i += 1
    return [out]

# Adds two flat matrices of identical size.
# @param a First matrix
# @param b Second matrix
# @return a + b
# @pure
task mat_add(a: LIST<NUMBER>, b: LIST<NUMBER>) -> LIST<NUMBER>:
    return call vec_add([a], [b])

# Subtracts flat matrix b from a.
# @param a First matrix
# @param b Second matrix
# @return a - b
# @pure
task mat_sub(a: LIST<NUMBER>, b: LIST<NUMBER>) -> LIST<NUMBER>:
    return call vec_sub([a], [b])

# Scales flat matrix m by scalar s.
# @param m Input matrix
# @param s Scalar factor
# @return s * m
# @pure
task mat_scale(m: LIST<NUMBER>, s: NUMBER) -> LIST<NUMBER>:
    return call vec_scale([m], [s])

# Transposes a rows x cols flat row-major matrix into cols x rows.
# @param m Flat matrix
# @param rows Row count
# @param cols Column count
# @return Transposed flat matrix
# @pure
task mat_transpose(m: LIST<NUMBER>, rows: NUMBER, cols: NUMBER) -> LIST<NUMBER>:
    mut out: LIST<NUMBER> = []
    if [rows] <= 0 or [cols] <= 0 or count of m != [rows] * [cols]:
        return [out]
    mut c: NUMBER = 0
    repeat [cols] times:
        mut r: NUMBER = 0
        repeat [rows] times:
            v: call mat_get([m], [cols], [r], [c])
            add [v] to out
            r += 1
        c += 1
    return [out]

# Computes dot product of row r of A (width a_cols) and column c of B (width b_cols).
# @param a Matrix A
# @param b Matrix B
# @param a_cols Shared inner dimension
# @param b_cols Column count of B
# @param r Row index in A
# @param c Column index in B
# @return Entry (r, c) of A * B
# @pure
task mat_mul_entry(a: LIST<NUMBER>, b: LIST<NUMBER>, a_cols: NUMBER, b_cols: NUMBER, r: NUMBER, c: NUMBER) -> NUMBER:
    mut acc: NUMBER = 0
    mut k: NUMBER = 0
    repeat [a_cols] times:
        va: call mat_get([a], [a_cols], [r], [k])
        vb: call mat_get([b], [b_cols], [k], [c])
        acc += [va] * [vb]
        k += 1
    return [acc]

# Multiplies an a_rows x a_cols matrix A by an a_cols x b_cols matrix B.
# @param a Matrix A
# @param b Matrix B
# @param a_rows Rows of A
# @param a_cols Columns of A (and rows of B)
# @param b_cols Columns of B
# @return Product matrix A * B (a_rows x b_cols), or empty on dimension mismatch
# @pure
task mat_mul(a: LIST<NUMBER>, b: LIST<NUMBER>, a_rows: NUMBER, a_cols: NUMBER, b_cols: NUMBER) -> LIST<NUMBER>:
    mut out: LIST<NUMBER> = []
    if [a_rows] <= 0 or [a_cols] <= 0 or [b_cols] <= 0:
        return [out]
    if count of a != [a_rows] * [a_cols] or count of b != [a_cols] * [b_cols]:
        return [out]
    mut r: NUMBER = 0
    repeat [a_rows] times:
        mut c: NUMBER = 0
        repeat [b_cols] times:
            entry: call mat_mul_entry([a], [b], [a_cols], [b_cols], [r], [c])
            add [entry] to out
            c += 1
        r += 1
    return [out]

# Computes determinant of a 2x2 flat matrix [a, b, c, d].
# @param m 4-element flat matrix
# @return a*d - b*c, or NaN if length != 4
# @pure
task mat2_det(m: LIST<NUMBER>) -> NUMBER:
    if count of m != 4:
        return [NAN]
    get [m][0] or 0 -> [m0]
    get [m][1] or 0 -> [m1]
    get [m][2] or 0 -> [m2]
    get [m][3] or 0 -> [m3]
    return [m0] * [m3] - [m1] * [m2]

# Computes inverse of a 2x2 flat matrix. Returns empty list if singular or invalid length.
# @param m 4-element flat matrix
# @return Inverse 2x2 matrix
# @pure
task mat2_inv(m: LIST<NUMBER>) -> LIST<NUMBER>:
    mut out: LIST<NUMBER> = []
    if count of m != 4:
        return [out]
    det: call mat2_det([m])
    if [det] == 0 or call is_nan([det]):
        return [out]
    get [m][0] or 0 -> [m0]
    get [m][1] or 0 -> [m1]
    get [m][2] or 0 -> [m2]
    get [m][3] or 0 -> [m3]
    inv_d: 1.0 / [det]
    add [m3] * [inv_d] to out
    add -[m1] * [inv_d] to out
    add -[m2] * [inv_d] to out
    add [m0] * [inv_d] to out
    return [out]

# Computes determinant of a 3x3 flat matrix.
# @param m 9-element flat matrix
# @return Determinant, or NaN if length != 9
# @pure
task mat3_det(m: LIST<NUMBER>) -> NUMBER:
    if count of m != 9:
        return [NAN]
    get [m][0] or 0 -> [m0]
    get [m][1] or 0 -> [m1]
    get [m][2] or 0 -> [m2]
    get [m][3] or 0 -> [m3]
    get [m][4] or 0 -> [m4]
    get [m][5] or 0 -> [m5]
    get [m][6] or 0 -> [m6]
    get [m][7] or 0 -> [m7]
    get [m][8] or 0 -> [m8]
    return [m0] * ([m4] * [m8] - [m5] * [m7]) - [m1] * ([m3] * [m8] - [m5] * [m6]) + [m2] * ([m3] * [m7] - [m4] * [m6])
