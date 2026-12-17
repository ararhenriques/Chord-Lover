# Phase 7.2 environment reverification · Agent 29

**Verdict — PASS WITH NONBLOCKING FINDINGS.** Recommend that the owner accept Phase 7.2 and close INF-REV-005 for the reviewed environment-provenance scope at `196d25160f60546a75d0f6177c182592c79f73e1`. Both Agent 27 false passes reproduced on the parent and failed on the candidate for the expected reasons. Two fresh Linux audits passed publication and independent readback. NATIVE-REV-001 remains open with native engineering.

| Outstanding item | Independent disposition |
|---|---|
| ENV-REV-010 · completeness and coverage | Resolved. Missing or incorrect pins prevented publication. A matching receipt could not make an incomplete or contradictory record pass readback. |
| ENV-REV-011 · Sound Designer fades | Resolved. Both directions showed intermediate opacity and the intended duration. The checks distinguished an on-time jump from a continuous fade at the wrong speed. |
| Standalone reader cancellation | Resolved for TERM during a real Linux compiler rebuild. The process group and replay directory disappeared. The original evidence survived byte for byte. |
| Binding regression diagnostics | Resolved. The harness recognized both genuine refusal diagnostics and still required evidence that verification stopped configuration before evaluation or publication. |
| INF-REV-005 · environment provenance | Closure criteria met on the approved Linux profile. Recommend lifting this finding’s hold on affected 7.4 builds when the owner accepts the reviewed stack. Other 7.4 gates retain their own decisions. |

## Candidate and review boundary

| Identity | Independently verified value |
|---|---|
| Repository | `https://github.com/ararhenriques/Chord-Lover.git` |
| Candidate | PR #27, `remediation/agent-28-environment`, `196d25160f60546a75d0f6177c182592c79f73e1` |
| Comparison base | `review/agent-27-environment-reverification`, `b95ab767f27c4ad506c66a9fa2a109c5cbdee402` |
| Review branch | `review/agent-29-environment-reverification`, created directly at the assigned candidate before testing |
| Git tree and source manifest | `c776d1c0bde654f7d27bbc12bb312494033172a2`, 126 files, manifest SHA-256 `d580afe97e003421496ec7b465ee65396c0bb929f0967ed7f9e15365968032ba` |

GitHub PR metadata, the advertised branch and PR head, the fetched base, and the clean full checkout agreed. The nine paths in #27 comprise the third remediation report, the Godot Sound Designer test, three audit/provenance scripts and four regression scripts. Product code, dependency verification in `scripts/build_inputs.py`, and earlier reports had no diff. The candidate passed `git diff --check` against its base. The Agent 20 and Agent 27 independent reports retained SHA-256 `436a132be301384e54ab4de69627ea58f5e8bb97e2040faffa43811f77690217` and `58deb613a3c55605eaf86323e4844fdc8d7ae6a39a28ed6e908cb866b8e8902b`. [Candidate PR](https://github.com/ararhenriques/Chord-Lover/pull/27)

I applied the Phase 7.2 capability and run-record requirements and the specific INF-REV-005 correction register. The prior reviews supplied the fault fixtures and expected outcomes. OD-001 and conditional V2-035 retain the platform boundary. This report changes only the independent review record. [Repository instructions](../../AGENTS.md) · [Architecture](INFRASTRUCTURE_ARCHITECTURE.md) · [Implementation plan and correction register](INFRASTRUCTURE_IMPLEMENTATION_PLAN.md) · [Capability matrix](ENVIRONMENT_CAPABILITY_MATRIX.md) · [First review](ENVIRONMENT_REVIEW.md) · [First reverification](ENVIRONMENT_REVERIFICATION.md) · [Second reverification](ENVIRONMENT_REVERIFICATION_2.md) · [Candidate remediation](ENVIRONMENT_REMEDIATION_3.md)

## Two complete Linux audits

Both runs used separate fresh imports and private profiles on rootless x86_64 Linux, UID 1000, kernel 6.18.64, glibc 2.41, Debian G++ 14.2.0-19, Godot 4.7.2 `ed1daf0bf`, GNU ar 2.44, Git 2.56.1 and Python 3.12.14. The compiler and Godot executable hashes matched the reviewed pins. CMake 3.31.6 and Ninja 1.13.0 were supplied on a separate PATH for the native and binding builds.

