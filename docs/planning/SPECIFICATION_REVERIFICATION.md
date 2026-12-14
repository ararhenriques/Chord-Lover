# Independent Phase 6 specification reverification

**PASS WITH NONBLOCKING FINDINGS**

Agent 12 recommends Phase 6 planning approval. Both original blockers are closed. The first foundation handoff now requires the relevant behavioral baselines and an M1 recording contract that survives restart. Five findings close in full. SPEC-REV-003 meets Agent 10's independent drift test but leaves a mode change untested under this review's additional interaction criterion. Assign SPEC-REV2-001 to timing and musical QA for owner review before M2 timing acceptance. No approval of that follow-up, implementation or release is presumed.

## Review boundary and method

Fetched remote heads from origin and verified this direct parent chain, oldest first.

| Reference | Commit |
|---|---|
| main | `2c18c6e6ed6e1a962660034501276d25782e7f26` |
| docs/v2-product-spec | `1629c79350a80ced0ab47eba8895310cf393fd76` |
| review/agent-10-spec | `c46abb0eac6507bdb4fc7ce782b36c3b87d830af` |
| Agent 11 correction | `7862ee2b2e932512422cc22cb1d304bd4ff9fedc` |
| remediation/agent-11-spec remote HEAD | `b870b0f2c0e2588a0ba8cdb24e5fc599cf11b53c` |

Branched review/agent-12-spec-reverification at the last row. The three-dot diff from Agent 10 contains 203 additions and 63 deletions, all in docs/planning. It modifies the roadmap, strategy, evidence queue, traceability, correction register and specification, adding the remediation report. Whitespace checks passed. AGENTS.md, audits, owner record, original review, application and tests are unchanged.

I used [Agent 10's findings](SPECIFICATION_REVIEW.md#findings-in-severity-order) and the original [register](SPECIFICATION_CORRECTIONS.md) criteria as the test basis. I checked the changed text against audits 09–11, original technical sources and selected application paths, then compared the results with [Agent 11's report](SPECIFICATION_REMEDIATION.md). I parsed Markdown rows by ID, compared source sets and assignments, and tried to satisfy each written gate with a defective example. Results below are document walkthroughs. References use the reviewed head.

- S is the [product specification](V2_PRODUCT_SPECIFICATION.md).
- R is the [roadmap](DEVELOPMENT_ROADMAP.md).
- G is the [strategy](DEVELOPMENT_STRATEGY.md).
- T is [traceability](REQUIREMENTS_TRACEABILITY.md).
- Q is the [evidence queue](OPEN_DECISIONS.md).

## SPEC-REV-001 · VERIFIED CLOSED · High, former blocker

Audit 09 Dependencies, R Before refactoring, S Existing instrument and playback and G Characterization and comparison jointly require versioned inputs and actual outputs on the unchanged build, configuration and reviewer. R inventories all families at M0. M1 entry requires every affected baseline. Later work must supply outstanding cases before first touch, including indirect consumers and newly added dependencies.

| V2 family | Missing evidence that stops the example change | Comparison gates |
|---|---|---|
| P-01 | Native and adapter pitches across voicings before dispatch extraction | M2 |
| P-02 | Mirrored handoff, lift and draft traces before input routing | M3 |
| P-03 | Mode events, swing, masked steps and library actions before producers or pattern stores | M2 and M3 grid |
| P-04 | Patch fields, renders, locks and history before snapshot delivery | M3 edits and M4 sound |
| P-05 | Two-layer decode, flags and loop renders before swaps or import | M3 |
| P-06 | Click, gain, PCM, drops and timeline before capture changes | M1 and M2 |
| P-07 | Take variants, advancing highlights, library actions and parsed files before recovery or export | M1 and M2 |
| P-08 | Recall, haptics, cap, rollback and routes before driver changes | M1 and M3 |

