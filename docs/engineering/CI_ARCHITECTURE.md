# CI design and offline replay

**Inactive.** [Native](../../tools/phase10/workflows/native.yml) and [Linux audit](../../tools/phase10/workflows/audit.yml) are manual-only sketches outside the discovery path with constant false job guards, empty permissions, no third-party actions, credentials, signing, uploads or approval steps. The hosted label is a syntax placeholder. A stock host has neither the reviewed profile nor a checkout. Merely moving these files cannot establish CI. This design for V2-I-01–04, OD-001/027 leaves [accepted provenance](../infrastructure/ENVIRONMENT_PROVENANCE.md) unchanged.

## Execution boundary

Before any activation obtain explicit owner authorization, reconcile [open holds](PHASE_10_IMPLEMENTATION_REPORT.md) and separately review runner custody, image/tool digests, staging, outbound policy and artifact collection. Consider only disposable isolated execution without privileged mounts, shared caches, secrets, personal profiles or write tokens. No PR code may choose its own trusted verifier or pins. A trusted external supervisor must fetch and inspect a full independent LF clone per job, stage the reviewed script and independently compare its bytes and candidate inputs before execution. Keep authoritative expected checks and independent originals outside candidate control. No provisioning, automatic dispatch or live capability is supplied.

The two templates describe the payload **after** such staging, limited to main-targeted candidates. For other destinations supply the actual short target in supervised local commands. Retain runner cancellation, queue and shutdown records externally even if candidate logging fails. Never interpret a skipped job or an empty workflow as a successful check.

## Local sequence

1. Use a private rootless Linux x86_64 host with trusted Git configuration and clean tool environment. Compare assigned full base, candidate SHA, tree and target to provider and fetched refs and expected combined tree. No shallow project, linked worktree, rewrites, ignored files, grafts, alternates, stale outputs or inherited overrides. Reject unknown inputs. Repeat at handoff and after integration at the real integrated commit/tree, using updated target pins.
2. Match [audit digests](../../scripts/audit_checks.py) for Debian G++ 14.2.0-19 and Godot 4.7.2 ed1daf0bf before probing. Native lanes additionally pin direct Linux binaries from CMake/CTest 3.31.6 and Ninja 1.13.0 (kitware jobserver build) in [run-linux.sh](../../tools/phase10/run-linux.sh). Use their binary directories on PATH. Check all host tool paths, versions and hashes including Python, ar, timeout, Git, linker and system headers. Do not relax pins to accommodate a different host.
3. Set the four environment variables below from independently reviewed assignment values. Select one lane per clone. The wrapper checks source with [provenance.py](../../scripts/provenance.py), retains a private status and log root, and never provisions dependencies. Keep stdout/stderr from invocation too.

```bash
set -euo pipefail
: "${CHORD_TARGET:?}" "${CHORD_BASE:?}" "${CHORD_CANDIDATE:?}" "${EXPECTED_TREE:?}"
export CHORD_TARGET CHORD_BASE CHORD_CANDIDATE EXPECTED_TREE
git fetch --no-tags origin "refs/heads/$CHORD_TARGET:refs/remotes/origin/$CHORD_TARGET"
git ls-remote --exit-code origin "refs/heads/$CHORD_TARGET"
git rev-parse HEAD HEAD^{tree}
git status --short --ignored
# After comparing against the assignment, choose Audit, Debug, Release, ASan or TSan.
bash tools/phase10/run-linux.sh "${lane:?}"
```

