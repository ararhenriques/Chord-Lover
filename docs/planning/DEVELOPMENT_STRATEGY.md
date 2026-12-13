# Chord Lover development strategy

## Authority and purpose

This strategy governs development after reconciliation source 08600b6bb0cc13b77af4dd708dd312d01536c7f8. It converts the technical audits and human evaluation into boundaries for implementation agents. It does not authorize application changes by itself.

The labels below are deliberate:

- Binding owner decision: approved in the reconciliation assignment and not open to implementation-agent reinterpretation.
- Owner-requested outcome: recorded in the human evaluation; the outcome is retained, while the implementation remains subject to evidence, compatibility, and milestone gates.
- Recommendation: this reconciliation's proposed means, sequencing, or default. Recommendations may be changed through review without changing owner authority.
- Open decision: a product, musical, compatibility, or release choice reserved for the owner in OPEN_DECISIONS.md.

## Executive direction

Binding owner decision: use incremental refactoring with selective subsystem replacement. Retain Godot and the native C++ foundation, preserve working functionality and existing user data, prefer targeted refactoring, and require measurable technical evidence before replacing a subsystem. A complete rebuild or framework migration requires new evidence and explicit owner approval.

Recommendation: concentrate first on evidence and containment. Make command acceptance, durable writes, route ownership, and candidate verification trustworthy before changing musical behavior or redesigning screens. This creates safe boundaries for parallel work without turning maintainability preferences into replacement mandates.

## Binding architectural approach

1. Incremental refactoring with selective subsystem replacement.
2. Retain Godot and the native C++ foundation.
3. Preserve working functionality.
4. Prefer targeted refactoring over subsystem replacement.
5. Require measurable technical justification for replacement.
6. Preserve compatibility with existing user data.
7. Do not pursue a complete application rebuild or framework migration without new evidence and explicit owner approval.

## Binding development principles

1. Reliability before expansion.
2. Preserve working functionality.
3. Anticipate conventional supporting functionality, implicit requirements, and edge cases.
4. Require independent verification of implementation work.
5. Establish objective audio and musical correctness testing.
6. Preserve human authority over creative and subjective decisions.
7. Convert recurring mistakes into permanent rules and regression tests.
8. Use cloud-first development with local hardware verification where necessary.
9. Permit controlled agent autonomy within approved requirements.

Binding owner decision: Sound Design Specialist is a distinct role from DSP engineering. DSP engineering owns signal correctness, performance, and stability. Sound design owns creative presets and sonic identity under iterative human listening approval.

## Subsystem disposition matrix

