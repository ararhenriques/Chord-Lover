extends SceneTree

const PerformanceSurfaceScript := preload("res://scripts/performance_surface.gd")
const RadialPerformanceSurfaceScript := preload("res://scripts/radial_performance_surface.gd")
const LoverPerformanceSurfaceScript := preload("res://scripts/lover_performance_surface.gd")
const HaloPerformanceSurfaceScript := preload("res://scripts/halo_performance_surface.gd")
const ChordColorSelectorScript := preload("res://scripts/chord_color_selector.gd")
const GainKnobScript := preload("res://scripts/gain_knob.gd")
const PatternGridScript := preload("res://scripts/pattern_grid.gd")
const MainScript := preload("res://scripts/main.gd")

class FakeSynth:
    extends RefCounted
    var events: Array[String] = []
    var colors: Array[int] = []
    var string_counts: Array[int] = []
    var tone_offsets: Array[float] = []
    var polyphonic_events: Array[bool] = []
    var waterfall_events: Array[bool] = []
    var inversions: Array[int] = []
    var buffer_bursts := 3
    var chord_humanize_ms := 0.0

    func chord_name(degree: int, _color := 0, _inversion := 0) -> String:
        return "Chord%d" % degree

    func chord_on(degree: int, color := 0, _velocity := 0.85, inversion := 0) -> bool:
        events.append("on%d" % degree)
        colors.append(color)
        inversions.append(inversion)
        return true

    func chord_morph(degree: int, color := 0, _velocity := 0.85, inversion := 0) -> bool:
        events.append("morph%d" % degree)
        colors.append(color)
        inversions.append(inversion)
        return true

    func chord_notes(_degree: int, _color := 0, _inversion := 0) -> PackedInt32Array:
        return PackedInt32Array([60, 64, 67])

    func chord_strum_note(
            degree: int,
            note_index: int,
            color := 0,
            _velocity := 0.85,
            inversion := 0,
            string_count := 0,
            tone_offset := 0.5,
            polyphonic := false,
            waterfall := false) -> bool:
        events.append("strum%d:%d" % [degree, note_index])
        colors.append(color)
        string_counts.append(string_count)
        tone_offsets.append(tone_offset)
        polyphonic_events.append(polyphonic)
        waterfall_events.append(waterfall)
        inversions.append(inversion)
        return true

    func chord_off(degree: int) -> bool:
        events.append("off%d" % degree)
        return true

    func all_notes_off() -> bool:
        events.append("all_off")
        return true

    func set_octave(octave: int) -> void:
        events.append("octave%d" % octave)

    func set_max_voices(voice_count: int) -> void:
        events.append("voices%d" % voice_count)

    func set_chord_note_count(note_count: int) -> void:
        events.append("chord_notes%d" % note_count)

    func set_chord_humanize_ms(milliseconds: float) -> void:
        chord_humanize_ms = milliseconds
        events.append("humanize%d" % int(round(milliseconds)))

    func set_minor(use_minor: bool) -> void:
        events.append("minor%d" % int(use_minor))

    func set_tonic(pitch_class: int) -> void:
        events.append("tonic%d" % pitch_class)

    func set_native_buffer_bursts(burst_count: int) -> bool:
        buffer_bursts = burst_count
        events.append("buffer%d" % burst_count)
        return true

    func native_buffer_size_frames() -> int:
        return buffer_bursts * 192

    func native_sample_rate() -> int:
        return 48000

var failures := 0
var checks_run := 0

func _initialize() -> void:
    _check(int(ProjectSettings.get_setting("display/window/handheld/orientation", -1)) == 4,
        "mobile orientation follows the sensor across both landscape directions")
    _test_chord_glide()
    _test_radial_chord_glide()
    _test_lover_layout()
    _test_halo_layout()
    _test_all_layouts_mirror_hit_targets()
    _test_vertical_strum()
    _test_strum_color_relative_note()
    _test_polyphonic_strum_and_color_retarget()
    _test_color_joystick()
    _test_held_chord_color_updates_immediately()
    _test_gain_knob()
    _test_single_chord_priority()
    _test_inversion_editing()
    _test_settings_controls()
    _test_fx_tempo_sync()
    _test_keyboard_layout_round_trip()
    if failures == 0:
        print("gesture checks run: ", checks_run)
        print("Chord Lover gesture tests passed.")
    quit(failures)

func _test_chord_glide() -> void:
    var surface = PerformanceSurfaceScript.new()
    surface.size = Vector2(1000, 600)
    root.add_child(surface)
    surface._rebuild_pad_rects()
    var events: Array[String] = []
    surface.pad_pressed.connect(func(degree: int) -> void: events.append("on%d" % degree))
    surface.pad_released.connect(func(degree: int) -> void: events.append("off%d" % degree))

    surface._begin_touch(7, surface.pad_rects[1].get_center())
    surface._update_touch(7, surface.pad_rects[3].get_center())
    _check(events == ["on1", "on3", "off1"], "pad glide acquires the next chord before releasing the old chord")
    _check(surface.get_pressed_degrees() == [3], "pad glide leaves only the destination chord held")
    surface._end_touch(7)
    _check(events.back() == "off3", "lifting after a glide releases the destination chord")

    surface._begin_touch(8, Vector2(-10, -10))
    surface._update_touch(8, surface.pad_rects[5].get_center())
    _check(events.back() == "on5", "a touch beginning between pads can glide into a chord")
    surface._end_touch(8)
    surface.queue_free()

