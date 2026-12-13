# Chord Lover open decisions

## Purpose

This register contains only decisions that require owner authority because they change supported scope, musical behavior, creative direction, user workflow, compatibility, or release acceptance. Routine engineering choices remain delegated to implementation and review agents.

Characterization, instrumentation, compatibility readers, and reversible prototypes may proceed before a decision. Agents must not silently convert the recommended default into an owner-approved requirement.

Decision count: 27.

## Architecture and technical constraints

### OD-001 Supported platforms device tiers and Linux role

- Why it matters: infrastructure, performance budgets, release claims, and device coverage depend on whether Linux is a development lane only and which Android tiers define support.
- Options:
  1. Linux native-development only; Windows Godot integration; Android shipping.
  2. Add Linux Godot integration as a supported development lane.
  3. Treat Linux as a shipping platform, which materially expands scope.
- Tradeoffs: option 1 is lowest scope and matches current evidence. Option 2 improves agent feedback but adds packaging/maintenance. Option 3 requires product, UX, audio, and release qualification not currently justified.
- Recommended default: option 1 for M0, with option 2 reconsidered if it materially shortens integration feedback. Do not select option 3 without a named product need.
- Dependencies and affected requirements: ARCH-09, QA-02, QA-08, H-01, I-03, I-04, UF-037.
- Blocking: blocks final infrastructure and release matrix, not native characterization work.
- Latest decision: M0 exit.

### OD-002 Compatibility window

- Why it matters: migrations and cleanup cannot be designed safely without knowing which settings, presets, patterns, samples, takes, application versions, and older extension contracts must remain readable.
- Options:
  1. Preserve every format currently readable by 0.44.1 and all documented earlier local builds.
  2. Preserve 0.42.1 and later plus all take variants documented by the audits.
  3. Define a narrower window with an explicit one-time migration tool and archive policy.
- Tradeoffs: broader support lowers user loss risk but increases fixtures and adapters. A narrower window reduces maintenance but requires evidence about actual user data and explicit owner acceptance.
- Recommended default: preserve every format currently readable by 0.44.1 until a migration corpus demonstrates a safe narrower boundary.
- Dependencies and affected requirements: P-04 to P-08, S-02, A-03, A-05, I-04, FR-031, UF-003, UF-011, UF-028.
- Blocking: blocks deletion of legacy readers, store-format replacement, and M1 migration sign-off.
- Latest decision: M1 entry.

## Audio and performance targets

### OD-003 Real time performance acceptance envelope

- Why it matters: callback time, touch latency, xruns, drift, memory growth, and stop time need approved targets before a device result can pass or trigger replacement.
- Options:
  1. Use only measured 0.44.1 baselines initially, then approve non-regression plus explicit improvement goals.
  2. Adopt proposed absolute targets after measuring the supported device tiers.
  3. Use qualitative acceptance only.
- Tradeoffs: baseline-first avoids arbitrary targets and reveals device variance. Absolute targets improve release clarity but need measurement. Qualitative-only cannot reliably gate regressions.
- Recommended default: option 1 at M0, then option 2 using lower-tier and current-device traces. Existing under-30 ms guidance is a proposal, not yet a binding V2 target.
- Dependencies and affected requirements: D-05, T-06, I-04, H-01, HE-013, HE-026, UF-017, UF-018.
- Blocking: does not block instrumentation or fixes; blocks performance replacement triggers and M6 acceptance.
- Latest decision: provisional envelope by M1 exit, final release envelope by M2 exit.

### OD-004 Audio lifecycle interruption policy

- Why it matters: route changes, focus loss, backgrounding, WAV playback, calls, and rate changes can affect held notes and active recording.
- Options:
  1. Stop notes safely; finalize active recording as an interrupted partial take; recover live audio explicitly.
  2. Pause notes/recording and resume if the platform supports a reliable continuation.
  3. Discard interrupted capture after confirmation.
