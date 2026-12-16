# Context for the next operator

Start the packet with one actionable sentence, such as “QA needs the mapped Windows run for AC-2 on candidate C2 before verification can advance.” Follow with task/revision, exact candidate and the shortest path to that criterion. Keep data in its authoritative location. A new operator should be able to reconstruct the result with a clean checkout, task reference and authorized access to referenced evidence.

| Layer | What the sender selects | What the recipient does |
|---|---|---|
| Mandatory project context | Verified source, [AGENTS.md](../../AGENTS.md), applicable [owner decisions](../planning/PRODUCT_DECISIONS.md), [specification](../planning/V2_PRODUCT_SPECIFICATION.md), [strategy](../planning/DEVELOPMENT_STRATEGY.md), [roadmap](../planning/DEVELOPMENT_ROADMAP.md), [pending evidence](../planning/OPEN_DECISIONS.md) and [traceability](../planning/REQUIREMENTS_TRACEABILITY.md) | Open applicable rows and shared gates by ID, plus repository-wide obligations. For infrastructure, include the phase row and open holds. |
| Role-specific context | Named duty, authority, next decision, lane and independence requirement. Cite approved role guidance when available, otherwise the [architecture](INFRASTRUCTURE_ARCHITECTURE.md#handoffs-and-evidence). | Confirm capability, identity and resource access. Route missing capability to its operator. |
| Task-specific context | Exact task revision/receipt, scope, exclusions, candidate, frozen criterion and check IDs, dependency pins, PR and reservations | Compare to current authorized state. Read only the diff and interfaces necessary for the action. |
| Subsystem knowledge | Entry points, boundary invariants, indirect consumers, fixture IDs and rollback path. For device work include the [device guide](../android-device-test.md). | Follow the changed interface into each affected caller, stored format or platform adapter. Retrieve additional notes where the boundary requires it. |
| Relevant history | Decision IDs, accepted corrections, predecessor/successor observations and their dated source | Resolve apparent contradictions against approved intent and current findings. Retain original reproduction and later dispositions. |
| Supporting evidence | Check → run → manifest → artifact/anchor and gate disposition, including failures and missing evidence | Reconstruct the specific observation, or record the first missing link and block its use. |
| Optional background | Original audit, extended discussion, rejected alternatives | Consult when an assumption, counterexample or provenance question needs detail. A conversation can point to evidence. Persist consequential decisions in the reviewed record. |

For Git citations include repository, full SHA, relative path and stable heading, criterion, fixture or symbol. For coordination records cite CL ID, revision and receipt. For evidence cite run/evidence ID, reviewed manifest digest and safe retrieval reference. A moving branch or line number alone is ambiguous. Private artifacts need authorized access, documented retrieval and a checksum.

## Stale or conflicting context

1. Compare source/tree, target tip, authority revision, checklist digest, dependency history, environment, artifact expiry and recorded supersession. For example, an old OD-025 candidate offset cannot establish the approved maximum. Locate the musical trial and owner's disposition.
2. Identify the disputed fact. Use the current owner decision for intent, approved specification for scope/acceptance, roadmap for sequence, task for authorized work, and pinned observations for behavior on their stated lane. Read the direct source behind a traceability row. Code or a historical audit can expose a mismatch.
3. Mark the affected claim stale and name the conflicting references, consumers and gate. Block its use, notify the steward and ask architecture to resolve technical contracts or the owner to resolve scope, policy or taste. Preserve independent observations even where intent changes.
4. Append the reviewed resolution, successor reference and affected repeats. Redispatch if criteria, scope or candidate changed. Reopen downstream pins and renew approvals before relying on the replacement. A fresh recipient should be able to explain the next decision, locate the first failure and identify who still holds the evidence.

The [implementation template](templates/IMPLEMENTATION_HANDOFF.md) carries these pointers. Store the packet with the PR or task. Link the authorized Issue revision for live state.
