# Phase 10 remediation for independent reverification

**Agent 42 · 2026-12-18 UTC · Draft.** Both blocking corrections and all three nonblocking corrections are ready for independent review. The [original review](AGENT_41_PHASE_10_REVIEW.md) remains unchanged. The owner alone may merge or authorize activation. Phase 7.7 remains on hold.

## Candidate and scope

Repository `ararhenriques/Chord-Lover`. I matched the following remote heads to the supplied pins and inspected the fetched commits. Branch `remediation/agent-42-testing-ci` starts directly at #43 and targets `review/agent-41-testing-ci`. No other history was merged.

| Reference | Commit |
|---|---|
| main | `2dee288b38dbf66c1e2129bf1129f257f7979f57` |
| #35 infrastructure | `8d821bb0b98a687b0857b1e9ee28b07940a14b5b` |
| #40 Phase 8–9 standards | `008361fee1438a8e5a60053dd0e993b695cd32ad` |
| #41 Agent 39 | `145671a7072dde5d21a8e668723076d34e814b4b` |
| #42 Agent 40 baseline for reproduction | `cc606d6e77a8192271a523ac440d42b0016c4b32` |
| #43 Agent 41 and destination | `e69cbd4154eb1e723f0090669b6ae213ed2195e9` |
| Corrected candidate | `594df7d8bd00a8e7c65b4463a9f782aa98443290` |
| Corrected tree | `eb89be94e01cf5600cc2b9226adf44897f824d54` |

The correction results below bind to the corrected candidate. Historical reproductions use #42 and the four disposable #35 variants. The following commit adds only this report. Compare the two trees before carrying any result forward. All scripts, templates, patches, inputs and procedures tested here must remain byte-identical. The draft PR records its own head, tree and additional checks. With the destination unchanged and ancestral, the proposed combined tree is the draft head tree. Recalculate on any drift.

This is high-risk test and evidence design under V2-I-01–04. Changes stay in `docs/engineering` and `tools/phase10`. No production code, historical tests, accepted Linux verifier, owner decisions, version, permissions or services changed. Neither [AGENTS.md](../../AGENTS.md) recording nor changelog triggers apply. No operational exercise, live scheduling, Issue write, workflow activation, merge or release occurred.

## Dispositions and regression evidence

### A41-01 · Blocking · Corrected in the [schema proposal](../../tools/phase10/proposals/schema.patch)

The previous final regex anchor accepted a decoded LF on each new label in all seven examples, 21 false passes in each of the schema-only and combined variants. I also reproduced seven accepted `M0\n` cases in each of the four readers. The corrected v2 enumeration lists exactly 18 values. Preserve malformed historical bytes for investigation without trimming, rewriting or silently relabeling them. An LF after the JSON payload remains distinct from one inside a string.

| Reader on #35 | Original examples | Legacy combinations | Phase 8/9/10 combinations | Decoded trailing LF |
|---|---|---|---|---|
| Original and A32-only, each | 7/7 | 105/105 | 21 rejected | 105 legacy accepted, 21 new rejected |
| Schema-only and combined, each | 7/7 | 105/105 | 21/21 | All 126 rejected |

A separate reader probe checked 1,332 embedded and trailing control or whitespace mutations per milestone definition, including all C0 controls. Only the legacy LF behavior above survived in old readers. Additional refusals covered whitespace, CRLF, embedded NUL and LF, casing, padding, suffixes, wrong types, illegal priority, unknown risk, absent authority, inconsistent revision, missing dependency done revision, block, reopen or completion and failed, blocked or skipped mandatory completion. The seven incomplete Issue skeletons still fail. New readers replayed intake and ready receipts for each phase with a criterion linked to its pinned plan section. The synthetic projection rejected stale authority and the receipt check rejected a stale predecessor. Schema success alone supplies no authority.

### A41-02 · Blocking · Corrected in the [matrix](TEST_COVERAGE_MATRIX.md), [platform](PLATFORM_VERIFICATION.md) and [DSP](DSP_AND_MUSICAL_VERIFICATION.md) procedures

V2-F-10, UF-014/029 and DSP-10 concern live fallback. I checked the [mixer](../../godot_extension/src/chord_synth_stream.cpp) and [startup status](../../godot/scripts/main.gd). At 44.1 kHz, 44,100 returned frames pass the old count test while a fixed divisor reports 0.91875 seconds and the status says 48 kHz. At 48 kHz both can appear correct.

[Two synthetic test groups](../../tools/phase10/test_fallback.py) passed. The new comparisons independently detect short output with proportional progress, wrong position with correct labels, wrong rate with correct position, both errors together, backend mismatch and unsupported extended chord labels. Both switch directions challenge stale values. Leave unavailable rates open. Product defects remain for separate work. Require mapped Windows and physical Android proof of actual negotiation, frame and position traces, UI, bindings, handover and recovery at M1. These examples establish no device tolerance or performance target.

### A41-03 · Nonblocking · Corrected coverage accounting

