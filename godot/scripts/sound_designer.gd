extends Control
class_name SoundDesigner

signal closed
signal patch_changed(name: String, patch: Dictionary)
signal preset_selected(name: String, patch: Dictionary)
signal save_requested(name: String, patch: Dictionary)
signal sample_import_requested(layer: int, path: String)
signal sample_clear_requested(layer: int)
signal sample_detect_root_requested(layer: int)
signal sample_library_flag_changed(path: String, flag: String, enabled: bool)

const EnvelopeDisplayScript := preload("res://scripts/sound_envelope_display.gd")
const FilterResponseScript := preload("res://scripts/filter_response_display.gd")
const EqResponseScript := preload("res://scripts/eq_response_display.gd")
const SampleWaveformScript := preload("res://scripts/sample_waveform_display.gd")
const BACKGROUND := Color("#121418")
const PANEL := Color("#1B1E23")
const PANEL_LIGHT := Color("#343840")
const INK := Color("#F2F0EA")
const MUTED := Color("#8E9198")
const ACCENT := Color("#FF8A65")
const TREMOLO_SYNC_DIVISIONS := [
    "2 BAR", "1 BAR", "1/2", "1/4", "1/4T", "1/8", "1/8T",
    "1/16", "1/16T", "1/32", "1/32T",
]
const RATE_SYNC_DIVISIONS := ["1 BAR", "1/2", "1/4", "1/8", "1/16"]
const TIME_SYNC_DIVISIONS := ["1/16", "1/8", "1/4", "1/2", "1 BAR"]

const PARAM_SPECS := {
    "harmonic_mix": {"label": "HARMONICS", "min": 0.0, "max": 1.0, "unit": "%", "curve": "linear"},
    "noise_mix": {"label": "NOISE", "min": 0.0, "max": 0.35, "unit": "%", "curve": "linear"},
    "drift": {"label": "DRIFT", "min": 0.0, "max": 25.0, "unit": "cents", "curve": "linear"},
    "glide": {"label": "GLIDE", "min": 0.0, "max": 2.0, "unit": "seconds", "curve": "linear"},
    "cutoff": {"label": "CUTOFF", "min": 80.0, "max": 20000.0, "unit": "hz", "curve": "log"},
    "resonance": {"label": "RESONANCE", "min": 0.0, "max": 0.95, "unit": "%", "curve": "linear"},
    "filter_env": {"label": "ENVELOPE", "min": -1.0, "max": 1.0, "unit": "signed_percent", "curve": "linear"},
    "attack": {"label": "ATTACK", "min": 0.001, "max": 5.0, "unit": "seconds", "curve": "log"},
    "decay": {"label": "DECAY", "min": 0.01, "max": 5.0, "unit": "seconds", "curve": "log"},
    "sustain": {"label": "SUSTAIN", "min": 0.0, "max": 1.0, "unit": "%", "curve": "linear"},
    "release": {"label": "RELEASE", "min": 0.01, "max": 8.0, "unit": "seconds", "curve": "log"},
    "filter_attack": {"label": "ATTACK", "min": 0.001, "max": 5.0, "unit": "seconds", "curve": "log"},
    "filter_decay": {"label": "DECAY", "min": 0.01, "max": 5.0, "unit": "seconds", "curve": "log"},
    "filter_sustain": {"label": "SUSTAIN", "min": 0.0, "max": 1.0, "unit": "%", "curve": "linear"},
    "filter_release": {"label": "RELEASE", "min": 0.01, "max": 8.0, "unit": "seconds", "curve": "log"},
    "lfo1_rate": {"label": "RATE", "min": 0.05, "max": 20.0, "unit": "hz", "curve": "log"},
    "lfo1_amount": {"label": "AMOUNT", "min": 0.0, "max": 1.0, "unit": "%", "curve": "linear"},
    "lfo2_rate": {"label": "RATE", "min": 0.05, "max": 20.0, "unit": "hz", "curve": "log"},
    "lfo2_amount": {"label": "AMOUNT", "min": 0.0, "max": 1.0, "unit": "%", "curve": "linear"},
    "chorus_mix": {"label": "MIX", "min": 0.0, "max": 1.0, "unit": "%", "curve": "linear"},
    "chorus_rate": {"label": "RATE", "min": 0.05, "max": 5.0, "unit": "hz", "curve": "log"},
    "chorus_depth": {"label": "DEPTH", "min": 0.5, "max": 12.0, "unit": "ms", "curve": "linear"},
    "tremolo_depth": {"label": "DEPTH", "min": 0.0, "max": 1.0, "unit": "%", "curve": "linear"},
    "tremolo_rate": {"label": "RATE", "min": 0.1, "max": 20.0, "unit": "hz", "curve": "log"},
    "delay_mix": {"label": "MIX", "min": 0.0, "max": 0.75, "unit": "%", "curve": "linear"},
    "delay_time": {"label": "TIME", "min": 0.04, "max": 0.65, "unit": "seconds", "curve": "linear"},
    "delay_feedback": {"label": "FEEDBACK", "min": 0.0, "max": 0.88, "unit": "%", "curve": "linear"},
    "reverb_mix": {"label": "MIX", "min": 0.0, "max": 0.75, "unit": "%", "curve": "linear"},
    "reverb_size": {"label": "SIZE", "min": 0.0, "max": 1.0, "unit": "%", "curve": "linear"},
    "reverb_damping": {"label": "DAMPING", "min": 0.0, "max": 1.0, "unit": "%", "curve": "linear"},
    "reverb_decay": {"label": "DECAY", "min": 120.0, "max": 12000.0, "unit": "ms", "curve": "log"},
    "reverb_pre_delay": {"label": "PRE-DELAY", "min": 0.0, "max": 250.0, "unit": "ms", "curve": "linear"},
    "reverb_low_cut": {"label": "LOW CUT", "min": 20.0, "max": 1200.0, "unit": "hz", "curve": "log"},
    "reverb_high_cut": {"label": "HI CUT", "min": 1200.0, "max": 20000.0, "unit": "hz", "curve": "log"},
    "reverb_tone": {"label": "TONE", "min": 0.0, "max": 1.0, "unit": "%", "curve": "linear"},
    "reverb_gain": {"label": "GAIN", "min": -24.0, "max": 6.0, "unit": "db", "curve": "linear"},
    "synth_level": {"label": "SYNTH LAYER", "min": 0.0, "max": 1.5, "unit": "%", "curve": "linear"},
    "sample_gain": {"label": "SAMPLE LEVEL", "min": 0.0, "max": 1.5, "unit": "%", "curve": "linear"},
    "sample_root": {"label": "ROOT NOTE", "min": 0.0, "max": 127.0, "unit": "midi", "curve": "linear"},
    "sample_tune": {"label": "TUNE", "min": -24.0, "max": 24.0, "unit": "semitones", "curve": "linear"},
    "drive": {"label": "DRIVE", "min": 0.0, "max": 1.0, "unit": "%", "curve": "linear"},
    "compressor": {"label": "MIX", "min": 0.0, "max": 1.0, "unit": "%", "curve": "linear"},
    "compressor_threshold": {"label": "THRESHOLD", "min": -48.0, "max": 0.0, "unit": "db", "curve": "linear"},
    "compressor_ratio": {"label": "RATIO", "min": 1.0, "max": 20.0, "unit": "ratio", "curve": "log"},
    "compressor_attack": {"label": "ATTACK", "min": 0.0005, "max": 0.2, "unit": "seconds", "curve": "log"},
    "compressor_release": {"label": "RELEASE", "min": 0.02, "max": 2.0, "unit": "seconds", "curve": "log"},
    "compressor_knee": {"label": "SOFT KNEE", "min": 0.0, "max": 24.0, "unit": "db_unsigned", "curve": "linear"},
    "compressor_makeup": {"label": "MAKEUP", "min": 0.0, "max": 18.0, "unit": "db", "curve": "linear"},
    "eq_low": {"label": "LOW", "min": -12.0, "max": 12.0, "unit": "db", "curve": "linear"},
    "eq_mid": {"label": "MID", "min": -12.0, "max": 12.0, "unit": "db", "curve": "linear"},
    "eq_high": {"label": "HIGH", "min": -12.0, "max": 12.0, "unit": "db", "curve": "linear"},
    "bitcrusher": {"label": "CRUSH", "min": 0.0, "max": 1.0, "unit": "%", "curve": "linear"},
    "phaser_mix": {"label": "PHASER", "min": 0.0, "max": 1.0, "unit": "%", "curve": "linear"},
    "phaser_rate": {"label": "PHASER RATE", "min": 0.05, "max": 5.0, "unit": "hz", "curve": "log"},
    "phaser_depth": {"label": "DEPTH", "min": 0.0, "max": 1.0, "unit": "%", "curve": "linear"},
    "phaser_center": {"label": "CENTER", "min": 80.0, "max": 6000.0, "unit": "hz", "curve": "log"},
    "phaser_feedback": {"label": "FEEDBACK", "min": -0.95, "max": 0.95, "unit": "signed_percent", "curve": "linear"},
    "flanger_mix": {"label": "FLANGER", "min": 0.0, "max": 1.0, "unit": "%", "curve": "linear"},
    "flanger_rate": {"label": "FLANGER RATE", "min": 0.05, "max": 5.0, "unit": "hz", "curve": "log"},
    "flanger_depth": {"label": "DEPTH", "min": 0.0, "max": 1.0, "unit": "%", "curve": "linear"},
    "flanger_delay": {"label": "CENTER DELAY", "min": 0.3, "max": 12.0, "unit": "ms", "curve": "log"},
    "flanger_feedback": {"label": "FEEDBACK", "min": -0.95, "max": 0.95, "unit": "signed_percent", "curve": "linear"},
    "tape_wobble": {"label": "TAPE", "min": 0.0, "max": 1.0, "unit": "%", "curve": "linear"},
    "stereo_width": {"label": "WIDTH", "min": 0.0, "max": 2.0, "unit": "%", "curve": "linear"},
    "macro_tone": {"label": "TONE", "min": 0.0, "max": 1.0, "unit": "%", "curve": "linear"},
    "macro_movement": {"label": "MOVEMENT", "min": 0.0, "max": 1.0, "unit": "%", "curve": "linear"},
    "macro_space": {"label": "SPACE", "min": 0.0, "max": 1.0, "unit": "%", "curve": "linear"},
}

