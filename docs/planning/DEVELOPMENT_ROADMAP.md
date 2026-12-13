# Chord Lover development roadmap

## Purpose and authority

This roadmap translates the unified findings into dependency gates and traceable requirements. Its source is commit 08600b6bb0cc13b77af4dd708dd312d01536c7f8.

The eight workstreams, seven milestones, architectural approach, and nine development principles are binding owner decisions. Execution order, milestone placement within the approved milestone set, and verification details are reconciliation recommendations. Milestones are gates, not strictly sequential phases: work may proceed concurrently when its dependencies and evidence gates are satisfied.

Disposition terms:

- Retained: the original outcome remains required.
- Merged: the outcome remains required inside a broader reconciled requirement.
- Superseded: a later owner outcome or clearer requirement replaces part or all of the original wording.
- Deferred: valid scope intentionally assigned to a later milestone or evidence trigger.
- Pending owner decision: characterization may proceed, but behavior cannot be finalized.
- Rejected: excluded with justification. No original audit/09 requirement or FR request is rejected in this reconciliation; speculative implementation suggestions remain non-binding.

## Approved workstreams

| ID | Priority | Objective | Scope and exclusions | Primary findings and source requirements |
|---|---|---|---|---|
| WS-01 Infrastructure and agent coordination | P0 | Make candidate identity, tests, environments, ownership, and independent review trustworthy. | Includes isolated Cloud/native lanes, Windows Godot integration, Android artifact/device evidence, provenance, compatibility corpus, review ownership, and regression rules. Excludes claiming Cloud as Android performance evidence. | UF-037 to UF-039; I-01 to I-04; T-01, T-02, T-05; QA and AGENTS.md gates. |
| WS-02 Audio reliability | P0 | Guarantee coherent commands, recoverable note state, stable transitions, explicit lifecycle, and measurable real-time behavior. | Includes queue admission, panic, session ownership, route/focus recovery, callback instrumentation, recorder reconciliation, and gain transitions. Excludes creative timbre approval and arbitrary numerical targets before device evidence. | UF-005, UF-006, UF-008, UF-017 to UF-019, UF-021, UF-023, UF-027, UF-041; F-02, F-10, S-05, A-01, D-02, D-05, T-03, T-04, T-06. |
| WS-03 Data integrity | P0 | Keep saved work safe, truthful, compatible, and recoverable. | Includes decoder safety, staged import, durable writes, stable IDs, migrations, delete reconciliation, export eligibility, and retry. Excludes new cloud storage and speculative library services. | UF-004, UF-009 to UF-013, UF-027 to UF-029, UF-040; F-01, F-03 to F-06, S-01 to S-04, A-05, T-03, T-05. |
| WS-04 Musical correctness | P1 | Establish objective harmony, inversion, register, event, timing, and MIDI correctness. | Includes oracle, adapter parity, accepted-event semantics, pattern timing, upper-range policy, inversion reproduction, voice ownership, and MIDI comparison. Excludes new scales or musical behaviors without approval. | UF-014 to UF-016, UF-018, UF-026, UF-040; P-01, P-03, F-09, A-04, D-03, D-04, S-03, T-05, T-07. |
| WS-05 Synthesis and DSP | P1 | Correct demonstrated DSP defects and objectively characterize sound-generation/effects behavior. | Includes fractional partials, transition ramps, spectra, alias/loop/range checks, effect analysis, and DSP fixtures. Excludes creative preset approval and broad engine replacement. | UF-020 to UF-024, UF-041; F-11, D-01 to D-05, T-02. |
| WS-06 UX and interface | P2 | Redesign workflows while preserving first-play performance and data compatibility. | Includes gestures, audition, accessibility, top bar, preset/sample workflows, sequencer presentation, undo/redo, Halo migration, error/empty states, and keyboard/focus. Excludes sonic identity and speculative mixer/teaching modes. | UF-015, UF-030 to UF-036; U-01 to U-04; F-07, F-08; FR-011 to FR-014, FR-017 to FR-023, FR-025, FR-027, FR-029 to FR-038, FR-040 to FR-050. |
| WS-07 Sound design | P3 | Build an approved, curated, reliable sonic identity through a dedicated specialist and human listening. | Includes realistic and inventive presets, compressor/reverb content, noise sources, and versioned listening feedback. Excludes changing DSP primitives to hide correctness defects. | UF-024 to UF-026; FR-005 to FR-009, FR-015, FR-021, FR-026. |
| WS-08 Creative expansion | P4 | Add selected creative capabilities only after reliability, correctness, and redesigned workflows are stable. | Includes experimental/custom wheels, programmed color sequences, skins/themes, and any approved later expansion. Excludes automatic inclusion of optional audit ideas such as looper, drums, extra scales, or MIDI input. | FR-001 to FR-003, FR-039 and owner-selected M5 scope. |

