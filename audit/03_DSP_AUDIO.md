# Chord Lover V1 — DSP and audio systems audit

## 1. Executive summary

**Preserve the native engine and refactor selectively.** The highest priority is reliable note release. I reproduced three sustained voices after a failed all-notes-off. I also measured a discontinuity on mute and missing Tonewheel frequencies. The default sine path tracked pitch and release closely across three rates. The demo had ample sample headroom. Neither result establishes mobile reliability.

## 2. Scope and methodology

The tree was clean. I fetched origin/main, verified the commit object, checked out detached HEAD and confirmed **3a07de1c2d1c07b21d92d2e81e2373bf18fd64a8**. I inspected source and ran `bash scripts/cloud-setup.sh --audit`. Native core, demo WAV, gesture, icon and Sound Designer checks passed. Native suites include harmony, synth, sound design, recording and sampler tests (`native/tests/core_tests.cpp:67,151,261,778,825`). The script archives HEAD under /tmp (`scripts/cloud-audit.sh:10–24`). I used that copy for temporary C++ probes and NumPy measurements. No application edits or listening evaluation.

References below use **E** for `native/src/synth_engine.cpp`, **H** for `native/include/chord_lover/synth_engine.hpp`, **UI** for `godot/scripts/main.gd`, **G** for `godot_extension/src/chord_synth_stream.cpp`, and **A** for `godot_extension/src/android_audio_driver.cpp`. Verified means observed in code or reproduced as specified. Inferred impacts are predictions.

## 3. Current implementation assessment

1. **Control and presets.** UI `_on_pad_pressed` and `_on_pad_released` route normal, single-chord, arp and pattern gestures and track held order (2524–2568). Factory and user dictionaries are completed and transformed by tone, movement and space controls before individual setters (UI `_build_factory_sound_presets`, `_complete_sound_patch`, `_load_user_sound_presets`, `_apply_sound_patch`, 4106–4126, 4245–4308, 4342 onward). G setters 124–282 feed sanitized native patch snapshots (E 72–153, 251–315). Render drains commands at block entry (E 930–936, 1060–1137).
2. **Harmony and ownership.** E `chord_for_degree` 528–573 preserves explicit inversions and extends actual chord tones up to 12 notes. Voice leading uses a stable tonic reference, independent of the last gesture (`native/src/harmony.cpp:232–249`). Humanized entrances use sample delays. Morph and strum have separate paths (E 631–885). Shared pitches increment holds, final release starts a level-relative fade, and a strike during release re-excites the voice (E 1138–1193, 1397–1415). Allocation prefers matching pitch, idle slot, then oldest age. Default 32, maximum 64, with retrigger tails (H 184–185, E 1588–1633).
3. **Voice signal.** Twelve-tone equal temperament uses A4 = 440 Hz. Glide, drift and two global or retriggered LFOs affect synthesis (E `render_voice` 1634–1701, 1974–2003, `midi_note_frequency` 2436–2438). Choices include feedback strings, additive and noise-excited models, sine, triangle, PolyBLEP saw and square, harmonics and noise (E 1702–1972, 2440 onward). Two WAV layers decode to mono, with a 30 s load limit, root detection, independent envelopes, velocity, pitch tracking, reverse and loop controls (H 459–460, `native/src/sample_data.cpp:61–125`, E 317–338, 387–440, 1480–1587). Their sum with the synth passes through a resonant state-variable low/high/band-pass filter with cutoff capped at 0.42 × sample rate, then amplitude ADSR, modulation, velocity, morph gain and tail. Main ADSR stages are linear, with separate filter ADSR (E 1998–2095).
4. **Mix and capture.** E `render` 930–1026 averages started voices with 8 ms gain smoothing. E `process_effects` 2097–2434 routes drive → EQ → compressor → bitcrusher → phaser → flanger → tape wobble → tremolo → stereo chorus → delay → reverb → mid/side width. Master gain feeds linked peak reduction (1 ms attack, 180 ms recovery) and a soft knee above 0.82 approaching 0.90 (E 12–29, 234–242). Stereo recording precedes the monitor click and second soft limit. `native/src/wav_recorder.cpp:22–142` converts to PCM16 in a ring, drains on a worker, then joins and finalizes the header on stop.
5. **Delivery and replay.** UI `_start_audio` 2415–2454 prefers Android Oboe, exclusive then shared, negotiated rate and adjustable 2–6 bursts (A `start`, `set_buffer_burst_count`, `onAudioReady`, `open` 16–43, 65–78, 105–130). Fallback Godot playback calls the same stereo float renderer (G `_mix` 49–58). Saved WAV playback uses Godot position for visuals, while event-only replay dispatches from elapsed milliseconds (UI 3360–3415, 3442–3464). Android pauses native output for WAV playback and retries restart. Exit finishes recording, requests release and stops native audio (UI 271–277, 3555–3621).

