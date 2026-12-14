# Independent Phase 6 review of Chord Lover V2

## Executive summary and verdict

**CHANGES REQUIRED**. The record preserves all 27 owner directions and the release vetoes. The principal risk is losing the comparison point for existing behavior. The revised roadmap first allocates preservation evidence after foundation changes can already alter that behavior. Restore the prerequisite before approving Phase 6. Five narrower issues concern capture semantics, timing, source links, interaction tests and preservation coverage. No product redesign is needed.

## Reviewed versions and method

The clean work checkout started at bcacc1d. After fetching, remote PR #9 and docs/v2-product-spec both identified **1629c79350a80ced0ab47eba8895310cf393fd76**. Remote main and the merge base were **2c18c6e6ed6e1a962660034501276d25782e7f26**. The historical v0.44.1 audit source 3a07de1 is a different reference. Review branch review/agent-10-spec starts at the PR head.

The complete base-to-head comparison covers seven files (+1005/−851). AGENTS.md adds four lines. Under docs/planning/ the new PRODUCT_DECISIONS.md (D), V2_PRODUCT_SPECIFICATION.md (S) and REQUIREMENTS_TRACEABILITY.md (T) accompany revisions of DEVELOPMENT_ROADMAP.md (R), DEVELOPMENT_STRATEGY.md (G) and OPEN_DECISIONS.md (Q). References below use head lines unless marked base. Compared the prior instructions, option menus, sequence, register and strategy against their replacements. No source, build, assets or agent infrastructure changed.

Evidence includes README.md and audit/01_ARCHITECTURE.md, 02_FEATURE_INVENTORY.md, 03_DSP_AUDIO.md, 04_UI_UX.md, 05_CODE_QUALITY.md, 06_TESTING.md, 07_REUSABLE_COMPONENTS.md, 08_REBUILD_ASSESSMENT.md, 09_V2_REQUIREMENTS.md, 10_HUMAN_EVALUATION.md and 11_UNIFIED_FINDINGS.md. Audit numbers below refer to these paths.

I separated the supplied decisions from Agent 9's annotations, extracted source definitions before comparing tables, followed primary and supporting requirements, and looked for cases where a test could pass while the original failure remained. I compared milestone entries with the evidence each consumes and checked selected code paths. A disposition can legitimately defer a proposal. A verified mechanism does not prove a listener's explanation.

## Owner decision verification matrix

Each row compares the corresponding D heading, same-number S outcome (17–43), Q row (11–37) and R allocation (36–43). Accurate describes intent. Execution gaps are identified separately. M denotes the evidence checkpoint.

| Decision | Assessment | Evidence and qualification |
|---|---|---|
| OD-001 | Accurate | M0 Linux compatible subset, Windows integration, Android first. V2-035 leaves expansion conditional and iOS portable. |
| OD-002 | Accurate | M1 clean formats permitted, untouched V1. V2-042 retires compulsory migration. |
| OD-003 | Accurate | M1 v0.44.1 measurements precede provisional budgets, owner limits by M4. |
| OD-004 | Accurate | M1 release, interruption label, surviving data, automatic recovery and visible exhaustion. |
| OD-005 | Accurate | M1 owner comparison. Duration-preserving gaps preferred provisionally. |
| OD-006 | Accurate | M4 level and headroom checks. +6 dB remains until separate evidence and approval. |
| OD-007 | Accurate | M1 held notes included and rejects excluded. See SPEC-REV-002. |
| OD-008 | Accurate | M2 variable bars, missed steps, phase and preview parity. Maximum open. See SPEC-REV-003 for arp. |
| OD-009 | Accurate | M2 whole octaves and UI constraints. Register awaits listening and sweeps. |
| OD-010 | Accurate | M2 Add9 or minor label, pitches unchanged. Further ninths require selection. |
| OD-011 | Accurate | M2 retrigger, glide and shared envelope with original velocity, fresh added attacks. |
| OD-012 | Accurate | M2 sketch and performance. Timing tolerance and glide encoding open. |
| OD-013 | Accurate | M4 specialist separate from DSP, conventional and experimental batches, bassoon judged on merit. |
| OD-014 | Accurate | M4 old voices and tails, new attacks, resource review. V2-036 stretch and V2-037 future. |
| OD-015 | Accurate | M4 individual technical and listening dispositions. |
| OD-016 | Accurate | M3 remaining color restored, off-pad hold to lift with explicit cancellation safeguards. |
| OD-017 | Accurate | M3 color thumb edits, other thumb plays, mirrored where practical across FX and Designer. No ordinary wheel requirement. |
| OD-018 | Accurate | M3 per-preset gesture history, randomize and reset undoable, redo invalidated locally. |
| OD-019 | Accurate | M3 independent drafts, Save and Save As, rename and delete. Default replacement requires dialogue. Restore remains proposed. |
| OD-020 | Accurate | M3 useful recall and visible alternatives, no revived keyboard, touches or notes. Configurable startup deferred. |
| OD-021 | Accurate | M3 adaptive targets, accessible input and non-color cues. Tablet and advanced controller work deferred. |
| OD-022 | Accurate | M1 partial status, restart repair, available assets usable, verified completion only. |
| OD-023 | Accurate | M2 waveform authority, original and alternate event modes without waveform guarantee. |
| OD-024 | Accurate | M3 validated format expansion, folders, preview, linked resampling. Independent processing deferred. |
| OD-025 | Accurate | M2 absolute and tempo offsets. 200–250 ms remains a candidate. |
| OD-026 | Accurate | M1 risk review, cutoff after M4, no compulsory expansion. |
| OD-027 | Accurate | M6 mandatory blockers, documented owner-only exceptions for noncritical issues, owner release. |

