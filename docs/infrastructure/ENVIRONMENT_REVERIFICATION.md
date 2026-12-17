# Phase 7.2 independent environment reverification

**CHANGES REQUIRED · Keep INF-REV-005 open.** Agent 20 reviewed [PR #19](https://github.com/ararhenriques/Chord-Lover/pull/19) at `b575d8e9b23058b0b4491b46ce9af74f35748763`. Eight original corrections passed within their stated scope. ENV-REV-002 remains partial. A clean dependency list can accompany a different executable, and the audit can announce success with a required suite still blocked (ENV-REV-010). Two genuine Sound Designer failures also need investigation (ENV-REV-011).

Platform engineering should correct the compiler and completion checks and return a new candidate for independent replay. Hold Phase 7.2 acceptance and affected 7.4 builds. Preserve the failing runs alongside successful repeats. The native warning has a separate owner and gate.

## Candidate and evidence boundary

The initial cloud checkout was at `7f7aa483ff8c46e202ce0271b4da6070b1be8307`. I used a separate full clone of `https://github.com/ararhenriques/Chord-Lover.git`, fetched the branches and pull heads, and compared GitHub PR metadata, remote advertisements, local refs and ancestry. I created `review/agent-20-environment-reverification` there and verified empty status including ignored files before testing and before writing this report.

| Stack | Verified head | Target and scope |
|---|---|---|
| main | `44372c62f73ed4c95b87f30de1d66fa687dcd0f0` | Base of [#17](https://github.com/ararhenriques/Chord-Lover/pull/17) |
| #17 · infra/agent-17-environment-management | `b0ab0027228b75d0f37a97ff2037d990bfe1b4b0` | main, 12 files |
| [#18](https://github.com/ararhenriques/Chord-Lover/pull/18) · review/agent-18-environment | `2569e4ff7cf61a20d8d584724682290c4b9b9190` | #17, one review document |
| #19 · remediation/agent-19-environment | `b575d8e9b23058b0b4491b46ce9af74f35748763` | #18, five commits, 16 files, +1,158 / −121 |

No assigned SHA discrepancy. #18 is the merge base and fifth first-parent ancestor. Candidate tree `e610d4b72aa047078f613f090216c19a32c73658`. I compared all 120 files with commit blobs and recomputed the sorted source manifest SHA-256 `ef007f64195f9a8ad2241b47b98065e5a570c3168079fbd763561945732f8d8f`. The diff covers CMake, five documents, two GDScript test counters and eight scripts. The earlier review is unchanged.

I applied [AGENTS.md](../../AGENTS.md), the [architecture](INFRASTRUCTURE_ARCHITECTURE.md#capability-and-result-contract), [plan and mandatory controls](INFRASTRUCTURE_IMPLEMENTATION_PLAN.md#mandatory-review-controls), [review](INFRASTRUCTURE_REVIEW.md) and [reverification](INFRASTRUCTURE_REVERIFICATION.md). The requested requirements document lives at [docs/ENVIRONMENT_REQUIREMENTS.md](../ENVIRONMENT_REQUIREMENTS.md). I checked it against [setup](../CLOUD_SETUP.md), the [matrix](ENVIRONMENT_CAPABILITY_MATRIX.md), [procedure](ENVIRONMENT_PROVENANCE.md), [initial verification](PHASE_7_2_VERIFICATION.md), [original findings](ENVIRONMENT_REVIEW.md), [remediation](ENVIRONMENT_REMEDIATION.md), build definitions, scripts, tests and source. The remediation report covers implementation commit `404e236`. PR #19 separately reports the final head. Neither supplied independent credit.

**Host.** Non-root Debian 13 x86_64, Git 2.56.1, Python 3.12.14, G++ 14.2.0 (Debian 14.2.0-19), GNU ar 2.44, timeout 9.7, tar 1.35, official Godot 4.7.2 stable ed1daf0bf. G++ SHA-256 `6b3696e4dcb85e1c949c732a02befa50e3983ecf94ce7e8e58d9d503b954b79d`, Godot `8d106cbe6144c2dc7e881d61d2429c1a8a76e6b22ef48bd5e48dcf934953f71e`. User-local CMake 3.31.6 and Ninja 1.13.2 were separate from the audit PATH. No privileged setup. **Specialized Daybreak assessment BLOCKED** because access was denied and the workspace reported ineligible. No scan ran. The results below come from local development checks and synthetic fixtures.

## Reproduction and independent runs

Use a clean private LF checkout at the reviewed SHA with both target refs fetched. Keep logs and each build outside the checkout. Use separate verified dependency clones at the exact pins below. Run the audit before adding CMake and Ninja to the build shell.

```bash
set -eo pipefail
export CHORD_TARGET=review/agent-18-environment
export CHORD_BASE=2569e4ff7cf61a20d8d584724682290c4b9b9190
export CHORD_CANDIDATE=b575d8e9b23058b0b4491b46ce9af74f35748763
export PYTHONDONTWRITEBYTECODE=1
work=$(mktemp -d)
python3 -B scripts/provenance.py > "$work/source.json"
bash scripts/cloud-setup.sh --audit | tee "$work/audit.log"
python3 -B scripts/test_audit_evidence.py "$(head -1 "$work/audit.log")"
python3 -B scripts/test_provenance.py
bash -n scripts/cloud-setup.sh
bash -n scripts/cloud-audit.sh
git diff --check "$CHORD_BASE" HEAD
```

Preserve failures and use a fresh work directory for each repeat. Times below are UTC from independent run.json records. Counts are PASS / FAIL / BLOCKED / SKIPPED.

| Start | Run ID | Exit and counts | run.json SHA-256 |
|---|---|---|---|
| Dec 14 2026 03:32:39 | `48693513-bc31-457c-9257-f61b63db670a` | 1 · 13/1/1/2 | `955a842ee0b4991e573ff46d5f8e87192ef1122abb72dde90bf38efc037f62ee` |
| Dec 14 03:33:17 | `2bebc7ce-560a-473d-95d3-2b4760b4c277` | 1 · 13/1/1/2 | `c8ef2dcee8d402e3adfd0a0e147562d715083e0136d379a60e23fdefef27e5e4` |
| Dec 14 03:33:30 | `5069cd85-55fa-43b4-9e35-997773901033` | 0 · 15/0/0/2 | `c8ee0185ce71f41f3c379f2f77e2a8b125729f9f989a7dc8fd0fe2314d30c790` |
| Dec 14 03:33:44 | `1cd5feaa-835c-44bb-b7cd-8a5f2156533a` | 0 · 15/0/0/2 | `ce8b87aebafe96f10e02923471f249d80efc7b8f0f492e4d4a9e0d1e4487a9ab` |
| Dec 17 02:59:36 | `54474340-21a7-4b51-92a5-da8069612378` | 0 · 15/0/0/2 | `2199ace2bbb0b6a0caa822864ea61d3d6311122c085c2e8a7d7335cc50d7af95` |

Three runs reproduced Agent 19's counts, source digest and WAV. Run IDs, timestamps and private paths vary. All five retained the same ordered 17 checks. I rehashed resolved tools, copied inputs and ten command logs per run, plus all 25 build and 11 generated files per completed collection. Native tests exited zero with their completion marker. Import produced the class cache and both expected textures. The 13 ERROR lines on each successful run matched the three known missing Linux mapping diagnostics. The Android build-tools notice earns no SDK credit. Gesture ran 202 checks. Icon loaded the SVG and wrote the expected 512×512 preview. Successful Sound Designer runs loaded the save texture and reported 83 checks. Verbose suite logs show script loads, completion and OpenXR removal before exit zero.

The [provenance regressions](../../scripts/test_provenance.py) passed 16/16 and [evidence regressions](../../scripts/test_audit_evidence.py) passed 7/7 on the unaltered third run. Both passed on repeat. Both Bash syntax checks and whitespace checks on all three PR ranges passed. Original and manipulated records remained separate.

### Native and dependency builds

```bash
python3 -B scripts/test_build_inputs.py "$GODOT_CPP_SOURCE" "$OBOE_SOURCE" --online
for cfg in Debug Release; do
  mkdir "$work/tmp$cfg"
  export TMPDIR="$work/tmp$cfg"
  cmake -S . -B "$work/$cfg" -G Ninja -DCMAKE_BUILD_TYPE="$cfg" \
    -DCHORD_LOVER_BUILD_GODOT_EXTENSION=OFF -DCMAKE_EXPORT_COMPILE_COMMANDS=ON
  cmake --build "$work/$cfg" --parallel 2
  ctest --test-dir "$work/$cfg" --output-on-failure
  ninja -C "$work/$cfg" -t deps > "$work/$cfg.deps"
done
```

Debug and Release each passed 1/1. Release reproduced the warning assessed below. I parsed six GCC rules, compared targets, sources, lists and hashes, and matched the ordered local inputs against both native Ninja builds. The audit recorded ten local and 295 system paths, zero generated. The native build definitions match the four hand-listed core units today.

| Primary under native/ | Depfile → target | Audit inputs |
|---|---|---:|
| src/harmony.cpp | harmony.d → harmony.o | 189 |
| src/sample_data.cpp | sample_data.d → sample_data.o | 287 |
| src/synth_engine.cpp | synth_engine.d → synth_engine.o | 278 |
| src/wav_recorder.cpp | wav_recorder.d → wav_recorder.o | 258 |
| tests/core_tests.cpp | core_tests.d → core_tests | 294 |
| tools/render_demo.cpp | render_demo.d → render_demo | 252 |

Independent shallow fetches, direct verifier calls, sorted path/hash recomputation and disconnected CMake reports agreed. The [build regression](../../scripts/test_build_inputs.py) passed online, including offline refusal for missing inputs. Host ANDROID selection exercised both dependencies only.

| Input | Revision or size | SHA-256 manifest |
|---|---|---|
| godot-cpp | `60b5a4196de8442b43b32ba68ebe1e79cfcb762f`, 188 files | `7816948d6a13fbc336243fd32cb7cd5cf5bf40f5295332229934530d3790cdea` |
| Oboe | `a81bb9f87d4105b84b682685d3bfbb5beca371d1`, 1,227 files | `5e6e6a9d7a0d49b9d8fdf405251e3af7da27d5bada570455428971cbab015357` |
| Two fresh Debug binding trees | 2,002 files each, sorted SHA-256 lines rooted at gen | `7e43af02db58bb5e4ba62befb8f19a8f3b0ae009c2af430346d1386695d2cc24` |

Live 4.5 advertised `27d9dd23c83871e0619fca5dc2cddfbfd69e926a`. Oboe 1.10.0 matched its pin. The generator and API digests matched the remediation record. Both sample.json files agreed on normalized compiler commands and input hashes. Their SHA-256 values were `e11c2707d617fcee4213e76a524e4c9fb1b0ee32e3d99903df2e9bea26f0075e` and `b47715c6f1cdd42349f48d076fe721ad5f6439d569c098a4361e1827a39b1332`. I rehashed all four objects. Debug paths differ and the objects have distinct digests. The first tree still matched in full. Only the intentionally modified audio_stream.cpp differed in the second after injection.

- register_types.cpp.o used 384 paths, including 32 generated, 54 pinned, six project and 292 system.
- audio_stream.cpp.o used 290 paths, including 34 generated, 55 pinned and 201 system.
- GCC warned about anonymous structs in binding headers and noted unrecognized Clang suppression options. The samples establish neither a full link nor a loaded module.

## Original findings

The dispositions cover the [original acceptance tests](ENVIRONMENT_REVIEW.md#findings-and-acceptance-tests) on the documented private, supervised Linux profile. Negative controls used disposable copies or process-local fixtures.

| Finding | Disposition | Expected result and independent observation |
|---|---|---|
| ENV-REV-001 · destination preservation | **PASS** | Require refusal without replacement. For both report names the original symlink, dangling symlink, hard link, distinct regular file and populated directory all stopped configure. Inodes, link counts, link targets and bytes survived. Both foreign source cases and linked _deps failed. The sentinel SHA-256 remained `88fae9bda31c24f99028ac222c7b751f413d52918db9459bc85b1e27de0757e3`. Clean dual reports had one link each. See interruption limits below. |
| ENV-REV-002 · translation units | **PARTIAL** | Require all six correct compiler records. The original harmony.d swap over render_demo.d, missing, renamed, doubled, empty, wrong target/source, omitted headers, changed source bytes, forced include with genuine depfile and substitute G++ were rejected. A clean depfile restored before first measurement hid a real extra include. See blocking replay below. |
| ENV-REV-003 · Godot evidence | **PASS** | Require real import, suite work, preview and shutdown. Empty or incomplete import, missing or damaged cache and either texture, markers alone, wrong counts or script, early truncation, absent, replaced or corrupt preview, substitute engine and exit-zero crash diagnostics failed. Benign zero-error text passed. Real failures were caught, including ENV-REV-011. |
| ENV-REV-004 · WAV and logs | **PASS** | Require byte identity at validation and final readback. In all five runs an independent request for 240,001 frames followed by another read reached EOF after 240,000 stereo PCM16 frames at 48 kHz, 960,000 PCM bytes, absolute peak 4,415 per channel. SHA-256 `d367fb8173e1f92440969bd6fbfe4656db02dbf919e1496099cbbc0b6418bf6c`. Another valid non-silent WAV, five bytes, truncation, deletion and one changed byte all failed even after rebuilding the artifact manifest. Edits to each of ten logs failed. |
| ENV-REV-005 · source graph | **PASS** | Require a genuine descendant and current pinned base. A synthetic detached child passed. Parentless same-tree commit, replacement, ordinary and linked-worktree common grafts, nine Git environment overrides, wrong base, stale tracking and moving both tracking and advertisement while retaining the old base all failed. A correctly refreshed control passed. Independent PR selection remains essential. |
| ENV-REV-006 · generated inputs | **PASS** | Require pinned generation and refuse drift. Both clean samples matched. Editing generated audio_stream.cpp failed the build before object replacement. Reconfiguration and custom API version_patch=18 on fresh and used roots failed. Applies to the sampled default 64-bit single-precision configuration. |
| ENV-REV-007 · ordering | **PASS** | Require both checks before dependency evaluation. Fresh and cached Git smudge fixtures for godot-cpp and Oboe changed dependency CMakeLists.txt. Configure rejected dirty inputs without printing either injected marker or publishing a report. Fixed-HEAD hidden edits to the generator and Oboe CMake also failed. Git filters themselves still run during checkout. |
| ENV-REV-008 · supervision | **PASS** | Require bounded group termination and retained failure. The supplied 0.5 s control stopped in 2.53 s. In run `a41bb915-449d-45f4-805f-4efbcd3d7fc2` a TERM-resistant shell, nested shell and two sleeps stopped in about 2.36 s from PID logging with a 0.35 s deadline and 2 s grace. All four /proc entries disappeared. Compile recorded −9 and FAIL, archive and later work remained BLOCKED. |
| ENV-REV-009 · guidance | **PASS** | Require a safe partial-state decision and correct prerequisites. Walked the fresh authorized setup plan, synthetic partial build and rootless path. Fresh outputs passed the guard. Partial state exited 4 before cache creation and preserved the sentinel. Preserve failed paths and retry in new roots. Python 3.9+ and Git are explicit for extension builds and auditing. The 4.7 installer alone cannot supply the pinned 4.7.2 audit. Only gesture, icon and Sound Designer run here. |

### ENV-REV-002 · High · Remaining blocker for 7.2 and INF-REV-005

[verify_rules](../../scripts/audit_checks.py#L53) independently asks GCC for the expected dependencies. It first hashes the existing executable alongside that comparison. It has no independent binding between those bytes and the earlier compiler invocation.

In a copy of a successful run, repeat the recorded link-demo compiler command in build, preserving the clean render_demo.d. Link again with the same pinned compiler and `-include sys/utsname.h`. The emitted dependency list includes the extra header and fails replay as expected. Restore only the saved clean depfile before calling verify_rules. The changed executable now passes. I repeated clean, forced and clean links in the same directory. The executable digest prefixes were `86f4d3fa`, `4bbebccd`, `86f4d3fa`. The dependency digests began `9615051c` and `3f53d6f0`. In another copy, collecting rules and artifacts after that substitution passed check_retained and all seven evidence regressions. An already trusted earlier output digest correctly rejected the change.

This is a simulated stale pairing before collection. I saw no such substitution in the clean runs. The procedure assumes trusted tools and no other writers. Nevertheless, its claimed actual-input check cannot distinguish these two builds from the depfile alone.

**Correction and independent acceptance.** Platform engineering should capture the executed arguments, inputs, depfile and output together at each producing step, compare them with the reviewed plan, and verify the same digests through use and collection. For a claim covering substituted records, independently rebuild under controlled paths and compare reproducible outputs or provide equivalent independently verified compiler evidence. Repeat the forced-header case with a clean-looking rule, swap an object and replay the untouched six units. Only the actual approved build may pass.

### ENV-REV-010 · High · Incomplete execution can receive a success result

**Blocks Phase 7.2 result acceptance.** The [runner](../../scripts/cloud_audit.py#L182) prints success after collection without validating every planned result. [check_retained](../../scripts/audit_checks.py#L128) derives expected logs from whichever rows have a command. The [regression reader](../../scripts/test_audit_evidence.py#L17) checks names and statuses but does not require a zero exit for each command.

- After importing cloud_audit and fixing the original PLAN, replace only its in-memory SUITES dispatch dictionary with a copy omitting sound_designer. Call audit in a fresh private root with the normal pinned preflight and actual remaining commands. Run `7ecfdda0-ea2c-495a-9c6b-03a32426c2f0` returned normally, printed `PASS Linux subset` and marked artifacts PASS. Sound Designer remained BLOCKED with reason `not reached`. This simulates a missed dispatch. All ordinary runs dispatched the suite.
- In separate copies of the fifth successful record, keep native status PASS and either remove its exit or change it to 7. Both passed check_retained and all seven regressions. Removing native command, exit, log digest, log file and corresponding manifest entry together also passed. Deleting the entire native row or marking smoke PASS correctly failed regression setup. Actual nonzero command exits failed during execution.
- I sent TERM and KILL separately at entry to the second retained check. Run `f079814e-eab9-4996-8fc3-765f69293c00` saved artifacts FAIL with KeyboardInterrupt. Run `0f15e705-098e-43be-9acb-aec5defe6c68` retained BLOCKED/interrupted. Neither issued success. These controls distinguish interruption from a missing dispatch.

**Correction and independent acceptance.** Platform engineering should validate the persisted result against an independently specified list of required internal and external checks before announcing success and again when reading evidence. Require each external command, correct arguments, zero exit, expected output and matching log. Enforce the two supported skips and reject duplicate or missing rows. Retest all omissions, contradictory exits, false skips, both signals and a complete clean run. No incomplete case may print success or exit zero.

### ENV-REV-011 · Medium · Intermittent Sound Designer failure

**Hold repeatability credit for this suite before Phase 7.2 sign-off.** Repeat the unmodified audit in new roots. Runs one and two returned exit 1 at [sound_designer_test.gd lines 173–176](../../godot/tests/sound_designer_test.gd#L173) on “holding a non-Filter/EQ FX slider fades the screen”. Both logs hashed to `91b0126c055889e89d40a192532046b2758a9b87d59ee5f1debd30de81a9c029`. Artifacts stayed blocked. Three subsequent audits passed. Four additional isolated imports and Sound Designer runs at default timing and four at fixed 60 fps all passed. Those diagnostic runs do not erase the failures.

The test waits 0.16 s for a [0.12 s tween](../../godot/scripts/sound_designer.gd#L1246). Frame scheduling is plausible. The logs do not establish the actual alpha or active flag at failure. The remediation only adds counting around this test. No causal attribution to that change or demonstrated UI regression follows.

**Correction and independent acceptance.** Godot QA should capture frame deltas, tween progress, alpha and active state, separate completion from any timing requirement, and use a bounded check that still detects a stalled or incorrect fade. Replay clean imports and full audits under normal and delayed frames. Require repeatable completion and a failing stalled-fade control before relying on this result.

## Build and trust limits

- [Publication](../../scripts/build_inputs.py#L61) is exclusive per name. TERM immediately after the first link left a two-link report. TERM before the second link left a single-link Oboe report and an unpublished sibling. A late second destination survived unchanged. Reconfiguration refused all three roots. Treat partial sets, staging and failed configure or generation as incomplete. A report describes source verification only. Require a successful build and both expected reports for dual selection. No foreign file was lost. A future consumer that treats report presence as completion would need an explicit set completion check.
- A fresh configure is required after regeneration requests. Keep extension outputs empty and link-free, use private build roots supporting hard links and disable Python bytecode throughout. Existing incremental and multi-configuration workflows need their own replay. Compare compiler inputs per configuration. The core-only Debug and Release checks do not verify Release bindings.
- Tool hashes, asset and cache hashes, exact verbose lines and assertion counts deliberately narrow compatibility. The successful official logs matched. A different valid build, locale, output format or imported byte representation may require reviewed updates. Review raw diagnostics through shutdown. Do not relax checks solely to obtain a pass.
- Preflight executes version probes before enforcing fingerprints. The host, Git configuration, compiler subprograms, system headers and other tools require independent trust. The audit checks the selected target and cannot discover a mistaken assignment. Timeout evidence covers supervised commands in their process group. It does not establish cleanup for escaped sessions, every preflight subprocess or unattended execution. No external custody or resistance to wholesale evidence replacement was demonstrated.

## Native engineering follow-up · NATIVE-REV-001 · Medium

**Reproduced warning and unchecked public input contract. No demonstrated runtime fault in the reviewed path.** Release GCC 14.2 reported `-Wstringop-overflow` at [harmony.cpp:274](../../native/src/harmony.cpp#L274), one byte at offset 12 of a 12-byte array. The code predates #19. [Chord](../../native/include/chord_lover/harmony.hpp#L78) exposes a mutable size_t count separately from 12 MIDI slots. Public smoothest_voicing checks degree 1 and zero counts. It does not bound either count by capacity. The MIDI range check limits pitch only. A count over 12 could index outside the array in reads, rotations, scoring or the reported write. The previous chord also needs a bound.

Current production calls go through stable_voicing_for_degree. Degree must be 1–7. Both chords come from internal formulas of three to six notes, including six-note extensions despite the header's five-tone comment. Inversions preserve the count. [SynthEngine](../../native/src/synth_engine.cpp#L528) expands after voicing and clamps requested counts to capacity. Direct calls elsewhere were tests. I found no current application route supplying an oversized count.

An external C++17 harness linked unmodified harmony.cpp with `-O2 -g -D_GLIBCXX_ASSERTIONS -fsanitize=address,undefined -fno-sanitize-recover=all`. All 63,000 combinations of 12 tonics, two families, seven degrees, 25 colors, octaves −1/4/8 and inversions −128/−1/0/1/127 completed with maximum six notes. All 169 valid target/previous size pairs from 0 through 12 completed without a sanitizer or assertion failure. No intentional invalid memory access was run. This is a bounded sample.

**Assignment and deadline.** Native engineering should define and enforce both count invariants before indexing, reconcile the formula comment and have independent QA test zero, capacity and safe rejection of oversized counts on each argument, plus supported voicings under checked and optimized builds. Resolve before widening callers or accepting the affected M0 native safety evidence. Escalate under OD-027 if a critical reachable defect is established. No required environment execution was shown invalid by this warning.

## INF-REV-005 and remaining gates

**INF-REV-005 · PARTIAL, keep open.** The separate read-only path, exact pins, hidden cache edits, moved fixture ref, untracked header, ignored stale add-on SO, generated comparisons and foreign sentinel checks met their respective expectations. I also placed an ignored stale.so in a disposable candidate clone. Verification rejected it and accepted the restored clone. Actual compiler coverage remains incomplete under ENV-REV-002. Require independent replay on the corrected SHA before 7.2 provenance acceptance and affected 7.4 builds. ENV-REV-010 and 011 also require disposition before overall sign-off.

- Preserve V2-I-01/02 before I-03, M0 characterization under V2-001/T-02, all eight V2-P-01 through 08 families and indirect baselines before changes. Full isolation, sanitizer lanes, fast UI, rate/block coverage, pitch, envelope, spectra, silence and independent writer checks remain outstanding.
- M1 retains V2-A-01/F-02 ownership and atomic admission before A-03 and capture, F-01 before import and A-05 before destructive changes. Compare accepted commands, patch versions, loss and interruptions against PCM in memory under A-04 before V2-007/022 persistence. Reopen under T-03/04. [SPEC-REV2-001](../planning/SPECIFICATION_CORRECTIONS.md#spec-rev2-001) still requires OD-008 rules, bidirectional Pattern/arp traces and a failing stale-attack control before M2 timing approval.
- No Windows/MSVC, full GDExtension link or load, smoke, recording playback, Android cross-build, export, install, device, listening or iOS credit. The two Linux skips lack a mapped extension. Retain Windows native stack overflow and recording shutdown crash as unresolved. For recording-related work run the exact AGENTS.md Windows regression through shutdown with saved-WAV progress, synchronized piano, event-only fallback and legacy audio-only progress. Retest the updated APK on connected devices. Verify packaged and loaded identities independently and preserve V2-I-04 release hardware evidence.
- INF-REV-003 precedes shared writes or live adoption, 004 precedes dependent cleanup or live evidence transfer, and 006 precedes 7.6 knowledge acceptance. Provisional C/A/A/A grants no activation. Only the owner merges and authorizes release. OD-027/V2-027 bars critical waivers for loss or corruption, reproducible supported crashes, stuck notes or uncontrolled output, restart-required route failures, critical memory or security defects and missed approved critical performance targets.

**Review scope.** The staged comparison against the reviewed candidate adds only this report. Changed-file and whitespace checks passed. All prior reports, application sources and other branches remain unchanged.
