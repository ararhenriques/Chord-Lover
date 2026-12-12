# 09 · Proposed requirements for the next Chord Lover release

**For owner review only.** V2 names a planning horizon. These candidates neither authorize implementation nor presume a rewrite. Each ID denotes one independently reviewable outcome. References use the [original report key and evidence review](08_REBUILD_ASSESSMENT.md). Section references cover existing behavior without a dedicated defect ID. N1 and N2 are additional review questions. The [inventory](07_REUSABLE_COMPONENTS.md) locates each implementation.

First priority goes to safe reads, reliable release, durable data and credible test evidence. Preserve fixtures before altering behavior. Where policy is open, record the current result and wait for the relevant human decision before setting a new expected value.

## Existing functionality to preserve

|ID|Candidate acceptance evidence|Basis|
|---|---|---|
|P-01|Compare native and adapter notes for twelve tonics, major/natural minor, seven degrees, three color banks plus Base, octave selection, minimum note counts, tonic-relative leading and explicit inversion priority.|ARCH-01 FEAT-09, 02 §3|
|P-02|Replay Standard, Radial, Lover and Halo gestures mirrored both ways. Acquire before release, sustain gaps, release on final lift, resume single-chord priority, morph/retarget, and cancel or commit inversion drafts.|UX-07 UX-09, 04 §4|
|P-03|Retain Chord, Strum, Arp and Pattern. Compare offsets, string counts, polyphony, direction, swing, Waterfall, octave span, four factory patterns, Test and masked odd steps across resolution changes.|FEAT-03 FEAT-04 FEAT-11|
|P-04|Round-trip 15 factories and custom patches including oscillator/model, amplitude and filter envelopes, two LFOs, sync, macros, EQ, dynamics, modulation, distortion, delay, reverb and width. Preserve scoped resets, Craft/Chaos locks and redo branching.|CODE-06 UX-06, 02 §3|
|P-05|Recall two sample layers with root detection, pitch, trim, velocity, reverse, one-shot and loop modes. Verify library search, favorite and Craft eligibility.|CODE-05 DSP-05 DSP-07|
|P-06|Verify 40–300 BPM, accent cycle, unity reset, master gain and instrument-only stereo capture. Exercise ten-minute stop, frame-drop warning and schema 3 initial state plus timeline.|ARCH-02 DSP-09 QA-09|
|P-07|Load current, moved, repaired, zero-time, orphan audio and event-only takes. Prefer playable WAV, rebuild highlights on late entry, clear on stop and restore live settings. Retain rename, confirmed deletion, WAV and format 0 MIDI export.|ARCH-02 FEAT-02 FEAT-08 CODE-10 QA-06|
|P-08|Exercise handedness, vibration off/on, layout and settings migration, 8–64 voices, burst selection with rollback, native exclusive/shared startup and fallback through the Godot adapter.|FEAT-13 FEAT-14 FEAT-15, 02 §3|

## Confirmed defects to resolve

These are code paths or probe observations. Incidence in ordinary phone use remains unknown.

