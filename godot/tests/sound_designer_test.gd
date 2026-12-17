extends SceneTree

const SoundDesignerScript := preload("res://scripts/sound_designer.gd")

var failures := 0
var checks_run := 0

func _initialize() -> void:
    var designer: SoundDesigner = SoundDesignerScript.new()
    root.add_child(designer)
    await process_frame

    var sine := _patch(0, 0.01, 0.12, 0.78, 0.18)
    var harp := _patch(2, 0.002, 0.65, 0.03, 0.90)
    var library: Array[Dictionary] = [
        {"name": "Sine", "factory": true, "patch": sine},
        {"name": "Harp Pluck", "factory": true, "patch": harp},
    ]
    designer.configure(library, "Sine", sine)
    designer.set_designer_context("sound")
    _check(designer.sound_rail.visible and not designer.effects_rail.visible and designer.craft_header_button.visible,
        "Sound Settings contains sound design and Craft without the effects column")
    designer.set_designer_context("fx")
    _check(not designer.sound_rail.visible and designer.effects_rail.visible and designer.current_category == "FX RACK" and
        designer.craft_header_button.visible and designer.craft_header_button.text == "FX CRAFT",
        "FX Settings owns the extracted effects column")
    _check(designer.reset_button.text == "FX RESET",
        "the reset action is explicitly labeled FX Reset in the FX menu")
    _check(designer.effects_scroll != null and
        designer.effects_scroll.vertical_scroll_mode == ScrollContainer.SCROLL_MODE_AUTO and
        designer.effects_scroll.scroll_deadzone == 5 and
        (designer.category_buttons["FX RACK"] as Button).text == "CHARACTER" and
        (designer.category_buttons["COMPRESSOR"] as Button).custom_minimum_size.y == 58.0 and
        (designer.category_buttons["COMPRESSOR"] as Button).mouse_filter == Control.MOUSE_FILTER_PASS,
        "the full FX column passes drags into its touch-scrollable rail")
    _check((designer.category_buttons["FILTER"] as Button).get_parent() == designer.effects_rail,
        "the filter module lives in FX rather than Sound Designer")
    _check((designer.category_buttons["EQ"] as Button).get_index() ==
        (designer.category_buttons["FILTER"] as Button).get_index() + 1,
        "EQ sits directly below Filter in the FX menu")
    designer.set_designer_context("sound")
    _check(designer.get_current_name() == "Sine", "selected preset name is retained")
    _check(int(designer.get_current_patch()["waveform"]) == 0, "selected preset parameters load")
    designer.current_patch["instrument_model"] = 3
    designer._on_waveform_selected(1)
    _check(int(designer.get_current_patch()["instrument_model"]) == 0,
        "manually selecting an oscillator leaves the hidden factory instrument model")
    designer._on_preset_selected(0)
    designer.current_patch["harmonic_mix"] = 0.75
    designer._set_edited(true)
    designer._reset_preset()
    _check(is_zero_approx(float(designer.get_current_patch()["harmonic_mix"])) and designer.edited_label.text.is_empty(),
        "Reset restores the selected preset and clears its edited state")

    designer._on_preset_selected(1)
    _check(designer.get_current_name() == "Harp Pluck", "preset selection changes the active sound")
    _check(int(designer.get_current_patch()["waveform"]) == 2, "preset selection changes the waveform")

    designer.set_designer_context("fx")
    designer._show_category("FILTER")
    _check(designer.filter_picker != null, "filter page exposes its mode selector")
    _check(designer.parameter_controls.has("cutoff"), "filter page exposes cutoff")
    _check(designer.parameter_controls.has("resonance"), "filter page exposes resonance")
    _check(designer.filter_response_display != null, "filter page exposes an interactive response graph")
    designer._begin_fx_slider_audition(designer.parameter_controls["cutoff"]["slider"] as HSlider)
    _check(not designer.fx_audition_active and is_equal_approx(designer.modulate.a, 1.0),
        "Filter sliders stay opaque and do not enter keyboard audition mode")
    designer.filter_response_display.size = Vector2(800, 220)
    var filter_handle := designer.filter_response_display._handle_position()
    var graph_cutoff_before := float(designer.get_current_patch()["cutoff"])
    var graph_resonance_before := float(designer.get_current_patch()["resonance"])
    designer.filter_response_display._drag_handle(filter_handle + Vector2(-180, -60))
    _check(float(designer.get_current_patch()["cutoff"]) < graph_cutoff_before and
        float(designer.get_current_patch()["resonance"]) > graph_resonance_before,
        "dragging the filter graph changes cutoff and resonance")
    designer._on_filter_mode_selected(1)
    _check(int(designer.get_current_patch()["filter_mode"]) == 1 and designer.filter_response_display.mode == 1,
        "low-pass, high-pass, and band-pass modes stay synchronized with the graph")
    designer._show_category("EQ")
    _check(designer.eq_response_display != null and designer.parameter_controls.has("eq_low") and
        designer.parameter_controls.has("eq_mid") and designer.parameter_controls.has("eq_high"),
        "EQ exposes its three-point response graph and Low, Mid, and High sliders")
    designer._begin_fx_slider_audition(designer.parameter_controls["eq_low"]["slider"] as HSlider)
    _check(not designer.fx_audition_active and is_equal_approx(designer.modulate.a, 1.0),
        "EQ sliders stay opaque and do not enter keyboard audition mode")
    designer.eq_response_display.size = Vector2(800, 260)
    var mid_handle := designer.eq_response_display._handle_position(1)
    var mid_frequency_before := float(designer.get_current_patch()["eq_mid_freq"])
    designer.eq_response_display._begin_drag(mid_handle)
    designer.eq_response_display._drag_handle(Vector2(mid_handle.x + 110.0, designer.eq_response_display._db_y(6.0)))
    _check(is_equal_approx(float(designer.get_current_patch()["eq_mid"]), 6.0) and
        is_equal_approx((designer.parameter_controls["eq_mid"]["slider"] as HSlider).value, 0.75) and
        float(designer.get_current_patch()["eq_mid_freq"]) > mid_frequency_before,
        "dragging an EQ point updates both its frequency and matching gain slider")
    designer._reset_eq()
    _check(is_zero_approx(float(designer.get_current_patch()["eq_low"])) and
        is_zero_approx(float(designer.get_current_patch()["eq_mid"])) and
        is_zero_approx(float(designer.get_current_patch()["eq_high"])),
        "Reset EQ returns all three bands to 0 dB")
    designer.set_designer_context("sound")
    designer._show_category("ADSR")
    _check(designer.envelope_display != null, "ADSR page exposes the envelope curve")
    designer.envelope_display.size = Vector2(800, 250)
    var amp_points := designer.envelope_display._envelope_points()
    var attack_before := float(designer.get_current_patch()["attack"])
    designer.envelope_display._begin_drag(amp_points[1])
    designer.envelope_display._drag_handle(amp_points[1] + Vector2(110, 0))
    _check(float(designer.get_current_patch()["attack"]) > attack_before,
        "dragging the ADSR attack dot updates its slider-backed parameter")
    designer._show_category("F ENV")
    _check(designer.parameter_controls.has("filter_attack"), "filter envelope has independent attack")
    _check(designer.parameter_controls.has("filter_release"), "filter envelope has independent release")
    designer.envelope_display.size = Vector2(800, 250)
    var filter_points := designer.envelope_display._envelope_points()
    var filter_sustain_before := float(designer.get_current_patch()["filter_sustain"])
    designer.envelope_display._begin_drag(filter_points[2])
    designer.envelope_display._drag_handle(filter_points[2] + Vector2(0, 70))
    _check(float(designer.get_current_patch()["filter_sustain"]) < filter_sustain_before,
        "dragging the filter-envelope dot updates filter sustain")
    designer._show_category("OSC")
    _check(designer.parameter_controls.has("drift"), "oscillator page exposes analogue drift")
    _check(designer.parameter_controls.has("glide"), "oscillator page exposes glide time")
    _check(designer.phase_picker != null, "oscillator page exposes free/reset phase")
    designer._show_category("LFO")
    _check(designer.lfo_tab_buttons.size() == 2, "LFO page exposes two modulators")
    _check(designer.parameter_controls.has("lfo1_rate"), "LFO 1 exposes rate")
    designer._select_lfo(2)
    _check(designer.parameter_controls.has("lfo2_amount"), "LFO 2 exposes amount")
    _check(designer.sync_buttons.has("lfo2_sync"), "LFO 2 exposes tempo sync")
    designer._on_sync_toggled("lfo2_sync")
    designer._on_parameter_changed(0.5, "lfo2_rate", "lfo2_rate")
    _check((designer.parameter_controls["lfo2_rate"]["label"] as Label).text == "1/4" and
        is_equal_approx((designer.parameter_controls["lfo2_rate"]["slider"] as HSlider).step, 0.25),
        "synced LFO rates show and snap to musical divisions")
    designer.set_designer_context("fx")
    designer._show_category("REVERB")
    _check(designer.reverb_picker != null, "reverb page exposes room, hall, and ambient types")
    _check(designer.reverb_reflection_button != null and
        designer.reverb_reflection_button.text == "LATE DELAY",
        "reverb page exposes its early/late reflection toggle")
    for reverb_key in ["reverb_decay", "reverb_pre_delay", "reverb_low_cut",
            "reverb_high_cut", "reverb_tone", "reverb_gain"]:
        _check(designer.parameter_controls.has(reverb_key),
            "reverb page exposes %s" % reverb_key)
    designer._on_parameter_changed(0.5, "reverb_decay", "reverb_decay")
    _check((designer.parameter_controls["reverb_decay"]["label"] as Label).text.ends_with("ms"),
        "reverb decay is displayed in milliseconds")
    designer._on_parameter_changed(0.4, "reverb_pre_delay", "reverb_pre_delay")
    _check((designer.parameter_controls["reverb_pre_delay"]["label"] as Label).text == "100.0 ms",
        "reverb pre-delay is displayed in milliseconds")
    designer._on_parameter_changed(0.8, "reverb_gain", "reverb_gain")
    _check((designer.parameter_controls["reverb_gain"]["label"] as Label).text == "+0.0 dB",
        "reverb output gain is displayed in decibels")
    _check((designer.parameter_controls["reverb_low_cut"]["label"] as Label).text.ends_with("Hz") and
        (designer.parameter_controls["reverb_high_cut"]["label"] as Label).text.ends_with("Hz"),
        "reverb cut filters use frequency units")
    designer._toggle_reverb_reflections()
    _check(not bool(designer.current_patch["reverb_late"]) and
        designer.reverb_reflection_button.text == "EARLY DELAY",
        "reverb toggle switches the patch to early-reflection focus")
    var delay_before_fx_reset := float(designer.current_patch["delay_mix"])
    designer.current_patch["reverb_mix"] = 0.64
    designer.current_patch["reverb_decay"] = 9300.0
    designer.current_patch["delay_mix"] = 0.37
    designer._reset_current_effect()
    _check(is_equal_approx(float(designer.current_patch["reverb_mix"]), float(harp["reverb_mix"])) and
        is_equal_approx(float(designer.current_patch["reverb_decay"]), float(harp["reverb_decay"])) and
        bool(designer.current_patch["reverb_late"]) == bool(harp["reverb_late"]) and
        is_equal_approx(float(designer.current_patch["delay_mix"]), 0.37) and
        not is_equal_approx(float(designer.current_patch["delay_mix"]), delay_before_fx_reset),
        "FX Reset restores only the effect page currently being edited")
    var reverb_mix_slider := designer.parameter_controls["reverb_mix"]["slider"] as HSlider
    designer._begin_fx_slider_audition(reverb_mix_slider)
    var faded := await _await_fade(designer, 0.32, true)
    _check(faded,
        "holding a non-Filter/EQ FX slider fades the screen")
    _check(designer.mouse_filter == Control.MOUSE_FILTER_IGNORE,
        "FX audition lets a second touch pass through the designer to the keyboard")
    _check(reverb_mix_slider.mouse_filter == Control.MOUSE_FILTER_STOP,
        "the first finger retains exclusive control of its active FX slider")
    designer._end_fx_slider_audition(false)
    var restored := await _await_fade(designer, 1.0, false)
    _check(restored and
        designer.mouse_filter == Control.MOUSE_FILTER_STOP,
        "releasing an FX slider restores solid appearance and normal input")
    designer._begin_fx_slider_audition(reverb_mix_slider)
    _check_fade_steps(designer, 1.0, 0.32, "holding")
    designer._end_fx_slider_audition(false)
    _check_fade_steps(designer, 0.32, 1.0, "releasing")
    designer._show_category("CHORUS")
    _check(designer.sync_buttons.has("chorus_sync"), "chorus page exposes tempo sync")
    designer._on_sync_toggled("chorus_sync")
    designer._on_parameter_changed(0.75, "chorus_rate", "chorus_rate")
    _check((designer.parameter_controls["chorus_rate"]["label"] as Label).text == "1/8",
        "synced chorus rate displays a musical division instead of Hertz")
    designer._show_category("TREMOLO")
    _check(designer.parameter_controls.has("tremolo_depth"), "tremolo page exposes depth")
    _check(designer.parameter_controls.has("tremolo_rate"), "tremolo page exposes rate")
    _check(designer.sync_buttons.has("tremolo_sync"), "tremolo page exposes tempo sync")
    designer._on_sync_toggled("tremolo_sync")
    _check(bool(designer.get_current_patch()["tremolo_sync"]), "tempo sync state is stored in the sound patch")
    designer._on_parameter_changed(7.0 / 10.0, "tremolo_rate", "tremolo_rate")
    var tremolo_controls: Dictionary = designer.parameter_controls["tremolo_rate"]
    _check((tremolo_controls["label"] as Label).text == "1/16",
        "synced tremolo displays a musical note division instead of Hertz")
    _check(is_equal_approx((tremolo_controls["slider"] as HSlider).step, 1.0 / 10.0),
        "synced tremolo snaps across straight and triplet divisions")
    designer._show_category("DELAY")
    _check(designer.sync_buttons.has("delay_sync"), "delay page exposes tempo sync")
    designer._on_sync_toggled("delay_sync")
    designer._on_parameter_changed(0.5, "delay_time", "delay_time")
    _check((designer.parameter_controls["delay_time"]["label"] as Label).text == "1/4",
        "synced delay time displays a musical division instead of milliseconds")
    designer._show_category("SAMPLE")
    _check(designer.sample_waveform != null and designer.sample_loop_picker != null,
        "sample page exposes waveform trimming and playback mode")
    _check(designer.parameter_controls.has("sample1_root") and designer.parameter_controls.has("sample1_gain"),
        "sample page exposes root tuning and layer level")
    designer._on_sample_range_changed(0.12, 0.82)
    _check(is_equal_approx(float(designer.current_patch["sample1_start"]), 0.12) and
        is_equal_approx(float(designer.current_patch["sample1_end"]), 0.82),
        "waveform handles store non-destructive sample trim points")
    designer._show_category("S ENV")
    _check(designer.parameter_controls.has("sample1_attack") and designer.envelope_display != null,
        "each sample layer has a touch-responsive ADSR page")
    designer._show_category("FX RACK")
    _check(designer.parameter_controls.has("drive") and designer.parameter_controls.has("stereo_width"),
        "effects rack exposes character and master controls")
    _check(not designer.parameter_controls.has("compressor") and not designer.parameter_controls.has("phaser_mix"),
        "expanded processors have moved out of the compact FX Rack")
    designer._show_category("COMPRESSOR")
    _check(designer.parameter_controls.has("compressor_threshold") and
        designer.parameter_controls.has("compressor_ratio") and
        designer.parameter_controls.has("compressor_attack") and
        designer.parameter_controls.has("compressor_release") and
        designer.parameter_controls.has("compressor_knee") and
        designer.parameter_controls.has("compressor_makeup") and
        designer.sync_buttons.has("compressor_sync"),
        "Compressor has a dedicated page with complete dynamics and Sync controls")
    designer._on_sync_toggled("compressor_sync")
    designer._on_parameter_changed(0.5, "compressor_release", "compressor_release")
    _check((designer.parameter_controls["compressor_release"]["label"] as Label).text == "1/4",
        "synced compressor release shows a musical division")
    designer._show_category("PHASER")
    _check(designer.parameter_controls.has("phaser_depth") and
        designer.parameter_controls.has("phaser_center") and
        designer.parameter_controls.has("phaser_feedback") and designer.sync_buttons.has("phaser_sync"),
        "Phaser has a dedicated page with depth, center, feedback, mix, rate, and Sync")
    designer._on_sync_toggled("phaser_sync")
    designer._on_parameter_changed(0.5, "phaser_rate", "phaser_rate")
    _check((designer.parameter_controls["phaser_rate"]["label"] as Label).text == "1/4",
        "synced phaser rate shows a musical division")
    designer._show_category("FLANGER")
    _check(designer.parameter_controls.has("flanger_depth") and
        designer.parameter_controls.has("flanger_delay") and
        designer.parameter_controls.has("flanger_feedback") and designer.sync_buttons.has("flanger_sync"),
        "Flanger has a dedicated page with depth, delay, feedback, mix, rate, and Sync")
    designer._on_sync_toggled("flanger_sync")
    designer._on_parameter_changed(0.75, "flanger_rate", "flanger_rate")
    _check((designer.parameter_controls["flanger_rate"]["label"] as Label).text == "1/8",
        "synced flanger rate shows a musical division")
    designer._show_category("MACROS")
    _check(designer.parameter_controls.has("macro_tone") and designer.parameter_controls.has("macro_space"),
        "performance macros expose Tone, Movement, and Space")
    designer._show_category("CRAFT")
    _check(designer.category_buttons.has("CRAFT"), "Craft remains accessible from the top row")
    designer._toggle_craft_lock("OSC")
    await process_frame
    _check(bool(designer.craft_locks.get("OSC", false)) and designer.current_category == "CRAFT",
        "locking the oscillator defers the Craft rebuild and does not crash")
    var history_before := designer.patch_history.size()
    designer._craft_patch(false)
    _check(designer.patch_history.size() == history_before + 1,
        "Craft creates a reversible preset variation")
    designer.set_designer_context("fx")
    designer._show_category("FX CRAFT")
    var waveform_before_fx_craft := int(designer.current_patch["waveform"])
    var cutoff_before_fx_craft := float(designer.current_patch["cutoff"])
    var resonance_before_fx_craft := float(designer.current_patch["resonance"])
    var attack_before_fx_craft := float(designer.current_patch["attack"])
    designer._craft_patch(true, true)
    _check(int(designer.current_patch["waveform"]) == waveform_before_fx_craft and
        (not is_equal_approx(float(designer.current_patch["cutoff"]), cutoff_before_fx_craft) or
            not is_equal_approx(float(designer.current_patch["resonance"]), resonance_before_fx_craft)) and
        is_equal_approx(float(designer.current_patch["attack"]), attack_before_fx_craft),
        "FX Craft now owns the filter while preserving oscillator and envelope parameters")

    designer.add_user_preset("Soft Room", sine)
    _check(designer.get_current_name() == "Soft Room", "saved user preset becomes active")
    _check(designer.presets.size() == 3, "saved user preset joins the library")
    designer.queue_free()
    _finish()