func _test_color_joystick() -> void:
    var selector = ChordColorSelectorScript.new()
    selector.size = Vector2(430, 390)
    root.add_child(selector)
    selector._rebuild_centers()
    var selections: Array[int] = []
    selector.color_selected.connect(func(color: int) -> void: selections.append(color))

    selector._begin_touch(9, selector.centers[0])
    selector._select_at(selector.centers[5])
    selector._select_at(selector.centers[8])
    _check(selector.selected_color == 8, "color joystick follows the finger around the wheel")
    _check(selections == [5, 8], "color joystick emits each crossed color without lifting")
    selector._select_at(selector.centers[0])
    _check(selector.selected_color == 0, "color joystick returns to Base in its center dead zone")
    selector._end_touch(9)

    selector._begin_touch(10, selector.centers[5])
    selector._end_touch(10)
    _check(selector.selected_color == 5, "Sticky color-wheel mode holds its color after release")

    selector.set_wet_mode(true)
    selector._begin_touch(11, selector.centers[8])
    selector._end_touch(11)
    _check(selector.selected_color == 0, "Wet color-wheel mode springs back to Base on release")
    _check(selections.slice(selections.size() - 2) == [8, 0],
        "Wet release emits Base so held chords can morph without retriggering")
    selector.set_wet_mode(false)
    selector.set_color_bank(1)
    selector._select_at(selector.centers[2])
    _check(selector.selected_color == 10 and selector._labels()[2] == "DOM 9",
        "Extended mode maps the same wheel direction to its richer chord color")
    selector.set_color_bank(2)
    selector._select_at(selector.centers[8])
    _check(selector.selected_color == 24 and selector._labels()[8] == "MAJ7 #11",
        "Chromatic mode exposes the advanced jazz and dominant color bank")
    selector.queue_free()

func _test_radial_chord_glide() -> void:
    var surface = RadialPerformanceSurfaceScript.new()
    surface.size = Vector2(1000, 600)
    root.add_child(surface)
    surface._rebuild_pad_rects()
    _check(surface.pad_polygons.size() == 7, "Radial builds seven fan-shaped chord pads")
    for degree in range(1, 8):
        _check(surface._degree_at(surface.label_positions[degree]) == degree,
            "Radial hit testing maps the center of pad %d" % degree)
    var radial_origin := Vector2(surface.size.x * 1.08, surface.size.y * 1.15)
    var radial_direction: Vector2 = (surface.label_positions[3] - radial_origin).normalized()
    _check(
        surface._strum_fraction(3, surface.label_positions[3] + radial_direction * 40.0) >
        surface._strum_fraction(3, surface.label_positions[3] - radial_direction * 40.0),
        "Radial strumming follows the spoke from pivot toward rim")

    var events: Array[String] = []
    surface.pad_pressed.connect(func(degree: int) -> void: events.append("on%d" % degree))
    surface.pad_released.connect(func(degree: int) -> void: events.append("off%d" % degree))
    surface._begin_touch(31, surface.label_positions[1])
    surface._update_touch(31, surface.label_positions[4])
    _check(events == ["on1", "on4", "off1"], "Radial supports continuous drag-across chord handoff")
    surface._end_touch(31)
    _check(events.back() == "off4", "Radial releases the final chord when the finger lifts")
    surface.queue_free()

func _test_lover_layout() -> void:
    var surface = LoverPerformanceSurfaceScript.new()
    surface.size = Vector2(1000, 600)
    root.add_child(surface)
    surface._rebuild_pad_rects()
    _check(surface.pad_polygons.size() == 7, "Lover builds all seven heart-shaped chord keys")
    for degree in range(1, 8):
        _check(surface._degree_at(surface.label_positions[degree]) == degree,
            "Lover hit testing follows visible key %d" % degree)
    var lobe_radius: float = surface._heart_outer_radius(100.0, deg_to_rad(-154.0))
    var cleft_radius: float = surface._heart_outer_radius(100.0, deg_to_rad(-132.0))
    _check(cleft_radius < lobe_radius * 0.75,
        "Lover geometry forms a distinct cleft between its two lobes")
    _check(cleft_radius > lobe_radius * 0.62,
        "Lover heart cleft remains shallow enough for the extended key 4")
    var separator_2: PackedVector2Array = surface.separator_segments[2]
    var separator_6: PackedVector2Array = surface.separator_segments[6]
    _check(is_equal_approx(separator_2[0].x, separator_2[1].x),
        "Lover key 2 and its continuation division are vertical")
    _check(is_equal_approx(separator_6[0].y, separator_6[1].y),
        "Lover key 6 and its continuation division are horizontal")
    for degree in [2, 4, 6]:
        var separator: PackedVector2Array = surface.separator_segments[degree]
        var key: PackedVector2Array = surface.pad_polygons[degree]
        var key_tip := (key[0] + key[1]) * 0.5
        _check(key_tip.is_equal_approx(separator[1]),
            "Lover key %d ends where its white-key division begins" % degree)
        var starts_offscreen := false
        for point in key:
            starts_offscreen = starts_offscreen or point.x > surface.size.x or point.y > surface.size.y
        _check(starts_offscreen, "Lover key %d originates beyond the screen bezel" % degree)
    for degree in [1, 2, 3]:
        var label: Vector2 = surface.label_positions[degree]
        _check(surface._strum_fraction(degree, label + Vector2.UP * 30.0) >
            surface._strum_fraction(degree, label + Vector2.DOWN * 30.0),
            "Lover key %d strums vertically" % degree)
    var diagonal_direction: Vector2 = Vector2(
        cos(surface.SEPARATOR_4_ANGLE),
        sin(surface.SEPARATOR_4_ANGLE)).normalized()
    for degree in [4, 5]:
        var label: Vector2 = surface.label_positions[degree]
        _check(surface._strum_fraction(degree, label + diagonal_direction * 30.0) >
            surface._strum_fraction(degree, label - diagonal_direction * 30.0),
            "Lover key %d strums diagonally" % degree)
    for degree in [6, 7]:
        var label: Vector2 = surface.label_positions[degree]
        _check(surface._strum_fraction(degree, label + Vector2.LEFT * 30.0) >
            surface._strum_fraction(degree, label + Vector2.RIGHT * 30.0),
            "Lover key %d strums horizontally" % degree)
    surface.queue_free()

