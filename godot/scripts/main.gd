extends Control

signal haptic_requested(duration_ms: int, amplitude: float)

const PerformanceSurfaceScript := preload("res://scripts/performance_surface.gd")
const RadialPerformanceSurfaceScript := preload("res://scripts/radial_performance_surface.gd")
const LoverPerformanceSurfaceScript := preload("res://scripts/lover_performance_surface.gd")
const HaloPerformanceSurfaceScript := preload("res://scripts/halo_performance_surface.gd")
const ChordColorSelectorScript := preload("res://scripts/chord_color_selector.gd")
const GainKnobScript := preload("res://scripts/gain_knob.gd")
const BpmControlScript := preload("res://scripts/bpm_control.gd")
const SoundDesignerScript := preload("res://scripts/sound_designer.gd")
const PatternGridScript := preload("res://scripts/pattern_grid.gd")

const BACKGROUND := Color("#121418")
const PANEL := Color("#1B1E23")
const INK := Color("#F2F0EA")
const MUTED := Color("#8E9198")
const ACCENT := Color("#FF8A65")
const KEY_NAMES := ["C", "C#", "D", "D#", "E", "F", "F#", "G", "G#", "A", "A#", "B"]
const MAJOR_SCALE := [0, 2, 4, 5, 7, 9, 11]
const MINOR_SCALE := [0, 2, 3, 5, 7, 8, 10]
const MAJOR_SUFFIXES := ["", "m", "m", "", "", "m", "dim"]
const MINOR_SUFFIXES := ["m", "dim", "", "m", "m", "", ""]
const SETTINGS_PATH := "user://settings.cfg"
const SOUND_PRESETS_PATH := "user://sound_presets.cfg"
const SAMPLES_DIRECTORY := "user://samples"
const SAMPLE_LIBRARY_PATH := "user://sample_library.cfg"
const FACTORY_SOUND_VERSION := 6
const MIN_OCTAVE := 1
const MAX_OCTAVE := 7
const PLAY_EFFECTS := ["CHORD", "STRUM", "ARP", "PATTERN"]
const PATTERNS_PATH := "user://patterns.cfg"
const MIN_CHORD_NOTES := 3
const MAX_CHORD_NOTES := 12
const MAX_CHORD_OFFSET_MS := 50.0
const MIN_STRUM_NOTES := 4
const MAX_STRUM_NOTES := 12
const MIN_MAX_VOICES := 8
const MAX_MAX_VOICES := 64
const AUDIO_BUFFER_BURSTS := [2, 3, 4, 6]
const MIN_BPM := 40
const MAX_BPM := 300
const MAX_RECORDING_MSEC := 10 * 60 * 1000
const RECORDING_SCHEMA_VERSION := 3
const RECORDINGS_DIRECTORY := "user://recordings"
const HAPTIC_KEY_DURATION_MS := 18
const HAPTIC_STRUM_DURATION_MS := 9
const HAPTIC_COLOR_DURATION_MS := 14

var synth
var player: AudioStreamPlayer
var performance: PerformanceSurface
var color_selector: ChordColorSelector
var color_mode_row: HBoxContainer
var extended_color_button: Button
var chromatic_color_button: Button
var info_panel: Panel
var chord_label: Label
var detail_label: Label
var key_label: Label
var audio_status: Label
var top_controls: HBoxContainer
var key_button: Button
var top_spacer: Control
var bpm_row: HBoxContainer
var key_overlay_backdrop: ColorRect
var key_overlay: Panel
var key_family_button: Button
var clear_inversions_button: Button
var inversion_button: Button
var inversion_confirm_button: Button
var inversion_cancel_button: Button
var inversion_actions_container: HBoxContainer
var sound_button: Button
var sound_settings_button: Button
var fx_button: Button
var play_button: Button
var action_settings_button: Button
var record_button: Button
var bpm_control: Control
var export_dialog: FileDialog
var export_prompt: Panel
var recordings_screen: Panel
var recordings_scroll: ScrollContainer
var recordings_list: VBoxContainer
var recordings_empty_label: Label
var recording_export_overlay: Panel
var recording_rename_overlay: Panel
var recording_rename_field: LineEdit
var recording_delete_overlay: Panel
var recording_wav_player: AudioStreamPlayer
var record_hold_timer: Timer
var gain_knob: GainKnob
var settings_button: Button
var settings_screen: Panel
var settings_play_page: VBoxContainer
var settings_ui_page: VBoxContainer
var settings_audio_page: VBoxContainer
var settings_play_button: Button
var settings_ui_button: Button
var settings_audio_button: Button
var standard_layout_button: Button
var radial_layout_button: Button
var lover_layout_button: Button
var halo_layout_button: Button
var handedness_button: Button
var sound_designer: SoundDesigner
var sound_hold_timer: Timer
var play_hold_timer: Timer
var voice_leading_button: Button
var single_chord_button: Button
var color_behavior_button: Button
var octave_label: Label
var haptic_slider: HSlider
var haptic_value_label: Label
var max_voices_slider: HSlider
var max_voices_value_label: Label
var audio_buffer_slider: HSlider
var audio_buffer_value_label: Label
var audio_buffer_detail_label: Label
var chord_settings_screen: Panel
var chord_note_slider: HSlider
var chord_note_value_label: Label
var chord_offset_button: Button
var chord_offset_slider: HSlider
var chord_offset_value_label: Label
var strum_settings_screen: Panel
var strum_note_slider: HSlider
var strum_note_value_label: Label
var strum_tone_slider: HSlider
var strum_tone_value_label: Label
var strum_poly_button: Button
var arp_settings_screen: Panel
var arp_rate_button: Button
var arp_direction_button: Button
var arp_octave_slider: HSlider
var arp_octave_value_label: Label
var arp_swing_slider: HSlider
var arp_swing_value_label: Label
var arp_cut_button: Button
var arp_style_button: Button
var pattern_screen: Panel
var pattern_grid: Control
var pattern_name_label: Label
var pattern_bars_label: Label
var pattern_factory_dropdown: OptionButton
var pattern_resolution_button: Button
var pattern_test_button: Button
var pattern_rename_button: Button
var pattern_delete_button: Button
var pattern_rename_overlay: Panel
var pattern_rename_field: LineEdit

var tonic := 0
var minor := false
var current_color := 0
var factory_sound_presets: Array[Dictionary] = []
var user_sound_presets: Array[Dictionary] = []
var current_sound_name := "Sine"
var current_sound_patch: Dictionary = {}
var sound_cycle_index := 0
var sound_hold_opened := false
var play_hold_opened := false
var last_degree := 1
var recording_started_msec := 0
var last_recording_path := ""
var recording_filename := ""
var recordings: Array[Dictionary] = []
var recording_events: Array[Dictionary] = []
var recording_chords: Array[String] = []
var active_recording_id := ""
var active_recording_initial_state: Dictionary = {}
var record_hold_opened := false
var selected_recording_id := ""
var selected_export_format := "wav"
var playback_recording_id := ""
var playback_events: Array[Dictionary] = []
var playback_event_index := 0
var playback_started_msec := 0
var playback_duration_msec := 0
var playback_restore_state: Dictionary = {}
var playback_uses_wav := false
var playback_visualizing := false
var playback_visual_inversions: Dictionary = {}
var playback_paused_native_audio := false
var gain_db := -12.0
var bpm := 120
var metronome_enabled := false
var voice_leading := false
var single_chord := false
var color_wet_mode := false
var color_bank := 0
var single_chord_degree := 0
var chord_press_order: Array[int] = []
var octave := 4
var keyboard_layout := "standard"
var left_handed := false
var play_effect_index := 0
var chord_note_count := 3
var chord_offset_enabled := false
var chord_offset_ms := 18.0
var strum_last_notes: Dictionary = {}
var strum_active_strings: Dictionary = {}
var strum_event_queue: Array[Dictionary] = []
var strum_note_count := 6
var strum_tone_offset := 0.5
var strum_polyphonic := false
var arp_rate_index := 2
var arp_direction_index := 0
var arp_octaves := 1
var arp_swing := 0.0
var arp_cut_notes := false
var arp_style := "classic"
var arp_held_degrees: Array[int] = []
var arp_active_degree := 0
var arp_step := 0
var arp_next_step_msec := 0.0
var factory_patterns: Array[Dictionary] = []
var user_patterns: Array[Dictionary] = []
var current_pattern_name := "FOUR ON THE FLOOR"
var pattern_bars := 4
var pattern_32nd_enabled := false
var pattern_steps: Array = []
var pattern_active_degree := 0
var pattern_step := 0
var pattern_next_step_msec := 0.0
var pattern_note_off_msec := 0.0
var pattern_test_active := false
var pattern_test_degree := 1
var pattern_test_step := 0
var pattern_test_next_step_msec := 0.0
var pattern_test_note_off_msec := 0.0
var selected_user_pattern_index := -1
var pattern_delete_armed := false
var pattern_delete_generation := 0
var max_voice_count := 32
var audio_buffer_bursts := 3
var active_audio_sample_rate := 0
var active_audio_buffer_frames := 0
var haptic_intensity := 0.65
var degree_inversions: Dictionary = {}
var draft_inversions: Dictionary = {}
var inversion_editing := false
var inversion_surface_restore_index := -1
var inversion_surface_restore_z_index := 0
var key_swipe_tracking := false
var key_swipe_consumed := false
var key_swipe_accumulator := 0.0
var loaded_sample_paths := ["", ""]
var sample_library_entries: Array[Dictionary] = []

func _ready() -> void:
    _build_factory_patterns()
    _load_user_patterns()
    _build_factory_sound_presets()
    _load_user_sound_presets()
    _load_sample_library()
    _load_settings()
    _load_recordings()
    _normalize_degree_inversions()
    _build_interface()
    _start_audio()
    _refresh_harmony_labels()
    resized.connect(_layout)
    _layout()
    set_process(true)
    if "--capture" in OS.get_cmdline_user_args():
        _capture_preview.call_deferred()

func _exit_tree() -> void:
    if synth != null:
        if synth.is_recording():
            _finish_recording(false)
        synth.all_notes_off()
        synth.stop_native_audio()
    _save_settings()

func _process(_delta: float) -> void:
    if _is_arp_mode() and arp_active_degree > 0:
        _process_arpeggiator()
    if _is_pattern_mode() and pattern_active_degree > 0:
        _process_pattern()
    if pattern_test_active:
        _process_pattern_test()
    if not strum_event_queue.is_empty():
        _drain_strum_event()
    if synth != null and record_button != null and synth.is_recording():
        var elapsed_seconds := maxi(0, int((Time.get_ticks_msec() - recording_started_msec) / 1000))
        record_button.text = "STOP  %02d:%02d" % [elapsed_seconds / 60, elapsed_seconds % 60]
        if Time.get_ticks_msec() - recording_started_msec >= MAX_RECORDING_MSEC:
            _finish_recording(true)
    if not playback_recording_id.is_empty():
        _process_recording_playback()

func _capture_preview() -> void:
    var args := OS.get_cmdline_user_args()
    if "--key-overlay" in args:
        key_overlay.visible = true
    if "--inversion-edit" in args:
        key_overlay.visible = true
        _begin_inversion_edit()
    if "--inversion-badges" in args:
        degree_inversions[1] = 1
        degree_inversions[4] = 2
        degree_inversions[6] = -1
        draft_inversions = degree_inversions.duplicate(true)
        performance.set_inversions(degree_inversions)
    if "--settings-screen" in args:
        settings_screen.visible = true
    if "--pattern-screen" in args:
        play_effect_index = PLAY_EFFECTS.find("PATTERN")
        _refresh_play_button()
        pattern_screen.visible = true
    if "--pattern-test" in args:
        play_effect_index = PLAY_EFFECTS.find("PATTERN")
        _refresh_play_button()
        pattern_screen.visible = true
        _refresh_pattern_editor()
        _toggle_pattern_test()
    if "--pattern-32nd" in args:
        pattern_32nd_enabled = true
        _refresh_pattern_editor()
    if "--ui-settings-screen" in args:
        settings_screen.visible = true
        _show_settings_page("ui")
    if "--radial-layout" in args:
        _set_keyboard_layout("radial")
    if "--lover-layout" in args:
        _set_keyboard_layout("lover")
    if "--halo-layout" in args:
        _set_keyboard_layout("halo")
    if "--left-handed" in args:
        _set_left_handed(true)
    if "--strum-mode" in args:
        play_effect_index = PLAY_EFFECTS.find("STRUM")
        performance.set_strum_mode(true)
        _refresh_play_button()
    if "--strum-settings" in args:
        _open_strum_settings()
    if "--chord-settings" in args:
        _open_chord_settings()
    if "--arp-mode" in args:
        play_effect_index = PLAY_EFFECTS.find("ARP")
        performance.set_strum_mode(false)
        _refresh_play_button()
    if "--arp-settings" in args:
        play_effect_index = PLAY_EFFECTS.find("ARP")
        _refresh_play_button()
        _open_arp_settings()
    if "--sound-designer" in args:
        _open_sound_designer()
    if "--filter-screen" in args:
        _open_fx_designer()
        sound_designer._show_category("FILTER")
    if "--eq-screen" in args:
        _open_fx_designer()
        sound_designer._show_category("EQ")
    if "--filter-envelope-screen" in args:
        _open_sound_designer()
        sound_designer._show_category("F ENV")
    if "--osc-screen" in args:
        _open_sound_designer()
        sound_designer._show_category("OSC")
    if "--lfo-screen" in args:
        _open_sound_designer()
        sound_designer._show_category("LFO")
    if "--reverb-screen" in args:
        _open_sound_designer()
        sound_designer._show_category("REVERB")
    if "--sample-screen" in args:
        _open_sound_designer()
        sound_designer._show_category("SAMPLE")
    if "--fx-rack-screen" in args:
        _open_fx_designer()
        sound_designer._show_category("FX RACK")
    if "--compressor-screen" in args:
        _open_fx_designer()
        sound_designer._show_category("COMPRESSOR")
    if "--phaser-screen" in args:
        _open_fx_designer()
        sound_designer._show_category("PHASER")
    if "--flanger-screen" in args:
        _open_fx_designer()
        sound_designer._show_category("FLANGER")
    if "--fx-audition-screen" in args:
        _open_fx_designer()
        sound_designer._show_category("REVERB")
        var audition_controls: Dictionary = sound_designer.parameter_controls.get("reverb_mix", {})
        var audition_slider := audition_controls.get("slider") as HSlider
        sound_designer._begin_fx_slider_audition(audition_slider)
    if "--craft-screen" in args:
        _open_sound_designer()
        sound_designer._show_category("CRAFT")
    if "--macros-screen" in args:
        _open_sound_designer()
        sound_designer._show_category("MACROS")
    if "--single-chord-on" in args:
        single_chord = true
        _refresh_single_chord_button()
    if "--voice-leading-on" in args:
        voice_leading = true
        _refresh_voice_leading_button()
    if "--extended-colors" in args:
        color_bank = 1
        color_selector.set_color_bank(1)
        _refresh_color_bank_buttons()
    if "--chromatic-colors" in args:
        color_bank = 2
        color_selector.set_color_bank(2)
        _refresh_color_bank_buttons()
    if "--export-prompt" in args:
        export_prompt.visible = true
    if "--recordings-screen" in args:
        _open_recordings_screen()
    if "--recordings-demo" in args:
        recordings = [{
            "id": "preview", "name": "Verse idea", "created_text": "2026-07-16 04:32",
            "duration_ms": 48200, "chords": ["C", "Am7", "F", "G7"], "events": [],
        }]
        _open_recordings_screen()
    for frame_index in 10:
        await get_tree().process_frame
    await RenderingServer.frame_post_draw
    var capture_index := args.find("--capture")
    if capture_index >= 0 and capture_index + 1 < args.size():
        get_viewport().get_texture().get_image().save_png(args[capture_index + 1])
    get_tree().quit()

func _build_interface() -> void:
    var background := ColorRect.new()
    background.color = BACKGROUND
    background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    background.mouse_filter = Control.MOUSE_FILTER_IGNORE
    add_child(background)

    info_panel = Panel.new()
    info_panel.add_theme_stylebox_override("panel", _rounded_box(PANEL, 24.0))
    add_child(info_panel)

    var eyebrow := Label.new()
    eyebrow.text = "PLAYING"
    eyebrow.add_theme_color_override("font_color", MUTED)
    eyebrow.add_theme_font_size_override("font_size", 13)
    eyebrow.position = Vector2(26, 22)
    info_panel.add_child(eyebrow)

    chord_label = Label.new()
    chord_label.text = "—"
    chord_label.add_theme_color_override("font_color", INK)
    chord_label.add_theme_font_size_override("font_size", 58)
    chord_label.position = Vector2(24, 48)
    info_panel.add_child(chord_label)

    detail_label = Label.new()
    detail_label.text = "Touch a chord"
    detail_label.add_theme_color_override("font_color", MUTED)
    detail_label.add_theme_font_size_override("font_size", 16)
    detail_label.position = Vector2(28, 122)
    info_panel.add_child(detail_label)

    key_label = Label.new()
    key_label.add_theme_color_override("font_color", ACCENT)
    key_label.add_theme_font_size_override("font_size", 15)
    key_label.position = Vector2(28, 158)
    info_panel.add_child(key_label)

    audio_status = Label.new()
    audio_status.add_theme_color_override("font_color", MUTED)
    audio_status.add_theme_font_size_override("font_size", 11)
    audio_status.position = Vector2(28, 188)
    info_panel.add_child(audio_status)

    color_selector = ChordColorSelectorScript.new()
    color_selector.color_selected.connect(_on_color_selected)
    color_selector.set_wet_mode(color_wet_mode)
    color_selector.set_color_bank(color_bank)
    add_child(color_selector)

    color_mode_row = HBoxContainer.new()
    color_mode_row.add_theme_constant_override("separation", 10)
    add_child(color_mode_row)
    extended_color_button = _make_pill("EXTENDED")
    extended_color_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    extended_color_button.pressed.connect(_toggle_color_bank.bind(1))
    color_mode_row.add_child(extended_color_button)
    chromatic_color_button = _make_pill("JAZZY")
    chromatic_color_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    chromatic_color_button.pressed.connect(_toggle_color_bank.bind(2))
    color_mode_row.add_child(chromatic_color_button)
    _refresh_color_bank_buttons()

    _create_performance_surface()

    top_controls = HBoxContainer.new()
    top_controls.add_theme_constant_override("separation", 12)
    top_controls.sort_children.connect(_layout_top_subcontrols)
    add_child(top_controls)

    key_button = _make_pill("KEY")
    key_button.button_down.connect(_on_key_button_down)
    key_button.button_up.connect(_on_key_button_up)
    key_button.gui_input.connect(_on_key_button_gui_input)
    key_button.pressed.connect(_on_key_button_pressed)
    top_controls.add_child(key_button)

    record_button = _make_pill("REC")
    record_button.custom_minimum_size.x = 132.0
    record_button.button_down.connect(_on_record_button_down)
    record_button.button_up.connect(_on_record_button_up)
    record_button.pressed.connect(_on_record_button_pressed)
    top_controls.add_child(record_button)

    bpm_row = HBoxContainer.new()
    add_child(bpm_row)
    var bpm_left_spacer := Control.new()
    bpm_left_spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    bpm_row.add_child(bpm_left_spacer)

    bpm_control = BpmControlScript.new()
    bpm_control.custom_minimum_size.x = 132.0
    bpm_control.set_bpm(bpm)
    bpm_control.set_metronome_enabled(metronome_enabled)
    bpm_control.bpm_changed.connect(_on_bpm_changed)
    bpm_control.metronome_toggle_requested.connect(_toggle_metronome)
    bpm_control.gesture_finished.connect(_save_settings)
    bpm_row.add_child(bpm_control)
    var bpm_right_spacer := Control.new()
    bpm_right_spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    bpm_row.add_child(bpm_right_spacer)

    sound_button = _make_pill("SOUND · %s" % current_sound_name.to_upper())
    sound_button.custom_minimum_size.x = 148.0
    sound_button.pressed.connect(_on_sound_button_pressed)
    top_controls.add_child(sound_button)

    fx_button = _make_pill("FX")
    fx_button.custom_minimum_size.x = 88.0
    fx_button.pressed.connect(_open_fx_designer)
    top_controls.add_child(fx_button)

    play_button = _make_pill("")
    play_button.custom_minimum_size.x = 112.0
    play_button.pressed.connect(_on_play_button_pressed)
    top_controls.add_child(play_button)
    _refresh_play_button()

    sound_settings_button = _make_pill("SETTINGS")
    sound_settings_button.custom_minimum_size = Vector2.ZERO
    sound_settings_button.add_theme_font_size_override("font_size", 11)
    sound_settings_button.pressed.connect(_open_sound_designer)
    add_child(sound_settings_button)

    action_settings_button = _make_pill("SETTINGS")
    action_settings_button.custom_minimum_size = Vector2.ZERO
    action_settings_button.add_theme_font_size_override("font_size", 11)
    action_settings_button.pressed.connect(_open_action_settings)
    add_child(action_settings_button)

    record_hold_timer = Timer.new()
    record_hold_timer.one_shot = true
    record_hold_timer.wait_time = 0.55
    record_hold_timer.timeout.connect(_on_record_hold_timeout)
    add_child(record_hold_timer)

    top_spacer = Control.new()
    top_spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    top_controls.add_child(top_spacer)

    gain_knob = GainKnobScript.new()
    gain_knob.set_gain_db(gain_db)
    gain_knob.gain_changed.connect(_on_gain_changed)
    top_controls.add_child(gain_knob)

    settings_button = _make_pill("SETTINGS")
    settings_button.custom_minimum_size.x = 112.0
    settings_button.pressed.connect(_open_settings)
    top_controls.add_child(settings_button)

    _build_key_overlay()
    _build_settings_screen()
    _build_export_dialog()
    _build_recordings_screen()
    _build_sound_designer()
    _build_chord_settings()
    _build_strum_settings()
    _build_arp_settings()
    _build_pattern_screen()
    _apply_handedness_control_order()

func _build_sound_designer() -> void:
    sound_designer = SoundDesignerScript.new()
    sound_designer.visible = false
    sound_designer.z_index = 50
    sound_designer.closed.connect(_on_sound_designer_closed)
    sound_designer.patch_changed.connect(_on_sound_patch_changed)
    sound_designer.preset_selected.connect(_on_sound_preset_selected)
    sound_designer.save_requested.connect(_on_sound_preset_save_requested)
    sound_designer.sample_import_requested.connect(_on_sample_import_requested)
    sound_designer.sample_clear_requested.connect(_on_sample_clear_requested)
    sound_designer.sample_detect_root_requested.connect(_on_sample_detect_root_requested)
    sound_designer.sample_library_flag_changed.connect(_on_sample_library_flag_changed)
    add_child(sound_designer)
    sound_designer.configure(_sound_library(), current_sound_name, current_sound_patch, sample_library_entries)

func _build_chord_settings() -> void:
    chord_settings_screen = Panel.new()
    chord_settings_screen.visible = false
    chord_settings_screen.z_index = 55
    chord_settings_screen.mouse_filter = Control.MOUSE_FILTER_STOP
    chord_settings_screen.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    chord_settings_screen.add_theme_stylebox_override("panel", _rounded_box(BACKGROUND, 0.0))
    add_child(chord_settings_screen)

    var page_margin := MarginContainer.new()
    page_margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    page_margin.add_theme_constant_override("margin_left", 48)
    page_margin.add_theme_constant_override("margin_top", 36)
    page_margin.add_theme_constant_override("margin_right", 48)
    page_margin.add_theme_constant_override("margin_bottom", 36)
    chord_settings_screen.add_child(page_margin)

    var page := VBoxContainer.new()
    page.add_theme_constant_override("separation", 20)
    page_margin.add_child(page)

    var header := HBoxContainer.new()
    header.custom_minimum_size.y = 58.0
    page.add_child(header)
    var title := Label.new()
    title.text = "CHORD SETTINGS"
    title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    title.add_theme_color_override("font_color", INK)
    title.add_theme_font_size_override("font_size", 30)
    title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
    header.add_child(title)
    var back := _make_pill("BACK")
    back.custom_minimum_size.x = 104.0
    back.pressed.connect(_close_chord_settings)
    header.add_child(back)

    var card := Panel.new()
    card.custom_minimum_size = Vector2(0, 200)
    card.add_theme_stylebox_override("panel", _rounded_box(PANEL, 22.0))
    page.add_child(card)

    var card_margin := MarginContainer.new()
    card_margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    card_margin.add_theme_constant_override("margin_left", 32)
    card_margin.add_theme_constant_override("margin_top", 30)
    card_margin.add_theme_constant_override("margin_right", 32)
    card_margin.add_theme_constant_override("margin_bottom", 30)
    card.add_child(card_margin)

    var row := HBoxContainer.new()
    row.add_theme_constant_override("separation", 46)
    card_margin.add_child(row)
    var copy := VBoxContainer.new()
    copy.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    copy.add_theme_constant_override("separation", 12)
    row.add_child(copy)
    var setting_title := Label.new()
    setting_title.text = "NOTES PER CHORD"
    setting_title.add_theme_color_override("font_color", INK)
    setting_title.add_theme_font_size_override("font_size", 21)
    copy.add_child(setting_title)
    var description := Label.new()
    description.text = "Choose the minimum fullness of every chord. Higher values continue the chord voicing across octaves. Extended and jazz colors always keep every note required for their sound."
    description.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    description.add_theme_color_override("font_color", MUTED)
    description.add_theme_font_size_override("font_size", 16)
    copy.add_child(description)

    var controls := VBoxContainer.new()
    controls.custom_minimum_size = Vector2(420, 120)
    controls.add_theme_constant_override("separation", 10)
    row.add_child(controls)
    chord_note_value_label = Label.new()
    chord_note_value_label.text = _chord_note_count_label()
    chord_note_value_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
    chord_note_value_label.add_theme_color_override("font_color", INK)
    chord_note_value_label.add_theme_font_size_override("font_size", 19)
    controls.add_child(chord_note_value_label)
    chord_note_slider = HSlider.new()
    chord_note_slider.custom_minimum_size = Vector2(420, 54)
    chord_note_slider.min_value = MIN_CHORD_NOTES
    chord_note_slider.max_value = MAX_CHORD_NOTES
    chord_note_slider.step = 1.0
    chord_note_slider.value = chord_note_count
    chord_note_slider.value_changed.connect(_on_chord_note_count_changed)
    controls.add_child(chord_note_slider)
    var range_labels := HBoxContainer.new()
    controls.add_child(range_labels)
    var minimum_label := Label.new()
    minimum_label.text = "%d · NATURAL" % MIN_CHORD_NOTES
    minimum_label.add_theme_color_override("font_color", MUTED)
    minimum_label.add_theme_font_size_override("font_size", 13)
    range_labels.add_child(minimum_label)
    var range_spacer := Control.new()
    range_spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    range_labels.add_child(range_spacer)
    var maximum_label := Label.new()
    maximum_label.text = str(MAX_CHORD_NOTES)
    maximum_label.add_theme_color_override("font_color", MUTED)
    maximum_label.add_theme_font_size_override("font_size", 13)
    range_labels.add_child(maximum_label)

    var offset_card := Panel.new()
    offset_card.custom_minimum_size = Vector2(0, 200)
    offset_card.add_theme_stylebox_override("panel", _rounded_box(PANEL, 22.0))
    page.add_child(offset_card)

    var offset_margin := MarginContainer.new()
    offset_margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    offset_margin.add_theme_constant_override("margin_left", 32)
    offset_margin.add_theme_constant_override("margin_top", 22)
    offset_margin.add_theme_constant_override("margin_right", 32)
    offset_margin.add_theme_constant_override("margin_bottom", 22)
    offset_card.add_child(offset_margin)

    var offset_row := HBoxContainer.new()
    offset_row.add_theme_constant_override("separation", 46)
    offset_margin.add_child(offset_row)
    var offset_copy := VBoxContainer.new()
    offset_copy.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    offset_copy.add_theme_constant_override("separation", 10)
    offset_row.add_child(offset_copy)
    var offset_title := Label.new()
    offset_title.text = "CHORD OFFSET"
    offset_title.add_theme_color_override("font_color", INK)
    offset_title.add_theme_font_size_override("font_size", 21)
    offset_copy.add_child(offset_title)
    var offset_description := Label.new()
    offset_description.text = "Loosen simultaneous chord attacks with a different, sample-accurate entrance order on every press. One note always responds immediately."
    offset_description.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    offset_description.add_theme_color_override("font_color", MUTED)
    offset_description.add_theme_font_size_override("font_size", 16)
    offset_copy.add_child(offset_description)

    var offset_controls := VBoxContainer.new()
    offset_controls.custom_minimum_size = Vector2(420, 145)
    offset_controls.add_theme_constant_override("separation", 7)
    offset_row.add_child(offset_controls)
    var offset_header := HBoxContainer.new()
    offset_header.add_theme_constant_override("separation", 12)
    offset_controls.add_child(offset_header)
    chord_offset_button = _make_pill("")
    chord_offset_button.toggle_mode = true
    chord_offset_button.custom_minimum_size = Vector2(230, 48)
    chord_offset_button.pressed.connect(_toggle_chord_offset)
    offset_header.add_child(chord_offset_button)
    chord_offset_value_label = Label.new()
    chord_offset_value_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    chord_offset_value_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
    chord_offset_value_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
    chord_offset_value_label.add_theme_color_override("font_color", INK)
    chord_offset_value_label.add_theme_font_size_override("font_size", 19)
    offset_header.add_child(chord_offset_value_label)
    chord_offset_slider = HSlider.new()
    chord_offset_slider.custom_minimum_size = Vector2(420, 46)
    chord_offset_slider.min_value = 0.0
    chord_offset_slider.max_value = MAX_CHORD_OFFSET_MS
    chord_offset_slider.step = 1.0
    chord_offset_slider.value = chord_offset_ms
    chord_offset_slider.value_changed.connect(_on_chord_offset_changed)
    offset_controls.add_child(chord_offset_slider)
    var offset_range := HBoxContainer.new()
    offset_controls.add_child(offset_range)
    var tight_label := Label.new()
    tight_label.text = "0 MS · TIGHT"
    tight_label.add_theme_color_override("font_color", MUTED)
    tight_label.add_theme_font_size_override("font_size", 13)
    offset_range.add_child(tight_label)
    var offset_spacer := Control.new()
    offset_spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    offset_range.add_child(offset_spacer)
    var loose_label := Label.new()
    loose_label.text = "50 MS · LOOSE"
    loose_label.add_theme_color_override("font_color", MUTED)
    loose_label.add_theme_font_size_override("font_size", 13)
    offset_range.add_child(loose_label)
    _refresh_chord_offset_controls()

