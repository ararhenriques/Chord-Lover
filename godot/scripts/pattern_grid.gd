class_name PatternGrid
extends Control

signal pattern_changed(steps: Array)

const ACTIVE := Color("#FF8A65")
const INACTIVE := Color("#343840")
const INACTIVE_ALT := Color("#2A2E35")
const PLAYHEAD := Color("#F2F0EA")
const CELL_GAP := 2.0
const BAR_GAP := 8.0
const LABEL_HEIGHT := 28.0

var bars := 4
var thirty_second_enabled := false
var steps: Array = []
var playhead := -1
var _drag_value := true
var _last_drag_step := -1
var _last_touch_msec := -1000

func _ready() -> void:
    custom_minimum_size = Vector2(0, 190)
    mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
    _ensure_steps()

func set_bars(value: int) -> void:
    bars = clampi(value, 1, 4)
    _ensure_steps()
    queue_redraw()

func set_thirty_second_enabled(enabled: bool) -> void:
    thirty_second_enabled = enabled
    queue_redraw()

func set_steps(value: Array) -> void:
    steps = value.duplicate()
    _ensure_steps()
    queue_redraw()

func get_steps() -> Array:
    return steps.duplicate()

func set_playhead(value: int) -> void:
    if playhead == value:
        return
    playhead = value
    queue_redraw()

func _ensure_steps() -> void:
    var wanted := bars * 32
    while steps.size() < wanted:
        steps.append(false)
    if steps.size() > wanted:
        steps.resize(wanted)

func _draw() -> void:
    var columns := bars * 16
    if columns <= 0:
        return
    var gap := CELL_GAP
    var bar_gap := BAR_GAP
    var total_bar_gaps := float(maxi(0, bars - 1)) * bar_gap
    var cell_width := maxf(8.0, (size.x - total_bar_gaps - gap * float(columns - 1)) / float(columns))
    var label_height := LABEL_HEIGHT
    var row_count := 2 if thirty_second_enabled else 1
    var row_gap := 12.0 if thirty_second_enabled else 0.0
    var cell_height := maxf(42.0, (size.y - label_height - row_gap) / float(row_count))
    for column in columns:
        var bar := column / 16
        var x := float(column) * (cell_width + gap) + float(bar) * bar_gap
        for row in row_count:
            var local_column := column % 16
            var step_index := bar * 32 + (row * 16 + local_column if thirty_second_enabled else local_column * 2)
            var y := label_height + float(row) * (cell_height + row_gap)
            var rect := Rect2(x, y, cell_width, cell_height)
            var fill := ACTIVE if bool(steps[step_index]) else (INACTIVE if row == 0 else INACTIVE_ALT)
            draw_style_box(_box(fill, 5.0), rect)
            if step_index == playhead:
                # A bright rail and marker make the current rhythm position
                # readable even when the tick itself is inactive.
                draw_rect(rect.grow(3.0), PLAYHEAD, false, 3.0)
                draw_circle(Vector2(rect.get_center().x, label_height - 7.0), 5.0, ACTIVE)
        if column % 16 == 0:
            draw_string(ThemeDB.fallback_font, Vector2(x, 18.0), "BAR %d" % (bar + 1),
                HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color("#8E9198"))

func _gui_input(event: InputEvent) -> void:
    if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
        # Android may synthesize a mouse click immediately after a touch. If
        # both toggle the same step, the nodule appears to ignore the tap.
        if Time.get_ticks_msec() - _last_touch_msec < 300:
            accept_event()
            return
        if event.pressed:
            var index := _step_at(event.position)
            if index >= 0:
                _drag_value = not bool(steps[index])
                _set_step(index, _drag_value)
                _last_drag_step = index
                accept_event()
        else:
            _last_drag_step = -1
    elif event is InputEventMouseMotion and event.button_mask & MOUSE_BUTTON_MASK_LEFT:
        if Time.get_ticks_msec() - _last_touch_msec < 300:
            accept_event()
            return
        var index := _step_at(event.position)
        if index >= 0 and index != _last_drag_step:
            _set_step(index, _drag_value)
            _last_drag_step = index
            accept_event()
    elif event is InputEventScreenTouch:
        _last_touch_msec = Time.get_ticks_msec()
        if event.pressed:
            var index := _step_at(event.position)
            if index >= 0:
                _drag_value = not bool(steps[index])
                _set_step(index, _drag_value)
                _last_drag_step = index
                accept_event()
        else:
            _last_drag_step = -1
    elif event is InputEventScreenDrag:
        _last_touch_msec = Time.get_ticks_msec()
        var index := _step_at(event.position)
        if index >= 0 and index != _last_drag_step:
            _set_step(index, _drag_value)
            _last_drag_step = index
            accept_event()

func _step_at(point: Vector2) -> int:
    var columns := bars * 16
    if columns <= 0 or point.x < -12.0 or point.x > size.x + 12.0:
        return -1
    var gap := CELL_GAP
    var bar_gap := BAR_GAP
    var total_bar_gaps := float(maxi(0, bars - 1)) * bar_gap
    var cell_width := maxf(8.0, (size.x - total_bar_gaps - gap * float(columns - 1)) / float(columns))
    var label_height := LABEL_HEIGHT
    var row_count := 2 if thirty_second_enabled else 1
    var row_gap := 12.0 if thirty_second_enabled else 0.0
    var cell_height := maxf(42.0, (size.y - label_height - row_gap) / float(row_count))
    if point.y < label_height - 12.0 or point.y > size.y + 12.0:
        return -1

    # Treat the visual gaps as part of the nearest tick's touch target. With
    # 64 columns on a phone, requiring the finger to land inside the narrow
    # painted rectangle made valid-looking taps miss far too often.
    var closest_column := 0
    var closest_column_distance := INF
    for column in columns:
        var bar := column / 16
        var x := float(column) * (cell_width + gap) + float(bar) * bar_gap
        var distance := absf(point.x - (x + cell_width * 0.5))
        if distance < closest_column_distance:
            closest_column = column
            closest_column_distance = distance

    var closest_row := 0
    if row_count > 1:
        var first_center := label_height + cell_height * 0.5
        var second_center := label_height + cell_height + row_gap + cell_height * 0.5
        closest_row = 1 if absf(point.y - second_center) < absf(point.y - first_center) else 0
    var closest_bar := closest_column / 16
    var local_column := closest_column % 16
    return closest_bar * 32 + (
        closest_row * 16 + local_column if thirty_second_enabled else local_column * 2)

func _set_step(index: int, active: bool) -> void:
    if index < 0 or index >= steps.size() or bool(steps[index]) == active:
        return
    steps[index] = active
    queue_redraw()
    pattern_changed.emit(get_steps())

func _box(color: Color, radius: float) -> StyleBoxFlat:
    var box := StyleBoxFlat.new()
    box.bg_color = color
    box.corner_radius_top_left = int(radius)
    box.corner_radius_top_right = int(radius)
    box.corner_radius_bottom_left = int(radius)
    box.corner_radius_bottom_right = int(radius)
    return box
