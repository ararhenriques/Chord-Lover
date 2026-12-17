# Independent operational policy review

Agent 34 · 2026-12-17 UTC · ararhenriques/Chord-Lover · WS01, V2-I-01/02 preparation

| Decision | Independent recommendation |
|---|---|
| Operational policy technical acceptance | **Pass for supervised exercises.** No blocking defect found in the manual contracts under revised INF-002 B. Enforcement and operational acceptance remain unproved. |
| Original synthetic bundle | **Pass.** All ten payloads, original first failure and three replays matched. See the [independent integrity record and Windows runbook](SYNTHETIC_RECOVERY_VERIFICATION.md). |
| Owner-supervised recovery | **Conditional go for preparation. Hold upload until prerequisites are recorded.** #34 covers only the verified synthetic ZIP. The owner must first retain the independent record and reviewed utility separately and confirm actual storage, access, capacity, rights, dates and recovery roles. |
| Phase 7.7 | **Blocked.** INF-REV-003, INF-REV-004 and INF-REV-006 remain open. No live coordination, integration approval or product credit. |

## Scope and custody of the candidate

I matched GitHub PR heads and bases, remote advertisements, fetched commits, trees and parent links. Each row is the direct child of the preceding row after #32. The stack includes current main `2dee288b38dbf66c1e2129bf1129f257f7979f57`, Agent 30's #29, #30 remediation and Agent 32's #31. I checked the full #33 change against #32 and #34 against #33.

