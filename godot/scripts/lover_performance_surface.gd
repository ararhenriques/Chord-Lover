class_name LoverPerformanceSurface
extends RadialPerformanceSurface

const HEART_START_ANGLE := deg_to_rad(-176.0)
const HEART_END_ANGLE := deg_to_rad(-88.0)
const HEART_ARC_STEPS := 14
const SEPARATOR_2_ANGLE := deg_to_rad(-143.0)
const SEPARATOR_4_ANGLE := deg_to_rad(-132.0)
const SEPARATOR_6_ANGLE := deg_to_rad(-121.0)

var separator_segments: Dictionary = {}

func _ready() -> void:
    clip_contents = true
    super._ready()

func _rebuild_pad_rects() -> void:
    pad_rects.clear()
    pad_polygons.clear()
    label_positions.clear()
    separator_segments.clear()
    if size.x <= 0.0 or size.y <= 0.0:
        return

    # The heart's point sits beyond the bottom-right bezel and acts as the
    # shared pivot. A varying outer radius produces two lobes and the cleft
    # between degrees 3 and 5 while preserving radial swipe ergonomics.
    var origin := Vector2(size.x * 1.085, size.y * 1.18)
    var inner_radius := size.y * 0.28
    var base_outer_radius := minf(size.y * 1.08, size.x * 0.83)
    # The reference heart is not a conventional radial fan. Its 1/3 split is
    # vertical and its 5/7 split is horizontal; only the middle split remains
    # diagonal. Each raised key continues the exact axis of its division line.
    var boundary_angles := PackedFloat32Array([
        HEART_START_ANGLE - deg_to_rad(7.0),
        SEPARATOR_2_ANGLE,
        SEPARATOR_4_ANGLE,
        SEPARATOR_6_ANGLE,
        HEART_END_ANGLE + deg_to_rad(7.0),
    ])
    var boundary_outer: Array[Vector2] = []
    for angle in boundary_angles:
        var radius := _heart_outer_radius(base_outer_radius, angle)
        boundary_outer.append(origin + Vector2(cos(angle), sin(angle)) * radius)

    # Offset the two orthogonal divisions independently, as drawn: moving 2
    # right gives degree 1 more playing area, while lowering 6 opens degree 7.
    boundary_outer[1].x += size.x * 0.055
    boundary_outer[3].y = maxf(boundary_outer[3].y, size.y * 0.34)

    var boundary_inner: Array[Vector2] = []
    boundary_inner.append(origin + Vector2(cos(boundary_angles[0]), sin(boundary_angles[0])) * inner_radius)
    boundary_inner.append(Vector2(boundary_outer[1].x, size.y * 0.70))
    boundary_inner.append(origin + Vector2(cos(SEPARATOR_4_ANGLE), sin(SEPARATOR_4_ANGLE)) * (base_outer_radius * 0.69))
    boundary_inner.append(Vector2(size.x * 0.84, boundary_outer[3].y))
    boundary_inner.append(origin + Vector2(cos(boundary_angles[4]), sin(boundary_angles[4])) * inner_radius)

    # Extend the two orthogonal raised keys five percent farther into the
    # heart. Their matching separators begin at the newly extended tips.
    boundary_inner[1].y -= ((size.y * 1.22) - boundary_inner[1].y) * 0.05
    boundary_inner[3].x -= ((size.x * 1.18) - boundary_inner[3].x) * 0.05

    separator_segments[2] = PackedVector2Array([boundary_outer[1], boundary_inner[1]])
    separator_segments[4] = PackedVector2Array([boundary_outer[2], boundary_inner[2]])
    separator_segments[6] = PackedVector2Array([boundary_outer[3], boundary_inner[3]])

    # Start with one continuous heart and partition it with the three axes.
    # This keeps the lobes completely filled while allowing the outer two
    # separators to ignore the off-screen radial pivot.
    var heart := _make_full_heart(
        origin,
        inner_radius,
        base_outer_radius,
        boundary_angles[0],
        boundary_angles[4])
    var vertical_a := Vector2(boundary_outer[1].x, -size.y)
    var vertical_b := Vector2(boundary_outer[1].x, size.y * 2.0)
    var horizontal_a := Vector2(-size.x, boundary_outer[3].y)
    var horizontal_b := Vector2(size.x * 2.0, boundary_outer[3].y)
    var right_of_2 := _clip_half_plane(heart, vertical_a, vertical_b, false)
    var central := _clip_half_plane(right_of_2, horizontal_a, horizontal_b, true)
    pad_polygons[1] = _clip_half_plane(heart, vertical_a, vertical_b, true)
    pad_polygons[7] = _clip_half_plane(right_of_2, horizontal_a, horizontal_b, false)
    pad_polygons[3] = _clip_half_plane(central, boundary_outer[2], boundary_inner[2], true)
    pad_polygons[5] = _clip_half_plane(central, boundary_outer[2], boundary_inner[2], false)

    var key_width := minf(size.x, size.y) * 0.115
    var key_2_end := Vector2(boundary_inner[1].x, size.y * 1.22)
    var key_4_end := origin + (origin - boundary_inner[2]).normalized() * (size.y * 0.12)
    var key_6_end := Vector2(size.x * 1.18, boundary_inner[3].y)
    pad_polygons[2] = _make_strip(boundary_inner[1], key_2_end, key_width * 0.5)
    pad_polygons[4] = _make_strip(boundary_inner[2], key_4_end, key_width * 0.48)
    pad_polygons[6] = _make_strip(boundary_inner[3], key_6_end, key_width * 0.5)
    label_positions[2] = boundary_inner[1].lerp(key_2_end, 0.43)
    label_positions[4] = boundary_inner[2].lerp(key_4_end, 0.42)
    label_positions[6] = boundary_inner[3].lerp(key_6_end, 0.43)
    label_positions[1] = _pick_label_position(
        pad_polygons[1],
        Vector2(boundary_outer[1].x - size.x * 0.11, size.y * 0.88))
    label_positions[3] = _pick_label_position(
        pad_polygons[3],
        Vector2(boundary_outer[1].x + size.x * 0.09, size.y * 0.76))
    label_positions[5] = _pick_label_position(
        pad_polygons[5],
        Vector2(size.x * 0.74, size.y * 0.49))
    label_positions[7] = _pick_label_position(
        pad_polygons[7],
        Vector2(size.x * 0.90, size.y * 0.18))
    _apply_horizontal_mirror()
    if left_handed:
        for degree in separator_segments.keys():
            separator_segments[degree] = _mirror_polygon(separator_segments[degree])