func _test_halo_layout() -> void:
    var surface = HaloPerformanceSurfaceScript.new()
    surface.size = Vector2(1000, 600)
    root.add_child(surface)
    surface._rebuild_pad_rects()
    _check(surface.pad_polygons.size() == 7, "Halo builds seven equal clustered chord keys")
    for degree in range(1, 8):
        _check(surface._degree_at(surface.label_positions[degree]) == degree,
            "Halo hit testing maps the center of key %d" % degree)
    _check(surface.label_positions[1].distance_to(surface.label_positions[4]) < surface.size.y * 0.30,
        "Halo keeps every outer degree within a short thumb move of the tonic")
    var outward: Vector2 = (surface.label_positions[7] - surface.halo_center).normalized()
    _check(
        surface._strum_fraction(7, surface.label_positions[7] + outward * 24.0) >
        surface._strum_fraction(7, surface.label_positions[7] - outward * 24.0),
        "Halo strumming follows each key away from the tonic")

    var right_positions: Dictionary = surface.label_positions.duplicate(true)
    surface.set_left_handed(true)
    for degree in range(1, 8):
        var right_position: Vector2 = right_positions[degree]
        var left_position: Vector2 = surface.label_positions[degree]
        _check(is_equal_approx(right_position.x + left_position.x, surface.size.x),
            "Halo mirrors key %d without mirroring its label" % degree)
        _check(surface._degree_at(left_position) == degree,
            "left-handed Halo preserves hit testing for key %d" % degree)
    surface.queue_free()

func _test_all_layouts_mirror_hit_targets() -> void:
    for surface_script in [PerformanceSurfaceScript, RadialPerformanceSurfaceScript, LoverPerformanceSurfaceScript]:
        var surface = surface_script.new()
        surface.size = Vector2(1000, 600)
        root.add_child(surface)
        surface._rebuild_pad_rects()
        var original_center: Vector2
        if surface is RadialPerformanceSurface:
            original_center = surface.label_positions[3]
        else:
            original_center = surface.pad_rects[3].get_center()
        surface.set_left_handed(true)
        var mirrored_center: Vector2
        if surface is RadialPerformanceSurface:
            mirrored_center = surface.label_positions[3]
        else:
            mirrored_center = surface.pad_rects[3].get_center()
        _check(is_equal_approx(original_center.x + mirrored_center.x, surface.size.x),
            "%s mirrors keyboard geometry for handedness" % surface_script.resource_path.get_file())
        _check(surface._degree_at(mirrored_center) == 3,
            "%s preserves mirrored key hit testing" % surface_script.resource_path.get_file())
        surface.queue_free()

func _test_vertical_strum() -> void:
    var app = MainScript.new()
    var fake := FakeSynth.new()
    var haptic_events: Array[float] = []
    app.haptic_requested.connect(func(_duration: int, amplitude: float) -> void: haptic_events.append(amplitude))
    app.synth = fake
    app.performance = PerformanceSurfaceScript.new()
    app.performance.size = Vector2(1000, 600)
    app.chord_label = Label.new()
    app.detail_label = Label.new()
    app.add_child(app.performance)
    app.add_child(app.chord_label)
    app.add_child(app.detail_label)
    app.performance._rebuild_pad_rects()
    app.performance.pad_strummed.connect(app._on_pad_strummed)
    app.performance.pad_strum_released.connect(app._on_pad_strum_released)
    app.performance.set_strum_mode(true)

    var full_chord_presses: Array[int] = []
    app.performance.pad_pressed.connect(func(degree: int) -> void: full_chord_presses.append(degree))
    var rect: Rect2 = app.performance.pad_rects[1]
    var bottom := Vector2(rect.get_center().x, rect.end.y - 8.0)
    var top := Vector2(rect.get_center().x, rect.position.y + 8.0)
    app.performance._begin_touch(41, bottom)
    _check(fake.events.is_empty(), "Strum mode waits for a swipe instead of firing the full chord on touch")
    app.performance._update_touch(41, top)
    app.performance._end_touch(41)
    while not app.strum_event_queue.is_empty():
        app._drain_strum_event()
    _check(full_chord_presses.is_empty(), "Strum mode never emits the normal full-chord press")
    _check(fake.events == ["strum1:0", "strum1:1", "strum1:2", "strum1:3", "strum1:4", "strum1:5", "off1"],
        "an upward key swipe schedules six individual strings low-to-high")
    _check(fake.string_counts == [6, 6, 6, 6, 6, 6],
        "every scheduled strum note uses the configured string count")
    _check(fake.tone_offsets == [0.5, 0.5, 0.5, 0.5, 0.5, 0.5],
        "every scheduled strum note uses the centered root offset")
    fake.events.clear()
    fake.string_counts.clear()
    app.performance._begin_touch(42, top)
    app.performance._update_touch(42, bottom)
    app.performance._end_touch(42)
    while not app.strum_event_queue.is_empty():
        app._drain_strum_event()
    _check(fake.events == ["strum1:5", "strum1:4", "strum1:3", "strum1:2", "strum1:1", "strum1:0", "off1"],
        "a downward key swipe schedules six individual strings high-to-low")
    _check(haptic_events.size() == 12,
        "every newly reached strum note requests one tactile increment")
    fake.events.clear()
    app.performance._begin_touch(43, bottom)
    var second_key_top := Vector2((app.performance.pad_rects[2] as Rect2).get_center().x, top.y)
    app.performance._update_touch(43, second_key_top)
    _check(int(app.performance.active_touches[43]) == 1,
        "a strum keeps ownership of its starting chord after crossing another key")
    app.performance._end_touch(43)
    while not app.strum_event_queue.is_empty():
        app._drain_strum_event()
    _check(fake.events.any(func(event: String) -> bool: return event.begins_with("strum1:")) and
        not fake.events.any(func(event: String) -> bool: return event.begins_with("strum2:")),
        "follow-through beyond a key continues strumming its captured chord until lift")
    app.free()

func _test_strum_color_relative_note() -> void:
    var app = MainScript.new()
    var fake := FakeSynth.new()
    app.synth = fake
    app.performance = PerformanceSurfaceScript.new()
    app.performance.size = Vector2(1000, 600)
    app.performance.set_strum_mode(true)
    app.performance.strum_pressed_degrees[1] = true
    app.chord_label = Label.new()
    app.detail_label = Label.new()
    app.key_label = Label.new()
    app.add_child(app.performance)
    app.add_child(app.chord_label)
    app.add_child(app.detail_label)
    app.add_child(app.key_label)
    app.single_chord = true

    app._on_pad_strummed(1, 0.4, 0.8)
    app._drain_strum_event()
    app._on_color_selected(2)
    app._drain_strum_event()

    _check(fake.events == ["strum1:2", "strum1:2"],
        "changing color during Strum replaces the same relative string without firing a chord")
    _check(fake.colors == [0, 2],
        "the active relative string adopts the newly selected chord color")
    app.free()