func _build_strum_settings() -> void:
    strum_settings_screen = Panel.new()
    strum_settings_screen.visible = false
    strum_settings_screen.z_index = 55
    strum_settings_screen.mouse_filter = Control.MOUSE_FILTER_STOP
    strum_settings_screen.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    strum_settings_screen.add_theme_stylebox_override("panel", _rounded_box(BACKGROUND, 0.0))
    add_child(strum_settings_screen)

    var page_margin := MarginContainer.new()
    page_margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    page_margin.add_theme_constant_override("margin_left", 48)
    page_margin.add_theme_constant_override("margin_top", 36)
    page_margin.add_theme_constant_override("margin_right", 48)
    page_margin.add_theme_constant_override("margin_bottom", 36)
    strum_settings_screen.add_child(page_margin)

    var page := VBoxContainer.new()
    page.add_theme_constant_override("separation", 30)
    page_margin.add_child(page)

    var header := HBoxContainer.new()
    header.custom_minimum_size.y = 58.0
    header.add_theme_constant_override("separation", 18)
    page.add_child(header)

    var back_button := _make_pill("BACK")
    back_button.custom_minimum_size.x = 104.0
    back_button.pressed.connect(_close_strum_settings)
    header.add_child(back_button)

    var title := Label.new()
    title.text = "STRUM SETTINGS"
    title.add_theme_color_override("font_color", INK)
    title.add_theme_font_size_override("font_size", 30)
    title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
    header.add_child(title)

    var card := Panel.new()
    card.custom_minimum_size = Vector2(0, 188)
    card.add_theme_stylebox_override("panel", _rounded_box(PANEL, 22.0))
    page.add_child(card)

    var card_margin := MarginContainer.new()
    card_margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    card_margin.add_theme_constant_override("margin_left", 28)
    card_margin.add_theme_constant_override("margin_top", 24)
    card_margin.add_theme_constant_override("margin_right", 28)
    card_margin.add_theme_constant_override("margin_bottom", 24)
    card.add_child(card_margin)

    var row := HBoxContainer.new()
    row.add_theme_constant_override("separation", 38)
    card_margin.add_child(row)

    var copy := VBoxContainer.new()
    copy.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    copy.add_theme_constant_override("separation", 9)
    row.add_child(copy)

    var setting_title := Label.new()
    setting_title.text = "STRINGS PER KEY"
    setting_title.add_theme_color_override("font_color", INK)
    setting_title.add_theme_font_size_override("font_size", 20)
    copy.add_child(setting_title)

    var description := Label.new()
    description.text = "Choose 4–12 individual strings for every chord key. Swipe across them to play the chord one tone at a time."
    description.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    description.add_theme_color_override("font_color", MUTED)
    description.add_theme_font_size_override("font_size", 15)
    copy.add_child(description)

    var controls := VBoxContainer.new()
    controls.custom_minimum_size = Vector2(390, 100)
    controls.add_theme_constant_override("separation", 8)
    row.add_child(controls)

    strum_note_value_label = Label.new()
    strum_note_value_label.text = _strum_note_count_label()
    strum_note_value_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
    strum_note_value_label.add_theme_color_override("font_color", INK)
    strum_note_value_label.add_theme_font_size_override("font_size", 18)
    controls.add_child(strum_note_value_label)

    strum_note_slider = HSlider.new()
    strum_note_slider.custom_minimum_size = Vector2(390, 50)
    strum_note_slider.min_value = MIN_STRUM_NOTES
    strum_note_slider.max_value = MAX_STRUM_NOTES
    strum_note_slider.step = 1.0
    strum_note_slider.value = strum_note_count
    strum_note_slider.value_changed.connect(_on_strum_note_count_changed)
    controls.add_child(strum_note_slider)

    var range_labels := HBoxContainer.new()
    controls.add_child(range_labels)
    var minimum_label := Label.new()
    minimum_label.text = str(MIN_STRUM_NOTES)
    minimum_label.add_theme_color_override("font_color", MUTED)
    minimum_label.add_theme_font_size_override("font_size", 13)
    range_labels.add_child(minimum_label)
    var range_spacer := Control.new()
    range_spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    range_labels.add_child(range_spacer)
    var maximum_label := Label.new()
    maximum_label.text = str(MAX_STRUM_NOTES)
    maximum_label.add_theme_color_override("font_color", MUTED)
    maximum_label.add_theme_font_size_override("font_size", 13)
    range_labels.add_child(maximum_label)

    var tone_card := Panel.new()
    tone_card.custom_minimum_size = Vector2(0, 188)
    tone_card.add_theme_stylebox_override("panel", _rounded_box(PANEL, 22.0))
    page.add_child(tone_card)

    var tone_margin := MarginContainer.new()
    tone_margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    tone_margin.add_theme_constant_override("margin_left", 28)
    tone_margin.add_theme_constant_override("margin_top", 24)
    tone_margin.add_theme_constant_override("margin_right", 28)
    tone_margin.add_theme_constant_override("margin_bottom", 24)
    tone_card.add_child(tone_margin)

    var tone_row := HBoxContainer.new()
    tone_row.add_theme_constant_override("separation", 38)
    tone_margin.add_child(tone_row)

    var tone_copy := VBoxContainer.new()
    tone_copy.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    tone_copy.add_theme_constant_override("separation", 9)
    tone_row.add_child(tone_copy)

    var tone_title := Label.new()
    tone_title.text = "STRUM TONE OFFSET"
    tone_title.add_theme_color_override("font_color", INK)
    tone_title.add_theme_font_size_override("font_size", 20)
    tone_copy.add_child(tone_title)

    var tone_description := Label.new()
    tone_description.text = "Places the chord root within the strings. At 50%, lower strings use chord tones below the root and upper strings use tones above it."
    tone_description.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    tone_description.add_theme_color_override("font_color", MUTED)
    tone_description.add_theme_font_size_override("font_size", 15)
    tone_copy.add_child(tone_description)

    var tone_controls := VBoxContainer.new()
    tone_controls.custom_minimum_size = Vector2(390, 100)
    tone_controls.add_theme_constant_override("separation", 8)
    tone_row.add_child(tone_controls)

    strum_tone_value_label = Label.new()
    strum_tone_value_label.text = _strum_tone_offset_label()
    strum_tone_value_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
    strum_tone_value_label.add_theme_color_override("font_color", INK)
    strum_tone_value_label.add_theme_font_size_override("font_size", 18)
    tone_controls.add_child(strum_tone_value_label)

    strum_tone_slider = HSlider.new()
    strum_tone_slider.custom_minimum_size = Vector2(390, 50)
    strum_tone_slider.min_value = 0.0
    strum_tone_slider.max_value = 100.0
    strum_tone_slider.step = 1.0
    strum_tone_slider.value = strum_tone_offset * 100.0
    strum_tone_slider.value_changed.connect(_on_strum_tone_offset_changed)
    tone_controls.add_child(strum_tone_slider)

    var tone_range := HBoxContainer.new()
    tone_controls.add_child(tone_range)
    var root_low := Label.new()
    root_low.text = "ROOT LOW"
    root_low.add_theme_color_override("font_color", MUTED)
    root_low.add_theme_font_size_override("font_size", 13)
    tone_range.add_child(root_low)
    var tone_spacer := Control.new()
    tone_spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    tone_range.add_child(tone_spacer)
    var root_high := Label.new()
    root_high.text = "ROOT HIGH"
    root_high.add_theme_color_override("font_color", MUTED)
    root_high.add_theme_font_size_override("font_size", 13)
    tone_range.add_child(root_high)

    var mode_card := Panel.new()
    mode_card.custom_minimum_size = Vector2(0, 120)
    mode_card.add_theme_stylebox_override("panel", _rounded_box(PANEL, 22.0))
    page.add_child(mode_card)

    var mode_margin := MarginContainer.new()
    mode_margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    mode_margin.add_theme_constant_override("margin_left", 28)
    mode_margin.add_theme_constant_override("margin_top", 20)
    mode_margin.add_theme_constant_override("margin_right", 28)
    mode_margin.add_theme_constant_override("margin_bottom", 20)
    mode_card.add_child(mode_margin)

    var mode_row := HBoxContainer.new()
    mode_row.add_theme_constant_override("separation", 38)
    mode_margin.add_child(mode_row)

    var mode_copy := VBoxContainer.new()
    mode_copy.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    mode_copy.add_theme_constant_override("separation", 7)
    mode_row.add_child(mode_copy)

    var mode_title := Label.new()
    mode_title.text = "STRING MODE"
    mode_title.add_theme_color_override("font_color", INK)
    mode_title.add_theme_font_size_override("font_size", 20)
    mode_copy.add_child(mode_title)

    var mode_description := Label.new()
    mode_description.text = "Mono plays one string at a time. Poly lets previously strummed strings ring together."
    mode_description.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    mode_description.add_theme_color_override("font_color", MUTED)
    mode_description.add_theme_font_size_override("font_size", 15)
    mode_copy.add_child(mode_description)

    strum_poly_button = _make_pill("")
    strum_poly_button.custom_minimum_size = Vector2(184, 58)
    strum_poly_button.toggle_mode = true
    strum_poly_button.pressed.connect(_toggle_strum_polyphony)
    mode_row.add_child(strum_poly_button)
    _refresh_strum_poly_button()

func _build_arp_settings() -> void:
    arp_settings_screen = Panel.new()
    arp_settings_screen.visible = false
    arp_settings_screen.z_index = 55
    arp_settings_screen.mouse_filter = Control.MOUSE_FILTER_STOP
    arp_settings_screen.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    arp_settings_screen.add_theme_stylebox_override("panel", _rounded_box(BACKGROUND, 0.0))
    add_child(arp_settings_screen)

    var margin_container := MarginContainer.new()
    margin_container.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    margin_container.add_theme_constant_override("margin_left", 48)
    margin_container.add_theme_constant_override("margin_top", 36)
    margin_container.add_theme_constant_override("margin_right", 48)
    margin_container.add_theme_constant_override("margin_bottom", 36)
    arp_settings_screen.add_child(margin_container)

    var page := VBoxContainer.new()
    page.add_theme_constant_override("separation", 26)
    margin_container.add_child(page)
    var header := HBoxContainer.new()
    header.custom_minimum_size.y = 58.0
    page.add_child(header)
    var title := Label.new()
    title.text = "ARPEGGIATOR SETTINGS"
    title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    title.add_theme_color_override("font_color", INK)
    title.add_theme_font_size_override("font_size", 30)
    title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
    header.add_child(title)
    var back := _make_pill("BACK")
    back.custom_minimum_size.x = 104.0
    back.pressed.connect(_close_arp_settings)
    header.add_child(back)

    var card := Panel.new()
    card.size_flags_vertical = Control.SIZE_EXPAND_FILL
    card.add_theme_stylebox_override("panel", _rounded_box(PANEL, 22.0))
    page.add_child(card)
    var card_margin := MarginContainer.new()
    card_margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    card_margin.add_theme_constant_override("margin_left", 32)
    card_margin.add_theme_constant_override("margin_top", 28)
    card_margin.add_theme_constant_override("margin_right", 32)
    card_margin.add_theme_constant_override("margin_bottom", 28)
    card.add_child(card_margin)
    var grid := GridContainer.new()
    grid.columns = 2
    grid.add_theme_constant_override("h_separation", 34)
    grid.add_theme_constant_override("v_separation", 24)
    card_margin.add_child(grid)

    var style_box := VBoxContainer.new()
    style_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    style_box.add_theme_constant_override("separation", 10)
    grid.add_child(style_box)
    var style_title := Label.new()
    style_title.text = "STYLE"
    style_title.add_theme_color_override("font_color", INK)
    style_title.add_theme_font_size_override("font_size", 18)
    style_box.add_child(style_title)
    arp_style_button = _make_pill("")
    arp_style_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    arp_style_button.add_theme_stylebox_override("normal", _rounded_box(Color("#343840"), 27.0))
    arp_style_button.add_theme_stylebox_override("hover", _rounded_box(Color("#40444D"), 27.0))
    arp_style_button.pressed.connect(_cycle_arp_style)
    style_box.add_child(arp_style_button)

    var style_description := Label.new()
    style_description.text = "Classic articulates each step. Waterfall lets previous notes cascade into a sustained wash."
    style_description.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    style_description.add_theme_color_override("font_color", MUTED)
    style_description.add_theme_font_size_override("font_size", 15)
    grid.add_child(style_description)

    var rate_box := VBoxContainer.new()
    rate_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    rate_box.add_theme_constant_override("separation", 10)
    grid.add_child(rate_box)
    var rate_title := Label.new()
    rate_title.text = "RATE"
    rate_title.add_theme_color_override("font_color", INK)
    rate_title.add_theme_font_size_override("font_size", 18)
    rate_box.add_child(rate_title)
    arp_rate_button = _make_pill("")
    arp_rate_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    arp_rate_button.add_theme_stylebox_override("normal", _rounded_box(Color("#343840"), 27.0))
    arp_rate_button.add_theme_stylebox_override("hover", _rounded_box(Color("#40444D"), 27.0))
    arp_rate_button.pressed.connect(_cycle_arp_rate)
    rate_box.add_child(arp_rate_button)

    var direction_box := VBoxContainer.new()
    direction_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    direction_box.add_theme_constant_override("separation", 10)
    grid.add_child(direction_box)
    var direction_title := Label.new()
    direction_title.text = "DIRECTION"
    direction_title.add_theme_color_override("font_color", INK)
    direction_title.add_theme_font_size_override("font_size", 18)
    direction_box.add_child(direction_title)
    arp_direction_button = _make_pill("")
    arp_direction_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    arp_direction_button.add_theme_stylebox_override("normal", _rounded_box(Color("#343840"), 27.0))
    arp_direction_button.add_theme_stylebox_override("hover", _rounded_box(Color("#40444D"), 27.0))
    arp_direction_button.pressed.connect(_cycle_arp_direction)
    direction_box.add_child(arp_direction_button)

    var octave_box := VBoxContainer.new()
    octave_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    octave_box.add_theme_constant_override("separation", 8)
    grid.add_child(octave_box)
    var octave_row := HBoxContainer.new()
    octave_box.add_child(octave_row)
    var octave_title := Label.new()
    octave_title.text = "OCTAVE RANGE"
    octave_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    octave_title.add_theme_color_override("font_color", INK)
    octave_title.add_theme_font_size_override("font_size", 18)
    octave_row.add_child(octave_title)
    arp_octave_value_label = Label.new()
    arp_octave_value_label.add_theme_color_override("font_color", ACCENT)
    arp_octave_value_label.add_theme_font_size_override("font_size", 17)
    octave_row.add_child(arp_octave_value_label)
    arp_octave_slider = HSlider.new()
    arp_octave_slider.min_value = 1.0
    arp_octave_slider.max_value = 3.0
    arp_octave_slider.step = 1.0
    arp_octave_slider.value = arp_octaves
    arp_octave_slider.custom_minimum_size.y = 48.0
    arp_octave_slider.value_changed.connect(_on_arp_octaves_changed)
    octave_box.add_child(arp_octave_slider)

    var swing_box := VBoxContainer.new()
    swing_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    swing_box.add_theme_constant_override("separation", 8)
    grid.add_child(swing_box)
    var swing_row := HBoxContainer.new()
    swing_box.add_child(swing_row)
    var swing_title := Label.new()
    swing_title.text = "SWING"
    swing_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    swing_title.add_theme_color_override("font_color", INK)
    swing_title.add_theme_font_size_override("font_size", 18)
    swing_row.add_child(swing_title)
    arp_swing_value_label = Label.new()
    arp_swing_value_label.add_theme_color_override("font_color", ACCENT)
    arp_swing_value_label.add_theme_font_size_override("font_size", 17)
    swing_row.add_child(arp_swing_value_label)
    arp_swing_slider = HSlider.new()
    arp_swing_slider.min_value = 0.0
    arp_swing_slider.max_value = 60.0
    arp_swing_slider.step = 1.0
    arp_swing_slider.value = arp_swing * 100.0
    arp_swing_slider.custom_minimum_size.y = 48.0
    arp_swing_slider.value_changed.connect(_on_arp_swing_changed)
    swing_box.add_child(arp_swing_slider)

    var cut_box := VBoxContainer.new()
    cut_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    cut_box.add_theme_constant_override("separation", 10)
    grid.add_child(cut_box)
    var cut_title := Label.new()
    cut_title.text = "CUT BETWEEN NOTES"
    cut_title.add_theme_color_override("font_color", INK)
    cut_title.add_theme_font_size_override("font_size", 18)
    cut_box.add_child(cut_title)
    arp_cut_button = _make_pill("")
    arp_cut_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    arp_cut_button.toggle_mode = true
    arp_cut_button.pressed.connect(_toggle_arp_cut_notes)
    cut_box.add_child(arp_cut_button)

    var cut_description := Label.new()
    cut_description.text = "When enabled, each arpeggio step stops as the next begins. Turn it off to let notes ring into one another."
    cut_description.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    cut_description.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
    cut_description.add_theme_color_override("font_color", MUTED)
    cut_description.add_theme_font_size_override("font_size", 15)
    grid.add_child(cut_description)
    _refresh_arp_settings()

func _build_pattern_screen() -> void:
    pattern_screen = Panel.new()
    pattern_screen.visible = false
    pattern_screen.z_index = 55
    pattern_screen.mouse_filter = Control.MOUSE_FILTER_STOP
    pattern_screen.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    pattern_screen.add_theme_stylebox_override("panel", _rounded_box(BACKGROUND, 0.0))
    add_child(pattern_screen)

    var margin := MarginContainer.new()
    margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    margin.add_theme_constant_override("margin_left", 48)
    margin.add_theme_constant_override("margin_top", 32)
    margin.add_theme_constant_override("margin_right", 48)
    margin.add_theme_constant_override("margin_bottom", 32)
    pattern_screen.add_child(margin)
    var page := VBoxContainer.new()
    page.add_theme_constant_override("separation", 18)
    margin.add_child(page)

    var header := HBoxContainer.new()
    header.custom_minimum_size.y = 58.0
    header.add_theme_constant_override("separation", 12)
    page.add_child(header)
    var title := Label.new()
    title.text = "PATTERN MODE"
    title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    title.add_theme_color_override("font_color", INK)
    title.add_theme_font_size_override("font_size", 30)
    title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
    header.add_child(title)
    var new_button := _make_pill("NEW PATTERN")
    new_button.custom_minimum_size.x = 156.0
    new_button.pressed.connect(_new_pattern)
    header.add_child(new_button)
    var save_button := _make_pill("SAVE")
    save_button.custom_minimum_size.x = 100.0
    save_button.pressed.connect(_save_current_pattern)
    header.add_child(save_button)
    pattern_rename_button = _make_pill("RENAME")
    pattern_rename_button.custom_minimum_size.x = 112.0
    pattern_rename_button.pressed.connect(_open_pattern_rename)
    header.add_child(pattern_rename_button)
    pattern_delete_button = _make_pill("DELETE")
    pattern_delete_button.custom_minimum_size.x = 112.0
    pattern_delete_button.pressed.connect(_on_pattern_delete_pressed)
    header.add_child(pattern_delete_button)
    var back_button := _make_pill("BACK")
    back_button.custom_minimum_size.x = 104.0
    back_button.pressed.connect(_close_pattern_screen)
    header.add_child(back_button)
    _refresh_pattern_delete_button()

    var library_title := Label.new()
    library_title.text = "PATTERN LIBRARY"
    library_title.add_theme_color_override("font_color", MUTED)
    library_title.add_theme_font_size_override("font_size", 13)
    page.add_child(library_title)
    pattern_factory_dropdown = OptionButton.new()
    pattern_factory_dropdown.custom_minimum_size = Vector2(0, 52)
    pattern_factory_dropdown.add_theme_font_size_override("font_size", 16)
    pattern_factory_dropdown.add_theme_color_override("font_color", INK)
    pattern_factory_dropdown.add_theme_stylebox_override("normal", _rounded_box(Color("#343840"), 18.0))
    pattern_factory_dropdown.add_theme_stylebox_override("hover", _rounded_box(Color("#40444D"), 18.0))
    pattern_factory_dropdown.item_selected.connect(_select_pattern_dropdown_item)
    page.add_child(pattern_factory_dropdown)
    _refresh_pattern_dropdown("factory", 0)

    var editor_card := Panel.new()
    editor_card.size_flags_vertical = Control.SIZE_EXPAND_FILL
    editor_card.add_theme_stylebox_override("panel", _rounded_box(PANEL, 22.0))
    page.add_child(editor_card)
    var editor_margin := MarginContainer.new()
    editor_margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    editor_margin.add_theme_constant_override("margin_left", 28)
    editor_margin.add_theme_constant_override("margin_top", 20)
    editor_margin.add_theme_constant_override("margin_right", 28)
    editor_margin.add_theme_constant_override("margin_bottom", 20)
    editor_card.add_child(editor_margin)
    var editor := VBoxContainer.new()
    editor.add_theme_constant_override("separation", 10)
    editor_margin.add_child(editor)
    var editor_header := HBoxContainer.new()
    editor_header.custom_minimum_size.y = 44.0
    editor.add_child(editor_header)
    pattern_name_label = Label.new()
    pattern_name_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    pattern_name_label.add_theme_color_override("font_color", INK)
    pattern_name_label.add_theme_font_size_override("font_size", 20)
    editor_header.add_child(pattern_name_label)
    var bar_caption := Label.new()
    bar_caption.text = "4 BARS"
    bar_caption.add_theme_color_override("font_color", MUTED)
    bar_caption.add_theme_font_size_override("font_size", 13)
    editor_header.add_child(bar_caption)
    pattern_test_button = _make_pill("TEST")
    pattern_test_button.custom_minimum_size = Vector2(100, 44)
    pattern_test_button.toggle_mode = true
    pattern_test_button.pressed.connect(_toggle_pattern_test)
    editor_header.add_child(pattern_test_button)
    pattern_resolution_button = _make_pill("1/32 · OFF")
    pattern_resolution_button.custom_minimum_size = Vector2(126, 44)
    pattern_resolution_button.toggle_mode = true
    pattern_resolution_button.pressed.connect(_toggle_pattern_resolution)
    editor_header.add_child(pattern_resolution_button)
    _refresh_pattern_test_button()

    pattern_grid = PatternGridScript.new()
    pattern_grid.size_flags_vertical = Control.SIZE_EXPAND_FILL
    pattern_grid.pattern_changed.connect(_on_pattern_steps_changed)
    editor.add_child(pattern_grid)
    var legend := HBoxContainer.new()
    editor.add_child(legend)
    var upper := Label.new()
    upper.text = "1/16 STEPS"
    upper.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    upper.add_theme_color_override("font_color", MUTED)
    upper.add_theme_font_size_override("font_size", 12)
    legend.add_child(upper)
    var lower := Label.new()
    lower.text = "ENABLE 1/32 FOR TWO-LINE EDITING"
    lower.add_theme_color_override("font_color", MUTED)
    lower.add_theme_font_size_override("font_size", 12)
    legend.add_child(lower)
    _refresh_pattern_editor()
    _build_pattern_rename_overlay()

func _build_pattern_rename_overlay() -> void:
    pattern_rename_overlay = Panel.new()
    pattern_rename_overlay.visible = false
    pattern_rename_overlay.z_index = 12
    pattern_rename_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    pattern_rename_overlay.add_theme_stylebox_override("panel", _rounded_box(Color(0.02, 0.025, 0.03, 0.82), 0.0))
    pattern_screen.add_child(pattern_rename_overlay)
    var card := Panel.new()
    card.set_anchors_preset(Control.PRESET_CENTER)
    card.position = Vector2(-245, -105)
    card.size = Vector2(490, 210)
    card.add_theme_stylebox_override("panel", _rounded_box(Color("#24272D"), 24.0))
    pattern_rename_overlay.add_child(card)
    var margin_container := MarginContainer.new()
    margin_container.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    margin_container.add_theme_constant_override("margin_left", 28)
    margin_container.add_theme_constant_override("margin_top", 22)
    margin_container.add_theme_constant_override("margin_right", 28)
    margin_container.add_theme_constant_override("margin_bottom", 22)
    card.add_child(margin_container)
    var content := VBoxContainer.new()
    content.add_theme_constant_override("separation", 14)
    margin_container.add_child(content)
    var title := Label.new()
    title.text = "RENAME PATTERN"
    title.add_theme_color_override("font_color", INK)
    title.add_theme_font_size_override("font_size", 20)
    content.add_child(title)
    pattern_rename_field = LineEdit.new()
    pattern_rename_field.max_length = 32
    pattern_rename_field.custom_minimum_size.y = 48.0
    pattern_rename_field.text_submitted.connect(func(_value: String): _confirm_pattern_rename())
    content.add_child(pattern_rename_field)
    var actions := HBoxContainer.new()
    actions.add_theme_constant_override("separation", 12)
    content.add_child(actions)
    var cancel := _make_pill("CANCEL")
    cancel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    cancel.pressed.connect(func(): pattern_rename_overlay.visible = false)
    actions.add_child(cancel)
    var save := _make_pill("SAVE")
    save.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    save.pressed.connect(_confirm_pattern_rename)
    actions.add_child(save)

func _create_performance_surface() -> void:
    match keyboard_layout:
        "radial":
            performance = RadialPerformanceSurfaceScript.new()
        "lover":
            performance = LoverPerformanceSurfaceScript.new()
        "halo":
            performance = HaloPerformanceSurfaceScript.new()
        _:
            performance = PerformanceSurfaceScript.new()
    performance.pad_pressed.connect(_on_pad_pressed)
    performance.pad_released.connect(_on_pad_released)
    performance.pad_strummed.connect(_on_pad_strummed)
    performance.pad_strum_released.connect(_on_pad_strum_released)
    performance.pad_inversion_changed.connect(_on_pad_inversion_changed)
    performance.set_strum_mode(_is_strum_mode())
    performance.set_inversions(degree_inversions)
    performance.set_left_handed(left_handed)
    add_child(performance)

func _replace_performance_surface() -> void:
    var surface_child_index := -1
    if performance != null:
        surface_child_index = performance.get_index()
        _release_all_performance()
        remove_child(performance)
        performance.free()
        performance = null
    _create_performance_surface()
    # Replacement surfaces must stay in the original canvas/input layer.
    # add_child() puts them after the Settings overlay, allowing the new
    # Standard surface to intercept the RADIAL button even though Settings is
    # drawn above it on Android.
    if surface_child_index >= 0:
        move_child(performance, surface_child_index)
    _layout()
    _refresh_harmony_labels()

func _build_export_dialog() -> void:
    export_prompt = Panel.new()
    export_prompt.visible = false
    export_prompt.z_index = 60
    export_prompt.mouse_filter = Control.MOUSE_FILTER_STOP
    export_prompt.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    export_prompt.add_theme_stylebox_override("panel", _rounded_box(Color(0.02, 0.025, 0.03, 0.78), 0.0))
    add_child(export_prompt)

    var prompt_card := Panel.new()
    prompt_card.set_anchors_preset(Control.PRESET_CENTER)
    prompt_card.position = Vector2(-235, -105)
    prompt_card.size = Vector2(470, 210)
    prompt_card.add_theme_stylebox_override("panel", _rounded_box(Color("#24272D"), 24.0))
    export_prompt.add_child(prompt_card)

    var prompt_margin := MarginContainer.new()
    prompt_margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    prompt_margin.add_theme_constant_override("margin_left", 28)
    prompt_margin.add_theme_constant_override("margin_top", 24)
    prompt_margin.add_theme_constant_override("margin_right", 28)
    prompt_margin.add_theme_constant_override("margin_bottom", 24)
    prompt_card.add_child(prompt_margin)

    var prompt_content := VBoxContainer.new()
    prompt_content.add_theme_constant_override("separation", 11)
    prompt_margin.add_child(prompt_content)

    var prompt_title := Label.new()
    prompt_title.text = "RECORDING READY"
    prompt_title.add_theme_color_override("font_color", MUTED)
    prompt_title.add_theme_font_size_override("font_size", 13)
    prompt_content.add_child(prompt_title)

    var prompt_question := Label.new()
    prompt_question.text = "Do you want to export?"
    prompt_question.add_theme_color_override("font_color", INK)
    prompt_question.add_theme_font_size_override("font_size", 22)
    prompt_content.add_child(prompt_question)

    var prompt_spacer := Control.new()
    prompt_spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
    prompt_content.add_child(prompt_spacer)

    var prompt_actions := HBoxContainer.new()
    prompt_actions.add_theme_constant_override("separation", 12)
    prompt_content.add_child(prompt_actions)

    var no_button := _make_pill("NO")
    no_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    no_button.pressed.connect(_decline_export)
    prompt_actions.add_child(no_button)

    var yes_button := _make_pill("YES")
    yes_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    yes_button.add_theme_stylebox_override("normal", _rounded_box(ACCENT, 27.0))
    yes_button.add_theme_color_override("font_color", Color("#17191D"))
    yes_button.pressed.connect(_confirm_export)
    prompt_actions.add_child(yes_button)

    export_dialog = FileDialog.new()
    export_dialog.title = "Export recording"
    export_dialog.file_mode = FileDialog.FILE_MODE_SAVE_FILE
    export_dialog.access = FileDialog.ACCESS_FILESYSTEM
    export_dialog.use_native_dialog = true
    export_dialog.filters = PackedStringArray(["*.wav;WAV Audio;audio/wav"])
    export_dialog.file_selected.connect(_export_recording)
    export_dialog.canceled.connect(_on_export_canceled)
    add_child(export_dialog)

func _build_recordings_screen() -> void:
    recording_wav_player = AudioStreamPlayer.new()
    add_child(recording_wav_player)
    recordings_screen = Panel.new()
    recordings_screen.visible = false
    recordings_screen.z_index = 65
    recordings_screen.mouse_filter = Control.MOUSE_FILTER_STOP
    recordings_screen.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    recordings_screen.add_theme_stylebox_override("panel", _rounded_box(BACKGROUND, 0.0))
    add_child(recordings_screen)

    var margin_container := MarginContainer.new()
    margin_container.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    margin_container.add_theme_constant_override("margin_left", 42)
    margin_container.add_theme_constant_override("margin_top", 30)
    margin_container.add_theme_constant_override("margin_right", 42)
    margin_container.add_theme_constant_override("margin_bottom", 30)
    recordings_screen.add_child(margin_container)

    var page := VBoxContainer.new()
    page.add_theme_constant_override("separation", 18)
    margin_container.add_child(page)
    var header := HBoxContainer.new()
    header.custom_minimum_size.y = 58.0
    page.add_child(header)
    var title := Label.new()
    title.text = "RECORDINGS"
    title.add_theme_color_override("font_color", INK)
    title.add_theme_font_size_override("font_size", 28)
    title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
    header.add_child(title)
    var header_spacer := Control.new()
    header_spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    header.add_child(header_spacer)
    var close_button := _make_pill("BACK")
    close_button.custom_minimum_size = Vector2(112, 54)
    close_button.pressed.connect(_close_recordings_screen)
    header.add_child(close_button)

    recordings_scroll = ScrollContainer.new()
    recordings_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
    recordings_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
    recordings_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
    recordings_scroll.scroll_deadzone = 5
    recordings_scroll.mouse_force_pass_scroll_events = true
    recordings_scroll.follow_focus = false
    page.add_child(recordings_scroll)
    recordings_list = VBoxContainer.new()
    recordings_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    recordings_list.mouse_filter = Control.MOUSE_FILTER_PASS
    recordings_list.mouse_force_pass_scroll_events = true
    recordings_list.add_theme_constant_override("separation", 12)
    recordings_scroll.add_child(recordings_list)

    recordings_empty_label = Label.new()
    recordings_empty_label.text = "NO RECORDINGS YET"
    recordings_empty_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    recordings_empty_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
    recordings_empty_label.add_theme_color_override("font_color", MUTED)
    recordings_empty_label.add_theme_font_size_override("font_size", 18)
    recordings_empty_label.custom_minimum_size.y = 360.0
    recordings_list.add_child(recordings_empty_label)

    _build_recording_export_overlay()
    _build_recording_rename_overlay()
    _build_recording_delete_overlay()
    _rebuild_recordings_list()

func _build_recording_export_overlay() -> void:
    recording_export_overlay = Panel.new()
    recording_export_overlay.visible = false
    recording_export_overlay.z_index = 10
    recording_export_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    recording_export_overlay.add_theme_stylebox_override("panel", _rounded_box(Color(0.02, 0.025, 0.03, 0.82), 0.0))
    recordings_screen.add_child(recording_export_overlay)
    var card := Panel.new()
    card.set_anchors_preset(Control.PRESET_CENTER)
    card.position = Vector2(-260, -115)
    card.size = Vector2(520, 230)
    card.add_theme_stylebox_override("panel", _rounded_box(Color("#24272D"), 24.0))
    recording_export_overlay.add_child(card)
    var margin_container := MarginContainer.new()
    margin_container.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    margin_container.add_theme_constant_override("margin_left", 28)
    margin_container.add_theme_constant_override("margin_top", 24)
    margin_container.add_theme_constant_override("margin_right", 28)
    margin_container.add_theme_constant_override("margin_bottom", 24)
    card.add_child(margin_container)
    var content := VBoxContainer.new()
    content.add_theme_constant_override("separation", 15)
    margin_container.add_child(content)
    var title := Label.new()
    title.text = "EXPORT RECORDING"
    title.add_theme_color_override("font_color", INK)
    title.add_theme_font_size_override("font_size", 22)
    content.add_child(title)
    var description := Label.new()
    description.text = "Choose an audio render or an editable note performance."
    description.add_theme_color_override("font_color", MUTED)
    content.add_child(description)
    var actions := HBoxContainer.new()
    actions.add_theme_constant_override("separation", 12)
    content.add_child(actions)
    for format_name in ["WAV", "MIDI"]:
        var button := _make_pill(format_name)
        button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
        button.pressed.connect(_choose_recording_export_format.bind(format_name.to_lower()))
        actions.add_child(button)
    var cancel := _make_pill("CANCEL")
    cancel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    cancel.pressed.connect(func(): recording_export_overlay.visible = false)
    actions.add_child(cancel)

func _build_recording_rename_overlay() -> void:
    recording_rename_overlay = Panel.new()
    recording_rename_overlay.visible = false
    recording_rename_overlay.z_index = 11
    recording_rename_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    recording_rename_overlay.add_theme_stylebox_override("panel", _rounded_box(Color(0.02, 0.025, 0.03, 0.82), 0.0))
    recordings_screen.add_child(recording_rename_overlay)
    var card := Panel.new()
    card.set_anchors_preset(Control.PRESET_CENTER)
    card.position = Vector2(-245, -105)
    card.size = Vector2(490, 210)
    card.add_theme_stylebox_override("panel", _rounded_box(Color("#24272D"), 24.0))
    recording_rename_overlay.add_child(card)
    var margin_container := MarginContainer.new()
    margin_container.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    margin_container.add_theme_constant_override("margin_left", 28)
    margin_container.add_theme_constant_override("margin_top", 22)
    margin_container.add_theme_constant_override("margin_right", 28)
    margin_container.add_theme_constant_override("margin_bottom", 22)
    card.add_child(margin_container)
    var content := VBoxContainer.new()
    content.add_theme_constant_override("separation", 14)
    margin_container.add_child(content)
    var title := Label.new()
    title.text = "RENAME RECORDING"
    title.add_theme_color_override("font_color", INK)
    title.add_theme_font_size_override("font_size", 20)
    content.add_child(title)
    recording_rename_field = LineEdit.new()
    recording_rename_field.max_length = 48
    recording_rename_field.custom_minimum_size.y = 48.0
    content.add_child(recording_rename_field)
    var actions := HBoxContainer.new()
    actions.add_theme_constant_override("separation", 12)
    content.add_child(actions)
    var cancel := _make_pill("CANCEL")
    cancel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    cancel.pressed.connect(func(): recording_rename_overlay.visible = false)
    actions.add_child(cancel)
    var save := _make_pill("SAVE")
    save.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    save.pressed.connect(_confirm_recording_rename)
    actions.add_child(save)