| PR / ref | Commit | Tree |
|---|---|---|
| #32 `planning/inf-002-supervised-manual` | `68399870bf6aa1c637e1b6088d595841e2a25dc2` | `11c4a095a6739b67b997fbac54f4a2fc13f81af3` |
| [#33](https://github.com/ararhenriques/Chord-Lover/pull/33) `infra/agent-33-operational-policy` | `5233e1e58cc4bbdab328c0e15463b6e246786b02` | `fdcbbf61016dbfa98c12bfc0f9abff7feed42207` |
| [#34](https://github.com/ararhenriques/Chord-Lover/pull/34) `planning/inf-003-retention-recovery` | `81c01fc3c38638c77af94957874bab26add738ce` | `759753a1293f645927ffae429d337270a57de8c9` |

#33 changed 22 paths, comprising 19 infrastructure Markdown files, one synthetic ZIP, the offline utility and its tests. #34 adds six lines only to the [decision register](INFRASTRUCTURE_OPEN_DECISIONS.md). The implementation bytes are identical outside that file. Prior reviews, product requirements, application, audit code, schemas and templates are unchanged. This review branch starts at #34 and adds only these two records.

## INF-REV-003 · What the manual policy can establish

The [policy](OPERATIONAL_POLICY.md), [task receipts](TASK_MANAGEMENT.md#receipt-sequence), [transitions](TASK_LIFECYCLE.md), [branch rules](BRANCH_MANAGEMENT.md) and [handoff](HANDOFF_PROTOCOL.md) agree. INF-001 C uses one writable Issue JSON per task with Git contracts. INF-004 A limits execution to existing supervised environments. Revised INF-002 B leaves approval, reviewed merges and reverts, release and residual-risk decisions exclusively with the human owner.

One coordinator issues receipts. The owner independently controls the ordered journal and confirms each tip. Neither substitutes for the three distinct implementation, review and verification sessions. Record actual provider principal, actor, task, role, session, UTC start/stop and owner witness. **This proves procedural separation only to the extent witnessed.** Shared credentials permit impersonation, history edits and bypass. A provider may also refuse same-account PR approval. Preserve stronger rules and stop if they cannot be satisfied.

Serialize one supervised action across the repository through acknowledgement, including retries and transfers. Only isolated proposal drafting can overlap. An Issue edit has no atomic compare-and-swap. Of 20 modeled interleavings, four allowed both competing writers to believe they succeeded. Compare the complete history and external intents even when current bytes match. Freeze on uncertainty, hold reservations, stop and drain. No timeout grants takeover.

## C1–C7 results

I used the [acceptance checklist](OPERATIONAL_ACCEPTANCE_CHECKLIST.md) at both pins, SHA-256 `bf18acf38f5a2c05b4f27cd97ca488079490d5413ef8dfb33780f6b29bcefee5`. One independent reviewer session ran offline tests and modeled the other roles. References to owner actions here are synthetic. No owner witness, actual separate verifier, provider denial or live authority is claimed. Refusals left the last trusted state in force or frozen.

| Exercise | Observed result and limit |
|---|---|
| C1 · Assignment | CL-9001 r1 null predecessor → ready r2 → reserved claim r3 → acknowledged active r4 admitted one check. Exact UTF-8 including final LF, external intent, one edit and matching readback bind the receipt. Tests rejected intervening and modified bytes, stale tip, second issuer, wrong session, reservation mismatch, pending withdrawal and missing clearance. Applied the journal and scope comparison to refuse duplicate operation, altered scope, missing acknowledgement and expiry. Receipt alone cannot authorize reuse. |
| C2 · Interruption | With r5 withdrawal pending, r4 export stayed read-only and the reservation held. In a one-task model I reconciled one outstanding intent, no PR effects or dependency edges, positive stop, drain, rejected r5 and revoked grant. The ordinary helper correctly refused the jump. A separate modeled recovery used a unique operation, blocked r6 chained to r4, exact readback, external receipt and checkpoint. Refused stale term and old grant. Disable the old session and close its term before rotation. Require a fresh grant from ready. |
| C3 · Review | Separate normal path CL-9003 active r4 → review r5 spent the grant. I fetched and inspected the exact base/head/tree and full scope in a clean clone. Self-review and obsolete candidate failed transfer. Withheld further writes, unacknowledged delivery and reliance on changed head or target. A recipient acknowledgement conveys no integration authority. |
| C4 · Verification | Both clean audits and original readbacks passed below. Native PASS and smoke SKIPPED shared one execution UUID with distinct evidence IDs and manifests. Repeated with recordings. Both false-pass substitutions failed the original comparison. See A32-01 below. |
| C5 · Decision | On paper only, assumed complete reports, graph and custody for #33 over #32, combined tree equal to #33. Modeled owner approval once. Refused agent approval, duplicate merge, changed head/tree, target, dependencies, checklist, custody or reports, missing result and critical waiver. Modeled a fast-forward at the exact #33 SHA/tree. Quarantined failure or identity mismatch. Only a fresh integrated pass, final owner disposition and coordinator receipt allow done. No actual merge. |
| C6 · Custody | Verified all restored bytes. Substitution, corruption, missing file/backup and overwrite attempts failed against original anchors. Sentinels survived. See [failure controls](SYNTHETIC_RECOVERY_VERIFICATION.md#utility-limits-and-local-challenges). |
| C7 · Invalidation | With A → B → C, withdrawal at A invalidated B and completed C immediately. Reverse closure required all three. Refused incomplete enumeration, cycles, stale snapshots and parent pins, partial propagation, absent replacement proof and cleanup with C outstanding. After modeled acknowledgements, reverified A then B then C at unchanged integrations, each done r8 → reopened r9 → verification r10 → done r11 with replacement proof, recursive pins and renewed approvals. Zero new merges. Changed source requires redispatch. |

Local C2 model receipt SHA-256 `f24096ac7bcec086a37f1c83782fe1d2032f07b25d5c2aa15f148da320c078f2`, checkpoint `7bf3a95d2efadfe48339f5b5d32cb836f8286f2d4077e108973c7896783302cf`. An initial reviewer harness attempt mutated its own comparison snapshot and stopped before readback. I retained it and repeated with an isolated copy. The model exercises decision logic only. Repeat with complete witnessed exports, edits, grants, revocations, PRs, effects, counts and graph before reliance.

For C7 I also reran the reassessment model in memory with all three starting revisions set to 8 instead of the stock 8/13/18. All finished at 11. The model output digest for the replacement bundles was `31f957ce25396cd67cc38c3d29b31b2131c95c990803f46a86dcf0ee78aff5d1`.

## Integrated regression record

Two fresh full HTTPS clones on rootless Debian 13 Linux x86_64, UID 1000, Python 3.12.14, pinned G++ 14.2.0 and Godot 4.7.2. Each used its own PR base, target and candidate above. Ran [preflight, audit and standalone readback](WORKSPACE_CHECKLISTS.md#verify-the-linux-candidate) with the exact published path from each invocation. Both matched 189 Git blobs, advertised and fetched bases, source trees, compiler inputs, retained logs, artifacts and adjacent run receipts. All three stages exited 0 per head.

| Subject | Execution UUID | run.json SHA-256 | Source manifest SHA-256 |
|---|---|---|---|
| #33 | `8d596c43-cd46-48b1-8b8d-dff363571d54` | `7e0f5802a1bbd489b55d62cab582c220d92e8d14e477dfad8881c895164af2ac` | `29776e4f9d5400a010ab3f246dff75acb7543b1b0c4317027d96ec7e5cca3ab5` |
| #34 | `630040b5-9f4e-4c31-bdbc-95d03d22246f` | `9f60df74d5b3bf5dafaf42f28298e6018157063183c07e485c502e901cbc94a3` | `9b6dd8de9316bd203c4d6cbf8619b26f42e1d0abb3d4ef9d7a3685048bf955d7` |

Both runs had **15 PASS, 2 SKIPPED, 0 failed or blocked**. Compared every original row with the fixed Linux requirements. Preflight, snapshot, compile, archive, both links, native, inputs, render, 240,000-frame WAV, import, gesture, icon, sound designer and artifacts passed. All ten external exits were zero and their log hashes matched. Only expected missing-mapping diagnostics. Smoke and recordings had no Linux mapping and no exit.

On each head, [infrastructure contracts](../../scripts/test_infrastructure_contracts.py) with original run 6/6, [bundle](../../scripts/test_evidence_bundle.py) 5/5, [provenance](../../scripts/test_provenance.py) 16/16 and [retained evidence](../../scripts/test_audit_evidence.py) 14/14 passed. On #33 [completion controls](../../scripts/test_audit_completion.py) passed all five scenarios. Omission, alteration, missing pins, SIGTERM and SIGKILL left incomplete records without success receipts. Kept original runs, expected failures and local challenge records in the session. Durable external custody remains outstanding. Checked local Markdown destinations and fragments across the changed documents and both reports, ancestry, scope and whitespace.

### Nonblocking improvements

- **[A32-01](INFRASTRUCTURE_INTEGRATION_REVERIFICATION.md#int-04--pass) stays with Phase 10 QA.** On both runs I made smoke, then recordings, mandatory, changed task and manifest to observed pass with exit 0, removed the gap and replaced the adjacent digest. The offline transfer helper accepted each pair. The original manifest anchor rejected each, and the frozen checklist and original run independently contradicted them. Add both regressions. **Always retrieve the original run and compare criteria, identity, status, exit, logs and artifacts against independently retained digests.** Helper agreement alone is insufficient.
- **Decision wording.** The storage guide calls retention a proposal and the earlier owner checklist still asks for authorization. At the next documentation update cross-link the dated #34 exception at the point of use. The [latest owner entry](INFRASTRUCTURE_OPEN_DECISIONS.md) already controls. It does not authorize additional transfers, grants or probes.
- **Utility reporting.** Consider distinguishing whole-ZIP hash display from comparison in CLI output. The existing separate hash comparison is required and sufficient for this fixed sample.

## Blocking evidence and owner checklist

### G1 · Read-only administrator inventory

- [ ] With an independent reviewer record UTC, plan, visibility, effective inherited and local rules for main, each stack and actual destination, integration and release refs. Map owner, admins, collaborators, teams, apps, workflows, bots, keys and token scopes to effective write, merge, delete, history, settings and bypass powers. Identify common logins without recording secrets.
- [ ] Check PR requirement, eligible independent approvers, stale dismissal, last-push review, trusted checks, update/force/delete restrictions and exceptions. Confirm Issue edit visibility, clock, external journal and exclusive supervisory control. Mark each control observed, demonstrated, unavailable, untested or manual. Stop on missing history, incompatible requirements or unaccepted exposure.

### G2 · Separate authorization required

- [ ] Authorize precise equivalent disposable refs, principals and challenges separately. With owner, administrator, independent reviewer and verifier repeat C3–C5. Challenge self/stale approval, non-owner merge, direct and force push, deletion and every bypass. Record supervised refusals separately from any specifically authorized provider test. Capture rule snapshot, account, operation, UTC, response and before/after SHA. Stop on unexpected success.
- [ ] Demonstrate owner-only reviewed merge and separately reviewed revert, each with fresh pins, approvals and independent final checks. Return gaps for reassessment and explicit owner acceptance or refusal with mitigation, responsible person and retest date. No G1 inventory, G2 probe, permission change or merge was performed here. **INF-REV-003 stays open before shared operational writes.**

### W1, D1, D2, K1 and R1

The [storage procedure](EVIDENCE_STORAGE_SETUP.md) is practical for this small flat packet if the owner verifies private nonsynced Windows storage and separate restricted Drive custody. A synced mirror could propagate deletion. Account compromise, lost recovery keys, inherited access and same-name versions remain risks. Use distinct object IDs, versioned copies, independent anchors, effective-access checks and recovery without the laptop. Complex nested evidence still needs separate internal inventory and format checks.

Apply the approved UTC **review** deadlines. Synthetic material is due 30 days after independent disposition, routine logs/checks/builds 90 days after gate disposition, unique failures/release evidence/registry snapshots/anchors 365 days after the last dependent gate closes, and identifiable recordings/notes 30 days after evaluation within consent. Default reader window is at most seven days per review. Record actual dates, review monthly and 14 days before deadlines, honor shorter rights, renew or escalate. Preserve mandatory successes and failures through holds and follow-up. No automatic deletion. Rights conflicts suspend use and lost proof invalidates descendants.

- **INF-REV-004** — owner and custodian complete W1, document permitted and separately authorized denied/expired retrieval in D1, and prove backup-only D2 recovery with integration QA. Require direct and indirect acknowledgements, verified recovery, cleared holds and separate scoped owner authority before any cleanup. No live export.
- **INF-REV-006** — maintainer and separate verifier use the recovered bytes for K1. Require both trace directions, fresh executions and refusal of stale guidance, missing failure and proposal-only closure. Original assessors receive distinct custody and knowledge results for R1.
- **Phase 7.7** — assess 7.3 through 7.6 in order. Require an uninvolved reviewer and separate verifier on actual integration, full clean exercises, coordination snapshot recovery and pending-write reconciliation, product compatibility, original assessor dispositions and final owner decision. Re-fetch main, head and target. Any changed pin, authority, dependency, checklist or evidence requires impact assessment, affected repeats, renewed review, verification and owner approval. Return edits through ready. Activation remains a separate owner decision.

Preserve [all product gates](INFRASTRUCTURE_IMPLEMENTATION_PLAN.md#product-compatibility-checks-for-77) and [repository obligations](../../AGENTS.md). INF-REV-005 remains closed only in its accepted Linux scope. NATIVE-REV-001, Debug/Release and sanitizers, M0, V2-I-03 mapped Windows x64 DLL load, mixer and five suites including progressing saved-WAV, synchronized, event-only and legacy playback remain separate. Require V2-I-04 Android build/export, ABI, actual APK and loaded module identity, installation/upgrade, connected playback, routes and interrupts, conditional iOS and human listening/UX. Preserve OD-008 [SPEC-REV2-001](../planning/SPECIFICATION_CORRECTIONS.md#spec-rev2-001) and OD-027/V2-027 on the same hashed release candidate. No critical waiver or substitute platform credit.