| Subsystem | Disposition | Evidence and rationale | Dependencies and compatibility | Replacement trigger and risk |
|---|---|---|---|---|
| Godot application shell and scene composition | Preserve and refactor | Interchangeable controls, layouts, and mobile presentation work. Main is over-coupled, but complexity is not evidence for replacement. UF-002, UF-007. | Keep current signals and scene boot behavior. Characterize modal, held-note, resize, and restart paths first. | Replace only a proven isolated host boundary if Godot prevents an approved requirement after a measured prototype. Full host migration is outside authority. |
| Standard, Radial, and Lover performance surfaces | Preserve | Human evaluation approves them and audits identify valuable glide, overlap, and release semantics. UF-002. | Preserve mirrored behavior, shared pad signals, player-piano display state, and saved layout migration. | No current replacement trigger. Geometry may be refined through UX tests. |
| Halo layout | Remove after migration | Owner-requested outcome FR-031 says remove; no architectural evidence requires retaining it as a selectable V2 layout. | Read old Halo settings, map them to an approved fallback, keep historical recordings playable, and test upgrades. Do not remove shared layout abstractions. | Removal waits for migration and owner approval of fallback. It is not a reason to rebuild all surfaces. |
| Main scene controller | Refactor | Storage, audio lifecycle, transport, scheduling, and UI composition converge in one controller. UF-007. | Extract one state owner at a time; preserve signals and fixtures. One integrator owns overlapping Main changes. | Selectively replace only an extracted unit whose contract fails accepted tests. File size or aesthetics are not triggers. |
| Harmony and chord model | Preserve and refactor boundaries | Independent core and deterministic mappings are strengths; upper-range clipping and reported inversion need verification. UF-001, UF-016. | Preserve formulas, tonic-relative leading, explicit inversion priority, and adapter parity unless an owner decision changes behavior. | Replace only the range/voicing policy or a proven faulty calculation, not the model, after oracle and listening evidence. |
| Command queue and note ownership | Refactor; selectively replace admission contract if needed | Partial gesture admission and failed panic are demonstrated. UF-005. | Characterize existing event order, holds, delayed notes, morph, strum, replay, and recording. Keep one serialized producer until a new contract is proven. | Replace the queue/admission unit if targeted changes cannot guarantee atomic gesture acceptance, independent recovery, bounded callback work, and accepted-state reporting under saturation. |
| Patch, sample, and effects delivery | Refactor | Requested and rendered state can diverge; multiple snapshots increase traffic. UF-006. | Preserve all detailed effect fields and old binding capabilities. Add versioned coherent snapshots and acceptance reporting. | Replace only the adapter/transport conversion if compatibility shims cannot produce one complete accepted update with bounded traffic. |
| Voice renderer, envelopes, filter, and allocator | Preserve; targeted correctness refactors | Portable renderer and generic pitch/release are useful. Stealing ownership and specific DSP transitions need work. UF-001, UF-018, UF-021. | Compare fixed event traces and offline audio. Preserve click exclusion, tails, and voice semantics unless approved. | Replace allocator policy only if ownership invariants cannot be repaired. Do not replace the renderer based on preset quality alone. |
| Fractional partial generation | Selectively replace | Missing noninteger components are directly measured. UF-020. | Keep model controls, levels, and preset compatibility; compare spectra and matched listening examples. | Trigger already met for this narrow algorithm. Cutover requires objective spectra and owner-approved tone. |
| Effects rack | Preserve and refactor | Effects are implemented and some are positively evaluated; several behaviors and mapping ranges are questionable. UF-024. | Preserve preset keys and bypass-compatible output. Characterize tails and modulation before changing algorithms. | Replace an individual effect only after parameter mapping is verified and controlled analysis/listening shows it cannot meet the approved behavior. |
| Sample decoder and import pipeline | Refactor; selectively add decoders | Decoder bounds and import ownership are high-risk local defects. UF-004, UF-013. | Retain valid WAV compatibility and sample IDs. Stage imports and preserve prior files. New formats require approved scope and permission behavior. | Add or replace codec units only for approved formats with bounded memory, deterministic conversion, license review, and error tests. Do not replace the sample engine for UI problems. |
| Sample browser/editor/layers UI | Refactor | Underlying two-layer functionality is useful; owner observed serious layout and clarity problems. UF-034. | Preserve saved layer parameters, missing-file recovery, and sample library data. | Rebuild the presentation unit behind stable sample/patch interfaces if characterization shows local layout edits cannot satisfy compact-device acceptance. |
| Pattern and arpeggiator timing | Refactor policy first; conditionally replace scheduler | Gate mismatch and frame-relative timing are established; drift magnitude is not. UF-014. | Decide gate, late-step, and bar policies; preserve pattern data, swing, Waterfall, and masked odd steps. | Use a sample-clock scheduler only if local correction still misses the approved phase tolerance under measured stalls. Require differential event traces and a reversible cutover. |
| Audio session, Godot bridge, and Android driver | Refactor; selectively replace session coordinator | Earbud route loss is observed and lifecycle ownership is incomplete. UF-008, UF-019. | Preserve Oboe/AAudio and Godot fallback, actual negotiated rates, one active renderer, and recording/player handovers. | Replace only the coordinator or backend that fails approved route, latency, and recovery tests after targeted repair. Framework migration is not authorized. |
| PCM recorder | Preserve and refactor finalization | Worker-based recording and drop reporting are strengths; shutdown/final-frame reconciliation is uncertain. UF-027. | Preserve instrument-only capture, legacy WAV playback, and original files. | Replace only the writer/finalization unit if forced interleavings cannot guarantee accepted-frame reconciliation without callback blocking. |
| Take repository, repair, playback, and player piano | Preserve and refactor | Recovery and WAV-first replay are valuable; durability, repair validation, and partial deletion need transactional behavior. UF-003, UF-009, UF-011, UF-028, UF-040. | Maintain current, event-only, moved, repaired, zero-time, and legacy audio fixtures. Version migrations and never modify the sole original destructively. | No replacement trigger. Extract repositories and policies behind compatibility readers. |
| Export | Refactor | WAV/MIDI paths are useful but availability and completion checks are weak. UF-012. | Preserve format 0 MIDI until owner chooses fidelity; retain source take after cancellation/failure. | Replace the MIDI writer only if complete parsing tests show it cannot satisfy the approved fidelity contract. |
| Settings, preset, pattern, and sample index stores | Refactor | Unchecked saves and name-based identity undermine durability. UF-010, UF-011. | Add stable IDs and versioned migrations while continuing to read existing ConfigFile data. | Selectively replace a store format only if migration, rollback, and failure injection prove safer than extending it. |
| Build and verification infrastructure | Refactor and extend | Current cloud lane is partial, Windows integration is external, and candidate provenance is incomplete. UF-037, UF-038, UF-039. | Keep fast native and existing historical tests; add isolation and supported integration lanes. | Infrastructure gaps never justify application rebuild. |
| Dormant helpers and obsolete documentation | Remove conditionally | Some paths appear unused and documentation describes an old workflow. UF-029. | Check dynamic calls, preview capture, exports, and migration before removal. | Remove only after references and supported workflows are verified. Never remove legacy data readers solely as cleanup. |