func _build_recording_delete_overlay() -> void:
    recording_delete_overlay = Panel.new()
    recording_delete_overlay.visible = false
    recording_delete_overlay.z_index = 12
    recording_delete_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    recording_delete_overlay.add_theme_stylebox_override(
        "panel", _rounded_box(Color(0.02, 0.025, 0.03, 0.82), 0.0))
    recordings_screen.add_child(recording_delete_overlay)
    var card := Panel.new()
    card.set_anchors_preset(Control.PRESET_CENTER)
    card.position = Vector2(-250, -105)
    card.size = Vector2(500, 210)
    card.add_theme_stylebox_override("panel", _rounded_box(Color("#24272D"), 24.0))
    recording_delete_overlay.add_child(card)
    var margin_container := MarginContainer.new()
    margin_container.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    margin_container.add_theme_constant_override("margin_left", 28)
    margin_container.add_theme_constant_override("margin_top", 24)
    margin_container.add_theme_constant_override("margin_right", 28)
    margin_container.add_theme_constant_override("margin_bottom", 24)
    card.add_child(margin_container)
    var content := VBoxContainer.new()
    content.add_theme_constant_override("separation", 15)
    margin_container.add_child(content)
    var title := Label.new()
    title.text = "DELETE RECORDING?"
    title.add_theme_color_override("font_color", INK)
    title.add_theme_font_size_override("font_size", 22)
    content.add_child(title)
    var description := Label.new()
    description.text = "This permanently removes its audio and player-piano data."
    description.add_theme_color_override("font_color", MUTED)
    content.add_child(description)
    var actions := HBoxContainer.new()
    actions.add_theme_constant_override("separation", 12)
    content.add_child(actions)
    var cancel := _make_pill("CANCEL")
    cancel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    cancel.pressed.connect(func(): recording_delete_overlay.visible = false)
    actions.add_child(cancel)
    var confirm := _make_pill("DELETE")
    confirm.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    confirm.add_theme_stylebox_override("normal", _rounded_box(Color("#6B3035"), 27.0))
    confirm.add_theme_stylebox_override("hover", _rounded_box(Color("#824047"), 27.0))
    confirm.pressed.connect(_confirm_recording_delete)
    actions.add_child(confirm)

func _rebuild_recordings_list() -> void:
    if recordings_list == null:
        return
    for child in recordings_list.get_children():
        child.queue_free()
    if recordings.is_empty():
        recordings_empty_label = Label.new()
        recordings_empty_label.text = "NO RECORDINGS YET"
        recordings_empty_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
        recordings_empty_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
        recordings_empty_label.add_theme_color_override("font_color", MUTED)
        recordings_empty_label.add_theme_font_size_override("font_size", 18)
        recordings_empty_label.custom_minimum_size.y = 360.0
        recordings_list.add_child(recordings_empty_label)
        return
    for take in recordings:
        var row := Panel.new()
        row.custom_minimum_size.y = 108.0
        row.mouse_filter = Control.MOUSE_FILTER_PASS
        row.mouse_force_pass_scroll_events = true
        row.add_theme_stylebox_override("panel", _rounded_box(PANEL, 18.0))
        recordings_list.add_child(row)
        var margin_container := MarginContainer.new()
        margin_container.mouse_filter = Control.MOUSE_FILTER_PASS
        margin_container.mouse_force_pass_scroll_events = true
        margin_container.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
        margin_container.add_theme_constant_override("margin_left", 22)
        margin_container.add_theme_constant_override("margin_top", 14)
        margin_container.add_theme_constant_override("margin_right", 16)
        margin_container.add_theme_constant_override("margin_bottom", 14)
        row.add_child(margin_container)
        var content := HBoxContainer.new()
        content.mouse_filter = Control.MOUSE_FILTER_PASS
        content.mouse_force_pass_scroll_events = true
        content.add_theme_constant_override("separation", 10)
        margin_container.add_child(content)
        var metadata := VBoxContainer.new()
        metadata.size_flags_horizontal = Control.SIZE_EXPAND_FILL
        metadata.mouse_filter = Control.MOUSE_FILTER_PASS
        metadata.mouse_force_pass_scroll_events = true
        metadata.add_theme_constant_override("separation", 4)
        content.add_child(metadata)
        var name_label := Label.new()
        name_label.text = str(take.get("name", "Untitled Take"))
        name_label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
        name_label.add_theme_color_override("font_color", INK)
        name_label.add_theme_font_size_override("font_size", 18)
        metadata.add_child(name_label)
        var facts := Label.new()
        facts.text = "%s  ·  %s" % [str(take.get("created_text", "")), _format_duration(int(take.get("duration_ms", 0)))]
        facts.add_theme_color_override("font_color", MUTED)
        facts.add_theme_font_size_override("font_size", 12)
        metadata.add_child(facts)
        var chords_label := Label.new()
        var chord_names: Array = take.get("chords", []) as Array
        var chord_summary := ", ".join(PackedStringArray(chord_names)) if not chord_names.is_empty() else "None"
        chords_label.text = "CHORDS  ·  %s" % chord_summary
        chords_label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
        chords_label.add_theme_color_override("font_color", ACCENT)
        chords_label.add_theme_font_size_override("font_size", 12)
        metadata.add_child(chords_label)
        var take_id := str(take.get("id", ""))
        var play := _make_recording_action_button("STOP" if playback_recording_id == take_id else "PLAY")
        play.pressed.connect(_toggle_recording_playback.bind(take_id))
        content.add_child(play)
        var has_timeline := _recording_has_timeline(take)
        if playback_recording_id == take_id and not playback_visualizing and has_timeline:
            var view_keys := _make_recording_action_button("👁")
            view_keys.custom_minimum_size.x = 66.0
            view_keys.tooltip_text = "VIEW KEYSTROKES"
            view_keys.accessibility_name = "View keystrokes"
            view_keys.pressed.connect(_show_recording_keystrokes.bind(take_id))
            content.add_child(view_keys)
        var export := _make_recording_action_button("EXPORT")
        export.pressed.connect(_open_recording_export.bind(take_id))
        content.add_child(export)
        var rename := _make_recording_action_button("RENAME")
        rename.pressed.connect(_open_recording_rename.bind(take_id))
        content.add_child(rename)
        var delete := _make_recording_action_button("DELETE")
        delete.custom_minimum_size.x = 96.0
        delete.tooltip_text = "Delete recording"
        delete.add_theme_stylebox_override("normal", _rounded_box(Color("#4A292D"), 12.0))
        delete.add_theme_stylebox_override("hover", _rounded_box(Color("#633238"), 12.0))
        delete.pressed.connect(_open_recording_delete.bind(take_id))
        content.add_child(delete)

func _make_recording_action_button(text: String) -> Button:
    var button := _make_small_button(text)
    # ScrollContainer can claim a drag that starts on an action button, while
    # an ordinary tap still activates the button.
    button.mouse_filter = Control.MOUSE_FILTER_PASS
    button.mouse_force_pass_scroll_events = true
    button.custom_minimum_size = Vector2(102, 54)
    return button

func _build_settings_screen() -> void:
    settings_screen = Panel.new()
    settings_screen.visible = false
    settings_screen.z_index = 40
    settings_screen.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    settings_screen.add_theme_stylebox_override("panel", _rounded_box(BACKGROUND, 0.0))
    add_child(settings_screen)

    var page_margin := MarginContainer.new()
    page_margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    page_margin.add_theme_constant_override("margin_left", 48)
    page_margin.add_theme_constant_override("margin_top", 36)
    page_margin.add_theme_constant_override("margin_right", 48)
    page_margin.add_theme_constant_override("margin_bottom", 36)
    settings_screen.add_child(page_margin)

    var page := VBoxContainer.new()
    page.add_theme_constant_override("separation", 30)
    page_margin.add_child(page)

    var header := HBoxContainer.new()
    header.custom_minimum_size.y = 58.0
    header.add_theme_constant_override("separation", 18)
    page.add_child(header)

    var settings_title := Label.new()
    settings_title.text = "SETTINGS"
    settings_title.add_theme_color_override("font_color", INK)
    settings_title.add_theme_font_size_override("font_size", 30)
    settings_title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
    header.add_child(settings_title)

    settings_play_button = _make_pill("PLAY")
    settings_play_button.custom_minimum_size.x = 104.0
    settings_play_button.pressed.connect(_show_settings_page.bind("play"))
    header.add_child(settings_play_button)

    settings_ui_button = _make_pill("UI")
    settings_ui_button.custom_minimum_size.x = 104.0
    settings_ui_button.pressed.connect(_show_settings_page.bind("ui"))
    header.add_child(settings_ui_button)

    settings_audio_button = _make_pill("AUDIO")
    settings_audio_button.custom_minimum_size.x = 104.0
    settings_audio_button.pressed.connect(_show_settings_page.bind("audio"))
    header.add_child(settings_audio_button)

    var header_spacer := Control.new()
    header_spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    header.add_child(header_spacer)

    var back_button := _make_pill("BACK")
    back_button.custom_minimum_size.x = 104.0
    back_button.pressed.connect(_close_settings)
    header.add_child(back_button)

    var settings_content := Control.new()
    settings_content.size_flags_vertical = Control.SIZE_EXPAND_FILL
    page.add_child(settings_content)

    settings_play_page = VBoxContainer.new()
    settings_play_page.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    settings_play_page.add_theme_constant_override("separation", 10)
    settings_content.add_child(settings_play_page)

    settings_ui_page = VBoxContainer.new()
    settings_ui_page.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    settings_ui_page.add_theme_constant_override("separation", 24)
    settings_content.add_child(settings_ui_page)

    settings_audio_page = VBoxContainer.new()
    settings_audio_page.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    settings_audio_page.add_theme_constant_override("separation", 24)
    settings_content.add_child(settings_audio_page)

    var setting_card := Panel.new()
    setting_card.custom_minimum_size = Vector2(0, 104)
    setting_card.add_theme_stylebox_override("panel", _rounded_box(PANEL, 22.0))
    settings_play_page.add_child(setting_card)

    var card_margin := MarginContainer.new()
    card_margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    card_margin.add_theme_constant_override("margin_left", 28)
    card_margin.add_theme_constant_override("margin_top", 18)
    card_margin.add_theme_constant_override("margin_right", 28)
    card_margin.add_theme_constant_override("margin_bottom", 18)
    setting_card.add_child(card_margin)

    var setting_row := HBoxContainer.new()
    setting_row.add_theme_constant_override("separation", 24)
    card_margin.add_child(setting_row)

    var setting_copy := VBoxContainer.new()
    setting_copy.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    setting_copy.add_theme_constant_override("separation", 8)
    setting_row.add_child(setting_copy)

    var voice_title := Label.new()
    voice_title.text = "VOICE LEADING"
    voice_title.add_theme_color_override("font_color", INK)
    voice_title.add_theme_font_size_override("font_size", 20)
    setting_copy.add_child(voice_title)

    var voice_description := Label.new()
    voice_description.text = "Keeps notes close by choosing the smoothest inversion between chords."
    voice_description.add_theme_color_override("font_color", MUTED)
    voice_description.add_theme_font_size_override("font_size", 15)
    setting_copy.add_child(voice_description)

    voice_leading_button = _make_pill("")
    voice_leading_button.custom_minimum_size = Vector2(184, 58)
    voice_leading_button.toggle_mode = true
    voice_leading_button.pressed.connect(_toggle_voice_leading)
    setting_row.add_child(voice_leading_button)
    _refresh_voice_leading_button()

    var single_card := Panel.new()
    single_card.custom_minimum_size = Vector2(0, 104)
    single_card.add_theme_stylebox_override("panel", _rounded_box(PANEL, 22.0))
    settings_play_page.add_child(single_card)

    var single_margin := MarginContainer.new()
    single_margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    single_margin.add_theme_constant_override("margin_left", 28)
    single_margin.add_theme_constant_override("margin_top", 18)
    single_margin.add_theme_constant_override("margin_right", 28)
    single_margin.add_theme_constant_override("margin_bottom", 18)
    single_card.add_child(single_margin)

    var single_row := HBoxContainer.new()
    single_row.add_theme_constant_override("separation", 24)
    single_margin.add_child(single_row)

    var single_copy := VBoxContainer.new()
    single_copy.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    single_copy.add_theme_constant_override("separation", 8)
    single_row.add_child(single_copy)

    var single_title := Label.new()
    single_title.text = "SINGLE CHORD"
    single_title.add_theme_color_override("font_color", INK)
    single_title.add_theme_font_size_override("font_size", 20)
    single_copy.add_child(single_title)

    var single_description := Label.new()
    single_description.text = "Only the most recently touched chord plays. Releasing it returns to the chord still held."
    single_description.add_theme_color_override("font_color", MUTED)
    single_description.add_theme_font_size_override("font_size", 15)
    single_copy.add_child(single_description)

    single_chord_button = _make_pill("")
    single_chord_button.custom_minimum_size = Vector2(184, 58)
    single_chord_button.toggle_mode = true
    single_chord_button.pressed.connect(_toggle_single_chord)
    single_row.add_child(single_chord_button)
    _refresh_single_chord_button()

    var octave_card := Panel.new()
    octave_card.custom_minimum_size = Vector2(0, 104)
    octave_card.add_theme_stylebox_override("panel", _rounded_box(PANEL, 22.0))
    settings_play_page.add_child(octave_card)

    var octave_margin := MarginContainer.new()
    octave_margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    octave_margin.add_theme_constant_override("margin_left", 28)
    octave_margin.add_theme_constant_override("margin_top", 18)
    octave_margin.add_theme_constant_override("margin_right", 28)
    octave_margin.add_theme_constant_override("margin_bottom", 18)
    octave_card.add_child(octave_margin)

    var octave_row := HBoxContainer.new()
    octave_row.add_theme_constant_override("separation", 24)
    octave_margin.add_child(octave_row)

    var octave_copy := VBoxContainer.new()
    octave_copy.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    octave_copy.add_theme_constant_override("separation", 8)
    octave_row.add_child(octave_copy)

    var octave_title := Label.new()
    octave_title.text = "OCTAVE"
    octave_title.add_theme_color_override("font_color", INK)
    octave_title.add_theme_font_size_override("font_size", 20)
    octave_copy.add_child(octave_title)

    var octave_description := Label.new()
    octave_description.text = "Sets the register used by root-position chords and tonic resolutions."
    octave_description.add_theme_color_override("font_color", MUTED)
    octave_description.add_theme_font_size_override("font_size", 15)
    octave_copy.add_child(octave_description)

    var octave_control := Panel.new()
    octave_control.custom_minimum_size = Vector2(184, 58)
    octave_control.add_theme_stylebox_override("panel", _rounded_box(Color("#343840"), 18.0))
    octave_row.add_child(octave_control)

    var octave_buttons := HBoxContainer.new()
    octave_buttons.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    octave_buttons.add_theme_constant_override("separation", 0)
    octave_control.add_child(octave_buttons)

    var minus_button := _make_octave_button("−")
    minus_button.pressed.connect(_change_octave.bind(-1))
    octave_buttons.add_child(minus_button)

    octave_label = Label.new()
    octave_label.custom_minimum_size = Vector2(64, 58)
    octave_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    octave_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    octave_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
    octave_label.add_theme_color_override("font_color", INK)
    octave_label.add_theme_font_size_override("font_size", 20)
    octave_buttons.add_child(octave_label)

    var plus_button := _make_octave_button("+")
    plus_button.pressed.connect(_change_octave.bind(1))
    octave_buttons.add_child(plus_button)
    _refresh_octave_control()

    var polyphony_card := Panel.new()
    polyphony_card.custom_minimum_size = Vector2(0, 104)
    polyphony_card.add_theme_stylebox_override("panel", _rounded_box(PANEL, 22.0))
    settings_play_page.add_child(polyphony_card)

    var polyphony_margin := MarginContainer.new()
    polyphony_margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    polyphony_margin.add_theme_constant_override("margin_left", 28)
    polyphony_margin.add_theme_constant_override("margin_top", 14)
    polyphony_margin.add_theme_constant_override("margin_right", 28)
    polyphony_margin.add_theme_constant_override("margin_bottom", 14)
    polyphony_card.add_child(polyphony_margin)

    var polyphony_row := HBoxContainer.new()
    polyphony_row.add_theme_constant_override("separation", 32)
    polyphony_margin.add_child(polyphony_row)

    var polyphony_copy := VBoxContainer.new()
    polyphony_copy.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    polyphony_copy.add_theme_constant_override("separation", 8)
    polyphony_row.add_child(polyphony_copy)

    var polyphony_title := Label.new()
    polyphony_title.text = "MAX VOICES"
    polyphony_title.add_theme_color_override("font_color", INK)
    polyphony_title.add_theme_font_size_override("font_size", 20)
    polyphony_copy.add_child(polyphony_title)

    var polyphony_description := Label.new()
    polyphony_description.text = "Limits the total number of notes and release tails that can sound at once."
    polyphony_description.add_theme_color_override("font_color", MUTED)
    polyphony_description.add_theme_font_size_override("font_size", 15)
    polyphony_copy.add_child(polyphony_description)

    var polyphony_controls := VBoxContainer.new()
    polyphony_controls.custom_minimum_size = Vector2(340, 76)
    polyphony_controls.add_theme_constant_override("separation", 2)
    polyphony_row.add_child(polyphony_controls)

    max_voices_value_label = Label.new()
    max_voices_value_label.text = "%d VOICES" % max_voice_count
    max_voices_value_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
    max_voices_value_label.add_theme_color_override("font_color", INK)
    max_voices_value_label.add_theme_font_size_override("font_size", 17)
    polyphony_controls.add_child(max_voices_value_label)

    max_voices_slider = HSlider.new()
    max_voices_slider.custom_minimum_size = Vector2(340, 46)
    max_voices_slider.min_value = MIN_MAX_VOICES
    max_voices_slider.max_value = MAX_MAX_VOICES
    max_voices_slider.step = 1.0
    max_voices_slider.value = max_voice_count
    max_voices_slider.value_changed.connect(_on_max_voice_count_changed)
    polyphony_controls.add_child(max_voices_slider)

    var color_behavior_card := Panel.new()
    color_behavior_card.custom_minimum_size = Vector2(0, 104)
    color_behavior_card.add_theme_stylebox_override("panel", _rounded_box(PANEL, 22.0))
    settings_play_page.add_child(color_behavior_card)

    var color_behavior_margin := MarginContainer.new()
    color_behavior_margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    color_behavior_margin.add_theme_constant_override("margin_left", 28)
    color_behavior_margin.add_theme_constant_override("margin_top", 18)
    color_behavior_margin.add_theme_constant_override("margin_right", 28)
    color_behavior_margin.add_theme_constant_override("margin_bottom", 18)
    color_behavior_card.add_child(color_behavior_margin)

    var color_behavior_row := HBoxContainer.new()
    color_behavior_row.add_theme_constant_override("separation", 24)
    color_behavior_margin.add_child(color_behavior_row)

    var color_behavior_copy := VBoxContainer.new()
    color_behavior_copy.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    color_behavior_copy.add_theme_constant_override("separation", 8)
    color_behavior_row.add_child(color_behavior_copy)

    var color_behavior_title := Label.new()
    color_behavior_title.text = "COLOR WHEEL"
    color_behavior_title.add_theme_color_override("font_color", INK)
    color_behavior_title.add_theme_font_size_override("font_size", 20)
    color_behavior_copy.add_child(color_behavior_title)

    var color_behavior_description := Label.new()
    color_behavior_description.text = "Sticky holds the last color. Wet springs back to Base when touch is released."
    color_behavior_description.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    color_behavior_description.add_theme_color_override("font_color", MUTED)
    color_behavior_description.add_theme_font_size_override("font_size", 15)
    color_behavior_copy.add_child(color_behavior_description)

    color_behavior_button = _make_pill("")
    color_behavior_button.custom_minimum_size = Vector2(184, 58)
    color_behavior_button.toggle_mode = true
    color_behavior_button.pressed.connect(_toggle_color_behavior)
    color_behavior_row.add_child(color_behavior_button)
    _refresh_color_behavior_button()

    var layout_card := Panel.new()
    layout_card.custom_minimum_size = Vector2(0, 190)
    layout_card.add_theme_stylebox_override("panel", _rounded_box(PANEL, 22.0))
    settings_ui_page.add_child(layout_card)

    var layout_margin := MarginContainer.new()
    layout_margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    layout_margin.add_theme_constant_override("margin_left", 28)
    layout_margin.add_theme_constant_override("margin_top", 24)
    layout_margin.add_theme_constant_override("margin_right", 28)
    layout_margin.add_theme_constant_override("margin_bottom", 24)
    layout_card.add_child(layout_margin)

    var layout_row := HBoxContainer.new()
    layout_row.add_theme_constant_override("separation", 28)
    layout_margin.add_child(layout_row)

    var layout_copy := VBoxContainer.new()
    layout_copy.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    layout_copy.add_theme_constant_override("separation", 8)
    layout_row.add_child(layout_copy)

    var layout_title := Label.new()
    layout_title.text = "KEYBOARD LAYOUT"
    layout_title.add_theme_color_override("font_color", INK)
    layout_title.add_theme_font_size_override("font_size", 20)
    layout_copy.add_child(layout_title)

    var layout_description := Label.new()
    layout_description.text = "Choose straight pads, a curved fan, the heart-shaped Lover, or the compact Halo cluster."
    layout_description.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    layout_description.add_theme_color_override("font_color", MUTED)
    layout_description.add_theme_font_size_override("font_size", 15)
    layout_copy.add_child(layout_description)

    var layout_choices := HBoxContainer.new()
    layout_choices.custom_minimum_size = Vector2(492, 58)
    layout_choices.add_theme_constant_override("separation", 10)
    layout_row.add_child(layout_choices)

    standard_layout_button = _make_pill("STANDARD")
    standard_layout_button.custom_minimum_size = Vector2(112, 58)
    standard_layout_button.pressed.connect(_set_keyboard_layout.bind("standard"))
    layout_choices.add_child(standard_layout_button)

    radial_layout_button = _make_pill("RADIAL")
    radial_layout_button.custom_minimum_size = Vector2(112, 58)
    radial_layout_button.pressed.connect(_set_keyboard_layout.bind("radial"))
    layout_choices.add_child(radial_layout_button)

    lover_layout_button = _make_pill("LOVER")
    lover_layout_button.custom_minimum_size = Vector2(112, 58)
    lover_layout_button.pressed.connect(_set_keyboard_layout.bind("lover"))
    layout_choices.add_child(lover_layout_button)

    halo_layout_button = _make_pill("HALO")
    halo_layout_button.custom_minimum_size = Vector2(112, 58)
    halo_layout_button.pressed.connect(_set_keyboard_layout.bind("halo"))
    layout_choices.add_child(halo_layout_button)

    var handedness_card := Panel.new()
    handedness_card.custom_minimum_size = Vector2(0, 104)
    handedness_card.add_theme_stylebox_override("panel", _rounded_box(PANEL, 22.0))
    settings_ui_page.add_child(handedness_card)

    var handedness_margin := MarginContainer.new()
    handedness_margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    handedness_margin.add_theme_constant_override("margin_left", 28)
    handedness_margin.add_theme_constant_override("margin_top", 18)
    handedness_margin.add_theme_constant_override("margin_right", 28)
    handedness_margin.add_theme_constant_override("margin_bottom", 18)
    handedness_card.add_child(handedness_margin)

    var handedness_row := HBoxContainer.new()
    handedness_row.add_theme_constant_override("separation", 24)
    handedness_margin.add_child(handedness_row)

    var handedness_copy := VBoxContainer.new()
    handedness_copy.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    handedness_copy.add_theme_constant_override("separation", 8)
    handedness_row.add_child(handedness_copy)

    var handedness_title := Label.new()
    handedness_title.text = "HANDEDNESS"
    handedness_title.add_theme_color_override("font_color", INK)
    handedness_title.add_theme_font_size_override("font_size", 20)
    handedness_copy.add_child(handedness_title)

    var handedness_description := Label.new()
    handedness_description.text = "Mirrors the keyboard, Color, playing information, and performance controls."
    handedness_description.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    handedness_description.add_theme_color_override("font_color", MUTED)
    handedness_description.add_theme_font_size_override("font_size", 15)
    handedness_copy.add_child(handedness_description)

    handedness_button = _make_pill("")
    handedness_button.custom_minimum_size = Vector2(184, 58)
    handedness_button.toggle_mode = true
    handedness_button.pressed.connect(_toggle_handedness)
    handedness_row.add_child(handedness_button)
    _refresh_handedness_button()

    var haptic_card := Panel.new()
    haptic_card.custom_minimum_size = Vector2(0, 150)
    haptic_card.add_theme_stylebox_override("panel", _rounded_box(PANEL, 22.0))
    settings_ui_page.add_child(haptic_card)

    var haptic_margin := MarginContainer.new()
    haptic_margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    haptic_margin.add_theme_constant_override("margin_left", 28)
    haptic_margin.add_theme_constant_override("margin_top", 22)
    haptic_margin.add_theme_constant_override("margin_right", 28)
    haptic_margin.add_theme_constant_override("margin_bottom", 22)
    haptic_card.add_child(haptic_margin)

    var haptic_row := HBoxContainer.new()
    haptic_row.add_theme_constant_override("separation", 32)
    haptic_margin.add_child(haptic_row)

    var haptic_copy := VBoxContainer.new()
    haptic_copy.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    haptic_copy.add_theme_constant_override("separation", 8)
    haptic_row.add_child(haptic_copy)

    var haptic_title := Label.new()
    haptic_title.text = "TACTILE FEEDBACK"
    haptic_title.add_theme_color_override("font_color", INK)
    haptic_title.add_theme_font_size_override("font_size", 20)
    haptic_copy.add_child(haptic_title)

    var haptic_description := Label.new()
    haptic_description.text = "Vibration for key presses, strum steps, and color changes. Set to 0 to turn it off."
    haptic_description.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    haptic_description.add_theme_color_override("font_color", MUTED)
    haptic_description.add_theme_font_size_override("font_size", 15)
    haptic_copy.add_child(haptic_description)

    var haptic_controls := VBoxContainer.new()
    haptic_controls.custom_minimum_size = Vector2(340, 86)
    haptic_controls.add_theme_constant_override("separation", 6)
    haptic_row.add_child(haptic_controls)

    haptic_value_label = Label.new()
    haptic_value_label.text = "%d%%" % int(round(haptic_intensity * 100.0))
    haptic_value_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
    haptic_value_label.add_theme_color_override("font_color", INK)
    haptic_value_label.add_theme_font_size_override("font_size", 17)
    haptic_controls.add_child(haptic_value_label)

    haptic_slider = HSlider.new()
    haptic_slider.custom_minimum_size = Vector2(340, 46)
    haptic_slider.min_value = 0.0
    haptic_slider.max_value = 100.0
    haptic_slider.step = 1.0
    haptic_slider.value = haptic_intensity * 100.0
    haptic_slider.value_changed.connect(_on_haptic_intensity_changed)
    haptic_slider.drag_ended.connect(_on_haptic_slider_drag_ended)
    haptic_controls.add_child(haptic_slider)

    var buffer_card := Panel.new()
    buffer_card.custom_minimum_size = Vector2(0, 170)
    buffer_card.add_theme_stylebox_override("panel", _rounded_box(PANEL, 22.0))
    settings_audio_page.add_child(buffer_card)

    var buffer_margin := MarginContainer.new()
    buffer_margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    buffer_margin.add_theme_constant_override("margin_left", 28)
    buffer_margin.add_theme_constant_override("margin_top", 24)
    buffer_margin.add_theme_constant_override("margin_right", 28)
    buffer_margin.add_theme_constant_override("margin_bottom", 24)
    buffer_card.add_child(buffer_margin)

    var buffer_row := HBoxContainer.new()
    buffer_row.add_theme_constant_override("separation", 32)
    buffer_margin.add_child(buffer_row)

    var buffer_copy := VBoxContainer.new()
    buffer_copy.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    buffer_copy.add_theme_constant_override("separation", 8)
    buffer_row.add_child(buffer_copy)

    var buffer_title := Label.new()
    buffer_title.text = "AUDIO BUFFER"
    buffer_title.add_theme_color_override("font_color", INK)
    buffer_title.add_theme_font_size_override("font_size", 20)
    buffer_copy.add_child(buffer_title)

    var buffer_description := Label.new()
    buffer_description.text = "Smaller buffers feel more immediate but can crackle on demanding sounds. Balanced is recommended."
    buffer_description.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    buffer_description.add_theme_color_override("font_color", MUTED)
    buffer_description.add_theme_font_size_override("font_size", 15)
    buffer_copy.add_child(buffer_description)

    var buffer_controls := VBoxContainer.new()
    buffer_controls.custom_minimum_size = Vector2(400, 112)
    buffer_controls.add_theme_constant_override("separation", 4)
    buffer_row.add_child(buffer_controls)

    audio_buffer_value_label = Label.new()
    audio_buffer_value_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
    audio_buffer_value_label.add_theme_color_override("font_color", INK)
    audio_buffer_value_label.add_theme_font_size_override("font_size", 17)
    buffer_controls.add_child(audio_buffer_value_label)

    audio_buffer_detail_label = Label.new()
    audio_buffer_detail_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
    audio_buffer_detail_label.add_theme_color_override("font_color", MUTED)
    audio_buffer_detail_label.add_theme_font_size_override("font_size", 13)
    buffer_controls.add_child(audio_buffer_detail_label)

    audio_buffer_slider = HSlider.new()
    audio_buffer_slider.custom_minimum_size = Vector2(400, 54)
    audio_buffer_slider.min_value = 0.0
    audio_buffer_slider.max_value = float(AUDIO_BUFFER_BURSTS.size() - 1)
    audio_buffer_slider.step = 1.0
    audio_buffer_slider.value = _audio_buffer_index(audio_buffer_bursts)
    audio_buffer_slider.value_changed.connect(_on_audio_buffer_changed)
    buffer_controls.add_child(audio_buffer_slider)

    _refresh_audio_buffer_control()

    _show_settings_page("play")
    _refresh_keyboard_layout_buttons()

func _build_key_overlay() -> void:
    key_overlay_backdrop = ColorRect.new()
    key_overlay_backdrop.visible = false
    key_overlay_backdrop.z_index = 19
    key_overlay_backdrop.color = Color(0.0, 0.0, 0.0, 0.01)
    key_overlay_backdrop.mouse_filter = Control.MOUSE_FILTER_STOP
    key_overlay_backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    key_overlay_backdrop.gui_input.connect(_on_key_overlay_backdrop_input)
    add_child(key_overlay_backdrop)

    key_overlay = Panel.new()
    key_overlay.visible = false
    key_overlay.z_index = 20
    key_overlay.add_theme_stylebox_override("panel", _rounded_box(Color("#262930"), 20.0))
    add_child(key_overlay)
    key_overlay.visibility_changed.connect(func():
        if key_overlay_backdrop != null:
            key_overlay_backdrop.visible = key_overlay.visible)

    var content := VBoxContainer.new()
    content.name = "KeyContent"
    content.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    content.offset_left = 16.0
    content.offset_top = 16.0
    content.offset_right = -16.0
    content.offset_bottom = -16.0
    content.add_theme_constant_override("separation", 14)
    key_overlay.add_child(content)

    var header := HBoxContainer.new()
    header.custom_minimum_size.y = 44.0
    content.add_child(header)
    var title := Label.new()
    title.text = "KEY"
    title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
    title.add_theme_color_override("font_color", MUTED)
    title.add_theme_font_size_override("font_size", 13)
    header.add_child(title)
    var close_button := _make_small_button("X")
    close_button.custom_minimum_size = Vector2(46, 44)
    close_button.add_theme_font_size_override("font_size", 18)
    close_button.pressed.connect(_close_key_overlay)
    header.add_child(close_button)

    var family_center := HBoxContainer.new()
    family_center.custom_minimum_size.y = 48.0
    content.add_child(family_center)
    var family_left_spacer := Control.new()
    family_left_spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    family_center.add_child(family_left_spacer)
    key_family_button = _make_small_button("")
    key_family_button.custom_minimum_size = Vector2(164, 48)
    key_family_button.pressed.connect(_toggle_scale_family)
    family_center.add_child(key_family_button)
    var family_right_spacer := Control.new()
    family_right_spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    family_center.add_child(family_right_spacer)
    _refresh_key_family_button()

    var grid := GridContainer.new()
    grid.columns = 3
    grid.size_flags_vertical = Control.SIZE_EXPAND_FILL
    grid.add_theme_constant_override("h_separation", 8)
    grid.add_theme_constant_override("v_separation", 8)
    content.add_child(grid)
    for pitch_class in 12:
        var button := _make_small_button(KEY_NAMES[pitch_class])
        button.custom_minimum_size = Vector2(82, 44)
        button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
        button.pressed.connect(_select_tonic.bind(pitch_class))
        grid.add_child(button)

    clear_inversions_button = _make_small_button("CLEAR INVERSIONS")
    clear_inversions_button.custom_minimum_size.y = 48.0
    clear_inversions_button.pressed.connect(_clear_inversions)
    content.add_child(clear_inversions_button)

    inversion_button = _make_small_button("INVERSIONS")
    inversion_button.custom_minimum_size.y = 52.0
    inversion_button.pressed.connect(_begin_inversion_edit)
    content.add_child(inversion_button)

    inversion_actions_container = HBoxContainer.new()
    inversion_actions_container.custom_minimum_size.y = 52.0
    inversion_actions_container.add_theme_constant_override("separation", 10)
    content.add_child(inversion_actions_container)

    inversion_cancel_button = _make_small_button("×")
    inversion_cancel_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    inversion_cancel_button.add_theme_font_size_override("font_size", 26)
    inversion_cancel_button.add_theme_stylebox_override("normal", _rounded_box(Color("#B94B55"), 12.0))
    inversion_cancel_button.add_theme_stylebox_override("hover", _rounded_box(Color("#CC5862"), 12.0))
    inversion_cancel_button.pressed.connect(_cancel_inversion_edit)
    inversion_actions_container.add_child(inversion_cancel_button)

    inversion_confirm_button = _make_small_button("✓")
    inversion_confirm_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    inversion_confirm_button.add_theme_font_size_override("font_size", 24)
    inversion_confirm_button.add_theme_stylebox_override("normal", _rounded_box(Color("#55A873"), 12.0))
    inversion_confirm_button.add_theme_stylebox_override("hover", _rounded_box(Color("#63BA82"), 12.0))
    inversion_confirm_button.pressed.connect(_confirm_inversion_edit)
    inversion_actions_container.add_child(inversion_confirm_button)
    inversion_actions_container.visible = false

