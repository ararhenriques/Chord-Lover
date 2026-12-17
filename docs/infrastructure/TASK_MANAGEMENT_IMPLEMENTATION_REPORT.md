# Phase 7.3 task management implementation report

## Disposition

**Preparatory implementation complete; independent review and Phase 7.3 acceptance remain pending.** This change defines a canonical task schema, lifecycle, dependency rules, synthetic examples and draft Issue templates. It does not activate live task coordination, establish Phase 7.2 acceptance, satisfy the Phase 7.3 demonstration gate, or mark either phase complete.

No application source code, product decision, permission, live Issue, label, assignment, milestone, Project field, workflow, pull request other than this delivery PR, or merge was created or changed by the implementation itself.

## Source identity

| Item | Value |
|---|---|
| Repository | `ararhenriques/Chord-Lover` |
| Branch | `infra/agent-21-task-management` |
| Starting commit | `44372c62f73ed4c95b87f30de1d66fa687dcd0f0` |
| Starting commit description | Merge pull request #13 from `planning/agent-13-infrastructure-architecture` |
| Remote verification | `git ls-remote origin refs/heads/main` returned the same full SHA at task start |
| Working tree at start | Clean checkout on local `work`; requested branch did not exist on the remote |

The starting commit contained the merged Phase 7.1 architecture, review, remediation and independent reverification history. Phase 7.2 was treated as pending independent verification exactly as directed.

## Files created

| File | Purpose |
|---|---|
| `docs/infrastructure/TASK_MANAGEMENT.md` | Authority boundary, canonical-record contract, GitHub/Git split, role separation, dependency management, proposed labels, validation rules, activation gates and limitations |
| `docs/infrastructure/TASK_SCHEMA.json` | JSON Schema Draft 2020-12 definition of canonical task record version 1 |
| `docs/infrastructure/TASK_LIFECYCLE.md` | State meanings, normal and exception transitions, prerequisites, responsible roles, documentation and downstream invalidation |
| `docs/infrastructure/TASK_EXAMPLES.md` | Seven complete synthetic records covering the six requested scenarios, including separate reopened prerequisite and blocked descendant records |
| `docs/infrastructure/TASK_MANAGEMENT_IMPLEMENTATION_REPORT.md` | This source, alignment, validation, limitation and next-step report |
| `.github/ISSUE_TEMPLATE/feature_implementation.md` | Draft feature intake |
| `.github/ISSUE_TEMPLATE/defect_correction.md` | Draft defect intake with regression emphasis |
| `.github/ISSUE_TEMPLATE/infrastructure_work.md` | Draft infrastructure intake with phase authority and negative controls |
| `.github/ISSUE_TEMPLATE/research_investigation.md` | Draft bounded research intake |
| `.github/ISSUE_TEMPLATE/independent_review.md` | Draft independent review intake |
| `.github/ISSUE_TEMPLATE/verification.md` | Draft independent verification intake |
| `.github/ISSUE_TEMPLATE/owner_decision.md` | Draft reserved owner-decision request |

No existing file was modified.

## Task schema summary

Schema version 1 requires:

- immutable repository/Issue identity, `CL-<original Issue number>`, and monotonically increasing revision;
- task type, observable objective, description, workstream, milestone and P0–P4 priority;
- requirement, owner/architecture decision and phase-authority references with applicability;
- exact dependency completion bundles, not mutable Issue or branch references;
- assigned capability role, claimant, reviewer, verifier and explicit coordination/implementation/review/verification/merge duties;
- controlled status, scope, exclusions, expected paths, resource reservations and verified base SHA;
- frozen candidate, checklist and dependency-snapshot digests;
- acceptance criteria, evidence lanes, negative controls, checks, required deliverables and outstanding decisions;
- implementation, review, verification, run, artifact, limitation and completion evidence;
- Issue identity, owner-confirmed term, unique operation intent, scoped grant, chained receipt and latest transition; and
- explicit block, reopen and cancellation records.

State-specific schema conditions require block, reopen, cancellation and completion data when their status applies. The schema permits either a product requirement or phase authority so infrastructure work can remain traceable without inventing a product row.

