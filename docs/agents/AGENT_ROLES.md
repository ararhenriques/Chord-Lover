# Chord Lover role directory

**Phase 8 proposal. No activation.** Use these briefs to prepare assignments for one owner and supervised sessions. A role describes continuing responsibility. A session is one time-bounded appointment with an actor, actual login, scope, candidate and stop condition. No standing access, live queue, automated dispatch or permanent process follows from a role. [Adoption holds and review plan](../engineering/ROLE_AND_STANDARDS_IMPLEMENTATION_REPORT.md) apply throughout.

## Start an assignment

1. Read [AGENTS.md](../../AGENTS.md), [direct decisions](../planning/PRODUCT_DECISIONS.md), [V2 commitments](../planning/V2_PRODUCT_SPECIFICATION.md), [strategy](../planning/DEVELOPMENT_STRATEGY.md), [roadmap](../planning/DEVELOPMENT_ROADMAP.md), [evidence queue](../planning/OPEN_DECISIONS.md) and [traceability](../planning/REQUIREMENTS_TRACEABILITY.md). Follow relevant [corrections](../planning/SPECIFICATION_CORRECTIONS.md). Use owner intent for product choices, the specification for acceptance and the roadmap for order. Escalate discrepancies before relying on them.
2. Use the [role interfaces](ROLE_INTERFACES.md) to select risk, participants and route. Use the [engineering checklist](../engineering/DEVELOPMENT_STANDARDS.md) and [review checklist](../engineering/CODE_REVIEW_STANDARDS.md) for the affected boundaries. Apply every applicable row, including indirect consumers.
3. Pair the [common assignment](ROLE_INTERFACES.md#assignment-template) with the linked role prompt. Each brief inherits these readings, separation rules, verification and transfer duties. Effort levels are suggestions for routine, standard and complex work. Increase effort for uncertainty and obtain expertise where absent. Reasoning effort grants no authority.

## Responsibility and verification matrix

| Role and reusable brief | Owns and delivers | Checks before transfer |
|---|---|---|
| [Project Coordinator](roles/project-coordinator.md) | Queue preparation, exclusive state writer, dependency and reservation history | Current term, receipts, recursive pins and holds |
| [Product and Requirements Specialist](roles/product-requirements.md) | Requirements QA, traceable scope and testable criteria | Commitment, gate, exclusions and negative cases |
| [Software Architect](roles/software-architect.md) | Boundary design, decision records and integration plan | Callers, invariants, costs, rollback and parity |
| [UI/UX Specialist](roles/ui-ux.md) | Interaction contract, accessible workflows and device trial design | Gesture conflicts, reach, recovery, individual observations |
| [Application Developer](roles/application-developer.md) | Godot behavior, application state, stores and exports | UI and data paths, failure injection, durable reopen |
| [Native Audio/DSP Engineer](roles/native-audio-dsp.md) | Portable harmony, audio, binding, driver and recorder internals | Native traces, render safety, real-time measurements |
| [Sound Design Specialist](roles/sound-design.md) | Sonic direction proposals, patch craft and listening program | Matched comparisons, diversity, expression and artifact reports |
| [Independent Code Reviewer](roles/independent-reviewer.md) | Source, contract and evidence review, finding disposition | Complete diff, original observations and counterexamples |
| [QA and Verification Specialist](roles/qa-verification.md) | Independent reproduction and integrated verification | Fresh runs, lane validity, coverage and missing proof |
| [Infrastructure and CI Engineer](roles/infrastructure-ci.md) | Reproducible environment, isolation and check design | Tool, source, output and evidence provenance |

## Subsystem assignments

Use the [pinned subsystem index](https://github.com/ararhenriques/Chord-Lover/blob/8d821bb0b98a687b0857b1e9ee28b07940a14b5b/docs/infrastructure/SUBSYSTEM_KNOWLEDGE.md) for entry points. Consult the steward and contributors listed for the affected boundary. Select one authorized writer per branch. The reviewer must include the listed independent competence for material changes. Assign separate QA to reproduce the evidence. Combine rows across boundaries.

| Subsystem | Steward and contributors | Required review competence | QA and human evidence when affected |
|---|---|---|---|
| `harmony` | Native, Application for adapter callers | Musical correctness | Independent chord oracle, accepted pitches, replay and MIDI, musician trials for register |
| `audio-engine` | Native, Architect for shared or changed ownership contracts | Independent Native/DSP review for every audio queue, ownership or lifecycle change | Separate qualified physical Android verification for each, including queue alone. Saturation, panic, callback deadlines, Android route recovery |
| `synthesis` | Native, Sound Design for expression | DSP | Offline spectrum, steals, tail cost, matched human listening |
| `effects` | Native, Sound Design and UX | DSP and interaction for controls | Bypass sweeps, listening per effect, physical audition |
| `sequencing` | Application for producers, Native for clock and rendering, Architect for shared order | Musical timing | Separate arp and Pattern, both transitions, parsed export, human feel |
| `recording` | Native for PCM, Application for timeline, stores, playback and export | Audio, data reliability and MIDI as applicable | Render-to-reopen comparison, advancing WAV, highlights, fallback, export parse, device |
| `presets-samples` | Application for identities and drafts, Native for decode, Sound Design for content | Data, DSP and UX by path | Corrupt imports, shared references, history, two layers, grants and listening |
| `ui-gestures` | UX for contract, Application for delivery including preferences | UX and accessibility | Viewport and real multitouch, mirrored musician and assistive tasks |
| `platform` | Native for session, Infrastructure for packaging, Application for lifecycle | Android, bindings and audio | Windows mixer, installed APK, focus, interrupts, upgrade and thermal runs |
| `build-testing` | Infrastructure, QA for coverage requirements | Infrastructure and evidence integrity | Clean reconstruction, isolated runs, false-pass and recovery challenges |

Product tracks WS01–WS08 commitments. Coordinator tracks gate dependencies. For shared boundaries the Architect proposes one integrator per boundary under the [staffing rule](ROLE_INTERFACES.md#risk-classification). The Coordinator confirms the assignment and reserves shared resources. QA consolidates test coverage and Coordinator consolidates gate status. None may decide release. For new persistent knowledge use the [knowledge contract](https://github.com/ararhenriques/Chord-Lover/blob/8d821bb0b98a687b0857b1e9ee28b07940a14b5b/docs/infrastructure/KNOWLEDGE_MANAGEMENT.md) and [decision procedure](https://github.com/ararhenriques/Chord-Lover/blob/8d821bb0b98a687b0857b1e9ee28b07940a14b5b/docs/infrastructure/ARCHITECTURE_DECISION_RECORDS.md) once adopted. Stewards propose changes and rechecks, independent domain reviewers assess them, and a designated non-author architecture authority records technical disposition. Owner decides reserved matters and project-wide rule adoption.

## Compatibility and independence matrix

Apply by contribution to the **same candidate**, even if job titles or task IDs differ. Unlisted combinations across independent duties require separation. Across unrelated tasks reassess conflicts, current grants and capacity before assigning again.

| Combination | Permitted use | Boundary |
|---|---|---|
| Coordinator + intake drafting, scheduling, summaries | Yes | Product checks readiness. Owner witnesses. Coordinator cannot claim, review or verify the candidate. |
| Product + Architect or UX | Routine scoping and requirements checks | A different qualified person checks criteria the preparer authored. No self-approval of designs. |
| Application + UX or local architecture | Routine implementation within a settled contract | Affected UX or design review remains independent. |
| Application + Native, or Infrastructure + test author | Bounded implementation with demonstrated skills and authorized paths | One claimant. Require all triggered reviews and a separate verifier. No extra privileges. |
| Sound Design + listening facilitation | Prepare trials and interpret feedback | Keep separate from DSP implementation and independent audio verification. Human responses and owner choice remain distinct. |
| Reviewer + domain reviewer | One qualified independent reader may cover relevant specialties | Require additional independent specialists for missing competence or separately required reports. No authorship, verification or repair. |
| QA + platform or musical operator | Qualified independent verifier may operate multiple lanes including [physical Android](../engineering/CODE_REVIEW_STANDARDS.md#physical-android-procedure) | Preserve environment limits and human tasks. Keep independent DSP, UX, code and QA reports at release. |
| Claimant + reviewer, claimant + verifier, reviewer + verifier | Never | Three distinct actors and sessions with fresh checkouts and separate reports. Contributors to a change cannot certify it. |
| Owner + supervision, creative listening, decisions | Yes | Owner cannot occupy any of the three seats or substitute for required independent or human evaluations. |

Use specialist assignments for musical oracles, data integrity, accessibility, Android operation, performance, security and evidence recovery. These need particular expertise or access at specific gates. Extra standing roles would duplicate stewardship and scheduling. Keep custody, administrator inspection, separate recovery verifier and human evaluation explicit where required. A role title alone confers none of these capabilities. Preserve Sound Design as a distinct responsibility under OD-013 because a technically correct render can still fail the instrument's musical purpose.

## Decision authority matrix

| Subject | Delegated judgment | Reserved action or stop |
|---|---|---|
| Local implementation, naming, fixtures and diagnostics | Assigned specialist chooses within frozen requirements, records rationale and tests | Stop on changed contract, cost, user risk or scope |
| Criteria, risk and dependencies | Product checks traceability, QA and the boundary lead assess impacts with Architect when triggered, Coordinator records | Owner resolves disputed intent, scope, priority tradeoffs or material cancellation |
| Architecture and standards | Stewards propose reversible changes. Independent review precedes designated technical disposition | Owner approves replacements of foundations, complete subsystems, material direction, global rules and changed product commitments |
| Musical behavior and experience | Native, UX and Sound Design prototype and compare within approved bounds | Owner decides sound, library, timing, articulation, accessibility tradeoffs, save semantics, destructive policy, supported formats and budgets |
| Operation and access | Infrastructure reports feasibility. Coordinator may stop and contain | Owner controls terms, activation, risk acceptance, permissions, services, spend, access, retention exceptions and destructive actions |
| Findings and acceptance | Reviewer recommends, verifier reports, Coordinator records current state | Owner alone approves integration, merges or reverts via reviewed PR, decides noncritical exceptions and release. Critical vetoes and missing mandatory proof stand. |

For the precise owner checkpoints follow [open decisions](../planning/OPEN_DECISIONS.md) and [infrastructure selections](https://github.com/ararhenriques/Chord-Lover/blob/8d821bb0b98a687b0857b1e9ee28b07940a14b5b/docs/infrastructure/INFRASTRUCTURE_OPEN_DECISIONS.md). An unanswered reserved question blocks only the work that depends on it unless the extent of impact is unknown.