## Criteria for selective subsystem replacement

Recommendation: a replacement proposal must satisfy every applicable gate:

1. Name the smallest failing unit and the approved requirement it cannot meet.
2. Provide a reproducible baseline using the current implementation.
3. Show that targeted correction or bounded refactoring was attempted or is technically incapable of meeting the requirement.
4. Define measurable success using approved device, timing, correctness, compatibility, or usability criteria. Proposed targets must be labeled until the owner approves them.
5. Preserve input/output contracts or include a versioned migration and rollback.
6. Compare old and candidate implementations on identical event, file, and audio fixtures.
7. Demonstrate unchanged unrelated behavior, or list and obtain approval for intended changes.
8. Keep a reversible switch or rollback until independent verification and owner acceptance complete.
9. Include operating cost: callback budget, memory, storage, migration risk, test burden, and agent integration risk.
10. Obtain explicit owner approval for a complete application rebuild, framework migration, or a replacement that materially changes musical/creative behavior.

Measurable triggers already supported by evidence are limited to the fractional partial calculation and the need to repair command admission. Scheduler, audio backend, effects, UI host, and storage-format replacement remain conditional.

## Compatibility and migration strategy

Binding owner decision: existing user data must remain compatible.

Recommendations:

- Establish a versioned compatibility corpus before refactoring: settings, factory-edited and custom presets, sample indexes and files, short and four-bar patterns, schema 3 takes, zero-time events, event-only takes, moved/repaired WAVs, shared WAVs, legacy audio-only takes, and Halo settings.
- Read old formats first and write the newest approved format only after successful staging. Preserve the original on migration failure.
- Separate stable IDs from display names for presets, patterns, samples, and takes.
- Make migrations idempotent and record the source/target version and result.
- Never treat missing optional data as permission to delete a surviving asset.
- Map removed Halo settings to an owner-approved supported layout while preserving recording visualization and archived metadata.
- Keep WAV-first replay authoritative for historical rendered performances; label event-only reconstruction and its fidelity limits.
- Define the supported application/data version window in OPEN_DECISIONS.md before M1 exit. Until then, retain all existing readers.

