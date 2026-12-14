# Owner decision record

Verified origin/main source 2c18c6e6ed6e1a962660034501276d25782e7f26. Historical audit baseline 3a07de1c2d1c07b21d92d2e81e2373bf18fd64a8. Direct text below each heading comes from the owner's Phase 6 consultation record supplied in Agent 9 §5. It supersedes the former option menus. FR-031 is separately confirmed by §8. Engineering notes give inferred rationale, dependencies and links.

See [specification](V2_PRODUCT_SPECIFICATION.md) for split commitments and [evidence](REQUIREMENTS_TRACEABILITY.md) for original sources.

## OD-001 — Development platforms

Approved: A initially, progressing toward B when beneficial.

Linux cloud development initially focuses on native C++ and compatible Godot tests. Windows remains the primary full Godot integration environment, and Android is the initial shipping platform.

Expand Linux Godot integration when justified.

Preserve cross-platform compatibility throughout development to support eventual iOS development. A simultaneous Android and iOS release is not required.

**Engineering note** · Approved core · V2-001, V2-035 · UF-037, UF-039. Avoid host lock-in while testing real bindings. Build logs identify supported devices, routes and Linux gaps.

## OD-002 — Legacy compatibility

Approved: D.

V2 may introduce clean storage formats without mandatory backward compatibility, legacy readers or migration layers.

Preserve existing functional capabilities, but do not impose legacy data-format compatibility as a development requirement.

Do not deliberately delete existing V1 user data.

This supersedes earlier requirements for mandatory V1 data migration or compatibility.

**Engineering note** · Approved core · V2-002, V2-028, V2-042 · UF-003, UF-010. Protect originals without carrying conversion debt. Verify isolated writes and untouched originals.

## OD-003 — Performance targets

Approved: A progressing to B.

Measure the existing v0.44.1 baseline before establishing binding numerical performance targets.

Measurements should address touch-to-audio latency, callback execution time, underruns, polyphony, CPU usage, memory usage, recording synchronization, battery consumption and thermal behavior.

Do not invent numerical thresholds.

Establish provisional targets during foundation development and finalize them through controlled measurement.

**Engineering note** · Approved core · V2-003, V2-035 · UF-017, UF-042. Device budgets need a reproducible baseline. Propose budgets at M1 and obtain owner limits from controlled reruns by M4.

## OD-004 — Audio interruption and recovery

Approved: A.

Safely release active notes during interruptions, preserve interrupted recordings and automatically recover audio operation where possible without requiring an application restart.

Retain valid recorded audio and timeline information, and clearly label interrupted recordings.

Include audio-device connection and disconnection, application lifecycle transitions and other supported interruption scenarios.

**Engineering note** · Approved core · V2-004 · UF-019, UF-008. Route changes must not end a session. Trace retry exhaustion and in-app recovery per route.

## OD-005 — Recording overload behavior

Approved: D, with A as the provisional preferred approach.

Defer the final overload policy until controlled overload testing has been performed.

The preferred direction is explicitly marked gaps or silence that preserve recording duration and synchronization.

Retain valid data and clearly communicate incomplete recordings.

Compare alternatives before establishing the final policy.

**Engineering note** · Conditional core · V2-005 · UF-027. Missing frames can shift a take against its events. Owner selects overload policy from drift and usability comparison.

## OD-006 — Gain staging and output ceiling

Approved: D.

Improve internal gain staging, preset loudness consistency and output headroom.

Investigate increasing the available master gain ceiling only after audio stability and headroom have been demonstrated.

Retain the existing +6 dB ceiling until that validation occurs.

Do not interpret louder output as inherently better sound quality.

**Engineering note** · Approved core · V2-006, V2-033 · UF-021, UF-023, UF-041. Louder comparisons bias listening. Owner reviews matched listening and monitor versus file protection.

## OD-007 — Recorded musical events

Approved: A.

Record accepted musical events rather than merely requested UI actions.

Include notes already held when recording begins.

Rejected commands may be captured separately for diagnostic purposes but must not be represented as successfully performed musical events.

**Engineering note** · Approved core · V2-007 · UF-005, UF-040. Requests can diverge from sounding notes. Trace held, delayed and stolen notes around capture start.

## OD-008 — Pattern length and timing