**Bypass attempt.** Give WS02 a V2-003 benchmark and an admission test but omit the P-04 patch fixture. R blocks snapshot changes even though final sound acceptance is M4. A swap affecting samples also needs P-05. Independent oracle preparation can continue. R M1 dependency order requires V2-F-01 before V2-S-01, both V2-A-01 and V2-F-02 before V2-A-03, A-04 or new producers, and V2-A-05 before F-03–06, destructive edits, retries or library redesign.

G requires parity for successes after each change and at integration, corrective assertions for defects, decision-backed replacement of superseded behavior and investigation before changing uncertain behavior. Cloud native, compatible Godot, render and file tests suffice within their scope. Binding and mixer checks require mapped Windows, physical touch, routes and lifecycle require Android. Missing evidence stays pending. V2-002/042 and R IR-14 protect originals while permitting clean formats.

## SPEC-REV-002 · VERIFIED CLOSED · Medium, former blocker

S M1 capture contract, V2-007/022, R M1 dependency order and Q OD-005/007 put the authoritative fixture before durable integration. V2-A-03 delivery precedes snapshot binding. WS02 and WS03 compare in memory, then reopen under V2-T-03/04 before M1 exit. This resolves audit 08 N1 and audit 11 UF-040 at the requirements level.

| Counterexample | Required result at M1 |
|---|---|
| Request admitted and queued, then cancelled before sounding | Admission alone cannot create a note. A phantom onset fails render comparison. Rejection also yields no performed event. |
| Chord already sounding at REC | Seed owners and original velocities at zero without retrigger. Partial lift preserves shared notes. Distinguish effective release from decay. |
| Deferred attack crosses REC or interruption | Enter only at rendered onset. Cancel outstanding starts at interruption, close sounding holds at the boundary and retain the label. |
| Stolen slot reused, old owner releases | Record theft and keep the replacement alive. A stale release fails ownership comparison. |
| Same-name preset replaced after save | Resolve versioned initial and changed patches with values and sample references. A mutable name fails. Disclose missing sound and retain surviving events. |
| Partial save followed by restart | Attempt repair, retain interrupted status and verify required assets before declaring completion. Offer surviving PCM playback/export or identified event reconstruction and MIDI with notes. Preserve recovery material if neither survives. |

Rendered frames relative to REC, rate segments, tempo, same-frame order and stop boundary locate events. Forced losses must reconcile elapsed, lost and finalized frames through preserved positions or a tested cutoff. A silent timeline shift fails. Recovery and overload are separate cases.

S retains harmonic context for sketch export and pitches, velocities, humanized offsets, retriggers, cuts, continuations and Waterfall overlap for faithful export and replay. This closes the name-only weakness in main.gd 2807–2816 and 2836–2856. M1 can use fixture articulations. M2 validates V2-012/023, S-03 and T-05 against reopened evidence, including alternate instruments and independent MIDI parsing. PCM remains authoritative. No M2 scheduler or musical policy is needed to store those observations.

## SPEC-REV-003 · PARTIALLY RESOLVED · Medium, nonblocking

T FEAT-05 and UF-014 both reach V2-A-04 directly. S M2 arp timing and G Musical correctness require independent Classic and Waterfall traces against the agreed beat grid and click. Keep Pattern Test and live passing V2-008/F-09. Inject cumulative arp delay beyond the agreed limit. The arp result must fail independently. Repeated single and multi-step stalls, swing alternation, wrap, tempo changes, late and skipped indices, actual onsets, releases, overlap and subsequent phase are observable. Q OD-008 leaves policy and tolerance with the owner. No numerical limit was added.

### SPEC-REV2-001 · Missing Pattern and arp transition case · Nonblocking

The negative control above meets the original register test. It never requires changing modes. In [main.gd](../../godot/scripts/main.gd) lines 5636–5659, cycling releases performance and resets arp state. ARP and PATTERN share one selector. Their independent deadlines appear at 5552 and 5605. I therefore interpret interaction as a handoff between modes, without assuming simultaneous playback.

