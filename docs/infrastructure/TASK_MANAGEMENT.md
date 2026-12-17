# Task management

**Status: draft Phase 7.3 infrastructure.** This specification prepares synthetic task records and draft GitHub Issue templates. It does not create live tasks, labels, assignments, permissions, receipts, storage, automations or workflow authority. It does not establish Phase 7.2 acceptance or Phase 7.3 completion.

The owner selected GitHub Issues for future live coordination. Git holds contracts, decisions, evidence indexes and reviewed lessons. Only the authorized JSON block in an Issue would define live task state. Issue titles, prose, labels, assignees, milestones, boards, closure, PR status and receipts are projections or attestations and cannot independently authorize work or completion.

## Authority and applicability

Apply these sources in order:

1. [AGENTS.md](../../AGENTS.md) and repository safety requirements.
2. [Owner decisions](../planning/PRODUCT_DECISIONS.md) and the [V2 specification](../planning/V2_PRODUCT_SPECIFICATION.md) for product intent and acceptance.
3. [Development strategy](../planning/DEVELOPMENT_STRATEGY.md), [roadmap](../planning/DEVELOPMENT_ROADMAP.md), [traceability](../planning/REQUIREMENTS_TRACEABILITY.md) and [pending evidence](../planning/OPEN_DECISIONS.md).
4. [Infrastructure architecture](INFRASTRUCTURE_ARCHITECTURE.md), [implementation plan](INFRASTRUCTURE_IMPLEMENTATION_PLAN.md), [owner choices](INFRASTRUCTURE_OPEN_DECISIONS.md), [operational policy](OPERATIONAL_POLICY.md), [remediation](INFRASTRUCTURE_REMEDIATION.md) and [reverification](INFRASTRUCTURE_REVERIFICATION.md).
5. The task's frozen requirement, decision, phase-authority, dependency and checklist references.

A task may select routine implementation mechanics within these boundaries. It cannot change an owner decision, turn a proposal into scope, waive a required lane, redefine a milestone, expand service or permission authority, approve spending, merge, release, or erase a failed or invalidated result. Consequential unresolved questions remain explicit in `questions[]` and block at the point their answer is required.

## System of record

| Information | Authoritative home | Notes |
|---|---|---|
| Live objective, scope, status, actors, grant, dependencies and current evidence links | Authorized JSON block in one GitHub Issue | Proposed only; requires activation gates below. Exact record revision is receipted. |
| Product intent and acceptance | `docs/planning/` | Issue content cannot supersede owner decisions, specification, roadmap or traceability. |
| Task protocol and schema | `docs/infrastructure/TASK_*.md` and `TASK_SCHEMA.json` | Changed only by reviewed Git change. |
| Implementation and review | Git branch and PR | PR carries diff, handoff, findings and candidate references. Merge never implies completion. |
| Gate index and durable lessons | Reviewed Git documents | Store small indexes and hashes, not raw private or large artifacts. |
| Large, sensitive or unique evidence and registry exports | Approved restricted storage | INF-003 and INF-REV-004 must be satisfied before live transfer or cleanup. |

Never operate Git task files and GitHub Issues as simultaneous writable registries. A permanent fallback to one reviewed file per task under `docs/tasks/` requires an owner-approved cutover, frozen writers, complete export, count/ID/graph validation, and one published migration decision.

## Canonical task record

[TASK_SCHEMA.json](TASK_SCHEMA.json) is JSON Schema Draft 2020-12, schema version 2. It intentionally requires explicit empty arrays and `null` lifecycle records so omissions cannot be mistaken for review. The schema covers:

| Concern | Canonical fields |
|---|---|
| Identity and outcome | `schema`, `repository`, immutable `id`, increasing `revision`, `taskType`, `objective`, `description` |
| Planning authority | `workstream`, `milestone`, `priority`, `requirements[]`, `decisions[]`, `phaseAuthority[]` |
| Dependency validity | `dependsOn[]` with repository, task, done revision, integrated SHA, checklist digest, disposition version/digest, manifest digests and approval references |
| Separation of duties | `role`, `claimant`, `reviewer`, `verifier`, and named coordination, implementation, review, verification and owner-merge responsibilities |
| Boundaries and dispatch | `scope`, `exclusions[]`, `paths[]`, `resources[]`, full `base`, frozen `candidate` and checklist/dependency digests |
| Acceptance | `criteria[]`, `checks[]`, `deliverables[]`, `questions[]` with lanes, expected outcomes, negative controls, decision owners and deadlines/gates |
| Results | `implementation[]`, `reviews[]`, `evidence[]` and `completion` with candidate-specific source, tree, runs, artifacts, findings, approvals and limitations |
| Serialized authority | `coordination.issue`, `term`, `operation`, `grant`, `predecessor`, and `latestTransition` |
| Exceptional state | `block`, `reopen` and `cancellation` with causes, impact, restart or disposition records |

