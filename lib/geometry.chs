import "./constants.chs"
import "./core.chs"
import "./exp_log.chs"
import "./trig.chs"
import "./linalg.chs"

# Computes 2D Euclidean distance between (x1, y1) and (x2, y2).
# @param x1 First point X
# @param y1 First point Y
# @param x2 Second point X
# @param y2 Second point Y
# @return Euclidean distance
# @pure
task dist_2d(x1: NUMBER, y1: NUMBER, x2: NUMBER, y2: NUMBER) -> NUMBER:
    return call hypot([x2] - [x1], [y2] - [y1])

# Computes 3D Euclidean distance between (x1, y1, z1) and (x2, y2, z2).
# @param x1 First point X
# @param y1 First point Y
# @param z1 First point Z
# @param x2 Second point X
# @param y2 Second point Y
# @param z2 Second point Z
# @return 3D Euclidean distance
# @pure
task dist_3d(x1: NUMBER, y1: NUMBER, z1: NUMBER, x2: NUMBER, y2: NUMBER, z2: NUMBER) -> NUMBER:
    dx: [x2] - [x1]
    dy: [y2] - [y1]
    dz: [z2] - [z1]
    return call sqrt([dx] * [dx] + [dy] * [dy] + [dz] * [dz])

# Computes 2D Manhattan (L1) distance |x2 - x1| + |y2 - y1|.
# @param x1 First point X
# @param y1 First point Y
# @param x2 Second point X
# @param y2 Second point Y
# @return Manhattan distance
# @pure
task manhattan_dist_2d(x1: NUMBER, y1: NUMBER, x2: NUMBER, y2: NUMBER) -> NUMBER:
    return call abs([x2] - [x1]) + call abs([y2] - [y1])

# Computes 2D Chebyshev (L_inf) distance max(|x2 - x1|, |y2 - y1|).
# @param x1 First point X
# @param y1 First point Y
# @param x2 Second point X
# @param y2 Second point Y
# @return Chebyshev distance
# @pure
task chebyshev_dist_2d(x1: NUMBER, y1: NUMBER, x2: NUMBER, y2: NUMBER) -> NUMBER:
    return call max(call abs([x2] - [x1]), call abs([y2] - [y1]))

# Computes angle in radians [0, PI] between non-zero vectors a and b.
# @param a First vector
# @param b Second vector
# @return Angle in radians, or NaN if zero-norm or mismatch
# @pure
task angle_between_vecs(a: LIST<NUMBER>, b: LIST<NUMBER>) -> NUMBER:
    cs: call vec_cosine_sim([a], [b])
    if call is_nan([cs]):
        return [NAN]
    return call acos([cs])

# Tests whether point (px, py) lies inside or on circle (cx, cy, r).
# @param px Point X
# @param py Point Y
# @param cx Circle center X
# @param cy Circle center Y
# @param r Circle radius (>= 0)
# @return True if inside or on boundary
# @pure
task point_in_circle(px: NUMBER, py: NUMBER, cx: NUMBER, cy: NUMBER, r: NUMBER) -> FLAG:
    if [r] < 0 or call is_nan([r]):
        return false
    return call dist_2d([px], [py], [cx], [cy]) <= [r]

# Tests whether point (px, py) lies inside or on axis-aligned bounding box.
# @param px Point X
# @param py Point Y
# @param min_x Box left X
# @param min_y Box bottom Y
# @param max_x Box right X
# @param max_y Box top Y
# @return True if inside or on boundary
# @pure
task point_in_aabb(px: NUMBER, py: NUMBER, min_x: NUMBER, min_y: NUMBER, max_x: NUMBER, max_y: NUMBER) -> FLAG:
    if [min_x] > [max_x] or [min_y] > [max_y]:
        return false
    return [px] >= [min_x] and [px] <= [max_x] and [py] >= [min_y] and [py] <= [max_y]