|ID|Candidate acceptance evidence|Basis|
|---|---|---|
|F-01|Reject inconsistent WAV frame layouts and incomplete reads before decoding. Retain valid padded chunks, 1–8 channels, supported integer PCM and float32 downmix within approved bounds.|CODE-01 CODE-05|
|F-02|At each remaining capacity from 0 through 12 and through ring wrap, accept a whole gesture or none. Panic must silence active and delayed notes after defined tails even when full. A rejected change must leave prior pad, patch and sample state recoverable and accurately reported.|ARCH-03 ARCH-04 DSP-01 CODE-02 QA-03|
|F-03|Distinguish successful WAV, timeline and rename outcomes. Failed open, write or finalization must preserve prior valid data and retryable edits. Confirm displayed success by reopening in a new process.|FEAT-01 UX-02 CODE-03 QA-01|
|F-04|Apply the same durable-state check to preferences, patterns, sound presets and sample index. Inject denial and short writes and verify the selected state is clearly marked if unsaved.|ARCH-08 FEAT-06 UX-02|
|F-05|Offer WAV only for readable audio and MIDI only for exportable notes. Verify output content and report cancellation or failure for the actual format. Reject a tempo-only success and protect source data.|FEAT-02 FEAT-10 UX-03 QA-07|
|F-06|Reconcile audio and metadata after partial deletion. Verify shared references survive, stale entries are refreshed and the user knows what remains.|UX-10 CODE-10|
|F-07|Prevent a completed BPM edit from also toggling the click. Verify both directions around each threshold and continued motion after hold.|UX-04|
|F-08|Keep undo snapshots associated with the correct preset. Reproduce A edit → select B → Undo and verify name, patch and save destination agree.|UX-06 UX-01|
|F-09|Use one approved gate rule across Pattern Test and live playback. Compare requested onset and release times at both resolutions including 120 BPM sixteenths.|FEAT-04 ARCH-05|
|F-10|Report actual negotiated rates and elapsed frames in fallback playback. Check one second at 44.1 and 48 kHz and avoid unsupported extended labels without bindings.|DSP-10 FEAT-13|
|F-11|Resolve missing noninteger components and gain discontinuity against D-01 and D-02. Respect supported delay and pitch ranges under D-03.|DSP-02 DSP-03 DSP-06|

## Missing supporting functionality

|ID|Candidate acceptance evidence|Basis|
|---|---|---|
|S-01|Stage bounded imports under unique identities. Two equal sanitized names in a second, oversized input and failed decode must leave earlier references usable. Show missing files and recovery actions.|FEAT-07 CODE-05 UX-02|
|S-02|Validate nested settings, pattern steps and recovered siblings before reuse. Retain original PCM. Exercise interrupted repair, version changes, edited factory drafts, short patterns and repeated multiword saves.|CODE-10 FEAT-11 FEAT-15|
|S-03|Identify fallback playback and disclose fidelity limits. Compare recorded notes, tempo, cut, retrigger, offsets and Waterfall across audio, events and MIDI under H-03. Include a chord held across REC.|FEAT-03 FEAT-08 ARCH-02, N1|
|S-04|Document actual library-first capture, bank mappings, supported file variants and MIDI export scope. Separate preview-only screens from shipping instructions.|FEAT-12 FEAT-13 CODE-09|
|S-05|Provide a visible recovery outcome after disconnect, exhausted retries or interruption. Verify no stale notes, duplicate callbacks or ambiguous capture status.|FEAT-14 DSP-11 QA-09|

## Architectural requirements

These are proposed design constraints. Equivalent designs may satisfy the same tests.

|ID|Candidate acceptance evidence|Basis|
|---|---|---|
|A-01|Keep a host-independent renderer and harmony API. Document one serialized producer and one active render consumer, callback shutdown and rate-change ownership. Trace every route handover.|ARCH-01 ARCH-07 DSP-11|
|A-02|Separate performance dispatch, audio session, take storage and patch conversion behind testable interfaces. Keep scene composition in one place. Demonstrate fixture parity after each extraction.|ARCH-06 CODE-07|
|A-03|Validate complete patch snapshots and preserve detailed compressor, phaser and flanger fields. Compare old and current binding capabilities and command counts. Expose admission separately from requests.|ARCH-04 CODE-06 QA-03|
|A-04|Define authoritative time and accepted-event semantics for click, arp, pattern, capture and replay. Reconcile dropped frames and late steps under H-02 and H-03 before replacing scheduling.|ARCH-05 DSP-09 FEAT-05|
|A-05|Separate stable asset IDs from display names, version migrations and deletion policy. A failed replacement or upgrade must leave a readable prior version.|ARCH-08 FEAT-07 FEAT-11 FEAT-15 UX-10|

## DSP requirements

