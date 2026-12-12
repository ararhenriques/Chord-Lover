# Chord Lover V1 · Feature and product audit

## 1. Executive summary

**Preserve the instrument and refactor the workflows around saved work.** V1 already supports a live harmonic performance, two sample layers, patch design, rhythmic accompaniment, stereo capture, event replay and MIDI export. Replacing the entire app would put subtle behavior at risk, especially held-note transitions, explicit inversions, click-free recording of the instrument without the metronome, and recovery of older takes.

The first priority is trust in saved work. A successful WAV stop can conceal a failed timeline save. An audio-only take can produce a successful MIDI export containing no notes. Pattern Test and performance also request different gate lengths at the default resolution. These conclusions come from code paths. End-to-end audio, file failures and phone interactions still need testing.

## 2. Scope and methodology

Clean porcelain status, fetched origin/main, verified the commit object, checked out detached and matched HEAD to `3a07de1c2d1c07b21d92d2e81e2373bf18fd64a8`. Inspected application scripts, native engine, adapter, tests, README and product foundation independently. Ran `bash scripts/cloud-setup.sh --audit` against that snapshot. No source edits or fixes.

In the inventory, **S** means source trace, **G** adds relevant passing gesture-suite coverage, **D** adds relevant passing Sound Designer coverage. **N** denotes native source in the passing core build. These tags do not imply every option was tested. “Implemented” means a wired code path. “Partial” describes a specific limitation. Paths below use these abbreviations and baseline line numbers.

- M = `godot/scripts/main.gd`, Dsg = `godot/scripts/sound_designer.gd`, P = `godot/scripts/performance_surface.gd`, C = `godot/scripts/chord_color_selector.gd`. Other bare scripts are in `godot/scripts/`.
- H = `native/src/harmony.cpp`, E = `native/src/synth_engine.cpp`, A = `godot_extension/src/android_audio_driver.cpp`, B = `godot_extension/src/chord_synth_stream.cpp`.

## 3. Current implementation assessment

M 253–294, `_ready`, `_process` and `_exit_tree`, initialize libraries before settings, build controls, start audio, advance timed actions and finish active recording on orderly exit. M 2415–2455 `_start_audio` requires ChordSynthStream even for Godot output. Missing registration produces a status message. B 596–635 and 721–786 expose native names, notes and actions. The app combines a live instrument, an editor and a take library around one synth.

### Harmony and performance