The record is intentionally strict about shape and explicit empty/null values. Repository-wide semantic validation remains necessary for actor independence, Issue-ID correlation, authenticated history, graph acyclicity, reference existence and current evidence.

## Lifecycle summary

Normal progression is:

`intake` → `ready` → `claimed` → `active` → `review` → `verification` → `merged-awaiting-verification` → `done`

Key controls are:

- intake has no work authority;
- readiness requires reviewed scope, available capabilities, distinct review/verification actors and recursively valid dependencies;
- claim reserves a frozen dispatch candidate but becomes active only after worker acknowledgement, current-tip comparison and a receipted grant;
- submission to review spends implementation authority;
- review and verification bind an unchanged proposed candidate;
- only the owner merges under provisional INF-002 A;
- final verification targets the actual integrated commit and tree;
- only coordination receipts `done` after evidence, findings, approvals and graph checks agree; and
- merge, Issue closure or a successful historical check never implies completion.

`blocked`, `reopened` and `cancelled` preserve exceptional history. Findings requiring edits return through a block and fresh dispatch. Reopening invalidates the old bundle, traverses all descendants, withdraws grants, quarantines integrated work, records acknowledgements and restores validity in prerequisite order. Evidence-only reassessment may reenter verification on a confirmed integrated SHA without inventing a second merge.

## Architecture alignment

| Architecture requirement | Implementation |
|---|---|
| Git durable knowledge; Issues proposed for live coordination | The protocol and schema are versioned in Git; draft templates prepare Issues but no live registry is activated. A simultaneous writable Git task registry is prohibited. |
| Authorized Issue JSON is canonical | The complete schema maps the architecture field dictionary and requires one exact fenced JSON block. Labels, assignees, milestones, closure, boards and PR status are explicitly non-authoritative. |
| Serialized manual assignment | Term, operation, exact digest, grant and receipt fields are mandatory. The documented edit protocol requires intent-before-write, one operation, readback, history comparison and chained receipt. |
| Coordinator and owner boundaries | Coordinator serializes and receipts but cannot waive, merge or release. Owner-only merge and final release authority are preserved. |
| Independent author/reviewer/verifier | Separate root actors and responsibility records are required; semantic validation rejects identity overlap. |
| Candidate and checklist freezing | Candidate ID, source/tree, target, checklist and dependency snapshot are frozen and renewed on relevant change. |
| Pinned dependencies | Pins contain task/revision/SHA/checklist/disposition/manifest/approval data. Recursive readiness and reverse-edge invalidation are documented. |
| Evidence custody and restore | Run/artifact records include digests, custodian and retention. Exports are read-only until current history is reconciled. INF-003 and INF-REV-004 remain activation holds. |
| Isolation and capability limits | Schema records resources, base, paths, lanes and limitations. Phase 7.2 capability details remain pending and cannot be inferred by this work. |
| No premature automation | No workflow, service or dispatcher was added. Draft templates preassign no labels or people. |

## GitHub integration summary

Seven Markdown templates provide a short mobile summary, type-specific intake checks and one syntactically parseable JSON skeleton. Placeholders and zero values deliberately prevent accidental canonical validity before the Issue number and verified authority data exist. The Coordinator must replace all placeholders and receipt owner-confirmed intake revision 1.

Proposed label families mirror canonical type, state, priority and workstream. Attention labels derive from open decisions, invalid dependencies, pending evidence or Phase 7.2 reliance. Projection changes follow canonical JSON and never create authority. Templates intentionally prefill neither labels nor assignees.

## Validation performed

The author performed the following local checks on the preparatory candidate:

1. Verified the starting source against remote `main` with `git ls-remote` and confirmed a clean starting tree.
2. Parsed `TASK_SCHEMA.json` with `jq`.
3. Used `jsonschema.Draft202012Validator.check_schema` to validate the schema definition.
4. Extracted all seven complete JSON records from `TASK_EXAMPLES.md` and validated each against schema version 1 with format checking; all passed.
5. Extracted the JSON block from every draft Issue template; each of the seven templates contained exactly one parseable block.
6. Checked the examples for Issue-ID correlation, distinct claimant/reviewer/verifier identities, criterion/check references, dependency uniqueness and self-links, transition/status agreement, evidence/check references and mandatory completion results; no inconsistency was found.
7. Resolved every repository-local Markdown link in the new task documents and templates; no missing target was found.
8. Ran `git diff --cached --check` and confirmed the staged scope contains only the five requested infrastructure documents and seven draft Issue templates.
9. Reviewed the schema and lifecycle against the Phase 7.1 architecture, remediation schedules, reverification findings, roadmap, owner decisions, strategy, specification, traceability and open-decision queue.

