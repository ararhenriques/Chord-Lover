# Chord Lover V1 · QA and reliability audit

## 1. Executive summary

Preserve the native and Godot suites. The rootless audit passed its supported checks. It cannot certify a playable build. Prioritize a working extension integration gate and recording durability before expanding test volume. The most consequential code finding is that a take can appear saved when its timeline failed to persist. No evidence here warrants a wholesale rebuild.

## 2. Scope and methodology

The initial Git tree was clean. Fetched origin/main, verified commit `3a07de1c2d1c07b21d92d2e81e2373bf18fd64a8`, checked it out detached and confirmed the exact HEAD and clean status. Reviewed implementation, test entry points, build scripts, tracked workflow inventory and local history. No other audits were consulted.

Ran `bash scripts/cloud-setup.sh --audit` on Linux x86_64 with GCC 14.2, Python 3.12.14 and Godot 4.7.2. Exit 0. Native core, demo WAV, gesture, icon and Sound Designer passed. Import completed with extension errors. Smoke and recordings explicitly skipped. Three additional sequential core runs using a private temporary directory passed. A second render matched byte for byte on this host. Independent analysis of four consecutive 60,000-frame windows found normalized RMS 0.03239–0.03268 in both channels. This establishes signal presence across the file, without establishing pitch accuracy.

Verified denotes observed results or directly inspectable code. Strongly inferred denotes a plausible runtime consequence with an identified mechanism. Unverified denotes a behavior needing execution. Severity reflects potential impact, including missed regressions.

## 3. Current implementation assessment

`scripts/cloud-setup.sh:27–28` dispatches to `scripts/cloud-audit.sh:10–50`. It archives committed native and Godot files, isolates HOME and XDG data, builds four C++17 sources directly, bounds execution time and checks Godot success messages. Uncommitted edits are absent from this snapshot. `native/CMakeLists.txt:17–32` separately defines compiler warnings, one CTest executable and a demo target.

`native/tests/core_tests.cpp:865–878` aggregates five groups and returns failure on any counted check. Godot uses standalone SceneTree scripts. The smoke test instantiates the registered class directly. The recordings test loads the main script and exercises a real take. Only the latter checks synchronized playback progress.

History is thin. The local log spans initial release 317712d, version change 6ed4d2e and two environment commits. `CHANGELOG.md:15–20,47–56,70–71` documents noise, retrigger, scrolling, legacy playback and inversion concerns with incomplete early history. Treat these as regression targets. Their presence in the changelog does not establish current failures.

## 4. Existing strengths

- `native/tests/core_tests.cpp:60–150,184–197,363–420` checks exact note arrays, bounded finite audio, release to silence and queued retriggers. These checks can catch audible regressions even when a file still renders.
- `recording_tests` at lines 778–822 separates monitor click from exported PCM. `sampler_tests` at 825–861 generates a 440 Hz fixture, checks root detection within a semitone and isolates sample-only output.
- `godot/tests/gesture_test.gd:101–145,289–311,401–439,800–819` covers acquisition before release, mirrored targets, polyphonic retargeting and synthesized mouse duplication. `godot/tests/sound_designer_test.gd:20–56` checks panel state, ordering and preset values.
- `godot/tests/recordings_test.gd:70–100,103–159,162–214` checks advancing WAV time and event index, highlights clearing on stop, a minimum window for zero-time events, legacy recovery and confirmed deletion. Preserve these cases even while execution is blocked.

## 5. Findings and supporting evidence