# Computes polygon area using the Shoelace formula.
# @param xs Ordered vertex X coordinates
# @param ys Ordered vertex Y coordinates
# @return Non-negative polygon area, or NaN if < 3 vertices or length mismatch
# @pure
task polygon_area_shoelace(xs: LIST<NUMBER>, ys: LIST<NUMBER>) -> NUMBER:
    n: count of xs
    if [n] < 3 or [n] != count of ys:
        return [NAN]
    mut acc: NUMBER = 0
    mut i: NUMBER = 0
    repeat [n] times:
        j: ([i] + 1) % [n]
        get [xs][i] or 0 -> [xi]
        get [ys][i] or 0 -> [yi]
        get [xs][j] or 0 -> [xj]
        get [ys][j] or 0 -> [yj]
        acc += [xi] * [yj] - [xj] * [yi]
        i += 1
    return 0.5 * call abs([acc])

# Returns orientation of ordered triplet (p, q, r): 0 = collinear, 1 = clockwise, 2 = counter-clockwise.
# @param px Point P X
# @param py Point P Y
# @param qx Point Q X
# @param qy Point Q Y
# @param rx Point R X
# @param ry Point R Y
# @return Orientation code (0, 1, or 2)
# @pure
task orientation_2d(px: NUMBER, py: NUMBER, qx: NUMBER, qy: NUMBER, rx: NUMBER, ry: NUMBER) -> NUMBER:
    val: ([qy] - [py]) * ([rx] - [qx]) - ([qx] - [px]) * ([ry] - [qy])
    if call abs([val]) <= [EPSILON]:
        return 0
    if [val] > 0:
        return 1
    return 2

# Checks whether point (qx, qy) lies on segment (px, py)-(rx, ry) assuming collinearity.
# @param px Segment start X
# @param py Segment start Y
# @param qx Query X
# @param qy Query Y
# @param rx Segment end X
# @param ry Segment end Y
# @return True if Q lies on segment PR
# @pure
task on_segment_2d(px: NUMBER, py: NUMBER, qx: NUMBER, qy: NUMBER, rx: NUMBER, ry: NUMBER) -> FLAG:
    lo_x: call min([px], [rx])
    hi_x: call max([px], [rx])
    lo_y: call min([py], [ry])
    hi_y: call max([py], [ry])
    return [qx] >= [lo_x] and [qx] <= [hi_x] and [qy] >= [lo_y] and [qy] <= [hi_y]

# Tests whether 2D closed line segments AB and CD intersect.
# @param ax Segment 1 start X
# @param ay Segment 1 start Y
# @param bx Segment 1 end X
# @param by Segment 1 end Y
# @param cx Segment 2 start X
# @param cy Segment 2 start Y
# @param dx Segment 2 end X
# @param dy Segment 2 end Y
# @return True if segments AB and CD intersect
# @pure
task segment_intersection_2d(ax: NUMBER, ay: NUMBER, bx: NUMBER, by: NUMBER, cx: NUMBER, cy: NUMBER, dx: NUMBER, dy: NUMBER) -> FLAG:
    o1: call orientation_2d([ax], [ay], [bx], [by], [cx], [cy])
    o2: call orientation_2d([ax], [ay], [bx], [by], [dx], [dy])
    o3: call orientation_2d([cx], [cy], [dx], [dy], [ax], [ay])
    o4: call orientation_2d([cx], [cy], [dx], [dy], [bx], [by])
    if [o1] != [o2] and [o3] != [o4]:
        return true
    if [o1] == 0 and call on_segment_2d([ax], [ay], [cx], [cy], [bx], [by]):
        return true
    if [o2] == 0 and call on_segment_2d([ax], [ay], [dx], [dy], [bx], [by]):
        return true
    if [o3] == 0 and call on_segment_2d([cx], [cy], [ax], [ay], [dx], [dy]):
        return true
    if [o4] == 0 and call on_segment_2d([cx], [cy], [bx], [by], [dx], [dy]):
        return true
    return false