**Surviving counterexample.** A pending old-mode step fires after switching during a stall. Both isolated timing runs and the M3 toolbar selection trial can still pass. No runtime failure is asserted. Before M2 timing sign-off, timing QA should exercise both directions near wrap with swing and a pending step, including Waterfall. Obtain the intended phase and tail rule from the owner. Check outgoing releases, stale attacks, incoming index and phase against the shared clock. Inject an obsolete attack and require failure. This extends the test coverage without selecting a reset policy.

## SPEC-REV-004 · VERIFIED CLOSED · Medium

| Source in T | Evidence reached by following the row |
|---|---|
| FEAT-08, audit 02 line 99 | V2-A-04 captures patch and articulation. V2-023/S-03 challenge changed-library replay and Waterfall. A valid file alone cannot pass. |
| DSP-05, audit 03 line 38 | V2-D-05 forces slot reuse on swap and clear, identifies final free thread and fails callback reclamation. F-02 covers rejection and A-03 accepted state. The suspected free remains unmeasured. |
| UF-011 | V2-F-08 exercises edit A, select B, Undo and checks name, patch and save destination alongside existing save/delete controls. |
| UF-015 | V2-U-03 requires independent strokes or explicit single ownership. A second finger cannot reverse the first stroke as in audit 04 UX-07. |
| CODE-09, audit 05 line 60 | T O-04 and G Subsystem disposition matrix require dynamic callers, preview, actual export and original-file safety checks. Retain uncertain helpers. A search or S-04 documentation update cannot authorize deletion. |

Neighboring routes still cover Pattern gates through ARCH-05/FEAT-04, fallback rate through DSP-10 and UF-014, color restoration through UX-07 and audition through UX-05/UF-031. UF-012 retains export checks, UF-006 retains admission checks and UF-029 separates reporting from helper investigation. No lost primary pair found.

## SPEC-REV-005 · VERIFIED CLOSED · Medium

Audit 10 sections 4.5, 4.8 and 5.5 reach S M3 interaction and navigation through T FR-032, FR-035–037 and HE-024. A free-thumb demonstration fails. On Standard, Radial and Lover the index changes banks while both thumbs retain color and pad, with feedback, no accidental release and correct lift, then mirrored. A visible Active label is insufficient. Predict which of two layers will sound, toggle, check visible enablement and audible strikes, preserve the other layer and repeat after switching. Record misunderstanding separately.

Trial both directions for Sound presets and Play Type modes, each settings long press, cancellation, stray actions and visible alternatives. Q OD-020/021 reserves gesture selection for review. V2-017 retains the color-side editing thumb and opposite pad thumb in FX and Sound Designer, mirrored where practical, without requiring ordinary wheel access.

## SPEC-REV-006 · VERIFIED CLOSED · Medium

T FEAT-11 and UF-015 connect V2-A-05 stable IDs and S-02 M1 storage fixtures to P-03 M2 editor acceptance. S M2 pattern library requires saving a user pattern, multiword rename, repeated saves and restart with one ID, intended name, length, resolution and masked steps. Blank and case-variant collisions must fail without overwrite. Cancellation must reopen unchanged. Confirmed deletion removes only that ID after restart. Losing a sibling or accepting factory rename, overwrite or deletion fails. All four factory patterns remain selectable and unchanged. V2-019 separately requires confirmed default sound overwrite. This preserves the workflows in README lines 45–46 and audit 02 section 3.

## Independent reconciliation

Compared [owner text](PRODUCT_DECISIONS.md) with S outcomes, T consultation and Q choices. All 27 topics match, each OD appears in the corresponding numbered outcome and each Q checkpoint matches that outcome. The following qualifications survive.

