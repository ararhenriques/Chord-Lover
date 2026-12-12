# Chord Lover V1 · Musical instrument UI/UX audit

## 1. Executive summary

**Keep the instrument and refactor specific interactions.** One hand can sustain and slide between degrees while the other reshapes the harmony. Shared touch handling, four distinct playing surfaces and reversible inversion editing make this a strong foundation. Preserve the ability to play immediately.

First protect musicians’ work. Saving can replace an existing patch without naming the destination clearly, failed writes can look successful, and an audio-only take can produce a successful MIDI export containing no notes. During performance, prioritize mutually exclusive tempo gestures and constrain what a second finger can reach through the FX editor. No evidence here justifies a wholesale UI rebuild.

## 2. Scope and methodology

The repository was clean before fetching origin/main. Verified the commit object, detached HEAD at `3a07de1c2d1c07b21d92d2e81e2373bf18fd64a8`, checked the full hash, detached state and clean status. No application edits, other audit reports or pushes.

Traced scene construction, drawing, hit tests, touch ownership, signals, modal transitions, storage and playback paths. Compared the implementation with the first-play goal in `docs/product-foundation.md:3–14` and the landscape Halo concept in `docs/mockups/halo-layout-concept.svg:1–7,35–41,63`. Reviewed the SVG source, including `godot/assets/save.svg:1–3`, and ran the icon test. Mockups inform intent only. Script paths below are relative to `godot/scripts/`.

Verified means directly established by source or test output. Strongly inferred marks a predicted consequence of traced logic. Unverified marks a question requiring runtime or human evidence. Severity reflects musical interruption, recoverability and loss of work. It does not estimate incident frequency.

## 3. Current implementation assessment

| Area | What a player encounters |
|---|---|
| Stage | A full-window Control builds the interface in code. Information and the color wheel occupy one side. Key, REC, sound, FX and play mode sit above the pads. SOUND and play cycle choices, with separate SETTINGS beneath. FX opens directly. See `godot/main.tscn:1–12`, `main.gd` _build_interface 430–559, _layout 2456–2523, handlers 4930–4954. |
| Reach | The default Standard surface uses 85% of the available width and height, anchored toward the playing thumb. At 1280×720 this gives roughly 697×447 logical units, with upper keys about 101 wide. Raised rectangles win overlaps. Radial uses sectors, Halo circular keys and Lover a heart extending toward the corner. See `main.gd:197,1361–1380,2456–2506`, `performance_surface.gd:305–334`, `radial_performance_surface.gd:65–98`, `halo_performance_surface.gd:11–66`, `lover_performance_surface.gd:17–114,188–203`. |
| Feedback | Dark rounded pills and warm pressed states repeat across controls. Keys move, change fill and display degree and chord. The info panel updates and haptics are requested. The wheel draws a spoke to the selected label. See `main.gd` _make_pill 5840–5850, _on_pad_pressed 2524–2536, `performance_surface.gd` _draw_pad 345–380 and `chord_color_selector.gd` _draw 154–178. |
| Sound and mix | The preset picker replaces the live patch. Parameter rows display formatted values, graphs update during edits, and sample layers share controls with synth level. Master gain, layer balance, effect mixes and output processing are distributed across views. I found no general bus or send-routing editor in these paths. Its necessity is a product question. See `sound_designer.gd:50–88,526–555,598–710,1187–1244,1379–1388,1533–1550`, `main.gd:3748–3754`. |
| Takes | REC changes to elapsed STOP during capture. Holding idle REC opens the library. PLAY exposes View Keystrokes for eligible timelines. Entering mid-take reconstructs held keys. Closing the library stops playback. See `main.gd:288–290,1734–1755,2758–2798,3198–3218,3360–3441,3555–3600`. |

## 4. Existing strengths

