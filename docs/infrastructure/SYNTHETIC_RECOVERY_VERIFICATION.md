# EX-REG-1 · Independent original integrity record

**Original bytes PASS. Backup and restoration remain conditional.** Agent 34, independent review session, 2026-12-17 UTC, rootless Codex Cloud, UID 1000, Debian 13 x86_64, Linux 6.18.64, Python 3.12.14. Local rehearsal only. No Windows, Google Drive, access-denial or separate-verifier result. INF-REV-004 and INF-REV-006 remain open. See the [operational verdicts](OPERATIONAL_POLICY_REVIEW.md).

**Owner action before backup** — retain this entire record, its exact Git revision and file digest, and a hash-checked LF copy of the utility in independently controlled history outside producer and storage write access. Verify recovery of that record and tool without Git, laptop or Drive. Log who retained them, when and where under a safe reference. Publication here does not establish that custody. Compare against this retained record at each retrieval.

## Independent anchor

Repository `ararhenriques/Chord-Lover` · fixed synthetic version `EX-REG-1-v001`.

| Subject | Commit | Tree |
|---|---|---|
| [#33 implementation](https://github.com/ararhenriques/Chord-Lover/pull/33) | `5233e1e58cc4bbdab328c0e15463b6e246786b02` | `fdcbbf61016dbfa98c12bfc0f9abff7feed42207` |
| [#34 decision-only child](https://github.com/ararhenriques/Chord-Lover/pull/34) | `81c01fc3c38638c77af94957874bab26add738ce` | `759753a1293f645927ffae429d337270a57de8c9` |
| Author rehearsal base recorded inside the ZIP | `68399870bf6aa1c637e1b6088d595841e2a25dc2` | `11c4a095a6739b67b997fbac54f4a2fc13f81af3` |
| Original [#23 knowledge example](https://github.com/ararhenriques/Chord-Lover/blob/201ab797c66e451acf6bcd9fc2b8f63362f37c3c/docs/infrastructure/KNOWLEDGE_EXAMPLES.md) | `201ab797c66e451acf6bcd9fc2b8f63362f37c3c` | `9fc225cd325c1c07739262975469f33af8bde4f0` |

| Exact object | Bytes | SHA-256 |
|---|---:|---|
| [EX-REG-1-v001.zip](https://github.com/ararhenriques/Chord-Lover/blob/5233e1e58cc4bbdab328c0e15463b6e246786b02/docs/infrastructure/fixtures/EX-REG-1-v001.zip) | 15776 | `687e208180f7fbea9fdef3687cccef40890652e50cacd20599af5c69bfac6c87` |
| Embedded `manifest.json` including final LF | 1373 | `6ea5c0d87198b50f883be8aaf2f3755987ad69ca961cbdaf7fbfc7f9fcb27ef6` |
| [Reviewed evidence_bundle.py](https://github.com/ararhenriques/Chord-Lover/blob/5233e1e58cc4bbdab328c0e15463b6e246786b02/scripts/evidence_bundle.py) | 4982 | `8d29e7226b8f533691bca80c536641d7c7ed001c892b6e28534330be29662acb` |

| Payload | Bytes | SHA-256 |
|---|---:|---|
| `EX-F-1.txt` | 204 | `3e1a07e0a45302b76d4a5fb7a158e5e75e2f65d972b5957f7dcd630901a36c14` |
| `KNOWLEDGE_EXAMPLES.md` | 9536 | `bd6113c72b42d647e18f12680e812093f6d2e0b3fa38f529ed3978379f192118` |
| `after.stderr` | 0 | `e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855` |
| `after.stdout` | 192 | `9f7cfa525f911041012a4da56b783e598a687eb18855c0b8f63bc41004c01eb2` |
| `before.stderr` | 0 | `e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855` |
| `before.stdout` | 204 | `3e1a07e0a45302b76d4a5fb7a158e5e75e2f65d972b5957f7dcd630901a36c14` |
| `fixture.py` | 715 | `5913e386871fbfe5d9ff69890529933f49385baa4391435b12110227a9a4aefc` |
| `records.json` | 2186 | `56782442224f160d0b803ce584bf37835862b8521c60b3fcde28cef5b9fe7b62` |
| `stale-reader.stderr` | 0 | `e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855` |
| `stale-reader.stdout` | 200 | `334b80beb2ca68bfde2d93b7b86cf8bd171a305a15195c401b9d927c8278a17f` |

I read the Git blobs at both heads and independently used Python zipfile, hashlib and JSON, without importing the utility. All 11 names were unique, stored and readable with valid CRCs. Version 1 listed exactly the ten measured payloads. The full knowledge document matched all four revisions above. The first Python and text fences including LF matched `fixture.py` and `EX-F-1.txt` respectively. The trace also equalled `before.stdout`. The fixture and three stdout hashes match [Agent 30's original observations](https://github.com/ararhenriques/Chord-Lover/blob/531a972d839c8cc8f1033f211dcb7e36ecd8f5d7/docs/infrastructure/INFRASTRUCTURE_INTEGRATION_REVIEW.md#knowledge-and-recovery). Agent 30's seven-member rehearsal archive and pitch example have different scope. Agent 33's ZIP preserves the relevant original bytes and adds its own run records.

## Local recovery and independent replay

After inspecting the source, I restored a disposable copy with the reviewed tool to a new directory. All ten files matched individually. I ran `python3 -I -B fixture.py MODE` there in separate processes. Every exit, stdout byte and empty stderr matched the stored results. These are new reviewer executions, distinct from the author executions in `records.json`.

| Mode | Author run | Reviewer run on 2026-12-17 UTC | Expected / observed exit |
|---|---|---|---|
| before | `2a2158ab-d19d-4861-bae2-6edb33d41fd6` | `e7102e35-d7f6-4e64-bd89-ad4df98e0bfe` 22:17:52.498411 | 1 / 1 |
| after | `3f037c1c-ad7e-4c4d-bff4-465e153a7369` | `b4e129fc-68ad-47e3-9177-916b3c7cf746` 22:17:52.514416 | 0 / 0 |
| stale-reader | `6741e1f7-c8d7-47da-b45f-559fd1c41f0b` | `6c6ba361-3b54-4cdb-b83d-d9744a9ad586` 22:17:52.530070 | 1 / 1 |

**Backward trace** — EX-CURSOR-1 → EX-ADR-2 → superseded stored-field clause of EX-ADR-1 → EX-OBS-1 → EX-F-1. Absolute diagnostic input remains valid. The saved list already has the offset before display, so UI latency lacks support.

**Forward trace** — EX-OBS-1 and recurrence EX-OBS-1B → EX-L-1 and EX-RULE-1 under EX-ADR-2 → absolute producer → one conversion at writer → stored relative list → reopened cursor → EX-REG-1. At starts 100 and 50 the faulty lists were `[100,125,180]` and `[50,75,130]`. The repair yielded `[0,25,80]` twice. A stale reader subtracted again and displayed `[-100,-75,-20]` and `[-50,-25,30]` despite correct storage. Zero masked both faults. Reject writer-only success, a proposed test, missing first failure, obsolete storage guidance and generalization to musical timing.

## Utility limits and local challenges

I inspected [the tool](../../scripts/evidence_bundle.py) end to end. It inventories flat ordinary files, checks names and links, writes a new ZIP exclusively, verifies the raw manifest digest and reconstructed inventory, creates a new restore directory and exclusive files, then rereads them. It leaves partial output on error. Use trusted existing private parents, short paths, a frozen source, one operator and no concurrent writers, links, junctions or intervening mounts. It cannot authenticate a sender, enforce ACLs, encrypt, ensure durable backup or protect against path changes during use.

On disposable copies, a same-length changed failure, missing trace, extra member, case collision, truncated ZIP and absent backup all failed before output. A changed trace plus recalculated manifest verified against its own replacement hash and failed against this original. Existing empty and sentinel destinations, packing over the ZIP and a hard-linked input were refused. The sentinel, source ZIP and restored payload bytes survived unchanged. **Always check the whole ZIP too.** Appending four bytes passed payload verification and changed the ZIP length and hash. The prescribed whole-file check catches it. Local challenge log SHA-256 `254c0f6711bec9c722e6571607570fa3ac4f66ab2d0b50d936e24720e06573a1`.

## Windows owner runbook

Use only this ZIP under the [dated INF-003 decision](INFRASTRUCTURE_OPEN_DECISIONS.md). Stop on any unmet condition. No account connection, permissions change, sharing, purchase, automatic sync, repackaging, general export or deletion. These PowerShell steps were reviewed on Linux and still need witnessed Windows execution.

**Before starting** — confirm the [custody and retention record](EVIDENCE_STORAGE_SETUP.md) for this bundle. Record purpose, rights/consent, approved processing locations, actual UTC dates, owner, custodian, independent anchor holder, restore operator, separate verifier, readers and expiry, dependencies and holds. Confirm disk and Drive capacity, encryption, account and key recovery without the laptop, logs and independent record storage. The ZIP is unencrypted. Use pre-existing restricted, nonsynced Windows folders. Check effective and inherited access with the owner. Stop on an unexpected reader or unresolved recovery risk.

1. **Download once for W1.** From the two pinned #33 links in the object table use GitHub's **Download raw file** into a new empty private staging folder. Preserve exact names and bytes. Avoid editor saves, text conversion and overwrites. Use a trusted Python 3.10+ installation with the Windows `py` launcher.
2. **Check both inputs.** Start PowerShell. Run this common block on each host using absolute paths without quotes at prompts. At recovery use only the independently retained tool and record. Compare all constants to that record before running.

```powershell
$ErrorActionPreference = 'Stop'
$Tool = Read-Host 'Full path to reviewed evidence_bundle.py'
$ToolHash = '8d29e7226b8f533691bca80c536641d7c7ed001c892b6e28534330be29662acb'
$ZipHash = '687e208180f7fbea9fdef3687cccef40890652e50cacd20599af5c69bfac6c87'
$ManifestHash = '6ea5c0d87198b50f883be8aaf2f3755987ad69ca961cbdaf7fbfc7f9fcb27ef6'
$Name = 'EX-REG-1-v001.zip'
function Assert-ChordFile([string]$Path, [long]$Bytes, [string]$Hash) {
    if ((Get-Item -LiteralPath $Path).Length -ne $Bytes -or
        (Get-FileHash -LiteralPath $Path -Algorithm SHA256).Hash -ne $Hash) {
        throw "Stop. Size or SHA-256 mismatch for $Path"
    }
}
Assert-ChordFile $Tool 4982 $ToolHash
py -3 -I -B -c "import sys; print(sys.version); sys.exit(sys.version_info < (3,10))"
if ($LASTEXITCODE -ne 0) { throw 'Python 3.10+ required' }
function Test-ChordPacket([string]$Path) {
    Assert-ChordFile $Tool 4982 $ToolHash
    Assert-ChordFile $Path 15776 $ZipHash
    py -3 -I -B $Tool verify $Path $ManifestHash
    if ($LASTEXITCODE -ne 0) { throw 'Stop. Verification failed' }
}
```

3. **Keep the primary.** Use the existing `Chord-Lover-Evidence\Verification` folder. Record the readback, safe locator, operator and UTC in the private custody index. Confirm separate retention of the reviewed record and tool before upload.

```powershell
$Incoming = Join-Path (Read-Host 'Private staging folder') $Name
$Primary = Join-Path (Read-Host 'Full path to Verification folder') $Name
Test-ChordPacket $Incoming
[IO.File]::Copy($Incoming, $Primary, $false)
Test-ChordPacket $Primary
```

4. **Check Drive.** In the owner's existing authorized Drive session inspect `Chord-Lover-Backup/Evidence` and ancestors. Require Restricted general access, no public or domain links, owner-controlled writes, approved current readers only including groups and inherited grants. Check expiry, activity and recovery. Stop on uncertainty or if a change is needed. D1 still needs separately authorized actual denied retrieval by an excluded tester and expiry evidence. Never infer denial from settings or public fixture availability.
5. **Back up manually.** After all transfer conditions are met, check for collisions and upload only the verified primary ZIP as a distinct, unconverted object. Stop on any existing version or replacement prompt. Preserve primary and original. Record Drive object ID, version, bytes, UTC, readers and operator privately. Download that version to a fresh private folder and run `Test-ChordPacket (Join-Path (Read-Host 'Readback folder') $Name)`. Keep this permitted read separate from the restore test.
6. **Recover from backup alone.** The approved restore operator uses a clean isolated Windows location without primary, author workspace, branch or earlier downloads. Retrieve the identified object from Drive alone into an empty private folder. If unavailable, stop. Run step 2 from independent holdings, then run the following. Never create the destination first or reuse partial output.

```powershell
$Stage = Read-Host 'Isolated Drive download folder'
$Downloaded = Join-Path $Stage $Name
$Empty = Join-Path $Stage ('restore-' + [guid]::NewGuid().ToString('N'))
Test-ChordPacket $Downloaded
py -3 -I -B $Tool restore $Downloaded $ManifestHash $Empty
if ($LASTEXITCODE -ne 0) { throw 'Stop. Isolate partial output' }
$Files = @(Get-ChildItem -LiteralPath $Empty -Force)
if ($Files.Count -ne 10) { throw 'Stop. Unexpected file count' }
foreach ($File in $Files) {
    if ($File.PSIsContainer) { throw 'Stop. Unexpected directory' }
    $File.Name, $File.Length, (Get-FileHash -LiteralPath $File.FullName -Algorithm SHA256).Hash
}
```

7. **Verify D2.** Match all ten names, sizes and hashes to this table. Check LF text, JSON, trace and empty stderr files. Record commands, exits and actual recovery identity, source version, time, destination, results and independent comparison. Challenge corruption, paired substitution and absence on disposable copies only. Quarantine discrepancies, preserve failures within rights, notify owner, QA and consumers, and suspend dependent use and cleanup.
8. **Hand off K1.** Use an approved supervised route without new grants. Provide restored files, independent anchors, reviewed references and EX-CURSOR-1 to a separate clean Linux verifier. Have them log the backward trace before seeing the solution, then the forward trace and [three fresh runs](OPERATIONAL_ACCEPTANCE_CHECKLIST.md#independent-replay). Require new UUIDs, candidate, environment, times, commands, exits, byte comparisons, negative controls and signed acknowledgement. Keep D1/D2 custody evidence distinct from K1. Return both to independent review and original assessors. Every direct and indirect consumer must acknowledge a durable copy or release its dependency. No cleanup follows this exercise.