## 4. Existing strengths

Keep the shared offline/live renderer, fixed voice and effect storage, explicit hold counts, delayed-note cancellation, smoothed normalization, bounded feedback and separation of monitor and recording. The normal render loop has no explicit mutex, file write or thread join. The acquire/release queue supports one producer and one consumer (H 304–330). Recording drops are counted and surfaced (UI 2861–2864). These choices make isolated regression tests practical.

## 5. Findings and supporting evidence

### Numerical controls

- `native/tools/render_demo.cpp:43–85` renders I–V–vi–IV saw at gain 0.16, one second on and 250 ms off each. Two renders matched byte for byte. At 48 kHz, 240,000 stereo PCM16 frames divided by 32767 gave **peak 0.134739, RMS 0.032555, zero samples at either rail**, identical channels and maximum left adjacent step 0.091830. A saw edge alone does not establish a click. This case barely exercises output protection.
- A fresh default engine capped at one voice retained MIDI 67 after degree 1. I rendered one second held and one second released. Linear-interpolated rising crossings from 0.25–1 s gave **391.995436 Hz** at 44.1, 48 and 96 kHz versus 391.995436 Hz expected. First absolute maxima occurred at 8.30, 8.29 and 8.30 ms, compatible with 8 ms attack but phase-dependent. Last sample above 0.000001 plus one frame fell 179.98, 179.98 and 180.01 ms after release, respectively (H 87–93). This tests the generic sine only.

| ID | Severity | Confidence | Evidence and impact |
|---|---|---|---|
| DSP-01 | High | Verified | **Panic can lose ownership.** At 48 kHz hold degree 1 for 24,000 frames, enqueue 255 gain commands without rendering, then call all_notes_off. It returned false after clearing pads. After one second of rendering, chord_off returned true yet three voices remained after another second. One drop. H 304–330, 434 and E 894–927, 1052–1058 explain why. chord_on can also fail partway before marking a pad active (679–692). UI 2539–2564 logs gestures without checking acceptance. |
| DSP-02 | High | Verified | **Master gain jumps.** On the same default triad at frame 24,000, setting gain to zero changed the left sample from −0.108773 to zero in one frame. E 1102–1107 assigns gain and patch immediately. Voice-count smoothing cannot smooth this step. A click is plausible. UI 4342–4370 also sends several setters, allowing intermediate patch states across callbacks. |
| DSP-03 | Medium | Verified | **Fractional partials lose phase.** E 1696–1701 multiplies a phase wrapped every fundamental cycle (1974–1978). Tonewheel ratios 0.5 and 1.5 therefore repeat at the fundamental (1919–1930). Repeating the G4 probe with Tonewheel, a Hann-weighted projection over 0.25–1 s at 48 kHz measured amplitudes below 1.5e−8 at 196 and 588 Hz versus 0.06638 at 392 Hz and weighted DC 0.02666, using exact ratios. Detuned hammer, mallet and electric piano terms share the mechanism (1792–1796, 1894–1914). |
| DSP-04 | High | Strongly inferred | **Callback deadline risk.** E 1060–1063 drains until empty. Each fresh strike initializes 2,048 string entries even for non-string models (1191, 1294–1353, H 345). DSP runs per voice and stereo ambience continues at zero mix. GCC 14.2 -O3, 48 kHz, 128 frames, Tonewheel, seven 12-note degrees at octaves 0–6, one warm-up then 1,000 wall-clock blocks gave median/p99/max 0.618/2.610/3.349 ms at 32 voices and 1.131/1.541/2.634 ms at 61. Budget 2.667 ms. Host scheduling affects maxima. No device underrun established. |
| DSP-05 | Medium | Strongly inferred | **Sample replacement may free memory on the callback.** H 300–330 retains shared pointers in queue slots until reuse. After slot reuse and control replacement, E 1109–1116 can release the last audio reference while stopping cursors abruptly. E 305–350 also updates control state before successful delivery. A failed load can leave preview and audio disagreeing. No allocator trace taken. |
| DSP-06 | Medium | Verified | **Fixed capacities truncate high-rate settings.** E 122, 155–166, 2294–2299 accepts 2 s delay but caps it at 131,071 frames, 1.365 s at 96 kHz and 0.683 s at 192 kHz. String delay caps at 2,046 samples (H 345, E 1729–1735), preventing the intended period below about 46.9 Hz at 96 kHz. Actual modeled pitch error was not measured. |
| DSP-07 | Medium | Strongly inferred | **Aliasing and loop seams.** Generic second/third harmonics lack the modeled partial guard (E 1957–1961 versus 1696–1701). Triangle corners, nonlinear drive and fast sample reads have no corresponding band-limiting stage. Linear reads and loop resets discard fractional overshoot (1533–1584). High transpositions can fold energy and unmatched endpoints can step. Intentional crusher artifacts should be evaluated separately. |
| DSP-08 | Medium | Strongly inferred | **Voice loss at capacity.** Oldest-first theft ignores release stage and holds (E 1588–1603). Lowering the cap immediately clears higher slots (1118–1124), bypassing tails. A stolen pitch still listed by a pad can later be reacquired by another pad and released by the stale owner because release matches pitch (894–917, 1397–1415). |
| DSP-09 | Medium | Strongly inferred | **Recording drift under overload.** The ring omits excess frames (WavRecorder::push_interleaved 82–99), while UI 3183, 3442–3464 timestamps gestures by wall clock and follows WAV position on replay. Losing 4,800 frames at 48 kHz would shorten the audio by 100 ms. Stop waits for writer completion on its caller (48–68). No integrated drift or stall measured. |
| DSP-10 | Low | Verified | **Fallback clock assumes 48 kHz.** G 49–58 advances by frames/48000 despite UI 2420 setting the actual mix rate. One second at 44.1 kHz reports 0.91875 s. UI 2453 also hardcodes the label. This clock is separate from saved WAV playback. |
| DSP-11 | High | Unverified | **Interruption recovery.** A 56–63, 116–130 checks stream state and registers a data callback. UI 3601–3621 retries specifically after WAV playback. I found no equivalent general disconnect recovery in those paths. Test focus loss, headset removal, route-rate changes and backgrounding with held notes before assuming recovery. |
| DSP-12 | Low | Unverified | The optimized probe build emitted GCC -Wstringop-overflow at `native/src/harmony.cpp:274`. smoothest_voicing loops to note_count (255–275) over 12 entries (`native/include/chord_lover/harmony.hpp:81–83`). No out-of-bounds access was observed. Verify the count invariant with boundary tests before classifying the warning. |

