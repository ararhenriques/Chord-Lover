# Phase 10 implementation report

**Preparatory proposal · 2026-12-18 UTC · pending independent review, separate verification and owner decision.** This branch changes documentation and offline validation assets only. No product, existing test, accepted Linux verifier, approved decision, active workflow, runner, permission, service or release setting changed. No merge or deployment. No scheduled task or receipt was created.

## Source and authority

Repository `ararhenriques/Chord-Lover`. Branch `infra/agent-40-testing-ci` was created directly at verified main for a draft targeting main. Advertised refs matched fetched objects. Other histories were read separately. PR 41 adds just the reverification report to PR 40. The draft handoff records the final commit and tree so this file need not contain its own hash.

| Reference | Commit | Tree | Treatment |
|---|---|---|---|
| main | 2dee288b38dbf66c1e2129bf1129f257f7979f57 | 953c0204a343eace52a5b6003078332e4d3f28c7 | Governing [instructions](../../AGENTS.md), [approved planning](../planning/V2_PRODUCT_SPECIFICATION.md) and [Linux provenance](../infrastructure/ENVIRONMENT_PROVENANCE.md) |
| PR 35 | 8d821bb0b98a687b0857b1e9ee28b07940a14b5b | d07d2c1fcb699da7aa5c95e40d3a4d97a1115fec | Unmerged [task](https://github.com/ararhenriques/Chord-Lover/blob/8d821bb0b98a687b0857b1e9ee28b07940a14b5b/docs/infrastructure/TASK_MANAGEMENT.md), [workspace](https://github.com/ararhenriques/Chord-Lover/blob/8d821bb0b98a687b0857b1e9ee28b07940a14b5b/docs/infrastructure/WORKSPACE_CHECKLISTS.md), [evidence](https://github.com/ararhenriques/Chord-Lover/blob/8d821bb0b98a687b0857b1e9ee28b07940a14b5b/docs/infrastructure/EVIDENCE_MANAGEMENT.md) and [operational](https://github.com/ararhenriques/Chord-Lover/blob/8d821bb0b98a687b0857b1e9ee28b07940a14b5b/docs/infrastructure/OPERATIONAL_POLICY.md) proposals |
| PR 40 | 008361fee1438a8e5a60053dd0e993b695cd32ad | 767d6cb71437d82b648a423c91ae53244a9d2bae | Proposed [roles](https://github.com/ararhenriques/Chord-Lover/blob/008361fee1438a8e5a60053dd0e993b695cd32ad/docs/agents/AGENT_ROLES.md), [development](https://github.com/ararhenriques/Chord-Lover/blob/008361fee1438a8e5a60053dd0e993b695cd32ad/docs/engineering/DEVELOPMENT_STANDARDS.md) and [review](https://github.com/ararhenriques/Chord-Lover/blob/008361fee1438a8e5a60053dd0e993b695cd32ad/docs/engineering/CODE_REVIEW_STANDARDS.md) standards |
| PR 41 | 145671a7072dde5d21a8e668723076d34e814b4b | 8f4661a9528d3dd7410f38dbec93c1b134d37c79 | [Agent 39](https://github.com/ararhenriques/Chord-Lover/blob/145671a7072dde5d21a8e668723076d34e814b4b/docs/engineering/AGENT_39_PHASE_8_9_REVERIFICATION.md) recommends technical acceptance with nonblocking findings. Phase 8–9 separate verification and owner acceptance remain pending. |

## Review map

| Deliverable | Authority and prerequisite | Independent acceptance |
|---|---|---|
| [Testing architecture](TESTING_ARCHITECTURE.md) | WS01–08 and audited tests | Reconcile inventory and trace indirect consumers to counterexamples |
| [Coverage matrix](TEST_COVERAGE_MATRIX.md) | V2, traceability and roadmap | Recompute commitments, allocation and joins. Inspect human and deferred boundaries |
| [Signal and musical procedures](DSP_AND_MUSICAL_VERIFICATION.md) | OD-003–015, capture contract and evidence queue | Independent DSP and musical reviewers challenge measurement, timing, listening and capture oracles |
| [Platform procedures](PLATFORM_VERIFICATION.md) | AGENTS.md, I-01–04, supervised hosts | Challenge loaded identity, false playback and four distinct Android stages |
| [CI design](CI_ARCHITECTURE.md) and tools/phase10 | WS01, accepted provenance, PR 35 for offline proposals | Inspect guards and pins, rerun clean and adversarial cases including paired substitution and old records |
| [Gate checklists](QUALITY_GATE_CHECKLISTS.md) | Roadmap, OD-027 and proposed handoff controls | Walk refusal, invalidation, recovery and final owner authority |
| This report | Phase 10 brief and four revisions above | Reconstruct exact diff, check evidence and limitations, issue separate dated dispositions |

**Coverage assessment.** 92 unique rows comprise 45 with partial probes including inspection-only Windows cases, 38 gaps in allocated coverage, seven deferred investigations or choices and two superseded controls. These are engineering assessments. No row earns full V2 acceptance from these runs. 83 allocated rows, conditional V2-033 after M4 and V2-036–043 outside mandatory implementation preserve the roadmap. M5 can be empty. The matrix maps all 27 OD, 42 UF, 28 HE and 69 original technical IDs plus N1/N2. Functional, signal, device and human evidence remain distinct.

## Author validation and limitations

On the verified main baseline and first tooling checkpoint `95f8d3bda83a8e5f577d83ade80560e0f6a02058` (tree `ab5d11f9e4421e8c7530da02b0f450a2e230e756`) the following local checks ran. Subsequent changes consolidate the synthetic observations into one execution, automate the old/new comparison, tighten native count and tool checks, add the source index and complete documentation. See the draft for final-head results.

| Check | Observed |
|---|---|
| Rootless Linux audit and standalone reader | Passed 15 checks, gesture 202 and Sound Designer 87 assertions, icon preview, native and full demo transport. Smoke and recordings SKIPPED for missing Linux mapping. Main run 0ce2938d-a899-4ef3-a6ad-565faf1d5192, SHA-256 3174eae8b69f9b40272e9a9a710f1e60b6962c28e9069614e1fec5e5603d62a6. Tooling run 68ac223d-e5d9-47d1-8f87-addeeda03a31, SHA-256 c14cf803d10171574671520a65dbe420604ea71d1e4016640dee1bfd4a294939. |
| Native | Separate Debug, Release, ASan+UBSan and TSan each passed CTest 1/1. Main used an external copy of the wrapper with working directory set to the clean base. Tooling used distinct clones. Release reproduced GCC -Wstringop-overflow at native/src/harmony.cpp line 274. No conclusion about safety follows. |
| Existing regressions | Provenance 16/16, audit evidence 14/14, completion 1/1 with all five interruptions or omissions, fade 1/1 including six broken variants. Main disconnected binding replay passed two clean sample generations and negative controls. Online smudge replay was outside this run. |
| Offline PR 35 proposals | Original and isolated or combined archives passed bundle 5/5 and contracts 6/6. Schedule tests 2/2 on both schema variants, all seven complete examples retained. Both false passes reproduced on original and rejected on proposal using invented and published-run inputs. Standalone readback and local digest separation are author checks only. |
| Static checks | Validate the final matrix, mutations, references, Bash syntax and guarded YAML with the commands below. actionlint 1.7.7 checks syntax without activation. No live job or service behavior was exercised. |

**Failed attempts retained.** CMake was initially unavailable. A private PATH with CMake 3.31.6 and Ninja 1.13.0 enabled a fresh successful replay. During A32-01 development an incomplete synthetic run lacked state, a null pass exit failed schema before reaching the intended comparison and a changed locator was refused earlier than expected. Added explicit complete state, challenged original exit independently and asserted the actual refusal. An early comparison probe indexed an omitted row. The delivered probe iterates present checks and requires both reproductions. Keep raw attempts, receipts, inputs and local logs private. Session storage is provisional and volatile. No external custody, independent anchor holder or restore is claimed.

Windows, Android compile/export/install/device, signed release, iOS, physical performance, accessibility, listening and external MIDI are unverified. This scope touches no application recording, metadata, export, lifecycle, player piano or version paths. It triggers neither the Windows recording command nor changelog edit. Historical Windows failures remain unresolved. No new product thresholds, P-family baselines, device budgets or production fixes.

## Reproduction and stop conditions

Use a fresh full clone with verified base, candidate and tree. Compare remote pins before execution. Inspect candidate and proposal diffs before running. Use Python 3.10+ with PyYAML 6.0.3 and format-capable jsonschema 4.26.0, Bash, Git and actionlint 1.7.7. Follow the [CI sequence](CI_ARCHITECTURE.md) for each native configuration, Audit and standalone readback. Supply its literal record path and independently retained original digest. Fetching the three PR heads makes pinned objects available locally.

```bash
git fetch origin refs/pull/35/head refs/pull/40/head refs/pull/41/head
git ls-remote origin refs/heads/main refs/pull/{35,40,41}/head
git diff --name-status 2dee288b38dbf66c1e2129bf1129f257f7979f57 HEAD
git diff --check 2dee288b38dbf66c1e2129bf1129f257f7979f57 HEAD
python3 -B tools/phase10/validate.py
python3 -B tools/phase10/test_validate.py
actionlint tools/phase10/workflows/*.yml
bash tools/phase10/replay-proposals.sh
bash tools/phase10/replay-proposals.sh "$record" "${original_sha256:?}"
```

[Validator](../../tools/phase10/validate.py) checks inventory and direct file links. [Mutation tests](../../tools/phase10/test_validate.py) exercise removals, duplication, reclassification, route, source and workflow drift. Manual semantic review remains required. Stop on any unexpected divergence. Keep new paths limited to docs/engineering and tools/phase10. To withdraw this proposal leave templates and diffs unapplied and preserve evidence. Any later integrated rollback needs reviewed owner action and repeat checks.

**A32-01 remains open pending independent retest and integration.** A matching replacement packet can repeat the same lie. Independent authority, original bytes and issued hashes must stay separate. Reviewers must always manually reconcile every check and omission, control, result, exit, reason, log and artifact. **Scheduling remains blocked** pending reviewed reader compatibility. Neither patch changes PR 35. Require separate review and owner integration decisions on effective infrastructure with refreshed pins, consumer review and retest. Never dispatch scheduled work as UNSCHEDULED.

**Continuing holds.** Phase 7.7 remains operationally blocked under the [acceptance checklist](https://github.com/ararhenriques/Chord-Lover/blob/8d821bb0b98a687b0857b1e9ee28b07940a14b5b/docs/infrastructure/OPERATIONAL_ACCEPTANCE_CHECKLIST.md). INF-REV-003 needs administrator and independent enforcement review and owner risk disposition. INF-REV-004 needs W1 Windows custody, independent integrity history, D1 restricted backup and denial/expiry checks and D2 backup-only restore. Hold live transfer and dependent cleanup. INF-REV-006 needs K1 separate verifier replay after trusted restore. INF-REV-005 remains accepted only for scoped Linux provenance. Require integrated C1–C7, recovery, R1 and owner disposition. Reconcile proposed role path with docs/agents/roles before adoption and UF-029 export guidance at M3.

**Next decision.** Independent Infrastructure review with Product, DSP, Sound Design and UX input, followed by distinct QA in a fresh session. Challenge each register item and return the dated candidate, original evidence, gaps and disagreements. Native engineering retains NATIVE-REV-001 before M2 disposition. Timing and musical QA retain SPEC-REV2-001 before M2 timing approval. Preserve [owner checkpoints](../planning/OPEN_DECISIONS.md). No new musical or spending decision is needed for this draft. Only the owner may authorize integration, operational adoption, CI activation, later dispatch or release. Each needs its own explicit disposition.
