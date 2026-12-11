class_name PerformanceSurface
extends Control

signal pad_pressed(degree: int)
signal pad_released(degree: int)
signal pad_strummed(degree: int, position: float, velocity: float)
signal pad_strum_released(degree: int)
signal pad_inversion_changed(degree: int, inversion: int)

const LOWER_DEGREES := [1, 3, 5, 7]
const UPPER_DEGREES := [2, 4, 6]
const PAD_IDLE := Color("#E9E5DC")
const PAD_UPPER := Color("#C9C5BC")
const PAD_PRESSED := Color("#FF8A65")
const INK := Color("#17191D")
const MUTED_INK := Color("#5E6065")

var chord_names: Dictionary = {}
var pad_rects: Dictionary = {}
var active_touches: Dictionary = {}
var pressed_degrees: Dictionary = {}
var strum_pressed_degrees: Dictionary = {}
var playback_pressed_degrees: Dictionary = {}
var strum_touch_positions: Dictionary = {}
var strum_touch_fractions: Dictionary = {}
var inversion_touch_origins: Dictionary = {}
var inversion_touch_bases: Dictionary = {}
var press_amounts: Dictionary = {}
var strum_mode := false
var inversion_mode := false
var inversion_values: Dictionary = {}
var left_handed := false

func _ready() -> void:
    mouse_filter = Control.MOUSE_FILTER_STOP
    set_process(true)
    _rebuild_pad_rects()

func _notification(what: int) -> void:
    if what == NOTIFICATION_RESIZED:
        _rebuild_pad_rects()
        queue_redraw()

func set_chord_names(names: Dictionary) -> void:
    chord_names = names
    queue_redraw()

func set_strum_mode(enabled: bool) -> void:
    if strum_mode == enabled:
        return
    release_all()
    strum_mode = enabled

func set_inversion_mode(enabled: bool) -> void:
    if inversion_mode == enabled:
        return
    release_all()
    inversion_mode = enabled
    queue_redraw()

func set_inversions(values: Dictionary) -> void:
    inversion_values.clear()
    for degree in range(1, 8):
        inversion_values[degree] = clampi(int(values.get(degree, 0)), -2, 2)
    queue_redraw()

func set_left_handed(enabled: bool) -> void:
    if left_handed == enabled:
        return
    release_all()
    left_handed = enabled
    _rebuild_pad_rects()
    queue_redraw()

func _mirror_point(point: Vector2) -> Vector2:
    return Vector2(size.x - point.x, point.y) if left_handed else point

func _mirror_rect(rect: Rect2) -> Rect2:
    if not left_handed:
        return rect
    return Rect2(Vector2(size.x - rect.end.x, rect.position.y), rect.size)

func _mirror_polygon(polygon: PackedVector2Array) -> PackedVector2Array:
    if not left_handed:
        return polygon
    var mirrored := PackedVector2Array()
    for point in polygon:
        mirrored.append(Vector2(size.x - point.x, point.y))
    return mirrored

func get_inversion(degree: int) -> int:
    return clampi(int(inversion_values.get(degree, 0)), -2, 2)

func release_all() -> void:
    for degree in pressed_degrees.keys():
        pad_released.emit(int(degree))
    for degree in strum_pressed_degrees.keys():
        pad_strum_released.emit(int(degree))
    active_touches.clear()
    pressed_degrees.clear()
    strum_pressed_degrees.clear()
    playback_pressed_degrees.clear()
    strum_touch_positions.clear()
    strum_touch_fractions.clear()
    inversion_touch_origins.clear()
    inversion_touch_bases.clear()
    queue_redraw()

func _process(delta: float) -> void:
    var changed := false
    for degree in range(1, 8):
        var target := 1.0 if (pressed_degrees.has(degree) or
            strum_pressed_degrees.has(degree) or playback_pressed_degrees.has(degree)) else 0.0
        var current := float(press_amounts.get(degree, 0.0))
        var next := move_toward(current, target, delta * 14.0)
        if not is_equal_approx(current, next):
            press_amounts[degree] = next
            changed = true
    if changed:
        queue_redraw()

func _gui_input(event: InputEvent) -> void:
    if event is InputEventScreenTouch:
        if event.pressed:
            _begin_touch(event.index, event.position)
        else:
            _end_touch(event.index)
        accept_event()
    elif event is InputEventScreenDrag:
        _update_touch(event.index, event.position)
        accept_event()
    elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
        if event.pressed:
            _begin_touch(-1, event.position)
        else:
            _end_touch(-1)
        accept_event()
    elif event is InputEventMouseMotion and active_touches.has(-1):
        _update_touch(-1, event.position)
        accept_event()

func _begin_touch(touch_id: int, position: Vector2) -> void:
    var degree := _degree_at(position)
    active_touches[touch_id] = degree
    if inversion_mode:
        if degree > 0:
            inversion_touch_origins[touch_id] = position
            inversion_touch_bases[touch_id] = get_inversion(degree)
            _press_degree(degree)
        return
    if strum_mode:
        if degree > 0:
            strum_pressed_degrees[degree] = true
            strum_touch_positions[touch_id] = position
            strum_touch_fractions[touch_id] = _strum_fraction(degree, position)
            queue_redraw()
        return
    if degree > 0:
        _press_degree(degree)

