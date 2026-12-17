# Infrastructure integration reverification · Agent 32

**Technical acceptance — PASS WITH NONBLOCKING FINDINGS.** INT-01 through INT-04 are resolved for the consolidated manual contracts at [PR #30](https://github.com/ararhenriques/Chord-Lover/pull/30). No technical blocker remains in the [four retests](INFRASTRUCTURE_ACCEPTANCE_MATRIX.md#consolidated-correction-register). One offline test helper can miss a misreported result. Keep the original audit comparison in every handoff.

**Phase 7.7 operational readiness — BLOCKED.** Keep INF-REV-003, INF-REV-004 and INF-REV-006 open. The owner retains integration, activation and final acceptance. No live assignment, permission change, merge, external custody or product credit follows from this review.

## What was reviewed

Agent 32, 2026-12-17 UTC, `ararhenriques/Chord-Lover`. I compared GitHub PR metadata with live refs, fetched objects and clean full clones. The pins held at handoff.

| Object | Commit | Tree |
|---|---|---|
| Current `main` | `2dee288b38dbf66c1e2129bf1129f257f7979f57` | `953c0204a343eace52a5b6003078332e4d3f28c7` |
| PR #30 destination `review/agent-30-infrastructure-integration` | `531a972d839c8cc8f1033f211dcb7e36ecd8f5d7` | `09e59c13259bb9a4f2d0f4051d0bcfe887a4afac` |
| Candidate `remediation/agent-31-infrastructure` | `e6ea3c3948a45beac94baae17e477a5f21a1d772` | `4681e08460a3e127b50720a2e03a2f0af4117daa` |

Walking first parents from the destination toward the candidate yielded the following two-parent integrations, then corrections at `f327aff` and the two Agent 31 documents. All four advertised draft heads are ancestors. Each merge introduced exactly the draft's path set relative to historical fork `44372c62f73ed4c95b87f30de1d66fa687dcd0f0`.

| Draft | Exact second parent | Integration | Paths |
|---|---|---|---:|
| #20 | `9ff529ab0373273c3f80bdbc69f19aebf35cb218` | `9401ea6` | 12 |
| #21 | `01d447a15ccf9f7a3a517b033700f29d7bf9898c` | `1e5462f` | 6 |
| #22 | `241728ca1219019dc542f529cde951fb9c3f1d35` | `28a310e` | 16 |
| #23 | `201ab797c66e451acf6bcd9fc2b8f63362f37c3c` | `f722934` | 16 |

All 50 modes and blobs matched at the end of that sequence. The 53-path PR delta adds only the offline test and [remediation](INFRASTRUCTURE_INTEGRATION_REMEDIATION.md) and [owner plan](INFRASTRUCTURE_OWNER_ACTIONS.md) to that set. The only pre-existing destination file changed was AGENTS.md, adding the knowledge pointer. Prior independent reports remain intact, including Agent 30's [review](INFRASTRUCTURE_INTEGRATION_REVIEW.md) blob `d706a760862acb7c4fccdf03615326a347ea1b4c` and matrix blob `90b764a19a2a83f267b279849498690c8fcdfc06`. Application, planning, workflows and accepted 7.2 implementation are unchanged. Both base-to-candidate whitespace checks passed. I resolved 354 relative links in PR files, including 95 heading fragments, and seven pinned blob references. Read historical line references at their reviewed SHAs. For example, Agent 20's cloud_audit.py line 182 exists at `b575d8e` and exceeds today's file length.

## Independent retests

I wrote separate local producers and readers from the v2 contracts. All CL numbers below are synthetic. File reads, hashes, Git comparisons and process results are actual observations. One reviewer modeled the clock, actors, supervised turns, approvals, receipts, reservations and custody. The modeled owner journal was separate from the payloads but under the same account. These exercises cannot authenticate a principal or enforce exclusivity.

### INT-01 · PASS

For CL-9320 I started without a predecessor, reserved an intent location and froze compact UTF-8 JSON with a non-ASCII character and final LF. I hashed the literal fence contents, persisted the intent separately, wrote the simulated Issue once, extracted and compared its bytes and checked edit history. Only then did I issue the external receipt and append its hash to the owner journal. Ready r2 carries r1's receipt reference, revision, hash and time plus the pre-write history tip. Neither payload changed to confirm itself.

| Revision | Payload SHA-256 | Issued receipt SHA-256 |
|---|---|---|
| Intake 1 | `c3ac71a7aa324c87f3e35398b3a727f581b6b55990cd99a45bcfcfe7a9a22647` | `41af9312da966d60e0dedc6eb83c1966b9d08a1778670753228d9b30df32b81d` |
| Ready 2 | `0c5b85ea435f428806adf0f3886893ae4cd3446bb0ae5acb6d168c9558018cbc` | `5c40a9fcaf48c0678296c997f8fae7e5b44c487bc110c2a594fb6be2a089abe4` |

Claim r3 and acknowledged active r4 admitted one supervised native-log read. Removing clearance, reservation, source or graph confirmation denied it. So did a pending write, missing LF, masked edit, duplicate write, competing terms, stale tip, wrong grant/session, changed scope or expiry. Four of 20 unsynchronized schedules still allow double apparent success under the old rule. Exclusive issuance and full history matter.

Interrupted withdrawal r5 stopped use of exported r4 and held the slot. I recorded positive stop, drain, effect comparison, rejected r5 and revocation, then receipted blocked recovery r6 from r4 and checkpointed. The old grant stayed unusable. **Hold dispatch until coordination reviews recovery and issues a fresh grant.** This exercises the [receipt sequence](TASK_MANAGEMENT.md#receipt-sequence) for INF-REV-001.

### INT-02 · PASS

I used three existing two-parent commits as fixtures for a complete simulated intake → review → verification → owner integration record → final verification → done cycle. Each task compared one file from the proposed second parent and actual integrated commit with clean main bytes, challenged a changed byte, spent the grant at handoff and retained separate proposed and final observations. The synthetic tasks describe no actual authority over these historical merges.

| Task | Integrated SHA retained across reopening | Checked file under scripts/ | Old → renewed dependency |
|---|---|---|---|
| A · CL-9321 | `957bd1781192b572beb73745788bfd899d9c45c8` | provenance.py | None |
| B · CL-9322 | `c7a7260a7741abe88458a769d76ce35f4cea60cf` | cloud_audit.py | A8 → A11 |
| C · CL-9323 | `2dee288b38dbf66c1e2129bf1129f257f7979f57` | audit_checks.py | B8 → B11 |

All three trees equal the main tree above. Withdrawing A8's proof immediately quarantined A, B and C despite lagging done states. Rebuilding reverse edges exposed an omitted C. Duplicate, unknown, self and cyclic entries failed. Partial propagation, an export predating withdrawal and a journal missing B's reopening failed. A separate pass over intent, origin, readback, receipt and tip files reconciled the old checkpoint to the new one. The stale export still failed after reclosure.

Each node followed [done 8 → reopened 9 → verification 10 → done 11](TASK_LIFECYCLE.md#exception-transitions). After all acknowledgements I refreshed the verification plan and full pins in A, B, C order, reread the integrated bytes and issued new manifests, reviews, final approvals and v2 dispositions. Missing replacement evidence, old evidence or approvals, stale parent pins, mandatory skips and a proposed shortcut without reopening failed. Original implementation records stayed identical. **Zero additional implementation merges.** Renewed snapshot SHA-256 `e2a50da3a42cd6e3a2d6a1a75fb1bc95bf31310b64e799b49df4ce9c6120220a`. This tests INF-REV-002 mechanics with source comparisons. No hardware result is implied.

### INT-03 · PASS

I ran the [operator checklist](WORKSPACE_CHECKLISTS.md#verify-the-linux-candidate) in four fresh HTTPS clones. Each used the assigned target, full base, candidate and tree above. On main, base and candidate coincide. On the descendant I fetched PR #30's head and used its actual destination. The advertised and fetched tips, ancestry, clean input state, recorded HEAD and tree matched. Preflight, rootless audit and standalone reader each exited 0. I used the exact printed run.json from each invocation and matched SHA-256 to run.sha256.

| Execution | Original UUID | run.json SHA-256 |
|---|---|---|
| Main | `ae70d118-42e4-49d4-a065-a7b732abee29` | `015f5070dcc02c9dab48bac9b7885302704723ecc4cfc31bdaa6b02ddcaf819c` |
| Candidate | `379f499f-a52c-45a3-94d2-8f658bf6e174` | `f38db51b9369fad88ae07a95bed252ab58643332c650a69bb3cda5cddab41543` |
| Retry | `d32392fa-6b7a-466b-883c-9dfc00773a5f` | `26ce4585cf42b444755be4f4c279523ad1f722eec618896ffced34f39dd30a97` |
| Fresh repetition | `6d783864-8949-4c86-b533-3a62a79fd658` | `0e2ccd5d2defdcb75e2db22c669f620460229c24be0a7e7b047d0e0a6382e9f1` |

I rehashed each Git blob and the sorted file map. Main matched 127 files and `1001414770e3f3f35c11cf6b4e56dc6f32d990dfdeeda73c39214c97836cef78`. All candidate runs matched 181 files and `532733ef56bb74c929549bd3e804476de9e2f2d812daddf43154393378245202`. Generated and build artifact hashes matched.

With the historic fork or main supplied as the stack base, provenance exited 1 with “unexpected target base”. Omitting CHORD_CANDIDATE on the descendant exited 1 with “stale checkout or moved ref”. The moved-ref regression also passed. No live target moved during review. Any movement of main, destination, head or dependencies requires impact review, new pins, combined checks and fresh approvals before reliance.

### INT-04 · PASS

CL-9324 bound two checks at active r4. Review r5 spent the grant. I reloaded that task and fetched each manifest by its own reference, validated v2, compared the external digest and projected fields, then checked the underlying run, result, exit and reason. Let U be the candidate UUID above. Both rows resolve to `U.run`. Each evidence ID is the manifest name without `.manifest`.

| Manifest reference | Recovered observation | Issued SHA-256 |
|---|---|---|
| `E-U-native.manifest` | PASS, exit 0 | `900f89dfd84e80edbf659783cb99a5906468e21f42f38ad9bfa191aa7a5ed589` |
| `E-U-smoke.manifest` | SKIPPED, no Linux mapping, no exit | `2fe999cd54624af6e402733b645d7898f6340e5bccc5b7c738a34e8b567d1954` |

Conflicting operator, run reference, observation ID, manifest locator or check reuse failed, as did missing evidence, self-review, obsolete candidate approval, mandatory skip and promotion to pass. The retry and separate clean repetition produced new execution, observation and manifest identities linked to the originals. I modeled the separate verifier role. All executions used one account, so the repetition earns no authenticated independent-verifier credit.

**A32-01 · Low, nonblocking test coverage.** In a negative copy I made smoke mandatory, set the task and manifest to pass, supplied exit 0, changed the basis to observed, removed the gap and recomputed the simulated anchor. The [offline transfer helper](../../scripts/test_infrastructure_contracts.py) accepted that consistent packet. The original anchor and published smoke row both contradicted it. The [required recipient comparison](EVIDENCE_MANAGEMENT.md#issue-and-read-a-manifest) refused it. The helper checks internal agreement and has no original run argument. QA could add this paired substitution as a regression against the frozen checklist and original run. Never use helper success alone as approval.

## Integrated regressions and evidence limits

- Linux x86_64, UID 1000, Python 3.12.14, Git 2.56.1, pinned Debian G++ 14.2 and Godot 4.7.2 ed1daf0bf. Each run had 15 PASS, two SKIPPED, ten command exits 0 and no failure or block. Native, render/WAV, import, gesture, icon and Sound Designer passed. Only the known missing-mapping diagnostics appeared. Smoke and recordings stayed skipped. All stereo PCM16 WAVs had 240,000 frames at 48 kHz and SHA-256 `d367fb8173e1f92440969bd6fbfe4656db02dbf919e1496099cbbc0b6418bf6c`.
- With the candidate record, `test_infrastructure_contracts.py` passed 6/6 and `test_audit_evidence.py` passed 14/14. `test_provenance.py` passed 16/16. Controls included dirty inputs, foreign destination, stale outputs, altered logs, substituted objects and interrupted readback. Both Draft 2020-12 schemas, seven task examples, seven intentionally invalid intake templates, handoff fragment and manifest behaved as specified with format checking and duplicate-key rejection. The CL-9023 LF-exact input and output matched. Substituting 63 for 64 failed.
- I extracted [EX-REG-1](KNOWLEDGE_EXAMPLES.md#executable-fixture) unchanged from the #23 document. Its 715 bytes hashed to `5913e386871fbfe5d9ff69890529933f49385baa4391435b12110227a9a4aefc`. Separate `python3 -I -B fixture.py MODE` runs for before, after and stale-reader exited **1/0/1**, stderr empty. All stdout hashes matched [Agent 30](INFRASTRUCTURE_INTEGRATION_REVIEW.md#knowledge-and-recovery), including exact original failure bytes. From EX-CURSOR-1 I followed EX-ADR-2 back through the superseded stored-field clause of EX-ADR-1 to EX-OBS-1 and EX-F-1. Absolute producer → one writer conversion → stored list → reopened reader yields [0, 25, 80] at origins 100 and 50. Double subtraction breaks the reader despite a passing writer. Zero hides both faults. EX-L-1 is bounded to this fixture. UI latency, proposal-only closure and musical policy changes have no support here.
- Private evidence set `A32` retains raw runs, failures, reruns, harnesses, journals and challenged packets. Its 942-file SHA-256 list verified locally and hashes to `cb680887ba33d7bcb30d9662753e66393573314dde9bfabc08a1175380b0d48a`. The review workspace holds the originals pending owner custody review. Workspace loss can remove unique traces. These identifiers support comparison only.

## Owner decisions and integration sequence

The [owner actions](INFRASTRUCTURE_OWNER_ACTIONS.md) cover the [mandatory controls](INFRASTRUCTURE_IMPLEMENTATION_PLAN.md#mandatory-review-controls). Retain provisional INF-001 through INF-004 choices C/A/A/A.

1. **Before live coordination**, confirm Issue visibility, complete edit history, one authenticated issuer and term, owner-confirmed tips, stop/drain and recoverable restricted exports. Decide when seven Issue templates may appear on the default branch. A single owner can supervise a small sequential queue using one decision summary, one execution reference and short observation rows. Every revision still costs an exclusive turn and external confirmation. Parallel dispatch and an owner filling all independent roles remain unsupported.
2. **INF-REV-003 stays open before shared writes or live adoption.** All five draft PRs share an opener. No effective permissions or bypass denial was demonstrated. Administrator and independent reviewer must inventory every shared target, privileged path and separate author, reviewer, verifier and owner identities. On authorized equivalent disposable refs preserve denials for self/stale approval, non-owner merge, direct/force updates, deletion and bypasses, plus reviewed owner merge and revert. Return costs or weaker controls to the owner.
3. **INF-REV-004 stays open before dependent cleanup or live evidence transfer.** Finalize purpose, rights, consent, readers, expiry, retention through follow-up, renewal/deletion and restore responsibility before external export or sensitive capture. Custodian and QA must prove unauthorized-read denial, independent anchoring and separate-backup restore without primary, workspace or branch. Challenge paired replacement, missing backup, expiry and premature deletion. Retain mandatory failures and every consumer's durable acknowledgement or release. Reopen on unique loss.
4. **INF-REV-006 stays open before 7.6 acceptance.** Reuse that authorized restore with the maintainer and separate verifier. Recover the original trace and fixture against the reviewed anchor, refuse substitution, repeat both trace directions and the three executions, and return records to the original assessor. Local replay cannot establish backup restoration.
5. **Owner integration only.** Review 7.3 → 7.4 → 7.5 → 7.6 in order at the corrected head, satisfying each preceding gate. Preserve ancestry through this report, #30 and its review base toward current main. Avoid replaying the four drafts separately. Recheck every changed candidate and verify the actual integrated SHA/tree. Hold 7.7 until the preceding gates clear. Then an uninvolved reviewer and separate verifier repeat the clean exercises, reconcile the restored coordination history and pending writes, inspect permissions and product compatibility and return the readiness decision to the owner.

INF-REV-005 stays closed only for [accepted Linux provenance](ENVIRONMENT_REVERIFICATION_3.md). NATIVE-REV-001 stays open with native engineering for the Release count warning. Retain Debug/Release and sanitizers, Windows x64 mapped DLL link/load and advancing saved-WAV playback with synchronized, event-only and legacy cases, Android build/export, APK/ABI/module identity, install/upgrade, device playback, routes and interruptions, conditional iOS, human listening and UX, and candidate-specific release evidence. This supports WS01 V2-I-01/02 preparation. V2-I-03/04, M0 and OD-027 gates remain separate.
