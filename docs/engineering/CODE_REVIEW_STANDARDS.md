# Independent review and verification

**Provisional Phase 9 standard.** Apply the [authority and separation rules](../agents/AGENT_ROLES.md), [risk and lifecycle rules](../agents/ROLE_INTERFACES.md) and [engineering standards](DEVELOPMENT_STANDARDS.md). Imperatives describe required practice on adoption, subject to existing repository obligations. Recommendations are labeled. A draft, author audit or passing CI summary cannot confer acceptance.

## Branch, commit and PR

Follow [branch management](https://github.com/ararhenriques/Chord-Lover/blob/8d821bb0b98a687b0857b1e9ee28b07940a14b5b/docs/infrastructure/BRANCH_MANAGEMENT.md). One writer per assigned branch, clean verified target, full base and destination recorded. Honor assigned names. **Recommended** prefixes are `work/CL-<number>-<topic>`, `impl/`, `review/`, `remediation/` and `integration/` with the same task suffix. Read-only review can stay detached. Keep experiments separate. Preserve public history, including superseded proposals. No force replacement or direct integration writes.

Keep commits coherent, scoped and reviewable. Describe the effect in the subject and explain non-obvious risk and rollback in the body or PR. Include regressions and related documentation. Avoid unrelated cleanup, generated outputs, secrets, private evidence and automatic Issue-closing keywords. Review staged and untracked paths before publication. Version name or code changes in `godot/export_presets.cfg` must update [CHANGELOG.md](../../CHANGELOG.md) in the same change, move completed entries into a dated version section and leave a fresh Unreleased section.

Start a draft PR to the assigned target. A stacked PR must identify its predecessor, target tip and integration order. A design reference does not authorize importing a draft. Use this summary with the [transfer template](../agents/ROLE_INTERFACES.md#transfer-and-decision-templates).

```text
Decision requested / next recipient / due gate / blocking evidence
Task revision and receipt or preparatory authority / OD, V2, INF and finding IDs
Risk and reason / scope and exclusions / affected callers and data / rollback
Base, head and tree / actual destination tip / combined tree / checklist and dependency pins
Checks and controls by criterion / first failure and repeats / evidence links / missing lanes
Specialists, reviewer and verifier / owner questions / documentation and follow-up
```

## Review and lane selection

Every proposal, including low risk, requires independent review and separate verification before integration and final verification afterwards. Use clean independent checkouts. Apply all matching rows from [strategy](../planning/DEVELOPMENT_STRATEGY.md#independent-review-and-verification) and the [subsystem table](../agents/AGENT_ROLES.md#subsystem-assignments). A qualified independent reviewer can cover more than one domain within the role limits. If expertise or access is missing, hold the affected action.

| Change | Required independent assessment | Verification and counterexample |
|---|---|---|
| Editorial, requirements or governance | Reader competent in governing source, Product for scope, infrastructure reviewer for controls | Resolve links at pinned revisions, inspect full diff, challenge an altered obligation or unauthorized transition |
| Audio queue, ownership, lifetime, recorder or route including audio lifecycle | Independent Native/DSP reviewer plus separate qualified physical Android verifier for each, even queue-only or ownership-only edits | Saturation, callback reclamation, interruption, subsequent sound and recording reconciliation. Inject obsolete release. |
| Data, deletion, import or export | Data/reliability reviewer, musical specialist for MIDI | Invalid inputs, failed replacement, shared file survival, fresh reopen and independent file parse. Reject false success. |
| Harmony, articulation or time | Musical-correctness reviewer | Independent oracle and beat grid, live to replay and MIDI, late arp and stale transitions. Require human evaluation for feel and owner policy choices. |
| DSP, effects or library | Independent DSP analysis plus Sound Design and owner listening for sonic acceptance | Matched render and bypass, repeated switches, adverse levels, artifact localization, individual human responses |
| Gesture, workflow or accessibility | Independent UX review and human acceptance | Viewport routing, real multitouch, compact/wide hardware and assistive tasks. Try unintended activation through a modal. |
| Build, tests, dependencies or evidence | Infrastructure reviewer and independent operator | Clean reconstruction, isolation and provenance. Reject substituted inputs, absent mappings, false pass and stale evidence. |

Select checks from every area touched, including refactors, affected behavior and [gate matrix](../planning/DEVELOPMENT_ROADMAP.md#verification-and-acceptance-matrix). Missing mandatory evidence blocks that gate. Do not require every release test on a prose edit. Preserve later milestone repeats.

- **Cloud.** Follow [verified procedure](../infrastructure/ENVIRONMENT_PROVENANCE.md) in fresh private project, import, working, user and OS temporary roots per process. Serialize where isolation is uncertain. Check native Debug and Release, applicable sanitizers and deterministic fixtures. Retain actual coverage of compatible gesture, icon and Sound Designer cases. Without a mapped extension keep smoke and recordings explicit skips. A compile or host dependency selection earns no device credit.
- **Windows.** For V2-I-03 establish Godot 4.7 x64, linked and loaded mapped DLL with digest, registered extension, processing mixer, private profiles, and all five [suites](../../godot/tests) through clean shutdown. Capture actual input and playback. A synthetic archive check proves none of this.
- **Android.** Use the [physical Android procedure](#physical-android-procedure). Check connected playback, real touch, keyboard/insets, grants, interruptions, latency, drops, ten-minute capture, thermal soak and battery for applicable gates. At release require clean install and upgrade on lower-end and current hardware with V1 originals untouched.
- **Humans.** Obtain rights and safe playback conditions first. Record listening and usability separately, including participant role, device, trial order, references, prompt and response. Preserve contradictory results. Require actual musical judgment and owner creative disposition. Uncontrolled output stops the trial.

## Physical Android procedure

Record four separate results under the [workspace checklist](https://github.com/ararhenriques/Chord-Lover/blob/8d821bb0b98a687b0857b1e9ee28b07940a14b5b/docs/infrastructure/WORKSPACE_CHECKLISTS.md#prepare-an-android-device-testing-session). Keep human assessment separate too. Linux fixtures can expose queue defects but cannot establish Android scheduling or audible recovery. Block required lanes without supported hardware, mappings or qualified operators.

1. **Compile.** Follow the [Windows build steps](../CLOUD_SETUP.md) and [environment requirements](../ENVIRONMENT_REQUIREMENTS.md). Record source and tool pins, verified desktop dependencies, actual SDK, NDK r28b and JDK 17. For Debug run `.\scripts\build-android.ps1 -Configuration Debug`. Hash the resulting arm64-v8a native library with SHA-256.
2. **Export.** Use mapped Godot 4.7 and matching templates with the [Android Playability preset](../../godot/export_presets.cfg) and `--export-debug` for Debug. Verify package, version, ABI, packaged library, signature and APK SHA-256 against the candidate packet. Debug observations cannot satisfy M6. Require the actual signed release candidate with its matching Release library and approved signing arrangements.
3. **Install.** Reserve the device, data and route with the supervised operator. Match the handed-off hash before installation. Select via `adb devices -l`, use `adb -s <serial>` for every device action and keep identifiers private. Install that APK for the agreed clean or upgrade case. Compare installed package, version, ABI and APK digest with the export and establish loaded module identity/build ID where required. Missing proof or mismatch blocks runtime credit.
4. **Exercise on hardware.** Record tier, OS, actual route, rate, frames and buffer under representative and adverse load. For queue, ownership and lifecycle changes trace saturation, rejection, release, silence and resumed sound. Check callback p99.9 and maximum against deadlines, xruns and reclamation thread. Exercise focus loss, route handover, interruption during capture and subsequent play without stale or duplicate sound. Retain logs, failed cases and final device state before acknowledged return.

Under V2-S-04, Stop saves a successful take to the library without a picker. Reopen and play it. Select Export and an eligible format to invoke the Android picker. Cancel and confirm the take survives restart and retry. Complete export and parse the result. For interruption preserve labels and recoverable material, test PCM-only and event-only recovery and explain failure if neither survives (V2-022/023). Apply the [playback checks](#mandatory-recording-checks).

Reuse only relevant touch, focus and measurement techniques from the [historical guide](../android-device-test.md), such as ten filmed taps at 240 fps on speaker, reporting median, worst and spread. Exclude Bluetooth from latency evaluation. Disregard its automatic picker, 30/20/5 ms targets and effects/modes hold. Under OD-003 match v0.44.1 by tier, load, route, rate and thermal state before proposing budgets at M1. Obtain owner limits by M4.

## Mandatory recording checks

[AGENTS.md](../../AGENTS.md) requires this Windows command **before handoff** for **any change that touches recording, recording metadata, export, audio lifecycle, or player-piano behavior**, including refactors without intended behavior change (V2-I-03).

```powershell
.\.tools\godot-4.7\Godot_v4.7-stable_win64_console.exe --headless --path godot --script res://tests/recordings_test.gd
```

Check multiple advancing saved-WAV positions with synchronized player-piano events, late entry, natural completion, stop, replay, audible event-only fallback, legacy audio-only progress and subsequent live playing. Creating a playback state is insufficient. Require clean shutdown even after a success marker. For recording changes with Android hardware connected, install the updated APK as above and verify advancing playback on device. If a required host is absent, report the block and arrange the supervised run. Never hand off as verified.

## Evaluate evidence and findings

Use [evidence v2](https://github.com/ararhenriques/Chord-Lover/blob/8d821bb0b98a687b0857b1e9ee28b07940a14b5b/docs/infrastructure/EVIDENCE_MANAGEMENT.md), [schema](https://github.com/ararhenriques/Chord-Lover/blob/8d821bb0b98a687b0857b1e9ee28b07940a14b5b/docs/infrastructure/EVIDENCE_SCHEMA.json) and [findings](https://github.com/ararhenriques/Chord-Lover/blob/8d821bb0b98a687b0857b1e9ee28b07940a14b5b/docs/infrastructure/FINDINGS_MANAGEMENT.md). Before execution bind criterion IDs, expected outcome, mandatory lane, negative controls, authority versions, fixture hashes, exact candidate, target, checklist and dependencies. Record UTC, operator/session, tool and host identities, commands or human steps, observed values, exit through shutdown, logs, artifacts, hashes and limitations. Keep observed, inferred and untested claims distinct from who reported or reproduced them.

- One `runId` maps to one immutable `runRef` per execution. Give each check its own `evidenceId` and immutable manifest with independent SHA-256 anchor. New executions, including independent repeats, get new IDs. Preserve first failures, unstarted gaps, corrections and supersession links.
- Independently retrieve originals against separately retained anchors. Compare **every** row including omissions, controls, exit, reason, log and artifact to the frozen checklist and original run. Reject duplicate keys, inconsistent IDs, inaccessible artifacts, expired rights and synthetic evidence offered as operational. A matching replacement task, manifest and neighboring digest can all lie together. Maintain manual comparison under A32-01.
- Pass requires correct outcome and controls through clean exit. Unexpected errors, failed controls, timeout or crash after a success marker fail. Skipped means deliberately omitted with reason. Blocked identifies missing prerequisite, operator and restart condition. Neither provides mandatory credit.
- Keep existing finding IDs. For new task findings use a never-reused `CL-<number>-F<sequence>`. Record location, affected candidate, criterion, expected/actual, reproduction or missing proof, impact, confidence, severity, blocking gate, owner, due point, disposition and independent retest. Track deferred debt there with mitigation and revisit trigger. Preserve original severity separately from blocking impact.
- Every fix adds a regression with original failing case and success at the repair. Keep recurring failures visible for a reviewed [lesson or rule](https://github.com/ararhenriques/Chord-Lover/blob/8d821bb0b98a687b0857b1e9ee28b07940a14b5b/docs/infrastructure/LESSONS_LEARNED_PROTOCOL.md) and Phase 10 control. Return edits through blocked and fresh dispatch. A distinct assessor replays the failure and checks consumers. Reopen stale closure and propagate invalidation.

## Code review checklist

- [ ] Confirm actor independence, authorized scope, full provider and fetched refs, clean roots, proposed tree, destination and combined diff including indirect consumers.
- [ ] Reconcile governing IDs, risk, prerequisites, open decisions, baseline classifications and rollback. Check [engineering compliance](DEVELOPMENT_STANDARDS.md#compliance-checklist) against actual source.
- [ ] Inspect failure and cancellation paths, resource and thread lifetime, input validation, security, portability, dynamic calls, changed public contracts and documentation.
- [ ] Challenge the most serious plausible failure. Check expected failure before repair, successful repeat, negative controls and neighboring behavior. Apply [mandatory recording checks](#mandatory-recording-checks) by touch and verify all triggered device lanes.
- [ ] Reconcile original runs, digests, custody, skips and specialist or human evidence. List every open finding, consequence, next actor and retest.
- [ ] Record reviewer, date, exact bundle, inspected scope, untested areas and recommendation. Return blockers. Pass only with justified nonblocking carry or no findings. Obtain separate verification with fresh runs.
- [ ] Before owner merge recheck pins and approved combined result. After merge verify actual integrated SHA/tree and obtain fresh final disposition. Quarantine failures and descendants. Only Coordinator receipts completion.

At M6 bind independent QA, DSP, code and UX reports plus human musical evaluation to the same hashed Android candidate. Include extended play, assistive tasks, reverse playback and external MIDI. Apply [V2-027](../planning/V2_PRODUCT_SPECIFICATION.md#release-acceptance). Block known data loss or corruption, reproducible supported-workflow crashes, stuck notes or uncontrolled output, route failures requiring restart, critical memory-safety or security defects and missed approved critical performance targets. No critical waiver. Missing mandatory evidence keeps release open. A noncritical exception needs evidence, impact, workaround or its absence, explicit owner approval, scope and assigned follow-up. Only the owner authorizes release.