func _test_polyphonic_strum_and_color_retarget() -> void:
    var app = MainScript.new()
    var fake := FakeSynth.new()
    app.synth = fake
    app.performance = PerformanceSurfaceScript.new()
    app.performance.size = Vector2(1000, 600)
    app.performance.set_strum_mode(true)
    app.performance.strum_pressed_degrees[1] = true
    app.chord_label = Label.new()
    app.detail_label = Label.new()
    app.key_label = Label.new()
    app.add_child(app.performance)
    app.add_child(app.chord_label)
    app.add_child(app.detail_label)
    app.add_child(app.key_label)
    app.strum_polyphonic = true

    app._on_pad_strummed(1, 0.2, 0.8)
    app._drain_strum_event()
    app._on_pad_strummed(1, 0.8, 0.8)
    app._drain_strum_event()
    var active: Dictionary = app.strum_active_strings[1]
    _check(active.size() == 1 and active.has(4),
        "Poly holds only the latest string while earlier strings become release tails")
    _check(fake.polyphonic_events == [true, true],
        "Poly mode reaches the native strum engine")

    fake.events.clear()
    fake.colors.clear()
    fake.polyphonic_events.clear()
    app._on_color_selected(3)
    while not app.strum_event_queue.is_empty():
        app._drain_strum_event()
    _check(fake.events == ["strum1:4"],
        "color changes remap the held Poly string without re-arming older release tails")
    _check(fake.colors == [3] and fake.polyphonic_events == [true],
        "the foreground Poly string adopts the new chord color")
    app.free()

func _test_gain_knob() -> void:
    var knob = GainKnobScript.new()
    knob.size = Vector2(92, 94)
    root.add_child(knob)
    knob.set_gain_db(0.0)
    _check(is_equal_approx(knob.angle_for_db(0.0), -PI * 0.5), "gain indicator points directly up at 0 dB")
    knob._adjust(20.0)
    _check(knob.decibels > 0.0, "rightward gain swipe raises the level")
    knob.set_gain_db(0.0)
    knob._adjust(-20.0)
    _check(knob.decibels < 0.0, "leftward gain swipe lowers the level")
    knob._reset_to_unity()
    _check(is_equal_approx(knob.decibels, 0.0), "double-tap reset returns gain to exactly 0 dB")
    knob.queue_free()

func _test_held_chord_color_updates_immediately() -> void:
    var app = MainScript.new()
    var fake := FakeSynth.new()
    var haptic_events: Array[float] = []
    app.haptic_requested.connect(func(_duration: int, amplitude: float) -> void: haptic_events.append(amplitude))
    app.synth = fake
    app.performance = PerformanceSurfaceScript.new()
    app.performance.size = Vector2(1000, 600)
    app.chord_label = Label.new()
    app.detail_label = Label.new()
    app.key_label = Label.new()
    app.add_child(app.performance)
    app.add_child(app.chord_label)
    app.add_child(app.detail_label)
    app.add_child(app.key_label)
    app.performance._rebuild_pad_rects()
    app.performance.pad_pressed.connect(app._on_pad_pressed)
    app.performance.pad_released.connect(app._on_pad_released)

    app.performance._begin_touch(22, app.performance.pad_rects[1].get_center())
    app._on_color_selected(2)
    _check(fake.events == ["on1", "morph1"], "changing color morphs a held chord without a new attack")
    _check(fake.colors == [0, 2], "held chord morph immediately adopts the selected color")
    _check(haptic_events.size() == 2,
        "key press and color change each request tactile feedback")
    app.performance._end_touch(22)
    app.free()

func _test_single_chord_priority() -> void:
    var app = MainScript.new()
    var fake := FakeSynth.new()
    app.synth = fake
    app.chord_label = Label.new()
    app.detail_label = Label.new()
    app.add_child(app.chord_label)
    app.add_child(app.detail_label)
    app.single_chord = true

    app._on_pad_pressed(1)
    app._on_pad_pressed(5)
    _check(fake.events == ["on1", "off1", "on5"], "Single Chord gives the most recently touched chord priority")
    app._on_pad_released(5)
    _check(fake.events.slice(3) == ["off5", "on1"], "Single Chord resumes the previously held chord")
    app._on_pad_released(1)
    _check(fake.events.back() == "off1", "Single Chord releases the final held chord")
    app.free()

