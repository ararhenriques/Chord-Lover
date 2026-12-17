# Evidence storage and recovery

**Hold transfers.** The owner reports creating the following directories. Access, capacity, settings, encryption, recovery and contents have not been verified. This procedure makes no connection and authorizes no collection, upload, sharing, synchronization, spending or deletion.

| Windows primary under `Chord-Lover-Evidence/` | Separate private backup under `Chord-Lover-Backup/` on Google Drive |
|---|---|
| `Audits/` for audit runs, `Verification/` for checks and the synthetic exercise, `Recordings/` for permitted captures, `Build-Artifacts/` for binaries | `Evidence/` for corresponding versioned bundles |
| `Registry-Backups/` for restricted task snapshots and ordered history | `Registry-Snapshots/` |
| `Manifests/` for custody index, digest records and retrieval log | `Manifests/` for copies of these records |

## Before collection

- Owner approves one [custody record](ARTIFACT_RETENTION.md#custody-record) per bundle. Include producer, custodian, restore operator, independent anchor reviewer, named readers, purpose, expiry in UTC, required follow-up, direct and indirect consumers and dates below. Confirm licenses, participant consent, platform restrictions, processing location, redistribution and withdrawal terms for capture, backup, restoration and replay. Minimize personal data. Exclude secrets, tokens, private paths and signing keys. Retain approved originals separately from redacted derivatives.
- Owner checks local non-synced storage, effective Windows access including inheritance, disk protection, available space for originals, backup staging and restore, Drive quota, account recovery and key recovery without the laptop. Check Restricted access, parent grants, group membership and link scope on Drive. Require owner-controlled writes, only time-limited necessary reads and logged access. An approved supervised handoff can avoid granting Drive access. Keep recovery material separate. Confirm encryption in transit and at rest meets the approved classification. The ZIP is unencrypted. Block sensitive material if protection, consent or recovery is insufficient.
- Require separate authorization for the private synthetic test. Use only the nonsensitive sample. Live exports, large or sensitive collection and dependent cleanup remain held under INF-003/INF-REV-004. No sync client or automatic replication. A compromised common account or a lost key can still defeat both copies.

## Package and anchor

Name new bundles `<task>-<kind>-<UTC YYYYMMDDThhmmssZ>-<run UUID>-v001.zip`. Use a snapshot UUID for registry exports. Increment the version on repackaging, link predecessor digest and reason, and never replace an object. A rerun gets a fresh execution ID. The fixed teaching sample uses `EX-REG-1-v001.zip`.

Use a frozen, reviewed staging copy. Include the source snapshot or recoverable inputs, fixture, original run and receipt, logs, failed attempts, artifacts, [v2 observation manifests](EVIDENCE_MANAGEMENT.md#issue-and-read-a-manifest) and an index mapping names back to originals. Bind repository, exact task revision, target ref and tip, base, proposed or integrated SHA/tree, checklist and dependency digests, execution UUID/runRef, session, operator, UTC, environment, tool versions, commands, outcomes and holds. Each check has its own evidence ID and manifest. Include the full [registry export](TASK_MANAGEMENT.md#evidence-and-exports) at handoff and before migration.

The [offline utility](../../scripts/evidence_bundle.py) handles flat sets of ordinary files. Use short unique ASCII filenames with letters, digits, dot, underscore or hyphen, beginning with a letter or digit. Reserve `manifest.json`. For nested runs keep the full original tree and package a separately checked lossless archive with its internal inventory as a payload. Verify internal paths, file bytes and original formats separately. Do not execute unreviewed content.

Use reviewed Python 3.10+ on a private disk with trusted existing parent directories, no other writers, links, junctions or mounts across the paths. In PowerShell supply absolute paths. To package new material run the following with a new ZIP path outside the source. **Skip packaging for the supplied fixture.**

```powershell
py -3 -I -B $Tool pack $Staging $NewZip
if ($LASTEXITCODE -ne 0) { throw 'Keep source and any partial output. Stop.' }
```

The utility hashes exact file bytes and lengths into sorted UTF-8 JSON with final LF, stores it inside the ZIP and checks readback. It prints SHA-256 for the manifest and whole ZIP. A reviewer independently compares the inventory with originals and records both digests, byte count, bundle ID/version, candidate, run IDs, reviewer and UTC in separately controlled reviewed history outside producer and storage write access, recoverable without Git, laptop or Drive. Retain a reviewed copy and digest of the tool independently too. Keep custody indexes in both Manifests folders. Adjacent hashes, the PR and the author's values alone cannot establish an independent anchor.

## Owner walkthrough for EX-REG-1

After approval, use a trusted copy of the utility and the reviewer's separate record. Define `$Tool`, `$Incoming` (original ZIP), `$Primary` (new ZIP path in Verification), `$Downloaded` (new isolated download path), `$Empty` (a **nonexistent** directory under a private restore parent), `$ZipHash` and `$ManifestHash` (reviewed hex digests). Re-enter the tool, function and independent hashes on the restore host. Stop on any error. Keep failed copies isolated and use fresh names for retries.

```powershell
$ErrorActionPreference = 'Stop'
function Test-ChordEvidence([string]$File) {
    if ((Get-FileHash -LiteralPath $File -Algorithm SHA256).Hash -ne $ZipHash) {
        throw 'ZIP differs from reviewed copy'
    }
    py -3 -I -B $Tool verify $File $ManifestHash
    if ($LASTEXITCODE -ne 0) { throw 'Manifest or contents failed verification' }
}
Test-ChordEvidence $Incoming
[System.IO.File]::Copy($Incoming, $Primary, $false)
Test-ChordEvidence $Primary
```

1. Verify the [original synthetic ZIP](fixtures/EX-REG-1-v001.zip) against the independent record as above. Compare the [author values](OPERATIONAL_POLICY_IMPLEMENTATION_REPORT.md#synthetic-bundle) during review.
2. Keep the verified primary. Record operator, time, safe locator and digests. File.Copy with overwrite disabled refuses a collision.
3. Only with explicit transfer authorization, manually upload the separate version to the restricted Drive Evidence folder. Check for name collisions first. Never replace or convert. Confirm object ID, version, size, readers and time. Record the transfer and verify by new download. Retain both copies.
4. Authorized restore operator starts without primary, branch or author workspace. Download the identified Drive object alone into an empty isolated staging folder. Use the independently retained tool and hashes. No fallback to Git or the primary for this exercise.
5. Run the block below. Restore creates a fresh empty directory, writes new files exclusively and rereads every file against the verified manifest. It refuses even an existing empty destination. Inspect formats, compare the original failure and fixture, check permitted retrieval and log actual access, denial controls and any differences.
6. Give the verified recovered files, reviewed references and EX-CURSOR-1 starting point to a separate authorized verifier under a recorded handoff. Require a new [replay record](OPERATIONAL_ACCEPTANCE_CHECKLIST.md#independent-replay) and acknowledgement before considering cleanup.

```powershell
Test-ChordEvidence $Downloaded
py -3 -I -B $Tool restore $Downloaded $ManifestHash $Empty
if ($LASTEXITCODE -ne 0) { throw 'Do not use partial restoration' }
```

## Retention proposal for owner approval

These are review dates, never automatic deletion dates. Set actual UTC dates at intake and check monthly and 14 days before any deadline. Propose reader grants of up to seven days per review. Shorter rights always constrain use.

| Class | Proposed retention review |
|---|---|
| Synthetic rehearsal | 30 days after independent disposition |
| Routine logs, checks and builds | 90 days after gate disposition |
| Unique failures, release evidence, registry snapshots and anchors | 365 days after the last dependent gate closes |
| Identifiable recordings and participant notes | 30 days after evaluation within consent. Agree longer necessary retention before capture or block capture. |

Keep mandatory successes and failures through review, appeals, required follow-up and active holds. Before expiry seek written renewal, renewed consent and new dates or owner-directed disposition. On rights conflict suspend access, escalate before the deadline and meet binding deletion terms. Invalidate affected reliance if proof cannot be retained. Never silently extend permission.

For ordinary cleanup require verified independent recovery and every direct and indirect consumer's dated durable-copy acknowledgement or explicit dependency release. Record outstanding holds separately. Obtain explicit owner authorization per deletion scope, including primary, backups, downloads, restore copies, versions, trash and derivatives. Custodian records actor, UTC, outcomes, provider retention limits and verification of remaining copies. Preserve minimal permitted history. No automatic purge.

On missing backup, corruption, lost key, revoked or expired access, stop use, transfer and cleanup. Preserve failures within rights, notify owner, QA and consumers, quarantine affected results and seek authorized renewal or verified recovery against the original anchor. Never trust a new paired checksum. Reopen invalidated gates and [all descendants](TASK_LIFECYCLE.md#reopening-and-downstream-invalidation), replace lost proof under new authority and renew approvals even at unchanged SHA.