The [matrix](TEST_COVERAGE_MATRIX.md) now records V2-025 as Partial NG. Native readback at 18 ms and gesture delivery at 23 ms with a Strum isolation check support that limited credit. Accepted spacing, sync, tempo changes and faithful MIDI remain open. The matrix cites the exact assertions for 012, 018, 025 and 030 and explains why 008 and 013 remain gaps. Replace the historical four-bar assertion during the future Pattern change.

Independent row counts gave 92 unique requirements, 83 allocated, seven deferred and two retired. Partial/gap counts are M0 5/0, M1 10/17, M2 15/3, M3 12/9, M4 4/6, M5 0/0 and M6 0/2. Of 46 partials, 34 use executed probes alone, ten inspected test source alone and two both. There are 37 gaps. The 53 human prompts now explicitly include P-03, A-04 and T-04. No full V2 acceptance follows. The [Agent 40 report](PHASE_10_IMPLEMENTATION_REPORT.md) retains the original counts for its own candidate.

### A41-04 · Nonblocking · Corrected for the [A32-01 example](../../tools/phase10/proposals/a32.patch)

At unchanged trusted inputs both previous patched helpers returned three observations after separate changes to exclusions, nested reviewer and implementation source. The replacement freezes the scope, resources, exclusions, duties, assignments, authorities, deliverables and checks. It reconciles the independently supplied active snapshot and receipt with the review predecessor and each manifest revision, compares the implementation record and candidate, and checks the modeled review receipt after observation comparison.

The three substitutions now fail with untouched candidate and manifest digests. So do altered paths, duties, commit list, tree, branch, PR, missing implementation, stale revision and changed receipts. The [paired replay](../../tools/phase10/compare_transfer.py) shows #35 accepting promoted smoke and recordings skips both with and without raising the mandatory flag. The proposal rejects each substitution against either the frozen checklist or the original observation. Clean transfer retains one native pass and two skips with no exit in one execution. Missing checks, manifests, evidence and original observations, altered controls, exit and run identity also fail.

**Only three observations are compared.** The exercise models issuance and receipts locally. Even published-run replay reconstructs the plan and candidate locally. It cannot authenticate the independent sources, validate the full handoff or establish C4. Always manually compare every expected and omitted row, flag, control, result, exit, reason, log and artifact against the frozen checklist and independently retained originals. Never accept a replacement trust anchor from the packet.

### A41-05 · Nonblocking · Corrected in the [validator](../../tools/phase10/validate.py)

I reproduced all eight false passes. [Mutation tests](../../tools/phase10/test_validate.py) now reject retirement of 001, promotion of 039, loss of human review for 013, UI alone for 027, job-level write permissions, self-hosting, changed fail-fast and echo replacing execution. They also challenge both job payloads, step settings, missing routes and inherited judgments. The validator checks scope and gates against the planning sources, compares each evidence, route and judgment entry to the pinned #42 inventory with explicit review corrections, and requires the original inactive template bytes. Both templates remain outside discovery with false guards and empty permissions. Manual semantic review of the plan, trial text, commands and effective settings remains mandatory.

## Validation on the corrected tree

The [CI procedure](CI_ARCHITECTURE.md) governed fresh full rootless Linux x86_64 clones with the target and candidate above. Raw logs, unsuccessful attempts, binaries and audit files remain private and provisional. No independent custody or external transfer is claimed.

| Check | Author observation |
|---|---|
| Audit and standalone readback | Run `3422dc1f-868a-4ed7-8cf0-46cc4c64519a`, SHA-256 `3e4ff5f1224f0c9ce63f1bd7ea277850b45851f88e52e3191f3e124a5028f7e6`. Receipt, literal path readback and retained bytes agreed. Reviewed 17 rows, commands, exits, reasons, log digests, 25 artifacts and 11 generated files. 15 PASS, smoke and recordings SKIPPED for absent Linux mapping. Expected extension diagnostics only. Gesture 202, Sound Designer 87, icon preview, native and complete 240,000-frame stereo PCM16 48 kHz demo with both channels nonzero. |
| Native | Pinned G++ 14.2.0, CMake/CTest 3.31.6 and Ninja 1.13.0. Debug, Release, ASan+UBSan without recovery and separate TSan each passed CTest 1/1 with extension off. Checked actual flags, logs and binary hashes. Wrong base, candidate and tree each stopped preflight. Release still emits the GCC warning at harmony.cpp:274. |
| Regression suites | Provenance 16/16 and retained evidence 14/14 passed. Completion 1/1 rejected omitted dispatch, altered staging, missing pins, TERM and KILL. Fade 1/1 passed normal and fixed 60/10/5 processing rates and rejected six faulty variants. |
| Binding inputs | Disconnected and online replay passed with pinned godot-cpp and Oboe, two matching generations each and altered input controls. No loaded-extension credit. |
| Proposals | Synthetic and published-run modes passed. Each #35 archive passed evidence bundle 5/5, contracts 6/6 and reader controls 3/3. Both evidence variants also passed contracts 6/6 on the retained run. Original one-argument helper ran. Both patched readers rejected missing digest. A missing file and a changed run with matching replacement receipt each failed against the retained digest. |
| Static | Python 3.12, jsonschema 4.26.0 with formats, PyYAML 6.0.3. Validator, three mutation groups, two fallback groups, Bash syntax, actionlint 1.7.7 and whitespace passed. Pandoc GFM traversal confirmed 111 local and 15 pinned links across the seven Agent 40 documents. |

