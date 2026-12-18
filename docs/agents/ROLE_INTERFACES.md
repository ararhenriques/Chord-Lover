# Role interfaces and supervised work

**Provisional.** Use with the [directory](AGENT_ROLES.md) and [adoption holds](../engineering/ROLE_AND_STANDARDS_IMPLEMENTATION_REPORT.md). Preparation can reference unmerged contracts. Operational use awaits Phase 7.7 acceptance, independent review and explicit owner authorization. The following procedures describe future supervised use. A planning PR has no live grant.

## Authority and effort

At the reviewed infrastructure revision [8d821bb0b98a687b0857b1e9ee28b07940a14b5b](https://github.com/ararhenriques/Chord-Lover/blob/8d821bb0b98a687b0857b1e9ee28b07940a14b5b/docs/infrastructure/OPERATIONAL_POLICY.md), apply the [latest selections](https://github.com/ararhenriques/Chord-Lover/blob/8d821bb0b98a687b0857b1e9ee28b07940a14b5b/docs/infrastructure/INFRASTRUCTURE_OPEN_DECISIONS.md) over historical options. Compare with the effective reviewed contracts again before adoption. Resolve differences first.

- **INF-001 C.** One authorized Issue JSON block per task holds its canonical state. Git supplies reviewed contracts. Follow [management](https://github.com/ararhenriques/Chord-Lover/blob/8d821bb0b98a687b0857b1e9ee28b07940a14b5b/docs/infrastructure/TASK_MANAGEMENT.md), [schema v2](https://github.com/ararhenriques/Chord-Lover/blob/8d821bb0b98a687b0857b1e9ee28b07940a14b5b/docs/infrastructure/TASK_SCHEMA.json) and [lifecycle](https://github.com/ararhenriques/Chord-Lover/blob/8d821bb0b98a687b0857b1e9ee28b07940a14b5b/docs/infrastructure/TASK_LIFECYCLE.md). Labels, prompts, exports and PRs are projections. Use the existing task-type intake template only after authorization. Replace placeholders and validate unique keys, structure, formats and semantics. No invented CL ID.
- **INF-002 revised B.** One owner-witnessed term, one Coordinator and one bounded operation at a time across the repository through acknowledgement, including dispatch, shared writes, transfers, retries and integration. Only isolated proposal drafting may overlap. Owner holds the ordered journal and confirms every tip. Record actor ID, session ID, actual provider principal, task, role, UTC window and witnessed start/stop privately. Separate Codex sessions under one login provide procedural independence only. Never share tokens or claim authenticated separation. Respect all actual provider restrictions.
- **INF-003 A.** Windows primary, versioned private Google Drive backup and independently retained integrity history. Follow [storage](https://github.com/ararhenriques/Chord-Lover/blob/8d821bb0b98a687b0857b1e9ee28b07940a14b5b/docs/infrastructure/EVIDENCE_STORAGE_SETUP.md) and [retention](https://github.com/ararhenriques/Chord-Lover/blob/8d821bb0b98a687b0857b1e9ee28b07940a14b5b/docs/infrastructure/ARTIFACT_RETENTION.md). Verify rights, scope, encryption, grants, expiry, recovery, dated reviews and holds. No transfer under this draft. The conditional synthetic exercise is narrowly scoped. Preserve mandatory successes and failures through follow-up. Review dates never authorize deletion.
- **INF-004 A.** Existing rootless Cloud and supervised local operators. Verify capability per action. No new access, paid runners or unattended operations.

## Risk classification

Product and the relevant steward rate impact at intake. Coordinator records rationale in scope and binds the applicable checks. Use the highest applicable class. Treat uncertainty as high until bounded. Reassess on drift. This routing aid changes neither P0–P4 priority nor finding severity. Cross-subsystem work adds coordination to the underlying risk.

| Class | Test for inclusion | Required addition to the normal route |
|---|---|---|
| Low | Editorial or local, reversible and demonstrably no behavior, contract, build, security, evidence or gate effect | Short proof of scope and targeted negative check, independent document review and verification |
| Standard | Approved contained behavior with known rollback and no high trigger | Domain owner, characterization, feature and failure cases, affected specialist review and relevant platform checks |
| High | Audio thread, ownership, clocks, musical semantics, data integrity, untrusted inputs, public interfaces, shared schemas, security, dependencies, pipeline, evidence, authority or release consequences | Responsible boundary lead under the staffing rule below, independent specialists for every affected risk, explicit failure and rollback trials, affected host and human gates |

**High-risk staffing.** The responsible boundary lead defines the contract for local work within settled interfaces. Add the Architect function for shared or changed interfaces, cross-subsystem work or unresolved architectural risk. One qualified preparer may cover both functions if recorded at intake. Coordinator reserves one integrator per shared boundary. Neither preparation nor integration supplies independent assessment. Require distinct claimant, independent reviewer and separate verifier actors and sessions, all triggered expertise and owner-only merge under the [compatibility matrix](AGENT_ROLES.md#compatibility-and-independence-matrix).

A typo in explanatory prose can be low. A one-word change to an admission rule is high. A new visible selection within an approved interaction can be standard and still needs UX review and human evaluation. Do not split changes to evade a trigger.

## Normal route

Every implementation workflow below inherits this sequence and the [review requirements](../engineering/CODE_REVIEW_STANDARDS.md). Each transition is separately receipted. Non-implementation steps end at the named handoff. They cannot independently declare the parent task complete.

**At every turn** the acting party and Coordinator separately check live canonical bytes, term and clock, provider edits, outstanding intents, previous Issue receipt and repository history tip, grant status, graph, source, reservations and owner clearance. Use the [receipt sequence](https://github.com/ararhenriques/Chord-Lover/blob/8d821bb0b98a687b0857b1e9ee28b07940a14b5b/docs/infrastructure/TASK_MANAGEMENT.md#receipt-sequence) for every revision. Freeze exact UTF-8 including the final LF. Record the external intent and SHA-256 before one write. Read back identity, bytes and all intervening history. Chain an external receipt only on exact agreement. Owner separately retains and confirms the receipt hash and new tip before releasing the turn. Export controlled snapshots at each transfer. Clearance is single use.

1. **intake → ready.** Owner confirms intake. Coordinator records original Issue identity, r1 with null predecessor and no grant. Product checks authority, scope, exclusions, question dispositions, risk, fixtures, expected values, negative controls, checks, lanes and deliverables. Confirm distinct actors, available capabilities and all prerequisites. Enumerate the acyclic graph from current and retained edges and reconcile reverse history. Each pin must match the authoritative current done bundle including repository, task, completed revision, integrated SHA, checklist, disposition version and digest, manifest digests and approvals, recursively.
2. **ready → claimed → active.** Fetch and compare advertised and fetched main, actual destination and assigned full base and tree. Reserve paths, interfaces, branch, tools, devices and private roots. Serialize edits to `godot/scripts/main.gd`, shared schemas, bindings and the command contract through one integrator per boundary. Freeze candidate ID, checklist and dependency snapshot digests. Coordinator issues a never-reused grant bound to claimant, session, revision, scope and expiry within term. Require positive acknowledgement and receipted activation before edits. Observe [workspace rules](https://github.com/ararhenriques/Chord-Lover/blob/8d821bb0b98a687b0857b1e9ee28b07940a14b5b/docs/infrastructure/WORKSPACE_LIFECYCLE.md).
3. **active → review.** Claimant stops, accounts for checks and pending work, submits the frozen packet and spends write authority. Verify proposed SHA/tree, PR, current target and expected combined tree. Recipient independently reconstructs and acknowledges. No subsequent edits under that grant.
4. **review → verification.** Independent reviewer and necessary specialists inspect source and original evidence. Require resolved blockers with independent retests and explicit carry of remaining findings. Separate QA accepts the unchanged reviewed proposal and independently executes required checks in clean state.
5. **verification → merged-awaiting-verification.** Require mandatory proposed results and controls, current graph, approvals and custody. Fetch main, actual destination and provider head again. Verify exact combined result. Only the owner records approval and merges via reviewed PR. Record real integrated SHA/tree and quarantine it pending final checks.
6. **merged-awaiting-verification → done.** Independent QA runs the final matrix at the actual integration with fresh evidence. Owner confirms final disposition. Coordinator checks current recursive pins, reverse history, findings, approvals, consumer and custody acknowledgements, then alone receipts completion. Release needs separate OD-027 disposition.

## Workflow selection

| Work and inputs | Required assignment order and handoff | Acceptance and endpoint |
|---|---|---|
| Routine low-risk edit with authoritative source and affected paths | Product confirms no semantic effect → qualified writer supplies minimal diff and link or scope checks → Reviewer → QA | No changed obligation, broken reference or unrelated diff. Verify again after owner integration through done. |
| Standard feature with approved V2 row, preservation cases and gate | Product and relevant design lead → Application or Native with approved behavior and negative cases → qualified Reviewer → QA and applicable humans | Reproduce intended outcome and failure recovery, retain parity and regression evidence. Complete normal route. |
| High-risk subsystem with invariant, baseline, hazard and recovery plan | Boundary lead defines measurable contract with Architect when triggered by the high-risk staffing rule → specialist claimant → independent domain and code review → QA stresses failure and rollback on applicable hosts | Prove invariant under adverse conditions, compare baseline, resolve reserved tradeoffs and complete normal route. Unavailable required proof holds the gate. |
| Cross-subsystem change with dependency map and shared fixture | Architect delineates producer and consumers → Coordinator reserves one integrator per boundary → writers deliver accepted prerequisites in order → integrator prepares private combined tree → all affected specialists and independent QA | Trace through every consumer and test combined result including rejection. Require current prerequisite completions, owner integration and final checks for each applicable candidate. |
| Bug report with symptom, build, environment and impact | Product separates observation from suspected cause → scoped investigator reproduces or records uncertainty → authorized fixer preserves failing fixture and adds regression → independent reviewer and QA repeat | Research ends with bounded conclusion and next question. A repair needs fail-before/pass-after, adjacent-case checks and normal completion. Research alone grants no edit. |
| Independent review and verification with frozen packet | Reviewer compares original evidence and challenges change → QA reproduces proposed matrix → owner decides → QA verifies actual integration | Separate dated dispositions tied to their stages. Return mismatch or missing proof. Coordinator alone records done. |
| Human evaluation of sound, musical feel, reach, discovery or workflow | Sound Design or UX supplies safe matched stimuli or device tasks and consent → actual listeners or players respond → specialist relates feedback to traces → QA checks coverage → owner decides reserved choices | Capture build, conditions, prompt, responses and disagreements. Require owner disposition where due, then resume corresponding gate. Never infer human approval from automation. |
| Failure or contested result with original observation | Reviewer or QA records finding → Coordinator contains → steward assesses impact → newly authorized fixer if needed → independent retest and renewed review | Use recovery below. Retain first failure and supersession chain. Complete only on renewed proof at the correct stage. |
| Escalation with authority gap, material conflict or owner-only tradeoff | Specialist → Product checks existing decision → Coordinator sends owner one decision brief → owner records decision or deferral directly | Verify journal attribution, scope, due gate and conditions. Update governing record first if intent changes. Revalidate affected criteria and redispatch. Deferral holds dependent work. |

For example, a patch switch affecting tails and saved identity spans Application, Native and Sound Design. Freeze one repeated-switch fixture, serialize patch schema and adapter changes, compare old-tail/new-attack renders with reopened identity and measure resource cost. Require DSP and data review, matched human listening and independent reproduction. An updated sample dependency invalidates the combined comparison even if the UI diff stays identical.

## Stop, rework and invalidation

- **Blocked.** On drift, loss of supervision, expiry, uncertain write or failure stop promotion, withdraw or suspend grants, notify owner and consumers, retain reservations, obtain positive stops and drain operations. Record prior state, reason, evidence, responsible role and restart condition. Reconcile live edits, refs, processes, devices, retained attempts and journal with an independent reviewer. Outage permits read-only analysis. Never retry an uncertain effect. Recover above every attempted revision from the last trusted receipt, then revalidate. Material cancellation needs owner authority. `cancelled` is terminal after reconciliation.
- **Before integration.** Compare the entire frozen assignment, checklist and evidence against the current packet under the management, lifecycle and operational rules above. Any change to actor (even same role or login), assigned session, approval role, scope, criterion, expected value, fixture, negative control, lane or verification conditions, authority version, dependency bundle, head, tree, target or checklist invalidates prior reliance. Coordinator freezes the grant and records a new task revision, checklist digest, refreshed pins and new candidate. Reconcile main drift even on stacks. Return through `blocked` to `intake` for redesign or `ready` for fresh dispatch after Product revalidation.
- **Changed evidence.** Replacing relied-on evidence, including a manifest, also invalidates approvals. Preserve originals and failures. For either kind of drift require independent impact and applicability review, refreshed pins, affected repeats, fresh independent review, separate QA verification and renewed owner approval of the whole bundle. Retain only independently justified observations.
- **Missing proof only.** Under TASK_LIFECYCLE lines 96–98, TASK_MANAGEMENT line 124 and OPERATIONAL_POLICY line 29, resume from `blocked` directly to review or verification only for previously missing review or proof. An independent assessor must confirm equality of all inputs above including actors, controls, dependencies and previously relied-on evidence. Document applicability, supply missing proof, repeat required checks and obtain fresh acceptance and Coordinator receipt. Uncertain equality keeps the block.
- **After integration or lost evidence.** Reopen invalid bundles immediately, including completed ones. Quarantine integration and all affected descendants. Traverse reverse edges to exhaustion including prior consumers, record each acknowledgement and invalidate grants, checks and approvals. Incomplete propagation holds the closure. Unknown extent or broken history freezes the repository. Preserve the invalid interval even when the SHA recurs.
- **Recovery.** Restore prerequisite first with fresh independent proof, disposition and new done revision. Refresh consumer pins in order. Require independent justification for any retained observation. Changed source needs fresh dispatch and a reviewed owner repair or revert with final verification. Only a confirmed unchanged integration allows [guarded reassessment](https://github.com/ararhenriques/Chord-Lover/blob/8d821bb0b98a687b0857b1e9ee28b07940a14b5b/docs/infrastructure/TASK_LIFECYCLE.md#exception-transitions) via `reopened → verification → done` with independent impact review, refreshed pins, new evidence, renewed approvals and zero merges. A proposal cannot use this route.

## Assignment template

Copy this cover note and one [role prompt](AGENT_ROLES.md). Populate from the canonical record or mark preparation only. Use links to existing records for long fields. These are reading aids without authority to start work.

```text
Mode and permitted action / role / actor and session / coordinator / stop time
Repository / task and revision or draft brief / term and receipt / grant status
Outcome / exclusions / paths and reserved resources / risk and reason
Authority IDs and revisions / milestone / open decisions and holds
Main / base SHA and tree / branch / actual target and tip / PR / candidate stage and pins
Checklist and dependency snapshot digests / prerequisite bundle references
Criterion → expected result → input and negative control → mandatory lane and operator
Reviewer / verifier / specialist and human duties / custody and retention references
Deliverable / recipient / decision due / stop and recovery condition
Verify current authority and pins before action. Stop on mismatch. Report gaps explicitly.
```

## Transfer and decision templates

Use the [existing handoff protocol](https://github.com/ararhenriques/Chord-Lover/blob/8d821bb0b98a687b0857b1e9ee28b07940a14b5b/docs/infrastructure/HANDOFF_PROTOCOL.md) and [implementation form](https://github.com/ararhenriques/Chord-Lover/blob/8d821bb0b98a687b0857b1e9ee28b07940a14b5b/docs/infrastructure/templates/IMPLEMENTATION_HANDOFF.md). Put the next decision, recipient, due gate and blocking proof first. Link one packet from the task. Keep private details restricted.

```text
Transfer — from/to, UTC, task revision, packet version, stage and exact pins
Diff, interfaces, consumers, rollback, failed assumptions, lessons and next work
Criterion and control → lane, expected/actual, result, original run and anchored manifests
Failures, skips, unknowns, findings, owner per gap, due gate and retest
Worker stop, grant disposition, reservations, processes, unfinished files and custody
Reply — actor, UTC, revision and pins checked, accept receipt / return / clarify, reason and holds
```

```text
Owner decision — question, governing ID, affected pins, deadline and consequence of deferral
Options with evidence, risk, cost, rollback and specialist recommendation
Owner journal reference, actual decision, scope, UTC, conditions and required repeats
```

A missing reply keeps the transfer pending. Receipt, custody, review, verification and owner approval have separate effects. Consolidate reading lists, one scope discussion, shared fixture references, short per-check observations and a single decision summary. Reuse the same supervised Coordinator across tasks within a valid term. Never batch clearances, receipts, grants or approvals. Delegate local mechanics inside the frozen scope. Measure owner minutes, queue delays, conflicts, returns and missing evidence during the Phase 11 pilot.
