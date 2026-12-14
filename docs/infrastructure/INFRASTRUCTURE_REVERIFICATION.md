# Phase 7.1 independent infrastructure reverification

**PASS WITH NONBLOCKING FINDINGS** for architecture. INF-REV-001 and INF-REV-002 pass design review. INF-REV-003 through 006 remain mandatory holds at first exposure. No live adoption, implementation credit or owner approval follows.

## Reviewed stack

Fetched all origin branches, compared GitHub PR metadata with advertised pull heads and checked commit ancestry. Each row after #13 uses the previous row's head as its base.

| PR | Base | Head | Reviewed head SHA |
|---|---|---|---|
| #13 | main at `7f7aa483ff8c46e202ce0271b4da6070b1be8307` | planning/agent-13-infrastructure-architecture | `6b76fe26b153a63b7d19c15be5b4f0b646a8ca11` |
| #14 | planning/agent-13-infrastructure-architecture | review/agent-14-infrastructure | `88480e6c249f673ca114c8351fbeae152d1127e1` |
| #15 | review/agent-14-infrastructure | remediation/agent-15-infrastructure | `7e9e2cd50ac41403611cde2aff233738ed9732e8` |

#15 matched the expected SHA. Its sole parent is #14, itself directly on #13. The #15 diff changes only architecture, implementation plan and open decisions and adds the remediation report under docs/infrastructure. No unexpected differences or whitespace errors. Started the review branch from a clean detached #15 checkout.

