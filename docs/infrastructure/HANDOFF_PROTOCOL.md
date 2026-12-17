# Phase 7.5 handoff protocol

Use a handoff when the person responsible for the next action changes. Put the decision, recipient, due gate and blocking evidence in the first screen of the PR. For work without a PR, use the task discussion when coordination is authorized. Keep one durable pointer in the task and preserve the reviewed summary at the gate. This proposal depends on the [Phase 7 sequence](INFRASTRUCTURE_IMPLEMENTATION_PLAN.md#sequence-and-acceptance).

## Prepare the transfer

1. Identify the repository, CL ID and exact task revision. Link the authorized task, receipt and frozen candidate checklist. State the objective, relevant requirement/phase and OD IDs, exclusions, sender and recipient. A person taking over implementation needs a new grant.
2. Stop editing. Record starting and ending commit, candidate ID and tree, branch, PR, actual target ref and its observed tip, checklist and dependency snapshot digests. Reference the complete dependency bundles in the task. Label the stage (proposed or integrated). For unfinished work, inventory staged, unstaged, untracked, ignored and unpushed material, processes and pending writes. Describe how a successor can recover it.
3. Say what was implemented, what remains and who owns each next action. Give the decision and rationale for material changes, affected files, public interfaces, indirect consumers, rollback or recovery path, failed assumptions and lessons. Link to an exact diff, fixture or decision row.
4. For each criterion point to its check IDs, lane, expected/observed outcome, negative controls, runId/runRef, evidenceId and immutable manifest locator and digest per observation. Include first failures, skips, unstarted mandatory checks, limitations and open finding IDs. Name the reviewer and verifier. Label author results and independent dispositions separately.
5. List each reservation by task resource ID, mode, holder, outstanding consumers and disposition. Include branch and integration holds, devices, private run roots (safe aliases) and evidence custody. Record worker stop acknowledgement and grant disposition separately. Apply the [custody gate](ARTIFACT_RETENTION.md#release-of-a-workspace).
6. Send the smallest [context packet](CONTEXT_TRANSFER.md) that lets the recipient decide. Link the [implementation handoff](templates/IMPLEMENTATION_HANDOFF.md) or [review handoff](templates/INDEPENDENT_REVIEW_HANDOFF.md). Each later reply cites the packet revision it answers.

## Recipient decision

Fetch the cited revision and compare base, proposed or integrated SHA/tree, current target, checklist and prerequisite pins. Verify applicable evidence against the independently retained anchor, check expiry, consent and access, and compare each required observation with the frozen checklist, original run and artifacts under the [manifest procedure](EVIDENCE_MANAGEMENT.md#issue-and-read-a-manifest). Reconcile missing lanes, findings and held resources. At each transfer the acting party and coordinator separately confirm the current term, receipt chain, exact Issue body, graph, grant and reservations, and obtain the supervised go-ahead under the [live task contract](INFRASTRUCTURE_ARCHITECTURE.md#live-task-contract). During outage retain the packet for read-only analysis.

| Reply | Record in the same thread | Consequence |
|---|---|---|
| Accept receipt | Actor/role, UTC, task revision, candidate and packet ref, checks reconstructed, named next action and retained holds | Recipient takes the stated review, verification or follow-up duty. Implementation review and final disposition have their own records. |
| Return | Same identity fields, specific mismatch or failed check, stable finding, evidence and exact condition for resubmission | Coordinator blocks affected progression. Retain original packet, failed manifests and reservations. Corrections need reviewed scope and fresh dispatch. |
| Request clarification | Same identity fields, precise question, decision owner, due gate and what depends on the answer | Hold the affected action. Link the answer to durable authority, revise the packet and obtain a fresh reply. Candidate or criteria drift requires new review. |

A missing reply leaves the transfer pending. Receipt, artifact custody acknowledgement, independent review approval, verification disposition and the coordinator's completion receipt cover different actions. Record each against its own subject. An accepted packet may explicitly carry a blocked check.

## Route work and preserve authority

| Transfer | Required decision or addition |
|---|---|
| Implementation → independent review | Worker submits the frozen diff and spends write authority at `active` → `review`. Reviewer assesses the proposed candidate, negative controls and unresolved findings. |
| Review → correction or independent QA | Return blockers with reproduction and retest criteria. After a pass on the same bundle, coordinator may receipt `review` → `verification`. QA receives the lane matrix, review disposition and gaps. |
| DSP / design → human evaluator → owner | Provide safe, gain-matched reference/candidate pairs, stimulus and route plus open musical questions. Evaluator records personal observations. Owner records reserved taste, scope or release decisions separately. |
| Proposed verification → owner → final QA | After mandatory proposed checks pass, owner alone may merge. Record the real integrated commit/tree in `merged-awaiting-verification`. Distinct verifier checks final matrix and obtains a new disposition. |
| Final QA → coordinator | Only the coordinator may receipt `done` after independent review and final verification, findings, custody and current dependencies agree. On final failure quarantine target and affected descendants, preserve failure and seek reviewed repair/revert. |
| Suspended worker → successor | Preserve unfinished material and holds, confirm quiescence and reconcile old grant. Return through ready and fresh dispatch before successor writes. Keep private roots if durable recovery is pending. |

Maintain [separate claimant, reviewer and verifier sessions](OPERATIONAL_POLICY.md#who-can-decide). Only the owner approves integration, merges or authorizes release. A new commit, target tip, checklist or invalidated dependency requires impact review, renewed evidence and approvals under the [dependency contract](INFRASTRUCTURE_ARCHITECTURE.md#completion-and-dependency-validity). For evidence-only reassessment on an unchanged integration, follow [reopened → verification → done](TASK_LIFECYCLE.md#exception-transitions) with renewed approvals and zero additional merges. Capture the invalidation interval even if the SHA recurs.

See the [finding record](FINDINGS_MANAGEMENT.md), [examples](HANDOFF_EXAMPLES.md) and [implementation report](HANDOFF_EVIDENCE_IMPLEMENTATION_REPORT.md) for routing and outstanding adoption holds.
