import "../lib/constants.chs"
import "../lib/core.chs"
import "../lib/stats.chs"

test "stats descriptive and inferential":
    xs: LIST<NUMBER> = [4, 1, 7, 2, 7]
    assert call sum([xs]) is 21
    assert call approx_eq(call mean([xs]), 4.2, [EPSILON])
    assert call min_list([xs]) is 1
    assert call max_list([xs]) is 7
    assert call range([xs]) is 6
    assert call median([xs]) is 4
    assert call mode([xs]) is 7
    # Ensure xs was not mutated by median/mode
    get [xs][0] or 0 -> [first_x]
    assert [first_x] is 4

    vals: LIST<NUMBER> = [10, 20, 30]
    wts: LIST<NUMBER> = [1, 2, 1]
    assert call approx_eq(call weighted_mean([vals], [wts]), 20.0, [EPSILON])

    welford_xs: LIST<NUMBER> = [2, 4, 4, 4, 5, 5, 7, 9]
    assert call approx_eq(call variance_pop([welford_xs]), 4.0, [EPSILON])
    assert call approx_eq(call stddev_pop([welford_xs]), 2.0, [EPSILON])
    assert call approx_eq(call variance_sample([welford_xs]), 4.571428571428571, 0.00000001)
    assert call approx_eq(call percentile([10, 20, 30, 40], 25), 17.5, [EPSILON])

    ys: LIST<NUMBER> = [2, 4, 6, 8]
    zs: LIST<NUMBER> = [1, 2, 3, 4]
    assert call approx_eq(call pearson_corr([ys], [zs]), 1.0, [EPSILON])
    assert call approx_eq(call normal_cdf(0, 0, 1), 0.5, 0.000000001)
    assert call approx_eq(call normal_pdf(0, 0, 1), 0.3989422804014327, 0.000000001)
    assert call approx_eq(call z_score(115, 100, 15), 1.0, [EPSILON])