func _test_inversion_editing() -> void:
    var app = MainScript.new()
    var fake := FakeSynth.new()
    app.synth = fake
    app.performance = PerformanceSurfaceScript.new()
    app.performance.size = Vector2(1000, 600)
    app.performance._rebuild_pad_rects()
    app.chord_label = Label.new()
    app.detail_label = Label.new()
    app.key_label = Label.new()
    app.key_overlay = Panel.new()
    app.key_overlay.visible = true
    app.key_overlay.z_index = 20
    app.key_overlay_backdrop = ColorRect.new()
    app.key_overlay_backdrop.z_index = 19
    app.key_family_button = app._make_small_button("")
    app.inversion_button = app._make_small_button("INVERSIONS")
    app.inversion_actions_container = HBoxContainer.new()
    app.degree_inversions = {1: 0, 2: 0, 3: 0, 4: 0, 5: 0, 6: 0, 7: 0}
    app.draft_inversions = app.degree_inversions.duplicate(true)
    app.add_child(app.performance)
    app.add_child(app.chord_label)
    app.add_child(app.detail_label)
    app.add_child(app.key_label)
    app.add_child(app.key_overlay_backdrop)
    app.add_child(app.key_overlay)
    app.add_child(app.key_family_button)
    app.add_child(app.inversion_button)
    app.add_child(app.inversion_actions_container)
    app.performance.pad_pressed.connect(app._on_pad_pressed)
    app.performance.pad_released.connect(app._on_pad_released)
    app.performance.pad_inversion_changed.connect(app._on_pad_inversion_changed)

    var original_surface_index: int = app.performance.get_index()
    var original_surface_z: int = app.performance.z_index
    app._begin_inversion_edit()
    _check(app.inversion_editing and app.performance.inversion_mode and
        not app.inversion_button.visible and app.inversion_actions_container.visible,
        "Inversions opens an explicit confirm/cancel editing mode")
    _check(app.performance.get_index() > app.key_overlay_backdrop.get_index() and
        app.performance.get_index() < app.key_overlay.get_index() and
        app.performance.z_index > app.key_overlay_backdrop.z_index,
        "inversion editing exposes the degree keyboard above the outside-tap blocker")
    var blocked_outside_tap := InputEventMouseButton.new()
    blocked_outside_tap.button_index = MOUSE_BUTTON_LEFT
    blocked_outside_tap.pressed = true
    app._on_key_overlay_backdrop_input(blocked_outside_tap)
    _check(app.key_overlay.visible and app.inversion_editing and app.performance.inversion_mode,
        "outside taps are absorbed without dismissing active inversion editing")
    var second_start: Vector2 = app.performance.pad_rects[2].get_center()
    app.performance._begin_touch(70, second_start)
    app.performance._update_touch(70, second_start + Vector2.DOWN * 70.0)
    app.performance._end_touch(70)
    _check(app.draft_inversions[2] == -1 and app.performance.get_inversion(2) == -1,
        "a downward drag creates a negative inversion below root position")
    var start: Vector2 = app.performance.pad_rects[1].get_center()
    app.performance._begin_touch(71, start)
    app.performance._update_touch(71, start + Vector2.UP * 70.0)
    app.performance._end_touch(71)
    _check(app.draft_inversions[1] == 1 and fake.inversions.slice(fake.inversions.size() - 2) == [0, 1],
        "an upward drag auditions root position and then first inversion")
    app._confirm_inversion_edit()
    _check(app.degree_inversions[1] == 1 and app.performance.get_inversion(1) == 1 and
        app.degree_inversions[2] == -1 and not app.performance.inversion_mode,
        "confirm commits the per-degree inversion badge value")
    _check(app.performance.get_index() == original_surface_index and
        app.performance.z_index == original_surface_z,
        "confirm restores the keyboard to its normal input layer")

    app._begin_inversion_edit()
    app.performance._begin_touch(72, start)
    app.performance._update_touch(72, start + Vector2.UP * 70.0)
    app.performance._end_touch(72)
    _check(app.draft_inversions[1] == 2, "a second upward drag reaches second inversion")
    app._cancel_inversion_edit()
    _check(app.degree_inversions[1] == 1 and app.performance.get_inversion(1) == 1,
        "cancel restores the previously confirmed inversions")
    _check(app.performance.get_index() == original_surface_index and
        app.performance.z_index == original_surface_z,
        "cancel restores the keyboard to its normal input layer")

    app.minor = false
    app._toggle_scale_family()
    _check(app.minor and app.key_family_button.text == "MINOR" and app.key_overlay.visible,
        "the centered family button toggles Major/Minor without closing the Key screen")
    app._clear_inversions()
    _check(app.degree_inversions.values().all(func(value: Variant): return int(value) == 0) and
        app.performance.get_inversion(1) == 0 and app.performance.get_inversion(2) == 0,
        "Clear Inversions resets every committed degree to root position")
    app.tonic = 0
    app.key_overlay.visible = false
    app.key_swipe_tracking = true
    app._process_key_swipe_delta(31.0)
    _check(app.tonic == 1 and not app.key_overlay.visible,
        "swiping right on Key advances the root without opening its screen")
    app._on_key_button_pressed()
    _check(not app.key_overlay.visible,
        "the release following a Key swipe does not become an accidental tap")
    app.key_overlay.visible = true
    var outside_tap := InputEventMouseButton.new()
    outside_tap.button_index = MOUSE_BUTTON_LEFT
    outside_tap.pressed = true
    app._on_key_overlay_backdrop_input(outside_tap)
    _check(not app.key_overlay.visible, "tapping outside the Key screen dismisses it")
    app.free()

