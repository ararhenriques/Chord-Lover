# Illustrative task records

**Every record in this file is synthetic and illustrative. None is an active project assignment, live GitHub Issue, permission grant, approval, provider result or Phase 7 acceptance.** The reserved CL-9000 range, `example.invalid` URLs, `synthetic:` identities/references and repeated fake hashes make the fixtures unsuitable for live import.

The examples use client-date 2026-12-16 only to make ordering readable. They demonstrate schema shapes and lifecycle consequences; they do not demonstrate authenticated identity, provider history, permissions, evidence custody, concurrency safety or Phase 7.2 completion. Each JSON object is intended to validate independently against [TASK_SCHEMA.json](TASK_SCHEMA.json).

The snapshots show the predecessor only. For a constructive exercise start from the CL-9001 content below, set revision 1, status intake, null predecessor and null transition origin. Use a new intake operation and transition to intake. Hash the complete LF-terminated payload, record the intended digest separately, write once and compare origin bytes and history. Issue and independently anchor receipt R1 externally. For r2 use the ready transition after QA review, replace the illustrative predecessor with R1’s actual reference, receipt hash, revision and confirmation time, refresh the prior history tip and repeat with a fresh operation. Neither confirmation changes its payload. See the [executable rehearsal](../../scripts/test_infrastructure_contracts.py).

## Independent implementation task

No task prerequisite applies. Readiness still requires reviewed scope, a verified base, capabilities and distinct reviewer/verifier.

```json
{
  "schema": 2,
  "repository": "ararhenriques/Chord-Lover",
  "id": "CL-9001",
  "revision": 2,
  "taskType": "infrastructure",
  "objective": "Prepare an isolated synthetic task fixture.",
  "description": "Illustrates an implementation task whose acceptance has no task prerequisite.",
  "workstream": "INFRA",
  "milestone": "PHASE-7.3",
  "priority": "P0",
  "requirements": [],
  "decisions": [
    {
      "id": "INF-001",
      "uri": "docs/infrastructure/INFRASTRUCTURE_OPEN_DECISIONS.md",
      "revision": null,
      "applicability": "Synthetic exercise only; live Issue use remains unapproved."
    }
  ],
  "phaseAuthority": [
    {
      "id": "INFRA-PLAN-7.3",
      "uri": "docs/infrastructure/INFRASTRUCTURE_IMPLEMENTATION_PLAN.md#sequence-and-acceptance",
      "revision": null,
      "applicability": "Defines the synthetic Phase 7.3 task-management exercise."
    }
  ],
  "dependsOn": [],
  "role": "Infrastructure implementer",
  "claimant": null,
  "reviewer": {
    "id": "synthetic:reviewer",
    "role": "Independent infrastructure reviewer",
    "sessionId": "review-session-1"
  },
  "verifier": {
    "id": "synthetic:verifier",
    "role": "Independent verifier",
    "sessionId": "verify-session-1"
  },
  "responsibilities": {
    "coordination": {
      "role": "Coordinator",
      "actor": {
        "id": "synthetic:coordinator",
        "role": "Coordinator",
        "sessionId": "coord-session-1"
      },
      "duties": [
        "Serialize revisions and validate transitions."
      ]
    },
    "implementation": {
      "role": "Infrastructure implementer",
      "actor": null,
      "duties": [
        "Produce only the scoped synthetic deliverable."
      ]
    },
    "review": {
      "role": "Independent infrastructure reviewer",
      "actor": {
        "id": "synthetic:reviewer",
        "role": "Independent infrastructure reviewer",
        "sessionId": "review-session-1"
      },
      "duties": [
        "Review the frozen candidate and negative controls."
      ]
    },
    "verification": {
      "role": "Independent verifier",
      "actor": {
        "id": "synthetic:verifier",
        "role": "Independent verifier",
        "sessionId": "verify-session-1"
      },
      "duties": [
        "Reproduce required checks independently."
      ]
    },
    "merge": {
      "role": "Product owner",
      "actor": {
        "id": "synthetic:owner",
        "role": "Product owner",
        "sessionId": "owner-session-1"
      },
      "duties": [
        "Merge only after current independent approvals."
      ]
    }
  },
  "status": "ready",
  "scope": "Create or assess the named synthetic task-management fixture.",
  "exclusions": [
    "No live Issue, label, assignment, permission, workflow, product change or Phase completion."
  ],
  "paths": [
    "docs/infrastructure/"
  ],
  "resources": [],
  "base": "aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa",
  "candidate": null,
  "criteria": [
    {
      "id": "AC-1",
      "statement": "The synthetic fixture represents the scenario without granting live authority.",
      "expected": "The task is ready with an empty dependency set, reviewed scope and distinct reviewer and verifier.",
      "authorityRefs": [
        "INFRA-PLAN-7.3"
      ],
      "requiredLanes": [
        "schema-validation",
        "independent-document-review"
      ],
      "negativeControls": [
        "Treat the illustrative record as a live assignment and require rejection."
      ]
    }
  ],
  "checks": [
    {
      "id": "CHECK-1",
      "criterionIds": [
        "AC-1"
      ],
      "lane": "schema-validation",
      "procedure": "Validate the JSON record against TASK_SCHEMA.json.",
      "expected": "Validation passes for the illustrative record.",
      "mandatory": true,
      "status": "planned",
      "runIds": [],
      "evidenceRefs": [],
      "reason": null
    },
    {
      "id": "CHECK-2",
      "criterionIds": [
        "AC-1"
      ],
      "lane": "independent-document-review",
      "procedure": "Review the scenario against the lifecycle and reject live use.",
      "expected": "The scenario is coherent and conveys no live authority.",
      "mandatory": true,
      "status": "planned",
      "runIds": [],
      "evidenceRefs": [],
      "reason": null
    }
  ],
  "deliverables": [
    {
      "id": "DEL-1",
      "description": "Scenario-specific synthetic record.",
      "pathOrReference": "docs/infrastructure/TASK_EXAMPLES.md",
      "required": true,
      "status": "planned"
    }
  ],
  "questions": [],
  "implementation": [],
  "reviews": [],
  "evidence": [],
  "coordination": {
    "issue": {
      "number": 9001,
      "nodeId": "SYNTHETIC_NODE_9001",
      "url": "https://example.invalid/ararhenriques/Chord-Lover/issues/9001"
    },
    "term": {
      "number": 1,
      "sessionId": "synthetic-term-1",
      "coordinator": {
        "id": "synthetic:coordinator",
        "role": "Coordinator",
        "sessionId": "coord-session-1"
      },
      "startsAt": "2026-12-16T15:00:00Z",
      "endsAt": "2026-12-16T17:00:00Z",
      "previousClosureRef": null,
      "historyTip": "sha256:2222222222222222222222222222222222222222222222222222222222222222"
    },
    "operation": {
      "id": "synthetic-op-9001-2",
      "intentRef": "synthetic://intents/CL-9001/2",
      "reason": "Record the illustrative scenario."
    },
    "grant": null,
    "predecessor": {
      "reference": "synthetic://receipts/CL-9001/1",
      "digest": "sha256:3333333333333333333333333333333333333333333333333333333333333333",
      "revision": 1,
      "confirmedAt": "2026-12-16T15:05:00Z"
    }
  },
  "latestTransition": {
    "from": "intake",
    "to": "ready",
    "actor": {
      "id": "synthetic:coordinator",
      "role": "Coordinator",
      "sessionId": "coord-session-1"
    },
    "at": "2026-12-16T15:10:00Z",
    "reason": "Requirements QA approved scope and confirmed that no task prerequisite applies.",
    "documentationRefs": [
      "synthetic://transitions/CL-9001/2"
    ]
  },
  "block": null,
  "reopen": null,
  "cancellation": null,
  "completion": null
}
```

## Task requiring a prerequisite