func _start_audio() -> void:
    if not ClassDB.class_exists("ChordSynthStream"):
        audio_status.text = "NATIVE AUDIO ADAPTER NOT BUILT"
        return
    synth = ClassDB.instantiate("ChordSynthStream")
    synth.set_sample_rate(AudioServer.get_mix_rate())
    synth.set_master_gain(pow(10.0, gain_db / 20.0))
    synth.set_tonic(tonic)
    synth.set_minor(minor)
    synth.set_octave(octave)
    if synth.has_method("set_chord_note_count"):
        synth.set_chord_note_count(chord_note_count)
    _apply_chord_humanize()
    if synth.has_method("set_max_voices"):
        synth.set_max_voices(max_voice_count)
    if synth.has_method("set_voice_leading"):
        synth.set_voice_leading(voice_leading)
    if synth.has_method("set_bpm"):
        synth.set_bpm(bpm)
    if synth.has_method("set_metronome_enabled"):
        synth.set_metronome_enabled(metronome_enabled)
    _apply_sound_patch()

    if synth.has_method("set_native_buffer_bursts"):
        synth.set_native_buffer_bursts(audio_buffer_bursts)
    if OS.get_name() == "Android" and synth.start_native_audio():
        active_audio_sample_rate = synth.native_sample_rate()
        active_audio_buffer_frames = synth.native_buffer_size_frames()
        _refresh_native_audio_status()
        _refresh_audio_buffer_control()
        return

    player = AudioStreamPlayer.new()
    player.stream = synth
    add_child(player)
    player.play()
    active_audio_sample_rate = int(AudioServer.get_mix_rate())
    active_audio_buffer_frames = 0
    audio_status.text = "48 KHZ · NATIVE C++"
    _refresh_audio_buffer_control()

func _layout() -> void:
    var margin := clampf(size.y * 0.035, 18.0, 30.0)
    var left_width := clampf(size.x * 0.32, 350.0, 470.0)
    var top_row_height := clampf(size.y * 0.13, 78.0, 96.0)
    var bpm_row_height := 40.0
    var row_gap := 8.0
    var top_height := margin + top_row_height + row_gap + bpm_row_height + row_gap
    var side_width := left_width - margin * 1.4
    var side_x := size.x - left_width + margin * 0.4 if left_handed else margin
    var workspace_x := margin if left_handed else left_width + margin
    var workspace_width := size.x - left_width - margin * 2.0

    info_panel.position = Vector2(side_x, margin)
    info_panel.size = Vector2(side_width, size.y * 0.34)
    color_selector.position = Vector2(side_x + 16.0, size.y * 0.355)
    color_selector.size = Vector2(side_width - 8.0, size.y * 0.49)
    if color_mode_row != null:
        color_mode_row.position = Vector2(side_x + 16.0, size.y * 0.86)
        color_mode_row.size = Vector2(
            side_width - 8.0, clampf(size.y * 0.075, 48.0, 58.0))

    top_controls.position = Vector2(workspace_x, margin)
    top_controls.size = Vector2(workspace_width, top_row_height)
    _layout_top_subcontrols.call_deferred()
    var performance_origin := Vector2(workspace_x, top_height)
    var performance_extent := Vector2(workspace_width, size.y - top_height - margin)
    if keyboard_layout == "standard":
        # Keep the compact keyboard in the right-thumb zone and reserve a
        # clear interaction strip between it and the opposite-hand color wheel.
        var compact_extent := performance_extent * 0.85
        var compact_offset := performance_extent - compact_extent
        performance.position = performance_origin + Vector2(
            0.0 if left_handed else compact_offset.x,
            compact_offset.y)
        performance.size = compact_extent
    elif keyboard_layout == "lover":
        var lover_extent := performance_extent * 1.10
        var lover_growth := lover_extent - performance_extent
        # Keep the off-screen heart pivot fixed to the playing corner while
        # scaling every proportion and touch region by exactly ten percent.
        performance.position = performance_origin - Vector2(
            0.0 if left_handed else lover_growth.x,
            lover_growth.y)
        performance.size = lover_extent
    else:
        performance.position = performance_origin
        performance.size = performance_extent

    key_overlay.position = Vector2(side_x, margin)
    key_overlay.size = Vector2(side_width, size.y - margin * 2.0)

func _layout_top_subcontrols() -> void:
    if top_controls == null or record_button == null:
        return
    var y := top_controls.position.y + top_controls.size.y + 8.0
    var pairs := [
        [record_button, bpm_row],
        [sound_button, sound_settings_button],
        [play_button, action_settings_button],
    ]
    for pair in pairs:
        var parent_button := pair[0] as Button
        var child_control := pair[1] as Control
        if parent_button == null or child_control == null:
            continue
        child_control.position = Vector2(top_controls.position.x + parent_button.position.x, y)
        child_control.size = Vector2(parent_button.size.x, 40.0)

func _on_pad_pressed(degree: int) -> void:
    _trigger_haptic(HAPTIC_KEY_DURATION_MS, 1.0)
    chord_press_order.erase(degree)
    chord_press_order.append(degree)
    last_degree = degree
    var name := _chord_name(degree)
    chord_label.text = name
    detail_label.text = _degree_detail(degree)
    if _is_arp_mode():
        _start_arp_degree(degree)
        return
    if _is_pattern_mode():
        _start_pattern_degree(degree)
        return
    if synth != null:
        if single_chord and single_chord_degree > 0 and single_chord_degree != degree:
            synth.chord_off(single_chord_degree)
            _record_performance_event("chord_off", {"degree": single_chord_degree})
        synth.chord_on(degree, current_color, 0.85, _inversion_for_degree(degree))
        _record_chord_event("chord_on", degree, current_color, _inversion_for_degree(degree))
    if single_chord:
        single_chord_degree = degree

func _on_pad_released(degree: int) -> void:
    chord_press_order.erase(degree)
    if _is_arp_mode():
        _release_arp_degree(degree)
        return
    if _is_pattern_mode():
        _release_pattern_degree(degree)
        return
    if not single_chord:
        if synth != null:
            synth.chord_off(degree)
            _record_performance_event("chord_off", {"degree": degree})
        return
    if degree != single_chord_degree:
        return
    if synth != null and not _is_arp_mode():
        synth.chord_off(degree)
        _record_performance_event("chord_off", {"degree": degree})
    single_chord_degree = 0
    if not chord_press_order.is_empty():
        var resumed_degree: int = chord_press_order.back()
        if synth != null:
            synth.chord_on(resumed_degree, current_color, 0.85, _inversion_for_degree(resumed_degree))
            _record_chord_event("chord_on", resumed_degree, current_color, _inversion_for_degree(resumed_degree))
        single_chord_degree = resumed_degree
        last_degree = resumed_degree
        chord_label.text = _chord_name(resumed_degree)
        detail_label.text = _degree_detail(resumed_degree)

func _on_color_selected(color_index: int) -> void:
    current_color = color_index
    _record_performance_event("color", {"color": current_color, "bank": color_bank})
    _trigger_haptic(HAPTIC_COLOR_DURATION_MS, 0.72)
    _refresh_harmony_labels()
    var held_degrees := performance.get_pressed_degrees()
    var strum_degrees := performance.get_strum_pressed_degrees()
    _retarget_strum_color(strum_degrees)
    if synth != null and not _is_arp_mode():
        if single_chord:
            if single_chord_degree > 0 and not strum_degrees.has(single_chord_degree):
                if synth.has_method("chord_morph"):
                    synth.chord_morph(single_chord_degree, current_color, 0.85, _inversion_for_degree(single_chord_degree))
                else:
                    synth.chord_on(single_chord_degree, current_color, 0.85, _inversion_for_degree(single_chord_degree))
                _record_chord_event("chord_morph", single_chord_degree, current_color, _inversion_for_degree(single_chord_degree))
        else:
            for degree in held_degrees:
                if synth.has_method("chord_morph"):
                    synth.chord_morph(degree, current_color, 0.85, _inversion_for_degree(degree))
                else:
                    synth.chord_on(degree, current_color, 0.85, _inversion_for_degree(degree))
                _record_chord_event("chord_morph", degree, current_color, _inversion_for_degree(degree))
    var display_degrees := held_degrees + strum_degrees
    if not display_degrees.is_empty():
        var display_degree: int = last_degree if display_degrees.has(last_degree) else display_degrees.back()
        chord_label.text = _chord_name(display_degree)
        detail_label.text = _degree_detail(display_degree)

func _toggle_color_bank(bank: int) -> void:
    color_bank = 0 if color_bank == bank else clampi(bank, 1, 2)
    if color_selector != null:
        color_selector.set_color_bank(color_bank)
    _refresh_color_bank_buttons()
    _save_settings()

func _refresh_color_bank_buttons() -> void:
    if extended_color_button != null:
        _style_color_bank_button(extended_color_button, color_bank == 1)
    if chromatic_color_button != null:
        _style_color_bank_button(chromatic_color_button, color_bank == 2)

func _style_color_bank_button(button: Button, active: bool) -> void:
    var fill := ACCENT if active else Color("#343840")
    var hover := ACCENT.lightened(0.05) if active else Color("#40444D")
    var text_color := Color("#17191D") if active else INK
    button.add_theme_stylebox_override("normal", _rounded_box(fill, 27.0))
    button.add_theme_stylebox_override("hover", _rounded_box(hover, 27.0))
    button.add_theme_stylebox_override("pressed", _rounded_box(fill, 27.0))
    button.add_theme_color_override("font_color", text_color)
    button.add_theme_color_override("font_hover_color", text_color)
    button.add_theme_color_override("font_pressed_color", text_color)

func _retarget_strum_color(strum_degrees: Array[int]) -> void:
    if strum_degrees.is_empty():
        return
    # Pending strings adopt the new chord color before they reach the audio
    # thread, preserving their relative string indices.
    for queue_index in range(strum_event_queue.size()):
        var queued: Dictionary = strum_event_queue[queue_index]
        if str(queued.get("type", "")) == "note" and strum_degrees.has(int(queued.get("degree", 0))):
            queued["color"] = current_color
            strum_event_queue[queue_index] = queued
    # Replace every string that is sounding now with the same relative string
    # from the newly selected chord. Never route this through chord_morph(),
    # which intentionally promotes partial chords into full chord playback.
    for degree in strum_degrees:
        if not strum_active_strings.has(degree):
            continue
        var active_for_degree: Dictionary = strum_active_strings[degree]
        var active_indices: Array = active_for_degree.keys()
        active_indices.sort()
        active_indices.reverse()
        for note_index_variant in active_indices:
            var active: Dictionary = active_for_degree[note_index_variant]
            strum_event_queue.push_front({
                "type": "note",
                "degree": degree,
                "note_index": int(active["note_index"]),
                "string_count": int(active["string_count"]),
                "tone_offset": float(active.get("tone_offset", strum_tone_offset)),
                "color": current_color,
                "velocity": float(active.get("velocity", 0.85)),
                "polyphonic": strum_polyphonic,
                "inversion": _inversion_for_degree(degree),
            })

func _on_pad_strummed(degree: int, position: float, velocity: float) -> void:
    if synth == null or not synth.has_method("chord_strum_note"):
        return
    var note_index := clampi(
        int(round(clampf(position, 0.0, 1.0) * float(strum_note_count - 1))),
        0,
        strum_note_count - 1)
    if int(strum_last_notes.get(degree, -1)) == note_index:
        return
    strum_last_notes[degree] = note_index
    strum_event_queue.append({
        "type": "note",
        "degree": degree,
        "note_index": note_index,
        "string_count": strum_note_count,
        "tone_offset": strum_tone_offset,
        "color": current_color,
        "velocity": velocity,
        "polyphonic": strum_polyphonic,
        "inversion": _inversion_for_degree(degree),
    })

func _on_pad_strum_released(degree: int) -> void:
    strum_last_notes.erase(degree)
    strum_event_queue.append({"type": "off", "degree": degree})

func _drain_strum_event() -> void:
    if strum_event_queue.is_empty() or synth == null:
        return
    var event: Dictionary = strum_event_queue.pop_front()
    var degree := int(event.get("degree", 0))
    if str(event.get("type", "")) == "off":
        synth.chord_off(degree)
        _record_performance_event("chord_off", {"degree": degree})
        strum_active_strings.erase(degree)
        if single_chord_degree == degree:
            single_chord_degree = 0
        return

    if single_chord and single_chord_degree > 0 and single_chord_degree != degree:
        synth.chord_off(single_chord_degree)
        strum_last_notes.erase(single_chord_degree)
        strum_active_strings.erase(single_chord_degree)
    var played: bool = bool(synth.chord_strum_note(
        degree,
        int(event["note_index"]),
        int(event["color"]),
        float(event["velocity"]),
        int(event.get("inversion", 0)),
        int(event["string_count"]),
        float(event.get("tone_offset", 0.5)),
        bool(event.get("polyphonic", false))))
    if not played:
        return
    var midi_note := -1
    if synth.has_method("strum_chord_notes"):
        var strum_notes := Array(synth.strum_chord_notes(
            degree, int(event["color"]), int(event.get("inversion", 0)),
            int(event["string_count"]), float(event.get("tone_offset", 0.5))))
        var played_index := int(event["note_index"])
        if played_index >= 0 and played_index < strum_notes.size():
            midi_note = int(strum_notes[played_index])
    _record_performance_event("strum_note", {
        "degree": degree, "note_index": int(event["note_index"]),
        "string_count": int(event["string_count"]), "tone_offset": float(event.get("tone_offset", 0.5)),
        "color": int(event["color"]), "velocity": float(event["velocity"]),
        "polyphonic": bool(event.get("polyphonic", false)), "inversion": int(event.get("inversion", 0)),
        "midi_note": midi_note, "chord_name": _chord_name(degree),
    })
    # Only the newest string remains held. In Poly, older strings continue as
    # native release tails, so they must not be re-armed by later color moves.
    var active_for_degree: Dictionary = {}
    active_for_degree[int(event["note_index"])] = {
        "note_index": int(event["note_index"]),
        "string_count": int(event["string_count"]),
        "tone_offset": float(event.get("tone_offset", 0.5)),
        "velocity": float(event["velocity"]),
        "inversion": int(event.get("inversion", 0)),
    }
    strum_active_strings[degree] = active_for_degree
    _trigger_haptic(HAPTIC_STRUM_DURATION_MS, 0.52)
    if single_chord:
        single_chord_degree = degree
    last_degree = degree
    chord_label.text = _chord_name(degree)
    detail_label.text = _degree_detail(degree)

func _toggle_recording() -> void:
    if synth == null:
        return
    if synth.is_recording():
        _finish_recording(true)
    else:
        _start_recording()

func _on_record_button_down() -> void:
    record_hold_opened = false
    if synth != null and not synth.is_recording() and not playback_visualizing:
        record_hold_timer.start()

func _on_record_button_up() -> void:
    record_hold_timer.stop()

func _on_record_button_pressed() -> void:
    if playback_visualizing:
        record_hold_timer.stop()
        record_hold_opened = false
        _stop_recording_playback()
        return
    if record_hold_opened:
        record_hold_opened = false
        return
    _toggle_recording()

func _on_record_hold_timeout() -> void:
    if synth != null and not synth.is_recording() and not playback_visualizing:
        record_hold_opened = true
        _open_recordings_screen()

func _refresh_record_button() -> void:
    if record_button == null:
        return
    var is_capturing: bool = synth != null and bool(synth.is_recording())
    var is_player_piano: bool = playback_visualizing and not playback_recording_id.is_empty()
    if is_player_piano:
        record_button.text = "STOP"
    elif not is_capturing:
        record_button.text = "REC"
    if is_capturing or is_player_piano:
        record_button.add_theme_stylebox_override("normal", _rounded_box(ACCENT, 27.0))
        record_button.add_theme_color_override("font_color", Color("#17191D"))
    else:
        record_button.add_theme_stylebox_override("normal", _rounded_box(PANEL, 27.0))
        record_button.add_theme_color_override("font_color", INK)

func _start_recording() -> void:
    _stop_recording_playback()
    DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(RECORDINGS_DIRECTORY))
    var unix_time := int(Time.get_unix_time_from_system())
    active_recording_id = "%d-%d" % [unix_time, Time.get_ticks_msec() % 100000]
    recording_filename = "Take %s" % Time.get_datetime_string_from_system(false, true).replace("T", " ")
    last_recording_path = "%s/%s.wav" % [RECORDINGS_DIRECTORY, active_recording_id]
    recording_events.clear()
    recording_chords.clear()
    active_recording_initial_state = {
        "tonic": tonic, "minor": minor, "octave": octave, "bpm": bpm,
        "chord_note_count": chord_note_count,
        "color": current_color, "color_bank": color_bank,
        "degree_inversions": degree_inversions.duplicate(true),
        "sound_name": current_sound_name,
        "key_name": KEY_NAMES[tonic] + ("m" if minor else ""),
        "created_unix": unix_time,
        "created_text": Time.get_datetime_string_from_system(false, true).replace("T", " "),
    }
    if synth.start_recording(last_recording_path):
        recording_started_msec = Time.get_ticks_msec()
        record_button.text = "STOP  00:00"
        _refresh_record_button()
        audio_status.text = "RECORDING · SAVING INTERNALLY"
    else:
        active_recording_id = ""
        audio_status.text = "RECORDING COULD NOT START"

func _finish_recording(show_status: bool) -> void:
    if synth == null or not synth.is_recording():
        return
    _record_performance_event("all_off")
    var duration_ms := clampi(Time.get_ticks_msec() - recording_started_msec, 0, MAX_RECORDING_MSEC)
    var saved: bool = bool(synth.stop_recording())
    _refresh_record_button()
    if not saved:
        audio_status.text = "RECORDING COULD NOT BE SAVED"
        return
    var take := {
        "schema_version": RECORDING_SCHEMA_VERSION,
        "id": active_recording_id,
        "name": recording_filename,
        "created_unix": int(active_recording_initial_state.get("created_unix", Time.get_unix_time_from_system())),
        "created_text": str(active_recording_initial_state.get("created_text", "")),
        "duration_ms": duration_ms,
        "wav_path": last_recording_path,
        "events": recording_events.duplicate(true),
        "chords": recording_chords.duplicate(),
        "tonic": int(active_recording_initial_state.get("tonic", tonic)),
        "minor": bool(active_recording_initial_state.get("minor", minor)),
        "octave": int(active_recording_initial_state.get("octave", octave)),
        "bpm": int(active_recording_initial_state.get("bpm", bpm)),
        "chord_note_count": int(active_recording_initial_state.get("chord_note_count", chord_note_count)),
        "color": int(active_recording_initial_state.get("color", current_color)),
        "color_bank": int(active_recording_initial_state.get("color_bank", color_bank)),
        "degree_inversions": (active_recording_initial_state.get(
            "degree_inversions", degree_inversions) as Dictionary).duplicate(true),
        "sound_name": str(active_recording_initial_state.get("sound_name", current_sound_name)),
        "key_name": str(active_recording_initial_state.get("key_name", KEY_NAMES[tonic] + ("m" if minor else ""))),
    }
    recordings.push_front(take)
    _save_recording_metadata(take)
    _rebuild_recordings_list()
    var dropped: int = synth.recording_dropped_frame_count()
    audio_status.text = "WAV READY%s" % (" · %d DROPPED FRAMES" % dropped if dropped > 0 else "")
    if show_status:
        audio_status.text = "TAKE SAVED INTERNALLY%s" % (" · %d DROPPED FRAMES" % dropped if dropped > 0 else "")
    active_recording_id = ""
    recording_events.clear()
    recording_chords.clear()

func _confirm_export() -> void:
    export_prompt.visible = false
    if not recordings.is_empty():
        _open_recording_export(str(recordings[0].get("id", "")))

func _decline_export() -> void:
    export_prompt.visible = false
    audio_status.text = "WAV KEPT · NOT EXPORTED"

func _legacy_export_recording(destination: String) -> void:
    if not destination.to_lower().ends_with(".wav"):
        destination += ".wav"
    var source := FileAccess.open(last_recording_path, FileAccess.READ)
    if source == null:
        audio_status.text = "WAV EXPORT FAILED · SOURCE"
        return
    var target := FileAccess.open(destination, FileAccess.WRITE)
    if target == null:
        audio_status.text = "WAV EXPORT FAILED · DESTINATION"
        return
    target.store_buffer(source.get_buffer(source.get_length()))
    target.close()
    source.close()
    audio_status.text = "WAV EXPORTED · %s" % destination.get_file()

func _on_export_canceled() -> void:
    audio_status.text = "WAV KEPT · TAP REC FOR A NEW TAKE"

func _export_recording(destination: String) -> void:
    var take := _recording_by_id(selected_recording_id)
    if take.is_empty():
        audio_status.text = "EXPORT FAILED · RECORDING MISSING"
        return
    if selected_export_format == "midi":
        if not destination.to_lower().ends_with(".mid"):
            destination += ".mid"
        audio_status.text = "MIDI EXPORTED · %s" % destination.get_file() if _write_midi_file(destination, take) else "MIDI EXPORT FAILED"
        return
    if not destination.to_lower().ends_with(".wav"):
        destination += ".wav"
    audio_status.text = "WAV EXPORTED · %s" % destination.get_file() if _copy_file(str(take.get("wav_path", "")), destination) else "WAV EXPORT FAILED"

func _load_recordings() -> void:
    recordings.clear()
    DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(RECORDINGS_DIRECTORY))
    var referenced_wavs: Dictionary = {}
    for file_name in DirAccess.get_files_at(RECORDINGS_DIRECTORY):
        if not file_name.ends_with(".json"):
            continue
        var file := FileAccess.open("%s/%s" % [RECORDINGS_DIRECTORY, file_name], FileAccess.READ)
        if file == null:
            continue
        var parsed: Variant = JSON.parse_string(file.get_as_text())
        file.close()
        if parsed is Dictionary:
            var take := parsed as Dictionary
            if not take.has("id") or str(take["id"]).is_empty():
                take["id"] = file_name.get_basename()
            var normalized_events := _normalized_recording_events(take)
            take["events"] = normalized_events
            var resolved_wav := _resolve_recording_wav_path(take, file_name)
            if not resolved_wav.is_empty():
                take["wav_path"] = resolved_wav
                referenced_wavs[resolved_wav] = true
            # Event-based player-piano takes remain valuable even if an app
            # update moved or removed their rendered WAV. Older builds were
            # incorrectly dropping the entire row in that situation.
            if not normalized_events.is_empty() or not resolved_wav.is_empty():
                if int(take.get("duration_ms", 0)) <= 0 and not resolved_wav.is_empty():
                    take["duration_ms"] = _wav_duration_ms(resolved_wav)
                recordings.append(take)
                if take.has("source_wav_path") and FileAccess.file_exists(str(take["source_wav_path"])):
                    referenced_wavs[str(take["source_wav_path"])] = true
    # The earliest recorder wrote only current.wav, before the JSON timeline
    # library existed. Recover any such orphaned WAV instead of leaving it
    # permanently invisible to its owner.
    for file_name in DirAccess.get_files_at(RECORDINGS_DIRECTORY):
        if not file_name.to_lower().ends_with(".wav"):
            continue
        var wav_path := "%s/%s" % [RECORDINGS_DIRECTORY, file_name]
        if referenced_wavs.has(wav_path):
            continue
        var playable_path := _ensure_playable_wav(wav_path)
        if playable_path.is_empty():
            continue
        var modified := int(FileAccess.get_modified_time(wav_path))
        var created_text := Time.get_datetime_string_from_unix_time(modified, true).replace("T", " ")
        var legacy_take := {
            "schema_version": 0,
            "id": "legacy-%s" % file_name.get_basename().validate_filename(),
            "name": "Legacy Recording",
            "created_unix": modified,
            "created_text": created_text,
            "duration_ms": _wav_duration_ms(playable_path),
            "wav_path": playable_path,
            "source_wav_path": wav_path,
            "events": [],
            "chords": [],
            "tonic": 0,
            "minor": false,
            "octave": 4,
            "bpm": 120,
            "sound_name": "Original Audio",
            "key_name": "Unknown",
        }
        recordings.append(legacy_take)
        _save_recording_metadata(legacy_take)
    recordings.sort_custom(func(a: Dictionary, b: Dictionary):
        return int(a.get("created_unix", 0)) > int(b.get("created_unix", 0)))

func _resolve_recording_wav_path(take: Dictionary, metadata_file_name := "") -> String:
    var candidates: Array[String] = []
    for key in ["wav_path", "source_wav_path"]:
        var stored := str(take.get(key, ""))
        if stored.is_empty():
            continue
        candidates.append(stored)
        candidates.append("%s/%s" % [RECORDINGS_DIRECTORY, stored.get_file()])
    var take_id := str(take.get("id", ""))
    if not take_id.is_empty():
        candidates.append("%s/%s.wav" % [RECORDINGS_DIRECTORY, take_id])
    if not metadata_file_name.is_empty():
        candidates.append("%s/%s.wav" % [RECORDINGS_DIRECTORY, metadata_file_name.get_basename()])
    for candidate in candidates:
        if not candidate.is_empty() and FileAccess.file_exists(candidate):
            return candidate
    return ""

func _recording_has_timeline(take: Dictionary) -> bool:
    return not _normalized_recording_events(take).is_empty()

func _normalized_recording_events(take: Dictionary) -> Array[Dictionary]:
    var normalized: Array[Dictionary] = []
    var raw_events: Variant = take.get("events", [])
    if not raw_events is Array:
        return normalized
    var inversion_state: Dictionary = {}
    var stored_inversions: Variant = take.get("degree_inversions", {})
    if stored_inversions is Dictionary:
        for degree in range(1, 8):
            inversion_state[degree] = clampi(int((stored_inversions as Dictionary).get(
                degree, (stored_inversions as Dictionary).get(str(degree), 0))), -2, 2)
    var sequence := 0
    for raw_event in raw_events as Array:
        if not raw_event is Dictionary:
            continue
        var event := (raw_event as Dictionary).duplicate(true)
        var event_type := str(event.get("type", event.get("event", event.get("action", "")))).to_lower()
        match event_type:
            "note_on", "chord": event_type = "chord_on"
            "note_off", "release": event_type = "chord_off"
            "morph": event_type = "chord_morph"
            "strum": event_type = "strum_note"
            "colour", "color_change": event_type = "color"
        if event_type not in ["chord_on", "chord_morph", "strum_note", "chord_off",
                "all_off", "tempo", "harmony", "color"]:
            continue
        event["type"] = event_type
        event["time_ms"] = clampi(int(event.get("time_ms", event.get(
            "timestamp_ms", event.get("time", event.get("at_ms", 0))))), 0, MAX_RECORDING_MSEC)
        if event_type in ["chord_on", "chord_morph", "strum_note", "chord_off"]:
            var degree := clampi(int(event.get("degree", event.get("pad", 0))), 0, 7)
            if degree <= 0:
                continue
            event["degree"] = degree
            if event.has("color_index") and not event.has("color"):
                event["color"] = int(event["color_index"])
            if event.has("inversion_delta"):
                inversion_state[degree] = clampi(int(inversion_state.get(degree, 0)) +
                    int(event["inversion_delta"]), -2, 2)
            elif event.has("inversion"):
                # Every modern recording stores an absolute inversion. Keep it
                # independent from the user's live inversion table during replay.
                inversion_state[degree] = clampi(int(event["inversion"]), -2, 2)
            event["inversion"] = int(inversion_state.get(degree, 0))
        elif event_type == "color":
            event["color"] = clampi(int(event.get("color", event.get("color_index", 0))), 0, 24)
        event["_sequence"] = sequence
        sequence += 1
        normalized.append(event)
    normalized.sort_custom(func(a: Dictionary, b: Dictionary):
        var time_a := int(a.get("time_ms", 0))
        var time_b := int(b.get("time_ms", 0))
        return time_a < time_b or (time_a == time_b and int(a.get("_sequence", 0)) < int(b.get("_sequence", 0))))
    var latest_event_ms := 0
    var has_note_start := false
    for event in normalized:
        latest_event_ms = maxi(latest_event_ms, int(event.get("time_ms", 0)))
        has_note_start = has_note_start or str(event.get("type", "")) in [
            "chord_on", "chord_morph", "strum_note"]
    if has_note_start and latest_event_ms == 0:
        # A few early metadata files retained event order but lost sub-second
        # timestamps. Give their releases a small deterministic delay so an
        # event-only recovery cannot enqueue note-on and all-off in one audio
        # callback and produce silence.
        var legacy_release_ms := maxi(250, clampi(
            int(take.get("duration_ms", 0)), 0, MAX_RECORDING_MSEC))
        for event in normalized:
            if str(event.get("type", "")) in ["chord_off", "all_off"]:
                event["time_ms"] = legacy_release_ms
        normalized.sort_custom(func(a: Dictionary, b: Dictionary):
            var time_a := int(a.get("time_ms", 0))
            var time_b := int(b.get("time_ms", 0))
            return time_a < time_b or (time_a == time_b and \
                int(a.get("_sequence", 0)) < int(b.get("_sequence", 0))))
    for event in normalized:
        event.erase("_sequence")
    return normalized

func _load_recording_wav(path: String) -> AudioStreamWAV:
    var playable_path := _ensure_playable_wav(path)
    if playable_path.is_empty():
        return null
    return AudioStreamWAV.load_from_file(ProjectSettings.globalize_path(playable_path))

func _ensure_playable_wav(path: String) -> String:
    if path.is_empty() or not FileAccess.file_exists(path):
        return ""
    var source := FileAccess.open(path, FileAccess.READ)
    if source == null or source.get_length() < 44:
        return ""
    var riff := source.get_buffer(4).get_string_from_ascii()
    source.seek(8)
    var wave := source.get_buffer(4).get_string_from_ascii()
    source.seek(12)
    var format_chunk := source.get_buffer(4).get_string_from_ascii()
    source.seek(20)
    var audio_format := source.get_16()
    var channels := source.get_16()
    var sample_rate := source.get_32()
    source.seek(34)
    var bits_per_sample := source.get_16()
    var data_chunk := source.get_buffer(4).get_string_from_ascii()
    var declared_data_size := source.get_32()
    var available_data_size := source.get_length() - 44
    var standard_pcm := riff == "RIFF" and wave == "WAVE" and format_chunk == "fmt " and \
        data_chunk == "data" and audio_format == 1 and channels in [1, 2] and \
        sample_rate >= 8000 and sample_rate <= 192000 and bits_per_sample in [8, 16, 24, 32]
    if not standard_pcm:
        source.close()
        return ""
    if declared_data_size > 0 and declared_data_size <= available_data_size:
        source.close()
        return path
    if available_data_size <= 0:
        source.close()
        return ""

    # Early builds could be interrupted before their RIFF/data sizes were
    # finalized. Their PCM payload is still valid, so write a repaired sibling
    # and retain the untouched source as a safety copy.
    var recovered_path := "%s/recovered-%s" % [path.get_base_dir(), path.get_file()]
    if FileAccess.file_exists(recovered_path):
        source.close()
        return recovered_path
    var bytes_per_frame := channels * bits_per_sample / 8
    var repaired_data_size := int(available_data_size / bytes_per_frame) * bytes_per_frame
    source.seek(44)
    var pcm := source.get_buffer(repaired_data_size)
    source.close()
    var target := FileAccess.open(recovered_path, FileAccess.WRITE)
    if target == null:
        return ""
    target.store_buffer("RIFF".to_ascii_buffer())
    target.store_32(36 + repaired_data_size)
    target.store_buffer("WAVE".to_ascii_buffer())
    target.store_buffer("fmt ".to_ascii_buffer())
    target.store_32(16)
    target.store_16(1)
    target.store_16(channels)
    target.store_32(sample_rate)
    target.store_32(sample_rate * bytes_per_frame)
    target.store_16(bytes_per_frame)
    target.store_16(bits_per_sample)
    target.store_buffer("data".to_ascii_buffer())
    target.store_32(repaired_data_size)
    target.store_buffer(pcm)
    target.close()
    return recovered_path

func _wav_duration_ms(path: String) -> int:
    var wav := _load_recording_wav(path)
    if wav == null:
        return 0
    return maxi(0, int(round(wav.get_length() * 1000.0)))

