# Phase 7.2 verification · 2026-12-14 UTC

Branch `infra/agent-17-environment-management` started clean at
`44372c62f73ed4c95b87f30de1d66fa687dcd0f0`, matching fetched and
independently advertised main. Initial cloud HEAD
`7f7aa483ff8c46e202ce0271b4da6070b1be8307` was unsuitable.

## INF-REV-005 acceptance matrix

| Obligation | Observed evidence | Disposition |
|---|---|---|
| Separate provisioning and inspection | Read-only verifier, distinct audit dispatch, no replacement of existing dependency destinations | Pass in fixtures |
| Pin actual dependency bytes | No pre-existing caches or mapped binaries here. Fresh disposable shallow fetches of both [approved commits](ENVIRONMENT_PROVENANCE.md) produced the SHA-256 manifests below. CMake now uses exact commits because mutable tags and branches bypassed cloud pins (CODE-08, UF-039). | Pass for source resolution |
| Reject drift | Live godot-cpp 4.5 advertised 27d9dd23c83871e0619fca5dc2cddfbfd69e926a, different from approved 60b5a41. Oboe 1.10.0 matched a81bb9f. CMake rejected an edited binding_generator.py before using the override. | Pass, moved branch excluded |
| Verify actual compiler inputs | Six GNU depfiles covered 305 unique inputs. Disposable CMake 3.31.6 and Ninja 1.13.2 outside the audit PATH generated bindings twice in fresh build directories. Recursive diff was empty. Ninja reported 384 dependencies for register_types.cpp.o including generated and system headers. GCC warned about anonymous structs and Clang warning flags. | Pass for sampled Linux paths only |
| Reject stale binaries and generated overrides | Ignored SO and untracked header rejected. Audit copies verified native and godot files only, uses new temp and profile paths and records generated hashes. | Pass for Linux |
| Preserve foreign files | Existing destination stopped setup helper. Sentinel digest equal before and after. | Pass |
| Confirm loaded extension | No Linux mapping. No full link, Windows DLL, Android APK, load or playback claim. | Blocked on supervised integration lanes |

Clean manifests in godot-cpp and Oboe order, followed by the generated tree
digest (sorted relative `sha256sum` lines hashed from gen).

```text
7816948d6a13fbc336243fd32cb7cd5cf5bf40f5295332229934530d3790cdea
5e6e6a9d7a0d49b9d8fdf405251e3af7da27d5bada570455428971cbab015357
7e43af02db58bb5e4ba62befb8f19a8f3b0ae009c2af430346d1386695d2cc24
```

## Disposable controls

`python3 -B scripts/test_provenance.py` ran eleven tests successfully.

| Injection | Expected | Observed |
|---|---|---|
| Clean old HEAD | Reject | Tracking tip disagreed with advertisement |
| Current source edited | Reject | Dirty input |
| Cache edit with assume-unchanged | Reject and compare after repair | Raw mismatch, restored manifest identical, extra header rejected |
| Moved binding tag | Reject alias | Resolved commit differed from pin |
| Ignored stale SO | Reject | Dirty input |
| Missing Git probe | Block | Preflight BLOCKED |
| Success then exit 7 | Fail | Exit 7 rejected |
| Script error and exit 0 | Fail | Error line rejected |
| KeyboardInterrupt during preflight | Preserve plan | FAIL, later work BLOCKED |
| Unsupported recording lane | Skip | SKIPPED |
| Foreign Oboe destination | Stop without mutation | Nonzero, both hashes below identical |

Sentinel SHA-256 before and after

```text
656771905e1ef731f65cd0a0d9fb061238380a1a012e6abdf846ecc7d2ea36fd
656771905e1ef731f65cd0a0d9fb061238380a1a012e6abdf846ecc7d2ea36fd
```

## Provisional run example and boundaries

The following extract summarizes the implementation run before documentation.
See the PR for the final revision's separate audit. Reproduce using the
[preflight procedure](ENVIRONMENT_PROVENANCE.md) with the reviewed candidate.

```json
{
  "id": "2318f303-c1cd-4438-acf4-6bf847acdc04",
  "utc": "2026-12-14T02:45:09.007168+00:00",
  "head": "fdf63b6424d3dd434ffde127ecddcc4c30dbb58c",
  "tree": "08af0914be5a7ac5a06c51f09bf683c0b7f1b075",
  "command": "bash scripts/cloud-setup.sh --audit",
  "exit": 0,
  "PASS": 15,
  "SKIPPED": ["smoke", "recordings"],
  "demo.wav": "d367fb8173e1f92440969bd6fbfe4656db02dbf919e1496099cbbc0b6418bf6c"
}
```

Rootless Linux x86_64, Git 2.56.1, G++ 14.2, ar 2.44, Python 3.12.14
and Godot 4.7.2 passed native tests, full 240000-frame stereo PCM16
48 kHz read and non-silence check, import, gesture, icon and sound designer.
The lesson from the moved branch and hidden edit is that neither the ref
name nor matching HEAD attests to compiler input bytes.

Independent infrastructure review must repeat clean and negative runs and
compare manifests before accepting INF-REV-005 or affected 7.4 builds.
Repeat on supervised Windows and Android with actual loaded module evidence
before approving those lanes. Follow the [matrix](ENVIRONMENT_CAPABILITY_MATRIX.md).
No privileged installer, PowerShell, SDK, device, listening or iOS trial here.

Preserve V2-I-01/02 before I-03, Release and sanitizer coverage, eight M0
preservation families and V2-001/T-02 characterization before refactors.
M1 recording baselines and V2-A-04 ordering remain mandatory. Apply
[AGENTS.md](../../AGENTS.md) for saved WAV progress, synchronized piano,
event fallback, legacy audio and connected-device retests. A shutdown crash
fails. No application, export preset or release change here. SPEC-REV2-001
remains open before M2 timing approval under OD-008. Preserve OD-027 vetoes,
owner release authority and [INF-REV-003/004/006 deadlines](INFRASTRUCTURE_IMPLEMENTATION_PLAN.md#mandatory-review-controls).
Provisional C/A/A/A decisions grant no operational activation.
