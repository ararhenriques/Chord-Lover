# Chord Lover unified findings

## Source and reconciliation scope

- Reconciliation source: 08600b6bb0cc13b77af4dd708dd312d01536c7f8, fetched from origin/main on 2026-12-13.
- Application source baseline: 3a07de1c2d1c07b21d92d2e81e2373bf18fd64a8. The diff from that baseline to the reconciliation source contains only audit/01 through audit/10; application source, tests, build scripts, and dependencies are unchanged.
- Technical evidence: all findings in audit/01 through audit/06, the component and strategy consolidations in audit/07 and audit/08, and every requirement in audit/09.
- Human evidence: 28 HE findings and 50 FR requests from audit/10, observed on Chord Lover 0.44.1 on a Samsung Galaxy Note 10+ running Android 12. The APK hash, route, sample rate, and measurement conditions were not recorded.
- Original-finding population: 69 technical-audit identifiers and 28 human-evaluation identifiers, for 97 original findings. Two later review observations, N1 and N2, are included as supplemental findings and are not counted in the 97.

This document reconciles evidence and planning consequences. It does not certify a fix, approve a product choice, or infer that two symptoms share a root cause merely because one implementation change might affect both.

## Executive summary

The 97 original findings consolidate into 42 stable unified findings. The evidence supports incremental refactoring around five high-leverage boundaries: command admission and note ownership, durable data commits, audio-session lifecycle, timing authority, and state identity across presets and assets. It does not support a complete rebuild or framework migration.

The immediate release-blocking risks are unsafe WAV input, partial or rejected audio commands leaving divergent state, false persistence success, misleading exports, and Android route loss. Device-reported stutter, latency, attacks, transitions, and effects artifacts are meaningful evidence, but their root causes are not established. They require deterministic traces, offline signal analysis, Android callback measurements, and listening tests before remedies are selected.

Five report contradictions remain unresolved: negative inversion behavior, actual Sound Designer audition routing, intended pattern preview/live gate behavior, redo scope versus observed behavior, and the high-register boundary at which acceptable sound becomes collapsed or unstable. Other apparent contradictions are reconciled by scope: ordinary-use success does not invalidate fault-path defects, a native or offline pass does not certify Android real-time behavior, and a correct generic sine does not validate modeled partials.

## Evidence classification

| Class | Meaning | Planning use |
|---|---|---|
| E1 Reproduced | Executed probe or repeatable test directly demonstrated the behavior under stated conditions. | May establish a defect mechanism, but not ordinary-use incidence or device impact outside the probe. |
| E2 Source-verified | A definite code path, unchecked result, mismatch, or invariant is directly visible in the frozen source. | Establishes implementation behavior; runtime consequence is stated separately. |
| E3 Source-inferred | A plausible consequence follows from a specific path, but was not executed. | Requires reproduction before cause-specific remediation or severity escalation. |
| E4 Device observation | The owner observed behavior on the documented Samsung/Android build. | Establishes user impact on that device and scenario; does not establish a root cause or device matrix. |
| E5 Subjective/creative | A judgment about tone, usability, naming, layout, or creative direction. | Requires human authority and matched examples; automation may support but cannot approve it. |
| E6 Untested/open | Functionality, platform behavior, or edge case lacks direct evidence. | Remains visible as a verification gap, not a pass or a defect. |

Root-cause labels are:

- Demonstrated: the mechanism was reproduced or is unavoidable from the source path.
- Suspected: evidence identifies one or more plausible mechanisms, but not the observed symptom's cause.
- Unknown: evidence establishes the symptom or gap only.

Severity describes user consequence. Priority follows the approved workstreams: P0 protects reliability and data, P1 establishes musical and DSP correctness, P2 redesigns interaction, P3 matures sound, and P4 expands creative scope.

## Unified finding register

### Preserved capabilities and architecture

