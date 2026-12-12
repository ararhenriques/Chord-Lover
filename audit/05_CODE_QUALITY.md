# Chord Lover V1 — Code quality and maintainability

## 1. Executive summary

Preserve the native synthesis core, focused controls and regression suites. Refactor the boundaries where files, UI state and audio commands cross between components. The highest priorities are a missing WAV frame bounds check, control state changes after rejected audio commands, and recording metadata writes that can fail silently. A full rewrite would put existing performance and legacy playback behavior at risk without directly resolving these defects.

## 2. Scope and methodology

The working tree was clean. Fetched origin/main, verified the commit, checked out detached HEAD and confirmed **3a07de1c2d1c07b21d92d2e81e2373bf18fd64a8** and a clean tree. Ran `bash scripts/cloud-setup.sh --audit` in an isolated local clone of that HEAD. Reviewed C++, GDScript, bindings, build inputs and tests. Traced sample import, command delivery, recording and playback. Linked a temporary queue probe against the audit's core.a outside the repository. No application changes, other audit reports or pushes.

Paths below are repository-relative. M means `godot/scripts/main.gd`, E means `native/src/synth_engine.cpp`, H means `native/include/chord_lover/synth_engine.hpp`, W means `native/src/wav_recorder.cpp`, and S means `native/src/sample_data.cpp`. Verified includes direct source proofs. Runtime consequences are identified separately. Severity reflects potential impact and reachability.

## 3. Current implementation assessment

The C++17 core exposes a control API and consumes events at render boundaries (H 187–205, E 930–943, 1060–1087). Godot and Android provide adapters. GDScript owns UI, orchestration and persistence. Snake_case methods, descriptive verbs and scoped C++ types make local intent clear. Following a patch across string keys, positional bindings and several successive snapshots is harder. The evidence shows overlapping compatibility paths and duplicated calculations. It does not establish who wrote them.

## 4. Existing strengths

- Keep `godot/scripts/pattern_grid.gd` 27–55 unchanged. `set_bars` bounds the range, `_ensure_steps` owns resizing, and `set_steps` and `get_steps` copy the array. `set_playhead` avoids redundant redraws.
- Preserve W 18–45, 71–110, 126–139. The destructor calls stop, the callback writes bounded PCM to a ring, a worker owns disk writes during capture, and dropped frames are counted. M 2861–2864 makes those drops visible.
- Preserve the rationale in E 1142 onward for quick taps and M 3117–3125 for keeping original PCM during repair. These comments explain behavior a cleanup could easily break. `godot/tests/recordings_test.gd` 103–143 explicitly checks zero-time legacy events and audio-only takes.
- Keep the independent build switches in `CMakeLists.txt` 5–19 and S 13–30's explicit integer byte decoding and nonfinite float handling.

## 5. Findings and supporting evidence

### CODE-01 · High · Verified — WAV reads can exceed the data buffer

S 80–96, 99–124, `load_wav_sample`, checks chunk size and nonzero block alignment. It counts frames using the declared stride but reads each frame using channels times bytes per sample. If the stride is smaller, the last read can extend past a terminal data chunk and the vector. This is a C++ undefined-behavior path established by inspection. No crash was induced. Validate the complete frame layout before counting frames, check lengths against remaining bytes and define treatment of partial frames. Retain supported formats and downmix behavior.

### CODE-02 · High · Verified — Rejected audio commands change control state

H 304–329, 434, `EventQueue`, has 255 usable slots. E 305–350, `set_patch`, `load_sample_layer` and `clear_sample_layer`, mutate control state before admission. E 920–927 clears pad flags before queuing `all_notes_off`. E 1052–1057 counts rejection. M 4874–4901, `_release_all_performance`, ignores the stop result.

**Reproduced** on a fresh engine without rendering. After 256 calls to `set_patch(patch())`, `all_notes_off()` and loading the demo WAV into layer 0 both returned false. The error reported a busy queue, yet `sample_layer_name(0)` returned demo (E 352 onward). Three drops were counted. Stuck notes under real load remain an inference. Commit state on acceptance, guarantee release delivery and document the single-producer, single-consumer assumption behind the index operations. Test saturation, recovery and release with active voices.

### CODE-03 · High · Verified — Save status can conceal missing metadata

M 2826–2867, `_finish_recording`, checks native WAV completion but ignores the metadata result, reports success and clears the event buffers. M 3155–3164, `_save_recording_metadata`, opens the final JSON for overwrite and returns true after an unchecked write. M 3265–3276 updates the displayed rename even if opening fails. M 4302–4306 similarly ignores preset save errors. A WAV may survive while the timeline or rename fails to persist. Stage and verify writes before replacement, distinguish audio-only success and retain retryable state. Test failed open, short write and reload.

### CODE-04 · Medium · Strongly inferred — Recorder shutdown can miss the final batch

W 114–123, `writer_loop`, computes empty before checking the stop flag. A producer can publish frames at W 96–99 between those reads, then `stop` at W 48–68 can observe zero active pushes and signal shutdown. The worker can exit using the earlier empty result. Joining it does not drain the ring. No timing failure was reproduced. Recheck emptiness after observing shutdown with producers quiescent. Stress immediate stop and compare accepted frames with finalized data length through ring wrap.

### CODE-05 · Medium · Verified — Import limits apply after whole-file reads

