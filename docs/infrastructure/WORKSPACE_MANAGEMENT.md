# Choosing and laying out a workspace

Phase 7.4 design for WS01, principally V2-I-01 and V2-I-02. Give each assignment its own source checkout and each test process its own writable state. Choose the host by what the result must demonstrate. Phase 7.2 environment verification and Phase 7.3 task acceptance remain prerequisites for integration. See the [implementation plan](INFRASTRUCTURE_IMPLEMENTATION_PLAN.md) and [Phase 7.4 report](WORKSPACE_MANAGEMENT_IMPLEMENTATION_REPORT.md).

## Checkout choice

| Environment | Default | What the operator must account for |
|---|---|---|
| Codex Cloud | One fresh, complete clone or demonstrably independent checkout per assignment. Verify origin, base and inputs at entry and resume. | Treat a new session as empty. A branch can carry committed source across hosts. Logs, ignored inputs, local commits and device results need their own handoff. Use the rootless Linux lane for native and compatible Godot work. |
| Supervised Windows x64 | Owner-operated local checkout. A linked worktree per task is economical for ordinary edits on a trusted machine. Use an independent clean clone for provenance replay or independent verification. | Use a short local root outside synced folders. The Godot editor, Visual Studio, build tools and loaded DLLs can hold files open. Use a private project and profile per process. Reserve the workstation's audio route for mixer checks. |
| Linux development | Trusted single-operator host can use worktrees for drafting or ordinary edits. Prefer complete independent clones for separate writers, review and clean builds. | Allocate disk for generated bindings, imports and each build configuration even with worktrees. Share only verified read-only tools or dependency bytes. Record compiler, generator, flags and actual inputs. Linux lacks the mapped extension at the design base. |
| Android | Build/export from a private host checkout and run root. The device is a separate, supervised, exclusive resource. | Reserve device, route, operator and install window. Bind the APK digest, ABI and native library identity to that run. An installed package, app data and audio focus are shared across sessions on a device. Queue installs and tests. |
| Future iOS | Preserve portable paths and core interfaces now. If commissioned, use a separate clean Mac checkout, per-run Xcode DerivedData and supervised device. | Toolchain, export mapping, signing custody, hardware and an approved procedure are pending. No Apple lane is available for current acceptance. Android remains the initial shipping platform under [OD-001](../planning/PRODUCT_DECISIONS.md#od-001--development-platforms). |

Worktrees save Git object storage and fetch time. They have separate files, index and HEAD, but share the common object store, refs, repository configuration and normally hooks and stash. Never check out the same branch twice or change shared Git settings for a task. Use independent network clones without shared object alternates for untrusted or differently configured work. They cost disk, transfer and setup time but can be reconstructed from verified refs. Neither arrangement isolates OS profiles, ports, tool updates or hardware. A separate authenticated reviewer and verifier are still required.

## Directory contract

Choose a private, host-local root that the operator owns, e.g. `C:\clw` or a user-owned `clw` directory on Linux. Use short portable IDs, no colons, case-only distinctions or private host paths in shared records. Resolve paths locally. Replace placeholders below with the assigned ID, a fresh run ID (UUID is suitable) and a distinct process ID within that run. For a preparatory assignment without a CL Issue, use the assigned branch slug and do not mint an Issue number.

```text
<root>/tasks/<task>/
  src/                              task branch checkout
  runs/<run>/
    manifest                         candidate, environment and evidence references
    processes/<process>/
      project/                       writable copy of the pinned project inputs
        godot/.godot/                private imports, UID and editor caches
        godot/addons/chord_lover/bin/ mapped extension outputs
      build/<platform>/<config>/     objects, CMake cache and generated bindings
      generated/                     other generated inputs and output manifests
      work/   tmp/   profile/        current directory, OS temp, Godot user data
      fixtures/                      writable copies of hashed synthetic inputs
      logs/   renders/   apks/       per-check output, PCM/WAV, packaged builds
  handoff/<candidate>/               local manifest, checks and transfer references
```

- The layout identifies ownership. Keep a tool's required relative paths inside its private project copy. Extension builds can write under `godot/addons/chord_lover/bin` even with an out-of-tree build. Keep each configuration, parallel process and retry separate. Record the actual generated locations. Keep reviewed regression inputs in their tracked test locations and copy/hash them before use.
- For isolated runs start from verified committed bytes or a specifically authorized, hashed disposable snapshot with its diff. Exclude old imports, local binaries and real user data. Record the snapshot identity when a run differs from the proposed Git candidate. Rebuild required generated inputs from pinned sources in a fresh destination. Confirm the loaded extension and packaged binary on the applicable lane.
- Before launch set the child process's working directory, temporary paths (`TMPDIR` or Windows `TEMP` and `TMP`) and profile roots. On Linux use private XDG data, config and cache paths. On Windows verify Godot's actual data and editor paths under an isolated profile, including any known-folder resolution. Resolve absolute paths and inspect links, junctions and aliased files before writing. Probe OS temp, Godot `user://` and imports with harmless, unique sentinels in owned roots. Confirm each process sees only its own sentinel at its writable destinations. A variable setting alone proves nothing. Block writes into real or uncertain destinations. Serialize otherwise safe runs if concurrent isolation is unproven.
- Map each tool's actual root and run ID into the manifest. The audit at this base prints a private `/tmp/chord-audit.*` directory and archives committed inputs. Record that location locally and account for its contents before the host disappears. The 7.2 proposal adds a provisional `run.json` and target/base/candidate checks. Preserve its record, check IDs and artifact hashes when available on an accepted revision. Avoid a second authoritative run format. See the [current cloud guide](../CLOUD_SETUP.md) and [proposed provenance procedure at the consulted revision](https://github.com/ararhenriques/Chord-Lover/blob/b575d8e9b23058b0b4491b46ce9af74f35748763/docs/infrastructure/ENVIRONMENT_PROVENANCE.md).

Keep outputs, handoff staging, secrets, private samples, APKs and raw logs outside tracked paths. Only approved source, fixtures and small reviewed evidence indexes belong in Git. A local handoff directory needs an acknowledged, recoverable copy before retirement. Follow the [lifecycle](WORKSPACE_LIFECYCLE.md) and [operating checklists](WORKSPACE_CHECKLISTS.md).
