extends SceneTree

var failures := 0

func _initialize() -> void:
    if not ClassDB.class_exists("ChordSynthStream"):
        _fail("ChordSynthStream GDExtension class is registered")
        _finish()
        return

    var stream = ClassDB.instantiate("ChordSynthStream")
    stream.set_sample_rate(48000.0)
    stream.set_tonic(0)
    stream.set_minor(false)
    stream.set_max_voices(64)
    _check(stream.get_max_voices() == 64, "native adapter accepts a 64-voice polyphony limit")
    stream.set_bpm(137.0)
    _check(is_equal_approx(stream.get_bpm(), 137.0), "native adapter accepts tempo changes")
    stream.set_metronome_enabled(true)
    _check(stream.is_metronome_enabled(), "native adapter enables the metronome")
    stream.set_metronome_enabled(false)
    stream.set_oscillator(2, 0.28, 0.025)
    stream.set_instrument_model(1)
    stream.set_envelope(0.002, 0.65, 0.03, 0.90)
    stream.set_filter(0, 6500.0, 0.12, 0.78)
    stream.set_lfo(0.3, 0.0, 0.0)
    stream.set_chorus(0.04, 0.55, 3.5)
    stream.set_tremolo(0.12, 5.0)
    stream.set_delay(0.08, 0.24, 0.18)
    _check(stream.has_method("set_reverb_extended"),
        "native adapter exposes expanded reverb controls")
    stream.set_reverb_extended(
        1, 0.28, 0.72, 0.42, 2400.0, 32.0, 110.0, 9800.0, 0.58, -1.5, true)
    stream.set_compressor(0.65, -20.0, 4.0, 0.008, 0.18, 6.0, 2.0)
    stream.set_phaser(0.22, 0.4, 0.72, 900.0, 0.18)
    stream.set_flanger(0.16, 0.3, 0.65, 2.8, 0.24)

    _check(stream.chord_name(1) == "C", "degree 1 is C")
    _check(stream.chord_name(2) == "Dm", "degree 2 is Dm")
    _check(stream.chord_name(7) == "Bdim", "degree 7 is B diminished")
    _check(stream.chord_name(5, 2) == "G7", "dominant color produces G7")
    _check(Array(stream.chord_notes(1)) == [60, 64, 67], "C chord exposes correct MIDI notes")
    _check(Array(stream.chord_notes(1, 0, -1)) == [55, 60, 64],
        "native adapter exposes negative inversions below root position")
    _check(Array(stream.strum_chord_notes(1, 0, 0, 6, 0.5)).size() == 6,
        "native adapter exposes exact strum notes for MIDI capture")

    var playback = stream.instantiate_playback()
    playback.start()
    _check(stream.chord_on(1), "chord event enters native queue")
    var frames: PackedVector2Array = playback.mix_audio(1.0, 1024)
    _check(frames.size() == 1024, "native playback returns requested frame count")
    var peak := 0.0
    for frame in frames:
        peak = maxf(peak, maxf(absf(frame.x), absf(frame.y)))
    _check(peak > 0.001, "native playback renders audible samples")
    _check(stream.chord_morph(1, 2), "held chord accepts a legato color morph")
    var morphed_frames: PackedVector2Array = playback.mix_audio(1.0, 1024)
    var morphed_peak := 0.0
    for frame in morphed_frames:
        morphed_peak = maxf(morphed_peak, maxf(absf(frame.x), absf(frame.y)))
    _check(morphed_peak > 0.001, "legato color morph keeps audio continuous")
    _check(stream.all_notes_off(), "full chord clears before strum test")
    playback.mix_audio(1.0, 512)
    _check(stream.chord_strum_note(1, 5, 0, 0.85, 0, 6),
        "native adapter accepts an individual note from a six-string chord")
    var strummed_frames: PackedVector2Array = playback.mix_audio(1.0, 1024)
    var strummed_peak := 0.0
    for frame in strummed_frames:
        strummed_peak = maxf(strummed_peak, maxf(absf(frame.x), absf(frame.y)))
    _check(strummed_peak > 0.001, "native adapter renders a strummed chord tone")
    _check(stream.chord_off(1), "native adapter releases strummed tones")
    var recording_path := "user://smoke-recording.wav"
    _check(stream.start_recording(recording_path), "native WAV recording starts")
    playback.mix_audio(1.0, 1024)
    _check(stream.stop_recording(), "native WAV recording finalizes")
    _check(FileAccess.file_exists(recording_path), "native WAV recording is written")
    _check(stream.recorded_frame_count() == 1024, "native WAV recording captures rendered frames")
    _check(stream.recording_dropped_frame_count() == 0, "native WAV recording drops no frames")
    DirAccess.remove_absolute(ProjectSettings.globalize_path(recording_path))
    _check(stream.chord_off(1), "release event enters native queue")
    playback.stop()
    _finish()

func _check(condition: bool, message: String) -> void:
    if not condition:
        _fail(message)

func _fail(message: String) -> void:
    failures += 1
    push_error("SMOKE TEST FAILED: " + message)

func _finish() -> void:
    if failures == 0:
        print("Chord Lover Godot smoke test passed.")
    quit(failures)