|ID|Candidate acceptance evidence|Basis|
|---|---|---|
|D-01|Measure expected partial ratios and DC for G4 Tonewheel including 196/392/588 Hz. Review detuned mallet, hammer and electric piano spectra and matched-level listening examples before approving timbre changes.|DSP-03|
|D-02|Compare mute, gain, patch, sample and cap transitions against unchanged renders. Bound adjacent steps under H-04. Verify finite output, ceiling, release residual, click exclusion and hot monitor/file differences.|DSP-02 DSP-05 DSP-08 ARCH-02, N2|
|D-03|For supported rates, verify delay impulse positions and low string pitch or expose accurate limits. Sweep upper voicings, harmonic alias energy, reverse loops and fractional loop endpoints.|DSP-06 DSP-07 FEAT-09|
|D-04|Test shared holds, theft, reacquisition and delayed cancellation. Releasing a displaced owner must not end another pad's new note. Compare audible priorities under H-04.|DSP-08 DSP-01|
|D-05|Measure p99.9 and maximum callback time against actual buffer duration, allocations/frees, underruns and touch latency during dense attacks, patch floods, sample swaps, FX and capture. Keep blocking storage and reclamation off the render path.|ARCH-11 ARCH-12 DSP-04 DSP-05|

## UX requirements

|ID|Candidate acceptance evidence|Basis|
|---|---|---|
|U-01|Show resolved preset name and collision outcome before replacement. Distinguish working edits, reset scope, saved copies and retryable drafts through restart.|UX-01 UX-02 UX-06|
|U-02|Preserve two-hand FX audition. Verify allowed targets, active slider capture, cancel, focus loss and restoration of input filters with real second-touch events.|UX-05 UX-11 ARCH-10|
|U-03|Keep each grid stroke independent or explicitly single-owner. Demonstrate remaining-finger wheel behavior and modal cancellation under H-05.|UX-07 UX-04|
|U-04|Evaluate unaided first play, library discovery, key swipe, metronome, reset and export with musicians. Check mirrored grips, landscape cutouts, keyboard, focus, readable selected states and non-haptic feedback on compact and wide devices.|UX-08 UX-09 FEAT-12|

## Testing and reliability requirements

|ID|Candidate acceptance evidence|Basis|
|---|---|---|
|T-01|Separate tween completion and final alpha from elapsed-time responsiveness. Log frame deltas, active state and input filters. Repeat at default and controlled processing rates with a bounded timeout. Preserve independent device usability checks.|ARCH-10 UX-11 UX-05, 08 investigation|
|T-02|Use frame-indexed deterministic fixtures at 44.1/48/96/192 kHz and 64/128/257 frames where supported. Verify full PCM reads, 240,000 demo frames, per-channel energy, pitch, ADSR, spectral and silence tolerances. Independently exercise the recorder writer.|QA-04 DSP-03 DSP-06|
|T-03|Stress queue rejection, rapid stop, ring wrap and slow storage. Compare accepted, dropped and finalized frames. Force publication between empty and stop checks. Measure stop time and visual drift. Include corrupt data and failed replacement followed by restart.|CODE-04 DSP-09 QA-01 QA-03|
|T-04|Require fresh sound after silence for morph and strum. Poll multiple advancing WAV positions with synchronized highlights, late entry, natural end, stop and replay. Verify audible event fallback, legacy audio-only progress and subsequent live notes.|QA-06 QA-07 ARCH-02 FEAT-14|
|T-05|Independently parse MIDI track lengths, tempo, ticks, velocity, note pairs and end marker. Dispatch viewport drag over Delete without activation and verify actual installed icon rendering.|QA-07 FEAT-03 UX-10, 06 §6|
|T-06|Exercise ten-minute capture, repeated route changes, thermal soak, background and resume on target hardware. Record drops, latency, memory growth and interruption outcome against H-01.|QA-09 DSP-04 DSP-11|
|T-07|Exercise harmony count bounds under compiler diagnostics and sanitizers. Classify DSP-12 only after verifying the 12-entry invariant.|DSP-12 FEAT-09|

