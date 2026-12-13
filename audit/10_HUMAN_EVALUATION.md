# 10 — Human evaluation

## Scope and provenance
- Evaluation date: 2026-12-13.
- Device: Samsung Galaxy Note 10+; Android 12.
- Application: Chord Lover 0.44.1. Exact APK hash, source commit, audio route/sample rate and measurement conditions were not recorded.
- Seven sections completed as a qualitative owner evaluation. Blank or untested items are not passes.
- This report consolidates owner feedback from the planning conversation; wording is summarized, not a verbatim transcript. HE identifiers and priorities are planning classifications, not independently reproduced defects. FR identifiers capture requested improvements; implementation suggestions are explicitly separated below.
- Companion reports: [architecture](01_ARCHITECTURE.md), [features](02_FEATURE_INVENTORY.md), [DSP](03_DSP_AUDIO.md), [UX](04_UI_UX.md), [code](05_CODE_QUALITY.md), [testing](06_TESTING.md), [reuse](07_REUSABLE_COMPONENTS.md), [rebuild](08_REBUILD_ASSESSMENT.md), [requirements](09_V2_REQUIREMENTS.md).

## 1. Harmony and chord performance
| Item | Assessment | Owner observations |
|---|---|---|
| 1.1 Chord accuracy | Good subjectively | Objective accuracy pending. |
| 1.2 Colors | Good | Good variety; future experimental/custom wheels and programmed color sequences advancing as keys are played. |
| 1.3 Voice leading | Good subjectively | Technical verification pending. |
| 1.4 Inversions | Improve | -1 inversion on third/fourth keys does not work; other cases uncertain. |
| 1.5 Transitions | Improve | Clipping/popping; optional color-change behavior should retain shared notes at original velocity and trigger only newly introduced notes. |
| 1.6 Register | Improve | High octaves fine; low octaves exhibit more clipping/popping. |

## 2. Synthesis and sound design
| Item | Assessment | Owner observations |
|---|---|---|
| 2.1 Presets | Improve | Few instrument types; wants convincing guitar/piano and inventive sounds inspired by Diva and Triple Cheese. Incremental listening feedback desired. Strong attacks after silence clip/pop/stutter more than transitions. Only saw, square and sine considered production-ready. Preset changes should not carry over sound. |
| 2.2 Oscillator controls | Improve | Harmonics works, possibly rename. Noise works; wants alternative noise samples and uploads. Glide sounds right on color changes but not key/interval changes. Drift effect unclear/inaudible. |
| 2.3 ADSR | Good | Works; add vertical attack adjustment. |
| 2.4 Filter | Improve | Consolidate separated filter envelope and FX filter into dedicated section; label graph axes and clarify envelope slider. Cutoff/resonance good; possible quick access. Wants control over cutoff slope (described as Q slider; Q and slope are distinct). |
| 2.5 FX | Improve | FX hub with toggles and dry/wet; consolidate Macros/Character. Compressor presets and graph. Phaser/flanger good. EQ audition fades away. Reverb decent but artifacts and lacks expansive Supermassive-like sounds. Chorus depth/mix above halfway sounds tremolo-like. Tremolo sounds like oscillating filter, with noise dipping below cutoff in sync. |
| 2.6 Master gain | Good with caveat | Increasing volume pops; +6 dB maximum feels low, but do not increase until stable. |
| 2.7 Audio quality | Improve | Generally poor non-sine sounds, clipping/noises more frequent with FX. No unusual background noise; distortion cause uncertain. |
| 2.8 Polyphony | Improve | Chords stutter/trip over one another when max voices beyond halfway; pops unavoidable in observed use. |

Owner endorsed a dedicated Sound Design Specialist agent, separate from DSP engineering, with iterative human listening feedback.