| ID | Severity | Confidence | Evidence and consequence |
|---|---|---|---|
| QA-01 | High | Verified | In `godot/scripts/main.gd:2826–2864,3155–3164,3265–3276`, `_finish_recording` handles failed WAV stop but ignores the Boolean from `_save_recording_metadata` and reports success. Rename also ignores it. Open failure returns false and the helper never checks the write result. After restart, names or player-piano data may be missing even if audio survives. No disk failure was injected. |
| QA-02 | High | Verified | `scripts/cloud-audit.sh:37–50` skips both adapter suites. Import and passing test logs contained Linux extension errors. `godot/addons/chord_lover/chord_lover.gdextension:7–12` maps Windows x64 and Android arm64 only. Exit status and a generic pass line allow other nonfatal errors through. This is a coverage gap. |
| QA-03 | High | Strongly inferred | `native/src/synth_engine.cpp:305–349,1052–1059` updates control state before enqueue. Patch and clear ignore rejection. Sample load reports busy after replacing the control pointer. If saturated, displayed and rendered state may diverge until another update. `native/tests/core_tests.cpp:197,231` checks normal drop counts only in those scenarios. |
| QA-04 | Medium | Verified | `scripts/cloud-audit.sh:24–35` accepts any nonzero payload matching its declared length and format. One impulse or a shortened valid WAV can pass. `native/tools/render_demo.cpp:57–85` uses its own writer. In `core_tests.cpp:814–820` the zero-initialized metronome vector is checked without validating the read count. Missing PCM could pass as silence. |
| QA-05 | Medium | Verified | `native/tests/core_tests.cpp:782–783,802–803,828–829` removes fixed temporary filenames. The audit isolates HOME but leaves TMPDIR inherited. `godot/tests/recordings_test.gd:54,162,216–223` creates and deletes predictable user files. Concurrent jobs can collide and manual runs can affect matching files in a real profile. |
| QA-06 | Medium | Strongly inferred | `godot/tests/recordings_test.gd:35,80–83,137–159` samples progress after 40 ms, checks legacy audio-only startup and offsets the fallback clock manually. Slow mixers may fail spuriously. A later stall or silent fallback could pass. `main.gd:3442–3463` uses separate WAV and monotonic clocks. |
| QA-07 | Medium | Verified | `godot/tests/recordings_test.gd:54–69` checks only MThd and scroll properties. A malformed track or drag that activates DELETE could pass. `godot/tests/smoke_test.gd:48–70` checks peaks after morph and strum, so residual sound can mask a missing new note. |
| QA-08 | Medium | Verified | No tracked GitHub workflow was found. `scripts/cloud-setup.sh:9–21,229–236` pins major dependencies, while `cloud-audit.sh:5–22` uses PATH tools and HEAD. `scripts/build-android.ps1:40–57` ends at the extension target. These commands alone cannot attest to the candidate APK or an agent’s unstaged edits. External CI is unknown. |
| QA-09 | High | Unverified | `godot/scripts/main.gd:44,291–293,3601–3621` has ten-minute auto-stop and Android native resume retries at 50 ms intervals with a terminal error. `native/src/wav_recorder.cpp:48–68,82–98,114–139` joins a writer and counts ring drops. Actual stop latency, sustained capture and recovery after device interruption remain unknown. |

## 6. Missing functionality and edge cases

The missing evidence concerns test coverage. Product behavior requiring a decision appears in section 10. Paths below are relative to `native/tests/core_tests.cpp` for C++ groups and `godot/tests/` for scripts.

| Feature | Existing evidence | Proposed missing test |
|---|---|---|
| Harmony and voicing | harmony_tests 67–150, smoke_test.gd 38–46 blocked | Sweep tonic, scale, inversion and note count across MIDI limits. Compare adapter and core. |
| Voices, FX and sampler | synth_tests 151–260, sound_design_tests 261–777, sampler_tests 825–861 | Vary block sizes and rates, overload voices and queue, reject truncated samples and test the 30 s limit in synth_engine.cpp:322. |
| Offline render and capture | Demo and recording_tests 778–822 | Require 240,000 frames for this fixture, per-channel energy, expected chord spectra, clipping and transient bounds. Compare decoded recorder PCM with source. |
| Gestures and layouts | gesture_test.gd 101–145,289–439 | Dispatch real multi-touch through viewport, cancel on focus loss, rotate mid-hold and release outside. Assert no stuck notes. |
| Pattern, tempo and settings | gesture_test.gd 800–819,893–976 | Run pattern across tempo changes and delayed frames, assert step order and stop. Restart with corrupt settings. See main.gd:5578–5588. |
| Designer and icon | sound_designer_test.gd 20–56, icon_test.gd 3–17 | Verify patch reaches audio, save and reload, check small-screen clipping and installed launcher icon. PNG creation alone misses blank artwork. |
| Extension and live output | smoke_test.gd 5–82 blocked | Instantiate main scene, assert fresh note energy after silence, verify release and device output. |
| Takes and library | recordings_test.gd 7–52,162–223 blocked | Simulate storage failure, interrupted writes, duplicate names and shared WAV references. Reopen in a fresh process and verify surviving data. |
| Playback and export | recordings_test.gd 54–159 blocked | Poll multiple advancing positions to a deadline, bound visual drift, verify audible fallback, natural end and immediate replay. Independently parse MIDI tempo, ticks, note pairs and end marker. |
| Android lifecycle and load | Desktop gesture configuration at gesture_test.gd 102–103 | Exercise route change, background, repeated WAV to live transitions, ten-minute boundary and sustained thermal load on hardware. |