# Drive a second real hold/release synchronously, before the next SceneTree tick.
# custom_step can advance paused tweens, so require the application to start it.
func _check_fade_steps(designer: SoundDesigner, start: float, target: float, action: String) -> void:
    var tween := designer.fx_audition_tween
    var previous := designer.modulate.a
    var interpolates := is_equal_approx(previous, start)
    var sampled_thirds := [false, false, false]
    var finished_ms := -1
    var endpoint_ms := -1
    var samples: Array[float] = []
    if tween != null and tween.is_running():
        for tick in range(1, 201):
            var running := tween.custom_step(0.005)
            var alpha := designer.modulate.a
            var ms := tick * 5
            if is_equal_approx(alpha, target):
                if endpoint_ms < 0:
                    endpoint_ms = ms
            else:
                var progress := (alpha - start) / (target - start)
                interpolates = interpolates and endpoint_ms < 0 and \
                    (alpha - previous) * (target - start) > 0.0 and progress > 0.0 and progress < 1.0
                if progress > 0.0 and progress < 1.0:
                    sampled_thirds[int(progress * 3.0)] = true
                samples.append(alpha)
            previous = alpha
            if not running:
                finished_ms = ms
                break
    _check(interpolates and not sampled_thirds.has(false), action + " interpolates through intermediate opacities")
    _check(endpoint_ms >= 115 and endpoint_ms <= 125 and finished_ms >= 115 and finished_ms <= 125,
        action + " completes a 120 ms fade within one 5 ms step")
    print("FX fade steps %s endpoint_ms=%d finished_ms=%d samples=%s" %
        [action, endpoint_ms, finished_ms, samples])