No material reversal or unauthorized mandatory expansion identified. Additional test recipes are engineering interpretations under S13,68. The independent summary supports meaning but cannot authenticate the claimed verbatim consultation transcript in D3.

## Independent traceability results

| Source definitions | Comparison | Semantic result |
|---|---|---|
| Supplied OD-001–027 | 27 unique in D, Q and T, also 27 base questions | Qualifications above survive. |
| Audit 10 FR-001–050 | 50 titles match. 23 addressed, 21 design investigations, 5 deferred, 1 conditional | FR-001–003, 026 and 039 await selection. FR-016 awaits headroom. Q52 routes design reviews, including FR-025/027 whose labels are outside the navigation test. See 005. |
| Audit 10 HE-001–028 | 28 titles and primary UF links match | 001–014 have oracle, trace, load or listening investigations. 015–025 have interaction or editor reviews with gaps in 005. 026–028 cover load, resume and route loss. |
| Audit 11 UF-001–042 | 42 unique primary dispositions | 001–003 preservation, 004–019 reliability and musical behavior, 020–028 synthesis and capture, 029–039 workflow and evidence, 040–042 consolidation and missing tests. See 001–006. |
| Audits 01–06 | ARCH 12, FEAT 15, DSP 12, UX 11, CODE 10, QA 9. All 69 primary UF pairs match audit 11 | Matching inherited links still misdirect some work. See 003–004. |
| Audits 07–08 | Component inventory and two supplemental observations | 07 informs G48–67 and S74–81. N1 (08:68) → UF-040 → V2-007. N2 (08:70) → UF-041 → V2-D-02 and V2-006. Fade and concurrency → V2-T-01 and V2-I-01. |
| Audit 09 | 49 controls plus O-01–04 and H-01–05 | All 49 suffixes resolve under S68. T258–266 dispositions retain optional triggers and split human questions. Dependency loss in 001. |

S defines **92 unique rows**. The 43 numbered rows plus P8, F11, S5, A5, D5, U4, T7 and I4 comprise 80 approved, 4 conditional, 1 stretch, 2 future, 3 proposed and 2 superseded. Priorities P0–P4 count 33, 29, 20, 2 and 8. R36–41 assigns 83 distinct rows once each at matching milestones. V2-033 is separate at R43. V2-036–043 have explicit stretch, future, proposal or retirement treatment. No dangling full V2 ID, broken local planning link, duplicate definition or unjustified orphan found. Outcome and regression pairs such as V2-018/F-08 and V2-008/F-09 test different levels.

## Findings in severity order

### SPEC-REV-001 · High · High confidence · Blocks Phase 6

**R18–41, milestone gates and allocation. S13,74–81,87–92,103,113–117.** Base R44–52,228 and audit 09:121 require characterization before corresponding refactors. The new first evidence for V2-P-01 through V2-P-08 falls in M2–M4. M1 already changes patch admission, capture and stores. Performance baselining in V2-003 cannot recover a lost patch field or playback behavior. R20 allows fixtures but does not require pre-change comparisons. G48–55 supplies only partial ordering.

Restore per-subsystem before/after fixtures and explicit local prerequisites, including V2-F-01 before S-01, A-01/F-02 before A-03 and new producers, and A-05 before destructive retries. Keep integration gates later. No owner approval needed. This affects the first foundation handoff and cannot wait until M2.

### SPEC-REV-002 · Medium · High confidence · Blocks Phase 6

