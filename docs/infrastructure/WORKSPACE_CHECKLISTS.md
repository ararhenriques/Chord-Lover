# Workspace operating checklists

Use the checklist for the action at hand. Put the decision, responsible person and missing evidence first in the PR or handoff. The [branch rules](BRANCH_MANAGEMENT.md), [reservation procedure](PARALLEL_DEVELOPMENT.md) and [custody rules](WORKSPACE_LIFECYCLE.md) supply the gates behind these steps.

## Start a cloud assignment

- [ ] Confirm objective, exclusions, current authority, independent reviewer/verifier, resource reservations and acceptance lanes. Start in a private checkout. Inspect existing local work before switching. Assume a later session may start empty.
- [ ] In Bash set `target` (short branch name), `expected_base` (independently supplied full SHA) and `task_branch` from the assignment. Run the following in the checkout. Stop on a mismatch or any unexplained file, including ignored build inputs. An empty status at this step is appropriate for a fresh clone.

```bash
set -eu
: "${target:?assigned target}" "${expected_base:?assigned base SHA}" "${task_branch:?assigned new branch}"
test "$(git remote get-url origin)" = "https://github.com/ararhenriques/Chord-Lover.git"
git fetch --no-tags origin "refs/heads/$target:refs/remotes/origin/$target"
advertised=$(git ls-remote --exit-code origin "refs/heads/$target")
test "${advertised%%[[:space:]]*}" = "$expected_base"
test "$(git rev-parse "refs/remotes/origin/$target^{commit}")" = "$expected_base"
state=$(git status --porcelain=v1 --untracked-files=all --ignored)
test -z "$state"
git switch --no-track -c "$task_branch" "$expected_base"
test "$(git rev-parse HEAD)" = "$expected_base"
git rev-parse HEAD 'HEAD^{tree}'
```