const CATEGORY_DESCRIPTIONS := {
    "OSC": "Shape the source, analogue movement, glide, and note-start character.",
    "FILTER": "Shape the spectrum with low-pass, high-pass, or band-pass filtering.",
    "EQ": "Boost or cut the low, mid, and high frequency ranges.",
    "ADSR": "Control how quickly every note begins, settles, holds, and fades.",
    "F ENV": "Shape filter movement independently from the volume envelope.",
    "LFO": "Use two independent modulators to animate pitch, filter, volume, or timbre.",
    "REVERB": "Choose a room, hall, or ambient space and shape its decay.",
    "DELAY": "Create rhythmic echoes with adjustable time and feedback.",
    "CHORUS": "Add stereo width and gentle pitch movement.",
    "TREMOLO": "Pulse the instrument's volume at a controllable rate and depth.",
    "COMPRESSOR": "Control dynamics with soft-knee gain reduction, timing, makeup gain, and parallel mix.",
    "PHASER": "Sweep six all-pass stages with adjustable depth, center frequency, feedback, and mix.",
    "FLANGER": "Animate a short delay with adjustable depth, center delay, feedback, and mix.",
    "SAMPLE": "Layer two imported one-shots with the synth. Drag the waveform handles to trim.",
    "S ENV": "Give each imported layer its own attack, decay, sustain, and release shape.",
    "FX RACK": "Shape character, movement, and space without leaving the instrument.",
    "CRAFT": "Create musical variations, lock what you love, and undo freely.",
    "FX CRAFT": "Create effect-only variations without changing the instrument itself.",
    "MACROS": "Three performance controls for fast, expressive sound changes.",
}

var presets: Array[Dictionary] = []
var current_name := "Sine"
var current_patch: Dictionary = {}
var current_category := "ADSR"
var parameter_controls: Dictionary = {}
var sync_buttons: Dictionary = {}
var category_buttons: Dictionary = {}
var preset_picker: OptionButton
var edited_label: Label
var designer_title: Label
var sound_rail: VBoxContainer
var effects_rail: VBoxContainer
var effects_scroll: ScrollContainer
var craft_header_button: Button
var reset_button: Button
var designer_context := "sound"
var page_content: VBoxContainer
var waveform_picker: OptionButton
var filter_picker: OptionButton
var filter_response_display: FilterResponseDisplay
var eq_response_display: EqResponseDisplay
var reverb_picker: OptionButton
var reverb_reflection_button: Button
var phase_picker: OptionButton
var lfo_shape_picker: OptionButton
var lfo_destination_picker: OptionButton
var lfo_restart_button: Button
var lfo_tab_buttons: Array[Button] = []
var active_lfo := 1
var envelope_display: SoundEnvelopeDisplay
var save_overlay: Panel
var name_field: LineEdit
var built := false
var active_sample_layer := 1
var sample_waveform: SampleWaveformDisplay
var sample_file_dialog: FileDialog
var sample_loop_picker: OptionButton
var sample_toggle_buttons: Dictionary = {}
var patch_history: Array[Dictionary] = []
var history_index := -1
var craft_locks: Dictionary = {}
var craft_intensity := 0.45
var craft_intensity_label: Label
var sample_library: Array[Dictionary] = []
var sample_search := ""
var sample_library_picker: OptionButton
var fx_audition_active := false
var fx_audition_slider: HSlider
var fx_audition_mouse_filters: Dictionary = {}
var fx_audition_tween: Tween

func _ready() -> void:
    set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    mouse_filter = Control.MOUSE_FILTER_STOP
    visibility_changed.connect(_on_designer_visibility_changed)
    _build_interface()
    built = true
    _rebuild_preset_picker()
    _show_category(current_category)

func configure(library: Array[Dictionary], selected_name: String, patch: Dictionary, samples: Array[Dictionary] = []) -> void:
    presets = []
    for preset in library:
        presets.append(preset.duplicate(true))
    current_name = selected_name
    current_patch = patch.duplicate(true)
    sample_library = []
    for entry in samples:
        sample_library.append(entry.duplicate(true))
    patch_history = [current_patch.duplicate(true)]
    history_index = 0
    if built:
        _rebuild_preset_picker()
        _refresh_controls()

func add_user_preset(preset_name: String, patch: Dictionary) -> void:
    var replaced := false
    for index in presets.size():
        if str(presets[index].get("name", "")) == preset_name and not bool(presets[index].get("factory", false)):
            presets[index] = {"name": preset_name, "factory": false, "patch": patch.duplicate(true)}
            replaced = true
            break
    if not replaced:
        presets.append({"name": preset_name, "factory": false, "patch": patch.duplicate(true)})
    current_name = preset_name
    current_patch = patch.duplicate(true)
    _rebuild_preset_picker()
    _set_edited(false)

func get_current_patch() -> Dictionary:
    return current_patch.duplicate(true)

func get_current_name() -> String:
    return current_name

func _build_interface() -> void:
    var background := Panel.new()
    background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    background.add_theme_stylebox_override("panel", _rounded_box(BACKGROUND, 0.0))
    add_child(background)

    var margin := MarginContainer.new()
    margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    margin.add_theme_constant_override("margin_left", 24)
    margin.add_theme_constant_override("margin_top", 20)
    margin.add_theme_constant_override("margin_right", 24)
    margin.add_theme_constant_override("margin_bottom", 20)
    add_child(margin)

    var page := VBoxContainer.new()
    page.add_theme_constant_override("separation", 16)
    margin.add_child(page)

    var header := HBoxContainer.new()
    header.custom_minimum_size.y = 58.0
    header.add_theme_constant_override("separation", 14)
    page.add_child(header)

    var back_button := _make_pill("BACK")
    back_button.custom_minimum_size.x = 104.0
    back_button.pressed.connect(_close)
    header.add_child(back_button)

    designer_title = Label.new()
    designer_title.text = "SOUND DESIGNER"
    designer_title.add_theme_color_override("font_color", INK)
    designer_title.add_theme_font_size_override("font_size", 25)
    designer_title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
    header.add_child(designer_title)

    preset_picker = OptionButton.new()
    preset_picker.custom_minimum_size = Vector2(300, 54)
    preset_picker.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    preset_picker.add_theme_font_size_override("font_size", 15)
    preset_picker.add_theme_stylebox_override("normal", _rounded_box(PANEL, 16.0))
    preset_picker.item_selected.connect(_on_preset_selected)
    header.add_child(preset_picker)

    edited_label = Label.new()
    edited_label.text = ""
    edited_label.custom_minimum_size.x = 70.0
    edited_label.add_theme_color_override("font_color", ACCENT)
    edited_label.add_theme_font_size_override("font_size", 12)
    edited_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    edited_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
    header.add_child(edited_label)

    craft_header_button = _make_pill("CRAFT")
    craft_header_button.toggle_mode = true
    craft_header_button.custom_minimum_size = Vector2(88, 54)
    craft_header_button.pressed.connect(_open_context_craft)
    header.add_child(craft_header_button)
    category_buttons["CRAFT"] = craft_header_button
    _style_category_button(craft_header_button, current_category == "CRAFT")

    reset_button = Button.new()
    reset_button.text = "RESET"
    reset_button.custom_minimum_size = Vector2(82, 54)
    reset_button.tooltip_text = "Reset to saved preset"
    reset_button.add_theme_font_size_override("font_size", 12)
    reset_button.add_theme_color_override("font_color", INK)
    reset_button.add_theme_stylebox_override("normal", _rounded_box(PANEL, 16.0))
    reset_button.add_theme_stylebox_override("hover", _rounded_box(PANEL_LIGHT, 16.0))
    reset_button.add_theme_stylebox_override("pressed", _rounded_box(ACCENT, 16.0))
    reset_button.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
    reset_button.pressed.connect(_on_reset_pressed)
    header.add_child(reset_button)

    var save_button := Button.new()
    save_button.custom_minimum_size = Vector2(58, 54)
    save_button.icon = load("res://assets/save.svg")
    save_button.tooltip_text = "Save preset"
    save_button.add_theme_stylebox_override("normal", _rounded_box(PANEL, 16.0))
    save_button.add_theme_stylebox_override("hover", _rounded_box(PANEL_LIGHT, 16.0))
    save_button.add_theme_stylebox_override("pressed", _rounded_box(ACCENT, 16.0))
    save_button.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
    save_button.pressed.connect(_open_save_prompt)
    header.add_child(save_button)

    var body := HBoxContainer.new()
    body.size_flags_vertical = Control.SIZE_EXPAND_FILL
    body.add_theme_constant_override("separation", 16)
    page.add_child(body)

    sound_rail = VBoxContainer.new()
    sound_rail.custom_minimum_size.x = 146.0
    sound_rail.add_theme_constant_override("separation", 12)
    body.add_child(sound_rail)
    for category in ["OSC", "SAMPLE", "S ENV", "ADSR", "F ENV", "LFO"]:
        _add_category_button(sound_rail, category)

    var center_panel := Panel.new()
    center_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    center_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
    center_panel.add_theme_stylebox_override("panel", _rounded_box(PANEL, 22.0))
    body.add_child(center_panel)

    var center_margin := MarginContainer.new()
    center_margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    center_margin.add_theme_constant_override("margin_left", 28)
    center_margin.add_theme_constant_override("margin_top", 22)
    center_margin.add_theme_constant_override("margin_right", 28)
    center_margin.add_theme_constant_override("margin_bottom", 22)
    center_panel.add_child(center_margin)

    page_content = VBoxContainer.new()
    page_content.add_theme_constant_override("separation", 10)
    center_margin.add_child(page_content)

    effects_scroll = ScrollContainer.new()
    effects_scroll.custom_minimum_size.x = 146.0
    effects_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
    effects_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
    effects_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
    effects_scroll.scroll_deadzone = 5
    effects_scroll.mouse_force_pass_scroll_events = true
    body.add_child(effects_scroll)
    effects_rail = VBoxContainer.new()
    effects_rail.custom_minimum_size.x = 146.0
    effects_rail.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    effects_rail.mouse_filter = Control.MOUSE_FILTER_PASS
    effects_rail.mouse_force_pass_scroll_events = true
    effects_rail.add_theme_constant_override("separation", 12)
    effects_scroll.add_child(effects_rail)
    for category in ["FILTER", "EQ", "FX RACK", "COMPRESSOR", "PHASER", "FLANGER", "MACROS", "REVERB", "DELAY", "CHORUS", "TREMOLO"]:
        _add_category_button(effects_rail, category)

    set_designer_context("sound")

    _build_save_prompt()
    sample_file_dialog = FileDialog.new()
    sample_file_dialog.file_mode = FileDialog.FILE_MODE_OPEN_FILE
    sample_file_dialog.access = FileDialog.ACCESS_FILESYSTEM
    sample_file_dialog.use_native_dialog = true
    sample_file_dialog.add_filter("*.wav", "WAV audio")
    sample_file_dialog.file_selected.connect(_on_sample_file_selected)
    add_child(sample_file_dialog)

