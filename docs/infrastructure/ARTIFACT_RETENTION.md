# Artifact custody and retention

**Hold at first exposure.** INF-003 A provisionally places evidence in restricted owner-managed storage with separate backup. The owner still needs to agree purpose, consent, allowed recipients, retention through review and follow-up, renewal/deletion schedule and restore responsibility before external export or sensitive/large capture. Use local synthetic material for exercises until then. INF-REV-004 applies before dependent cleanup or live evidence transfer. [Owner decision register](INFRASTRUCTURE_OPEN_DECISIONS.md) · [Mandatory controls](INFRASTRUCTURE_IMPLEMENTATION_PLAN.md#mandatory-review-controls)

| Artifact | Proposed durable form and access | Custody considerations |
|---|---|---|
| Small text report | Reviewed, redacted Markdown/JSON index in Git keyed by gate and candidate | Link source, check, manifests, findings and dispositions. Preserve superseded versions. |
| Test or failure log | Restricted original bytes plus redacted excerpt in review | Record command, exit and relevant lines. Keep first failure and rerun, including shutdown. |
| Audio render or captured take | Lossless PCM/WAV plus fixture, patch and render metadata in restricted storage | Check sample/participant rights. Preserve measured original separately from gain-matched listening derivative. |
| Screenshot / screen recording | Redacted PNG or video with build, device alias, time and action sequence | Remove notifications, personal paths and identifiers. Hash original/authorized derivative separately. Restrict raw material to consented use. |
| Android APK | Exact packaged bytes in restricted storage, SHA-256, ABI, version, build provenance and install record | Bind device observations to installed artifact. Keep credentials and signing material outside evidence. |
| Performance trace | Raw trace with units, clock and capture settings plus derived table | Preserve raw data needed to recompute tails and compare candidate/baseline. Record instrumentation overhead. |
| Human evaluation notes | Access-controlled consent and attributed or pseudonymous responses, redacted summary in reviewed history | Preserve trial IDs, playback chain, stimulus order and limitations. Consent defines readers, uses and retention. |
| Task registry export | Restricted versioned snapshot with authenticated term/receipt history, intents, revocations, reservations, graph, disposition and manifest anchors | At authorized handoffs and before migration, reconcile counts, IDs, revisions, histories and graph. The last verified export supports read-only recovery during outage. |

## Custody record

The producing operator inventories source, fixtures, artifacts and first failures in the isolated run root. The custodian maintains one restricted custody record per bundle. Put only its safe ID, custodian, review deadline and hold condition in the manifest. The custody record must cover each of the following items.

- Artifact IDs, byte lengths, hashes, manifest ID/version and SHA-256 of the exact issued bytes, source and run IDs. Use stable safe locators for primary and **separate** backup. Record rights/consent reference, approved readers, permitted use and access expiry. Keep tokens, signed URLs, private recordings and identifying paths out of Git, Issues and handoffs.
- Named custodian and restore operator, owner authorization, UTC custody date, review deadline and required follow-up. At the deadline the custodian requests renewal, reconsent, approved deletion or reassessment. Record who decided, when, scope and consequences. Expiry prevents relying on the bytes until resolved.
- Reviewed, independently controlled history reference anchoring the manifest digest and artifact hashes. The independent reviewer records the original anchor. A replacement manifest paired with a replacement artifact must fail comparison. A branch-local manifest or a checksum next to the same mutable bytes cannot supply the independent anchor.
- Every direct and indirect consumer, exact dependency/manifest digest, reviewer access status, durable-copy acknowledgement or explicit release, time and actor. Track required retention and restoration separately from consumer releases. Add newly discovered consumers before custody disposition.

## Restoration and loss

1. Custodian and integration QA identify the original reviewed anchor from retained history, without relying on the task branch or workspace. Confirm access and consent for the named restore operator. Use an isolated destination.
2. Restore the manifest and bytes from the separately controlled backup. Compare the manifest against the original anchor, then verify every artifact's length and digest and open it in its intended format. Confirm each authorized consumer can retrieve the required material. Record date, operator, result and restrictions. A checksum match alone cannot demonstrate that the backup is separate or that access is restricted.
3. On mismatch, missing backup, revoked access or expiry, stop reliance and cleanup. Retain original failed observations, notify owner, QA and consumers, and seek a verified copy or renewal within consent. If unique evidence is lost, reopen affected gates and invalidate downstream approvals, even at unchanged source. Repeat required runs or human sessions only under fresh authority.
4. For an independent synthetic rehearsal, try an unauthorized reader, paired replacement of artifact and manifest, expired evidence, absent backup and cleanup with one consumer outstanding. Expect denial in each case. Repeat the positive restore without the workspace or branch. Retain original anchors, denial records and operator identities for independent assessment.

## Release of a workspace

The workspace holder stops writers and inventories scoped changes, private inputs and failure logs. **Each consumer** must acknowledge a durable verified copy or explicitly release its dependency. Mandatory evidence remains recoverable through gate review and follow-up even when every consumer releases. Custodian and integration QA check separate-backup restoration, independent anchor, permissions and continuing holds. Record the disposition for each resource and the named person allowed to retire the exact private root. Return physical devices and record their separate reservations. Branch retirement is a separate authorized action.

If proof is pending, record the holder, missing acknowledgement/backup, next review time and restart condition. Hold the originals and any affected completion. Before authorized cleanup verify containment, ownership, quiescence and foreign sentinels. Afterwards recheck retained copies, access and sentinel hashes. Record deletion scope, authority, time, primary/backup disposition and any required minimal audit record within consent. A provider, retention duration and standing access grant require an owner disposition under INF-003.