func _save_recording_metadata(take: Dictionary) -> bool:
    var take_id := str(take.get("id", ""))
    if take_id.is_empty():
        return false
    var file := FileAccess.open("%s/%s.json" % [RECORDINGS_DIRECTORY, take_id], FileAccess.WRITE)
    if file == null:
        return false
    file.store_string(JSON.stringify(take))
    file.close()
    return true

func _recording_by_id(take_id: String) -> Dictionary:
    for take in recordings:
        if str(take.get("id", "")) == take_id:
            return take
    return {}

func _recording_index_by_id(take_id: String) -> int:
    for index in recordings.size():
        if str(recordings[index].get("id", "")) == take_id:
            return index
    return -1

func _record_performance_event(event_type: String, values: Dictionary = {}) -> void:
    if synth == null or not synth.has_method("is_recording") or not synth.is_recording():
        return
    var event := values.duplicate(true)
    event["type"] = event_type
    event["time_ms"] = clampi(Time.get_ticks_msec() - recording_started_msec, 0, MAX_RECORDING_MSEC)
    recording_events.append(event)
    var chord_name := str(event.get("chord_name", ""))
    if not chord_name.is_empty() and not recording_chords.has(chord_name):
        recording_chords.append(chord_name)

func _record_chord_event(event_type: String, degree: int, color: int, inversion: int, velocity := 0.85) -> void:
    var notes: Array = []
    if synth != null and synth.has_method("chord_notes"):
        notes = Array(synth.chord_notes(degree, color, inversion))
    _record_performance_event(event_type, {
        "degree": degree, "color": color, "inversion": inversion,
        "velocity": velocity, "notes": notes, "chord_name": _chord_name(degree),
    })

func _open_recordings_screen() -> void:
    _release_all_performance()
    key_overlay.visible = false
    settings_screen.visible = false
    sound_designer.visible = false
    chord_settings_screen.visible = false
    strum_settings_screen.visible = false
    arp_settings_screen.visible = false
    recording_export_overlay.visible = false
    recording_rename_overlay.visible = false
    recording_delete_overlay.visible = false
    _rebuild_recordings_list()
    recordings_screen.visible = true

func _close_recordings_screen() -> void:
    _stop_recording_playback()
    recording_export_overlay.visible = false
    recording_rename_overlay.visible = false
    recording_delete_overlay.visible = false
    recordings_screen.visible = false

func _open_recording_export(take_id: String) -> void:
    if _recording_by_id(take_id).is_empty():
        return
    selected_recording_id = take_id
    recording_export_overlay.visible = true

func _choose_recording_export_format(format_name: String) -> void:
    var take := _recording_by_id(selected_recording_id)
    if take.is_empty():
        return
    selected_export_format = "midi" if format_name == "midi" else "wav"
    recording_export_overlay.visible = false
    var safe_name := _default_recording_export_name(take)
    if safe_name.is_empty():
        safe_name = "Take"
    if selected_export_format == "midi":
        export_dialog.title = "Export MIDI recording"
        export_dialog.filters = PackedStringArray(["*.mid;MIDI File;audio/midi"])
        export_dialog.current_file = safe_name + ".mid"
    else:
        export_dialog.title = "Export WAV recording"
        export_dialog.filters = PackedStringArray(["*.wav;WAV Audio;audio/wav"])
        export_dialog.current_file = safe_name + ".wav"
    export_dialog.popup_centered_ratio(0.72)

func _default_recording_export_name(take: Dictionary) -> String:
    var sound_token := str(take.get("sound_name", "Sound")).strip_edges().replace(" ", "-")
    var fallback_tonic := clampi(int(take.get("tonic", 0)), 0, 11)
    var fallback_key: String = KEY_NAMES[fallback_tonic] + ("m" if bool(take.get("minor", false)) else "")
    var key_token := str(take.get("key_name", fallback_key)).strip_edges().replace(" ", "-")
    var tempo_token := "%dBPM" % clampi(int(take.get("bpm", 120)), MIN_BPM, MAX_BPM)
    var date_token := str(take.get("created_text", "Recording")).strip_edges().replace("T", "_").replace(" ", "_").replace(":", "-")
    var result := "%s_%s_%s_%s" % [sound_token, key_token, tempo_token, date_token]
    result = result.validate_filename()
    return result if not result.is_empty() else "Chord-Lover-Recording"

func _open_recording_rename(take_id: String) -> void:
    var take := _recording_by_id(take_id)
    if take.is_empty():
        return
    selected_recording_id = take_id
    recording_rename_field.text = str(take.get("name", "Untitled Take"))
    recording_rename_field.select_all()
    recording_rename_overlay.visible = true
    recording_rename_field.grab_focus()

func _confirm_recording_rename() -> void:
    var index := _recording_index_by_id(selected_recording_id)
    if index < 0:
        recording_rename_overlay.visible = false
        return
    var safe_name := recording_rename_field.text.strip_edges()
    if safe_name.is_empty():
        safe_name = "Untitled Take"
    recordings[index]["name"] = safe_name.left(48)
    _save_recording_metadata(recordings[index])
    recording_rename_overlay.visible = false
    _rebuild_recordings_list()

func _open_recording_delete(take_id: String) -> void:
    if _recording_by_id(take_id).is_empty():
        return
    selected_recording_id = take_id
    recording_delete_overlay.visible = true

func _confirm_recording_delete() -> void:
    var take_index := _recording_index_by_id(selected_recording_id)
    if take_index < 0:
        recording_delete_overlay.visible = false
        selected_recording_id = ""
        return
    var take := recordings[take_index].duplicate(true)
    var take_id := str(take.get("id", ""))
    if playback_recording_id == take_id:
        _stop_recording_playback()

    var audio_paths: Dictionary = {}
    for path_key in ["wav_path", "source_wav_path"]:
        var stored_path := str(take.get(path_key, ""))
        if not stored_path.is_empty():
            audio_paths[stored_path] = true
            var recovered_path := "%s/recovered-%s" % [
                stored_path.get_base_dir(), stored_path.get_file()]
            audio_paths[recovered_path] = true
    if not take_id.is_empty():
        audio_paths["%s/%s.wav" % [RECORDINGS_DIRECTORY, take_id]] = true

    var delete_succeeded := true
    for path_variant in audio_paths.keys():
        var path := str(path_variant)
        if not _is_recording_library_path(path) or \
                _recording_path_referenced_elsewhere(path, take_id) or \
                not FileAccess.file_exists(path):
            continue
        delete_succeeded = delete_succeeded and \
            DirAccess.remove_absolute(ProjectSettings.globalize_path(path)) == OK
    if not delete_succeeded:
        recording_delete_overlay.visible = false
        audio_status.text = "RECORDING COULD NOT BE DELETED"
        return

    var metadata_path := "%s/%s.json" % [RECORDINGS_DIRECTORY, take_id]
    if FileAccess.file_exists(metadata_path) and _is_recording_library_path(metadata_path):
        if DirAccess.remove_absolute(ProjectSettings.globalize_path(metadata_path)) != OK:
            recording_delete_overlay.visible = false
            audio_status.text = "RECORDING COULD NOT BE DELETED"
            return
    take_index = _recording_index_by_id(take_id)
    if take_index >= 0:
        recordings.remove_at(take_index)
    recording_delete_overlay.visible = false
    selected_recording_id = ""
    _rebuild_recordings_list()
    audio_status.text = "RECORDING DELETED"

func _is_recording_library_path(path: String) -> bool:
    if path.is_empty():
        return false
    var root_path := ProjectSettings.globalize_path(RECORDINGS_DIRECTORY).simplify_path()
    var absolute_path := ProjectSettings.globalize_path(path).simplify_path()
    return absolute_path.begins_with(root_path + "/") or \
        absolute_path.begins_with(root_path + "\\")

func _recording_path_referenced_elsewhere(path: String, deleting_take_id: String) -> bool:
    var absolute_path := ProjectSettings.globalize_path(path).simplify_path()
    for other_take in recordings:
        if str(other_take.get("id", "")) == deleting_take_id:
            continue
        for path_key in ["wav_path", "source_wav_path"]:
            var other_path := str(other_take.get(path_key, ""))
            if not other_path.is_empty() and \
                    ProjectSettings.globalize_path(other_path).simplify_path() == absolute_path:
                return true
    return false

func _toggle_recording_playback(take_id: String) -> void:
    if playback_recording_id == take_id:
        _stop_recording_playback()
        return
    _start_recording_playback(take_id)

func _start_recording_playback(take_id: String) -> void:
    var take := _recording_by_id(take_id)
    if take.is_empty() or synth == null or synth.is_recording():
        return
    _stop_recording_playback()
    _release_all_performance()
    playback_restore_state = {"tonic": tonic, "minor": minor, "octave": octave, "bpm": bpm,
        "chord_note_count": chord_note_count, "color": current_color, "color_bank": color_bank}
    var normalized_events := _normalized_recording_events(take)
    var resolved_wav := _resolve_recording_wav_path(take)
    var recorded_wav := _load_recording_wav(resolved_wav)
    if recorded_wav != null and recording_wav_player != null:
        # The rendered WAV is the authoritative sound of a take. Re-synthesizing
        # an incomplete legacy timeline can collapse every note-on/off into one
        # frame and appear to play while producing silence. Keep the timeline in
        # parallel so it can still animate the player-piano view.
        # On Android the low-latency Oboe stream and Godot's WAV player should
        # not compete for the device. Pause Oboe for the take, then restart it
        # with a retry after the WAV stream has fully released the route.
        if OS.get_name() == "Android" and synth.has_method("stop_native_audio") and \
                synth.has_method("is_native_audio_running") and bool(synth.is_native_audio_running()):
            synth.stop_native_audio()
            playback_paused_native_audio = true
        recording_wav_player.stream = recorded_wav
        recording_wav_player.play()
        playback_uses_wav = true
        playback_events = normalized_events.duplicate(true)
        playback_event_index = 0
        playback_started_msec = Time.get_ticks_msec()
        playback_duration_msec = maxi(
            int(round(recorded_wav.get_length() * 1000.0)),
            _recording_timeline_duration_ms(take, normalized_events))
        playback_recording_id = take_id
        _rebuild_recordings_list()
        return
    if normalized_events.is_empty():
        audio_status.text = "RECORDING AUDIO IS UNAVAILABLE"
        return
    playback_uses_wav = false
    synth.set_tonic(int(take.get("tonic", tonic)))
    synth.set_minor(bool(take.get("minor", minor)))
    synth.set_octave(int(take.get("octave", octave)))
    if synth.has_method("set_chord_note_count"):
        synth.set_chord_note_count(int(take.get("chord_note_count", MIN_CHORD_NOTES)))
    if synth.has_method("set_bpm"):
        bpm = clampi(int(take.get("bpm", bpm)), MIN_BPM, MAX_BPM)
        synth.set_bpm(float(bpm))
        bpm_control.set_bpm(bpm)
        _apply_tempo_synced_parameters()
    playback_events = normalized_events.duplicate(true)
    playback_event_index = 0
    playback_started_msec = Time.get_ticks_msec()
    playback_duration_msec = _recording_timeline_duration_ms(take, normalized_events)
    playback_recording_id = take_id
    _rebuild_recordings_list()

func _show_recording_keystrokes(take_id: String) -> void:
    if playback_recording_id != take_id or playback_events.is_empty() or performance == null:
        return
    var take := _recording_by_id(take_id)
    if take.is_empty():
        return
    playback_visualizing = true
    recordings_screen.visible = false
    _refresh_record_button()
    performance.clear_playback_pressed_degrees()
    tonic = clampi(int(take.get("tonic", tonic)), 0, KEY_NAMES.size() - 1)
    minor = bool(take.get("minor", minor))
    octave = clampi(int(take.get("octave", octave)), MIN_OCTAVE, MAX_OCTAVE)
    chord_note_count = clampi(int(take.get("chord_note_count", chord_note_count)), MIN_CHORD_NOTES, MAX_CHORD_NOTES)
    current_color = clampi(int(take.get("color", 0)), 0, 24)
    color_bank = clampi(int(take.get("color_bank", 0)), 0, 2)
    playback_visual_inversions = _recording_initial_inversions(take)
    _refresh_harmony_labels()
    performance.set_inversions(playback_visual_inversions)
    _set_playback_color_visual(current_color, color_bank)
    # Reconstruct any keys that are already held if View is selected after
    # playback has begun, then continue animating from the current timestamp.
    for event_index in range(playback_event_index):
        _apply_recorded_event_visual(playback_events[event_index])
    audio_status.text = "PLAYER PIANO · %s" % str(take.get("name", "RECORDING")).to_upper()

func _process_recording_playback() -> void:
    if playback_uses_wav:
        var elapsed := maxi(0, int(round(recording_wav_player.get_playback_position() * 1000.0))) \
            if recording_wav_player != null else 0
        while playback_event_index < playback_events.size() and \
                int(playback_events[playback_event_index].get("time_ms", 0)) <= elapsed:
            if playback_visualizing:
                _apply_recorded_event_visual(playback_events[playback_event_index])
            playback_event_index += 1
        if recording_wav_player == null or not recording_wav_player.playing:
            _stop_recording_playback()
        return
    var take := _recording_by_id(playback_recording_id)
    if take.is_empty():
        _stop_recording_playback()
        return
    var elapsed := Time.get_ticks_msec() - playback_started_msec
    while playback_event_index < playback_events.size() and int(playback_events[playback_event_index].get("time_ms", 0)) <= elapsed:
        _apply_recorded_event(playback_events[playback_event_index])
        playback_event_index += 1
    if playback_event_index >= playback_events.size() and elapsed >= playback_duration_msec:
        _stop_recording_playback()

func _recording_timeline_duration_ms(take: Dictionary, events: Array[Dictionary]) -> int:
    var latest_event_ms := 0
    for event in events:
        latest_event_ms = maxi(latest_event_ms, int(event.get("time_ms", 0)))
    var declared_duration := clampi(int(take.get("duration_ms", 0)), 0, MAX_RECORDING_MSEC)
    # Some early timeline-only metadata omitted duration_ms. Never terminate
    # before its final event, and leave a short audible window when every legacy
    # event was stored at time zero.
    return maxi(maxi(declared_duration, latest_event_ms), 250 if latest_event_ms == 0 else 0)

func _apply_recorded_event(event: Dictionary) -> void:
    var event_type := str(event.get("type", ""))
    var degree := int(event.get("degree", 0))
    match event_type:
        "chord_on":
            synth.chord_on(degree, int(event.get("color", 0)), float(event.get("velocity", 0.85)),
                clampi(int(event.get("inversion", 0)), -2, 2))
        "chord_morph":
            synth.chord_morph(degree, int(event.get("color", 0)), float(event.get("velocity", 0.85)),
                clampi(int(event.get("inversion", 0)), -2, 2))
        "strum_note":
            synth.chord_strum_note(degree, int(event.get("note_index", 0)), int(event.get("color", 0)),
                float(event.get("velocity", 0.85)), clampi(int(event.get("inversion", 0)), -2, 2),
                int(event.get("string_count", 6)), float(event.get("tone_offset", 0.5)), bool(event.get("polyphonic", false)))
        "chord_off":
            synth.chord_off(degree)
        "all_off":
            synth.all_notes_off()
        "tempo":
            if synth.has_method("set_bpm"):
                bpm = clampi(int(event.get("bpm", bpm)), MIN_BPM, MAX_BPM)
                synth.set_bpm(float(bpm))
                bpm_control.set_bpm(bpm)
                _apply_tempo_synced_parameters()
        "harmony":
            synth.set_tonic(int(event.get("tonic", tonic)))
            synth.set_minor(bool(event.get("minor", minor)))
            synth.set_octave(int(event.get("octave", octave)))
            if synth.has_method("set_chord_note_count") and event.has("chord_note_count"):
                synth.set_chord_note_count(int(event["chord_note_count"]))
    if playback_visualizing:
        _apply_recorded_event_visual(event)

func _apply_recorded_event_visual(event: Dictionary) -> void:
    if performance == null:
        return
    var event_type := str(event.get("type", ""))
    var degree := int(event.get("degree", 0))
    match event_type:
        "chord_on", "chord_morph", "strum_note":
            performance.set_playback_degree_pressed(degree, true)
            var recorded_inversion := clampi(int(event.get("inversion", 0)), -2, 2)
            playback_visual_inversions[degree] = recorded_inversion
            performance.set_inversions(playback_visual_inversions)
            _set_playback_color_visual(int(event.get("color", current_color)))
            last_degree = degree
            chord_label.text = str(synth.chord_name(
                degree, current_color, recorded_inversion)) if synth.has_method("chord_name") else "DEGREE %d" % degree
            detail_label.text = "DEGREE %d" % degree if recorded_inversion == 0 else \
                "DEGREE %d · INVERSION %d" % [degree, recorded_inversion]
        "chord_off":
            performance.set_playback_degree_pressed(degree, false)
        "all_off":
            performance.clear_playback_pressed_degrees()
        "color":
            _set_playback_color_visual(int(event.get("color", current_color)), int(event.get("bank", -1)))
        "harmony":
            tonic = clampi(int(event.get("tonic", tonic)), 0, KEY_NAMES.size() - 1)
            minor = bool(event.get("minor", minor))
            octave = clampi(int(event.get("octave", octave)), MIN_OCTAVE, MAX_OCTAVE)
            if event.has("chord_note_count"):
                chord_note_count = clampi(int(event["chord_note_count"]), MIN_CHORD_NOTES, MAX_CHORD_NOTES)
            _refresh_harmony_labels()
            performance.set_inversions(playback_visual_inversions)

func _recording_initial_inversions(take: Dictionary) -> Dictionary:
    var result: Dictionary = {}
    var stored: Variant = take.get("degree_inversions", {})
    for degree in range(1, 8):
        result[degree] = clampi(int((stored as Dictionary).get(
            degree, (stored as Dictionary).get(str(degree), 0))), -2, 2) if stored is Dictionary else 0
    return result

func _set_playback_color_visual(color_index: int, bank_hint := -1) -> void:
    current_color = clampi(color_index, 0, 24)
    if color_selector != null:
        color_selector.set_display_color(current_color, bank_hint)
        color_bank = color_selector.get_color_bank()
    _refresh_color_bank_buttons()

func _stop_recording_playback() -> void:
    if playback_recording_id.is_empty():
        _refresh_record_button()
        return
    if synth != null:
        synth.all_notes_off()
        synth.set_tonic(int(playback_restore_state.get("tonic", tonic)))
        synth.set_minor(bool(playback_restore_state.get("minor", minor)))
        synth.set_octave(int(playback_restore_state.get("octave", octave)))
        if synth.has_method("set_chord_note_count"):
            synth.set_chord_note_count(int(playback_restore_state.get("chord_note_count", chord_note_count)))
        if synth.has_method("set_bpm"):
            bpm = clampi(int(playback_restore_state.get("bpm", bpm)), MIN_BPM, MAX_BPM)
            synth.set_bpm(float(bpm))
            bpm_control.set_bpm(bpm)
            _apply_tempo_synced_parameters()
    if recording_wav_player != null:
        recording_wav_player.stop()
        recording_wav_player.stream = null
    var should_resume_native_audio := playback_paused_native_audio
    if performance != null:
        performance.clear_playback_pressed_degrees()
    if playback_visualizing:
        tonic = clampi(int(playback_restore_state.get("tonic", tonic)), 0, KEY_NAMES.size() - 1)
        minor = bool(playback_restore_state.get("minor", minor))
        octave = clampi(int(playback_restore_state.get("octave", octave)), MIN_OCTAVE, MAX_OCTAVE)
        chord_note_count = clampi(int(playback_restore_state.get("chord_note_count", chord_note_count)),
            MIN_CHORD_NOTES, MAX_CHORD_NOTES)
        current_color = int(playback_restore_state.get("color", current_color))
        color_bank = clampi(int(playback_restore_state.get("color_bank", color_bank)), 0, 2)
        _refresh_harmony_labels()
        if color_selector != null:
            color_selector.set_display_color(current_color, color_bank)
        _refresh_color_bank_buttons()
    playback_visual_inversions.clear()
    playback_visualizing = false
    playback_uses_wav = false
    playback_recording_id = ""
    playback_events.clear()
    playback_event_index = 0
    playback_duration_msec = 0
    _refresh_record_button()
    _rebuild_recordings_list()
    if should_resume_native_audio:
        _resume_native_audio_after_recording.call_deferred(0)

func _resume_native_audio_after_recording(attempt: int) -> void:
    if OS.get_name() != "Android" or synth == null:
        playback_paused_native_audio = false
        return
    if playback_uses_wav:
        return
    if synth.has_method("is_native_audio_running") and bool(synth.is_native_audio_running()):
        playback_paused_native_audio = false
        return
    if synth.has_method("start_native_audio") and bool(synth.start_native_audio()):
        playback_paused_native_audio = false
        active_audio_sample_rate = int(synth.native_sample_rate())
        active_audio_buffer_frames = int(synth.native_buffer_size_frames())
        _refresh_native_audio_status()
        return
    if attempt < 4 and is_inside_tree():
        get_tree().create_timer(0.05).timeout.connect(
            _resume_native_audio_after_recording.bind(attempt + 1), CONNECT_ONE_SHOT)
    else:
        playback_paused_native_audio = false
        audio_status.text = "NATIVE AUDIO COULD NOT RESUME"

func _format_duration(duration_ms: int) -> String:
    var total_seconds := maxi(0, int(round(float(duration_ms) / 1000.0)))
    return "%02d:%02d" % [total_seconds / 60, total_seconds % 60]

func _copy_file(source_path: String, destination_path: String) -> bool:
    var source := FileAccess.open(source_path, FileAccess.READ)
    if source == null:
        return false
    var target := FileAccess.open(destination_path, FileAccess.WRITE)
    if target == null:
        source.close()
        return false
    target.store_buffer(source.get_buffer(source.get_length()))
    target.close()
    source.close()
    return true

func _write_midi_file(path: String, take: Dictionary) -> bool:
    const TICKS_PER_QUARTER := 480
    var messages: Array[Dictionary] = []
    var current_bpm := clampi(int(take.get("bpm", 120)), MIN_BPM, MAX_BPM)
    var absolute_tick := 0.0
    var previous_ms := 0
    var active_notes: Dictionary = {}
    messages.append({"tick": 0, "bytes": _midi_tempo_message(current_bpm)})
    for event_variant in take.get("events", []) as Array:
        var event := event_variant as Dictionary
        var event_ms := maxi(previous_ms, int(event.get("time_ms", previous_ms)))
        absolute_tick += float(event_ms - previous_ms) * float(current_bpm * TICKS_PER_QUARTER) / 60000.0
        previous_ms = event_ms
        var tick := int(round(absolute_tick))
        var event_type := str(event.get("type", ""))
        var degree := int(event.get("degree", 0))
        if event_type == "tempo":
            current_bpm = clampi(int(event.get("bpm", current_bpm)), MIN_BPM, MAX_BPM)
            messages.append({"tick": tick, "bytes": _midi_tempo_message(current_bpm)})
        elif event_type in ["chord_on", "chord_morph"]:
            _append_midi_note_offs(messages, tick, active_notes.get(degree, []) as Array)
            var notes := event.get("notes", []) as Array
            _append_midi_note_ons(messages, tick, notes, float(event.get("velocity", 0.85)))
            active_notes[degree] = notes.duplicate()
        elif event_type == "strum_note":
            var note := int(event.get("midi_note", -1))
            if note >= 0:
                _append_midi_note_ons(messages, tick, [note], float(event.get("velocity", 0.85)))
                var degree_notes: Array = active_notes.get(degree, []) as Array
                degree_notes.append(note)
                active_notes[degree] = degree_notes
        elif event_type == "chord_off":
            _append_midi_note_offs(messages, tick, active_notes.get(degree, []) as Array)
            active_notes.erase(degree)
        elif event_type == "all_off":
            for notes in active_notes.values():
                _append_midi_note_offs(messages, tick, notes as Array)
            active_notes.clear()
    var duration_ms := maxi(previous_ms, int(take.get("duration_ms", previous_ms)))
    absolute_tick += float(duration_ms - previous_ms) * float(current_bpm * TICKS_PER_QUARTER) / 60000.0
    var final_tick := int(round(absolute_tick))
    for notes in active_notes.values():
        _append_midi_note_offs(messages, final_tick, notes as Array)

    var track := PackedByteArray()
    var written_tick := 0
    for message in messages:
        var tick := maxi(written_tick, int(message["tick"]))
        track.append_array(_midi_variable_length(tick - written_tick))
        track.append_array(message["bytes"] as PackedByteArray)
        written_tick = tick
    track.append_array(PackedByteArray([0x00, 0xFF, 0x2F, 0x00]))
    var data := PackedByteArray()
    data.append_array("MThd".to_ascii_buffer())
    _append_u32_be(data, 6)
    _append_u16_be(data, 0)
    _append_u16_be(data, 1)
    _append_u16_be(data, TICKS_PER_QUARTER)
    data.append_array("MTrk".to_ascii_buffer())
    _append_u32_be(data, track.size())
    data.append_array(track)
    var file := FileAccess.open(path, FileAccess.WRITE)
    if file == null:
        return false
    file.store_buffer(data)
    file.close()
    return true

func _append_midi_note_ons(messages: Array[Dictionary], tick: int, notes: Array, velocity: float) -> void:
    var midi_velocity := clampi(int(round(velocity * 127.0)), 1, 127)
    for note in notes:
        messages.append({"tick": tick, "bytes": PackedByteArray([0x90, clampi(int(note), 0, 127), midi_velocity])})

func _append_midi_note_offs(messages: Array[Dictionary], tick: int, notes: Array) -> void:
    for note in notes:
        messages.append({"tick": tick, "bytes": PackedByteArray([0x80, clampi(int(note), 0, 127), 0])})

func _midi_tempo_message(tempo_bpm: int) -> PackedByteArray:
    var microseconds := int(round(60000000.0 / float(maxi(1, tempo_bpm))))
    return PackedByteArray([0xFF, 0x51, 0x03, (microseconds >> 16) & 0xFF, (microseconds >> 8) & 0xFF, microseconds & 0xFF])

func _midi_variable_length(value: int) -> PackedByteArray:
    var buffer := value & 0x7F
    var safe := value
    var bytes := PackedByteArray()
    while true:
        safe >>= 7
        if safe == 0:
            break
        buffer <<= 8
        buffer |= (safe & 0x7F) | 0x80
    while true:
        bytes.append(buffer & 0xFF)
        if (buffer & 0x80) == 0:
            break
        buffer >>= 8
    return bytes

func _append_u16_be(data: PackedByteArray, value: int) -> void:
    data.append((value >> 8) & 0xFF)
    data.append(value & 0xFF)

func _append_u32_be(data: PackedByteArray, value: int) -> void:
    data.append((value >> 24) & 0xFF)
    data.append((value >> 16) & 0xFF)
    data.append((value >> 8) & 0xFF)
    data.append(value & 0xFF)

func _on_gain_changed(decibels: float) -> void:
    gain_db = decibels
    if synth != null:
        synth.set_master_gain(pow(10.0, gain_db / 20.0))
    _save_settings()

func _open_settings() -> void:
    if inversion_editing:
        _cancel_inversion_edit()
    _release_all_performance()
    key_overlay.visible = false
    chord_settings_screen.visible = false
    strum_settings_screen.visible = false
    arp_settings_screen.visible = false
    _show_settings_page("play")
    settings_screen.visible = true

func _close_settings() -> void:
    settings_screen.visible = false

func _show_settings_page(page_name: String) -> void:
    if settings_play_page == null or settings_ui_page == null or settings_audio_page == null:
        return
    var show_play := page_name == "play"
    var show_ui := page_name == "ui"
    var show_audio := page_name == "audio"
    settings_play_page.visible = show_play
    settings_ui_page.visible = show_ui
    settings_audio_page.visible = show_audio
    _style_settings_page_button(settings_play_button, show_play)
    _style_settings_page_button(settings_ui_button, show_ui)
    _style_settings_page_button(settings_audio_button, show_audio)

func _style_settings_page_button(button: Button, active: bool) -> void:
    if button == null:
        return
    var fill := ACCENT if active else PANEL
    var text_color := Color("#17191D") if active else INK
    button.add_theme_stylebox_override("normal", _rounded_box(fill, 27.0))
    button.add_theme_stylebox_override("hover", _rounded_box(fill.lightened(0.05), 27.0))
    button.add_theme_stylebox_override("pressed", _rounded_box(fill, 27.0))
    button.add_theme_color_override("font_color", text_color)
    button.add_theme_color_override("font_hover_color", text_color)
    button.add_theme_color_override("font_pressed_color", text_color)

func _set_keyboard_layout(layout_name: String) -> void:
    var next_layout := layout_name if layout_name in ["standard", "radial", "lover", "halo"] else "standard"
    if keyboard_layout == next_layout:
        _refresh_keyboard_layout_buttons()
        return
    keyboard_layout = next_layout
    if performance != null:
        _replace_performance_surface()
    _refresh_keyboard_layout_buttons()
    _save_settings()

func _toggle_handedness() -> void:
    _set_left_handed(not left_handed)

func _set_left_handed(enabled: bool) -> void:
    if left_handed == enabled:
        _refresh_handedness_button()
        return
    _release_all_performance()
    left_handed = enabled
    if performance != null:
        performance.set_left_handed(left_handed)
    _apply_handedness_control_order()
    _refresh_handedness_button()
    _layout()
    _save_settings()

func _apply_handedness_control_order() -> void:
    if top_controls != null:
        var right_handed_order: Array[Control] = [
            key_button, record_button, sound_button, fx_button, play_button,
            top_spacer, gain_knob, settings_button]
        var ordered_controls := right_handed_order.duplicate()
        if left_handed:
            ordered_controls.reverse()
        for index in ordered_controls.size():
            var control: Control = ordered_controls[index]
            if control != null and control.get_parent() == top_controls:
                top_controls.move_child(control, index)
        top_controls.queue_sort()
    if color_mode_row != null and extended_color_button != null and chromatic_color_button != null:
        color_mode_row.move_child(
            chromatic_color_button if left_handed else extended_color_button,
            0)
        color_mode_row.queue_sort()
    _layout_top_subcontrols.call_deferred()

func _on_haptic_intensity_changed(value: float) -> void:
    haptic_intensity = clampf(value / 100.0, 0.0, 1.0)
    if haptic_value_label != null:
        haptic_value_label.text = "%d%%" % int(round(haptic_intensity * 100.0))
    _save_settings()

func _on_haptic_slider_drag_ended(value_changed: bool) -> void:
    if value_changed:
        _trigger_haptic(24, 1.0)

func _on_max_voice_count_changed(value: float) -> void:
    max_voice_count = clampi(int(round(value)), MIN_MAX_VOICES, MAX_MAX_VOICES)
    if max_voices_value_label != null:
        max_voices_value_label.text = "%d VOICES" % max_voice_count
    if synth != null and synth.has_method("set_max_voices"):
        synth.set_max_voices(max_voice_count)
    _save_settings()

func _audio_buffer_index(burst_count: int) -> int:
    var index := AUDIO_BUFFER_BURSTS.find(burst_count)
    return index if index >= 0 else 1

func _audio_buffer_name(burst_count: int) -> String:
    match burst_count:
        2:
            return "LOW LATENCY"
        3:
            return "BALANCED"
        4:
            return "STABLE"
        _:
            return "SAFEST"

func _on_audio_buffer_changed(value: float) -> void:
    var index := clampi(int(round(value)), 0, AUDIO_BUFFER_BURSTS.size() - 1)
    var requested_bursts: int = AUDIO_BUFFER_BURSTS[index]
    var applied := true
    if synth != null and synth.has_method("set_native_buffer_bursts"):
        applied = bool(synth.set_native_buffer_bursts(requested_bursts))
    if not applied:
        audio_buffer_slider.set_value_no_signal(_audio_buffer_index(audio_buffer_bursts))
        _refresh_audio_buffer_control()
        return
    audio_buffer_bursts = requested_bursts
    if synth != null and synth.has_method("native_buffer_size_frames"):
        active_audio_buffer_frames = int(synth.native_buffer_size_frames())
    if synth != null and synth.has_method("native_sample_rate"):
        active_audio_sample_rate = int(synth.native_sample_rate())
    _refresh_audio_buffer_control()
    _refresh_native_audio_status()
    _save_settings()

func _refresh_audio_buffer_control() -> void:
    if audio_buffer_slider != null:
        audio_buffer_slider.set_value_no_signal(_audio_buffer_index(audio_buffer_bursts))
    if audio_buffer_value_label != null:
        audio_buffer_value_label.text = _audio_buffer_name(audio_buffer_bursts)
    if audio_buffer_detail_label == null:
        return
    if active_audio_buffer_frames > 0 and active_audio_sample_rate > 0:
        var latency_ms := float(active_audio_buffer_frames) * 1000.0 / float(active_audio_sample_rate)
        audio_buffer_detail_label.text = "EST. BUFFER LATENCY · %.1f MS" % latency_ms
    else:
        audio_buffer_detail_label.text = "APPLIES TO NATIVE AUDIO OUTPUT"

func _refresh_native_audio_status() -> void:
    if audio_status == null or active_audio_sample_rate <= 0 or active_audio_buffer_frames <= 0:
        return
    var rate_khz := "%.1f" % (float(active_audio_sample_rate) / 1000.0)
    if rate_khz.ends_with(".0"):
        rate_khz = rate_khz.left(-2)
    audio_status.text = "%s KHZ · OBOE · %d FRAMES" % [
        rate_khz, active_audio_buffer_frames]

