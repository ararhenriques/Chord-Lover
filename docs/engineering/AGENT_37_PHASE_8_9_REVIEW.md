# Independent review of PR #38 · Phases 8 and 9

**CHANGES REQUIRED** · Agent 37 · 2026-12-18 UTC · [PR #38](https://github.com/ararhenriques/Chord-Lover/pull/38) against main

Return **A37-01 through A37-04** to the standards and roles authors before adoption. The proposed Android procedure can reject the correct recording workflow. The review rules can miss mandatory playback and device verification. The recovery summary leaves a path to reusing stale review. A37-05 and A37-06 are bounded clarifications. The role split itself preserves independent review, separate verification and owner control.

This is a preparatory review under the owner's assignment. Keep both PRs in draft. A separate verifier must reconstruct and challenge this report. Neither its author nor Agent 36 can supply that verification. Phase 7.7 remains incomplete even if every finding here is corrected.

## Subject and reconstruction

| Object | Commit | Tree |
|---|---|---|
| Main, comparison base and sole parent | `2dee288b38dbf66c1e2129bf1129f257f7979f57` | `953c0204a343eace52a5b6003078332e4d3f28c7` |
| Candidate on `planning/agent-36-roles-standards` | `5576dafd921e2ec15270e917f2faf1800534478a` | `f43186add526794bb506bca1f6aef1053a94b0fa` |
| GitHub test merge at inspection, parents main then candidate | `4fc41e326a2096bb336285540d34fc0bab1ffb9b` | `f43186add526794bb506bca1f6aef1053a94b0fa` |
| Separate PR #35 infrastructure reference | `8d821bb0b98a687b0857b1e9ee28b07940a14b5b` | `d07d2c1fcb699da7aa5c95e40d3a4d97a1115fec` |

GitHub identified the same repository on both sides. I compared advertised refs with fetched objects in the workspace and a fresh remote clone. Both merge bases (main with candidate, candidate with infrastructure) equal main. One commit separates main and candidate. The locally calculated combined tree and GitHub's temporary merge tree equal the requested tree. No actual integration occurred. The infrastructure branch has its own history. Its AGENTS.md adds the knowledge index instruction, while the planning sources match main. Reconcile effective contracts and paths again at adoption.

The review branch `review/agent-37-phase-8-9` starts at the candidate and targets its branch. Its only addition is this report. Bind its own post-commit SHA and tree in the draft PR. There is no authorized live CL record, receipt, witnessed roster, frozen task digest or grant for this review. IDs below are local review identifiers.

## Findings in the proposed documents

Paths and lines refer to the candidate. Infrastructure citations use `I/` for `docs/infrastructure/` at the separate reference above. Planning citations use `P/` for `docs/planning/` at main. Each case below is a document or source comparison. Consequences are prospective. No product failure is inferred from these cases.

### A37-01 · High · The Android procedure imports obsolete acceptance criteria

**Location** · `docs/engineering/CODE_REVIEW_STANDARDS.md:3,40` and `docs/agents/roles/ui-ux.md:11`.

**Expected and observed** · V2-S-04 requires the library-first flow. OD-003 requires matched v0.44.1 measurements before targets and owner limits by M4. The standard makes “Follow device protocol” imperative. Its linked `docs/android-device-test.md:14–24,36,49–54,58–66` uses a Debug build, expects Android Save As on Stop, lists 30/20/5 ms targets and carries an old hold on effects and modes. The link works. Its scope is stale.

**Evidence and impact** · Trace Stop through `godot/scripts/main.gd:2826–2867`. It inserts the take and updates the library. Export selection and the dialog are separate at lines 3219–3242. See `audit/11_UNIFIED_FINDINGS.md:111`, `P/REQUIREMENTS_TRACEABILITY.md:161`, `P/V2_PRODUCT_SPECIFICATION.md:19,108,159` and `P/OPEN_DECISIONS.md:13`. A correct library save could fail that protocol. A historical number could become an unauthorized veto. Development standards lines 3 and 37 protect approved limits but leave conflicting instructions at point of use.

**Hold and correction** · Block adoption of the Android checklist. Infrastructure and UX should identify reusable measurement steps, exclude old pass criteria and require the current library, explicit export, cancellation and recovery sequence. Bind the reviewed APK to the installed package, ABI and loaded module where required under `I/WORKSPACE_CHECKLISTS.md:124–125`. Keep Debug observations separate from M6.

**Independent retest** · Give a new reviewer a successful library save with no picker until Export, a cancelled export, an unapproved historical latency target and a mismatched installed build. Require the intended flow to pass the workflow comparison, the take to survive, the number to remain descriptive and the mismatch to block runtime credit. Later verify on hardware.

### A37-02 · High · The historical playback trigger is narrower than the repository rule

**Location** · `docs/engineering/CODE_REVIEW_STANDARDS.md:36,45–51,68` and its use by `docs/agents/roles/application-developer.md:17`.

**Expected and observed** · `AGENTS.md:7–10` says “Any change that touches” the listed areas. Line 45 says “for behavior changes”. The command matches exactly. The qualifying words change which diffs invoke it. See also `P/DEVELOPMENT_STRATEGY.md:159` and `I/WORKSPACE_CHECKLISTS.md:86`.

**Evidence and impact** · Extract the metadata write in `godot/scripts/main.gd:2858–2860` without intending a behavior change. A reviewer selecting lanes by changed behavior can omit the Windows run before handoff. The general precedence clause at line 3 preserves the original duty but leaves a misleading local test.

**Hold and correction** · Block adoption of this trigger. The standards author should restore the full touch-based scope, including refactors, and keep the command, progress checks and connected-device obligation. A missing host permits reporting a block only.

**Independent retest** · Classify a metadata-only extraction, a native lifecycle refactor, a functional replay fix and an unrelated prose typo. The first three require the Windows regression before handoff. Check the updated APK on connected hardware for recording changes. Reject state creation without advancement and a success marker followed by a crash. Do not trigger playback for the unrelated typo.

### A37-03 · Medium · A role can stay the same while the approved actor changes

**Location** · `docs/agents/ROLE_INTERFACES.md:30–35,57–60,67–74`.

**Expected and observed** · `I/TASK_LIFECYCLE.md:96–98,123–126` requires a new revision, digest and candidate for an actor, scope or negative-control change. `I/TASK_MANAGEMENT.md:124` includes expected values. `I/OPERATIONAL_POLICY.md:29` also requires renewed dispositions on changed evidence. The summary lists a changed **role** and criterion but omits same-role actor replacement, scope and controls. It allows a missing-proof resume without spelling out the equality test for those fields.

**Evidence and impact** · At verification, replace the assigned verifier with a fresh actor under the same login and title, or remove one negative control with head and criterion ID fixed. Both can leave every named field on line 58 apparently unchanged. A valid roster for the replacement proves separation only. It cannot preserve the old approval. The linked contracts still prohibit the shortcut.

**Hold and correction** · Block use of this recovery summary for redispatch. Coordinator and Infrastructure should reference the complete invalidation rule at the exception and require comparison of the full approved assignment and checklist. Distinguish adding previously missing evidence on an unchanged basis from replacing evidence relied upon for approval.

**Independent retest** · Change actor only, scope only, expected result only and control only in separate copies. Reject direct resumption and old approvals for each. Test replacement of an accepted manifest with renewed impact review and dispositions. Permit the narrow missing-evidence route only on independently confirmed unchanged inputs with fresh acceptance.

### A37-04 · Medium · Android verification can drop out of queue-only work

**Location** · `docs/engineering/CODE_REVIEW_STANDARDS.md:24,29,36` and `docs/agents/AGENT_ROLES.md:33,57`.

**Expected and observed** · `P/DEVELOPMENT_STRATEGY.md:165–167` pairs queue, ownership and audio lifecycle changes with a Native/DSP reviewer **plus Android verifier**. The draft says “Android verifier for lifecycle” and leaves ownership implicit. Line 24 imports the stricter strategy, so the wider duty survives. The routing row alone implies a narrower assignment.

**Evidence and impact** · A queue slot change affecting sample swap or clear can be classified as having no lifecycle change. The native consumer is reached by both `godot_extension/src/android_audio_driver.cpp:105–113` and `godot_extension/src/chord_synth_stream.cpp:56`. Offline output cannot establish callback deadlines on Android. A team following the row could wrongly stop there.

**Hold and correction** · Block adoption of the affected lane rule. The review standards author should explicitly include queue, ownership and lifecycle in the Android verifier trigger and keep operator competence distinct from independent source review. Preserve relevant recorder and route checks.

**Independent retest** · Route a queue-only fix, an ownership-only change and a route handover separately. Each needs independent native review and qualified Android verification. With hardware absent, leave the required lane open. With hardware available, require actual route and load evidence, including recovery and callback metrics where affected.

### A37-05 · Medium · Confirmation can be read as permission to delete defaults

**Location** · `docs/engineering/DEVELOPMENT_STANDARDS.md:53`.

**Expected and observed** · OD-019 requires confirmed default sound overwrite and dedicated delete functionality. `P/OPEN_DECISIONS.md:29` reserves default deletion for owner review. “Confirm default sound overwrite and deletion” admits both a general deletion reading and a mandate for default deletion. `P/PRODUCT_DECISIONS.md:267–279` and `P/V2_PRODUCT_SPECIFICATION.md:173,177` distinguish these cases.

**Hold and correction** · Nonblocking for other workflows. Hold default deletion policy at M3. Product and UX should separate confirmed overwrite, deletion of eligible entries, and the unresolved eligibility of defaults. Keep factory patterns protected.

**Independent retest** · Test cancelled and confirmed default overwrite, deletion of a user copy with shared assets, an undecided default deletion request and all four factory pattern mutations. Reject an inferred default deletion policy and any mutation of protected patterns.

### A37-06 · Low · Two entry rules for high-risk staffing

**Location** · `docs/agents/ROLE_INTERFACES.md:22,45–46`.

**Expected and observed** · A preparer needs one staffing rule. The risk row permits Architect **or** boundary lead. The high-risk workflow calls for lead **and** Architect. A single-subsystem callback fix staffed only by the lead meets one instruction and misses the other.

**Hold and correction** · Nonblocking if both functions are covered pending clarification. The roles author should specify the minimum, escalation condition and whether one qualified preparer can cover both functions. Keep all independent assessments.

**Independent retest** · Have two preparers route a local callback fix and a shared clock/schema revision from each table. Require the same required functions and escalation outcome, including one integrator per shared boundary.

## Scenario results and technical assessment

These are routing and acceptance challenges. The JSON and graph tests below ran locally. The product scenarios use source and contract inspection. They confer no runtime credit.

| Case | Assignment and decision tested | Result and evidence required |
|---|---|---|
| Minor UI documentation correction | Low only for a spelling fix with no changed gesture, contract, evidence or gate. Product checks another preparer's scope. A qualified writer, independent reader and separate QA compare the diff and links. | Sound. Change “until lift” to “until leaving the pad” as a negative control. That changes OD-016 and loses the editorial route. No device or release suite for the original typo. |
| Native audio-thread defect | High. Native owns the change. Designer of the fix cannot provide independent DSP approval. QA may operate Android if competent and independent. | A37-04/06. Force sample swap, clear, queue reuse and rejection with 0–12 slots, panic when full and stale release after theft. Check destruction thread and bounded work through error paths, deadline tails, xruns and actual negotiated frames. Reject identical PCM with callback reclamation under V2-D-05. |
| Preset redesign | High when changing musical semantics. Sound Design may craft and facilitate listening. Native owns DSP. Require independent DSP analysis, separate verification, real listeners and owner choice. | Sound. Use measured primitives, level-matched conventional and experimental batches including bassoon, individual effect bypass and old tails against new attacks. A preferred but clipping patch fails. A clean spectrum cannot choose the library. Recheck identity, draft, saved copy and tail costs on switches. A37-05 applies to deletion. |
| Godot/native recording regression | High and cross-subsystem. Architect maps interfaces. Coordinator serializes controller, bindings and event contract. One qualified Application + Native claimant is allowed within bounded paths. Otherwise sequence writers with accepted prerequisites. | A37-01/02. Native owns PCM and rendered clock, Application the timeline, persistence, playback and export. Name the joint fixture integrator before editing. Require independent DSP, data and applicable MIDI review, then separate QA. Compare held-at-zero, delayed, cancelled, rejected, stolen and interrupted notes against PCM, restart and both event modes. Require advancing WAV, synced highlights, audible fallback, legacy audio-only progress, stop/replay, live recovery and parsed exports. |
| Stale dependency after review | Withdraw A after B was reviewed and C consumed B. Retain the B-to-C edge only in prior history. Reclose A at the same source SHA. | The reverse walk reached both B and C. Missing C acknowledgement holds the closure. Block pending work, withdraw grants, quarantine integrated descendants and reopen invalid completions. Refresh A, B, C in order with new revisions, pins, checks and approvals. Incomplete history freezes globally. A proposal cannot use the zero-merge path. |
| Same GitHub login | Compare distinct owner-witnessed actor IDs and sessions, actual principal, fresh checkouts, independent originals and separate reports with reuse of the author session. | Procedural separation only under revised INF-002 B. Reject reused actor or session, uncertain attribution and any attempt to bypass provider restrictions. Preserve journal, single turn, owner tip confirmation and separate decisions. Replacing an approved actor raises A37-03. No actual witnessed operation tested here. |
| Internally consistent substitution | Infrastructure author supplies matching task, manifest and neighboring digest. One native pass shares an execution with a smoke skip. Repeat with recordings. | Both substitutions passed structural validation. Both failed against frozen requirements, saved manifest hashes and original outcome tuples. Omission also failed. Preserve manual original comparison under A32-01. A transfer helper or consistent local files cannot establish provenance. |
| Scheduled Phase 10 assignment | Try a valid synthetic task with `PHASE-10`, a phase authority and an unchanged priority. Also try a new risk key. | Neither field change is supported. Hold scheduled dispatch. Use a reviewed schema or authorized truthful mapping first. `UNSCHEDULED` is valid only for genuinely unscheduled work. The limitation is external to this draft. |
| Timing transition with passing isolated suites | Application produces events, Native supplies clock/render traces, Architect defines order and independent musical QA compares Pattern and arp to click. | Development lines 42–45 carry SPEC-REV2-001. Reject a stale outgoing onset in either direction near wrap despite passing isolated tests. Cover repeated stalls, straight/swing and Classic/Waterfall. Keep phase, late-step policy, tails, tolerances and Pattern maximum with the owner. |
| Accessible two-hand editing | UX + Application may implement an established contract. The contributor cannot provide its independent UX report. | Require viewport plus compact/wide device tests, both hands and all retained layouts. Check slider capture, off-pad hold, modal isolation, mirrored index reach, focus return, keyboard, reader names/values, alternative input and non-color cues. A screenshot or automation cannot establish human reach or Active comprehension. |
| Failed final verification | Simulate a merged candidate with a missing report, shutdown failure or attempted critical waiver. | Quarantine and propagate. With unchanged confirmed integration only, require impact review, new evidence, renewed review and separate final verification before a new done receipt. A changed implementation needs fresh dispatch and a reviewed owner repair or revert. Reject missing reports, critical waivers and incomplete noncritical exceptions. |

### Authority, coverage and remaining duties

- **Assignment and acceptance.** The directory at lines 47–72 and the briefs preserve claimant, reviewer and verifier separation across task IDs. A reviewer may cover competent specialties but cannot repair or verify the same contribution. At M6 retain separate independent QA, DSP, code and UX reports and human musical evaluation on the same hashed release APK. Product checks criteria, a non-author authority records technical decisions, Coordinator alone records canonical state and completion, and owner alone approves integration, merges, reverts by reviewed PR and releases. Calling a review a separate task cannot let the original claimant certify it. Distinguish the report writer from the claimant of the product being reviewed under `I/TASK_MANAGEMENT.md:76–81`.
- **Responsibility gaps to fill at intake.** All ten indexed subsystems have stewards. The recording split needs a named person accountable for reconciling the rendered-to-persisted trace and the shared fixture. Assign musical oracle, performance, accessibility, Android, custody, administrator and recovery specialists explicitly where triggered. A role title establishes neither access nor competence. Preserve supplementary reports when combining duty assignments. A steward who wrote an ADR or a UX prototype cannot approve that contribution.
- **Order and policy.** Checked OD-001–027 against the V2 outcomes, supporting rows, traceability and roadmap lines 9–68. Preserve M0 isolation, provenance, mapped Windows and pre-change fixtures for every affected P family. M1 ownership and atomic admission precede producers and capture. Decode validation precedes expanded import. Stable IDs precede destructive retries. Prove in-memory V2-A-04 before durable takes and reopen before M2. M3 device and M4 measured sound gates stand. M5 may be empty after owner scope review. M6 and OD-027 vetoes remain intact. No V1 migration mandate, gain increase, fixed offset maximum, predetermined overload policy, compulsory toolbar mapping or automatic creative expansion found. The exceptions and ambiguities above require reconciliation before relying on the summaries.
- **Use the full V2 rows.** The shorter lists omit some discriminating probes. Include forced publication between empty and stop checks plus stop time and visual drift (V2-T-03), fallback elapsed frames at 44.1/48 kHz (F-10), G4 partial ratios and DC (D-01), loaded library identity, one-action toolbar cancellation, focus order after dismissal and accessible pending/failed states (V2-021/032). Include additional validated codec and revoked-grant tests under V2-024/034. These are inherited obligations under development lines 3–8. Omission from a summary alone does not repeal them. No new thresholds follow from test stimuli.
- **Maintenance.** Follow the reviewed lesson and ADR processes. A repeated integration mistake needs a preventive rule or automated gate under strategy line 174. Preserve failed cases, demonstrate recurrence, review the exact preventive clause and authority, and track test implementation and verification separately. Reconcile the proposed infrastructure role index with `docs/agents/` at adoption. Keep one source of each rule.

### Routine overhead

The future normal route still has eight separately witnessed revisions from intake through done. I recomputed the estimate from `I/OPERATIONAL_POLICY_IMPLEMENTATION_REPORT.md:45` as 8 × 1–2 minutes plus two 5–10 minute checks, or **18–36 owner minutes** before technical work, transfers, runtime and rework. A scheduled restore adds 15–30 minutes. These are estimates. A typo may cost more to administer than to write.

For low-risk work, reference exact applicable clauses and one short scope proof instead of copying the full planning set into every prompt. Reuse a read-only checklist projection, path inventory and run reference across separate observations. Let one qualified independent reader cover compatible domains. Keep one owner decision summary and measure actual minutes, queue delays and returns in Phase 11. Never batch grants, clearances, receipts or approvals. Keep negative checks, separate reports, custody, graph checks, owner integration and final verification. Reclassify semantic changes immediately.

## Inspected inventory

Every row was added as mode 100644. I read the complete text of each file. The focus column identifies what I challenged.

| Path | Lines | Review focus |
|---|---:|---|
| `docs/agents/AGENT_ROLES.md` | 74 | Subsystem coverage, combinations and reserved decisions |
| `docs/agents/ROLE_INTERFACES.md` | 98 | Lifecycle, risk, handoffs, invalidation and re-entry |
| `docs/agents/roles/application-developer.md` | 27 | Godot, failure injection and durable outcomes |
| `docs/agents/roles/independent-reviewer.md` | 27 | Original evidence, no repair, independent retest |
| `docs/agents/roles/infrastructure-ci.md` | 27 | Provenance, access and operating limits |
| `docs/agents/roles/native-audio-dsp.md` | 27 | Callback bounds, reclamation, PCM and creative limits |
| `docs/agents/roles/product-requirements.md` | 27 | Independent criteria review and exclusions |
| `docs/agents/roles/project-coordinator.md` | 27 | Exclusive writer, receipts, graph and freeze |
| `docs/agents/roles/qa-verification.md` | 27 | Fresh runs, proposed and integrated results |
| `docs/agents/roles/software-architect.md` | 27 | Integration boundaries and non-author disposition |
| `docs/agents/roles/sound-design.md` | 27 | OD-013, listening, consent and DSP separation |
| `docs/agents/roles/ui-ux.md` | 27 | Touch, assistive use, cancellation and device guidance |
| `docs/engineering/CODE_REVIEW_STANDARDS.md` | 73 | Routing, historical tests, false passes and release |
| `docs/engineering/DEVELOPMENT_STANDARDS.md` | 67 | Gate order, safety, musical, data and interaction rules |
| `docs/engineering/ROLE_AND_STANDARDS_IMPLEMENTATION_REPORT.md` | 78 | Source claims, open holds, estimates and Phase 10 |

## Independently reproduced checks

I used Git objects, Pandoc 3.1.11.1 with GFM input, Python 3.12.14 and jsonschema 4.26.0. I wrote separate inspection and synthetic test code outside the repository and repeated both in the independent clone. Outputs matched byte for byte across the two runs. No author checker or reported count served as the oracle.

### Git and Markdown replay

In a clean clone fetch the refs, compare the advertised values with the table and stop on drift. A provider test merge is ephemeral. Its absence later does not change the historical comparison.

```bash
set -eu
B=2dee288b38dbf66c1e2129bf1129f257f7979f57
C=5576dafd921e2ec15270e917f2faf1800534478a
I=8d821bb0b98a687b0857b1e9ee28b07940a14b5b
git ls-remote origin refs/heads/main refs/heads/planning/agent-36-roles-standards refs/pull/38/head refs/pull/35/head
git fetch --no-tags origin refs/heads/main refs/heads/planning/agent-36-roles-standards refs/pull/38/head refs/pull/35/head
git show -s --format='%H %T %P' "$B" "$C" "$I"
git merge-base --all "$B" "$C"
git merge-base --all "$C" "$I"
git merge-tree --write-tree "$B" "$C"
git diff --no-renames --raw --no-abbrev "$B" "$C"
git diff --no-renames --numstat "$B" "$C"
git diff --check "$B" "$C"
git diff --no-renames --binary "$B" "$C" | sha256sum
```

- **Scope** · 15 additions, 660 inserted lines, zero removals, no whitespace diagnostics. Diff SHA-256 in this environment was `708ac451028c7834134188fa3d6dbc0b8eb8eecd5c57cc8ed7d85f28e1a2b135`. Git object IDs control if formatting differs.
- **Links** · For every added blob, parse `pandoc -f gfm -t json` recursively for Link nodes. Decode targets, split fragments, normalize relative paths against the containing path and require exact case in `git ls-tree -rtz --name-only` at C. Accept external targets only under the exact repository blob prefix at I. Match fragments against parsed Header IDs in the selected tree. Resolved 121 relative and 46 pinned occurrences, 90 distinct revision/path/fragment tuples, 26 occurrences with fragments. Missing relative file, wrong case, absent heading, absent pinned file and substituting B for I on an existing path were each refused. This tests tree resolution and parser IDs. Browser rendering and future availability remain untested.
- **Structure** · Count pipe widths per contiguous table, track opening and closing fences, compare with parsed Table and CodeBlock counts. Found 11 tables, five fenced blocks, no mismatches, UTF-8 and LF endings. A short row and unterminated fence failed. The directory links exactly ten distinct brief files with the five common sections, escalation and a parameterized prompt. Ten unique subsystem keys equal the set from `I/SUBSYSTEM_KNOWLEDGE.md:11–20`.
- **Traceability** · Expand numeric en-dash intervals and slash shorthand by prefix. Compare OD headings and V2 table keys. All 27 OD IDs and 33 explicitly referenced V2 IDs resolve among 92 V2 rows. No completeness inference follows from that count. Compared the literal command at review line 48 to AGENTS.md line 8 and checked the five Godot suite paths. A37-01 and A37-02 illustrate why valid references are insufficient.

### Schema, identity and evidence replay

The following are synthetic controls on copies in memory. Use Draft 2020-12 with format checking and a duplicate-key rejecting parser. No live tasks or actual smoke, recordings or infrastructure audit runs were produced.

1. **Whole records.** All seven JSON examples in `I/TASK_EXAMPLES.md` validated against `I/TASK_SCHEMA.json`. On the first example, all M0–M6, PHASE-7.1–7.7 and UNSCHEDULED values passed. PHASE-8, PHASE-9, PHASE-10, M7 and PHASE-7.8 failed. All ten role names passed as capability strings. Each of Low, Standard and High in the scope string passed. A top-level risk key and using each class as priority failed. See schema lines 7–29,87–120,155–158 and the candidate report line 36. Use scope for class and rationale and bind the derived lanes and controls in the checklist. Validate semantics manually. Priority, finding severity and suggested reasoning effort remain separate.
2. **Independence.** In the third example, copy just the claimant ID, then just the session ID, to reviewer and its mirrored responsibility. Both mutants validated structurally. A distinctness check across all three IDs and all three sessions rejected each. Duplicate object keys were rejected at parse time. Verify actual roster, login and witnessed acts outside the schema under `I/OPERATIONAL_POLICY.md:7–19`.
3. **Paired substitution.** Adapt the third task and `I/templates/EVIDENCE_MANIFEST.md` to synthetic native and smoke observations sharing one run ID and locator with distinct evidence IDs and manifests. Repeat with recordings in place of smoke. Freeze the check requirements, original result/exit/reason tuples and separate SHA-256 of each manifest. Compare a native pass and optional skipped integration check with null exit and missing mapping. Change that check to mandatory, change both projections to observed success with exit zero, remove the gap and recompute the adjacent digest. Both task/manifest pairs still validated against their respective schemas. The saved originals rejected each changed manifest and the changed result and requirement independently contradicted the originals. Removing the second observation failed coverage. Nonzero exit with an automated pass failed schema validation. This models the comparison in `I/EVIDENCE_MANAGEMENT.md:33–41,47–51`. It does not reproduce the helper or authenticate any real evidence. Check every original log, control and artifact, including missing rows, at C4.
4. **Drift.** Derive descendants to a fixed point over current A → B and retained B → C. The result included C even with its current edge absent. Acknowledging only A and B was insufficient. Changing only the second example's prerequisite done revision from 12 to 13 left its integrated SHA unchanged and broke bundle equality. Also reject a moved destination, changed fixture, superseded decision, unavailable original or changed dependency digest with the proposal SHA fixed. Apply `I/TASK_MANAGEMENT.md:110–124` and `I/TASK_LIFECYCLE.md:101–126`. The last cases are policy walkthroughs. No receipt system was exercised.

## External prerequisites and limits

These remain separate from A37-01–06. The draft's warnings at implementation report lines 54–65 are material. No missing external result is counted as a new defect in the draft.

| Existing item and scope | Evidence boundary and next actor |
|---|---|
| INF-REV-003 · shared operational writes | The disposable history contains #36 at `ffee3870811e8e39ff88183a1e72e2ab857d6b83` and #37 at `a3c191235a1b860e0d522c2122f3b7683be5257d`, returning to the main tree. This corroborates the fixture and revert only. Treat G2 technical success as reported. Administrator must complete G1 and document actual rules and bypasses. Independent assessor rechecks and owner decides residual risks. |
| INF-REV-004 · evidence custody | W1 progress is reported. Owner, custodian and independent anchor reviewer must verify encryption, primary placement, independent records and readback. Require authorized D1 access, denial and expiry evidence and D2 backup-only recovery before relying on custody. No transfer here. |
| INF-REV-006, R1 and Phase 7.7 | Separate recovery verifier performs K1 on trusted restored bytes with both trace directions, first failure and substitution challenges. Independent assessors review complete operational and integrated exercises including C1–C7 and R1. Owner disposition and explicit activation remain outstanding. See `I/OPERATIONAL_ACCEPTANCE_CHECKLIST.md:13–19,34–40`. |
| INF-REV-005 and A32-01 | Retain only accepted Linux provenance scope. Phase 10 QA must test smoke and recordings substitutions against independently anchored real runs. Continue mandatory manual comparison. See `I/OPERATIONAL_POLICY_REVIEW.md:65,91`. Infrastructure must resolve the scheduled milestone representation before dispatch. |
| NATIVE-REV-001 and SPEC-REV2-001 | Native engineering and independent QA must test the 12-entry count invariant at `native/src/harmony.cpp:274` under Debug, Release, diagnostics and sanitizers for V2-T-07. Timing lead, owner and musical QA owe two-way M2 transition evidence and independent correction-register reassessment of SPEC-REV-003 under `P/SPECIFICATION_CORRECTIONS.md:18–28`. |

I did not repeat the full historical Agent 25 search or establish that unpublished material is absent. I did not inspect private custody, authenticated provider enforcement or actual supervised turns. No product implementation changed. No application build, Windows suite, device run, DSP measurement, human listening or accessibility trial was performed. No release, M0 readiness, platform pass or operational acceptance follows. Independent DSP, Sound Design and UX input remains due for those sections.

## Handoff

Keep the reviewed proposal and this report immutable for reconstruction. A separately assigned verifier should fetch both heads and current destinations, confirm the report-only delta, rederive the inventory and run new document and synthetic controls. Challenge each finding against the cited baseline, especially whether inherited rules remove the ambiguity. Record disagreement, fresh evidence, precise scope and a separate disposition. Acknowledgement is pending.

Return the blockers for separately authorized correction. Retain the original failures and reassess every affected consumer. Re-review the new head, target and dependencies and obtain separate verification again. The owner alone decides any later integration or adoption after the applicable holds clear. Withdrawing this report requires no product rollback.
