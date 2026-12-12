# Chord Lover V1 · Independent architecture audit

**Baseline** `3a07de1c2d1c07b21d92d2e81e2373bf18fd64a8`  
**Decision recommended** Continue with Godot and C++. Refactor incrementally and selectively replace command delivery and timing if targeted tests justify it.

## 1. Executive summary

The most valuable boundary already exists. A portable instrument renders the same stereo signal for offline use, Godot playback and Android's Oboe callback. Native tests and offline rendering passed. The largest correctness risk is that one musical gesture spans multiple fallible queue writes, while the UI can record success independently. Address this before increasing automation or adding command producers.

The principal growth constraint is the amount of policy in one Godot controller. Split it around performance, audio routing and saved data while retaining the existing gesture signals and recording semantics. No evidence here establishes a framework limitation requiring a full rewrite. End-to-end suitability remains conditional on integration and device measurements.

## 2. Scope and methodology

Verified empty Git porcelain status, fetched origin/main, confirmed the object was a commit, checked it out detached and compared the full HEAD hash with the designated value. Status remained clean. Inspected source, build configuration and tests independently. Ran `bash scripts/cloud-setup.sh --audit` twice in its temporary workspaces. Both exited 1. See §9 for results.

Verified means directly observed in source or command output. Strongly inferred means a consequence of a specific execution path without runtime reproduction. Unverified identifies open runtime questions. Severity reflects potential user impact. References use baseline line numbers. For brevity **Main** means `godot/scripts/main.gd`, **Stream** means `godot_extension/src/chord_synth_stream.cpp`, **Driver** means `godot_extension/src/android_audio_driver.cpp`, **Engine** means `native/src/synth_engine.cpp` and **Header** means `native/include/chord_lover/synth_engine.hpp`.

## 3. Current implementation assessment

### Component relationships

```text
project.godot → main.tscn → Main (Control)
                              ├─ creates one performance surface ← pad signals
                              ├─ creates Sound Designer, pattern and recording UI
                              ├─ loads settings, libraries, take JSON and WAV
                              ├─ controls Godot WAV player → device
                              └─ ClassDB → ChordSynthStream → shared SynthEngine
                                               ├─ Godot ChordSynthPlayback
                                               └─ AndroidAudioDriver (Oboe)
```

The project selects one root scene. Main._ready loads data, builds controls, starts audio and connects resize handling. Layouts are selected at runtime. Replacement releases performance state before freeing the old control. This is a useful substitution point for new layouts. See `godot/project.godot:9`, `godot/main.tscn:1–11`, Main:253–267, 591–606, 1361–1389, 1469–1537.

The scene-level initializer registers stream and playback classes (`godot_extension/src/register_types.cpp:8–13,26–34`). Main._start_audio checks ClassDB, sets parameters and tries Android native audio first. Success returns before creating the Godot player. Missing registration displays a status and returns. Driver.start attempts exclusive then shared access, reads the actual rate and sets it before requesting start (Main:2415–2451, Driver:17–51).

### Execution and ownership

```text
Godot control path → bound methods → harmony, pads, requested patch
                                              │
                                      bounded event queue
                                              ↓
Godot _mix OR Oboe onAudioReady → render → consume_events
                                              ↓
                                  voices → effects → gain → limiter
                                              ├─ PCM ring → writer thread → WAV
                                              └─ add monitor click → stereo device
```

The callback pulls the next block. The stream creates a shared engine and supplies it to playback or the Android driver (Stream:49–73,505–523, Driver:105–114). The engine owns fixed voice storage and separate control/render sample references (Header:431–465). Event slots are published with release/acquire indices. The writer uses a separate ring, counts drops and joins on stop after checking active pushes (`native/src/wav_recorder.cpp:31–57,71–99,114–139`). Stop can therefore wait for storage.

### Representative operations traced in source

1. **Live chord.** `godot/scripts/performance_surface.gd:291–295` emits pad_pressed. Main:1371–1375,2524–2545 dispatches by mode, optionally releases a previous chord and passes degree, color, velocity and inversion. Stream:434–441,734–735 binds and forwards the call. Engine:631–692 resolves the chord, computes humanization delays and queues individual notes. consume_events starts voices at block processing time. render mixes and limits stereo, captures the instrument and adds the click (Engine:930–1019,1060–1078). The selected callback returns those frames.
2. **Pattern pad.** Main:2535–2537,279–285,5578–5605 selects a pattern and polls time. Enabled steps release and retrigger through the same binding, update the playhead and schedule release at 72% of the interval. Disabling 32nds suppresses odd steps while advancing the grid. Audio follows the live path.
3. **Saved take.** Main._start_recording_playback snapshots settings and prefers decoded WAV. On Android it can stop native audio. Godot plays the WAV directly and its position drives visuals. With no usable WAV, normalized events drive the synth using elapsed milliseconds. With neither, the UI reports unavailable audio. Stop and native resume have separate handling (Main:3360–3415,3442–3485,3555–3615). These are static traces, without playback verification.