## Workstream dependencies and critical path

The critical path is:

1. WS-01 candidate identity, isolation, compatibility corpus, and supported integration route.
2. WS-03 decoder safety and durable-state infrastructure in parallel with WS-02 command admission and lifecycle observability.
3. WS-02 reliable release, route recovery, and callback evidence plus WS-03 verified restart/migration.
4. WS-04 objective harmony/timing/event contracts and WS-05 focused DSP corrections.
5. WS-06 workflow redesign against stable IDs, accepted events, and reliable lifecycle.
6. WS-07 curated sound work on stable DSP behavior.
7. WS-08 selected expansion.
8. M6 cross-platform release qualification.

Foundational dependency rules:

- I-01 and I-02 precede trust in every automated comparison.
- Characterization for P-01 through P-08 precedes behavior-changing refactors in the corresponding subsystem.
- F-01 precedes S-01 and broader import formats.
- A-01 and F-02 precede A-03, A-04, new command producers, and automation.
- A-05 precedes durable retries, destructive library changes, and the full preset/sample redesign.
- H-02/H-03 equivalents in OPEN_DECISIONS.md guide F-09, S-03, MIDI, capture, and late-step behavior.
- Stable DSP and audio reliability precede production preset approval and any master-gain increase.
- Halo can be removed only after a read-old migration and fallback decision.

## Workstream execution and acceptance

### WS-01 Infrastructure and agent coordination

Proposed order:

1. Record candidate SHA/tool/dependency identity and establish private TMP, Godot profile, import cache, and user data per process.
2. Preserve a versioned compatibility corpus and current event/audio traces.
3. Strengthen native negative controls and output parsers.
4. Provision the mapped Windows integration lane and define Android build/device handoff.
5. Establish change ownership: one Main/binding integrator, focused subsystem implementers, independent reviewers.

Acceptance:

- Clean and dirty candidate behavior is explicit; agents test the intended snapshot.
- Native Debug/Release and sanitizer results are separated from Godot and device results.
- All skips are visible and cannot count as passes.
- Five Godot suites run on a supported mapped extension; recording-related changes follow AGENTS.md.
- Actual APK hash, source SHA, device, OS, route, and result are retained for release candidates.

Capabilities: infrastructure/build engineer, test architect, Windows Godot operator, Android release/device operator, independent reviewer.

Human checkpoint: approve supported platform/device roles and any release-evidence waiver policy before M0 exit.

### WS-02 Audio reliability

Proposed order:

1. Add queue, accepted-state, callback, xrun, route, and recorder observability without changing behavior.
2. Repair atomic gesture admission and independent panic/release.
3. Reconcile patch/sample acceptance and coalesce only safe continuous updates.
4. Ramp gain and disruptive changes; keep sample retirement off the callback.
5. Introduce explicit audio-session state and route/focus recovery.
6. Force recorder shutdown/slow-storage cases and reconcile frames.
7. Measure real device load and route transitions.

Acceptance:

- Every rejected gesture changes neither ownership nor audible state; panic reaches silence after defined tails even when ordinary capacity is exhausted.
- Exactly one render consumer owns each lifecycle state.
- Earbud connect/disconnect, focus, background/resume, WAV playback handover, and buffer/rate change recover or present an explicit safe failure without restart.
- Callback p99.9/max, xruns, allocations, and touch-to-output are recorded against owner-approved device budgets.
- No claim of Android performance is based solely on host or Cloud results.

Capabilities: real-time C++/DSP engineer, Android audio engineer, Godot integration engineer, device QA, independent audio reviewer.

Human checkpoint: approve performance budgets, interruption behavior, overload recording policy, and audible transition/tail behavior by M1/M2 as listed in OPEN_DECISIONS.md.

### WS-03 Data integrity

Proposed order:

1. Fix decoder frame validation.
2. Create reusable staged-write and durable-result infrastructure.
3. Apply it to takes/rename, settings, patterns, presets, and sample index.
4. Introduce stable identities and staged sample import.
5. Reconcile partial deletion/repair and export eligibility.
6. Run migrations and failure injection against the compatibility corpus.

Acceptance:

- Failed open, short write, interrupted finalization, duplicate import, and failed decode preserve the prior readable version and retryable work.
- Displayed success is confirmed after a new process opens the data.
- WAV and MIDI actions are enabled only for usable content; completed output is parsed and source data remains intact.
- Halo and all supported legacy assets migrate without destructive overwrite.
- Permissions, cancellation, empty states, invalid inputs, resource limits, and recovery are explicit.