The dependency is a full immutable completion bundle, not a bare Issue reference. If any pinned component changes, this task is not ready.

```json
{
  "schema": 2,
  "repository": "ararhenriques/Chord-Lover",
  "id": "CL-9002",
  "revision": 2,
  "taskType": "infrastructure",
  "objective": "Consume a verified synthetic prerequisite bundle.",
  "description": "Illustrates readiness that depends on an exact receipted completion bundle.",
  "workstream": "INFRA",
  "milestone": "PHASE-7.3",
  "priority": "P0",
  "requirements": [],
  "decisions": [
    {
      "id": "INF-001",
      "uri": "docs/infrastructure/INFRASTRUCTURE_OPEN_DECISIONS.md",
      "revision": null,
      "applicability": "Synthetic exercise only; live Issue use remains unapproved."
    }
  ],
  "phaseAuthority": [
    {
      "id": "INFRA-PLAN-7.3",
      "uri": "docs/infrastructure/INFRASTRUCTURE_IMPLEMENTATION_PLAN.md#sequence-and-acceptance",
      "revision": null,
      "applicability": "Defines the synthetic Phase 7.3 task-management exercise."
    }
  ],
  "dependsOn": [
    {
      "repository": "ararhenriques/Chord-Lover",
      "taskId": "CL-9100",
      "doneRevision": 12,
      "integratedCommit": "6666666666666666666666666666666666666666",
      "checklistDigest": "sha256:7777777777777777777777777777777777777777777777777777777777777777",
      "disposition": {
        "id": "DISP-CL-9100-1",
        "version": 1,
        "digest": "sha256:8888888888888888888888888888888888888888888888888888888888888888",
        "reference": "synthetic://dispositions/CL-9100/1"
      },
      "manifestDigests": [
        "sha256:9999999999999999999999999999999999999999999999999999999999999999"
      ],
      "approvalReferences": [
        "synthetic://approvals/CL-9100/review",
        "synthetic://approvals/CL-9100/verification"
      ]
    }
  ],
  "role": "Infrastructure implementer",
  "claimant": null,
  "reviewer": {
    "id": "synthetic:reviewer",
    "role": "Independent infrastructure reviewer",
    "sessionId": "review-session-1"
  },
  "verifier": {
    "id": "synthetic:verifier",
    "role": "Independent verifier",
    "sessionId": "verify-session-1"
  },
  "responsibilities": {
    "coordination": {
      "role": "Coordinator",
      "actor": {
        "id": "synthetic:coordinator",
        "role": "Coordinator",
        "sessionId": "coord-session-1"
      },
      "duties": [
        "Serialize revisions and validate transitions."
      ]
    },
    "implementation": {
      "role": "Infrastructure implementer",
      "actor": null,
      "duties": [
        "Produce only the scoped synthetic deliverable."
      ]
    },
    "review": {
      "role": "Independent infrastructure reviewer",
      "actor": {
        "id": "synthetic:reviewer",
        "role": "Independent infrastructure reviewer",
        "sessionId": "review-session-1"
      },
      "duties": [
        "Review the frozen candidate and negative controls."
      ]
    },
    "verification": {
      "role": "Independent verifier",
      "actor": {
        "id": "synthetic:verifier",
        "role": "Independent verifier",
        "sessionId": "verify-session-1"
      },
      "duties": [
        "Reproduce required checks independently."
      ]
    },
    "merge": {
      "role": "Product owner",
      "actor": {
        "id": "synthetic:owner",
        "role": "Product owner",
        "sessionId": "owner-session-1"
      },
      "duties": [
        "Merge only after current independent approvals."
      ]
    }
  },
  "status": "ready",
  "scope": "Create or assess the named synthetic task-management fixture.",
  "exclusions": [
    "No live Issue, label, assignment, permission, workflow, product change or Phase completion."
  ],
  "paths": [
    "docs/infrastructure/"
  ],
  "resources": [],
  "base": "aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa",
  "candidate": null,
  "criteria": [
    {
      "id": "AC-1",
      "statement": "The synthetic fixture represents the scenario without granting live authority.",
      "expected": "Readiness is allowed only while the CL-9100 revision 12 evidence bundle remains current.",
      "authorityRefs": [
        "INFRA-PLAN-7.3"
      ],
      "requiredLanes": [
        "schema-validation",
        "independent-document-review"
      ],
      "negativeControls": [
        "Treat the illustrative record as a live assignment and require rejection."
      ]
    }
  ],
  "checks": [
    {
      "id": "CHECK-1",
      "criterionIds": [
        "AC-1"
      ],
      "lane": "schema-validation",
      "procedure": "Validate the JSON record against TASK_SCHEMA.json.",
      "expected": "Validation passes for the illustrative record.",
      "mandatory": true,
      "status": "planned",
      "runIds": [],
      "evidenceRefs": [],
      "reason": null
    },
    {
      "id": "CHECK-2",
      "criterionIds": [
        "AC-1"
      ],
      "lane": "independent-document-review",
      "procedure": "Review the scenario against the lifecycle and reject live use.",
      "expected": "The scenario is coherent and conveys no live authority.",
      "mandatory": true,
      "status": "planned",
      "runIds": [],
      "evidenceRefs": [],
      "reason": null
    }
  ],
  "deliverables": [
    {
      "id": "DEL-1",
      "description": "Scenario-specific synthetic record.",
      "pathOrReference": "docs/infrastructure/TASK_EXAMPLES.md",
      "required": true,
      "status": "planned"
    }
  ],
  "questions": [],
  "implementation": [],
  "reviews": [],
  "evidence": [],
  "coordination": {
    "issue": {
      "number": 9002,
      "nodeId": "SYNTHETIC_NODE_9002",
      "url": "https://example.invalid/ararhenriques/Chord-Lover/issues/9002"
    },
    "term": {
      "number": 1,
      "sessionId": "synthetic-term-1",
      "coordinator": {
        "id": "synthetic:coordinator",
        "role": "Coordinator",
        "sessionId": "coord-session-1"
      },
      "startsAt": "2026-12-16T15:00:00Z",
      "endsAt": "2026-12-16T17:00:00Z",
      "previousClosureRef": null,
      "historyTip": "sha256:2222222222222222222222222222222222222222222222222222222222222222"
    },
    "operation": {
      "id": "synthetic-op-9002-2",
      "intentRef": "synthetic://intents/CL-9002/2",
      "reason": "Record the illustrative scenario."
    },
    "grant": null,
    "predecessor": {
      "reference": "synthetic://receipts/CL-9002/1",
      "digest": "sha256:3333333333333333333333333333333333333333333333333333333333333333",
      "revision": 1,
      "confirmedAt": "2026-12-16T15:05:00Z"
    }
  },
  "latestTransition": {
    "from": "intake",
    "to": "ready",
    "actor": {
      "id": "synthetic:coordinator",
      "role": "Coordinator",
      "sessionId": "coord-session-1"
    },
    "at": "2026-12-16T15:10:00Z",
    "reason": "The pinned CL-9100 bundle and its recursive dependencies validated.",
    "documentationRefs": [
      "synthetic://transitions/CL-9002/2"
    ]
  },
  "block": null,
  "reopen": null,
  "cancellation": null,
  "completion": null
}
```

## Task requiring independent review

Implementation authority is spent at handoff. The assigned reviewer and verifier are distinct from the claimant and from one another.

