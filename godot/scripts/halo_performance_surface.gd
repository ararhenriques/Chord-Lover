class_name HaloPerformanceSurface
extends PerformanceSurface

const OUTER_DEGREES := [4, 7, 3, 6, 2, 5]
const DRAW_ORDER := [4, 7, 3, 6, 2, 5, 1]

var pad_polygons: Dictionary = {}
var label_positions: Dictionary = {}
var halo_center := Vector2.ZERO

func _rebuild_pad_rects() -> void:
    pad_rects.clear()
    pad_polygons.clear()
    label_positions.clear()
    if size.x <= 0.0 or size.y <= 0.0:
        return

    # Keep the complete cluster inside a comfortable thumb sweep. The tonic
    # occupies the center while the outer ring follows the diatonic circle of
    # fifths: IV, VII, III, VI, II, V.
    var minimum_dimension := minf(size.x, size.y)
    var key_radius := clampf(minimum_dimension * 0.132, 54.0, 92.0)
    var ring_radius := key_radius * 1.78
    halo_center = Vector2(size.x * 0.72, size.y * 0.58)
    var horizontal_extent := ring_radius * 0.866 + key_radius * 0.866
    var vertical_extent := ring_radius + key_radius
    halo_center.x = clampf(halo_center.x, horizontal_extent + 8.0, size.x - horizontal_extent - 8.0)
    halo_center.y = clampf(halo_center.y, vertical_extent + 8.0, size.y - vertical_extent - 8.0)

    _add_key(1, halo_center, key_radius)
    for index in OUTER_DEGREES.size():
        var angle := deg_to_rad(-90.0 + float(index) * 60.0)
        var center := halo_center + Vector2(cos(angle), sin(angle)) * ring_radius
        _add_key(OUTER_DEGREES[index], center, key_radius)

    if left_handed:
        halo_center = _mirror_point(halo_center)
        for degree in pad_polygons.keys():
            pad_polygons[degree] = _mirror_polygon(pad_polygons[degree])
            label_positions[degree] = _mirror_point(label_positions[degree])
            pad_rects[degree] = _mirror_rect(pad_rects[degree])

func _add_key(degree: int, center: Vector2, radius: float) -> void:
    var polygon := PackedVector2Array()
    for vertex in range(6):
        # Rotate the hexagons so each outer key meets one full side of the
        # tonic instead of touching it at a fragile corner.
        var angle := deg_to_rad(-60.0 + float(vertex) * 60.0)
        polygon.append(center + Vector2(cos(angle), sin(angle)) * radius)
    pad_polygons[degree] = polygon
    label_positions[degree] = center
    var bounds := Rect2(polygon[0], Vector2.ZERO)
    for point in polygon:
        bounds = bounds.expand(point)
    pad_rects[degree] = bounds

func _degree_at(position: Vector2) -> int:
    # The tonic is checked first because it is the high-frequency target and
    # sits at the convergence point of every short thumb path.
    for degree in [1, 4, 7, 3, 6, 2, 5]:
        var polygon: PackedVector2Array = pad_polygons.get(degree, PackedVector2Array())
        if polygon.size() >= 3 and Geometry2D.is_point_in_polygon(position, polygon):
            return degree
    return 0

func _strum_fraction(degree: int, position: Vector2) -> float:
    var key_center: Vector2 = label_positions.get(degree, halo_center)
    var direction := (key_center - halo_center).normalized()
    if degree == 1 or direction.is_zero_approx():
        direction = Vector2.UP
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

func _draw() -> void:
    for degree in DRAW_ORDER:
        _draw_halo_key(degree)

func _draw_halo_key(degree: int) -> void:
    if not pad_polygons.has(degree):
        return
    var polygon: PackedVector2Array = pad_polygons[degree]
    var amount := float(press_amounts.get(degree, 0.0))
    var idle_color := Color("#FFAD79") if degree == 1 else PAD_UPPER
    var fill := idle_color.lerp(PAD_PRESSED, amount)
    draw_colored_polygon(polygon, fill)
    var outline := PackedVector2Array(polygon)
    outline.append(polygon[0])
    draw_polyline(outline, Color("#777B82"), 2.5, true)

    var center: Vector2 = label_positions[degree] + Vector2(0.0, amount * 4.0)
    var font := ThemeDB.fallback_font
    var degree_text := str(degree)
    var degree_size := 30 if degree == 1 else 27
    var degree_width := font.get_string_size(
        degree_text, HORIZONTAL_ALIGNMENT_LEFT, -1, degree_size).x
    draw_string(
        font,
        Vector2(center.x - degree_width * 0.5, center.y - 7.0),
        degree_text,
        HORIZONTAL_ALIGNMENT_LEFT,
        -1,
        degree_size,
        INK)

    var chord_text := str(chord_names.get(degree, ""))
    var chord_size := 16
    var chord_width := font.get_string_size(
        chord_text, HORIZONTAL_ALIGNMENT_LEFT, -1, chord_size).x
    draw_string(
        font,
        Vector2(center.x - chord_width * 0.5, center.y + 22.0),
        chord_text,
        HORIZONTAL_ALIGNMENT_LEFT,
        -1,
        chord_size,
        MUTED_INK)
    _draw_inversion_badge(degree, center + Vector2(30.0 if not left_handed else -30.0, -29.0))