Capabilities: data/reliability engineer, Godot storage engineer, file-format tester, migration reviewer, security/permissions reviewer for new external folders.

Human checkpoint: approve compatibility window, partial-save/retry behavior, fallback fidelity, and sample-folder/format scope before their gates.

### WS-04 Musical correctness

Proposed order:

1. Build the independent harmony oracle and capture current accepted-event traces.
2. Reproduce HE-001 and upper-register/arp cases.
3. Resolve ownership/steal correctness and whole-voicing range behavior.
4. Unify approved pattern gate and actual-rate reporting; measure phase before scheduler replacement.
5. Compare live, replay, player piano, and parsed MIDI under the approved timeline/fidelity policy.

Acceptance:

- Core and adapter agree for the approved harmony matrix.
- Inversions, voice leading, range, and spans satisfy the approved musical policy without collapsed unintended intervals.
- Pattern/arp timing remains phase-correct within an approved tolerance and follows the chosen late-step behavior.
- Shared holds, theft, reacquisition, and release cannot end another owner's new note.
- MIDI/event fallback differences are intentional, documented, and tested.

Capabilities: music-theory test designer, native harmony engineer, timing engineer, MIDI parser/test engineer, musician reviewer.

Human checkpoint: approve register, gate/late-step, add9, common-tone/glide/steal, timeline, and MIDI policies.

### WS-05 Synthesis and DSP

Proposed order:

1. Create frame-indexed audio fixtures and signal metrics.
2. Replace only the fractional phase unit and verify partials/DC.
3. Verify and ramp transition boundaries.
4. Characterize sample loops, aliasing, rate-dependent ranges, and effects modulation.
5. Reproduce each HE artifact separately and map it to demonstrated mechanisms.

Acceptance:

- Fixed-seed renders remain finite, bounded, and deterministic within approved tolerances across supported rates/block sizes.
- Expected modeled partials exist with approved level/DC; unrelated models remain compatible or changes are approved.
- Gain, patch, sample, cap, and preset transitions satisfy an approved discontinuity/listening gate.
- Effects bypass, dry/wet, modulation, and tails match documented behavior.
- Objective tests and subjective listening are both complete for audible changes.

Capabilities: DSP engineer, audio signal-analysis engineer, native test engineer, Sound Design Specialist for listening, owner listener.

Human checkpoint: approve sonic differences, artifact tolerances, effect intent, and supported rate/range limits.

### WS-06 UX and interface

Proposed order:

1. Characterize existing gestures and define ownership/cancellation.
2. Establish stable data IDs and durable workflow states with WS-03.
3. Fix redo/history identity, BPM double action, keyboard/focus, and audition routing.
4. Redesign preset and sample workflows with Save/Save As/overwrite/recovery.
5. Redesign top bar, sequencer presentation, Craft/Chaos selection, reach, and accessibility.
6. Remove Halo after migration and fallback approval.

Acceptance:

- Standard, Radial, and Lover retain approved touch semantics in both grips.
- No second-touch audition action reaches unapproved transport/harmony controls.
- Save, Save As, overwrite, rename, delete, undo/redo, dirty state, cancellation, partial failure, and restart outcomes are unambiguous.
- Sample import never breaks layout and supports long names/paths, missing files, keyboard, empty/error states, and compact screens.
- Accessibility exposes focus, names, values, selected states, non-color feedback, and safe touch sizes.
- Human users complete first play and key workflows without instruction at approved rates.

Capabilities: product/UX engineer, Godot UI engineer, accessibility specialist, mobile usability researcher, data engineer, human test facilitator.

Human checkpoint: approve gesture semantics, undo scope, preset workflow, sample workflow, Halo fallback, accessibility targets, and visual direction.

### WS-07 Sound design

Proposed order:

1. Approve reference set and listening method.
2. Create small batches of reliable realistic and inventive presets.
3. Review on headphones and phone speaker at matched level.
4. Version approved presets and preserve user edits on updates.

Acceptance:

- Each preset passes technical range/load checks and owner listening.
- Creative feedback, device/route, source commit, and patch version are recorded.
- Guitar/piano and inventive targets are addressed without copying protected assets or masking DSP defects.

Capabilities: dedicated Sound Design Specialist, DSP support, musician/owner listener, preset compatibility reviewer.

Human checkpoint: approve every production preset batch and the release sonic identity.

### WS-08 Creative expansion