- **Continuity across gaps.** A glide acquires the next degree before releasing the previous one. Empty space retains the chord. Two fingers on one degree release it only after the last lift. Strum tracks travel separately. Preserve these distinctions in any new skin. See `performance_surface.gd` _begin_touch through _end_touch 142–199, _update_strum_touch 218–245 and _release_degree_if_unused 298–303.
- **Harmony changes during a hold.** Three banks of eight directions share Base. Sticky latches and Wet returns after the last lift. Changing banks resets the selection. Held chords can morph and strums retarget. Playback has a separate display setter that avoids retriggering. See `chord_color_selector.gd:6–9,59–95,106–118`, `main.gd:480–491,2072,2576–2596`.
- **Reversible voicing.** Vertical steps are relative to the starting degree and inversion, clamped to ±2. The draft can be cleared, confirmed or cancelled. Opening Sound Designer cancels the draft. See `performance_surface.gd` _update_inversion_touch 201–216 and `main.gd:4775–4865,5667–5680`.
- **Deliberate transitions.** Opening the library clears performance state, queued strums and sounding notes. Delete has a cancel path and checks shared files. WAV playback and event visualization have distinct roles. See `main.gd:1626–1672,3198–3218,3284–3353,3360–3415,4874–4902`.
- **Useful reset conventions.** Gain supports double-tap to unity. Sound Reset restores the named preset and FX Reset only the current effect. Settings include handedness, layout, haptic strength, inversions, tempo and current patch. See `gain_knob.gd:49–78`, `sound_designer.gd:1399–1419`, `main.gd:4552–4649`.

## 5. Findings and supporting evidence

### UX-01 · High · Verified — Saving can silently replace another preset

`sound_designer.gd` _open_save_prompt and _confirm_save (1677–1690) prefill the name and close on a nonempty submission. `main.gd` _on_sound_preset_save_requested (5707–5726) appends “ Custom” to a factory name, then replaces a case-insensitive user match. Saving a second variation of the same factory sound can overwrite the first custom version even when the entered name was the factory name. Show the resolved name and offer Replace, Save Copy and Cancel only on collision. Keep rapid audition free of prompts.

### UX-02 · High · Verified — Failed writes can appear committed

`main.gd` _save_user_sound_presets (4302–4306) and _save_settings (4617–4649) ignore save results. The preset is selected and added to the designer regardless (5721–5726). _confirm_recording_rename (3265–3277) changes the list and closes even if _save_recording_metadata (3155–3165) returns false. Sample import can also return silently on open failure (5727–5748). Retain the draft, distinguish session-only state and offer retry in the relevant view. Test a failed write followed by relaunch.

### UX-03 · High · Verified — Export availability ignores take contents

`main.gd` _load_recordings (2911–2938) accepts events or WAV. _rebuild_recordings_list (1734–1750) conditions the eye button on timeline availability but always offers export. _build_recording_export_overlay (1572–1579) offers both formats. _write_midi_file (3640–3706) can write tempo and end-of-track alone and return true. _export_recording (2897–2910) then reports MIDI success. An event-only take with no WAV instead reaches a file copy failure. Check for exportable notes and readable audio separately before opening the destination picker. Explain “No note events” or “No saved audio” beside the unavailable option.

### UX-04 · Medium · Verified — One BPM gesture can change two things

`bpm_control.gd:8–12` and _adjust through _on_hold_timeout (81–97) change tempo every five vertical units but cancel the 550 ms hold at eight. At 120 BPM, a six-unit upward drag then hold can yield 121 BPM and toggle the metronome. _end_gesture triggers persistence through `main.gd:520–526`. Once a tempo step occurs, disarm hold. Test both directions at 4, 5, 7 and 8 units and movement after hold.

### UX-05 · High · Strongly inferred — FX audition may expose unrelated stage actions

