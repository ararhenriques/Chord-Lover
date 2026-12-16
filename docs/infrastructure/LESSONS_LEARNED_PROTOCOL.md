# From observation to reusable lesson

Use this proposed process when a handoff contains a surprising result, unsuccessful approach, recurring defect or practical debugging insight. Keep the original task, reviewed finding and run manifest as the source of the event. Promote only the claim the evidence can support.

| Classification | Evidence and responsible action | Permitted use |
|---|---|---|
| Unverified observation | Reporter records original words or values, candidate, method, conditions and gaps in a [technical observation](templates/TECHNICAL_OBSERVATION.md). | Triage lead can open a question or finding. |
| Working hypothesis | Investigator states a falsifiable explanation, alternatives, distinguishing measurement and counterexample. Keep cause suspected or unknown. | Test plan for the named setup. |
| Reproduced finding | Independent operator repeats the symptom on comparable inputs, preserving both runs and controls. State whether causality was actually isolated. | Bounded finding in the original review with severity, gate impact and responsible actor. |
| Validated lesson | Maintainer proposes a [lesson](templates/LESSON_LEARNED.md) with a specific preventive action, recurrence or other corroboration, counterexample, limits and applicable contract. Independent reviewer checks fresh evidence and bounds. | Reusable advice within the demonstrated conditions, linked from relevant subsystem pages. |
| Approved development rule | Steward proposes enforceable wording, scope, exceptions, cost and rollback in the governing document. Independent review and the designated authority approve the exact revision. Obtain owner disposition for product or musical changes. | Apply the approved clause in future task criteria and code reviews. Permanent standards are governed in Phase 9. |
| Regression requirement | QA derives a [regression requirement](templates/REGRESSION_REQUIREMENT.md) from the governing criterion. Identify the executable case, oracle, fixture, negative control, lanes and evidence needed for independent replay. | Track proposed coverage separately from implemented and verified coverage. Every defect fix requires a regression under the strategy. |

A regression obligation can arise from a single defect. Generalizing a practice to every subsystem needs its own review, evidence and authority. A useful rejected approach records exactly what was tried and where it failed so a later team can decide whether its conditions have changed.

## Promotion review

1. Start with the original observation ID, finding, source SHA, first run and exact inputs. Preserve source classifications E1–E6 and cause confidence per claim. State what would falsify the explanation, e.g. the same discontinuity with the suspected effect bypassed.
2. Reproduce the symptom independently and compare expected and observed results and controls. For recurring problems link each occurrence and its scope. Repetitions of one report are one observation. With a contradictory reproduction, compare conditions and narrow the claim or return it for investigation.
3. Submit a PR with the practical implication, preventive action, actual counterexample or untested boundary, responsible reviewer, related contract/OD and direct and indirect consumers. Show how QA can detect the mistake. Link the supporting findings, fixtures, regressions and exceptions. Mark any remaining gaps.
4. On independent acceptance, store the lesson once under `docs/knowledge/lessons/<lesson-id>.md`. Use a stable, unique ID such as the originating finding ID plus a lesson suffix. Link the exact clause and intended consumers. If a rule is justified, review its proposed wording separately and record the approver and effective revision. Its new status comes from that decision.
5. Treat regression implementation, execution and finding closure as separate events. Preserve original failing evidence, the same executable fixture failing before and passing after repair, and the independent replay and disposition on the named candidate. At final verification use the integrated candidate. A proposed check, a passing unrelated suite or a documentation edit cannot close a finding. Reassess both advice and rule when the contract changes.

Use the [lifecycle](KNOWLEDGE_LIFECYCLE.md) for disputes, supersession and consumer invalidation. The [worked scenarios](KNOWLEDGE_EXAMPLES.md) show how a bounded claim can advance, and where promotion must stop.
