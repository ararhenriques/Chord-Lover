# Phase 7.2 targeted environment corrections · Agent 28

The two Agent 27 counterexamples now fail on the supported Linux profile. The implementation replay below used `794a4953901f47a38be9057d1d85633060e7806d`, based on `b95ab767f27c4ad506c66a9fa2a109c5cbdee402`. The PR head also carries the portable Linux process observer and the duration-independent interpolation checks described below. Use the assigned full PR head for independent replay. The phase owner retains the Phase 7.2 and affected 7.4 gates. [Independent findings in PR #26](https://github.com/ararhenriques/Chord-Lover/pull/26)

## ENV-REV-010 · Coverage evidence

The previous final validator reconstructed the commands, products and source revision but inspected only the Linux mapping in the capability inventory. A receipt could therefore authenticate bytes that omitted required evidence.

The publisher now checks the staged record against the same preflight contract the standalone reader enforces after checking the receipt. The record must carry the exact godot-cpp and Oboe pins and all five boolean capabilities. Native, render and script probes must support the completed rows. The adb probe must agree with the tool inventory, and the verified mapping must support the two skips. The missing-lane list and the Linux verification limitation must match the declared scope. The verifier checks the private profile and temporary paths, rootless UID, positive free-space reading, tool roster, recorded tool identities, host, extension inventory, mapping and source identity. Pins in this audit identify approved inputs. The separate dependency checks below verified their actual bytes.

| Replay | Observed result |
|---|---|
| Run the real preflight and delete only `environment.pins` on the assigned base | Publisher and CLI reader both exited 0. False-pass run `071f646b-e60b-4e03-bf73-8235888ad468` retained 15 PASS and two skips. |
| Repeat the same collection fault on the implementation | All ten commands ran. Final validation refused the pins, marked artifacts FAIL, saved an incomplete record and withheld the receipt. Run `e0f3ff32-c576-4f61-8b04-f0bdc2bb85f6`. |
| Remove both pins from an intact completed record and recompute its receipt | Standalone reader exited 1 with `missing or unapproved preflight dependency pins`. It also rejected the original false-pass record for that reason. |
| Change or remove either pin, delete or truncate coverage, contradict a probe, substitute a numeric boolean, omit a tool, alter its version or invent an extension | Retained-record regressions exercise the reader with a matching receipt for each altered record. |

The audit's missing Release lane describes its own debug-style compilation. The separate CMake Release run below has its own build and test evidence.

## ENV-REV-011 · Interpolation and time

The previous endpoint predicate tolerated late frames, but an idle interval and a final assignment satisfied it. The application already requests 120 ms fades. The change is confined to the Sound Designer test and its evidence expectations.

| Criterion | Observation in both directions |
|---|---|
| Interpolation | Start a second drag and release through the real handlers. Before yielding a frame, step each running tween by 5 ms. Require forward progress on every interior sample, a sample in each third of the opacity range, and no reversal after reaching the target. Continue stepping for up to 1 s of simulated time so a slower fade can demonstrate interpolation in both directions. |
| Duration | Record the first target sample and the step that finishes the tween. Each must fall in 115–125 ms of simulated time. The correct endpoint first appeared at 120 ms and the tween reported completion at 125 ms. |
| Eventual completion and interaction | A separate hold and release run on actual SceneTree frames. Each must finish the original tween with the specified alpha and active state inside the existing 1 s wall-clock and 240-frame bounds. The slider and surrounding controls retain their mouse-filter assertions. |

All four clean fresh-import schedules passed 87 checks at default scheduling and at fixed 60, 10 and 5 fps. Isolated application copies supplied the six negative controls. The half-second jump passed all 83 checks on the base. Both the half-second and on-time jumps now fail interpolation on hold and release. The 120 ms jump passes the duration criterion, isolating the interpolation failure. The first timing probe stopped at 130 ms and could leave a slow hold incomplete before the release control. The final probe observed that the 60 ms and 600 ms fixtures interpolated in both directions. Each failed only the duration assertion. A 0.6 endpoint and paused tweens fail the natural hold and release checks. The private suite logs contain sample values, simulated timing, observed frame counts and the failure messages.

## Reader cancellation and binding diagnostics

TERM previously ended the standalone Python reader while its independent compiler ran in a new session. The CLI now unwinds through group cleanup. Compiler dependency probes and rebuild commands both use the Linux subreaper, group kill and reap logic. The regression waits for an actual cc1plus in the reader's private rebuild. It verifies a nonzero exit, absence of the observed PIDs and group, removal of the temporary replay directory, intact run and receipt, and absence of verifier success.

The first process observer used a kernel-optional children file. It missed the compile and let a normal audit finish. The replacement checks the process name, group leader's parent and rebuild directory. In a replay of the standalone reader it observed PIDs 13452, 13453 and 13454 and verified cleanup. A separate TERM during the audit's real compile left run `550dcc11-dbc2-4cd5-b621-7a4a39d5967c` incomplete with compile FAIL, archive BLOCKED and no receipt. Forced process death can prevent Python cleanup. The audit's existing final-validation KILL control tests incomplete publication.

Git status can expose a smudge directly or raw blob comparison can catch its changed bytes. The old binding harness required the first diagnostic. For each dependency and each fresh or cached configure the harness now requires a nonzero verifier result, a new private failure file identifying CMakeLists.txt, the injected marker present in source and absent in output, and no evaluated dependency build directory or published input report. Cached controls hide the status change to exercise raw-byte verification. Both diagnostic paths occurred in the online replay. Dependency verification code is unchanged.

## Linux validation and evidence

| Check | Implementation replay |
|---|---|
| Full audit and standalone reader | Run `a754334c-188c-4cb7-ad30-6c8e041fe54c`, 15 PASS, two SKIPPED, ten zero command exits. Receipt `0ac66be9d6112d51bc31949b33c1516aced7c4204a6b7d17a12a4864f4139d70`. Six depfiles, 25 build files and 11 generated Godot files. |
| Godot and WAV | Fresh import, 202 gesture checks, icon preview and 87 Sound Designer checks. The verified WAV contained 240,000 stereo PCM16 frames at 48 kHz with SHA-256 `d367fb8173e1f92440969bd6fbfe4656db02dbf919e1496099cbbc0b6418bf6c`. |
| Debug and Release native | Separate clean Ninja builds with the extension disabled. CTest passed 1/1 in each. Release reproduced the warning at `native/src/harmony.cpp:274`. NATIVE-REV-001 stays with native engineering. |
| Dependency identities | godot-cpp `60b5a4196de8442b43b32ba68ebe1e79cfcb762f`, 188 files, manifest `7816948d6a13fbc336243fd32cb7cd5cf5bf40f5295332229934530d3790cdea`. Oboe `a81bb9f87d4105b84b682685d3bfbb5beca371d1`, 1,227 files, manifest `5e6e6a9d7a0d49b9d8fdf405251e3af7da27d5bada570455428971cbab015357`. |
| Binding samples | Separate online and disconnected regressions passed. Each pair of fresh generations agreed on `7e43af02db58bb5e4ba62befb8f19a8f3b0ae009c2af430346d1386695d2cc24`. Normalized commands and input sets matched for the 384-input adapter and 290-input generated binding objects. The drift control refused recompilation. |
| Provenance and interruption | All 16 provenance regressions passed, including the TERM-resistant process group. Completion controls cover omission, changed staging, missing pins, TERM and KILL. Both shell entry points passed syntax checks. |

A second full audit passed publication and readback with 45 external stop/resume cycles on the actual Sound Designer engine process. Run `ca7fd4b6-c7d3-4bd1-988c-c2f4d631372a` observed a 131 ms maximum frame delta on hold and 189 ms wall time on release. The five completion controls exited unsuccessfully as intended. The KILL record retained artifacts BLOCKED. The other four retained artifacts FAIL. All five lacked a receipt. The first evidence-suite run had one observer failure on this kernel. Its corrected standalone case passed on the same intact record. The PR records the complete replay on its final head.

Private workspace evidence includes the base false passes, the historical and corrected observer attempts, run JSON and receipts, failed staging, command logs, native builds, binding samples, and all mutated fade fixture projects. `records.txt` in the evidence bundle indexes retained records by run ID and SHA-256. Raw profiles and builds stay outside the PR. The earlier independent reports remain at their original Git blobs.

## Independent replay

1. Obtain the assigned full PR head SHA independently. In a private complete clone, fetch the two named refs, compare both advertisements with the assignment, and check out the candidate on its recorded branch. Set `CHORD_TARGET=review/agent-27-environment-reverification`, `CHORD_BASE=b95ab767f27c4ad506c66a9fa2a109c5cbdee402` and `CHORD_CANDIDATE` to that assigned SHA. Keep a consistent tool search path between publication and readback. The reviewed profile used rootless x86_64 Linux, Debian G++ 14.2.0-19, Godot 4.7.2 ed1daf0bf, and separate CMake 3.31.6 and Ninja 1.13.0 tools for CMake runs.
2. Run the commands below with fresh output directories. Set `work` to a private directory outside the checkout and the two dependency variables to absolute clean checkout paths. Preserve each failed attempt as well as the successful records. Check exits and full logs. The completion and fade harnesses intentionally run failing child processes.
3. Configure separate Ninja Debug and Release builds with `-DCHORD_LOVER_BUILD_GODOT_EXTENSION=OFF`, build both and run CTest with `--output-on-failure`. Inspect binding manifests and sampled objects. Repeat the irregular-frame audit and cancel a reader during a real rebuild. Compare the reported PID group, temporary directory, run bytes and receipt.
4. Hold INF-REV-005, Phase 7.2 and affected 7.4 builds pending independent review of the assigned head. The smoke and recording suites require a mapped extension. Windows, Android build/export/device, full extension link/load, recording playback, listening, sanitizers and iOS remain outside this evidence. The audit depends on trusted tools and current source and target access. It can check the shape of historical free-space and UID measurements. It cannot reconstruct the earlier disk state or establish external custody.

```bash
set -euo pipefail
export CHORD_TARGET=review/agent-27-environment-reverification
export CHORD_BASE=b95ab767f27c4ad506c66a9fa2a109c5cbdee402
: "${CHORD_CANDIDATE:?supply the independently assigned full SHA}"
: "${work:?supply a private evidence directory outside the checkout}"
export CHORD_CANDIDATE PYTHONDONTWRITEBYTECODE=1
branch=remediation/agent-28-environment
for ref in "$CHORD_TARGET" "$branch"; do
    git fetch origin "refs/heads/$ref:refs/remotes/origin/$ref"
done
test "$(git ls-remote --exit-code origin "refs/heads/$CHORD_TARGET" | cut -f1)" = "$CHORD_BASE"
test "$(git ls-remote --exit-code origin "refs/heads/$branch" | cut -f1)" = "$CHORD_CANDIDATE"
test "$(git rev-parse HEAD)" = "$CHORD_CANDIDATE"
python3 -B scripts/provenance.py > "$work/source.json"
bash scripts/cloud-setup.sh --audit | tee "$work/audit.log"
read -r record < "$work/audit.log"
python3 -B scripts/audit_checks.py "$record"
python3 -B scripts/test_audit_evidence.py "$record"
python3 -B scripts/test_audit_completion.py
python3 -B scripts/test_sound_designer_fade.py
python3 -B scripts/test_provenance.py
python3 -B scripts/test_build_inputs.py "$godot_cpp" "$oboe"
python3 -B scripts/test_build_inputs.py "$godot_cpp" "$oboe" --online
```

The independent reviewer owns the acceptance recommendation. The implementation and validation leave NATIVE-REV-001 with native engineering.