M 5728–5752, `_on_sample_import_requested`, copies the entire source through a buffer. E 317–325 requests 30 seconds, but S 61–70 reads the entire file again before S 106–117 limits decoded frames. Large inputs therefore consume memory proportional to file size even if rejected. M 5743 also combines whole seconds and sanitized names for overwrite, so same-second collisions could replace a sample and failure cleanup could delete it. Use unique staged files, bounded copying, header-first validation and a documented byte budget. Device memory pressure and collisions were not reproduced.

### CODE-06 · Medium · Verified — Overlapping effects updates multiply queue traffic

M 4513–4550, `_apply_extra_effects`, sends aggregate effects and independently sends compressor, phaser and flanger when available. The movement multiplier 0.12 and synchronized rates occur twice per modulation effect. `godot_extension/src/chord_synth_stream.cpp` 268–314 forwards successive effect snapshots via E 299–310. `godot/scripts/sound_designer.gd` 83–88, 551–555 also lists the keys used in M 4214–4220. The detailed calls carry additional fields. Simply deleting them loses controls. Compute one complete update for current bindings, isolate older fallbacks and test key coverage, ranges and queue cost.

### CODE-07 · Medium · Verified — Independent changes converge in the scene controller

M spans 5,885 lines. `_build_settings_screen` alone occupies 1769–2309. The same script owns preview capture (296–429), recording persistence (3155–3164), patch application (4342–4453) and sample import (5728–5768). E spans 2,452 lines including queue handling, sample rendering (1533 onward) and voice rendering (1634 onward). Split by state ownership first. Give settings construction, recording storage and patch conversion separate interfaces and tests. Keep scene wiring in M. Avoid simultaneous rewrites of voice and event ordering.

### CODE-08 · Low · Verified — Build paths select dependencies differently

`CMakeLists.txt` 19–42 fetches godot-cpp branch 4.5 and Oboe tag 1.10.0. `scripts/cloud-setup.sh` 13, 230–232, 330, 340 selects a specific godot-cpp commit and supplies local sources. Fresh direct builds can drift relative to setup. Centralize immutable revisions and record the engine and binding versions tested together. No incompatibility was demonstrated.

### CODE-09 · Low · Strongly inferred — Legacy export appears orphaned

M 2878–2896 defines `_legacy_export_recording` beside `_export_recording` at 2897–2910. A tracked Godot tree search found only the legacy definition. Check dynamic calls and export behavior before removal. Legacy playback has separate test coverage and should remain.

### CODE-10 · Low · Verified — WAV compatibility depends on the entry point

M 3084–3112, `_ensure_playable_wav`, expects a fixed 44-byte PCM layout and one or two channels. S 80–104 walks chunks and accepts additional formats. W 12–14, 134–136, 142–160 writes native-order integers and PCM, assuming a little-endian host. A valid WAV with intervening metadata can fail the recording gate. M 3120–3123 also trusts an existing recovered sibling by existence alone. Document the internal format, validate recovered copies and retain non-destructive repair. Broaden playback only if the product needs it.

## 6. Missing functionality and edge cases

The observed gaps are failure recovery and boundary validation. Suggested regression cases include inconsistent frame layouts, a valid padded chunk, rapid sample replacement, a rejected clear followed by retry, disk exhaustion on rename, final frames arriving during stop, and an interrupted repair leaving a partial sibling. Preserve the ten-minute UI recording limit (M 44, 291), frame-drop warnings, zero-time note windows, event-only fallback and audio-only playback. These proposed cases were not run.

## 7. Component recommendations

| Decision | Component | Reason |
|---|---|---|
| Preserve | Native rendering, focused controls, tests and worker-based recording | Existing separation and tested behavior are useful |
| Refactor | WAV validation, queue admission, shutdown, persistence and settings | Local defects have identifiable boundaries |
| Rebuild selectively | Effects adapter only if old and current contracts cannot share one conversion | Preserve detailed parameters and compare outputs first |
| Remove conditionally | Orphaned legacy export helper | Require reference and export checks first |

## 8. Prioritized recommendations

1. Address CODE-01–03 first. Require bounded reads, consistent rejected-command state, reliable release and truthful save results after restart.
2. Verify CODE-04 under controlled scheduling and bound CODE-05 import costs. Measure command counts before and after CODE-06.
3. Extract CODE-07 one owner at a time. Assign independent changes to storage, UI and engine interfaces with one integrator for M. Align build inputs, decide WAV compatibility and retire confirmed dead code last.

## 9. Verification limitations

The rootless audit passed native core tests, offline WAV verification (240,000 frames), gestures, icon and Sound Designer tests. It skipped smoke and recording tests because no Linux GDExtension mapping was available. Full application execution, Linux integration, Android builds, device callbacks and recording playback remain unverified. The queue probe deliberately prevented draining and does not measure normal saturation frequency. No sanitizer, fault-injection, concurrency stress or device profiling run was performed. `godot_extension/src/android_audio_driver.cpp` 45–54 and 105–114 show stop, close, reset and callback rendering. Source inspection alone cannot establish callback quiescence on devices.

## 10. Questions requiring human judgment

- Which older extension versions must continue to accept sound patches?
- Should a WAV without saved events be presented as a partial success, and how should retry work?
- Which import byte limits and recording WAV variants should be supported on the lowest-memory target?
- During overload, which continuous parameter changes may be coalesced while preserving performance event order?
