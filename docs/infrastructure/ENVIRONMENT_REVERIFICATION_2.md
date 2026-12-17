# Phase 7.2 environment reverification · Agent 27

**CHANGES REQUIRED** at `875381c29f13b2026a4e0fa9a8baf886fa77e9b6`. The compiler correction reproduced. Three clean Linux audits completed, including one with delayed frames. Two controls still received a false pass. The publisher and reader accepted a run missing its dependency pins, and the Sound Designer suite accepted a delayed jump with no fade.

| Finding | Independent disposition | Decision |
|---|---|---|
| ENV-REV-002 | **PASS** on the pinned Linux profile | All six depfiles and seven native products matched an independent build. The verifier rejected changed products even with a genuine restored depfile and consistent recollected hashes. |
| ENV-REV-010 | **PARTIAL, changes required** | The mandatory execution gate worked. A genuine terminal record with an incomplete preflight inventory still received a receipt and passed readback. |
| ENV-REV-011 | **PARTIAL, changes required** | Correct fades survived slow frames. Wrong endpoints and stalls failed. A stable-frame control with no interpolation passed the revised test and failed the previous one. |
| INF-REV-005 | **PARTIAL, keep open** | Direct verification of actual Linux inputs, dependency pins, generated files and stale-product rejection passed. The accepted record can omit both approved dependency identities. Hold Phase 7.2 provenance acceptance and affected 7.4 builds pending independent replay of that correction. |

## Candidate and procedure

I cloned the canonical HTTPS origin in a separate full checkout. GitHub PR metadata, the advertised candidate and base refs, and local history agreed. The clean review branch began at the assigned SHA. The tree was `e1c3a8f99448d9eb9b8931a990b2f135c6d31735`. The source manifest covered 124 files and had SHA-256 `5f2a07f96c7892f68b3f51ecbbd2cdeda430b3f6c4a6b444da8b9bd08040a281`. The seven changed paths in #25 cover the audit, tests and remediation report. The native and application sources had no diff. Agent 20's report retained SHA-256 `436a132be301384e54ab4de69627ea58f5e8bb97e2040faffa43811f77690217`.