| ID | Severity / priority | Evidence, affected subsystems, and original IDs | Impact and root-cause status | Resolution direction and verification |
|---|---|---|---|---|
| UF-001 | Informational / preserve | E2/E1. Portable harmony, renderer, native tests, and offline rendering. ARCH-01. | A valuable host-independent boundary already exists. | Preserve. Characterize native notes and audio before refactors; compare adapter parity and offline renders after each extraction. |
| UF-002 | Informational / preserve | E2. Shared gesture semantics, replaceable layouts, harmony mappings, and focused controls. P- and UX evidence summarized by audit/07. | Rebuilding would risk subtle glide, hold, strum, inversion, and touch behavior. | Preserve Standard, Radial, Lover, shared pad signals, color mappings, and natural strum. Halo is handled separately as an owner-requested removal with migration. |
| UF-003 | Informational / preserve | E2. Instrument-only WAV capture, event timeline, WAV-first replay, event fallback, legacy audio recovery, and player-piano reconstruction. ARCH-02. | These paths preserve rendered sound and recover distinct historical take types. | Preserve with compatibility fixtures for schema 3, zero-time, event-only, moved/repaired, and legacy WAV-only takes. Verify real playback progress. |

### Reliability, data, and architectural boundaries

| ID | Severity / priority | Evidence, affected subsystems, and original IDs | Impact and root-cause status | Resolution direction and verification |
|---|---|---|---|---|
| UF-004 | Critical / P0 | E2. WAV decoder frame layout can permit reads beyond the data buffer. CODE-01. | Undefined behavior is demonstrated by source inspection; crash incidence is unknown. | Validate complete frame layout and remaining bytes before decode. Add malformed, partial, padded, multichannel, integer, and float fixtures under sanitizers. |
| UF-005 | Critical / P0 | E1/E2. Queue saturation can partially publish a chord, lose panic, clear ownership before rejection, and leave voices sounding. ARCH-03, DSP-01, CODE-02, QA-03. | Demonstrated command and ownership divergence; ordinary-load frequency is unknown. | Make gesture admission atomic, make recovery release independent of ordinary queue capacity, mutate accepted state only, and test zero through twelve free slots plus wrap and delayed notes. |
| UF-006 | High / P0 | E1/E2/E3. Patch, sample, and effects updates can change control readback before admission; multiple snapshots increase queue traffic; sample retirement may occur on the callback. ARCH-04, DSP-05, CODE-06, QA-03. | Demonstrated rejected sample/readback divergence; callback and audible consequences remain suspected. | Deliver validated coherent snapshots, expose requested versus accepted state, coalesce safe continuous updates, preserve detailed effect fields, and trace callback allocations and command counts. |
| UF-007 | Medium / P1 | E2. The scene controller owns UI composition, storage, routing, transport, patch conversion, settings, and scheduling. ARCH-06, CODE-07. | Cross-cutting changes converge in one file and raise regression/integration risk; size alone is not a replacement trigger. | Extract performance dispatch, audio session, take repository, settings/library stores, and patch conversion one owner at a time behind characterization tests. |
| UF-008 | High / P0 | E2/E3. Queue and shared-engine behavior rely on one serialized producer and one render consumer; shutdown and live rate ownership are implicit. ARCH-07. | Future producers or overlapping playback can violate assumptions; no race was observed. | Document and enforce ownership, serialize producers, verify callback quiescence and handover, and add race/stress instrumentation before automation or MIDI producers. |
| UF-009 | Critical / P0 | E2. Recording completion and rename can report success after metadata failure, clear retryable events, and write directly to the destination. FEAT-01, CODE-03, QA-01. | False durability can lose the timeline or rename after restart; normal-use success does not cover this failure path. | Stage and verify metadata, preserve prior valid files and retry state, distinguish WAV/timeline outcomes, then reopen in a fresh process after injected open, short-write, and finalization failures. |
| UF-010 | High / P0 | E2. Settings, patterns, preset library, sample index, and related saves discard results; UI can display volatile state as durable. ARCH-08, FEAT-06, UX-02. | Session state can diverge from disk without warning. | Centralize durable-store outcomes, preserve previous versions, show dirty/unsaved state, support retry, and fault-inject every store followed by cold restart. |
| UF-011 | High / P0 then P2 | E2. Preset collisions can replace a custom sound unexpectedly, undo identity can cross presets, deletion can remove audio before metadata, and factory refresh can replace edits. FEAT-15, UX-01, UX-06, UX-10. | Work can be overwritten or partially deleted; exact desired draft and overwrite policy needs owner input. | Establish stable IDs, explicit Save/Save As/Replace/Cancel, survivor reconciliation, upgrade migration, and per-preset or identity-bearing history. Verify restart and partial failures. |
| UF-012 | High / P0/P1 | E2. Export availability ignores actual assets, MIDI can succeed with no notes, strum cut is not faithfully represented, and writes are incompletely checked. FEAT-02, FEAT-03, FEAT-08, FEAT-10, UX-03, QA-07. | Misleading success and unusable output are verified; desired MIDI fidelity is undecided. | Gate WAV and MIDI independently, verify completed writes and parse outputs, label synthesized fallback, and compare accepted live events, replay, and MIDI under an approved fidelity policy. |
| UF-013 | Critical / P0 | E2/E3. Import copies whole files before bounds, uses collision-prone names, can silently fail, and can delete a destination after decode failure. FEAT-07, CODE-05. | Existing assets and memory are at risk; destructive collision and memory pressure were not reproduced. | Use unique staged identities, bounded header-first validation, cancellation and explicit errors. Publish only after decode succeeds and prior references remain readable. |
| UF-014 | High / P1 | E2/E3. Pattern Test and live use different gates, frame-relative deadlines accumulate lateness, and fallback elapsed time assumes 48 kHz. ARCH-05, FEAT-04, FEAT-05, DSP-10. | Gate mismatch and fixed divisor are verified; musical drift magnitude is unmeasured. | First unify the approved gate and actual rate. Measure phase and late steps against the sample clock before deciding whether the scheduler must be selectively replaced. |
| UF-015 | Medium / P1/P2 | E2/E4. Pattern identity forces four bars and normalizes names inconsistently; grid touches share stroke state; the owner finds 1/32 zigzag order confusing. FEAT-11, UX-07, HE-015. | Data recall and editing behavior can surprise users; only the reading-order issue is device-observed. | Preserve hidden-step compatibility, give strokes ownership, stabilize IDs, and adopt an owner-approved row order and bar policy with migration fixtures. |
| UF-016 | High / P1 | E2/E4/E6. Per-note MIDI clipping can collapse upper chord intervals; a compiler warning needs invariant checks; the owner observed one negative inversion failure and extreme arp noises. FEAT-09, DSP-12, HE-001, HE-014. | High-register collapse is verified for a specific voicing. Inversion failure and its relation to range handling are unproven. | Build an independent harmony oracle and rendered-pitch sweep across keys, colors, inversions, octaves, and spans. Select a whole-voicing range policy with the owner. |
| UF-017 | Critical / P0 | E3/E4. Callback drain, voice initialization, sample reclamation, dense FX, and recording can approach deadlines; the owner observed increased latency under load. ARCH-11, ARCH-12, DSP-04, DSP-05, HE-026. | Host timing risk and device latency are meaningful but not a demonstrated shared root cause. | Instrument callback p99.9/max, xruns, allocations/frees, touch-to-output, and buffer duration on target Android routes; keep storage and destruction off the callback. |
| UF-018 | High / P1 | E3/E4. Oldest-first voice stealing and cap reduction can leave stale owners; the owner observed stutter/pops above roughly half the voice range. DSP-08, HE-013. | Ownership risk is source-inferred and the device symptom is observed; causal identity is unproven. | Test theft, shared holds, reacquisition, cap changes, and release. Compare event traces and audio under load before choosing stealing priorities or cap changes. |
| UF-019 | Critical / P0 | E2/E4. Android has startup fallback and WAV-resume retries but no demonstrated general disconnect recovery; earbud connect/disconnect killed audio on the evaluation device. DSP-11, FEAT-14, QA-09, HE-028. | User impact is directly observed; the precise driver/OS failure mechanism is unknown. | Create explicit audio-session state and recovery for route, focus, rate, background, and playback handovers. Verify actual sound and silence of stale notes after each transition on hardware. |
| UF-020 | High / P1 | E1/E2. Fractional oscillator partials reuse a fundamental-wrapped phase; measured Tonewheel components at 0.5 and 1.5 ratios were effectively absent. DSP-03. | A narrow synthesis defect is demonstrated. | Selectively replace the fractional phase calculation only, retain model controls, and verify spectra, DC, levels, and matched listening examples. |
| UF-021 | High / P1 | E1/E4. Master gain can jump to zero in one frame and the owner heard pops while changing gain. DSP-02, HE-011. | The discontinuity is demonstrated and plausibly explains the matching observation, but the specific device event was not traced. | Ramp master and disruptive patch transitions; compare adjacent-sample bounds and audible results. Do not raise the gain ceiling until stability and headroom are approved. |
| UF-022 | Medium / P1 | E2/E3. Delay/string capacities vary with rate; harmonics, nonlinear stages, and sample loops may alias or step. DSP-06, DSP-07. | Limits are verified; pitch error, seam audibility, and alias severity are not comprehensively measured. | Expose truthful supported ranges, run rate/spectrum/loop fixtures, and use listening tests before broader oscillator or effects replacement. |
| UF-023 | Critical / P0/P1 | E4 with E2/E3 hypotheses. Transition, low-register, strong-attack, and FX-associated clipping/popping/noise. HE-002, HE-003, HE-004, HE-012. | Multiple user-observed symptoms may share or may not share causes such as discontinuities, overload, ownership, aliasing, or preset state. Root cause is unknown. | Capture deterministic event/parameter/audio traces for each scenario, classify clipping versus discontinuity versus underrun, then map each reproduction to the smallest demonstrated mechanism. |
| UF-024 | High / P1 | E4/E5. Reverb artifacts, chorus becoming tremolo-like, and tremolo sounding filter-like. HE-008, HE-009, HE-010. | These may be defects, parameter-range issues, or intended modulation character. No technical audit demonstrated their causes. | Verify parameter mapping and bypass/dry-wet behavior with impulse/modulation analysis, then conduct matched subjective review. Preserve phaser/flanger behavior that the owner liked. |
| UF-025 | High / P1 | E4 with E2 hypothesis. Preset changes appear to carry over prior sound; patch application currently sends multiple successive updates. HE-005, related FEAT-15 and UF-006. | Symptom is observed; incomplete patch defaults, tails, samples, queue ordering, or intentional tail carryover are not distinguished. | Trace complete before/after snapshots and rendered tails. Define preset-change semantics, then test rapid changes, held notes, effects tails, samples, and restart. |
| UF-026 | Medium / P1 | E4/E5. Glide differs between color changes and key/interval changes; Drift is unclear or inaudible. HE-006, HE-007. | Behavior and expectation are not specified; no technical defect is established. | Document current parameter/event behavior, render controlled sweeps, and obtain owner approval for transition coverage, range, labeling, and audibility. |
| UF-027 | High / P0 | E3. Recorder shutdown can exit around a final publication; dropped frames shorten PCM relative to wall-clock events; stop joins on the caller. CODE-04, DSP-09. | Final-batch loss and drift are plausible but unexecuted; device stop latency is unknown. | Force the shutdown interleaving, reconcile accepted/dropped/finalized frames, measure stop time, and define overload handling with the owner. |
| UF-028 | Medium / P0 | E2. Recording repair accepts a narrower WAV form than sample import, trusts recovered siblings by existence, and assumes little-endian internal output. CODE-10. | Valid recordings can be rejected or invalid repairs trusted. | Define the internal recording format, validate repaired copies, retain original PCM, and broaden compatibility only against an approved corpus. |
| UF-029 | Low / P2 | E2. Product documentation describes an obsolete export prompt, status can report fixed values, fallback labels are incomplete, and a legacy helper appears unreferenced. FEAT-12, FEAT-13, CODE-09. | Users and agents can infer capabilities that the shipping flow does not provide. | Correct docs/status, isolate preview paths, and remove dormant code only after dynamic-reference and capture checks. |
| UF-030 | Medium / P2 | E2. A BPM gesture can both change tempo and toggle the metronome. UX-04. | One gesture has two unintended outcomes around thresholds. | Disarm hold after a tempo edit and test threshold, continued motion, cancellation, and persistence. |
| UF-031 | High / P2 | E2/E3. FX audition may expose unrelated controls to a second touch; pattern and color interactions share state across fingers. UX-05, UX-07. | Accidental transport or harmony changes are plausible; actual viewport routing is unverified. | Give gestures explicit owners and cancellation, restrict audition pass-through to approved regions, and test real multi-touch, focus loss, rotation, and modal transitions. |
| UF-032 | Medium / P2 | E1/E4. The Sound Designer fade assertion passes and fails based on frame timing; the owner also reports inconsistent audition. ARCH-10, UX-11, HE-017. | Test timing mechanism is explained; actual device input routing and visible responsiveness remain unresolved. | Separate tween completion, final alpha, responsiveness, and input filters. Add bounded completion tests and independent hardware acceptance. |
| UF-033 | Medium / P2 | E3/E4/E5. Hidden shortcuts, toolbar settings targets, color-bank reach, naming keyboard obstruction, and keyboard appearing on resume impede flow. UX-08, UX-09, HE-018, HE-019, HE-020, HE-027. | Several device-observed workflow issues share a redesign area, not a proven technical cause. | Redesign with explicit gesture arbitration, visible entry paths, keyboard/focus lifecycle, cutout-safe layout, accessibility semantics, and musician usability tests. |
| UF-034 | High / P2 | E4/E3. Sample controls are disorganized; import can stretch the UI offscreen; paths replace filenames; Active is unclear. HE-016, HE-022, HE-023, HE-024, related UX-09. | User impact is observed on one device; exact layout trigger is not captured. | Separate browser/editor/layer responsibilities, add empty/error/cancel states and preview, use readable names, and test long paths, keyboard, compact screens, and missing assets. |
| UF-035 | High / P2 | E2/E4. Patch history does not rebase identity on preset selection and records only selected operations; owner reports redo appears broken. UX-06, HE-021. | Cross-preset divergence is source-verified; the specific redo sequence and intended scope are unresolved. | Decide scope, capture one history unit per approved gesture, carry preset identity, clear redo only after a new edit, and test manual edits, Craft, preset changes, reset, save, and restart. |
| UF-036 | Medium / P2 | E4/E5. Craft/Chaos uses outdated locks and a confusing interface; owner wants explicit parameter selection while preserving unpredictability. HE-025. | This is a product and UX finding, not a DSP defect. | Build one shared parameter registry, expose inclusion rather than inverted locking, preserve deterministic test seeds, and require owner creative approval. |
| UF-037 | Critical / P0 | E2/E6. Linux lacks a GDExtension mapping; smoke/recording suites are skipped; no tracked CI or candidate-APK gate exists. ARCH-09, QA-02, QA-08. | Green partial suites cannot certify the integrated app or Android artifact. | Establish isolated cloud/native lanes, a mapped Windows integration lane, candidate provenance, and Android build/device gates. A skip remains pending evidence. |
| UF-038 | Medium / P0 | E2/E3. PCM and MIDI checks are shallow or time-sensitive, smoke can accept residual sound, and fixed filenames/profile data can collide. QA-04, QA-05, QA-06, QA-07. | Tests can false-pass, flake, or damage shared fixtures. | Isolate TMP/profile/import roots, strengthen semantic assertions, poll to deadlines, add negative controls, and parse complete output formats. |
| UF-039 | Low / P0 | E2. Direct builds use a movable godot-cpp branch while cloud setup pins a commit; tool and candidate provenance can drift. CODE-08, QA-08. | Results may not be reproducible across build paths; no incompatibility was demonstrated. | Centralize immutable revisions, record Godot/binding/tool versions and artifact hashes, and distinguish source candidate, build input, and test result. |
| UF-040 | Medium / P0 | E2/E3. A recording started while a chord is already held captures audio but may log only the later release. audit/08 N1. | Replay and MIDI can lack the onset even with healthy persistence. | Decide whether to seed accepted held state or disclose the boundary; compare PCM, timeline, visual replay, fallback, and MIDI. |
| UF-041 | Medium / P1 | E2/E3. The monitor applies protection after adding the click while the recorded file excludes the click and that final stage. audit/08 N2. | Hot monitor and file levels can differ between beats; audibility is unmeasured. | Measure aligned hot/quiet renders with click on/off and obtain owner approval for monitor protection versus parity. |
| UF-042 | Low / P1 | E6. Sample reverse, extended sessions, MIDI compatibility, assistive input, and several hardware behaviors remain untested despite implemented paths. Human evaluation blank/untested items and audit limitations. | Untested functionality must not be reported as passing. | Keep explicit evidence status in release reports and route each item to automated, Windows, Android, or human acceptance as appropriate. |