func _trigger_haptic(duration_ms: int, strength: float = 1.0) -> void:
    var amplitude := clampf(haptic_intensity * strength, 0.0, 1.0)
    if amplitude <= 0.001:
        return
    haptic_requested.emit(duration_ms, amplitude)
    if OS.get_name() == "Android":
        Input.vibrate_handheld(duration_ms, amplitude)

func _refresh_keyboard_layout_buttons() -> void:
    _style_layout_choice(standard_layout_button, keyboard_layout == "standard")
    _style_layout_choice(radial_layout_button, keyboard_layout == "radial")
    _style_layout_choice(lover_layout_button, keyboard_layout == "lover")
    _style_layout_choice(halo_layout_button, keyboard_layout == "halo")

func _refresh_handedness_button() -> void:
    if handedness_button == null:
        return
    handedness_button.text = "LEFT HANDED" if left_handed else "RIGHT HANDED"
    handedness_button.button_pressed = left_handed
    var fill := ACCENT if left_handed else Color("#343840")
    var text_color := Color("#17191D") if left_handed else INK
    handedness_button.add_theme_stylebox_override("normal", _rounded_box(fill, 29.0))
    handedness_button.add_theme_stylebox_override("hover", _rounded_box(fill.lightened(0.06), 29.0))
    handedness_button.add_theme_stylebox_override("pressed", _rounded_box(fill, 29.0))
    handedness_button.add_theme_stylebox_override("hover_pressed", _rounded_box(fill.lightened(0.06), 29.0))
    handedness_button.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
    handedness_button.add_theme_color_override("font_color", text_color)
    handedness_button.add_theme_color_override("font_hover_color", text_color)
    handedness_button.add_theme_color_override("font_pressed_color", text_color)

func _style_layout_choice(button: Button, active: bool) -> void:
    if button == null:
        return
    var fill := ACCENT if active else Color("#343840")
    var text_color := Color("#17191D") if active else INK
    button.add_theme_stylebox_override("normal", _rounded_box(fill, 18.0))
    button.add_theme_stylebox_override("hover", _rounded_box(fill.lightened(0.06), 18.0))
    button.add_theme_stylebox_override("pressed", _rounded_box(fill, 18.0))
    button.add_theme_color_override("font_color", text_color)
    button.add_theme_color_override("font_hover_color", text_color)
    button.add_theme_color_override("font_pressed_color", text_color)

func _toggle_voice_leading() -> void:
    voice_leading = not voice_leading
    if synth != null and synth.has_method("set_voice_leading"):
        synth.set_voice_leading(voice_leading)
    _refresh_voice_leading_button()
    _save_settings()

func _toggle_single_chord() -> void:
    single_chord = not single_chord
    if synth != null:
        synth.all_notes_off()
    single_chord_degree = 0
    if single_chord:
        if not chord_press_order.is_empty():
            single_chord_degree = chord_press_order.back()
            if synth != null:
                synth.chord_on(single_chord_degree, current_color, 0.85, _inversion_for_degree(single_chord_degree))
    elif synth != null:
        for degree in chord_press_order:
            synth.chord_on(degree, current_color, 0.85, _inversion_for_degree(degree))
    _refresh_single_chord_button()
    _save_settings()

func _toggle_color_behavior() -> void:
    color_wet_mode = not color_wet_mode
    if color_selector != null:
        color_selector.set_wet_mode(color_wet_mode)
    _refresh_color_behavior_button()
    _save_settings()

func _refresh_voice_leading_button() -> void:
    if voice_leading_button == null:
        return
    _style_toggle_button(voice_leading_button, "VOICE LEADING", voice_leading)

func _refresh_single_chord_button() -> void:
    if single_chord_button == null:
        return
    _style_toggle_button(single_chord_button, "SINGLE CHORD", single_chord)

func _refresh_color_behavior_button() -> void:
    if color_behavior_button == null:
        return
    color_behavior_button.text = "WET" if color_wet_mode else "STICKY"
    color_behavior_button.button_pressed = color_wet_mode
    var fill := ACCENT if color_wet_mode else Color("#343840")
    var hover_fill := fill.lightened(0.06)
    var text_color := Color("#17191D") if color_wet_mode else INK
    color_behavior_button.add_theme_stylebox_override("normal", _rounded_box(fill, 29.0))
    color_behavior_button.add_theme_stylebox_override("hover", _rounded_box(hover_fill, 29.0))
    color_behavior_button.add_theme_stylebox_override("pressed", _rounded_box(fill, 29.0))
    color_behavior_button.add_theme_stylebox_override("hover_pressed", _rounded_box(hover_fill, 29.0))
    color_behavior_button.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
    color_behavior_button.add_theme_color_override("font_color", text_color)
    color_behavior_button.add_theme_color_override("font_hover_color", text_color)
    color_behavior_button.add_theme_color_override("font_pressed_color", text_color)

func _toggle_strum_polyphony() -> void:
    _release_all_performance()
    strum_polyphonic = not strum_polyphonic
    _refresh_strum_poly_button()
    _save_settings()

func _refresh_strum_poly_button() -> void:
    if strum_poly_button == null:
        return
    strum_poly_button.text = "POLY" if strum_polyphonic else "MONO"
    strum_poly_button.button_pressed = strum_polyphonic
    var fill := ACCENT if strum_polyphonic else Color("#343840")
    var hover_fill := fill.lightened(0.06)
    var text_color := Color("#17191D") if strum_polyphonic else INK
    strum_poly_button.add_theme_stylebox_override("normal", _rounded_box(fill, 29.0))
    strum_poly_button.add_theme_stylebox_override("hover", _rounded_box(hover_fill, 29.0))
    strum_poly_button.add_theme_stylebox_override("pressed", _rounded_box(fill, 29.0))
    strum_poly_button.add_theme_stylebox_override("hover_pressed", _rounded_box(hover_fill, 29.0))
    strum_poly_button.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
    strum_poly_button.add_theme_color_override("font_color", text_color)
    strum_poly_button.add_theme_color_override("font_hover_color", text_color)
    strum_poly_button.add_theme_color_override("font_pressed_color", text_color)

func _style_toggle_button(button: Button, label: String, active: bool) -> void:
    button.text = "%s · %s" % [label, "ON" if active else "OFF"]
    button.button_pressed = active
    var base_color := ACCENT if active else Color("#343840")
    var hover_color := ACCENT.lightened(0.06) if active else Color("#40444D")
    var text_color := Color("#17191D") if active else INK
    button.add_theme_stylebox_override("normal", _rounded_box(base_color, 29.0))
    button.add_theme_stylebox_override("hover", _rounded_box(hover_color, 29.0))
    button.add_theme_stylebox_override("pressed", _rounded_box(base_color, 29.0))
    button.add_theme_stylebox_override("hover_pressed", _rounded_box(hover_color, 29.0))
    button.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
    button.add_theme_color_override("font_color", text_color)
    button.add_theme_color_override("font_hover_color", text_color)
    button.add_theme_color_override("font_pressed_color", text_color)

func _change_octave(delta: int) -> void:
    var next_octave := clampi(octave + delta, MIN_OCTAVE, MAX_OCTAVE)
    if next_octave == octave:
        return
    _release_all_performance()
    octave = next_octave
    if synth != null:
        synth.set_octave(octave)
    _record_performance_event("harmony", {"tonic": tonic, "minor": minor, "octave": octave})
    _refresh_octave_control()
    _save_settings()

func _refresh_octave_control() -> void:
    if octave_label != null:
        octave_label.text = str(octave)

func _build_factory_patterns() -> void:
    factory_patterns = [
        _make_pattern("Four on the Floor", 4, [0, 8, 16, 24]),
        _make_pattern("Offbeat", 4, [4, 12, 20, 28]),
        _make_pattern("Syncopated", 4, [0, 6, 12, 18, 22, 28]),
        _make_pattern("Pulse", 4, [0, 4, 8, 12, 16, 20, 24, 28]),
    ]
    var initial: Dictionary = factory_patterns[0]
    current_pattern_name = str(initial["name"]).to_upper()
    pattern_bars = int(initial["bars"])
    pattern_steps = (initial["steps"] as Array).duplicate()

func _make_pattern(pattern_name: String, bars_value: int, first_bar_steps: Array) -> Dictionary:
    var result: Array = []
    result.resize(clampi(bars_value, 1, 4) * 32)
    result.fill(false)
    for bar in clampi(bars_value, 1, 4):
        for local_step in first_bar_steps:
            var index := bar * 32 + int(local_step)
            if index >= 0 and index < result.size():
                result[index] = true
    return {"name": pattern_name, "bars": clampi(bars_value, 1, 4), "steps": result}

func _load_user_patterns() -> void:
    user_patterns.clear()
    var config := ConfigFile.new()
    if config.load(PATTERNS_PATH) != OK:
        return
    var stored: Variant = config.get_value("patterns", "items", [])
    if stored is Array:
        for value in stored:
            if value is Dictionary:
                user_patterns.append((value as Dictionary).duplicate(true))

func _save_user_patterns() -> void:
    var config := ConfigFile.new()
    config.set_value("patterns", "items", user_patterns)
    config.save(PATTERNS_PATH)

func _build_factory_sound_presets() -> void:
    factory_sound_presets = [
        {"name": "Sine", "factory": true, "patch": _sound_patch(0, 0.0, 0.0, 18000.0, 0.05, 0.0, 0.008, 0.12, 0.78, 0.18, 0.3, 0.0, 0.0, 0.0, 0.6, 4.0, 0.0, 0.24, 0.18, 0.0, 0.5, 0.5)},
        {"name": "Saw", "factory": true, "patch": _sound_patch(1, 0.08, 0.01, 6000.0, 0.18, 0.18, 0.008, 0.16, 0.72, 0.25, 0.3, 0.0, 0.0, 0.08, 0.65, 4.5, 0.03, 0.24, 0.18, 0.05, 0.52, 0.55)},
        {"name": "Harp Pluck", "factory": true, "patch": _patch_with(_sound_patch(2, 0.64, 0.014, 9400.0, 0.06, 0.40, 0.002, 3.40, 0.0, 1.75, 0.3, 0.0, 0.0, 0.010, 0.42, 2.2, 0.0, 0.27, 0.08, 0.16, 0.68, 0.58), {"instrument_model": 9, "filter_attack": 0.001, "filter_decay": 0.85, "filter_sustain": 0.12, "filter_release": 1.40, "reverb_type": 1, "eq_low": 0.6, "eq_low_freq": 140.0, "eq_mid": -0.8, "eq_mid_freq": 1250.0, "eq_high": 0.9, "eq_high_freq": 6800.0})},
        {"name": "Flute", "factory": true, "patch": _patch_with(_sound_patch(0, 0.18, 0.26, 8800.0, 0.03, 0.04, 0.055, 0.12, 0.88, 0.32, 5.10, 0.06, 0.0, 0.008, 0.42, 2.0, 0.0, 0.24, 0.05, 0.10, 0.44, 0.82), {"instrument_model": 3, "lfo1_amount": 0.030, "lfo1_retrigger": false, "reverb_type": 1, "reverb_high_cut": 10500.0, "reverb_tone": 0.62, "synth_level": 0.78, "stereo_width": 0.86, "eq_low": -1.5, "eq_low_freq": 180.0, "eq_mid": 0.6, "eq_mid_freq": 2600.0, "eq_high": 0.4, "eq_high_freq": 7800.0})},
        {"name": "Acoustic Guitar (Fingered)", "factory": true, "patch": _patch_with(_sound_patch(2, 0.34, 0.010, 6100.0, 0.08, 0.52, 0.003, 2.15, 0.0, 0.62, 0.35, 0.0, 0.0, 0.012, 0.38, 2.2, 0.0, 0.22, 0.08, 0.09, 0.36, 0.72), {"instrument_model": 1, "filter_attack": 0.001, "filter_decay": 0.68, "filter_sustain": 0.18, "filter_release": 0.55, "eq_low": 1.2, "eq_low_freq": 125.0, "eq_mid": -1.2, "eq_mid_freq": 2200.0, "eq_high": -0.8, "eq_high_freq": 7800.0})},
        {"name": "Acoustic Guitar (Picked)", "factory": true, "patch": _patch_with(_sound_patch(2, 0.42, 0.012, 5600.0, 0.05, 0.42, 0.002, 2.35, 0.0, 0.72, 0.35, 0.0, 0.0, 0.006, 0.32, 1.8, 0.0, 0.18, 0.05, 0.035, 0.30, 0.82), {"instrument_model": 1, "filter_attack": 0.001, "filter_decay": 0.68, "filter_sustain": 0.12, "filter_release": 0.58, "synth_level": 0.78, "compressor": 0.08, "compressor_threshold": -12.0, "compressor_ratio": 1.8, "compressor_attack": 0.010, "compressor_release": 0.10, "compressor_knee": 8.0, "stereo_width": 0.90, "eq_low": 2.8, "eq_low_freq": 125.0, "eq_mid": 1.4, "eq_mid_freq": 420.0, "eq_high": -2.6, "eq_high_freq": 5200.0})},
        {"name": "Warm Pad", "factory": true, "patch": _patch_with(_sound_patch(2, 0.06, 0.11, 1650.0, 0.10, 0.12, 0.72, 1.50, 0.76, 3.40, 0.16, 0.008, 0.12, 0.30, 0.28, 7.5, 0.06, 0.38, 0.16, 0.34, 0.75, 0.82), {"drift": 7.0, "phase_reset": false, "synth_level": 0.68, "compressor": 0.10, "compressor_threshold": -18.0, "compressor_ratio": 1.7, "compressor_attack": 0.035, "compressor_release": 0.28, "compressor_knee": 10.0, "stereo_width": 1.25, "reverb_type": 1, "reverb_decay": 4200.0, "reverb_high_cut": 6500.0, "reverb_tone": 0.30, "eq_low": 2.0, "eq_low_freq": 160.0, "eq_mid": 1.0, "eq_mid_freq": 480.0, "eq_high": -2.4, "eq_high_freq": 6000.0})},
        {"name": "Vibraphone", "factory": true, "patch": _patch_with(_sound_patch(0, 0.58, 0.018, 10500.0, 0.02, 0.08, 0.001, 4.20, 0.0, 3.20, 4.8, 0.0, 0.0, 0.0, 0.5, 2.0, 0.0, 0.18, 0.05, 0.10, 0.50, 0.68), {"instrument_model": 6, "synth_level": 0.78, "tremolo_depth": 0.18, "tremolo_rate": 4.8, "reverb_type": 1, "eq_low": 0.8, "eq_low_freq": 160.0, "eq_mid": 1.5, "eq_mid_freq": 650.0, "eq_high": -1.0, "eq_high_freq": 6000.0})},
        {"name": "Trumpet", "factory": true, "patch": _patch_with(_sound_patch(1, 0.86, 0.035, 9000.0, 0.04, 0.50, 0.012, 0.14, 0.88, 0.16, 5.20, 0.035, 0.0, 0.0, 0.40, 1.8, 0.0, 0.18, 0.04, 0.025, 0.25, 0.62), {"instrument_model": 4, "filter_attack": 0.010, "filter_decay": 0.16, "filter_sustain": 0.85, "filter_release": 0.15, "lfo1_amount": 0.018, "lfo1_retrigger": false, "reverb_type": 0, "reverb_decay": 700.0, "reverb_pre_delay": 10.0, "reverb_high_cut": 8500.0, "reverb_tone": 0.62, "synth_level": 0.70, "drive": 0.05, "compressor": 0.08, "compressor_threshold": -14.0, "compressor_ratio": 1.8, "stereo_width": 0.82, "eq_low": -0.8, "eq_low_freq": 180.0, "eq_mid": 2.0, "eq_mid_freq": 1200.0, "eq_high": 1.2, "eq_high_freq": 4800.0})},
        {"name": "Low Brass Quartet", "factory": true, "patch": _patch_with(_sound_patch(1, 0.78, 0.030, 6500.0, 0.05, 0.42, 0.018, 0.22, 0.90, 0.28, 4.55, 0.025, 0.0, 0.0, 0.34, 2.0, 0.0, 0.22, 0.04, 0.030, 0.30, 0.72), {"instrument_model": 4, "drift": 3.4, "phase_reset": false, "filter_attack": 0.016, "filter_decay": 0.20, "filter_sustain": 0.84, "filter_release": 0.25, "lfo1_amount": 0.014, "lfo1_retrigger": false, "reverb_type": 0, "reverb_decay": 850.0, "reverb_pre_delay": 8.0, "reverb_high_cut": 7200.0, "reverb_tone": 0.56, "synth_level": 0.68, "drive": 0.035, "compressor": 0.10, "compressor_threshold": -15.0, "compressor_ratio": 2.0, "compressor_attack": 0.018, "compressor_release": 0.14, "compressor_knee": 7.0, "stereo_width": 1.05, "eq_low": 1.2, "eq_low_freq": 120.0, "eq_mid": 2.2, "eq_mid_freq": 800.0, "eq_high": 0.5, "eq_high_freq": 4200.0})},
        {"name": "High Brass Quartet", "factory": true, "patch": _patch_with(_sound_patch(1, 0.90, 0.028, 10500.0, 0.04, 0.52, 0.014, 0.18, 0.88, 0.20, 5.05, 0.030, 0.0, 0.0, 0.40, 2.0, 0.0, 0.20, 0.04, 0.028, 0.28, 0.68), {"instrument_model": 4, "drift": 2.7, "phase_reset": false, "filter_attack": 0.012, "filter_decay": 0.18, "filter_sustain": 0.84, "filter_release": 0.18, "lfo1_amount": 0.016, "lfo1_retrigger": false, "reverb_type": 0, "reverb_decay": 760.0, "reverb_pre_delay": 8.0, "reverb_high_cut": 9000.0, "reverb_tone": 0.64, "synth_level": 0.66, "drive": 0.045, "compressor": 0.09, "compressor_threshold": -15.0, "compressor_ratio": 1.9, "compressor_attack": 0.014, "compressor_release": 0.12, "compressor_knee": 7.0, "stereo_width": 1.08, "eq_low": -1.0, "eq_low_freq": 190.0, "eq_mid": 2.2, "eq_mid_freq": 1500.0, "eq_high": 1.0, "eq_high_freq": 5800.0})},
        {"name": "Piano", "factory": true, "patch": _patch_with(_sound_patch(2, 0.72, 0.026, 13800.0, 0.04, 0.58, 0.001, 3.40, 0.045, 0.72, 0.3, 0.0, 0.0, 0.0, 0.5, 2.0, 0.0, 0.17, 0.05, 0.09, 0.40, 0.68), {"instrument_model": 2, "filter_attack": 0.001, "filter_decay": 0.90, "filter_sustain": 0.16, "filter_release": 0.72, "eq_low": 0.8, "eq_low_freq": 115.0, "eq_mid": -0.9, "eq_mid_freq": 720.0, "eq_high": 0.8, "eq_high_freq": 6200.0})},
        {"name": "Electric Piano", "factory": true, "patch": _patch_with(_sound_patch(0, 0.72, 0.010, 8200.0, 0.055, 0.32, 0.002, 3.20, 0.16, 1.30, 0.26, 0.0, 0.0, 0.11, 0.36, 4.2, 0.0, 0.24, 0.08, 0.09, 0.46, 0.70), {"instrument_model": 7, "tremolo_depth": 0.16, "tremolo_rate": 4.25, "reverb_type": 0, "eq_low": 0.7, "eq_low_freq": 130.0, "eq_mid": -1.1, "eq_mid_freq": 1450.0, "eq_high": 1.0, "eq_high_freq": 5400.0})},
        {"name": "Organ", "factory": true, "patch": _patch_with(_sound_patch(0, 0.78, 0.0, 11200.0, 0.03, 0.0, 0.004, 0.04, 0.99, 0.16, 0.3, 0.0, 0.0, 0.16, 0.68, 4.6, 0.0, 0.22, 0.06, 0.075, 0.42, 0.72), {"instrument_model": 8, "phase_reset": false, "drift": 0.45, "tremolo_depth": 0.07, "tremolo_rate": 6.2, "stereo_width": 1.25, "eq_low": 0.5, "eq_low_freq": 105.0, "eq_mid": 0.4, "eq_mid_freq": 900.0, "eq_high": -0.5, "eq_high_freq": 7600.0})},
        {"name": "Bassoon", "factory": true, "patch": _patch_with(_sound_patch(2, 0.70, 0.025, 3800.0, 0.09, 0.24, 0.018, 0.14, 0.88, 0.20, 4.65, 0.030, 0.0, 0.0, 0.36, 1.8, 0.0, 0.20, 0.04, 0.025, 0.28, 0.78), {"instrument_model": 5, "filter_attack": 0.016, "filter_decay": 0.16, "filter_sustain": 0.84, "filter_release": 0.18, "lfo1_amount": 0.018, "lfo1_retrigger": false, "reverb_type": 0, "reverb_decay": 620.0, "reverb_pre_delay": 6.0, "reverb_high_cut": 5000.0, "reverb_tone": 0.34, "synth_level": 0.72, "compressor": 0.06, "compressor_threshold": -14.0, "compressor_ratio": 1.6, "stereo_width": 0.62, "eq_low": 1.4, "eq_low_freq": 170.0, "eq_mid": 2.6, "eq_mid_freq": 950.0, "eq_high": -2.8, "eq_high_freq": 4300.0})},
    ]
    current_sound_patch = (factory_sound_presets[0]["patch"] as Dictionary).duplicate(true)

func _patch_with(patch: Dictionary, changes: Dictionary) -> Dictionary:
    var result := patch.duplicate(true)
    result.merge(changes, true)
    return result

func _sound_patch(
        waveform_value: int, harmonic_mix: float, noise_mix: float,
        cutoff: float, resonance: float, filter_env: float,
        attack: float, decay: float, sustain: float, release: float,
        lfo_rate: float, lfo_pitch: float, lfo_filter: float,
        chorus_mix: float, chorus_rate: float, chorus_depth: float,
        delay_mix: float, delay_time: float, delay_feedback: float,
        reverb_mix: float, reverb_size: float, reverb_damping: float) -> Dictionary:
    return {
        "waveform": waveform_value,
        "harmonic_mix": harmonic_mix,
        "noise_mix": noise_mix,
        "drift": 0.0,
        "glide": 0.045,
        "phase_reset": true,
        "instrument_model": 0,
        "filter_mode": 0,
        "cutoff": cutoff,
        "resonance": resonance,
        "filter_env": filter_env,
        "attack": attack,
        "decay": decay,
        "sustain": sustain,
        "release": release,
        "filter_attack": attack,
        "filter_decay": decay,
        "filter_sustain": sustain,
        "filter_release": release,
        "lfo_rate": lfo_rate,
        "lfo_pitch": lfo_pitch,
        "lfo_filter": lfo_filter,
        "lfo_sync": false,
        "lfo1_shape": 0,
        "lfo1_rate": lfo_rate,
        "lfo1_destination": 0,
        "lfo1_amount": clampf(lfo_pitch / 2.0, 0.0, 1.0),
        "lfo1_retrigger": true,
        "lfo1_sync": false,
        "lfo2_shape": 0,
        "lfo2_rate": lfo_rate,
        "lfo2_destination": 1,
        "lfo2_amount": clampf(lfo_filter / 4.0, 0.0, 1.0),
        "lfo2_retrigger": true,
        "lfo2_sync": false,
        "chorus_mix": chorus_mix,
        "chorus_rate": chorus_rate,
        "chorus_depth": chorus_depth,
        "chorus_sync": false,
        "tremolo_depth": 0.0,
        "tremolo_rate": 5.0,
        "tremolo_sync": false,
        "delay_mix": delay_mix,
        "delay_time": delay_time,
        "delay_feedback": delay_feedback,
        "delay_sync": false,
        "reverb_mix": reverb_mix,
        "reverb_type": 0,
        "reverb_size": reverb_size,
        "reverb_damping": reverb_damping,
        "reverb_decay": lerpf(900.0, 4500.0, reverb_size),
        "reverb_pre_delay": 18.0,
        "reverb_low_cut": 80.0,
        "reverb_high_cut": 12000.0,
        "reverb_tone": clampf(0.78 - (reverb_damping * 0.56), 0.0, 1.0),
        "reverb_gain": 0.0,
        "reverb_late": true,
        "synth_level": 1.0,
        "drive": 0.0,
        "compressor": 0.0,
        "compressor_threshold": -18.0,
        "compressor_ratio": 4.0,
        "compressor_attack": 0.01,
        "compressor_release": 0.09,
        "compressor_knee": 6.0,
        "compressor_makeup": 0.0,
        "compressor_sync": false,
        "eq_low": 0.0,
        "eq_mid": 0.0,
        "eq_high": 0.0,
        "eq_low_freq": 120.0,
        "eq_mid_freq": 1100.0,
        "eq_high_freq": 9000.0,
        "bitcrusher": 0.0,
        "phaser_mix": 0.0,
        "phaser_rate": 0.35,
        "phaser_depth": 0.75,
        "phaser_center": 800.0,
        "phaser_feedback": 0.0,
        "phaser_sync": false,
        "flanger_mix": 0.0,
        "flanger_rate": 0.25,
        "flanger_depth": 0.7,
        "flanger_delay": 2.5,
        "flanger_feedback": 0.25,
        "flanger_sync": false,
        "tape_wobble": 0.0,
        "stereo_width": 1.0,
        "macro_tone": 0.5,
        "macro_movement": 0.0,
        "macro_space": 0.0,
        "sample1_path": "", "sample1_name": "", "sample1_waveform": PackedFloat32Array(),
        "sample1_enabled": false, "sample1_root": 60, "sample1_gain": 0.75,
        "sample1_tune": 0.0, "sample1_start": 0.0, "sample1_end": 1.0,
        "sample1_loop": 0, "sample1_reverse": false, "sample1_follow_pitch": true,
        "sample1_velocity": true,
        "sample1_attack": 0.002, "sample1_decay": 0.12, "sample1_sustain": 1.0, "sample1_release": 0.25,
        "sample2_path": "", "sample2_name": "", "sample2_waveform": PackedFloat32Array(),
        "sample2_enabled": false, "sample2_root": 60, "sample2_gain": 0.75,
        "sample2_tune": 0.0, "sample2_start": 0.0, "sample2_end": 1.0,
        "sample2_loop": 0, "sample2_reverse": false, "sample2_follow_pitch": true,
        "sample2_velocity": true,
        "sample2_attack": 0.002, "sample2_decay": 0.12, "sample2_sustain": 1.0, "sample2_release": 0.25,
    }

func _complete_sound_patch(patch: Dictionary) -> Dictionary:
    var completed := (factory_sound_presets[0]["patch"] as Dictionary).duplicate(true)
    completed.merge(patch, true)
    # Migrate presets created before the two flexible LFO system. Pitch stays
    # on LFO 1 and filter motion moves to LFO 2, preserving the original sound.
    if not patch.has("lfo1_rate"):
        completed["lfo1_rate"] = float(patch.get("lfo_rate", completed["lfo1_rate"]))
        completed["lfo1_destination"] = 0
        completed["lfo1_amount"] = clampf(float(patch.get("lfo_pitch", 0.0)) / 2.0, 0.0, 1.0)
        completed["lfo1_sync"] = bool(patch.get("lfo_sync", false))
        completed["lfo2_rate"] = float(patch.get("lfo_rate", completed["lfo2_rate"]))
        completed["lfo2_destination"] = 1
        completed["lfo2_amount"] = clampf(float(patch.get("lfo_filter", 0.0)) / 4.0, 0.0, 1.0)
        completed["lfo2_sync"] = bool(patch.get("lfo_sync", false))
    if not patch.has("filter_attack"):
        completed["filter_attack"] = float(patch.get("attack", completed["attack"]))
        completed["filter_decay"] = float(patch.get("decay", completed["decay"]))
        completed["filter_sustain"] = float(patch.get("sustain", completed["sustain"]))
        completed["filter_release"] = float(patch.get("release", completed["release"]))
    if not patch.has("reverb_decay"):
        completed["reverb_decay"] = lerpf(
            900.0, 4500.0, clampf(float(patch.get("reverb_size", 0.5)), 0.0, 1.0))
        completed["reverb_tone"] = clampf(
            0.78 - (float(patch.get("reverb_damping", 0.45)) * 0.56), 0.0, 1.0)
    for layer in range(1, 3):
        var prefix := "sample%d_" % layer
        completed[prefix + "root"] = clampi(int(completed[prefix + "root"]), 0, 127)
        completed[prefix + "start"] = clampf(float(completed[prefix + "start"]), 0.0, 0.995)
        completed[prefix + "end"] = clampf(float(completed[prefix + "end"]),
            float(completed[prefix + "start"]) + 0.005, 1.0)
        completed[prefix + "loop"] = clampi(int(completed[prefix + "loop"]), 0, 2)
    return completed

func _sound_library() -> Array[Dictionary]:
    var library: Array[Dictionary] = []
    for preset in factory_sound_presets:
        library.append(preset.duplicate(true))
    for preset in user_sound_presets:
        library.append(preset.duplicate(true))
    return library

func _sound_index(preset_name: String, library: Array[Dictionary]) -> int:
    for index in library.size():
        if str(library[index].get("name", "")) == preset_name:
            return index
    return 0

func _load_user_sound_presets() -> void:
    user_sound_presets.clear()
    var config := ConfigFile.new()
    if config.load(SOUND_PRESETS_PATH) != OK:
        return
    for preset_name in config.get_section_keys("presets"):
        var stored: Variant = config.get_value("presets", preset_name, {})
        if stored is Dictionary:
            user_sound_presets.append({"name": preset_name, "factory": false, "patch": _complete_sound_patch(stored as Dictionary)})

func _save_user_sound_presets() -> void:
    var config := ConfigFile.new()
    for preset in user_sound_presets:
        config.set_value("presets", str(preset["name"]), preset["patch"])
    config.save(SOUND_PRESETS_PATH)

func _load_sample_library() -> void:
    sample_library_entries.clear()
    var config := ConfigFile.new()
    if config.load(SAMPLE_LIBRARY_PATH) == OK:
        var stored: Variant = config.get_value("library", "entries", [])
        if stored is Array:
            for value in stored:
                if value is Dictionary and FileAccess.file_exists(str((value as Dictionary).get("path", ""))):
                    sample_library_entries.append((value as Dictionary).duplicate(true))
    # Recover internally copied samples even if an older library index was lost.
    var directory := DirAccess.open(SAMPLES_DIRECTORY)
    if directory == null:
        return
    directory.list_dir_begin()
    var file_name := directory.get_next()
    while not file_name.is_empty():
        if not directory.current_is_dir() and file_name.get_extension().to_lower() == "wav":
            var path := "%s/%s" % [SAMPLES_DIRECTORY, file_name]
            var found := false
            for entry in sample_library_entries:
                if str(entry.get("path", "")) == path:
                    found = true
                    break
            if not found:
                sample_library_entries.append({"path": path, "name": file_name.get_basename(),
                    "root": 60, "favorite": false, "craft": true, "waveform": PackedFloat32Array()})
        file_name = directory.get_next()
    directory.list_dir_end()

func _save_sample_library() -> void:
    var config := ConfigFile.new()
    config.set_value("library", "entries", sample_library_entries)
    config.save(SAMPLE_LIBRARY_PATH)