Proposed order: choose the M5 package only after M4 evidence. Prototype behind stable color/preset interfaces, preserve first-play simplicity, and verify migration and performance.

Acceptance: each expansion has a named musical task, owner-approved interaction, independent regression evidence, and no degradation of M1-M4 gates.

Capabilities: product designer, music interaction engineer, Godot UI engineer, sound designer, human evaluator.

Human checkpoint: scope selection and final creative acceptance are mandatory.

## Approved milestones and gates

| Milestone | Entry criteria | Exit criteria and acceptance gate | Parallel work allowed |
|---|---|---|---|
| M0 Development readiness | Reconciliation documents reviewed; source and branch recorded. | Isolated candidate test environments; compatibility corpus; current characterization traces; supported Windows integration plan; Android handoff; ownership/review rules; open decisions assigned; no hidden skips. | Decoder tests, queue instrumentation, harmony oracle, migration fixtures, and UX characterization can proceed independently. |
| M1 Reliable foundation | M0 exit; P0 behavior changes have baseline fixtures. | Unsafe decode closed; gesture admission/release coherent; requested/accepted/durable states truthful; recording and libraries survive injected failures; export eligibility correct; route recovery verified on approved Android routes; candidate provenance repeatable. | WS-02 and WS-03 proceed in parallel behind separate interfaces; WS-04 oracle and WS-05 fixtures continue. |
| M2 Correct instrument | M1 contracts stable; required musical/audio decisions resolved. | Harmony/inversion/range oracle passes; timing policy passes; voice ownership is correct; demonstrated DSP defects resolved; owner-observed critical artifacts reproduced and closed or explicitly accepted; objective plus listening verification complete. | UX prototypes may continue without committing behavior that depends on open M2 decisions. Sound-design experiments may be non-release exploratory. |
| M3 Redesigned experience | Stable IDs, persistence, lifecycle, and musical contracts; UX decisions resolved. | Preset/sample/Craft/top-bar/sequencer workflows accepted; undo/redo correct; Halo migration complete; accessibility and device keyboard/insets pass; preserved performance gestures remain compatible. | Independent UX surfaces and docs can proceed concurrently with one Main integrator. |
| M4 Sonic maturity | M2 DSP stability and M3 sound-design workflow available; reference set approved. | Curated preset set approved by the owner on target routes; effects and transitions meet objective and subjective gates; user edits survive factory updates. | Preset batches can proceed in parallel after shared DSP baselines freeze. |
| M5 Creative expansion | M1-M4 gates remain green; M5 scope explicitly selected. | Selected creative features meet named musical tasks, compatibility, performance, UX, and human acceptance without reopening reliability defects. | Separate prototypes behind stable interfaces. |
| M6 V2 release | Required prior gates green; release scope frozen; no blocking open decisions. | Actual arm64 release artifact built and hashed; clean install and upgrade corpus pass; Windows and Android gates pass; route/background/record/export/live-return pass; device performance and subjective listening/UX acceptance recorded; no unresolved data loss, crash, stuck-note, route-loss, or critical regression. | Documentation, release evidence, and final device matrix can proceed alongside final verification, not feature work. |

## Opportunities for parallel development

- After M0 fixtures exist, decoder/import safety (WS-03), queue admission (WS-02), harmony oracle (WS-04), and DSP reference fixtures (WS-05) are independent.
- Persistence stores can be refactored in separate modules, but one migration reviewer owns shared IDs and commit semantics.
- Native DSP algorithms and Godot UX prototypes can proceed concurrently when interfaces and current traces are frozen.
- Sound Design Specialist can explore non-release presets during M2, but approval waits for stable DSP and audio.
- Infrastructure and test-strength work continues across every milestone.
- Work touching Main, the binding, or shared patch keys requires one integrator and serialized merges even when implementation agents work in parallel elsewhere.

## Reconciled audit/09 requirement register

### Existing functionality to preserve

| ID | Disposition | Workstream / milestone | Reconciliation |
|---|---|---|---|
| P-01 | Retained | WS-04 / M2 | Harmony oracle and adapter parity; current behavior preserved until an owner decision changes a musical policy. |
| P-02 | Superseded in part | WS-06 / M3 | Preserve Standard, Radial, Lover and shared gestures. Halo playability is characterized only for migration, then FR-031 removes it with an approved fallback. |
| P-03 | Retained | WS-04, WS-06 / M2-M3 | Preserve all four modes and pattern data; timing and presentation may change only under approved policies. |
| P-04 | Retained | WS-05, WS-06 / M2-M3 | Preserve patch/effect coverage and scoped reset. Redo branching remains intended behavior and must be repaired/defined. |
| P-05 | Merged | WS-03, WS-06 / M1-M3 | Preserve two-layer data and sample capabilities. Search/favorite presentation may be superseded by FR-033/046/048, but data remains migratable. |
| P-06 | Retained | WS-02, WS-03 / M1 | Preserve tempo, gain, capture tap order, ten-minute stop, drops, and schema 3 subject to correctness. |
| P-07 | Retained | WS-03 / M1 and M6 | Preserve all take variants, player piano, rename/delete, WAV, and format 0 MIDI while strengthening eligibility and verification. |
| P-08 | Retained | WS-02, WS-06 / M1-M3 | Preserve settings and native/fallback options; removed Halo values migrate. |

