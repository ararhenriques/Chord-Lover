# Phase 7.2 independent environment and provenance review

**CHANGES REQUIRED · INF-REV-005 remains open.** The Linux subset reproduced on [PR #17](https://github.com/ararhenriques/Chord-Lover/pull/17). Five controls still block acceptance. A foreign file changed during a rejected configure, an incomplete compiler record passed, an empty import with canned suite output passed, a replacement WAV inherited a pass, and local Git metadata made an unrelated commit appear eligible.

Platform engineering should address ENV-REV-001 through 005 and submit a new candidate for independent replay. Hold Phase 7.2 provenance acceptance and affected 7.4 builds under the [mandatory controls](INFRASTRUCTURE_IMPLEMENTATION_PLAN.md#mandatory-review-controls). ENV-REV-006 through 009 describe narrower limits. No merge or live activation follows from this review.

## Identity and scope · 2026-12-14 UTC

| Observation | SHA |
|---|---|
| Initial clean cloud `work` | `7f7aa483ff8c46e202ce0271b4da6070b1be8307` |
| Initial cached `origin/main` | `2d90d580ac48637710ba57d6927226e60966b0d5` |
| Fetched and advertised main, GitHub base and merge base | `44372c62f73ed4c95b87f30de1d66fa687dcd0f0` |
| GitHub head, fetched `infra/agent-17-environment-management`, `refs/pull/17/head` and initial `review/agent-18-environment` | `b0ab0027228b75d0f37a97ff2037d990bfe1b4b0` |
| Reviewed tree | `1c49d9a4de9e0220efef2e6648251ba10cfdcc7e` |

Fetched all origin heads and the pull ref, checked GitHub metadata and `git ls-remote`, then created the review branch in a separate clone at the assigned head. Empty status including ignored files before testing. Only the stale local tracking view advanced. Both expected SHAs matched on recheck. The first parent of the review commit identifies the tested source.

Inspected the 12-file diff, [AGENTS.md](../../AGENTS.md), setup and device guides, infrastructure assessment through reverification, implementation plan, new matrix, procedure and author evidence, both audit implementations, tests, CMake targets, extension mapping, build scripts and applicable planning obligations. The diff changes tooling, dependency resolution and documentation. No edits to application code, native audio contracts, extension implementation, presets, changelog, product decisions or approved scope. Pinning differs from following today's 4.5 tip, so runtime equivalence on mapped platforms remains unverified.

## What ran independently

Before execution I compared `git show origin/main:scripts/cloud-audit.sh` with the new [runner](../../scripts/cloud_audit.py) and `native/CMakeLists.txt`. Both cover the four core translation units, static archive, test and demo links, native tests, render, PCM read, editor import and gesture, icon and sound designer. Both skip smoke and recordings. The old archive omitted local edits, accepted the declared frame count and matched a generic Godot line. The new copy compares source manifests, adds six depfiles, exact length and success lines, and persists a 17-row plan. Both hand-list native sources, share import state across serial suites and bypass CMake's warning flags. The lists agree today.

From a clean LF checkout with trusted tools, no build cache and the above fetched refs, I ran the following before adding this document.

```bash
export CHORD_CANDIDATE=b0ab0027228b75d0f37a97ff2037d990bfe1b4b0
bash scripts/cloud-setup.sh --audit
CHORD_TARGET=infra/agent-17-environment-management python3 -B scripts/provenance.py
python3 -B scripts/test_provenance.py
bash -n scripts/cloud-setup.sh && bash -n scripts/cloud-audit.sh
git diff --check origin/main HEAD
```

**Clean run** `5bf4553c-9ae4-40ba-b9b3-de42e4d30edc` at 03:00:20 UTC exited 0 with 15 PASS, 0 FAIL, 0 BLOCKED and 2 SKIPPED. Debian 13 x86_64, non-root, Git 2.56.1, G++ 14.2.0, GNU ar 2.44, Python 3.12.14, Godot 4.7.2 stable ed1daf0bf, GNU timeout 9.7 and tar 1.35. I rehashed the resolved executables, including the compiler and Godot binary behind their links. CMake and Ninja were absent from this audit PATH.

| Independent check | Observation |
|---|---|
| Preflight and snapshot | Compared all 114 file hashes with `git show HEAD:path` and the copied native and Godot files. Manifest SHA-256 `e6a2d3c5d56ba49e87e3b9f499c9e644f2fc3498634e0b54c3588bc664e444f4`. Explicit stack preflight and both syntax checks passed. |
| Compile, archive, link-tests, native, link-demo, inputs | Real executable exited 0 after harmony, synth, sound design, recording and sampler groups. Reparsed all six depfiles and rehashed 305 distinct paths including six local sources and four local headers. |
| Render and WAV | Independently requested 240,001 frames to EOF. Got 240,000 stereo PCM16 frames at 48 kHz, 960,000 bytes, absolute peak 4,415 on each channel. File SHA-256 `d367fb8173e1f92440969bd6fbfe4656db02dbf919e1496099cbbc0b6418bf6c`. |
| Import, gesture, icon, sound_designer | Exit 0 each. Checked import progress, generated class cache and imported textures, actual script arguments, suite-specific markers and PNG output. The 13 ERROR lines matched the three absent-mapping messages. Import also printed `Unable to open Android 'build-tools' directory.` This is a missing Android capability outside the Linux subset. |
| Artifacts, smoke and recordings | Rehashed all completed command logs, 25 build files and 11 generated files. `run.json` SHA-256 `c9edb9f13d1b6a606c2c66d0c336dbd628af41ea979dfd4db554027889760303`. The two skipped suites have no mapped Linux extension. |
| Isolation | Second real run `1943b7dd-dda4-4b12-9de5-e258ff19d72d` exited 0 with the same WAV. File syscall tracing showed all three fixed native WAV paths under private TMPDIR, Godot logs under private XDG data and the icon preview inside build. Separate mode-0700 run roots. Suites still share a profile within one run. |

**Author evidence.** PR run `46aa1dcd-c6a5-416c-ae82-79c0899e3e59` reported the same counts, inputs and WAV. The [earlier example](PHASE_7_2_VERIFICATION.md) is on `fdf63b6`. Neither historical record supplied credit. I reran all 11 author controls successfully. The following independent fixtures used disposable clones, local refs, temporary tool directories and synthetic data outside the review checkout. Tool substitutions below are explicit fault injections and confer no product credit.

## Adversarial results

### Source and target identity

I exercised [source and verify](../../scripts/provenance.py) directly with a temporary repository as its own origin, a main tip, a stack branch one commit ahead, a detached child and a parentless commit with the child's tree. For the real origin, the historical cloud HEAD in a clean disposable checkout failed against fetched main and the exact base passed.

| Injection | Expected and observed |
|---|---|
| Changed tracked header, extra header, ignored SO in the real add-on bin | All rejected. The SO stopped the actual audit at preflight. |
| Replace a file at fixed HEAD under `--assume-unchanged` or `--skip-worktree` | Both rejected by raw blob comparison. A local clean filter mapping `other` back to `first` hid a same-length edit from status. Raw verification still rejected it. |
| External symbolic link or hard link | Symlink rejected. An equal-byte hard link passed until its other name changed the content. With `core.filemode=false` an executable-bit change passed too. The byte manifest proves neither exclusive ownership nor mode. Enforce the documented private, link-free checkout and no writers. |
| Wrong, absent or inaccessible origin | All rejected. For the outage control I denied the fixture's file transport through `GIT_ALLOW_PROTOCOL=https`. No offline fallback. |
| Local tracking ref moved backward, advertised stack moved ahead, old candidate pinned, unrelated candidate, `git replace --graft` | All rejected. The valid explicitly pinned stack child passed. Default equality rejected that child without a candidate. See ENV-REV-005 for the metadata exception. |
| Supply main instead of the intended stack when both are ancestors, or advance main alone with stack fixed | Accepted as checks of the selected ref. The caller must bind the assignment, PR head, intended target and base SHA independently and recheck both refs. A live target advertisement alone cannot confirm all four. |

### Dependency and build identity

Used user-local CMake 3.31.6 and Ninja 1.13.2 outside the audit PATH. Ran only the source helpers extracted from `cloud-setup.sh` lines 203–234 with the pinned constants, then verified the same directories again. The output guard was exercised separately. No privileged installer, shared SDK, personal profile or export changes.

| Dependency | Resolved HEAD and independently recomputed sorted path/hash manifest SHA-256 |
|---|---|
| godot-cpp, 188 files | `60b5a4196de8442b43b32ba68ebe1e79cfcb762f` · `7816948d6a13fbc336243fd32cb7cd5cf5bf40f5295332229934530d3790cdea` |
| Oboe, 1,227 files | `a81bb9f87d4105b84b682685d3bfbb5beca371d1` · `5e6e6a9d7a0d49b9d8fdf405251e3af7da27d5bada570455428971cbab015357` |

- Live `4.5` advertised `27d9dd23c83871e0619fca5dc2cddfbfd69e926a`. Oboe `1.10.0` pointed to its pin. Direct online CMake fetched each approved commit. Moving a local Oboe tag to an empty successor failed both at the wrong HEAD and when offered as a replacement pin. Detaching at the original passed despite the tag. The dependency verifier checks commit and bytes, independent of the cache's origin URL.
- Fresh absolute overrides with `FETCHCONTENT_FULLY_DISCONNECTED=ON` worked. Missing disconnected sources failed. Hidden changes to godot-cpp `binding_generator.py` (skip-worktree) and Oboe `CMakeLists.txt` (assume-unchanged) both stopped configure. For Oboe I exercised dependency selection with `-DANDROID=ON` on the host, including disconnected configuration on CMake 3.22.1 and 3.31.6. No NDK toolchain or Android compilation was involved.
- Existing foreign default and override paths stopped CMake. The setup helper refused a foreign Oboe directory. All three preserved `review-keep` plus LF, SHA-256 `88fae9bda31c24f99028ac222c7b751f413d52918db9459bc85b1e27de0757e3` before and after. A failed source fetch left a partial repository. Retry with a valid URL stopped at missing HEAD without replacing it. A fresh destination is needed. Existing bin stopped `prepare_builds` with exit 4.
- Two fresh Debug Ninja projects with `PYTHONDONTWRITEBYTECODE=1`, compile commands enabled, disconnected overrides and separate build roots produced identical binding trees. From each `_deps/godot_cpp-build/gen`, `find . -type f -print0 | LC_ALL=C sort -z | xargs -0 sha256sum | sha256sum` gave `7e43af02db58bb5e4ba62befb8f19a8f3b0ae009c2af430346d1386695d2cc24`. The generator and API SHA-256 values were `3cbc243d0a851a6e04bf8746ced1b79662a89e999a0842379a3804f93025fc52` and `23d807e3f914f7a91b152a8a7b03638d4853f8e642b79f10ce85a43b44340bfd`.
- Built `register_types.cpp.o` and generated `audio_stream.cpp.o` in both. `ninja -t deps` reported 384 inputs for the former, split into 292 system, 54 pinned, 32 generated and six project files in the first build. Matched project and dependency bytes to manifests and compared generated trees before injection. GCC reported anonymous structs and unsupported warning options. Debug and separate core-only Release CTest each passed 1/1. No full extension link or load.

### Audit failure accounting

I placed short-lived test executables first on a private PATH, preserved the version probe where needed and dispatched the real audit. I also sent signals to the Python parent during a sleeping import. Each started run retained all 17 rows.

| Injection | Observed |
|---|---|
| Hide Godot from PATH | Preflight BLOCKED, later required rows BLOCKED, both unsupported suites SKIPPED. |
| Exact gesture marker then exit 7, self-SIGTERM, or `SCRIPT ERROR: invalid call` at exit 0 | Three separate FAIL results with recorded exits 7, −15 and 0. Icon and later required work stayed BLOCKED. Missing marker rejected independently. |
| Import returns 0 with no directory | Import incorrectly passed. Artifacts eventually failed. An empty directory bypassed that last check in ENV-REV-003. |
| SIGTERM to runner / SIGKILL to runner | Import FAIL with KeyboardInterrupt / last saved import BLOCKED with reason interrupted. Later checks stayed BLOCKED. Neither incomplete record can approve a run. |
| TERM-resistant import | Reported FAIL 124 after the child exited voluntarily. See ENV-REV-008. |

Atomic replacement preserves the last saved plan after startup. The runner creates its directories before the initial save, and interrupted commands can lack exit and log hashes. A missing record or missing completion evidence leaves the lane open.

## Findings and acceptance tests

### ENV-REV-001 · High · Blocks 7.2 and INF-REV-005

**A failed configure overwrites a foreign sentinel.** [CMake lines 30–44](../../CMakeLists.txt) open the report for output before verification completes. In a disposable copy, start with an absent `B` and run the following from the project root.

```bash
mkdir -p B/_deps/godot_cpp-src
printf 'review-keep\n' > B/_deps/godot_cpp-src/keep
ln -s _deps/godot_cpp-src/keep B/godot_cpp-inputs.json
sha256sum B/_deps/godot_cpp-src/keep
cmake -S . -B B -G Ninja
sha256sum B/_deps/godot_cpp-src/keep
```

Expected refusal with the original `88fae9bd…` digest. Configure exited 1 but the sentinel became `{}` plus LF, SHA-256 `ca3d163bab055381827226140568f3bef7eaac187cebd76878e0b63e9e442356`. This requires a pre-existing output alias. A new private build root avoids it. The ordinary foreign-directory check alone offers insufficient protection.

**Correction and retest.** Capture output privately and publish only after success using a new regular file and atomic replacement in a verified build root. Reject unsafe aliases before opening outputs. Repeat for both dependency names, regular foreign destinations, symlink and hard-link report aliases. Require unchanged sentinel hashes on every rejection.

### ENV-REV-002 · High · Blocks 7.2 and INF-REV-005

**Six depfiles can omit a translation unit.** [Audit lines 115–132](../../scripts/cloud_audit.py) check count and a nonempty union. In run `851e8ae7-ee4f-4fe1-a7a6-32d30e81ce91` a PATH wrapper delegated `--version` unchanged, invoked real G++ with `-include sys/utsname.h` and copied `harmony.d` over `render_demo.d` after the demo link. The five include and compiler environment variables cleared by the runner were absent as expected. Real Godot ran.

Expected rejection of the duplicate rule and missing demo source. Exit 0, inputs PASS, 306 paths including two additional system headers but no `../native/tools/render_demo.cpp`. The recorded wrapper path and hash expose tool drift to a reviewer. They do not verify coverage.

**Correction and retest.** Match each expected depfile, target and primary source one-to-one, require all six units in the verified snapshot and review tool and external-input drift against the approved lane. Repeat with a renamed, duplicated, empty and substituted rule while retaining six files. Each must fail. A clean rerun must recover all six.

### ENV-REV-003 · High · Blocks 7.2 audit acceptance

**A no-op import and truncated suites can report success.** In run `f731c034-1c02-4634-9bdc-65ced5f807a0` a substitute `godot` forwarded `--version`, created only an empty `.godot` at import, printed the three exact strings from [audit lines 24 and 155–164](../../scripts/cloud_audit.py) for their respective scripts and exited 0. Gesture also printed `Segmentation fault (core dumped)`. Expected incomplete import or unexpected diagnostic to fail. The audit passed with zero generated files and no icon PNG. Direct parser checks also accepted `Aborted (core dumped)` and rejected benign `0 errors`. Actual nonzero crashes were caught.

**Correction and retest.** Require positive import evidence such as the class cache and expected imported textures, the icon suite's actual preview, and verified suite completion from the reviewed tool and script versions. Classify concrete diagnostic lines and crash signatures. Repeat the empty import, marker-only, missing preview and exit-zero crash cases separately. Require failure and retain the clean 4.7.2 run as a positive control. Tool substitution remains outside the trusted-host assumption.

### ENV-REV-004 · Medium · Blocks 7.2 evidence integrity

**The retained WAV can differ from the validated WAV.** [Audit lines 134–140 and 160–164](../../scripts/cloud_audit.py) validate PCM before the engine steps but first hash the WAV afterwards. In `702d38cd-f73c-471f-939f-ecddf4204e71` a wrapper ran real Godot for every call and, only after successful sound designer exit, ran `printf short > demo.wav` in the build directory. Expected artifact mismatch. Exit 0, wav and artifacts PASS, retained length five bytes and SHA-256 `f9b0078b5df596d2ea19010c001bbd009e651de2c57e8fb7e355f31eb9d3f739`.

**Correction and retest.** Hash the bytes at validation, compare again at collection, and check saved log digests against final artifacts. Repeat with replacement, deletion, truncation and untouched output. Only the untouched case should pass.

### ENV-REV-005 · Medium · Blocks 7.2 target verification

**Legacy Git grafts defeat the ancestry check.** In the local stack fixture create a parentless commit with `git commit-tree HEAD^{tree} -m unrelated`, detach there, and supply that exact SHA to `source` with the fetched stack as target. Normally rejected. A replacement ref was also rejected. Writing one line `<unrelated SHA> <stack tip SHA>` into `.git/info/grafts` made the same candidate pass on Git 2.56.1 with a deprecation warning. [Provenance lines 23–26 and 102–114](../../scripts/provenance.py) disable replacement objects but still use the grafted parent graph. This requires local metadata outside the prescribed fresh clone.

**Correction and retest.** Reject graft metadata in the effective Git common directory and inherited graph overrides or perform ancestry verification in a fresh controlled repository. Require the unrelated candidate to fail with and without grafts and replacement refs. Recheck the genuine descendant and moved target.

### ENV-REV-006 · Medium · Holds reused and overridden builds

**Pinned sources leave generated inputs under operator control.** After clean generation append `int review_probe() { return 18; }` to the second build's `_deps/godot_cpp-build/gen/src/classes/audio_stream.cpp`. Reconfigure disconnected with the same pin and build the corresponding object. The file SHA-256 changed from `8de0126c…` to `668276f2…`. `nm -C` showed `review_probe()`. The before and after `godot_cpp-inputs.json` digests were identical (`64bc46a8…`). In a fresh third build, setting `GODOTCPP_CUSTOM_API_FILE` to a copy with `header.version_patch=18` changed generated `version.hpp` while the source report again stayed identical. The sampled adapter object compiled. I do not infer that it used that particular header.

**Correction and retest.** Expected verified builds to reject or regenerate mismatches. The [documented independent generation comparison](ENVIRONMENT_PROVENANCE.md) did detect both differences. Plain CMake alone accepted them. Keep this procedure mandatory for affected 7.4 work. Bind the effective API, profile, generator, flags, generated tree and actual depfile paths to the build record. Repeat both injections and require a rejected comparison or a clean regenerated match before credit. This adds no separate blocker for the fresh, manually compared Linux sample.

### ENV-REV-007 · Medium · Holds direct provisioning outside trusted configuration

**New dependency CMake runs before its manifest is checked.** For an absent destination, [CMake lines 38–44](../../CMakeLists.txt) call `FetchContent_MakeAvailable` before the byte check. Using a disposable Git config and attributes file, I set a smudge filter on `CMakeLists.txt` to copy stdin and append `message(STATUS "REVIEW_EVALUATED")` only at the dependency root. Online configure printed the marker before rejecting dirty CMakeLists.txt and exiting 1. The invalid checkout was evaluated despite eventual rejection. This filter is outside the supported verification procedure.

**Correction and retest.** Separate population, byte verification and subdirectory evaluation, or require preverified overrides for the verification path. Repeat with absent and cached sources. Expect failure without the marker, and a clean pinned configure to succeed.

### ENV-REV-008 · Medium · Holds unattended execution

**Timeout has no forced stop.** In run `7432df46-3c0b-4e5a-ba07-984f41677e35` the import substitute ignored TERM and slept 96 seconds. [Audit lines 85–97](../../scripts/cloud_audit.py) requested 90 seconds. The log opening and final record were 96 seconds apart. Exit 124 correctly failed the step, but a child ignoring TERM indefinitely can prevent completion.

**Correction and retest.** Give GNU timeout a short explicit kill grace period and check process-group cleanup. Use a bounded TERM-ignoring child longer than timeout plus grace. Expect a persisted failure by that bound and no surviving child. Supervise until demonstrated.

### ENV-REV-009 · Low · Documentation before full provisioning reuse

**Conflicting instructions can misroute operators.** [Cloud setup](../CLOUD_SETUP.md) lines 72, 81, 94 and the Godot section describe idempotent reruns and exclude all Linux suites. The bin guard refused reuse with exit 4, after earlier installer stages would already have run. The three script suites did run. [Requirements](../ENVIRONMENT_REQUIREMENTS.md) line 37 still limits Python to settings updates despite direct CMake requiring it.

**Correction and retest.** Align the start instructions, full setup and requirements with the fresh-root rule, Python prerequisite and Linux subset. Have an operator walk a clean install plan and a partial retry without executing privileged steps. They should identify when to stop, what to preserve and which three suites can run.

## INF-REV-005 disposition and remaining lanes

| Required challenge | Disposition |
|---|---|
| Changed cache at fixed HEAD | Rejected for both dependency pins, including hidden edits. |
| Moved dependency ref | Exact commits win. Substituted pins rejected. |
| Ignored stale binary | Rejected in the rootless source check and existing bin refused by setup. Direct CMake and PowerShell still require fresh projects and independent module identity. |
| Mismatched generated source | Manual comparison caught drift. Ordinary reconfiguration compiled it (006). |
| Foreign sentinel | Ordinary cases preserved. Aliased report changed the sentinel (001). |
| Same HEAD, different compiler inputs | Demonstrated in 002 and 006. A source manifest cannot establish compiler coverage. |
| Invalid ancestry or stale stack | Ordinary stale and unrelated cases rejected. Grafted ancestry passed (005). Assignment and both live refs require independent comparison. |

**Keep INF-REV-005 open.** Replay the failures and clean controls on the corrected candidate. The outstanding platform checks below are separate from the reproduced Linux blockers.

- **M0 / WS01.** Preserve V2-I-01/02 before V2-I-03, V2-P-01 through 08 and affected indirect baselines before edits. V2-001/T-02 still need supported rate and block combinations, channel energy, pitch, envelopes, spectra, silence tolerances and independent writer tests. Sanitizers, fast UI and full isolation remain outstanding. Missing M1 fixtures block entry.
- **Windows integration QA.** Require x64 MSVC, Godot 4.7, mapped and hash-matched loaded DLL, registered stream, processing mixer, native retest and five suites through shutdown. The historical stack overflow and post-marker recording crash remain unresolved here. Preserve the exact AGENTS.md Windows command for recording, metadata, export, audio lifecycle or player-piano changes, with advancing saved WAV, synchronized events, event-only fallback and legacy audio-only progress.
- **Android build and device QA.** Static inspection of [PowerShell](../../scripts/build-android.ps1) found desktop cache reuse, fresh configuration/ABI output guards and pinned Oboe via CMake. No PowerShell, NDK build, export, signing, loaded SO or hardware test here. Verify SDK paths, ABI, library and packaged/loaded identity, install, upgrade, routes, latency and physical playback. Install the updated APK and retest playback on connected devices for recording changes. V2-I-04 requires the hashed release ARM64 APK on lower-end and current devices with V1 assets preserved. Human UX, matched listening and future iOS remain separate.
- **M1 and M2.** Retain V2-A-01/F-02 ownership and atomic admission before A-03 patch delivery and capture, F-01 before import and A-05 before destructive changes. Compare accepted commands, patch identity, loss, interruption and rendered frames under A-04 in memory before V2-007/022 persistence and T-03/04 reopen. [SPEC-REV2-001](../planning/SPECIFICATION_CORRECTIONS.md#spec-rev2-001) still requires OD-008 policy, bidirectional Pattern/arp transition traces and a failing stale-attack control before M2 timing approval.
- **Release and authority.** OD-027/V2-027 veto data loss or corruption, reproducible supported crashes, stuck notes or uncontrolled output, restart-required route failures, critical memory or security defects and missed approved critical performance targets. No critical waiver. Require independent reports and owner release authority. FB-001 stays proposed. INF-REV-003 precedes shared writes or live adoption, 004 precedes dependent cleanup or live evidence transfer, and 006 precedes 7.6 knowledge acceptance. Provisional INF-001–004 choices C/A/A/A confer no operational permissions.

**Review change check.** The staged name-status comparison against the reviewed head contained only this new document. Both the implementation diff and the staged review passed Git whitespace checks. No Agent 17 file changed.
