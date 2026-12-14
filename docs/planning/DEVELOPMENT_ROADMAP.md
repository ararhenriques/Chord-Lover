# V2 development roadmap

Use the [specification](V2_PRODUCT_SPECIFICATION.md) for scope and [strategy](DEVELOPMENT_STRATEGY.md) for replacement and independent review. Workstream numbers retain their historical identities. [Traceability](REQUIREMENTS_TRACEABILITY.md) replaces the former audit and request tables. [Decision checkpoints](OPEN_DECISIONS.md) replace open ballots.

## Workstreams

| Stream | Priority and lead | Dependency and evidence for handoff |
|---|---|---|
| WS01 Development infrastructure | P0 Infrastructure | Start with pinned source. V2-I-01 through V2-I-04 establish isolated lanes, logs, binding and artifact provenance. Repeat on release candidate. |
| WS02 Audio reliability | P0 Audio platform | After baseline capture, prove ownership and admission, then supply V2-A-04 to WS03. Verify shutdown, recovery and recorder accounting with V2-F-02, V2-A-01, V2-004 and V2-T-03. Share accepted traces with WS03 and WS04. |
| WS03 Data integrity | P0 Storage | In parallel with WS02, prepare isolated storage fixtures and inject failures in dependency order under V2-F-01 and V2-F-03 through V2-F-06. Integrate V2-007 and V2-022 only after the M1 capture handoff. No legacy reader dependency. |
| WS04 Musical correctness | P1 Harmony | Prepare independent oracle early. Integrate V2-008 through V2-012, V2-023 and V2-025 on the reopened M1 timeline. Check arp timing separately from Pattern and exercise the pattern library. Compare live, replay and parsed exports. |
| WS05 Synthesis and DSP | P1 DSP | Start offline characterization in parallel. Route unsafe output immediately to WS02. Verify V2-D-01 through V2-D-05 and V2-014 through V2-015 before final listening. |
| WS06 UX and interaction | P2 UX | Prototype with fixtures early. Integrate V2-016 through V2-021, V2-024 and V2-028 only against stable state and musical rules. Verify on device. |
| WS07 Sound design | P3 Sound Design Specialist | Collect references early. Freeze batches only on measured WS05 primitives. Owner reviews V2-013 with matched examples. |
| WS08 Creative expansion | P4 Product owner | Review V2-026 and V2-039 after M4. Require separate scope, criteria and regression evidence for each selected change. |

## Before refactoring

WS01 establishes V2-I-01 and V2-I-02 isolation and provenance, then V2-I-03 integration capability. At M0 inventory all eight families with the relevant leads. Capture the affected baseline fixtures before M1 entry. For later changes, complete any outstanding cases before touching the corresponding subsystem. A shared change inherits every affected row, including indirect consumers. Adding a new dependency reopens this check.

| Family | Evidence on the unchanged build | Work that must wait | Repeat at integration |
|---|---|---|---|
| V2-P-01 | Native and adapter pitches for keys, banks, inversions and leading | Harmony, dispatch and adapter changes | WS04 M2 |
| V2-P-02 | Mirrored touch sequences, pad handoff, release, draft and modal state on Standard, Radial and Lover | Input routing, shared ownership and layout changes | WS06 M3 |
| V2-P-03 | Chord, Strum, arp and Pattern event order, swing, overlaps, Test/live gates, masked steps and user/factory library operations | Command producers, timing, pattern storage and editor changes | WS04 M2, WS06 M3 for grid input |
| V2-P-04 | Factory and user patch fields, rendered examples, resets, locks and history identity | Snapshot delivery, preset stores, editor and DSP changes | WS06 M3 edits, WS05 and WS07 M4 sound |
| V2-P-05 | Valid sample decodes, two-layer parameters, library flags and loop renders | Decoder, import, sample swaps and library changes | WS06 M3 |
| V2-P-06 | Click and gain traces, instrument PCM, stop and drop reports, initial state and timeline | Session, renderer, capture and finalization changes | WS02 M1, WS04 M2 |
| V2-P-07 | Take variants, advancing playback and highlights, fallback, rename, confirmed delete and parsed exports | Take storage, recovery, playback, player piano and export changes | WS03 M1, WS04 M2 |
| V2-P-08 | Settings recall, handedness, vibration, cap, burst rollback and native/fallback route traces | Preferences, voice limits, driver and lifecycle changes | WS02 M1, WS06 M3 |