## 3. Performance modes and patterns
| Item | Assessment | Owner observations |
|---|---|---|
| 3.1 Chord mode | Good | Increase maximum offset beyond 50 ms. |
| 3.2 Strum | Good | Natural strum; tone offset percentage unintuitive. Wants expressive harp/guitar mode: quick swipe produces full/hard strum. Release/reverb implications uncertain. |
| 3.3 Arpeggiator | Good | Fun; swing good, percentage label needs improvement. High base octave plus span produces extreme high noises. |
| 3.4 Sequencer | Improve | Smaller/wider rectangular or triangular steps. At 1/32, zigzag top-bottom progression per bar confusing; read left-to-right across top row then bottom row. |
| 3.5 Preview | Good | Preview matches subjectively. |
| 3.6 Rhythm | Good | Satisfactory. |

## 4. Layouts and interaction
| Item | Assessment | Owner observations |
|---|---|---|
| 4.1 Standard | Good | Preserve. |
| 4.2 Radial | Good | Preserve. |
| 4.3 Halo | Improve | Remove; design unsatisfactory. |
| 4.4 Lover | Good | Preserve. |
| 4.5 Two-handed play | Good | Color-wheel bank switch should be reachable by left index finger at top left, while left thumb controls color and right thumb controls key, like a shoulder button. |
| 4.6 Sample section | Improve | Serious layout refactor; underlying functionality generally solid. |
| 4.7 Audition | Good with caveat | Inconsistent EQ and Sound Designer audition. |
| 4.8 Top bar | Improve | Swipe Sound/Play Type to cycle presets/modes; remove settings buttons beneath; long press for settings. Consistent gestures with minimal accidental activation. |
| 4.9 Visual identity | Improve | Barebones MVP; future skins/color themes and more visually interesting, readable controls. |

## 5. Presets and sample management
| Item | Assessment | Owner observations |
|---|---|---|
| 5.1 Saving | Good | Keyboard covers naming modal text box. |
| 5.2 Management | Good with requests | Dedicated rename/delete, Save and Save As, overwrite confirmation should be added. These are requested controls, not verified existing functionality. |
| 5.3 Undo/redo | Improve | Undo appears to work; redo does not. Existing exposed controls are in Craft/FX Craft. |
| 5.4 Import | Improve | Broader file support. Feature audit documents WAV-only import. |
| 5.5 Manipulation | Improve | Messy UI; preview button needed; library button should open user-designated folder; import sometimes stretches UI off screen; displays path rather than filename; Active button unclear; reverse untested; sample speed adjustment needed. |
| 5.6 Library | Improve | Disorganized; search button/field unnecessary in current design; replace with button opening designated folder(s). |
| 5.7 Persistence | Good | Satisfactory in ordinary use. |
| 5.8 Craft/Chaos | Improve | Unpredictability is good and feature useful; outdated lockable parameters, messy UI. Invert locking to explicitly select parameters to randomize. |

## 6. Recording and playback
| Item | Assessment | Owner observations |
|---|---|---|
| 6.1 Recording | Good | Satisfactory. |
| 6.2 Mid-performance capture | Good | Playback starts mid-note. |
| 6.3 Playback | Good | Not particularly useful personally, but users may find it neat. |
| 6.4 Player piano | Good | Satisfactory. |
| 6.5 Library | Good | Satisfactory. |
| 6.6 WAV export | Good | Satisfactory. |
| 6.7 MIDI export | Untested | No accuracy or compatibility claim. |
| 6.8 Live play after playback | Good | Satisfactory. |
| 6.9 Persistence | Good | Satisfactory. |

## 7. Mobile performance and reliability
| Item | Assessment | Owner observations |
|---|---|---|
| 7.1 Touch latency | Good | Slight delay with intensive settings, voices and FX. |
| 7.2 Rapid playing | Good | Same slight delay; no apparent missed inputs. |
| 7.3 Extended sessions | Untested | No result supplied. |
| 7.4 Background/resume | Improve | Exiting and reentering opens keyboard; locking/unlocking screen seems fine. |
| 7.5 Audio route | Improve | Plugging/unplugging earbuds kills all audio; force stop and reopen required. |
| 7.6 Demanding presets | Good | Subject to audio artifacts and latency reported elsewhere. |
| 7.7 Resources | Good | Noticeable but acceptable battery drain; no noticeable heating. |
| 7.8 Stability | Good | Crashes uncommon. |

## Human finding register
All entries are owner observations or usability findings, not root-cause diagnoses. Priority is proposed (Critical/High/Medium), subject to reconciliation with technical audits.