`sound_designer.gd` _begin_fx_slider_audition, _set_audition_mouse_passthrough and _end_fx_slider_audition (1246–1299) fade to 32% opacity and ignore input throughout the designer except the active slider, excluding Filter and EQ from audition. The recursion makes no distinction between pads and the underlying KEY, REC or mode controls (`main.gd:495–558`). A second touch may alter transport or harmony while reaching for a pad. Preserve two-hand audition, restrict pass-through to intended playing regions and verify release, interruption and slider cancellation on device. Actual event delivery remains unverified.

### UX-06 · Medium · Verified — Undo history and preset identity can diverge

`sound_designer.gd` configure (182–192) initializes patch history. _record_history and _history_move (963–981) track patches but emit the current name. _on_preset_selected and _reset_preset (1379–1398) replace the patch without rebasing history. Ordinary slider changes (1234–1244) emit edits without recording a step. After a history-producing edit on A, selecting B and invoking Craft Undo can emit an A snapshot under B’s name. Separate history by preset or restore identity too. Define whether Undo covers all edits or only Craft. Capture one snapshot per completed gesture if global.

### UX-07 · Medium · Verified — Secondary touches share editing state

`pattern_grid.gd` _gui_input (88–130) suppresses synthetic mouse duplicates for 300 ms but shares one paint value and last step across touch indices. A second press on an opposite-valued step reverses the first finger’s paint direction. Separately, `chord_color_selector.gd:33–69,106–118,137–152` tracks finger presence but keeps only the last direction. Hold A, press B, lift B in Wet mode and B remains until A moves or lifts. Give grid strokes an owner. Decide explicitly whether the wheel should use last movement or revert to the remaining finger.

### UX-08 · Medium · Strongly inferred — Efficient gestures have uneven cues

REC has a 550 ms library shortcut (`main.gd:507–512,560–564,2758–2797`). KEY swipes in 30-unit steps with tap suppression (4736–4764). BPM has a hold and gain a double-tap. SOUND and play instead have separate SETTINGS targets with 11-unit type and 40-unit requested height (532–558,2507–2523). A player looking for takes may start recording by releasing early. Give the library a visible path, use brief contextual hints and label reset scope directly. Avoid blocking first play. Measure unaided discovery before adding persistent labels.

### UX-09 · Medium · Strongly inferred — Dense targets and custom drawing need accessibility checks

`godot/project.godot:19–25` requests sensor landscape with expanding canvas stretch. `main.gd` _layout (2456–2506) uses margins and fixed minima without a cutout inset calculation. Wheel labels use 12-unit outer text and joystick sectors extend beyond their circles (`chord_color_selector.gd:120–177`). Slider minimum height is 38 (`sound_designer.gd:1222–1233`). Pads and wheel use custom drawing and touch/mouse handlers without individual focusable controls in those paths (`performance_surface.gd:122–141,345–380`). The eye button has an explicit accessible name (`main.gd:1740–1745`). Extend equivalent semantics to degrees, selected color and value changes. Verify actual physical sizes, focus, contrast, thumb occlusion and cutout clearance before changing geometry.

### UX-10 · Medium · Verified — Delete failure can leave a partially removed take

`main.gd` _confirm_recording_delete (3284–3332) stops playback and removes eligible audio files before metadata. If metadata deletion fails after audio removal, the function reports failure and returns before removing the list entry. A player may assume the take is intact. Reconcile remaining assets and report what survived. Test a failure after the first successful removal, including a shared WAV.

### UX-11 · Low · Verified — FX fade assertion varied between runs

`godot/tests/sound_designer_test.gd:171–181` checks opacity after 160 ms for a 120 ms tween (`sound_designer.gd:1255,1282–1294`). The first run failed at line 174 and the second passed unchanged. This establishes inconsistent test results. The cause and any visible defect are unverified. Observe tween completion separately from the responsiveness budget and retain event-routing assertions.

## 6. Missing functionality and edge cases

The following are proposed acceptance checks. They are not claims of observed device failures.

