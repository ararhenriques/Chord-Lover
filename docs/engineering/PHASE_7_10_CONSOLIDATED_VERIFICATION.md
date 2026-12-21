# Consolidated Phase 7–10 verification

Agent 44 · 2026-12-21 UTC · Independent technical replay. [Inputs, candidate commits and trees](PHASE_7_10_INTEGRATION_PLAN.md) · [Operational evidence and decisions](../infrastructure/FINAL_OPERATIONAL_ACCEPTANCE_CHECKLIST.md)

| Scope | Verdict | Basis |
|---|---|---|
| Infrastructure technical compatibility | PASS WITH NONBLOCKING FINDINGS | Clean composition. Baseline reader and transfer limitations constrain use until controlled. |
| Phases 8–9 | PASS | Ten roles fit the contracts. Six corrections hold across the eleven cases below. |
| Phase 10 | PASS WITH NONBLOCKING FINDINGS | Design and offline checks hold. A43-01/02 limit what a consumer can infer. |
| Operational readiness | BLOCKED | INF-REV-003/004/006 and R1 remain open. |
| Phase 11 | BLOCKED | Prepare the pilot only. Phase 7.7 acceptance and explicit activation are outstanding. |

## What was compared

The baseline for every unqualified result is step 3, commit `1f7e53580bb909d362661f56aa1b867b2a8893d8`, tree `b237be78f0c311f9bd1f340815ede8a3f19c3af4`. This assessment covers proposals at those pins, including Agent 31/32 integration, Agent 33/34 operations, Agent 36–39 roles and Agent 40–43 testing records. Earlier reports describe their own candidates. The later owner choice of supervised INF-002 B supersedes the provisional A in Agent 32. Approved OD decisions, V2 specification, strategy, roadmap, open decisions and traceability remain the product authority.

The three main-relative path sets have no intersection. All 106 changed paths are instructions, Issue templates, infrastructure, agent or engineering documents, offline tools and tests. AGENTS.md adds one knowledge pointer. No application, build definition, product plan, export, active workflow or historical audit changed. Phase 7's subsystem index and Phase 8's role briefs coexist. Knowledge is a reference, Issues carry task state and Git carries contracts. Seven example records validate, seven incomplete intake templates correctly fail. The same task v2 receipts, evidence kinds, grant boundaries and recursive dependency pins survive composition. No additional risk field or priority spelling is needed.

## Roles and review routing

The ten role briefs match the roster. Project Coordinator owns serialized state, Product and Requirements owns criteria, Software Architect handles changed or shared boundaries. Native Audio/DSP leads harmony, audio-engine, synthesis and effects. Application owns Godot delivery and durable state. Together they split sequencing at producer/clock, recording at timeline/PCM and presets-samples at identity/decode. Sound Design owns patch craft, expressive variety and matched listening, with separate DSP safety review and owner taste decisions. UI/UX defines ui-gestures and device trials. Infrastructure and CI leads build-testing and packaging, with Native and Application on platform sessions and lifecycle. Independent Code Reviewer examines the diff and original proof. QA and Verification separately reproduces and checks integration.

Low-risk work still needs scope proof, negative control, review and QA. Escalate uncertainty to the responsible lead. High risk requires relevant independent expertise and rollback trials. Add Architect for shared, changed or unresolved boundaries and reserve one integrator. Record combinations at intake. A changed actor even in the same role, changed control, criterion, dependency, fixture or lane prevents direct resume. Preserve owner-only approval, merge, revert and release.

### Agent 39 scenario replay

Cases 1–4 and 9–10 are decision walkthroughs. Others combine synthetic checks with policy review. None establishes device behavior.

| Case | Challenge and disposition |
|---|---|
| 1 · Copy | Accept typo scope with targeted proof. Changing lift to exit changes OD-016 ownership and triggers UX/device review. |
| 2 · Callback | At ring wrap with 0–12 free slots reject partial swaps, callback destruction, lost panic and stale lifts. Require independent DSP and actual Android deadline, xrun and recovery evidence even for queue-only edits. |
| 3 · Presets | Alternate sustained conventional and experimental sounds including bassoon. Compare equal-level attacks, tails, bypass, headroom and costs. Reject clipping regardless of preference. Confirm default overwrite, hold default deletion for owner at M3, protect factory patterns from rename, overwrite and deletion. |
| 4 · Recording | One shared trace covers held, delayed, cancelled, stolen and interrupted notes through rename and reopen. Reconcile PCM, accepted events, highlights and exports. Reject phantom events or missing labels. Apply the mandatory lane below. |
| 5 · Withdrawal | A→B→D plus retained B→C left C missing from acknowledgements A/B/D. Freeze all four, including completed consumers. |
| 6 · Shared login | Substituting just claimant ID or session into review remained schema-valid. Refuse both. Require distinct witnessed actors and sessions and disclose any common principal. |
| 7 · Summary | Paired task, manifest and digest replacement fooled baseline for both skips. See proposal results. |
| 8 · Schedule | Baseline refused PHASE-10. Neither false UNSCHEDULED nor invented metadata repairs authority. Corrected enumeration admits the intended records. |
| 9 · Mode switch | In both Pattern/arp directions challenge pending attacks near wrap after repeated stalls, straight/swing and Classic/Waterfall. Reject stale attacks or accumulating delay. Preserve SPEC-REV2-001 pending OD-008 policy and independent click/grid, release, onset and phase traces before M2 approval. |
| 10 · Two hands | Mirror Standard, Radial and Lover across widths. Require bank access with occupied thumbs, simultaneous slider/pads, modal focus recovery, accessible feedback and human layer prediction. Reject leaked touches. |
| 11 · Integrated failure | Failed, blocked and skipped mandatory results each invalidated done. A late crash also fails. Quarantine descendants and reverify before closure. |

