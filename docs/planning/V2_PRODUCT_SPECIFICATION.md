# Chord Lover V2 product specification

Musicians exploring progressions should be able to play a first chord without opening an editor, reshape harmony with the other thumb and export what actually happened. Performers need predictable releases and timing. Sound designers need reversible experiments and trustworthy saves. Android ships first, with portable foundations for later iOS.

V2 is a maturity milestone. Keep Godot interaction and native C++ harmony and rendering. Improve one boundary at a time under the [replacement criteria](DEVELOPMENT_STRATEGY.md). A rewrite, framework migration, simultaneous iOS launch and mandatory V1 conversion are outside scope.

For intent follow [owner decisions](PRODUCT_DECISIONS.md), approved strategy, direct human observations, verified technical findings, environment-specific reproductions, recommendations or inferences, then proposals. Listening cannot disprove a demonstrated defect. [Traceability](REQUIREMENTS_TRACEABILITY.md) resolves sources. [Open decisions](OPEN_DECISIONS.md) sets measurement gates. [Roadmap](DEVELOPMENT_ROADMAP.md) sets integration order.

Approved binds the product. Conditional binds investigation and safeguards while the outcome awaits evidence. Stretch is optional. Future expansion preserves options only. Proposed needs owner adoption. Superseded has no force. P0 protects safety, data or evidence, P1 correctness, P2 interaction, P3 sonic identity and P4 optional scope. Priority orders work independently of commitment. Never recycle IDs.

## Product outcomes