Approved: D.

Support configurable pattern lengths beyond the existing four-bar limitation.

Maintain musical phase during delayed execution rather than accumulating timing drift.

Skip missed steps when necessary according to a defined scheduling policy.

Ensure pattern preview and live performance use consistent timing and note-duration behavior.

The maximum pattern length remains unspecified.

**Engineering note** · Approved core · V2-008 · UF-014, UF-015. Late frames must not move future beats. Owner reviews maximum, gates, skip rule and phase tolerance from stalled traces.

## OD-009 — Musical register and pitch limits

Approved: D.

Combine intelligent whole-voicing octave transposition with appropriate UI limits.

Preserve chord intervals rather than independently clamping individual notes.

Apply practical musical and audible register limits to arpeggiator behavior.

Determine exact limits through technical and musical validation.

**Engineering note** · Approved core · V2-009 · UF-016, UF-018. Independent clipping destroys intervals. Owner approves playable bounds and voice priority from sweeps and listening.

## OD-010 — Ninth chord terminology

Approved: D.

Rename the existing 9TH chord color to Add9, or the appropriate minor add9 terminology, while preserving its intended chord formula.

Additional ninth-chord colors are a future harmonic expansion.

Do not silently alter the existing musical formula merely to match the previous label.

**Engineering note** · Approved core · V2-010, V2-039 · UF-016. Names should predict audible harmony. Review formula fixtures and minor spelling.

## OD-011 — Chord transition articulation

Approved: D.

Support selectable transition behaviors including retriggering, common-tone sustain and glide.

Common-tone sustain should preserve the existing envelope state and original velocity of shared notes while newly introduced notes receive their own attacks.

Define consistent behavior across key, color and inversion changes.

Exact interaction controls remain a design task.

**Engineering note** · Approved core · V2-011 · UF-026, UF-018. Shared notes can connect chords without a second attack. Owner reviews control prototypes and ambiguous voice pairings.

## OD-012 — MIDI export fidelity

Approved: C.

Support both simplified harmonic-sketch MIDI export and faithful note-level performance export.

Faithful export should preserve actual accepted pitches, velocities, note durations, offsets, humanization and common-tone sustain behavior.

Define and validate timing tolerances during implementation.

**Engineering note** · Approved core · V2-012 · UF-012, UF-040. Sketching and transcription need different detail. Owner approves tolerance and glide representation from tick and player comparisons.

## OD-013 — Preset library direction

Approved: A.

Develop a refined core library of conventional instrument sounds alongside distinctive experimental presets.

Do not automatically remove unusual instrument presets simply because they are uncommon.

The owner specifically indicated that experimental instrument choices such as bassoon should be retained if they can be made to sound good.

Preset preservation, refinement, replacement and retirement should be informed by technical evidence and iterative human listening.

Establish a dedicated Sound Design Specialist role distinct from the DSP Engineer.

**Engineering note** · Approved core · V2-013 · UF-020, UF-025. Variety and realism merit separate listening judgments. Owner signs reference set and final library.

## OD-014 — Preset transitions

Approved: A, with D as a stretch direction.

Existing notes and effect tails should naturally carry over using the previous preset while newly triggered notes use the newly selected preset.

Validate the performance and resource implications.

Selectable preset-transition behaviors are a stretch goal.

The owner also intends to explore a future looper or minimal four-track recording system.

Preserve architectural flexibility for that future direction without treating it as an immediate V2 implementation requirement.

**Engineering note** · Approved core · V2-014, V2-036, V2-037 · UF-025, UF-017. Abrupt swaps truncate the musical phrase. Measure CPU and memory and escalate any carryover tradeoff to owner.

## OD-015 — Effects development

Approved: D.

Evaluate effects individually and preserve, refine or replace them according to technical evidence and human listening.

Do not mandate blanket replacement of the existing effects system.

Investigate reported chorus, tremolo, reverb, compressor, filter and EQ concerns.

Preserve successful effects behavior.

The owner's desired sonic qualities and listening feedback must inform effect development alongside objective DSP testing.

**Engineering note** · Approved core · V2-015 · UF-024, UF-023, UF-026. Different effects have different failure modes. Owner reviews each disposition after artifact reproduction attempts.