- [ ] Record the full base, tree, target, task revision and session. Use the [private layout](WORKSPACE_MANAGEMENT.md#directory-contract). Inventory tool versions, free disk, actual inputs and supported lane. Keep provisioning separate. Reserve enough space to retain failed and repeated runs. Bind work to the named candidate before checks.
- [ ] Use the Linux replay below for supported checks. Preserve failed runs and record all skips. Keep the [accepted scope](ENVIRONMENT_REVERIFICATION_3.md) and [other platform obligations](ENVIRONMENT_CAPABILITY_MATRIX.md) separate.

## Verify the Linux candidate

- [ ] Follow [environment provenance](ENVIRONMENT_PROVENANCE.md) on a private rootless Linux host. Review scripts and verify the pinned compiler and Godot hashes first. Use a fresh complete LF source clone with canonical HTTPS origin, full history, no shared Git directory, alternates, shallow or partial checkout, replacements, grafts, overrides, filters or inherited outputs. Inspect ignored and untracked files. Preserve unexpected work and stop. Never invoke the no-argument installer for verification.
- [ ] Independently obtain the short target branch, full current target SHA, exact assigned candidate commit and tree. For a main baseline the two commits coincide. For a stack use its actual destination. Fetch and select the named candidate in the clean clone first. Never derive the assignment from local HEAD. Set `CHORD_TARGET`, `CHORD_BASE`, `CHORD_CANDIDATE` and `expected_tree` from those pins. Run this Bash block from the clone root.

```bash
set -euo pipefail
: "${CHORD_TARGET:?assigned destination}" "${CHORD_BASE:?assigned target SHA}"
: "${CHORD_CANDIDATE:?assigned commit}" "${expected_tree:?assigned tree}"
export CHORD_TARGET CHORD_BASE CHORD_CANDIDATE
test "$(id -u)" != 0
test "$(git remote get-url origin)" = https://github.com/ararhenriques/Chord-Lover.git
git fetch --no-tags origin "refs/heads/$CHORD_TARGET:refs/remotes/origin/$CHORD_TARGET"
advertised=$(git ls-remote --exit-code origin "refs/heads/$CHORD_TARGET")
test "${advertised%%[[:space:]]*}" = "$CHORD_BASE"
test "$(git rev-parse "refs/remotes/origin/$CHORD_TARGET^{commit}")" = "$CHORD_BASE"
test "$(git rev-parse HEAD)" = "$CHORD_CANDIDATE"
test "$(git rev-parse 'HEAD^{tree}')" = "$expected_tree"
git merge-base --is-ancestor "$CHORD_BASE" "$CHORD_CANDIDATE"
python3 -B scripts/provenance.py
bash scripts/cloud-setup.sh --audit
```

- [ ] Use the exact published `/tmp/chord-audit.*/run.json` path printed by this invocation. Keep it private. In the same shell, tool environment and checkout set `record` to that literal path. Never select the newest directory, a pending file or a previous success.

```bash
: "${record:?printed run.json path}"
python3 -B scripts/audit_checks.py "$record"
sha256sum "$record"
cat "${record%/*}/run.sha256"
```

- [ ] Require both commands and standalone verification to succeed. Compare SHA-256 with the adjacent receipt and retain the original ID and digest separately for independent review. Inspect complete state, recorded target, fetched and advertised base, candidate/head, tree, source file manifest and digest, verified compiler inputs, generated files, logs, exits, diagnostics and artifact hashes. Require native, render/WAV, import and compatible Godot checks to pass. Smoke and recordings skip for absent Linux mapping only. Keep Windows and device gates open. Retain the entire run including failures under [custody rules](ARTIFACT_RETENTION.md).
- [ ] Before handoff and integration refetch main and the actual target, compare live advertisements, candidate and dependency history. On movement stop approval and [reconcile drift](#reconcile-an-outdated-development-branch). Repeat on the newly assigned combined candidate and actual final integration.

## Start a Windows assignment

- [ ] The supervising operator chooses a short, nonsynced path and a clean clone, or a trusted worktree for ordinary edits. Confirm the actual checkout, target, grant and disk. Keep the owner's existing editor/project and personal profile out of the test.
- [ ] In PowerShell set `$Target`, `$ExpectedBase` and `$TaskBranch` from the assignment. From a fresh clone run the following. Inspect errors and preserve any unexpected checkout.

```powershell
if (!$Target -or !$ExpectedBase -or !$TaskBranch) { throw 'Missing assignment inputs' }
$origin = git remote get-url origin
if ($LASTEXITCODE -ne 0 -or $origin -ne 'https://github.com/ararhenriques/Chord-Lover.git') { throw 'Check origin' }
git fetch --no-tags origin "refs/heads/${Target}:refs/remotes/origin/${Target}"
if ($LASTEXITCODE -ne 0) { throw 'Fetch failed' }
$advertised = git ls-remote --exit-code origin "refs/heads/$Target"
if ($LASTEXITCODE -ne 0 -or ($advertised -split '\s+')[0] -ne $ExpectedBase) { throw 'Target drift' }
$fetched = git rev-parse "refs/remotes/origin/${Target}^{commit}"
if ($LASTEXITCODE -ne 0 -or $fetched -ne $ExpectedBase) { throw 'Fetched base mismatch' }
$state = git status --porcelain=v1 --untracked-files=all --ignored
if ($LASTEXITCODE -ne 0 -or $state) { throw 'Inspect existing work and build inputs' }
git switch --no-track -c $TaskBranch $ExpectedBase
if ($LASTEXITCODE -ne 0) { throw 'Branch creation failed' }
git rev-parse HEAD 'HEAD^{tree}'
```

- [ ] For a trusted linked checkout, use `git worktree list --porcelain` and, in place of switching the existing checkout, `git worktree add -b $TaskBranch $NewPath $ExpectedBase` after checking the path and branch are unused. Compare the new checkout's HEAD with the assignment. Use a complete independent clone for Phase 7.2 provenance replay.
- [ ] For integration runs confirm x64 Godot 4.7, toolchain and pinned bindings, actual loaded DLL path/hash, registered `ChordSynthStream` and processing mixer. Probe private temp, imports and `user://`. Capture gesture, icon, sound designer, smoke and recordings separately through shutdown. For recording, metadata, export, audio lifecycle or player-piano changes, execute the Windows command in [AGENTS.md](../../AGENTS.md) in the isolated project with the approved executable available at the expected path. Verify advancing saved WAV, synchronized highlights, event-only fallback and legacy audio-only progress. When an Android device is connected, add the on-device playback check after installing the updated APK.

## Prepare an independent review

- [ ] Confirm [separate author, reviewer and verifier sessions](OPERATIONAL_POLICY.md#who-can-decide), their actual provider accounts and the brief's base, target, PR number, frozen proposed SHA and dependency/checklist digests. Read the diff and candidate instructions before executing candidate code. Use a fresh independent clone without author profiles or build outputs.
- [ ] Verify the current target against the assigned base using the fetch/comparison steps above. In Bash supply `pr`, `expected_head` and `expected_base` from the review assignment. Compare the provider's PR head/base as well.

```bash
set -eu
git fetch --no-tags origin "refs/pull/$pr/head"
test "$(git rev-parse 'FETCH_HEAD^{commit}')" = "$expected_head"
git switch --detach "$expected_head"
git merge-base --is-ancestor "$expected_base" HEAD
git rev-parse HEAD 'HEAD^{tree}'
git diff --name-status "$expected_base" HEAD
git diff --check "$expected_base" HEAD
```

- [ ] A historical fork explains a draft diff only. Use `git merge-base "$expected_base" "$expected_head"` to locate it. If current target ancestry fails above, stop. Preserve the old head and have the assigned integrator build a fresh descendant from the verified destination and authorized heads in order. Obtain fresh pins and [verify that combined candidate](#verify-the-linux-candidate).
- [ ] Review the complete diff, inputs, indirect consumers and first failures. Reproduce the required checks privately. Bind findings, results and limitations to this candidate. Use a separate review branch only for tracked findings. Return drift or missing required evidence to coordination.

## Coordinate two simultaneous assignments

- [ ] Compare both briefs, exact bases, dependency pins, paths/interfaces and device/build/profile reservations. Mark each proposed activity as drafting, implementation or integration. Check what each consumes as well as what it writes.
- [ ] Give each task one writer, checkout and private run roots. Assign one boundary integrator on overlap. Freeze the shared contract and queue its consumers or narrow the scopes via reviewed redispatch. Queue the device and mutable SDK updates.
- [ ] Serialize coordinator operations. Until concurrent-dispatch controls are demonstrated, exercise the plan synthetically and dispatch sequentially. For an eligible pair, release each action only under its own currently valid grant. On lost contact hold reservations pending confirmed stop.
- [ ] Record the join order and exact input heads. Recheck both reservations, current target and graph at handoff. Test and independently review the combined candidate before owner merge.

## Reconcile an outdated development branch

- [ ] Stop candidate approval. Preserve the old full head, dirty work, logs and approved target identity. Fetch `main` **and** the actual target. Cross-check both advertisements. Determine whether paths, interfaces, accepted dependency bundles, fixtures or review assumptions changed.
- [ ] Compare old and new target with `git diff --name-status "$old_base" "$new_target"` and list the task commits with `git log --oneline "$old_base..$old_head"`. Record any unrelated history or merge commits before choosing what to carry forward.
- [ ] After impact review and fresh authorization, use a fresh branch on the verified new target and apply only reviewed, scoped task commits in order, or merge that target into the private task branch. Preserve the old candidate under a recoverable ref. Avoid rewriting a published review head. If a semantic conflict is unresolved, stop and involve the boundary owner.
- [ ] Bind new candidate/tree and pins, inspect the effective diff, rebuild the combined candidate privately, repeat affected checks and renew approvals. Recheck `main` and the destination before owner merge. Verify the actual integrated commit independently.

## Prepare an Android device-testing session

- [ ] Reserve one supervised device alias, operator, route and time window. Reconcile any previous run or pending writes. Agree on install/upgrade and permitted fixture data. Preserve user data. Keep device serials and local paths in private operator records.
- [ ] Record candidate, configuration, JDK/SDK/NDK/templates, target ABI, native library and APK SHA-256. Use `Get-FileHash -Algorithm SHA256 -LiteralPath $Apk` or `sha256sum "$apk"`. Confirm the expected digest against the handoff and identify the device with `adb devices -l`. Use the selected serial for each adb action.
- [ ] Have the authorized local operator install that exact APK for the approved case. Confirm installed package/version/ABI and APK identity, plus loaded native library/build ID where required. On mismatch block the runtime result. Follow the [physical device protocol](../android-device-test.md) for touch, audio focus, route and interruption. For recording changes verify actual advancing playback on device.
- [ ] Record device class/OS, route, observations by criterion, failure logs and limits. Keep build/export, installation, physical behavior and human listening results distinct. Stop capture, preserve evidence, record final device state and obtain a positive return acknowledgement before the next slot.

## Complete a workspace handoff

- [ ] Lead with task/revision, candidate and decision needed, named recipient and due gate. Include scope/exclusions, requirements or phase authority, target/base, source/tree, PR, commit range, changed paths, dependency/checklist digests and reservations.
- [ ] Attach criterion-by-criterion expected and actual outcomes, negative controls, lane, run ID and reference, observation ID, manifest and digest, exit through shutdown, hashes and retained references. Name first failures, missing checks, findings, lessons, risks, next operator and restart condition.
- [ ] Stop editing. Inventory staged, unstaged, untracked, ignored and unpushed work and all device/branch holds. Transfer only authorized contents through approved custody. Keep restricted bytes and personal identifiers out of the PR.
- [ ] Recipient fetches exact refs, verifies retrievability and hashes against the independent anchor, and acknowledges or returns specific gaps. Record grant disposition and separate evidence holds. Keep the workspace while any mandatory or unique material lacks verified custody. Apply the [retirement decision](WORKSPACE_LIFECYCLE.md#retirement-decision).