## 6. Missing functionality and edge cases

No guaranteed emergency release or atomic multi-note admission was evident. Test queue wrap during morph, panic before delayed notes start, shared pitches after theft, and a cap change during sustain. Layer release is subordinate to the main envelope (E 1634–1644, 1972, 2000). A longer layer release cannot outlast the voice. Silent held or releasing voices can still affect normalization (E 939–945). Check short loops, reverse endpoints, preset switches during reverb tails and restart with queued releases. These are test scenarios, not assumed product requirements.

## 7. Component recommendations

| Decision | Scope |
|---|---|
| Preserve | Harmony and tonic anchoring, shared engine, generic pitch path, ADSRs, filter, monitor split, recorder worker, native tests and renderer. |
| Refactor | Command admission, ownership, gain ramps, preset delivery, sample retirement, buffer sizing, clock reporting, callback instrumentation and interruption handling. |
| Rebuild selectively | Fractional partial phase generation. Keep model controls and compare spectra before changing other synthesis code. |
| Remove | Fixed 48 kHz reporting assumptions. No evidence warrants deleting an instrument, effect, backend or replay mode. |

## 8. Prioritized recommendations

1. **First** guarantee panic independently of queue space, admit chords transactionally and reconcile stolen owners. Test all remaining queue capacities from zero through twelve and require silence after release plus known tails. Ramp gain and crossfade disruptive changes. Compare boundary steps against identical unchanged renders.
2. **Before device sign-off** measure callback p99.9, worst time, allocations, xruns and touch-to-output latency at actual burst sizes with dense attacks, sample swaps, recording and route changes. Keep destruction off the callback. Confirm a single render consumer and producer, including G `_stop` 26–31. Verify restart or fallback and silence after interruption.
3. **For deterministic CI** replay fixed frame-indexed events with fixed seeds across 44.1/48/96/192 kHz and 64/128/257-frame blocks split at event boundaries. Assert pitch in cents, ADSR timing, DC, partial ratios, alias energy against an oversampled reference, delay impulse positions, finite samples, ceiling and release residual. Stress resonant filters, feedback and high gain. Use tolerances across compilers and byte equality locally.
4. **For recording** force slow writes and reconcile captured, dropped and elapsed frames. Verify WAV progress, click exclusion, visual sync, event-only fallback and legacy audio-only playback on integrated builds.

## 9. Verification limitations

Full application execution, Linux GDExtension integration, Android build and hardware, smoke and recording integration remain unverified. The script skipped smoke and recordings for lack of Linux mapping. Native recorder tests passed independently. Host microbenchmarks exclude drivers and UI. No subjective tone, true-peak, end-to-end latency or field failure-rate claims.

## 10. Questions requiring human judgment

- Should held common tones outrank fresh attacks when the voice budget is exhausted?
- Which device rates and lowest modeled notes must preserve exact delay and tuning?
- Should overload preserve recording duration with marked gaps or flag an incomplete take?
- Should preset changes transform held notes immediately or leave their existing tails intact?