| Scheduling | Run ID | SHA-256 of complete run.json, equal to receipt contents |
|---|---|---|
| Normal | `bbbb678b-e878-4204-9169-85b69b53789c` | `4056142a4559178206f823a40835e3d2d3b254935134744ca71dec7518c531c8` |
| Irregular, 33 stop/resume cycles on the audit’s Sound Designer engine process | `a153af28-b350-4399-838e-9edf77e1caeb` | `45beba7ad5759097860c7b4dfd3b4c1a2ad0acc1a47fdd34ba7b3b7a7e7543ca` |

Each run recorded 15 PASS, two SKIPPED, zero FAIL and zero BLOCKED. All ten required commands exited 0. Native, render and script probes were true. The adb and Linux-mapping probes were false. The mapping contained Windows and Android entries only. Smoke and recordings were the only skips, both with the Windows integration expectation. The recorded missing lanes and Linux-only limitation agreed with execution. Release is missing from the audit itself and has separate CTest evidence below.

The standalone reader accepted each original and each retained copy. A separate review script rehashed all 25 build files, 11 generated files and ten command logs per run. The six depfiles and seven native products matched across runs. Both gesture suites reported 202 checks, both Sound Designer suites reported 87, and both icon previews had the expected digest. Each WAV yielded exactly 960,000 PCM bytes and then EOF, or 240,000 stereo PCM16 frames at 48 kHz. Both files had SHA-256 `d367fb8173e1f92440969bd6fbfe4656db02dbf919e1496099cbbc0b6418bf6c`.

## ENV-REV-010 · Dependency identity and coverage

I ran the parent publisher in a separate clean checkout with one change to the collected result in memory. The real preflight completed, then the fixture removed the entire pins field. All ten commands ran. The parent published a receipt and its standalone CLI accepted run `4406a179-e569-4ff0-bc42-7d4219d4e5b9`, SHA-256 `309ed183f4aff3e90cdc3de4b82c76c9093834c5c4cff02d4146230d03e25f5a`. The candidate CLI rejected those same bytes for missing pins.

| Candidate collection fault after real preflight | Result after all ten commands exited 0 |
|---|---|
| Omit the pins field | Artifacts FAIL, incomplete record, no receipt. Run `56ff4879-746c-4321-b470-b8843202baa9`. |
| Record the Oboe SHA as the godot-cpp identity | Same disposition, with the dependency-pin diagnostic. Run `0f151cff-dc70-46f6-8ff1-c779803a2c79`. |
| Declare the script probe false while the Godot checks pass | Same disposition, with the contradictory-capabilities diagnostic. Run `64403170-5c7c-49ff-9ddd-ad8e041361d2`. |

On copies of a successful candidate run I recomputed the receipt after each edit and invoked the CLI. It rejected absent pins, exchanged identities, an integer in place of the native-probe boolean, a skipped gesture row and a shortened missing-lane list. The retained-evidence suite also rejected 31 preflight mutations covering each individual wrong or absent pin, omitted and contradicted probes, limitations, inventory and profile. Both publication and readback call the same semantic validator. The pins declare approved inputs. Actual dependency checkout bytes were verified separately below.

All five completion controls passed. Omitted Sound Designer dispatch, a modified staged native exit, missing pins, TERM and KILL each left an incomplete run and no receipt. KILL left artifacts BLOCKED. The other four left artifacts FAIL. The control index preserves the IDs, digests and observed command counts.

## ENV-REV-011 · Interpolation, time and frame delivery

I ran the same independently constructed 500 ms interval followed by an abrupt endpoint assignment on both revisions at 60 fps. The parent passed 83 checks, reaching both endpoints after 32 frames. The candidate exited 4 and identified both interpolation and duration failures on hold and release. The fixtures changed only disposable copies of the application tween.