## OD-016 — Multitouch and off-pad behavior

Approved: C.

When multiple color controls are held, restore the remaining held color appropriately when another finger is released.

Chord notes should sustain until physical finger release, including when the finger moves outside its original pad.

Ensure consistent behavior across supported layouts.

Validate these interactions through device playtesting.

**Engineering note** · Approved core · V2-016 · UF-031, UF-002. Finger order should not silence a held chord. Device playtest multiple remaining fingers and cancellation priority.

## OD-017 — Effects audition behavior

Approved: A, with explicit owner instructions.

Audition should provide chord-pad performance while the other thumb manipulates the sound or effect parameter.

The owner described the intended interaction as follows:

The audition feature is designed to have the effect be manipulated by the thumb that is using the color wheel while the other thumb plays the chord. This design philosophy should also carry over into the FX and Sound Designer where applicable and be subject to the handedness orientation toggle if possible.

Treat this two-handed performance model as an important interaction principle.

Do not reinterpret the decision as requiring simultaneous access to both the chord pads and the ordinary color-wheel controls during audition.

Mirror the arrangement for handedness where practical.

**Engineering note** · Approved core · V2-017 · UF-031, UF-032. Players need to hear changes during actual play. Review grip tests and mirroring exceptions.

## OD-018 — Undo and redo

Approved: B.

Support undo and redo for sound-editing operations within the current preset.

Treat continuous gestures as coherent edits rather than generating an undo entry for every intermediate value.

Randomization and reset operations should be undoable.

Maintain preset-specific history.

New edits after undo should invalidate the corresponding redo branch.

**Engineering note** · Approved core · V2-018 · UF-035. Undo should follow the sound being edited. Trace save and restart to agree history lifetime.

## OD-019 — Preset editing and saving

Approved: A, modified by explicit owner instructions.

Maintain independent editing drafts with explicit Save and Save As operations.

Preserve drafts across relevant navigation.

Provide dedicated rename and delete functionality.

The owner explicitly requires an overwrite confirmation dialogue when saving over a default library preset.

Default library presets must therefore be overwritable through an appropriately confirmed operation.

Do not impose a conflicting policy that makes default presets permanently immutable from the user's perspective.

An immutable factory reference and Restore Factory Preset operation may be considered as proposals, but have not been separately approved as binding requirements.

**Engineering note** · Approved core · V2-019, V2-032, V2-040, V2-043 · UF-011, UF-035. Protect experiments while allowing intentional default edits. Owner reviews default deletion, dirty draft lifetime and library update conflicts.

## OD-020 — Workspace recall and navigation

Approved: A, with C as a future preference.

Provide predictable startup behavior, useful recall of recent selections and visible navigation alternatives to gestures.

Where appropriate, support tapping to select, swiping to cycle and long-pressing to access settings.

Do not restore transient keyboard visibility, held notes or active touch gestures after startup or lifecycle transitions.

Configurable fresh-start versus workspace-resume behavior is a future preference.

**Engineering note** · Approved core · V2-020, V2-038 · UF-033, UF-030. Convenient recall must not replay transient actions. Owner selects remembered fields from navigation trials.

## OD-021 — Accessibility and device adaptability

Approved: D.

Develop adaptable and accessible layouts.

Include appropriate touch-target sizing, non-color-only indicators, alternative input methods and screen-reader compatibility where supported.

Provide practical keyboard interaction where appropriate.

Dedicated tablet layouts and advanced external-controller optimization are future expansion directions.

**Engineering note** · Approved core · V2-021, V2-038 · UF-033, UF-042. Grip, vision and device geometry vary. Approve sizing and assistive paths from compact and wide phone trials.

## OD-022 — Partial recording saves

Approved: A.

Preserve incomplete recordings, clearly label their status and attempt recovery of missing data.

Distinguish complete, incomplete, interrupted and recoverable recordings.

Attempt automatic recovery where possible, including after application restart.

Allow playback and export of valid available data.

Never represent an incomplete or unsuccessful persistence operation as a fully successful save.

**Engineering note** · Approved core · V2-022, V2-032 · UF-009, UF-027, UF-028. A surviving asset still has musical value. Fault matrix includes missing, corrupt and shared files and interrupted repair.

