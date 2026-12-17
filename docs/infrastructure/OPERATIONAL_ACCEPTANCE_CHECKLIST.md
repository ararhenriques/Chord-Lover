# Operational acceptance checklist

**Pending independent acceptance.** Use synthetic tasks only. No exercise here authorizes a live Issue, permission change, transfer, deletion or merge. Use the [owner checklist](INFRASTRUCTURE_OWNER_ACTIONS.md) to schedule separately authorized work. Repeat on the actual integrated candidate for Phase 7.7 after the preceding gates.

For each row keep a separate dated record with actor, role, session, actual principal, host, task revision, exact candidate and target pins, inputs, action, expected and observed results, raw evidence IDs and hashes, unchanged state after refusal, exceptions, owner and next gate. Label modeled roles, witnessed decisions and provider observations separately. A missing prerequisite is blocked. Stop on any unexpected success, preserve both attempts and reconcile before another turn.

## Cloud exercises

Use disposable offline copies and the [one-turn procedure](OPERATIONAL_POLICY.md#one-turn-at-a-time). For a first rehearsal one author may model the actors. Independent acceptance requires the actual separate sessions below. Use the [v2 examples](TASK_EXAMPLES.md) for shapes and [matrix](INFRASTRUCTURE_ACCEPTANCE_MATRIX.md#consolidated-correction-register) for INT-01 through INT-04.

| ID and actor on rootless Codex Cloud | Positive exercise and required challenge |
|---|---|
| C1 · Coordinator with owner witness | Start synthetic intake r1 with null predecessor. Freeze the exact LF-terminated bytes, external intent, single write and matching readback. Confirm receipt and tips. Review scope at r2, reserve and claim r3, acknowledge and receipt active r4. Admit one scoped check. Refuse second issuer, duplicate operation, masked edit, old receipt, changed scope, wrong session, unacknowledged or expired grant and missing owner clearance. |
| C2 · Coordinator and independent reviewer | Interrupt withdrawal r5. Restore an r4 export with the pending intent. Deny use, retain reservations, prove positive stop and drain, reconcile every attempted write and rejected revision, receipt blocked r6 from r4, checkpoint and require fresh grant. Reject late old-term action. Reconcile counts, history, receipts, revocations, PR effects and graph before any restart. |
| C3 · Implementer then separate reviewer | Freeze a private change and hand off at r5 on the normal path. Spend the grant. Reviewer fetches assigned base, head and tree in a clean clone, checks full diff, evidence and negative controls and returns a disposition. Refuse self-review, further worker writes, missing acknowledgement and a changed head or target presented with old approval. |
| C4 · Separate verifier | Follow the [Linux checklist](WORKSPACE_CHECKLISTS.md#verify-the-linux-candidate) including standalone readback. Compare every row against the original run and frozen checklist. Transfer native PASS and smoke SKIPPED under one UUID with different evidence IDs and manifests. Alter task and manifest together to claim mandatory smoke passed, exit 0, and replace the adjacent anchor. Reject against original anchor and run. Repeat for recordings. Missing mapping never earns Windows credit. |
| C5 · Owner with coordinator and verifier | On paper compare proposal, target, review, verification, dependency and custody pins. Record exact owner decision. Reject agent approval, a duplicate merge request, stale approval after push, missing required result and critical waiver. Model owner merge and final verification on the actual integration identity before done. Require quarantine on final failure. Actual disposable demonstration is G2. |
| C6 · Custodian and QA | Run the offline tests below. Verify and restore the sample into a fresh directory. Compare all bytes. On disposable copies change the failure, substitute both payload and manifest, remove a file or backup and offer an existing destination with a sentinel. Require refusal and intact originals. |
| C7 · Coordinator and boundary QA | In a synthetic chain A → B → C withdraw A's evidence. Block both direct B and indirect C even if done. Reject omitted C, stale export, partial propagation, cyclic graph and cleanup with one consumer outstanding. Record all acknowledgements. At unchanged integrations repeat done r8 → reopened r9 → verification r10 → done r11 in order with replacement proof, refreshed pins and fresh approvals. Zero new merges. Changed source requires fresh dispatch. |

Run from a reviewed clean checkout with Python 3.10+ and format-capable jsonschema. Supply the literal published path after successful readback. The helpers cover subsets of these exercises. They cannot establish live authority or replace manual original comparisons.

```bash
python3 -B scripts/test_evidence_bundle.py
python3 -B scripts/test_infrastructure_contracts.py "$record"
python3 -B scripts/test_provenance.py
python3 -B scripts/test_audit_evidence.py "$record"
```

## Owner and external exercises

| ID and required actor / environment | Required result and refusal |
|---|---|
| G1 · Administrator and independent reviewer / GitHub settings | Complete [read-only inventory](INFRASTRUCTURE_OWNER_ACTIONS.md#administrator-checklist). Distinguish demonstrated technical protection, observed configuration, unavailable controls, pending tests and owner-supervised rules. Reject shared login as proof of separation. |
| G2 · Owner, administrator, separate reviewer and verifier / explicitly authorized equivalent disposable GitHub targets only | Repeat C3–C5. Challenge self/stale approval, non-owner merge, direct and force push, deletion and each bypass. Refuse at the supervised turn. Only with specific probe authority test actual restrictions on expendable refs. Capture rule snapshot, account, request, provider response, before/after SHA and UTC. Never claim a denial for an untested or permitted path. Demonstrate reviewed owner merge and separately reviewed owner revert with fresh pins and independent final checks on each. Return every gap for risk disposition. |
| W1 · Owner, custodian and independent anchor reviewer / Windows laptop | Verify [storage prerequisites and sample](EVIDENCE_STORAGE_SETUP.md), compare all ten payloads with originals, retain independent digest history and confirm primary readback. Refuse missing rights, invalid or expired grant, unexpected inherited reader, replacement ZIP and overwrite. |
| D1 · Owner and authorized access tester / private Drive and Windows | Under specific approval back up the sample only. Verify version and permitted read. With an approved test principal outside the reader list, demonstrate actual denied retrieval of the private object. Check expired access is refused. Preserve provider evidence separately from policy refusals. A publicly available fixture cannot prove a private object is protected. |
| D2 · Authorized restore operator and integration QA / Drive to clean isolated Windows destination | Recover only from that backup and independent record. Verify original manifest, file set, lengths, hashes, formats and actual retrieval. Challenge paired substitution, corrupt trace and unavailable backup on copies. Refuse early cleanup even after a successful restore while any consumer or mandatory hold remains. |
| K1 · Maintainer and separate verifier / approved clean Linux session with restored files | Perform the replay below without access to the author's working copy. Record both trace directions, new executions and challenge results. Refuse replacement, stale guidance, missing first failure and proposal-only closure. |
| R1 · Independent reviewer and owner / reviewed records from all environments | Check failures caused stop, notification and C7 invalidation. Assess manual risks, admin results, original anchors, retrieval denials, restore and verifier records. Return findings to original assessors. Missing evidence keeps the corresponding use on hold. |

## Independent replay

Give the recipient EX-CURSOR-1 and reviewed references. Before comparing with the answer below, have them trace the original failure from the recovered `KNOWLEDGE_EXAMPLES.md` and record each hop. Inspect the recovered Python source and compare its exact LF bytes with the Python fence, and `EX-F-1.txt` with the first text fence and `before.stdout`. Verify against the [reviewed output hashes](INFRASTRUCTURE_INTEGRATION_REVIEW.md#knowledge-and-recovery) retained independently before backup.

In Bash from the verified restore, with a private existing parent, choose a **new sibling** directory. Capture all three runs even though two failures are expected. Preserve the outputs. Record new execution UUIDs, UTC, operator, Python version, restored candidate, command and exit for each mode.

```bash
set -eu
umask 077
out=$(mktemp -d ../replay.XXXXXXXX)
python3 --version > "$out/python.txt"
for mode in before after stale-reader; do
    code=0
    python3 -I -B fixture.py "$mode" > "$out/$mode.stdout" 2> "$out/$mode.stderr" || code=$?
    echo "$code" > "$out/$mode.exit"
done
for mode in before after stale-reader; do
    expected=1
    if [ "$mode" = after ]; then expected=0; fi
    test "$(cat "$out/$mode.exit")" = "$expected"
    test ! -s "$out/$mode.stderr"
    cmp "$mode.stdout" "$out/$mode.stdout"
    sha256sum "$out/$mode.stdout"
done
cmp EX-F-1.txt "$out/before.stdout"
```

Expect exits **1/0/1**. EX-CURSOR-1 leads through EX-ADR-2 and the superseded stored-field clause of EX-ADR-1 to EX-OBS-1 and EX-F-1. Preserve the absolute diagnostic input and recurrence EX-OBS-1B. Follow producer → one writer conversion → stored list → reopened cursor → EX-REG-1. Correct writer and cursor yield `[0, 25, 80]` at origins 100 and 50. The stale reader subtracts twice despite a correct writer. Zero masks both errors. Reject UI latency as established cause, writer-only success and extrapolation of EX-L-1 to musical policy. Keep separate custody, verifier and reviewer records under [INF-REV-006](KNOWLEDGE_LIFECYCLE.md#inf-rev-006-acceptance-exercise).