| Fixture | Observed outcome in both directions |
|---|---|
| Genuine 120 ms fade | Default and fixed 60, 10 and 5 fps passed. In both complete audits, independent parsing of the 5 ms samples found 23 strictly progressing interior opacities across all three thirds. The target first appeared at 120 ms and the tween finished at 125 ms, within the 115–125 ms window. |
| On-time jump and half-second jump | Both failed interpolation. Only the half-second jump also failed duration. |
| Genuine interpolation at 60 ms and 600 ms | Both passed the interpolation assertion and failed duration. First endpoint samples were 60 and 600 ms respectively. |
| Paused tween and wrong endpoint | Both failed the natural-frame hold and release checks. The paused tween accumulated zero tween time over 240 frames. The wrong endpoint reached alpha 0.6. |

The irregular audit alternated 55, 105 and 75 ms pauses after identifying Godot by executable, script argument and audit ancestry. Hold reached alpha 0.32 with a maximum observed delta of 124 ms. Release reached alpha 1.0 over 12 frames and 233 ms of wall time. The real-frame tests observed eventual completion and the correct interaction state. The separately stepped tweens measured interpolation and duration independently of wall-clock scheduling.

## Cancellation and binding diagnostics

I sent TERM to the standalone reader after observing its real `cc1plus` under a private replay build. Reader PID 8423 exited 1 in 0.371 s and printed the interruption diagnostic. Group 8914 and all three observed descendants (8914, 8916 and 8917) disappeared. The replay root was removed and there was no success message. SHA-256 matched before and after for all 103 retained run files, including the record and receipt. The repository regression independently interrupted another live group and passed.

Both online and disconnected binding suites passed. For godot-cpp the fresh smudge produced `dirty inputs` and the cached one produced `modified bytes`. Both Oboe cases produced `modified bytes`. Each configure failed, created a new private failure record naming `CMakeLists.txt`, and preserved the injected marker in source. The configure output contained no evaluated marker. Neither an evaluated dependency build directory nor a published inputs report appeared. The cached case hid the Git status change, which exercised the raw-byte check.

| Verified checkout | Files compared to Git blobs | SHA-256 of sorted path/hash manifest |
|---|---:|---|
| godot-cpp `60b5a4196de8442b43b32ba68ebe1e79cfcb762f` | 188 | `7816948d6a13fbc336243fd32cb7cd5cf5bf40f5295332229934530d3790cdea` |
| Oboe `a81bb9f87d4105b84b682685d3bfbb5beca371d1` | 1,227 | `5e6e6a9d7a0d49b9d8fdf405251e3af7da27d5bada570455428971cbab015357` |

I independently reconstructed both dependency manifests and rehashed the sampled objects. The four fresh binding generations shared tree SHA-256 `7e43af02db58bb5e4ba62befb8f19a8f3b0ae009c2af430346d1386695d2cc24`. Within each suite the normalized compiler commands and input manifests agreed for the 384-input registration object and the 290-input generated audio-stream object. Generated drift stopped recompilation and preserved the prior object. Each path-sensitive Debug object has its own digest in its sample record.

## Previously resolved findings and remaining limits

The provenance suite passed 16/16 and the retained-evidence suite passed 14/14. Both audit shell entry points passed Bash syntax checks. Separate clean Ninja Debug and Release builds with `CHORD_LOVER_BUILD_GODOT_EXTENSION=OFF` each passed CTest 1/1.

| Previously resolved finding | Candidate regression evidence |
|---|---|
| ENV-REV-001 · preserve destinations | Existing file, directory, linked and foreign destinations were refused. Binding sentinels kept SHA-256 `88fae9bda31c24f99028ac222c7b751f413d52918db9459bc85b1e27de0757e3`. |
| ENV-REV-002 · compiler inputs and products | The reader rebuilt the products. Swapped objects, substituted rules and a modified executable paired with a restored clean depfile and recollected hashes failed. |
| ENV-REV-003 · Godot execution | Fresh imports and shutdown passed. Missing import data, substituted tools, wrong scripts, incomplete success output and crash diagnostics failed. |
| ENV-REV-004 · WAV and logs | Full reads and log hashes matched. Truncation, deletion and byte changes failed retained validation. |
| ENV-REV-005 · source graph | Clean descendant passed. Stale or moved refs, unrelated history, grafts, replacements, Git overrides and ignored stale input failed. |
| ENV-REV-006 · generated inputs | Fresh generations and sampled compiler inputs agreed. Generated drift, altered custom API and reuse of published output were refused. |
| ENV-REV-007 · verify before evaluation | Both dependency smudges and hidden fixed-HEAD edits were refused. The marker and failure records establish where configure stopped. |
| ENV-REV-008 · audit supervision | The timeout control stopped a TERM-resistant group in 2.61 s. The separate standalone CLI cancellation result is recorded above. |
| ENV-REV-009 · operator guidance | The fresh-root guard passed. Simulated partial setup exited 4 before creating a cache and preserved the sentinel. |