**R10–12,25–26,37–38 and S23,39,105,116,161.** M1 must reconcile accepted performance and overload timing, yet V2-A-04 first defines authoritative time and acceptance at M2. A queue admission can precede a delayed onset that is subsequently cancelled. A recorder counting admissions can pass the ordinary hold/reject example but create a phantom event. OD-007, Q17, UF-040 and DSP-09 require a shared interpretation. FEAT-08 and godot/scripts/main.gd:2807–2816,2836–2856 also show why a name alone cannot support later reconstruction.

Split out an M1 agreement on clock, admission, actual onset, cancellation, release and snapshot identity, with delayed, stolen and interrupted fixtures. Keep integrated replay and MIDI validation at M2. R25 already calls for one contract, so this is a scheduling ambiguity, not a proven cycle. It blocks because early durable records can omit information later tests require. No approval for ordering. Refer disputed musical policy to the owner.

### SPEC-REV-003 · Medium · High confidence · Does not block Phase 6

**T146,196, S24,76,95–96,116 and R26.** FEAT-05 (02:96), audit 07:21 and base R140 cover two clocks. In godot/scripts/main.gd:5552 and 5605 the arp and pattern separately schedule relative to actual time. V2-008 and F-09 exercise Pattern, F-10 covers fallback and A-04 names arp without requiring a stalled arp comparison. A pattern-only correction could pass while arp phase slips. Drift magnitude remains unmeasured.

Before M2, compare arp onsets and late-step handling with the agreed clock under stalls, swing and wrap, preserving Waterfall. Link FEAT-05 to that case. No approval for coverage. Owner approves musical tolerance and skip behavior. This can wait for the M2 policy review.

### SPEC-REV-004 · Medium · High confidence · Does not block Phase 6

**T138,143–144,147,161,183,199,211,238, original and unified tables.** FEAT-08 (02:99) leads to V2-012/F-05. A correct exported file does not reconstruct a changed preset or Waterfall. DSP-05 (03:38) reaches A-03 snapshot validation without the D-05 callback reclamation check. UF-011 omits F-08 identity, UF-015 omits U-03 stroke ownership and CODE-09 (05:60) reaches documentation and clock tests without G67's dynamic caller review. An agent following only these links can close the wrong evidence.

Add direct links to V2-023/S-03, D-05/F-02, F-08, U-03 and G67/T O-04 respectively. Distinguish investigation from resolution. No owner approval. Existing controls elsewhere allow correction before dispatch.

### SPEC-REV-005 · Medium · High confidence · Does not block Phase 6

**T74–79,121 and S36–37,52.** Audit 10:52–56,65 specifies index reach during two-thumb play, named toolbar actions and uncertainty about Active. V2-031 permits testing bank reach with a free thumb and merely seeing an active layer. V2-020 permits generic cycling anywhere. FR-032,035–037 can be marked addressed even if these tasks fail. HE-024 concerns understanding the control.

Before M3, test simultaneous index switching, Sound and Play Type cycling, settings access and the musician's ability to predict and verify Active. Alternatively mark proposed gestures for design review. No approval for testing or relabeling. Owner selects material interaction changes. OD-017 itself remains intact.

### SPEC-REV-006 · Medium · High confidence · Does not block Phase 6

**S24,76,89–90,104,117 and R53–60.** README.md:45–46 and audits 02:37,84,113 and 07:20 describe user pattern management. V2-P-03 compares factory playback and masking. V2-008 and S-02 exercise saves. None explicitly verifies user rename, confirmed user deletion and protection of factory patterns. Generic destructive-action checks could all pass with these controls missing. OD-019 concerns sound presets and does not authorize making factory patterns writable.

Add an M2 pattern library round trip covering rename, cancellation, deletion, factory protection and stable multiword identity under FEAT-11 (02:102). No owner approval for preserving existing behavior. This is bounded to pattern acceptance once 001 restores early characterization.

## Requirement quality and technical assessment

I checked each row for status, source, lead, dependency, priority, observable result and verification route. The named leads cover all rows. Q assigns unresolved judgments. Read S together with R's IR cases and Q, since comparisons alone do not define success.

