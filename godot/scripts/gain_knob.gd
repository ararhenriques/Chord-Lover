extends Control
class_name GainKnob

signal gain_changed(decibels: float)

const MIN_DB := -48.0
const MAX_DB := 6.0
const DB_PER_PIXEL := 0.12
const INK := Color("#F2F0EA")
const MUTED := Color("#8E9198")
const PANEL := Color("#25282E")
const ACCENT := Color("#FF8A65")

var decibels := -12.0
var active_touch := -1
var dragging_mouse := false
var value_label: Label

func _ready() -> void:
    custom_minimum_size = Vector2(92, 94)
    mouse_default_cursor_shape = Control.CURSOR_HSIZE
    value_label = Label.new()
    value_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
    value_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    value_label.add_theme_color_override("font_color", INK)
    value_label.add_theme_font_size_override("font_size", 12)
    value_label.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
    value_label.offset_top = -25.0
    value_label.offset_bottom = -3.0
    add_child(value_label)
    _refresh()

func set_gain_db(value: float, emit_change := false) -> void:
    var next := clampf(value, MIN_DB, MAX_DB)
    if is_equal_approx(next, decibels):
        return
    decibels = next
    _refresh()
    if emit_change:
        gain_changed.emit(decibels)

func angle_for_db(value: float) -> float:
    var safe := clampf(value, MIN_DB, MAX_DB)
    if safe <= 0.0:
        return lerpf(deg_to_rad(-225.0), deg_to_rad(-90.0), inverse_lerp(MIN_DB, 0.0, safe))
    return lerpf(deg_to_rad(-90.0), deg_to_rad(-45.0), inverse_lerp(0.0, MAX_DB, safe))

func _gui_input(event: InputEvent) -> void:
    if event is InputEventScreenTouch:
        if event.pressed and active_touch < 0:
            active_touch = event.index
            if event.double_tap:
                _reset_to_unity()
            accept_event()
        elif not event.pressed and event.index == active_touch:
            active_touch = -1
            accept_event()
    elif event is InputEventScreenDrag and event.index == active_touch:
        _adjust(event.relative.x)
        accept_event()
    elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
        dragging_mouse = event.pressed
        if event.pressed and event.double_click:
            _reset_to_unity()
        accept_event()
    elif event is InputEventMouseMotion and dragging_mouse:
        _adjust(event.relative.x)
        accept_event()

func _adjust(horizontal_pixels: float) -> void:
    if not is_zero_approx(horizontal_pixels):
        set_gain_db(decibels + horizontal_pixels * DB_PER_PIXEL, true)

func _reset_to_unity() -> void:
    set_gain_db(0.0, true)

func _refresh() -> void:
    if value_label != null:
        if absf(decibels) < 0.05:
            value_label.text = "0.0 dB"
        else:
            value_label.text = "%+.1f dB" % decibels
    queue_redraw()

func _draw() -> void:
    var center := Vector2(size.x * 0.5, 42.0)
    var radius := 23.0
    var font := get_theme_default_font()
    var caption := "GAIN"
    var caption_size := font.get_string_size(caption, HORIZONTAL_ALIGNMENT_LEFT, -1.0, 11)
    draw_string(font, Vector2((size.x - caption_size.x) * 0.5, 12.0), caption, HORIZONTAL_ALIGNMENT_LEFT, -1.0, 11, MUTED)
    draw_circle(center, radius + 3.0, Color("#111317"))
    draw_circle(center, radius, PANEL)
    draw_arc(center, radius + 5.0, deg_to_rad(-225.0), deg_to_rad(-45.0), 28, Color("#3A3E46"), 2.0, true)
    var angle := angle_for_db(decibels)
    var indicator_start := center + Vector2(cos(angle), sin(angle)) * 6.0
    var indicator_end := center + Vector2(cos(angle), sin(angle)) * 18.0
    draw_line(indicator_start, indicator_end, ACCENT, 3.0, true)
    draw_circle(center, 3.0, INK)