# SceneTree timers can expire before the tween processes that frame. Observe
# both the completed tween and the UI state, on hold and release.
func _await_fade(designer: SoundDesigner, target: float, active: bool) -> bool:
    var tween := designer.fx_audition_tween
    var started := Time.get_ticks_msec()
    var frames := 0
    var max_delta := 0.0
    while Time.get_ticks_msec() - started < 1000 and frames < 240:
        if tween == null or tween != designer.fx_audition_tween or designer.fx_audition_active != active:
            break
        if not tween.is_valid():
            break
        await process_frame
        frames += 1
        max_delta = maxf(max_delta, root.get_process_delta_time())
    var elapsed := Time.get_ticks_msec() - started
    print("FX fade target=%s frames=%d wall_ms=%d max_delta=%f tween_s=%f alpha=%f active=%s" %
        [target, frames, elapsed, max_delta, tween.get_total_elapsed_time() if tween != null else -1.0,
        designer.modulate.a, designer.fx_audition_active])
    return tween != null and tween == designer.fx_audition_tween and not tween.is_valid() and \
        elapsed < 1000 and designer.fx_audition_active == active and is_equal_approx(designer.modulate.a, target)

func _patch(waveform: int, attack: float, decay: float, sustain: float, release: float) -> Dictionary:
    return {
        "waveform": waveform,
        "harmonic_mix": 0.0,
        "noise_mix": 0.0,
        "drift": 0.0,
        "glide": 0.045,
        "phase_reset": true,
        "filter_mode": 0,
        "cutoff": 18000.0,
        "resonance": 0.05,
        "filter_env": 0.0,
        "attack": attack,
        "decay": decay,
        "sustain": sustain,
        "release": release,
        "filter_attack": attack,
        "filter_decay": decay,
        "filter_sustain": sustain,
        "filter_release": release,
        "lfo_rate": 0.3,
        "lfo_pitch": 0.0,
        "lfo_filter": 0.0,
        "lfo_sync": false,
        "lfo1_shape": 0,
        "lfo1_rate": 0.3,
        "lfo1_destination": 0,
        "lfo1_amount": 0.0,
        "lfo1_retrigger": true,
        "lfo1_sync": false,
        "lfo2_shape": 0,
        "lfo2_rate": 0.3,
        "lfo2_destination": 1,
        "lfo2_amount": 0.0,
        "lfo2_retrigger": true,
        "lfo2_sync": false,
        "chorus_mix": 0.0,
        "chorus_rate": 0.6,
        "chorus_depth": 4.0,
        "chorus_sync": false,
        "tremolo_depth": 0.0,
        "tremolo_rate": 5.0,
        "tremolo_sync": false,
        "delay_mix": 0.0,
        "delay_time": 0.24,
        "delay_feedback": 0.18,
        "delay_sync": false,
        "compressor": 0.0,
        "compressor_threshold": -18.0,
        "compressor_ratio": 4.0,
        "compressor_attack": 0.01,
        "compressor_release": 0.09,
        "compressor_knee": 6.0,
        "compressor_makeup": 0.0,
        "compressor_sync": false,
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
        "reverb_mix": 0.0,
        "reverb_type": 0,
        "reverb_size": 0.5,
        "reverb_damping": 0.5,
        "reverb_decay": 1800.0,
        "reverb_pre_delay": 18.0,
        "reverb_low_cut": 80.0,
        "reverb_high_cut": 12000.0,
        "reverb_tone": 0.5,
        "reverb_gain": 0.0,
        "reverb_late": true,
        "eq_low": 0.0,
        "eq_mid": 0.0,
        "eq_high": 0.0,
        "eq_low_freq": 120.0,
        "eq_mid_freq": 1100.0,
        "eq_high_freq": 9000.0,
    }

func _check(condition: bool, message: String) -> void:
    checks_run += 1
    if not condition:
        failures += 1
        push_error("SOUND DESIGNER TEST FAILED: " + message)

func _finish() -> void:
    if failures == 0:
        print("sound_designer checks run: ", checks_run)
        print("Chord Lover sound designer tests passed.")
    quit(failures)
