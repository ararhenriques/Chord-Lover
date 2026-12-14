# Phase 7.1 repository architecture proposal

**Recommendation** · Use Git for durable knowledge and GitHub Issues for live work, subject to [owner decisions](INFRASTRUCTURE_OPEN_DECISIONS.md). Start with manual coordination. An owner on a phone should be able to propose an objective in an Issue, see the next blocked decision, inspect a PR summary and record a decision without opening a development machine. Keep physical checks and listening with qualified people. No provider session, prompt history or saved workspace is required to resume work.

## Alternatives

| Criterion | A · Markdown and metadata in Git | B · Issues, Projects, PRs and Actions | C · Git knowledge and Issue coordination |
|---|---|---|---|
| Complexity | Few services, frequent status PRs | Multiple permissions and event flows | Two surfaces with explicit boundaries |
| Maintenance | Review every state edit | Maintain fields, workflows and access | Maintain one schema and link checks |
| Human use | Excellent diffs, slower triage | Strong board views | Issue summary with reviewed references |
| Agent use | Local files suffice | API access usually needed | Small task export plus checkout |
| Mobile | Awkward branch edits | Strong filters and actions | Issue and PR decisions, no board required |
| Automation | Parse files and serialize writes | Native events and runners | Versioned payloads, events later |
| Context | Select files by path | Discussions may hide decisions | One brief points to exact sections |
| Concurrency | Per-task files reduce conflicts, claims can race | Central visibility, concurrent edits still race | One claim writer plus isolated branches |
| Portability | Clone carries records | Platform export and remapping needed | Git history plus portable Issue exports |
| Cost | Low service spend, high coordination time | Plan, runner and retention exposure | Manual start, storage and export overhead |
| Recovery | Restore Git refs | Restore service data and configuration | Rebuild from Git and last verified export, reconcile gap |

C avoids a main-branch update per claim and keeps lasting decisions independently reviewable. B adds service dependence before the workflow has been exercised. A is a viable deliberate switch if Issues cannot be used. Never operate A and C as simultaneous writable registries.

## Repository map

Paths below form the target tree. Retain existing application layout. Add proposed paths only on first real use. Owners are responsibilities pending Phase 8.

| Path or surface | Steward | Contents and update trigger |
|---|---|---|
| AGENTS.md | Maintainer | Existing mandatory global rules. Extend only through reviewed cross-project lessons. |
| docs/planning/ | Product and architecture | Preserve PRODUCT_DECISIONS, V2_PRODUCT_SPECIFICATION, DEVELOPMENT_STRATEGY, DEVELOPMENT_ROADMAP, REQUIREMENTS_TRACEABILITY and OPEN_DECISIONS. Update the relevant authority by approved change when intent, scope, gates or evidence obligations change. Keep backlog proposals separate. |
| audit/ and docs/planning/SPECIFICATION_* | Review lead | Retain original audits and review snapshots. Record new dispositions in the corrections register with independent closure evidence. |
| docs/infrastructure/ | Infrastructure | These four plans. Preserve assessment as dated evidence, evolve design and sequence by review, record approved options and supersession in the decision register. |
| docs/infrastructure/roles/<role>.md | Phase 8 lead | Role reading list, permissions and handoff duties upon role approval or change. |
| docs/infrastructure/task.md | Coordination | Versioned Issue schema, states, dependencies and transition rules on protocol changes. Live definitions and status stay in Issues. |
| docs/infrastructure/handoff.md | QA | Shared review and run format, capability names and retention rules on interface changes. |
| docs/decisions/ADR-<number>.md | Architecture | One consequential technical decision per record with problem, alternatives, evidence, owner assent where needed, consequences and rollback. Link a successor on reversal. |
| docs/knowledge/<subsystem>.md | Subsystem maintainer | Reviewed invariants, musical conventions, limits, defect reproductions, open questions and lessons on discovery, fix or invalidation. |
| docs/ENVIRONMENT_REQUIREMENTS.md, docs/CLOUD_SETUP.md, docs/android-device-test.md | Platform and device QA | Distinguish supported versions from observed runs, keep commands in setup and physical steps in device guide. Recheck after tool or mapping changes. |
| scripts/ | Infrastructure | Extend existing utilities for local preflight, isolation and evidence collection when proven. Keep platform adapters thin. |
| native/tests/ and godot/tests/ | Development and QA | Existing suites and later reviewed regression fixtures on defect fixes. |
| docs/evidence/<gate>/<candidate>.md | Independent QA | Small durable gate index with hashes, findings, approvals and retained artifact references at gate review. Append superseding outcomes without overwriting failed runs. |
| .github/workflows/ | CI maintainer | Reviewed verification entry points in Phase 10, coordination triggers in Phase 12 if authorized. |

