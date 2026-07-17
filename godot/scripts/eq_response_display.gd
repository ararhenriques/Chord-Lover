extends Control
class_name EqResponseDisplay

signal eq_changed(
    low_db: float, mid_db: float, high_db: float,
    low_hz: float, mid_hz: float, high_hz: float)

const BACKGROUND := Color("#101216")
const GRID := Color("#343840")
const MUTED := Color("#70747C")
const INK := Color("#F2F0EA")
const ACCENT := Color("#FF8A65")
const MIN_FREQUENCY := 60.0
const MAX_FREQUENCY := 18000.0
const MIN_DB := -12.0
const MAX_DB := 12.0
const BAND_MIN_FREQUENCIES := [60.0, 200.0, 2000.0]
const BAND_MAX_FREQUENCIES := [800.0, 6000.0, 18000.0]

var low_db := 0.0
var mid_db := 0.0
var high_db := 0.0
var low_hz := 120.0
var mid_hz := 1100.0
var high_hz := 9000.0
var active_band := -1

func _ready() -> void:
    custom_minimum_size = Vector2(0, 250)
    size_flags_vertical = Control.SIZE_EXPAND_FILL
    mouse_filter = Control.MOUSE_FILTER_STOP

func set_eq(low: float, mid: float, high: float, low_frequency: float, mid_frequency: float, high_frequency: float) -> void:
    low_db = clampf(low, MIN_DB, MAX_DB)
    mid_db = clampf(mid, MIN_DB, MAX_DB)
    high_db = clampf(high, MIN_DB, MAX_DB)
    low_hz = clampf(low_frequency, BAND_MIN_FREQUENCIES[0], BAND_MAX_FREQUENCIES[0])
    mid_hz = clampf(mid_frequency, BAND_MIN_FREQUENCIES[1], BAND_MAX_FREQUENCIES[1])
    high_hz = clampf(high_frequency, BAND_MIN_FREQUENCIES[2], BAND_MAX_FREQUENCIES[2])
    queue_redraw()

func _gui_input(event: InputEvent) -> void:
    if event is InputEventScreenTouch:
        if event.pressed:
            _begin_drag(event.position)
        else:
            active_band = -1
        accept_event()
    elif event is InputEventScreenDrag and active_band >= 0:
        _drag_handle(event.position)
        accept_event()
    elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
        if event.pressed:
            _begin_drag(event.position)
        else:
            active_band = -1
        accept_event()
    elif event is InputEventMouseMotion and active_band >= 0:
        _drag_handle(event.position)
        accept_event()

func _begin_drag(position: Vector2) -> void:
    active_band = 0
    var nearest_x := absf(position.x - _frequency_x(_band_frequency(0)))
    for band in range(1, 3):
        var distance := absf(position.x - _frequency_x(_band_frequency(band)))
        if distance < nearest_x:
            nearest_x = distance
            active_band = band
    _drag_handle(position)

func _drag_handle(position: Vector2) -> void:
    if active_band < 0 or active_band > 2:
        return
    var rect := _graph_rect()
    var normalized := clampf(inverse_lerp(rect.end.y, rect.position.y, position.y), 0.0, 1.0)
    var gain := lerpf(MIN_DB, MAX_DB, normalized)
    var x_normalized := clampf(inverse_lerp(rect.position.x, rect.end.x, position.x), 0.0, 1.0)
    var frequency := MIN_FREQUENCY * pow(MAX_FREQUENCY / MIN_FREQUENCY, x_normalized)
    frequency = clampf(frequency, BAND_MIN_FREQUENCIES[active_band], BAND_MAX_FREQUENCIES[active_band])
    match active_band:
        0:
            low_db = gain
            low_hz = frequency
        1:
            mid_db = gain
            mid_hz = frequency
        2:
            high_db = gain
            high_hz = frequency
    queue_redraw()
    eq_changed.emit(low_db, mid_db, high_db, low_hz, mid_hz, high_hz)

func _band_frequency(band: int) -> float:
    return low_hz if band == 0 else (mid_hz if band == 1 else high_hz)

func _graph_rect() -> Rect2:
    return Rect2(Vector2(40, 16), Vector2(maxf(1.0, size.x - 60.0), maxf(1.0, size.y - 44.0)))