func _add_category_button(parent: VBoxContainer, category: String) -> void:
    var button := Button.new()
    button.text = "FILTER ENV" if category == "F ENV" else ("CHARACTER" if category == "FX RACK" else category)
    button.toggle_mode = true
    # Let the ScrollContainer receive wheel and touch-drag input even when the
    # gesture begins directly on a category button. Taps still activate it.
    button.mouse_filter = Control.MOUSE_FILTER_PASS
    button.mouse_force_pass_scroll_events = true
    button.custom_minimum_size = Vector2(146, 58)
    button.add_theme_font_size_override("font_size", 14)
    button.pressed.connect(_show_category.bind(category))
    parent.add_child(button)
    category_buttons[category] = button
    _style_category_button(button, category == current_category)

func set_designer_context(context: String) -> void:
    if fx_audition_active:
        _end_fx_slider_audition(true)
    designer_context = "fx" if context == "fx" else "sound"
    if sound_rail == null or effects_rail == null:
        return
    var fx_mode := designer_context == "fx"
    sound_rail.visible = not fx_mode
    effects_scroll.visible = fx_mode
    effects_rail.visible = fx_mode
    craft_header_button.visible = true
    craft_header_button.text = "FX CRAFT" if fx_mode else "CRAFT"
    designer_title.text = "FX" if fx_mode else "SOUND DESIGNER"
    if reset_button != null:
        reset_button.text = "FX RESET" if fx_mode else "RESET"
        reset_button.custom_minimum_size.x = 104.0 if fx_mode else 82.0
        reset_button.tooltip_text = (
            "Reset only the selected effect" if fx_mode else "Reset to saved preset")
    var sound_categories := ["OSC", "SAMPLE", "S ENV", "ADSR", "F ENV", "LFO", "CRAFT"]
    var fx_categories := ["FILTER", "EQ", "FX RACK", "COMPRESSOR", "PHASER", "FLANGER", "MACROS", "REVERB", "DELAY", "CHORUS", "TREMOLO", "FX CRAFT"]
    if fx_mode and current_category not in fx_categories:
        _show_category("FX RACK")
    elif not fx_mode and current_category not in sound_categories:
        _show_category("ADSR")

func _open_context_craft() -> void:
    _show_category("FX CRAFT" if designer_context == "fx" else "CRAFT")

func _show_category(category: String) -> void:
    current_category = category
    if reset_button != null:
        reset_button.disabled = designer_context == "fx" and _fx_keys_for_category(category).is_empty()
    for key in category_buttons:
        _style_category_button(category_buttons[key] as Button, str(key) == category)
    if craft_header_button != null:
        _style_category_button(craft_header_button, category in ["CRAFT", "FX CRAFT"])
    if page_content == null:
        return
    for child in page_content.get_children():
        child.free()
    parameter_controls.clear()
    sync_buttons.clear()
    waveform_picker = null
    filter_picker = null
    filter_response_display = null
    eq_response_display = null
    reverb_picker = null
    reverb_reflection_button = null
    phase_picker = null
    lfo_shape_picker = null
    lfo_destination_picker = null
    lfo_restart_button = null
    lfo_tab_buttons.clear()
    envelope_display = null
    sample_waveform = null
    sample_loop_picker = null
    sample_library_picker = null
    sample_toggle_buttons.clear()

    var heading := Label.new()
    heading.text = "FILTER ENVELOPE" if category == "F ENV" else ("SAMPLE ENVELOPE" if category == "S ENV" else category)
    heading.add_theme_color_override("font_color", INK)
    heading.add_theme_font_size_override("font_size", 28)
    page_content.add_child(heading)

    var description := Label.new()
    description.text = str(CATEGORY_DESCRIPTIONS.get(category, ""))
    description.add_theme_color_override("font_color", MUTED)
    description.add_theme_font_size_override("font_size", 14)
    page_content.add_child(description)

    match category:
        "OSC":
            _add_waveform_selector()
            _add_phase_selector()
            _add_parameter_row("harmonic_mix")
            _add_parameter_row("noise_mix")
            var motion_grid := GridContainer.new()
            motion_grid.columns = 2
            motion_grid.add_theme_constant_override("h_separation", 18)
            page_content.add_child(motion_grid)
            _add_parameter_row("drift", motion_grid, true)
            _add_parameter_row("glide", motion_grid, true)
        "SAMPLE":
            _add_sample_controls()
        "S ENV":
            _add_sample_envelope_controls()
        "FILTER":
            _add_filter_selector()
            filter_response_display = FilterResponseScript.new()
            filter_response_display.filter_changed.connect(_on_filter_graph_changed)
            page_content.add_child(filter_response_display)
            var filter_grid := GridContainer.new()
            filter_grid.columns = 2
            filter_grid.add_theme_constant_override("h_separation", 18)
            page_content.add_child(filter_grid)
            _add_parameter_row("cutoff", filter_grid, true)
            _add_parameter_row("resonance", filter_grid, true)
            _add_parameter_row("filter_env")
        "EQ":
            eq_response_display = EqResponseScript.new()
            eq_response_display.eq_changed.connect(_on_eq_graph_changed)
            page_content.add_child(eq_response_display)
            var eq_actions := HBoxContainer.new()
            page_content.add_child(eq_actions)
            var eq_spacer := Control.new()
            eq_spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
            eq_actions.add_child(eq_spacer)
            var reset_eq := _make_pill("RESET EQ")
            reset_eq.custom_minimum_size = Vector2(140, 44)
            reset_eq.add_theme_stylebox_override("normal", _rounded_box(PANEL_LIGHT, 14.0))
            reset_eq.add_theme_stylebox_override("hover", _rounded_box(Color("#444951"), 14.0))
            reset_eq.add_theme_stylebox_override("pressed", _rounded_box(ACCENT, 14.0))
            reset_eq.pressed.connect(_reset_eq)
            eq_actions.add_child(reset_eq)
            var eq_grid := GridContainer.new()
            eq_grid.columns = 3
            eq_grid.add_theme_constant_override("h_separation", 18)
            page_content.add_child(eq_grid)
            for key in ["eq_low", "eq_mid", "eq_high"]:
                _add_parameter_row(key, eq_grid, true)
        "ADSR":
            envelope_display = EnvelopeDisplayScript.new()
            envelope_display.size_flags_vertical = Control.SIZE_EXPAND_FILL
            envelope_display.envelope_changed.connect(_on_envelope_graph_changed)
            page_content.add_child(envelope_display)
            var grid := GridContainer.new()
            grid.columns = 2
            grid.add_theme_constant_override("h_separation", 18)
            grid.add_theme_constant_override("v_separation", 6)
            page_content.add_child(grid)
            for key in ["attack", "decay", "sustain", "release"]:
                _add_parameter_row(key, grid, true)
        "F ENV":
            envelope_display = EnvelopeDisplayScript.new()
            envelope_display.size_flags_vertical = Control.SIZE_EXPAND_FILL
            envelope_display.envelope_changed.connect(_on_envelope_graph_changed)
            page_content.add_child(envelope_display)
            var filter_grid := GridContainer.new()
            filter_grid.columns = 2
            filter_grid.add_theme_constant_override("h_separation", 18)
            filter_grid.add_theme_constant_override("v_separation", 6)
            page_content.add_child(filter_grid)
            for key in ["filter_attack", "filter_decay", "filter_sustain", "filter_release"]:
                _add_parameter_row(key, filter_grid, true)
        "LFO":
            _add_lfo_controls()
        "REVERB":
            _add_reverb_selector()
            _add_reverb_reflection_toggle()
            _add_effect_parameter_grid([
                "reverb_mix", "reverb_decay", "reverb_pre_delay", "reverb_size",
                "reverb_low_cut", "reverb_high_cut", "reverb_tone", "reverb_gain",
                "reverb_damping",
            ])
        "DELAY":
            _add_sync_button("delay_sync")
            _add_parameter_row("delay_mix")
            _add_parameter_row("delay_time")
            _add_parameter_row("delay_feedback")
        "CHORUS":
            _add_sync_button("chorus_sync")
            _add_parameter_row("chorus_mix")
            _add_parameter_row("chorus_rate")
            _add_parameter_row("chorus_depth")
        "TREMOLO":
            _add_sync_button("tremolo_sync")
            _add_parameter_row("tremolo_depth")
            _add_parameter_row("tremolo_rate")
        "COMPRESSOR":
            _add_effect_parameter_grid([
                "compressor", "compressor_threshold", "compressor_ratio", "compressor_attack",
                "compressor_release", "compressor_knee", "compressor_makeup",
            ])
        "PHASER":
            _add_effect_parameter_grid([
                "phaser_mix", "phaser_rate", "phaser_depth", "phaser_center", "phaser_feedback",
            ])
        "FLANGER":
            _add_effect_parameter_grid([
                "flanger_mix", "flanger_rate", "flanger_depth", "flanger_delay", "flanger_feedback",
            ])
        "FX RACK":
            _add_effect_rack_controls()
        "MACROS":
            _add_parameter_row("macro_tone")
            _add_parameter_row("macro_movement")
            _add_parameter_row("macro_space")
        "CRAFT":
            _add_craft_controls()
        "FX CRAFT":
            _add_craft_controls(true)
    _refresh_controls()

func _sample_key(suffix: String) -> String:
    return "sample%d_%s" % [active_sample_layer, suffix]

