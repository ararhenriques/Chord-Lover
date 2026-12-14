# Phase 7.1 independent infrastructure review

**CHANGES REQUIRED.** Keep the provisional hybrid design. Before approving it, define how a reader recognizes an authorized assignment and how completion survives changes to prerequisites. Both are cross-stage contracts. The remaining findings have narrower deadlines. No live capability or product gate is certified.

## Reviewed baseline and method

Reviewed [PR #13](https://github.com/ararhenriques/Chord-Lover/pull/13) in ararhenriques/Chord-Lover. GitHub reported base main at `7f7aa483ff8c46e202ce0271b4da6070b1be8307` and head planning/agent-13-infrastructure-architecture at `6b76fe26b153a63b7d19c15be5b4f0b646a8ca11`. The expected `7546d317d1bcf31de0d3cd8287dac47e3dbf1a45` is its parent. The additional commit records provisional owner selections. The cached origin/main advanced from 2d90d58 on fetch. The fetched base is the merge base. Remote branch and pull ref agreed. Detached at the actual head, confirmed empty porcelain status and created review/agent-14-infrastructure there.

Reproduce from the repository root in a clean clone. The fixed pair preserves this review if live refs move.

```sh
git fetch origin '+refs/heads/*:refs/remotes/origin/*'
git ls-remote origin refs/heads/main refs/heads/planning/agent-13-infrastructure-architecture refs/pull/13/head
b=7f7aa483ff8c46e202ce0271b4da6070b1be8307
h=6b76fe26b153a63b7d19c15be5b4f0b646a8ca11
git merge-base "$b" "$h"
git log --format='%H %s' "$b..$h"
git diff --name-status "$b...$h"
git diff --check "$b...$h"
git grep -nE 'temp_directory_path|remove_absolute|git archive|rm -rf|GIT_TAG|OUTPUT_DIRECTORY' "$h" -- native/tests godot/tests scripts CMakeLists.txt godot_extension
```

Only four infrastructure documents were added. References below use their head line numbers under docs/infrastructure, with A for INFRASTRUCTURE_ARCHITECTURE.md, S for INFRASTRUCTURE_ASSESSMENT.md, P for INFRASTRUCTURE_IMPLEMENTATION_PLAN.md and D for INFRASTRUCTURE_OPEN_DECISIONS.md. Compared them to root AGENTS.md, planning authorities, audit 06 QA-05, build inputs and tests. Walked failure paths and enumerated write orders locally. No live Issue edits, permission probes, builds, hardware runs or storage restores. High findings can invalidate assignments, gates or irreplaceable evidence. Medium findings weaken reproducibility or coverage. Acceptance tests below are proposed controls.

## Findings and severity

### INF-REV-001 · High · Blocks architecture approval

**A 55–70, Live task contract, P 13, D 7–8.** The Issue block is authoritative and unauthorized edits trigger a freeze, but no reader check establishes who authorized the current contents. An editor can replace the claimant after verification and increment revision, or change paths without changing revision. A fresh worker sees plausible JSON. Even honest outgoing and incoming coordinators can both succeed during handover.

Enumerated all 20 interleavings of two ordered triples. Reproduce by choosing three of six positions for A and giving B the rest. For each actor read revision and timestamp expecting the initial pair, write its own claim at revision 9 over revision 8 unconditionally, then compare the stored block to its own. Abort on stale read. ABAABB, ABBBAA, BAAABB and BABBAA all allow two successes. In ABAABB both read, A writes and verifies, then B writes and verifies. A later history check cannot prevent double execution.

**Correction and proof.** Coordination must serialize grant issuance, including coordinator rotation. For manual use keep one active coordinator session, drain outstanding writes on transfer and require an authenticated coordinator receipt covering Issue ID, revision, full payload digest and current writer term. Validate against the latest authorized transition before starting, resuming or merging. A receipt attests the Issue and cannot independently redefine scope. Freeze on gaps, mismatches or unverifiable identity. Recover from verified history and export with a higher revision and explicit withdrawal of old grants. Replay the four schedules, a same-revision edit, an unauthorized increment and a late old-session write. At most one worker may proceed, with zero on ambiguity. Revision checks alone cannot meet P 13. Before concurrent dispatch use a genuinely serialized grant service or conditional transaction. Retain INF-001 C if identity and serialization are demonstrable. Return any service or authority change to the owner.

### INF-REV-002 · High · Blocks architecture approval

**A 61–68, 77, 90, 110–112, Live task contract and Isolation and integration, P 13–15.** Dependency IDs and SHA comparison miss changes in validity at the same SHA. Suppose a device result is withdrawn, the prerequisite reopens and is completed with different assumptions while its consumer is under review. Both endpoint checks see done and identical code. A cached approval can now cover obsolete evidence. An integrated failure also has no explicit waiting state between merge and final verification.

**Correction and proof.** Coordination and QA should bind each accepted dependency to a completion revision, integrated SHA and evidence disposition. Define an immutable candidate-specific check list from approved criteria at dispatch. Reconcile the reverse dependency graph at each transfer, before merge and before done. Invalidate descendants transitively on withdrawal, even across reopen and reclose. Keep merged work in verification until final checks pass. On failure block, preserve results, notify consumers, repair or revert by review and reverify before unlocking. Exercise a three-node chain with unchanged SHA, withdrawn hardware result, rapid reclosure and failed final integration. No stale approval, missing required lane or old completion may satisfy a downstream gate. Require fresh recorded assessment before reuse. No owner policy change or waiver.

### INF-REV-003 · High · Blocks shared writes and live adoption

**A 41–44, 120–123, Knowledge, oversight and recovery, D 8 and 16, P 17 and 30.** Shared sessions plus human validation may support an exercise. They do not establish enforceable separation if one account can submit, approve and merge. Recording unavailable enforcement at 7.7 could be misread as permission to proceed. Protecting main alone also leaves intermediate integration branches exposed.

**Correction and proof.** Repository administrator and independent reviewer must identify the protected targets, authorized owner identity and separate review and verification identities. Test with disposable changes under equivalent rules. Deny self-approval, stale approval after push, non-owner merge, direct update, deletion and force update of protected refs, including bypass paths. Show a valid reviewed owner merge and a reviewed revert. Record unavailable controls as blocking the affected capability. Obtain explicit INF-002 disposition for weaker enforcement or cost. Phase 8 may formalize roles later.

### INF-REV-004 · High · Blocks dependent cleanup and live evidence transfer

**A 70, 75–76, 96, 112, Handoffs and evidence, D 9, P 14–15.** Ownership and containment permit deletion of a private root still holding the only failed trace. A branch link or hash cannot reconstruct its bytes. Replacing both a mutable manifest and its artifact also passes a fresh checksum. A registry backup can restore links to missing evidence.

**Correction and proof.** Custodian and integration QA should hold cleanup until consumers acknowledge a durable copy of source, fixtures, logs and artifacts or explicitly release the dependency. Anchor manifest digests in independently reviewed history before disposal. Record access, consent, retention deadline, backup location, restore operator and renewal or deletion decision. Restore a synthetic case from a separate backup without the source workspace or branch. Verify bytes against the original anchor, deny unauthorized access, reject paired replacement, lost backup and premature cleanup. Missing unique listening or device evidence reopens the gate until repeated. Owner finalizes INF-003 before external export or sensitive collection.

### INF-REV-005 · Medium · Blocks 7.2 provenance acceptance and affected 7.4 builds

**S 15–16, A 74–81, P 12 and 14.** scripts/cloud-setup.sh:205–220 accepts a matching dependency HEAD with dirty source and deletes a mismatched destination. scripts/build-android.ps1:15,50 uses local sources. CMakeLists.txt:26,35 names refs. Two builds can report the same commit while compiling different bytes. A clean parent status can hide ignored inputs.

**Correction and proof.** Platform engineering should identify actual compiler inputs, compare clean pinned trees with cached sources including untracked overrides and generated inputs, and isolate provisioning from verification. Modify a cached source at constant HEAD, move a test ref and plant an ignored stale binary. Reject each or rebuild from verified inputs, then match clean provenance. Preserve a foreign destination sentinel. No new provisioning authority under INF-004.

### INF-REV-006 · Medium · Blocks 7.6 knowledge acceptance

**A 46–51 and 114–118, P 16.** The promotion exercise ends at a proposed regression. An indirect consumer can retain an obsolete note after a contract change, or a proposed test can be mistaken for fix coverage.

**Correction and proof.** Subsystem maintainer and independent QA should demonstrate a supersession chain from observation to applicable contract, affected consumers and executable regression using an existing or synthetic fixture. Starting at the consumer, locate the successor and recover the original trace. Reject closure with only a test proposal and show failure before and success after the synthetic repair. Phase 10 owns suite expansion. Owner review remains necessary for changed musical intent.

## Authority and concurrency evaluation

Use one writable home per fact. A 23–51 and 96–112 support this division if references remain projections.

| Fact | Writable home and conflict handling |
|---|---|
| Product choice, acceptance, order | PRODUCT_DECISIONS for owner intent, V2_PRODUCT_SPECIFICATION for criteria, DEVELOPMENT_ROADMAP for sequence under DEVELOPMENT_STRATEGY. OPEN_DECISIONS tracks pending evidence and REQUIREMENTS_TRACEABILITY maps origins. Stop disputed work for reviewed resolution. |
| Infrastructure choice or technical rationale | D for owner disposition, ADR for consequential technical choices within it. A mobile comment proposes or evidences a choice. Only the reviewed authority changes policy. |
| Assignment, dependency and status | Authorized Issue JSON only. Ignore labels, closure, board and PR merge as completion signals. Exports are recovery snapshots. Freeze during outage, reconcile the gap and verify IDs, counts and graph before a single cutover. |
| Review and correction | Candidate PR review or handoff comment if no PR for the original finding. SPECIFICATION_CORRECTIONS owns specification closure. Preserve historical reviews. Link dispositions from Issues and gate indexes without editing copies independently. |
| Result and approval | Retained run manifest owns observations. Reviewed gate index records gate disposition and references authenticated candidate-specific approvals, including the owner's release decision. Do not let an edited summary replace an approval. |

Design classifications below assume compliant operators. No automated control was demonstrated.

| Counterexample | Strongest supported response |
|---|---|
| Two agents claim one task | Prevents self-dispatch by procedure through one coordinator and exclusive reservation. Conflicting grants remain possible under INF-REV-001. |
| Two coordinators edit | Detects some overwrites on reread. Other races are only documented, as shown above. |
| Outdated dependency | Detects changed SHAs on integration. Same-code invalidation escapes without INF-REV-002. |
| Final integrated check fails | Detects by final recheck and bars done. Merge has already occurred. Quarantine consumers and use A 123 recovery. |
| Prerequisite reopened | Documents suspension. No guaranteed discovery of all active descendants or intervening reopen. |
| Done without mandatory hardware | Prevents valid completion under A 87–92. A manual JSON edit can still assert done. Require evidence matching the actual device and candidate. |
| Two branches alter a native interface | Prevents declared overlap by integrator reservation. Separate header and binding edits can merge cleanly. Compare command semantics and rerun both consumers on the combined tree. |
| Branch or workspace removed mid-use | Documents local cleanup safety only. No consumer hold or proven recovery until INF-REV-004. |

## Workspace and environment evaluation

The actual fetch discrepancy illustrates why clean status and remote freshness are separate. Compare the intended target ref as well as main for stacked reviews. Reject dirty tracked and untracked inputs or identify an explicitly disposable snapshot. A 74–77 covers private checkouts, shared worktree configuration, main drift and review renewal. Queue physical devices by unique reservation through uninstall or handback. Reconcile interrupted runs before reuse.

- scripts/cloud-audit.sh:11–22 archives committed native and godot, omitting working edits. HOME and XDG are private per audit. OS temp is inherited and imports and profile persist across suites. Native fixed WAV paths at native/tests/core_tests.cpp:782,802,828 and user file removals at godot/tests/recordings_test.gd:216–223 corroborate QA-05. Prove actual OS temp, user://, import and working paths for each process before tests. Reject escaping links and changed ownership at cleanup. Serialization alone cannot protect a real profile.
- godot_extension/CMakeLists.txt:20–26 writes into the project even with separate build directories. Reserve the interface and use separate project copies. Check loaded binary identity. Full setup replaces template and SDK directories at scripts/cloud-setup.sh:142,164,188. Keep it away from shared SDKs and personal profiles. The rootless audit does not provision a mapped extension.
- scripts/cloud-audit.sh:38–50 propagates nonzero Godot exit but matches a broad success line and can stop before later suites. Preserve exit, signal, timeout and unexpected diagnostics independently. A success line then crash fails, as in the historical Windows example cited by S 24. An unexpected error with exit zero also fails. Enumerate unstarted checks after early exit. Explicit Linux smoke and recordings skips leave required Windows integration outstanding. Missing Android hardware blocks required device evidence. No iOS claim follows from portable code.

## Evidence and knowledge evaluation

A fresh reviewer should start at a criterion, follow CL ID to reviewed diff, integrated tree, run and gate index, retrieve authenticated artifacts, verify hashes and replay on the declared capability. Reverse the path to check for omitted failures. Compare source, fixture, toolchain, mapping, device, route and approval identities. A historical pass on 3a07de1 (S 23) cannot fill a current row. A changed candidate needs an impact review and fresh applicable checks. Human judgments require attributable records and matching stimuli. A render alone cannot reconstruct the decision.

Routine context is feasible with A 48–51. Start with AGENTS.md and the six required planning sources, then load shared gates, relevant IDs, corrections, dependency contracts and indirect consumers. For a recorder change follow OD-007, OD-022 and OD-023 through V2-A-04, storage and replay. Treat old migration advice against OD-002 as historical. Preserve legacy playback tests. Reject a ready task relying only on FEATURE_BACKLOG.md FB-001, even if marked urgent. Programmable motion gestures remain proposed.

For example, a trace of an obsolete attack establishes a hypothesis. Reproduce with a pinned fixture and independent timing review, publish a bounded observation with expiry trigger, and use an ADR for any change to scheduler ownership. Leave phase and tolerances to OD-008. Link the defect to a failing transition fixture and independently verify the fix. A knowledge note cannot close SPEC-REV2-001.

## Phase 7 implementation feasibility and follow-ups

P 7–19 is feasible in order with disposable records. A private host for 7.2 is an external prerequisite. Block if unavailable. Provisional records and plain references break the apparent dependency on 7.5. Revalidate early examples against the final format. Use synthetic identities to test protocol logic before Phase 8, without claiming real permission enforcement.

| Stage | Acceptance challenge and timing |
|---|---|
| 7.2 | Probe resolved versions, mapping and actual access. Reject clean stale and dirty current checkouts. Inject success then crash, exit-zero error, missing tool and truncated suite. Record every planned outcome. Apply INF-REV-005. |
| 7.3 | Round-trip blocked mobile intake, reject duplicate IDs, missing edges, cycles, self-review and incomplete done. Replay INF-REV-001/002 and restore an older export with a newer transition outstanding. Keep dispatch frozen until reconciled. |
| 7.4 | Run two sentinel claims with shared temp, redirected profile, colliding output, busy device and moving base. Include disjoint files changing one interface and cleanup with a pending consumer. Verify original hashes and combined review. |
| 7.5 | Exercise INF-REV-004 with a fresh recipient, expired object, changed candidate, absent listening and revoked reviewer access. Return incomplete transfers with reasons and require independent retest. |
| 7.6 | Exercise INF-REV-006 and reject promotion of unsupported causality or FB-001 through a task brief. |
| 7.7 | Uninvolved reviewer and separate verifier repeat from clean source, restore after interruption and inspect permissions and full diff. Record missing lanes with operator and gate. Missing mandatory demonstrations block exit. Owner disposes of the report. |

Keep Phase 7 focused on protocols and demonstrations. Phase 8 assigns permanent roles, 9 sets standards, 10 delivers runners and CI, 11 measures supervised pilot conflicts and owner workload, 12 automates only proven routing with replay and shutdown tests, and 13 undertakes gated production work. No dispatcher approval, merge or release authority.

## Product compatibility and owner tradeoffs

- P 23–26 and A 85–92, 121–124 preserve incremental Godot and native C++ refactoring with selective replacement (DEVELOPMENT_STRATEGY:16). At M0 prove V2-I-01 isolation and V2-I-02 pinned provenance, Debug/Release, sanitizers and fast UI before V2-I-03 mapped Windows x64 Godot 4.7, registered stream, processing mixer and five clean suite exits. Require V2-001 and V2-T-02 full PCM and independent writer checks including 240,000 demo frames, channel energy, pitch, envelopes, spectra, silence and supported rates and blocks. Inventory V2-P-01–08, capture affected families and indirect consumers before edits, compare immediately and at gate. Missing M1 fixtures block entry. Keep V2-003 performance baseline separate.
- DEVELOPMENT_ROADMAP:37–39 and V2_PRODUCT_SPECIFICATION:161–169 require V2-A-01 and V2-F-02 before V2-A-03 and capture, V2-F-01 before import and V2-A-05 before destructive work. Prove accepted patch delivery and in-memory V2-A-04 before V2-007/022. Compare rendered frames, held and pending notes, rejection, theft, interruption, loss and recoverable snapshots after restart under V2-T-03/04. M2 consumes this fixture for replay and export. No conversion prerequisite.
- Before M2 timing approval require SPECIFICATION_CORRECTIONS:18 onward, SPEC-REV2-001 and reassessment of SPEC-REV-003. Exercise both transitions near wrap with pending steps, stalls, swing and straight timing, Classic and Waterfall. Verify releases, tails, incoming index, onset and later phase against grid and click under owner-agreed OD-008 rules. An injected outgoing attack must fail. Separate suite passes cannot close this.
- Preserve AGENTS.md verbatim in practice. Recording, metadata, export, lifecycle or player-piano changes require its exact Windows command before handoff, advancing saved WAV, synchronized events, fallback and legacy audio progress, plus updated APK playback when Android is connected. Version name or code edits require same-change dated CHANGELOG entries and a fresh Unreleased section. This review touches none of those paths or behaviors.
- M4 scope freeze can lead to M6 with optional M5 deferred. Revalidate selected additions. V2-I-04 requires the hashed arm64 release APK, clean and upgrade checks on lower-end and current hardware with V1 assets untouched. V2-027 and OD-027 veto data loss or corruption, reproducible supported crashes, stuck notes or uncontrolled output, restart-required route failures, critical security or memory faults and missed approved critical performance targets. Missing evidence blocks release. Require independent QA, DSP, code and UX reports plus physical UX and level-matched human listening on the same candidate. Noncritical exceptions require evidence, impact, workaround or absence, owner approval and assigned follow-up. Only the owner authorizes release.

D 14–16 provisionally selects C/A/A/A. Retain C for mobile supervision at low manual volume if coordinator identity, Issue visibility and export recovery work. Git-only A reduces recovery surfaces but adds review traffic and still needs serialized claims. Switch only by explicit frozen cutover. Service-heavy B adds board, event, quota and retention dependencies without solving atomicity. Owner-only merges limit throughput, restricted storage needs a second recoverable copy, and supervised Windows and Android access creates queues. Measure these in Phase 11 before buying capacity. No paid service, unattended access or rights change is assumed.

## Disposition

Return INF-REV-001 and INF-REV-002 to the architect for reviewed contract changes before 7.1 approval. Retest against the schedules and dependency chain above. Track INF-REV-003 through INF-REV-006 at their stated gates. Preserve the provisional choices for final owner disposition. Protocol acceptance supplies no product verification credit.
