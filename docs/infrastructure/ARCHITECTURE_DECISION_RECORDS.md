# Architecture decision records

Use an ADR when a technical choice has lasting consequences for multiple callers, persisted data, thread or resource ownership, timing representations or subsystem replacement. Routine local implementation details can stay in the PR. Use the [ADR template](templates/ARCHITECTURE_DECISION_RECORD.md) and [strategy decision boundaries](../planning/DEVELOPMENT_STRATEGY.md#architectural-decision-boundaries).

## Identity and authority

Propose one file per decision at `docs/decisions/ADR-<number>.md`. Before allocation search current and historical IDs and open proposals. Resolve collisions before merge. Never reuse an ID, including rejected proposals. Name a responsible architecture steward and affected maintainers. Cite a decision as repository, full reviewed SHA, path and ID. Keep the rationale and alternatives at the revision where the choice was made.

The proposer states the problem, current constraints, alternatives including keeping existing behavior, rationale, evidence, consequences, consumers and rollback. Compare each option with the exact OD and V2 rows, open conditions, strategy and milestone. Cite approved product text separately from the observed implementation. For example, a technical proposal to enlarge the gain ceiling must stop at OD-006 and V2-033 pending the required investigation and separate owner decision.

The designated architecture authority records a technical disposition after independent domain review. The author cannot self-approve. A change to scope, musical behavior, budgets, user data policy or a reserved architectural direction needs attributable owner disposition and, when intent changes, an update to the controlling product record first. On conflict, leave the ADR proposed, identify the blocking decision and due gate, and pause dependent use. Record authority, actor, date, reviewed revision and applicability. Owner merge, technical acceptance, verified implementation and owner release are distinct events.

## Status and replacement

| Status | Meaning and permitted next action |
|---|---|
| Proposed | Open question or recommendation. May become accepted or rejected after review. Provides no implementation authority by itself. |
| Accepted | Approved technical direction within the stated scope and effective revision. Reference from subsystem and consumer records. May later be deprecated or superseded. |
| Rejected | Proposal declined. Retain reasons, alternatives and evidence. A materially different proposal gets a new ID with a historical link. |
| Deprecated | Previously accepted direction being retired. Name last applicable versions, existing consumers, permitted maintenance and migration/retirement trigger. Avoid new dependencies. Record a successor when accepted, or an explicit retirement without replacement. |
| Superseded | An accepted successor governs the stated scope. The predecessor remains searchable with an explicit link to the successor and its effective revision. |

To replace an accepted choice, propose a new ADR. Until acceptance, readers follow the old effective decision within its valid scope, subject to any recorded hold. In the same reviewed change, mark the predecessor superseded, have the accepted successor name the predecessor, update entry points and identify consumer migration and retests. For partial replacement mark the precise retired clauses and versions on both records. Keep the old decision accepted for any retained scope. If retirement leaves a gap, mark that scope on hold.

Reject self-links, cycles, missing targets, two effective decisions for the same scope, or a superseded status pointing only to a proposal. Follow multi-hop successor chains to the current accepted clause and check the reverse links. Preserve the dated disposition history and original evidence. Use the [supersession template](templates/SUPERSESSION_RECORD.md) and [consumer procedure](KNOWLEDGE_LIFECYCLE.md#find-every-affected-consumer).
