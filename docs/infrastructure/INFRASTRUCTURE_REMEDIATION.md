# Phase 7.1 infrastructure remediation

**Pending independent reverification and final owner disposition.** Baseline [PR #14](https://github.com/ararhenriques/Chord-Lover/pull/14) at `88480e6c249f673ca114c8351fbeae152d1127e1`. The [review](INFRASTRUCTURE_REVIEW.md) remains historical. The [architecture](INFRASTRUCTURE_ARCHITECTURE.md#live-task-contract) proposes corrections for both approval blockers. The following are paper traces and expected results for independent challenge.

## INF-REV-001 · Assignment authorization

Assume ready revision 8, no grant, owner-confirmed term 4 with A as sole session. Letters denote each actor's read, unconditional write and verification in order under the old procedure. Both actors previously verified their own revision 9 in each schedule. Under serialized manual assignment B cannot enter the turn. Test both normal refusal and an injected out-of-turn edit.

| Schedule | Expected decision |
|---|---|
| ABAABB | A reads, B's read confers no authority. A writes and verifies. B's later overwrite cannot authorize B. Stop A on divergence and hold its reservation. |
| ABBBAA | B writes and verifies between A's read and write. B lacks a receipt. A must stop on changed history even if its own write masks B's edit. |
| BAAABB | B reads first but has no turn. A may obtain the only valid grant. B's stale write after A verifies freezes further actions. |
| BABBAA | B reads first and overwrites after A reads. Neither B's readback nor A restoring its expected bytes clears the intervening edit. Freeze both. |

Reverse identities for B as sole issuer. With two apparently current terms admit neither. A successful write alone never starts work. In the clean case A receipts claimed 9 for worker W, W acknowledges and A receipts active 10 carrying the same grant. W checks the current tip and gets supervised clearance. Changing paths at 10 breaks the digest. Substituting a claimant at 11 lacks the next authenticated receipt. Replaying 9 fails the tip check. Each independently stops use.

Suppose instead a withdrawal write at 11 times out. Freeze even if the export still shows 10. Establish W stopped, reconcile the attempted write, verify drainage and record recovery at 12 with the grant revoked. Close term 4 before term 5, then issue ready 13 and a distinct claim 14. If A writes late under term 4, reject even revision 15, stop the successor, investigate the failed drain and require renewed recovery. If drainage cannot be proven, never open term 5. Preserve ordered intents, receipts, refusals, stop acknowledgments and owner cutover for replay. The guarantee covers legitimate supervised actions only. An unobservable history gap or unverifiable identity makes this mode unsuitable.

## INF-REV-002 · Dependency validity

Use the [completion contract](INFRASTRUCTURE_ARCHITECTURE.md#completion-and-dependency-validity). Letters abbreviate stable task IDs and hashes below. Each disposition references the frozen criteria, lane results, manifest digests and authenticated approvals.

1. A is done at 20 on X with disposition a1 including required physical playback. B pins that bundle and is done at 30 on Y with b1. C under review pins B30 and has a proposed integration approval. Reverse lookup from A reaches B then C.
2. Withdraw a1's device run. Immediately quarantine B and suspend C, including its approval. Record A reopening at 21, B reopening at 31 and C blocked. If the reverse index omits C, rebuilding from forward edges exposes the gap and freezes dispatch. A stale export cannot establish continuous validity.
3. A rapidly recloses at 24 on unchanged X after a new matching hardware pass and independent a2 disposition. Even a reader missing the open interval rejects A20 by history and bundle mismatch. A build-only substitute or absent device row must prevent A24. B cannot simply relabel b1. Review assumptions and playback impact for both descendants, refresh B's input, repeat affected checks on Y and obtain b2 and done 35. C must replace B30 with B35 and renew review and verification even if its diff is identical.
4. Owner merges C after renewed proposed checks. Final integrated Z fails playback. Keep the failed manifest, block C and quarantine Z and any consumers. Reject attempts to use proposed approval, mark done or start dependent work. Notify owner and consumers. Review a repair or revert, repeat integration checks and reconcile the graph before unlocking. Only a verified solution satisfying C's criteria with fresh approvals can complete C.

Retain graph snapshots, invalidation acknowledgments, impact decisions, old and new bundles and final failure record. Reject any gate that accepts stale evidence, including during partial propagation.

## Remaining holds and scope

The [implementation controls](INFRASTRUCTURE_IMPLEMENTATION_PLAN.md#mandatory-review-controls) specify operators, negative controls and evidence. INF-REV-003 remains open before shared writes or live adoption, INF-REV-004 before dependent cleanup or live evidence transfer, INF-REV-005 before 7.2 provenance acceptance and affected 7.4 builds, INF-REV-006 before 7.6 knowledge acceptance.

[INF-001 C, INF-002 A, INF-003 A and INF-004 A](INFRASTRUCTURE_OPEN_DECISIONS.md) remain provisional. No new choice requested. Git and JSON snapshots, SHA-256 and manual comparisons suffice to model the cases. They cannot establish authenticated current history, protected targets, custody or independent access. Demonstrate those separately before reliance. Escalate changes to authority, services or expenditure.

Static scope review preserves M0 characterization, M1 recording dependencies, SPEC-REV2-001 before M2 timing approval and OD-027 release vetoes. FB-001 stays proposed. No live protocol, runtime check, product credit or Phase 8–13 implementation.
