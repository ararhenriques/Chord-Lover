# Infrastructure integration remediation · Agent 31

**Request independent retest of INT-01 through INT-04. Hold operational adoption and Phase 7.7.** The [original review](INFRASTRUCTURE_INTEGRATION_REVIEW.md) and [acceptance matrix](INFRASTRUCTURE_ACCEPTANCE_MATRIX.md) stand unchanged. The corrective author executed the checks below. Coordination, authenticated identities, reservations, independent decisions and custody in the examples are simulations. The [owner actions](INFRASTRUCTURE_OWNER_ACTIONS.md) require separate evidence.

## Source and ancestry

Repository `ararhenriques/Chord-Lover`, branch `remediation/agent-31-infrastructure`, destination `review/agent-30-infrastructure-integration`. The advertised start matched `531a972d839c8cc8f1033f211dcb7e36ecd8f5d7`, tree `09e59c13259bb9a4f2d0f4051d0bcfe887a4afac`. Four local two-parent integrations followed that first parent in order. Each second parent was the exact open draft head. The common historical fork `44372c62f73ed4c95b87f30de1d66fa687dcd0f0` supplies the draft diffs only.

| Input | Second parent | Integration commit | Resulting tree |
|---|---|---|---|
| #20 | `9ff529ab0373273c3f80bdbc69f19aebf35cb218` | `9401ea652bf4b5b11e80b72c5b85f5824349bd68` | `bfa0d66789ce96d1774e76bfa8ecd04a4d2c371d` |
| #21 | `01d447a15ccf9f7a3a517b033700f29d7bf9898c` | `1e5462f72c294a5cd461079110e885b8cb3721d9` | `f1faf5f8bdff3b4f2ededc9ee02e4f2158746273` |
| #22 | `241728ca1219019dc542f529cde951fb9c3f1d35` | `28a310e0f13cc711a01481474a4e052cd9afb748` | `15467d5a0f7f7e1887eb6eab4c04cc4b312d78ce` |
| #23 | `201ab797c66e451acf6bcd9fc2b8f63362f37c3c` | `f72293474dbd69d6734dfb4eaca417c4d22e8dcf` | `44bbfdac11c627e3fddd84328b83b735c56fbb80` |

All 50 contributed paths matched their draft modes and blobs before correction. This tree also includes Agent 30’s two reports. The corrected contracts are at `f327affb2a8bddaff1560145a9aab4de6fd53d6a`, tree `2ad8c64c09ee1742696362522e7e68f3d9cd7a4c`. The reporting commit adds this document and the owner plan. Use the PR’s externally recorded final head, tree and fresh audit receipt to verify that commit. Embedding its own hash here would change it. Historical implementation reports describe their original draft versions.

## Corrections and author exercises

### INT-01 · Constructible receipts