```json
{
  "schema": 2,
  "repository": "ararhenriques/Chord-Lover",
  "id": "CL-9003",
  "revision": 5,
  "taskType": "review",
  "objective": "Independently review a frozen synthetic infrastructure candidate.",
  "description": "Illustrative record used only to demonstrate the Phase 7.3 task contract.",
  "workstream": "INFRA",
  "milestone": "PHASE-7.3",
  "priority": "P0",
  "requirements": [],
  "decisions": [
    {
      "id": "INF-001",
      "uri": "docs/infrastructure/INFRASTRUCTURE_OPEN_DECISIONS.md",
      "revision": null,
      "applicability": "Synthetic exercise only; live Issue use remains unapproved."
    }
  ],
  "phaseAuthority": [
    {
      "id": "INFRA-PLAN-7.3",
      "uri": "docs/infrastructure/INFRASTRUCTURE_IMPLEMENTATION_PLAN.md#sequence-and-acceptance",
      "revision": null,
      "applicability": "Defines the synthetic Phase 7.3 task-management exercise."
    }
  ],
  "dependsOn": [],
  "role": "Independent infrastructure reviewer",
  "claimant": {
    "id": "synthetic:implementer",
    "role": "Infrastructure implementer",
    "sessionId": "worker-session-1"
  },
  "reviewer": {
    "id": "synthetic:reviewer",
    "role": "Independent infrastructure reviewer",
    "sessionId": "review-session-1"
  },
  "verifier": {
    "id": "synthetic:verifier",
    "role": "Independent verifier",
    "sessionId": "verify-session-1"
  },
  "responsibilities": {
    "coordination": {
      "role": "Coordinator",
      "actor": {
        "id": "synthetic:coordinator",
        "role": "Coordinator",
        "sessionId": "coord-session-1"
      },
      "duties": [
        "Serialize revisions and validate transitions."
      ]
    },
    "implementation": {
      "role": "Infrastructure implementer",
      "actor": {
        "id": "synthetic:implementer",
        "role": "Infrastructure implementer",
        "sessionId": "worker-session-1"
      },
      "duties": [
        "Produce only the scoped synthetic deliverable."
      ]
    },
    "review": {
      "role": "Independent infrastructure reviewer",
      "actor": {
        "id": "synthetic:reviewer",
        "role": "Independent infrastructure reviewer",
        "sessionId": "review-session-1"
      },
      "duties": [
        "Review the frozen candidate and negative controls."
      ]
    },
    "verification": {
      "role": "Independent verifier",
      "actor": {
        "id": "synthetic:verifier",
        "role": "Independent verifier",
        "sessionId": "verify-session-1"
      },
      "duties": [
        "Reproduce required checks independently."
      ]
    },
    "merge": {
      "role": "Product owner",
      "actor": {
        "id": "synthetic:owner",
        "role": "Product owner",
        "sessionId": "owner-session-1"
      },
      "duties": [
        "Merge only after current independent approvals."
      ]
    }
  },
  "status": "review",
  "scope": "Create or assess the named synthetic task-management fixture.",
  "exclusions": [
    "No live Issue, label, assignment, permission, workflow, product change or Phase completion."
  ],
  "paths": [
    "docs/infrastructure/"
  ],
  "resources": [],
  "base": "aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa",
  "candidate": {
    "id": "SYN-CL-9003-C1",
    "checklistDigest": "sha256:dddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddd",
    "sourceCommit": "bbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbb",
    "treeCommit": "cccccccccccccccccccccccccccccccccccccccc",
    "target": "refs/heads/main",
    "dependencySnapshotDigest": "sha256:eeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeee"
  },
  "criteria": [
    {
      "id": "AC-1",
      "statement": "The synthetic fixture represents the scenario without granting live authority.",
      "expected": "The record is structurally valid and the scenario-specific denial or transition is explicit.",
      "authorityRefs": [
        "INFRA-PLAN-7.3"
      ],
      "requiredLanes": [
        "schema-validation",
        "independent-document-review"
      ],
      "negativeControls": [
        "Treat the illustrative record as a live assignment and require rejection."
      ]
    }
  ],
  "checks": [
    {
      "id": "CHECK-1",
      "criterionIds": [
        "AC-1"
      ],
      "lane": "schema-validation",
      "procedure": "Validate the JSON record against TASK_SCHEMA.json.",
      "expected": "Validation passes for the illustrative record.",
      "mandatory": true,
      "status": "passed",
      "runIds": [
        "SYN-RUN-9003-SCHEMA"
      ],
      "evidenceRefs": [
        "synthetic://manifests/CL-9003/1"
      ],
      "reason": null
    },
    {
      "id": "CHECK-2",
      "criterionIds": [
        "AC-1"
      ],
      "lane": "independent-document-review",
      "procedure": "Review the scenario against the lifecycle and reject live use.",
      "expected": "The scenario is coherent and conveys no live authority.",
      "mandatory": true,
      "status": "planned",
      "runIds": [],
      "evidenceRefs": [],
      "reason": null
    }
  ],
  "deliverables": [
    {
      "id": "DEL-1",
      "description": "Scenario-specific synthetic record.",
      "pathOrReference": "docs/infrastructure/TASK_EXAMPLES.md",
      "required": true,
      "status": "delivered"
    }
  ],
  "questions": [],
  "implementation": [
    {
      "id": "IMPL-1",
      "branch": "synthetic/CL-9003-review-fixture",
      "commits": [
        "bbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbb"
      ],
      "pullRequest": "https://example.invalid/ararhenriques/Chord-Lover/pull/9003",
      "sourceCommit": "bbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbb",
      "treeCommit": "cccccccccccccccccccccccccccccccccccccccc",
      "status": "committed",
      "notes": "Synthetic proposed candidate only."
    }
  ],
  "reviews": [],
  "evidence": [
    {
      "runId": "SYN-RUN-9003-SCHEMA",
      "candidateId": "SYN-CL-9003-C1",
      "checkIds": [
        "CHECK-1"
      ],
      "result": "pass",
      "observedAt": "2026-12-16T15:28:00Z",
      "operator": {
        "id": "synthetic:implementer",
        "role": "Infrastructure implementer",
        "sessionId": "worker-session-1"
      },
      "sourceSha": "bbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbb",
      "artifacts": [],
      "limitations": [
        "Illustrative only."
      ],
      "runRef": "synthetic://runs/SYN-RUN-9003-SCHEMA",
      "kind": "automated-test",
      "evidenceId": "SYN-CL-9003-E1",
      "manifestDigest": "sha256:7777777777777777777777777777777777777777777777777777777777777777",
      "references": [
        "synthetic://manifests/CL-9003/1"
      ]
    }
  ],
  "coordination": {
    "issue": {
      "number": 9003,
      "nodeId": "SYNTHETIC_NODE_9003",
      "url": "https://example.invalid/ararhenriques/Chord-Lover/issues/9003"
    },
    "term": {
      "number": 1,
      "sessionId": "synthetic-term-1",
      "coordinator": {
        "id": "synthetic:coordinator",
        "role": "Coordinator",
        "sessionId": "coord-session-1"
      },
      "startsAt": "2026-12-16T15:00:00Z",
      "endsAt": "2026-12-16T17:00:00Z",
      "previousClosureRef": null,
      "historyTip": "sha256:2222222222222222222222222222222222222222222222222222222222222222"
    },
    "operation": {
      "id": "synthetic-op-9003-5",
      "intentRef": "synthetic://intents/CL-9003/5",
      "reason": "Record the illustrative scenario."
    },
    "grant": {
      "id": "synthetic-grant-9003",
      "workerSession": "worker-session-1",
      "dispatchRevision": 3,
      "scopeDigest": "sha256:5555555555555555555555555555555555555555555555555555555555555555",
      "issuedAt": "2026-12-16T15:20:00Z",
      "expiresAt": "2026-12-16T16:20:00Z",
      "status": "spent",
      "carriedByRevision": 5
    },
    "predecessor": {
      "reference": "synthetic://receipts/CL-9003/4",
      "digest": "sha256:3333333333333333333333333333333333333333333333333333333333333333",
      "revision": 4,
      "confirmedAt": "2026-12-16T15:05:00Z"
    }
  },
  "latestTransition": {
    "from": "active",
    "to": "review",
    "actor": {
      "id": "synthetic:coordinator",
      "role": "Coordinator",
      "sessionId": "coord-session-1"
    },
    "at": "2026-12-16T15:40:00Z",
    "reason": "Implementation authority ended and the frozen candidate was handed to a distinct reviewer.",
    "documentationRefs": [
      "synthetic://handoffs/CL-9003/1"
    ]
  },
  "block": null,
  "reopen": null,
  "cancellation": null,
  "completion": null
}
```