- Tradeoffs: safe stop/finalize is predictable and recoverable but splits a performance. Pause/resume is smoother but complex and may misrepresent timing. Discard risks data loss.
- Recommended default: option 1, preserving any valid audio/timeline and labeling interruption. Evaluate pause only after route/focus traces prove continuity.
- Dependencies and affected requirements: S-05, A-01, D-05, T-04, T-06, H-03, HE-028, UF-019.
- Blocking: blocks final lifecycle semantics and Android route acceptance, not recovery infrastructure.
- Latest decision: M1 exit.

### OD-005 Recording overload and gap policy

- Why it matters: dropped PCM can shorten audio relative to events, and the user must know whether a take is complete.
- Options:
  1. Preserve duration with marked silence/gaps.
  2. Preserve captured frames contiguously and mark the take incomplete with drop counts.
  3. Stop capture on overload and retain the partial take.
- Tradeoffs: duration preservation helps sync but introduces synthetic silence. Contiguous capture preserves sound but drifts from events. Immediate stop limits damage but interrupts performance.
- Recommended default: do not choose until forced-overload fixtures quantify platform behavior. In every option, retain valid data and mark incomplete status.
- Dependencies and affected requirements: DSP-09, CODE-04, QA-09, T-03, T-06, H-03, UF-027.
- Blocking: blocks overload acceptance and event/audio reconciliation policy; not normal-path recorder fixes.
- Latest decision: M1 exit.

### OD-006 Master gain ceiling and headroom

- Why it matters: the owner finds +6 dB low but also reports pops and FX artifacts; raising gain before stability could worsen clipping.
- Options:
  1. Keep the current ceiling for V2.
  2. Increase only after measured headroom/limiter behavior and device listening.
  3. Reframe the control around calibrated output and preset loudness rather than a higher raw ceiling.
- Tradeoffs: option 1 is safest but may remain quiet. Option 2 offers range with clipping risk. Option 3 may improve consistency but changes workflow and preset gain staging.
- Recommended default: keep +6 dB through M2, then compare options 2 and 3 at matched loudness.
- Dependencies and affected requirements: DSP-02, D-02, FR-016, HE-011, HE-012, UF-021, UF-023.
- Blocking: does not block gain smoothing; blocks any ceiling increase and final gain UX.
- Latest decision: M4 entry.

## Musical behavior

### OD-007 Accepted event timeline and held at start behavior

- Why it matters: a take may currently log requested gestures or miss the onset of a chord held when recording begins; rejected commands must not become fictional performance events.
- Options:
  1. Timeline records only accepted audio commands and seeds accepted held state at REC.
  2. Timeline records attempted gestures, annotated with acceptance/drop state.
  3. Do not seed held state; disclose that recording begins at the next event.
- Tradeoffs: accepted-only best matches sound and fallback but needs admission acknowledgements. Attempted history aids diagnosis but complicates replay. Disclosure is simplest but weakens MIDI/player-piano fidelity.
- Recommended default: option 1, with diagnostics stored separately from the musical timeline.
- Dependencies and affected requirements: ARCH-03, FEAT-01, FEAT-08, S-03, A-04, H-03, UF-005, UF-040.
- Blocking: blocks final recording event schema, fallback, player piano, and faithful MIDI; not queue instrumentation.
- Latest decision: M1 exit.

### OD-008 Pattern timing gate and length policy

- Why it matters: Test/live gates differ, late frames can drift, and saved bar counts are forced to four.
- Options:
  1. Fixed four bars, one proportional gate, skip missed steps while preserving beat phase.
  2. Variable one-to-four bars, proportional gate, skip missed steps.
  3. Variable bars with catch-up or pause-on-stall behavior.
- Tradeoffs: fixed bars preserve current exposed workflow. Variable bars honor stored data and expand flexibility. Catch-up preserves events but can burst notes; pause shifts musical phase.
- Recommended default: characterize all three. Prefer phase preservation and skip over burst catch-up unless musician testing favors another behavior. Keep all historical bar data readable.
- Dependencies and affected requirements: ARCH-05, FEAT-04, FEAT-05, FEAT-11, F-09, A-04, H-02, UF-014, UF-015.
- Blocking: blocks final scheduler acceptance and pattern redesign; not timing measurement or data migration.
- Latest decision: M2 entry.

