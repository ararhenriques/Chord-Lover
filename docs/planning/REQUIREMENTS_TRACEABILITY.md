# Requirements traceability

Follow each source to its [specification](V2_PRODUCT_SPECIFICATION.md) row for criteria, then the [roadmap](DEVELOPMENT_ROADMAP.md) for gates. Addressed means covered in the contract, never fixed or tested. [Owner text](PRODUCT_DECISIONS.md) controls scope. Source evidence retains its original strength.

## Consultation

| Source | Question | Disposition | Requirements |
|---|---|---|---|
| OD-001 | Development platforms | Approved | V2-001, V2-035 |
| OD-002 | Legacy compatibility | Approved | V2-002, V2-028, V2-042 |
| OD-003 | Performance targets | Approved | V2-003, V2-035 |
| OD-004 | Audio interruption and recovery | Approved | V2-004 |
| OD-005 | Recording overload behavior | Conditional | V2-005 |
| OD-006 | Gain staging and output ceiling | Approved | V2-006, V2-033 |
| OD-007 | Recorded musical events | Approved | V2-007, V2-A-04 (M1 accepted capture) |
| OD-008 | Pattern length and timing | Approved | V2-008 |
| OD-009 | Musical register and pitch limits | Approved | V2-009 |
| OD-010 | Ninth chord terminology | Approved | V2-010, V2-039 |
| OD-011 | Chord transition articulation | Approved | V2-011 |
| OD-012 | MIDI export fidelity | Approved | V2-012 |
| OD-013 | Preset library direction | Approved | V2-013 |
| OD-014 | Preset transitions | Approved | V2-014, V2-036, V2-037 |
| OD-015 | Effects development | Approved | V2-015 |
| OD-016 | Multitouch and off-pad behavior | Approved | V2-016 |
| OD-017 | Effects audition behavior | Approved | V2-017 |
| OD-018 | Undo and redo | Approved | V2-018 |
| OD-019 | Preset editing and saving | Approved | V2-019, V2-032, V2-040, V2-043 |
| OD-020 | Workspace recall and navigation | Approved | V2-020, V2-038 |
| OD-021 | Accessibility and device adaptability | Approved | V2-021, V2-038 |
| OD-022 | Partial recording saves | Approved | V2-022, V2-032, V2-A-04 (reopen at M1) |
| OD-023 | Event-based playback fidelity | Approved | V2-023, V2-037, V2-A-04 (M1 snapshots for M2 replay) |
| OD-024 | Sample formats, library access and playback | Approved | V2-024, V2-034, V2-038 |
| OD-025 | Chord offset range | Approved | V2-025 |
| OD-026 | Creative expansion and V2 scope | Approved | V2-026, V2-037, V2-039 |
| OD-027 | Release quality gates | Approved | V2-027 |

## Human requests

[Audit 10](../../audit/10_HUMAN_EVALUATION.md) records one Note 10+ Android 12 session. Investigation retains the request for evaluation against the linked outcome. A specific control or visual solution remains subject to owner approval. FR-031 supersedes Halo preservation in P-02. FR-043 includes every default overwrite.