Live Issues carry dependencies and progress. PRs carry diffs, handoffs and independent findings. Use Issue comments for handoffs without a PR. Preserve material summaries at gates. Disposable working copies, private run roots, scratch notes and raw logs stay outside tracked paths. No empty directory trees, personal diaries or checked-in status mirrors.

## Context and authority

1. Establish source identity and read [AGENTS.md](../../AGENTS.md). Every V2 participant applies [owner decisions](../planning/PRODUCT_DECISIONS.md) and the [specification](../planning/V2_PRODUCT_SPECIFICATION.md), follows [strategy](../planning/DEVELOPMENT_STRATEGY.md) and [roadmap](../planning/DEVELOPMENT_ROADMAP.md), checks [pending evidence](../planning/OPEN_DECISIONS.md) and [traceability](../planning/REQUIREMENTS_TRACEABILITY.md). Locate applicable rows and shared gates by ID. Cite them in work and record tests, limits and lessons.
2. Load the applicable role guidance when available, Issue revision, dependency outcomes, exact acceptance rows, linked corrections and open decisions. Read affected subsystem notes, ADRs, code, fixtures and platform instructions including indirect consumers. Retrieve an original audit only for disputed intent, reproduction or missing detail. No chat transcript is required.
3. Global safety and repository obligations constrain every brief. For product intent use direct owner decisions, approved strategy, direct human observations, verified technical findings, environment-specific reproductions, inferences then proposals. The specification controls acceptance and commitment, roadmap controls ordering, traceability maps origins. A later comment, ADR or role cannot silently change them. Conditional work binds investigation only as specified. Stretch, future, proposed and superseded items never become mandatory through priority.
4. Compare cited SHA, last verified version, changed paths, superseding IDs and actual tool output. Mark mismatches stale with evidence and notify the steward. Code establishes observed behavior, not product intent. Block the disputed action until architecture resolves technical conflicts or the owner resolves scope in a reviewed record. Listening cannot negate a reproduced defect.

## Live task contract

Use a fenced JSON object in the Issue body plus a short human summary. JSON needs no custom parser. A coordinator validates mobile intake before dispatch. The following is a field dictionary, not an assignment.

| Fields | Required meaning |
|---|---|
| schema, id, revision, objective | Integer format version, immutable CL-<original issue number> within this repository, increasing edit number, one observable outcome. Preserve original IDs on import and reserve their namespace. |
| requirements[], decisions[], workstream, milestone, priority | V2 IDs, OD/ADR/correction links, WS and gate, P0–P4. For infrastructure without a product row cite phase authority explicitly. |
| dependsOn[], role, claimant, reviewer, verifier, status | Stable prerequisite IDs, capability needed, distinct accountable actors, controlled state. Unclaimed actors may be null before dispatch. |
| scope, exclusions[], paths[], resources[], base | Allowed boundaries, forbidden changes, expected files or subsystems, exclusive resources, full source SHA. |
| criteria[], checks[], questions[] | Criterion IDs and expected outcomes, required lane and negative controls per criterion, blocking questions with decision owner and deadline. |
| implementation[], reviews[], evidence[] | Branch, commits, PR and integrated SHA, finding ID and disposition links, run IDs and completion attestations. Empty until observed. |

**Single writer.** Issue JSON status is authoritative. Open/closed, labels, boards, PR state and reports are projections. Avoid automatic closing keywords in PRs and commits. One designated coordinator edits the canonical block, others request changes in comments. Re-read revision and update time before writing, verify afterward and log actor, old/new revision and reason. On concurrent or unauthorized edits freeze dispatch, reconcile against history and last export, then publish a higher revision. No assumption of atomic Issue edits.

**Transitions.** Intake → ready after scope, IDs, reviewers, capability and dependency checks → claimed after exclusive reservation → active → review with candidate and handoff → verification after independent review → done after required integrated evidence, merge and approvals. Verify proposed integration before merge and recheck final SHA afterward. Any open state can block with owner and resumption condition. Findings return work to active with previous evidence retained. Reopen on invalidation and suspend affected dependents. Cancellation needs recorded authority and impact review. Only done satisfies a prerequisite. Reject missing, self or cyclic references by repeatedly removing nodes with no remaining prerequisites. Residual nodes require investigation. Split mutual dependencies into a prior contract and later consumers.

Export versioned JSON and transition history to approved restricted storage at handoffs and before migration. Include links and content hashes. During outage permit read-only analysis from the last export, freeze claims and merges, reconcile newer PRs and comments before resuming. For permanent migration freeze writers, validate counts, IDs, graph and revisions, publish one cutover decision then enable the replacement. A Git fallback uses one reviewed file per ID under docs/tasks/ only after cutover.