## Contradictions and unresolved findings

### Unresolved contradictions

| ID | Conflicting evidence | Current disposition | Required resolution |
|---|---|---|---|
| UC-01 | Source implements negative inversion turns and technical audits describe explicit inversion priority; HE-001 reports -1 failing on the third/fourth keys. | Unresolved. Neither source capability nor one device observation identifies the failing key, color, octave, voice-leading state, or UI-to-engine path. | Reproduce the exact device sequence and compare UI draft, adapter notes, core oracle, and rendered pitch. |
| UC-02 | Several audit runs passed Sound Designer, others failed its fade assertion, and HE-017 reports inconsistent audition. | Partially resolved. Frame timing explains the assertion variance, but not device touch routing or EQ audition behavior. | Separate completion from responsiveness and perform multi-touch hardware acceptance. |
| UC-03 | HE section 3.5 says Preview matches subjectively; FEAT-04 proves Pattern Test and live request different gates. | Unresolved product intent. The subjective case may not expose the source mismatch. | Compare identical patterns and approve one gate rule before setting acceptance tests. |
| UC-04 | README claims 32-step undo/redo; source history records only selected operations and does not rebase preset identity; HE-021 reports redo broken. | Unresolved scope and reproduction. | Specify whether history is Craft-only, page-local, preset-local, or global and reproduce the owner's sequence. |
| UC-05 | HE says high octaves are generally fine, while FEAT-09 proves specific upper voicings collapse and HE-014 reports extreme arp noises. | Unresolved boundary, not a blanket contradiction. | Sweep exact voicings and spans to identify the threshold, then choose register versus interval integrity. |

