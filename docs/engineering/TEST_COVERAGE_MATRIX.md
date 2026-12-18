# V2 coverage at the Phase 10 design gate

Each row joins the [specification](../planning/V2_PRODUCT_SPECIFICATION.md) to its [roadmap](../planning/DEVELOPMENT_ROADMAP.md) allocation. Apply the [route contracts](TESTING_ARCHITECTURE.md) for steward, workstream, lane, oracle, refusal, evidence and repeats. Take the union across indirect consumers. The [gate checklists](QUALITY_GATE_CHECKLISTS.md) apply throughout. Trials are planned deltas, never attestations. Review P-01–08 before first change even when the allocation is later.

**Evidence key.** Partial requires an identifiable test assertion or build check on a constituent behavior or prerequisite, even if narrower than the acceptance trial. B (Linux audit, provenance and native builds), N (native core), G (gestures), D (Sound Designer and fade controls) and I (icon preview) ran on pinned main. W (smoke) and R (recordings) indicate source inspection only, unavailable on Linux. Gap means no such check supports the required behavior. Merely entering a mode, inspecting production code or asserting a superseded outcome gives no credit. Only observed results on an identified host establish the exercised behavior there. No whole V2 row earns acceptance here. Yes marks a specific human or owner judgment in addition to technical review. Device operation always needs supervision. Deferred rows preserve investigations or choices without requiring implementation. Conditional rows require the specified safeguards and evidence only. M5 may be empty. Retired items are scope checks only.

**Accounting.** Of 83 allocations, 46 are partial and 37 gaps. Of the partials, 34 use executed probes alone, ten use inspected test source alone (eight R and two WR), and two mix both (NW and RI). Seven more rows are deferred and two retired. Human prompts include inherited OD-008 policy on P-03 and A-04 and audible confirmation on T-04. A dash never cancels inherited review.

| Boundary | Existing assertion and limit |
|---|---|
| **V2-025** | [Core](../../native/tests/core_tests.cpp) 171–173 reads back 18 ms. [Gestures](../../godot/tests/gesture_test.gd) 838–853 sends 23 ms to FakeSynth, checks the label and clears it for Strum. Neither establishes accepted spacing, tempo sync or faithful ticks. |
| **V2-012** | [Recordings](../../godot/tests/recordings_test.gd) 57 inspects four MIDI header bytes. Track contents and timing remain unverified. |
| **V2-018** | [Sound Designer](../../godot/tests/sound_designer_test.gd) 271–274 checks one more history entry after Craft. Undo, redo and branching across presets remain open. |
| **V2-030** | Core 108–113 checks degree I inversions. HE-001 on III and IV still needs the full comparison. |
| V2-008 and V2-013 | Gestures 792–794 requires four bars. Replace that historical expectation when testing longer patterns. Test start/stop cannot verify phase. Bassoon fields at 621–662 cannot establish OD-013 listening judgment. |

**Source key.** Direct OD, UF and HE links include both specification citations and the reverse [traceability register](../planning/REQUIREMENTS_TRACEABILITY.md). Follow each UF to the original ARCH, FEAT, DSP, UX, CODE or QA ID and each HE to its primary UF there. A dash inherits the specification source column and linked preservation family. Keep the original evidence strength. Audit 08 N1/N2 enter through UF-040/041. Follow CODE-09 via O-04 for dynamic callers, preview, export and original-file safety before any removal. Retain if uncertain. Track NATIVE-REV-001 under T-07 and SPEC-REV2-001 under A-04/P-03.

**Acceptance.** With all pins fetched, run [validate.py](../../tools/phase10/validate.py). Independent QA should delete and duplicate a row, move a gate, erase a finding and promote a future item in disposable copies. Require rejection. Then manually follow each route to a real expected result, adverse case and retained observation before claiming coverage. Reconcile changes to the authorities before updating counts.