func _add_sample_envelope_controls() -> void:
    var tabs := HBoxContainer.new()
    tabs.add_theme_constant_override("separation", 10)
    page_content.add_child(tabs)
    for layer in range(1, 3):
        var button := Button.new()
        button.text = "LAYER %d" % layer
        button.toggle_mode = true
        button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
        button.custom_minimum_size.y = 46.0
        button.set_pressed_no_signal(layer == active_sample_layer)
        button.add_theme_stylebox_override("normal", _rounded_box(ACCENT if layer == active_sample_layer else PANEL_LIGHT, 12.0))
        button.add_theme_color_override("font_color", Color("#17191D") if layer == active_sample_layer else INK)
        button.pressed.connect(_select_sample_layer.bind(layer))
        tabs.add_child(button)
    envelope_display = EnvelopeDisplayScript.new()
    envelope_display.size_flags_vertical = Control.SIZE_EXPAND_FILL
    envelope_display.envelope_changed.connect(_on_envelope_graph_changed)
    page_content.add_child(envelope_display)
    var grid := GridContainer.new()
    grid.columns = 2
    grid.add_theme_constant_override("h_separation", 18)
    page_content.add_child(grid)
    for suffix in ["attack", "decay", "sustain", "release"]:
        _add_parameter_row(_sample_key(suffix), grid, true, suffix)

func _add_sample_controls() -> void:
    var tabs := HBoxContainer.new()
    tabs.add_theme_constant_override("separation", 10)
    page_content.add_child(tabs)
    for layer in range(1, 3):
        var tab := Button.new()
        tab.text = "LAYER %d" % layer
        tab.toggle_mode = true
        tab.size_flags_horizontal = Control.SIZE_EXPAND_FILL
        tab.custom_minimum_size.y = 42.0
        tab.set_pressed_no_signal(layer == active_sample_layer)
        tab.add_theme_stylebox_override("normal", _rounded_box(ACCENT if layer == active_sample_layer else PANEL_LIGHT, 12.0))
        tab.add_theme_color_override("font_color", Color("#17191D") if layer == active_sample_layer else INK)
        tab.pressed.connect(_select_sample_layer.bind(layer))
        tabs.add_child(tab)

    var library_row := HBoxContainer.new()
    library_row.add_theme_constant_override("separation", 8)
    page_content.add_child(library_row)
    var search := LineEdit.new()
    search.placeholder_text = "Search sample library"
    search.text = sample_search
    search.custom_minimum_size = Vector2(180, 40)
    search.text_submitted.connect(_on_sample_search)
    library_row.add_child(search)
    sample_library_picker = OptionButton.new()
    sample_library_picker.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    sample_library_picker.custom_minimum_size.y = 40.0
    sample_library_picker.add_item("LIBRARY")
    sample_library_picker.set_item_metadata(0, "")
    var selected_path := str(current_patch.get(_sample_key("path"), ""))
    var selected_index := 0
    for entry in sample_library:
        var entry_name := str(entry.get("name", "Sample"))
        if not sample_search.is_empty() and sample_search.to_lower() not in entry_name.to_lower():
            continue
        sample_library_picker.add_item(("★ " if bool(entry.get("favorite", false)) else "") + entry_name)
        var index := sample_library_picker.item_count - 1
        sample_library_picker.set_item_metadata(index, str(entry.get("path", "")))
        if str(entry.get("path", "")) == selected_path:
            selected_index = index
    sample_library_picker.select(selected_index)
    sample_library_picker.item_selected.connect(_on_sample_library_selected)
    library_row.add_child(sample_library_picker)
    for spec in [["favorite", "FAVORITE"], ["craft", "USE IN CRAFT"]]:
        var library_flag := Button.new()
        library_flag.text = str(spec[1])
        library_flag.toggle_mode = true
        library_flag.custom_minimum_size = Vector2(108, 40)
        var entry := _sample_library_entry(selected_path)
        library_flag.set_pressed_no_signal(bool(entry.get(str(spec[0]), false)))
        library_flag.pressed.connect(_toggle_library_flag.bind(str(spec[0])))
        library_row.add_child(library_flag)

    var file_row := HBoxContainer.new()
    file_row.add_theme_constant_override("separation", 10)
    page_content.add_child(file_row)
    var name := Label.new()
    name.text = str(current_patch.get(_sample_key("name"), "NO SAMPLE")).to_upper()
    name.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    name.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
    name.add_theme_color_override("font_color", INK)
    name.add_theme_font_size_override("font_size", 15)
    name.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
    file_row.add_child(name)
    var import_button := _make_pill("IMPORT WAV")
    import_button.custom_minimum_size = Vector2(132, 42)
    import_button.pressed.connect(_open_sample_import)
    file_row.add_child(import_button)
    var clear_button := _make_pill("CLEAR")
    clear_button.custom_minimum_size = Vector2(86, 42)
    clear_button.pressed.connect(_clear_sample)
    file_row.add_child(clear_button)
    var detect_button := _make_pill("FIND ROOT")
    detect_button.custom_minimum_size = Vector2(108, 42)
    detect_button.pressed.connect(func() -> void: sample_detect_root_requested.emit(active_sample_layer - 1))
    file_row.add_child(detect_button)

    sample_waveform = SampleWaveformScript.new()
    sample_waveform.size_flags_vertical = Control.SIZE_FILL
    sample_waveform.range_changed.connect(_on_sample_range_changed)
    page_content.add_child(sample_waveform)

    var parameter_grid := GridContainer.new()
    parameter_grid.columns = 2
    parameter_grid.add_theme_constant_override("h_separation", 18)
    page_content.add_child(parameter_grid)
    _add_parameter_row("synth_level", parameter_grid, true)
    _add_sample_parameter("gain", "sample_gain", parameter_grid)
    _add_sample_parameter("root", "sample_root", parameter_grid)
    _add_sample_parameter("tune", "sample_tune", parameter_grid)

    sample_loop_picker = _add_mode_selector("PLAYBACK", ["ONE SHOT", "LOOP", "PING PONG"])
    sample_loop_picker.item_selected.connect(_on_sample_loop_selected)
    var toggles := HBoxContainer.new()
    toggles.add_theme_constant_override("separation", 8)
    page_content.add_child(toggles)
    for spec in [["enabled", "ACTIVE"], ["reverse", "REVERSE"], ["follow_pitch", "FOLLOW PITCH"], ["velocity", "VELOCITY"]]:
        var flag := str(spec[0])
        var button := Button.new()
        button.text = str(spec[1])
        button.toggle_mode = true
        button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
        button.custom_minimum_size.y = 38.0
        button.pressed.connect(_toggle_sample_flag.bind(flag))
        toggles.add_child(button)
        sample_toggle_buttons[flag] = button

func _select_sample_layer(layer: int) -> void:
    active_sample_layer = clampi(layer, 1, 2)
    _show_category(current_category if current_category in ["SAMPLE", "S ENV"] else "SAMPLE")

func _on_sample_search(value: String) -> void:
    sample_search = value.strip_edges()
    _show_category("SAMPLE")

func _sample_library_entry(path: String) -> Dictionary:
    for entry in sample_library:
        if str(entry.get("path", "")) == path:
            return entry
    return {}

func _on_sample_library_selected(index: int) -> void:
    if sample_library_picker == null or index <= 0:
        return
    var path := str(sample_library_picker.get_item_metadata(index))
    var entry := _sample_library_entry(path)
    if entry.is_empty():
        return
    current_patch[_sample_key("path")] = path
    current_patch[_sample_key("name")] = str(entry.get("name", path.get_file().get_basename()))
    current_patch[_sample_key("waveform")] = entry.get("waveform", PackedFloat32Array())
    current_patch[_sample_key("root")] = int(entry.get("root", 60))
    current_patch[_sample_key("enabled")] = true
    _record_history()
    _set_edited(true)
    patch_changed.emit(current_name, current_patch.duplicate(true))
    _show_category("SAMPLE")

func _toggle_library_flag(flag: String) -> void:
    var path := str(current_patch.get(_sample_key("path"), ""))
    if path.is_empty():
        return
    var entry := _sample_library_entry(path)
    var enabled := not bool(entry.get(flag, false))
    for index in sample_library.size():
        if str(sample_library[index].get("path", "")) == path:
            sample_library[index][flag] = enabled
            break
    sample_library_flag_changed.emit(path, flag, enabled)
    _show_category("SAMPLE")

func _open_sample_import() -> void:
    sample_file_dialog.popup_centered_ratio(0.84)

func _on_sample_file_selected(path: String) -> void:
    sample_import_requested.emit(active_sample_layer - 1, path)

func _clear_sample() -> void:
    for suffix in ["path", "name", "waveform"]:
        current_patch[_sample_key(suffix)] = "" if suffix != "waveform" else PackedFloat32Array()
    current_patch[_sample_key("enabled")] = false
    sample_clear_requested.emit(active_sample_layer - 1)
    _record_history()
    _set_edited(true)
    patch_changed.emit(current_name, current_patch.duplicate(true))
    _show_category("SAMPLE")

func set_sample_visual(layer: int, stored_path: String, display_name: String, duration: float, waveform: PackedFloat32Array) -> void:
    var number := clampi(layer, 0, 1) + 1
    current_patch["sample%d_path" % number] = stored_path
    current_patch["sample%d_name" % number] = display_name
    current_patch["sample%d_duration" % number] = duration
    current_patch["sample%d_waveform" % number] = waveform
    current_patch["sample%d_enabled" % number] = true
    _record_history()
    _set_edited(true)
    patch_changed.emit(current_name, current_patch.duplicate(true))
    if current_category == "SAMPLE" and active_sample_layer == number:
        _show_category("SAMPLE")

func set_sample_root(layer: int, midi_note: int) -> void:
    if midi_note < 0:
        return
    var number := clampi(layer, 0, 1) + 1
    current_patch["sample%d_root" % number] = clampi(midi_note, 0, 127)
    _record_history()
    _set_edited(true)
    patch_changed.emit(current_name, current_patch.duplicate(true))
    if current_category == "SAMPLE" and active_sample_layer == number:
        _refresh_controls()

func _on_sample_range_changed(start_value: float, end_value: float) -> void:
    current_patch[_sample_key("start")] = start_value
    current_patch[_sample_key("end")] = end_value
    _set_edited(true)
    patch_changed.emit(current_name, current_patch.duplicate(true))

func _on_sample_loop_selected(index: int) -> void:
    current_patch[_sample_key("loop")] = clampi(index, 0, 2)
    _record_history()
    _set_edited(true)
    patch_changed.emit(current_name, current_patch.duplicate(true))

func _toggle_sample_flag(flag: String) -> void:
    var key := _sample_key(flag)
    current_patch[key] = not bool(current_patch.get(key, flag in ["follow_pitch", "velocity"]))
    _record_history()
    _set_edited(true)
    patch_changed.emit(current_name, current_patch.duplicate(true))
    _refresh_sample_controls()