| ID | Finding | Priority | Item |
|---|---|---|---|
| HE-001 | Negative inversion on third/fourth keys | High | 1.4 |
| HE-002 | Transition clipping/popping | High | 1.5 |
| HE-003 | Low-register artifacts | High | 1.6 |
| HE-004 | Strong attack artifacts after silence | High | 2.1 |
| HE-005 | Preset sound carryover | High | 2.1 |
| HE-006 | Glide behavior differs across transition types | Medium | 2.2 |
| HE-007 | Drift effect unclear | Medium | 2.2 |
| HE-008 | Reverb artifacts | High | 2.5 |
| HE-009 | Chorus tremolo-like behavior | High | 2.5 |
| HE-010 | Tremolo/filter-like behavior | High | 2.5 |
| HE-011 | Master gain adjustment pops | High | 2.6 |
| HE-012 | FX-associated audio artifacts | Critical | 2.7 |
| HE-013 | Polyphony stutter/pops | Critical | 2.8 |
| HE-014 | Extreme high arpeggiator noises | Medium | 3.3 |
| HE-015 | Sequencer zigzag reading order | Medium | 3.4 |
| HE-016 | Sample layout usability | Medium | 4.6 |
| HE-017 | Inconsistent audition | Medium | 4.7 |
| HE-018 | Toolbar gesture usability | Medium | 4.8 |
| HE-019 | Color bank switch reachability | Medium | 4.5 |
| HE-020 | Keyboard obscures preset naming | Medium | 5.1 |
| HE-021 | Redo appears broken | High | 5.3 |
| HE-022 | Import stretches UI offscreen | High | 5.5 |
| HE-023 | Full path instead of filename | Medium | 5.5 |
| HE-024 | Active control unclear | Medium | 5.5 |
| HE-025 | Outdated Craft/Chaos parameters | Medium | 5.8 |
| HE-026 | Latency increases under load | High | 7.1–2 |
| HE-027 | Keyboard opens on app resume | Medium | 7.4 |
| HE-028 | Audio lost on earbud route change | Critical | 7.5 |

## Feature request register
These 50 planning entries retain previously assigned IDs. Some are refinements inferred from owner feedback rather than approved implementation specifications.

| ID | Requested outcome | Item |
|---|---|---|
| FR-001 | Experimental color wheel | 1.2 |
| FR-002 | Custom color wheels | 1.2 |
| FR-003 | Programmed color sequences advancing on key play | 1.2 |
| FR-004 | Optional common-tone sustain with original velocity | 1.5 |
| FR-005 | Expand preset variety | 2.1 |
| FR-006 | Improve realistic instrument presets | 2.1 |
| FR-007 | Inventive synthesis presets | 2.1 |
| FR-008 | Reconsider Harmonics naming | 2.2 |
| FR-009 | Alternative noise sources and user import | 2.2 |
| FR-010 | Glide across key/degree/interval changes | 2.2 |
| FR-011 | Vertical ADSR attack adjustment | 2.3 |
| FR-012 | Consolidated filter section | 2.4 |
| FR-013 | Graph axes and modulation explanation | 2.4 |
| FR-014 | Filter slope control | 2.4 |
| FR-015 | Expansive reverb capability | 2.5 |
| FR-016 | Reevaluate master gain ceiling after stability | 2.6 |
| FR-017 | FX hub | 2.5 |
| FR-018 | Per-effect bypass | 2.5 |
| FR-019 | Per-effect dry/wet | 2.5 |
| FR-020 | Consolidate Macros/Character | 2.5 |
| FR-021 | Compressor presets | 2.5 |
| FR-022 | Compressor graph | 2.5 |
| FR-023 | Consistent EQ audition | 2.5 |
| FR-024 | Increase chord offset maximum | 3.1 |
| FR-025 | Meaningful strum offset units | 3.2 |
| FR-026 | Expressive swipe strum | 3.2 |
| FR-027 | Clarify swing labels | 3.3 |
| FR-028 | Manage extreme arpeggiator register | 3.3 |
| FR-029 | Compact sequencer steps | 3.4 |
| FR-030 | Row-wise sequencer reading order | 3.4 |
| FR-031 | Remove Halo layout | 4.3 |
| FR-032 | Index-accessible color bank switch | 4.5 |
| FR-033 | Redesign sample section | 4.6 |
| FR-034 | Consistent audition throughout | 4.7 |
| FR-035 | Swipe Sound to cycle presets | 4.8 |
| FR-036 | Swipe Play Type to cycle modes | 4.8 |
| FR-037 | Long press for settings | 4.8 |
| FR-038 | Remove redundant settings buttons | 4.8 |
| FR-039 | Skins and color themes | 4.9 |
| FR-040 | More expressive/readable controls | 4.9 |
| FR-041 | Preset rename/delete | 5.2 |
| FR-042 | Save and Save As | 5.2 |
| FR-043 | Overwrite confirmation | 5.2 |
| FR-044 | Broader audio import formats | 5.4 |
| FR-045 | Sample preview | 5.5 |
| FR-046 | User-designated sample folders | 5.5–6 |
| FR-047 | Sample playback speed | 5.5 |
| FR-048 | Consolidated sample browsing | 5.6 |
| FR-049 | Explicit randomization selection | 5.8 |
| FR-050 | Craft/Chaos UI redesign | 5.8 |