func _apply_sound_patch() -> void:
    if synth == null or current_sound_patch.is_empty():
        return
    var tone := clampf(float(current_sound_patch.get("macro_tone", 0.5)), 0.0, 1.0)
    var movement := clampf(float(current_sound_patch.get("macro_movement", 0.0)), 0.0, 1.0)
    var space := clampf(float(current_sound_patch.get("macro_space", 0.0)), 0.0, 1.0)
    var macro_harmonics := clampf(float(current_sound_patch["harmonic_mix"]) + ((tone - 0.5) * 0.3), 0.0, 1.0)
    var macro_cutoff := clampf(float(current_sound_patch["cutoff"]) * pow(2.0, (tone - 0.5) * 1.4), 40.0, 20000.0)
    if synth.has_method("set_oscillator_extended"):
        synth.set_oscillator_extended(
            int(current_sound_patch["waveform"]),
            macro_harmonics,
            float(current_sound_patch["noise_mix"]),
            float(current_sound_patch["drift"]),
            float(current_sound_patch["glide"]),
            bool(current_sound_patch["phase_reset"]))
    elif synth.has_method("set_oscillator"):
        synth.set_oscillator(
            int(current_sound_patch["waveform"]),
            macro_harmonics,
            float(current_sound_patch["noise_mix"]))
    elif synth.has_method("set_waveform"):
        synth.set_waveform(int(current_sound_patch["waveform"]))
    if synth.has_method("set_instrument_model"):
        synth.set_instrument_model(int(current_sound_patch.get("instrument_model", 0)))
    if synth.has_method("set_envelope"):
        synth.set_envelope(
            float(current_sound_patch["attack"]),
            float(current_sound_patch["decay"]),
            float(current_sound_patch["sustain"]),
            float(current_sound_patch["release"]))
    if synth.has_method("set_filter"):
        synth.set_filter(
            int(current_sound_patch["filter_mode"]),
            macro_cutoff,
            float(current_sound_patch["resonance"]),
            float(current_sound_patch["filter_env"]))
    if synth.has_method("set_filter_envelope"):
        synth.set_filter_envelope(
            float(current_sound_patch["filter_attack"]),
            float(current_sound_patch["filter_decay"]),
            float(current_sound_patch["filter_sustain"]),
            float(current_sound_patch["filter_release"]))
    if synth.has_method("set_mod_lfo"):
        for lfo_index in range(1, 3):
            var prefix := "lfo%d_" % lfo_index
            synth.set_mod_lfo(
                lfo_index - 1,
                int(current_sound_patch[prefix + "shape"]),
                _synced_rate(prefix + "rate", prefix + "sync"),
                int(current_sound_patch[prefix + "destination"]),
                clampf(float(current_sound_patch[prefix + "amount"]) + (movement * 0.18), 0.0, 1.0),
                bool(current_sound_patch[prefix + "retrigger"]))
    elif synth.has_method("set_lfo"):
        synth.set_lfo(_synced_rate("lfo_rate", "lfo_sync"),
            float(current_sound_patch["lfo_pitch"]), float(current_sound_patch["lfo_filter"]))
    if synth.has_method("set_chorus"):
        synth.set_chorus(
            clampf(float(current_sound_patch["chorus_mix"]) + (movement * 0.22), 0.0, 1.0),
            _synced_rate("chorus_rate", "chorus_sync"),
            float(current_sound_patch["chorus_depth"]))
    if synth.has_method("set_tremolo"):
        synth.set_tremolo(
            clampf(float(current_sound_patch["tremolo_depth"]) + (movement * 0.12), 0.0, 1.0),
            _synced_rate("tremolo_rate", "tremolo_sync"))
    if synth.has_method("set_delay"):
        synth.set_delay(
            clampf(float(current_sound_patch["delay_mix"]) + (space * 0.22), 0.0, 0.75),
            _synced_delay_time(),
            float(current_sound_patch["delay_feedback"]))
    if synth.has_method("set_reverb_extended"):
        synth.set_reverb_extended(
            int(current_sound_patch["reverb_type"]),
            clampf(float(current_sound_patch["reverb_mix"]) + (space * 0.30), 0.0, 0.75),
            float(current_sound_patch["reverb_size"]),
            float(current_sound_patch["reverb_damping"]),
            float(current_sound_patch["reverb_decay"]),
            float(current_sound_patch["reverb_pre_delay"]),
            float(current_sound_patch["reverb_low_cut"]),
            float(current_sound_patch["reverb_high_cut"]),
            float(current_sound_patch["reverb_tone"]),
            float(current_sound_patch["reverb_gain"]),
            bool(current_sound_patch["reverb_late"]))
    elif synth.has_method("set_reverb"):
        synth.set_reverb(
            int(current_sound_patch["reverb_type"]),
            clampf(float(current_sound_patch["reverb_mix"]) + (space * 0.30), 0.0, 0.75),
            float(current_sound_patch["reverb_size"]),
            float(current_sound_patch["reverb_damping"]))
    _apply_extra_effects(movement)
    for layer in range(2):
        var prefix := "sample%d_" % (layer + 1)
        var sample_path := str(current_sound_patch.get(prefix + "path", ""))
        _ensure_sample_loaded(layer, sample_path)
        if synth.has_method("set_sample_layer_settings"):
            synth.set_sample_layer_settings(
                layer, bool(current_sound_patch.get(prefix + "enabled", false)) and not sample_path.is_empty(),
                int(current_sound_patch.get(prefix + "root", 60)),
                float(current_sound_patch.get(prefix + "gain", 0.75)),
                float(current_sound_patch.get(prefix + "tune", 0.0)),
                float(current_sound_patch.get(prefix + "start", 0.0)),
                float(current_sound_patch.get(prefix + "end", 1.0)),
                int(current_sound_patch.get(prefix + "loop", 0)),
                bool(current_sound_patch.get(prefix + "reverse", false)),
                bool(current_sound_patch.get(prefix + "follow_pitch", true)),
                bool(current_sound_patch.get(prefix + "velocity", true)),
                float(current_sound_patch.get(prefix + "attack", 0.002)),
                float(current_sound_patch.get(prefix + "decay", 0.12)),
                float(current_sound_patch.get(prefix + "sustain", 1.0)),
                float(current_sound_patch.get(prefix + "release", 0.25)),
                float(current_sound_patch.get("synth_level", 1.0)))

func _ensure_sample_loaded(layer: int, path: String) -> void:
    if synth == null or not synth.has_method("load_sample_layer"):
        return
    if path.is_empty():
        if loaded_sample_paths[layer] != "":
            synth.clear_sample_layer(layer)
            loaded_sample_paths[layer] = ""
        return
    if loaded_sample_paths[layer] == path:
        return
    if bool(synth.load_sample_layer(layer, path)):
        loaded_sample_paths[layer] = path
    else:
        loaded_sample_paths[layer] = ""

func _sync_index(value: float, minimum: float, maximum: float) -> int:
    return clampi(int(round(inverse_lerp(minimum, maximum, clampf(value, minimum, maximum)) * 4.0)), 0, 4)

func _synced_rate(value_key: String, sync_key: String) -> float:
    var value := float(current_sound_patch[value_key])
    if not bool(current_sound_patch.get(sync_key, false)):
        return value
    var limits := {
        "lfo_rate": Vector2(0.05, 20.0),
        "lfo1_rate": Vector2(0.05, 20.0),
        "lfo2_rate": Vector2(0.05, 20.0),
        "chorus_rate": Vector2(0.05, 5.0),
        "tremolo_rate": Vector2(0.1, 20.0),
        "phaser_rate": Vector2(0.05, 5.0),
        "flanger_rate": Vector2(0.05, 5.0),
    }
    var limit: Vector2 = limits[value_key]
    var normalized := inverse_lerp(log(limit.x), log(limit.y), log(clampf(value, limit.x, limit.y)))
    var divisions: Array[float]
    if value_key == "tremolo_rate":
        divisions = [0.125, 0.25, 0.5, 1.0, 1.5, 2.0, 3.0, 4.0, 6.0, 8.0, 12.0]
    else:
        divisions = [0.25, 0.5, 1.0, 2.0, 4.0]
    var index := clampi(int(round(normalized * float(divisions.size() - 1))), 0, divisions.size() - 1)
    var cycles_per_beat: float = divisions[index]
    return clampf((float(bpm) / 60.0) * cycles_per_beat, limit.x, limit.y)

func _synced_delay_time() -> float:
    var value := float(current_sound_patch["delay_time"])
    if not bool(current_sound_patch.get("delay_sync", false)):
        return value
    var index := _sync_index(value, 0.04, 0.65)
    var beats: float = [0.25, 0.5, 1.0, 2.0, 4.0][index]
    return clampf((60.0 / float(bpm)) * beats, 0.04, 2.0)

func _synced_compressor_release() -> float:
    var value := float(current_sound_patch.get("compressor_release", 0.09))
    if not bool(current_sound_patch.get("compressor_sync", false)):
        return value
    var normalized := inverse_lerp(log(0.02), log(2.0), log(clampf(value, 0.02, 2.0)))
    var index := clampi(int(round(normalized * 4.0)), 0, 4)
    var beats: float = [0.25, 0.5, 1.0, 2.0, 4.0][index]
    return clampf((60.0 / float(bpm)) * beats, 0.02, 8.0)

func _apply_extra_effects(movement: float) -> void:
    if synth.has_method("set_extra_effects"):
        synth.set_extra_effects(
            float(current_sound_patch["drive"]), float(current_sound_patch["compressor"]),
            float(current_sound_patch["eq_low"]), float(current_sound_patch["eq_mid"]),
            float(current_sound_patch["eq_high"]),
            float(current_sound_patch["eq_low_freq"]), float(current_sound_patch["eq_mid_freq"]),
            float(current_sound_patch["eq_high_freq"]), float(current_sound_patch["bitcrusher"]),
            clampf(float(current_sound_patch["phaser_mix"]) + movement * 0.12, 0.0, 1.0),
            _synced_rate("phaser_rate", "phaser_sync"),
            clampf(float(current_sound_patch["flanger_mix"]) + movement * 0.12, 0.0, 1.0),
            _synced_rate("flanger_rate", "flanger_sync"), float(current_sound_patch["tape_wobble"]),
            float(current_sound_patch["stereo_width"]))
    if synth.has_method("set_compressor"):
        synth.set_compressor(
            float(current_sound_patch["compressor"]),
            float(current_sound_patch["compressor_threshold"]),
            float(current_sound_patch["compressor_ratio"]),
            float(current_sound_patch["compressor_attack"]),
            _synced_compressor_release(),
            float(current_sound_patch["compressor_knee"]),
            float(current_sound_patch["compressor_makeup"]))
    elif synth.has_method("set_compressor_release"):
        synth.set_compressor_release(_synced_compressor_release())
    if synth.has_method("set_phaser"):
        synth.set_phaser(
            clampf(float(current_sound_patch["phaser_mix"]) + movement * 0.12, 0.0, 1.0),
            _synced_rate("phaser_rate", "phaser_sync"),
            float(current_sound_patch["phaser_depth"]),
            float(current_sound_patch["phaser_center"]),
            float(current_sound_patch["phaser_feedback"]))
    if synth.has_method("set_flanger"):
        synth.set_flanger(
            clampf(float(current_sound_patch["flanger_mix"]) + movement * 0.12, 0.0, 1.0),
            _synced_rate("flanger_rate", "flanger_sync"),
            float(current_sound_patch["flanger_depth"]),
            float(current_sound_patch["flanger_delay"]),
            float(current_sound_patch["flanger_feedback"]))

func _load_settings() -> void:
    var config := ConfigFile.new()
    if config.load(SETTINGS_PATH) != OK:
        return
    gain_db = clampf(float(config.get_value("audio", "gain_db", gain_db)), GainKnob.MIN_DB, GainKnob.MAX_DB)
    bpm = clampi(int(config.get_value("tempo", "bpm", bpm)), MIN_BPM, MAX_BPM)
    metronome_enabled = bool(config.get_value("tempo", "metronome_enabled", metronome_enabled))
    voice_leading = bool(config.get_value("harmony", "voice_leading", voice_leading))
    single_chord = bool(config.get_value("harmony", "single_chord", single_chord))
    color_wet_mode = str(config.get_value("play", "color_wheel_mode", "sticky")) == "wet"
    color_bank = clampi(int(config.get_value("play", "color_bank", color_bank)), 0, 2)
    haptic_intensity = clampf(float(config.get_value("ui", "haptic_intensity", haptic_intensity)), 0.0, 1.0)
    octave = clampi(int(config.get_value("harmony", "octave", octave)), MIN_OCTAVE, MAX_OCTAVE)
    var saved_layout := str(config.get_value("ui", "keyboard_layout", keyboard_layout))
    keyboard_layout = saved_layout if saved_layout in ["standard", "radial", "lover", "halo"] else "standard"
    left_handed = bool(config.get_value("ui", "left_handed", left_handed))
    var saved_play_effect := str(config.get_value("play", "effect", PLAY_EFFECTS[play_effect_index])).to_upper()
    if saved_play_effect == "PLAY":
        saved_play_effect = "CHORD"
    play_effect_index = maxi(0, PLAY_EFFECTS.find(saved_play_effect))
    chord_note_count = clampi(
        int(config.get_value("play", "chord_note_count", chord_note_count)),
        MIN_CHORD_NOTES,
        MAX_CHORD_NOTES)
    chord_offset_enabled = bool(config.get_value("play", "chord_offset_enabled", chord_offset_enabled))
    chord_offset_ms = clampf(
        float(config.get_value("play", "chord_offset_ms", chord_offset_ms)),
        0.0,
        MAX_CHORD_OFFSET_MS)
    strum_note_count = clampi(
        int(config.get_value("play", "strum_note_count", strum_note_count)),
        MIN_STRUM_NOTES,
        MAX_STRUM_NOTES)
    strum_tone_offset = clampf(
        float(config.get_value("play", "strum_tone_offset", strum_tone_offset)),
        0.0,
        1.0)
    strum_polyphonic = bool(config.get_value("play", "strum_polyphonic", strum_polyphonic))
    arp_rate_index = clampi(int(config.get_value("play", "arp_rate_index", arp_rate_index)), 0, 4)
    arp_direction_index = clampi(int(config.get_value("play", "arp_direction_index", arp_direction_index)), 0, 3)
    arp_octaves = clampi(int(config.get_value("play", "arp_octaves", arp_octaves)), 1, 3)
    arp_swing = clampf(float(config.get_value("play", "arp_swing", arp_swing)), 0.0, 0.6)
    arp_cut_notes = bool(config.get_value("play", "arp_cut_notes", arp_cut_notes))
    arp_style = str(config.get_value("play", "arp_style", arp_style))
    if arp_style not in ["classic", "waterfall"]:
        arp_style = "classic"
    max_voice_count = clampi(
        int(config.get_value("audio", "max_voices", max_voice_count)),
        MIN_MAX_VOICES,
        MAX_MAX_VOICES)
    var saved_buffer_bursts := int(config.get_value("audio", "buffer_bursts", audio_buffer_bursts))
    audio_buffer_bursts = saved_buffer_bursts if saved_buffer_bursts in AUDIO_BUFFER_BURSTS else 3
    var saved_inversions: Variant = config.get_value("harmony", "degree_inversions", degree_inversions)
    if saved_inversions is Dictionary:
        degree_inversions = (saved_inversions as Dictionary).duplicate(true)
    current_sound_name = str(config.get_value("sound", "name", current_sound_name))
    var saved_patch: Variant = config.get_value("sound", "patch", current_sound_patch)
    if saved_patch is Dictionary:
        current_sound_patch = _complete_sound_patch(saved_patch as Dictionary)
    if int(config.get_value("sound", "factory_version", 0)) < FACTORY_SOUND_VERSION:
        for preset in factory_sound_presets:
            if str(preset["name"]) == current_sound_name:
                current_sound_patch = (preset["patch"] as Dictionary).duplicate(true)
                break

func _save_settings() -> void:
    var config := ConfigFile.new()
    config.set_value("audio", "gain_db", gain_db)
    config.set_value("audio", "max_voices", max_voice_count)
    config.set_value("audio", "buffer_bursts", audio_buffer_bursts)
    config.set_value("tempo", "bpm", bpm)
    config.set_value("tempo", "metronome_enabled", metronome_enabled)
    config.set_value("harmony", "voice_leading", voice_leading)
    config.set_value("harmony", "single_chord", single_chord)
    config.set_value("harmony", "octave", octave)
    config.set_value("harmony", "degree_inversions", degree_inversions)
    config.set_value("play", "color_wheel_mode", "wet" if color_wet_mode else "sticky")
    config.set_value("play", "color_bank", color_bank)
    config.set_value("play", "effect", PLAY_EFFECTS[play_effect_index])
    config.set_value("play", "chord_note_count", chord_note_count)
    config.set_value("play", "chord_offset_enabled", chord_offset_enabled)
    config.set_value("play", "chord_offset_ms", chord_offset_ms)
    config.set_value("play", "strum_note_count", strum_note_count)
    config.set_value("play", "strum_tone_offset", strum_tone_offset)
    config.set_value("play", "strum_polyphonic", strum_polyphonic)
    config.set_value("play", "arp_rate_index", arp_rate_index)
    config.set_value("play", "arp_direction_index", arp_direction_index)
    config.set_value("play", "arp_octaves", arp_octaves)
    config.set_value("play", "arp_swing", arp_swing)
    config.set_value("play", "arp_cut_notes", arp_cut_notes)
    config.set_value("play", "arp_style", arp_style)
    config.set_value("ui", "keyboard_layout", keyboard_layout)
    config.set_value("ui", "left_handed", left_handed)
    config.set_value("ui", "haptic_intensity", haptic_intensity)
    config.set_value("sound", "name", current_sound_name)
    config.set_value("sound", "patch", current_sound_patch)
    config.set_value("sound", "factory_version", FACTORY_SOUND_VERSION)
    config.save(SETTINGS_PATH)

func _on_bpm_changed(value: int) -> void:
    bpm = clampi(value, MIN_BPM, MAX_BPM)
    if synth != null and synth.has_method("set_bpm"):
        synth.set_bpm(bpm)
    _record_performance_event("tempo", {"bpm": bpm})
    _apply_tempo_synced_parameters()

func _apply_tempo_synced_parameters() -> void:
    if synth == null or current_sound_patch.is_empty():
        return
    if synth.has_method("set_mod_lfo"):
        for lfo_index in range(1, 3):
            var prefix := "lfo%d_" % lfo_index
            if bool(current_sound_patch.get(prefix + "sync", false)):
                synth.set_mod_lfo(lfo_index - 1, int(current_sound_patch[prefix + "shape"]),
                    _synced_rate(prefix + "rate", prefix + "sync"),
                    int(current_sound_patch[prefix + "destination"]),
                    float(current_sound_patch[prefix + "amount"]),
                    bool(current_sound_patch[prefix + "retrigger"]))
    elif bool(current_sound_patch.get("lfo_sync", false)) and synth.has_method("set_lfo"):
        synth.set_lfo(_synced_rate("lfo_rate", "lfo_sync"),
            float(current_sound_patch["lfo_pitch"]), float(current_sound_patch["lfo_filter"]))
    if bool(current_sound_patch.get("chorus_sync", false)) and synth.has_method("set_chorus"):
        synth.set_chorus(float(current_sound_patch["chorus_mix"]),
            _synced_rate("chorus_rate", "chorus_sync"), float(current_sound_patch["chorus_depth"]))
    if bool(current_sound_patch.get("tremolo_sync", false)) and synth.has_method("set_tremolo"):
        synth.set_tremolo(float(current_sound_patch["tremolo_depth"]),
            _synced_rate("tremolo_rate", "tremolo_sync"))
    if bool(current_sound_patch.get("delay_sync", false)) and synth.has_method("set_delay"):
        synth.set_delay(float(current_sound_patch["delay_mix"]),
            _synced_delay_time(), float(current_sound_patch["delay_feedback"]))
    if (bool(current_sound_patch.get("compressor_sync", false)) or
            bool(current_sound_patch.get("phaser_sync", false)) or
            bool(current_sound_patch.get("flanger_sync", false))):
        _apply_extra_effects(clampf(float(current_sound_patch.get("macro_movement", 0.0)), 0.0, 1.0))

func _toggle_metronome() -> void:
    metronome_enabled = not metronome_enabled
    bpm_control.set_metronome_enabled(metronome_enabled)
    if synth != null and synth.has_method("set_metronome_enabled"):
        synth.set_metronome_enabled(metronome_enabled)
    _trigger_haptic(18, 0.8)
    _save_settings()

func _normalize_degree_inversions() -> void:
    var normalized: Dictionary = {}
    for degree in range(1, 8):
        normalized[degree] = clampi(int(degree_inversions.get(
            degree, degree_inversions.get(str(degree), 0))), -2, 2)
    degree_inversions = normalized
    if not inversion_editing:
        draft_inversions = degree_inversions.duplicate(true)

func _toggle_key_overlay() -> void:
    if key_overlay.visible and inversion_editing:
        _cancel_inversion_edit()
    key_overlay.visible = not key_overlay.visible
    if key_overlay.visible:
        _refresh_key_family_button()

func _close_key_overlay() -> void:
    if inversion_editing:
        _cancel_inversion_edit()
    key_overlay.visible = false

func _on_key_overlay_backdrop_input(event: InputEvent) -> void:
    var dismiss: bool = event is InputEventScreenTouch and event.pressed
    dismiss = dismiss or (event is InputEventMouseButton and
        event.button_index == MOUSE_BUTTON_LEFT and event.pressed)
    if not dismiss:
        return
    if key_overlay_backdrop != null:
        key_overlay_backdrop.accept_event()
    if inversion_editing:
        return
    _close_key_overlay()

func _on_key_button_down() -> void:
    key_swipe_tracking = true
    key_swipe_consumed = false
    key_swipe_accumulator = 0.0

func _on_key_button_up() -> void:
    key_swipe_tracking = false

func _on_key_button_gui_input(event: InputEvent) -> void:
    if not key_swipe_tracking:
        return
    if event is InputEventScreenDrag:
        _process_key_swipe_delta(event.relative.x)
    elif event is InputEventMouseMotion and Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
        _process_key_swipe_delta(event.relative.x)

func _process_key_swipe_delta(delta_x: float) -> void:
    const STEP_DISTANCE := 30.0
    key_swipe_accumulator += delta_x
    while absf(key_swipe_accumulator) >= STEP_DISTANCE:
        var direction := 1 if key_swipe_accumulator > 0.0 else -1
        key_swipe_accumulator -= STEP_DISTANCE * direction
        key_swipe_consumed = true
        _scroll_tonic(direction)

func _on_key_button_pressed() -> void:
    if key_swipe_consumed:
        key_swipe_consumed = false
        return
    _toggle_key_overlay()

func _scroll_tonic(delta: int) -> void:
    if delta == 0:
        return
    _set_tonic(posmod(tonic + delta, KEY_NAMES.size()), false)
    _trigger_haptic(HAPTIC_KEY_DURATION_MS, 0.72)

func _toggle_scale_family() -> void:
    _select_family(not minor)

func _refresh_key_family_button() -> void:
    if key_family_button == null:
        return
    key_family_button.text = "MINOR" if minor else "MAJOR"
    key_family_button.add_theme_stylebox_override("normal", _rounded_box(Color("#343840"), 12.0))
    key_family_button.add_theme_stylebox_override("hover", _rounded_box(Color("#40444D"), 12.0))

func _begin_inversion_edit() -> void:
    if inversion_editing:
        return
    _release_all_performance()
    draft_inversions = degree_inversions.duplicate(true)
    inversion_editing = true
    _set_inversion_surface_access(true)
    performance.set_inversions(draft_inversions)
    performance.set_inversion_mode(true)
    _refresh_inversion_actions()

func _confirm_inversion_edit() -> void:
    if not inversion_editing:
        return
    _release_all_performance()
    degree_inversions = draft_inversions.duplicate(true)
    inversion_editing = false
    _set_inversion_surface_access(false)
    performance.set_inversion_mode(false)
    performance.set_inversions(degree_inversions)
    _refresh_inversion_actions()
    _refresh_harmony_labels()
    _save_settings()

func _cancel_inversion_edit() -> void:
    if not inversion_editing:
        return
    _release_all_performance()
    draft_inversions = degree_inversions.duplicate(true)
    inversion_editing = false
    _set_inversion_surface_access(false)
    performance.set_inversion_mode(false)
    performance.set_inversions(degree_inversions)
    _refresh_inversion_actions()
    _refresh_harmony_labels()

func _set_inversion_surface_access(enabled: bool) -> void:
    if performance == null:
        return
    if enabled:
        inversion_surface_restore_index = performance.get_index()
        inversion_surface_restore_z_index = performance.z_index
        # The outside-tap backdrop is modal during the Key screen. Put only the
        # performance surface above it while editing so degree taps and drags
        # reach the keys, while unrelated controls remain safely blocked.
        if key_overlay_backdrop != null:
            performance.z_index = maxi(performance.z_index, key_overlay_backdrop.z_index + 1)
            if performance.get_parent() == self and key_overlay_backdrop.get_parent() == self:
                var backdrop_index := key_overlay_backdrop.get_index()
                if performance.get_index() < backdrop_index:
                    backdrop_index -= 1
                move_child(performance, backdrop_index + 1)
        return
    performance.z_index = inversion_surface_restore_z_index
    if inversion_surface_restore_index >= 0 and performance.get_parent() == self:
        move_child(performance, clampi(inversion_surface_restore_index, 0, get_child_count() - 1))
    inversion_surface_restore_index = -1

func _refresh_inversion_actions() -> void:
    if inversion_button != null:
        inversion_button.visible = not inversion_editing
    if inversion_actions_container != null:
        inversion_actions_container.visible = inversion_editing

func _clear_inversions() -> void:
    _release_all_performance()
    var cleared: Dictionary = {}
    for degree in range(1, 8):
        cleared[degree] = 0
    if inversion_editing:
        draft_inversions = cleared
        performance.set_inversions(draft_inversions)
    else:
        degree_inversions = cleared
        draft_inversions = cleared.duplicate(true)
        performance.set_inversions(degree_inversions)
        _save_settings()
    _refresh_harmony_labels()
    _trigger_haptic(HAPTIC_KEY_DURATION_MS, 0.72)

func _on_pad_inversion_changed(degree: int, inversion: int) -> void:
    if not inversion_editing:
        return
    draft_inversions[degree] = clampi(inversion, -2, 2)
    _trigger_haptic(HAPTIC_KEY_DURATION_MS, 0.72)
    if synth != null:
        synth.chord_morph(degree, current_color, 0.85, _inversion_for_degree(degree))
        _record_chord_event("chord_morph", degree, current_color, _inversion_for_degree(degree))
    chord_label.text = _chord_name(degree)
    detail_label.text = _degree_detail(degree)

func _inversion_for_degree(degree: int) -> int:
    var values := draft_inversions if inversion_editing else degree_inversions
    return clampi(int(values.get(degree, 0)), -2, 2)

func _degree_detail(degree: int) -> String:
    var inversion := _inversion_for_degree(degree)
    return "DEGREE %d" % degree if inversion == 0 else "DEGREE %d · INVERSION %d" % [degree, inversion]

func _release_all_performance() -> void:
    chord_press_order.clear()
    single_chord_degree = 0
    strum_last_notes.clear()
    strum_active_strings.clear()
    strum_event_queue.clear()
    arp_held_degrees.clear()
    arp_active_degree = 0
    arp_step = 0
    arp_next_step_msec = 0.0
    pattern_active_degree = 0
    pattern_step = 0
    pattern_next_step_msec = 0.0
    pattern_note_off_msec = 0.0
    pattern_test_active = false
    pattern_test_step = 0
    pattern_test_next_step_msec = 0.0
    pattern_test_note_off_msec = 0.0
    _refresh_pattern_test_button()
    if pattern_grid != null:
        pattern_grid.set_playhead(-1)
    if performance != null:
        performance.release_all()
    # release_all() can emit queued strum-off events; the explicit all-notes
    # command below supersedes them during mode/screen transitions.
    strum_event_queue.clear()
    if synth != null:
        synth.all_notes_off()
        _record_performance_event("all_off")

func _select_tonic(pitch_class: int) -> void:
    _set_tonic(pitch_class, true)

func _set_tonic(pitch_class: int, close_overlay: bool) -> void:
    if inversion_editing:
        _cancel_inversion_edit()
    tonic = posmod(pitch_class, KEY_NAMES.size())
    if synth != null:
        synth.set_tonic(tonic)
    _release_all_performance()
    _record_performance_event("harmony", {"tonic": tonic, "minor": minor, "octave": octave})
    _refresh_harmony_labels()
    if close_overlay:
        key_overlay.visible = false
    _save_settings()

func _select_family(use_minor: bool) -> void:
    minor = use_minor
    if synth != null:
        synth.set_minor(minor)
    _release_all_performance()
    _record_performance_event("harmony", {"tonic": tonic, "minor": minor, "octave": octave})
    _refresh_harmony_labels()
    _refresh_key_family_button()
    _save_settings()

func _on_sound_button_down() -> void:
    pass

func _on_sound_button_up() -> void:
    pass

func _on_sound_button_pressed() -> void:
    _cycle_sound()

func _on_sound_hold_timeout() -> void:
    pass

func _on_play_button_down() -> void:
    pass

func _on_play_button_up() -> void:
    pass

func _on_play_button_pressed() -> void:
    _cycle_play_effect()

func _on_play_hold_timeout() -> void:
    _open_action_settings()

func _open_action_settings() -> void:
    if _is_pattern_mode():
        _open_pattern_screen()
    elif _is_arp_mode():
        _open_arp_settings()
    elif _is_strum_mode():
        _open_strum_settings()
    else:
        _open_chord_settings()

func _open_chord_settings() -> void:
    if inversion_editing:
        _cancel_inversion_edit()
    _release_all_performance()
    key_overlay.visible = false
    settings_screen.visible = false
    sound_designer.visible = false
    strum_settings_screen.visible = false
    arp_settings_screen.visible = false
    pattern_screen.visible = false
    chord_settings_screen.visible = true

func _close_chord_settings() -> void:
    chord_settings_screen.visible = false

func _chord_note_count_label() -> String:
    return "%d NOTES · MINIMUM" % chord_note_count

func _on_chord_note_count_changed(value: float) -> void:
    chord_note_count = clampi(int(round(value)), MIN_CHORD_NOTES, MAX_CHORD_NOTES)
    if chord_note_value_label != null:
        chord_note_value_label.text = _chord_note_count_label()
    _release_all_performance()
    if synth != null and synth.has_method("set_chord_note_count"):
        synth.set_chord_note_count(chord_note_count)
    _record_performance_event("harmony", {
        "tonic": tonic, "minor": minor, "octave": octave,
        "chord_note_count": chord_note_count,
    })
    _save_settings()

func _toggle_chord_offset() -> void:
    chord_offset_enabled = not chord_offset_enabled
    _refresh_chord_offset_controls()
    _apply_chord_humanize()
    _save_settings()

func _on_chord_offset_changed(value: float) -> void:
    chord_offset_ms = clampf(value, 0.0, MAX_CHORD_OFFSET_MS)
    _refresh_chord_offset_controls()
    _apply_chord_humanize()
    _save_settings()

func _refresh_chord_offset_controls() -> void:
    if chord_offset_button != null:
        _style_toggle_button(chord_offset_button, "OFFSET", chord_offset_enabled)
    if chord_offset_value_label != null:
        chord_offset_value_label.text = "%d MS MAX" % int(round(chord_offset_ms))
    if chord_offset_slider != null and not is_equal_approx(chord_offset_slider.value, chord_offset_ms):
        chord_offset_slider.set_value_no_signal(chord_offset_ms)

func _apply_chord_humanize() -> void:
    if synth == null or not synth.has_method("set_chord_humanize_ms"):
        return
    var active_ms := chord_offset_ms if chord_offset_enabled and _is_chord_mode() else 0.0
    synth.set_chord_humanize_ms(active_ms)

func _open_strum_settings() -> void:
    if inversion_editing:
        _cancel_inversion_edit()
    _release_all_performance()
    _record_performance_event("harmony", {"tonic": tonic, "minor": minor, "octave": octave})
    key_overlay.visible = false
    settings_screen.visible = false
    sound_designer.visible = false
    chord_settings_screen.visible = false
    arp_settings_screen.visible = false
    pattern_screen.visible = false
    strum_settings_screen.visible = true

func _close_strum_settings() -> void:
    strum_settings_screen.visible = false

func _open_arp_settings() -> void:
    if inversion_editing:
        _cancel_inversion_edit()
    _release_all_performance()
    key_overlay.visible = false
    settings_screen.visible = false
    sound_designer.visible = false
    chord_settings_screen.visible = false
    strum_settings_screen.visible = false
    pattern_screen.visible = false
    arp_settings_screen.visible = true

func _close_arp_settings() -> void:
    arp_settings_screen.visible = false

func _open_pattern_screen() -> void:
    if inversion_editing:
        _cancel_inversion_edit()
    _release_all_performance()
    key_overlay.visible = false
    settings_screen.visible = false
    sound_designer.visible = false
    chord_settings_screen.visible = false
    strum_settings_screen.visible = false
    arp_settings_screen.visible = false
    pattern_screen.visible = true
    _refresh_pattern_editor()

func _close_pattern_screen() -> void:
    _stop_pattern_test()
    if pattern_rename_overlay != null:
        pattern_rename_overlay.visible = false
    pattern_screen.visible = false

func _select_pattern(pattern: Dictionary) -> void:
    current_pattern_name = str(pattern.get("name", "PATTERN")).to_upper()
    pattern_bars = 4
    pattern_32nd_enabled = bool(pattern.get("thirty_second", false))
    pattern_steps = (pattern.get("steps", []) as Array).duplicate()
    _normalize_pattern_steps()
    pattern_step = 0
    _refresh_pattern_editor()
    _restart_pattern_test_if_active()

func _select_factory_pattern(index: int) -> void:
    if index < 0 or index >= factory_patterns.size():
        return
    _clear_pattern_delete_selection()
    _select_pattern(factory_patterns[index])

func _select_user_pattern(index: int) -> void:
    if index < 0 or index >= user_patterns.size():
        return
    selected_user_pattern_index = index
    pattern_delete_armed = false
    pattern_delete_generation += 1
    _refresh_pattern_delete_button()
    _select_pattern(user_patterns[index])

func _select_pattern_dropdown_item(item_index: int) -> void:
    if pattern_factory_dropdown == null or item_index < 0 or item_index >= pattern_factory_dropdown.item_count:
        return
    var metadata: Variant = pattern_factory_dropdown.get_item_metadata(item_index)
    if not metadata is Dictionary:
        return
    var entry := metadata as Dictionary
    var index := int(entry.get("index", -1))
    if str(entry.get("kind", "")) == "user":
        _select_user_pattern(index)
    else:
        _select_factory_pattern(index)

func _new_pattern() -> void:
    _clear_pattern_delete_selection()
    current_pattern_name = "NEW PATTERN"
    pattern_bars = 4
    pattern_32nd_enabled = false
    pattern_steps.resize(pattern_bars * 32)
    pattern_steps.fill(false)
    pattern_step = 0
    _refresh_pattern_editor()
    _restart_pattern_test_if_active()