Compared the original proposal and [review](INFRASTRUCTURE_REVIEW.md) with the revised [contract](INFRASTRUCTURE_ARCHITECTURE.md#live-task-contract), [plan](INFRASTRUCTURE_IMPLEMENTATION_PLAN.md), [decisions](INFRASTRUCTURE_OPEN_DECISIONS.md) and [author traces](INFRASTRUCTURE_REMEDIATION.md). Used local enumeration for the old race and manual state transitions for the proposed rules. These checks establish no live security, permission, concurrency, recovery, device or runtime result.

## INF-REV-001 · High · Pass at design level

I enumerated all 20 choices of three A positions among six. Each actor reads the initial revision and timestamp or aborts, writes its own next claim unconditionally, then compares its own payload. Exactly the four rows below allow both to succeed. Under serialized assignment steps 1–7, give A the only confirmed turn. B must queue. Inject B's write anyway to distinguish a repository edit from an authorized action.

| Order | Decision under the revised contract |
|---|---|
| ABAABB | A can receipt a claim first. B's later overwrite has no authority. Freeze on mismatch and keep the reservation. |
| ABBBAA | B reads back its own edit before A writes. A's matching final bytes conceal an intervening history event. Deny both. |
| BAAABB | B's early read reserves nothing. A may claim, but B's stale overwrite breaks agreement before activation. |
| BABBAA | B writes between A's read and write. A's restoration cannot repair the predecessor history. Freeze. |

Swapping the sole issuer swaps eligibility. Two alleged current sessions give zero eligible actors. Even the successful claim needs worker acknowledgment, a receipted active transition carrying the same grant and a fresh supervised action. Hold the turn through acknowledgment so handover cannot run inside that action.

- From active 42, an editor changing claimant at 43 lacks a valid successor receipt. Changing paths at 42 breaks the exact fenced-byte digest. A missing receipt leaves the write pending. A forged name or copied receipt from another Issue fails authenticated issuer, node, operation or chain checks. An unverifiable signer also stops work.
- Replaying an old active grant after review fails current state and tip checks. A disconnected worker with matching cached bytes cannot resume without independent live comparison and a new go-ahead.
- Interrupt withdrawal at 43 after intent but before confirmed readback. Hold resources even after expiry. Obtain positive stops, inspect effects and drain requests with independent review. If 43 was the highest attempt, restore blocked at 44 or higher with explicit revocation, confirm and checkpoint. No blind retry or reuse.
- A competing successor must wait for proven isolation, disabled old session, final tip and owner closure. A late higher revision from the retired term invalidates the drain assumption. Stop the successor, reconcile and recover before redispatch. Unresolved gaps can stop work indefinitely.

**Feasibility limit.** GitHub lists ararhenriques as opener of all three PRs. Git reported unsigned head commits (%G? = N). Neither observation establishes distinct operators. Git preserves the reviewed trees but does not supply a complete authenticated Issue edit log, current owner tip or session shutdown proof. In ABBBAA a final-body-only reader would miss B. Without demonstrable history completeness even a clean-looking body is insufficient. Independent witnessed records and synchronous owner confirmations are plausible for a small supervised exercise, expensive for frequent handoffs and unproven here. Restrict use to synthetic records pending INF-001 and INF-REV-003. A compliant actor must stop on ambiguity. A rogue write or unseen change between observations remains technically possible.

At 7.3 coordination and QA must demonstrate authenticated freshness, refusals, drainage and recovery with synthetic histories. Repeat at 7.7. Before concurrent dispatch require owner-approved authority, serialized or conditional grant commitment with term fencing, conflict checks, idempotency and crash reconciliation. Issue readback alone cannot provide this.

## INF-REV-002 · High · Pass at design level

Applied the [completion rules](INFRASTRUCTURE_ARCHITECTURE.md#completion-and-dependency-validity) to a separate example. Each short pin below represents repository, CL ID, receipted done revision, integrated SHA, frozen checklist digest and disposition ID/version/digest covering lane outcomes, manifest hashes and approvals. Consumer approvals bind that same pin.

1. A8/X/a1 includes required physical playback. B12/Y/b1 accepts A8. C's proposed review accepts B12. Removing prerequisite-free nodes gives A, B, C. Reverse traversal from A reaches both consumers.
2. Withdraw a1 while C is waiting. Stop propagation after marking B but before updating C. C's apparently valid B12 still leads recursively to invalid A8. Deny merge, withdraw grants, quarantine integrated work and retain the freeze until all acknowledgments arrive. Dropping C from the reverse index conflicts with its forward pin. If enumeration is incomplete, freeze globally.
3. Restore a pre-withdrawal export with all three old records internally consistent. It proves no current tip. Permit read-only analysis during outage. Reconcile intents, prior edges, receipts and disposition history with current authorities before any transition. Missing history blocks even if every exported digest matches.
4. A build pass cannot fill the device row. After replacement hardware evidence and independent verification, allow A11/X/a2. Same X cannot validate A8 or erase the withdrawal. Reject reuse of b1 and C's old approval. Review direct and indirect impact, redispatch with refreshed pins, repeat affected checks and explicitly justify retained evidence. B can reverify integrated Y without another merge. Issue B16/Y/b2, then renew C's candidate, review and verification against B16.
5. Owner merges C after proposed checks. Playback fails on actual integration Z. C remains incomplete. Preserve failure evidence, block promotion, quarantine Z and descendants and notify owner and consumers. Only isolated, reviewed repair or revert with applicable checks, owner merge and fresh final verification can unlock the target. A successful revert still leaves C's objective outstanding.

Coordination and QA must demonstrate these denials at 7.3 and repeat at 7.7, including interrupted propagation and stale restore. A current graph alone cannot establish uninterrupted validity.

## Outstanding acceptance gates

The plan's mandatory controls require retained outcomes and independent retest. Missing proof blocks the stated use even before the scheduled exercise. None is operationally verified.

| Open finding | Counterexample and required correction | Responsible stage and hard deadline |
|---|---|---|
| INF-REV-003 · High | A shared login bypasses review on an intermediate target. Inventory identities, rules and bypasses on all targets. On equivalent disposable refs prove denial of self/stale approvals, non-owner merges, direct and force writes and deletion. Show reviewed owner merge and revert. | Administrator and independent reviewer, 7.4 assessment, **before shared writes or live adoption**. Return cost or weaker controls to owner. |
| INF-REV-004 · High | Cleanup deletes the only failed trace, or replacement of both artifact and manifest passes checksum. Hold until durable consumer acknowledgment or explicit release, preserve required evidence, anchor hashes independently and prove authorized separate-backup restore without branch or workspace. Test access denial, substitution and early deletion. Record consent, retention and renewal. Reopen on unique loss. | Custodian and integration QA, 7.4 exercise and 7.5 formalization, **before dependent cleanup or live evidence transfer**. Finalize INF-003 before external export or sensitive collection. |
| INF-REV-005 · Medium | scripts/cloud-setup.sh accepts cached HEAD despite modified input bytes. Separate provisioning, compare actual generated, ignored and untracked inputs to clean pins, reject or rebuild dirty caches, moved refs and stale binaries. Preserve a foreign sentinel and compare manifests. | Platform engineering, **before 7.2 provenance acceptance and affected 7.4 builds**. |
| INF-REV-006 · Medium | An indirect consumer follows a superseded timing note and a proposed test counts as closure. Trace both directions through successor and original evidence, reject stale guidance and independently replay an executable failing then passing fixture. Owner reviews changed musical intent. | Maintainer and independent QA, **before 7.6 knowledge acceptance**. |

## Authority and sequencing

INF-001 C (Issues and Git contracts), INF-002 A (owner-only merge), INF-003 A (restricted owner storage) and INF-004 A (existing supervised environments) remain provisional pending final owner approval. Only the owner merges and authorizes release. Author, reviewer and verifier remain distinct. No new services, spending or unattended access assumed.

No new circular prerequisite found. An isolated disposable host and provisional records permit 7.2 without 7.4. Synthetic references permit 7.3 before 7.5. Reconcile formats and independently repeat at 7.7. Phase 7 defines and demonstrates controls. Phases 8–13 retain permanent roles, standards, suite and CI expansion, supervised pilot, automation and production work respectively.

Checked AGENTS.md and docs/planning product decisions, specification, strategy, roadmap, traceability, open decisions, corrections and backlog against the plan's compatibility checks.

- M0 keeps V2-I-01/02 before V2-I-03, all eight preservation families and V2-001/T-02 full PCM characterization including 240,000 demo frames. Missing M1 baselines block entry.
- M1 keeps ownership and atomic admission before capture, validated decoding before import and stable IDs before destructive edits. Join at V2-A-04 before V2-007/022 and reopen with V2-T-03/04 before M2. scripts/cloud-audit.sh skips recordings. A build cannot prove the advancing WAV and event positions asserted in godot/tests/recordings_test.gd or replace required Windows and connected-device playback.
- SPEC-REV2-001 remains open before M2 WS04 timing approval. Require OD-008 policy, bidirectional transition traces, stale-attack negative control and independent correction review.
- OD-027/V2-027 retain critical vetoes for data loss or corruption, reproducible supported crashes, stuck notes or uncontrolled audio, restart-required routes, critical memory or security defects and missed approved critical performance targets. No critical waiver. V2-I-04 candidate identity and required human evidence remain mandatory. FB-001 remains proposed outside approved V2 scope.

**Final verdict — PASS WITH NONBLOCKING FINDINGS.** Both original architecture blockers are resolved in the proposed rules. Owner disposition and the four implementation holds remain outstanding.