## Preservation and verification
Preserve musical harmony/voice-leading behavior subject to objective verification, Standard/Radial/Lover, natural strum, arp swing, rhythm, basic ADSR, cutoff/resonance, noise, working phaser/flanger, ordinary preset persistence, useful randomization, recording/playback/player piano and WAV export. Preserve responsive touch behavior while improving demanding patches. Halo removal needs saved-setting migration.

Required follow-up:
- Independent harmony oracle covering all keys, scales, degrees, colors, inversions and voice-leading; rendered pitch and low-register checks.
- Reproduce audio artifacts with deterministic traces, distinguish clipping, discontinuities, underruns, voice ownership, aliasing and FX behavior; measure callback and touch-to-audio latency on device.
- Verify preset switching, gain smoothing, glide, drift, sample reverse/speed, redo, import errors, keyboard/insets and multi-touch behavior.
- Test Android background/resume, earbud connect/disconnect, route changes and recovery without restart; verify actual audio after each transition.
- Verify extended sessions, thermal/battery behavior, recording durability under failure, MIDI content/timing/velocity and mid-held note representation. Subjective success does not close technical audit findings.
- Cross-reference HE/FR with 01–09; retain distinct evidence and avoid duplicate implementation tasks. Relevant starting points include DSP-01/02/04/08/11, ARCH-03/07/09, FEAT-01/02/03/04/06/14, UX-01/05/06/11, QA-02/03/07/09. These are candidate relationships, not confirmed identical root causes.

## Proposed planning decisions (not owner-approved specifications)
- Retain existing codebase; incremental refactoring with selective subsystem replacement only when measured evidence justifies it, as recommended in 08.
- P0: test infrastructure, audio stability, durability, route recovery. P1: synthesis correctness, polyphony, latency, FX and harmony verification. P2: Sound Designer, sample management, FX hub and sequencer redesign. P3: production presets and expressive performance. P4: experimental wheels/sequences and skins.
- Sample browser/editor/layer separation; persistent Android directory permissions; candidate formats MP3, FLAC, OGG, AIFF, M4A/AAC with explicit conversion/errors. Resampling-first is a suggestion; pitch-preserving time stretch remains optional. Exact formats and speed semantics require approval.
- Candidate chord offset 200–250 ms, adaptive arp limits, separate filter Q and slope controls, gesture arbitration and accessible design system. Exact behavior and limits require approval.
- Craft/Chaos shared parameter registry, group selection and Select/Deselect All are suggestions. Preserve creative unpredictability.
- DSP Engineer owns correctness/stability; owner-endorsed Sound Design Specialist owns creative preset development with human listening approval. Product/UX agents define implicit workflows; QA verifies regressions.
- No application changes are authorized by this report. Human evaluation is complete as a planning phase, not a certification of all functionality. Reconcile requirements and approve strategy before implementation.