| Feature and purpose | User behavior and limits | Implementation and dependencies | Status · check · V2 |
|---|---|---|---|
| Key and scale selection | C major initially. Swipe root or open key sheet, switch major/natural minor, close or tap outside. Twelve sharp-spelled tonics, seven degrees. Octave 4, UI range 1–7. | M 20–31,155–156,196,4051–4066,4704–4774,4904–4929 `_scroll_tonic`, `_set_tonic`. H 12–32,164–208 `chord_for_degree` | Implemented · S/N · preserve |
| Diatonic pad labels and pitch | Major gives I ii iii IV V vi vii°, natural minor i ii° III iv v VI VII. Native degree outside 1–7 throws. MIDI bounds can collapse high notes. Names omit bass. | H 188–230 `chord_for_degree`, 342–399 suffixes. M 5814–5839 `_chord_name` falls back to basic colors only without synth | Implemented · S/N · preserve and test boundaries |
| Color joystick | Center Base plus eight directions per bank. Sticky by default. Wet returns to Base on last release. Held chords morph, strums retarget, arp reads the next step. | C 6–8,59–115 `_end_touch`, `_select_at`. M 2576–2662 `_on_color_selected`. H 39–159 `resolve_type`, `formula_for` | Implemented · S/G/N · preserve mappings |
| Voicing and inversion | Voice leading defaults off. When enabled, uses tonic reference independently of play order. Explicit nonzero inversions override it. Edit −2…+2 per degree with playable preview, confirm, cancel or clear. | H 211–244 `stable_voicing_for_degree`. E 528–537 `chord_for_degree`. P 201–217 `_update_inversion_touch`. M 4775–4869 draft and commit | Implemented · S/G/N · preserve |
| Pad performance and layouts | Standard default, Radial, Lover and Halo. Touch or mouse, glide between pads, multiple touches, mirrored hit targets. Shared touches retain a degree until unused. | M 1361–1398 `_create_performance_surface`, 3793–3839. P 67–108,122–200,291–315 `_update_touch`, `_release_degree_if_unused` and layout subclasses | Implemented · S/G · preserve |
| Chord and priority | Simultaneous chords by default. Single Chord tracks press order and resumes a held degree. Note count 3–12 is a minimum, preserving richer formulas. Offset off, stored 18 ms, range 0–50 ms. | M 187–202,2524–2575 `_on_pad_released`, 4979–5020. E 449–465,528–573,631–694 `chord_on` | Implemented · S/G/N · preserve |
| Strum | Vertical motion crosses strings. Six by default, 4–12, tone offset 0.5, optional polyphony off initially. Color changes retarget active strings. | P 218–254 `_update_strum_touch`. M 2629–2749 `_drain_strum_event`, 5607–5627. E 574–630,804–893 `chord_strum_note` | Implemented · S/G/N · preserve |
| Tempo and monitor | Drag vertically, 40–300 BPM, default 120. Hold 0.55 s for metronome. Four-beat accent cycle. BPM updates synced effects. | `bpm_control.gd` 8–12,50–98 `_adjust`, `_on_hold_timeout`. M 4651–4694. E 1000–1022 `render` | Implemented · S/G/N · preserve |
| Action and sound navigation | Tap to cycle sound or CHORD/STRUM/ARP/PATTERN. Separate edit controls open current context. FX has direct entry. | M 534–557 connections, 4930–4963 `_open_action_settings`, 5628–5694 `_cycle_play_effect` | Implemented · S · preserve explicit entry |
| Arpeggiator | Held degree drives up/down/bounce/random, 1/2/4/3/6 steps per beat, 1–3 octaves capped at 12 notes, swing 0–0.6. Classic or overlapping Waterfall overriding cut. | M 209–218,4590–4597,5420–5553 `_trigger_arp_step`, native strum API and frame clock | Implemented · S · refactor timing |
| Pattern performance and test | Four bars, draw sixteenths or two rows of thirty-seconds, playhead and Test. Odd slots retained but masked at lower resolution. Live mode retriggers current chord. | `pattern_grid.gd` 27–56,88–176 `_gui_input`, `_step_at`. M 5294–5419,5554–5606 test/live triggers | Partial · S · unify timing |
| Pattern library | Four on the Floor default, Offbeat, Syncopated, Pulse. New clears grid. Select, save, rename, timed two-tap user delete. Saved bars ignored on select. | M 4067–4105 `_build_factory_patterns`, 5071–5299 `_select_pattern`, `_save_current_pattern`, `_delete_selected_user_pattern`. patterns.cfg | Partial · S · refactor identity and recall |

**Color vocabulary.** C 6–8 and H 39–159 define 25 selector positions including shared Base. Some resolve to the same formula. Diminished degrees follow the minor branch for conditional colors.

| Bank | Eight choices in selector order |
|---|---|
| Default | Flip major/minor, dominant 7, major/minor 7, “9TH” giving add9 or minor add9, sus4, major 6 or sus2, diminished, augmented |
| Extended | Flip major/minor, dominant 9, add11, minor 11, dominant 7♯9, add9, sus4 + 7, half-diminished 7 |
| Chromatic | Minor-major 7, dominant 13, 6/9, altered dominant 7, major 13, dominant 7♭9, half-diminished 7, major 7♯11 |

### Sound design, modulation and mixing

