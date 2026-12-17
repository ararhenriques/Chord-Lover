# Task lifecycle

**Status: preparatory Phase 7.3 design only.** This document defines a proposed lifecycle for synthetic review. It does not activate GitHub Issues as a live registry, authorize assignments, establish Phase 7.2 acceptance, or complete Phase 7.3. Live use remains blocked by the authority and verification gates in [Task management](TASK_MANAGEMENT.md#activation-gates).

The canonical value is the lowercase `status` in the authorized JSON block defined by [TASK_SCHEMA.json](TASK_SCHEMA.json). Human-facing names and labels are projections only.

## Roles and authority

| Role | Lifecycle authority |
|---|---|
| Owner | Confirms the current coordination term, decides reserved product or infrastructure questions, authorizes cancellation where impact is material, alone approves integration and merges under revised INF-002 B, and retains release authority. The owner does not replace independent review or verification. |
| Coordinator | Serializes Issue-body operations, validates revisions and dependency pins, manages grants and reservations, issues transition receipts, and records `done`. The Coordinator cannot waive criteria, approve their own work, merge, or authorize release. |
| Requirements QA | Reviews objective, scope, exclusions, authority references, criteria, lanes, negative controls, dependencies, deliverables, and open questions before `ready`. |
| Claimant / implementation role | Acknowledges a scoped grant, changes only authorized paths and resources, runs implementation checks, preserves failures, and supplies the review handoff. Claim authority ends on review submission, withdrawal, expiry, cancellation, or discrepancy. |
| Independent reviewer | Reviews the frozen proposed candidate, criteria, implementation, negative controls, findings, and dependency pins. Must be distinct from claimant and verifier. |
| Independent verifier | Reproduces required checks and, after merge, verifies the actual integrated commit and tree. Must be distinct from claimant and reviewer. |
| Decision owner | Answers a named `questions[]` entry within existing authority. Product intent, infrastructure authority, spending, service, permission, and release choices remain with their documented owner. |
| QA and boundary owners | Assess direct and indirect effects when a dependency, candidate, approval, or evidence bundle is reopened, withdrawn, superseded, or lost. |

Apply [owner-witnessed session separation](OPERATIONAL_POLICY.md#who-can-decide). Shared credentials do not demonstrate distinct authenticated identities. If session attribution, current history, exclusive coordination control, term freshness, receipt continuity, clock agreement, or complete graph enumeration cannot be established, coordination freezes.

## State model

```mermaid
flowchart LR
    I[Intake] --> R[Ready]
    R --> C[Claimed]
    C --> A[Active]
    A --> RV[Review]
    RV --> V[Verification]
    V -->|proposed and owner merged| M[Merged awaiting verification]
    M --> D[Done]
    D --> O[Reopened]
    M --> O
    RV --> B[Blocked]
    V --> B
    I --> B
    R --> B
    C --> B
    A --> B
    O --> R
    O -->|unchanged integrated evidence only| V
    V -->|reassessment only| D
    B --> I
    B --> R
    B --> RV
    B --> V
    B --> O
    I --> X[Cancelled]
    R --> X
    C --> X
    A --> X
    RV --> X
    V --> X
    M --> X
    B --> X
    O --> X
```

The diagram shows normal routes, not authorization by itself. An emergency block is permitted from any non-cancelled state. A formerly `done` task may be placed in `blocked` for immediate containment, then must become `reopened` before repair or re-verification. `cancelled` is terminal; later work receives a new task ID and links the cancellation.

| Display name | Canonical value | Meaning |
|---|---|---|
| Intake | `intake` | Proposed objective is recorded at revision 1, but scope, authorities, actors, dependencies, criteria, or capabilities may still need review. No work grant exists. |
| Ready | `ready` | Scope and checklist are reviewed, dependency bundles are currently valid, required capabilities and independent roles are available, and no blocking question remains. No implementation authority exists yet. |
| Claimed | `claimed` | The Coordinator has reserved resources and issued one never-reused, time-bounded grant for the frozen dispatch revision. The worker has not yet received active authority. |
| Active | `active` | The named worker acknowledged the current grant; the Coordinator receipted activation; source, term, graph, resources, and scope still match. |
| Review | `review` | Implementation authority has ended. A frozen proposed candidate and complete handoff are awaiting independent review. |
| Verification | `verification` | Independent review passed for the unchanged proposed candidate and independent verification is in progress. For evidence-only reassessment, this may target an already integrated SHA without a fictitious merge. |
| Merged awaiting verification | `merged-awaiting-verification` | Required proposed-candidate checks passed and the owner merged. The actual integrated commit and tree are recorded, quarantined from completion, and awaiting final independent verification. |
| Done | `done` | Coordination confirmed the final integrated candidate, required lane results, independent approvals, findings, evidence custody, and dependency graph, then issued a completion receipt. Merge alone never implies `done`. |
| Blocked | `blocked` | Progress or promotion is stopped. The record names the reason, responsible party, restart condition, previous state, affected tasks, and evidence. Reservations remain held until explicitly reconciled. |
| Reopened | `reopened` | A prior candidate, approval, completion, or evidence bundle has been invalidated. Direct and indirect impacts, descendant acknowledgements, quarantine, and required repeats are recorded. |
| Cancelled | `cancelled` | Authorized work has stopped permanently under this task ID after impact, grant, resource, and branch reconciliation. Cancellation does not prove the objective was met. |

## Normal transitions

Apply the [external intent, receipt and independent anchor sequence](TASK_MANAGEMENT.md#receipt-sequence). Every transition requires an authorized Issue-body revision, an intent recorded before the write, exact fenced-byte digest verification after readback, no intervening edit, and an owner-witnessed receipt chained to the current term. A label, board move, Issue close, PR action, commit, or receipt without matching task content is insufficient.

| Transition | Prerequisites | Responsible roles | Required documentation |
|---|---|---|---|
| Create → `intake` | Original Issue number is known; `id` equals `CL-<number>`; base SHA and repository are verified; objective is observable; at least one product requirement or phase authority is cited. | Owner confirms intake; Coordinator writes and receipts revision 1. | Human summary; complete canonical JSON; Issue node ID and URL; term, operation, null predecessor and external receipt; scope draft; exclusions; questions; source identity. |
| `intake` → `ready` | Requirements QA approves scope, criteria, lanes, negative controls, deliverables and responsibility split; reviewer and verifier are distinct and available; all dependency pins authenticate to current valid `done` bundles; capabilities are available; no blocking question remains. | Requirements QA recommends; Coordinator rechecks graph and receipts transition. | Reviewed checklist; dependency and reverse-index snapshot; capability assessment; actor separation; question dispositions; resource plan. |
| `ready` → `claimed` | Current term and chain tip match; target base is current; dependency graph is acyclic and valid; resources have no conflict; one writer operation is in flight; candidate/checklist and dependency snapshot are frozen. | Coordinator only. | Never-reused grant ID; worker session; dispatch revision; scope digest; expiry within term; candidate ID and checklist digest; reservations; operation intent and receipt. |
| `claimed` → `active` | Worker positively acknowledges the exact grant; current Issue bytes, receipt tip, term, candidate, dependencies, source and reservations still match; grant is unexpired and carried into the new revision; live supervised go-ahead is given for this action. | Claimant acknowledges; Coordinator validates and receipts. | Acknowledgement; active grant; current-source and graph checks; transition receipt. |
| `active` → `review` | Scoped implementation is stopped; worker write authority is spent; proposed source and tree are bound; required implementation checks are accounted for as pass, fail, skipped or blocked; failures are retained; a handoff names limitations and unresolved findings. | Claimant submits; Coordinator validates handoff and ends grant; independent reviewer receives. | Branch, commits and PR; candidate and tree SHA; changed paths; criterion-by-criterion results; run and artifact references; negative controls; skips; risks; lessons; reviewer acknowledgement. |
| `review` → `verification` | Independent review covers the frozen candidate and dependency pins; required findings are resolved and independently retested, or nonblocking findings are explicitly carried; no code, target, checklist or dependency bundle changed after approval. | Independent reviewer decides; Coordinator validates and receipts; verifier accepts. | Review record and digest; finding dispositions; retest references; unchanged-candidate proof; verifier acknowledgement. |
| `verification` → `merged-awaiting-verification` | All required proposed-candidate verification passes on correct lanes; mandatory skips or blocks are absent; approvals bind the candidate and dependency pins; target drift is reconciled; owner explicitly approves and merges that exact candidate into the confirmed target. | Independent verifier reports; owner alone merges; Coordinator records actual outcome. | Verification disposition; owner merge reference; actual integrated commit and tree; target/base comparison; preserved manifests; quarantine notice; receipt. |
| `merged-awaiting-verification` → `done` | Independent verification passes on the actual integrated commit and final tree; no unexpected drift exists; all required checks, negative controls, approvals and findings agree; evidence remains accessible; every dependency pin is still current; reverse traversal and history checks are complete. | Independent verifier attests, owner confirms final disposition and Coordinator alone receipts `done`. Owner retains release authority. | Final disposition; integrated run evidence; completion record; graph checkpoint; evidence custody/retention; coordination attestation and receipt. |

## Exception transitions

| Transition | Prerequisites and effect | Responsible roles | Required documentation |
|---|---|---|---|
| Any non-cancelled state → `blocked` | Stop dispatch, implementation, merge and promotion. Withdraw or suspend grants; obtain positive stop acknowledgements; retain reservations until branches, devices, logs, pending writes and evidence are reconciled. Expiry alone releases nothing. | Coordinator initiates containment; claimant stops; responsible party and independent reviewer assist reconciliation. | `block` record; prior state; cause/evidence; affected tasks; grant disposition; stop acknowledgements; restart condition. |
| `blocked` → `intake` | Objective, authority, scope, criteria or actor boundaries require redesign. No prior approval survives automatically. | Requirements QA and Coordinator; owner if authority changed. | Resolution evidence; revised scope/authorities; impact review; fresh receipt. |
| `blocked` → `ready` | Block is resolved; work needs a new dispatch. Dependencies, candidate checklist, resources, actors and capabilities are revalidated. Old grants remain spent or withdrawn. | Responsible party supplies resolution; Requirements QA reviews; Coordinator receipts. | Resolution and retest; fresh graph snapshot; redispatch-ready checklist; grant/repository reconciliation. |
| `blocked` → `review` or `verification` | The candidate did not change and the block concerned missing review or evidence only. An independent applicability review confirms which evidence remains valid. | Independent reviewer or verifier; Coordinator receipts. | Block resolution; unchanged source/tree proof; applicability decision; repeated checks; fresh acceptance. |
| `blocked` → `reopened` | A previously accepted or completed bundle was found invalid during containment. | QA/boundary owners assess; Coordinator propagates. | Reopen record and invalidation propagation described below. |
| `review` or `verification` → `blocked` | A finding, failed check, drift, missing evidence, or changed dependency prevents approval. Any edit requires a fresh grant; there is no direct backward transition to `active`. | Reviewer/verifier reports; Coordinator blocks. | Finding IDs; failed evidence; candidate disposition; repair restart condition. |
| `merged-awaiting-verification` or `done` → `reopened` | Final verification fails, evidence is withdrawn/lost, an approval is superseded, a dependency reopens, or an intervening invalidation is discovered. Old completion cannot be relabelled current. | Independent verifier or custodian reports; Coordinator and QA/boundary owners propagate; owner and consumers are notified. | Invalidated bundle references; failed evidence; quarantine; direct/indirect impacts; descendant acknowledgement plan; required repeats. |
| `reopened` → `ready` | Code, criteria, target or scope must change, or refreshed dependencies require implementation work. A new candidate and dispatch will be required. | QA/boundary impact review; Requirements QA; Coordinator. | Impact assessment; refreshed authorities/criteria; supersession links; new checklist and dependency plan. |
| `reopened` → `verification` | Evidence-only reassessment requires the recorded owner integration and unchanged integrated SHA/tree. A reviewed verification-only redispatch may refresh dependency pins, checklist digest and candidate ID without a worker grant. Independent impact review shows no source or tree change and defines required repeats; all descendant invalidations remain contained. | QA/boundary owners recommend; independent verifier accepts; Coordinator receipts. | Confirmed integrated commit/tree; applicability review; replacement dependency pins; fresh verification plan. No merge record is invented. |
| `verification` → `done` (integrated reassessment only) | Trace this verification to a receipted reopening, complete invalidation and impact review. Confirm the original integration still applies. Require the same final controls as `merged-awaiting-verification` → `done`, including replacement evidence on that exact SHA/tree and renewed approvals for the whole current bundle. A proposed candidate can never use this edge. | Independent reviewer renews review, separate verifier issues fresh final disposition, Coordinator alone receipts completion. | Retain `reopen`, original merge and invalidated completion references, new manifests and approvals, graph checkpoint and new completion revision. Zero new merges. |
| Any nonterminal state → `cancelled` | Authorized cancellation is recorded; work stops; consumers and reservations are assessed; outstanding writes are drained; branches and evidence are retained or disposed under approved policy. Material scope or product cancellation requires owner authority. | Coordinator records; owner or delegated authority decides within documented bounds; independent impact review where dependants exist. | Cancellation authority, reason and impact review; positive stop; grant and resource disposition; consumer notifications; retained evidence. |

## Reopening and downstream invalidation

Reopening, withdrawal, supersession or evidence loss invalidates the old dependency bundle immediately, even if Issue labels lag. Coordination must:

1. Freeze the affected closure and deny new use of the old pin; freeze globally if graph enumeration or history is incomplete.
2. Rebuild reverse edges from every authorized `dependsOn` entry and retained prior edges, including pending work and completed descendants.
3. Walk descendants to exhaustion, withdraw grants, notify consumers, quarantine integrated results, and invalidate affected checks and approvals.
4. Record the upstream `reopened` revision and every descendant acknowledgement. Interrupted propagation keeps the freeze in place.
5. Have QA and boundary owners document direct and indirect assumptions, required repeats, and any evidence proposed for retention.
6. Restore validity in prerequisite order with replacement evidence, independent re-verification even at unchanged SHA, a new disposition and a new `done` revision.
7. Redispatch consumers with fresh pins and renew approvals against the entire replacement bundle. Never erase the invalid interval.

Archive every earlier receipted payload, completion, disposition, approval and failure. Clear `completion` outside `done`. On reassessment link the prior integrated record through `reopen.invalidatedBundleRefs`, retain the evidence-only authorization across verification, and bind `completion.completedRevision` to the new Issue revision. Compare the final tree and commit to the actual integration record. Require every mandatory lane and control, applicable owner decisions, custody and current recursive pins again. A missing acknowledgement, stale export, changed implementation or unexplained drift forbids the shortcut. Keep quarantined on failure. Source repair follows fresh implementation dispatch and owner integration.

## Checklist or candidate changes

- A reviewed acceptance-criterion, lane, negative-control, authority, scope, target, dependency or actor change creates a new task revision, freezes the current grant, and requires a new checklist digest and candidate. Prior failures remain in history.
- Any proposed-source or tree change after review invalidates review and verification for that candidate. Perform impact assessment, repeat affected checks, and obtain fresh independent dispositions and owner approval.
- Target drift is candidate drift. Reconcile the combined tree, repeat affected checks, and renew approval before merge.
- A historical pass, matching source SHA, matching label, or copied approval cannot replace the exact current candidate and dependency bundle.

## Transition record minimum

Each transition revision retains or links:

- repository, immutable Issue identity, task ID, schema and revision;
- current term/session, actor, operation intent, predecessor receipt, external intent digest, readback, receipt and independent anchor;
- old and new state, reason, UTC time, grant action and reservations;
- base, candidate, target and dependency snapshot;
- criteria, checks, findings, evidence and unanswered questions affected by the change;
- stop, quarantine, cancellation, reopening or completion records when applicable.

Exports include the authorized JSON snapshots, Issue edit and transition history, intents, receipts, term history, reservations, revocations, graph checkpoints, dispositions and artifact manifests. An export is read-only during an outage and cannot prove a current tip. Claims and merges remain frozen until newer Issues, PRs, comments, receipts and effects are reconciled.