| PR | Head reviewed | Role |
|---|---|---|
| [#17](https://github.com/ararhenriques/Chord-Lover/pull/17) | `b0ab0027228b75d0f37a97ff2037d990bfe1b4b0` | Original Linux evidence and capability boundaries |
| [#18](https://github.com/ararhenriques/Chord-Lover/pull/18) | `2569e4ff7cf61a20d8d584724682290c4b9b9190` | Acceptance challenges for 001–009 |
| [#19](https://github.com/ararhenriques/Chord-Lover/pull/19) | `b575d8e9b23058b0b4491b46ce9af74f35748763` | First corrections |
| [#24](https://github.com/ararhenriques/Chord-Lover/pull/24) | `3f8e985f5cf35e951eef975e0f77be08ccadd101` | Previous independent result and base of #25 |
| [#25](https://github.com/ararhenriques/Chord-Lover/pull/25) | `875381c29f13b2026a4e0fa9a8baf886fa77e9b6` | Candidate for this review |

I used the repository instructions, both infrastructure reviews, the original environment review and reverification, the second remediation report, the provenance procedure and the capability matrix. Earlier run results supplied test expectations. All observations below come from this review. The host was Linux x86_64, kernel 6.18.64, glibc 2.41, UID 1000, Python 3.12.14, Git 2.56.1, GNU ar 2.44 and GNU timeout 9.7. G++ 14.2.0-19 and official Godot 4.7.2 `ed1daf0bf` matched their pinned executable SHA-256 values. I supplied CMake 3.31.6 and Ninja 1.13.0 in a private tooling environment for the CMake checks.

Run the following from a fresh candidate checkout with its base tracking ref fetched. Set `godot_cpp` and `oboe` to the absolute paths of the two pinned dependency checkouts. Use separate output paths for every run. Read the first line of each audit log for the published record. Execute the reader before changing the checkout.

~~~bash
set -euo pipefail
work=$(mktemp -d)
export CHORD_TARGET=review/agent-20-environment-reverification
export CHORD_BASE=3f8e985f5cf35e951eef975e0f77be08ccadd101
export CHORD_CANDIDATE=875381c29f13b2026a4e0fa9a8baf886fa77e9b6
export PYTHONDONTWRITEBYTECODE=1
python3 -B scripts/provenance.py > "$work/source.json"
bash scripts/cloud-setup.sh --audit | tee "$work/audit.log"
read -r run_json < "$work/audit.log"
python3 -B scripts/audit_checks.py "$run_json"
python3 -B scripts/test_audit_evidence.py "$run_json"
python3 -B scripts/test_audit_completion.py
python3 -B scripts/test_sound_designer_fade.py
python3 -B scripts/test_provenance.py
python3 -B scripts/test_build_inputs.py "$godot_cpp" "$oboe" --online
~~~

## Complete clean audits

Expected in each new import and private profile — exit 0, 15 PASS, 0 FAIL, 0 BLOCKED and two SKIPPED. All three produced that result, issued matching receipts, and passed the standalone reader. The ten recorded commands were compile, archive, link-tests, native, link-demo, render, import, gesture, icon and sound_designer. Each exited with integer zero. Preflight, snapshot, inputs, WAV and artifacts also passed. Smoke and recordings were the only skips. The reviewed mapping contained Windows and Android entries only.

| Scheduling | Run ID | SHA-256 of published run.json |
|---|---|---|
| Normal | `27089cd1-5e50-48b4-afd4-37957c66cf45` | `bc58814f8e4e91f51565b9aeb8b38e30f25ffcdb755c78a1ca4bea815658337d` |
| Normal repeat | `af95a471-cccc-4652-a0d6-ff441da284c4` | `449cc206748032afc30112b98986feaea8ac6c8e10b95bffc6284229ded65fed` |
| 28 external stop/resume cycles on the audit's Sound Designer process | `c8f103ea-01de-45b4-911f-1dafd66819c2` | `c647e386dd73abbf736c9d65b2eee64756f233d6c81386095e3d03bdbd5c57f9` |

The first delay harness observed zero cycles and exited 1 although its audit exited 0. I kept that run as the normal repeat. The replacement harness checked the engine argv and the process's ancestry before each 90 ms stop. In the delayed run, hold reached 0.32 with a maximum observed delta of 138 ms. Release reached 1.0 in eight observed frames and 216 ms wall time.

I rehashed all 25 retained build files and 11 generated Godot files per clean run. The logs showed import completion, 202 gesture checks, the icon preview and 83 Sound Designer checks through shutdown. The preview SHA-256 was `132310d5fb20b949e7c90e61fca38999f2164a4c10b5ee9375aa621b9479608b`. For each WAV I requested 240,001 frames, received 240,000 stereo PCM16 frames at 48 kHz (960,000 PCM bytes), then read EOF. Both channel peaks were 4,415. SHA-256 was `d367fb8173e1f92440969bd6fbfe4656db02dbf919e1496099cbbc0b6418bf6c`.

## ENV-REV-002 · Compiler products

I extracted `native/` directly from the assigned Git commit, compiled the four C++17 core units separately at the shell, archived them with `ar rcsD`, linked both consumers, ran the tests and rendered again. I used the reviewed `-g -fPIC -I../native/include -MD` flags and mapped the new build directory to `.` for debug information. This build used neither the runner's command generator nor retained objects. Every depfile, object, archive, executable and the WAV matched all three audits byte for byte by SHA-256. I parsed each GCC rule and matched its target, ordered inputs, recorded output and producer/consumer hashes. The union contained 10 project paths and 295 system paths. The core build used zero generated source headers.

| Product | SHA-256 from the separate build |
|---|---|
| core.a | `05b5373ecbc64c9d1fe9d51e5745aafc00f18180ef587f10351fe147656e1980` |
| core_tests | `e9fd84ff97f41e68a369c55bcc8e64f0410ce348ecae3606eac7782158ab55ee` |
| render_demo | `31c6153e64ddbdf60ad768d0c8fc8da49349d5dbca76362ab63f031c77a3687f` |

| Independent or freshly executed negative control | Expected and observed |
|---|---|
| Link demo with an additional system header, then restore the saved clean depfile | Expect rejection despite a valid rule. The forced binary hashed to `3572cca909002aded34ebaf7c2f05a5a0bb89ef9090b38d33e5b76f9bbb78796`. The depfile had the extra header and changed from `9615051c…` to `3f53d6f0…`. After restoring `9615051c…`, independent replay rejected link-demo. |
| Recollect the changed executable's rule, producer, consumer and artifact hashes together | The fresh evidence regression still rejected it at link-demo. |
| Substitute wav_recorder.o for sample_data.o | Replay rejected compile. |
| Append one byte to core_tests | The altered executable still ran its tests and exited 0. Replay rejected link-tests. |
| Add an unrecorded source-header edit or an extra compiler argument to the recorded link | The header failed the local-input hash check. The argv failed the link-demo execution-record check. |
| Substitute, truncate, duplicate, omit or rename a dependency rule, or substitute the compiler | The fresh evidence suite rejected the cases, including wrong primary source and forced include. |

These checks establish agreement between supervised commands, retained bytes, verified source and a fresh build on the trusted toolchain. Byte equality alone cannot identify a different historical action that produced identical bytes.

## ENV-REV-010 · Execution completeness and retained metadata

The execution gate passed its positive and negative controls. Removing each of 17 rows, omitting a command or its entire log chain, substituting argv, supplying a missing, boolean or nonzero exit, contradicting PASS, and changing a permitted skip all failed validation. My separate checks covered exit 17 on archive, a missing render command, a skipped gesture, smoke marked PASS and render marked FAIL with exit 0. Changed logs, generated manifests, compiler evidence, receipts and duplicate JSON keys also failed. All 12 retained-evidence tests passed against this review's normal run.

| Live fault | Expected | Observed published result (PASS / FAIL / BLOCKED / SKIPPED) | Run ID |
|---|---|---|---|
| Omit Sound Designer dispatch | Nonzero, incomplete | 13 / 1 / 1 / 2. Suite BLOCKED, artifacts FAIL | `efb47e09-e653-4217-849a-0c82088a396a` |
| Alter staged native exit to 7 | Nonzero, incomplete | 14 / 1 / 0 / 2. Staged record differed from execution | `0dbbd5f5-86ee-442b-9552-deaae130f318` |
| TERM at final validation | Nonzero, incomplete | 14 / 1 / 0 / 2. Artifacts FAIL | `6cf0c76c-2470-4604-a70a-b98800de3316` |
| KILL at final validation | Nonzero, incomplete | 14 / 0 / 1 / 2. Artifacts BLOCKED | `a82735bb-df9d-4789-8fc4-2d9bc6bfcdd8` |
| TERM during real compile | Nonzero, incomplete | 2 / 1 / 12 / 2. Compile FAIL, archive BLOCKED, Python child return −2 | `15316e15-fa40-4513-9936-3e3eb99db265` |

Each interrupted or omitted-execution case retained an incomplete run.json and no receipt or final success message. The completion regression also checked rejection of all four of its interrupted or incomplete records by both validation entry points.

**Blocking counterexample.** The documented preflight inventory includes dependency pins. In an isolated collection-fault fixture, the real preflight completed and returned its ordinary inventory with the `pins` field omitted. The remaining runner, all ten external commands, final validator, receipt writer and CLI reader were the candidate's code. Expected a nonzero result identifying missing pin evidence. Both publisher and reader exited 0. Run `4a2b23af-9074-48f1-9931-d0dc0efa0bf6` has 15 PASS, two skips and SHA-256 `feec465277f466468cd9b7b172f65f7aca41c4bf0252bffd3918c23463841147`. Its receipt matches the bytes the publisher wrote. The fault preceded publication. In a separate in-memory check, removing the documented missing-lanes list and limitations also passed retained validation. The three clean records contain the correct metadata.

The validator rechecks source identity and the Linux mapping, but passes over the pins and the coverage declaration. Require the approved pin identities and the applicable coverage boundaries at both publication and readback. Repeat the missing-field test, a wrong-pin control, and an intact run. Keep the existing command, skip and interruption regressions. [Retained validator](../../scripts/audit_checks.py#L309) · [Documented record](ENVIRONMENT_PROVENANCE.md#provisional-run-record)

## ENV-REV-011 · What the fade test observes

I compared the previous and candidate test scripts against the same application. Each scheduling fixture started with a fresh unimported project. On the correct application the previous test passed at fixed 60 fps and failed the hold assertion at 10 fps. The corrected suite passed at default scheduling and at 10 and 5 fps. Hold/release finished in 3/3 and 2/2 observed frames respectively at those fixed rates. Pausing both tweens at 10 fps hit 240 frames with zero tween progress and failed both assertions. A 0.6 alpha endpoint completed the tweens and failed both assertions. The bounded frame check worked even when simulated frames advanced much faster than wall time. The outer audit also imposes a 90-second process timeout if frames cease entirely.

| Additional isolated application fixture | Previous assertion | Candidate assertion |
|---|---|---|
| Increase both non-immediate durations from 120 to 600 ms, fixed 60 fps | Exit 2, both assertions failed | Exit 0, 83 checks. Both endpoints reached after 37 frames, at 0.600 s of tween time |
| Same change at ordinary wall-clock scheduling | Exit 2, both failed | Exit 0. Release took 606 ms wall time |
| Hold the old alpha for 500 ms, then assign the final alpha in a callback, with no interpolation, fixed 60 fps | Exit 1, hold failed | Exit 0, 83 checks. Both endpoints recorded after 32 frames at 0.516667 s |

**Blocking coverage regression.** On the last fixture the interval holds the original alpha until the callback sets the endpoint in one step. A valid tween, eventual invalidation and a correct final alpha still satisfy the new predicate. The 1,000 ms wall and 240-frame ceilings bound execution, and the mouse-routing checks still run. The fixture demonstrates that endpoint and completion checks alone can miss the loss of interpolation. The candidate application itself retains its 120 ms tween and passed every clean run. The old historical failures have no frame telemetry to assign a specific cause.

Keep the slow-frame completion checks. Add a deterministic, sufficiently fine-step observation of progress in both directions that fails on a delayed jump. Under that schedule, establish and test the intended duration tolerance separately from the wall timeout. Replay unchanged, wrong endpoint, stalled, delayed-jump and slow-frame cases. [Test predicate](../../godot/tests/sound_designer_test.gd#L292) · [Application tween](../../godot/scripts/sound_designer.gd#L1282)

## Dependencies, native builds and eight prior passes

I fetched the two exact dependency commits in separate Git directories, compared their tracked file lists and recomputed the sorted path/hash manifests. The godot-cpp 4.5 branch advertised `27d9dd23c83871e0619fca5dc2cddfbfd69e926a`. Oboe's 1.10.0 tag advertised its approved pin. Clean online godot-cpp selection and disconnected dual selection produced reports matching independent verifier output.

| Dependency | Approved commit | Files | Manifest SHA-256 |
|---|---|---:|---|
| godot-cpp | `60b5a4196de8442b43b32ba68ebe1e79cfcb762f` | 188 | `7816948d6a13fbc336243fd32cb7cd5cf5bf40f5295332229934530d3790cdea` |
| Oboe | `a81bb9f87d4105b84b682685d3bfbb5beca371d1` | 1,227 | `5e6e6a9d7a0d49b9d8fdf405251e3af7da27d5bada570455428971cbab015357` |

A complete disconnected binding regression and a fresh complete online regression exited 0. In each pair of fresh Debug generations, 2,002 generated files shared SHA-256 `7e43af02db58bb5e4ba62befb8f19a8f3b0ae009c2af430346d1386695d2cc24` over sorted digest/path lines. Normalized compiler commands and input manifests matched. I independently rehashed the four sampled objects from the disconnected run. Their Debug bytes differed across roots, as expected from the recorded paths. After the deliberate drift test, only the second tree's audio_stream.cpp differed from its saved generated manifest, and its object still had the original digest.

| Sample | Total inputs | Generated | Pinned | Project | System |
|---|---:|---:|---:|---:|---:|
| register_types.cpp.o | 384 | 32 | 54 | 6 | 292 |
| audio_stream.cpp.o | 290 | 34 | 55 | 0 | 201 |

I configured separate empty Ninja directories with `-DCHORD_LOVER_BUILD_GODOT_EXTENSION=OFF`, `-DCMAKE_EXPORT_COMPILE_COMMANDS=ON` and `-DCMAKE_BUILD_TYPE=Debug` or `Release`. I built each with `cmake --build "$build" --parallel 2`, ran `ctest --test-dir "$build" --output-on-failure` and retained `ninja -t deps`. Expected 1/1 in each configuration. Debug passed 1/1 in 3.71 s and Release passed 1/1 in 0.54 s. The adapter sample emitted anonymous-struct diagnostics. Both shell syntax checks and the candidate whitespace check passed.

| Earlier finding | Disposition on original scope | Evidence at this SHA |
|---|---|---|
| ENV-REV-001 · preserve destinations | PASS | Both report names rejected symlink, hard-link, regular-file, directory and foreign-source fixtures. Sentinel digest remained `88fae9bda31c24f99028ac222c7b751f413d52918db9459bc85b1e27de0757e3`. Linked dependency root refused. |
| ENV-REV-003 · Godot evidence | PASS | Real imports and shutdown passed. Missing import files, wrong script or counts, marker-only logs, exit-zero crash diagnostics, corrupt preview and substituted engine failed. |
| ENV-REV-004 · WAV and logs | PASS | Full WAV readback and all log hashes matched. Truncation, deletion, byte edits and changed logs failed retained validation. |
| ENV-REV-005 · source graph | PASS | Genuine descendant accepted. Stale/moved refs, unrelated history, grafts, replacements, Git overrides and ignored stale input rejected. |
| ENV-REV-006 · generated inputs | PASS | Both generation comparisons and sampled objects passed. Generated drift blocked recompilation. Reconfiguration and a changed custom API were refused. |
| ENV-REV-007 · verification before evaluation | PASS | For both dependencies, fresh and cached smudged CMake inputs were rejected before the marker executed or a report appeared. Fixed-HEAD hidden edits were also rejected. See regression-harness issue below. |
| ENV-REV-008 · audit command supervision | PASS within original runner scope | The 0.5 s timeout plus 2 s grace stopped the resistant group in 2.61 s. Both PIDs disappeared, compile failed and archive remained blocked. Standalone-reader cancellation has a separate issue below. |
| ENV-REV-009 · operator guidance | PASS | The fresh guard succeeded. Partial setup stopped with exit 4, preserved the sentinel and created no cache. The walkthrough identifies separate provisioning, fresh roots, Python and the three supported Godot suites. |

All 16 provenance regressions passed. Host CMake's Android selection exercised dependency resolution only. **NATIVE-REV-001 remains separate.** Optimized GCC reproduced `-Wstringop-overflow` at `native/src/harmony.cpp:274`. Both native configurations passed, and the warning did not explain an environment or fade result. Native engineering retains the count-invariant follow-up.

## Additional findings and evidence retention

- **Standalone reader cancellation.** I sent TERM to the standalone reader during its independent compile. It exited −15. At 2.58 s after cancellation, GNU timeout, G++ and cc1plus were still present in the separate process group. At about 8.58 s only a zombie timeout remained, and the 2.3 MiB replay directory remained. The CLI lacks the audit runner's TERM handler. This is a resource-management regression for interrupted readback. It produced no verifier success. Route cancellation through group cleanup and retest during an active rebuild. [Process supervision](../../scripts/audit_checks.py#L71) · [Reader entry point](../../scripts/audit_checks.py#L389)
- **Binding regression false failure.** The first documented `--online` run exited 1. The real verifier correctly rejected a smudged CMakeLists.txt with `modified bytes: CMakeLists.txt`. The harness required the literal `dirty inputs`. I preserved that run, checked fresh and cached rejection for both dependencies, and repeated the original command in a new root. The retry exited 0. Assert the refusal, absence of evaluation/publication and intact evidence while accepting either valid diagnostic. This predates #25 and leaves the ENV-REV-007 behavior intact. [Smudge control](../../scripts/test_build_inputs.py#L86)
- **Replay instructions.** The #25 command block derives the expected candidate from local HEAD. An operator in the wrong clean descendant could therefore verify a different revision than the one assigned. Use the independently supplied full SHA and compare both live refs before running. This review used the literal assigned SHA. The reader also needs a matching clean source checkout, live target access and the reviewed tools to rebuild. A receipt can be rehashed offline.
- **Scope and cost.** A clean audit rebuilds the four native producing steps during input checking and final validation. A separate readback rebuilds them again. Native product hashes reproduced across private roots. The retained binding objects are path-sensitive Debug samples. The pinned compiler, engine, system inputs and private-root assumptions limit portability. Windows, Android build/export/device, full extension link/load, smoke, recording playback, human listening, sanitizers and iOS received no execution credit. The historical Windows failures retain their separate integration gates.

The private review workspace retains the published records, receipts, per-command logs, failed controls, altered and original build products, timing logs, dependency/build records and CTest logs. The report uses run IDs and hashes so a custodian can compare copies. The private archive `agent27-evidence.tar.gz` contains 212,219,506 bytes and has SHA-256 `80a8f3e85d6a05f7ee354e767133991153f88b56527a5ceb95408ab9846d77f3`. It is retained in the task workspace outside the Git change. It includes the first failed online regression, the zero-pause harness attempt, the old and faulty fade runs, all four final-gate faults, the mid-compile TERM and interrupted reader. On a second completion replay the actual child return codes were 1 (omission), 1 (altered stage), −2 (TERM) and −9 (KILL).

## Integration sequence

1. Retain this report on the review stack and keep the Phase 7.2 acceptance and affected 7.4 build holds in place. Record the eight prior passes and ENV-REV-002 at this SHA.
2. Have platform engineering enforce the retained inventory and coverage contract, and Godot QA add the stable-frame progress control. Give the reader-cancellation and binding-harness issues explicit dispositions.
3. Independently replay the corrected head, using its assigned SHA and base, with both negative controls, complete clean audits, supported native configurations and binding samples. Reconcile every preserved failure before lifting the hold.
4. After acceptance, have the owner integrate the reviewed stack into its successive bases, from the reviewed tip through #25, #24, #19 and #18 into #17. Recheck the resulting combined tree and replay on the intended integration SHA before promoting #17 to main. Platform-specific build/load and product acceptance remain with their responsible lanes.

**Final verdict — CHANGES REQUIRED.**
