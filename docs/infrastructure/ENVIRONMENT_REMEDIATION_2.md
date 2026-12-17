# Phase 7.2 environment remediation · Agent 26

**Disposition.** ENV-REV-002, ENV-REV-010 and ENV-REV-011 are corrected on the reviewed rootless Linux profile. Independent replay of the PR head remains the decision point for INF-REV-005, Phase 7.2 acceptance and affected 7.4 builds.

The remediation starts at `3f8e985f5cf35e951eef975e0f77be08ccadd101` on `review/agent-20-environment-reverification`. PR #17 introduced the audit. PR #18 challenged its evidence, PR #19 added dependency replay and retained-file checks, and PR #24 identified the three remaining failures. Agent 20's original report has SHA-256 `436a132be301384e54ab4de69627ea58f5e8bb97e2040faffa43811f77690217`. [PR #17](https://github.com/ararhenriques/Chord-Lover/pull/17) · [PR #18](https://github.com/ararhenriques/Chord-Lover/pull/18) · [PR #19](https://github.com/ararhenriques/Chord-Lover/pull/19) · [PR #24](https://github.com/ararhenriques/Chord-Lover/pull/24) · [Independent report](ENVIRONMENT_REVERIFICATION.md)

## ENV-REV-002 · Compiler inputs and outputs

**Cause.** The original verifier regenerated the expected header list with the pinned compiler, then measured whichever executable was present at collection. On the base, two links in the same directory produced different executable digests (clean `49a06d12…`, forced include `8ef02d2f…`). Restoring only the saved clean `render_demo.d` allowed the changed executable through both the rule check and recollection.

**Correction.** Each producing step records its resolved, timeout-wrapped argv, exit, log digest and output digests. For each compiler invocation the audit captures each named depfile, its expected target and primary source, ordered transitive dependency names and their hashes, and the output hash before proceeding. Each consumer measures its inputs before use. The four object files feed the deterministic archive, the archive feeds both links, and the two executable hashes follow through native testing and rendering. Debug-prefix mapping makes the resulting bytes comparable across private directories.

The input check, final acceptance and standalone reader each build all six translation units and the archive in a fresh directory, using reviewed arguments and a verified native source copy. They compare the actual object, archive, executable and depfile bytes by SHA-256. A substituted depfile and recollected hashes must still match an independent build. The native build used 10 project and 295 system inputs, with zero generated source headers. Generated build products appear explicitly in the producer and consumer records. The separate binding check continues to record generated, pinned, project and system inputs per sampled object.

**Controls.** The restored-clean-depfile test first duplicates the clean executable in a relocated copy, then force-includes `sys/utsname.h`, observes it in the new depfile and restores the clean depfile. Rule verification rejects the changed executable. Rewriting the rule, producer, consumer and artifact hashes to agree with it still fails at the independent demo link. Substituting `sample_data.o` for `harmony.o` fails at compile replay. Clean runs reproduced `core.a` SHA-256 `05b5373ecbc64c9d1fe9d51e5745aafc00f18180ef587f10351fe147656e1980` and `render_demo` SHA-256 `31c6153e64ddbdf60ad768d0c8fc8da49349d5dbca76362ab63f031c77a3687f`.

## ENV-REV-010 · Complete execution and retained evidence

**Cause.** The original runner returned success after collection. Its reader inferred required logs from the rows that happened to contain commands. Omitting Sound Designer from dispatch left it BLOCKED while the base printed `PASS Linux subset`. Its reader also accepted a native PASS with a missing exit or exit 7.

**Correction.** Acceptance enumerates the 17 required rows independently of dispatch. It checks exact row contents, including the command, arguments, integer zero exit, expected outputs, source and generated manifests, log hash and applicable completion markers. It checks the reviewed Linux mapping before permitting the two specific skips. Duplicate JSON keys, missing or extra rows, contradictory statuses and unrecognized build artifacts fail validation.

The published `run.json` stays incomplete while checks execute. The runner stages the terminal record, reads it back, compares it to execution, validates it and rechecks its digest. It writes the SHA-256 receipt before atomically replacing `run.json`. Only then can it print success. The standalone reader verifies the receipt and runs the same acceptance checks, including the independent build. The validated format requires a fresh run. Historical records remain evidence of the earlier implementation.

**Controls.** The evidence suite removes each check in turn, drops command fields, changes argv, substitutes exit 7 or boolean false, alters producer and consumer hashes, changes skip reasons, and removes a command together with its log and manifest entry. The reader rejects these along with duplicate rows, changed source-input records, damaged outputs and invalid receipts. Live controls exercise missed dispatch, a changed staged record, SIGTERM and SIGKILL at final validation. All four must return nonzero, leave an incomplete published record and omit the success message. The test also passes each interrupted record to both readers.