A37-01 requires separate compile, export, installed identity and physical trials, library-first save, explicit export cancellation and current OD-003 targets. A37-02 applies on any touch to recording, metadata, export, audio lifecycle or player-piano. Run the exact Windows Godot 4.7 recordings command in AGENTS.md before handoff. Require advancing saved WAV with synchronized events, late join, end, stop, replay, audible event fallback and advancing legacy audio. For recording changes with connected Android install the updated APK and verify actual playback there. A37-03 covers actor and checklist changes, 04 queue-only routing, 05 deletion boundaries and 06 consistent staffing as exercised above.

## Fresh Linux results

Rootless Debian x86-64, isolated full clone pinned to main and step 3. Separate lane directories, same clean source. Phase 10 runner verified G++ 14.2, Godot 4.7.2 and for native lanes CMake/CTest 3.31.6 and Ninja 1.13.0 binary pins. Audit and standalone reader passed UUID `23c6502a-a673-40de-b42e-ebe4e58f7042`. Original run SHA-256 frozen before transfer trials `c7e4d0e068b845c26017bf78f42a2ef411c43e31122c957415375e768ba1612b` matched again afterward. This separate local digest tests substitution, without proving independent custody.

- Native Debug, Release, ASan+UBSan and TSan each passed 1/1 with extension off. Release reproduced GCC stringop-overflow at harmony.cpp:274. Keep NATIVE-REV-001 open for Native investigation, regression and independent disposition before relying on the affected path.
- Provenance 16/16, retained evidence 14/14, completion controls 5 cases, fade regression and pinned godot-cpp/Oboe binding samples and negatives passed. Smoke and recordings SKIPPED for absent Linux mapping. No Windows, device, latency or listening credit.
- Bundle 5/5 and contracts 6/6 passed per variant. Scheduling 3/3 per variant including legacy mode. Replayed the published #35 archive harness and the integrated copies with original audit input. Coverage validator, three mutation groups, two synthetic fallback groups, inactive YAML and shell checks and actionlint 1.7.7 passed. Validator checked 126 references. Pandoc GFM link destinations resolved locally across changed Markdown files. Main-relative whitespace clean.
- Initial completion run without the candidate override rejected the checkout as stale. Correct pins in the standalone clone passed. Initial argument-free retained and binding invocations lacked required inputs. The schema-only helper rejected an extra digest argument. Repeats with the documented paths and legacy one-argument interface passed. Private scratch logs include the failed attempts. Cloud scratch is temporary and does not satisfy retention.

## Phase 10 and separate corrections

An independent row extraction matched all 92 specification IDs exactly. 46 partial, 37 missing (Gap), seven deferred and two superseded (Retired, V2-042/043). A41-03 correctly limits V2-025 to partial for 18 ms readback and 23 ms delivery. Spacing, synchronization and MIDI still need proof. A41-05 rejects coverage, human gate, routing, permission, runner, fail-fast and command substitutions. Both templates remain outside active workflows.

A41-02 requires actual fallback rate and visible backend after every handover. 44,100 frames at 44.1 kHz should advance 1 second, a fixed 48 kHz divisor gives 0.91875. Compare each segment before summing F/R. For V2-T-02 freeze independent frame oracles at 44.1/48/96/192 kHz and 64/128/257 frames where supported. Require complete reads, 240,000 demo frames, channel energy, pitch/partials, envelope, silence, writer and adverse ownership controls. Check click-relative timing, accepted events through parsed exports, matched listening and human judgment separately. Synthetic arithmetic earns no live mixer credit.

**Schema · A41-01.** Suitable for separately approved integration. Only schema and combined admit exact PHASE-8/9/10 alongside M0–6, PHASE-7.1–7.7 and UNSCHEDULED. Seven historical examples round-trip. Malformed labels including a terminal LF fail under enumeration. The old regex allowed that LF. Inventory external readers and historical anomalies before rollout. No silent rewriting. The pinned plan maps 8 to roles, 9 to standards and 10 to testing. Changing ready applicability alone to “Only Phase 7.3” still projected all three labels in my combined replay. Enforce A43-01 in the actual dispatch decision.

**Evidence · A41-04/A32-01.** Suitable for separately approved offline use. Original and schema-only retain the old helper. Evidence and combined require a separately supplied original digest and reconcile frozen checks, implementation, receipts and observations. Baseline accepted promoted smoke and recordings with replaced adjacent anchors. Corrected checks refused against original observation or changed mandatory flag against frozen checklist. Native exit 0 and two skips without exits remained distinct under one UUID. Migrate callers and preserve manual original comparison. A43-02 reproduced with the Dec 21 audit accepted against Dec 16 modeled review. Never infer valid operational time or authenticated issuance. Both changes compose without overlapping edits. Neither is active on step 3.