func _update_touch(touch_id: int, position: Vector2) -> void:
    if not active_touches.has(touch_id):
        return
    var old_degree := int(active_touches[touch_id])
    var new_degree := _degree_at(position)
    if inversion_mode:
        _update_inversion_touch(touch_id, old_degree, position)
        return
    if strum_mode:
        _update_strum_touch(touch_id, old_degree, new_degree, position)
        return
    if new_degree == 0 or new_degree == old_degree:
        return
    # Acquire the new chord before releasing the old one. This produces a
    # continuous legato handoff through the small visual gaps between pads.
    active_touches[touch_id] = new_degree
    _press_degree(new_degree)
    if old_degree > 0:
        _release_degree_if_unused(old_degree)

func _end_touch(touch_id: int) -> void:
    if not active_touches.has(touch_id):
        return
    var degree := int(active_touches[touch_id])
    active_touches.erase(touch_id)
    if inversion_mode:
        inversion_touch_origins.erase(touch_id)
        inversion_touch_bases.erase(touch_id)
        if degree > 0:
            _release_degree_if_unused(degree)
        return
    if strum_mode:
        strum_touch_positions.erase(touch_id)
        strum_touch_fractions.erase(touch_id)
        if degree > 0:
            _release_strum_degree_if_unused(degree)
        return
    if degree > 0:
        _release_degree_if_unused(degree)

func _update_inversion_touch(touch_id: int, degree: int, position: Vector2) -> void:
    if degree <= 0 or not inversion_touch_origins.has(touch_id):
        return
    var origin: Vector2 = inversion_touch_origins[touch_id]
    var base := int(inversion_touch_bases.get(touch_id, get_inversion(degree)))
    var threshold := clampf(size.y * 0.105, 30.0, 56.0)
    var vertical_travel := origin.y - position.y
    var steps := int(floor(absf(vertical_travel) / threshold))
    if vertical_travel < 0.0:
        steps = -steps
    var next_inversion := clampi(base + steps, -2, 2)
    if next_inversion == get_inversion(degree):
        return
    inversion_values[degree] = next_inversion
    pad_inversion_changed.emit(degree, next_inversion)
    queue_redraw()

func _update_strum_touch(touch_id: int, old_degree: int, _new_degree: int, position: Vector2) -> void:
    # Strum gestures capture their starting chord until lift. This lets a
    # player follow through beyond the visible key—or across another key—
    # without accidentally changing harmony mid-strum. A fresh touch is the
    # only way to choose a different chord in Strum mode.
    if old_degree <= 0:
        return

    var previous_position: Vector2 = strum_touch_positions.get(touch_id, position)
    var travel := position.distance_to(previous_position)
    var threshold := clampf(size.y * 0.008, 4.0, 10.0)
    if travel < threshold:
        return
    var previous_fraction := float(strum_touch_fractions.get(touch_id, _strum_fraction(old_degree, previous_position)))
    var next_fraction := _strum_fraction(old_degree, position)
    var fraction_distance := absf(next_fraction - previous_fraction)
    var sample_count := maxi(1, int(ceil(fraction_distance / 0.12)))
    var velocity := clampf(travel / maxf(24.0, size.y * 0.08), 0.55, 1.0)
    for sample in range(sample_count + 1):
        var amount := float(sample) / float(sample_count)
        pad_strummed.emit(old_degree, lerpf(previous_fraction, next_fraction, amount), velocity)
    strum_touch_positions[touch_id] = position
    strum_touch_fractions[touch_id] = next_fraction

func _release_strum_degree_if_unused(degree: int) -> void:
    if active_touches.values().has(degree):
        return
    if strum_pressed_degrees.erase(degree):
        pad_strum_released.emit(degree)
        queue_redraw()

func _strum_fraction(degree: int, position: Vector2) -> float:
    var rect: Rect2 = pad_rects.get(degree, Rect2())
    if rect.size.y <= 0.0:
        return 0.0
    return clampf((rect.end.y - position.y) / rect.size.y, 0.0, 1.0)

func get_pressed_degrees() -> Array[int]:
    var result: Array[int] = []
    for degree in pressed_degrees.keys():
        result.append(int(degree))
    result.sort()
    return result

func get_strum_pressed_degrees() -> Array[int]:
    var result: Array[int] = []
    for degree in strum_pressed_degrees.keys():
        result.append(int(degree))
    result.sort()
    return result

func set_playback_degree_pressed(degree: int, pressed: bool) -> void:
    if degree < 1 or degree > 7:
        return
    if pressed:
        playback_pressed_degrees[degree] = true
    else:
        playback_pressed_degrees.erase(degree)
    queue_redraw()

func clear_playback_pressed_degrees() -> void:
    if playback_pressed_degrees.is_empty():
        return
    playback_pressed_degrees.clear()
    queue_redraw()