### Confirmed defects

| ID | Disposition | Workstream / milestone | Reconciliation |
|---|---|---|---|
| F-01 | Retained | WS-03 / M1 | Release blocker for decoder safety. |
| F-02 | Retained | WS-02 / M1 | Release blocker for command/ownership coherence. |
| F-03 | Retained | WS-03 / M1 | Recording/rename durability and restart verification. |
| F-04 | Retained | WS-03 / M1 | All non-take stores require truthful durability. |
| F-05 | Retained | WS-03 / M1 | Export eligibility and content verification. |
| F-06 | Retained | WS-03 / M1 | Partial deletion reconciliation. |
| F-07 | Retained | WS-06 / M3 | BPM gesture arbitration. |
| F-08 | Retained | WS-06 / M3 | History identity and preset collision behavior. |
| F-09 | Retained, pending policy | WS-04 / M2 | One owner-approved gate; implementation waits for timing decision. |
| F-10 | Retained | WS-02 / M1 | Actual sample rate/elapsed reporting and capability truth. |
| F-11 | Retained | WS-05 / M2 | Fractional partial and gain transition corrections under approved sonic/range gates. |

### Missing supporting functionality

| ID | Disposition | Workstream / milestone | Reconciliation |
|---|---|---|---|
| S-01 | Retained | WS-03 / M1 | Unique staged, bounded, recoverable import. |
| S-02 | Retained | WS-03 / M1-M3 | Validation and migration corpus across nested data and versions. |
| S-03 | Retained, pending policy | WS-03, WS-04 / M1-M2 | Fallback disclosure, timeline/MIDI parity, and mid-hold capture depend on owner fidelity choices. |
| S-04 | Retained | WS-03 / M1 | Documentation and capability truth. |
| S-05 | Retained | WS-02 / M1 | Visible recovery outcome for lifecycle failures. |

### Architectural requirements

| ID | Disposition | Workstream / milestone | Reconciliation |
|---|---|---|---|
| A-01 | Retained; partly binding | WS-02 / M1 | Host-independent renderer/native foundation is owner-approved; ownership contract is recommended and required by tests. |
| A-02 | Retained recommendation | WS-01 plus affected streams / M0-M3 | Incremental extraction behind parity fixtures. |
| A-03 | Retained | WS-02, WS-05 / M1-M2 | Coherent snapshots with detailed-field compatibility. |
| A-04 | Retained, pending policy | WS-04 / M2 | Authoritative time and accepted-event semantics require owner decisions before final behavior. |
| A-05 | Retained | WS-03 / M1 | Stable IDs, migration, and prior-version survival. |

### DSP requirements

| ID | Disposition | Workstream / milestone | Reconciliation |
|---|---|---|---|
| D-01 | Retained | WS-05 / M2 | Objective spectra plus matched human review. |
| D-02 | Retained | WS-02, WS-05 / M1-M2 | Transition, ceiling, release, and monitor/file analysis. |
| D-03 | Retained, pending range policy | WS-04, WS-05 / M2 | Truthful ranges and upper/low boundary verification. |
| D-04 | Retained, pending musical priority | WS-02, WS-04 / M1-M2 | Ownership correctness first, audible priority by owner. |
| D-05 | Retained | WS-02 / M1-M2 | Host and Android real-time measurements; only approved budgets bind release. |

### UX requirements

| ID | Disposition | Workstream / milestone | Reconciliation |
|---|---|---|---|
| U-01 | Retained and expanded | WS-03, WS-06 / M1-M3 | Includes Save, Save As, overwrite, dirty state, retry, identity, and restart. |
| U-02 | Retained, pending targets | WS-06 / M3 | Two-hand audition remains, approved pass-through targets unresolved. |
| U-03 | Retained, pending touch policy | WS-06 / M3 | Explicit gesture ownership and remaining-finger behavior. |
| U-04 | Retained and expanded | WS-06 / M3 | Includes keyboard/focus, accessibility, cutouts, sample layout, and toolbar discovery. |

