# Environment provenance · Phase 7.2

## Read-only checks and target selection

Use a private disposable host with trusted tools and Git configuration, no
concurrent writers, no secrets or user data. Review scripts before execution.
Use a fresh LF checkout (including on Windows), with no linked inputs, custom
filters, environment overrides or inherited build caches. Record the assignment's
full candidate SHA independently. From the repository root in Bash, prepare
the tracking ref explicitly (fetch updates Git metadata only).

```bash
export CHORD_TARGET=main
git fetch origin "refs/heads/$CHORD_TARGET:refs/remotes/origin/$CHORD_TARGET"
git ls-remote --exit-code origin "refs/heads/$CHORD_TARGET"
git rev-parse "refs/remotes/origin/$CHORD_TARGET^{commit}" HEAD HEAD^{tree}
git status --short --ignored
python3 -B scripts/provenance.py
bash scripts/cloud-setup.sh --audit
```

For a stack set CHORD_TARGET to the intended base branch before fetching.
Default verification requires HEAD equal to that tip. For a reviewed local
descendant export CHORD_CANDIDATE with the exact assigned 40-digit candidate
before either Python or audit. Never infer approval from the current checkout.
The checker compares the canonical HTTPS origin, live advertisement, tracking
commit, ancestry and raw HEAD files. A missing ref, stale base, unavailable
network, dirty index, untracked or ignored input fails closed. Preserve the
checkout and investigate in a new private copy. Recheck after target movement.
Inspection runs version probes and Git reads. It never installs or fetches.

## Build inputs and provisioning

The no-argument cloud installer can change packages, SDK, templates and
profiles. Use only with separate authorization and entirely disposable roots.
It creates absent dependency directories and verifies existing ones without
replacement. Direct CMake can provision missing sources. For verification use
explicit absolute FETCHCONTENT_SOURCE_DIR_GODOT_CPP and, on Android,
FETCHCONTENT_SOURCE_DIR_OBOE overrides with FETCHCONTENT_FULLY_DISCONNECTED=ON
in a fresh build. Run these read-only checks before and after building.

```bash
python3 -B scripts/provenance.py godot-cpp "$GODOT_CPP_SOURCE" 60b5a4196de8442b43b32ba68ebe1e79cfcb762f
python3 -B scripts/provenance.py oboe "$OBOE_SOURCE" a81bb9f87d4105b84b682685d3bfbb5beca371d1
```

The verifier compares Git blob bytes, file sets and the SHA-256 manifest
of sorted relative paths and file hashes against the approved clean pins.
Reject moved aliases as substitutes. Compare `git ls-remote` for the upstream
4.5 branch and peeled 1.10.0 tag when reviewing changes. Freeze the current
pins until separately reviewed. Python 3.9+ and Git are required. Set
PYTHONDONTWRITEBYTECODE=1 throughout generation and compilation.

Use the [existing commands](../CLOUD_SETUP.md) with separate disposable
project copies per configuration. PowerShell consumes build/_deps/godot_cpp-src
from desktop configuration and resolves Oboe via pinned CMake. Record actual
CMakeCache.txt, resolved SDK paths, compiler/linker versions, flags, generator
and API JSON hashes. Enable CMAKE_EXPORT_COMPILE_COMMANDS with Ninja, collect
`ninja -C BUILD -t deps`, verbose link output and generated binding hashes.
For MSVC retain /showIncludes and build logs. Compare all included paths with
the verified tree, dependency manifests, system toolchain and a second clean
generation. Reject unexplained overrides, stale intermediates or differences.
Configuration alone cannot certify later compiles.

Extension CMake writes into godot/addons/chord_lover/bin even for out-of-tree
builds. Start without bin or .godot. Hash the resulting mapped configuration
and ABI. On Windows compare the running Godot process module path and
Get-FileHash SHA256 with the built DLL in a supervised run. On Android compare
the packaged ABI library (document stripping and build ID), installed APK and
loaded path/build ID from authorized debug diagnostics. Block identity claims
if unavailable. Never infer loading from file presence.

## Provisional run record

The audit prints a private /tmp path. run.json contains id, UTC, environment
(including source, tree, tool paths, versions, hashes and pins), ordered checks,
compiler inputs, generated files, artifacts, missing lanes and limitations.
Each external test has argv, expected outcome, exit and log hash when completed.
Internal checks use status and reason. PASS requires matching output and exit,
FAIL records violations, SKIPPED denotes unsupported suites, BLOCKED includes
missing tools and work not reached. Only three exact absent Linux mapping
diagnostics are tolerated. Inspect raw logs as well. An interrupted or incomplete
record cannot approve a run. Bash and Python must start to create the record.
Profiles, logs and source paths can be sensitive. Keep private, review and
redact before any separately authorized transfer. This format is provisional
and grants no retention, transfer or cleanup authority.