| ID | Request | Disposition | Target or review context |
|---|---|---|---|
| FR-001 | Experimental color wheel | Deferred for owner cutoff after foundation | V2-039 |
| FR-002 | Custom color wheels | Deferred for owner cutoff after foundation | V2-039 |
| FR-003 | Programmed color sequences advancing on key play | Deferred for owner cutoff after foundation | V2-039 |
| FR-004 | Optional common-tone sustain with original velocity | Addressed | V2-011 |
| FR-005 | Expand preset variety | Addressed | V2-013 |
| FR-006 | Improve realistic instrument presets | Addressed | V2-013 |
| FR-007 | Inventive synthesis presets | Addressed | V2-013 |
| FR-008 | Reconsider Harmonics naming | Investigate proposal in design review | V2-013 |
| FR-009 | Alternative noise sources and user import | Investigate proposal in design review | V2-013 |
| FR-010 | Glide across key/degree/interval changes | Addressed | V2-011 |
| FR-011 | Vertical ADSR attack adjustment | Investigate proposal in design review | V2-021 |
| FR-012 | Consolidated filter section | Investigate proposal in design review | V2-015 |
| FR-013 | Graph axes and modulation explanation | Investigate proposal in design review | V2-015 |
| FR-014 | Filter slope control | Investigate proposal in design review | V2-015 |
| FR-015 | Expansive reverb capability | Investigate proposal in design review | V2-015 |
| FR-016 | Reevaluate master gain ceiling after stability | Conditional on headroom | V2-033 |
| FR-017 | FX hub | Investigate proposal in design review | V2-015 |
| FR-018 | Per-effect bypass | Investigate proposal in design review | V2-015 |
| FR-019 | Per-effect dry/wet | Investigate proposal in design review | V2-015 |
| FR-020 | Consolidate Macros/Character | Investigate proposal in design review | V2-015 |
| FR-021 | Compressor presets | Investigate proposal in design review | V2-013 |
| FR-022 | Compressor graph | Investigate proposal in design review | V2-015 |
| FR-023 | Consistent EQ audition | Addressed | V2-017 |
| FR-024 | Increase chord offset maximum | Addressed | V2-025 |
| FR-025 | Meaningful strum offset units | Investigate proposal in design review | V2-020 |
| FR-026 | Expressive swipe strum | Deferred for owner cutoff after foundation | V2-039 |
| FR-027 | Clarify swing labels | Investigate proposal in design review | V2-020 |
| FR-028 | Manage extreme arpeggiator register | Addressed | V2-009 |
| FR-029 | Compact sequencer steps | Investigate proposal in design review | V2-031 |
| FR-030 | Row-wise sequencer reading order | Investigate proposal in design review | V2-031 |
| FR-031 | Remove Halo layout | Addressed | V2-028 |
| FR-032 | Index-accessible color bank switch | Addressed | V2-031, V2-016 · index switch with both thumbs engaged in each grip |
| FR-033 | Redesign sample section | Addressed | V2-031 |
| FR-034 | Consistent audition throughout | Addressed | V2-017 |
| FR-035 | Swipe Sound to cycle presets | Investigate proposal in M3 trials | V2-020, V2-021 · Sound swipe changes only the preset |
| FR-036 | Swipe Play Type to cycle modes | Investigate proposal in M3 trials | V2-020, V2-021 · Play Type swipe changes only the mode |
| FR-037 | Long press for settings | Investigate proposal in M3 trials | V2-020, V2-021 · long-press each target for its own settings |
| FR-038 | Remove redundant settings buttons | Investigate proposal in design review | V2-020 |
| FR-039 | Skins and color themes | Deferred for owner cutoff after foundation | V2-039 |
| FR-040 | More expressive/readable controls | Addressed | V2-021 |
| FR-041 | Preset rename/delete | Addressed | V2-019 |
| FR-042 | Save and Save As | Addressed | V2-019 |
| FR-043 | Overwrite confirmation | Addressed | V2-019 |
| FR-044 | Broader audio import formats | Addressed | V2-024 |
| FR-045 | Sample preview | Addressed | V2-024 |
| FR-046 | User-designated sample folders | Addressed | V2-024 |
| FR-047 | Sample playback speed | Addressed | V2-024 |
| FR-048 | Consolidated sample browsing | Investigate proposal in design review | V2-024 |
| FR-049 | Explicit randomization selection | Investigate proposal in design review | V2-041 |
| FR-050 | Craft/Chaos UI redesign | Investigate proposal in design review | V2-041 |

## Human findings