- Debug and Release build native C++17 with extension off. ASan combines address and undefined-behavior diagnostics without recovery. TSan runs separately. Require successful configure and build, one actual passing core target, expected marker, clean exit and unchanged executable. Inspect configure and build diagnostics, compiler flags, includes, link logs and test totals manually. Any unexplained change holds disposition. CTest success does not close NATIVE-REV-001.
- Audit invokes only `bash scripts/cloud-setup.sh --audit` and runs `python3 -B scripts/audit_checks.py "$record"` on the literal first line of its own audit log. Keep **both** private directories. Compare SHA-256 and receipt, assigned source, manifests, all 17 planned rows, compiler replay, generated imports, preview, actual script loads, counts, diagnostics and complete WAV. Require 15 passes and exactly smoke and recordings skipped for absent Linux mapping under the current contract. Reject marker-only, unexpected diagnostic, incomplete, pending, stale or interrupted records. Only the reviewed diagnostic allowlist applies. Never select the newest directory. Run the following in the same verified environment with that absolute published path.

```bash
python3 -B scripts/test_provenance.py
python3 -B scripts/test_audit_evidence.py "$record"
python3 -B scripts/test_audit_completion.py
python3 -B scripts/test_sound_designer_fade.py
```

Keep separate logs and results including unstarted work. The completion suite deliberately exercises missed dispatch, changed staging, missing pins, TERM and KILL. The fade suite mutates disposable copies. Run build-input replay separately when dependencies, generator, ABI, compiler selection or evidence change. Use [test_build_inputs.py](../../scripts/test_build_inputs.py) with verified absolute godot-cpp and Oboe source directories in that order. Pins are `60b5a4196de8442b43b32ba68ebe1e79cfcb762f` and `a81bb9f87d4105b84b682685d3bfbb5beca371d1`. Verify each source and its approved byte manifest before and after. Prefer explicit FETCHCONTENT_SOURCE_DIR overrides and FETCHCONTENT_FULLY_DISCONNECTED=ON in fresh roots. Compare API, generator, two clean generations, resolved inputs, flags and normalized commands. Retain distinct object identities. Generated samples earn no loaded-extension credit.

## Selection and result handling

Product and steward freeze the highest applicable risk in scope. Take the union of [routes](TESTING_ARCHITECTURE.md) for direct and indirect changes. For demonstrably editorial work check scope, references and a negative example. Standard behavior adds pre-change fixtures, positive and failure cases and relevant hosts. Executable changes get Linux subset and native configurations. High risk includes pipelines, evidence, shared contracts, data, audio, timing, security and unknown impact. Include affected sanitizers, specialists, rollback and adverse-load checks. Repeat timing and sonic trials on affected changes. Always apply [Windows and Android triggers](PLATFORM_VERIFICATION.md). For future scheduled stress use fresh repeated record/play/stop and extended device runs. Final integrated verification repeats the frozen applicable matrix. Release is a separate [owner gate](QUALITY_GATE_CHECKLISTS.md).

Start from every frozen criterion, lane, check ID and mandatory flag, including missing rows. Record expected outcome and adverse control, authority and dependency pins, input and fixture hashes, command or steps, UTC, operator/session, host/route, exit, observed values, diagnostics, limitations and artifact digests. Record observation, inference and untested separately from first-hand, relayed and independently reproduced evidence.

| Result | Required handling |
|---|---|
| PASS | Correct outcome and controls, all required evidence readable, process clean through shutdown. Scope limited to that lane. |
| FAIL | Wrong output, unexpected error, failed control, timeout, crash after marker or corrupt evidence. Preserve first failure and report responsible steward and retest. |
| SKIPPED | Deliberate omission with reason. No mandatory credit. |
| BLOCKED | Missing prerequisite, unstarted or interrupted work. Identify operator, cause and restart condition. Never fabricate an exit. |

On cancellation stop scheduling, record signal and last observed stage, quiesce the process group and writers, verify no escaped children, quarantine partial files and reconcile before any retry in new roots. A killed job can leave no status. Fail closed on absent completion. Workflow timeouts are containment settings only. The trusted supervisor must handle forced termination and collect failures independently. The local wrapper alone cannot ensure that.