| OD numbers | Scope checked in numerical order |
|---|---|
| 001–006 | Linux partial, Windows integration, Android first and iOS portability. Clean formats with originals intact. Measure before budgets. Release notes safely and recover audio on interruption. Overload remains undecided. Keep +6 dB pending evidence and approval. |
| 007–012 | Accepted holds, variable bars and phase, interval-preserving transposition and arp limits, Add9 without formula change, retrigger/sustain/glide with original shared velocity, sketch and faithful MIDI. |
| 013–017 | Separate sound specialist and experimental library review, prior-preset tails with optional selectable transitions, individual effect evaluation, remaining-color restoration and off-pad sustain, two-thumb audition. |
| 018–023 | Preset-local gesture history and redo branching, drafts and confirmed default replacement, useful recall without transient state, adaptable accessible controls, partial recovery, waveform authority and two event interpretations. |
| 024–027 | Validated formats and folder grants with preview and resampling, absolute and synchronized offsets with open maximum, owner-selected expansion after stability, critical vetoes and final owner authority. |

**Counts.** Parsing first-column definitions produced 43 numbered outcomes and all 49 audit 09 controls, 92 unique IDs. No undefined full V2 reference appeared in S, R, G, T, Q or the owner record. Compared with Agent 10, IDs, status, priority and source columns are unchanged. There are 80 approved, 4 conditional, 1 stretch, 2 future, 3 proposed and 2 superseded. The new scenarios supply tests for existing controls. No unsupported product mandate was found.

| Source comparison | Result |
|---|---|
| Audits 01–06 against audit 11 and T | 69 exact primary pairs across 12 ARCH, 15 FEAT, 12 DSP, 11 UX, 10 CODE and 9 QA |
| Audit 10 against T | 50 FR and 28 HE titles matched. All 28 primary HE links matched audit 11. FR dispositions total 20 addressed, 24 investigations, 5 deferred and 1 conditional. |
| Audit 11 against T | 42 UF rows. UF-003 qualifies legacy recovery under OD-002. Historical playback fixture obligations remain in V2-T-04. |
| Consolidation | Audit 07 informs preservation. Audit 08 N1 and N2 reach UF-040 and UF-041 respectively. Audit 09 also has 4 optional and 5 human decision rows mapped. |

**Ordering.** R Evidence allocation has 83 distinct entries, each once at the matching S checkpoint. M0 has 5, M1 27, M2 18, M3 21, M4 10 and M6 2. Only V2-A-04 moves from M2 to M1. Later integration repeats its evidence. V2-033 and V2-036 through V2-043 are separately conditional, stretch, future, proposed or superseded. Synthetic store fixtures and in-memory capture avoid a circular dependency. R and G distinguish baseline, first acceptance and later integration consistently. M0 → M1 → M2 → M3 → M4 → M6 remains valid. Selected M5 work requires verification before M6. Empty expansion does not delay release.

**Release.** S Release acceptance retains all six vetoes covering data loss or corruption, supported-workflow crashes, stuck notes or uncontrolled audio, route failures requiring restart, critical memory safety or security issues and missed approved critical performance targets. Independent QA, DSP, code, UX and human musical review apply to the same hashed candidate. Missing evidence stays open. Noncritical exceptions require evidence, impact, workaround status, owner approval and follow-up. Only the owner authorizes release.

## Remaining evidence and limits

No additional regression was identified beyond the interaction coverage gap. M1 still needs actual baseline artifacts, clock and snapshot representation, cost measurements and an overload decision. M2 needs approved late-step, phase, gate, offset and transition rules. Device trials, codec feasibility, listening and final performance budgets remain at their Q checkpoints.

This review changes only this report. The correction register remains untouched for governance. No builds, characterization runs, recording regressions, device recovery tests, DSP measurements or listening sessions were performed. The review establishes no runtime correctness, sound quality, performance, compatibility, Android recovery or freedom from recording corruption. Retain the AGENTS.md playback progress and connected-device obligations for applicable changes.
