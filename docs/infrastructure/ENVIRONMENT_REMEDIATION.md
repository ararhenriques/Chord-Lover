# Phase 7.2 environment remediation · 2026-12-14 UTC

**Author replay passed on the Linux subset. Independent verification pending.**
Keep INF-REV-005 and affected 7.4 builds on hold until an independent reviewer
repeats the controls on the actual proposed head and records a disposition.
The [Agent 18 review](ENVIRONMENT_REVIEW.md) remains unchanged.

## Candidate and evidence

| Identity | Commit |
|---|---|
| Initial clean cloud work | `7f7aa483ff8c46e202ce0271b4da6070b1be8307` |
| Fetched main | `44372c62f73ed4c95b87f30de1d66fa687dcd0f0` |
| [PR #17](https://github.com/ararhenriques/Chord-Lover/pull/17) head, PR #18 base and exact review parent | `b0ab0027228b75d0f37a97ff2037d990bfe1b4b0` |
| [PR #18](https://github.com/ararhenriques/Chord-Lover/pull/18) head and remediation branch point | `2569e4ff7cf61a20d8d584724682290c4b9b9190` |
| Implementation candidate for every observed row below | `404e2361f640829e946ddd21209886baba1430dc` |

Fetched all origin branches and PR heads. GitHub metadata, remote advertisements
and local refs agreed on the review stack. Created
`remediation/agent-19-environment` from `review/agent-18-environment`.
The documentation commit follows the tested implementation. The remediation PR
records the new head and its separate full replay. Require fresh evidence
after any head or base change.

Run `2167189f-9004-4a90-9dad-15e17231ae03` started at 03:23:33 UTC.
Rootless Linux x86_64, Git 2.56.1, Python 3.12.14, GNU ar 2.44, G++ 14.2.0,
GNU timeout 9.7, tar 1.35 and Godot 4.7.2 ed1daf0bf. CMake 3.31.6 and
Ninja 1.13.2 were supplied separately for the build replay.
The audit exited 0 with 15 PASS, two SKIPPED and no FAIL or BLOCKED.
All ten external commands exited 0. Rehashed 25 build artifacts. The audit
recorded 11 generated Godot files. A separate read to EOF returned 960,000
PCM bytes and absolute peaks of 4,415 on both channels.

| SHA-256 identity | Observed |
|---|---|
| Source manifest | `01cbcfd7cf5c888abbbe875b0ac0b959b8244aaa1ec13a0e41f105ae8927f385` |
| run.json | `07f9cac4d76aaf56cd25174dcb31a2a7f119d9b01c6c9b3818223206d6022b9d` |
| demo.wav | `d367fb8173e1f92440969bd6fbfe4656db02dbf919e1496099cbbc0b6418bf6c` |
| Sentinel before and after every refusal | `88fae9bda31c24f99028ac222c7b751f413d52918db9459bc85b1e27de0757e3` |
| godot-cpp at `60b5a4196de8442b43b32ba68ebe1e79cfcb762f` | `7816948d6a13fbc336243fd32cb7cd5cf5bf40f5295332229934530d3790cdea` |
| Oboe at `a81bb9f87d4105b84b682685d3bfbb5beca371d1` | `5e6e6a9d7a0d49b9d8fdf405251e3af7da27d5bada570455428971cbab015357` |
| Both sorted generated trees | `7e43af02db58bb5e4ba62befb8f19a8f3b0ae009c2af430346d1386695d2cc24` |

## Disposition by finding

Every row requires independent replay. Expected behavior is refusal of
each injected fault and success of the stated clean control.

| Finding and original failure | Correction | Negative controls and observed result | Clean control and observed result | Limit and independent check |
|---|---|---|---|---|
| ENV-REV-001 · linked report truncated keep | Check destinations first, stage privately, link new report names without replacement | Reproduced original corruption at review head, ending at `ca3d163b…`. Both names now refused symlinks, hard links, regular files, directories and foreign sources. Sentinel bytes and hashes unchanged. Linked _deps refused. | Both disconnected reports matched pinned manifests with one link each. | Private root, no competing writers. Repeat aliases and inspect failed staging and sibling outputs. |
| ENV-REV-002 · harmony.d substituted for render_demo.d | Six named rules, target and source checks, pinned compiler, fresh GCC dependency replay, verified local hashes | Copy, renamed, missing, duplicate, empty, wrong target/source, removed headers, forced sys/utsname.h and tool substitution rejected. | Six rules, ten local and 295 system inputs, zero generated. | Trusted compiler and host. Compare flags, paths, tool hashes and replay output. |
| ENV-REV-003 · empty import and canned markers passed | Engine digest, import progress, class and texture hashes, verified script loads, counts, preview and shutdown | Rejected empty import, missing class cache or textures, markers alone, truncated or wrong suites, changed scripts, missing or corrupt PNG, tool substitution and exit-zero crash lines. | Real 4.7.2 import, 202 gesture checks, icon PNG, 83 sound designer checks and clean exits. Benign zero-error summary accepted. | Exact Linux profile. Repeat with trusted engine and review diagnostics through exit. |
| ENV-REV-004 · five-byte WAV inherited a pass | Hash the same buffer as PCM validation and compare saved hashes at collection and final readback | Rejected `short`, truncation, one-byte edit, deletion and edits to each command log at both checkpoints. | Untouched 240,000 non-silent stereo PCM16 frames at 48 kHz and logs matched. | Rehash retained files independently. No protection against coordinated replacement of all evidence after handoff. |
| ENV-REV-005 · grafted parentless commit passed | Inspect effective common metadata, disable graph cache and replacements, reject overrides and compare intended base | Unrelated commit, replace graft, ordinary and linked-worktree graft files, moved target, wrong base and injected overrides rejected. | Genuine detached stack descendant and live pinned target passed. | Reconfirm assignment, both PR refs and graph from a clean clone. |
| ENV-REV-006 · modified audio_stream.cpp or custom API accepted | Reject reused configure outputs and overrides, regenerate bindings privately before compilation, record actual Ninja inputs | Modified generated source failed build before object replacement. Reconfigure and custom version_patch=18 API failed. | Clean trees and normalized sample inputs matched. register_types.cpp.o had 384 dependencies and audio_stream.cpp.o had 290. Both object hashes recorded per build. | Debug paths vary. Inspect both sample.json files and repeat on each supported toolchain before credit. |
| ENV-REV-007 · smudged dependency executed | Populate absent defaults separately, validate all pins and bytes before add_subdirectory | Real Git filter changed CMakeLists.txt. Fresh and cached attempts rejected without REVIEW_EVALUATED. Hidden edits at both pins and missing disconnected inputs rejected. | Online godot-cpp and disconnected dual selection passed. | Trusted Git configuration remains required. Repeat the filter with --online and inspect configure logs. |
| ENV-REV-008 · TERM-resistant import outlived deadline | GNU timeout with two-second kill grace, dedicated process group and Linux child reaping | Injected resistant shell and sleep at first external step. 0.5 s deadline, stop at 2.54 s, both PIDs gone, compile FAIL and archive BLOCKED. | Normal commands completed. Interrupted plan controls passed. | Repeat with supervision. No claim for escaped process groups or unattended operation. |
| ENV-REV-009 · conflicting retry, Python and Linux guidance | Align guides and guard before installer actions | Synthetic partial build returned 4 before cache creation. Sentinel retained. | Empty outputs passed guard. Walked the clean plan, selected rootless audit and identified three script suites. | Repeat the [walkthrough](../CLOUD_SETUP.md#operator-walkthrough-without-installation). No privileged install. |

## Reproduction from a clean checkout

Use the [environment procedure](ENVIRONMENT_PROVENANCE.md#remediation-replay).
Read GitHub metadata independently. Substitute the exact reviewed remediation
head for CANDIDATE. Supply absolute paths to separate clean clones of both
pins. Keep all logs outside the source tree. Use an isolated disposable host
and a fresh private directory for WORK. The online fixture writes a temporary
Git filter only inside its own temporary profile.

```bash
set -euo pipefail
export CHORD_TARGET=review/agent-18-environment
export CHORD_BASE=2569e4ff7cf61a20d8d584724682290c4b9b9190
export CHORD_CANDIDATE="${CANDIDATE:?assigned remediation SHA}"
WORK=$(mktemp -d)
git fetch origin '+refs/heads/*:refs/remotes/origin/*' '+refs/pull/*/head:refs/remotes/pull/*'
git ls-remote origin refs/heads/main refs/heads/review/agent-18-environment refs/pull/18/head
git rev-parse HEAD HEAD^{tree} "$CHORD_BASE^"
python3 -B scripts/provenance.py > "$WORK/source.json"
bash scripts/cloud-setup.sh --audit | tee "$WORK/audit.log"
python3 -B scripts/test_audit_evidence.py "$(head -1 "$WORK/audit.log")"
python3 -B scripts/test_provenance.py
bash -n scripts/cloud-setup.sh
bash -n scripts/cloud-audit.sh
git diff --check "$CHORD_BASE" HEAD
git diff --name-status "$CHORD_BASE" HEAD
git diff --exit-code "$CHORD_BASE" HEAD -- docs/infrastructure/ENVIRONMENT_REVIEW.md
export PYTHONDONTWRITEBYTECODE=1
python3 -B scripts/test_build_inputs.py "$GODOT_CPP_SOURCE" "$OBOE_SOURCE" --online
for cfg in Debug Release; do
  cmake -S . -B "$WORK/$cfg" -G Ninja -DCMAKE_BUILD_TYPE="$cfg" -DCHORD_LOVER_BUILD_GODOT_EXTENSION=OFF
  cmake --build "$WORK/$cfg" --parallel 2
  ctest --test-dir "$WORK/$cfg" --output-on-failure
done
```

All 16 provenance and seven retained-evidence tests passed. This includes
the original eleven controls, moved alias and ignored binary. Both native
configurations passed 1/1. Shell syntax, changed paths, review preservation
and whitespace checks passed. GCC warned about anonymous structs and
unsupported warning options in the adapter sample. Release warned of a
possible out-of-bounds write in unchanged native/src/harmony.cpp at line 274.
Refer that warning to native engineering. These results do not determine
whether it is reachable. An early audit rejected legitimate Debian UAPI
headers. The final allowed system roots include /usr/lib/linux/uapi.
An early timeout experiment left dead children under the host init.
The runner now reaps the group and the regression checks PID disappearance.

## Holds and handoff

V2-I-01/02 precede V2-I-03. This work grants no M0 characterization,
sanitizer, complete isolation, fast UI, M1 recording baseline or integration
approval. Preserve V2-P-01 through 08, V2-001/T-02 and M1 ordering including
V2-A-04 before persistence. Keep SPEC-REV2-001 open under OD-008 before M2.
OD-027 vetoes and owner release authority stand. INF-REV-003/004/006 remain
separate [mandatory gates](INFRASTRUCTURE_IMPLEMENTATION_PLAN.md#mandatory-review-controls).
Provisional C/A/A/A grants no live authority. No new owner choice requested.

The [capability matrix](ENVIRONMENT_CAPABILITY_MATRIX.md) assigns remaining
lanes. Host ANDROID selection only exercised dependency resolution.
No extension link or load, Windows MSVC, Android cross-build, export, install,
hardware, human listening or iOS credit. Smoke and recordings remain skipped
on Linux. Preserve [AGENTS.md](../../AGENTS.md), including Windows recording
regression through shutdown, saved-WAV progress, synchronized piano, event
fallback, legacy audio and applicable connected-device checks. The historical
Windows native and recording shutdown failures remain unresolved.
