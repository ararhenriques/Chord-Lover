# Phase 8–9 remediation for independent acceptance

**Pending independent acceptance.** This is a preparatory documentation change. The owner retains acceptance, adoption and merge authority. No dispatch, CI activation, permission change, evidence transfer or product change.

## Reconstruction

| Object | Verified commit |
|---|---|
| main | `2dee288b38dbf66c1e2129bf1129f257f7979f57` |
| PR #38 proposal | `5576dafd921e2ec15270e917f2faf1800534478a` |
| PR #39 start and target review/agent-37-phase-8-9 | `920460bebe47d24bf5ceb2246d4fc37c25c61391` |
| Infrastructure reference only | `8d821bb0b98a687b0857b1e9ee28b07940a14b5b` |
| Final corrected roles and standards | `8c3f85c8a999e40aa573c5aa9bfdddd707951e06` |

The correction tree is `467dcdef6806f94eb21ab67243f7855b2f19b18d`. The sole following commit adds this report. Its exact identity is the introducing commit returned by the command below on the submitted branch. The draft PR records the full report-inclusive SHA and tree externally because embedding a commit's own hash changes it. Verify both commits before assessment.

```bash
git log -1 --diff-filter=A --format='%H %T %P' HEAD -- docs/engineering/AGENT_38_PHASE_8_9_REMEDIATION.md
```

## Finding dispositions and targeted retests

All six are corrected in the proposal, subject to independent challenge. These are document walkthroughs against the [original findings](AGENT_37_PHASE_8_9_REVIEW.md), with the original failures preserved there. Each result describes the decision the text now requires.