func _frequency_x(frequency: float) -> float:
    var normalized := log(clampf(frequency, MIN_FREQUENCY, MAX_FREQUENCY) / MIN_FREQUENCY) / log(MAX_FREQUENCY / MIN_FREQUENCY)
    var rect := _graph_rect()
    return rect.position.x + rect.size.x * normalized

func _db_y(db: float) -> float:
    var rect := _graph_rect()
    return lerpf(rect.end.y, rect.position.y, inverse_lerp(MIN_DB, MAX_DB, clampf(db, MIN_DB, MAX_DB)))

func _response_db(frequency: float) -> float:
    var safe_frequency := maxf(frequency, 1.0)
    var low_weight := 1.0 / (1.0 + pow(safe_frequency / maxf(low_hz * 2.0, 1.0), 4.0))
    var high_weight := 1.0 / (1.0 + pow(maxf(high_hz * 0.5, 1.0) / safe_frequency, 4.0))
    var mid_octaves := log(safe_frequency / maxf(mid_hz, 1.0)) / log(2.0)
    var mid_weight := exp(-pow(mid_octaves / 0.85, 2.0))
    return (low_db * low_weight) + (mid_db * mid_weight) + (high_db * high_weight)

func _handle_position(band: int) -> Vector2:
    var gain := low_db if band == 0 else (mid_db if band == 1 else high_db)
    return Vector2(_frequency_x(_band_frequency(band)), _db_y(gain))

func _format_frequency(frequency: float) -> String:
    if frequency >= 1000.0:
        return "%.1fK" % (frequency / 1000.0)
    return "%d" % int(round(frequency))

func _draw() -> void:
    var rect := _graph_rect()
    draw_rect(Rect2(Vector2.ZERO, size), BACKGROUND, true)
    for db in [-12.0, -6.0, 0.0, 6.0, 12.0]:
        var y := _db_y(db)
        draw_line(Vector2(rect.position.x, y), Vector2(rect.end.x, y),
            GRID.lightened(0.12) if is_zero_approx(db) else GRID, 1.5 if is_zero_approx(db) else 1.0)
    for frequency in [100.0, 1000.0, 10000.0]:
        var x := _frequency_x(frequency)
        draw_line(Vector2(x, rect.position.y), Vector2(x, rect.end.y), GRID, 1.0)

    var curve := PackedVector2Array()
    for index in 161:
        var normalized := float(index) / 160.0
        var frequency := MIN_FREQUENCY * pow(MAX_FREQUENCY / MIN_FREQUENCY, normalized)
        curve.append(Vector2(rect.position.x + rect.size.x * normalized, _db_y(_response_db(frequency))))
    var zero_y := _db_y(0.0)
    var fill := PackedVector2Array(curve)
    fill.append(Vector2(rect.end.x, zero_y))
    fill.append(Vector2(rect.position.x, zero_y))
    draw_colored_polygon(fill, Color(1.0, 0.54, 0.40, 0.16))
    draw_polyline(curve, ACCENT, 3.0, true)

    var font := get_theme_default_font()
    for band in 3:
        var point := _handle_position(band)
        draw_circle(point, 20.0, Color(1.0, 0.54, 0.40, 0.16))
        draw_circle(point, 11.0, INK)
        draw_circle(point, 7.0, ACCENT)
        draw_string(font, point + Vector2(-4.0, 4.0), ["L", "M", "H"][band],
            HORIZONTAL_ALIGNMENT_LEFT, -1, 9, Color("#17191D"))
        draw_string(font, point + Vector2(-13.0, -25.0), _format_frequency(_band_frequency(band)),
            HORIZONTAL_ALIGNMENT_LEFT, -1, 9, MUTED)

    for marker in [[100.0, "100"], [1000.0, "1K"], [10000.0, "10K"]]:
        draw_string(font, Vector2(_frequency_x(float(marker[0])) - 10.0, size.y - 7.0), str(marker[1]),
            HORIZONTAL_ALIGNMENT_LEFT, -1, 10, MUTED)
    for db in [-12, 0, 12]:
        var label := "+12" if db == 12 else str(db)
        draw_string(font, Vector2(5.0, _db_y(float(db)) + 4.0), label,
            HORIZONTAL_ALIGNMENT_LEFT, -1, 10, MUTED)
