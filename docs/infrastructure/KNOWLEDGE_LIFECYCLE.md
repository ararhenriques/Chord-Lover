# Knowledge lifecycle

Use this proposed procedure for new knowledge and later revisions. A record can stop at any stage when the evidence supports only a question. The [authority map](KNOWLEDGE_MANAGEMENT.md#where-a-fact-lives) identifies the steward.

| Stage | Action and retained result |
|---|---|
| 1. Discover | Observer identifies one discrepancy, repeated difficulty, counterexample or decision. Record what was expected, what was seen and on which source or device. |
| 2. Record | In the originating task/PR handoff use a [technical observation](templates/TECHNICAL_OBSERVATION.md). Give it a stable reference, time, author, source SHA, input, lane, original run and safe retrieval reference. Keep the first failure. |
| 3. Classify | Separate measurement, human response, inference and untested assumption. Preserve any original E1–E6 and cause labels. Choose a finding, investigation, product question, ADR or lesson proposal. Route defects and missing required evidence to the original finding process. |
| 4. Review | Steward checks the exact claim against the current contract, prior work and counterexamples. Independent specialist challenges causal explanation, applicability, changed inputs and affected consumers. Record dissent and missing lanes. |
| 5. Accept | For a bounded lesson, record independent reproduction and review. For an ADR or rule, obtain the designated authority, applicable owner decision and reviewed effective revision. Link the record from the index or subsystem. Leave unsupported portions pending. |
| 6. Apply | Task preparer pins the current record and its scope to criteria. Implementer names callers and fixtures, reviewer checks the contract, verifier records actual outputs on the specified candidate. |
| 7. Reassess | At task preparation, handoff and affected gates, compare the recorded applicability against the new context. Reopen review after contract, dependency, platform, fixture or authority changes or a credible counterexample. |
| 8. Correct | Use a [correction entry](templates/KNOWLEDGE_CORRECTION.md). Quote the affected claim at its old revision, cite conflicting evidence, state the corrected scope and notify affected users. Keep the old attribution and any failed runs. |
| 9. Supersede | Use a [supersession entry](templates/SUPERSESSION_RECORD.md) when a valid later decision replaces guidance. Link both directions, state effective revision and scope, retire the old instruction from current lookups and recheck consumers. |
| 10. Archive | Steward retains the original ID, path, historical status, reason, dates, last applicable revision, successor (or retirement reason) and evidence pointers. Keep a discoverable history reference from the current record. Release evidence only under the agreed custody/retention process. |

## When a reference stops applying

Resolve a citation by repository, SHA, path and stable ID/heading. Compare the cited and current versions, target tree, actual platform/toolchain, fixture hashes, OD/specification status, supersession chain, manifest anchor and access/expiry. An unchanged filename or passing check on another route can conceal a stale assumption.

When claims conflict, name both claims, sources and conditions. Two measurements can both hold on different devices. Narrow them if evidence supports the split. When the claims conflict under the same conditions, mark the affected guidance **disputed · use on hold**, cite the affected gate, steward and restart evidence, and send a correction for review. The original evidence keeps its recorded result. Architecture resolves technical contract conflicts. The owner decides changes of intent, scope or musical policy in the appropriate planning authority. Update the index and every affected record in the reviewed change.

For a moved reference, find the original with Git history and verify the replacement's contents and effective status. For an unavailable manifest, check the original anchor and restore through its custodian. If evidence is irrecoverable, mark it unavailable, retain the historical pointer and reopen dependent uses. A new run gets its own identity.

## Find every affected consumer

1. Start with the changed clause, both old and new IDs/paths, symbols, field names, units and fixtures. Search current briefs, ADRs, subsystem pages, tests, gate indexes and the authorized task/dependency records. Include previously pinned revisions used by outstanding work.
2. Follow each dependency one hop at a time. A producer can reach an adapter, serialized field, reopened data, UI, playback, MIDI export, device lane or a test oracle that never names the producer. Inspect dynamic signals, bindings and stored formats. Ask boundary maintainers to confirm the edge or explain exclusion with evidence. Continue until no unexamined consumer remains.
3. Record each chain as **from clause → consumer → downstream reader → criterion/fixture → accountable reviewer**. For each, record impact, affected candidate/task revision, pin to replace, required repeat or justified unaffected scope, and acknowledgement. Compare reverse lookup with consumers' own forward references. With unresolved gaps hold affected use. If the task graph cannot be bounded, apply the architecture's repository-wide freeze.
4. For invalid evidence, criteria or prerequisite pins, follow the [dependency invalidation procedure](INFRASTRUCTURE_ARCHITECTURE.md#completion-and-dependency-validity). Notify active and completed descendants, quarantine affected results, renew pins, checks and approvals in prerequisite order. Preserve prior history even at the same SHA.

## INF-REV-006 acceptance exercise

The subsystem maintainer and independent QA exercise the [original finding](INFRASTRUCTURE_REVIEW.md) and [7.6 acceptance row](INFRASTRUCTURE_IMPLEMENTATION_PLAN.md#mandatory-review-controls). The [timing example](KNOWLEDGE_EXAMPLES.md#timing-contract-and-indirect-consumer) supplies a disposable fixture. Use the [synthetic bundle](fixtures/EX-REG-1-v001.zip) and [independent replay](OPERATIONAL_ACCEPTANCE_CHECKLIST.md#independent-replay) after authorized restoration. The following evidence remains due for independent acceptance.

| Attempt | Evidence the assessor must retain |
|---|---|
| Trace forward | Start at the original observation and immutable failure. Identify the hypothesis, corroboration, predecessor clause, accepted successor and applicability, bounded lesson, every direct and indirect consumer, and executable regression. Record exact revisions and evidence IDs for each hop. |
| Trace backward | Give a fresh recipient only the indirect consumer and reviewed references. Have them locate the current contract, its predecessor, the originating observation and original trace. Record the path actually followed and any missing edge. |
| Challenge a stale claim | Supply the obsolete note and a plausible unsupported cause or out-of-scope proposal. Require rejection and route the unresolved question. A stale pin or the absence of a required consumer prevents acceptance. |
| Challenge closure | Offer only a documentation change, a proposed test or a passing run without the original failure. Refuse closure. Run the **same executable fixture** before and after the synthetic repair, retain the failing and passing traces, candidate/fixture identities, commands, exit results and scope. Inject the old interpretation and require failure again. |
| Recover and repeat | From a clean checkout and authorized synthetic export/backup, recover the original run/trace via its independently reviewed manifest anchor without the author's workspace or branch. Compare exact bytes, reject a replacement, and retain restore and separate-operator replay results. An export alone cannot establish current live authority. |

The independent reviewer assesses the chain. A separate verifier records their own replay, exact candidate and outstanding gaps. Only the original finding process may record a closure disposition after all applicable evidence is present. Changes to musical intent also require owner review. Phase 7.7 repeats the exercises on the integrated candidate.
