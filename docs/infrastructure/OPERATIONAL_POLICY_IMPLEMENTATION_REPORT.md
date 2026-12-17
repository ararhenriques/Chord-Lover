# Agent 33 · Operational policy implementation report

**Prepared for independent review. Phase 7.7 remains pending.** WS01 V2-I-01/02 infrastructure preparation only. No application edits, live task, permission change, storage access, transfer, spending, merge or product credit.

## Starting point and decisions

Verified the advertised and fetched `planning/inf-002-supervised-manual` at `68399870bf6aa1c637e1b6088d595841e2a25dc2`, tree `11c4a095a6739b67b997fbac54f4a2fc13f81af3`, before branching to `infra/agent-33-operational-policy`. The open PRs form one stack. Preserve ancestry and all independent reports.

| PR and reviewed head | Recorded disposition |
|---|---|
| [#29](https://github.com/ararhenriques/Chord-Lover/pull/29) `531a972` | Agent 30 required INT-01 through INT-04 and held operational acceptance. Preserve the [original matrix](INFRASTRUCTURE_ACCEPTANCE_MATRIX.md). |
| [#30](https://github.com/ararhenriques/Chord-Lover/pull/30) `e6ea3c3` | Consolidated #20–23, corrected receipts, reopening, Linux pins and execution identity for independent retest. |
| [#31](https://github.com/ararhenriques/Chord-Lover/pull/31) `9b4b2ef` | Agent 32 passed the technical retests with a nonblocking finding. [A32-01](INFRASTRUCTURE_INTEGRATION_REVERIFICATION.md#int-04--pass) is a Phase 10 QA follow-up. Manual comparison with original runs remains mandatory. Operational readiness was blocked. |
| [#32](https://github.com/ararhenriques/Chord-Lover/pull/32) `6839987` | Owner revised INF-002 and specified INF-003 primary and backup. The dated register supersedes earlier enforcement assumptions. These decisions did not activate operations. |

## What changed and what remains open

- **INF-REV-003** · [Policy](OPERATIONAL_POLICY.md) and active architecture, plan, task, workspace and handoff contracts use owner-witnessed session separation. Canonical Issue bytes, external receipts, graph checks, one supervised turn, stopped writers, fresh review and owner-only approval and merge remain required. Shared credentials can permit impersonation or bypass. Administrator inspection, witnessed refusals, authorized disposable merge/revert, independent reassessment and owner risk disposition remain due.
- **INF-REV-004** · [Storage procedure](EVIDENCE_STORAGE_SETUP.md) specifies Windows primary, manually versioned private Drive backup and separate integrity history. Directories are owner-reported. Actual access denial, rights, retention approval, independent anchor, backup-only recovery and consumer acknowledgements remain due. The utility checks bytes and refuses replacement. It grants no access and performs no cleanup.
- **INF-REV-006** · The original EX-REG-1, trace and supersession chain are available in one synthetic packet. Require actual authorized restoration and separate-verifier replay, then original assessor disposition. Reuse the INF-REV-004 restore and keep the two records distinct.
- Apply the [owner checklist](INFRASTRUCTURE_OWNER_ACTIONS.md) and [operational exercises](OPERATIONAL_ACCEPTANCE_CHECKLIST.md) before adoption. Review 7.3 → 7.4 → 7.5 → 7.6 in order. An uninvolved reviewer and separate verifier must repeat the integrated exercises including registry recovery and product compatibility for 7.7. Re-pin changed heads and targets, renew approvals and independently verify the actual integration.

## Synthetic bundle

[EX-REG-1-v001.zip](fixtures/EX-REG-1-v001.zip) contains ten payloads plus `manifest.json`. The original source at #23 `201ab797c66e451acf6bcd9fc2b8f63362f37c3c` matches the assigned base. The packet includes that document, LF-exact fixture, first text trace, three stdout/stderr pairs and `records.json` with new rehearsal IDs, time, commands, exits, source, tree and review references. It contains only synthetic data and published material. These author SHA-256 values are comparison aids. An independent reviewer must establish the original anchor before backup.

| Object | SHA-256 |
|---|---|
| ZIP, 15,776 bytes | `687e208180f7fbea9fdef3687cccef40890652e50cacd20599af5c69bfac6c87` |
| Manifest | `6ea5c0d87198b50f883be8aaf2f3755987ad69ca961cbdaf7fbfc7f9fcb27ef6` |
| Fixture, 715 bytes | `5913e386871fbfe5d9ff69890529933f49385baa4391435b12110227a9a4aefc` |
| Original failure and before stdout, exit 1 | `3e1a07e0a45302b76d4a5fb7a158e5e75e2f65d972b5957f7dcd630901a36c14` |
| After stdout, exit 0 | `9f7cfa525f911041012a4da56b783e598a687eb18855c0b8f63bc41004c01eb2` |
| Stale-reader stdout, exit 1 | `334b80beb2ca68bfde2d93b7b86cf8bd171a305a15195c401b9d927c8278a17f` |
| [Offline tool](../../scripts/evidence_bundle.py), LF | `8d29e7226b8f533691bca80c536641d7c7ed001c892b6e28534330be29662acb` |

## Author validation and limits

On rootless Linux with Python 3.12.14, offline infrastructure contracts passed 6/6, provenance controls 16/16 and bundle tests 5/5. Rehearsed local restoration and ran the checklist from the restored directory. All files matched. Exits were 1/0/1 with empty stderr and exact Agent 30 stdout hashes. Altered payload, replacement pair, missing backup, unsafe names, links and destination collisions were refused. No Windows PowerShell, Drive, authenticated separation or independent recovery test was performed. The final commit, tree, Linux audit ID, standalone readback and retained-evidence results belong in the draft PR after commit to avoid changing the audited candidate.

INF-REV-005 remains closed only for accepted Linux provenance. NATIVE-REV-001 remains open for the Release count warning. Preserve Debug/Release and sanitizers, V2-I-03 mapped Windows x64 DLL link/load, mixer and all five suites including progressing saved-WAV, synchronized, event-only and legacy playback. Retain Android build/export, ABI, APK and loaded module identity, install/upgrade, connected playback, routes and interrupts, conditional iOS, human listening/UX, V2-I-04 and OD-027/V2-027. M0 and SPEC-REV2-001 under OD-008 remain separate. Linux skips earn no platform credit.

## Expected supervision cost

Planning estimate for one small task with no rework or unresolved dependencies, excluding technical work, elapsed uploads and test runtime. Eight witnessed revisions at 1–2 minutes each plus 5–10 minutes for handoff and pin comparisons and 5–10 minutes for custody and backup checks give **18–36 minutes** of owner attention. Allow another 15–30 minutes for a scheduled small restore challenge. Measure actual minutes and queue delays in Phase 11. Reuse one checklist digest and execution reference across short per-check rows, one decision summary, one journal and one combined restore. Never batch authorizations, omit failed evidence or replace independent comparison with schema validation.