| Feature and purpose | User behavior and limits | Implementation and dependencies | Status · check · V2 |
|---|---|---|---|
| Factory sound selection | Sine initial, Saw, Harp Pluck, Flute, fingered and picked acoustic guitars, Warm Pad, Vibraphone, Trumpet, Low and High Brass Quartets, Piano, Electric Piano, Organ, Bassoon. Patch-based sounds. | M 4106–4244 `_build_factory_sound_presets`, `_sound_patch`, 4278–4291 `_sound_library` | Implemented · S · preserve all 15 |
| Patch editing and recall | Live changes, preset reset, current-effect reset to preset, save prompt. Blank names rejected. Factory collision adds “ Custom”. Same user name replaces case-insensitively. No dedicated rename/delete found. | Dsg 1379–1457 `_reset_current_effect`, 1631–1694 `_confirm_save`. M 4245–4307,5695–5727 `_on_sound_preset_save_requested`. sound_presets.cfg | Partial · S/D · refactor overwrite controls |
| Oscillator and articulation | Sine/saw/triangle/square, free/reset phase, harmonic and noise mix, drift, glide, synth level, amplitude and filter ADSR with draggable envelope. Shared patch per instrument. | Dsg 30–99,403–568,1018–1040,1299–1325 `_on_envelope_graph_changed`. M 4342–4453 `_apply_sound_patch`. E 1634–2002 `render_voice` | Implemented · S/D/N · preserve |
| Sample import and library | Copies WAV internally, derives waveform and root, search, favorite, Craft inclusion. Native PCM 8/16/24/32 or float32, 1–8 channels averaged to mono, 8–192 kHz. Failed imports can be silent. | M 4308–4341,5728–5797 `_on_sample_import_requested`. Dsg 706–789. `native/src/sample_data.cpp` 61–124 `load_wav_sample` | Partial · S/N · refactor storage |
| Sample playback | Two layers with gain, root, tuning, trim, reverse, one-shot/forward/ping-pong, velocity response, independent envelopes. Clear layer and redetect root. Paths depend on internal files. | Dsg 569–812 `_add_sample_controls`, `_on_sample_range_changed`. M 4454–4468 `_ensure_sample_loaded`. E 1533–1606 `render_sample_layers` | Implemented · S/N · preserve and expose missing files |
| Modulation | Two LFOs, sine/triangle/square/saw/random, rate, amount, restart and sync, pitch/filter/volume/timbre target. Tone, Movement, Space macros. Fixed destinations. | Dsg 30–99,983–1017,1041–1118 `_add_lfo_controls`. M 4342–4453,4658–4686 `_apply_tempo_synced_parameters` | Implemented · S/D/G · preserve |
| Filter and EQ | Low/high/band-pass, cutoff, resonance and envelope amount. Three draggable frequency/gain points, ±12 dB. Reset EQ zeros gains at 120/1100/9000 Hz. | Dsg 1119–1122,1336–1373 `_on_filter_graph_changed`, `_reset_eq`, 1516–1532. E 2000–2002 voice filter, 2097 onward `process_effects` | Implemented · S/D · preserve |
| Motion and space | Chorus mix/rate/depth, tremolo depth/rate, delay mix/time/feedback. Room/Hall/Ambient reverb with reflections, size, damping, decay, pre-delay, cuts, tone, gain and mix. Sync choices depend on parameter. | Dsg 23–99,1123–1167,1602–1630 `_sync_divisions_for_parameter`. M 4472–4512 `_synced_rate`, `_synced_delay_time` | Implemented · S/D/G · preserve |
| Character and dynamics | Drive, bit reduction, tape wobble, stereo width. Compressor blend, threshold, ratio, attack, release, knee, makeup. Phaser and flanger mix/rate/depth/feedback plus center or delay. Shared rack. | Dsg 30–99,813–839 `_add_effect_rack_controls`. M 4504–4551 `_apply_extra_effects`. E 2097 onward `process_effects` | Implemented · S/D/N · preserve |
| Audition and variation | Eligible FX slider drags fade editor and pass through touches. Craft/Chaos use intensity, section locks and eligible samples. Separate FX scope. History holds 32 snapshots and drops redo branch after edits. | Dsg 840–982 `_craft_patch`, `_record_history`, 1246–1298 `_begin_fx_slider_audition` | Implemented · S/D · preserve, clarify history scope |
| Mix and output protection | Synth plus samples feed voice processing, summed signal feeds stereo FX, master and linked limiting. Horizontal gain −48…+6 dB, starts −12, double-tap unity. Recorder taps before monitor click. No track buses exposed. | `gain_knob.gd` 6–8,33–76 `_reset_to_unity`. M 3748–3753. E 930–1026 `render`, 1972–2002 | Implemented · S/G/N · preserve routing |

### Takes, playback, platform and state

