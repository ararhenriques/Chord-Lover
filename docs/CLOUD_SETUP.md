# Codex Cloud setup for Chord Lover

This guide describes supervised Linux x86_64 Codex Cloud provisioning for native C++ development, audits, and Android cross-compilation. Read [ENVIRONMENT_REQUIREMENTS.md](ENVIRONMENT_REQUIREMENTS.md) before publishing the environment; it records the workflows that are still blocked or local-only.

## Rootless cloud audit

Follow [Phase 7.2 preflight](infrastructure/ENVIRONMENT_PROVENANCE.md) to fetch
and identify the target, then run `bash scripts/cloud-setup.sh --audit`.
This requires read access to origin for identity checks. It installs nothing.
Use a clean private Linux x86_64 checkout with Bash, Git, GNU tar and coreutils,
GNU ar, Python 3.9+ and the reviewed G++ 14.2 and Godot 4.7.2 binaries on PATH.
The [audit profile](../scripts/audit_checks.py) pins their executable hashes.
The full installer below targets Godot 4.7 stable and cannot supply this audit
profile by itself. Each run prints
the private run.json path under /tmp. Keep only reviewed non-sensitive evidence.
See the [capability matrix](infrastructure/ENVIRONMENT_CAPABILITY_MATRIX.md)
for exact coverage and outstanding checks.

Full provisioning below requires separate authority and disposable paths for
the profile, SDK, templates, caches and project. Use a fresh project per full
build. Existing build outputs and dirty source caches stop setup.

## Before creating the full build environment

Codex Cloud checks out GitHub, not this computer's OneDrive working tree. The audited application baseline is commit `6ed4d2e` (`Advance Chord Lover to 0.44.1`). Confirm that this commit and the cloud-setup commit containing this document are present on the selected remote branch.

1. Review `git status` and `git diff` locally.
2. Confirm that no credentials, keystores, recordings, samples, APKs, or build directories are staged.
3. Commit any additional intended source or cloud setup changes.
4. Push the commits to `https://github.com/ararhenriques/Chord-Lover.git`.
5. Confirm GitHub shows `scripts/cloud-setup.sh`, this document, and the intended current application code.

Do not create a cloud environment from a stale branch and assume it represents the current app.

## Full build configuration (requires root or passwordless sudo)

In ChatGPT/Codex, open **Settings > Codex Cloud > Environments > Create environment**. Enter the following values.

| Field | Value |
|---|---|
| Environment name | `Chord Lover Linux` |
| Repository | `ararhenriques/Chord-Lover` |
| Branch | The branch containing the reviewed cloud-setup commit; use `main` after it is pushed there |
| Install script | `bash scripts/cloud-setup.sh` |
| Environment variables | Leave empty; the script generates non-secret toolchain variables. Do not install export templates while Linux APK export is blocked. |
| HTTP secrets / Network secrets | Leave empty |
| Enable all public internet access | Off |
| Package managers | On |
| Additional allowed domains | None when the Package managers preset includes GitHub release hosts and `dl.google.com`; otherwise add the exact hosts listed below |
| Tailscale / VPN | Off / not configured |
| OIDC | None |
| HTTP previews | None |
| Privacy > Who can use | Select your workspace if multiple development/audit agents need the environment; otherwise use `Only me` until verification is complete |

If the workspace does not expose a Package managers preset, allow these HTTPS hosts explicitly:

```text
archive.ubuntu.com
security.ubuntu.com
github.com
codeload.github.com
github-cloud.githubusercontent.com
github-cloud.s3.amazonaws.com
release-assets.githubusercontent.com
dl.google.com
```

No credential belongs in an environment variable or HTTP secret for the current build.

### Start skill field

Paste this exact text into **Start skill**:

```text
Read AGENTS.md and docs/ENVIRONMENT_REQUIREMENTS.md. Verify the assigned target, base and candidate under docs/infrastructure/ENVIRONMENT_PROVENANCE.md. Use a fresh private checkout for the rootless audit. It runs gesture, icon and sound designer on reviewed Linux tools. Smoke and recordings require supported integration. Follow AGENTS.md for recording changes. Preserve pins and product boundaries. Full provisioning needs separate authority and fresh disposable roots. Stop on partial state and preserve logs. Do not rerun setup in place. For a completed full build source ~/.local/share/chord-lover/environment.sh and run ctest --test-dir build/cloud-linux --output-on-failure. Report historical Windows failures separately.
```

Review the setup report in a disposable environment. Publication and live adoption require separate authorization. Recheck source identity in every new task.

Official Codex Cloud environment setup and network controls are documented at <https://learn.chatgpt.com/docs/environments/cloud-environments>.

## What the install script does

Full setup is single-use. The script checks for existing or linked host and Android
build outputs, extension bin and .godot before installer actions and again
before compilation. It then performs the following actions in a fresh project.