func get_playback_pressed_degrees() -> Array[int]:
    var result: Array[int] = []
    for degree in playback_pressed_degrees.keys():
        result.append(int(degree))
    result.sort()
    return result

func _press_degree(degree: int) -> void:
    if pressed_degrees.has(degree):
        return
    pressed_degrees[degree] = true
    pad_pressed.emit(degree)
    queue_redraw()

func _release_degree_if_unused(degree: int) -> void:
    if active_touches.values().has(degree):
        return
    if pressed_degrees.erase(degree):
        pad_released.emit(degree)
        queue_redraw()

func _degree_at(position: Vector2) -> int:
    # Raised pads win where the silhouettes overlap.
    for degree in UPPER_DEGREES:
        if pad_rects.get(degree, Rect2()).has_point(position):
            return degree
    for degree in LOWER_DEGREES:
        if pad_rects.get(degree, Rect2()).has_point(position):
            return degree
    return 0

func _rebuild_pad_rects() -> void:
    pad_rects.clear()
    if size.x <= 0.0 or size.y <= 0.0:
        return
    var gap := clampf(size.x * 0.012, 8.0, 16.0)
    var unit := size.x / 4.0
    var lower_y := size.y * 0.29
    var lower_height := size.y - lower_y
    for index in LOWER_DEGREES.size():
        pad_rects[LOWER_DEGREES[index]] = Rect2(
            Vector2(index * unit + gap * 0.5, lower_y),
            Vector2(unit - gap, lower_height - gap * 0.5)
        )
    var upper_width := unit * 0.58
    var upper_height := size.y * 0.43
    for index in UPPER_DEGREES.size():
        pad_rects[UPPER_DEGREES[index]] = Rect2(
            Vector2((index + 1) * unit - upper_width * 0.5, 0.0),
            Vector2(upper_width, upper_height)
        )
    if left_handed:
        for degree in pad_rects.keys():
            pad_rects[degree] = _mirror_rect(pad_rects[degree])

func _draw() -> void:
    for degree in LOWER_DEGREES:
        _draw_pad(degree, false)
    for degree in UPPER_DEGREES:
        _draw_pad(degree, true)

func _draw_pad(degree: int, upper: bool) -> void:
    if not pad_rects.has(degree):
        return
    var rect: Rect2 = pad_rects[degree]
    var amount := float(press_amounts.get(degree, 0.0))
    rect.position.y += amount * 6.0
    rect.size.y -= amount * 6.0
    var idle_color := PAD_UPPER if upper else PAD_IDLE
    var fill := idle_color.lerp(PAD_PRESSED, amount)
    draw_style_box(_rounded_box(fill, 16.0), rect)

    var font := ThemeDB.fallback_font
    var degree_text := str(degree)
    var degree_size := 24 if upper else 30
    var degree_width := font.get_string_size(degree_text, HORIZONTAL_ALIGNMENT_LEFT, -1, degree_size).x
    draw_string(
        font,
        Vector2(rect.get_center().x - degree_width * 0.5, rect.position.y + 40.0),
        degree_text,
        HORIZONTAL_ALIGNMENT_LEFT,
        -1,
        degree_size,
        INK
    )
    var chord_text := str(chord_names.get(degree, ""))
    var chord_size := 17 if upper else 20
    var chord_width := font.get_string_size(chord_text, HORIZONTAL_ALIGNMENT_LEFT, -1, chord_size).x
    draw_string(
        font,
        Vector2(rect.get_center().x - chord_width * 0.5, rect.end.y - 24.0),
        chord_text,
        HORIZONTAL_ALIGNMENT_LEFT,
        -1,
        chord_size,
        MUTED_INK
    )
    # Standard uses one shared badge rail. Raised keys must not inherit their
    # shorter rectangle height or their badges visibly jump above the others.
    _draw_inversion_badge(degree, Vector2(rect.get_center().x, size.y - 76.0))

func _draw_inversion_badge(degree: int, center: Vector2) -> void:
    var inversion := get_inversion(degree)
    if inversion == 0:
        return
    draw_circle(center, 15.0, Color("#343840"))
    var font := ThemeDB.fallback_font
    var badge_text := str(inversion)
    var badge_size := 16
    var badge_width := font.get_string_size(badge_text, HORIZONTAL_ALIGNMENT_LEFT, -1, badge_size).x
    draw_string(
        font,
        Vector2(center.x - badge_width * 0.5, center.y + 5.5),
        badge_text,
        HORIZONTAL_ALIGNMENT_LEFT,
        -1,
        badge_size,
        Color("#F2F0EA"))

func _rounded_box(color: Color, radius: float) -> StyleBoxFlat:
    var box := StyleBoxFlat.new()
    box.bg_color = color
    box.corner_radius_top_left = int(radius)
    box.corner_radius_top_right = int(radius)
    box.corner_radius_bottom_left = int(radius)
    box.corner_radius_bottom_right = int(radius)
    return box