Apply milestone entry conditions and OD evidence tasks at their listed checkpoints. Satisfy the [roadmap prerequisites](DEVELOPMENT_ROADMAP.md#before-refactoring) before changing shared behavior. Test designs are engineering interpretations. Fixture values are test inputs, never new performance limits.

| ID | Status | Source | Lead · dependency | Requirement and observable verification |
|---|---|---|---|---|
| V2-001 | Approved P0 | OD-001 · UF-037, UF-039 | Platform · M0 | Build portable native and compatible Godot tests on Linux, full integration on Windows and install Android arm64 first. Review core for iOS portability. |
| V2-002 | Approved P0 | OD-002 · UF-003, UF-010 | Storage · M1 | Allow clean formats. Compare V1 fixture hashes after upgrade, failed save and restart. Demonstrate V2 functions without reading V1. |
| V2-003 | Approved P0 | OD-003 · UF-017, UF-042 | Performance QA · M1 | Measure v0.44.1 before setting budgets. Repeat matched candidate runs for touch-to-audio latency, callback time, underruns, polyphony, CPU, memory, recording sync, battery and thermal behavior by tier, route, load and rate. |
| V2-004 | Approved P0 | OD-004 · UF-019, UF-008 | Audio platform · M1 | Connect and remove earbuds, lose focus and suspend during play and capture. Verify safe release, interrupted label, surviving PCM/events and automatic audible recovery where possible without restart. |
| V2-005 | Conditional P0 | OD-005 · UF-027 | Recorder · M1 | Throttle storage and compare marked silence/gaps with explicit early stop. Reconcile duration, PCM and events. Preserve valid data and disclose loss under every policy. |
| V2-006 | Approved P1 | OD-006 · UF-021, UF-023, UF-041 | DSP · M4 | Improve headroom and loudness balance. Compare hot and quiet presets with click on/off, peaks, loudness spread and clipping. Verify +6 dB ceiling and unity reset. |
| V2-007 | Approved P0 | OD-007 · UF-005, UF-040 | Recorder · M1 | Capture accepted performance only. Hold before REC, reject a change and release. Use the M1 capture contract below. Compare active voices at zero and releases to PCM and the reopened timeline, then to both event modes in M2. Exclude rejected requests. |
| V2-008 | Approved P1 | OD-008 · UF-014, UF-015 | Timing · M2 | Save and reopen patterns longer than four bars. Inject stalls across wrap, skip missed steps per policy and compare subsequent phase and gates in Test and live to beat grid. |
| V2-009 | Approved P1 | OD-009 · UF-016, UF-018 | Harmony · M2 | Transpose entire voicings by octaves and constrain impossible UI selections and extreme arp ranges. Sweep endpoints and compare ordered intervals with independent oracle. |
| V2-010 | Approved P1 | OD-010 · UF-016 | Harmony · M2 | Relabel 9TH as Add9 or minor equivalent. Compare pre/post pitches across banks and keys and inspect selector and replay labels. |
| V2-011 | Approved P1 | OD-011 · UF-026, UF-018 | Harmony · M2 | Offer retrigger, common-tone sustain and glide across degree, key, color and inversion. Trace fresh attacks, continuous glide and shared envelope with original velocity while added notes attack. |
| V2-012 | Approved P1 | OD-012 · UF-012, UF-040 | MIDI · M2 | Offer sketch and faithful MIDI. Independently parse harmonic sequence in sketch and accepted pitches, velocities, offsets, humanization, cuts, durations and uninterrupted shared notes in faithful output. |
| V2-013 | Approved P3 | OD-013 · UF-020, UF-025 | Sound Design Specialist · M4 | Curate conventional and experimental presets separately from DSP engineering. Review level-matched batches including bassoon. Log retain, refine, replace or retire with listening and technical reasons. |
| V2-014 | Approved P1 | OD-014 · UF-025, UF-017 | DSP · M4 | Let old voices and tails finish on their previous preset while new attacks use the selection. Compare isolated and overlapping renders during repeated switches. |
| V2-015 | Approved P1 | OD-015 · UF-024, UF-023, UF-026 | DSP · M4 | Assess effects individually. Sweep chorus, tremolo, reverb, compressor, filter and EQ against bypass. Compare modulation, tails, dynamics and response plots with listening. Check Drift audibility. |
| V2-016 | Approved P2 | OD-016 · UF-031, UF-002 | Interaction · M3 | Restore remaining held colors and sustain off-pad until lift during play. Vary release order, leave pads, cross and lift on every retained layout and mirror. |
| V2-017 | Approved P2 | OD-017 · UF-031, UF-032 | Interaction · M3 | Let color-side thumb edit while other plays pads across FX and Sound Designer where applicable. Hold EQ or another parameter, play pads and rotate. Check capture, blocked unrelated actions and mirrored reach where practical. Ordinary wheel access unnecessary. |
| V2-018 | Approved P2 | OD-018 · UF-035 | Editor · M3 | Isolate history by preset. Drag in one gesture, randomize, reset, switch and return. Undo each as one edit, redo and branch. Only that preset loses redo. |
| V2-019 | Approved P2 | OD-019 · UF-011, UF-035 | Editor · M3 | Expose dirty status and keep independent drafts through navigation. Test Save, Save As, rename and confirmed delete. Cancel default overwrite unchanged, then confirm and reopen changed default. Verify distinct copy and retry after error. |
| V2-020 | Approved P2 | OD-020 · UF-033, UF-030 | UX · M3 | Recall useful selections with visible alternatives. Compare clean start, restart and resume. Test tap selection, swipe cycling and long-press settings where appropriate. Review the specific toolbar mappings below. Never revive soft keyboard, notes or touches. |
| V2-021 | Approved P2 | OD-021 · UF-033, UF-042 | Accessibility · M3 | Adapt controls to device and alternative input. Check reach, cutouts, target bounds, focus order, practical keyboard access and supported screen-reader announcements. Identify selection without color. |
| V2-022 | Approved P0 | OD-022 · UF-009, UF-027, UF-028 | Storage · M1 | Distinguish complete, incomplete, interrupted and recoverable takes. Fail assets separately and restart. Attempt automatic repair, offer retry, play and export valid parts. Reopen against the M1 capture contract. Show complete only after verifying all required assets. |
| V2-023 | Approved P1 | OD-023 · UF-003, UF-012, UF-040 | Playback · M2 | Prefer waveform for original sound. Replay events with original settings or alternate preset after library changes. Resolve the M1 snapshots after a same-name patch replacement. Compare articulation, Waterfall overlap and accepted traces, allowing only the selected reinterpretation to change instruments. Keep source unchanged and disclose nondeterminism. |
| V2-024 | Approved P2 | OD-024 · UF-013, UF-034 | Samples · M3 | Expand formats and support designated folders, preview and resampling speed. Decode a validated additional format. Restart, deny or revoke access, reselect and stop preview. Measure linked pitch and duration changes. |
| V2-025 | Approved P1 | OD-025 · UF-014, UF-012 | Timing · M2 | Extend absolute offsets and add tempo sync. Compare accepted spacing and faithful export at zero, extended and boundary settings across tempi and tempo changes. |
| V2-026 | Approved P0 | OD-026 · UF-001, UF-042 | Coordinator · M1 | Require stable foundation before creative selection. Record readiness review and owner inclusion or deferral per candidate. Empty expansion is valid. |
| V2-027 | Approved P0 | OD-027 · UF-037, UF-042 | Release QA · M6 | Apply critical gates below. Reject simulated critical waiver and incomplete exception. Verify independent reports and recorded owner sign-off. |

## Supporting behavior, conditional work and exclusions

| ID | Status | Source | Lead · dependency | Requirement and observable verification |
|---|---|---|---|---|
| V2-028 | Approved P2 | FR-031 OD-002 | UX · M3 | Remove Halo. Check selection, startup and mirrored playback on Standard, Radial and Lover without a migration prerequisite. |
| V2-029 | Approved P0 | UF-017 UF-023 HE-013 | DSP · M1 | Replay low notes, attacks after silence, FX switches, loaded polyphony and rapid transitions. Align waveform spikes to queue and callback traces. Log unresolved symptoms separately and block uncontrolled output. |
| V2-030 | Approved P1 | HE-001 UF-016 | Harmony · M2 | Reproduce negative inversion on degrees three and four. Record exact key, color, inversion and leading. Compare oracle, adapter, accepted pitches and replay. Resolve discrepancies or retain explicit uncertainty. |
| V2-031 | Approved P2 | UF-034 UF-033 UF-015 | UX · M3 | Test long paths, empty folders, compact screens and keyboard over naming. Keep filenames, active layer, edit controls and errors visible. Trace step order. Verify index reach with both thumbs occupied and test Active comprehension below. |
| V2-032 | Approved P0 | OD-019 OD-022 UF-011 | QA · M1 | For each changed store or export test invalid and empty input, collisions, cancel, destructive confirmation, concurrent actions, denial, interruption and retry. Show progress for long waits and clean up only owned staging files after cancellation. Preserve prior valid data, expose pending and failed states accessibly and confirm success by reopening. |
| V2-033 | Conditional P1 | OD-006 | DSP · After M4 | Only investigate a higher ceiling after stability and headroom pass. Compare matched renders and device clipping. Require separate owner approval before changing. |
| V2-034 | Conditional P2 | OD-024 | Samples · M3 | Compare WAV, MP3, FLAC, OGG, AIFF and M4A/AAC against reference decodes, malformed input and resource limits. Publish only validated combinations. |
| V2-035 | Conditional P0 | OD-001 OD-003 | Platform · M4 | Use baseline and reruns for final owner-approved critical budgets. Expand Linux integration only if a mapped prototype improves verified coverage at acceptable cost. |
| V2-036 | Stretch P4 | OD-014 | DSP · After M4 | Consider selectable transitions if repeated-switch traces stay within budget and listening distinguishes modes. |
| V2-037 | Future expansion P4 | OD-014 OD-023 OD-026 | Architecture · After M4 | Review whether accepted timestamps and independent take identities permit a looper or minimal four-track system. Defer recording expansion. |
| V2-038 | Future expansion P4 | OD-020 OD-021 OD-024 | UX · After M4 | Defer configurable startup, tablet layouts, advanced controllers, advanced library tools and independent pitch/time editing. Review prototypes against recall, input and source integrity before adoption. |
| V2-039 | Proposed P4 | OD-026 OD-010 | Product · M5 review | Consider wheels, programmed colors, new harmonies including ninths, expressive strum and themes only after owner selection and gesture, timing and readability trials. |
| V2-040 | Proposed P4 | OD-019 | Editor · M3 review | Consider separate factory reference and restore only after owner review of a reversible prototype preserving confirmed default overwrite. |
| V2-041 | Proposed P4 | UF-036 HE-025 | UX · M3 review | Compare explicit parameter inclusion with existing Craft/Chaos locks using seeded changes and musician tasks. Verify excluded fields remain fixed before recommending redesign. |
| V2-042 | Superseded P4 | OD-002 FR-031 | Storage · M0 | Retire V1 conversion, mandatory readers and Halo migration gates. Check plans for accidental upgrade prerequisites. |
| V2-043 | Superseded P4 | OD-019 | Editor · M0 | Reject permanent user-facing default immutability. Review workflow against confirmed overwrite. |

## Preservation and engineering acceptance

The following controls derive from [audit 09](../../audit/09_V2_REQUIREMENTS.md). Each V2-prefixed ID takes its source from the suffix. Approved here means required engineering coverage under preservation, correctness and independent verification. Specific fixture recipes and interface choices are derived methods, replaceable with equivalent reviewed evidence. All storage tests concern supported V2 data unless explicitly testing preservation of untouched V1 files. AGENTS.md still governs historical regression runs. H references resolve through the traceability table.

### Existing instrument and playback

Collect versioned examples for each affected row **before** the first change, including earlier M1 work. Follow the roadmap fixture matrix for scope and evidence. Repeat after each extraction and at the listed integration milestone. Preserve successful behavior, replace known failures with corrective expectations, retire superseded cases and keep uncertain outcomes under investigation.

| ID | Status | Source | Lead · dependency | Requirement and observable verification |
|---|---|---|---|---|
| V2-P-01 | Approved P1 | ARCH-01 FEAT-09, 02 §3 | Integration QA · M2 | Compare native and adapter notes for twelve tonics, major/natural minor, seven degrees, three color banks plus Base, octave selection, minimum note counts, tonic-relative leading and explicit inversion priority. |
| V2-P-02 | Approved P2 | UX-07 UX-09, 04 §4 | Integration QA · M3 | Replay Standard, Radial and Lover gestures mirrored both ways. Acquire before release, sustain gaps, release on final lift, resume single-chord priority, morph/retarget, and cancel or commit inversion drafts. |
| V2-P-03 | Approved P1 | FEAT-03 FEAT-04 FEAT-11 | Integration QA · M2 | Retain Chord, Strum, Arp and Pattern. Compare offsets, string counts, polyphony, direction, swing, Waterfall, octave span, four factory patterns, Test and masked odd steps across resolution changes. Run the M2 pattern library scenario below and the independent arp comparison under V2-A-04. |
| V2-P-04 | Approved P3 | CODE-06 UX-06, 02 §3 | Integration QA · M4 | Round-trip the baseline 15 factories before reviewed library changes and custom patches including oscillator/model, amplitude and filter envelopes, two LFOs, sync, macros, EQ, dynamics, modulation, distortion, delay, reverb and width. Preserve scoped resets, Craft/Chaos locks and redo branching. |
| V2-P-05 | Approved P1 | CODE-05 DSP-05 DSP-07 | Integration QA · M3 | Recall two sample layers with root detection, pitch, trim, velocity, reverse, one-shot and loop modes. Verify library search, favorite and Craft eligibility. |
| V2-P-06 | Approved P2 | ARCH-02 DSP-09 QA-09 | Integration QA · M2 | Verify 40–300 BPM, accent cycle, unity reset, master gain and instrument-only stereo capture. Exercise ten-minute stop, frame-drop warning and equivalent initial state plus timeline in the supported format. |
| V2-P-07 | Approved P1 | ARCH-02 FEAT-02 FEAT-08 CODE-10 QA-06 | Integration QA · M2 | Load current, moved, repaired, zero-time, orphan audio and event-only takes. Prefer playable WAV, rebuild highlights on late entry, clear on stop and restore live settings. Retain rename, confirmed deletion, WAV and format 0 MIDI export. |
| V2-P-08 | Approved P2 | FEAT-13 FEAT-14 FEAT-15, 02 §3 | Integration QA · M3 | Exercise handedness, vibration off/on, layout and settings recall, 8–64 voices, burst selection with rollback, native exclusive/shared startup and fallback through the Godot adapter. |

### Safety and defect prevention

| ID | Status | Source | Lead · dependency | Requirement and observable verification |
|---|---|---|---|---|
| V2-F-01 | Approved P0 | CODE-01 CODE-05 | Reliability QA · M1 | Reject inconsistent WAV frame layouts and incomplete reads before decoding. Retain valid padded chunks, 1–8 channels, supported integer PCM and float32 downmix within approved bounds. |
| V2-F-02 | Approved P0 | ARCH-03 ARCH-04 DSP-01 CODE-02 QA-03 | Reliability QA · M1 | At each remaining capacity from 0 through 12 and through ring wrap, accept a whole gesture or none. Panic must silence active and delayed notes after defined tails even when full. A rejected change must leave prior pad, patch and sample state recoverable and accurately reported. |
| V2-F-03 | Approved P0 | FEAT-01 UX-02 CODE-03 QA-01 | Reliability QA · M1 | Distinguish successful WAV, timeline and rename outcomes. Failed open, write or finalization must preserve prior valid data and retryable edits. Confirm displayed success by reopening in a new process. |
| V2-F-04 | Approved P0 | ARCH-08 FEAT-06 UX-02 | Reliability QA · M1 | Apply the same durable-state check to preferences, patterns, sound presets and sample index. Inject denial and short writes and verify the selected state is clearly marked if unsaved. |
| V2-F-05 | Approved P0 | FEAT-02 FEAT-10 UX-03 QA-07 | Reliability QA · M1 | Offer WAV only for readable audio and MIDI only for exportable notes. Verify output content and report cancellation or failure for the actual format. Reject a tempo-only success and protect source data. |
| V2-F-06 | Approved P0 | UX-10 CODE-10 | Reliability QA · M1 | Reconcile audio and metadata after partial deletion. Verify shared references survive, stale entries are refreshed and the user knows what remains. |
| V2-F-07 | Approved P2 | UX-04 | Reliability QA · M3 | Prevent a completed BPM edit from also toggling the click. Verify both directions around each threshold and continued motion after hold. |
| V2-F-08 | Approved P2 | UX-06 UX-01 | Reliability QA · M3 | Keep undo snapshots associated with the correct preset. Reproduce A edit → select B → Undo and verify name, patch and save destination agree. |
| V2-F-09 | Approved P1 | FEAT-04 ARCH-05 | Reliability QA · M2 | Use one approved gate rule across Pattern Test and live playback. Compare requested onset and release times at both resolutions including 120 BPM sixteenths. |
| V2-F-10 | Approved P1 | DSP-10 FEAT-13 | Reliability QA · M1 | Report actual negotiated rates and elapsed frames in fallback playback. Check one second at 44.1 and 48 kHz and avoid unsupported extended labels without bindings. |
| V2-F-11 | Approved P1 | DSP-02 DSP-03 DSP-06 | Reliability QA · M4 | Resolve missing noninteger components and gain discontinuity against D-01 and D-02. Respect supported delay and pitch ranges under D-03. |

### Import, recovery and feedback

| ID | Status | Source | Lead · dependency | Requirement and observable verification |
|---|---|---|---|---|
| V2-S-01 | Approved P0 | FEAT-07 CODE-05 UX-02 | Data QA · M1 | Stage bounded imports under unique identities. Two equal sanitized names in a second, oversized input and failed decode must leave earlier references usable. Show missing files and recovery actions. |
| V2-S-02 | Approved P0 | CODE-10 FEAT-11 FEAT-15 | Data QA · M1 | Validate nested settings, pattern steps and recovered siblings before reuse. Retain original PCM. Exercise interrupted repair, version changes, edited factory drafts, short patterns and repeated multiword saves. Verify stable pattern IDs, collision safety and protected factory patterns on storage fixtures before M2 editor integration. |
| V2-S-03 | Approved P1 | FEAT-03 FEAT-08 ARCH-02, N1 | Data QA · M2 | Identify fallback playback and disclose fidelity limits. Compare recorded notes, tempo, cut, retrigger, offsets and Waterfall across audio, events and MIDI under H-03. Include a chord held across REC. |
| V2-S-04 | Approved P2 | FEAT-12 FEAT-13 CODE-09 | Data QA · M3 | Document actual library-first capture, bank mappings, supported file variants and MIDI export scope. Separate preview-only screens from shipping instructions. |
| V2-S-05 | Approved P0 | FEAT-14 DSP-11 QA-09 | Data QA · M1 | Provide a visible recovery outcome after disconnect, exhausted retries or interruption. Verify no stale notes, duplicate callbacks or ambiguous capture status. |

### Architecture and accepted state

| ID | Status | Source | Lead · dependency | Requirement and observable verification |
|---|---|---|---|---|
| V2-A-01 | Approved P0 | ARCH-01 ARCH-07 DSP-11 | Architecture · M1 | Keep a host-independent renderer and harmony API. Document one serialized producer and one active render consumer, callback shutdown and rate-change ownership. Trace every route handover. |
| V2-A-02 | Approved P1 | ARCH-06 CODE-07 | Architecture · M2 | Keep independently testable boundaries for performance dispatch, audio session, take storage and patch conversion. Keep scene composition in one place. Demonstrate fixture parity after each extraction. |
| V2-A-03 | Approved P0 | ARCH-04 CODE-06 QA-03 | Architecture · M1 | Validate complete patch snapshots and preserve detailed compressor, phaser and flanger fields. Compare baseline and current field coverage and command counts. Expose admission separately from requests. |
| V2-A-04 | Approved P1 | ARCH-05 DSP-09 FEAT-05 | Architecture · M1 | Implement the capture contract below before integrating take persistence. In M2 apply that clock to click, arp, Pattern, replay and MIDI. Require independent arp evidence and reconcile lost frames and late steps under H-02 and H-03 before considering scheduler replacement. |
| V2-A-05 | Approved P0 | ARCH-08 FEAT-07 FEAT-11 FEAT-15 UX-10 | Architecture · M1 | Separate stable asset IDs from display names, schema versions and deletion policy. A failed replacement must preserve the last readable V2 version. Leave V1 files untouched. |

### Synthesis and real-time audio

| ID | Status | Source | Lead · dependency | Requirement and observable verification |
|---|---|---|---|---|
| V2-D-01 | Approved P1 | DSP-03 | DSP · M4 | Measure expected partial ratios and DC for G4 Tonewheel including 196/392/588 Hz. Review detuned mallet, hammer and electric piano spectra and matched-level listening examples before approving timbre changes. |
| V2-D-02 | Approved P1 | DSP-02 DSP-05 DSP-08 ARCH-02, N2 | DSP · M4 | Compare mute, gain, patch, sample and cap transitions against unchanged renders. Bound adjacent steps under H-04. Verify finite output, ceiling, release residual, click exclusion and hot monitor/file differences. |
| V2-D-03 | Approved P1 | DSP-06 DSP-07 FEAT-09 | DSP · M4 | For supported rates, verify delay impulse positions and low string pitch or expose accurate limits. Sweep upper voicings, harmonic alias energy, reverse loops and fractional loop endpoints. |
| V2-D-04 | Approved P1 | DSP-08 DSP-01 | DSP · M2 | Test shared holds, voice stealing, reacquisition and delayed cancellation. Releasing a displaced owner must not end another pad's new note. Compare audible priorities under H-04. |
| V2-D-05 | Approved P0 | ARCH-11 ARCH-12 DSP-04 DSP-05 | DSP · M1 | Measure p99.9 and maximum callback time against actual buffer duration, allocations/frees, underruns and touch latency during dense attacks, patch floods, sample swaps, FX and capture. Keep blocking storage and reclamation off the render path. Force queue slot reuse during sample swap and clear. Identify the thread performing the final release and deallocation. Fail if reclamation runs on the callback. Check rejected updates under V2-F-02. |

### Interaction and discovery

| ID | Status | Source | Lead · dependency | Requirement and observable verification |
|---|---|---|---|---|
| V2-U-01 | Approved P2 | UX-01 UX-02 UX-06 | UX · M3 | Show resolved preset name and collision outcome before replacement. Distinguish working edits, reset scope, saved copies and retryable drafts through navigation and check agreed restart policy. |
| V2-U-02 | Approved P2 | UX-05 UX-11 ARCH-10 | UX · M3 | Preserve two-hand FX audition. Verify allowed targets, active slider capture, cancel, focus loss and restoration of input filters with real second-touch events. |
| V2-U-03 | Approved P2 | UX-07 UX-04 | UX · M3 | Keep each grid stroke independent or explicitly single-owner. Demonstrate remaining-finger wheel behavior and modal cancellation under H-05. |
| V2-U-04 | Approved P2 | UX-08 UX-09 FEAT-12 | UX · M3 | Evaluate unaided first play, library discovery, key swipe, metronome, reset and export with musicians. Check mirrored grips, landscape cutouts, keyboard, focus, readable selected states and non-haptic feedback on compact and wide devices. |

### Regression evidence

| ID | Status | Source | Lead · dependency | Requirement and observable verification |
|---|---|---|---|---|
| V2-T-01 | Approved P1 | ARCH-10 UX-11 UX-05, 08 investigation | QA · M3 | Separate tween completion and final alpha from elapsed-time responsiveness. Log frame deltas, active state and input filters. Repeat at default and controlled processing rates with a bounded timeout. Preserve independent device usability checks. |
| V2-T-02 | Approved P0 | QA-04 DSP-03 DSP-06 | QA · M0 | Use frame-indexed deterministic fixtures at 44.1/48/96/192 kHz and 64/128/257 frames where supported. Verify full PCM reads, 240,000 demo frames, per-channel energy, pitch, ADSR, spectral and silence tolerances. Independently exercise the recorder writer. |
| V2-T-03 | Approved P0 | CODE-04 DSP-09 QA-01 QA-03 | QA · M1 | Stress queue rejection, rapid stop, ring wrap and slow storage. Compare accepted, dropped and finalized frames. Force publication between empty and stop checks. Measure stop time and visual drift. Include corrupt data and failed replacement followed by restart. |
| V2-T-04 | Approved P0 | QA-06 QA-07 ARCH-02 FEAT-14 | QA · M1 | Require fresh sound after silence for morph and strum. Poll multiple advancing WAV positions with synchronized highlights, late entry, natural end, stop and replay. Verify audible event fallback, audio-only progress (retain legacy fixture checks under AGENTS.md) and subsequent live notes. |
| V2-T-05 | Approved P1 | QA-07 FEAT-03 UX-10, 06 §6 | QA · M2 | Independently parse MIDI track lengths, tempo, ticks, velocity, note pairs and end marker. Dispatch viewport drag over Delete without activation and verify actual installed icon rendering. |
| V2-T-06 | Approved P0 | QA-09 DSP-04 DSP-11 | QA · M1 | Exercise ten-minute capture, repeated route changes, thermal soak, background and resume on target hardware. Record drops, latency, memory growth and interruption outcome against H-01. |
| V2-T-07 | Approved P1 | DSP-12 FEAT-09 | QA · M2 | Exercise harmony count bounds under compiler diagnostics and sanitizers. Classify DSP-12 only after verifying the 12-entry invariant. |

### Build and candidate evidence

| ID | Status | Source | Lead · dependency | Requirement and observable verification |
|---|---|---|---|---|
| V2-I-01 | Approved P0 | QA-05, 08 concurrency review | Infrastructure · M0 | Give each process private writable project/import state, working directory, OS temporary root and Godot profile. Confirm resolved paths before cleanup. Keep fixtures out of real profiles. Serialize suites wherever isolation cannot be proved. |
| V2-I-02 | Approved P0 | CODE-08 QA-02 QA-08 | Infrastructure · M0 | Record exact candidate SHA or disposable snapshot, pinned binding/tool revisions and per-suite logs. Distinguish pass, fail and skip. Reject unexpected engine errors. Run native Debug/Release, sanitizer lanes and fast UI checks. |
| V2-I-03 | Approved P0 | ARCH-09 QA-02 QA-06 | Infrastructure · M0 | Provide a mapped Windows x64 Godot 4.7 runner with processing mixer, registered extension and all five Godot suites. Keep the Linux partial lane explicit. Follow AGENTS.md for recording-related handoffs and connected Android checks. |
| V2-I-04 | Approved P0 | QA-08 QA-09 FEAT-14 | Infrastructure · M6 | Build and hash the actual arm64 release APK. Verify version/changelog, clean install and upgrade with V1 assets left untouched on lower-end and current devices. Retain OS, route, traces and failing artifacts. Missing mandatory integration evidence leaves release readiness open. |

## M1 capture contract

V2-A-04 supplies V2-007 and V2-022. Audio, recorder and storage share one fixture and one interpretation of accepted performance.

- **Time** · Use rendered frame position relative to REC as the reference for instrument PCM and musical events. Record negotiated rate, tempo changes, event order at equal positions and stop or interruption boundary. Map any rate segments to elapsed take time explicitly. Preserve positions across lost frames or identify the terminal cutoff under the tested OD-005 policy. Reconcile submitted, lost and finalized frames against elapsed time without silently shifting later events. The clock implementation remains open.
- **Ownership** · Distinguish request, admission, pending start and rendered action. Seed already sounding holds at zero with their original velocity and ownership, without a fresh attack. A pending note enters only at its actual onset. Rejection and cancellation before onset produce no performed note. Relate each onset to its owners and effective release, cut or theft. A shared note survives a partial lift. A stale release after theft cannot close a replacement. At interruption close outstanding holds at the boundary, cancel pending starts and retain the interruption label. Track release separately from audible tail decay.
- **Reconstruction** · Bind the initial state and accepted changes to recoverable, versioned instrument snapshots including patch values and sample references. Retain musical context for sketch and highlights, actual pitches, velocities, timed offsets including humanization, articulation, shared continuations, retriggers, cuts and Waterfall overlap as applicable. A mutable name alone fails. Preserve surviving events if assets disappear and disclose unavailable sound. PCM remains authoritative for the original sound.
- **M1 comparison** · Hold through REC, delay one admitted start past zero and cancel another before onset. Reject a saturated change, steal and reuse a voice, release its old owner, change patch, then interrupt with active and pending notes. Repeat with forced frame loss and a clean stop. Compare ordered render observations and aligned PCM with the timeline before save and after restart with a renamed or edited preset. Fail the comparison for phantom or missing notes, wrong owners, unexplained time shifts or changed snapshot identity. Exercise partial recovery separately from overload. Use fixture inputs for later articulations. M2 repeats with live features, both event modes and independently parsed exports.

## Cross-workflow acceptance scenarios

- **M2 arp timing · V2-A-04, V2-P-03** · Run Classic and Waterfall with straight and swung subdivisions through repeated stalls spanning single and multiple steps, including sequence wrap and tempo changes. Derive expected positions from the agreed beat grid and click reference. Log due step, played or skipped index, actual onset frame, release and subsequent phase error over successive cycles. Check owner-approved late-step rules and phase tolerance, swing alternation and Waterfall overlap. With Pattern Test and live passing V2-008 and V2-F-09, inject cumulative arp lateness beyond tolerance and require an independent failure. Keep acceptance pending until policy and tolerances are agreed.
- **M2 pattern library · V2-P-03, V2-S-02, V2-A-05** · Save a user pattern, rename it to a multiword name, save repeatedly and reopen after restart. Require one stable ID, the intended name, length, resolution and all steps including masked ones. Reject blank or colliding targets including case variants without overwriting another entry. Cancel deletion and reopen unchanged, then confirm deletion and verify only that ID disappears after restart. Attempt rename, overwrite and deletion of factory patterns. All four must remain selectable and unchanged. OD-019 permits confirmed default **sound preset** replacement only in its own workflow.
- **M3 interaction · V2-031, V2-016** · On device, hold color with the left thumb and play a pad with the right. Change banks with the left index finger without lifting either thumb. Repeat mirrored on each retained layout. Check reach, intended bank feedback, continued touch ownership, no accidental release or unrelated action and correct final lift. Separately, load two distinct samples. Ask a musician which layer Active affects and what will sound before toggling it. Verify the prediction against enabled feedback and audible contribution on subsequent strikes, with the other layer unchanged. Repeat after switching layers. Record misunderstanding separately from functional failure.
- **M3 navigation · V2-020, V2-021** · Trial Sound swipe for preset cycling and Play Type swipe for mode cycling in both directions. Long-press each for its own settings. Check one intended action, no stray cycle or settings opening, cancellation and equivalent visible access. Record owner disposition per proposed gesture. Preserve accessible selection and navigation if a gesture is declined.
- **V2-007, V2-022 and V2-023** · Start recording during a held chord. Change preset, reject a saturated command, then disconnect before stop. Compare accepted onsets and releases with the waveform, highlights and faithful MIDI at M2. M1 checks the capture and recovery portions first. An interrupted take can also be recoverable. Preserve its interruption label after repair. If only PCM survives, enable valid audio playback and export. If only events survive, identify reconstruction and offer MIDI when notes exist. With neither, explain failure and preserve recovery material.
- **V2-018 and V2-019** · Save commits the current target. Save As creates a distinct identity unless the user explicitly chooses replacement. Show the resolved target first. Cancel leaves the draft, history and saved target unchanged. A failed write retains dirty status and retry. Confirm scope before deletion and recheck shared dependencies. Cover navigation while a write is pending and prevent stale completion from changing the newly selected preset.
- **V2-016, V2-017 and V2-021** · Ordinary off-pad motion keeps the pad held. Explicit cancellation, focus loss or route interruption releases ownership safely. Check a second finger cannot activate transport through an editor. Confirm accessible names, values and focus after dismissal.
- **V2-024 and V2-S-01** · Preview without assigning a layer. Switch sources, interrupt playback and revoke permission mid-import. Check preview stops safely, earlier assignments survive and the user can reselect the folder. Test empty folders, unavailable codecs and insufficient space before committing.

## Release acceptance

For the same hashed Android candidate, collect independent QA, DSP, code review and UX reports plus human musical evaluation. Record pass, failure, skip and untested separately. Require actual Windows integration, Android routes, extended play, thermal and battery runs, assistive tasks, reverse playback and external MIDI checks. Never infer device results from offline success.

Block release for known data loss or corruption, reproducible crashes in supported workflows, stuck notes or uncontrolled audio, route failures requiring restart, critical memory-safety or security defects, or missed approved critical performance targets. Missing evidence leaves the gate open. No critical exception is allowed.

For a noncritical exception record evidence, user impact, available workaround or its absence, explicit owner approval and assigned follow-up tasks. Recheck affected evidence after candidate changes. The Coordinator consolidates reports. Only the owner authorizes release after gates close.