| ID | Observation | Primary finding | Disposition |
|---|---|---|---|
| HE-001 | Negative inversion on third/fourth keys | UF-016 | Investigate against V2-009, V2-030, V2-T-07 |
| HE-002 | Transition clipping/popping | UF-023 | Investigate against V2-029 |
| HE-003 | Low-register artifacts | UF-023 | Investigate against V2-029 |
| HE-004 | Strong attack artifacts after silence | UF-023 | Investigate against V2-029 |
| HE-005 | Preset sound carryover | UF-025 | Investigate against V2-014 |
| HE-006 | Glide behavior differs across transition types | UF-026 | Investigate against V2-011, V2-015 |
| HE-007 | Drift effect unclear | UF-026 | Investigate against V2-011, V2-015 |
| HE-008 | Reverb artifacts | UF-024 | Investigate against V2-015 |
| HE-009 | Chorus tremolo-like behavior | UF-024 | Investigate against V2-015 |
| HE-010 | Tremolo/filter-like behavior | UF-024 | Investigate against V2-015 |
| HE-011 | Master gain adjustment pops | UF-021 | Investigate against V2-006, V2-D-02 |
| HE-012 | FX-associated audio artifacts | UF-023 | Investigate against V2-029 |
| HE-013 | Polyphony stutter/pops | UF-018 | Investigate against V2-029, V2-D-04 |
| HE-014 | Extreme high arpeggiator noises | UF-016 | Investigate against V2-009, V2-030, V2-T-07 |
| HE-015 | Sequencer zigzag reading order | UF-015 | Investigate against V2-008, V2-031, V2-S-02 |
| HE-016 | Sample layout usability | UF-034 | Investigate against V2-024, V2-031 |
| HE-017 | Inconsistent audition | UF-032 | Investigate against V2-017, V2-T-01 |
| HE-018 | Toolbar gesture usability | UF-033 | Investigate against V2-020, V2-021, V2-031 |
| HE-019 | Color bank switch reachability | UF-033 | Investigate against V2-020, V2-021, V2-031 |
| HE-020 | Keyboard obscures preset naming | UF-033 | Investigate against V2-020, V2-021, V2-031 |
| HE-021 | Redo appears broken | UF-035 | Investigate against V2-018 |
| HE-022 | Import stretches UI offscreen | UF-034 | Investigate against V2-024, V2-031 |
| HE-023 | Full path instead of filename | UF-034 | Investigate against V2-024, V2-031 |
| HE-024 | Active control unclear | UF-034 | Investigate under V2-031 by predicting Active and checking layer enablement and sound, alongside V2-024 |
| HE-025 | Outdated Craft/Chaos parameters | UF-036 | Investigate against V2-041 |
| HE-026 | Latency increases under load | UF-017 | Investigate against V2-003, V2-029, V2-D-05 |
| HE-027 | Keyboard opens on app resume | UF-033 | Investigate against V2-020, V2-021, V2-031 |
| HE-028 | Audio lost on earbud route change | UF-019 | Investigate against V2-004, V2-S-05 |

## Unified register

[Audit 11](../../audit/11_UNIFIED_FINDINGS.md) supplies the evidence descriptions and primary crosswalk. E1 is reproduced within the reported environment, E2 source-supported, E3 inferred risk, E4 device observation, E5 subjective and E6 missing evidence. A mixed row never transfers proof between claims. The fade test cannot establish input routing. A gain step cannot explain every pop without a causal trace. Reproduce inversion, redo and upper-range reports independently. Compare preview and live against the new common timing policy.