## Audio reliability strategy

1. Establish trustworthy observability: accepted/rejected commands, queue depth/drops, active route, negotiated rate/buffer, callback duration, xruns, allocations/frees, recorder accepted/dropped/finalized frames, and lifecycle transitions.
2. Repair unsafe decoder input, atomic gesture admission, panic/release, requested-versus-accepted state, and gain discontinuity independently.
3. Introduce explicit audio-session ownership for startup, playback handover, route loss, focus loss, rate change, background/resume, and shutdown. Every transition must end in one renderer, no stale notes, and a visible recovery result.
4. Reproduce each owner-observed artifact with fixed event/parameter traces. Classify clipping, discontinuity, aliasing, overload, underrun, and ownership before selecting a remedy.
5. Verify in layers: native deterministic tests, offline signal analysis, Windows Godot integration, then Android hardware. Cloud evidence does not close Android latency or route recovery.
6. Preserve human authority over acceptable attacks, tails, gain response, effect character, and matched-level changes.

## Musical correctness strategy

- Build an independent harmony oracle covering twelve tonics, major and natural minor, seven degrees, Base plus all three banks, explicit inversions, voice leading, note-count limits, and register boundaries.
- Compare core, adapter queries, accepted live events, player-piano reconstruction, event fallback, and parsed MIDI.
- Sweep the exact HE-001 inversion sequence and high-register combinations that collapse or become noisy.
- Make pattern gate, late-step, bar-length, high-register, common-tone, glide, voice-steal, and MIDI-fidelity choices owner decisions where musical intent matters.
- Convert every resolved musical bug into an oracle or event-trace regression.

## UX redesign strategy

Owner-requested outcomes retained for M3 include removal of Halo with migration, top-bar gesture consistency, sample-section redesign, preset management, consistent audition, sequencer reading improvements, reachable color-bank switching, clearer Craft/Chaos selection, and more readable controls.

Recommendations:

- Preserve first-play immediacy and the approved Standard/Radial/Lover playing surfaces.
- Model gestures with explicit ownership, thresholds, cancellation, focus-loss behavior, and conflict rules before altering visuals.
- Treat Save, Save As, overwrite, rename, delete, revert, dirty state, undo/redo, empty states, and recovery as one coherent workflow.
- Separate sample browsing, asset management, layer assignment, and sample editing while preserving the two-layer engine and existing data.
- Use compact-phone, wide-phone, and assistive-input acceptance; verify keyboard, cutouts, orientation, touch size, focus, contrast, and selected state without relying on color or vibration.
- Require human UX acceptance for reach, discovery, terminology, and creative workflows.

## Sound design strategy

Binding owner decision: use a dedicated Sound Design Specialist distinct from DSP engineering.

Recommended workflow:

1. DSP engineering first supplies stable, measured primitives and documents safe ranges and known limitations.
2. The Sound Design Specialist defines a reference set with the owner: convincing guitar/piano, improved existing instruments, and inventive sounds. References such as Diva or Triple Cheese describe ambition, not permission to copy protected assets or exact designs.
3. Develop presets in small listening batches. Record source commit, patch, level matching, device/route, and feedback.
4. Separate creative preference from defects. A sound may be rejected creatively even when technically correct; a liked sound still must pass stability and range checks.
5. Preserve approved presets with versioned fixtures and prevent factory updates from overwriting user edits.
6. Do not expand the gain ceiling or mask artifacts with preset retuning before reliability gates pass.

## Cloud-first development strategy

- Use Cloud for source review, native builds/tests, deterministic DSP and harmony fixtures, file fault injection, offline rendering, static checks, and documentation.
- Record exact candidate SHA or disposable snapshot, tool versions, pinned dependencies, and pass/fail/skip status.
- Give each process private working, temporary, import, and user-data roots. Never point destructive fixtures at a real user library.
- Keep the Linux partial limitation explicit until a reviewed GDExtension mapping exists.
- Use a mapped Windows Godot 4.7 runner for the extension, all five Godot suites, and actual candidate integration.
- Use Android hardware for route, focus, touch, actual output, latency, xruns, thermal, battery, keyboard/insets, document picker, and upgrade checks.
- Follow AGENTS.md for recording-related changes: the recording playback regression is mandatory, and connected-device playback is mandatory when hardware is available.

