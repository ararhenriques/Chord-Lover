# Findings across handoffs

Open a finding when an observed discrepancy or a documented control gap affects a criterion or subsystem. Describe the symptom, expected behavior, candidate and lane. Attach an immutable run or source observation. A missing mandatory lane blocks promotion as an evidence gap. Call it a product defect only when the evidence supports that conclusion.

| Intake | Where it belongs | Who can dispose of it |
|---|---|---|
| Finding | Review record, linked task and gate index keyed by stable finding ID | Responsible role proposes correction, independent reviewer assesses closure. |
| Feature request | Proposal/backlog linked to the originating observation | Owner selects scope before it enters acceptance criteria. |
| Research question | Investigation with hypothesis, uncertainty, evidence needed and due gate | Assigned investigator reports observations. Disputed intent returns to the owner. |
| Owner decision | Decision register or attributable candidate-specific approval linked from the task | Owner selects, defers or authorizes the documented choice. |

Use the [finding template](templates/FINDING_RECORD.md). Keep existing INF-REV, SPEC-REV, UF and other source IDs. For new task-local findings use the repository, CL ID and a never-reused sequence (for example CL-9023-F01 in a synthetic exercise). Check prior reviews before allocating. Link duplicate reports to the original and preserve their distinct runs. Search task ID, finding ID or affected criterion to find the current disposition.

## Triage and closure

1. Record expected and observed behavior, impact and affected consumers, reproducible steps/input hashes or the exact missing proof, tested scope, evidence limits and cause confidence (demonstrated, suspected or unknown). Name the responsible role and independent closure assessor.
2. Record severity from the user or gate consequence. Critical includes OD-027 vetoes. High may invalidate an assignment, approval or irreplaceable evidence. Medium weakens reproducibility or bounded coverage. Low has limited impact. Keep original severity when importing and record reasons for any revision. Record blocking **separately**, including which gate/action is held, due point and restart condition. A medium finding can block a specific gate.
3. Link the ID from the PR review, task `reviews[].findingRefs`, affected checks and durable gate summary. At **each handoff** enumerate every still-open or reopened ID, owner, hold, next action and deadline. Reconcile with previous review and downstream consumers. A later PR or closed Issue cannot drop the entry.
4. Append the proposed disposition (correct, investigate, duplicate, defer by decision, or request exception), candidate and rationale. A fix includes the original failing fixture/run, changed path, regression and passing run on the proposed repair. Require a fresh worker grant for edits. For an evidence gap, link the required lane outcome, restored custody or attributable decision.
5. A distinct assessor reruns the case or the relevant denial/recovery exercise, checks scope and indirect consumers, and records candidate, new evidence IDs, observed result, date, closure or return reasons, residual risks and next verifier. Preserve the original and all failed retests. Reopen on stale proof or regression and propagate through prerequisites. Record acceptance on the integrated candidate at the final gate.

OD-027 prohibits waiving critical release blockers. A noncritical exception requires evidence, impact, workaround or its absence, explicit owner approval, follow-up task and scope. Record the remaining risk and expiry/revisit point. An exception for one gate leaves the underlying finding discoverable. [Owner release decision](../planning/PRODUCT_DECISIONS.md) · [Gate rules](INFRASTRUCTURE_ARCHITECTURE.md#completion-and-dependency-validity)

## Existing infrastructure holds

INF-REV-001/002 passed the **design-level** reverification. Their assignment and dependency controls still require implementation demonstrations. Carry forward INF-REV-003 before shared writes or live adoption, INF-REV-004 before dependent cleanup or live evidence transfer, the [accepted Linux controls](ENVIRONMENT_REVERIFICATION_3.md) for scoped INF-REV-005 closure, and INF-REV-006 before 7.6 knowledge acceptance. The original assessments, responsible functions, negative controls and required independent retests are authoritative. [Reverification](INFRASTRUCTURE_REVERIFICATION.md#outstanding-acceptance-gates) · [Implementation plan](INFRASTRUCTURE_IMPLEMENTATION_PLAN.md#mandatory-review-controls)