func _add_sample_parameter(suffix: String, spec_key: String, parent: Container) -> void:
    _add_parameter_row(_sample_key(suffix), parent, true, spec_key)

func _add_effect_rack_controls() -> void:
    for heading_text in ["CHARACTER", "MASTER"]:
        var heading := Label.new()
        heading.text = heading_text
        heading.add_theme_color_override("font_color", ACCENT)
        heading.add_theme_font_size_override("font_size", 13)
        page_content.add_child(heading)
        var grid := GridContainer.new()
        grid.columns = 2
        grid.add_theme_constant_override("h_separation", 18)
        page_content.add_child(grid)
        var keys: Array[String]
        match heading_text:
            "CHARACTER": keys = ["drive", "bitcrusher", "tape_wobble"]
            _: keys = ["stereo_width"]
        for key in keys:
            _add_parameter_row(key, grid, true)

func _add_effect_parameter_grid(keys: Array) -> void:
    var grid := GridContainer.new()
    grid.columns = 2
    grid.add_theme_constant_override("h_separation", 18)
    grid.add_theme_constant_override("v_separation", 6)
    page_content.add_child(grid)
    for key_value in keys:
        _add_parameter_row(str(key_value), grid, true)

func _add_craft_controls(fx_only := false) -> void:
    var action_row := HBoxContainer.new()
    action_row.add_theme_constant_override("separation", 10)
    page_content.add_child(action_row)
    for spec in [["CRAFT", false], ["CHAOS", true]]:
        var button := _make_pill(str(spec[0]))
        button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
        button.custom_minimum_size.y = 52.0
        button.pressed.connect(_craft_patch.bind(bool(spec[1]), fx_only))
        action_row.add_child(button)
    var undo := _make_pill("UNDO")
    undo.pressed.connect(_history_move.bind(-1))
    action_row.add_child(undo)
    var redo := _make_pill("REDO")
    redo.pressed.connect(_history_move.bind(1))
    action_row.add_child(redo)

    var intensity_row := HBoxContainer.new()
    page_content.add_child(intensity_row)
    var intensity_title := Label.new()
    intensity_title.text = "VARIATION"
    intensity_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    intensity_title.add_theme_color_override("font_color", INK)
    intensity_row.add_child(intensity_title)
    craft_intensity_label = Label.new()
    craft_intensity_label.text = "%d%%" % int(craft_intensity * 100.0)
    craft_intensity_label.add_theme_color_override("font_color", ACCENT)
    intensity_row.add_child(craft_intensity_label)
    var intensity := HSlider.new()
    intensity.min_value = 0.1
    intensity.max_value = 1.0
    intensity.step = 0.01
    intensity.value = craft_intensity
    intensity.custom_minimum_size.y = 42.0
    intensity.value_changed.connect(_on_craft_intensity_changed)
    page_content.add_child(intensity)

    var lock_title := Label.new()
    lock_title.text = "LOCK SECTIONS"
    lock_title.add_theme_color_override("font_color", INK)
    page_content.add_child(lock_title)
    var lock_grid := GridContainer.new()
    lock_grid.columns = 3
    lock_grid.add_theme_constant_override("h_separation", 8)
    lock_grid.add_theme_constant_override("v_separation", 8)
    page_content.add_child(lock_grid)
    var lock_groups := ["FILTER", "EQ", "CHARACTER", "MOTION", "SPACE", "MASTER"] if fx_only else ["OSC", "ENVELOPE", "MOTION", "SPACE", "SAMPLES"]
    for group in lock_groups:
        var lock := Button.new()
        lock.text = ("LOCKED " if bool(craft_locks.get(group, false)) else "") + group
        lock.toggle_mode = true
        lock.set_pressed_no_signal(bool(craft_locks.get(group, false)))
        lock.custom_minimum_size.y = 40.0
        lock.pressed.connect(_toggle_craft_lock.bind(group))
        lock_grid.add_child(lock)

func _on_craft_intensity_changed(value: float) -> void:
    craft_intensity = clampf(value, 0.1, 1.0)
    craft_intensity_label.text = "%d%%" % int(craft_intensity * 100.0)

func _toggle_craft_lock(group: String) -> void:
    craft_locks[group] = not bool(craft_locks.get(group, false))
    # Do not free the lock button while its pressed signal is dispatching.
    _show_category.call_deferred("FX CRAFT" if current_category == "FX CRAFT" else "CRAFT")

func _craft_patch(chaos: bool, fx_only := false) -> void:
    var amount := craft_intensity * (1.65 if chaos else 0.75)
    var sound_groups := {
        "OSC": ["harmonic_mix", "noise_mix", "drift", "glide"],
        "ENVELOPE": ["attack", "decay", "sustain", "release", "filter_attack", "filter_decay", "filter_sustain", "filter_release"],
        "MOTION": ["lfo1_rate", "lfo1_amount", "lfo2_rate", "lfo2_amount", "chorus_mix", "tremolo_depth", "phaser_mix", "flanger_mix", "tape_wobble"],
        "SPACE": ["delay_mix", "delay_time", "delay_feedback", "reverb_mix", "reverb_size",
            "reverb_damping", "reverb_decay", "reverb_pre_delay", "reverb_low_cut",
            "reverb_high_cut", "reverb_tone", "reverb_gain", "stereo_width"],
        "SAMPLES": ["sample1_gain", "sample1_tune", "sample2_gain", "sample2_tune", "synth_level"],
    }
    var fx_groups := {
        "FILTER": ["cutoff", "resonance", "filter_env"],
        "EQ": ["eq_low", "eq_mid", "eq_high"],
        "CHARACTER": ["drive", "compressor", "compressor_threshold", "compressor_ratio",
            "compressor_attack", "compressor_release", "compressor_knee", "compressor_makeup",
            "bitcrusher", "tape_wobble"],
        "MOTION": ["phaser_mix", "phaser_rate", "phaser_depth", "phaser_center", "phaser_feedback",
            "flanger_mix", "flanger_rate", "flanger_depth", "flanger_delay", "flanger_feedback",
            "chorus_mix", "chorus_rate", "chorus_depth", "tremolo_depth", "tremolo_rate"],
        "SPACE": ["delay_mix", "delay_time", "delay_feedback", "reverb_mix", "reverb_size",
            "reverb_damping", "reverb_decay", "reverb_pre_delay", "reverb_low_cut",
            "reverb_high_cut", "reverb_tone", "reverb_gain"],
        "MASTER": ["stereo_width", "macro_tone", "macro_movement", "macro_space"],
    }
    var groups: Dictionary = fx_groups if fx_only else sound_groups
    if not fx_only and not bool(craft_locks.get("SAMPLES", false)):
        var craft_samples: Array[Dictionary] = []
        for entry in sample_library:
            if bool(entry.get("craft", true)):
                craft_samples.append(entry)
        if not craft_samples.is_empty() and (chaos or randf() < craft_intensity):
            for layer in range(1, 3):
                var entry: Dictionary = craft_samples.pick_random()
                current_patch["sample%d_path" % layer] = str(entry.get("path", ""))
                current_patch["sample%d_name" % layer] = str(entry.get("name", "Sample"))
                current_patch["sample%d_waveform" % layer] = entry.get("waveform", PackedFloat32Array())
                current_patch["sample%d_root" % layer] = int(entry.get("root", 60))
                current_patch["sample%d_enabled" % layer] = true
    for group in groups:
        if bool(craft_locks.get(group, false)):
            continue
        for raw_key in groups[group]:
            var key := str(raw_key)
            var spec_key: String = key
            if key.begins_with("sample"):
                spec_key = "sample_gain" if key.ends_with("gain") else "sample_tune"
            if not PARAM_SPECS.has(spec_key):
                continue
            var spec: Dictionary = PARAM_SPECS[spec_key]
            var normalized := _normalized_from_value(float(current_patch.get(key, spec["min"])), spec)
            normalized = clampf(normalized + randf_range(-amount, amount), 0.0, 1.0)
            current_patch[key] = _value_from_normalized(normalized, spec)
    _record_history()
    _set_edited(true)
    _refresh_controls()
    patch_changed.emit(current_name, current_patch.duplicate(true))

func _record_history() -> void:
    if history_index < patch_history.size() - 1:
        patch_history.resize(history_index + 1)
    patch_history.append(current_patch.duplicate(true))
    if patch_history.size() > 32:
        patch_history.pop_front()
    history_index = patch_history.size() - 1

func _history_move(direction: int) -> void:
    if patch_history.is_empty():
        return
    var next := clampi(history_index + direction, 0, patch_history.size() - 1)
    if next == history_index:
        return
    history_index = next
    current_patch = patch_history[history_index].duplicate(true)
    _set_edited(true)
    _refresh_controls()
    patch_changed.emit(current_name, current_patch.duplicate(true))

func _add_sync_button(key: String) -> void:
    var row := HBoxContainer.new()
    row.custom_minimum_size.y = 42.0
    page_content.add_child(row)
    var spacer := Control.new()
    spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    row.add_child(spacer)
    var button := Button.new()
    button.text = "SYNC"
    button.toggle_mode = true
    button.custom_minimum_size = Vector2(104, 40)
    button.add_theme_font_size_override("font_size", 13)
    button.pressed.connect(_on_sync_toggled.bind(key))
    row.add_child(button)
    sync_buttons[key] = button
    _refresh_sync_button(key)

func _on_sync_toggled(key: String) -> void:
    current_patch[key] = not bool(current_patch.get(key, false))
    _refresh_sync_button(key)
    _refresh_controls()
    _set_edited(true)
    patch_changed.emit(current_name, current_patch.duplicate(true))

func _refresh_sync_button(key: String) -> void:
    if not sync_buttons.has(key):
        return
    var button := sync_buttons[key] as Button
    var enabled := bool(current_patch.get(key, false))
    button.set_pressed_no_signal(enabled)
    button.add_theme_stylebox_override("normal", _rounded_box(ACCENT if enabled else PANEL_LIGHT, 12.0))
    button.add_theme_stylebox_override("pressed", _rounded_box(ACCENT, 12.0))
    button.add_theme_stylebox_override("hover", _rounded_box(ACCENT if enabled else Color("#444951"), 12.0))
    button.add_theme_color_override("font_color", Color("#17191D") if enabled else INK)