func _make_full_heart(
        origin: Vector2,
        inner_radius: float,
        base_outer_radius: float,
        angle_a: float,
        angle_b: float) -> PackedVector2Array:
    var polygon := PackedVector2Array()
    var steps := HEART_ARC_STEPS * 4
    for step in range(steps + 1):
        var amount := float(step) / float(steps)
        var angle := lerpf(angle_a, angle_b, amount)
        var outer_radius := _heart_outer_radius(base_outer_radius, angle)
        polygon.append(origin + Vector2(cos(angle), sin(angle)) * outer_radius)
    for step in range(steps, -1, -1):
        var amount := float(step) / float(steps)
        var angle := lerpf(angle_a, angle_b, amount)
        polygon.append(origin + Vector2(cos(angle), sin(angle)) * inner_radius)
    return polygon

func _clip_half_plane(
        polygon: PackedVector2Array,
        line_a: Vector2,
        line_b: Vector2,
        keep_left: bool) -> PackedVector2Array:
    var result := PackedVector2Array()
    if polygon.is_empty():
        return result
    var line_direction := line_b - line_a
    var previous: Vector2 = polygon[polygon.size() - 1]
    var previous_side := line_direction.cross(previous - line_a)
    var previous_inside := previous_side >= -0.001 if keep_left else previous_side <= 0.001
    for current in polygon:
        var current_side := line_direction.cross(current - line_a)
        var current_inside := current_side >= -0.001 if keep_left else current_side <= 0.001
        if current_inside != previous_inside:
            var denominator := previous_side - current_side
            if not is_zero_approx(denominator):
                var amount := clampf(previous_side / denominator, 0.0, 1.0)
                result.append(previous.lerp(current, amount))
        if current_inside:
            result.append(current)
        previous = current
        previous_side = current_side
        previous_inside = current_inside
    return result

func _pick_label_position(polygon: PackedVector2Array, preferred: Vector2) -> Vector2:
    if Geometry2D.is_point_in_polygon(preferred, polygon):
        return preferred
    var bounds := Rect2(polygon[0], Vector2.ZERO)
    for point in polygon:
        bounds = bounds.expand(point)
    var closest := polygon[0]
    var closest_distance := INF
    for row in range(1, 8):
        for column in range(1, 8):
            var candidate := bounds.position + bounds.size * Vector2(float(column) / 8.0, float(row) / 8.0)
            if Geometry2D.is_point_in_polygon(candidate, polygon):
                var distance := candidate.distance_squared_to(preferred)
                if distance < closest_distance:
                    closest = candidate
                    closest_distance = distance
    return closest

func _make_strip(tip: Vector2, offscreen_end: Vector2, half_width: float) -> PackedVector2Array:
    var direction := (offscreen_end - tip).normalized()
    var perpendicular := Vector2(-direction.y, direction.x) * half_width
    return PackedVector2Array([
        tip + perpendicular,
        tip - perpendicular,
        offscreen_end - perpendicular,
        offscreen_end + perpendicular,
    ])

func _strum_fraction(degree: int, position: Vector2) -> float:
    var direction := Vector2.UP
    if degree in [4, 5]:
        direction = Vector2(cos(SEPARATOR_4_ANGLE), sin(SEPARATOR_4_ANGLE)).normalized()
    elif degree in [6, 7]:
        direction = Vector2.LEFT
    if left_handed:
        direction.x = -direction.x
    return _projected_strum_fraction(degree, position, direction)

func _draw_inversion_badge(degree: int, center: Vector2) -> void:
    if degree == 6:
        center = label_positions.get(6, center) + Vector2(34.0 if left_handed else -34.0, 6.0)
    super._draw_inversion_badge(degree, center)

func _projected_strum_fraction(degree: int, position: Vector2, direction: Vector2) -> float:
    var polygon: PackedVector2Array = pad_polygons.get(degree, PackedVector2Array())
    if polygon.is_empty():
        return 0.0
    var minimum_projection := INF
    var maximum_projection := -INF
    for point in polygon:
        var projection := point.dot(direction)
        minimum_projection = minf(minimum_projection, projection)
        maximum_projection = maxf(maximum_projection, projection)
    if maximum_projection - minimum_projection <= 0.001:
        return 0.0
    return clampf(
        (position.dot(direction) - minimum_projection) / (maximum_projection - minimum_projection),
        0.0,
        1.0)

func _heart_outer_radius(base_radius: float, angle: float) -> float:
    var amount := clampf(
        (angle - HEART_START_ANGLE) / (HEART_END_ANGLE - HEART_START_ANGLE),
        0.0,
        1.0)
    var twin_lobes := pow(absf(sin(TAU * amount)), 0.72)
    var cleft_distance := (amount - 0.5) / 0.085
    var cleft := exp(-(cleft_distance * cleft_distance))
    return base_radius * (0.84 + (0.24 * twin_lobes) - (0.10 * cleft))