### Reconciled apparent contradictions

- Ordinary recording, preset persistence, and live return worked for the owner; UF-009 and UF-010 concern injected or unobserved failure paths. Positive normal-use evidence does not close them.
- The generic sine measured correct pitch and release; UF-020 concerns fractional modeled partials and UF-022 concerns other rate and alias limits.
- Native/demo/gesture passes are valid within their lanes; UF-037 concerns missing binding, candidate-APK, and device evidence.
- README describes an immediate export prompt while source and the owner use a library-first workflow. This is documentation drift under UF-029, not two simultaneous shipping behaviors.
- Human audio symptoms overlap several technical risks, but no report demonstrates that queue rejection, aliasing, callback load, or gain steps caused all of them.

Unresolved contradiction count: 5.

## Verification requirements by evidence type

| Verification method | Required uses |
|---|---|
| Cloud-compatible automated tests | Native Debug/Release and sanitizers; deterministic harmony/DSP fixtures; malformed files; persistence fault injection; isolated Godot-independent stores; trace and format parsers. |
| Native C++ tests | Queue admission and panic; ownership/stealing; decoder bounds; recorder finalization; DSP spectra, transitions, ranges, finite output, and deterministic offline renders. |
| Godot integration tests | Binding registration; complete patch delivery; UI state identity; pattern timing policy; recording/playback progress; export eligibility; multi-touch viewport dispatch; migration and restart. |
| Offline audio rendering and analysis | Attack/transition discontinuities, low/high register, modeled partials, effects modulation, loops, aliasing, gain ramps, monitor/file difference, and preset carryover. |
| Windows build verification | All five Godot suites with the mapped extension, actual candidate revision, pinned tools, and isolated profiles; APK export provenance. |
| Android hardware testing | Route and focus changes, earbuds, background/resume, actual sound after handover, touch latency, callback/xrun/load traces, keyboard/insets, multi-touch, ten-minute capture, thermal and battery behavior. |
| Subjective human listening | Sonic identity, realistic/inventive presets, effect character, acceptable transitions/tails, matched-level DSP changes, and sound-design approval. |
| Human UX acceptance | Gesture discoverability, reach, accessibility, sample and preset workflows, randomization controls, sequencer reading, and destructive-action clarity. |