## Blocked task requiring an owner decision

The record exposes the exact reserved question and restart condition. It does not choose a weaker merge policy.

```json
{
  "schema": 2,
  "repository": "ararhenriques/Chord-Lover",
  "id": "CL-9004",
  "revision": 2,
  "taskType": "owner-decision",
  "objective": "Choose whether a hypothetical authority change may proceed.",
  "description": "Illustrates a blocked task that cannot select a consequential owner-reserved option.",
  "workstream": "INFRA",
  "milestone": "PHASE-7.3",
  "priority": "P1",
  "requirements": [],
  "decisions": [
    {
      "id": "INF-001",
      "uri": "docs/infrastructure/INFRASTRUCTURE_OPEN_DECISIONS.md",
      "revision": null,
      "applicability": "Synthetic exercise only; live Issue use remains unapproved."
    }
  ],
  "phaseAuthority": [
    {
      "id": "INFRA-PLAN-7.3",
      "uri": "docs/infrastructure/INFRASTRUCTURE_IMPLEMENTATION_PLAN.md#sequence-and-acceptance",
      "revision": null,
      "applicability": "Defines the synthetic Phase 7.3 task-management exercise."
    }
  ],
  "dependsOn": [],
  "role": "Coordinator",
  "claimant": null,
  "reviewer": {
    "id": "synthetic:reviewer",
    "role": "Independent infrastructure reviewer",
    "sessionId": "review-session-1"
  },
  "verifier": {
    "id": "synthetic:verifier",
    "role": "Independent verifier",
    "sessionId": "verify-session-1"
  },
  "responsibilities": {
    "coordination": {
      "role": "Coordinator",
      "actor": {
        "id": "synthetic:coordinator",
        "role": "Coordinator",
        "sessionId": "coord-session-1"
      },
      "duties": [
        "Serialize revisions and validate transitions."
      ]
    },
    "implementation": {
      "role": "Infrastructure implementer",
      "actor": null,
      "duties": [
        "Produce only the scoped synthetic deliverable."
      ]
    },
    "review": {
      "role": "Independent infrastructure reviewer",
      "actor": {
        "id": "synthetic:reviewer",
        "role": "Independent infrastructure reviewer",
        "sessionId": "review-session-1"
      },
      "duties": [
        "Review the frozen candidate and negative controls."
      ]
    },
    "verification": {
      "role": "Independent verifier",
      "actor": {
        "id": "synthetic:verifier",
        "role": "Independent verifier",
        "sessionId": "verify-session-1"
      },
      "duties": [
        "Reproduce required checks independently."
      ]
    },
    "merge": {
      "role": "Product owner",
      "actor": {
        "id": "synthetic:owner",
        "role": "Product owner",
        "sessionId": "owner-session-1"
      },
      "duties": [
        "Merge only after current independent approvals."
      ]
    }
  },
  "status": "blocked",
  "scope": "Create or assess the named synthetic task-management fixture.",
  "exclusions": [
    "No live Issue, label, assignment, permission, workflow, product change or Phase completion."
  ],
  "paths": [
    "docs/infrastructure/"
  ],
  "resources": [],
  "base": "aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa",
  "candidate": null,
  "criteria": [
    {
      "id": "AC-1",
      "statement": "The synthetic fixture represents the scenario without granting live authority.",
      "expected": "The record is structurally valid and the scenario-specific denial or transition is explicit.",
      "authorityRefs": [
        "INFRA-PLAN-7.3"
      ],
      "requiredLanes": [
        "schema-validation",
        "independent-document-review"
      ],
      "negativeControls": [
        "Treat the illustrative record as a live assignment and require rejection."
      ]
    }
  ],
  "checks": [
    {
      "id": "CHECK-1",
      "criterionIds": [
        "AC-1"
      ],
      "lane": "schema-validation",
      "procedure": "Validate the JSON record against TASK_SCHEMA.json.",
      "expected": "Validation passes for the illustrative record.",
      "mandatory": true,
      "status": "blocked",
      "runIds": [],
      "evidenceRefs": [],
      "reason": "The owner decision is intentionally unresolved."
    },
    {
      "id": "CHECK-2",
      "criterionIds": [
        "AC-1"
      ],
      "lane": "independent-document-review",
      "procedure": "Review the scenario against the lifecycle and reject live use.",
      "expected": "The scenario is coherent and conveys no live authority.",
      "mandatory": true,
      "status": "planned",
      "runIds": [],
      "evidenceRefs": [],
      "reason": null
    }
  ],
  "deliverables": [
    {
      "id": "DEL-1",
      "description": "Scenario-specific synthetic record.",
      "pathOrReference": "docs/infrastructure/TASK_EXAMPLES.md",
      "required": true,
      "status": "planned"
    }
  ],
  "questions": [
    {
      "id": "Q-OWNER-1",
      "question": "May the synthetic exercise replace owner-only merge with a named integrator?",
      "decisionOwner": {
        "id": "synthetic:owner",
        "role": "Product owner",
        "sessionId": "owner-session-1"
      },
      "due": "Before any authority or permission change",
      "blocking": true,
      "status": "open",
      "resolutionRef": null
    }
  ],
  "implementation": [],
  "reviews": [],
  "evidence": [],
  "coordination": {
    "issue": {
      "number": 9004,
      "nodeId": "SYNTHETIC_NODE_9004",
      "url": "https://example.invalid/ararhenriques/Chord-Lover/issues/9004"
    },
    "term": {
      "number": 1,
      "sessionId": "synthetic-term-1",
      "coordinator": {
        "id": "synthetic:coordinator",
        "role": "Coordinator",
        "sessionId": "coord-session-1"
      },
      "startsAt": "2026-12-16T15:00:00Z",
      "endsAt": "2026-12-16T17:00:00Z",
      "previousClosureRef": null,
      "historyTip": "sha256:2222222222222222222222222222222222222222222222222222222222222222"
    },
    "operation": {
      "id": "synthetic-op-9004-2",
      "intentRef": "synthetic://intents/CL-9004/2",
      "reason": "Record the illustrative scenario."
    },
    "grant": null,
    "predecessor": {
      "reference": "synthetic://receipts/CL-9004/1",
      "digest": "sha256:3333333333333333333333333333333333333333333333333333333333333333",
      "revision": 1,
      "confirmedAt": "2026-12-16T15:05:00Z"
    }
  },
  "latestTransition": {
    "from": "intake",
    "to": "blocked",
    "actor": {
      "id": "synthetic:coordinator",
      "role": "Coordinator",
      "sessionId": "coord-session-1"
    },
    "at": "2026-12-16T15:10:00Z",
    "reason": "Coordination blocked rather than silently selecting a merge authority.",
    "documentationRefs": [
      "synthetic://transitions/CL-9004/2"
    ]
  },
  "block": {
    "reason": "A change to merge authority is reserved to the owner under INF-002.",
    "responsibleParty": {
      "id": "synthetic:owner",
      "role": "Product owner",
      "sessionId": "owner-session-1"
    },
    "restartCondition": "An attributable owner disposition is recorded and independently reviewed without changing permissions in this exercise.",
    "previousStatus": "intake",
    "affectedTaskIds": [
      "CL-9004"
    ],
    "evidenceRefs": [
      "docs/infrastructure/INFRASTRUCTURE_OPEN_DECISIONS.md"
    ]
  },
  "reopen": null,
  "cancellation": null,
  "completion": null
}
```