### OD-009 High register and range policy

- Why it matters: per-note clipping collapses intervals and extreme arp combinations become noisy.
- Options:
  1. Preserve interval structure by shifting the whole voicing into range.
  2. Preserve requested register and omit out-of-range extensions.
  3. Prevent/limit invalid octave-span combinations in the UI.
  4. Combine whole-voicing shifts with clear UI limits.
- Tradeoffs: whole shifts preserve harmony but may change perceived octave. Omitting notes changes chord color. UI limits are predictable but reduce freedom.
- Recommended default: option 4 after oracle/listening comparison.
- Dependencies and affected requirements: FEAT-09, DSP-12, D-03, H-02, FR-028, HE-014, UF-016.
- Blocking: blocks final high-register tests and arp limit behavior.
- Latest decision: M2 exit.

### OD-010 Add9 naming

- Why it matters: the current 9TH label maps to add9/minor add9, which can mislead musicians.
- Options:
  1. Rename to Add 9 / Minor Add 9.
  2. Keep 9TH and explain the mapping.
  3. Change the chord formula to a true ninth behavior.
- Tradeoffs: rename improves accuracy without changing sound. Explanation preserves familiarity but remains ambiguous. Formula change alters music and compatibility.
- Recommended default: option 1. Option 3 is a new musical behavior and needs separate approval.
- Dependencies and affected requirements: H-02, P-01, FR-008, UF-016.
- Blocking: does not block harmony correctness; blocks final labels and documentation.
- Latest decision: M3 entry.

### OD-011 Common tones glide and voice priority

- Why it matters: the owner requests original-velocity common-tone sustain and broader glide, while stealing/release priorities affect artifacts under polyphony.
- Options:
  1. Preserve current retrigger behavior after fixing ownership.
  2. Sustain common tones and trigger only new notes for selected transitions.
  3. Apply legato/glide to all key/degree/interval changes.
  4. Provide explicit modes or preset-level behavior.
- Tradeoffs: preserving behavior minimizes regression. Common-tone sustain can sound smoother but changes articulation and recording/MIDI. Universal glide may be musically inappropriate. Modes add complexity.
- Recommended default: first fix ownership with current sound. Then prototype option 2 as an explicit behavior and define held-note/voice-steal priority through listening.
- Dependencies and affected requirements: DSP-08, D-04, H-04, FR-004, FR-010, HE-006, HE-013, UF-018, UF-026.
- Blocking: blocks intentional articulation changes, not ownership correctness.
- Latest decision: M2 exit.

### OD-012 MIDI fidelity target

- Why it matters: current MIDI can be structurally valid but empty, and strum/cut/humanization may not match the performance.
- Options:
  1. Editable harmonic sketch: notes/tempo with simplified articulation.
  2. Faithful transcription: accepted notes, offsets, cuts, retriggers, velocity, and timing.
  3. Offer both exports with explicit labels.
- Tradeoffs: sketches are simple and broadly editable. Faithful files require richer event capture and stricter compatibility. Two formats increase UX and test scope.
- Recommended default: option 1 for existing compatibility plus a path to option 2 only if owner/user value justifies it; never label a sketch as exact.
- Dependencies and affected requirements: FEAT-02, FEAT-03, FEAT-08, F-05, S-03, T-05, H-03, UF-012.
- Blocking: blocks MIDI acceptance criteria and event-schema expansion, not empty-track prevention.
- Latest decision: M2 exit.

## Sound design and sonic identity

### OD-013 V2 sonic identity and reference set

- Why it matters: production presets need a shared target and human approval; current feedback asks for convincing instruments and inventive sounds.
- Options:
  1. Prioritize a small high-quality acoustic/keyboard core plus a few signature sounds.
  2. Maximize preset breadth.
  3. Emphasize experimental identity over realism.
- Tradeoffs: a small core is easier to mature and test. Breadth risks uneven quality. Experimental focus differentiates the product but may miss expected instruments.
- Recommended default: option 1 with a deliberately small signature experimental set.
- Dependencies and affected requirements: FR-005 to FR-007, owner-endorsed Sound Design Specialist, M4.
- Blocking: blocks final preset scope, not DSP correctness or exploratory sound design.
- Latest decision: M4 entry.