| Finding and original failure | Changes and authority | Challenge and result |
|---|---|---|
| A37-01 High · obsolete Stop picker and targets | [Physical procedure](CODE_REVIEW_STANDARDS.md#physical-android-procedure), Infrastructure and UX briefs. Compared CLOUD_SETUP, environment, build script, preset, extension mappings, WORKSPACE_CHECKLISTS 124–125, V2-S-04 and OD-003. | Compile alone earns no export, install or device credit. Mismatched installed APK, ABI or required module blocks runtime. Library save without picker passes the flow comparison. Cancel explicit export, require retained take, restart and retry. Historical latency cannot veto. Debug cannot clear M6. |
| A37-02 High · behavior-only filter | [Recording rule](CODE_REVIEW_STANDARDS.md#mandatory-recording-checks), checklist, Application and Native briefs under AGENTS.md and V2-I-03. | Metadata extraction, lifecycle refactor and replay fix each require Windows before handoff. Unrelated spelling correction does not. Connected recording changes also require updated device playback. Stationary playback, absent host and shutdown crash cannot pass. |
| A37-03 Medium · same role hid actor substitution | [Recovery](../agents/ROLE_INTERFACES.md#stop-rework-and-invalidation) and Coordinator brief under TASK_LIFECYCLE 96–98 and 123–126, TASK_MANAGEMENT 124 and OPERATIONAL_POLICY 29. | Change only verifier, scope, expected value, control, fixture, lane or prerequisite revision in turn. Each defeats direct resume even at fixed SHA. A replacement manifest needs impact review and renewed dispositions. Only missing proof on independently confirmed unchanged inputs allows narrow resumption with fresh acceptance. |
| A37-04 Medium · queue alone missed Android | [Review routing](CODE_REVIEW_STANDARDS.md#review-and-lane-selection), development device rule, directory, QA and Native briefs under strategy 165–167. | Queue slot reuse, ownership transfer and route handover each require independent Native/DSP review plus separate Android verification. Linux PCM equality leaves hardware proof open. Demand trace, actual load, callback deadlines, xruns, silence and recovery. |
| A37-05 Medium · consent implied deletion authority | [Application rules](DEVELOPMENT_STANDARDS.md#application-interaction-and-recovery), OD-019, V2-019 and OPEN_DECISIONS. | Cancel default overwrite unchanged, confirm and reopen modified. Confirm eligible user-copy deletion with shared asset survival. Hold default deletion for owner at M3. Reject rename, overwrite and deletion across all four factory patterns. |
| A37-06 Low · conflicting minimum | [Risk and workflow tables](../agents/ROLE_INTERFACES.md#risk-classification) and [directory](../agents/AGENT_ROLES.md). | Both routes give a contained callback fix to the qualified lead. Shared clock/schema adds Architect and one integrator per boundary. One qualified preparer can cover both design functions. Neither route combines claimant, reviewer or verifier or delegates owner merge. |

## Scenario replay

Repeated the eight initial cases and the three further cases in Agent 37's table as policy challenges. No simulated observation counts as runtime or custody evidence.

| Input | Required disposition under corrected documents |
|---|---|
| UI typo versus changed off-pad release | Independent reader and separate QA for typo. Return changed gesture for OD-016 review and device and human checks. |
| Audio-thread reclamation | High. Reject callback destruction despite identical PCM. Stress full queue panic, theft and stale release, then verify Android under load. |
| Preset redesign | Keep Sound Design distinct. Require independent DSP, matched human trials and owner selection. Reject a preferred clipping patch. |
| Godot/native recording regression | Architect maps shared contract. Name fixture integrator. Native traces PCM and Application reconciles timeline through reopen, advancing replay and parsed export. Require audio, data and relevant MIDI review plus separate QA and triggered platforms. |
| Withdraw A with current A to B and historical B to C | Invalidate through C. Missing C acknowledgement blocks closure. Restore A then B then C with new pins even at identical SHA. |
| Shared login | Require distinct witnessed actors, sessions, clean work and reports. Reject reused sessions or uncertain attribution. Procedural separation only. |
| Paired evidence substitution | Matching edited task, manifest and adjacent digest cannot turn smoke or recordings skip into pass. Compare all rows and omissions with frozen requirements and independently anchored originals. |
| Scheduled Phase 10 | Pinned TASK_SCHEMA milestone pattern excludes PHASE-10. Hold scheduled dispatch for coordinated schema or truthful authorized mapping. Reject false UNSCHEDULED and invented risk key. |
| Timing transition | Reject stale onset in either direction despite isolated passes. SPEC-REV2-001 still blocks M2 timing approval. |
| Two-hand accessibility | Require compact and wide physical trials, slider capture, modal isolation, focus return and human reach. Screenshot alone fails. |
| Failed final verification | Quarantine and propagate. Only confirmed unchanged integration allows guarded reassessment with fresh proof. Changed source requires redispatch and reviewed owner repair or revert. No critical waiver. |

## Validation and independent replay

- Compare advertised and fetched refs, parent chain and both diffs. Run `git diff --check 920460bebe47d24bf5ceb2246d4fc37c25c61391 HEAD` and inspect names and modes. Author checks found ten modified Markdown documents and this report only. Agent 37's report, planning, source, infrastructure and repository instructions remain unchanged.
- Parse all 15 proposal documents and both reports with Pandoc GFM JSON. Resolve local links case-sensitively relative to their files and infrastructure blob links at the exact reference. Compare fragments with parsed Header IDs and reject duplicate heading IDs. External PR URLs excluded. Across 17 documents 193 references including 47 fragments resolved.
- The initial subsystem checker falsely required a pipe immediately after each key. The pinned index includes descriptions. Extracting the first backtick key instead gave ten matching subsystem assignments. All ten linked briefs retain five sections. Checked authority, handoffs and separation across the directory, interfaces, briefs and both standards. All planning Markdown compared byte-for-byte with main. OD-001 through OD-027 remain represented in V2. Android-first delivery and portable future iOS boundaries remain intact.
- Six targeted text probes failed at the review head and passed on correction. Compare picker and installed identity, any-touch language, same-role and evidence changes, queue-only and ownership-only routing, deletion hold and staffing escalation. The Windows command matched AGENTS.md on both sides. Wording checks alone cannot establish semantics. Independently replay each table row, vary one condition at a time and record disagreement and original evidence in separate review and verification reports.
- Additional historical conflict outside scope remains in README's export description and device guide. Compare main.gd 2858–2867 with 3219–3242. No historical source was rewritten. No product tests, platform builds, hardware runs, listening, accessibility trials or live operational exercises were performed.

## Remaining holds

Phase 7.7 is incomplete. INF-REV-003 permissions, INF-REV-004 Windows custody and Google Drive backup/recovery, and INF-REV-006 separate-verifier recovery remain open. INF-REV-005 is closed only for approved Linux provenance. Native engineering retains NATIVE-REV-001. Keep A32-01 for Phase 10 and mandatory manual original-audit comparison throughout. Preserve the [existing dependencies](ROLE_AND_STANDARDS_IMPLEMENTATION_REPORT.md) including R1 and schema coordination. Owner decisions on default deletion, measured performance limits and timing policy remain at their existing gates. No new product decision is required to review these corrections.