| Rows in S | Acceptance assessment |
|---|---|
| 17–23, 38, 42–43, 50, 53 | Matched runs, fault injection and recovery are observable. Distinguish overload loss from failed persistence. Preserve accepted timing per 002. |
| 24–31, 39, 41, 51 | Independent interval oracle, unchanged Add9 pitches, explicit inversion priority, common-tone velocity and parsed note pairs are checkable. Q18–25,33,35 reserve listening and timing choices. Test −1 specifically on degrees three and four (10:17). See 003. |
| 32–37, 40, 49, 52 | S162–164 covers cancel, retry, late completion, handedness, second-touch isolation, focus, empty folders, revoked access and interrupted preview. Q28–31 leaves history lifetime, restart drafts and accessibility trials open. See 005. |
| 54–64 | Conditional checks, stretch, future, proposals and retired constraints are distinguishable. V2-035 combines two decisions but Q42 separates optional Linux investment from critical budgets. |
| 74–81, 87–97, 103–107 | Retained sounds, patterns, takes, bindings, decode bounds, queue wrap, panic and per-asset failure have concrete fixtures. See 001, 004 and 006. F-11 supplies the corrective outcome for D-01/02 measurements. |
| 113–117, 123–127 | Serialized ownership, shutdown, actual rates, partials, loop seams, stealing and callback traces are testable. Verify bounded work at M1 even before numeric budgets. A traced allocation count alone cannot establish safe deadlines. |
| 133–136, 142–148, 154–157 | Viewport events, real touch, advancing playback, independent file parsing, sanitizers, isolated runners and hashed APK evidence complement each other. Disaggregate T-05 MIDI, delete and icon results so a single pass cannot mask a skip. |

The missing partials and abrupt gain change have measured evidence (03:35–36). Other transition noise, extreme arp sounds and apparent polyphony limits need causal traces. The reported half-range onset is no budget. A compiler warning remains an invariant question. The variable fade assertion in 08:33–57 cannot establish touch routing. G123–133 properly separates DSP measurement from specialist and owner listening.

## Architecture, roadmap and governance

G16–40,48–88,135–158,194–200 retain Godot and portable C++, selective replacement with evidence, cloud-first work, hardware verification, independent review and recorded lessons. WS01 establishes isolation. WS02 and WS03 can proceed together, WS04 can prepare the oracle, WS05 can characterize offline, WS06 can prototype and WS07 can gather references before sound approval. WS08 requires selection. No forced serialization of independent studies or mandatory M5 path. The M0 → M1 → M2 → M3 → M4 → M6 path is acyclic subject to 001–002. The move of sonic fixes from base R229 to M4 is defensible only while R13 and S50 send unsafe output immediately to reliability work.

AGENTS.md:1–10 survives intact, including version/changelog, Windows recording regression, advancing playback and connected Android obligations. Lines 12–14 point to all six plans. D controls intent, S7–9 sets precedence and status, G governs engineering, R schedules evidence and Q tracks remaining decisions. No permanent agent system was introduced. Preserve historical checks (godot/tests/recordings_test.gd:103–140) separately from V2 reader commitments. Test isolation and untouched originals remain necessary even if V2 never reads V1.

## Data integrity and release gates

V2-002/A-05 protect old files. F-01, S-01 and IR-09/10 bound import and cover access loss. F-03–06 and S161–164 distinguish surviving PCM, exportable events, metadata failure, partial deletion and no valid asset. A repaired interrupted take retains its history. S35,162 and G90 preserve confirmed default replacement and protect pending edits. Route recovery must end with audible play and no stale ownership. A visible retry error cannot excuse a restart requirement.

D393–416, S166–172 and R20,30–32 preserve all six nonwaivable categories. Known loss or corruption, supported-workflow reproducible crashes, stuck notes or uncontrolled output, restart-dependent route recovery, critical memory or security defects and missed approved critical targets each prohibit release. Missing evidence stays open. Noncritical exceptions require evidence, impact, workaround availability, explicit owner approval and assigned follow-up. Independent reports must concern the same candidate. Only the owner releases. No M5 candidate is automatically required.

## Remaining questions and owner input

Engineering should demonstrate how cancelled delayed notes are distinguished from sounding voices, how final recorder publication is reconciled, how sample retirement avoids the callback and how repaired siblings are validated. These are open implementation questions.

No new owner decision is needed for the corrections. Retain Q's evidence checkpoints. Which overload outcome best preserves a usable take after forced loss? Which timing, register, voice priority and glide policies pass musical trials? What happens to dirty drafts and confirmed default changes during restart or library refresh? Resolve these at their existing gates with measured evidence. No numerical target, codec list or deletion policy is selected here.

## Verification limits and Phase 6 recommendation

Temporary checks parsed definition headings and table keys, compared titles and primary pairs, resolved full IDs and local links, matched milestone assignments and compared the complete Git path and patch sets. They cannot establish semantic equivalence, validate audio or prove feasibility. This is document and selective source inspection. No builds, device sessions, listening trials or fault injection were performed. The single human session cannot establish prevalence.

Close SPEC-REV-001 and 002 and independently recheck the revised first handoff before Phase 6 approval. Track 003–006 before their affected work as detailed in the [correction register](SPECIFICATION_CORRECTIONS.md). No production authorization is implied.