**Unsuccessful attempts.** Initial tool lookup missed the Ninja wheel binary and the host's `go` command could not install actionlint. I verified the actual Ninja digest and used the actionlint release. An early notes table duplicated requirement IDs. The validator refused it and I distinguished the notes. A separate count initially included a two-column explanatory row. Repeating on the eight-column inventory gave the totals above. My extra legacy invocation first used an empty path because the checksum line preceded the archive locator. Selecting the explicit locator fixed it. A scratch script name also shadowed Python’s inspect module until renamed. None of those attempts earned credit.

## Independent reverification and integration

1. A fresh Infrastructure reviewer should match all advertised refs, the PR target, head, expected combined tree and fetched objects. Inspect the complete diff from #43, including both patch interiors. Confirm the original review blob `06b0b8273ad0b3bc64354bbcc2a1b4a08553b454`. Stop on drift. Use Product for scope, Platform and Native/DSP for the fallback oracle and separate QA for independent execution in another session.
2. Reproduce A41-01 through A41-05 on the pinned #42 files using the [original cases](AGENT_41_PHASE_10_REVIEW.md). Independently derive the allowed labels, elapsed seconds, scope and coverage counts before consulting the replacement checks. Review real test assertions and adverse examples. Retain disagreements, failures, missing capabilities and evidence identities.
3. Fetch #35, #40 and #41 for reference checks. Follow the [CI sequence](CI_ARCHITECTURE.md) with `CHORD_TARGET=review/agent-41-testing-ci`, #43 as `CHORD_BASE` and the separately verified draft head and tree as `CHORD_CANDIDATE` and `EXPECTED_TREE`. Run the validator, mutation tests, fallback tests, Bash checks, actionlint and both proposal modes. Use a fresh execution and separately saved original digest after standalone readback. Repeat the native lanes and retained-evidence controls. Check links, whitespace and the actual diff independently.
4. Keep both patches inert and separately reviewed against #35 tree `d07d2c1fcb699da7aa5c95e40d3a4d97a1115fec`. Before scheduling, inventory all readers, templates and projections, upgrade them together, test exact history and real phase authority and stop writes on rollback. Never disguise a phase as UNSCHEDULED. Before evidence adoption, update current callers and require independent pre-run authority, implementation identity, receipts, original bytes and issued digest records. Preserve mandatory manual reconciliation even after adoption.
5. Obtain separate owner decisions for each proposal on the effective stack. Recheck isolated and combined trees, downstream consumers, predecessor pins, custody and rollback before any owner merge. Repeat applicable checks at the actual integrated SHA and tree. Withdraw by leaving proposals unapplied and preserving results. Any later rollback needs reviewed owner action.

## Continuing holds and owner decisions

- Phase 7.7 remains held. INF-REV-003, INF-REV-004 and INF-REV-006 await formal disposition. INF-REV-005 is accepted only within its Linux scope. Reported Windows recovery, K1 replay and Drive access-control observations await consolidated assessment. Automatic access expiry and independent-operator restoration remain unverified. Preserve C1–C7, recovery, R1 and owner gates. No live transfer or dependent cleanup.
- Phase 8–9 still requires separate verification and owner acceptance. A32-01 remains open for independent acceptance and integration. Native engineering retains NATIVE-REV-001 under V2-T-07 for the 12-entry invariant. Timing and musical QA retain SPEC-REV2-001 before M2 timing approval, including both switch directions, stale-attack control and reassessment of SPEC-REV-003.
- Preserve the [owner checkpoints](../planning/OPEN_DECISIONS.md) for overload, measured budgets, phase, timing, offset semantics, playable register, articulation, MIDI, codec feasibility, accessibility, editing, sound and release scope. No new numeric limits or optional features were adopted.
- [OD-027](QUALITY_GATE_CHECKLISTS.md) remains mandatory in full. Windows integration, Android compilation, export, installation and hardware, signed release, listening, assistive tasks, physical performance, external MIDI and iOS were not verified here. Require the same hashed signed arm64 Release APK for independent QA, DSP, code and UX reports plus human musical evaluation. Retain clean install and upgrade on both tiers with V1 originals intact, route recovery, advancing playback, extended play, thermal and battery, accessibility, reverse playback and external MIDI. Missing proof holds release. No critical waiver. Noncritical exceptions require scope, evidence, impact, workaround or its absence, explicit owner approval and assigned follow-up. Only the owner can authorize release.

**Lesson.** Keep one independent observation for each claim. A frame count can pass with a broken clock, and a consistent manifest can describe the wrong assignment.
