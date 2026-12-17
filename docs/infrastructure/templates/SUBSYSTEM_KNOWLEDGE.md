# [Subsystem name]

**Steward and required expertise** [role, reviewers and relevant specialist skills] · **Status and scope** [proposed / reviewed / disputed / historical, applicable revision/platform] · **Last verified** [UTC, repository, source SHA/tree, review reference]

- **Purpose and responsibilities.** [User or subsystem served, outputs, exclusions.]
- **Architecture and boundaries.** [Components, upstream/downstream ownership, crossings between threads, adapters, storage or device.]
- **Important source files.** [Verified paths and symbols with a short reason to open each.]

| Public interface or persisted field | Data ownership and dependencies | Consumers |
|---|---|---|
| [symbol/schema, units and contract revision] | [producer, writer/reader, lifetime, upstream requirements] | [direct and indirect, including fixtures and other lanes] |

| Behavioral guarantee or performance consideration | Authority or observed evidence | Verification and limits |
|---|---|---|
| [invariant, timing/resource assumption] | [OD/V2, ADR/lesson, source or measured candidate, distinguishing intent from observation] | [relevant test/case, check/lane, fixture, runId/runRef, evidenceId and anchored manifest reference, supported conditions, unknowns] |

- **Known limitations and failed approaches.** [Conditions, first evidence, exceptions and reviewed lesson ID.]
- **Outstanding findings.** [Original finding ID, task/revision or PR, affected criterion, accountable role and next check.]
- **Related decisions.** [Current ADR/OD and effective scope, superseded guidance and successor.]
- **Maintenance.** [Trigger for reassessment, next reviewer, related consumers and correction history.]

[Subsystem index and authoring procedure](../SUBSYSTEM_KNOWLEDGE.md)
