# Chord Lover environment requirements

For current Linux coverage and verified build procedures see the [Phase 7.2 matrix](infrastructure/ENVIRONMENT_CAPABILITY_MATRIX.md). Historical workstation observations below remain scoped to their original runs.

Audit date: 2026-12-11
Audited application baseline: `6ed4d2e` (`Advance Chord Lover to 0.44.1`)

This document separates facts observed on the existing Windows workstation from requirements declared by repository files and from Linux behavior that has not yet been exercised.

## Status labels

- **Verified (Windows):** observed or executed successfully on the current workstation.
- **Declared:** explicitly required by a checked-in build or project file.
- **Expected:** supported by portable source/build structure, but not executed on Linux during this audit.
- **Blocked:** a concrete repository gap prevents the workflow.
- **Missing:** required for a complete workflow but not present in Git.

## Technology stack

| Layer | Technology | Version / standard | Status |
|---|---|---:|---|
| Application/UI | Godot Engine and GDScript | Godot `4.7.stable.official.5b4e0cb0f` | Verified (Windows) |
| Native synthesis/DSP | ISO C++ | C++17 | Declared and Verified (Windows) |
| Build system | CMake | Minimum `3.19` | Declared |
| Windows compiler | MSVC x64 | `19.28.29914`, Visual Studio Build Tools 2019 `16.9.4` | Verified (Windows) |
| Cloud/Linux compiler | GCC/G++ from Debian `build-essential` | C++17-capable; exact distro patch varies | Expected |
| Build executor | MSBuild on Windows; Ninja in cloud and Android builds | Local Ninja `1.10.2` | Verified (Windows) / Expected (Linux) |
| Godot native binding | `godot-cpp` | 4.5 lineage, exact commit `60b5a4196de8442b43b32ba68ebe1e79cfcb762f` | Declared / observed cache |
| Android audio | Oboe/AAudio | Oboe `1.10.0`, exact commit `a81bb9f87d4105b84b682685d3bfbb5beca371d1` | Declared and Verified (Windows cross-build) |
| Android native toolchain | Android NDK | r28b, `28.1.13356709` | Declared and Verified |
| Android SDK | Platforms 35 and 36; Build Tools 35.0.1 and 36.0.0 | See Android notes below | Verified locally |
| Android native API floor | `android-29` | Passed to CMake | Declared |
| APK manifest SDKs | min 24, target/compile 36 in the audited APK | Selected by Godot because preset fields are blank | Verified (Windows export) |
| Java toolchain | OpenJDK/Temurin | JDK 17; local `17.0.19+10` | Required by Godot Android export / Verified |
| Recording and sample I/O | Standard-library file/thread APIs and RIFF/WAV | No third-party codec | Source inspection |