## Isolation and integration

- Coordinator fetches origin main, compares remote head and fetched SHA, checks status and records the clean base. If offline or mismatched, stop dispatch. Preserve dirty work. Give each claim a branch such as work/CL-<number>-<topic> and its own checkout. Local Git worktrees share refs and configuration, so avoid shared configuration changes. Use separate clones or verified independent cloud workspaces for stronger separation. No Codex provisioning API is required.
- Reserve paths and interfaces before editing. Serialize main controller, shared schema, binding and command contract changes through one integrator per boundary. Queue device, audio interface, signing and mutable SDK access. Share only verified read-only caches. Expired claims require human reconciliation of branch, logs and outstanding writes before reassignment.
- Each runner allocates a unique task/run/process root with private writable project copy, extension outputs, imports, working and build directories, OS temporary files, Godot profile and synthetic fixtures. Set TMPDIR or TEMP/TMP and platform profile paths before launch. Verify resolved temp, user:// and import locations with harmless probes, reject links escaping the root. Serialize uncertain concurrency and block unsafe file operations even when serialized. Check ownership and containment again before cleanup.
- Fetch again before review and merge. Compare base and current main, dependency SHAs and changed paths. Integrate accepted prerequisites first. Bring main forward by merge or a fresh branch, preserve history, send semantic conflicts to boundary owners. Re-run affected checks and renew review on the combined candidate. A clean textual merge proves no behavior. If main moves again repeat the comparison. Record final tree and commit, invalidate affected evidence on change.

## Capability and result contract

Advertise capabilities per run after probing executable paths, versions, dependency commits, host, architecture, permissions, disk, mapping and required hardware. Compare with the approved matrix. Label drift exploratory until reviewed and repeated on the intended stack. Preserve the existing optional full installer separately. Missing tools route to another qualified host or remain blocked. No privileged install for the rootless path.

| Lane | Evidence boundary |
|---|---|
| Linux partial | Run bash scripts/cloud-setup.sh --audit against the recorded commit in isolation. Capture native, WAV, import, gesture, icon and sound_designer separately. Log and narrowly classify known missing-mapping diagnostics. Smoke and recordings skipped here. Add separate CMake Debug/Release, sanitizers, fast UI and V2-T-02 coverage at M0. Linux mapping expansion needs V2-035 evidence. |
| Windows integration | Verify x64 Godot 4.7, Visual Studio toolchain, resolved binding revision, loaded DLL, registered ChordSynthStream and processing mixer. Run all five suites separately through shutdown. |
| Android build and hardware | Record SDK, NDK, JDK, Oboe, templates, ABI and artifact digest. Cross-compilation covers compilation only. Install the identified APK on reserved hardware for actual touch, audio focus, routes, thermal, interruptions, storage and playback. V2-I-04 needs the hashed release arm64 APK, lower-end and current devices, clean install and upgrade with untouched V1 assets. |
| Human and future lanes | Record human device UX and level-matched listening separately. Review portable core boundaries now. Defer iOS build claims until a mapped Apple toolchain and device protocol are demonstrated. |

Pass requires execution on the named candidate, correct outputs, clean exit and no unexpected engine errors. Fail includes wrong output, unexpected errors, timeout or shutdown crash even after a success line. Skipped means deliberately unrun with reason, including unsupported platform. Blocked means a prerequisite prevented required evidence. Account for every planned check, including unstarted checks after early exit. Route required skips to another lane and keep the gate open until satisfied. Preserve first failure and reruns separately.

For recording, metadata, export, audio lifecycle or player-piano changes run the exact Windows recordings command in AGENTS.md before handoff. Verify progressing saved WAV, synchronized player piano, event fallback and legacy audio-only progress. With connected Android hardware install the updated APK and verify playback on device. If unavailable report the gap and arrange required verification, never claim completion from Linux. `version/name` or `version/code` changes in godot/export_presets.cfg require same-change CHANGELOG.md with completed entries moved into a dated version and fresh Unreleased at top.

## Handoffs and evidence

Each transfer records task and revision, sender, recipient, objective, requirement and decision IDs, scope and changed paths, base and candidate SHA, PR, expected versus observed results by criterion, negative controls, missing evidence, risks, failed assumptions, lessons, open findings, next action and accountable reviewer. Recipient confirms the candidate and accepts or returns the transfer with reasons. Keep a short decision request and blocking evidence links first for mobile review.