Use the proposed [evidence contract](https://github.com/ararhenriques/Chord-Lover/blob/8d821bb0b98a687b0857b1e9ee28b07940a14b5b/docs/infrastructure/EVIDENCE_MANAGEMENT.md) and [retention rules](https://github.com/ararhenriques/Chord-Lover/blob/8d821bb0b98a687b0857b1e9ee28b07940a14b5b/docs/infrastructure/ARTIFACT_RETENTION.md) only within approved scope. Preserve a unique execution UUID and immutable locator in both directions, one distinct evidence ID and manifest per check, and separately anchored exact byte digests. Corrections link predecessors. Retries and independent runs get fresh identities. Retain original logs, manifests, binaries, failed outputs, witness, custody and supersession history privately. Review access, consent, expiry, redaction and retrieval before any authorized transfer. Keep through review, follow-up and every consumer acknowledgement or explicit release. No dependent cleanup without verified independent restore and authority.

## Two integration proposals for PR 35 only

Both diffs target **8d821bb0b98a687b0857b1e9ee28b07940a14b5b**. No effective helper or task schema changes on main. Inspect each patch and its [original helper](https://github.com/ararhenriques/Chord-Lover/blob/8d821bb0b98a687b0857b1e9ee28b07940a14b5b/scripts/test_infrastructure_contracts.py) or [original schema](https://github.com/ararhenriques/Chord-Lover/blob/8d821bb0b98a687b0857b1e9ee28b07940a14b5b/docs/infrastructure/TASK_SCHEMA.json) first. Use Python 3.10+ with jsonschema[format] 4.26.0. Fetch and match the reference. Run [replay-proposals.sh](../../tools/phase10/replay-proposals.sh) without arguments for synthetic-only mode. For C4, after successful standalone readback, also provide the literal published path and separately retained SHA-256 hex. Example invocation follows.

```bash
bash tools/phase10/replay-proposals.sh "$record" "${original_sha256:?}"
```

It uses fresh archives for original, schema only, evidence only and combined compatibility, without modifying any checkout. Retain all attempts.

- **[A32-01](../../tools/phase10/proposals/a32.patch).** The old transfer compares a packet to its own task, projection and supplied hashes. [compare_transfer.py](../../tools/phase10/compare_transfer.py) runs its four-argument function on the modified packet from require_and_promote before the corrected call. Confirm erroneous acceptance for native plus smoke and separately native plus recordings. The replacement requires frozen plan bytes and matching approved checklist digest, independently retained original run bytes and digest and separate issued manifest index. It joins planned checks to original observations and compares identities, lane, controls, expectation, result, exit, reason and required status. Exercise a promotion without changing the flag too. Require rejection of omitted mandatory evidence, dropped check and observation, changed exit, altered reason, missing controls, conflicting execution and rewritten packet or run. Require clean transfers to retain both skips. The CLI with a real run now requires the second digest argument. Update consumers before adoption.
- **[Scheduled phases](../../tools/phase10/proposals/schema.patch).** Extend only the v2 milestone pattern with PHASE-8, PHASE-9 and PHASE-10. Preserve M0–M6, PHASE-7.1–7.7 and genuinely UNSCHEDULED records, existing examples, priority, authority and transition rules. Challenge all seven full records, old and new labels, malformed labels, unauthorized fields, missing authority and mandatory failed/skipped/blocked completion. Old readers reject new values. Upgrade, pin and test every reader, validator and projection before emitting any. On rollback stop scheduled writes and preserve history. Never relabel scheduled work as UNSCHEDULED. Confirm truthful phase authority manually. Hold scheduled dispatch pending approved integration.

**Independent acceptance.** Repeat C4 with a fresh read-back run and independent pre-run pins, byte anchors, operators and manifests. The synthetic handler models one three-check exercise with test-owned copies of trust inputs. It cannot authenticate custody, validate all possible check types or authorize a transition. Always manually compare **every** required and omitted check, flag, control, result, exit, reason, log and artifact against the frozen checklist and separately retained originals, even after correction. Challenge a replaced adjacent receipt and a missing file. Check schema compatibility independently, including historical lifecycle examples. Require separate review, QA, owner-authorized integration proposals against the effective stack and final reruns after drift. Until then both patches remain inert.