## OD-023 — Event-based playback fidelity

Approved: C.

Support both reconstruction using original performance settings and reinterpretation using another preset.

Captured waveform playback remains the authoritative representation of the original recorded sound.

Preserve sufficient performance, instrument and articulation information for faithful event-based reconstruction.

Recognize that nondeterministic synthesis behavior may prevent exact waveform reproduction.

Maintain architectural flexibility for future looping and multitrack recording.

**Engineering note** · Approved core · V2-023, V2-037 · UF-003, UF-012, UF-040. Recorded audio preserves nondeterministic details. Check unavailable samples and fallback labels against replay fixtures.

## OD-024 — Sample formats, library access and playback

Approved: D.

Initially expand audio-format support, user-designated sample folders, preview capabilities and resampling-based speed adjustment.

Progress toward advanced library management and independent pitch/time manipulation.

Candidate formats include WAV, MP3, FLAC, OGG, AIFF and M4A/AAC where technically supported.

Exact codec support requires feasibility validation.

Investigate persistent Android folder permissions, bounded imports and reusable sample-library infrastructure.

Advanced time stretching, pitch shifting and related editing capabilities are staged expansion rather than immediate mandatory requirements.

**Engineering note** · Approved core · V2-024, V2-034, V2-038 · UF-013, UF-034. Reusable sources reduce repetitive importing. Test Android grants, bounded imports, licenses and decoding before owner selects codecs.

## OD-025 — Chord offset range

Approved: D.

Support both extended absolute millisecond offsets and tempo-synchronized offsets.

Determine the appropriate maximum through musical testing.

The discussed 200–250 ms range is a candidate, not a binding numerical requirement.

Define the exact timing semantics and validate their musical usefulness.

**Engineering note** · Approved core · V2-025 · UF-014, UF-012. Absolute feel and rhythmic spacing serve different tempi. Owner chooses maximum, anchor, distribution and tempo rule from musical trials.

## OD-026 — Creative expansion and V2 scope

Approved: E.

Establish a stable foundation before determining the final V2 feature cutoff.

Core V2 requirements include reliability, musical correctness, data integrity and a refined instrument experience.

Candidate V2 expansions include custom chord-color wheels, programmable chord-color sequences, expanded harmonic vocabulary, expressive strumming and visual customization.

Longer-term expansion includes looping, multitrack recording, advanced sample processing and external-controller optimization.

Do not automatically promote candidate features into mandatory release requirements.

Reassess the release scope based on development progress, technical quality and owner approval.

**Engineering note** · Approved core · V2-026, V2-037, V2-039 · UF-001, UF-042. Optional work must not delay core stability. Review risks at M1 and owner cutoff after M4 before release candidacy.

## OD-027 — Release quality gates

Approved: D.

Establish mandatory critical release gates while permitting narrowly controlled noncritical exceptions.

Critical release blockers include:

- Known data loss or corruption.
- Reproducible crashes during supported workflows.
- Stuck notes or uncontrolled audio output.
- Audio route failures requiring application restart.
- Critical memory-safety or security defects.
- Failure to meet approved critical performance targets.

Noncritical exceptions require documented evidence, user impact, available workarounds, explicit owner approval and follow-up tasks.

Use independent QA, DSP, code-review and UX verification alongside human musical evaluation.

The Coordinator may consolidate verification results but cannot override critical release gates or independently authorize release.

The owner retains final release authority.

**Engineering note** · Approved core · V2-027 · UF-037, UF-042. Critical harm cannot be traded for schedule. Assemble candidate evidence and exception log before distribution.

## Precedence and split decisions

OD-002 cancels the former compatibility window, migration corpus as a release prerequisite and Halo conversion (V2-042). OD-019 rules out immutable user defaults (V2-043). OD-007 excludes requested-only histories. OD-008 replaces fixed length, OD-010 replaces the label only, and OD-012 and OD-023 replace single-mode choices. OD-016 resolves off-pad behavior. OD-017 does not require ordinary wheel access. OD-026 supersedes automatic promotion of feature requests.

V2-033 through V2-035 are conditional. V2-036 is stretch. V2-037 and V2-038 are future. V2-039 through V2-041 are proposals. OD-005 keeps valid data and disclosure binding while its implementation remains conditional.