There is no Node, Python application dependency, package manager manifest, database, web server, backend API, telemetry service, or runtime network service. Python 3.9+ and Git are required for extension CMake configuration, pinned dependency verification, binding generation and auditing. Core-only CMake builds can disable the extension. Use fresh private roots for full provisioning and every verified configuration. Preserve partial attempts and follow the [operator walkthrough](CLOUD_SETUP.md#operator-walkthrough-without-installation).

## Repository dependencies and versions

`CMakeLists.txt` is the dependency manifest:

1. `godot-cpp`, fetched from `https://github.com/godotengine/godot-cpp.git`, 4.5 lineage, exact cloud commit.
2. Oboe, Android only, fetched from `https://github.com/google/oboe.git`, 1.10.0 lineage, exact cloud commit.
3. The C++ standard library and operating-system APIs.

The source does not vendor either dependency. A clean build therefore needs GitHub access unless an agent supplies CMake `FETCHCONTENT_SOURCE_DIR_*` overrides. The cloud setup clones and verifies the exact audited commits, then supplies those overrides; direct CMake also pins and checks source manifests with Python 3.9+.

The Godot runtime is 4.7 while `godot-cpp` is pinned to 4.5. The extension declares `compatibility_minimum = "4.5"`; this combination builds and runs on the Windows workstation. It is a deliberate version skew to preserve unless separately reviewed.

## Compilers, SDKs, runtimes, and build tools

### Rootless Linux subset

See the [audited tool identities](../scripts/audit_checks.py) for the current
G++ and Godot 4.7.2 profile. This subset needs neither an SDK nor CMake.
The real import, gesture, icon and sound designer suites can run. Smoke
and recordings require a mapped extension. Tool changes need review and
fresh controls. Full setup installs a different engine build.

### Codex Cloud / Linux full provisioning

- Ubuntu or Debian, x86_64.
- CMake 3.19 or newer.
- GCC/G++ with complete C++17 support.
- Ninja.
- Git, curl, unzip, zip, CA certificates, Python 3.9+.
- OpenJDK 17.
- Godot 4.7 stable Linux x86_64 binary.
- Godot 4.7 stable export templates for Android export work. The default cloud setup omits them while Linux APK export remains blocked; enable the documented optional install only after that blocker is fixed.
- Android command-line tools 20.0 (`14742923`).
- Android Platform Tools 37.0.0.
- Android SDK Platform 35 and 36.
- Android Build Tools 35.0.1 and 36.0.0.
- Android CMake 3.22.1.
- Android NDK `28.1.13356709` (r28b).
- Platform Tools are useful for inspecting APKs, but a cloud VM cannot replace a physical-device test.

The setup script pins downloadable Godot artifacts by SHA-256 and Android command-line tools by Google's published SHA-1. Android `sdkmanager` validates SDK packages using Google's repository metadata.

### Existing Windows workstation

- Visual Studio Build Tools 2019 16.9.4, MSVC 19.28.29914, Windows SDK 10.0.19041.0.
- Visual Studio-bundled CMake 3.19.20122902-MSVC_2.
- Android SDK-bundled CMake 3.22.1 and Ninja 1.10.2.
- Temurin JDK 17 at `%LOCALAPPDATA%\Programs\Temurin17\jdk-17`.
- Godot console executable at `.tools\godot-4.7\Godot_v4.7-stable_win64_console.exe`.

The `cmake` and `ninja` commands are not currently on the normal Windows `PATH`; a Visual Studio developer shell or explicit executable path is required. The normal `java` command currently resolves to Java 8, not the JDK 17 used by Godot.

## Environment variables

The application has no runtime environment variables and requires no secrets.

| Variable | Purpose | Required where | Source |
|---|---|---|---|
| `ANDROID_HOME` | Android SDK root used by build tooling | Android native build/export | `scripts/cloud-setup.sh` generates it |
| `ANDROID_SDK_ROOT` | Compatibility alias for Android SDK root | Some Android tools | Generated; same value as `ANDROID_HOME` |
| `ANDROID_NDK_HOME` | NDK r28b root | Android CMake commands | Generated |
| `JAVA_HOME` | JDK 17 root | Godot Android export | Generated from `javac` |
| `GODOT_BIN` | Stable path to Godot 4.7 | Documentation/test commands | Generated convenience variable |
| `PATH` | Exposes Godot, SDK command-line tools, ADB, and Android CMake | All cloud shells | Generated |

The generated file is `~/.local/share/chord-lover/environment.sh`. Source it in every non-login shell. `.env.example` documents equivalent non-secret values; do not store credentials there.

The existing PowerShell Android script reads `ANDROID_HOME` but ignores `ANDROID_SDK_ROOT`. When `ANDROID_HOME` is absent, it falls back to `%LOCALAPPDATA%\Android\Sdk`. On the audited workstation, `ANDROID_SDK_ROOT` points elsewhere but is not used by that script.

## Files outside the repository

These are required or generated locally and are intentionally ignored by Git:

| External location | Purpose | Recreated by cloud setup? |
|---|---|---:|
| `.tools/godot-4.7/` | Local Windows Godot 4.7 binary | Linux equivalent: yes |
| `%APPDATA%\Godot\export_templates\4.7.stable` | Godot export templates | Optional under Linux; omitted by default while APK export is blocked |
| `%APPDATA%\Godot\editor_settings-4.7.tres` | Android SDK and JDK paths | Yes, under Linux XDG config directory |
| `%APPDATA%\Godot\keystores\debug.keystore` | Auto-generated Android debug signing key | No file is copied; Godot may generate a new debug key |
| `%LOCALAPPDATA%\Android\Sdk` | Android SDK/NDK/CMake/ADB | Yes |
| `%LOCALAPPDATA%\Programs\Temurin17\jdk-17` | JDK 17 | Linux OpenJDK 17 equivalent: yes |
| Visual Studio Build Tools installation | Windows compiler, CMake, Ninja | No; Linux uses GCC/Ninja |
| `build/_deps/` and Android build `_deps/` | Locally fetched `godot-cpp` and Oboe sources | Cloud setup instead uses verified sources under `~/.local/share/chord-lover/sources` |
| Godot `user://` data | Settings, presets, samples, patterns, recordings, test files | Runtime-generated; not a build input |

No attachment under `.codex-remote-attachments` is referenced by the application or build.

## Historical platform compatibility matrix · 2026-12-11

| Component | Linux cloud status | Evidence / limitation |
|---|---|---|
| Portable native core | **Expected; not Linux-tested in this audit** | Uses C++17 standard library only and has no Windows conditionals. Windows build works. |
| Native core unit executable | **Expected, but baseline currently unhealthy** | Windows execution currently terminates with `0xC00000FD` (stack overflow). Linux result is unknown. |
| Offline WAV renderer | **Expected; not Linux-tested** | Standard C++ file I/O only. |
| Godot GDExtension compilation | **Expected; not Linux-tested** | CMake has a non-MSVC branch and no host-specific source, but runtime manifest is incomplete. |
| Full Godot project and extension tests | **Blocked on Linux** | `chord_lover.gdextension` has Windows and Android libraries only; no `linux.debug.x86_64` or `linux.release.x86_64` entry. |
| Android ARM64 native library | **Expected; not Linux-tested** | NDK CMake flow is platform-neutral; Windows cross-build succeeds. |
| Android APK export | **Not claimed cloud-compatible** | Linux Godot cannot load/register `ChordSynthStream` until the Linux GDExtension entry/path is supplied. Release signing is also absent. |
| Windows desktop DLL and full Godot tests | **Local Windows only** | Requires MSVC and checked-out ignored DLL output. |
| Physical Android behavior | **Local device only** | Requires USB/ADB device, speakers, touchscreen, vibration, Android document picker, lifecycle/audio focus, and latency measurement. |
| iOS | **Unsupported by current repository** | No iOS export preset, Xcode build, iOS audio adapter, or signing configuration. Requires macOS/Xcode. |

## Windows-specific dependencies and issues

1. `scripts/build-android.ps1` is PowerShell-only and contains absolute Visual Studio 2019 fallback paths.
2. `AGENTS.md` names a Windows-only Godot executable path.
3. The GDExtension manifest names Windows `.dll` and Android `.so` artifacts but no Linux artifact.
4. Desktop CMake is currently generated with Visual Studio 16 2019/MSBuild.
5. The repository lives in OneDrive and its path contains a space. All commands and scripts must quote paths.
6. The local CMake 3.19 `ctest` does not understand the newer `--test-dir` behavior reliably; run `ctest` with the build directory as the working directory.

## Network access and external services

Build/setup requires outbound HTTPS only:

- Ubuntu/Debian package repositories.
- `github.com`, `codeload.github.com`, and GitHub release-asset hosts for `godot-cpp`, Oboe, Godot, and export templates.
- `dl.google.com` for Android command-line tools and SDK packages.

No credentials, HTTP secrets, VPN, OIDC identity, backend service, database, or inbound preview port is required. The application export preset disables Android internet permission.

GitHub access is required for repository checkout. The current remote is the public repository `https://github.com/ararhenriques/Chord-Lover.git`.

## Missing or incomplete configuration

1. **No Linux GDExtension library mapping.** This blocks extension integration, smoke and recordings. The rootless script subset runs.
2. **Partial Linux runner.** The rootless audit covers a subset. Production CI remains pending.
3. **No repository dependency lockfile or container image.** CMake pins both commits. Host SDK and system package revisions still need per-run evidence.
4. **Android target selection is implicit.** `min_sdk` and `target_sdk` are blank in `export_presets.cfg`. The audited APK used compile/target SDK 36 and minimum SDK 24 because SDK 36 was newest locally.
5. **No release signing configuration.** Debug APK export works; a production release requires a separately managed keystore and credentials. Never commit them.
6. **No iOS toolchain/export configuration.** Android is the only mobile export currently defined.
7. **Native test baseline failure.** The current Windows native test executable stack-overflows.
8. **Recording-test shutdown failure.** `recordings_test.gd` prints a successful result, then Godot exits with `0xC0000005` during shutdown. Gesture, Sound Designer, smoke, and icon tests exit successfully.

These gaps are documented, not silently worked around by the cloud bootstrap.