1. Installs Debian build packages through `cloud-agent-packages` when available, otherwise `apt-get`.
2. Installs checksum-pinned Godot 4.7 stable. Matching export templates are deliberately skipped because Linux APK export is currently blocked and the extracted templates consume about 1.93 GiB.
3. Installs Android command-line tools 20.0, Platform Tools 37.0.0, SDK Platforms 35/36, Build Tools 35.0.1/36.0.0, CMake 3.22.1, and NDK r28b.
4. Creates `~/.local/share/chord-lover/environment.sh` and updates `~/.profile`.
5. Configures external Godot editor settings with the generated JDK/SDK paths.
6. Verifies exact `godot-cpp` and Oboe source commits in a private tool directory.
7. Configures and compiles the Linux C++ core, demo, test executable, and GDExtension adapter.
8. Cross-compiles the Android ARM64 GDExtension.

It intentionally does not run tests. Setup should finish even while the existing native test baseline is under investigation; verification remains an explicit agent action with visible results.

After a reviewed Linux GDExtension mapping makes cloud APK export viable, set `CHORD_LOVER_INSTALL_EXPORT_TEMPLATES=1` in a fresh authorized draft environment before its first setup. Do not enable it merely for native development; the download is about 1.19 GiB and expands to about 1.93 GiB.

Generated paths:

```text
~/.local/share/chord-lover/godot/4.7.stable/godot
~/.local/share/chord-lover/sources/godot-cpp
~/.local/share/chord-lover/sources/oboe
~/.local/share/android-sdk
build/cloud-linux
build/cloud-android-debug
godot/addons/chord_lover/bin/android/Debug/arm64-v8a/libchord_lover_godot.so
```

## Operator walkthrough without installation

1. For an audit, check the proposed checkout, reviewed tool hashes and remote access. Choose `--audit`. Expect the three script suites above and two explicit skips.
2. For full setup, inspect the plan on paper. Require independent authorization, fresh private project, profile, SDK, tools, templates and caches. Check that build/cloud-linux, build/cloud-android-debug, godot/.godot and godot/addons/chord_lover/bin are absent and parents are link-free. Stop before any package or profile action if these conditions fail.
3. Simulate a failed fetch or an existing build. Preserve the original paths, partial repository, verification staging, logs and hashes. Do not delete, repair or adopt them. Start any authorized retry with new roots and reverify both pins. `python3 -B scripts/test_provenance.py` exercises the guard in a synthetic shell with installer functions absent.

## New-task preflight after full provisioning

Run this from the repository root in every new cloud task:

```bash
source "$HOME/.local/share/chord-lover/environment.sh"
git status --short
git rev-parse HEAD
godot --version
cmake --version
g++ --version | head -n 1
java -version
"$ANDROID_HOME/cmdline-tools/20.0/bin/sdkmanager" --sdk_root="$ANDROID_HOME" --list_installed
```

Record the Git commit in audit results. Independent agents must use separate tasks/workspaces or separate branches; build directories are local to each task.

## Exact Linux build and verification commands

### Host C++ core, tests, demo, and adapter compilation

Full setup already runs configure and build. Use the following commands only in a fresh project with separately verified dependency paths. Keep Python bytecode disabled during both phases.

```bash
source "$HOME/.local/share/chord-lover/environment.sh"
export PYTHONDONTWRITEBYTECODE=1

cmake -S . -B build/cloud-linux -G Ninja \
  -DCMAKE_BUILD_TYPE=Debug \
  -DCHORD_LOVER_BUILD_TESTS=ON \
  -DCHORD_LOVER_BUILD_DEMO=ON \
  -DCHORD_LOVER_BUILD_GODOT_EXTENSION=ON \
  -DFETCHCONTENT_FULLY_DISCONNECTED=ON \
  "-DFETCHCONTENT_SOURCE_DIR_GODOT_CPP=$GODOT_CPP_SOURCE"

cmake --build build/cloud-linux --parallel
```

Run the native test executable through CTest:

```bash
ctest --test-dir build/cloud-linux --output-on-failure
```

The Linux native test has passed in the Phase 7.2 subset. The historical Windows stack overflow remains unresolved. Record exit status and logs per candidate.

Render and inspect an offline WAV:

```bash
./build/cloud-linux/native/chord_lover_render_demo \
  build/cloud-linux/chord-lover-demo.wav

test -s build/cloud-linux/chord-lover-demo.wav
file build/cloud-linux/chord-lover-demo.wav
```

The Linux host adapter can be compiled, but the checked-in `.gdextension` manifest cannot load it. Compilation is not proof that Godot tests run.

### Android ARM64 GDExtension cross-build