## ENV-REV-011 · Sound Designer fade

**Cause.** A 160 ms SceneTreeTimer could expire before the 120 ms tween processed the current frame. Diagnostics in a disposable copy of the original test captured the active flag, frame delta, tween elapsed time and alpha at the assertion.

| Fresh import, original assertion | Frame delta | Tween elapsed at timer | Alpha at timer | Audition active | Result |
|---|---:|---:|---:|---|---|
| 5 fixed fps | 200 ms | 0 ms | 1.000000 | true | Hold failed |
| 10 fixed fps | 100 ms | 100 ms | 0.338889 | true | Hold failed |


The original assertion passed at 15 fps, 30 fps and normal scheduling.

**Correction.** The test observes the actual hold and release tweens through process frames. It checks tween identity, completion, active state and final alpha (0.32 held, 1.0 released) and retains the mouse-routing assertions. A one-second wall deadline and 240-frame ceiling bound the wait. The suite logs frame count, maximum frame delta, wall time, tween elapsed time, endpoint and active state. These bounds are test deadlines. Product fade duration remains 120 ms. Agent 20's historical failures lack per-frame telemetry. The controlled reproduction establishes a scheduling cause for the same assertion.

**Controls.** Three new imports at normal speed, 10 fps and 5 fps passed all 83 assertions. At 10 fps, hold completed in three observed frames at alpha 0.32. At 5 fps it completed in two. Pausing the tween in an isolated project exhausted 240 frames with zero tween progress and failed both assertions. Changing its endpoint to 0.6 finished the tween and also failed both assertions. Full-audit repeats used fresh imports for each run.

## Validation and evidence

Host tools were Debian x86_64 G++ 14.2.0, GNU ar 2.44, Python 3.12.14 and official Godot 4.7.2. CMake 3.31.6 and Ninja 1.13.0 were supplied in a separate tooling environment for the native and bindings checks.

| Check | Expected | Observed |
|---|---|---|
| Base controls | Expose all three findings | Five red assertions covered the stale pair, nonzero and missing exit, missed dispatch and delayed fade |
| Source and evidence regressions | Clean input accepted, inconsistent evidence rejected | 16 provenance tests and 12 evidence tests passed |
| Complete Linux audits | 15 PASS, 0 FAIL, 0 BLOCKED, two permitted skips | Normal and delayed runs reached completion with all ten commands at exit 0 |
| Render and Godot | Match validated output, report complete suites | 240,000 non-silent stereo PCM16 frames at 48 kHz, SHA-256 `d367fb8173e1f92440969bd6fbfe4656db02dbf919e1496099cbbc0b6418bf6c`. Gesture 202 checks, icon preview matched, Sound Designer 83 checks |
| Native core | Pass CTest in both configurations | Debug 1/1, Release 1/1 |
| Existing dependency and generation checks | Pinned input manifests, two repeatable generations, reject input drift | Online and disconnected controls passed. Both trees contained 2,002 generated files with digest `7e43af02db58bb5e4ba62befb8f19a8f3b0ae009c2af430346d1386695d2cc24`. Sampled objects had 384 and 290 dependencies |
| Scope and syntax | Valid shell scripts, clean diff, original report retained | Both shell syntax checks and whitespace check passed. Application and native sources have no diff |

Selected audit records below identify the base false positive and the acceptance tests at implementation commit `5694f7895a47f21023988db36aa35f11621621c2`. The PR records the subsequent exact-head replay, including the change that applies process-group supervision to independent rebuilds.