## Independent review and verification

No implementation agent may self-certify a material change. Required review roles are:

| Change area | Independent reviewer and evidence |
|---|---|
| Queue, ownership, audio lifecycle | Native/DSP reviewer plus Android verifier; event traces, silence/recovery, callback metrics. |
| Persistence, migration, deletion, export | Data/reliability reviewer; fault injection, restart, compatibility corpus, parsed output. |
| Harmony, timing, MIDI | Musical-correctness reviewer; oracle, event traces, parsed MIDI, owner decision where intent changes. |
| DSP algorithm or effect | DSP reviewer for objective analysis and Sound Design Specialist/owner for matched listening. |
| UX gesture or workflow | UX reviewer and human acceptance; viewport automation plus device tasks. |
| Build/test infrastructure | Independent infrastructure reviewer; clean candidate provenance, negative controls, documented skips. |

Review must compare the implementation against the unified finding, reconciled requirement, and milestone gate. A bug fix adds a regression test. A recurring integration mistake becomes a repository rule or automated gate.

## Risk register

| Risk | Likelihood / impact | Mitigation and owner checkpoint |
|---|---|---|
| Human audio symptoms are assigned to the wrong root cause | High / Critical | Trace and classify each reproduction before remedies; owner approves sonic result. |
| Queue refactor changes musical ordering | Medium / Critical | Characterize accepted events and audio; staged cutover with independent review. |
| Persistence refactor loses legacy data | Medium / Critical | Versioned corpus, staged writes, rollback, clean-upgrade device test. |
| Route recovery works in tests but not on Android variants | High / Critical | Approved device/route matrix and repeated hardware transitions. |
| Main extractions conflict across agents | High / High | One integrator, stable interfaces, small sequential extractions, parallel work in pure modules/tests. |
| UI redesign breaks performance gestures | Medium / High | Preserve shared pad contract, viewport and device multi-touch characterization. |
| DSP fixes change approved tone | High / High | Objective comparison plus matched-level owner listening and versioned presets. |
| Cloud passes are mistaken for release readiness | High / High | Explicit evidence taxonomy; Windows and Android gates cannot be waived by Cloud results. |
| Test fixtures collide or damage real data | Medium / High | Private profiles/TMP roots and owned-directory cleanup only. |
| Requirements expand through suggested solutions | Medium / High | Trace every scope item to binding decision, retained request, implicit necessity, or open decision. |
| Halo removal strands saved settings | Medium / Medium | Read-old migration, approved fallback, upgrade tests, preserve recording metadata. |
| Dependency/tool drift invalidates comparisons | Medium / Medium | Immutable revisions, candidate/artifact hashes, clean build records. |

## Architectural decision boundaries

Implementation agents may decide routine engineering details when they stay inside approved outcomes, preserve compatibility, and satisfy tests. They may choose naming of internal types, local data structures, test harness mechanics, and staged refactor steps.

Implementation agents must stop for owner or architecture review when a change would:

- replace Godot, the native foundation, an audio backend, or a complete subsystem;
- change audible musical behavior, timing policy, register policy, voice priority, effect character, or preset identity;
- narrow supported user-data compatibility or delete a legacy reader;
- select supported devices, performance budgets, import formats, folder permissions, or release thresholds;
- alter Save/Save As/overwrite/undo semantics or destructive-action policy;
- add speculative features not traced to the roadmap;
- waive required Windows, Android, human listening, or UX evidence;
- turn a recommendation or proposed numerical target into a binding requirement.

When blocked by an open decision, agents may build characterization tests, instrumentation, migration readers, and reversible prototypes, but must not silently select the product behavior.