## 4. Existing strengths

- **ARCH-01 · Informational · Verified.** The core builds independently. Root `CMakeLists.txt:5–43` separates tests, demo and optional extension, fetching godot-cpp at 4.5 and Oboe at 1.10.0 for Android. `godot_extension/CMakeLists.txt:1–26` isolates the driver and links the C++17 adapter. Harmony has its own implementation including inversion and voicing logic (`native/src/harmony.cpp:214–240,285–300`). This permits deterministic musical tests outside Godot.
- **ARCH-02 · Informational · Verified.** Recording separates rendered sound from performance intent. The recorder taps after limiting and before the monitor click (Engine:979–1019). The player uses WAV timing for visuals and supports event fallback (Main:3368–3405,3442–3463). Preserve legacy audio-only takes and this click exclusion through any migration.

## 5. Findings and supporting evidence

### ARCH-03 · High · Verified — Command failure can split musical state

Header:303–330,434 implements a 256-slot ring with one reserved slot. With two slots free and no concurrent drain, a three-note chord publishes two notes then returns false before setting pad.active (Engine:679–692). chord_off skips inactive pads (Engine:899–917). all_notes_off clears bookkeeping before its own fallible enqueue (920–927). enqueue counts drops (1052–1058). Main:2538–2543 logs the chord without checking the result, unlike the checked strum path at 5529–5540. Sustained orphan notes and replay divergence are plausible. Their frequency is unknown.

Publish a gesture atomically or reserve enough capacity before mutation. Guarantee a recovery release under pressure and distinguish accepted events from requested ones. Test failures at each note boundary.

### ARCH-04 · Medium · Verified — Patch and sample state can diverge

Main._apply_sound_patch maps dictionary fields and macros into many optional calls (4342–4454). Stream:193–222,337–355 repeatedly reads and replaces settings. Engine.set_patch updates control_patch_ before an unchecked enqueue. load_sample_layer changes the control reference even on queue rejection, while clear ignores rejection (Engine:305–356). Thus readback can describe an unapplied change. Group patch edits into one validated snapshot and report acceptance. Keep the previous sample on rejection.

### ARCH-05 · High · Strongly inferred — Pattern timing accumulates frame delays

Main._process_pattern triggers at most one due step per frame and _trigger_pattern_step sets the next deadline relative to actual dispatch (279–285,5578–5605). At 120 BPM the interval is 62.5 ms. A 100 ms stall can span multiple deadlines, and lateness shifts subsequent steps. The native click advances in samples (Engine:1003–1014). Relative drift is likely under load. No jitter measurement was made. Test against a shared sample clock and decide whether missed steps should skip or catch up.

### ARCH-06 · Medium · Verified — Main owns several independent lifecycles

Main coordinates boot, surface replacement, recording deletion, playback restoration, patch conversion, configuration and scheduling (253–267,1381–1389,3284–3353,3555–3615,4342–4454,4552–4649,5578–5605). Adding a new playback mode requires considering live releases, logging, visual replay and restoration. Extract a performance controller, audio session and take repository behind existing signals. Keep Main responsible for composition and layout.

### ARCH-07 · Medium · Strongly inferred — Shared lifetime requires explicit thread ownership

Header:306–324 uses load/store indices without multi-writer reservation. It assumes one producer and one consumer. Each playback created by Stream:61–73 shares the engine. Playback stop also requests all_notes_off (Stream:25–31). Engine.set_sample_rate directly mutates coefficients read during render (234–242,948–951,968–996). Normal startup chooses one callback and configures rate first. Concurrent playback, stop from a second producer or live rate changes would violate those assumptions. No race was observed. Specify thread affinity and verify callback shutdown before handover. Serialize future MIDI or automation producers.

### ARCH-08 · Medium · Verified — Save errors can go unnoticed

Main._save_user_patterns, _save_user_sound_presets, _save_sample_library and _save_settings discard ConfigFile.save results (4101–4104,4302–4306,4337–4340,4617–4649). _save_recording_metadata checks open but writes directly to the destination and returns true after close (3155–3164). A failed save can leave the session ahead of disk. Centralize error reporting and test failed writes and recovery with previous files intact.

