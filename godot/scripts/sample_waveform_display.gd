extends Control
class_name SampleWaveformDisplay

signal range_changed(start_fraction: float, end_fraction: float)

const INK := Color("#F2F0EA")
const MUTED := Color("#5B606A")
const ACCENT := Color("#FF8A65")

var waveform := PackedFloat32Array()
var start_fraction := 0.0
var end_fraction := 1.0
var dragging := 0

func _ready() -> void:
    custom_minimum_size = Vector2(0, 96)
    mouse_filter = Control.MOUSE_FILTER_STOP

func set_waveform(values: PackedFloat32Array, start_value: float, end_value: float) -> void:
    waveform = values
    start_fraction = clampf(start_value, 0.0, 0.995)
    end_fraction = clampf(end_value, start_fraction + 0.005, 1.0)
    queue_redraw()

func _gui_input(event: InputEvent) -> void:
    if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
        if event.pressed:
            var x := clampf(event.position.x / maxf(size.x, 1.0), 0.0, 1.0)
            dragging = 1 if absf(x - start_fraction) <= absf(x - end_fraction) else 2
            _move_handle(x)
        else:
            dragging = 0
        accept_event()
    elif event is InputEventMouseMotion and dragging != 0:
        _move_handle(clampf(event.position.x / maxf(size.x, 1.0), 0.0, 1.0))
        accept_event()
    elif event is InputEventScreenTouch:
        if event.pressed:
            var x := clampf(event.position.x / maxf(size.x, 1.0), 0.0, 1.0)
            dragging = 1 if absf(x - start_fraction) <= absf(x - end_fraction) else 2
            _move_handle(x)
        else:
            dragging = 0
        accept_event()
    elif event is InputEventScreenDrag and dragging != 0:
        _move_handle(clampf(event.position.x / maxf(size.x, 1.0), 0.0, 1.0))
        accept_event()

func _move_handle(value: float) -> void:
    if dragging == 1:
        start_fraction = minf(value, end_fraction - 0.005)
    else:
        end_fraction = maxf(value, start_fraction + 0.005)
    range_changed.emit(start_fraction, end_fraction)
    queue_redraw()

func _draw() -> void:
    var rect := Rect2(Vector2.ZERO, size)
    draw_rect(rect, Color("#101216"), true)
    var center := size.y * 0.5
    draw_line(Vector2(0, center), Vector2(size.x, center), MUTED, 1.0)
    if waveform.size() > 1:
        var points := PackedVector2Array()
        for index in waveform.size():
            points.append(Vector2(
                float(index) * size.x / float(waveform.size() - 1),
                center - (waveform[index] * center * 0.82)))
        draw_polyline(points, INK, 1.6, true)
    var left := start_fraction * size.x
    var right := end_fraction * size.x
    draw_rect(Rect2(0, 0, left, size.y), Color(0.04, 0.05, 0.06, 0.72), true)
    draw_rect(Rect2(right, 0, size.x - right, size.y), Color(0.04, 0.05, 0.06, 0.72), true)
    draw_line(Vector2(left, 0), Vector2(left, size.y), ACCENT, 3.0)
    draw_line(Vector2(right, 0), Vector2(right, size.y), ACCENT, 3.0)
    draw_circle(Vector2(left, 12), 7.0, ACCENT)
    draw_circle(Vector2(right, 12), 7.0, ACCENT)