| Scenario | Expected musical outcome to validate |
|---|---|
| Two thumbs, left and right grips, all layouts | Sustain through gaps, cross an overlap, release in either order, then strum and change color. No orphaned note or unintended extra attack. |
| Inversion draft near an edge | Reach both extremes, reverse across a threshold, clear then cancel, confirm then restart. Show the active degree and whether changes are provisional. |
| Interrupted gesture | Background, rotate between landscape directions or open a modal while holding Wet, a pad or FX. Release stale touches, restore input filters and avoid recording a spurious gesture. |
| Browse and edit | Compare two presets, reset one FX page, undo, save with case-only name differences and restart. Distinguish saved preset, working sound and factory default. |
| Recording variants | Check actual playback progress, mid-take View, STOP and restoration of live harmony for WAV plus timeline, event-only and legacy WAV. Check unavailable actions before file selection. |
| Small screen or assistive input | Try long preset names, edge keys, sample search with software keyboard, both SETTINGS buttons and a screen reader. Verify the selected state without relying on color or vibration. |

## 7. Component recommendations

| Component | Decision | Rationale |
|---|---|---|
| Four surfaces, legato handoff, strum, wheel and inversion drafts | Preserve | Shared behavior supports distinct playing techniques. Resolve touch ownership locally. |
| Stage layout, theme, haptics and mirrored reach | Preserve and refine | Keep the visual identity. Adjust insets, hints and hit areas using device measurements. |
| Tempo, pattern input, audition and modal transitions | Refactor | Give each gesture an explicit owner and cancellation path. |
| Designer, preset picker, layer balance and FX | Refactor | Retain live graphs and scoped reset. Make history, destination and save results explicit. |
| Library, player piano and export | Refactor | Keep playback paths. Derive actions from available assets and handle partial failures. |
| Empty button handlers | Remove after reference check | `main.gd:4930–4946` contains no-op down/up and sound timeout methods. Current buttons connect pressed signals at 532–544. Confirm external callers before pruning. |
| Full UI or new mixer | No rebuild recommended | No measured evidence that the common surface model or distributed mix controls prevent the intended playing loop. |

## 8. Prioritized recommendations

1. **Protect work first** (UX-01–03, UX-06, UX-10). Exercise collisions, failed persistence, cross-preset Undo and each take type. Require the displayed result to match what survives reopening.
2. **Protect live gestures** (UX-04, UX-05, UX-07, UX-11). Add threshold and interleaved-finger tests. Check FX pass-through on real hardware before changing the audition design.
3. **Measure access and reach** (UX-08–09). Ask first-time players to play a progression, change color, invert a chord, find a take and reset an effect unaided. Record missed targets, accidental transport changes and tasks requiring instruction on a compact phone, wide phone and tablet.

## 9. Verification limitations

Ran `bash scripts/cloud-setup.sh --audit` twice against the same detached commit with Godot 4.7.2. Both runs passed native core, offline WAV validation (240,000 frames), gesture and icon checks. Run one exited 1 at UX-11. Run two passed Sound Designer and exited 0. Gesture coverage includes mirrored targets, glide, strum, held color, gain, priority, inversions, settings and layout round trip (`godot/tests/gesture_test.gd:24–96,101–122` uses a substitute synth).

Both runs skipped smoke and recording integration because the Linux GDExtension mapping was missing. No full application session, Android build, physical touch, audio latency, haptic quality, assistive technology or real recording playback was verified. Logical dimensions are not physical measurements. Native rendering does not validate live feedback or playback synchronization.

## 10. Questions requiring human judgment

- Should leaving a pad sustain until lift even far outside the playing region? Should a remaining Wet finger regain its direction immediately?
- Which live controls besides pads, if any, should remain available through the faded FX screen?
- Should preset browsing retain a draft per sound, and should Undo cover manual edits across pages?
- Would musicians benefit more from a compact layer and master overview or independently routable sends? Which performance task requires the latter?
- Which phone sizes, grips and accessibility workflows should determine the minimum usable target size?