## 7. Component recommendations

| Decision | Component and rationale |
|---|---|
| Preserve | Native fixtures, signal checks, gesture sequences, legacy takes, playback progress and the fast isolated audit. They encode specific historical behavior. |
| Refactor | Separate fixtures per process, split CTest groups for diagnostics, make log checks suite-specific, strengthen PCM and MIDI assertions, expose persistence failures and queue rejection consistently. |
| Rebuild | No existing subsystem merits replacement on this evidence. Add the missing platform integration jobs around existing tests. |
| Remove | Retire reliance on fixed shared filenames and header-only acceptance once stronger checks exist. Retain cheap format checks as early diagnostics. |

## 8. Prioritized recommendations and mandatory gates

1. **P0 · Every agent change affecting executable behavior.** Require the rootless suite against the exact candidate revision, record SHA and tool versions, isolate TMPDIR and user data, retain logs and fail on unexpected engine errors. Allow only the known Linux extension diagnostics in the partial job. For local edits run the same checks on a disposable candidate snapshot. Require a regression case for every bug fix.
2. **P0 · Integration.** Require smoke for adapter or audio changes. Follow `AGENTS.md:7–10` for recording, metadata, export, lifecycle and player-piano work. Require recordings playback before handoff and device playback when connected. Route blocked jobs to a compatible runner. Add failed metadata write, restart and retry cases first. A skip leaves the gate pending.
3. **P1 · CI on pull requests.** Build CMake Debug and Release, run CTest and all five Godot scripts on Windows. Add Linux sanitizer jobs for native memory and thread checks. Require DSP fixtures for audio changes and viewport event tests for input changes. Include queue saturation, recovery to silence and patch reconciliation. Archive failing WAVs, event traces and per-suite results.
4. **P1 · Nightly and before release.** Run 44.1 and 48 kHz with varied callback sizes, slow storage, repeated record/play/stop cycles and a multi-hour soak. Track callback deadline misses, drop counters, memory growth, stop latency and drift. Compare to approved device baselines. Stress beyond capacity should report loss and recover.
5. **P0 · Release acceptance.** Build the actual arm64 release APK with pinned tools. Verify version and changelog together per `AGENTS.md:3–6`. Install clean and upgrade with legacy takes on lower-end and current devices. Require launch, audible live play after WAV stop, synchronized progress, valid exports, recovery after interruption and no unexpected drops under normal load. Hold release on missing mandatory evidence, crashes, data loss, stuck voices or unresolved high-impact regressions. Record artifact hash, device, OS, audio route and results.

## 9. Verification limitations

No full application, Linux adapter, Android build, smoke or recording integration run was performed. An additional CMake Release attempt stopped because cmake was unavailable. No measured coverage percentage, sanitizer result, physical listening assessment or sustained performance result is claimed.

For smoke and recordings, provision Godot 4.7 on Windows x64, CMake, a compatible C++ toolchain and pinned godot-cpp. Build chord_lover_godot into the mapped Debug path, import the project in an isolated writable profile and confirm ChordSynthStream registration. Run `godot --headless --path godot --script res://tests/smoke_test.gd` and the equivalent for `recordings_test.gd` with a processing audio mixer. Linux additionally needs a matching shared library and extension mapping. Android requires SDK, NDK, CMake, Oboe, matching export templates, signing configuration and arm64 hardware with ADB. Headless mixing cannot verify speaker output.

## 10. Questions requiring human judgment

- Should a WAV with failed metadata be retained as audio-only, offered for retry or marked incomplete?
- What playback drift, callback latency and memory growth are acceptable on the lowest supported device?
- Should interruption finalize a take or pause it, and what should happen to held notes on resume?
- Which legacy recordings and Android devices define the supported upgrade matrix?