### ARCH-09 · Medium · Verified — Integration coverage depends on platform

`godot/addons/chord_lover/chord_lover.gdextension:1–12` maps Windows x86-64 and Android arm64 debug/release only. Building a shared library elsewhere does not supply a matching loader entry. Both audits skipped smoke and recording tests. Use an existing supported runner for the real binding and playback checks. Add Linux packaging if it serves the intended development or release matrix.

### ARCH-10 · Medium · Verified — Sound Designer audition check failed twice

`godot/tests/sound_designer_test.gd:171–179` invokes audition, waits 0.16 seconds and checks active state plus alpha near 0.32. `godot/scripts/sound_designer.gd:1246–1255,1282–1293` requests a 0.12-second fade. Both runs failed line 174. The combined assertion does not isolate state, tween timing or environment effects. Capture both values and tween completion before changing behavior or test tolerances.

## 6. Missing functionality and edge cases

- **ARCH-11 · Medium · Strongly inferred.** Callback cost can spike during edits. Engine.consume_events drains until empty and replaces shared sample references (1060–1064,1114–1116). Header:300–324 copies events and retains references in consumed slots until overwrite. If a slot is reused before the render reference is replaced, the final sample release can occur on the callback. Measure reclamation and queue drain time during rapid sample swaps. Defer destruction if confirmed.
- **ARCH-12 · Medium · Unverified.** Device headroom at maximum polyphony remains unknown. Engine.render scans all 64 slots each frame and calls render_voice for non-idle voices (Header:184,435, Engine:935–945,1634–1645,1972). Two sample layers and per-voice synthesis add work. Profile worst callback duration and underruns with effects, recording and small buffers before raising limits.
- Include held-pad layout swaps, rapid native stop/resume, app interruption, missing samples, truncated metadata, empty event lists and legacy WAV-only takes in regression coverage. These are proposed probes, not observed failures.

## 7. Component recommendations

| Component | Decision | Reason |
|---|---|---|
| Godot shell, custom controls and pad signals | Preserve | Existing interchangeable layouts and passing gesture checks |
| Harmony, voice DSP, offline renderer and WAV writer | Preserve | Independently executable core and useful capture semantics |
| Main, settings, library and playback policy | Refactor | Separate state ownership and expose failures |
| GDExtension and Oboe adapters | Refactor | Keep backends, centralize capability checks and route ownership |
| Command publication and transport clock | Selectively rebuild if local changes fail stress tests | Replace only the units that cannot guarantee coherent delivery and timing |
| Redundant compatibility paths | Remove only after version and take compatibility tests | No unconditional deletion justified |

**Incremental refactoring** offers the lowest migration risk and can begin with characterization tests. **Selective rebuilding** is justified where the unit of work must change from notes to gestures or frame deadlines to sample positions. Retain current inputs and compare emitted events and audio. **Complete rebuilding** would require revalidating gesture behavior, sound, file compatibility and device routing. Reconsider only if measured requirements remain unmet after isolated prototypes show the host or adapter is the limiting factor.

## 8. Prioritized recommendations

1. **P0** Reproduce queue saturation with zero through three free slots. Verify rejected commands leave no partial notes, stale samples or false timeline entries and that release always succeeds. Establish the single-renderer invariant.
2. **P1** Restore a reliable integration signal. Isolate the audition failure and run supported-platform smoke and recording tests with advancing audio position, visual sync, event fallback and legacy WAVs. Stress Android route transitions.
3. **P1** Measure pattern phase against the click under frame stalls and callback time against buffer duration. Prototype a sample-clock scheduler if drift exceeds the agreed musical tolerance.
4. **P2** Extract data stores and audio session ownership one at a time. Compare saved fixtures, gesture sequences and offline output before and after each extraction.

## 9. Verification limitations

Both rootless runs used GCC 14.2 and Godot 4.7.2. Native core tests, demo rendering, the 240,000-frame WAV check, gesture tests and icon tests passed twice. Sound Designer failed twice. The Linux loader reported extension errors. Smoke and recording integration were explicitly skipped. No full application execution, linked Linux integration, Android build, device listening, timing benchmark, race detector or forced queue overflow was performed. Offline success does not establish live latency or musical fidelity.

## 10. Questions requiring human judgment

1. Which devices, buffer sizes, voice counts and timing tolerances define acceptable performance?
2. After a stall, should the pattern preserve beat phase, play every missed step or pause?
3. Should a timeline preserve attempted gestures or only accepted audio commands? Which historical take and preset versions require compatibility?
4. Is Linux a shipping target, a development host or solely a core-test environment?
