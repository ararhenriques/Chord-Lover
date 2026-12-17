---
name: "Draft: Verification"
about: "Prepare independent verification for a proposed or integrated candidate"
title: "[Task draft] "
labels: ""
assignees: ""
---

> Draft only. Opening this template creates no assignment, grant, approval, state transition or live coordination authority. Replace every placeholder; the Coordinator must validate and receipt owner-confirmed intake revision 1 after GitHub assigns the Issue number.

## Mobile summary

- Objective: REPLACE
- Current state: Draft; not authorized
- Next action: Populate and validate the canonical record
- Blocked decision: REPLACE_OR_NONE
- Decision owner and due gate: REPLACE_OR_NONE

## Type-specific intake checks

- Identify whether verification targets the proposed or actual integrated candidate.
- Record every planned check as pass, fail, skipped or blocked with expected and observed results.
- Do not infer Windows, Android, device, listening or UX evidence from Cloud results.

## Canonical task record

The JSON below is syntactically valid but deliberately fails the canonical schema until all placeholders, zero values, source identity, actors, term, digest and receipt data are replaced. Keep exactly one JSON block. See [task management](../../docs/infrastructure/TASK_MANAGEMENT.md), [schema](../../docs/infrastructure/TASK_SCHEMA.json) and [lifecycle](../../docs/infrastructure/TASK_LIFECYCLE.md).

```json
{
  "schema": 1,
  "repository": "ararhenriques/Chord-Lover",
  "id": "CL-ISSUE_NUMBER",
  "revision": 1,
  "taskType": "verification",
  "objective": "REPLACE_WITH_ONE_OBSERVABLE_OUTCOME",
  "description": "REPLACE_WITH_CONTEXT_AND_PROBLEM_STATEMENT",
  "workstream": "INFRA",
  "milestone": "PHASE-7.3",
  "priority": "P0",
  "requirements": [],
  "decisions": [],
  "phaseAuthority": [
    {
      "id": "INFRA-PLAN-REPLACE",
      "uri": "docs/infrastructure/INFRASTRUCTURE_IMPLEMENTATION_PLAN.md#replace",
      "revision": null,
      "applicability": "REPLACE_WITH_EXACT_APPLICABILITY"
    }
  ],
  "dependsOn": [],
  "role": "Independent verifier",
  "claimant": null,
  "reviewer": null,
  "verifier": null,
  "responsibilities": {
    "coordination": {
      "role": "Coordinator",
      "actor": null,
      "duties": [
        "Validate and receipt authorized transitions."
      ]
    },
    "implementation": {
      "role": "Independent verifier",
      "actor": null,
      "duties": [
        "REPLACE_WITH_IMPLEMENTATION_DUTY"
      ]
    },
    "review": {
      "role": "Independent reviewer",
      "actor": null,
      "duties": [
        "Review the frozen proposed candidate."
      ]
    },
    "verification": {
      "role": "Independent verifier",
      "actor": null,
      "duties": [
        "Reproduce required checks and verify the integrated candidate."
      ]
    },
    "merge": {
      "role": "Product owner",
      "actor": null,
      "duties": [
        "Perform the only authorized merge after approvals."
      ]
    }
  },
  "status": "intake",
  "scope": "REPLACE_WITH_ALLOWED_SCOPE",
  "exclusions": [
    "REPLACE_WITH_EXPLICIT_EXCLUSION"
  ],
  "paths": [
    "REPLACE/WITH/EXPECTED/PATH"
  ],
  "resources": [],
  "base": "0000000000000000000000000000000000000000",
  "candidate": null,
  "criteria": [
    {
      "id": "AC-1",
      "statement": "REPLACE_WITH_ACCEPTANCE_CRITERION",
      "expected": "REPLACE_WITH_OBSERVABLE_EXPECTED_RESULT",
      "authorityRefs": [
        "INFRA-PLAN-REPLACE"
      ],
      "requiredLanes": [
        "REPLACE_WITH_REQUIRED_LANE"
      ],
      "negativeControls": [
        "REPLACE_WITH_NEGATIVE_CONTROL"
      ]
    }
  ],
  "checks": [
    {
      "id": "CHECK-1",
      "criterionIds": [
        "AC-1"
      ],
      "lane": "REPLACE_WITH_REQUIRED_LANE",
      "procedure": "REPLACE_WITH_COMMAND_OR_PROCEDURE",
      "expected": "REPLACE_WITH_EXPECTED_RESULT",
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
      "description": "REPLACE_WITH_REQUIRED_DELIVERABLE",
      "pathOrReference": "REPLACE_WITH_PATH_OR_REFERENCE",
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
      "number": 0,
      "nodeId": "REPLACE_WITH_IMMUTABLE_ISSUE_NODE_ID",
      "url": "https://github.com/ararhenriques/Chord-Lover/issues/ISSUE_NUMBER",
      "bodyDigest": "sha256:0000000000000000000000000000000000000000000000000000000000000000"
    },
    "term": {
      "number": 0,
      "sessionId": "REPLACE_WITH_OWNER_CONFIRMED_TERM_SESSION",
      "coordinator": {
        "id": "REPLACE_WITH_AUTHENTICATED_ACTOR",
        "role": "Coordinator",
        "sessionId": null
      },
      "startsAt": "1970-01-01T00:00:00Z",
      "endsAt": "1970-01-01T00:00:01Z",
      "previousClosureRef": null,
      "historyTip": "sha256:0000000000000000000000000000000000000000000000000000000000000000"
    },
    "operation": {
      "id": "REPLACE_WITH_UNIQUE_OPERATION_ID",
      "intentRef": "REPLACE_WITH_INTENT_REFERENCE",
      "predecessorReceiptHash": null,
      "expectedDigest": "sha256:0000000000000000000000000000000000000000000000000000000000000000",
      "reason": "Owner-confirmed intake revision 1.",
      "state": "pending"
    },
    "grant": null,
    "lastReceipt": {
      "reference": "REPLACE_WITH_CONFIRMED_RECEIPT_REFERENCE",
      "digest": "sha256:0000000000000000000000000000000000000000000000000000000000000000",
      "revision": 1,
      "confirmedAt": "1970-01-01T00:00:00Z"
    }
  },
  "latestTransition": {
    "from": null,
    "to": "intake",
    "actor": {
      "id": "REPLACE_WITH_AUTHENTICATED_ACTOR",
      "role": "Coordinator",
      "sessionId": null
    },
    "at": "1970-01-01T00:00:00Z",
    "reason": "Owner-confirmed intake.",
    "documentationRefs": [
      "REPLACE_WITH_INTAKE_REFERENCE"
    ],
    "receiptRef": "REPLACE_WITH_CONFIRMED_RECEIPT_REFERENCE"
  },
  "block": null,
  "reopen": null,
  "cancellation": null,
  "completion": null
}
```

## Non-authoritative notes

Add concise context or links here. Do not place scope, acceptance, state, actor, dependency or approval changes only in prose.