func _add_waveform_selector() -> void:
    var row := HBoxContainer.new()
    row.custom_minimum_size.y = 62.0
    row.add_theme_constant_override("separation", 18)
    page_content.add_child(row)
    var label := Label.new()
    label.text = "WAVEFORM"
    label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    label.add_theme_color_override("font_color", INK)
    label.add_theme_font_size_override("font_size", 15)
    label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
    row.add_child(label)
    waveform_picker = OptionButton.new()
    waveform_picker.custom_minimum_size = Vector2(240, 54)
    for wave_name in ["SINE", "SAW", "TRIANGLE", "SQUARE"]:
        waveform_picker.add_item(wave_name)
    waveform_picker.item_selected.connect(_on_waveform_selected)
    row.add_child(waveform_picker)

func _add_phase_selector() -> void:
    phase_picker = _add_mode_selector("NOTE PHASE", ["FREE", "RESET"])
    phase_picker.item_selected.connect(_on_phase_mode_selected)

func _add_lfo_controls() -> void:
    var tabs := HBoxContainer.new()
    tabs.custom_minimum_size.y = 48.0
    tabs.add_theme_constant_override("separation", 10)
    page_content.add_child(tabs)
    for index in range(1, 3):
        var button := Button.new()
        button.text = "LFO %d" % index
        button.toggle_mode = true
        button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
        button.custom_minimum_size.y = 46.0
        button.pressed.connect(_select_lfo.bind(index))
        tabs.add_child(button)
        lfo_tab_buttons.append(button)
        _style_lfo_tab(button, index == active_lfo)

    lfo_shape_picker = _add_mode_selector("SHAPE", ["SINE", "TRIANGLE", "SQUARE", "SAW", "RANDOM"])
    lfo_shape_picker.item_selected.connect(_on_lfo_shape_selected)
    lfo_destination_picker = _add_mode_selector("DESTINATION", ["PITCH", "FILTER", "VOLUME", "TIMBRE"])
    lfo_destination_picker.item_selected.connect(_on_lfo_destination_selected)

    var modes := HBoxContainer.new()
    modes.custom_minimum_size.y = 42.0
    modes.add_theme_constant_override("separation", 10)
    page_content.add_child(modes)
    var sync := Button.new()
    sync.text = "SYNC"
    sync.toggle_mode = true
    sync.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    sync.custom_minimum_size.y = 40.0
    sync.add_theme_font_size_override("font_size", 13)
    sync.pressed.connect(_on_sync_toggled.bind(_lfo_key("sync")))
    modes.add_child(sync)
    sync_buttons[_lfo_key("sync")] = sync
    lfo_restart_button = Button.new()
    lfo_restart_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    lfo_restart_button.custom_minimum_size.y = 40.0
    lfo_restart_button.add_theme_font_size_override("font_size", 13)
    lfo_restart_button.pressed.connect(_toggle_lfo_restart)
    modes.add_child(lfo_restart_button)

    _add_parameter_row(_lfo_key("rate"))
    _add_parameter_row(_lfo_key("amount"))

func _select_lfo(index: int) -> void:
    active_lfo = clampi(index, 1, 2)
    _show_category("LFO")

func _lfo_key(suffix: String) -> String:
    return "lfo%d_%s" % [active_lfo, suffix]

func _style_lfo_tab(button: Button, active: bool) -> void:
    var color := ACCENT if active else PANEL_LIGHT
    var text_color := Color("#17191D") if active else INK
    button.set_pressed_no_signal(active)
    button.add_theme_stylebox_override("normal", _rounded_box(color, 12.0))
    button.add_theme_stylebox_override("hover", _rounded_box(color.lightened(0.05), 12.0))
    button.add_theme_stylebox_override("pressed", _rounded_box(color, 12.0))
    button.add_theme_color_override("font_color", text_color)

func _toggle_lfo_restart() -> void:
    var key := _lfo_key("retrigger")
    current_patch[key] = not bool(current_patch.get(key, true))
    _refresh_lfo_restart_button()
    _set_edited(true)
    patch_changed.emit(current_name, current_patch.duplicate(true))

func _refresh_lfo_restart_button() -> void:
    if lfo_restart_button == null:
        return
    var retrigger := bool(current_patch.get(_lfo_key("retrigger"), true))
    lfo_restart_button.text = "RESTART" if retrigger else "FREE"
    lfo_restart_button.add_theme_stylebox_override(
        "normal", _rounded_box(ACCENT if retrigger else PANEL_LIGHT, 12.0))
    lfo_restart_button.add_theme_stylebox_override(
        "hover", _rounded_box(ACCENT.lightened(0.05) if retrigger else Color("#444951"), 12.0))
    lfo_restart_button.add_theme_color_override("font_color", Color("#17191D") if retrigger else INK)

func _add_filter_selector() -> void:
    filter_picker = _add_mode_selector("FILTER TYPE", ["LOW-PASS", "HIGH-PASS", "BAND-PASS"])
    filter_picker.item_selected.connect(_on_filter_mode_selected)

func _add_reverb_selector() -> void:
    reverb_picker = _add_mode_selector("REVERB TYPE", ["ROOM", "HALL", "AMBIENT"])
    reverb_picker.item_selected.connect(_on_reverb_type_selected)

func _add_reverb_reflection_toggle() -> void:
    var row := HBoxContainer.new()
    row.custom_minimum_size.y = 48.0
    row.add_theme_constant_override("separation", 18)
    page_content.add_child(row)
    var label := Label.new()
    label.text = "REFLECTION FOCUS"
    label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
    label.add_theme_color_override("font_color", INK)
    label.add_theme_font_size_override("font_size", 15)
    row.add_child(label)
    reverb_reflection_button = _make_pill("")
    reverb_reflection_button.toggle_mode = true
    reverb_reflection_button.custom_minimum_size = Vector2(240, 44)
    reverb_reflection_button.pressed.connect(_toggle_reverb_reflections)
    row.add_child(reverb_reflection_button)
    _refresh_reverb_reflection_button()

func _toggle_reverb_reflections() -> void:
    current_patch["reverb_late"] = not bool(current_patch.get("reverb_late", true))
    _refresh_reverb_reflection_button()
    _set_edited(true)
    patch_changed.emit(current_name, current_patch.duplicate(true))

func _refresh_reverb_reflection_button() -> void:
    if reverb_reflection_button == null:
        return
    var late := bool(current_patch.get("reverb_late", true))
    reverb_reflection_button.set_pressed_no_signal(late)
    reverb_reflection_button.text = "LATE DELAY" if late else "EARLY DELAY"
    var color := ACCENT if late else PANEL_LIGHT
    var text_color := Color("#17191D") if late else INK
    reverb_reflection_button.add_theme_stylebox_override("normal", _rounded_box(color, 22.0))
    reverb_reflection_button.add_theme_stylebox_override("hover", _rounded_box(color.lightened(0.05), 22.0))
    reverb_reflection_button.add_theme_stylebox_override("pressed", _rounded_box(color, 22.0))
    reverb_reflection_button.add_theme_stylebox_override("hover_pressed", _rounded_box(color, 22.0))
    reverb_reflection_button.add_theme_color_override("font_color", text_color)
    reverb_reflection_button.add_theme_color_override("font_hover_color", text_color)
    reverb_reflection_button.add_theme_color_override("font_pressed_color", text_color)

func _add_mode_selector(label_text: String, options: Array[String]) -> OptionButton:
    var row := HBoxContainer.new()
    row.custom_minimum_size.y = 58.0
    row.add_theme_constant_override("separation", 18)
    page_content.add_child(row)
    var label := Label.new()
    label.text = label_text
    label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    label.add_theme_color_override("font_color", INK)
    label.add_theme_font_size_override("font_size", 15)
    label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
    row.add_child(label)
    var picker := OptionButton.new()
    picker.custom_minimum_size = Vector2(240, 52)
    for option in options:
        picker.add_item(option)
    row.add_child(picker)
    return picker

func _add_parameter_row(key: String, parent: Container = page_content, compact := false, spec_key := "") -> void:
    var resolved_spec := key if spec_key.is_empty() else spec_key
    var spec: Dictionary = PARAM_SPECS[resolved_spec]
    var row := VBoxContainer.new()
    row.custom_minimum_size = Vector2(260 if compact else 0, 64 if compact else 78)
    row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    row.add_theme_constant_override("separation", 3)
    parent.add_child(row)

    var label_row := HBoxContainer.new()
    row.add_child(label_row)
    var label := Label.new()
    label.text = str(spec["label"])
    label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    label.add_theme_color_override("font_color", INK)
    label.add_theme_font_size_override("font_size", 13)
    label_row.add_child(label)
    var inline_sync_key := _inline_sync_key(key)
    if not inline_sync_key.is_empty():
        var sync := Button.new()
        sync.text = "SYNC"
        sync.toggle_mode = true
        sync.custom_minimum_size = Vector2(58, 26)
        sync.add_theme_font_size_override("font_size", 10)
        sync.pressed.connect(_on_sync_toggled.bind(inline_sync_key))
        label_row.add_child(sync)
        sync_buttons[inline_sync_key] = sync
        _refresh_sync_button(inline_sync_key)
    var value_label := Label.new()
    value_label.custom_minimum_size.x = 76.0 if not inline_sync_key.is_empty() else 88.0
    value_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
    value_label.add_theme_color_override("font_color", ACCENT)
    value_label.add_theme_font_size_override("font_size", 13)
    label_row.add_child(value_label)

    var slider := HSlider.new()
    slider.min_value = 0.0
    slider.max_value = 1.0
    slider.step = 0.001
    slider.custom_minimum_size.y = 38.0
    slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    slider.value_changed.connect(_on_parameter_changed.bind(key, resolved_spec))
    slider.drag_started.connect(_begin_fx_slider_audition.bind(slider))
    slider.drag_ended.connect(_on_fx_slider_drag_ended)
    row.add_child(slider)
    parameter_controls[key] = {"slider": slider, "label": value_label, "spec_key": resolved_spec}

func _on_parameter_changed(normalized: float, key: String, spec_key: String) -> void:
    var spec: Dictionary = PARAM_SPECS[spec_key]
    current_patch[key] = _value_from_normalized(normalized, spec)
    var controls: Dictionary = parameter_controls[key]
    var value_label := controls["label"] as Label
    value_label.text = _format_parameter_value(key, float(current_patch[key]), spec)
    _refresh_envelope_display()
    _refresh_filter_response_display()
    _refresh_eq_response_display()
    _set_edited(true)
    patch_changed.emit(current_name, current_patch.duplicate(true))

