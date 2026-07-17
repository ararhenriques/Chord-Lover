extends Control
class_name BpmControl

signal bpm_changed(bpm: int)
signal metronome_toggle_requested
signal gesture_finished

const MIN_BPM := 40
const MAX_BPM := 300
const PIXELS_PER_BPM := 5.0
const HOLD_SECONDS := 0.55
const DRAG_THRESHOLD := 8.0
const PANEL := Color("#25282E")
const INK := Color("#F2F0EA")
const MUTED := Color("#8E9198")
const ACCENT := Color("#FF8A65")

var bpm := 120
var metronome_enabled := false
var active_touch := -1
var dragging_mouse := false
var press_msec := 0
var drag_distance := 0.0
var pixel_accumulator := 0.0
var hold_timer: Timer

func _ready() -> void:
    custom_minimum_size = Vector2(92, 40)
    mouse_default_cursor_shape = Control.CURSOR_VSIZE
    hold_timer = Timer.new()
    hold_timer.one_shot = true
    hold_timer.wait_time = HOLD_SECONDS
    hold_timer.timeout.connect(_on_hold_timeout)
    add_child(hold_timer)
    queue_redraw()

func set_bpm(value: int, emit_change := false) -> void:
    var next := clampi(value, MIN_BPM, MAX_BPM)
    if next == bpm:
        return
    bpm = next
    queue_redraw()
    if emit_change:
        bpm_changed.emit(bpm)

func set_metronome_enabled(enabled: bool) -> void:
    metronome_enabled = enabled
    queue_redraw()

func _gui_input(event: InputEvent) -> void:
    if event is InputEventScreenTouch:
        if event.pressed and active_touch < 0:
            active_touch = event.index
            _begin_gesture()
            accept_event()
        elif not event.pressed and event.index == active_touch:
            active_touch = -1
            _end_gesture()
            accept_event()
    elif event is InputEventScreenDrag and event.index == active_touch:
        _adjust(event.relative.y)
        accept_event()
    elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
        if event.pressed:
            dragging_mouse = true
            _begin_gesture()
        elif dragging_mouse:
            dragging_mouse = false
            _end_gesture()
        accept_event()
    elif event is InputEventMouseMotion and dragging_mouse:
        _adjust(event.relative.y)
        accept_event()

func _begin_gesture() -> void:
    press_msec = Time.get_ticks_msec()
    drag_distance = 0.0
    pixel_accumulator = 0.0
    hold_timer.start()

func _adjust(vertical_pixels: float) -> void:
    drag_distance += absf(vertical_pixels)
    if drag_distance >= DRAG_THRESHOLD:
        hold_timer.stop()
    pixel_accumulator -= vertical_pixels
    var steps := int(pixel_accumulator / PIXELS_PER_BPM)
    if steps != 0:
        pixel_accumulator -= float(steps) * PIXELS_PER_BPM
        set_bpm(bpm + steps, true)

func _end_gesture() -> void:
    hold_timer.stop()
    gesture_finished.emit()

func _on_hold_timeout() -> void:
    if drag_distance < DRAG_THRESHOLD and (active_touch >= 0 or dragging_mouse):
        metronome_toggle_requested.emit()

func _draw() -> void:
    var rect := Rect2(Vector2.ZERO, size)
    draw_style_box(_rounded_box(ACCENT if metronome_enabled else PANEL, 12.0), rect)
    var ink := Color("#17191D") if metronome_enabled else INK
    var center_x := size.x * 0.5
    draw_colored_polygon(PackedVector2Array([
        Vector2(center_x, 4.0), Vector2(center_x - 5.0, 10.0), Vector2(center_x + 5.0, 10.0)]), ink)
    draw_colored_polygon(PackedVector2Array([
        Vector2(center_x, size.y - 4.0), Vector2(center_x - 5.0, size.y - 10.0), Vector2(center_x + 5.0, size.y - 10.0)]), ink)
    var text := str(bpm)
    var font := get_theme_default_font()
    var text_size := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1.0, 14)
    draw_string(font, Vector2((size.x - text_size.x) * 0.5, size.y * 0.5 + 5.0), text,
        HORIZONTAL_ALIGNMENT_LEFT, -1.0, 14, ink)
    if metronome_enabled:
        draw_circle(Vector2(size.x - 8.0, 8.0), 2.5, Color("#17191D"))

func _rounded_box(color: Color, radius: float) -> StyleBoxFlat:
    var box := StyleBoxFlat.new()
    box.bg_color = color
    box.corner_radius_top_left = int(radius)
    box.corner_radius_top_right = int(radius)
    box.corner_radius_bottom_left = int(radius)
    box.corner_radius_bottom_right = int(radius)
    return box