| Feature and purpose | User behavior and limits | Implementation and dependencies | Status · check · V2 |
|---|---|---|---|
| Capture | Tap REC to start/stop, hold while idle for library. Timed stop at ten minutes. Internal WAV plus schema 3 JSON with initial harmony, sound name, BPM, chords and timed events. Reports start/stop failure and dropped frames. | M 279–294,2750–2868 `_finish_recording`, 3178–3197 `_record_chord_event`. E 1000–1045 recorder | Partial · S/N · refactor durability |
| Take library | Newest first. Rename trims to 48 characters, blank becomes Untitled Take. Confirm delete stops active take, checks library paths and other references. Partial deletions possible if later removal fails. | M 1673–1759 `_rebuild_recordings_list`, 3255–3353 `_confirm_recording_delete`, DirAccess | Implemented · S · preserve safeguards |
| Recovery | Ignores unreadable JSON, derives missing IDs, resolves moved WAVs, normalizes timestamps and inversion deltas, retains event-only rows and recovers orphan audio as Legacy Recording. Lost events cannot be reconstructed from WAV. | M 2911–3154 `_load_recordings`, `_normalized_recording_events`, `_ensure_playable_wav` | Implemented · S · preserve migrations |
| Listening | Play/stop uses saved WAV and its position. Without playable WAV, dispatch timed events using live synth. Missing both yields unavailable status. Stop releases notes and restores performance state. | M 3354–3415,3442–3507,3555–3600 `_start_recording_playback`, `_apply_recorded_event`, AudioStreamPlayer | Partial · S · preserve WAV priority, label fallback |
| Player piano | Eye appears during playback with timeline. Opening late replays prior visual events to reconstruct held keys. Shows chord/strum, release, color bank, inversion and harmony on current layout. REC stops view. | M 1738–1745,2766–2775,3416–3441,3508–3554 `_show_recording_keystrokes`, P 269–290 playback state | Implemented · S · preserve separate visual state |
| File export | Library offers native Save As, WAV copy or single-track format 0 MIDI at 480 ticks/quarter with tempo changes, note velocity and releases. Extensions appended. Cancellation leaves take. Format availability unchecked. | M 1456–1468,1572–1581,2894–2910,3219–3254,3627–3747 `_copy_file`, `_write_midi_file` | Partial · S · refactor validation |
| Preferences | settings.cfg stores audio, BPM/click, priority, voice leading, octave, inversions, bank/behavior, action parameters, layout, handedness, vibration, sound name and patch. Bounds, layout whitelist, PLAY migration and factory version refresh. | M 25–49,4552–4650 `_load_settings`, `_save_settings`, ConfigFile. Libraries use separate files | Partial · S/G · refactor save reporting |
| Mobile ergonomics | Sensor landscape setting, mirrored controls and pad geometry. Key/strum/color vibration scaled by intensity, default 0.65, zero suppresses. Physical response unknown. | `godot/project.godot` 25. M 47–49,241,3793–3849,3914–3921 `_trigger_haptic`, Android Input | Implemented · S/G · preserve |
| Audio resources | 8–64 voices, default 32. Low Latency/Balanced/Stable/Safest use 2/3/4/6 bursts, default 3. Estimated latency, failed change reverts slider. Android exclusive then shared Oboe, Godot stream fallback on startup. | M 39–41,237–238,2415–2455,3850–3913 `_on_audio_buffer_changed`. A 17–80 `start`, `set_buffer_burst_count` | Implemented · S · preserve and device-test |
| Route recovery | Pauses running native output for Android WAV playback. Retries restart at 50 ms intervals then reports failure. Startup fallback is absent from final retry branch. | M 3371–3394,3555–3622 `_resume_native_audio_after_recording`, A 45–63 `stop`, `is_running` | Partial · S · refactor recovery |
| Preview and residual controls | Command-line `--capture` stages visual states including export prompt. Empty sound/play handlers coexist with direct button wiring. Preview screens alone do not establish shipping flows. | M 268–269,296–429 `_capture_preview`, 534–557,2878–2893 `_legacy_export_recording`, 4930–4953 | Internal · S · isolate preview, remove confirmed dead handlers |

## 4. Existing strengths

- The same harmony model serves live audio and note queries. Minimum note count, inversion priority and deterministic voicings are valuable compatibility behaviors (E 528–573, B 596–635).
- The player piano separates visual keys from physical touches and reconstructs state even when entered mid-take (P 269–290, M 3416–3441). WAV-first replay preserves the rendered performance through patch changes.
- Recovery is unusually broad for a local library. Keep legacy audio, event-only and shared-file cases as migration fixtures (M 2911–3077,3284–3353).
- The app distinguishes reversible drafts, live auditions and destructive actions. Inversion cancel, EQ reset, Craft history, buffer rollback and timed pattern deletion deserve explicit regression tests.

## 5. Findings and supporting evidence

Verified means directly established by source or an executed check. Strongly inferred identifies a likely consequence. Unverified identifies a device or integration question. Severity reflects potential user impact.

