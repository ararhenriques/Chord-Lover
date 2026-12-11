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
    app.current_color = 0
    app.color_bank = 0
    app.degree_inversions = {1: 0, 2: 0, 3: 0, 4: 0, 5: 0, 6: 0, 7: 0}
    app.performance.set_inversions(app.degree_inversions)
    app.synth.set_tonic(2)
    app.synth.set_minor(false)
    app.synth.set_bpm(88)
    app._start_recording()
    var take_id: String = app.active_recording_id
    _check(not take_id.is_empty(), "recording receives a persistent take id")
    app._on_color_selected(3)
    app._on_color_selected(0)
    app._on_pad_pressed(1)
    for frame in 8:
        await process_frame
    # Give the headless audio thread enough real time to render WAV frames;
    # consecutive test processes can otherwise finish these frames before the
    # output callback runs at all.
    await create_timer(0.12).timeout
    app._on_pad_released(1)
    app._finish_recording(false)

    var take: Dictionary = app._recording_by_id(take_id)
    _check(not take.is_empty(), "finished recording is added to the internal library")
    _check(int(take.get("schema_version", 0)) == app.RECORDING_SCHEMA_VERSION,
        "new takes identify their player-piano recording schema")
    _check((take.get("chords", []) as Array).has("D"), "recording metadata identifies played chords")
    _check((take.get("events", []) as Array).any(func(event: Dictionary):
        return str(event.get("type", "")) == "color" and int(event.get("color", -1)) == 3),
        "recording timeline captures color-wheel movement even while no chord is held")
    _check(app._default_recording_export_name(take).begins_with("Sine_D_88BPM_"),
        "default export name includes sound, key, BPM, date, and time")
    _check(FileAccess.file_exists(str(take.get("wav_path", ""))), "internal WAV remains available after recording")
    _check(_wav_has_audible_pcm(str(take.get("wav_path", ""))),
        "saved recording contains audible PCM rather than an empty or silent payload")
    _check(FileAccess.file_exists("user://recordings/%s.json" % take_id), "recording timeline is persisted")

    var midi_path := "user://recordings-test.mid"
    _check(app._write_midi_file(midi_path, take), "recording timeline exports as MIDI")
    var midi := FileAccess.open(midi_path, FileAccess.READ)
    _check(midi != null and midi.get_buffer(4).get_string_from_ascii() == "MThd", "MIDI export has a valid header")
    if midi != null:
        midi.close()

    app._open_recordings_screen()
    _check(app.recordings_scroll.vertical_scroll_mode == ScrollContainer.SCROLL_MODE_AUTO and
        app.recordings_scroll.scroll_deadzone == 5 and
        app.recordings_scroll.mouse_force_pass_scroll_events,
        "recordings library uses normal touch and wheel scrolling")
    var delete_button := _find_button(app.recordings_list, "DELETE")
    _check(delete_button != null and delete_button.mouse_filter == Control.MOUSE_FILTER_PASS and
        delete_button.mouse_force_pass_scroll_events,
        "recording action buttons let a list drag pass through to the scroll container")
    app._start_recording_playback(take_id)
    _check(app.playback_recording_id == take_id and app.playback_uses_wav and
        app.recording_wav_player.playing and not app.playback_events.is_empty(),
        "play uses the saved WAV for audio while retaining the player-piano timeline")
    app.degree_inversions[3] = 2
    app.performance.set_inversions(app.degree_inversions)
    app._show_recording_keystrokes(take_id)
    _check(app.playback_visualizing and not app.recordings_screen.visible and
        app.record_button.text == "STOP",
        "eye action reveals the keyboard and turns REC into a player-piano stop control")
    await create_timer(0.04).timeout
    app._process_recording_playback()
    _check(app.recording_wav_player.get_playback_position() > 0.0 and app.playback_event_index > 0,
        "recording playback advances both audible WAV time and the visual event timeline")
    app._apply_recorded_event({"type": "color", "color": 12, "bank": 1})
    _check(app.current_color == 12 and app.color_selector.selected_color == 12 and
        app.color_selector.selected_item == 4 and app.color_selector.get_color_bank() == 1,
        "player-piano view tracks the recorded color-wheel position without emitting a live gesture")
    app._apply_recorded_event({"type": "chord_on", "degree": 3, "color": 12,
        "velocity": 0.85, "inversion": -1})
    _check(app.performance.get_playback_pressed_degrees().has(3) and
        app.performance.get_inversion(3) == -1,
        "recorded chord-on visibly uses its absolute inversion instead of adding the live inversion")
    app._apply_recorded_event({"type": "chord_off", "degree": 3})
    _check(not app.performance.get_playback_pressed_degrees().has(3),
        "recorded chord-off events visibly release their degree key")
    app._on_record_button_pressed()
    _check(app.playback_recording_id.is_empty() and not app.playback_visualizing and
        app.performance.get_playback_pressed_degrees().is_empty() and
        app.record_button.text == "REC",
        "the top-row stop control ends player-piano playback without leaving a highlighted key")

    var zero_time_take := {
        "id": "legacy-zero-time",
        "schema_version": 0,
        "duration_ms": 0,
        "wav_path": "user://recordings/missing-zero-time.wav",
        "events": [
            {"type": "chord_on", "degree": 1, "color": 0, "time_ms": 0},
            {"type": "chord_off", "degree": 1, "time_ms": 0},
            {"type": "all_off", "time_ms": 0},
        ],
    }
    app.recordings.append(zero_time_take)
    app._start_recording_playback("legacy-zero-time")
    app.playback_started_msec = Time.get_ticks_msec() - 1
    app._process_recording_playback()
    _check(app.playback_recording_id == "legacy-zero-time" and
        app.playback_event_index == 1 and app.playback_duration_msec >= 250,
        "zero-time legacy events keep an audible note window instead of switching on and off together")
    app._stop_recording_playback()

    take["schema_version"] = 1
    app.recordings[app._recording_index_by_id(take_id)] = take
    _check(app._load_recording_wav(str(take.get("wav_path", ""))) != null,
        "legacy WAV audio can be decoded for direct playback")
    app._start_recording_playback(take_id)
    _check(app.playback_recording_id == take_id and app.playback_uses_wav and
        not app.playback_events.is_empty(),
        "an older-schema take uses its saved audio without losing its player-piano timeline")
    app._stop_recording_playback()

    var wav_only_take := take.duplicate(true)
    wav_only_take["id"] = "legacy-audio-only"
    wav_only_take["schema_version"] = 0
    wav_only_take["events"] = []
    app.recordings.append(wav_only_take)
    app._start_recording_playback("legacy-audio-only")
    _check(app.playback_recording_id == "legacy-audio-only" and app.playback_uses_wav and
        app.recording_wav_player.playing,
        "a genuinely audio-only legacy recording still uses its original WAV")
    app._stop_recording_playback()

    var timeline_only_id := "legacy-timeline-only"
    var timeline_only_take := take.duplicate(true)
    timeline_only_take["id"] = timeline_only_id
    timeline_only_take["wav_path"] = "user://recordings/moved-or-missing.wav"
    _check(app._save_recording_metadata(timeline_only_take),
        "older timeline fixture is saved with a missing historical WAV path")
    app._load_recordings()
    _check(not app._recording_by_id(timeline_only_id).is_empty(),
        "loading retains an older event timeline even when its historical WAV moved")
    app._start_recording_playback(timeline_only_id)
    _check(app.playback_recording_id == timeline_only_id and not app.playback_uses_wav and
        not app.playback_events.is_empty(),
        "a recording with no recoverable WAV falls back to event-based audio playback")
    app.playback_started_msec = Time.get_ticks_msec() - 1
    app._process_recording_playback()
    _check(app.playback_event_index > 0,
        "event-only fallback advances through its recording timeline")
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

    for fixture_index in range(7):
        var scroll_take := take.duplicate(true)
        scroll_take["id"] = "scroll-fixture-%d" % fixture_index
        scroll_take["name"] = "Scroll fixture %d" % fixture_index
        app.recordings.append(scroll_take)
    app._rebuild_recordings_list()
    await process_frame
    await process_frame
    app.recordings_scroll.scroll_vertical = 120
    await process_frame
    _check(app.recordings_scroll.scroll_vertical > 0,
        "recordings list moves vertically when its content exceeds the screen")
    for fixture_index in range(app.recordings.size() - 1, -1, -1):
        if str(app.recordings[fixture_index].get("id", "")).begins_with("scroll-fixture-"):
            app.recordings.remove_at(fixture_index)

    var delete_id := "delete-fixture"
    var delete_wav := "user://recordings/%s.wav" % delete_id
    var delete_metadata := "user://recordings/%s.json" % delete_id
    _check(app._copy_file(str(take.get("wav_path", "")), delete_wav),
        "delete fixture has its own saved WAV")
    var delete_take := take.duplicate(true)
    delete_take["id"] = delete_id
    delete_take["name"] = "Delete me"
    delete_take["wav_path"] = delete_wav
    delete_take.erase("source_wav_path")
    app.recordings.append(delete_take)
    _check(app._save_recording_metadata(delete_take), "delete fixture has persisted metadata")
    app._rebuild_recordings_list()
    app._open_recording_delete(delete_id)
    _check(app.recording_delete_overlay.visible,
        "delete action asks for confirmation before removing a take")
    app._confirm_recording_delete()
    _check(app._recording_by_id(delete_id).is_empty() and
        not FileAccess.file_exists(delete_wav) and not FileAccess.file_exists(delete_metadata),
        "confirmed deletion removes the row, WAV, and player-piano metadata")

    DirAccess.remove_absolute(ProjectSettings.globalize_path(str(take.get("wav_path", ""))))
    DirAccess.remove_absolute(ProjectSettings.globalize_path("user://recordings/%s.json" % take_id))
    DirAccess.remove_absolute(ProjectSettings.globalize_path(
        "user://recordings/%s.json" % timeline_only_id))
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

func _find_button(node: Node, text: String) -> Button:
    if node is Button and (node as Button).text == text:
        return node as Button
    for child in node.get_children():
        var match := _find_button(child, text)
        if match != null:
            return match
    return null

func _wav_has_audible_pcm(path: String) -> bool:
    var file := FileAccess.open(path, FileAccess.READ)
    if file == null or file.get_length() <= 44:
        return false
    file.seek(44)
    while file.get_position() + 1 < file.get_length():
        var sample := file.get_16()
        var signed_sample := sample if sample < 32768 else sample - 65536
        if absi(signed_sample) > 64:
            file.close()
            return true
    file.close()
    return false

func _finish() -> void:
    if failures == 0:
        print("Chord Lover recordings tests passed.")
    quit(failures)