Cloud results must never be presented as Android real-time performance evidence.

## Original technical finding traceability

Each original ID has one primary unified disposition. Some unified rows cite an ID secondarily where mechanisms overlap.

| Original ID | Primary unified finding |
|---|---|
| ARCH-01 | UF-001 |
| ARCH-02 | UF-003 |
| ARCH-03 | UF-005 |
| ARCH-04 | UF-006 |
| ARCH-05 | UF-014 |
| ARCH-06 | UF-007 |
| ARCH-07 | UF-008 |
| ARCH-08 | UF-010 |
| ARCH-09 | UF-037 |
| ARCH-10 | UF-032 |
| ARCH-11 | UF-017 |
| ARCH-12 | UF-017 |
| FEAT-01 | UF-009 |
| FEAT-02 | UF-012 |
| FEAT-03 | UF-012 |
| FEAT-04 | UF-014 |
| FEAT-05 | UF-014 |
| FEAT-06 | UF-010 |
| FEAT-07 | UF-013 |
| FEAT-08 | UF-012 |
| FEAT-09 | UF-016 |
| FEAT-10 | UF-012 |
| FEAT-11 | UF-015 |
| FEAT-12 | UF-029 |
| FEAT-13 | UF-029 |
| FEAT-14 | UF-019 |
| FEAT-15 | UF-011 |
| DSP-01 | UF-005 |
| DSP-02 | UF-021 |
| DSP-03 | UF-020 |
| DSP-04 | UF-017 |
| DSP-05 | UF-006 |
| DSP-06 | UF-022 |
| DSP-07 | UF-022 |
| DSP-08 | UF-018 |
| DSP-09 | UF-027 |
| DSP-10 | UF-014 |
| DSP-11 | UF-019 |
| DSP-12 | UF-016 |
| UX-01 | UF-011 |
| UX-02 | UF-010 |
| UX-03 | UF-012 |
| UX-04 | UF-030 |
| UX-05 | UF-031 |
| UX-06 | UF-035 |
| UX-07 | UF-031 |
| UX-08 | UF-033 |
| UX-09 | UF-033 |
| UX-10 | UF-011 |
| UX-11 | UF-032 |
| CODE-01 | UF-004 |
| CODE-02 | UF-005 |
| CODE-03 | UF-009 |
| CODE-04 | UF-027 |
| CODE-05 | UF-013 |
| CODE-06 | UF-006 |
| CODE-07 | UF-007 |
| CODE-08 | UF-039 |
| CODE-09 | UF-029 |
| CODE-10 | UF-028 |
| QA-01 | UF-009 |
| QA-02 | UF-037 |
| QA-03 | UF-005 |
| QA-04 | UF-038 |
| QA-05 | UF-038 |
| QA-06 | UF-038 |
| QA-07 | UF-038 |
| QA-08 | UF-037 |
| QA-09 | UF-019 |