**NATIVE-REV-001 remains open.** Release GCC reproduced `-Wstringop-overflow` at `native/src/harmony.cpp:274`. Native engineering owns the count-invariant investigation. Both native test configurations passed. This warning is nonblocking for Phase 7.2 environment provenance.

Windows, Android build/export/device, iOS, full extension link/load, recording playback, sanitizers, human listening and live infrastructure enforcement received no execution credit. The historical Windows integration findings remain with that lane. The audit assumes trusted tools, a private checkout and live target access. A matching digest establishes byte identity, and historical UID/free-space fields have only bounded validation. Durable custody and protection enforcement have separate gates.

## Evidence and replay

Private task-workspace archive `agent29-phase72-evidence.tar.gz` contains 104,628,283 bytes, SHA-256 `05e177c52d8b63439a5c691eb260e35205cbab38bfdd8ac3fdf04eca120b4f30`. Its `SHA256SUMS` indexes 1,875 files and has SHA-256 `6f4fe75f6e3cf888c15731f563d43a0bf8640c17980647a724b1b5630e3d793d`. I read the archive back and verified its files against the private workspace copies. The report is the only Git deliverable.

| Location inside the archive | Evidence |
|---|---|
| `audits/normal/`, `audits/irregular/` | Complete run JSON, receipts, snapshots, products and per-command logs. Top-level reader logs, `inspection.log` and `scheduler.log` record independent checks. |
| `control-summary.log`, `historical-omit/`, `candidate-wrong/`, `candidate-capability/`, `fault-*/`, `tmp/chord-*/` | Failed publication and readback fixtures, deliberately invalid historical success, receipts where issued, failed staging, and completion controls. |
| `historical-step/`, `candidate-step/`, `tmp/chord-fade-*/`, `cancel.log` | Fresh imports, mutated tween sources, opacity and timing logs, and interrupted-reader observations. |
| `Debug/`, `Release/`, `tmp/chord-bindings.*/`, top-level suite logs and review scripts | CTest records, binding commands, samples, object bytes, private failure diagnoses, source/dependency manifests and independently repeatable checks. |

For a fresh replay, pin `CHORD_TARGET=review/agent-27-environment-reverification`, `CHORD_BASE=b95ab767f27c4ad506c66a9fa2a109c5cbdee402` and `CHORD_CANDIDATE=196d25160f60546a75d0f6177c182592c79f73e1`. Use the remediation report’s commands on the clean candidate, with fresh output roots and a consistent audit/reader PATH. For semantic readback of these particular retained records, recreate the **local** recorded review branch at the candidate in a disposable full clone and fetch the recorded base. The report commit is a different source revision. Run `python3 -B scripts/audit_checks.py` on each retained `run.json`. The archive index permits offline byte-integrity checks separately. [Replay procedure](ENVIRONMENT_REMEDIATION_3.md#independent-replay)

## Recommended integration sequence

1. The owner reviews this report against the exact #27 head, records the scoped INF-REV-005 closure and Phase 7.2 acceptance, and retains NATIVE-REV-001 with native engineering.
2. After approval, integrate the report into #27, then integrate each head into its verified base in order **#27 → #26 → #25 → #24 → #19 → #18 → #17**. Preserve the earlier findings and review history.
3. Before promoting #17 to main, recheck target movement, the combined tree, changed paths and dependency pins. Replay affected audits, readback and build checks on the exact integration SHA. Route any substantive drift back for independent review.
4. Carry only the accepted provenance result forward. INF-REV-003, INF-REV-004, platform integration and later phase decisions remain with their assigned owners. The project owner retains final approval and merge authority.