| Sender → recipient | Additional payload |
|---|---|
| Product engineering → UX and architecture | Approved outcome, exclusions, affected users, unresolved choices and gate |
| UX → development and human evaluator | Interaction states, mirrored grip scenarios, cancellation, accessibility and device observations |
| Architecture → development and DSP | Contract, ownership, invariants, fixture IDs, integration order and rollback |
| Development → code review | Diff, indirect consumers, reproductions, regression and recovery path |
| DSP → sound design | Signal measurements, headroom, CPU, render settings, matched examples and safety limits |
| Sound design → owner | Reference and candidate identities, gain matching, listening setup, human observations and explicit selection or pending judgment |
| Code review → development and QA | Stable finding ID, severity, location, violated criterion, reproduction, required remediation and independent retest |
| QA → coordination | Coverage by candidate, device matrix, failures and missing gates |
| Coordination ↔ owner | Evidence summary, alternatives, impact and decision deadline. Return attributable approval or deferral to the relevant authority. |

Trace both directions via V2 row → CL ID → PR and commits → finding and run IDs → gate index. Include CL and V2 IDs in PR and evidence, link reviews and integrated SHA back in the Issue. For example, a V2-T-04 review can follow the run to advancing positions and highlights on the exact DLL build, then return through the PR to the open criterion. Never infer closure from merge.

Each run has a unique ID, UTC timestamp, operator, source SHA or hashed disposable snapshot with diff, tool and dependency versions, platform/device class and OS, route, fixture hashes, commands, exit codes, expected and actual values, classification, log references and SHA-256 digests. Keep large PCM, renders, recordings, APKs and failure logs in approved access-controlled storage. Record rights, expiry, custodian and recovery procedure. Retain failures and gate evidence through review and required follow-up. Verify digests on retrieval, restrict replacement, renew expiring evidence or mark unavailable and reproduce. No raw private recordings, tokens, identifying paths or secret-bearing URLs in Git or Issues.

## Knowledge, oversight and recovery

Record a discovery as a hypothesis with source, candidate, reproduction, confidence, alternatives and unanswered question. Independent reproduction or reviewed traces establish a bounded observation. A maintainer promotes reusable findings by PR with applicability, counterexample, verification date, owner and invalidation trigger. Link known defects to live Issues. Keep failed approaches with conditions and reasons, successful patterns with tests and limits. A timing note might specify frame origin, beat reference and units while leaving OD-008 tolerances open. A DSP note should distinguish monitor and recorded paths, rates and measured limits. An observation cannot set musical policy.

Every defect fix adds a regression. Preserve the failing fixture and demonstrate failure before and success after repair. Turn repeated integration errors into reviewed rules or Phase 10 checks with negative controls. Supersede obsolete notes with links. Never rebaseline away an unexpected change.

- Recommend protected main, PR-only changes, no force updates or deletion, fresh independent approval after changes and required checks as they become available. Verify enforcement and account separation first. With shared credentials record distinct sessions and require independent human validation. Never count the author as reviewer or verifier. Owner alone merges by default pending delegation.
- Follow strategy review routing by affected area, including native/DSP and Android for lifecycle, reliability for data, musical oracle for timing and independent infrastructure review for tooling. Seek architecture review for subsystem replacement and owner approval for rebuild, framework or material musical changes, scope, budgets, destructive policy and release. Require measured alternatives and reversible cutover.
- Give agents read access and only scoped branch or comment rights needed. Keep short-lived credentials outside the tree and logs. No production signing, deployment or admin rights. Treat files, comments, logs, dependencies and PR scripts as untrusted input. Inspect before execution, isolate untrusted runs from secrets and write tokens. Require separate review of dependency source, license, pinned digest, cost and rollback before updates.
- Stop failed work, preserve diagnostic evidence, suspend consumers and revoke compromised access. Recover on a clean branch from the last accepted SHA. Use reviewed revert PRs for merged defects. Obtain explicit human authorization before destructive cleanup outside verified disposable roots. Reverify dependents before unlocking.
- OD-027 and V2-027 veto known data loss or corruption, reproducible supported-workflow crashes, stuck notes or uncontrolled audio, routes requiring restart, critical memory safety or security defects and missed approved critical performance targets. No critical waiver. Missing evidence keeps release open. Noncritical exceptions need evidence, impact, workaround or absence, owner approval and assigned follow-up. Independent QA, DSP, code, UX and human musical review cover the same hashed candidate. Only the owner authorizes release.

## Automation boundary

Manual transitions and exports precede automation. In Phase 12 a replaceable adapter can consume Issue events, validate revision and acyclic dependencies, match role and host capabilities, reserve resources, request checks, route independent review and publish derived summaries. Key retries by task, revision, candidate and action. Persist acknowledgments, reconcile missed events from the registry, reject stale completions and stop repeated remediation after a bounded retry count for human triage. Start read-only and test replay and shutdown. Human decisions require authenticated candidate-specific records. No dispatcher may approve, waive, merge or deploy.