| ID | Commitment | Gate | Sources | Routes | Current | Human | Planned trial or exclusion |
|---|---|---|---|---|---|---|---|
| V2-001 | Approved P0 | M0 | OD-001, UF-037, UF-039 | Build Device Bridge | Partial B | – | Review portability, install arm64 and prove mapped Windows mixing |
| V2-002 | Approved P0 | M1 | OD-002, UF-003, UF-010 | Store Device | Gap | – | Hash V1 before upgrade, denial and restart without readers |
| V2-003 | Approved P0 | M1 | HE-026, OD-003, UF-017, UF-042 | Load Device | Gap | Yes | Match v0.44.1 sessions across tiers, loads, power and routes |
| V2-004 | Approved P0 | M1 | HE-028, OD-004, UF-008, UF-019 | Device Take | Gap | Yes | Disconnect in capture, retain label and hear subsequent live notes |
| V2-005 | Conditional P0 | M1 | OD-005, UF-027 | Take Load | Gap | Yes | Throttle writer, reconcile gaps versus cutoff and disclose loss |
| V2-006 | Approved P1 | M4 | HE-011, OD-006, UF-021, UF-023, UF-041 | Signal Ear | Partial N | Yes | Compare hot and quiet, click and file, unity and +6 dB |
| V2-007 | Approved P0 | M1 | OD-007, UF-005, UF-040 | Take Bridge | Gap | – | Seed held voices at REC, omit rejected changes after reopen |
| V2-008 | Approved P1 | M2 | HE-015, OD-008, UF-014, UF-015 | Time Store | Gap | Yes | Reopen beyond four bars, skip stalls and preserve beat phase |
| V2-009 | Approved P1 | M2 | HE-001, HE-014, OD-009, UF-016, UF-018 | Pitch Ear | Partial N | Yes | Sweep register endpoints, preserve intervals or reject impossible choices |
| V2-010 | Approved P1 | M2 | OD-010, UF-016 | Pitch UI | Partial N | Yes | Compare 9TH pitches before Add9 relabel including minor and replay |
| V2-011 | Approved P1 | M2 | HE-006, HE-007, OD-011, UF-018, UF-026 | Pitch Signal Ear | Partial N | Yes | Check attacks, sustained velocity and glide across inversions |
| V2-012 | Approved P1 | M2 | OD-012, UF-012, UF-040 | MIDI Take | Partial R | Yes | Parse sketch chords and faithful humanized offsets independently |
| V2-013 | Approved P3 | M4 | OD-013, UF-020, UF-025 | Ear Library Signal | Gap | Yes | Review core and experimental batches including bassoon by merit |
| V2-014 | Approved P1 | M4 | HE-005, OD-014, UF-017, UF-025 | Signal Load Ear | Gap | Yes | Isolate previous tails and new attacks through repeated swaps |
| V2-015 | Approved P1 | M4 | HE-006, HE-007, HE-008, HE-009, HE-010, OD-015, UF-023, UF-024, UF-026 | Signal Ear | Partial N | Yes | Sweep each effect against bypass and judge Drift audibility |
| V2-016 | Approved P2 | M3 | OD-016, UF-002, UF-031 | Touch UI | Partial G | Yes | Cross pad boundaries, vary lift order and restore held color |
| V2-017 | Approved P2 | M3 | HE-017, OD-017, UF-031, UF-032 | Touch UI | Partial D | Yes | Hold EQ and play pads mirrored, refuse transport leakage |
| V2-018 | Approved P2 | M3 | HE-021, OD-018, UF-035 | Library UI | Partial D | Yes | Undo drag, randomize and reset across presets, branch only one |
| V2-019 | Approved P2 | M3 | OD-019, UF-011, UF-035 | Library Store | Gap | Yes | Cancel then confirm default overwrite, retry failed Save As |
| V2-020 | Approved P2 | M3 | HE-018, HE-019, HE-020, HE-027, OD-020, UF-030, UF-033 | Touch UI | Partial G | Yes | Trial toolbar shortcuts and visible paths without reviving touches |
| V2-021 | Approved P2 | M3 | HE-018, HE-019, HE-020, HE-027, OD-021, UF-033, UF-042 | Touch Device | Gap | Yes | Check reader values, focus, cutouts and non-color alternatives |
| V2-022 | Approved P0 | M1 | OD-022, UF-009, UF-027, UF-028, UF-040 | Take Store | Partial R | – | Break assets independently, interrupt repair and preserve valid parts |
| V2-023 | Approved P1 | M2 | OD-023, UF-003, UF-012, UF-040 | Take Library Ear | Partial R | Yes | Replace same-name patch, compare original and alternate event replay |
| V2-024 | Approved P2 | M3 | HE-016, HE-022, HE-023, HE-024, OD-024, UF-013, UF-034 | Library Device | Partial N | Yes | Revoke folder, preview without assignment and check linked pitch/time |
| V2-025 | Approved P1 | M2 | OD-025, UF-012, UF-014 | Time MIDI | Partial NG | Yes | Compare accepted absolute and synced spacing across tempi and faithful ticks |
| V2-026 | Approved P0 | M1 | OD-026, UF-001, UF-042 | Release | Gap | Yes | Record M1 risks and accept empty owner selection after M4 |
| V2-027 | Approved P0 | M6 | OD-027, UF-037, UF-042 | Release Device | Gap | Yes | Reject critical waiver and incomplete noncritical exception |
| V2-028 | Approved P2 | M3 | OD-002 | UI Touch | Partial G | Yes | Check startup without Halo on three mirrored retained layouts |
| V2-029 | Approved P0 | M1 | HE-002, HE-003, HE-004, HE-012, HE-013, HE-026, UF-017, UF-018, UF-023 | Signal Load Ear | Partial N | Yes | Align strong attacks, low notes and FX pops with callback traces |
| V2-030 | Approved P1 | M2 | HE-001, HE-014, UF-016 | Pitch Bridge | Partial N | Yes | Compare degree three and four negative inversion through replay |
| V2-031 | Approved P2 | M3 | HE-015, HE-016, HE-018, HE-019, HE-020, HE-022, HE-023, HE-024, HE-027, UF-015, UF-033, UF-034 | Touch Library | Gap | Yes | Check index reach, Active predictions, grid order and naming keyboard |
| V2-032 | Approved P0 | M1 | OD-019, OD-022, UF-011 | Store MIDI | Gap | – | Cancel concurrent writes, deny retry, reopen prior readable data |
| V2-033 | Conditional P1 | After M4 | OD-006 | Signal Ear | Deferred | Yes | Hold +6 dB unless separate post-stability trials and approval |
| V2-034 | Conditional P2 | M3 | OD-024 | Library Device | Gap | Yes | Cross-check six codec families for decode, license and import limits |
| V2-035 | Conditional P0 | M4 | OD-001, OD-003 | Load Build | Gap | Yes | Approve measured limits, separately evaluate optional Linux mapping |
| V2-036 | Stretch P4 | After M4 | OD-014 | Signal Ear | Deferred | Yes | Only trial selectable transitions with measured switch costs |
| V2-037 | Future expansion P4 | After M4 | OD-014, OD-023, OD-026 | Take Store | Deferred | Yes | Review future independent tracks against timestamp ownership |
| V2-038 | Future expansion P4 | After M4 | OD-020, OD-021, OD-024 | Touch Library | Deferred | Yes | Review later layouts, startup, controller and independent pitch prototypes |
| V2-039 | Proposed P4 | M5 review | OD-010, OD-026 | Pitch Time Touch | Deferred | Yes | If selected test new colors, expressive strum and readable themes |
| V2-040 | Proposed P4 | M3 review | OD-019 | Library Store | Deferred | Yes | Prototype reversible factory restore preserving confirmed edits |
| V2-041 | Proposed P4 | M3 review | HE-025, UF-036 | Library Touch | Deferred | Yes | Compare seeded explicit inclusion to Craft and Chaos locks |
| V2-042 | Superseded P4 | Retired | OD-002 | Store UI | Retired | – | Reject mandatory readers, conversion and Halo migration gates |
| V2-043 | Superseded P4 | Retired | OD-019 | Library | Retired | – | Reject immutable defaults, retain explicit overwrite confirmation |
| V2-P-01 | Approved P1 | M2 | — | Pitch Bridge | Partial NW | – | Compare adapter to oracle across banks, tonics and leading |
| V2-P-02 | Approved P2 | M3 | UF-002 | Touch UI | Partial G | Yes | Acquire before release, test priority and inversion cancel or commit |
| V2-P-03 | Approved P1 | M2 | UF-015 | Time Library | Partial G | Yes | Replay four modes and masked steps, preserve four factory patterns |
| V2-P-04 | Approved P3 | M4 | — | Library Signal Ear | Partial ND | Yes | Round-trip 15 factories, full custom fields, locks and scoped resets |
| V2-P-05 | Approved P1 | M3 | — | Library Signal | Partial N | – | Compare two layers, reverse, pitch, eligibility and favorites |
| V2-P-06 | Approved P2 | M2 | — | Take Signal | Partial N | – | Verify click accents, unity, instrument stereo and ten-minute stop |
| V2-P-07 | Approved P1 | M2 | UF-003 | Take MIDI Store | Partial R | – | Replay moved, repaired and orphan takes, parse both exports |
| V2-P-08 | Approved P2 | M3 | — | Device UI | Partial G | Yes | Exercise 8–64 voices, burst rollback, haptics and route fallback |
| V2-F-01 | Approved P0 | M1 | UF-004 | Core Library | Partial N | – | Reject short or inconsistent frames, preserve valid padded downmix |
| V2-F-02 | Approved P0 | M1 | UF-005, UF-006 | Core Device | Gap | – | Wrap at 0–12 free slots, require atomic gesture and full-ring panic |
| V2-F-03 | Approved P0 | M1 | UF-009 | Store Take | Partial R | – | Fail WAV, timeline and rename separately and reopen after retry |
| V2-F-04 | Approved P0 | M1 | UF-010 | Store Library | Gap | – | Short-write each non-take store and expose unsaved selection |
| V2-F-05 | Approved P0 | M1 | UF-012 | MIDI Store | Partial R | – | Reject tempo-only success, gate formats by readable content |
| V2-F-06 | Approved P0 | M1 | UF-011 | Store Take | Gap | – | Fail one deletion, reconcile survivors and protect shared audio |
| V2-F-07 | Approved P2 | M3 | UF-030 | Touch UI | Gap | – | Move past both BPM thresholds without toggling click |
| V2-F-08 | Approved P2 | M3 | UF-011 | Library UI | Gap | – | Edit A then undo on B, compare target ID and name |
| V2-F-09 | Approved P1 | M2 | UF-014 | Time | Gap | Yes | Compare Test/live gates at both resolutions including 120 BPM |
| V2-F-10 | Approved P1 | M1 | UF-014, UF-029 | Bridge Device UI Time | Gap | – | Force fallback at 44.1/48 kHz. Check one-second frame count, position delta against frames/negotiated rate and visible rate/backend after each route change. Reject unsupported extended names |
| V2-F-11 | Approved P1 | M4 | — | Signal Ear | Gap | Yes | Restore missing partials and verify mute, delay and pitch bounds |
| V2-S-01 | Approved P0 | M1 | UF-013 | Library Store | Gap | – | Collide sanitized names in one second, reject oversized decode |
| V2-S-02 | Approved P0 | M1 | HE-015, UF-011, UF-015, UF-028 | Store Library | Partial R | – | Validate nested versions, masked steps and siblings through repair |
| V2-S-03 | Approved P1 | M2 | UF-012, UF-040 | Take MIDI | Partial R | – | Align held chord, cut, Waterfall and fallback disclosure to PCM |
| V2-S-04 | Approved P2 | M3 | UF-029 | UI Device | Gap | – | Compare instructions to Stop, explicit export, banks and formats |
| V2-S-05 | Approved P0 | M1 | HE-028, UF-019 | Device Take | Gap | – | Exhaust retries, show recovery and check single callback owner |
| V2-A-01 | Approved P0 | M1 | UF-001, UF-008 | Core Device | Partial N | – | Trace serialized producer and quiescence before route handover |
| V2-A-02 | Approved P1 | M2 | UF-007 | Bridge Store | Gap | – | Compare each extracted boundary against unchanged scene fixtures |
| V2-A-03 | Approved P0 | M1 | UF-006 | Core Bridge | Partial N | – | Count accepted snapshots and check compressor, phaser and flanger |
| V2-A-04 | Approved P1 | M1 | OD-007, OD-022, OD-023, UF-012, UF-014, UF-027, UF-040 | Take Time | Gap | Yes | Reconcile rendered order through loss, restart and M2 replay |
| V2-A-05 | Approved P0 | M1 | UF-015 | Store Library | Gap | – | Replace by identity, survive interruption and retain last readable version |
| V2-D-01 | Approved P1 | M4 | UF-020 | Signal Ear | Gap | Yes | Measure G4 partials and DC, review detuned instruments |
| V2-D-02 | Approved P1 | M4 | HE-011, UF-021, UF-041 | Signal Ear | Partial N | Yes | Align gain steps and residuals to unchanged monitor and file |
| V2-D-03 | Approved P1 | M4 | UF-022 | Signal Library | Gap | – | Sweep delay impulses, low strings, aliasing and fractional loops |
| V2-D-04 | Approved P1 | M2 | HE-013, UF-018 | Core Pitch Ear | Partial N | Yes | Steal, reacquire and release stale owner without muting replacement |
| V2-D-05 | Approved P0 | M1 | HE-026, UF-006, UF-017 | Load Device Core | Gap | – | Trace callback frees at slot reuse under swaps, floods and capture |
| V2-U-01 | Approved P2 | M3 | — | Library Touch | Gap | Yes | Display resolved target and draft state before replacement |
| V2-U-02 | Approved P2 | M3 | — | Touch UI | Partial D | Yes | Verify real second-touch capture and filters after dismissal |
| V2-U-03 | Approved P2 | M3 | UF-015, UF-031 | Touch UI | Partial G | Yes | Cross grid strokes and cancel modal with remaining fingers |
| V2-U-04 | Approved P2 | M3 | — | Touch Device | Gap | Yes | Observe unaided play, library, key swipe, reset and export |
| V2-T-01 | Approved P1 | M3 | HE-017, UF-032 | UI Touch | Partial D | Yes | Separate alpha completion from frame responsiveness and input capture |
| V2-T-02 | Approved P0 | M0 | UF-038 | Signal Core | Partial BN | – | Verify every demo frame and independent writer across rate/block cases |
| V2-T-03 | Approved P0 | M1 | UF-027 | Take Store | Partial N | – | Force final publication race, restart and reconcile drop counts |
| V2-T-04 | Approved P0 | M1 | UF-038 | Bridge Take | Partial WR | Yes | Require fresh morph, advancing playback, late highlights and live return |
| V2-T-05 | Approved P1 | M2 | UF-038 | MIDI UI Device | Partial RI | – | Parse whole track, drag over Delete and inspect installed icon |
| V2-T-06 | Approved P0 | M1 | UF-042 | Load Device | Gap | – | Run ten-minute capture, extended soak and repeated background cycles |
| V2-T-07 | Approved P1 | M2 | HE-001, HE-014, UF-016 | Core Pitch | Partial N | – | Prove 12-entry invariant before warning disposition |
| V2-I-01 | Approved P0 | M0 | UF-038 | Build | Partial B | – | Resolve all writable paths per process, reject shared state |
| V2-I-02 | Approved P0 | M0 | UF-039 | Build Core | Partial B | – | Rebuild both configs, challenge inputs, logs, signals and shutdown |
| V2-I-03 | Approved P0 | M0 | UF-037 | Build Bridge | Partial WR | – | Require mapped Windows DLL, mixer progress and all five exits |
| V2-I-04 | Approved P0 | M6 | UF-037 | Release Device | Gap | Yes | Match signed release hash through clean and upgrade on both tiers |

