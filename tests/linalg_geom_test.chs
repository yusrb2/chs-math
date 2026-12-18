import "../lib/constants.chs"
import "../lib/core.chs"
import "../lib/linalg.chs"
import "../lib/geometry.chs"

test "linalg vector and matrix operations":
    a: LIST<NUMBER> = [1, 2, 3]
    b: LIST<NUMBER> = [4, 5, 6]
    sum_v: call vec_add([a], [b])
    get [sum_v][2] or 0 -> [sv2]
    assert [sv2] is 9
    assert call vec_dot([a], [b]) is 32
    assert call approx_eq(call vec_norm([3, 4]), 5.0, [EPSILON])
    normed: call vec_normalize([3, 4])
    assert call approx_eq(call vec_norm([normed]), 1.0, [EPSILON])
    assert call approx_eq(call vec_cosine_sim([1, 0], [0, 1]), 0.0, [EPSILON])

    cross: call vec3_cross([1, 0, 0], [0, 1, 0])
    get [cross][2] or 0 -> [cz]
    assert [cz] is 1

    id3: call mat_identity(3)
    assert call mat_get([id3], 3, 1, 1) is 1
    assert call mat_get([id3], 3, 0, 2) is 0
    assert call mat3_det([id3]) is 1

    m2: LIST<NUMBER> = [4, 7, 2, 6]
    assert call mat2_det([m2]) is 10
    inv2: call mat2_inv([m2])
    prod: call mat_mul([m2], [inv2], 2, 2, 2)
    assert call approx_eq(call mat_get([prod], 2, 0, 0), 1.0, [EPSILON])
    assert call approx_eq(call mat_get([prod], 2, 0, 1), 0.0, [EPSILON])
    assert call approx_eq(call mat_get([prod], 2, 1, 1), 1.0, [EPSILON])

    mt: call mat_transpose([1, 2, 3, 4, 5, 6], 2, 3)
    assert call mat_get([mt], 2, 2, 1) is 6

test "geometry operations":
    assert call approx_eq(call dist_2d(0, 0, 3, 4), 5.0, [EPSILON])
    assert call approx_eq(call dist_3d(1, 2, 3, 4, 6, 3), 5.0, [EPSILON])
    assert call manhattan_dist_2d(1, 2, 4, 6) is 7
    assert call chebyshev_dist_2d(1, 2, 4, 6) is 4
    assert call approx_eq(call angle_between_vecs([1, 0], [0, 1]), [HALF_PI], [EPSILON])
    assert call point_in_circle(3, 4, 0, 0, 5)
    assert not call point_in_circle(4, 4, 0, 0, 5)
    assert call point_in_aabb(2, 3, 0, 0, 5, 5)
    assert call approx_eq(call polygon_area_shoelace([0, 4, 4, 0], [0, 0, 3, 3]), 12.0, [EPSILON])
    assert call segment_intersection_2d(0, 0, 4, 4, 0, 4, 4, 0)
    assert not call segment_intersection_2d(0, 0, 1, 1, 2, 2, 3, 3)