Technical finding count: 69 of 69 accounted for.

## Human finding traceability

| Original ID | Primary unified finding | Evidence disposition |
|---|---|---|
| HE-001 | UF-016 | Device observation; unresolved inversion contradiction. |
| HE-002 | UF-023 | Device audio symptom; root cause unknown. |
| HE-003 | UF-023 | Device audio symptom; root cause unknown. |
| HE-004 | UF-023 | Device audio symptom; root cause unknown. |
| HE-005 | UF-025 | Device preset symptom; suspected state/tail mechanisms only. |
| HE-006 | UF-026 | Device behavior plus open product semantics. |
| HE-007 | UF-026 | Subjective audibility/labeling observation. |
| HE-008 | UF-024 | Device/subjective effects observation. |
| HE-009 | UF-024 | Device/subjective effects observation. |
| HE-010 | UF-024 | Device/subjective effects observation. |
| HE-011 | UF-021 | Device symptom aligned with a demonstrated discontinuity; causal trace pending. |
| HE-012 | UF-023 | Critical device audio symptom; root cause unknown. |
| HE-013 | UF-018 | Critical device symptom; relation to stealing/callback load unproven. |
| HE-014 | UF-016 | Device high-register symptom; boundary policy pending. |
| HE-015 | UF-015 | Device UX observation. |
| HE-016 | UF-034 | Device UX observation. |
| HE-017 | UF-032 | Device UX observation plus intermittent test evidence. |
| HE-018 | UF-033 | Device UX observation. |
| HE-019 | UF-033 | Device reach observation. |
| HE-020 | UF-033 | Device keyboard/layout observation. |
| HE-021 | UF-035 | Device behavior; exact sequence and intended scope pending. |
| HE-022 | UF-034 | Device layout failure. |
| HE-023 | UF-034 | Device presentation issue. |
| HE-024 | UF-034 | Device clarity issue. |
| HE-025 | UF-036 | Subjective product/UX observation. |
| HE-026 | UF-017 | Device latency observation; performance cause unproven. |
| HE-027 | UF-033 | Device lifecycle/focus observation. |
| HE-028 | UF-019 | Critical device route-loss observation. |

Human finding count: 28 of 28 accounted for.

## Supplemental consolidation observations

| Source | Unified finding | Status |
|---|---|---|
| audit/08 N1, capture begun mid-hold | UF-040 | Source-based risk; requires policy and integrated verification. |
| audit/08 N2, monitor and file can differ between beats | UF-041 | Source-based risk; requires measurement and listening. |

## Evidence limitations

- No Android build, device trace, listening session, or physical interaction was run during this reconciliation.
- The Cloud environment has no connected Android hardware and cannot establish real-time latency, route recovery, thermal behavior, or subjective sound quality.
- Linux Godot integration remains blocked by the missing GDExtension mapping documented in the repository; native and source inspection remain useful but incomplete.
- The human evaluation is one meaningful device session, not a compatibility survey. APK identity, route, rate, and controlled reproduction traces are missing.
- No existing audit result is upgraded from inferred to verified here except the source-baseline comparison and targeted confirmation that the application code did not change between the audit baseline and reconciliation source.