func _begin_fx_slider_audition(slider: HSlider) -> void:
    if designer_context != "fx" or current_category in ["FILTER", "EQ"] or slider == null:
        return
    if fx_audition_active:
        _end_fx_slider_audition(true)
    fx_audition_active = true
    fx_audition_slider = slider
    fx_audition_mouse_filters.clear()
    _set_audition_mouse_passthrough(self, slider)
    _fade_designer_to(0.32, 0.12)

func _on_fx_slider_drag_ended(_value_changed: bool) -> void:
    _end_fx_slider_audition(false)

func _end_fx_slider_audition(immediate := false) -> void:
    if not fx_audition_active and fx_audition_mouse_filters.is_empty():
        if immediate:
            _fade_designer_to(1.0, 0.0)
        return
    fx_audition_active = false
    fx_audition_slider = null
    for control_value in fx_audition_mouse_filters:
        var control := control_value as Control
        if is_instance_valid(control):
            control.mouse_filter = int(fx_audition_mouse_filters[control_value])
    fx_audition_mouse_filters.clear()
    _fade_designer_to(1.0, 0.0 if immediate else 0.12)

func _set_audition_mouse_passthrough(node: Node, active_slider: HSlider) -> void:
    if node is Control:
        var control := node as Control
        fx_audition_mouse_filters[control] = control.mouse_filter
        control.mouse_filter = Control.MOUSE_FILTER_STOP if control == active_slider else Control.MOUSE_FILTER_IGNORE
    for child in node.get_children():
        _set_audition_mouse_passthrough(child, active_slider)

func _fade_designer_to(alpha: float, duration: float) -> void:
    if fx_audition_tween != null:
        if fx_audition_tween.is_valid():
            fx_audition_tween.kill()
        fx_audition_tween = null
    if duration <= 0.0 or not is_inside_tree():
        modulate.a = alpha
        return
    fx_audition_tween = create_tween()
    fx_audition_tween.set_trans(Tween.TRANS_QUAD)
    fx_audition_tween.set_ease(Tween.EASE_OUT)
    fx_audition_tween.tween_property(self, "modulate:a", alpha, duration)

func _on_designer_visibility_changed() -> void:
    if not visible:
        _end_fx_slider_audition(true)

func _on_envelope_graph_changed(
        attack_value: float,
        decay_value: float,
        sustain_value: float,
        release_value: float) -> void:
    var prefix := "filter_" if current_category == "F ENV" else (_sample_key("") if current_category == "S ENV" else "")
    current_patch[prefix + "attack"] = attack_value
    current_patch[prefix + "decay"] = decay_value
    current_patch[prefix + "sustain"] = sustain_value
    current_patch[prefix + "release"] = release_value
    _refresh_controls()
    _set_edited(true)
    patch_changed.emit(current_name, current_patch.duplicate(true))

func _on_waveform_selected(index: int) -> void:
    current_patch["waveform"] = clampi(index, 0, 3)
    # Manually choosing a raw waveform intentionally leaves the factory
    # acoustic model, so oscillator edits behave exactly as shown in the UI.
    current_patch["instrument_model"] = 0
    _set_edited(true)
    patch_changed.emit(current_name, current_patch.duplicate(true))

func _on_phase_mode_selected(index: int) -> void:
    current_patch["phase_reset"] = index == 1
    _set_edited(true)
    patch_changed.emit(current_name, current_patch.duplicate(true))

func _on_lfo_shape_selected(index: int) -> void:
    current_patch[_lfo_key("shape")] = clampi(index, 0, 4)
    _set_edited(true)
    patch_changed.emit(current_name, current_patch.duplicate(true))

func _on_lfo_destination_selected(index: int) -> void:
    current_patch[_lfo_key("destination")] = clampi(index, 0, 3)
    _set_edited(true)
    patch_changed.emit(current_name, current_patch.duplicate(true))

func _on_filter_mode_selected(index: int) -> void:
    current_patch["filter_mode"] = clampi(index, 0, 2)
    _refresh_filter_response_display()
    _set_edited(true)
    patch_changed.emit(current_name, current_patch.duplicate(true))

func _on_filter_graph_changed(cutoff: float, resonance_value: float) -> void:
    current_patch["cutoff"] = cutoff
    current_patch["resonance"] = resonance_value
    _refresh_controls()
    _set_edited(true)
    patch_changed.emit(current_name, current_patch.duplicate(true))

func _on_eq_graph_changed(
        low: float, mid: float, high: float,
        low_frequency: float, mid_frequency: float, high_frequency: float) -> void:
    current_patch["eq_low"] = low
    current_patch["eq_mid"] = mid
    current_patch["eq_high"] = high
    current_patch["eq_low_freq"] = low_frequency
    current_patch["eq_mid_freq"] = mid_frequency
    current_patch["eq_high_freq"] = high_frequency
    _refresh_controls()
    _set_edited(true)
    patch_changed.emit(current_name, current_patch.duplicate(true))

func _reset_eq() -> void:
    current_patch["eq_low"] = 0.0
    current_patch["eq_mid"] = 0.0
    current_patch["eq_high"] = 0.0
    current_patch["eq_low_freq"] = 120.0
    current_patch["eq_mid_freq"] = 1100.0
    current_patch["eq_high_freq"] = 9000.0
    _refresh_controls()
    _record_history()
    _set_edited(true)
    patch_changed.emit(current_name, current_patch.duplicate(true))

func _on_reverb_type_selected(index: int) -> void:
    current_patch["reverb_type"] = clampi(index, 0, 2)
    _set_edited(true)
    patch_changed.emit(current_name, current_patch.duplicate(true))

func _on_preset_selected(index: int) -> void:
    if index < 0 or index >= presets.size():
        return
    var preset: Dictionary = presets[index]
    current_name = str(preset.get("name", "Preset"))
    current_patch = (preset.get("patch", {}) as Dictionary).duplicate(true)
    _set_edited(false)
    _refresh_controls()
    preset_selected.emit(current_name, current_patch.duplicate(true))

func _reset_preset() -> void:
    for preset in presets:
        if str(preset.get("name", "")) != current_name:
            continue
        current_patch = (preset.get("patch", {}) as Dictionary).duplicate(true)
        _set_edited(false)
        _refresh_controls()
        preset_selected.emit(current_name, current_patch.duplicate(true))
        return

func _on_reset_pressed() -> void:
    if designer_context == "fx":
        _reset_current_effect()
    else:
        _reset_preset()

func _reset_current_effect() -> void:
    var keys := _fx_keys_for_category(current_category)
    if keys.is_empty():
        return
    var preset_patch := _current_preset_patch()
    if preset_patch.is_empty():
        return
    for raw_key in keys:
        var key := str(raw_key)
        if preset_patch.has(key):
            current_patch[key] = preset_patch[key]
    _record_history()
    _set_edited(current_patch != preset_patch)
    _refresh_controls()
    patch_changed.emit(current_name, current_patch.duplicate(true))

func _current_preset_patch() -> Dictionary:
    for preset in presets:
        if str(preset.get("name", "")) == current_name:
            return (preset.get("patch", {}) as Dictionary).duplicate(true)
    return {}

func _fx_keys_for_category(category: String) -> Array[String]:
    match category:
        "FILTER":
            return ["filter_mode", "cutoff", "resonance", "filter_env"]
        "EQ":
            return ["eq_low", "eq_mid", "eq_high", "eq_low_freq", "eq_mid_freq", "eq_high_freq"]
        "FX RACK":
            return ["drive", "bitcrusher", "tape_wobble", "stereo_width"]
        "COMPRESSOR":
            return ["compressor", "compressor_threshold", "compressor_ratio", "compressor_attack",
                "compressor_release", "compressor_knee", "compressor_makeup", "compressor_sync"]
        "PHASER":
            return ["phaser_mix", "phaser_rate", "phaser_depth", "phaser_center",
                "phaser_feedback", "phaser_sync"]
        "FLANGER":
            return ["flanger_mix", "flanger_rate", "flanger_depth", "flanger_delay",
                "flanger_feedback", "flanger_sync"]
        "MACROS":
            return ["macro_tone", "macro_movement", "macro_space"]
        "REVERB":
            return ["reverb_mix", "reverb_type", "reverb_size", "reverb_damping",
                "reverb_decay", "reverb_pre_delay", "reverb_low_cut", "reverb_high_cut",
                "reverb_tone", "reverb_gain", "reverb_late"]
        "DELAY":
            return ["delay_mix", "delay_time", "delay_feedback", "delay_sync"]
        "CHORUS":
            return ["chorus_mix", "chorus_rate", "chorus_depth", "chorus_sync"]
        "TREMOLO":
            return ["tremolo_depth", "tremolo_rate", "tremolo_sync"]
    return []

func _refresh_controls() -> void:
    if waveform_picker != null:
        waveform_picker.select(clampi(int(current_patch.get("waveform", 0)), 0, 3))
    if filter_picker != null:
        filter_picker.select(clampi(int(current_patch.get("filter_mode", 0)), 0, 2))
    if reverb_picker != null:
        reverb_picker.select(clampi(int(current_patch.get("reverb_type", 0)), 0, 2))
    _refresh_reverb_reflection_button()
    if phase_picker != null:
        phase_picker.select(1 if bool(current_patch.get("phase_reset", true)) else 0)
    if lfo_shape_picker != null:
        lfo_shape_picker.select(clampi(int(current_patch.get(_lfo_key("shape"), 0)), 0, 4))
    if lfo_destination_picker != null:
        lfo_destination_picker.select(clampi(int(current_patch.get(_lfo_key("destination"), 0)), 0, 3))
    for key in sync_buttons:
        _refresh_sync_button(str(key))
    for key in parameter_controls:
        var controls: Dictionary = parameter_controls[key]
        var spec: Dictionary = PARAM_SPECS[str(controls.get("spec_key", key))]
        var slider := controls["slider"] as HSlider
        var value_label := controls["label"] as Label
        var value := float(current_patch.get(key, spec["min"]))
        slider.set_value_no_signal(_normalized_from_value(value, spec))
        var divisions := _sync_divisions_for_parameter(str(key))
        slider.step = 1.0 / float(divisions.size() - 1) if divisions.size() > 1 else 0.001
        value_label.text = _format_parameter_value(str(key), value, spec)
    _refresh_envelope_display()
    _refresh_filter_response_display()
    _refresh_eq_response_display()
    _refresh_lfo_restart_button()
    _refresh_sample_controls()