## Finding index

Primary mappings from audits 01–06, 08 and 10. Use the UF key to find the trial rows above. The traceability register retains secondary links and source-specific dispositions. UF-042 tracks untested items including reverse, extended sessions, external MIDI and assistive input.

| Unified finding | Original IDs |
|---|---|
| UF-001 | ARCH-01 |
| UF-002 | Audit 07 shared gestures and layout preservation |
| UF-003 | ARCH-02 |
| UF-004 | CODE-01 |
| UF-005 | ARCH-03, DSP-01, CODE-02, QA-03 |
| UF-006 | ARCH-04, DSP-05, CODE-06 |
| UF-007 | ARCH-06, CODE-07 |
| UF-008 | ARCH-07 |
| UF-009 | FEAT-01, CODE-03, QA-01 |
| UF-010 | ARCH-08, FEAT-06, UX-02 |
| UF-011 | FEAT-15, UX-01, UX-10 |
| UF-012 | FEAT-02, FEAT-03, FEAT-08, FEAT-10, UX-03 |
| UF-013 | FEAT-07, CODE-05 |
| UF-014 | ARCH-05, FEAT-04, FEAT-05, DSP-10 |
| UF-015 | FEAT-11, HE-015 |
| UF-016 | FEAT-09, DSP-12, HE-001, HE-014 |
| UF-017 | ARCH-11, ARCH-12, DSP-04, HE-026 |
| UF-018 | DSP-08, HE-013 |
| UF-019 | FEAT-14, DSP-11, QA-09, HE-028 |
| UF-020 | DSP-03 |
| UF-021 | DSP-02, HE-011 |
| UF-022 | DSP-06, DSP-07 |
| UF-023 | HE-002, HE-003, HE-004, HE-012 |
| UF-024 | HE-008, HE-009, HE-010 |
| UF-025 | HE-005 |
| UF-026 | HE-006, HE-007 |
| UF-027 | DSP-09, CODE-04 |
| UF-028 | CODE-10 |
| UF-029 | FEAT-12, FEAT-13, CODE-09 |
| UF-030 | UX-04 |
| UF-031 | UX-05, UX-07 |
| UF-032 | ARCH-10, UX-11, HE-017 |
| UF-033 | UX-08, UX-09, HE-018, HE-019, HE-020, HE-027 |
| UF-034 | HE-016, HE-022, HE-023, HE-024 |
| UF-035 | UX-06, HE-021 |
| UF-036 | HE-025 |
| UF-037 | ARCH-09, QA-02, QA-08 |
| UF-038 | QA-04, QA-05, QA-06, QA-07 |
| UF-039 | CODE-08 |
| UF-040 | N1 |
| UF-041 | N2 |
| UF-042 | Untested hardware and workflows |