Product tasks cite at least one specification requirement. Infrastructure tasks without a product row cite phase authority such as `INFRA-PLAN-7.3` and the exact plan section. Cross-cutting infrastructure may also cite V2-I-01 through V2-I-04 where applicable. A reference records applicability; citing an ID does not claim that it is satisfied.

### Issue body format

A proposed live Issue body contains:

1. A short mobile-readable summary: objective, current state, next action or blocked decision, decision owner and due gate.
2. Exactly one fenced `json` block containing the complete canonical record.
3. Optional human notes after the block that do not change task authority.

Draft templates contain deliberately invalid placeholders such as `CL-ISSUE_NUMBER`. After GitHub assigns a number, the Coordinator must replace every placeholder, validate the whole record, and create owner-confirmed intake revision 1. Opening a template alone creates no task authority.

Hash the exact UTF-8 bytes between the JSON fence lines, including the final line feed, with SHA-256. Do not parse and reserialize before hashing. The Issue identity stores the immutable node ID, number and URL. `id` must equal `CL-<Issue number>`. One JSON block must contain unique keys; ambiguous framing is rejected.

### Receipt sequence

Follow [serialized manual assignment](INFRASTRUCTURE_ARCHITECTURE.md#serialized-manual-assignment) for every change, including recovery. Hold one owner-confirmed repository turn from the initial comparison through acknowledgement. Independently confirm term, owner-witnessed sessions and actual provider accounts, clock, history and latest tips. No competing session, delegated writer, concurrent operation or background retry is allowed.

1. **Prepare payload.** Compare origin and complete edit history with the last authorized snapshot and external records. At owner-confirmed r1 use null `coordination.predecessor`, no grant and transition null → intake. Otherwise copy the previous confirmed **Issue receipt** locator, SHA-256 of its exact issued bytes, revision and confirmation time into `predecessor`. Advance that revision by one except for reviewed recovery. `term.historyTip` names the independently confirmed repository history **before** this operation. Reserve a unique operation ID and stable intent locator. Transition fields describe the proposed change. Any completion attestation locator is reserved in advance and unusable until confirmed.
2. **Record intent separately.** Freeze the single payload, compute SHA-256 over all its fenced content bytes as above and retain those bytes. Append an external pending intent with repository, Issue node, CL ID, term/session, actor, UTC, operation ID, reason, grant action, predecessor hash and old revision (both null at creation), new revision and expected digest. Neither that digest nor the operation outcome nor a current receipt belongs inside the payload.
3. **Write once.** Read the exact bytes back from origin and compare identity, revision, digest, bytes and complete history. Require exactly the intended edit. Even an intervening edit that was overwritten freezes the turn.
4. **Confirm externally.** Only on success issue the owner-witnessed receipt covering the same bindings and readback digest, edit reference and confirmation time. Keep the intent, readback, receipt bytes and snapshot. Independently anchor the new receipt hash and ordered repository history tip with the owner. Never edit the payload to confirm it. Release only after comparing the live Issue and confirmed chain with that anchor. Every gate repeats the live comparison, including outstanding intents, graph, reservations, grants and one-action supervised clearance.
5. **Freeze on uncertainty.** Pending, conflicting, duplicate, missing, expired or replayed operations confer no authority. Retain reservations, obtain positive stops, drain and independently reconcile actual effects and all rejected revisions. A reviewed blocked recovery chains from the last trusted receipt above every attempted or observed revision. Confirm and checkpoint before redispatch. A stale export alone permits only read-only analysis.

Version 1 examples and schemas remain in the pinned #20 and #22 commits. Keep their original bytes for historical review. Never reinterpret them as authorized v2 records.

## Responsibility and independence

- The `role` field names the capability required for implementation; it is not an assignment. `claimant` remains `null` until a valid grant is issued.
- `claimant.id`, `reviewer.id` and `verifier.id` must be pairwise distinct. Bind each to a different owner-observed session and record the actual GitHub principal separately under [INF-002 B](OPERATIONAL_POLICY.md#who-can-decide). Shared credentials provide no proof of separation. The Coordinator cannot fill a missing review or verification role.
- The owner alone approves integration and merges under revised INF-002 B. A claimant grant is never merge authority. The owner may not convert a missing independent report into a pass.
- Review covers the frozen proposed candidate. Verification independently reproduces required checks and later covers the actual integrated commit and tree. These are separate responsibilities even when their checklists overlap.
- The Coordinator validates and records transitions but cannot waive requirements, findings, mandatory checks, critical gates or owner decisions. Only the owner authorizes release.
- A task of type `review` or `verification` is itself independently claimable work, but it cannot name the reviewed implementation's claimant as its reviewer or verifier.

## Dependencies

### Representation

`dependsOn[]` contains immutable completion bundles, never bare Issue numbers or mutable branch names. Each pin contains:

- repository and prerequisite task ID;
- exact receipted `doneRevision`;
- actual integrated commit SHA;
- frozen checklist digest;
- reviewed gate disposition ID, version, digest and reference;
- required artifact-manifest digests; and
- approval references bound to the same bundle.

Consumer reviews and approvals cite the identical pins. The Coordinator authenticates pins against current task, receipt, disposition and gate histories. A matching SHA without the correct revision, checklist, lane results and approvals is invalid.

### Becoming ready

A dependent task can enter `ready` only when every prerequisite:

1. exists exactly once and is not the consumer itself;
2. is currently `done` at the pinned revision;
3. has an unbroken authorized history with no later reopening, withdrawal, supersession or evidence loss;
4. matches the integrated SHA, checklist and disposition digests in the pin;
5. contains every mandatory result on its named candidate and lane, with required independent approvals and accessible manifests; and
6. remains valid after recursive validation of its own dependencies.

Missing, unknown, duplicated, inaccessible, skipped, blocked, expired or withdrawn prerequisite evidence prevents readiness. Dependencies must be rechecked before dispatch, resume, every handoff, merge and `done`.

### Circular dependencies and graph completeness

At each graph check, enumerate all authorized forward edges from current records and retained prior edges for outstanding consumers, then derive the reverse index. Reject duplicate IDs, unknown nodes and self-links. Detect cycles with a topological reduction: repeatedly remove nodes with no remaining prerequisites and their outgoing edges. Any nodes left after reduction form or depend on a cycle; freeze affected coordination and record the path. Compare the derived reverse index with the retained index and transition history. Incomplete enumeration or unexplained divergence requires a repository-wide freeze because downstream impact cannot be bounded.

### Reopening a prerequisite

Reopening, withdrawal, supersession or evidence loss denies use of the old bundle immediately. Freeze the affected closure; walk reverse edges to exhaustion; withdraw grants; notify consumers; quarantine integrated results; and invalidate affected checks, approvals and `done` records. Record each descendant acknowledgement. A partial propagation is itself blocking, even when stale Issue statuses appear valid.

Restore in prerequisite order. The prerequisite receives replacement evidence, independent re-verification, a new disposition and a new receipted `done` revision. Every consumer then undergoes direct and indirect impact review, refreshes its pin through reviewed redispatch, repeats affected checks, explicitly justifies any retained evidence, and renews approvals against the whole replacement bundle. A rapid reclose at the same source SHA does not restore the old pin.

### Acceptance-criteria changes

A change to criteria, expected values, authority versions, scope, target, lanes, fixtures, negative controls, dependency pins or approval roles creates a new task revision and checklist digest. Stop affected work, withdraw or suspend the grant, preserve prior candidate results, perform impact assessment and redispatch. Repeat affected checks and obtain fresh review, verification and owner approval for the whole new bundle. Retain unaffected observations only after independent applicability review. Never edit away a failure or reuse approval from a narrower checklist.

### Blocked tasks

A blocked record names the reason, responsible party, restart condition, prior state, affected task IDs and evidence references. It also records grant withdrawal/suspension, positive worker stop, reservations, pending writes, branch/device/log state and consumer notification as applicable. A deadline or expiry does not automatically unblock or release a resource. Resolution requires evidence, independent review appropriate to the cause, a fresh graph/current-history check and an authorized transition under [the lifecycle](TASK_LIFECYCLE.md).

## Lifecycle

The complete state meanings, transition prerequisites, responsible roles and required documentation are in [TASK_LIFECYCLE.md](TASK_LIFECYCLE.md). For an unchanged integrated implementation the guarded exception is `done` → `reopened` → `verification` → new `done` with renewed approvals and no merge. The implementation route is

`intake` → `ready` → `claimed` → `active` → `review` → `verification` → `merged-awaiting-verification` → `done`

`blocked`, `reopened` and `cancelled` preserve exceptional history. There are no silent backward moves. Review or verification findings that require edits return through a block and fresh dispatch. Merge does not close the task, and a revert does not complete the reverted objective.

## GitHub integration

The draft Markdown templates under `.github/ISSUE_TEMPLATE/` are:

| Template | `taskType` | Required emphasis |
|---|---|---|
| `feature_implementation.md` | `feature` | Approved requirement, observable behavior, preservation cases, integration lanes and owner decision boundaries |
| `defect_correction.md` | `defect` | Reproducible failure, original evidence, failing-before/passing-after regression and affected consumers |
| `infrastructure_work.md` | `infrastructure` | Phase authority, negative controls, candidate provenance, permissions/custody holds and explicit product-credit exclusion |
| `research_investigation.md` | `research` | Bounded question, hypothesis, evidence method, alternatives, stopping rule and no implementation authority |
| `independent_review.md` | `review` | Exact candidate, independence, criteria, findings, disposition and retest requirements |
| `verification.md` | `verification` | Exact proposed or integrated candidate, reproducible checks, lanes, expected/observed results and limitations |
| `owner_decision.md` | `owner-decision` | Reserved question, alternatives, evidence, impacts, deadline/gate and attributable owner disposition without implementation |

Templates prefill no labels or assignees. This avoids implying a valid task, actor, or state before owner-confirmed intake. No automatic-closing keywords are used.

### Proposed labels

These labels are a proposal only; this assignment does not create them. If live use is later authorized, a Coordinator may project canonical values after validating the matching Issue revision.

| Label family | Proposed labels | Canonical source |
|---|---|---|
| Type | `type:feature`, `type:defect`, `type:infrastructure`, `type:research`, `type:review`, `type:verification`, `type:owner-decision` | `taskType` |
| State | `status:intake`, `status:ready`, `status:claimed`, `status:active`, `status:review`, `status:verification`, `status:merged-awaiting-verification`, `status:done`, `status:blocked`, `status:reopened`, `status:cancelled` | `status` |
| Priority | `priority:P0` through `priority:P4` | `priority` |
| Workstream | `workstream:WS01` through `workstream:WS08`, `workstream:INFRA` | `workstream` |
| Attention | `attention:owner-decision`, `attention:dependency-invalid`, `attention:evidence-pending`, `attention:phase-7.2` | Derived from blocking `questions[]`, invalid pins/reopen propagation, mandatory incomplete `checks[]`, or a recorded Phase 7.2 activation dependency |

GitHub Milestones may project `milestone` after activation. Do not create a second mutable milestone field in a Project. Assignees may project current claimant/reviewer/verifier for convenience, but assignment or removal never creates, transfers or revokes a grant.

Projection rules:

- Change canonical JSON first under the serialized protocol, then update projections while holding the same supervised turn.
- If a projection disagrees with JSON, JSON controls and the mismatch is recorded and corrected. If the mismatch suggests an unrecorded operation, freeze instead of guessing.
- Closing an Issue is allowed only after receipted `done` or `cancelled`; reopening an Issue alone does not produce canonical `reopened`.
- A PR must link the CL ID and relevant V2/OD/INF IDs but must not use automatic-closing keywords.
- Labels cannot satisfy transition prerequisites, actor separation, dependency pins, checks, evidence or approvals.

## Evidence and exports

Use the [observation mapping](EVIDENCE_MANAGEMENT.md#task-and-workspace-interfaces). Each run records a unique execution ID, UTC time, operator, candidate/source SHA or hashed disposable snapshot, tool/dependency versions, platform/device/route, fixture hashes, command or procedure, exit/result, expected and observed values, classification, log/artifact references, SHA-256 digests and limitations. Pass, fail, skipped and blocked remain distinct. A success line followed by an unexpected error or crash is a failure.

Keep private recordings, secrets, tokens, identifying local paths and secret-bearing URLs out of GitHub and Git. Large PCM, recordings, renders, APKs and failure logs require approved restricted storage with custodian, access, retention, renewal, backup and recovery. Preserve first failures and superseded results. Cleanup waits for durable consumer acknowledgement or explicit release, and mandatory unique evidence is retained through required review and follow-up.

At every handoff and before migration, export versioned JSON records and transition history plus links, hashes, terms, receipts, intents, reservations, revocations, graph and disposition checkpoints. During an outage exports permit read-only analysis only. Claims, merges and transitions resume only after reconciling current provider history and actual effects.

## Validation

### JSON Schema validation

Every canonical record must parse as JSON, validate against schema version 2, use one fenced block with unique keys, and pass format checks. Schema validation confirms structure but not authority, freshness, independence, current evidence, graph completeness or Issue history.

### Required semantic validation

Before an authorized transition, reject the record or operation when any of these checks fails:

1. `repository`, Issue node/number/URL and `id` do not identify the same live Issue.
2. Revision is not the authorized successor, term is stale, operation ID was reused, receipt chain is broken, readback digest differs, or edit history is incomplete.
3. Claimant, reviewer and verifier are not demonstrably distinct, or the actor lacks the role/capability required for the transition.
4. Base, target, candidate source/tree, checklist or dependency snapshot differs from the reviewed values.
5. IDs inside requirements, decisions, criteria, checks, deliverables, evidence observations, findings or dependencies are duplicated, missing or unresolved.
   Reject duplicate evidence IDs, manifest locators or conflicting execution bindings. A shared `runId` across different checks of one execution is required. Keep each check’s `runIds` unique.
6. A check names an unknown criterion, evidence names an unknown check/candidate, or a completion record omits a mandatory current result.
7. A dependency is unknown, self-referential, cyclic, not currently done at the pin, or has an intervening invalidation.
8. An action requires a grant and the grant is missing, spent, expired, withdrawn, outside scope, or mismatched to the current term, session or revision.
9. A state-specific `block`, `reopen`, `cancellation` or `completion` record is absent or inconsistent.
10. A required lane is skipped/blocked, an approval is stale, evidence is inaccessible/expired, a finding is unresolved, or a critical gate is waived.

Synthetic examples in [TASK_EXAMPLES.md](TASK_EXAMPLES.md) demonstrate normal, prerequisite, independent-review, blocked-owner-decision, completed-evidence and downstream-reopen cases. They use reserved illustrative CL numbers and fake hashes. They are not assignments and must never be imported as live records.

## Activation gates

This protocol must remain synthetic and read-only until all applicable gates are recorded and independently verified:

- Preserve [Phase 7.2 Linux acceptance](ENVIRONMENT_REVERIFICATION_3.md) and its input and readback controls. INF-REV-005 is closed only in this scope.
- The owner gives final disposition for INF-001 C and confirms usable Issue access, visibility, exclusive serialized coordination, owner-witnessed attribution, current edit history and recoverable records.
- INF-REV-003 requires independent assessment of [supervised operation](OPERATIONAL_ACCEPTANCE_CHECKLIST.md) and explicit owner disposition before shared operational writes or live adoption. Record actual protections and residual risks separately from procedural refusals.
- INF-003 custody terms are confirmed before external registry export and sensitive capture. INF-REV-004 is satisfied before dependent cleanup or live evidence transfer.
- Synthetic Phase 7.3 exercises independently demonstrate round-trip, duplicate/unknown/cycle rejection, concurrent-revision refusal, self-review refusal, missing-result refusal, INF-REV-001 drainage/recovery, INF-REV-002 descendant invalidation, interrupted propagation, stale-restore denial and a mobile-readable blocked decision.
- Independent Phase 7.3 review accepts the exact Git candidate. Phase 7.7 later repeats the exercises from clean source; neither exercise grants M0 or release credit.

No automated workflow may approve, waive, assign, merge, deploy or release. Any later dispatcher proposal belongs to Phase 12 after supervised-pilot evidence and separate owner authorization.

## Outstanding decisions and limitations

- [Owner selections](INFRASTRUCTURE_OPEN_DECISIONS.md) are recorded. Operational acceptance and activation remain separate.
- Confirm the owner-controlled journal, roster, complete edit history and [storage and retention details](EVIDENCE_STORAGE_SETUP.md) before reliance.
- GitHub Issue edits do not provide atomic compare-and-swap. Serialized manual coordination depends on compliant participants and cannot fence a rogue writer or prove an unobserved history gap absent stronger verified controls.
- JSON Schema cannot compare actor IDs for independence, match `CL-<number>` to `coordination.issue.number`, authenticate references, query provider history, or validate a repository-wide graph. Those remain required semantic checks.
- Changes to Phase 7.2 capabilities or run records require interface review. Such reconciliation must preserve prior schema versions and examples rather than silently rewriting them.
