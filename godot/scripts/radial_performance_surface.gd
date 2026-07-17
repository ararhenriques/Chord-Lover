class_name RadialPerformanceSurface
extends PerformanceSurface

const DEGREE_ORDER := [1, 2, 3, 4, 5, 6, 7]
const WHITE_DEGREES := [1, 3, 5, 7]
const BLACK_DEGREES := [2, 4, 6]
const START_ANGLE := deg_to_rad(-172.0)
const END_ANGLE := deg_to_rad(-96.0)
const ARC_STEPS := 8

var pad_polygons: Dictionary = {}
var label_positions: Dictionary = {}

func _rebuild_pad_rects() -> void:
    pad_rects.clear()
    pad_polygons.clear()
    label_positions.clear()
    if size.x <= 0.0 or size.y <= 0.0:
        return

    # The pivot lives just beyond the bottom-right corner. Only the useful
    # upper-left portion of the fan enters the performance area, matching the
    # corner-mounted layout in the reference sketch.
    var origin := Vector2(size.x * 1.08, size.y * 1.15)
    var inner_radius := size.y * 0.30
    var outer_radius := minf(size.y * 1.08, size.x * 0.82)
    # This is a radial piano, not seven equal slices. Degrees 1, 3, 5, and 7
    # form the four long light keys. Degrees 2, 4, and 6 are shorter dark keys
    # that sit over the boundaries between them, as in the reference sketch.
    var white_angle := (END_ANGLE - START_ANGLE) / float(WHITE_DEGREES.size())
    var white_gap := deg_to_rad(0.8)
    var edge_overscan := white_angle * 0.55
    for index in WHITE_DEGREES.size():
        var degree: int = WHITE_DEGREES[index]
        var nominal_angle_a := START_ANGLE + white_angle * index + white_gap
        var nominal_angle_b := START_ANGLE + white_angle * (index + 1) - white_gap
        var angle_a := nominal_angle_a - edge_overscan if index == 0 else nominal_angle_a
        var angle_b := nominal_angle_b + edge_overscan if index == WHITE_DEGREES.size() - 1 else nominal_angle_b
        pad_polygons[degree] = _make_sector(origin, inner_radius, outer_radius, angle_a, angle_b)

        # Keep the labels aligned to the nominal key centers while the outside
        # edges overscan the viewport and disappear beneath the screen bezel.
        var middle_angle := (nominal_angle_a + nominal_angle_b) * 0.5
        var label_radius := lerpf(inner_radius, outer_radius, 0.43)
        label_positions[degree] = origin + Vector2(cos(middle_angle), sin(middle_angle)) * label_radius

    var black_inner_radius := lerpf(inner_radius, outer_radius, 0.61)
    var black_outer_radius := outer_radius * 1.085
    var black_half_angle := white_angle * 0.29
    for index in BLACK_DEGREES.size():
        var degree: int = BLACK_DEGREES[index]
        var middle_angle := START_ANGLE + white_angle * float(index + 1)
        var angle_a := middle_angle - black_half_angle
        var angle_b := middle_angle + black_half_angle
        pad_polygons[degree] = _make_sector(
            origin,
            black_inner_radius,
            black_outer_radius,
            angle_a,
            angle_b)
        var label_radius := lerpf(black_inner_radius, black_outer_radius, 0.52)
        label_positions[degree] = origin + Vector2(cos(middle_angle), sin(middle_angle)) * label_radius
    _apply_horizontal_mirror()

func _apply_horizontal_mirror() -> void:
    if not left_handed:
        return
    for degree in pad_polygons.keys():
        pad_polygons[degree] = _mirror_polygon(pad_polygons[degree])
    for degree in label_positions.keys():
        label_positions[degree] = _mirror_point(label_positions[degree])

func _make_sector(
        origin: Vector2,
        inner_radius: float,
        outer_radius: float,
        angle_a: float,
        angle_b: float) -> PackedVector2Array:
    var polygon := PackedVector2Array()
    for step in range(ARC_STEPS + 1):
        var t := float(step) / float(ARC_STEPS)
        var angle := lerpf(angle_a, angle_b, t)
        polygon.append(origin + Vector2(cos(angle), sin(angle)) * outer_radius)
    for step in range(ARC_STEPS, -1, -1):
        var t := float(step) / float(ARC_STEPS)
        var angle := lerpf(angle_a, angle_b, t)
        polygon.append(origin + Vector2(cos(angle), sin(angle)) * inner_radius)
    return polygon

func _degree_at(position: Vector2) -> int:
    # Dark keys overlap the long light keys, so they receive hit priority.
    for degree in BLACK_DEGREES + WHITE_DEGREES:
        var polygon: PackedVector2Array = pad_polygons.get(degree, PackedVector2Array())
        if polygon.size() >= 3 and Geometry2D.is_point_in_polygon(position, polygon):
            return degree
    return 0

func _strum_fraction(degree: int, position: Vector2) -> float:
    var polygon: PackedVector2Array = pad_polygons.get(degree, PackedVector2Array())
    if polygon.is_empty():
        return 0.0
    var origin := _mirror_point(Vector2(size.x * 1.08, size.y * 1.15))
    var minimum_radius := INF
    var maximum_radius := -INF
    for point in polygon:
        var radius := origin.distance_to(point)
        minimum_radius = minf(minimum_radius, radius)
        maximum_radius = maxf(maximum_radius, radius)
    if maximum_radius - minimum_radius <= 0.001:
        return 0.0
    return clampf(
        (origin.distance_to(position) - minimum_radius) / (maximum_radius - minimum_radius),
        0.0,
        1.0)

func _draw() -> void:
    for degree in WHITE_DEGREES:
        _draw_radial_pad(degree)
    for degree in BLACK_DEGREES:
        _draw_radial_pad(degree)

func _draw_radial_pad(degree: int) -> void:
    if not pad_polygons.has(degree):
        return
    var polygon: PackedVector2Array = pad_polygons[degree]
    var amount := float(press_amounts.get(degree, 0.0))
    var is_black_key := degree % 2 == 0
    var idle_color := PAD_UPPER if is_black_key else PAD_IDLE
    var fill := idle_color.lerp(PAD_PRESSED, amount)
    draw_colored_polygon(polygon, fill)

    var outline := PackedVector2Array(polygon)
    outline.append(polygon[0])
    draw_polyline(outline, Color(0.05, 0.06, 0.07, 0.32), 2.0, true)

    var label_position: Vector2 = label_positions[degree]
    label_position.y += amount * 5.0
    var font := ThemeDB.fallback_font
    var degree_text := str(degree)
    var degree_size := 26
    var degree_width := font.get_string_size(degree_text, HORIZONTAL_ALIGNMENT_LEFT, -1, degree_size).x
    draw_string(
        font,
        Vector2(label_position.x - degree_width * 0.5, label_position.y - 8.0),
        degree_text,
        HORIZONTAL_ALIGNMENT_LEFT,
        -1,
        degree_size,
        INK)

    var chord_text := str(chord_names.get(degree, ""))
    var chord_size := 17
    var chord_width := font.get_string_size(chord_text, HORIZONTAL_ALIGNMENT_LEFT, -1, chord_size).x
    draw_string(
        font,
        Vector2(label_position.x - chord_width * 0.5, label_position.y + 23.0),
        chord_text,
        HORIZONTAL_ALIGNMENT_LEFT,
        -1,
        chord_size,
        MUTED_INK)
    _draw_inversion_badge(degree, label_position + Vector2(34.0, 6.0))