### OD-014 Preset change and tail behavior

- Why it matters: the owner reports carryover; immediate hard replacement can itself click or cut musical tails.
- Options:
  1. New notes use the new complete preset; existing voices/tails finish with the old state.
  2. Crossfade all held voices and effects to the new preset.
  3. Hard-reset all voices/effects after a short safe fade.
- Tradeoffs: option 1 is musical and avoids carryover ambiguity but requires versioned per-voice/tail state. Crossfade is smooth but complex. Reset is deterministic but interrupts performance.
- Recommended default: prototype option 1, with explicit sample/effect-tail rules; use option 3 only for states that cannot coexist safely.
- Dependencies and affected requirements: ARCH-04, FEAT-15, D-02, HE-005, UF-006, UF-025.
- Blocking: blocks preset-switch acceptance and final sound-design workflow.
- Latest decision: M2 exit.

### OD-015 Effects character and supported sonic ranges

- Why it matters: reverb, chorus, tremolo, delay, low strings, and artifacts mix objective correctness with taste.
- Options:
  1. Preserve algorithms and constrain/clarify ranges.
  2. Retune or locally correct individual effects after analysis.
  3. Selectively replace an effect that cannot meet the approved target.
- Tradeoffs: constraints minimize compatibility changes. Retuning may improve quality while changing presets. Replacement offers capability at the highest migration/test cost.
- Recommended default: options 1 and 2 first; option 3 only after the strategy replacement gates are met.
- Dependencies and affected requirements: DSP-06, DSP-07, D-03, H-04, FR-015, FR-017 to FR-023, HE-008 to HE-010, UF-022, UF-024.
- Blocking: blocks M2 effect acceptance and M4 presets, not analysis.
- Latest decision: initial intent by M2 entry, final listening approval by M4 exit.

## UX and interaction

### OD-016 Wet color and off pad sustain policy

- Why it matters: multi-touch color selection and pad release outside the region need predictable musical semantics.
- Options:
  1. Last movement wins until every finger lifts; pads sustain until physical lift.
  2. On last-finger removal, revert immediately to the remaining finger; pads release when leaving a defined region.
  3. Hybrid policies with visible capture state.
- Tradeoffs: option 1 matches parts of current behavior and favors performance continuity. Option 2 mirrors direct manipulation but can cause sudden changes. Hybrid is learnable only with clear feedback.
- Recommended default: preserve off-pad sustain and prototype immediate remaining-finger restoration with musicians.
- Dependencies and affected requirements: UX-07, U-03, H-05, UF-031.
- Blocking: blocks final multi-touch acceptance, not gesture ownership plumbing.
- Latest decision: M3 entry.

### OD-017 FX audition pass through targets

- Why it matters: two-hand audition is valuable, but a second touch may reach REC, KEY, or mode controls.
- Options:
  1. Pads only.
  2. Pads plus color wheel.
  3. Full performance controls except transport/destructive actions.
  4. Preserve current broad pass-through.
- Tradeoffs: pads-only is safest but less expressive. Broader access supports performance but increases accidental state changes.
- Recommended default: option 2, with explicit capture/cancel and no transport, library, settings, or destructive controls.
- Dependencies and affected requirements: UX-05, UX-11, U-02, H-05, FR-023, FR-034, UF-031, UF-032.
- Blocking: blocks final audition implementation, not fade-test repair.
- Latest decision: M3 entry.

### OD-018 Undo and redo scope

- Why it matters: current history covers selected operations, can cross preset identity, and redo appears broken.
- Options:
  1. Craft/Chaos only, clearly labeled.
  2. All completed edits within the current preset.
  3. Global editor history including preset selection and navigation.
- Tradeoffs: option 1 is simplest but may not match expectations. Option 2 is conventional and bounded. Global history is powerful but can confuse save destinations and asset changes.
- Recommended default: option 2, one step per completed gesture, preset-local identity, and redo cleared only by a new edit.
- Dependencies and affected requirements: UX-06, F-08, U-01, H-05, HE-021, UF-035.
- Blocking: blocks history redesign and acceptance.
- Latest decision: M3 entry.