func _save_current_pattern() -> void:
    var pattern_number := user_patterns.size() + 1
    if current_pattern_name == "NEW PATTERN" or current_pattern_name.begins_with("CUSTOM "):
        current_pattern_name = "CUSTOM %d" % pattern_number
    var saved := {"name": current_pattern_name.to_pascal_case(), "bars": pattern_bars,
        "thirty_second": pattern_32nd_enabled,
        "steps": pattern_steps.duplicate()}
    var replaced := false
    for index in user_patterns.size():
        if str(user_patterns[index].get("name", "")).to_upper() == current_pattern_name:
            user_patterns[index] = saved
            selected_user_pattern_index = index
            replaced = true
            break
    if not replaced:
        user_patterns.append(saved)
        selected_user_pattern_index = user_patterns.size() - 1
    pattern_delete_armed = false
    pattern_delete_generation += 1
    _save_user_patterns()
    _refresh_pattern_dropdown("user", selected_user_pattern_index)
    _refresh_pattern_editor()
    _refresh_pattern_delete_button()

func _refresh_pattern_dropdown(select_kind: String = "", select_index: int = -1) -> void:
    if pattern_factory_dropdown == null:
        return
    pattern_factory_dropdown.clear()
    pattern_factory_dropdown.add_separator("FACTORY PATTERNS")
    for index in factory_patterns.size():
        var pattern: Dictionary = factory_patterns[index]
        pattern_factory_dropdown.add_item(str(pattern.get("name", "PATTERN")).to_upper())
        var item := pattern_factory_dropdown.item_count - 1
        pattern_factory_dropdown.set_item_metadata(item, {"kind": "factory", "index": index})
    pattern_factory_dropdown.add_separator("USER PATTERNS")
    if user_patterns.is_empty():
        pattern_factory_dropdown.add_item("NO USER PATTERNS YET")
        var empty_item := pattern_factory_dropdown.item_count - 1
        pattern_factory_dropdown.set_item_disabled(empty_item, true)
    else:
        for index in user_patterns.size():
            var pattern: Dictionary = user_patterns[index]
            pattern_factory_dropdown.add_item(str(pattern.get("name", "PATTERN")).to_upper())
            var item := pattern_factory_dropdown.item_count - 1
            pattern_factory_dropdown.set_item_metadata(item, {"kind": "user", "index": index})
    var wanted_kind := select_kind
    var wanted_index := select_index
    if wanted_kind.is_empty():
        wanted_kind = "user" if selected_user_pattern_index >= 0 else "factory"
        wanted_index = selected_user_pattern_index if selected_user_pattern_index >= 0 else 0
    for item in pattern_factory_dropdown.item_count:
        var metadata: Variant = pattern_factory_dropdown.get_item_metadata(item)
        if metadata is Dictionary and str(metadata.get("kind", "")) == wanted_kind and int(metadata.get("index", -1)) == wanted_index:
            pattern_factory_dropdown.select(item)
            return

func _open_pattern_rename() -> void:
    if selected_user_pattern_index < 0 or selected_user_pattern_index >= user_patterns.size():
        _refresh_pattern_delete_button()
        return
    pattern_delete_armed = false
    pattern_delete_generation += 1
    _refresh_pattern_delete_button()
    pattern_rename_field.text = str(user_patterns[selected_user_pattern_index].get("name", "Pattern"))
    pattern_rename_field.select_all()
    pattern_rename_overlay.visible = true
    pattern_rename_field.grab_focus()

func _confirm_pattern_rename() -> void:
    if selected_user_pattern_index < 0 or selected_user_pattern_index >= user_patterns.size():
        pattern_rename_overlay.visible = false
        return
    var old_name := str(user_patterns[selected_user_pattern_index].get("name", "Pattern"))
    var requested := pattern_rename_field.text.strip_edges().left(32)
    if requested.is_empty():
        requested = old_name
    var unique_name := _unique_user_pattern_name(requested, selected_user_pattern_index)
    user_patterns[selected_user_pattern_index]["name"] = unique_name
    current_pattern_name = unique_name.to_upper()
    _save_user_patterns()
    pattern_rename_overlay.visible = false
    _refresh_pattern_dropdown("user", selected_user_pattern_index)
    _refresh_pattern_editor()

func _unique_user_pattern_name(requested: String, ignored_index: int = -1) -> String:
    var base := requested.strip_edges().left(32)
    if base.is_empty():
        base = "Pattern"
    var candidate := base
    var suffix := 2
    while true:
        var collision := false
        for index in user_patterns.size():
            if index != ignored_index and str(user_patterns[index].get("name", "")).nocasecmp_to(candidate) == 0:
                collision = true
                break
        if not collision:
            return candidate
        var suffix_text := " %d" % suffix
        candidate = base.left(32 - suffix_text.length()) + suffix_text
        suffix += 1
    return candidate

func _clear_pattern_delete_selection() -> void:
    selected_user_pattern_index = -1
    pattern_delete_armed = false
    pattern_delete_generation += 1
    _refresh_pattern_delete_button()

func _on_pattern_delete_pressed() -> void:
    if selected_user_pattern_index < 0 or selected_user_pattern_index >= user_patterns.size():
        _refresh_pattern_delete_button()
        return
    if not pattern_delete_armed:
        pattern_delete_armed = true
        pattern_delete_generation += 1
        var generation := pattern_delete_generation
        _refresh_pattern_delete_button()
        _expire_pattern_delete_confirmation(generation)
        return
    _delete_selected_user_pattern()

func _expire_pattern_delete_confirmation(generation: int) -> void:
    if not is_inside_tree():
        return
    var tree := get_tree()
    await tree.create_timer(3.0).timeout
    if generation != pattern_delete_generation or not pattern_delete_armed:
        return
    pattern_delete_armed = false
    _refresh_pattern_delete_button()

func _delete_selected_user_pattern(persist: bool = true) -> bool:
    if selected_user_pattern_index < 0 or selected_user_pattern_index >= user_patterns.size():
        return false
    user_patterns.remove_at(selected_user_pattern_index)
    selected_user_pattern_index = -1
    pattern_delete_armed = false
    pattern_delete_generation += 1
    if persist:
        _save_user_patterns()
    _refresh_pattern_dropdown("factory", 0)
    if not factory_patterns.is_empty():
        _select_pattern(factory_patterns[0])
    else:
        _new_pattern()
    _refresh_pattern_delete_button()
    return true

func _refresh_pattern_delete_button() -> void:
    if pattern_delete_button == null:
        return
    var can_delete := selected_user_pattern_index >= 0 and selected_user_pattern_index < user_patterns.size()
    if pattern_rename_button != null:
        pattern_rename_button.disabled = not can_delete
        pattern_rename_button.add_theme_stylebox_override("disabled", _rounded_box(Color("#25282E"), 29.0))
        pattern_rename_button.add_theme_color_override("font_disabled_color", Color("#666A72"))
    pattern_delete_button.disabled = not can_delete
    pattern_delete_button.text = "CONFIRM" if pattern_delete_armed and can_delete else "DELETE"
    var fill := Color("#B94B55") if pattern_delete_armed and can_delete else (
        Color("#71363D") if can_delete else Color("#25282E"))
    var text_color := INK if can_delete else Color("#666A72")
    pattern_delete_button.add_theme_stylebox_override("normal", _rounded_box(fill, 29.0))
    pattern_delete_button.add_theme_stylebox_override("hover", _rounded_box(fill.lightened(0.06), 29.0))
    pattern_delete_button.add_theme_stylebox_override("pressed", _rounded_box(fill, 29.0))
    pattern_delete_button.add_theme_stylebox_override("disabled", _rounded_box(Color("#25282E"), 29.0))
    pattern_delete_button.add_theme_color_override("font_color", text_color)
    pattern_delete_button.add_theme_color_override("font_hover_color", text_color)
    pattern_delete_button.add_theme_color_override("font_pressed_color", text_color)
    pattern_delete_button.add_theme_color_override("font_disabled_color", Color("#666A72"))

func _change_pattern_bars(delta: int) -> void:
    _set_pattern_bars(pattern_bars + delta)

func _set_pattern_bars(value: int) -> void:
    pattern_bars = clampi(value, 1, 4)
    _normalize_pattern_steps()
    pattern_step = 0
    _refresh_pattern_editor()

func _toggle_pattern_resolution() -> void:
    pattern_32nd_enabled = not pattern_32nd_enabled
    _refresh_pattern_editor()
    _restart_pattern_test_if_active()

func _on_pattern_steps_changed(value: Array) -> void:
    pattern_steps = value.duplicate()

func _normalize_pattern_steps() -> void:
    var wanted := pattern_bars * 32
    while pattern_steps.size() < wanted:
        pattern_steps.append(false)
    if pattern_steps.size() > wanted:
        pattern_steps.resize(wanted)

func _refresh_pattern_editor() -> void:
    _normalize_pattern_steps()
    if pattern_name_label != null:
        pattern_name_label.text = current_pattern_name
    if pattern_bars_label != null:
        pattern_bars_label.text = "%d %s" % [pattern_bars, "BAR" if pattern_bars == 1 else "BARS"]
    if pattern_resolution_button != null:
        pattern_resolution_button.text = "1/32 · ON" if pattern_32nd_enabled else "1/32 · OFF"
        pattern_resolution_button.set_pressed_no_signal(pattern_32nd_enabled)
        _style_pattern_choice(pattern_resolution_button, pattern_32nd_enabled)
    if pattern_grid != null:
        pattern_grid.set_bars(pattern_bars)
        pattern_grid.set_thirty_second_enabled(pattern_32nd_enabled)
        pattern_grid.set_steps(pattern_steps)
    _refresh_pattern_test_button()

func _style_pattern_choice(button: Button, active: bool) -> void:
    var fill := ACCENT if active else Color("#343840")
    var text_color := Color("#17191D") if active else INK
    button.add_theme_stylebox_override("normal", _rounded_box(fill, 22.0))
    button.add_theme_stylebox_override("hover", _rounded_box(fill.lightened(0.06), 22.0))
    button.add_theme_stylebox_override("pressed", _rounded_box(fill, 22.0))
    button.add_theme_color_override("font_color", text_color)
    button.add_theme_color_override("font_hover_color", text_color)
    button.add_theme_color_override("font_pressed_color", text_color)

func _toggle_pattern_test() -> void:
    if pattern_test_active:
        _stop_pattern_test()
        return
    if synth != null:
        # Preview is intentionally monitor-only: it does not enter the
        # performance-event recording stream.
        synth.all_notes_off()
    pattern_test_active = true
    pattern_test_degree = clampi(last_degree, 1, 7)
    pattern_test_step = 0
    pattern_test_next_step_msec = 0.0
    pattern_test_note_off_msec = 0.0
    _refresh_pattern_test_button()
    _trigger_pattern_test_step()

func _stop_pattern_test() -> void:
    var degree := pattern_test_degree
    pattern_test_active = false
    pattern_test_step = 0
    pattern_test_next_step_msec = 0.0
    pattern_test_note_off_msec = 0.0
    if synth != null and degree > 0:
        synth.chord_off(degree)
    if pattern_grid != null:
        pattern_grid.set_playhead(-1)
    _refresh_pattern_test_button()

func _restart_pattern_test_if_active() -> void:
    if not pattern_test_active:
        return
    if synth != null:
        synth.chord_off(pattern_test_degree)
    pattern_test_step = 0
    pattern_test_next_step_msec = 0.0
    pattern_test_note_off_msec = 0.0
    _trigger_pattern_test_step()

func _refresh_pattern_test_button() -> void:
    if pattern_test_button == null:
        return
    pattern_test_button.text = "STOP" if pattern_test_active else "TEST"
    pattern_test_button.set_pressed_no_signal(pattern_test_active)
    _style_pattern_choice(pattern_test_button, pattern_test_active)

func _process_pattern_test() -> void:
    var now := float(Time.get_ticks_msec())
    if pattern_test_note_off_msec > 0.0 and now >= pattern_test_note_off_msec:
        if synth != null:
            synth.chord_off(pattern_test_degree)
        pattern_test_note_off_msec = 0.0
    if pattern_test_next_step_msec <= 0.0 or now >= pattern_test_next_step_msec:
        _trigger_pattern_test_step()

func _trigger_pattern_test_step() -> void:
    if not pattern_test_active or pattern_steps.is_empty():
        return
    var visible_steps_per_bar := 32 if pattern_32nd_enabled else 16
    var visible_step_count := pattern_bars * visible_steps_per_bar
    if visible_step_count <= 0:
        return
    var visible_index := pattern_test_step % visible_step_count
    var bar := visible_index / visible_steps_per_bar
    var local_step := visible_index % visible_steps_per_bar
    var pattern_index := bar * 32 + (local_step if pattern_32nd_enabled else local_step * 2)
    if pattern_grid != null:
        pattern_grid.set_playhead(pattern_index)

    var interval_divisor := 8.0 if pattern_32nd_enabled else 4.0
    var interval := (60000.0 / float(bpm)) / interval_divisor
    var now := float(Time.get_ticks_msec())
    if pattern_index < pattern_steps.size() and bool(pattern_steps[pattern_index]) and synth != null:
        synth.chord_off(pattern_test_degree)
        synth.chord_on(pattern_test_degree, current_color, 0.82,
            _inversion_for_degree(pattern_test_degree))
        pattern_test_note_off_msec = now + interval * 0.72
    pattern_test_step = (pattern_test_step + 1) % visible_step_count
    pattern_test_next_step_msec = now + interval

func _cycle_arp_rate() -> void:
    arp_rate_index = (arp_rate_index + 1) % 5
    _refresh_arp_settings()
    _save_settings()

func _cycle_arp_style() -> void:
    arp_style = "waterfall" if arp_style == "classic" else "classic"
    arp_step = 0
    _refresh_arp_settings()
    _save_settings()

func _cycle_arp_direction() -> void:
    arp_direction_index = (arp_direction_index + 1) % 4
    arp_step = 0
    _refresh_arp_settings()
    _save_settings()

func _on_arp_octaves_changed(value: float) -> void:
    arp_octaves = clampi(int(round(value)), 1, 3)
    arp_step = 0
    _refresh_arp_settings()
    _save_settings()

func _on_arp_swing_changed(value: float) -> void:
    arp_swing = clampf(value / 100.0, 0.0, 0.6)
    _refresh_arp_settings()
    _save_settings()

func _toggle_arp_cut_notes() -> void:
    arp_cut_notes = not arp_cut_notes
    _refresh_arp_settings()
    _save_settings()

func _refresh_arp_settings() -> void:
    if arp_style_button != null:
        arp_style_button.text = "WATERFALL" if arp_style == "waterfall" else "CLASSIC"
        var waterfall := arp_style == "waterfall"
        arp_style_button.add_theme_stylebox_override("normal", _rounded_box(ACCENT if waterfall else Color("#343840"), 27.0))
        arp_style_button.add_theme_color_override("font_color", Color("#17191D") if waterfall else INK)
    if arp_rate_button != null:
        arp_rate_button.text = ["1/4", "1/8", "1/16", "1/8 TRIPLET", "1/16 TRIPLET"][arp_rate_index]
    if arp_direction_button != null:
        arp_direction_button.text = ["UP", "DOWN", "UP / DOWN", "RANDOM"][arp_direction_index]
    if arp_octave_value_label != null:
        arp_octave_value_label.text = "%d OCT" % arp_octaves
    if arp_swing_value_label != null:
        arp_swing_value_label.text = "%d%%" % int(round(arp_swing * 100.0))
    if arp_cut_button != null:
        arp_cut_button.text = "ON" if arp_cut_notes else "OFF"
        arp_cut_button.set_pressed_no_signal(arp_cut_notes)
        var fill := ACCENT if arp_cut_notes else Color("#343840")
        var hover := ACCENT.lightened(0.05) if arp_cut_notes else Color("#40444D")
        var text_color := Color("#17191D") if arp_cut_notes else INK
        arp_cut_button.add_theme_stylebox_override("normal", _rounded_box(fill, 27.0))
        arp_cut_button.add_theme_stylebox_override("hover", _rounded_box(hover, 27.0))
        arp_cut_button.add_theme_stylebox_override("pressed", _rounded_box(fill, 27.0))
        arp_cut_button.add_theme_stylebox_override("hover_pressed", _rounded_box(hover, 27.0))
        arp_cut_button.add_theme_color_override("font_color", text_color)
        arp_cut_button.add_theme_color_override("font_hover_color", text_color)
        arp_cut_button.add_theme_color_override("font_pressed_color", text_color)

func _start_arp_degree(degree: int) -> void:
    arp_held_degrees.erase(degree)
    arp_held_degrees.append(degree)
    if synth != null and arp_active_degree > 0 and arp_active_degree != degree:
        synth.chord_off(arp_active_degree)
        _record_performance_event("chord_off", {"degree": arp_active_degree})
    arp_active_degree = degree
    arp_step = 0
    arp_next_step_msec = 0.0
    _trigger_arp_step()

func _release_arp_degree(degree: int) -> void:
    arp_held_degrees.erase(degree)
    if synth != null:
        synth.chord_off(degree)
        _record_performance_event("chord_off", {"degree": degree})
    if arp_active_degree != degree:
        return
    arp_active_degree = 0
    arp_next_step_msec = 0.0
    if not arp_held_degrees.is_empty():
        arp_active_degree = arp_held_degrees.back()
        arp_step = 0
        _trigger_arp_step()

func _process_arpeggiator() -> void:
    var now := float(Time.get_ticks_msec())
    if arp_next_step_msec <= 0.0 or now >= arp_next_step_msec:
        _trigger_arp_step()

func _trigger_arp_step() -> void:
    if synth == null or arp_active_degree <= 0 or not synth.has_method("chord_strum_note"):
        return
    var base_notes := Array(synth.chord_notes(
        arp_active_degree, current_color, _inversion_for_degree(arp_active_degree)))
    var note_count := clampi(maxi(1, base_notes.size()) * arp_octaves, 1, MAX_STRUM_NOTES)
    var note_index := 0
    match arp_direction_index:
        1:
            note_index = note_count - 1 - (arp_step % note_count)
        2:
            var period := maxi(1, (note_count * 2) - 2)
            var position := arp_step % period
            note_index = position if position < note_count else period - position
        3:
            note_index = randi_range(0, note_count - 1)
        _:
            note_index = arp_step % note_count
    var played := bool(synth.chord_strum_note(
        arp_active_degree, note_index, current_color, 0.82,
        _inversion_for_degree(arp_active_degree), note_count, 0.0,
        not arp_cut_notes or arp_style == "waterfall", arp_style == "waterfall"))
    if played:
        var midi_note := -1
        if synth.has_method("strum_chord_notes"):
            var notes := Array(synth.strum_chord_notes(
                arp_active_degree, current_color, _inversion_for_degree(arp_active_degree), note_count, 0.0))
            if note_index < notes.size():
                midi_note = int(notes[note_index])
        _record_performance_event("strum_note", {
            "degree": arp_active_degree, "note_index": note_index,
            "string_count": note_count, "tone_offset": 0.0,
            "color": current_color, "velocity": 0.82,
            "polyphonic": not arp_cut_notes or arp_style == "waterfall",
            "inversion": _inversion_for_degree(arp_active_degree),
            "midi_note": midi_note, "chord_name": _chord_name(arp_active_degree),
        })
    arp_step += 1
    var steps_per_beat: float = [1.0, 2.0, 4.0, 3.0, 6.0][arp_rate_index]
    var interval := (60000.0 / float(bpm)) / steps_per_beat
    var swing_scale := 1.0 + (arp_swing * 0.5) if arp_step % 2 == 1 else 1.0 - (arp_swing * 0.5)
    arp_next_step_msec = float(Time.get_ticks_msec()) + (interval * swing_scale)

func _start_pattern_degree(degree: int) -> void:
    if synth != null and pattern_active_degree > 0 and pattern_active_degree != degree:
        synth.chord_off(pattern_active_degree)
        _record_performance_event("chord_off", {"degree": pattern_active_degree})
    pattern_active_degree = degree
    pattern_step = 0
    pattern_next_step_msec = 0.0
    pattern_note_off_msec = 0.0
    _trigger_pattern_step()

func _release_pattern_degree(degree: int) -> void:
    if degree != pattern_active_degree:
        return
    if synth != null:
        synth.chord_off(degree)
        _record_performance_event("chord_off", {"degree": degree})
    pattern_active_degree = 0
    pattern_next_step_msec = 0.0
    pattern_note_off_msec = 0.0
    if pattern_grid != null:
        pattern_grid.set_playhead(-1)
    if not chord_press_order.is_empty():
        _start_pattern_degree(chord_press_order.back())

func _process_pattern() -> void:
    var now := float(Time.get_ticks_msec())
    if pattern_note_off_msec > 0.0 and now >= pattern_note_off_msec:
        if synth != null:
            synth.chord_off(pattern_active_degree)
            _record_performance_event("chord_off", {"degree": pattern_active_degree})
        pattern_note_off_msec = 0.0
    if pattern_next_step_msec <= 0.0 or now >= pattern_next_step_msec:
        _trigger_pattern_step()

func _trigger_pattern_step() -> void:
    if pattern_active_degree <= 0 or pattern_steps.is_empty():
        return
    var now := float(Time.get_ticks_msec())
    var interval := (60000.0 / float(bpm)) / 8.0
    var index := pattern_step % pattern_steps.size()
    if pattern_grid != null:
        pattern_grid.set_playhead(index)
    var step_enabled := bool(pattern_steps[index]) and (pattern_32nd_enabled or index % 2 == 0)
    if step_enabled and synth != null:
        synth.chord_off(pattern_active_degree)
        synth.chord_on(pattern_active_degree, current_color, 0.82,
            _inversion_for_degree(pattern_active_degree))
        _record_chord_event("chord_on", pattern_active_degree, current_color,
            _inversion_for_degree(pattern_active_degree))
        pattern_note_off_msec = now + interval * 0.72
    pattern_step = (pattern_step + 1) % pattern_steps.size()
    pattern_next_step_msec = now + interval

func _on_strum_note_count_changed(value: float) -> void:
    strum_note_count = clampi(int(round(value)), MIN_STRUM_NOTES, MAX_STRUM_NOTES)
    if strum_note_value_label != null:
        strum_note_value_label.text = _strum_note_count_label()
    _save_settings()

func _on_strum_tone_offset_changed(value: float) -> void:
    strum_tone_offset = clampf(value / 100.0, 0.0, 1.0)
    if strum_tone_value_label != null:
        strum_tone_value_label.text = _strum_tone_offset_label()
    _save_settings()

func _strum_note_count_label() -> String:
    return "%d %s" % [strum_note_count, "STRING" if strum_note_count == 1 else "STRINGS"]

func _strum_tone_offset_label() -> String:
    var percentage := int(round(strum_tone_offset * 100.0))
    if percentage == 50:
        return "50% · ROOT CENTERED"
    return "%d%% · ROOT %s" % [percentage, "LOWER" if percentage < 50 else "HIGHER"]

func _cycle_sound() -> void:
    var library := _sound_library()
    if library.is_empty():
        return
    sound_cycle_index = (_sound_index(current_sound_name, library) + 1) % library.size()
    var preset: Dictionary = library[sound_cycle_index]
    _select_sound_preset(str(preset["name"]), preset["patch"] as Dictionary)

func _cycle_play_effect() -> void:
    _release_all_performance()
    play_effect_index = (play_effect_index + 1) % PLAY_EFFECTS.size()
    strum_last_notes.clear()
    strum_event_queue.clear()
    arp_held_degrees.clear()
    arp_active_degree = 0
    arp_step = 0
    arp_next_step_msec = 0.0
    if performance != null:
        performance.set_strum_mode(_is_strum_mode())
    _refresh_play_button()
    _save_settings()

func _is_strum_mode() -> bool:
    return PLAY_EFFECTS[play_effect_index] == "STRUM"

func _is_chord_mode() -> bool:
    return PLAY_EFFECTS[play_effect_index] == "CHORD"

func _is_arp_mode() -> bool:
    return PLAY_EFFECTS[play_effect_index] == "ARP"

func _is_pattern_mode() -> bool:
    return PLAY_EFFECTS[play_effect_index] == "PATTERN"

func _refresh_play_button() -> void:
    if play_button != null:
        play_button.text = PLAY_EFFECTS[play_effect_index]
    _apply_chord_humanize()

func _open_sound_designer() -> void:
    if inversion_editing:
        _cancel_inversion_edit()
    _release_all_performance()
    key_overlay.visible = false
    settings_screen.visible = false
    chord_settings_screen.visible = false
    strum_settings_screen.visible = false
    arp_settings_screen.visible = false
    pattern_screen.visible = false
    sound_designer.configure(_sound_library(), current_sound_name, current_sound_patch, sample_library_entries)
    sound_designer.set_designer_context("sound")
    sound_designer.visible = true

func _open_fx_designer() -> void:
    if inversion_editing:
        _cancel_inversion_edit()
    _release_all_performance()
    key_overlay.visible = false
    settings_screen.visible = false
    chord_settings_screen.visible = false
    strum_settings_screen.visible = false
    arp_settings_screen.visible = false
    pattern_screen.visible = false
    sound_designer.configure(_sound_library(), current_sound_name, current_sound_patch, sample_library_entries)
    sound_designer.set_designer_context("fx")
    sound_designer.visible = true

func _on_sound_designer_closed() -> void:
    _save_settings()

func _on_sound_patch_changed(preset_name: String, patch: Dictionary) -> void:
    current_sound_name = preset_name
    current_sound_patch = _complete_sound_patch(patch)
    _apply_sound_patch()
    _refresh_sound_button()

func _on_sound_preset_selected(preset_name: String, patch: Dictionary) -> void:
    _select_sound_preset(preset_name, patch)

func _on_sound_preset_save_requested(preset_name: String, patch: Dictionary) -> void:
    var safe_name := preset_name.strip_edges()
    if safe_name.is_empty():
        return
    for factory in factory_sound_presets:
        if str(factory["name"]).nocasecmp_to(safe_name) == 0:
            safe_name += " Custom"
            break
    var saved := {"name": safe_name, "factory": false, "patch": _complete_sound_patch(patch)}
    var replaced := false
    for index in user_sound_presets.size():
        if str(user_sound_presets[index]["name"]).nocasecmp_to(safe_name) == 0:
            user_sound_presets[index] = saved
            replaced = true
            break
    if not replaced:
        user_sound_presets.append(saved)
    _save_user_sound_presets()
    _select_sound_preset(safe_name, saved["patch"] as Dictionary)
    sound_designer.add_user_preset(safe_name, current_sound_patch)

func _on_sample_import_requested(layer: int, source_path: String) -> void:
    if layer < 0 or layer > 1 or source_path.is_empty():
        return
    DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(SAMPLES_DIRECTORY))
    var source := FileAccess.open(source_path, FileAccess.READ)
    if source == null:
        return
    var original_name := source_path.get_file().get_basename()
    var safe_name := ""
    for character in original_name:
        if character.to_lower() in "abcdefghijklmnopqrstuvwxyz0123456789-_ ":
            safe_name += character
    safe_name = safe_name.strip_edges().replace(" ", "_")
    if safe_name.is_empty():
        safe_name = "sample"
    var stored_path := "%s/%d_%s.wav" % [SAMPLES_DIRECTORY, Time.get_unix_time_from_system(), safe_name]
    var destination := FileAccess.open(stored_path, FileAccess.WRITE)
    if destination == null:
        return
    destination.store_buffer(source.get_buffer(source.get_length()))
    destination.close()
    source.close()
    if synth == null or not synth.has_method("load_sample_layer") or not bool(synth.load_sample_layer(layer, stored_path)):
        DirAccess.remove_absolute(ProjectSettings.globalize_path(stored_path))
        return
    loaded_sample_paths[layer] = stored_path
    var display_name := str(synth.sample_layer_name(layer)) if synth.has_method("sample_layer_name") else original_name
    var duration := float(synth.sample_layer_duration(layer)) if synth.has_method("sample_layer_duration") else 0.0
    var waveform := PackedFloat32Array()
    if synth.has_method("sample_layer_waveform"):
        waveform = synth.sample_layer_waveform(layer, 160)
    var detected_root := int(synth.detect_sample_root_note(layer)) if synth.has_method("detect_sample_root_note") else -1
    sample_library_entries.append({
        "path": stored_path, "name": display_name, "root": detected_root if detected_root >= 0 else 60,
        "favorite": false, "craft": true, "waveform": waveform,
    })
    _save_sample_library()
    sound_designer.set_sample_visual(layer, stored_path, display_name, duration, waveform)
    if detected_root >= 0:
        sound_designer.set_sample_root(layer, detected_root)

func _on_sample_clear_requested(layer: int) -> void:
    if layer < 0 or layer > 1:
        return
    if synth != null and synth.has_method("clear_sample_layer"):
        synth.clear_sample_layer(layer)
    loaded_sample_paths[layer] = ""

func _on_sample_detect_root_requested(layer: int) -> void:
    if synth == null or not synth.has_method("detect_sample_root_note"):
        return
    var note := int(synth.detect_sample_root_note(layer))
    if note >= 0:
        sound_designer.set_sample_root(layer, note)
        var path := str(loaded_sample_paths[layer])
        for index in sample_library_entries.size():
            if str(sample_library_entries[index].get("path", "")) == path:
                sample_library_entries[index]["root"] = note
                _save_sample_library()
                break

func _on_sample_library_flag_changed(path: String, flag: String, enabled: bool) -> void:
    if flag not in ["favorite", "craft"]:
        return
    for index in sample_library_entries.size():
        if str(sample_library_entries[index].get("path", "")) == path:
            sample_library_entries[index][flag] = enabled
            _save_sample_library()
            return

func _select_sound_preset(preset_name: String, patch: Dictionary) -> void:
    current_sound_name = preset_name
    current_sound_patch = _complete_sound_patch(patch)
    sound_cycle_index = _sound_index(current_sound_name, _sound_library())
    _apply_sound_patch()
    _refresh_sound_button()
    _save_settings()

func _refresh_sound_button() -> void:
    if sound_button == null:
        return
    var display_name := current_sound_name.to_upper()
    if display_name.length() > 12:
        display_name = display_name.left(11) + "…"
    sound_button.text = "SOUND · %s" % display_name

func _refresh_harmony_labels() -> void:
    key_label.text = "%s %s" % [KEY_NAMES[tonic], "MINOR" if minor else "MAJOR"]
    var names := {}
    for degree in range(1, 8):
        names[degree] = _chord_name(degree)
    performance.set_chord_names(names)
    performance.set_inversions(draft_inversions if inversion_editing else degree_inversions)

func _chord_name(degree: int) -> String:
    if synth != null:
        return str(synth.chord_name(degree, current_color, _inversion_for_degree(degree)))
    var intervals := MINOR_SCALE if minor else MAJOR_SCALE
    var suffixes := MINOR_SUFFIXES if minor else MAJOR_SUFFIXES
    var root: int = (tonic + int(intervals[degree - 1])) % 12
    var suffix: String = suffixes[degree - 1]
    match current_color:
        1: suffix = "" if suffix != "" else "m"
        2: suffix = "7"
        3: suffix = "m7" if suffix != "" else "maj7"
        4: suffix = "m(add9)" if suffix != "" else "add9"
        5: suffix = "sus4"
        6: suffix = "sus2" if suffix != "" else "6"
        7: suffix = "dim"
        8: suffix = "aug"
    return KEY_NAMES[root] + suffix

func _make_pill(text: String) -> Button:
    var button := Button.new()
    button.text = text
    button.custom_minimum_size = Vector2(132, 54)
    button.add_theme_font_size_override("font_size", 14)
    button.add_theme_color_override("font_color", INK)
    button.add_theme_color_override("font_hover_color", INK)
    button.add_theme_color_override("font_pressed_color", Color("#17191D"))
    button.add_theme_stylebox_override("normal", _rounded_box(PANEL, 27.0))
    button.add_theme_stylebox_override("hover", _rounded_box(Color("#282B31"), 27.0))
    button.add_theme_stylebox_override("pressed", _rounded_box(ACCENT, 27.0))
    return button

func _make_small_button(text: String) -> Button:
    var button := Button.new()
    button.text = text
    button.add_theme_font_size_override("font_size", 13)
    button.add_theme_color_override("font_color", INK)
    button.add_theme_color_override("font_pressed_color", Color("#17191D"))
    button.add_theme_stylebox_override("normal", _rounded_box(Color("#343840"), 12.0))
    button.add_theme_stylebox_override("hover", _rounded_box(Color("#40444D"), 12.0))
    button.add_theme_stylebox_override("pressed", _rounded_box(ACCENT, 12.0))
    return button

func _make_octave_button(text: String) -> Button:
    var button := Button.new()
    button.text = text
    button.custom_minimum_size = Vector2(60, 58)
    button.add_theme_font_size_override("font_size", 24)
    button.add_theme_color_override("font_color", INK)
    button.add_theme_color_override("font_hover_color", INK)
    button.add_theme_color_override("font_pressed_color", Color("#17191D"))
    button.add_theme_stylebox_override("normal", _rounded_box(Color(0, 0, 0, 0), 18.0))
    button.add_theme_stylebox_override("hover", _rounded_box(Color("#40444D"), 18.0))
    button.add_theme_stylebox_override("pressed", _rounded_box(ACCENT, 18.0))
    button.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
    return button

func _rounded_box(color: Color, radius: float) -> StyleBoxFlat:
    var box := StyleBoxFlat.new()
    box.bg_color = color
    box.corner_radius_top_left = int(radius)
    box.corner_radius_top_right = int(radius)
    box.corner_radius_bottom_left = int(radius)
    box.corner_radius_bottom_right = int(radius)
    return box