func _test_settings_controls() -> void:
    var app = MainScript.new()
    var fake := FakeSynth.new()
    app.synth = fake
    app.performance = PerformanceSurfaceScript.new()
    app.single_chord_button = app._make_pill("")
    app.single_chord_button.toggle_mode = true
    app.octave_label = Label.new()
    app.add_child(app.performance)
    app.add_child(app.single_chord_button)
    app.add_child(app.octave_label)
    app._build_factory_sound_presets()
    var factory_names: Array[String] = []
    for preset in app.factory_sound_presets:
        factory_names.append(str(preset["name"]))
    for expected in ["Acoustic Guitar (Fingered)", "Acoustic Guitar (Picked)", "Warm Pad",
            "Vibraphone", "Trumpet", "Low Brass Quartet", "High Brass Quartet",
            "Piano", "Electric Piano", "Organ", "Bassoon"]:
        _check(factory_names.has(expected), "factory library includes %s" % expected)
    var expected_models := {
        "Harp Pluck": 9, "Acoustic Guitar (Fingered)": 1, "Acoustic Guitar (Picked)": 1,
        "Piano": 2, "Flute": 3, "Trumpet": 4, "Low Brass Quartet": 4,
        "High Brass Quartet": 4, "Bassoon": 5,
        "Vibraphone": 6, "Electric Piano": 7, "Organ": 8,
    }
    for preset in app.factory_sound_presets:
        var preset_name := str(preset["name"])
        if expected_models.has(preset_name):
            _check(int((preset["patch"] as Dictionary).get("instrument_model", 0)) == expected_models[preset_name],
                "%s uses its dedicated native spectral model" % preset_name)
    var picked := (app.factory_sound_presets[factory_names.find("Acoustic Guitar (Picked)")]["patch"] as Dictionary)
    _check(float(picked["eq_low"]) >= 2.0 and float(picked["eq_high"]) <= -2.0 and
        float(picked["synth_level"]) <= 0.8,
        "picked guitar is warmer, fuller, and leaves transient headroom")
    var flute := (app.factory_sound_presets[factory_names.find("Flute")]["patch"] as Dictionary)
    _check(float(flute["noise_mix"]) >= 0.20 and float(flute["synth_level"]) <= 0.8,
        "flute carries audible breath while retaining clean headroom")
    var warm_pad := (app.factory_sound_presets[factory_names.find("Warm Pad")]["patch"] as Dictionary)
    _check(int(warm_pad["waveform"]) == 2 and float(warm_pad["cutoff"]) <= 1800.0 and
        float(warm_pad["eq_low"]) > 0.0 and float(warm_pad["eq_high"]) < 0.0,
        "warm pad favors an airy dark triangle texture over an organ-like buzz")
    var vibraphone := (app.factory_sound_presets[factory_names.find("Vibraphone")]["patch"] as Dictionary)
    _check(float(vibraphone["eq_mid"]) > 1.0 and float(vibraphone["eq_high"]) < 0.0,
        "vibraphone emphasizes its wooden mallet body without excess metallic top end")
    for brass_name in ["Trumpet", "Low Brass Quartet", "High Brass Quartet"]:
        var brass := (app.factory_sound_presets[factory_names.find(brass_name)]["patch"] as Dictionary)
        _check(float(brass["harmonic_mix"]) >= 0.75 and float(brass["attack"]) <= 0.02 and
            float(brass["reverb_mix"]) <= 0.03 and float(brass["eq_mid"]) >= 2.0,
            "%s is dry, punchy, and lip-reed forward" % brass_name)
    var bassoon := (app.factory_sound_presets[factory_names.find("Bassoon")]["patch"] as Dictionary)
    _check(float(bassoon["attack"]) <= 0.02 and float(bassoon["noise_mix"]) <= 0.03 and
        float(bassoon["stereo_width"]) <= 0.7 and float(bassoon["eq_mid"]) >= 2.0,
        "bassoon is dry, focused, clean, woody, and nasal")

    app.single_chord = true
    app._refresh_single_chord_button()
    var active_style := app.single_chord_button.get_theme_stylebox("pressed") as StyleBoxFlat
    _check(app.single_chord_button.button_pressed, "Single Chord remains in the pressed toggle state while ON")
    _check(active_style.bg_color == Color("#FF8A65"), "Single Chord retains its active color after release")

    app.octave = 4
    app._change_octave(1)
    _check(app.octave == 5 and app.octave_label.text == "5", "octave plus increments the displayed register")
    _check(fake.events.has("octave5"), "octave changes reach the synth engine")
    app._change_octave(-1)
    _check(app.octave == 4 and app.octave_label.text == "4", "octave minus decrements the displayed register")

    app.settings_play_page = VBoxContainer.new()
    app.settings_ui_page = VBoxContainer.new()
    app.settings_audio_page = VBoxContainer.new()
    app.settings_play_button = app._make_pill("PLAY")
    app.settings_ui_button = app._make_pill("UI")
    app.settings_audio_button = app._make_pill("AUDIO")
    app.audio_buffer_slider = HSlider.new()
    app.audio_buffer_slider.min_value = 0.0
    app.audio_buffer_slider.max_value = 3.0
    app.audio_buffer_slider.step = 1.0
    app.audio_buffer_value_label = Label.new()
    app.audio_buffer_detail_label = Label.new()
    for control in [app.settings_play_page, app.settings_ui_page, app.settings_audio_page,
            app.settings_play_button, app.settings_ui_button, app.settings_audio_button,
            app.audio_buffer_slider, app.audio_buffer_value_label, app.audio_buffer_detail_label]:
        app.add_child(control)
    app._show_settings_page("audio")
    _check(app.settings_audio_page.visible and not app.settings_play_page.visible and
        not app.settings_ui_page.visible, "Audio is available as a third Settings page")
    fake.events.clear()
    app._on_audio_buffer_changed(2.0)
    _check(app.audio_buffer_bursts == 4 and fake.events.has("buffer4"),
        "the Audio buffer slider applies its native burst count immediately")
    _check(app.audio_buffer_value_label.text == "STABLE" and
        app.audio_buffer_detail_label.text == "EST. BUFFER LATENCY · 16.0 MS",
        "the Audio page describes the buffer without exposing native burst terminology")
    app.play_button = app._make_pill("")
    app.add_child(app.play_button)
    app._build_factory_patterns()
    app.pattern_grid = PatternGridScript.new()
    app.add_child(app.pattern_grid)
    app.play_effect_index = 0
    app._cycle_play_effect()
    _check(app.play_button.text == "STRUM" and app.performance.strum_mode,
        "CHORD control cycles into Strum mode")
    app._cycle_play_effect()
    _check(app.play_button.text == "ARP" and not app.performance.strum_mode,
        "the shared performance control cycles from Strum into Arp")
    fake.events.clear()
    app.arp_octaves = 2
    app.arp_direction_index = 0
    app._start_arp_degree(1)
    _check(fake.events.has("strum1:0") and fake.string_counts.back() == 6 and fake.polyphonic_events.back(),
        "Arp starts on the held chord and expands its tones across the selected octaves")
    app.arp_cut_button = app._make_pill("")
    app.arp_cut_button.toggle_mode = true
    app.add_child(app.arp_cut_button)
    app._toggle_arp_cut_notes()
    app._trigger_arp_step()
    _check(app.arp_cut_notes and app.arp_cut_button.text == "ON" and not fake.polyphonic_events.back(),
        "Arp Cut Between Notes prevents the previous step from ringing into the next")
    app.arp_style_button = app._make_pill("")
    app.add_child(app.arp_style_button)
    app._cycle_arp_style()
    app._trigger_arp_step()
    _check(app.arp_style == "waterfall" and app.arp_style_button.text == "WATERFALL" and
        fake.waterfall_events.back() and fake.polyphonic_events.back(),
        "Waterfall is selected in Arp Settings and overlaps each cascading note")
    app._release_arp_degree(1)
    app._cycle_play_effect()
    _check(app.play_button.text == "PATTERN" and not app.performance.strum_mode,
        "the action button cycles from Arp into Pattern mode")
    var saved_pattern_steps: Array = []
    saved_pattern_steps.resize(128)
    saved_pattern_steps.fill(false)
    saved_pattern_steps[0] = true
    var deletable_patterns: Array[Dictionary] = [{"name": "Delete Me", "bars": 4,
        "thirty_second": false, "steps": saved_pattern_steps}]
    app.user_patterns = deletable_patterns
    app.pattern_factory_dropdown = OptionButton.new()
    app.add_child(app.pattern_factory_dropdown)
    app._refresh_pattern_dropdown("user", 0)
    var selected_pattern_metadata: Variant = app.pattern_factory_dropdown.get_item_metadata(
        app.pattern_factory_dropdown.selected)
    _check(selected_pattern_metadata is Dictionary and
        str(selected_pattern_metadata.get("kind", "")) == "user",
        "the combined pattern dropdown can select its User Patterns section")
    app.pattern_rename_button = app._make_pill("RENAME")
    app.add_child(app.pattern_rename_button)
    app.pattern_delete_button = app._make_pill("DELETE")
    app.add_child(app.pattern_delete_button)
    app.pattern_rename_field = LineEdit.new()
    app.add_child(app.pattern_rename_field)
    app.pattern_rename_overlay = Panel.new()
    app.add_child(app.pattern_rename_overlay)
    app._select_user_pattern(0)
    _check(not app.pattern_rename_button.disabled and not app.pattern_delete_button.disabled,
        "Rename and Delete become available when a user pattern is selected")
    app.pattern_rename_field.text = "Renamed Groove"
    app._confirm_pattern_rename()
    _check(str(app.user_patterns[0]["name"]) == "Renamed Groove" and
        app.current_pattern_name == "RENAMED GROOVE",
        "Rename updates the selected user pattern and editor title")
    app._on_pattern_delete_pressed()
    _check(app.pattern_delete_armed and app.pattern_delete_button.text == "CONFIRM" and
        app.user_patterns.size() == 1,
        "the first Delete tap arms confirmation without removing the pattern")
    _check(app._delete_selected_user_pattern(false) and app.user_patterns.is_empty() and
        app.pattern_delete_button.disabled,
        "confirmed deletion removes only the selected user pattern and protects factory patterns")
    app._new_pattern()
    app.pattern_steps[0] = true
    app.pattern_test_button = app._make_pill("TEST")
    app.pattern_test_button.toggle_mode = true
    app.add_child(app.pattern_test_button)
    fake.events.clear()
    app._toggle_pattern_test()
    _check(app.pattern_test_active and app.pattern_test_button.text == "STOP" and
        app.pattern_grid.playhead == 0 and fake.events.has("on1"),
        "Pattern Test auditions the last chord and starts its tracking highlight")
    app._stop_pattern_test()
    _check(not app.pattern_test_active and app.pattern_test_button.text == "TEST" and
        app.pattern_grid.playhead == -1,
        "Pattern Test stops cleanly and clears its tracking highlight")
    fake.events.clear()
    app._start_pattern_degree(1)
    _check(fake.events.has("on1") and app.pattern_bars == 4,
        "Pattern mode triggers the selected chord and remains fixed at four bars")
    app._toggle_pattern_resolution()
    _check(app.pattern_32nd_enabled and app.pattern_grid.thirty_second_enabled,
        "the optional 1/32 toggle reveals the two-row high-resolution editor")
    app.pattern_grid.size = Vector2(800, 190)
    var blank_steps: Array = []
    blank_steps.resize(128)
    blank_steps.fill(false)
    app.pattern_grid.set_steps(blank_steps)
    var touch := InputEventScreenTouch.new()
    touch.position = Vector2(4, 50)
    touch.pressed = true
    app.pattern_grid._gui_input(touch)
    var synthesized_mouse := InputEventMouseButton.new()
    synthesized_mouse.position = touch.position
    synthesized_mouse.button_index = MOUSE_BUTTON_LEFT
    synthesized_mouse.pressed = true
    app.pattern_grid._gui_input(synthesized_mouse)
    _check(bool(app.pattern_grid.steps[0]),
        "one Android tap enables a rhythm tick without a synthesized click toggling it off")
    blank_steps.fill(false)
    app.pattern_grid.set_steps(blank_steps)
    var gap_touch := InputEventScreenTouch.new()
    gap_touch.position = Vector2(11.1, 50.0)
    gap_touch.pressed = true
    app.pattern_grid._gui_input(gap_touch)
    _check(app.pattern_grid.steps.count(true) == 1,
        "touches in the narrow visual gap snap to the nearest rhythm tick")
    app._release_pattern_degree(1)
    app._cycle_play_effect()
    _check(app.play_button.text == "CHORD" and not app.performance.strum_mode,
        "performance-effect cycle returns to normal chord playing")
    var effect_before_tap: int = app.play_effect_index
    app._on_play_button_pressed()
    _check(app.play_effect_index != effect_before_tap,
        "the action button remains a direct tap-to-cycle control")
    app.chord_note_value_label = Label.new()
    app.add_child(app.chord_note_value_label)
    fake.events.clear()
    app._on_chord_note_count_changed(10.0)
    _check(app.chord_note_count == 10 and app.chord_note_value_label.text == "10 NOTES · MINIMUM",
        "Chord Settings slider changes the minimum number of chord voices")
    _check(fake.events.has("chord_notes10"),
        "Chord Settings note count reaches the native synth adapter")
    app.chord_offset_button = app._make_pill("")
    app.chord_offset_button.toggle_mode = true
    app.chord_offset_slider = HSlider.new()
    app.chord_offset_value_label = Label.new()
    for control in [app.chord_offset_button, app.chord_offset_slider, app.chord_offset_value_label]:
        app.add_child(control)
    app.play_effect_index = app.PLAY_EFFECTS.find("CHORD")
    app.chord_offset_ms = 23.0
    app._toggle_chord_offset()
    _check(app.chord_offset_enabled and fake.chord_humanize_ms == 23.0 and
        app.chord_offset_button.button_pressed and app.chord_offset_value_label.text == "23 MS MAX",
        "Chord Offset enables the selected sample-accurate humanize window")
    app.play_effect_index = app.PLAY_EFFECTS.find("STRUM")
    app._refresh_play_button()
    _check(fake.chord_humanize_ms == 0.0,
        "Chord Offset is confined to Chord mode and never alters Strum, Arp, or Pattern timing")
    app.strum_note_value_label = Label.new()
    app.add_child(app.strum_note_value_label)
    app._on_strum_note_count_changed(12.0)
    _check(app.strum_note_count == 12 and app.strum_note_value_label.text == "12 STRINGS",
        "Strum Settings slider changes the number of virtual strings per key")
    app.strum_tone_value_label = Label.new()
    app.add_child(app.strum_tone_value_label)
    app._on_strum_tone_offset_changed(50.0)
    _check(is_equal_approx(app.strum_tone_offset, 0.5) and
        app.strum_tone_value_label.text == "50% · ROOT CENTERED",
        "tone-offset midpoint centers the root among the virtual strings")
    app.strum_poly_button = app._make_pill("")
    app.strum_poly_button.toggle_mode = true
    app.add_child(app.strum_poly_button)
    app.strum_polyphonic = false
    app._toggle_strum_polyphony()
    _check(app.strum_polyphonic and app.strum_poly_button.text == "POLY" and
        app.strum_poly_button.button_pressed,
        "Strum Settings toggles from one-string Mono to ringing Poly")
    app._toggle_strum_polyphony()
    _check(not app.strum_polyphonic and app.strum_poly_button.text == "MONO" and
        not app.strum_poly_button.button_pressed,
        "Strum Settings toggles back to Mono")
    app.max_voices_value_label = Label.new()
    app.add_child(app.max_voices_value_label)
    app._on_max_voice_count_changed(64.0)
    _check(app.max_voice_count == 64 and app.max_voices_value_label.text == "64 VOICES" and
        fake.events.has("voices64"),
        "Max Voices reaches the native engine and supports 64 concurrent voices")
    var haptic_events: Array[float] = []
    app.haptic_requested.connect(func(_duration: int, amplitude: float) -> void: haptic_events.append(amplitude))
    app.haptic_intensity = 0.5
    app._trigger_haptic(18)
    _check(haptic_events.size() == 1 and is_equal_approx(haptic_events[0], 0.5),
        "tactile intensity scales requested vibration amplitude")
    app.haptic_intensity = 0.0
    app._trigger_haptic(18)
    _check(haptic_events.size() == 1,
        "zero tactile intensity disables vibration requests")
    app.free()