### OD-019 Preset draft save overwrite and upgrade policy

- Why it matters: custom variants can overwrite silently and factory updates can replace edits.
- Options:
  1. One working draft per preset; Save updates user presets only; Save As creates a copy; factory edits require Save As.
  2. One global working sound with explicit dirty state; any named destination may be replaced after confirmation.
  3. Autosave drafts per preset plus explicit published presets.
- Tradeoffs: option 1 is familiar and protects factories. Option 2 is simpler internally but risks identity confusion. Autosave maximizes recovery but adds storage and lifecycle complexity.
- Recommended default: option 1, preserve a recoverable unsaved draft through navigation, and never overwrite a factory identity.
- Dependencies and affected requirements: UX-01, UX-02, UX-06, FEAT-15, U-01, FR-041 to FR-043, UF-011, UF-035.
- Blocking: blocks preset workflow and migration behavior.
- Latest decision: M3 entry.

### OD-020 Workspace recall library entry and top bar interaction

- Why it matters: current settings omit parts of the musical workspace, the recording library uses a hidden hold, and requested swipes/long presses could create gesture conflicts.
- Options:
  1. Predictable startup defaults; visible library button/path; swipes and long press with accessible alternatives.
  2. Resume the exact prior workspace; keep compact hidden shortcuts.
  3. Offer a preference between fresh and resume behavior.
- Tradeoffs: predictable defaults simplify recovery. Exact resume supports continuity but can surprise users and magnify stale state. A preference adds configuration.
- Recommended default: option 1 for V2, with recent selections restored only where they cannot start sound or destructive state. Remove settings buttons only after replacement gestures pass discovery and accessibility.
- Dependencies and affected requirements: FEAT-12, UX-08, H-05, FR-035 to FR-038, HE-018 to HE-020, HE-027, UF-029, UF-033.
- Blocking: blocks M3 navigation and recall acceptance.
- Latest decision: M3 entry.

### OD-021 Accessibility acceptance baseline

- Why it matters: custom-drawn pads/wheel, landscape cutouts, keyboard, and gestures need an explicit user/device baseline.
- Options:
  1. Touch-only visual baseline.
  2. Touch plus switch/keyboard focus, screen-reader semantics, non-color feedback, and minimum target testing on compact/wide phones.
  3. Full tablet and external-controller optimization in V2.
- Tradeoffs: option 1 excludes important users and weakens testability. Option 2 is a practical accessibility baseline. Option 3 expands layout scope.
- Recommended default: option 2; treat tablet optimization beyond functional scaling as later scope unless evidence prioritizes it.
- Dependencies and affected requirements: UX-09, U-04, FR-040, UF-033, UF-034.
- Blocking: blocks M3 UX acceptance and release claims.
- Latest decision: M3 entry.

## Data compatibility

### OD-022 Partial recording save and retry

- Why it matters: WAV may succeed while metadata fails; the app must state what survived and preserve retryable intent.
- Options:
  1. Keep a visible incomplete take with audio and retry metadata.
  2. Keep audio as a labeled legacy/audio-only take and discard unsaved events after explicit acknowledgement.
  3. Treat the whole operation as failed but preserve staged files for recovery.
- Tradeoffs: option 1 preserves the most information but needs incomplete-state UI. Option 2 fits existing recovery but loses intent. Option 3 is technically clean but may hide usable audio.
- Recommended default: option 1, automatically recoverable on next launch; never report complete success until both required artifacts are durable.
- Dependencies and affected requirements: FEAT-01, F-03, H-03, UF-009.
- Blocking: blocks recording durability acceptance.
- Latest decision: M1 entry.

### OD-023 Event only playback fidelity

- Why it matters: fallback currently uses the present synth and may omit original articulation.
- Options:
  1. Preserve original patch/articulation by saving versioned snapshots.
  2. Explicitly replay with the current sound.
  3. Offer Original if available and Current as a deliberate alternative.