```bash
source "$HOME/.local/share/chord-lover/environment.sh"
export PYTHONDONTWRITEBYTECODE=1

ANDROID_CMAKE="$ANDROID_HOME/cmake/3.22.1/bin/cmake"
ANDROID_NINJA="$ANDROID_HOME/cmake/3.22.1/bin/ninja"

"$ANDROID_CMAKE" -S . -B build/cloud-android-debug -G Ninja \
  "-DCMAKE_MAKE_PROGRAM=$ANDROID_NINJA" \
  "-DCMAKE_TOOLCHAIN_FILE=$ANDROID_NDK_HOME/build/cmake/android.toolchain.cmake" \
  -DANDROID_ABI=arm64-v8a \
  -DANDROID_PLATFORM=android-29 \
  -DANDROID_STL=c++_static \
  -DCMAKE_BUILD_TYPE=Debug \
  -DFETCHCONTENT_FULLY_DISCONNECTED=ON \
  "-DFETCHCONTENT_SOURCE_DIR_GODOT_CPP=$GODOT_CPP_SOURCE" \
  "-DFETCHCONTENT_SOURCE_DIR_OBOE=$OBOE_SOURCE" \
  -DCHORD_LOVER_BUILD_TESTS=OFF \
  -DCHORD_LOVER_BUILD_DEMO=OFF \
  -DCHORD_LOVER_BUILD_GODOT_EXTENSION=ON

"$ANDROID_CMAKE" --build build/cloud-android-debug \
  --target chord_lover_godot --parallel

test -s godot/addons/chord_lover/bin/android/Debug/arm64-v8a/libchord_lover_godot.so
file godot/addons/chord_lover/bin/android/Debug/arm64-v8a/libchord_lover_godot.so
```

This cross-build is expected from the CMake layout but has not been run on Linux in this audit. The same build succeeds on Windows with NDK r28b.

### Godot/GDScript tests

Use the rootless audit above for a clean import, gesture, icon and sound designer.
Keep smoke and recordings SKIPPED on Linux. There is no mapped Linux
`ChordSynthStream` extension. Run all five on a verified Windows integration
host and check exit through shutdown.

## Exact verified Windows commands

Historical commands follow. For current verification start in a fresh disposable
LF checkout with Python 3.9+, Git and a Visual Studio x64 developer shell.
Keep bytecode disabled for desktop and Android generation.

```powershell
$env:PYTHONDONTWRITEBYTECODE = "1"
cmake -S . -B build `
  -DCHORD_LOVER_BUILD_TESTS=ON `
  -DCHORD_LOVER_BUILD_DEMO=ON `
  -DCHORD_LOVER_BUILD_GODOT_EXTENSION=ON
cmake --build build --config Debug --parallel 8
Push-Location build
ctest -C Debug --output-on-failure
Pop-Location
```

The final three lines are necessary with the installed CMake 3.19; its `ctest` does not handle the newer `--test-dir` workflow used in the README.

Run Godot tests individually so a shutdown crash is attributed to the correct suite:

```powershell
$godot = '.\.tools\godot-4.7\Godot_v4.7-stable_win64_console.exe'
& $godot --headless --path godot --script res://tests/gesture_test.gd
& $godot --headless --path godot --script res://tests/sound_designer_test.gd
& $godot --headless --path godot --script res://tests/smoke_test.gd
& $godot --headless --path godot --script res://tests/recordings_test.gd
& $godot --headless --path godot --script res://tests/icon_test.gd
```

Build and export a debug Android APK:

```powershell
.\scripts\build-android.ps1 -Configuration Debug
& $godot --headless --path godot `
  --export-debug 'Android Playability' `
  '..\builds\android\chord-lover-cloud-check.apk'
```

Verified on 2026-12-11:

- Windows desktop C++ and GDExtension build: succeeded.
- Android ARM64 GDExtension build: succeeded.
- Android debug APK export/sign/verification: succeeded.
- Gesture, Sound Designer, smoke, and icon Godot tests: passed with exit code 0.
- Native CTest: failed with a stack overflow (`0xC00000FD`).
- Recording test: printed `Chord Lover recordings tests passed`, then Godot crashed at shutdown with `0xC0000005`.

## Functionality that must remain local

Cloud compilation cannot verify:

- Touch latency and multi-touch behavior.
- AAudio/Oboe stream negotiation, underruns, buffer behavior, and audio focus.
- Audible preset quality, clipping, crackle, voice transitions, speakers/headphones, and Bluetooth behavior.
- Vibration intensity and tactile timing.
- Android background/resume, calls, notifications, and interruptions.
- Android document picker, sharing, MIDI/WAV export UX, and storage permissions.
- Player-piano playback on a physical device after recording changes.
- Both landscape orientations and all keyboard layouts on real screen sizes.
- APK installation/update behavior through ADB.
- Release signing and store distribution.
- Any iOS behavior; the repository has no iOS build configuration.

Follow [android-device-test.md](android-device-test.md). If recording, metadata, export, audio lifecycle, or player-piano behavior changes, `AGENTS.md` additionally requires the recordings regression and an on-device playback check when a device is connected.

## Reproducibility and audit notes

- Never copy the local debug keystore into Git or Codex environment settings.
- Production signing values must be managed separately as secrets only when a release workflow is intentionally designed.
- Do not treat a populated ignored `build/` directory as a dependency; clean cloud tasks must fetch/build everything.
- Keep full public internet access disabled. The listed package/download hosts are sufficient.
- Record `git rev-parse HEAD`, tool versions, and failing test output in every audit report.
- Republish the Codex Cloud environment after changing its install script or toolchain; existing running tasks retain their old snapshot.
