# [Regression requirement ID] · [outcome the fixture must distinguish]

**Coverage status** [proposed / implemented, unverified / independently replayed / stale] · **Owner and lane** [role, operator, required environments]

- **Trace.** [Original observation and first failure, task/revision, finding, validated lesson, governing clause/ADR revision, related OD/V2 or phase, criterion/check ID.]
- **Risk and consumers.** [Failure mechanism or unknown cause, point of injection, direct boundary and indirect consumer that exposes the error. State limitations and any reserved owner choice.]
- **Executable fixture and oracle.** [Repository/SHA, test path/case or reproducible embedded command, input hashes, preconditions, independently derived expected values/units and controls. Include one condition that could mask the defect.]

| Execution | Candidate SHA/tree or hashed snapshot, environment and operator | Expected → observed, exit and result | Run/evidence ID, manifest and anchored digest |
|---|---|---|---|
| Before repair | [original] | [assertion fails in the expected way] | [original failure] |
| After repair, same fixture | [repair] | [corrected output] | [new run] |
| Negative control | [repair with obsolete behavior injected] | [violation detected] | [new run] |
| Independent replay | [distinct verifier, candidate, required lane] | [record fresh failure/pass and control] | [fresh runs] |

- **Review and upkeep.** [Assessor, UTC, scope, exceptions, trigger to repeat, integrated verification, open evidence and disposition in the original finding. Mark missing rows pending.]

[Regression and closure requirements](../KNOWLEDGE_LIFECYCLE.md#inf-rev-006-acceptance-exercise)