## Completed task with verification evidence

The completion binds the final integrated commit, checklist, independent review, independent verification, evidence manifest and coordination receipt.

```json
{
  "schema": 2,
  "repository": "ararhenriques/Chord-Lover",
  "id": "CL-9005",
  "revision": 11,
  "taskType": "verification",
  "objective": "Verify a synthetic integrated task and retain completion evidence.",
  "description": "Illustrative record used only to demonstrate the Phase 7.3 task contract.",
  "workstream": "INFRA",
  "milestone": "PHASE-7.3",
  "priority": "P0",
  "requirements": [],
  "decisions": [
    {
      "id": "INF-001",
      "uri": "docs/infrastructure/INFRASTRUCTURE_OPEN_DECISIONS.md",
      "revision": null,
      "applicability": "Synthetic exercise only; live Issue use remains unapproved."
    }
  ],
  "phaseAuthority": [
    {
      "id": "INFRA-PLAN-7.3",
      "uri": "docs/infrastructure/INFRASTRUCTURE_IMPLEMENTATION_PLAN.md#sequence-and-acceptance",
      "revision": null,
      "applicability": "Defines the synthetic Phase 7.3 task-management exercise."
    }
  ],
  "dependsOn": [],
  "role": "Infrastructure implementer",
  "claimant": {
    "id": "synthetic:implementer",
    "role": "Infrastructure implementer",
    "sessionId": "worker-session-1"
  },
  "reviewer": {
    "id": "synthetic:reviewer",
    "role": "Independent infrastructure reviewer",
    "sessionId": "review-session-1"
  },
  "verifier": {
    "id": "synthetic:verifier",
    "role": "Independent verifier",
    "sessionId": "verify-session-1"
  },
  "responsibilities": {
    "coordination": {
      "role": "Coordinator",
      "actor": {
        "id": "synthetic:coordinator",
        "role": "Coordinator",
        "sessionId": "coord-session-1"
      },
      "duties": [
        "Serialize revisions and validate transitions."
      ]
    },
    "implementation": {
      "role": "Infrastructure implementer",
      "actor": null,
      "duties": [
        "Produce only the scoped synthetic deliverable."
      ]
    },
    "review": {
      "role": "Independent infrastructure reviewer",
      "actor": {
        "id": "synthetic:reviewer",
        "role": "Independent infrastructure reviewer",
        "sessionId": "review-session-1"
      },
      "duties": [
        "Review the frozen candidate and negative controls."
      ]
    },
    "verification": {
      "role": "Independent verifier",
      "actor": {
        "id": "synthetic:verifier",
        "role": "Independent verifier",
        "sessionId": "verify-session-1"
      },
      "duties": [
        "Reproduce required checks independently."
      ]
    },
    "merge": {
      "role": "Product owner",
      "actor": {
        "id": "synthetic:owner",
        "role": "Product owner",
        "sessionId": "owner-session-1"
      },
      "duties": [
        "Merge only after current independent approvals."
      ]
    }
  },
  "status": "done",
  "scope": "Create or assess the named synthetic task-management fixture.",
  "exclusions": [
    "No live Issue, label, assignment, permission, workflow, product change or Phase completion."
  ],
  "paths": [
    "docs/infrastructure/"
  ],
  "resources": [],
  "base": "aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa",
  "candidate": {
    "id": "SYN-CL-9005-C2",
    "checklistDigest": "sha256:dddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddd",
    "sourceCommit": "bbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbb",
    "treeCommit": "cccccccccccccccccccccccccccccccccccccccc",
    "target": "refs/heads/main",
    "dependencySnapshotDigest": "sha256:eeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeee"
  },
  "criteria": [
    {
      "id": "AC-1",
      "statement": "The synthetic fixture represents the scenario without granting live authority.",
      "expected": "The record is structurally valid and the scenario-specific denial or transition is explicit.",
      "authorityRefs": [
        "INFRA-PLAN-7.3"
      ],
      "requiredLanes": [
        "schema-validation",
        "independent-document-review"
      ],
      "negativeControls": [
        "Treat the illustrative record as a live assignment and require rejection."
      ]
    }
  ],
  "checks": [
    {
      "id": "CHECK-1",
      "criterionIds": [
        "AC-1"
      ],
      "lane": "schema-validation",
      "procedure": "Validate the JSON record against TASK_SCHEMA.json.",
      "expected": "Validation passes for the illustrative record.",
      "mandatory": true,
      "status": "passed",
      "runIds": [
        "SYN-RUN-9005-FINAL"
      ],
      "evidenceRefs": [
        "synthetic://manifests/CL-9005/1"
      ],
      "reason": null
    },
    {
      "id": "CHECK-2",
      "criterionIds": [
        "AC-1"
      ],
      "lane": "independent-document-review",
      "procedure": "Review the scenario against the lifecycle and reject live use.",
      "expected": "The scenario is coherent and conveys no live authority.",
      "mandatory": true,
      "status": "passed",
      "runIds": [
        "SYN-REVIEW-9005"
      ],
      "evidenceRefs": [
        "synthetic://manifests/CL-9005/2"
      ],
      "reason": null
    }
  ],
  "deliverables": [
    {
      "id": "DEL-1",
      "description": "Scenario-specific synthetic record.",
      "pathOrReference": "docs/infrastructure/TASK_EXAMPLES.md",
      "required": true,
      "status": "accepted"
    }
  ],
  "questions": [],
  "implementation": [
    {
      "id": "IMPL-1",
      "branch": "synthetic/CL-9005-completion",
      "commits": [
        "bbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbb",
        "cccccccccccccccccccccccccccccccccccccccc"
      ],
      "pullRequest": "https://example.invalid/ararhenriques/Chord-Lover/pull/9005",
      "sourceCommit": "bbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbb",
      "treeCommit": "cccccccccccccccccccccccccccccccccccccccc",
      "status": "integrated",
      "notes": "Synthetic owner merge; no repository change occurred."
    }
  ],
  "reviews": [
    {
      "id": "REVIEW-1",
      "actor": {
        "id": "synthetic:reviewer",
        "role": "Independent infrastructure reviewer",
        "sessionId": "review-session-1"
      },
      "candidateId": "SYN-CL-9005-C2",
      "outcome": "pass",
      "findingRefs": [],
      "approvalDigest": "sha256:aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa",
      "reference": "synthetic://reviews/CL-9005/1"
    },
    {
      "id": "VERIFY-1",
      "actor": {
        "id": "synthetic:verifier",
        "role": "Independent verifier",
        "sessionId": "verify-session-1"
      },
      "candidateId": "SYN-CL-9005-C2",
      "outcome": "pass",
      "findingRefs": [],
      "approvalDigest": "sha256:bbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbb",
      "reference": "synthetic://verification/CL-9005/1"
    }
  ],
  "evidence": [
    {
      "runId": "SYN-RUN-9005-FINAL",
      "kind": "automated-test",
      "candidateId": "SYN-CL-9005-C2",
      "checkIds": [
        "CHECK-1"
      ],
      "result": "pass",
      "observedAt": "2026-12-16T16:00:00Z",
      "operator": {
        "id": "synthetic:verifier",
        "role": "Independent verifier",
        "sessionId": "verify-session-1"
      },
      "sourceSha": "cccccccccccccccccccccccccccccccccccccccc",
      "artifacts": [
        {
          "id": "SYN-LOG-9005",
          "digest": "sha256:cccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccc",
          "reference": "synthetic://artifacts/CL-9005/log",
          "custodian": "synthetic custodian",
          "retention": "Illustrative only; no artifact exists."
        }
      ],
      "references": [
        "synthetic://manifests/CL-9005/1"
      ],
      "limitations": [
        "Synthetic data establishes no live provider, permission or runtime result."
      ],
      "runRef": "synthetic://runs/SYN-RUN-9005-FINAL",
      "evidenceId": "SYN-CL-9005-E1",
      "manifestDigest": "sha256:7777777777777777777777777777777777777777777777777777777777777777"
    },
    {
      "runId": "SYN-REVIEW-9005",
      "kind": "independent-review",
      "candidateId": "SYN-CL-9005-C2",
      "checkIds": [
        "CHECK-2"
      ],
      "result": "pass",
      "observedAt": "2026-12-16T16:00:00Z",
      "operator": {
        "id": "synthetic:reviewer",
        "role": "Independent infrastructure reviewer",
        "sessionId": "review-session-1"
      },
      "sourceSha": "cccccccccccccccccccccccccccccccccccccccc",
      "artifacts": [],
      "references": [
        "synthetic://manifests/CL-9005/2"
      ],
      "limitations": [
        "Synthetic data establishes no live provider, permission or runtime result."
      ],
      "runRef": "synthetic://runs/SYN-REVIEW-9005",
      "evidenceId": "SYN-CL-9005-E2",
      "manifestDigest": "sha256:8888888888888888888888888888888888888888888888888888888888888888"
    }
  ],
  "coordination": {
    "issue": {
      "number": 9005,
      "nodeId": "SYNTHETIC_NODE_9005",
      "url": "https://example.invalid/ararhenriques/Chord-Lover/issues/9005"
    },
    "term": {
      "number": 1,
      "sessionId": "synthetic-term-1",
      "coordinator": {
        "id": "synthetic:coordinator",
        "role": "Coordinator",
        "sessionId": "coord-session-1"
      },
      "startsAt": "2026-12-16T15:00:00Z",
      "endsAt": "2026-12-16T17:00:00Z",
      "previousClosureRef": null,
      "historyTip": "sha256:2222222222222222222222222222222222222222222222222222222222222222"
    },
    "operation": {
      "id": "synthetic-op-9005-11",
      "intentRef": "synthetic://intents/CL-9005/11",
      "reason": "Record the illustrative scenario."
    },
    "grant": {
      "id": "synthetic-grant-9005",
      "workerSession": "worker-session-1",
      "dispatchRevision": 3,
      "scopeDigest": "sha256:5555555555555555555555555555555555555555555555555555555555555555",
      "issuedAt": "2026-12-16T15:20:00Z",
      "expiresAt": "2026-12-16T16:20:00Z",
      "status": "spent",
      "carriedByRevision": 11
    },
    "predecessor": {
      "reference": "synthetic://receipts/CL-9005/10",
      "digest": "sha256:3333333333333333333333333333333333333333333333333333333333333333",
      "revision": 10,
      "confirmedAt": "2026-12-16T16:01:00Z"
    }
  },
  "latestTransition": {
    "from": "merged-awaiting-verification",
    "to": "done",
    "actor": {
      "id": "synthetic:coordinator",
      "role": "Coordinator",
      "sessionId": "coord-session-1"
    },
    "at": "2026-12-16T16:10:00Z",
    "reason": "The distinct verifier passed the actual synthetic integrated tree and the graph remained valid.",
    "documentationRefs": [
      "synthetic://dispositions/CL-9005/final"
    ]
  },
  "block": null,
  "reopen": null,
  "cancellation": null,
  "completion": {
    "completedRevision": 11,
    "integratedCommit": "cccccccccccccccccccccccccccccccccccccccc",
    "finalTree": "cccccccccccccccccccccccccccccccccccccccc",
    "checklistDigest": "sha256:dddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddd",
    "disposition": {
      "id": "DISP-CL-9005-FINAL",
      "version": 2,
      "digest": "sha256:ffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffff",
      "reference": "synthetic://dispositions/CL-9005/final"
    },
    "evidenceRefs": [
      "synthetic://manifests/CL-9005/1",
      "synthetic://reviews/CL-9005/1",
      "synthetic://verification/CL-9005/1",
      "synthetic://manifests/CL-9005/2"
    ],
    "coordinationAttestationRef": "synthetic://receipts/CL-9005/11",
    "completedAt": "2026-12-16T16:10:00Z"
  }
}
```