No application test suite was run because the candidate changes only documentation, JSON Schema and inert Markdown templates. These author checks are not independent verification.

## Outstanding decisions and holds

- INF-001 C, INF-002 A, INF-003 A and INF-004 A remain provisional pending final owner disposition. This work neither changes nor finalizes them.
- The authenticated receipt/signature method, owner-controlled history medium, identity-verification method, export location, retention duration, backup operator and recovery access remain unresolved implementation choices within the recorded authority gates.
- INF-REV-003 remains open before shared writes or live adoption.
- INF-REV-004 remains open before dependent cleanup or live evidence transfer.
- INF-REV-005 remains open before Phase 7.2 provenance acceptance and affected Phase 7.4 builds.
- INF-REV-006 remains open before Phase 7.6 knowledge acceptance.
- The draft label taxonomy, template ergonomics and schema field names require independent review before any live creation. Changes must preserve the architecture's authority meanings.

## Dependencies on Phase 7.2

Drafting and JSON-only synthetic checks do not require Phase 7.2 completion. Integration acceptance and any live activation do.

Before Phase 7.3 can rely on environment or run claims, Phase 7.2 must be independently verified on its exact candidate, including source/provenance rejection, actual capability inventory, private run roots, pass/fail/skip distinctions and missing-lane routing. INF-REV-005 must be resolved for provenance acceptance. Phase 7.2 capability names or run-record results may require a reviewed versioned adjustment to this schema; prior records must not be silently rewritten.

This implementation therefore records Phase 7.2 as an activation dependency, not as a satisfied prerequisite.

## Known limitations

- Authored fixtures establish JSON structure only. They do not establish authenticated identities, current GitHub history, permission enforcement, receipt integrity, concurrency safety, storage custody, device/runtime results or independent acceptance.
- GitHub Issue edits lack atomic compare-and-swap. The manual protocol depends on compliant supervised actors and freezes on uncertainty; it cannot fence a rogue writer.
- JSON Schema cannot compare actor identities, correlate `id` to Issue number, authenticate references, inspect history or validate a multi-record graph. A semantic validator or carefully retained manual exercise remains required.
- The templates are intentionally invalid as canonical records until populated. GitHub cannot substitute the assigned Issue number into Markdown template JSON.
- No executable registry exporter/restorer, receipt issuer, graph validator, label synchronizer or workflow is included. Automation remains outside this assignment and, for dispatch, outside Phase 7.3.
- Synthetic hashes and URLs are deliberately non-evidence. Example dates are illustrative and grant no chronological claim.
- Independent review has not yet occurred, so this report does not claim the Phase 7.3 demonstration or exit gate.

## Recommended next steps

1. Have an infrastructure reviewer uninvolved in authorship review the exact commit, schema, templates and authority boundaries.
2. After Phase 7.2 independent disposition is available, reconcile only the capability/run fields that evidence requires through a versioned review.
3. Run the required synthetic Phase 7.3 exercise with retained histories and deliberately invalid records: duplicate/unknown/self/cycle dependencies, concurrent writes, self-review, missing results, interrupted withdrawal, stale restore, downstream invalidation and mobile blocked-decision handling.
4. Record independent retest and owner disposition for INF-001/INF-003 prerequisites and INF-REV-003/004 holds before any live Issue, label, assignment, permission or export activation.
5. If the owner authorizes live adoption, create labels and templates in one controlled cutover, validate counts/IDs/graph, keep dispatch manual and serialized, and export the initial checkpoint.
6. Reconcile task/handoff formats at Phase 7.5 and repeat the complete exercises from clean source at Phase 7.7.
