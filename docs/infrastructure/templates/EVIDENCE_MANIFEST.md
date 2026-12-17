# Evidence manifest

**[Decision needed · recipient · due gate]**

[CL ID @ revision / candidate / criterion / check / runId / evidenceId] · [result, holds and safe manifest reference]

Copy the JSON into a new record for one check. Replace the illustrative values, record the actual source and operator, and preserve the synthetic flag for exercises. Keep the execution’s runId and runRef across its checks. Assign a fresh evidenceId and manifestRef per observation. Give retries and independent runs fresh execution identities and link priorEvidence as described in [evidence management](../EVIDENCE_MANAGEMENT.md#issue-and-read-a-manifest). Issue the final JSON as UTF-8, compute its SHA-256 over exact bytes, including any final newline, and record that digest in separate reviewed history. Validate with the [schema](../EVIDENCE_SCHEMA.json).

**Filled synthetic template.** This is the pitch-list example in the [walkthrough](../HANDOFF_EXAMPLES.md#synthetic-candidate-packet). Its hashes for input and output describe the literal demonstration strings. The commit-like values, candidate, task and custody locators are invented. The exercise supplies no product observation.

```json
{
  "schema": 2,
  "synthetic": true,
  "evidenceId": "SYN-CL-9023-E01",
  "runId": "SYN-CL-9023-R01",
  "runRef": "synthetic://CL-9023/runs/R01",
  "manifestRef": "synthetic://CL-9023/E01",
  "task": {
    "repository": "ararhenriques/Chord-Lover",
    "id": "CL-9023",
    "revision": 8,
    "requirementIds": ["V2-P-01"],
    "phaseAuthorityIds": [],
    "decisionIds": ["OD-009"]
  },
  "candidate": {
    "id": "SYN-C1",
    "stage": "proposed",
    "sourceSha": "bbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbb",
    "treeSha": "cccccccccccccccccccccccccccccccccccccccc",
    "target": "refs/heads/main",
    "targetTip": "aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa",
    "checklistDigest": "sha256:dddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddd",
    "dependencySnapshotDigest": "sha256:eeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeee"
  },
  "check": {
    "id": "CHK-PITCH",
    "criterionIds": ["AC-PITCH"],
    "lane": "native",
    "procedure": [
      "Read the independent fixture for a C major triad in root position at C4.",
      "Compare the ordered MIDI pitch list with the fixture."
    ],
    "expected": "The ordered pitches are 60 64 67.",
    "controls": [
      {
        "challenge": "Substitute minor third 63 for major third 64.",
        "expected": "The oracle rejects 60 63 67.",
        "observed": "The illustrative comparison rejects the altered list.",
        "result": "pass"
      }
    ]
  },
  "kind": "musical-correctness",
  "basis": "observed",
  "provenance": "first-hand",
  "auditClasses": [],
  "observedAt": "2026-12-16T12:00:00Z",
  "operator": { "id": "synthetic:dev", "role": "Developer", "sessionId": "synthetic:dev-1" },
  "environment": {
    "platform": "Synthetic desktop fixture",
    "versions": ["illustrative oracle v1"],
    "configuration": "Root-position pitch comparison at C4, MIDI 60.",
    "workspaceRef": "synthetic://CL-9023/workspace/R01"
  },
  "fixtures": [
    {
      "reference": "synthetic://CL-9023/triad-input",
      "digest": "sha256:243b800efed5dbe89fd8ecd15d4ecb6ba474318215d12d5229d993a787f578df"
    }
  ],
  "outcome": "The illustrative pitch list is 60 64 67.",
  "result": "pass",
  "exitCode": null,
  "limitations": ["Synthetic paper comparison of one triad. Audio and device checks remain separate."],
  "artifacts": [
    {
      "id": "SYN-PITCH-LIST",
      "reference": "synthetic://CL-9023/pitch-list",
      "digest": "sha256:20fe2454555aca65948917527d087fc020fb2d68c70ed836e227516deb109611",
      "custodian": "synthetic:custodian",
      "retention": "Hold through the synthetic review and follow-up."
    }
  ],
  "priorEvidence": [],
  "applicability": "Only AC-PITCH on proposed SYN-C1 for the illustrated input and lane.",
  "custody": {
    "custodian": "synthetic:custodian",
    "recordRef": "synthetic://CL-9023/custody/1",
    "reviewBy": "2026-12-20T12:00:00Z",
    "holdThrough": "Gate review, required follow-up and consumer reconciliation."
  }
}
```

For skipped/blocked checks supply `gapReason`, name the missing lane, operator and restart gate and keep `outcome` explicit about what was unobserved. For independent reproduction link predecessor evidence. For a hashed disposable snapshot include its digest and diff reference. Keep all failed, superseded and stale entries addressable. The [custody record](../ARTIFACT_RETENTION.md#custody-record) holds access, consent, anchor, backup, restoration and consumer receipts.