### Testing and infrastructure

| ID | Disposition | Workstream / milestone | Reconciliation |
|---|---|---|---|
| T-01 | Retained | WS-01, WS-06 / M0-M3 | Completion and responsiveness are separate evidence. |
| T-02 | Retained | WS-01, WS-05 / M0-M2 | Deterministic signal and recorder fixtures. |
| T-03 | Retained | WS-02, WS-03 / M1 | Queue, recorder, slow storage, replacement, restart. |
| T-04 | Retained | WS-02, WS-03 / M1 | Real integration progress, fallback, replay, and live return. |
| T-05 | Retained | WS-01, WS-03, WS-04 / M0-M2 | Complete MIDI/UI/icon assertions. |
| T-06 | Retained | WS-02 / M1 and M6 | Android soak/lifecycle; budgets await owner approval. |
| T-07 | Retained | WS-04 / M2 | Warning classification through bounds/sanitizer evidence. |
| I-01 | Retained | WS-01 / M0 | Mandatory isolation. |
| I-02 | Retained | WS-01 / M0 | Mandatory provenance and lane separation. |
| I-03 | Retained | WS-01 / M0-M1 | Mapped Windows runner and explicit Linux limitation. |
| I-04 | Retained | WS-01 / M6 | Candidate APK and device upgrade evidence. |

### Optional improvements and former broad decisions

| ID | Disposition | Workstream / milestone | Reconciliation |
|---|---|---|---|
| O-01 | Deferred, evidence-triggered | WS-06 / after M3 or M5 | Pause/seek/scrub only if long-take usability evidence supports scope. |
| O-02 | Merged | WS-06 / M3 | Preset maintenance is covered by FR-041 to FR-043; sample usage/workspace reset remain optional pending research. |
| O-03 | Deferred, conditional | WS-01, WS-04 / M2+ | Scheduler only after measured failure; Linux packaging only if approved platform role justifies it. |
| O-04 | Deferred outside committed V2 scope | WS-08 / M5 or later | Mixer, additional scales, MIDI input, and similar ideas need a named musical task and explicit approval. Dormant code removal remains conditional maintenance. |
| H-01 | Merged into open decisions | Cross-cutting / M0-M6 | Platform, device, performance, compatibility, and Linux choices are split in OPEN_DECISIONS.md. |
| H-02 | Merged into open decisions | WS-04 / by M2 | Gate, late steps, bars, register, and naming remain owner decisions. |
| H-03 | Merged into open decisions | WS-02 to WS-04 / by M1-M2 | Timeline, held-at-start, fidelity, partial-save, drop, and interruption choices remain owner decisions. |
| H-04 | Merged into open decisions | WS-05, WS-07 / by M2-M4 | Tone, artifacts, transitions, ranges, and voice priorities require listening approval. |
| H-05 | Merged into open decisions | WS-06 / by M3 | Touch, audition, undo, overwrite, recall, and library entry are split into specific decisions. |

Audit/09 requirement count: 58 of 58 assigned an explicit disposition.

## Human feature-request disposition register

These are owner-originated requested outcomes, not approved implementation specifications. Numerical suggestions, candidate codecs, and proposed architectures in audit/10 remain recommendations until separately approved.