- Tradeoffs: original fidelity increases metadata and migration scope. Current sound is creative but not archival. Two modes increase UX complexity.
- Recommended default: option 1 for new takes and explicit Current fallback for legacy takes that lack the data; keep WAV authoritative.
- Dependencies and affected requirements: FEAT-08, S-03, H-03, UF-003, UF-012.
- Blocking: blocks new event schema and fallback acceptance, not WAV playback.
- Latest decision: M2 entry.

### OD-024 Sample formats folders permissions and speed semantics

- Why it matters: broader imports, user folders, and speed control interact with Android permissions, memory, codecs, pitch, and compatibility.
- Options:
  1. WAV-only plus redesigned internal library and resampling-based speed/pitch.
  2. Add a small approved set such as FLAC/OGG/AIFF through bounded conversion; use Android persistent folder access.
  3. Broad consumer codec support and pitch-preserving time stretch.
- Tradeoffs: option 1 is safest but misses requested formats. Option 2 balances utility and bounded scope. Option 3 adds licensing, CPU, memory, UI, and quality risk.
- Recommended default: option 2 only after format-by-format feasibility; speed means resampling/pitch change unless pitch-preserving stretch is explicitly approved as later scope.
- Dependencies and affected requirements: CODE-05, S-01, FR-009, FR-044 to FR-048, UF-013, UF-034.
- Blocking: does not block safe WAV import or UI redesign; blocks additional codecs, folder behavior, and speed acceptance.
- Latest decision: M3 entry for folders/formats, M5 entry for any time-stretch expansion.

## Feature scope

### OD-025 Chord offset range

- Why it matters: the owner wants more than 50 ms; an exact maximum affects control resolution, musical feel, timing, recording, and UI.
- Options:
  1. Keep 0-50 ms.
  2. Extend to an owner-tested moderate range.
  3. Use musically scaled or tempo-relative units.
- Tradeoffs: a larger linear range offers expression but reduces fine control and can feel delayed. Musical units are clearer in context but change existing data/UI.
- Recommended default: run listening examples at several proposed limits and choose the smallest range that covers the desired feel. Do not bind the audit's 200-250 ms suggestion without approval.
- Dependencies and affected requirements: P-03, FR-024, UF-014.
- Blocking: blocks the final control range only.
- Latest decision: M3 entry.

### OD-026 M5 creative expansion package

- Why it matters: experimental/custom wheels, programmed sequences, skins, and optional ideas compete for scope and can destabilize the first-play loop.
- Options:
  1. Color-wheel package: FR-001 to FR-003.
  2. Visual package: FR-039 plus approved visual polish.
  3. One small feature from each.
  4. Defer M5 expansion and release after sonic maturity.
- Tradeoffs: focused packages are easier to validate. Mixed scope spreads design effort. Deferral reduces risk and may accelerate release.
- Recommended default: choose at most one focused package after M4 evidence; option 4 remains valid if reliability or sound work consumes the release budget.
- Dependencies and affected requirements: WS-08, FR-001 to FR-003, FR-039, O-04.
- Blocking: does not block M0-M4; blocks M5 scope.
- Latest decision: M5 entry.

## Release acceptance

### OD-027 V2 release evidence and waiver policy

- Why it matters: release must combine automated, Windows, Android, upgrade, listening, and UX evidence without allowing one lane to stand in for another.
- Options:
  1. All M6 gates mandatory; no waivers for data loss, crashes, stuck notes, route loss, or critical regressions.
  2. Allow documented waivers for non-critical device/UX/sonic issues with owner sign-off and follow-up.
  3. Broader qualitative release judgment.
- Tradeoffs: option 1 is clearest but may delay release for peripheral evidence. Narrow waivers permit pragmatism while preserving accountability. Broad judgment weakens reproducibility.
- Recommended default: option 1 for safety/reliability blockers and option 2 only for explicitly non-critical issues. Record the owner, evidence, affected devices, expiry, and follow-up for every waiver.
- Dependencies and affected requirements: I-04, T-06, M6 criteria, all open performance/compatibility decisions.
- Blocking: blocks M6 exit only.
- Latest decision: M6 entry.