## Infrastructure requirements

|ID|Candidate acceptance evidence|Basis|
|---|---|---|
|I-01|Give each process private writable project/import state, working directory, OS temporary root and Godot profile. Confirm resolved paths before cleanup. Keep fixtures out of real profiles. Serialize suites wherever isolation cannot be proved.|QA-05, 08 concurrency review|
|I-02|Record exact candidate SHA or disposable snapshot, pinned binding/tool revisions and per-suite logs. Distinguish pass, fail and skip. Reject unexpected engine errors. Run native Debug/Release, sanitizer lanes and fast UI checks.|CODE-08 QA-02 QA-08|
|I-03|Provide a mapped Windows x64 Godot 4.7 runner with processing mixer, registered extension and all five Godot suites. Keep the Linux partial lane explicit. Follow AGENTS.md for recording-related handoffs and connected Android checks.|ARCH-09 QA-02 QA-06|
|I-04|Build and hash the actual arm64 release APK. Verify version/changelog, clean install and upgrade with legacy assets on lower-end and current devices. Retain OS, route, traces and failing artifacts. Missing mandatory integration evidence leaves release readiness open.|QA-08 QA-09 FEAT-14|

## Optional future improvements

|ID|Candidate and decision trigger|Basis|
|---|---|---|
|O-01|Consider pause, seek and scrub if timed review of long takes shows navigation friction. Require reconstruction of held visual state after seek.|FEAT-08, 02 §6|
|O-02|Consider preset maintenance, sample usage inspection and a workspace reset separate from library deletion if owner research supports them.|UX-01 FEAT-06, 02 §6|
|O-03|Evaluate a sample-clock scheduler only if measured phase misses H-02 after local correction. Consider Linux extension packaging if it materially improves the supported matrix.|ARCH-05 ARCH-09 FEAT-05|
|O-04|Consider mixer overview, routing, additional scales or MIDI input only against a named musical task. Retire dormant handlers only after dynamic reference, preview and export checks.|UX-08 CODE-09 FEAT-12, 04 §10|

## Decisions requiring human approval

|ID|Decision and evidence the owner should review|Basis|
|---|---|---|
|H-01|Select supported devices, rates, routes, memory, latency, callback and drift budgets, legacy versions and Linux role using device traces and a migration corpus.|ARCH-09 ARCH-12 QA-09 CODE-08|
|H-02|Choose gate length, missed-step behavior, fixed or variable bars, high-register interval policy and add9 naming after playing matched examples.|FEAT-04 FEAT-05 FEAT-09 FEAT-11|
|H-03|Choose attempted versus accepted timeline, held-at-start behavior, sketch versus transcription, original versus current patch, partial-save retry, drop/gap and interruption policy. Compare all take variants.|FEAT-01 FEAT-03 FEAT-08 DSP-09 DSP-11|
|H-04|Approve matched-level tone, click protection, gain response, release/steal priorities, acceptable artifacts and supported delay/low-note limits after listening on headphones and phone speakers.|DSP-02 DSP-03 DSP-06 DSP-07 DSP-08|
|H-05|Choose remaining-finger priority, off-pad sustain, audition targets, undo scope, overwrite and upgrade policy, workspace recall and library entry using observed musician tasks.|UX-01 UX-05 UX-06 UX-07 UX-08 FEAT-15|

## Dependencies

I-01 and I-02 underpin repeatable comparisons. Establish P-01 through P-08 and I-03 before changing shared behavior. F-01 precedes S-01. A-05 supports F-03 through F-06. A-01 and F-02 precede A-03 and A-04. H-02 and H-03 guide F-09 and S-03. T-01 can proceed separately from U-02. Device acceptance combines H-01, H-04, D-05, T-04, T-06 and I-04. Optional work carries no release commitment.