| ID | Severity | Confidence | Evidence and consequence |
|---|---|---|---|
| FEAT-01 | High | Verified | M 2858–2867 `_finish_recording` ignores the boolean from `_save_recording_metadata` (3155–3165), announces success and clears events. Rename also ignores it (3265–3277). If JSON cannot open, orphan recovery can restore audio only. Check save and retain pending metadata for retry. |
| FEAT-02 | High | Verified | M 2940–2978 creates legacy rows with empty events. M 1572–1581,1745–1748,3219–3243 offer both formats. M 3640–3706 always seeds a tempo message and can return success with zero notes. An event-only row can also offer unavailable WAV. Gate each choice on usable content and explain why. |
| FEAT-03 | Medium | Verified | M 3659–3679 `_write_midi_file` accumulates strum notes until degree/all release without interpreting polyphony or cut. M 5528–5548 records those steps as strums. MIDI can sustain notes across a cut sequence. Compare decoded note durations with the performed articulation. |
| FEAT-04 | Medium | Verified | M 5395–5418 `_trigger_pattern_test_step` gates for 72% of a visible subdivision. M 5588–5606 `_trigger_pattern_step` always uses 72% of a thirty-second. At 120 BPM in sixteenth mode that requests 90 ms versus 45 ms before frame rounding. Share gate rules. |
| FEAT-05 | Medium | Strongly inferred | M 5506–5553,5578–5606 schedule from actual frame time plus interval. Late frames can accumulate drift against the sample-clock click (E 1003–1022). Measure repeated bars under load before selecting a scheduler. |
| FEAT-06 | Medium | Verified | M 4090–4105,4302–4307,4337–4341,4617–4649 discard ConfigFile save results. M 5707–5726 replaces a same-name preset and activates it regardless of disk success. Distinguish unsaved, replaced and durable states. |
| FEAT-07 | High | Strongly inferred | M 5735–5752 `_on_sample_import_requested` uses integer seconds plus sanitized basename, opens for write and removes the destination on decode failure. Two equal sanitized names in one second could overwrite an existing sample or leave a broken reference. Use collision-free IDs and validate before publishing. |
| FEAT-08 | Medium | Verified | M 2807–2816,2836–2857 persist sound name without a patch snapshot. M 3398–3414,3475–3507 recompute notes on current synth and omit the live Waterfall argument (compare 5528–5532). Event-only playback cannot promise original sound or articulation. Label it and decide fidelity scope. |
| FEAT-09 | Medium | Verified | H 197–225 clamps individual pitches before E 535–571 expansion. B major, octave 7, degree VII has root MIDI 118. Dominant 13 offsets 10,14,21 (H 151–152) all become 127 with leading off. Later octave shifting cannot recover intervals. Define whole-voicing range behavior. |
| FEAT-10 | Medium | Verified | M 3627–3639,3701–3706 check file opening but ignore buffer write results. WAV copy reads the full source into memory. M 2894–2909 reports success based on these helpers and cancellation always says WAV kept, even for event-only MIDI. Verify writes and use format-aware messages. |
| FEAT-11 | Low | Verified | M 5071–5079 forces four bars despite saved bars at 5124. Helpers at 5291–5299 accept 1–4 with no editor binding found. M 5120–5143 matches uppercase names but stores PascalCase, so spacing can change identity. Treat four bars as the exposed feature and test repeated multiword saves. |
| FEAT-12 | Low | Verified | README.md 32 and docs/product-foundation.md 85–86 describe a Yes/No prompt. M 2826–2868 stops into the library. Prompt visibility is staged in preview (413). Foundation 83,100–110 understates the three banks and lists already implemented features as future candidates. Update the product map and distinguish MIDI export from general MIDI support. |
| FEAT-13 | Low | Verified | M 2450–2454 reads the mix rate but prints fixed 48 kHz. M 5822–5838 labels only colors 1–8 without the adapter. Degraded mode can misrepresent status or extended harmony. Show measured values and unavailable capabilities. |
| FEAT-14 | High | Unverified | M 3379–3385,3601–3622 stops native output for WAV and reports exhausted retries. Whether live sound returns reliably after route changes or rapid play/stop needs Android verification. Test actual output after each handoff. |
| FEAT-15 | Medium | Strongly inferred | M 4607–4616 reloads a matching factory patch on version increase. M 5695–5703 keeps edits under the original name. An edited factory sound saved only as current settings may be replaced during upgrade. Preserve a recoverable edited copy. |

## 6. Missing functionality and edge cases

**Support for existing features**

