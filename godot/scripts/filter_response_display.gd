extends Control
class_name FilterResponseDisplay

signal filter_changed(cutoff_hz: float, resonance: float)

const BACKGROUND := Color("#101216")
const GRID := Color("#343840")
const MUTED := Color("#70747C")
const INK := Color("#F2F0EA")
const ACCENT := Color("#FF8A65")
const MIN_FREQUENCY := 80.0
const MAX_FREQUENCY := 20000.0
const MIN_DB := -36.0
const MAX_DB := 12.0

var mode := 0
var cutoff_hz := 18000.0
var resonance := 0.05
var dragging := false

func _ready() -> void:
    custom_minimum_size = Vector2(0, 190)
    size_flags_vertical = Control.SIZE_EXPAND_FILL
    mouse_filter = Control.MOUSE_FILTER_STOP

func set_filter(filter_mode: int, cutoff: float, resonance_value: float) -> void:
    mode = clampi(filter_mode, 0, 2)
    cutoff_hz = clampf(cutoff, MIN_FREQUENCY, MAX_FREQUENCY)
    resonance = clampf(resonance_value, 0.0, 0.95)
    queue_redraw()

func _gui_input(event: InputEvent) -> void:
    if event is InputEventScreenTouch:
        dragging = event.pressed
        if event.pressed:
            _drag_handle(event.position)
        accept_event()
    elif event is InputEventScreenDrag and dragging:
        _drag_handle(event.position)
        accept_event()
    elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
        dragging = event.pressed
        if event.pressed:
            _drag_handle(event.position)
        accept_event()
    elif event is InputEventMouseMotion and dragging:
        _drag_handle(event.position)
        accept_event()

func _drag_handle(position: Vector2) -> void:
    var rect := _graph_rect()
    var x_normalized := clampf(inverse_lerp(rect.position.x, rect.end.x, position.x), 0.0, 1.0)
    cutoff_hz = MIN_FREQUENCY * pow(MAX_FREQUENCY / MIN_FREQUENCY, x_normalized)
    var target_db := lerpf(MAX_DB, MIN_DB,
        clampf(inverse_lerp(rect.position.y, rect.end.y, position.y), 0.0, 1.0))
    var base_db := 0.0 if mode == 2 else -3.01
    var resonance_gain := 12.0 if mode == 2 else 15.0
    resonance = clampf((target_db - base_db) / resonance_gain, 0.0, 0.95)
    queue_redraw()
    filter_changed.emit(cutoff_hz, resonance)

func _graph_rect() -> Rect2:
    return Rect2(Vector2(34, 14), Vector2(maxf(1.0, size.x - 54.0), maxf(1.0, size.y - 40.0)))

func _frequency_x(frequency: float) -> float:
    var normalized := log(clampf(frequency, MIN_FREQUENCY, MAX_FREQUENCY) / MIN_FREQUENCY) / log(MAX_FREQUENCY / MIN_FREQUENCY)
    var rect := _graph_rect()
    return rect.position.x + rect.size.x * normalized

func _db_y(db: float) -> float:
    var rect := _graph_rect()
    return lerpf(rect.end.y, rect.position.y, inverse_lerp(MIN_DB, MAX_DB, clampf(db, MIN_DB, MAX_DB)))

func _response_db(frequency: float) -> float:
    var safe_frequency := maxf(frequency, 1.0)
    var safe_cutoff := maxf(cutoff_hz, 1.0)
    var ratio := safe_frequency / safe_cutoff
    var octave_distance := log(ratio) / log(2.0)
    var resonance_bump := exp(-pow(octave_distance * 2.2, 2.0))
    match mode:
        1:
            var high_pass_base := -10.0 * log(1.0 + pow(1.0 / ratio, 4.0)) / log(10.0)
            return high_pass_base + resonance * 15.0 * resonance_bump
        2:
            return -12.0 * absf(octave_distance) + resonance * 12.0 * resonance_bump
        _:
            var low_pass_base := -10.0 * log(1.0 + pow(ratio, 4.0)) / log(10.0)
            return low_pass_base + resonance * 15.0 * resonance_bump

func _handle_position() -> Vector2:
    return Vector2(_frequency_x(cutoff_hz), _db_y(_response_db(cutoff_hz)))

func _draw() -> void:
    var rect := _graph_rect()
    draw_rect(Rect2(Vector2.ZERO, size), BACKGROUND, true)
    for db in [-24.0, -12.0, 0.0]:
        var y := _db_y(db)
        draw_line(Vector2(rect.position.x, y), Vector2(rect.end.x, y), GRID, 1.0)
    for frequency in [100.0, 1000.0, 10000.0]:
        var x := _frequency_x(frequency)
        draw_line(Vector2(x, rect.position.y), Vector2(x, rect.end.y), GRID, 1.0)

    var curve := PackedVector2Array()
    var fill := PackedVector2Array()
    for index in 129:
        var normalized := float(index) / 128.0
        var frequency := MIN_FREQUENCY * pow(MAX_FREQUENCY / MIN_FREQUENCY, normalized)
        var point := Vector2(rect.position.x + rect.size.x * normalized, _db_y(_response_db(frequency)))
        curve.append(point)
        fill.append(point)
    fill.append(Vector2(rect.end.x, rect.end.y))
    fill.append(Vector2(rect.position.x, rect.end.y))
    draw_colored_polygon(fill, Color(1.0, 0.54, 0.40, 0.13))
    draw_polyline(curve, ACCENT, 3.0, true)

    var handle := _handle_position()
    draw_line(Vector2(handle.x, rect.position.y), Vector2(handle.x, rect.end.y), Color(1.0, 0.54, 0.40, 0.24), 1.0)
    draw_circle(handle, 12.0, INK)
    draw_circle(handle, 8.0, ACCENT)

    var font := get_theme_default_font()
    draw_string(font, Vector2(_frequency_x(100.0) - 10.0, size.y - 7.0), "100", HORIZONTAL_ALIGNMENT_LEFT, -1, 10, MUTED)
    draw_string(font, Vector2(_frequency_x(1000.0) - 7.0, size.y - 7.0), "1K", HORIZONTAL_ALIGNMENT_LEFT, -1, 10, MUTED)
    draw_string(font, Vector2(_frequency_x(10000.0) - 10.0, size.y - 7.0), "10K", HORIZONTAL_ALIGNMENT_LEFT, -1, 10, MUTED)
    draw_string(font, Vector2(4.0, _db_y(0.0) + 4.0), "0", HORIZONTAL_ALIGNMENT_LEFT, -1, 10, MUTED)
    draw_string(font, Vector2(4.0, _db_y(-24.0) + 4.0), "-24", HORIZONTAL_ALIGNMENT_LEFT, -1, 10, MUTED)
