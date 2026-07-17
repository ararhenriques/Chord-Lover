extends Control
class_name SoundEnvelopeDisplay

signal envelope_changed(attack: float, decay: float, sustain: float, release: float)

const ACCENT := Color("#FF8A65")
const INK := Color("#F2F0EA")
const GRID := Color("#343840")

var attack := 0.01
var decay := 0.2
var sustain := 0.7
var release := 0.3
var active_handle := -1

func _ready() -> void:
    custom_minimum_size = Vector2(0, 190)
    mouse_filter = Control.MOUSE_FILTER_STOP

func set_envelope(attack_seconds: float, decay_seconds: float, sustain_level: float, release_seconds: float) -> void:
    attack = attack_seconds
    decay = decay_seconds
    sustain = sustain_level
    release = release_seconds
    queue_redraw()

func _gui_input(event: InputEvent) -> void:
    if event is InputEventScreenTouch:
        if event.pressed:
            _begin_drag(event.position)
        else:
            active_handle = -1
        accept_event()
    elif event is InputEventScreenDrag and active_handle >= 0:
        _drag_handle(event.position)
        accept_event()
    elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
        if event.pressed:
            _begin_drag(event.position)
        else:
            active_handle = -1
        accept_event()
    elif event is InputEventMouseMotion and active_handle >= 0:
        _drag_handle(event.position)
        accept_event()

func _begin_drag(position: Vector2) -> void:
    var points := _envelope_points()
    active_handle = -1
    var nearest_distance := 34.0
    for handle in range(1, 4):
        var distance := points[handle].distance_to(position)
        if distance < nearest_distance:
            nearest_distance = distance
            active_handle = handle
    if active_handle >= 0:
        _drag_handle(position)

func _drag_handle(position: Vector2) -> void:
    var rect := _graph_rect()
    var points := _envelope_points()
    match active_handle:
        1:
            var normalized := inverse_lerp(rect.position.x + rect.size.x * 0.08,
                rect.position.x + rect.size.x * 0.32, position.x)
            attack = _log_value(clampf(normalized, 0.0, 1.0), 0.001, 5.0)
        2:
            var distance := position.x - points[1].x
            var normalized := inverse_lerp(rect.size.x * 0.10, rect.size.x * 0.28, distance)
            decay = _log_value(clampf(normalized, 0.0, 1.0), 0.01, 5.0)
            sustain = clampf(inverse_lerp(rect.end.y, rect.position.y, position.y), 0.0, 1.0)
        3:
            var distance := rect.end.x - position.x
            var normalized := inverse_lerp(rect.size.x * 0.10, rect.size.x * 0.32, distance)
            release = _log_value(clampf(normalized, 0.0, 1.0), 0.01, 8.0)
            sustain = clampf(inverse_lerp(rect.end.y, rect.position.y, position.y), 0.0, 1.0)
    queue_redraw()
    envelope_changed.emit(attack, decay, sustain, release)

func _graph_rect() -> Rect2:
    return Rect2(Vector2(22, 18), Vector2(maxf(1.0, size.x - 44.0), maxf(1.0, size.y - 42.0)))

func _log_normalized(value: float, minimum: float, maximum: float) -> float:
    return clampf(log(clampf(value, minimum, maximum) / minimum) / log(maximum / minimum), 0.0, 1.0)

func _log_value(normalized: float, minimum: float, maximum: float) -> float:
    return minimum * pow(maximum / minimum, normalized)

func _envelope_points() -> PackedVector2Array:
    var rect := _graph_rect()
    var attack_width := lerpf(0.08, 0.32, _log_normalized(attack, 0.001, 5.0))
    var decay_width := lerpf(0.10, 0.28, _log_normalized(decay, 0.01, 5.0))
    var release_width := lerpf(0.10, 0.32, _log_normalized(release, 0.01, 8.0))
    var p0 := Vector2(rect.position.x, rect.end.y)
    var p1 := Vector2(rect.position.x + rect.size.x * attack_width, rect.position.y)
    var p2 := Vector2(p1.x + rect.size.x * decay_width, lerpf(rect.end.y, rect.position.y, sustain))
    var p3 := Vector2(maxf(p2.x + rect.size.x * 0.08, rect.end.x - rect.size.x * release_width), p2.y)
    p3.x = minf(p3.x, rect.end.x - rect.size.x * 0.06)
    var p4 := Vector2(rect.end.x, rect.end.y)
    return PackedVector2Array([p0, p1, p2, p3, p4])

func _draw() -> void:
    var rect := _graph_rect()
    for line_index in range(1, 4):
        var x := rect.position.x + rect.size.x * float(line_index) / 4.0
        draw_line(Vector2(x, rect.position.y), Vector2(x, rect.end.y), GRID, 1.0)
        var y := rect.position.y + rect.size.y * float(line_index) / 4.0
        draw_line(Vector2(rect.position.x, y), Vector2(rect.end.x, y), GRID, 1.0)

    var points := _envelope_points()
    var p0 := points[0]
    var p1 := points[1]
    var p2 := points[2]
    var p3 := points[3]
    var p4 := points[4]
    var fill := PackedVector2Array([p0, p1, p2, p3, p4, p0])
    draw_colored_polygon(fill, Color(1.0, 0.54, 0.40, 0.12))
    draw_polyline(PackedVector2Array([p0, p1, p2, p3, p4]), ACCENT, 3.0, true)
    for index in points.size():
        var point := points[index]
        var interactive := index >= 1 and index <= 3
        draw_circle(point, 8.0 if interactive else 5.0, INK)
        draw_circle(point, 5.0 if interactive else 3.0, ACCENT)
