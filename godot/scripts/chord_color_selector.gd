class_name ChordColorSelector
extends Control

signal color_selected(color_index: int)

const DEFAULT_LABELS := ["BASE", "MAJ / MIN", "DOM 7", "MAJ / MIN 7", "9TH", "SUS 4", "6TH / SUS 2", "DIM", "AUG"]
const EXTENDED_LABELS := ["BASE", "MAJ / MIN", "DOM 9", "ADD 11", "MIN 11", "DOM 7#9", "ADD 9", "SUS4 + 7", "HALF DIM 7"]
const CHROMATIC_LABELS := ["BASE", "MIN MAJ7", "DOM 13", "6 / 9", "DOM 7 ALT", "MAJ 13", "DOM 7b9", "HALF DIM 7", "MAJ7 #11"]
const ANGLES := [0.0, -PI * 0.5, -PI * 0.25, 0.0, PI * 0.25, PI * 0.5, PI * 0.75, PI, -PI * 0.75]
const INK := Color("#ECEAE5")
const MUTED := Color("#95979C")
const ACCENT := Color("#FF8A65")
const CELL := Color("#24272D")

var selected_color := 0
var selected_item := 0
var color_bank := 0
var centers: Array[Vector2] = []
var hit_radius := 34.0
var ring_radii := Vector2(100.0, 80.0)
var active_touches: Dictionary = {}
var wet_mode := false

func _ready() -> void:
    mouse_filter = Control.MOUSE_FILTER_STOP
    _rebuild_centers()

func _notification(what: int) -> void:
    if what == NOTIFICATION_RESIZED:
        _rebuild_centers()
        queue_redraw()

func _gui_input(event: InputEvent) -> void:
    if event is InputEventScreenTouch:
        if event.pressed:
            _begin_touch(event.index, event.position)
        else:
            _end_touch(event.index)
        accept_event()
    elif event is InputEventScreenDrag and active_touches.has(event.index):
        _select_at(event.position)
        accept_event()
    elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
        if event.pressed:
            _begin_touch(-1, event.position)
        else:
            _end_touch(-1)
        accept_event()
    elif event is InputEventMouseMotion and active_touches.has(-1):
        _select_at(event.position)
        accept_event()

func _begin_touch(touch_id: int, position: Vector2) -> void:
    if not Rect2(Vector2.ZERO, size).has_point(position):
        return
    active_touches[touch_id] = true
    _select_at(position)

func _end_touch(touch_id: int) -> void:
    if not active_touches.has(touch_id):
        return
    active_touches.erase(touch_id)
    if wet_mode and active_touches.is_empty():
        _set_selected_color(0)

func set_wet_mode(enabled: bool) -> void:
    wet_mode = enabled
    if wet_mode and active_touches.is_empty():
        _set_selected_color(0)

func set_color_bank(bank: int) -> void:
    var next_bank := clampi(bank, 0, 2)
    if color_bank == next_bank:
        return
    color_bank = next_bank
    _set_selected_color(0)
    queue_redraw()

func get_color_bank() -> int:
    return color_bank

func set_display_color(color_index: int, bank_hint := -1) -> void:
    # Playback needs to move the joystick without emitting color_selected,
    # which would retrigger audio and record a second copy of the movement.
    var safe_color := clampi(color_index, 0, 24)
    if safe_color == 0:
        if bank_hint >= 0:
            color_bank = clampi(bank_hint, 0, 2)
        selected_color = 0
        selected_item = 0
    else:
        color_bank = clampi((safe_color - 1) / 8, 0, 2)
        selected_item = ((safe_color - 1) % 8) + 1
        selected_color = safe_color
    queue_redraw()

func _labels() -> Array:
    match color_bank:
        1:
            return EXTENDED_LABELS
        2:
            return CHROMATIC_LABELS
        _:
            return DEFAULT_LABELS

func _select_at(position: Vector2) -> void:
    var candidate := _joystick_item_at(position)
    _set_selected_color(candidate)

func _set_selected_color(color_index: int) -> void:
    var item := clampi(color_index, 0, 8)
    var actual_color := 0 if item == 0 else (color_bank * 8) + item
    if item == selected_item and actual_color == selected_color:
        return
    selected_item = item
    selected_color = actual_color
    color_selected.emit(actual_color)
    queue_redraw()

func _rebuild_centers() -> void:
    centers.clear()
    var center := size * 0.5
    var ring_x := maxf(90.0, size.x * 0.34)
    var ring_y := maxf(72.0, size.y * 0.32)
    ring_radii = Vector2(ring_x, ring_y)
    centers.append(center)
    for index in range(1, DEFAULT_LABELS.size()):
        centers.append(center + Vector2(cos(ANGLES[index]) * ring_x, sin(ANGLES[index]) * ring_y))
    hit_radius = clampf(minf(size.x, size.y) * 0.13, 28.0, 44.0)

func _item_at(position: Vector2) -> int:
    for index in centers.size():
        if centers[index].distance_to(position) <= hit_radius:
            return index
    return -1

func _joystick_item_at(position: Vector2) -> int:
    if centers.is_empty():
        return 0
    var delta := position - centers[0]
    var normalized := Vector2(delta.x / ring_radii.x, delta.y / ring_radii.y)
    if normalized.length() < 0.28:
        return 0
    var angle := normalized.angle()
    var nearest := 1
    var nearest_distance := INF
    for index in range(1, ANGLES.size()):
        var distance := absf(angle_difference(angle, ANGLES[index]))
        if distance < nearest_distance:
            nearest = index
            nearest_distance = distance
    return nearest

func _draw() -> void:
    var labels := _labels()
    if centers.size() != labels.size():
        return
    var font := ThemeDB.fallback_font
    if selected_item > 0:
        draw_line(centers[0], centers[selected_item], Color("#FF8A6555"), 10.0, true)
    for index in centers.size():
        var selected := index == selected_item
        var radius := hit_radius * (1.06 if index == 0 else 0.88)
        draw_circle(centers[index], radius, ACCENT if selected else CELL)
        var font_size := 15 if index == 0 else 12
        var text_color := Color("#17191D") if selected else (INK if index == 0 else MUTED)
        var text: String = labels[index]
        var text_size: Vector2 = font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size)
        draw_string(
            font,
            centers[index] + Vector2(-text_size.x * 0.5, text_size.y * 0.35),
            text,
            HORIZONTAL_ALIGNMENT_LEFT,
            -1,
            font_size,
            text_color
        )
