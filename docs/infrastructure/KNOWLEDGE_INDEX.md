# Project knowledge index

Start with the verified source revision and [repository checks](../../AGENTS.md). For V2, open the applicable rows in the six planning sources below, including shared gates. For infrastructure, select the [phase row and holds](INFRASTRUCTURE_IMPLEMENTATION_PLAN.md). The Phase 7.6 procedures linked here are proposals pending independent acceptance.

## Find an answer

| Question | First read | Follow when needed |
|---|---|---|
| What did the owner choose? | [Product decisions](../planning/PRODUCT_DECISIONS.md), by OD ID | [Open evidence and decision checkpoints](../planning/OPEN_DECISIONS.md) for the remaining choice |
| What must work and when? | [Specification](../planning/V2_PRODUCT_SPECIFICATION.md), by V2 ID and commitment | [Strategy](../planning/DEVELOPMENT_STRATEGY.md) for the engineering boundary and [roadmap](../planning/DEVELOPMENT_ROADMAP.md) for prerequisites, preservation fixtures and gate |
| Where did a claim come from? | [Traceability](../planning/REQUIREMENTS_TRACEABILITY.md), by OD, UF, HE or original audit ID | Original source and lane, then [specification corrections](../planning/SPECIFICATION_CORRECTIONS.md) for later disposition |
| Where do I start in the code or tests? | [Ten subsystem entry points](SUBSYSTEM_KNOWLEDGE.md#subsystem-entry-points) | Open the row for the changed boundary, then its affected consumers, current contract and tests |
| Where do checks run? | [Environment requirements](../ENVIRONMENT_REQUIREMENTS.md), [cloud procedure](../CLOUD_SETUP.md) or [Android device guide](../android-device-test.md) | [Roadmap evidence lanes](../planning/DEVELOPMENT_ROADMAP.md#verification-and-acceptance-matrix) and mandatory repository checks |
| Who may change a decision, convention or lesson? | [Authority map](KNOWLEDGE_MANAGEMENT.md#where-a-fact-lives), [ADR procedure](ARCHITECTURE_DECISION_RECORDS.md) or [lessons protocol](LESSONS_LEARNED_PROTOCOL.md) | [Lifecycle and corrections](KNOWLEDGE_LIFECYCLE.md), then the linked original review and evidence |
| Which infrastructure choices or holds apply? | [Owner selections](INFRASTRUCTURE_OPEN_DECISIONS.md) and [reverification](INFRASTRUCTURE_REVERIFICATION.md) | [Implementation plan](INFRASTRUCTURE_IMPLEMENTATION_PLAN.md), [remediation cases](INFRASTRUCTURE_REMEDIATION.md) and [consulted draft interfaces](KNOWLEDGE_MANAGEMENT.md#interfaces-to-the-provisional-phases) |

## Select context for the assignment

1. Start with the question, task revision or preparatory brief, candidate, criterion, and decision due. Locate an ID with e.g. `rg -n -F 'V2-A-04' docs/planning`. Read the matching row, any contract it incorporates, its dependencies and the applicable gate.
2. Choose the relevant subsystem rows. Follow the contract through callers, adapters, stored data, replay, export and tests where applicable. Expand further only for an affected consumer, a conflicting claim or missing evidence. An ID match helps locate a record. Absence of a match cannot exclude a dependency.
3. Check the record's status, effective revision, supersession links and last verified source, lane and fixture against the candidate. On a mismatch use the [reassessment procedure](KNOWLEDGE_LIFECYCLE.md#when-a-reference-stops-applying). For an audit claim follow the original evidence class and later disposition before using it.
4. Send a short context packet with the next action, task/revision, exact candidate, applicable OD/V2/phase rows, contract or ADR ID and revision, affected consumers, finding and run/manifest references, missing lane and decision owner. A fresh recipient should be able to find the current contract and original observation from this packet alone.

| Role | Add to the common context |
|---|---|
| Coordinator or task preparer | Scope, prerequisites and frozen criteria, open holds, dependency pins and people needed for affected boundaries |
| Implementer or architect | Relevant subsystem entry points, constraints and failed approaches, current ADRs, rollback and preservation fixtures |
| Independent code reviewer | Exact diff and contract revisions, downstream consumer list, original failure and counterexample |
| QA or platform verifier | Candidate/checklist, executable fixture and expected values, mandatory lanes, original manifest anchor and independent replay procedure |
| DSP engineer or musical QA | Event oracle, frame/level reference, settings, measurement method, limitations and applicable owner decisions |
| Sound Design Specialist, UX evaluator or owner | Decision requested, reproducible stimuli or device task, human responses, options, technical result and remaining uncertainty |

## Contribute or look up history

Use the [knowledge map and templates](KNOWLEDGE_MANAGEMENT.md) to place a contribution. Accepted records would be linked from the relevant subsystem row on first reviewed use. Look up an old ID or path with `git log --all -- <path>`, then read its status and successor at the current accepted revision. The [worked examples](KNOWLEDGE_EXAMPLES.md) use synthetic data. The [implementation report](KNOWLEDGE_MANAGEMENT_IMPLEMENTATION_REPORT.md) lists checks and open demonstrations.