| ID | Disposition | Workstream / milestone | Notes |
|---|---|---|---|
| FR-001 | Deferred | WS-08 / M5 | Experimental wheel after core color behavior is stable. |
| FR-002 | Deferred, pending data/UX design | WS-08 / M5 | Custom wheels require a compatibility and editing model. |
| FR-003 | Deferred, pending timing semantics | WS-08 / M5 | Programmed sequences depend on accepted events and authoritative time. |
| FR-004 | Pending owner decision | WS-04 / M2 | Common-tone sustain/velocity is musical behavior; characterize first. |
| FR-005 | Retained | WS-07 / M4 | Expand curated preset variety. |
| FR-006 | Retained | WS-07 / M4 | Convincing instrument presets under human listening. |
| FR-007 | Retained | WS-07 / M4 | Inventive presets under stable DSP. |
| FR-008 | Pending owner wording decision | WS-06, WS-07 / M3-M4 | Reconsider naming after terminology/usability review. |
| FR-009 | Pending scope in part | WS-07, WS-03 / M3-M4 | Alternative sources retained; user import depends on approved formats, permissions, and resource policy. |
| FR-010 | Retained, pending semantics | WS-04, WS-05 / M2 | Define which key/degree/interval transitions glide. |
| FR-011 | Retained | WS-06 / M3 | Vertical attack adjustment with accessibility/gesture checks. |
| FR-012 | Retained | WS-06 / M3 | Consolidated filter presentation without changing DSP unintentionally. |
| FR-013 | Retained | WS-06 / M3 | Axes and modulation explanation. |
| FR-014 | Pending owner/DSP definition | WS-05, WS-06 / M2-M3 | Q and slope are distinct; approve intended control before implementation. |
| FR-015 | Retained | WS-05, WS-07 / M2-M4 | Expansive reverb follows correctness and listening gates. |
| FR-016 | Deferred and pending | WS-02, WS-07 / M4 or M6 | Reconsider gain ceiling only after stability/headroom evidence. |
| FR-017 | Retained | WS-06 / M3 | FX hub presentation. |
| FR-018 | Retained | WS-05, WS-06 / M2-M3 | Per-effect bypass must be click-safe and state-compatible. |
| FR-019 | Retained | WS-05, WS-06 / M2-M3 | Per-effect dry/wet with objective mapping tests. |
| FR-020 | Retained | WS-06 / M3 | Consolidate Macros/Character presentation. |
| FR-021 | Retained | WS-07 / M4 | Compressor presets after compressor correctness. |
| FR-022 | Retained | WS-06 / M3 | Compressor graph with accessible values. |
| FR-023 | Retained | WS-06 / M3 | Consistent EQ audition. |
| FR-024 | Retained outcome, exact maximum pending | WS-04, WS-06 / M2-M3 | Do not adopt suggested 200-250 ms without musical/UI approval. |
| FR-025 | Retained | WS-06 / M3 | Meaningful strum units and labeling. |
| FR-026 | Deferred | WS-07 / M4 or WS-08 / M5 | Expressive swipe strum after release/tail semantics and sounds mature. |
| FR-027 | Retained | WS-06 / M3 | Clarify swing labels. |
| FR-028 | Retained | WS-04 / M2 | Manage extreme register under approved range policy. |
| FR-029 | Retained | WS-06 / M3 | Compact sequencer steps. |
| FR-030 | Retained | WS-06 / M3 | Row-wise reading order, subject to owner acceptance. |
| FR-031 | Retained | WS-06 / M3 | Remove Halo only with saved-setting migration and fallback. |
| FR-032 | Retained | WS-06 / M3 | Index-accessible bank switch validated for both grips. |
| FR-033 | Retained | WS-06 / M3 | Redesign sample section around stable engine/data interfaces. |
| FR-034 | Retained | WS-06 / M3 | Consistent audition throughout. |
| FR-035 | Retained | WS-06 / M3 | Swipe Sound with conflict thresholds and accessibility alternative. |
| FR-036 | Retained | WS-06 / M3 | Swipe Play Type with conflict thresholds and accessibility alternative. |
| FR-037 | Retained | WS-06 / M3 | Long press for settings, with discoverability and cancellation. |
| FR-038 | Retained, dependent | WS-06 / M3 | Remove buttons only after replacement gestures pass discovery/accessibility. |
| FR-039 | Deferred | WS-08 / M5 | Skins/themes are creative expansion after readable base system. |
| FR-040 | Retained | WS-06 / M3 | More expressive/readable controls; skins remain FR-039. |
| FR-041 | Retained | WS-06 / M3 | Preset rename/delete with dependencies and failure recovery. |
| FR-042 | Retained | WS-03, WS-06 / M1-M3 | Save and Save As require durable storage primitives first. |
| FR-043 | Retained | WS-06 / M3 | Overwrite confirmation only on collision, with Replace/Copy/Cancel. |
| FR-044 | Pending owner scope | WS-03 / M3 or M5 | Approve exact formats, conversion, licensing, resource, and error behavior. |
| FR-045 | Retained | WS-06 / M3 | Sample preview with route/lifecycle safety. |
| FR-046 | Pending owner/permission model | WS-03, WS-06 / M3 | User-designated folders require Android persistent-access and missing-permission recovery. |
| FR-047 | Pending semantics | WS-04 to WS-06 / M2-M3 or M5 | Decide resampling/pitch change versus pitch-preserving time stretch. |
| FR-048 | Retained | WS-06 / M3 | Consolidated browsing; exact search/folder presentation tested with users. |
| FR-049 | Retained | WS-06 / M3 | Explicit randomization inclusion. |
| FR-050 | Retained | WS-06 / M3 | Craft/Chaos UI redesign using shared parameter registry. |

Human feature-request count: 50 of 50 assigned an explicit disposition.

## Necessary implicit requirements