[TASK_SCHEMA.json](TASK_SCHEMA.json) v2, [task management](TASK_MANAGEMENT.md#receipt-sequence), [lifecycle](TASK_LIFECYCLE.md), [examples](TASK_EXAMPLES.md) and all seven [Issue templates](../../.github/ISSUE_TEMPLATE/) separate the predecessor from the proposed edit. Only prior receipt metadata and the pre-operation history tip enter the payload. The sole coordinator freezes bytes, records the pending intent outside them, writes once, checks origin bytes and edit history, issues the receipt and obtains a separately retained tip. Confirmation never edits those bytes.

The CL-9001 exercise hashed the entire UTF-8 content between fence lines including the last LF. The first predecessor was null. The second payload included the hash of receipt 1. The following SHA-256 values are deterministic simulation results.

| Revision | Payload | External receipt |
|---|---|---|
| Intake 1 | `5f8297593aef84a5a1d15eac4f17649df2353ad9db4f24debe4259948eca4c11` | `6338fc44c2bf4f8c37617a69958109dda1444638cd5053d7bc60a9e5be9b33c9` |
| Ready 2 | `6ede2626d41ac8a9d9a5ffcbd24194e805e15143f8d57213e8b022d35355b41d` | `d33f91d2432c7826fb1c32e46d63506db19e8fd132805bc694bc0766e1858550` |

Claim 3 and acknowledged active 4 allowed one simulated supervised action. Missing write, self-digest, lost LF, changed bytes, masked edit, stale tip, different grant/session, missing go-ahead and competing terms were denied. Interrupted withdrawal 5 froze 4 and retained the slot. Ordinary succession rejected recovery 6. Require positive stop, drain, independent effects reconciliation, rejected-revision log, blocked recovery and checkpoint before new dispatch.

An initial race model overcounted by allowing a claimant that had already observed a competing write. After requiring both initial reads to see ready, 4 of 20 schedules showed double apparent success under unsynchronized writes (ABAABB, ABBBAA, BAAABB, BABBAA). Exclusive issuance and complete history remain essential.

### INT-02 · Integrated reassessment

[Transition table and diagram](TASK_LIFECYCLE.md#exception-transitions), task schema and [handoff protocol](HANDOFF_PROTOCOL.md) now permit final verification → done for an already integrated, reopened implementation. Preserve the original merge and all superseded completions. Renew verification-only dispatch, pins, approvals and dispositions. Proposed implementation still requires an owner merge.

| Node | Old done | Reopened | Final verification | New done | New prerequisite |
|---|---:|---:|---:|---:|---|
| A | 8 | 9 | 10 | 11 | None |
| B | 13 | 14 | 15 | 16 | A11 |
| C | 18 | 19 | 20 | 21 | B16 |

A8 withdrawal quarantined B and C immediately. Partial acknowledgement, unknown/self/cyclic edges, absent replacement evidence, stale completion and stale parent pins failed. Only after full propagation did simulated reviewers and verifiers renew the whole bundle in order. All three commit/tree pairs remained unchanged. **Zero new merge events.** A separate file rehearsal retained 12 schema-checked snapshots with intents, LF-exact readbacks and simulated receipt anchors (CL-9031–9033). It exercised storage and comparisons under one account. Neither rehearsal authenticates a person.

### INT-03 · Workspace verification

[Checklist](WORKSPACE_CHECKLISTS.md#verify-the-linux-candidate), [layout](WORKSPACE_MANAGEMENT.md#directory-contract), [workspace lifecycle](WORKSPACE_LIFECYCLE.md), [parallel work](PARALLEL_DEVELOPMENT.md) and [findings guidance](FINDINGS_MANAGEMENT.md) use the accepted 7.2 interface. I ran both Bash blocks from the checklist in separate complete clones on main and the named remediation descendant. Live advertisement, fetched ref, assigned candidate, tree, clean full source and manifests matched. Omitting the candidate on the descendant stopped with “stale checkout or moved ref”. Substituting the historical fork as base stopped with “unexpected target base”.

| Audited commit and tree | Published run ID | SHA-256 of run.json matching run.sha256 |
|---|---|---|
| Main `2dee288b38dbf66c1e2129bf1129f257f7979f57` / `953c0204a343eace52a5b6003078332e4d3f28c7` | `190976d1-2bc4-45bd-8710-d0ae912d1979` | `9d784503f44be0c9c25840c11d5a6b4563de29cc2aab7343caa74836b2e62d08` |
| Corrected contracts `f327aff` / `2ad8c64` above | `f0aeae11-b5f2-45f3-bb34-596be0cbca37` | `a6bbfcb4c244d6b89866478e41354c197964919eefbe70b0351e39cf9e19292d` |

Each audit and standalone reader exited 0. UID 1000, Python 3.12.14, pinned Debian G++ 14.2 and Godot 4.7.2. Each had 15 PASS, two SKIPPED and no failure or block. Native, 240,000-frame WAV, import, gesture, icon and Sound Designer passed. WAV SHA-256 `d367fb8173e1f92440969bd6fbfe4656db02dbf919e1496099cbbc0b6418bf6c` matched. Smoke and recordings lack Linux mapping. Provenance controls passed 16/16. Retained-evidence controls passed 14/14 on copies of the descendant run, including changed records, substituted objects and rules, interrupted readback and altered WAV/logs. No accepted environment script changed.

### INT-04 · Execution and evidence transfer

[Evidence schema](EVIDENCE_SCHEMA.json) v2, [projection](EVIDENCE_MANAGEMENT.md#task-and-workspace-interfaces), task schema, [handoff examples](HANDOFF_EXAMPLES.md), [knowledge interface](KNOWLEDGE_MANAGEMENT.md#interfaces-to-the-provisional-phases) and [templates](templates/) distinguish a shared runId/runRef, unique observation evidenceId and immutable manifestRef plus external digest. Each retry and independent verification has fresh identities and prior evidence links.

For synthetic CL-9003, the author modeled active r4, one supervised check transfer, spent grant and review r5. The actual workspace and execution came from the descendant row above. The recipient round-tripped the full task, fetched each issued manifest separately and compared every projected field. Native pass and smoke skip retained that same UUID. Their respective simulated manifest SHA-256 values were `435f04d8aa142f674eaa9dfa335d1eed98bb3118e7859475d97bfd8aa9b875b6` and `acd0defe333b65d52b87845c7aa4fb3abe79773b38b0d7b8c52684b08dd8bc5d`. The scope is transfer of two checks. The complete audit remains intact. Task clocks, roles and placeholder digests in the rehearsal are illustrative. Only the referenced audit supplies actual execution provenance. The skip supplies no Windows evidence.

Conflicting operator or locator, duplicate observation, altered bytes, missing check, mandatory skip, skip recast as pass, invalid classification, self-review and old-candidate approval failed. Retry and separate-verifier identities were modeled only. Recipient acceptance grants no completion. For CL-9023 the published input and output hashes matched and the wrong third failed. The only supported lesson is that this fixture distinguishes that substitution.

## Validation and independent retest

1. Fetch the exact PR head and destination into a fresh complete clone. Compare the four second parents, current main, destination, changed paths and tree. Run `git diff --check 531a972d839c8cc8f1033f211dcb7e36ecd8f5d7 HEAD`. Scope is the 50 draft paths, one [offline rehearsal](../../scripts/test_infrastructure_contracts.py) and the two reports. All 354 relative Markdown links resolved. Agent 30’s two historical blobs and Git whitespace checks passed. No application, product decision, workflow or 7.2 implementation change.
2. Repeat the Linux checklist on baseline and PR head. Use the printed record in `python3 -B scripts/test_infrastructure_contracts.py "$record"` after successful standalone readback. Without a path the script uses invented run data. Python 3.10+ with format-capable jsonschema is needed for this optional test only. Six author tests passed with jsonschema 4.26.0, including Draft 2020-12 schema checks, duplicate-key rejection, seven examples, seven deliberately invalid intake skeletons, handoff fragment and manifest. Repeat `python3 -B scripts/test_provenance.py` and `python3 -B scripts/test_audit_evidence.py "$record"` on the assigned host.
3. An uninvolved reviewer should independently reconstruct the [four matrix challenges](INFRASTRUCTURE_ACCEPTANCE_MATRIX.md#consolidated-correction-register), including authenticated recovery from a stale export, complete reverse history, negative controls and final integrated disposition. Use a separate verifier. Compare raw checks, artifacts and manifest bindings. Rebuild, repin and renew approvals after any upstream, dependency or candidate movement.
4. The unchanged [knowledge fixture](KNOWLEDGE_EXAMPLES.md#executable-fixture) reproduced exits 1/0/1 with empty stderr, Agent 30’s three stdout hashes and the exact original failure. Preserved private traces include both nonzero origins and the zero control. Execute the [owner plan](INFRASTRUCTURE_OWNER_ACTIONS.md) for INF-REV-003, 004 and 006. Local logs, failed controls, run directories and synthetic records are private workspace evidence only. They lack durable, independent custody.

## Integration recommendation and overhead

Review the consolidated head as one candidate, assessing 7.3 → 7.4 → 7.5 → 7.6 in order. Keep the original drafts untouched. After independent dispositions and applicable holds, the owner can preserve ancestry through this stack, recheck against current main, decide template publication and verify the actual integration. Avoid separately replaying the four originals over the corrections. Do not infer acceptance from branch ancestry.

Manual coordination costs one exclusive turn and external receipt per revision, per-check manifests per execution, impact review for each affected consumer and separate review, verification and custody work. Reference one execution record, short task rows and one reviewed gate index. Combine the two restore exercises. Keep decision requests short and queue disputed work. No paid service or automation is needed for rehearsal.

INF-REV-005 stays closed only for accepted Linux provenance. NATIVE-REV-001 remains open with native engineering. Preserve Debug/Release and sanitizer work, mapped Windows DLL and advancing playback with synchronized, event-only and legacy cases, Android build/export and device identity, install/upgrade, routes and interruption checks, conditional iOS, listening, UX and candidate-specific release evidence. No product or milestone credit. Phase 7.7 still requires independent verification and owner disposition.