| Run | ID | PASS / FAIL / BLOCKED / SKIPPED | Published run SHA-256 |
|---|---|---|---|
| Base, false success | `87e574d1-f5ac-4b4e-ad61-997fbf699fb0` | 14 / 0 / 1 / 2 | `3af141f7bfdf79fc0cbdf2b27d10b3184b2c906720105979b061969edbd646e1` |
| Ordinary | `7ae15e16-b108-4052-a808-ba0e41c4efdf` | 15 / 0 / 0 / 2 | `16b799481aa81b3a0453f98bec76917e372f61d95b656adbb5bffeca4a3b8606` |
| 35 external pauses | `5c5d6739-dbaf-4afd-8341-4e0a6735cdcf` | 15 / 0 / 0 / 2 | `6d136a6e3054bb322627291348f42951be3ab0639b312d794cbf1a16f082da99` |
| Missed dispatch | `4ab2288e-d528-427c-a808-df07a077452b` | 13 / 1 / 1 / 2 | `85fec916adfa404bcfbeffc95b4048aaa3dbc0bcf7b5c796e884c895b78002e9` |
| Changed staged record | `c47afe1a-efdb-4c1e-8f13-cb024ba5f6c3` | 14 / 1 / 0 / 2 | `05b641c3c62436d439b7cccdbb824a1488a3077296a6a69ba2bfc3de71d76117` |
| SIGTERM | `305eb6ba-0e92-4e92-ab6b-f71c075eb9cc` | 14 / 1 / 0 / 2 | `a3b57c4af7b63e5a284b59d0ee2e7c11590a32d724bec9ecc78133e1450970e2` |
| SIGKILL | `afff72c6-c485-44a0-af55-70999a20d652` | 14 / 0 / 1 / 2 | `f9a11838d49240c4063cd9824540df75a82ee3a8d7e612a74b5a07f175088b57` |

The preserved evidence bundle includes run records and command logs from successful and unsuccessful executions, the original and substituted native build, both timer failures, and the paused and wrong-endpoint fixtures. It keeps the unsignaled repeat separately from the delayed run. The first external scheduling harness recorded zero pauses, so that run counts only as a normal repeat. The replacement harness recorded actual stop/resume cycles against the Sound Designer process.

## Files changed

| File | Purpose |
|---|---|
| `scripts/audit_checks.py` | Reviewed command and evidence contract, input checks, independent rebuild and standalone reader |
| `scripts/cloud_audit.py` | Capture producer and consumer evidence, supervise commands, stage and publish the verified result |
| `scripts/test_audit_evidence.py` | Validate supplied runs through the reader and challenge stale pairs, objects, rows, exits and receipts |
| `scripts/test_audit_completion.py` | Exercise final acceptance and interruption with real commands in fresh roots |
| `godot/tests/sound_designer_test.gd` | Observe hold and release completion with bounded frame sampling and diagnostics |
| `scripts/test_sound_designer_fade.py` | Fresh-import frame scheduling, paused-tween and wrong-endpoint controls |
| `docs/infrastructure/ENVIRONMENT_REMEDIATION_2.md` | Dispositions, evidence, limits and replay procedure |

## Independent verification and outstanding decisions

Use a clean, full LF checkout at the exact PR head. Fetch and independently confirm the target and candidate refs. Use the pinned GCC and Godot executable profile from Agent 20's report, trusted system tools and headers, fresh private writable directories and a checkout with no concurrent writers. Compare run IDs, receipts, rule hashes and raw diagnostic logs. A receipt detects changes to retained bytes. External custody and authentication of the host remain separate concerns.

```bash
set -euo pipefail
export CHORD_TARGET=review/agent-20-environment-reverification
export CHORD_BASE=3f8e985f5cf35e951eef975e0f77be08ccadd101
export CHORD_CANDIDATE="$(git rev-parse HEAD)"
export PYTHONDONTWRITEBYTECODE=1
evidence_dir="$(mktemp -d)"
python3 -B scripts/provenance.py > "$evidence_dir/source.json"
for repeat in 1 2; do
  bash scripts/cloud-setup.sh --audit | tee "$evidence_dir/audit-$repeat.log"
  read -r run < "$evidence_dir/audit-$repeat.log"
  python3 -B scripts/audit_checks.py "$run"
done
python3 -B scripts/test_audit_evidence.py "$run"
python3 -B scripts/test_audit_completion.py
python3 -B scripts/test_sound_designer_fade.py
python3 -B scripts/test_provenance.py
bash -n scripts/cloud-setup.sh
bash -n scripts/cloud-audit.sh
git diff --check "$CHORD_BASE" HEAD
```

Also repeat the existing online binding controls with the pinned godot-cpp and Oboe clones, and core-only Debug and Release CTest in separate empty build directories. Independently compare the four objects, archive, two executables and six depfiles across audit roots. Compare the completed records with the missed-dispatch and interrupted records. [Build and dependency commands](ENVIRONMENT_REVERIFICATION.md#native-and-dependency-builds)

**NATIVE-REV-001 remains open with native engineering.** GCC Release reproduced the `-Wstringop-overflow` warning at `native/src/harmony.cpp:274`. Its count invariant and native acceptance decision remain separate. Independent verification must precede any decision to close INF-REV-005. The evidence covers the Linux native subset, two sampled binding objects and the listed Godot suites. Full extension link/load, Windows integration, smoke, recording playback, Android build/export/device, human listening and iOS remain unverified.