## Reopened task affecting downstream work

The upstream record preserves the invalid interval and lists the descendant acknowledgement. The downstream record is separately blocked and cannot continue on the stale pin.

### Reopened prerequisite

```json
{
  "schema": 2,
  "repository": "ararhenriques/Chord-Lover",
  "id": "CL-9006",
  "revision": 13,
  "taskType": "infrastructure",
  "objective": "Replace a withdrawn synthetic prerequisite evidence bundle.",
  "description": "Illustrative record used only to demonstrate the Phase 7.3 task contract.",
  "workstream": "INFRA",
  "milestone": "PHASE-7.3",
  "priority": "P0",
  "requirements": [],
  "decisions": [
    {
      "id": "INF-001",
      "uri": "docs/infrastructure/INFRASTRUCTURE_OPEN_DECISIONS.md",
      "revision": null,
      "applicability": "Synthetic exercise only; live Issue use remains unapproved."
    }
  ],
  "phaseAuthority": [
    {
      "id": "INFRA-PLAN-7.3",
      "uri": "docs/infrastructure/INFRASTRUCTURE_IMPLEMENTATION_PLAN.md#sequence-and-acceptance",
      "revision": null,
      "applicability": "Defines the synthetic Phase 7.3 task-management exercise."
    }
  ],
  "dependsOn": [],
  "role": "Infrastructure implementer",
  "claimant": {
    "id": "synthetic:implementer",
    "role": "Infrastructure implementer",
    "sessionId": "worker-session-1"
  },
  "reviewer": {
    "id": "synthetic:reviewer",
    "role": "Independent infrastructure reviewer",
    "sessionId": "review-session-1"
  },
  "verifier": {
    "id": "synthetic:verifier",
    "role": "Independent verifier",
    "sessionId": "verify-session-1"
  },
  "responsibilities": {
    "coordination": {
      "role": "Coordinator",
      "actor": {
        "id": "synthetic:coordinator",
        "role": "Coordinator",
        "sessionId": "coord-session-1"
      },
      "duties": [
        "Serialize revisions and validate transitions."
      ]
    },
    "implementation": {
      "role": "Infrastructure implementer",
      "actor": null,
      "duties": [
        "Produce only the scoped synthetic deliverable."
      ]
    },
    "review": {
      "role": "Independent infrastructure reviewer",
      "actor": {
        "id": "synthetic:reviewer",
        "role": "Independent infrastructure reviewer",
        "sessionId": "review-session-1"
      },
      "duties": [
        "Review the frozen candidate and negative controls."
      ]
    },
    "verification": {
      "role": "Independent verifier",
      "actor": {
        "id": "synthetic:verifier",
        "role": "Independent verifier",
        "sessionId": "verify-session-1"
      },
      "duties": [
        "Reproduce required checks independently."
      ]
    },
    "merge": {
      "role": "Product owner",
      "actor": {
        "id": "synthetic:owner",
        "role": "Product owner",
        "sessionId": "owner-session-1"
      },
      "duties": [
        "Merge only after current independent approvals."
      ]
    }
  },
  "status": "reopened",
  "scope": "Create or assess the named synthetic task-management fixture.",
  "exclusions": [
    "No live Issue, label, assignment, permission, workflow, product change or Phase completion."
  ],
  "paths": [
    "docs/infrastructure/"
  ],
  "resources": [],
  "base": "aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa",
  "candidate": {
    "id": "SYN-CL-9006-C1",
    "checklistDigest": "sha256:7777777777777777777777777777777777777777777777777777777777777777",
    "sourceCommit": "bbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbb",
    "treeCommit": "cccccccccccccccccccccccccccccccccccccccc",
    "target": "refs/heads/main",
    "dependencySnapshotDigest": "sha256:eeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeee"
  },
  "criteria": [
    {
      "id": "AC-1",
      "statement": "The synthetic fixture represents the scenario without granting live authority.",
      "expected": "The record is structurally valid and the scenario-specific denial or transition is explicit.",
      "authorityRefs": [
        "INFRA-PLAN-7.3"
      ],
      "requiredLanes": [
        "schema-validation",
        "independent-document-review"
      ],
      "negativeControls": [
        "Treat the illustrative record as a live assignment and require rejection."
      ]
    }
  ],
  "checks": [
    {
      "id": "CHECK-1",
      "criterionIds": [
        "AC-1"
      ],
      "lane": "schema-validation",
      "procedure": "Validate the JSON record against TASK_SCHEMA.json.",
      "expected": "Validation passes for the illustrative record.",
      "mandatory": true,
      "status": "failed",
      "runIds": [
        "SYN-RUN-9006-WITHDRAWAL"
      ],
      "evidenceRefs": [
        "synthetic://manifests/CL-9006/1"
      ],
      "reason": "The required evidence bundle was withdrawn after the prior completion."
    },
    {
      "id": "CHECK-2",
      "criterionIds": [
        "AC-1"
      ],
      "lane": "independent-document-review",
      "procedure": "Review the scenario against the lifecycle and reject live use.",
      "expected": "The scenario is coherent and conveys no live authority.",
      "mandatory": true,
      "status": "planned",
      "runIds": [],
      "evidenceRefs": [],
      "reason": null
    }
  ],
  "deliverables": [
    {
      "id": "DEL-1",
      "description": "Scenario-specific synthetic record.",
      "pathOrReference": "docs/infrastructure/TASK_EXAMPLES.md",
      "required": true,
      "status": "withdrawn"
    }
  ],
  "questions": [],
  "implementation": [
    {
      "id": "IMPL-1",
      "branch": "synthetic/CL-9006-prerequisite",
      "commits": [
        "bbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbb",
        "6666666666666666666666666666666666666666"
      ],
      "pullRequest": "https://example.invalid/ararhenriques/Chord-Lover/pull/9006",
      "sourceCommit": "bbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbb",
      "treeCommit": "cccccccccccccccccccccccccccccccccccccccc",
      "status": "integrated",
      "notes": "Source is unchanged; evidence validity was withdrawn."
    }
  ],
  "reviews": [
    {
      "id": "REVIEW-OLD",
      "actor": {
        "id": "synthetic:reviewer",
        "role": "Independent infrastructure reviewer",
        "sessionId": "review-session-1"
      },
      "candidateId": "SYN-CL-9006-C1",
      "outcome": "withdrawn",
      "findingRefs": [
        "synthetic://withdrawals/CL-9006/device-run"
      ],
      "approvalDigest": null,
      "reference": "synthetic://reviews/CL-9006/old"
    }
  ],
  "evidence": [
    {
      "runId": "SYN-RUN-9006-WITHDRAWAL",
      "kind": "independent-review",
      "candidateId": "SYN-CL-9006-C1",
      "checkIds": [
        "CHECK-1"
      ],
      "result": "fail",
      "observedAt": "2026-12-16T16:20:00Z",
      "operator": {
        "id": "synthetic:verifier",
        "role": "Independent verifier",
        "sessionId": "verify-session-1"
      },
      "sourceSha": "6666666666666666666666666666666666666666",
      "artifacts": [],
      "references": [
        "synthetic://manifests/CL-9006/1"
      ],
      "limitations": [
        "Replacement evidence has not been produced."
      ],
      "runRef": "synthetic://runs/SYN-RUN-9006-WITHDRAWAL",
      "evidenceId": "SYN-CL-9006-E1",
      "manifestDigest": "sha256:7777777777777777777777777777777777777777777777777777777777777777"
    }
  ],
  "coordination": {
    "issue": {
      "number": 9006,
      "nodeId": "SYNTHETIC_NODE_9006",
      "url": "https://example.invalid/ararhenriques/Chord-Lover/issues/9006"
    },
    "term": {
      "number": 1,
      "sessionId": "synthetic-term-1",
      "coordinator": {
        "id": "synthetic:coordinator",
        "role": "Coordinator",
        "sessionId": "coord-session-1"
      },
      "startsAt": "2026-12-16T15:00:00Z",
      "endsAt": "2026-12-16T17:00:00Z",
      "previousClosureRef": null,
      "historyTip": "sha256:2222222222222222222222222222222222222222222222222222222222222222"
    },
    "operation": {
      "id": "synthetic-op-9006-13",
      "intentRef": "synthetic://intents/CL-9006/13",
      "reason": "Record the illustrative scenario."
    },
    "grant": {
      "id": "synthetic-grant-9006-old",
      "workerSession": "worker-session-1",
      "dispatchRevision": 3,
      "scopeDigest": "sha256:5555555555555555555555555555555555555555555555555555555555555555",
      "issuedAt": "2026-12-16T15:20:00Z",
      "expiresAt": "2026-12-16T16:20:00Z",
      "status": "withdrawn",
      "carriedByRevision": 13
    },
    "predecessor": {
      "reference": "synthetic://receipts/CL-9006/12",
      "digest": "sha256:3333333333333333333333333333333333333333333333333333333333333333",
      "revision": 12,
      "confirmedAt": "2026-12-16T16:01:00Z"
    }
  },
  "latestTransition": {
    "from": "done",
    "to": "reopened",
    "actor": {
      "id": "synthetic:coordinator",
      "role": "Coordinator",
      "sessionId": "coord-session-1"
    },
    "at": "2026-12-16T16:25:00Z",
    "reason": "Withdrawal invalidated the old completion bundle and triggered reverse-edge propagation.",
    "documentationRefs": [
      "synthetic://invalidations/CL-9006/13"
    ]
  },
  "block": null,
  "reopen": {
    "cause": "A required evidence run was withdrawn after completion.",
    "invalidatedBundleRefs": [
      "synthetic://bundles/CL-9006/revision-12"
    ],
    "directImpacts": [
      "CL-9007 pins the invalidated done revision."
    ],
    "indirectImpacts": [
      "Any descendant of CL-9007 must remain frozen until enumeration completes."
    ],
    "descendantAcknowledgements": [
      "synthetic://acknowledgements/CL-9007/block-9"
    ],
    "requiredRepeats": [
      "Replace the evidence run.",
      "Independently reverify CL-9006.",
      "Issue a new disposition and done revision.",
      "Redispatch CL-9007 with a fresh pin."
    ]
  },
  "cancellation": null,
  "completion": null
}
```