- **Recall and reset.** M 155–156,4067–4077,4617–4649 restore action mode and bank but omit tonic, family, active color and chosen pattern. A returning Pattern user can hear Four on the Floor in C major. Decide which fields are session-only. No global preferences reset was found. Keep reset separate from user-library deletion.
- **Cancel and overwrite.** Inversions support genuine draft cancellation. Closing Sound Designer saves live state (M 5695–5703). Canceling a naming dialog does not imply undoing sound edits. Distinguish save-as, replace and revert. Add user preset rename/delete and sample usage checks if library maintenance is intended. Pattern rename already handles blank and duplicate names (M 5188–5222).
- **Invalid input.** M 4552–4616 bounds many scalar settings. M 4090–4100 accepts dictionary patterns before M 5071–5076 assumes an array of steps. Test malformed nested data, deleted sample files, unsupported WAV, full storage, zero-event takes, canceled file pickers and interruption during save. Failures should leave prior work accessible.
- **Transport.** M 3354–3464 supports play/stop and late visual entry. No pause, seek or scrub control found. Decide whether quick review of a ten-minute take needs them. Test stop while keys are held, color changes during patterns and app suspension during recording.

**Separate product ideas.** Additional scale families, arbitrary slash bass, MIDI input or clock, multi-track mixing, a looper, drums, teaching tools and cloud libraries would expand scope. Their absence is not a V1 defect. A rhythmic chord grid and MIDI file writer already exist.

## 7. Component recommendations

| Decision | Components and rationale |
|---|---|
| Preserve | Harmony tables, tonic-relative leading, touch layouts, morphing, strums, sample and synth DSP, monitor routing, factories, visual replay and legacy readers. Protect their current semantics with fixtures. |
| Refactor | Separate take persistence, export eligibility, settings migrations, sample ownership and action timing from M. Keep file readers compatible. Share preview/live timing and use stable library IDs. |
| Rebuild selectively | No component currently requires replacement on this evidence. Consider a shared audio-clock scheduler only if measured timing misses agreed tolerances after smaller corrections. Retain existing performance gestures and patterns. |
| Remove conditionally | After checking capture tooling and references, retire obsolete prompt/copy paths and empty callbacks. Retain legacy take migration. Avoid deleting shorter pattern data until compatibility is decided. |

## 8. Prioritized recommendations

1. **P0 · Protect saved work** (FEAT-01, 02, 06, 07, 10). Exercise denied writes, short writes, duplicate imports and missing files. Require accurate status, retriable state and reopenable output. Parse exported MIDI and count note-ons.
2. **P0 · Verify the device path** (FEAT-14). Run recording regressions on a supported build. Confirm advancing WAV position, synchronized events, late visual entry, event-only and audio-only playback, stop and subsequent live notes on Android.
3. **P1 · Match musical intent** (FEAT-03–05, 08, 09). Compare note-on/off logs across Test, live, replay and MIDI for identical input. Sweep high octaves, inversions and extensions. Measure phase against the click.
4. **P2 · Clarify recall and product language** (FEAT-11–13, 15). Test upgrade and restart with edited sounds and multiword patterns. Align instructions and labels before removing dormant UI.

## 9. Verification limitations

The rootless audit reported passing native core tests, rendered C major 1–5–6–4 and validated 240,000 WAV frames. Godot 4.7.2 gesture, icon and Sound Designer tests passed. Relevant coverage includes `godot/tests/gesture_test.gd` 124–312,373–502,608,893,955 and `godot/tests/sound_designer_test.gd` 246–285. The icon pass concerns the asset, not whole-app usability.

The script explicitly skipped smoke and recordings because Linux GDExtension mapping was absent. No full app run, Android build, physical phone test, listening assessment, fault injection, timing measurement or independent MIDI round trip was performed. Source traces establish intent and branch behavior only. The offline renderer does not verify the take library, player piano or device output.

## 10. Questions requiring human judgment

1. Should reopening resume the exact musical workspace or start from a predictable key and pattern?
2. Should “9TH” keep its add9 mapping with a clearer label? At the pitch ceiling, should register or interval integrity take priority?
3. Should event-only playback preserve the original patch and articulation or explicitly use the current sound?
4. Is MIDI intended as an editable harmonic sketch or a faithful performance transcription, including offsets and cut notes?
5. Should pattern length remain fixed? Which preview gate should define the live sound?
6. Should saving over a user preset require confirmation, and what should happen to edited factory patches on upgrade?
7. Is the internal library the desired recording destination, or should the documented immediate export choice return?