Record the pinned build, fixture inputs, observed outputs, environment, classification and reviewer using the [strategy](DEVELOPMENT_STRATEGY.md#characterization-and-comparison). Compare immediately after each change as well as at the gates above. Missing required baseline evidence blocks the affected work. V2-003 performance measurements serve a separate purpose.

### M1 dependency order

1. After affected fixtures, WS02 establishes V2-A-01 session ownership and V2-F-02 atomic admission and safe release. Both precede V2-A-03, V2-A-04, new command producers and automation. Verify accepted patch delivery under V2-A-03 before binding capture snapshots.
2. Independently, WS03 validates V2-F-01 before V2-S-01 or broader decoding. Establish V2-A-05 stable identities and replacement safety before V2-F-03 through V2-F-06, destructive edits, retries or library redesign. Isolated store tests can use synthetic records.
3. WS02 and WS03 implement and compare the [M1 capture contract](V2_PRODUCT_SPECIFICATION.md#m1-capture-contract) against rendered traces using those ownership, admission, patch and identity guarantees. Demonstrate V2-A-04 in memory before integrating V2-007 and V2-022 with durable take writes and repair. Reopen and compare under V2-T-03 and V2-T-04. M1 exit requires the shared fixture to survive this round trip. M2 consumes that evidence without supplying any prerequisite for it.

## Milestone gates

Each gate inherits earlier checks. The allocation below schedules acceptance. The prerequisites above apply even when integration comes later. Where later functionality is involved, exercise the boundary with fixtures first and repeat on integration. No early gate depends on a later feature. A documented noncritical exception follows V2-027. Never waive a critical failure.

| Gate | Entry | Exit evidence | Safe parallel work |
|---|---|---|---|
| M0 Development readiness | Verified main, isolated fixtures and assigned independent reviewers | Reproduce native and compatible Linux checks, establish mapped Windows suites, pin tools and baseline artifact, review the fixture inventory and all M1 baselines, agree device protocol and evidence ownership. | Prepare fault cases and oracle independently. |
| M1 Reliable foundation | M0, baseline protocol and reviewed pre-change fixtures for every affected family | Capture v0.44.1 before provisional targets. Show safe decoding, all-or-none commands, panic, bounded callback work, route recovery, the V2-A-04 render-to-storage comparison, valid capture accounting, tested overload decision and durable writes. Record V2-026 risk review. | WS02 and WS03 merge through one accepted-event contract. DSP traces and design studies can proceed separately. |
| M2 Correct instrument | M1 and reopened timelines with snapshot identity | Resolve inversion and pitch tests, Add9, independent arp and Pattern phase, skips and gates, pattern maintenance and factory protection, articulation, offsets, both MIDI and both event modes. Compare oracle, accepted notes and independent parses. | DSP range sweeps and UI prototypes can use frozen fixtures. |
| M3 Redesigned experience | M2 and durable identity contracts | Device tests cover retained layouts without Halo, performance gestures, index reach with both thumbs occupied, toolbar trials, sample Active comprehension, audition, accessibility, history, confirmed default edits, lifecycle and sample workflow with validated codecs. | Measure effects and prepare listening batches independently. |
| M4 Sonic maturity | M3 and stable DSP candidates | Verify partials, headroom, voice transitions and tails, effects dispositions, measured critical targets and owner-approved core and experimental library. Record cutoff review. | Prepare release evidence and estimate optional candidates. |
| M5 Creative expansion (optional) | M4 and explicit owner selection | Reverify affected gates for selected items or record deferral and exclude unfinished work. | Prepare unchanged release checks. Retest changed artifacts. |
| M6 V2 release | M4 and owner scope freeze, plus verification of any included M5 work | Hashed candidate passes V2-027, independent QA, DSP, code and UX checks and human musical review. Owner records final decision. | Independent reviewers inspect the same candidate. |

M0 → M1 → M2 → M3 → M4 → M6 is sufficient. A selected M5 package inserts a branch after M4. Neither an empty package nor deferral blocks nomination. A new critical finding reopens the affected gate.

## Evidence allocation

- M0 · V2-001, V2-T-02, V2-I-01, V2-I-02, V2-I-03.
- M1 · V2-002, V2-003, V2-004, V2-005, V2-007, V2-022, V2-026, V2-029, V2-032, V2-F-01, V2-F-02, V2-F-03, V2-F-04, V2-F-05, V2-F-06, V2-F-10, V2-S-01, V2-S-02, V2-S-05, V2-A-01, V2-A-03, V2-A-04, V2-A-05, V2-D-05, V2-T-03, V2-T-04, V2-T-06.
- M2 · V2-008, V2-009, V2-010, V2-011, V2-012, V2-023, V2-025, V2-030, V2-P-01, V2-P-03, V2-P-06, V2-P-07, V2-F-09, V2-S-03, V2-A-02, V2-D-04, V2-T-05, V2-T-07.
- M3 · V2-016, V2-017, V2-018, V2-019, V2-020, V2-021, V2-024, V2-028, V2-031, V2-034, V2-P-02, V2-P-05, V2-P-08, V2-F-07, V2-F-08, V2-S-04, V2-U-01, V2-U-02, V2-U-03, V2-U-04, V2-T-01.
- M4 · V2-006, V2-013, V2-014, V2-015, V2-035, V2-P-04, V2-F-11, V2-D-01, V2-D-02, V2-D-03.
- M6 · V2-027, V2-I-04.

V2-A-04 is allocated once at M1. Complete its integrated timing, replay and export comparisons in M2. V2-033 is a separate post-M4 investigation. Retaining +6 dB satisfies the ceiling rule without an increase or a release delay.

For cross-cutting work, serialize edits to the main scene controller, shared schemas and command contracts. Assign one integrator per boundary. Keep profiles, temporary directories and import roots private. Each handoff records candidate, environment, expected and actual result, negative controls, skipped evidence, open decisions and reviewer. Carry unresolved issues forward with a named owner. Use the strategy risk register and retain regression fixtures for repeat failures.

## Prior supporting controls

These are acceptance cases for existing IDs. IR-14 records the retired policy.

| Prior ID | Acceptance case | Current control |
|---|---|---|
| IR-01 | Every asynchronous or fallible operation exposes requested, accepted, completed, and durable outcomes as applicable. | V2-032 |
| IR-02 | File replacement is staged, validated, and recoverable; prior valid data survives failure. | V2-F-03 |
| IR-03 | Dirty/unsaved state, retry, and recovery remain visible through navigation and restart where possible. | V2-019 |
| IR-04 | Long or external operations support cancellation, safe cleanup, and progress where user waiting is material. | V2-032 |
| IR-05 | Empty, missing, unsupported, permission-denied, resource-exhausted, and invalid-input states have explicit non-destructive outcomes. | V2-032 |
| IR-06 | Distinguish Save from Save As, rename, cancellation and confirmed replacement. Explain any revert or copy action offered. | V2-019 |
| IR-07 | Undo/redo has an approved scope, gesture granularity, identity, redo-branch rule, and bounded history. | V2-018 |
| IR-08 | Destructive actions confirm scope, preserve shared references, and report survivors after partial failure. | V2-F-06 |
| IR-09 | Request access explicitly, check persistence where supported, recover revoked grants and hide private paths. | V2-024 |
| IR-10 | Resource limits for import size/duration, storage, voices, callback work, and supported rates are truthful and tested rather than guessed. | V2-D-05 |
| IR-11 | Keyboard, focus, cutouts, orientation, screen size, accessible names/values, non-color feedback, and gesture alternatives are covered. | V2-021 |
| IR-12 | Audio lifecycle transitions define owner, cancellation, stale-note cleanup, capture outcome, visible recovery, and subsequent live play. | V2-004 |
| IR-13 | Parameter automation/update coalescing preserves event order, final value, detailed fields, and requested/accepted synchronization. | V2-A-03 |
| IR-14 | Mandatory read-old migration superseded by OD-002. Verify untouched originals. | V2-042 |
| IR-15 | Every fixed defect adds a regression, every candidate records provenance, and every unavailable gate remains explicitly pending. | V2-I-02 |

## Verification and acceptance matrix

| Evidence lane | Required workstreams | Cannot establish |
|---|---|---|
| Cloud/native automation | WS01 to WS05 | Android route behavior, real touch latency, speaker/headphone sound, haptics, keyboard/insets. |
| Native C++ tests | WS02 to WS05 | Godot state, actual binding delivery, device driver recovery. |
| Offline render/signal analysis | WS02, WS04, WS05, WS07 | Real-time deadline success or subjective approval by itself. |
| Windows Godot integration | WS01 to WS06 | Android AAudio behavior, physical multi-touch, thermal/route matrix. |
| Android hardware | WS02, WS03, WS06, M6 | Broad device compatibility beyond tested devices. |
| Human listening | WS05, WS07, M4/M6 | Data durability or performance correctness by itself. |
| Human UX acceptance | WS06, WS08, M3/M6 and M5 if selected | Technical audio correctness by itself. |
