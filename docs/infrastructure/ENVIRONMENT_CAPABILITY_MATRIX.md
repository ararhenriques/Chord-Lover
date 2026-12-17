# Phase 7.2 capability matrix

This snapshot applies to the [verification run](PHASE_7_2_VERIFICATION.md).
Probe again per [environment provenance](ENVIRONMENT_PROVENANCE.md). A tool
path only establishes a candidate capability. A missing prerequisite blocks
the corresponding claim. Preserve explicit skips even when the subset passes.

| Responsible lane | Required inputs and blocking conditions | Detected and supported here | Verification and evidence | Outside this result |
|---|---|---|---|---|
| Cloud operator · rootless Linux | Private non-root x86_64 Linux, writable /tmp, disk, Git origin access and clean source | Available, disposable profiles and compilation | `python3 -B scripts/provenance.py` then `bash scripts/cloud-setup.sh --audit`, retain run.json | Installation and shared execution |
| Native engineering | G++ C++17, ar, standard headers, timeout | Debug-style native tests passed | Audit native exit, marker, logs, .d inputs and executable digest | Release, sanitizer and full M0 coverage |
| Audio engineering | Native renderer and Python wave | Offline rendering passed | Audit render and wav, retain PCM format, frame count and digest | Device latency or musical judgment |
| Godot QA | Godot 4.7, clean import and private user data | 4.7.2 gesture, icon and sound designer passed | Audit import and per-suite logs, exact markers and exits | Linux has no mapped extension, smoke and recordings skipped |
| Supervised Windows integration | Windows x64, MSVC, verified bindings, mapped DLL, private profile | Blocked here | Run [AGENTS.md](../../AGENTS.md) command and smoke with the same console executable, capture loaded module hash, progress and shutdown exit | Linux object compilation cannot establish playback |
| Android build engineer | JDK 17, SDK, NDK r28b, Ninja, pinned dependencies, matching Godot templates and host integration for export | SDK and export lane unavailable | [Build guide](../android-device-test.md), `./scripts/build-android.ps1 -Configuration Debug`, Godot export per [cloud guide](../CLOUD_SETUP.md), retain toolchain, ABI, SO, APK hashes and package metadata | Installation, execution or release approval |
| Supervised device QA | Authorized ARM64 device, adb and exact APK | No device or adb here | `adb devices -l`, then [device protocol](../android-device-test.md), retain redacted model, route, version, install/upgrade, playback progress, logs and latency | Other hardware and routes |
| Owner and musical reviewer | Approved fixtures, listening route, identified build and human availability | Pending | Replay matched takes under [characterization protocol](../planning/DEVELOPMENT_STRATEGY.md#characterization-and-comparison), retain observations and vetoes | Automated audio quality approval |
| Future Apple engineering | Approved Mac, Xcode, target mapping, signing and device | Unsupported, no iOS target here | Future `xcodebuild -version` and target build plus supervised device logs and artifact hashes | No current iOS execution or compatibility claim |

Use the [environment requirements](../ENVIRONMENT_REQUIREMENTS.md) for SDK
details and historical observations. Separate cross-build, export, installation,
runtime and human outcomes.

## Current replay requirements

Use the [remediation matrix](ENVIRONMENT_REMEDIATION.md) and
[verified profile](ENVIRONMENT_PROVENANCE.md#remediation-replay) for new
runs. The rootless script lane pins the G++ and Godot 4.7.2 executable
hashes and checks import, test work, preview and shutdown evidence.
The separate Ninja sample needs Python 3.9+, Git, CMake, verified sources,
fresh build roots and a private clone. Android dependency selection with
host CMake gives no Android build credit. Full provisioning is single-use
and requires separate authority. Follow the [operator walkthrough](../CLOUD_SETUP.md#operator-walkthrough-without-installation)
after partial failures. The historical capability rows confer no current
approval.