| ID | Evidence and scope | Disposition | Requirements |
|---|---|---|---|
| UF-001 | E2/E1. Portable harmony, renderer, native tests, and offline rendering. ARCH-01. | Preserve | V2-A-01 |
| UF-002 | E2. Shared gesture semantics, replaceable layouts, harmony mappings, and focused controls. P- and UX evidence summarized by audit/07. | Preserve | V2-P-02 |
| UF-003 | E2. Instrument-only WAV capture, event timeline, WAV-first replay, event fallback, audio recovery (legacy scope superseded by OD-002), and player-piano reconstruction. ARCH-02. | Preserve | V2-P-07 |
| UF-004 | E2. WAV decoder frame layout can permit reads beyond the data buffer. CODE-01. | Address | V2-F-01 |
| UF-005 | E1/E2. Queue saturation can partially publish a chord, lose panic, clear ownership before rejection, and leave voices sounding. ARCH-03, DSP-01, CODE-02, QA-03. | Address | V2-F-02 |
| UF-006 | E1/E2/E3. Patch, sample, and effects updates can change control readback before admission; multiple snapshots increase queue traffic; sample retirement may occur on the callback. ARCH-04, DSP-05, CODE-06, QA-03. | Address rejection and investigate callback reclamation | V2-A-03, V2-F-02, V2-D-05 |
| UF-007 | E2. The scene controller owns UI composition, storage, routing, transport, patch conversion, settings, and scheduling. ARCH-06, CODE-07. | Address | V2-A-02 |
| UF-008 | E2/E3. Queue and shared-engine behavior rely on one serialized producer and one render consumer; shutdown and live rate ownership are implicit. ARCH-07. | Address | V2-A-01 |
| UF-009 | E2. Recording completion and rename can report success after metadata failure, clear retryable events, and write directly to the destination. FEAT-01, CODE-03, QA-01. | Address | V2-F-03 |
| UF-010 | E2. Settings, patterns, preset library, sample index, and related saves discard results; UI can display volatile state as durable. ARCH-08, FEAT-06, UX-02. | Address | V2-F-04 |
| UF-011 | E2. Preset collisions can replace a custom sound unexpectedly, undo identity can cross presets, deletion can remove audio before metadata, and factory refresh can replace edits. FEAT-15, UX-01, UX-06, UX-10. | Address | V2-019, V2-F-06, V2-S-02, V2-F-08 |
| UF-012 | E2. Export availability ignores actual assets, MIDI can succeed with no notes, strum cut is not faithfully represented, and writes are incompletely checked. FEAT-02, FEAT-03, FEAT-08, FEAT-10, UX-03, QA-07. | Address export and verify event reconstruction separately | V2-012, V2-F-05, V2-A-04, V2-023, V2-S-03 |
| UF-013 | E2/E3. Import copies whole files before bounds, uses collision-prone names, can silently fail, and can delete a destination after decode failure. FEAT-07, CODE-05. | Address | V2-S-01 |
| UF-014 | E2/E3. Pattern Test and live use different gates, frame-relative deadlines accumulate lateness, and fallback elapsed time assumes 48 kHz. ARCH-05, FEAT-04, FEAT-05, DSP-10. | Address timing discrepancies and measure drift | V2-A-04 (independent M2 arp comparison), V2-008, V2-F-09, V2-F-10 |
| UF-015 | E2/E4. Pattern identity forces four bars and normalizes names inconsistently; grid touches share stroke state; the owner finds 1/32 zigzag order confusing. FEAT-11, UX-07, HE-015. | Address | V2-008, V2-031, V2-S-02, V2-P-03, V2-A-05, V2-U-03 |
| UF-016 | E2/E4/E6. Per-note MIDI clipping can collapse upper chord intervals; a compiler warning needs invariant checks; the owner observed one negative inversion failure and extreme arp noises. FEAT-09, DSP-12, HE-001, HE-014. | Address | V2-009, V2-030, V2-T-07 |
| UF-017 | E3/E4. Callback drain, voice initialization, sample reclamation, dense FX, and recording can approach deadlines; the owner observed increased latency under load. ARCH-11, ARCH-12, DSP-04, DSP-05, HE-026. | Investigate | V2-003, V2-029, V2-D-05 |
| UF-018 | E3/E4. Oldest-first voice stealing and cap reduction can leave stale owners; the owner observed stutter/pops above roughly half the voice range. DSP-08, HE-013. | Investigate | V2-029, V2-D-04 |
| UF-019 | E2/E4. Android has startup fallback and WAV-resume retries but no demonstrated general disconnect recovery; earbud connect/disconnect killed audio on the evaluation device. DSP-11, FEAT-14, QA-09, HE-028. | Address | V2-004, V2-S-05 |
| UF-020 | E1/E2. Fractional oscillator partials reuse a fundamental-wrapped phase; measured Tonewheel components at 0.5 and 1.5 ratios were effectively absent. DSP-03. | Address | V2-D-01 |
| UF-021 | E1/E4. Master gain can jump to zero in one frame and the owner heard pops while changing gain. DSP-02, HE-011. | Address | V2-006, V2-D-02 |
| UF-022 | E2/E3. Delay/string capacities vary with rate; harmonics, nonlinear stages, and sample loops may alias or step. DSP-06, DSP-07. | Investigate | V2-D-03 |
| UF-023 | E4 with E2/E3 hypotheses. Transition, low-register, strong-attack, and FX-associated clipping/popping/noise. HE-002, HE-003, HE-004, HE-012. | Investigate | V2-029 |
| UF-024 | E4/E5. Reverb artifacts, chorus becoming tremolo-like, and tremolo sounding filter-like. HE-008, HE-009, HE-010. | Investigate | V2-015 |
| UF-025 | E4 with E2 hypothesis. Preset changes appear to carry over prior sound; patch application currently sends multiple successive updates. HE-005, related FEAT-15 and UF-006. | Investigate | V2-014 |
| UF-026 | E4/E5. Glide differs between color changes and key/interval changes; Drift is unclear or inaudible. HE-006, HE-007. | Investigate | V2-011, V2-015 |
| UF-027 | E3. Recorder shutdown can exit around a final publication; dropped frames shorten PCM relative to wall-clock events; stop joins on the caller. CODE-04, DSP-09. | Investigate | V2-005, V2-A-04, V2-T-03 |
| UF-028 | E2. Recording repair accepts a narrower WAV form than sample import, trusts recovered siblings by existence, and assumes little-endian internal output. CODE-10. | Address | V2-022, V2-S-02 |
| UF-029 | E2. Product documentation describes an obsolete export prompt, status can report fixed values, fallback labels are incomplete, and a legacy helper appears unreferenced. FEAT-12, FEAT-13, CODE-09. | Correct reporting and investigate helper use | V2-S-04, V2-F-10, O-04 and [strategy matrix](DEVELOPMENT_STRATEGY.md#subsystem-disposition-matrix) dormant helpers row |
| UF-030 | E2. A BPM gesture can both change tempo and toggle the metronome. UX-04. | Address | V2-F-07 |
| UF-031 | E2/E3. FX audition may expose unrelated controls to a second touch; pattern and color interactions share state across fingers. UX-05, UX-07. | Address | V2-016, V2-017, V2-U-03 |
| UF-032 | E1/E4. The Sound Designer fade assertion passes and fails based on frame timing; the owner also reports inconsistent audition. ARCH-10, UX-11, HE-017. | Investigate | V2-017, V2-T-01 |
| UF-033 | E3/E4/E5. Hidden shortcuts, toolbar settings targets, color-bank reach, naming keyboard obstruction, and keyboard appearing on resume impede flow. UX-08, UX-09, HE-018, HE-019, HE-020, HE-027. | Address | V2-020, V2-021, V2-031 |
| UF-034 | E4/E3. Sample controls are disorganized; import can stretch the UI offscreen; paths replace filenames; Active is unclear. HE-016, HE-022, HE-023, HE-024, related UX-09. | Address | V2-024, V2-031 |
| UF-035 | E2/E4. Patch history does not rebase identity on preset selection and records only selected operations; owner reports redo appears broken. UX-06, HE-021. | Address | V2-018 |
| UF-036 | E4/E5. Craft/Chaos uses outdated locks and a confusing interface; owner wants explicit parameter selection while preserving unpredictability. HE-025. | Investigate | V2-041 |
| UF-037 | E2/E6. Linux lacks a GDExtension mapping; smoke/recording suites are skipped; no tracked CI or candidate-APK gate exists. ARCH-09, QA-02, QA-08. | Address | V2-I-03, V2-I-04 |
| UF-038 | E2/E3. PCM and MIDI checks are shallow or time-sensitive, smoke can accept residual sound, and fixed filenames/profile data can collide. QA-04, QA-05, QA-06, QA-07. | Address | V2-I-01, V2-T-02, V2-T-04, V2-T-05 |
| UF-039 | E2. Direct builds use a movable godot-cpp branch while cloud setup pins a commit; tool and candidate provenance can drift. CODE-08, QA-08. | Address | V2-I-02 |
| UF-040 | E2/E3. A recording started while a chord is already held captures audio but may log only the later release. audit/08 N1. | Investigate | V2-007, V2-A-04, V2-022, V2-S-03 |
| UF-041 | E2/E3. The monitor applies protection after adding the click while the recorded file excludes the click and that final stage. audit/08 N2. | Investigate | V2-006, V2-D-02 |
| UF-042 | E6. Sample reverse, extended sessions, MIDI compatibility, assistive input, and several hardware behaviors remain untested despite implemented paths. Human evaluation blank/untested items and audit limitations. | Investigate | V2-027, V2-T-06 |

## Original technical findings from audits 01–06

| Source | Primary finding | Disposition |
|---|---|---|
| ARCH-01 | UF-001 | Preserve under V2-A-01 |
| ARCH-02 | UF-003 | Preserve under V2-P-07 |
| ARCH-03 | UF-005 | Address under V2-F-02 |
| ARCH-04 | UF-006 | Address under V2-A-03 |
| ARCH-05 | UF-014 | Check Pattern under V2-008 and V2-F-09 against V2-A-04 |
| ARCH-06 | UF-007 | Address under V2-A-02 |
| ARCH-07 | UF-008 | Address under V2-A-01 |
| ARCH-08 | UF-010 | Address under V2-F-04 |
| ARCH-09 | UF-037 | Address under V2-I-03, V2-I-04 |
| ARCH-10 | UF-032 | Address under V2-017, V2-T-01 |
| ARCH-11 | UF-017 | Address under V2-003, V2-029, V2-D-05 |
| ARCH-12 | UF-017 | Address under V2-003, V2-029, V2-D-05 |
| FEAT-01 | UF-009 | Address under V2-F-03 |
| FEAT-02 | UF-012 | Address under V2-012, V2-F-05 |
| FEAT-03 | UF-012 | Address under V2-012, V2-F-05 |
| FEAT-04 | UF-014 | Address under V2-008, V2-F-09, V2-F-10 |
| FEAT-05 | UF-014 | Measure arp stalls, skips, swing, wrap and Waterfall independently under V2-A-04 and V2-P-03. Compare Pattern under V2-008 and V2-F-09 |
| FEAT-06 | UF-010 | Address under V2-F-04 |
| FEAT-07 | UF-013 | Address under V2-S-01 |
| FEAT-08 | UF-012 | Bind accepted patch and articulation under V2-A-04. Verify changed-library replay and Waterfall under V2-023 and V2-S-03. Check export separately under V2-012 and V2-F-05 |
| FEAT-09 | UF-016 | Address under V2-009, V2-030, V2-T-07 |
| FEAT-10 | UF-012 | Address under V2-012, V2-F-05 |
| FEAT-11 | UF-015 | Check V2-A-05 identity and V2-S-02 storage, then V2-P-03 rename, cancellation, confirmed delete and factory protection alongside V2-008 length |
| FEAT-12 | UF-029 | Address under V2-S-04, V2-F-10 |
| FEAT-13 | UF-029 | Address under V2-S-04, V2-F-10 |
| FEAT-14 | UF-019 | Address under V2-004, V2-S-05 |
| FEAT-15 | UF-011 | Address under V2-019, V2-F-06, V2-S-02 |
| DSP-01 | UF-005 | Address under V2-F-02 |
| DSP-02 | UF-021 | Address under V2-006, V2-D-02 |
| DSP-03 | UF-020 | Address under V2-D-01 |
| DSP-04 | UF-017 | Address under V2-003, V2-029, V2-D-05 |
| DSP-05 | UF-006 | Investigate final sample release on slot reuse under V2-D-05. Verify rejected swap or clear under V2-F-02 and accepted state under V2-A-03 |
| DSP-06 | UF-022 | Address under V2-D-03 |
| DSP-07 | UF-022 | Address under V2-D-03 |
| DSP-08 | UF-018 | Address under V2-029, V2-D-04 |
| DSP-09 | UF-027 | Reconcile V2-A-04 event positions and lost frames under V2-005 and V2-T-03 |
| DSP-10 | UF-014 | Address under V2-008, V2-F-09, V2-F-10 |
| DSP-11 | UF-019 | Address under V2-004, V2-S-05 |
| DSP-12 | UF-016 | Address under V2-009, V2-030, V2-T-07 |
| UX-01 | UF-011 | Address under V2-019, V2-F-06, V2-S-02 |
| UX-02 | UF-010 | Address under V2-F-04 |
| UX-03 | UF-012 | Address under V2-012, V2-F-05 |
| UX-04 | UF-030 | Address under V2-F-07 |
| UX-05 | UF-031 | Address under V2-016, V2-017, V2-U-03 |
| UX-06 | UF-035 | Check history and preset identity under V2-018 and V2-F-08 |
| UX-07 | UF-031 | Check V2-U-03 grid stroke ownership separately from V2-016 color restoration |
| UX-08 | UF-033 | Address under V2-020, V2-021, V2-031 |
| UX-09 | UF-033 | Address under V2-020, V2-021, V2-031 |
| UX-10 | UF-011 | Address under V2-019, V2-F-06, V2-S-02 |
| UX-11 | UF-032 | Address under V2-017, V2-T-01 |
| CODE-01 | UF-004 | Address under V2-F-01 |
| CODE-02 | UF-005 | Address under V2-F-02 |
| CODE-03 | UF-009 | Address under V2-F-03 |
| CODE-04 | UF-027 | Address under V2-005, V2-T-03 |
| CODE-05 | UF-013 | Address under V2-S-01 |
| CODE-06 | UF-006 | Address under V2-A-03 |
| CODE-07 | UF-007 | Address under V2-A-02 |
| CODE-08 | UF-039 | Address under V2-I-02 |
| CODE-09 | UF-029 | Investigate dynamic callers, previews and library exports under O-04 and [strategy matrix](DEVELOPMENT_STRATEGY.md#subsystem-disposition-matrix) dormant helpers row before any removal. V2-S-04 checks documentation only |
| CODE-10 | UF-028 | Address under V2-022, V2-S-02 |
| QA-01 | UF-009 | Address under V2-F-03 |
| QA-02 | UF-037 | Address under V2-I-03, V2-I-04 |
| QA-03 | UF-005 | Address under V2-F-02 |
| QA-04 | UF-038 | Address under V2-I-01, V2-T-02, V2-T-04, V2-T-05 |
| QA-05 | UF-038 | Address under V2-I-01, V2-T-02, V2-T-04, V2-T-05 |
| QA-06 | UF-038 | Address under V2-I-01, V2-T-02, V2-T-04, V2-T-05 |
| QA-07 | UF-038 | Address under V2-I-01, V2-T-02, V2-T-04, V2-T-05 |
| QA-08 | UF-037 | Address under V2-I-03, V2-I-04 |
| QA-09 | UF-019 | Address under V2-004, V2-S-05 |

## Consolidation and audit 09

[Audit 07](../../audit/07_REUSABLE_COMPONENTS.md) informs preservation and the strategy matrix. [Audit 08](../../audit/08_REBUILD_ASSESSMENT.md) adds N1 → UF-040 → V2-007 and V2-A-04 (address mid-hold capture at M1) and N2 → UF-041 → V2-D-02 (investigate monitor/file difference). Its fade and concurrency investigations feed V2-T-01 and V2-I-01 respectively.

[Audit 09](../../audit/09_V2_REQUIREMENTS.md) P, F, S, A, D, U, T and I rows map individually by adding V2- to the complete ID. Apply the [pre-change matrix](DEVELOPMENT_ROADMAP.md#before-refactoring) to V2-P-01 through V2-P-08 and repeat at integration. Preserve capabilities except Halo and required migrations. Address the remaining controls under V2 formats. Historical regression coverage remains distinct from reader commitments.

| Source | Disposition |
|---|---|
| O-01 | Defer seeking until timed review shows friction with V2-023. |
| O-02 | V2-019 covers maintenance. Defer usage inspection and workspace reset pending research. |
| O-03 | Investigate scheduler only after local correction still misses approved Pattern or arp phase limits under V2-008 or V2-A-04. Linux expansion follows V2-035. |
| O-04 | Defer mixer, routing, scales and MIDI input until a musical use case passes V2-026. For CODE-09 check dynamic calls, preview capture, actual export and original-file safety under the [strategy matrix](DEVELOPMENT_STRATEGY.md#subsystem-disposition-matrix). Retain the helper if use remains uncertain. No removal is authorized here. |
| H-01 | V2-001, V2-003 and V2-035. OD-002 supersedes legacy window. |
| H-02 | V2-008 through V2-010 cover direction. Validate limits and scheduling, including separate M2 arp evidence under V2-A-04. |
| H-03 | V2-004, V2-005, V2-007, V2-012, V2-022 and V2-023. Compare overload choices on the V2-A-04 M1 timeline before M2 replay and MIDI verification. |
| H-04 | V2-006, V2-009, V2-013 and V2-D-02 through V2-D-04. Require listening and ranges. |
| H-05 | V2-016 through V2-021. Validate gestures, history and recall. OD-002 supersedes migration. |