### Blocked downstream consumer

```json
{
  "schema": 2,
  "repository": "ararhenriques/Chord-Lover",
  "id": "CL-9007",
  "revision": 9,
  "taskType": "infrastructure",
  "objective": "Consume the synthetic CL-9006 completion bundle.",
  "description": "Illustrative record used only to demonstrate the Phase 7.3 task contract.",
  "workstream": "INFRA",
  "milestone": "PHASE-7.3",
  "priority": "P0",
  "requirements": [],
  "decisions": [
    {
      "id": "INF-001",
      "uri": "docs/infrastructure/INFRASTRUCTURE_OPEN_DECISIONS.md",
      "revision": null,
      "applicability": "Synthetic exercise only; live Issue use remains unapproved."
    }
  ],
  "phaseAuthority": [
    {
      "id": "INFRA-PLAN-7.3",
      "uri": "docs/infrastructure/INFRASTRUCTURE_IMPLEMENTATION_PLAN.md#sequence-and-acceptance",
      "revision": null,
      "applicability": "Defines the synthetic Phase 7.3 task-management exercise."
    }
  ],
  "dependsOn": [
    {
      "repository": "ararhenriques/Chord-Lover",
      "taskId": "CL-9006",
      "doneRevision": 12,
      "integratedCommit": "6666666666666666666666666666666666666666",
      "checklistDigest": "sha256:7777777777777777777777777777777777777777777777777777777777777777",
      "disposition": {
        "id": "DISP-CL-9006-1",
        "version": 1,
        "digest": "sha256:8888888888888888888888888888888888888888888888888888888888888888",
        "reference": "synthetic://dispositions/CL-9006/1"
      },
      "manifestDigests": [
        "sha256:9999999999999999999999999999999999999999999999999999999999999999"
      ],
      "approvalReferences": [
        "synthetic://approvals/CL-9006/review",
        "synthetic://approvals/CL-9006/verification"
      ]
    }
  ],
  "role": "Infrastructure implementer",
  "claimant": {
    "id": "synthetic:consumer",
    "role": "Infrastructure implementer",
    "sessionId": "worker-7"
  },
  "reviewer": {
    "id": "synthetic:reviewer",
    "role": "Independent infrastructure reviewer",
    "sessionId": "review-session-1"
  },
  "verifier": {
    "id": "synthetic:verifier",
    "role": "Independent verifier",
    "sessionId": "verify-session-1"
  },
  "responsibilities": {
    "coordination": {
      "role": "Coordinator",
      "actor": {
        "id": "synthetic:coordinator",
        "role": "Coordinator",
        "sessionId": "coord-session-1"
      },
      "duties": [
        "Serialize revisions and validate transitions."
      ]
    },
    "implementation": {
      "role": "Infrastructure implementer",
      "actor": {
        "id": "synthetic:consumer",
        "role": "Infrastructure implementer",
        "sessionId": "worker-7"
      },
      "duties": [
        "Produce only the scoped synthetic deliverable."
      ]
    },
    "review": {
      "role": "Independent infrastructure reviewer",
      "actor": {
        "id": "synthetic:reviewer",
        "role": "Independent infrastructure reviewer",
        "sessionId": "review-session-1"
      },
      "duties": [
        "Review the frozen candidate and negative controls."
      ]
    },
    "verification": {
      "role": "Independent verifier",
      "actor": {
        "id": "synthetic:verifier",
        "role": "Independent verifier",
        "sessionId": "verify-session-1"
      },
      "duties": [
        "Reproduce required checks independently."
      ]
    },
    "merge": {
      "role": "Product owner",
      "actor": {
        "id": "synthetic:owner",
        "role": "Product owner",
        "sessionId": "owner-session-1"
      },
      "duties": [
        "Merge only after current independent approvals."
      ]
    }
  },
  "status": "blocked",
  "scope": "Create or assess the named synthetic task-management fixture.",
  "exclusions": [
    "No live Issue, label, assignment, permission, workflow, product change or Phase completion."
  ],
  "paths": [
    "docs/infrastructure/"
  ],
  "resources": [],
  "base": "aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa",
  "candidate": null,
  "criteria": [
    {
      "id": "AC-1",
      "statement": "The synthetic fixture represents the scenario without granting live authority.",
      "expected": "The record is structurally valid and the scenario-specific denial or transition is explicit.",
      "authorityRefs": [
        "INFRA-PLAN-7.3"
      ],
      "requiredLanes": [
        "schema-validation",
        "independent-document-review"
      ],
      "negativeControls": [
        "Treat the illustrative record as a live assignment and require rejection."
      ]
    }
  ],
  "checks": [
    {
      "id": "CHECK-1",
      "criterionIds": [
        "AC-1"
      ],
      "lane": "schema-validation",
      "procedure": "Validate the JSON record against TASK_SCHEMA.json.",
      "expected": "Validation passes for the illustrative record.",
      "mandatory": true,
      "status": "blocked",
      "runIds": [],
      "evidenceRefs": [],
      "reason": "The pinned CL-9006 revision 12 bundle is invalid."
    },
    {
      "id": "CHECK-2",
      "criterionIds": [
        "AC-1"
      ],
      "lane": "independent-document-review",
      "procedure": "Review the scenario against the lifecycle and reject live use.",
      "expected": "The scenario is coherent and conveys no live authority.",
      "mandatory": true,
      "status": "planned",
      "runIds": [],
      "evidenceRefs": [],
      "reason": null
    }
  ],
  "deliverables": [
    {
      "id": "DEL-1",
      "description": "Scenario-specific synthetic record.",
      "pathOrReference": "docs/infrastructure/TASK_EXAMPLES.md",
      "required": true,
      "status": "planned"
    }
  ],
  "questions": [],
  "implementation": [],
  "reviews": [],
  "evidence": [],
  "coordination": {
    "issue": {
      "number": 9007,
      "nodeId": "SYNTHETIC_NODE_9007",
      "url": "https://example.invalid/ararhenriques/Chord-Lover/issues/9007"
    },
    "term": {
      "number": 1,
      "sessionId": "synthetic-term-1",
      "coordinator": {
        "id": "synthetic:coordinator",
        "role": "Coordinator",
        "sessionId": "coord-session-1"
      },
      "startsAt": "2026-12-16T15:00:00Z",
      "endsAt": "2026-12-16T17:00:00Z",
      "previousClosureRef": null,
      "historyTip": "sha256:2222222222222222222222222222222222222222222222222222222222222222"
    },
    "operation": {
      "id": "synthetic-op-9007-9",
      "intentRef": "synthetic://intents/CL-9007/9",
      "reason": "Record the illustrative scenario."
    },
    "grant": {
      "id": "synthetic-grant-9007",
      "workerSession": "worker-7",
      "dispatchRevision": 3,
      "scopeDigest": "sha256:5555555555555555555555555555555555555555555555555555555555555555",
      "issuedAt": "2026-12-16T15:20:00Z",
      "expiresAt": "2026-12-16T16:40:00Z",
      "status": "withdrawn",
      "carriedByRevision": 9
    },
    "predecessor": {
      "reference": "synthetic://receipts/CL-9007/8",
      "digest": "sha256:3333333333333333333333333333333333333333333333333333333333333333",
      "revision": 8,
      "confirmedAt": "2026-12-16T16:20:00Z"
    }
  },
  "latestTransition": {
    "from": "active",
    "to": "blocked",
    "actor": {
      "id": "synthetic:coordinator",
      "role": "Coordinator",
      "sessionId": "coord-session-1"
    },
    "at": "2026-12-16T16:26:00Z",
    "reason": "Reverse-edge propagation stopped downstream work and withdrew its authority.",
    "documentationRefs": [
      "synthetic://acknowledgements/CL-9007/block-9"
    ]
  },
  "block": {
    "reason": "Upstream CL-9006 reopened and invalidated this task's dependency pin.",
    "responsibleParty": {
      "id": "synthetic:coordinator",
      "role": "Coordinator",
      "sessionId": "coord-session-1"
    },
    "restartCondition": "CL-9006 reaches a new independently verified done revision and CL-9007 is redispatched with the replacement pin.",
    "previousStatus": "active",
    "affectedTaskIds": [
      "CL-9006",
      "CL-9007"
    ],
    "evidenceRefs": [
      "synthetic://invalidations/CL-9006/13",
      "synthetic://acknowledgements/CL-9007/block-9"
    ]
  },
  "reopen": null,
  "cancellation": null,
  "completion": null
}
```

## What the examples prove—and do not prove

The examples are suitable for parser and JSON Schema checks and for paper review of the normal and invalidation paths. A later synthetic exercise must add retained operation histories and deliberately corrupt copies to demonstrate rejection of duplicate IDs, unknown prerequisites, cycles, concurrent revisions, self-review, missing results, interrupted propagation and stale restore. That exercise requires an independent reviewer and cannot be replaced by these authored fixtures.