These outcomes are required to make approved features safe and usable. They are not optional expansion.

| ID | Necessary supporting outcome | Workstream / gate |
|---|---|---|
| IR-01 | Every asynchronous or fallible operation exposes requested, accepted, completed, and durable outcomes as applicable. | WS-02/03; M1. |
| IR-02 | File replacement is staged, validated, and recoverable; prior valid data survives failure. | WS-03; M1. |
| IR-03 | Dirty/unsaved state, retry, and recovery remain visible through navigation and restart where possible. | WS-03/06; M1-M3. |
| IR-04 | Long or external operations support cancellation, safe cleanup, and progress where user waiting is material. | WS-03/06; M3. |
| IR-05 | Empty, missing, unsupported, permission-denied, resource-exhausted, and invalid-input states have explicit non-destructive outcomes. | WS-03/06; M1-M3. |
| IR-06 | Save, Save As, Replace, Save Copy, rename, revert, and collision handling are distinct and consistent. | WS-03/06; M3. |
| IR-07 | Undo/redo has an approved scope, gesture granularity, identity, redo-branch rule, and bounded history. | WS-06; M3. |
| IR-08 | Destructive actions confirm scope, preserve shared references, and report survivors after partial failure. | WS-03/06; M1-M3. |
| IR-09 | External sample access has explicit permission acquisition, persistent access, revocation recovery, and privacy-safe path display. | WS-03/06; M3. |
| IR-10 | Resource limits for import size/duration, storage, voices, callback work, and supported rates are truthful and tested rather than guessed. | WS-02/03/05; M1-M2. |
| IR-11 | Keyboard, focus, cutouts, orientation, screen size, accessible names/values, non-color feedback, and gesture alternatives are covered. | WS-06; M3. |
| IR-12 | Audio lifecycle transitions define owner, cancellation, stale-note cleanup, capture outcome, visible recovery, and subsequent live play. | WS-02; M1. |
| IR-13 | Parameter automation/update coalescing preserves event order, final value, detailed fields, and requested/accepted synchronization. | WS-02/05; M1-M2. |
| IR-14 | Every changed data shape or removed option has a versioned, idempotent, read-old migration and rollback evidence. | WS-03; M1-M3. |
| IR-15 | Every fixed defect adds a regression, every candidate records provenance, and every unavailable gate remains explicitly pending. | WS-01; all milestones. |

## Optional expansion kept separate

The following are not necessary supporting functionality and carry no release commitment unless explicitly selected: pause/seek/scrub, mixer/routing overview, additional scales, MIDI input/clock, looper, drums, teaching modes, cloud libraries, broad skin marketplace, or pitch-preserving time stretch. Some owner requests in FR-001 to FR-003 and FR-039 are deliberately deferred to M5; the rest require a new named musical task and approval.

## Verification and acceptance matrix

| Evidence lane | Required workstreams | Cannot establish |
|---|---|---|
| Cloud/native automation | WS-01 to WS-05 | Android route behavior, real touch latency, speaker/headphone sound, haptics, keyboard/insets. |
| Native C++ tests | WS-02 to WS-05 | Godot state, actual binding delivery, device driver recovery. |
| Offline render/signal analysis | WS-02, WS-04, WS-05, WS-07 | Real-time deadline success or subjective approval by itself. |
| Windows Godot integration | WS-01 to WS-06 | Android AAudio behavior, physical multi-touch, thermal/route matrix. |
| Android hardware | WS-02, WS-03, WS-06, M6 | Broad device compatibility beyond tested devices. |
| Human listening | WS-05, WS-07, M4/M6 | Data durability or performance correctness by itself. |
| Human UX acceptance | WS-06, WS-08, M3/M5/M6 | Technical audio correctness by itself. |

## Human approval checkpoints

- M0: platform/device roles, compatibility intent, and mandatory evidence.
- M1: interruption/capture/partial-save policies and any proposed performance targets.
- M2: register, timing, event/MIDI, glide/common-tone, transition, effect, and audible DSP decisions.
- M3: gesture, undo, preset/sample workflow, Halo fallback, accessibility, and visual interaction.
- M4: sonic identity and every production preset batch.
- M5: exact creative expansion scope.
- M6: subjective listening/UX acceptance and release waiver decisions, if any.

## Traceability completion

- Technical and human findings: 97 original IDs mapped in audit/11.
- audit/09 requirements: 58 of 58 explicitly disposed above.
- Human feature requests: 50 of 50 explicitly disposed above.
- Total original requirements and feature requests reconciled: 108.
- Necessary implicit requirements added: 15.
- Rejected original requirements or feature requests: 0.
