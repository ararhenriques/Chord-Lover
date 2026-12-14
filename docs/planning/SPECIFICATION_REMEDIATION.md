# Phase 6 specification remediation

## Executive summary

**REMEDIATED — READY FOR INDEPENDENT RE-REVIEW**

All six findings warranted corrections. The roadmap now requires evidence before changing working behavior. M1 now requires a shared capture contract and a passing comparison before integration with durable take storage. The [original review](SPECIFICATION_REVIEW.md) retains its CHANGES REQUIRED verdict. Both blockers await independent closure. This handoff grants no implementation or release approval.

## Source commits

| Reference | Verified commit |
|---|---|
| Baseline main | `2c18c6e6ed6e1a962660034501276d25782e7f26` |
| Agent 9 specification, PR #9 | `1629c79350a80ced0ab47eba8895310cf393fd76` |
| Agent 10 review, PR #10 | `c46abb0eac6507bdb4fc7ce782b36c3b87d830af` |
| Agent 11 planning changes | `7862ee2b2e932512422cc22cb1d304bd4ff9fedc` |

The initial checkout at `bcacc1d` predated main. The review ref was initially absent. After publication, a fresh fetch confirmed the direct parent chain above. PR #9 still pointed at the reviewed specification. PR #10 added only the review and correction register. Branch `remediation/agent-11-spec` starts at that review. A follow-up documentation commit records the planning change hash and this handoff.

## Findings and evidence

