extends SceneTree

const MainScript := preload("res://scripts/main.gd")

var failures := 0

func _initialize() -> void:
    var app = MainScript.new()
    root.add_child(app)
    await process_frame
    await process_frame

    app.current_sound_name = "Sine"
    app.tonic = 2
    app.minor = false
    app.bpm = 88
    app.synth.set_tonic(2)
    app.synth.set_minor(false)
    app.synth.set_bpm(88)
    app._start_recording()
    var take_id: String = app.active_recording_id
    _check(not take_id.is_empty(), "recording receives a persistent take id")
    app._on_pad_pressed(1)
    for frame in 8:
        await process_frame
    app._on_pad_released(1)
    app._finish_recording(false)

    var take: Dictionary = app._recording_by_id(take_id)
    _check(not take.is_empty(), "finished recording is added to the internal library")
    _check(int(take.get("schema_version", 0)) == app.RECORDING_SCHEMA_VERSION,
        "new takes identify their player-piano recording schema")
    _check((take.get("chords", []) as Array).has("D"), "recording metadata identifies played chords")
    _check(app._default_recording_export_name(take).begins_with("Sine_D_88BPM_"),
        "default export name includes sound, key, BPM, date, and time")
    _check(FileAccess.file_exists(str(take.get("wav_path", ""))), "internal WAV remains available after recording")
    _check(FileAccess.file_exists("user://recordings/%s.json" % take_id), "recording timeline is persisted")

    var midi_path := "user://recordings-test.mid"
    _check(app._write_midi_file(midi_path, take), "recording timeline exports as MIDI")
    var midi := FileAccess.open(midi_path, FileAccess.READ)
    _check(midi != null and midi.get_buffer(4).get_string_from_ascii() == "MThd", "MIDI export has a valid header")
    if midi != null:
        midi.close()

    app._start_recording_playback(take_id)
    _check(app.playback_recording_id == take_id, "play button starts player-piano playback")
    app._stop_recording_playback()
    _check(app.playback_recording_id.is_empty(), "player-piano playback can be stopped")

    take.erase("schema_version")
    app.recordings[app._recording_index_by_id(take_id)] = take
    _check(app._load_recording_wav(str(take.get("wav_path", ""))) != null,
        "legacy WAV audio can be decoded for direct playback")
    app._start_recording_playback(take_id)
    _check(app.playback_recording_id == take_id and app.playback_uses_wav and app.recording_wav_player.playing,
        "a pre-schema recording plays its original WAV instead of silently failing migration")
    app._stop_recording_playback()

    var orphan_wav := "user://recordings/legacy-orphan.wav"
    _check(app._copy_file(str(take.get("wav_path", "")), orphan_wav),
        "legacy fixture creates an orphaned WAV from the earliest recorder format")
    var interrupted := FileAccess.open(orphan_wav, FileAccess.READ_WRITE)
    interrupted.seek(4)
    interrupted.store_32(36)
    interrupted.seek(40)
    interrupted.store_32(0)
    interrupted.close()
    app._load_recordings()
    var recovered_take := app._recording_by_id("legacy-legacy-orphan")
    _check(not recovered_take.is_empty(),
        "orphaned WAV recordings are recovered into the internal library")
    _check(FileAccess.file_exists(str(recovered_take.get("wav_path", ""))) and
        str(recovered_take.get("wav_path", "")).get_file().begins_with("recovered-"),
        "an interrupted zero-length WAV header is repaired without modifying its source file")

    DirAccess.remove_absolute(ProjectSettings.globalize_path(str(take.get("wav_path", ""))))
    DirAccess.remove_absolute(ProjectSettings.globalize_path("user://recordings/%s.json" % take_id))
    DirAccess.remove_absolute(ProjectSettings.globalize_path(midi_path))
    DirAccess.remove_absolute(ProjectSettings.globalize_path(orphan_wav))
    DirAccess.remove_absolute(ProjectSettings.globalize_path("user://recordings/recovered-legacy-orphan.wav"))
    DirAccess.remove_absolute(ProjectSettings.globalize_path("user://recordings/legacy-legacy-orphan.json"))
    app.queue_free()
    await process_frame
    await process_frame
    await process_frame
    _finish()

func _check(condition: bool, message: String) -> void:
    if not condition:
        failures += 1
        push_error("RECORDINGS TEST FAILED: " + message)

func _finish() -> void:
    if failures == 0:
        print("Chord Lover recordings tests passed.")
    quit(failures)