func _refresh_sample_controls() -> void:
    if sample_waveform != null:
        var value: Variant = current_patch.get(_sample_key("waveform"), PackedFloat32Array())
        var waveform := value as PackedFloat32Array if value is PackedFloat32Array else PackedFloat32Array()
        sample_waveform.set_waveform(
            waveform,
            float(current_patch.get(_sample_key("start"), 0.0)),
            float(current_patch.get(_sample_key("end"), 1.0)))
    if sample_loop_picker != null:
        sample_loop_picker.select(clampi(int(current_patch.get(_sample_key("loop"), 0)), 0, 2))
    for flag in sample_toggle_buttons:
        var button := sample_toggle_buttons[flag] as Button
        var enabled := bool(current_patch.get(_sample_key(str(flag)), str(flag) in ["follow_pitch", "velocity"]))
        button.set_pressed_no_signal(enabled)
        button.add_theme_stylebox_override("normal", _rounded_box(ACCENT if enabled else PANEL_LIGHT, 10.0))
        button.add_theme_color_override("font_color", Color("#17191D") if enabled else INK)

func _refresh_envelope_display() -> void:
    if envelope_display != null:
        var prefix := "filter_" if current_category == "F ENV" else (_sample_key("") if current_category == "S ENV" else "")
        envelope_display.set_envelope(
            float(current_patch.get(prefix + "attack", 0.01)),
            float(current_patch.get(prefix + "decay", 0.2)),
            float(current_patch.get(prefix + "sustain", 0.7)),
            float(current_patch.get(prefix + "release", 0.3)))

func _refresh_filter_response_display() -> void:
    if filter_response_display != null:
        filter_response_display.set_filter(
            clampi(int(current_patch.get("filter_mode", 0)), 0, 2),
            float(current_patch.get("cutoff", 18000.0)),
            float(current_patch.get("resonance", 0.05)))

func _refresh_eq_response_display() -> void:
    if eq_response_display != null:
        eq_response_display.set_eq(
            float(current_patch.get("eq_low", 0.0)),
            float(current_patch.get("eq_mid", 0.0)),
            float(current_patch.get("eq_high", 0.0)),
            float(current_patch.get("eq_low_freq", 120.0)),
            float(current_patch.get("eq_mid_freq", 1100.0)),
            float(current_patch.get("eq_high_freq", 9000.0)))

func _rebuild_preset_picker() -> void:
    if preset_picker == null:
        return
    preset_picker.clear()
    var selected_index := 0
    for index in presets.size():
        var preset_name := str(presets[index].get("name", "Preset"))
        preset_picker.add_item(preset_name)
        if preset_name == current_name:
            selected_index = index
    if not presets.is_empty():
        preset_picker.select(selected_index)

func _value_from_normalized(normalized: float, spec: Dictionary) -> float:
    var minimum := float(spec["min"])
    var maximum := float(spec["max"])
    if str(spec["curve"]) == "log":
        return minimum * pow(maximum / minimum, normalized)
    return lerpf(minimum, maximum, normalized)

func _normalized_from_value(value: float, spec: Dictionary) -> float:
    var minimum := float(spec["min"])
    var maximum := float(spec["max"])
    var safe := clampf(value, minimum, maximum)
    if str(spec["curve"]) == "log":
        return log(safe / minimum) / log(maximum / minimum)
    return inverse_lerp(minimum, maximum, safe)

func _format_value(value: float, spec: Dictionary) -> String:
    match str(spec["unit"]):
        "%":
            return "%d%%" % int(round(value * 100.0))
        "signed_percent":
            return "%+d%%" % int(round(value * 100.0))
        "hz":
            return "%.1f Hz" % value if value < 100.0 else "%d Hz" % int(round(value))
        "seconds":
            return "%d ms" % int(round(value * 1000.0)) if value < 1.0 else "%.2f s" % value
        "ms":
            return "%.1f ms" % value
        "st":
            return "%.2f st" % value
        "oct":
            return "%.2f oct" % value
        "cents":
            return "%.1f ct" % value
        "db":
            return "%+.1f dB" % value
        "db_unsigned":
            return "%.1f dB" % value
        "ratio":
            return "%.1f:1" % value
        "semitones":
            return "%+.1f st" % value
        "midi":
            var note_names := ["C", "C#", "D", "D#", "E", "F", "F#", "G", "G#", "A", "A#", "B"]
            var note := clampi(int(round(value)), 0, 127)
            return "%s%d" % [note_names[note % 12], (note / 12) - 1]
    return "%.2f" % value

func _format_parameter_value(key: String, value: float, spec: Dictionary) -> String:
    var divisions := _sync_divisions_for_parameter(key)
    if divisions.size() > 1:
        var normalized := _normalized_from_value(value, spec)
        var index := clampi(int(round(normalized * float(divisions.size() - 1))),
            0, divisions.size() - 1)
        return str(divisions[index])
    return _format_value(value, spec)

func _inline_sync_key(parameter_key: String) -> String:
    match parameter_key:
        "compressor_release": return "compressor_sync" if current_category == "COMPRESSOR" else ""
        "phaser_rate": return "phaser_sync" if current_category == "PHASER" else ""
        "flanger_rate": return "flanger_sync" if current_category == "FLANGER" else ""
    return ""

func _sync_key_for_parameter(parameter_key: String) -> String:
    match parameter_key:
        "lfo1_rate": return "lfo1_sync"
        "lfo2_rate": return "lfo2_sync"
        "chorus_rate": return "chorus_sync"
        "tremolo_rate": return "tremolo_sync"
        "delay_time": return "delay_sync"
        "compressor_release": return "compressor_sync"
        "phaser_rate": return "phaser_sync"
        "flanger_rate": return "flanger_sync"
    return ""

func _sync_divisions_for_parameter(parameter_key: String) -> Array:
    var sync_key := _sync_key_for_parameter(parameter_key)
    if sync_key.is_empty() or not bool(current_patch.get(sync_key, false)):
        return []
    if parameter_key == "tremolo_rate":
        return TREMOLO_SYNC_DIVISIONS
    if parameter_key in ["delay_time", "compressor_release"]:
        return TIME_SYNC_DIVISIONS
    return RATE_SYNC_DIVISIONS

func _build_save_prompt() -> void:
    save_overlay = Panel.new()
    save_overlay.visible = false
    save_overlay.z_index = 10
    save_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    save_overlay.add_theme_stylebox_override("panel", _rounded_box(Color(0.02, 0.025, 0.03, 0.82), 0.0))
    add_child(save_overlay)

    var card := Panel.new()
    card.set_anchors_preset(Control.PRESET_CENTER)
    card.position = Vector2(-250, -125)
    card.size = Vector2(500, 250)
    card.add_theme_stylebox_override("panel", _rounded_box(Color("#24272D"), 24.0))
    save_overlay.add_child(card)
    var card_margin := MarginContainer.new()
    card_margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    for side in ["margin_left", "margin_top", "margin_right", "margin_bottom"]:
        card_margin.add_theme_constant_override(side, 26)
    card.add_child(card_margin)
    var content := VBoxContainer.new()
    content.add_theme_constant_override("separation", 14)
    card_margin.add_child(content)
    var title := Label.new()
    title.text = "SAVE PRESET"
    title.add_theme_color_override("font_color", INK)
    title.add_theme_font_size_override("font_size", 22)
    content.add_child(title)
    name_field = LineEdit.new()
    name_field.placeholder_text = "Preset name"
    name_field.max_length = 24
    name_field.custom_minimum_size.y = 54.0
    content.add_child(name_field)
    var actions := HBoxContainer.new()
    actions.add_theme_constant_override("separation", 12)
    content.add_child(actions)
    var cancel := _make_pill("CANCEL")
    cancel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    cancel.pressed.connect(func() -> void: save_overlay.visible = false)
    actions.add_child(cancel)
    var save := _make_pill("SAVE")
    save.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    save.add_theme_stylebox_override("normal", _rounded_box(ACCENT, 27.0))
    save.add_theme_color_override("font_color", Color("#17191D"))
    save.pressed.connect(_confirm_save)
    actions.add_child(save)

func _open_save_prompt() -> void:
    name_field.text = current_name if current_name != "Custom" else ""
    save_overlay.visible = true
    name_field.grab_focus()
    name_field.select_all()

func _confirm_save() -> void:
    var preset_name := name_field.text.strip_edges()
    if preset_name.is_empty():
        name_field.placeholder_text = "Enter a name"
        return
    save_overlay.visible = false
    save_requested.emit(preset_name, current_patch.duplicate(true))

func _set_edited(edited: bool) -> void:
    if edited_label != null:
        edited_label.text = "EDITED" if edited else ""

func _style_category_button(button: Button, active: bool) -> void:
    button.button_pressed = active
    var color := ACCENT if active else PANEL
    var text_color := Color("#17191D") if active else INK
    button.add_theme_stylebox_override("normal", _rounded_box(color, 16.0))
    button.add_theme_stylebox_override("hover", _rounded_box(ACCENT.lightened(0.06) if active else PANEL_LIGHT, 16.0))
    button.add_theme_stylebox_override("pressed", _rounded_box(color, 16.0))
    button.add_theme_stylebox_override("hover_pressed", _rounded_box(color, 16.0))
    button.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
    button.add_theme_color_override("font_color", text_color)
    button.add_theme_color_override("font_hover_color", text_color)
    button.add_theme_color_override("font_pressed_color", text_color)

func _make_pill(text: String) -> Button:
    var button := Button.new()
    button.text = text
    button.custom_minimum_size = Vector2(120, 54)
    button.add_theme_font_size_override("font_size", 14)
    button.add_theme_color_override("font_color", INK)
    button.add_theme_color_override("font_hover_color", INK)
    button.add_theme_color_override("font_pressed_color", Color("#17191D"))
    button.add_theme_stylebox_override("normal", _rounded_box(PANEL, 27.0))
    button.add_theme_stylebox_override("hover", _rounded_box(PANEL_LIGHT, 27.0))
    button.add_theme_stylebox_override("pressed", _rounded_box(ACCENT, 27.0))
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

func _close() -> void:
    visible = false
    closed.emit()