The [correction register](SPECIFICATION_CORRECTIONS.md#agent-11-disposition-evidence) records changed sections, controls, checks and outstanding evidence for each finding. Source lines below refer to the review commit unless a different revision is identified.

| Finding | Why the earlier contract could pass incorrectly | Revised acceptance |
|---|---|---|
| SPEC-REV-001 · High, blocking | Baseline roadmap lines 44–52 and audit 09 Dependencies require early fixtures. A later passing performance benchmark cannot reveal a lost patch field. | Characterize affected families before work, classify observations and compare after each change and at integration. |
| SPEC-REV-002 · Medium, blocking | Audit 08 N1 identifies a missing hold at REC. The initial state and take in `godot/scripts/main.gd` lines 2807–2816 and 2836–2856 store a sound name. A name cannot recover a changed patch. Admission also cannot prove onset. | Reconcile performed notes and snapshot versions with PCM positions and reopened records in M1. Reserve integrated reinterpretation and MIDI comparisons for M2. |
| SPEC-REV-003 · Medium | Arp and Pattern schedule independently from dispatch time in `main.gd` lines 5552 and 5605. | Require an independent stalled arp result and a deliberately late negative control even when Pattern passes. |
| SPEC-REV-004 · Medium | Audit 02 FEAT-08, audit 03 DSP-05 and audit 05 CODE-09 describe failure modes beyond export validity, patch delivery or documentation. Preset undo and grid strokes also need separate checks. | Route each source to its own evidence. In particular, trace sample retirement after slot reuse around `native/src/synth_engine.cpp` lines 1109–1116 and retain uncertain helpers pending investigation. |
| SPEC-REV-005 · Medium | Audit 10 sections 4.5, 4.8 and 5.5 concern real tasks. In `godot/scripts/sound_designer.gd` lines 570 and 695, Active controls the selected layer's enabled state. | Test index reach during play, predicted and audible layer changes, and named navigation trials. |
| SPEC-REV-006 · Medium | README and audit 02 section 3 describe user library operations. The user rename and delete paths in `main.gd` lines 5176–5278 can disappear while factory playback still passes. | Reopen the same user identity through rename, collision and cancellation, then verify confirmed removal and factory protection. |

## Requirement counts and traceability

The same 92 IDs remain, comprising 43 numbered outcomes and 49 audit controls. All status and priority columns match the review source. There are 80 approved, four conditional, one stretch, two future, three proposed and two superseded rows. No new identifiers were needed.

| Source check | Result |
|---|---|
| Owner record, evidence queue, traceability and numbered outcomes | 27/27 matched by ID, topic and checkpoint |
| Audit 10 requests and observations | 50/50 FR and 28/28 HE titles matched. All HE primary UF links matched audit 11. |
| Audit 11 unified register | 42/42 IDs with dispositions and targets |
| Audits 01–06 against audit 11 and traceability | 69/69 primary pairs, comprising 12 ARCH, 15 FEAT, 12 DSP, 11 UX, 10 CODE and 9 QA |
| Audit 08 additions | 2/2, N1 via UF-040 and N2 via UF-041 |
| Audit 09 | 49/49 control suffixes, four optional triggers and five human decision rows |

FR-035 through FR-037 now identify design trials. The request register has 20 addressed, 24 investigations, five deferred and one conditional. OD-020 still governs gestures where appropriate. The revised mappings distinguish direct acceptance from supporting evidence and investigation.

## Milestones and dependencies

M0 inventories eight preservation families and requires the affected baselines for M1. Every subsequent refactor requires its own applicable evidence first. The [roadmap](DEVELOPMENT_ROADMAP.md#before-refactoring) separates the decoder, asset identity and audio prerequisites. Storage can prepare isolated fixtures while audio establishes ownership, atomic admission and patch acceptance.

Only V2-A-04 changes its first milestone, from M2 to M1. Its [capture contract](V2_PRODUCT_SPECIFICATION.md#m1-capture-contract) precedes durable integration. M1 ends with a reopened comparison. M2 retains the harmony oracle, articulation, sequencing, offset and integrated replay and MIDI work. M3 tests interaction and M4 retains sonic acceptance.

## Owner decisions and release authority

Compared all 27 directions with the outcomes and their qualifications. The owner record is unchanged. Incremental Godot and native C++ refactoring, intact V1 files without compulsory conversion, Halo removal, two-thumb audition and practical mirroring remain intact. Confirmed default sound replacement coexists with protected factory patterns. Budget approval still follows measurement. No overload choice, codec list, new timing threshold or gain increase was adopted.

Optional transition modes, creative selection, future looping and multitrack flexibility retain their classifications. The release section is unchanged. All six critical vetoes, independent evidence on the same candidate, owner-controlled noncritical exceptions and final owner authority remain in force.

## Verification and limits

Temporary document checks compared definition sets, status and source columns, primary pairs, selected direct targets, local links and full requirement references. All 83 scheduled rows occur once at matching checkpoints, with 5 at M0, 27 at M1, 18 at M2, 21 at M3, 10 at M4 and 2 at M6. V2-033 and V2-036 through V2-043 retain separate treatment. A topological check of the manually transcribed dependencies found no cycle on either the direct M4 to M6 path or the path through optional M5. The planning diff passed whitespace and path inspection.

These checks establish document consistency only. No application files changed. No characterization tests were implemented, and no builds, playback regressions, device tests, measurements or listening trials were run. No new owner decision is needed for this correction. Existing evidence questions remain in the [decision queue](OPEN_DECISIONS.md).

## Independent re-review

1. Compare the review commit to the remediation branch head with `git diff --check`, `git diff --name-status` and the full diff. Expect seven planning documents. Check the original review, decision record, audits and AGENTS.md for zero changes.
2. Use the original register criteria. Attempt to start a patch refactor without a baseline and to persist an admitted but cancelled onset. Confirm both fail before M2. Walk held, stolen, interrupted and lost-frame cases through recovery after a library change.
3. Keep Pattern passing while arp drifts. Follow the five corrected source routes without relying on neighboring rows. Challenge index reach with occupied thumbs, Active comprehension and protected patterns separately from sound replacement.
4. Recount IDs and assignments, verify optional M5 bypass and check all release vetoes. Record an independent disposition and reviewer for each finding. Leave missing evidence open.