func _test_keyboard_layout_round_trip() -> void:
    var app = MainScript.new()
    app.size = Vector2(1280, 720)
    app.info_panel = Panel.new()
    app.color_selector = ChordColorSelectorScript.new()
    app.top_controls = HBoxContainer.new()
    app.key_overlay = Panel.new()
    app.key_label = Label.new()
    app.add_child(app.info_panel)
    app.add_child(app.color_selector)
    app.add_child(app.top_controls)
    app.add_child(app.key_overlay)
    app.add_child(app.key_label)

    app.keyboard_layout = "radial"
    app._create_performance_surface()
    app.settings_screen = Panel.new()
    app.add_child(app.settings_screen)
    var original_surface_index: int = app.performance.get_index()

    app.keyboard_layout = "standard"
    app._replace_performance_surface()
    var compact_standard_size: Vector2 = app.performance.size
    var compact_standard_position: Vector2 = app.performance.position
    _check(app.performance.get_index() == original_surface_index,
        "switching to Standard keeps the replacement surface behind Settings input")

    app.keyboard_layout = "radial"
    app._replace_performance_surface()
    var radial_size: Vector2 = app.performance.size
    var radial_bottom_right: Vector2 = app.performance.position + app.performance.size
    _check(app.performance.get_script() == RadialPerformanceSurfaceScript,
        "keyboard layout can switch from Standard back to Radial")
    _check(app.performance.size.x > compact_standard_size.x and
        app.performance.position.x < compact_standard_position.x,
        "only Standard is scaled to 85 percent and anchored in the right-thumb zone")
    _check(app.performance.get_index() < app.settings_screen.get_index(),
        "Radial remains behind the Settings overlay after a round trip")
    app.keyboard_layout = "lover"
    app._replace_performance_surface()
    _check(app.performance.get_script() == LoverPerformanceSurfaceScript,
        "keyboard layout can switch from Radial to Lover")
    _check(app.performance.get_index() < app.settings_screen.get_index(),
        "Lover remains behind the Settings overlay")
    _check(app.performance.size.is_equal_approx(radial_size * 1.10) and
        (app.performance.position + app.performance.size).is_equal_approx(radial_bottom_right),
        "Lover scales up ten percent around its off-screen playing-corner pivot")
    app.keyboard_layout = "halo"
    app._replace_performance_surface()
    _check(app.performance.get_script() == HaloPerformanceSurfaceScript,
        "keyboard layout can switch from Lover to Halo")
    _check(app.performance.get_index() < app.settings_screen.get_index(),
        "Halo remains behind the Settings overlay")
    app.left_handed = true
    app.performance.set_left_handed(true)
    app._layout()
    _check(app.info_panel.position.x > app.performance.position.x,
        "left-handed mode moves information and Color opposite the keyboard")
    _check(app.top_controls.position.x < app.info_panel.position.x,
        "left-handed mode moves performance buttons with the keyboard")
    app.free()

func _test_fx_tempo_sync() -> void:
    var app = MainScript.new()
    app.bpm = 120
    app.current_sound_patch = {
        "compressor_release": 0.2,
        "compressor_sync": true,
        "phaser_rate": 0.5,
        "phaser_sync": true,
        "flanger_rate": 0.5,
        "flanger_sync": true,
    }
    _check(is_equal_approx(app._synced_rate("phaser_rate", "phaser_sync"), 2.0) and
        is_equal_approx(app._synced_rate("flanger_rate", "flanger_sync"), 2.0),
        "quarter-note Phaser and Flanger rates follow 120 BPM")
    _check(is_equal_approx(app._synced_compressor_release(), 0.5),
        "quarter-note compressor release follows 120 BPM")
    app.bpm = 60
    _check(is_equal_approx(app._synced_rate("phaser_rate", "phaser_sync"), 1.0) and
        is_equal_approx(app._synced_compressor_release(), 1.0),
        "synced FX timing updates when the project tempo changes")
    app.free()

func _check(condition: bool, message: String) -> void:
    checks_run += 1
    if condition:
        return
    failures += 1
    push_error("GESTURE TEST FAILED: " + message)
