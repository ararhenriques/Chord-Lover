# Phase 7 implementation and verification plan

[Assessment](INFRASTRUCTURE_ASSESSMENT.md) → [proposed design](INFRASTRUCTURE_ARCHITECTURE.md) → [owner choices](INFRASTRUCTURE_OPEN_DECISIONS.md). This plan proposes responsibility by function. It creates no live assignments. Phase numbers describe infrastructure delivery. M0–M6 remain separate product gates.

## Sequence and acceptance

Each row depends on acceptance of the preceding row for integration. Drafting can overlap. Use disposable synthetic records until live use is approved. An independent reviewer records the exact candidate, expected and observed outcomes and unresolved gaps at each transition.

| Step | Proposed lead and output | Demonstration required for acceptance |
|---|---|---|
| 7.1 Organization | Infrastructure architect supplies these four plans. Owner and independent reviewer assess authority, cost and boundaries. | Trace V2-I-01 through V2-I-04 to the design. Locate each decision point and confirm only planning files changed. Record design disposition before implementation. |
| 7.2 Environment management | Platform engineering extends existing guides with a capability matrix, version and source preflight and minimal run record. | Compare fetched SHA to remote and reject stale checkout. Inventory resolved tools and mapping. Demonstrate rootless command without installation in a private disposable host and route missing Windows or hardware capability explicitly. Distinguish crash after success, unsupported suite and missing tool. |
| 7.3 Task management | Coordination and requirements QA specify schema, claim authority, lifecycle, dependency validation and export/restore. Apply INF-001 and INF-003 before live adoption. | Round-trip a synthetic task including review and evidence links. Reject duplicate IDs, unknown prerequisites, cycles, concurrent revisions, self-review and a done transition with missing results. Show a mobile-readable blocked decision. |
| 7.4 Workspace isolation | Build engineering and integration QA define branch/worktree procedure, private process roots, resource reservation, cleanup and stale-base recovery. Respect INF-002 and INF-004. | Two disposable claims use distinct paths and sentinel files. Attempt shared temp, profile escape, overlapping controller edits, busy device and changed main. Block or serialize safely. Verify original hashes survive cleanup and recheck a combined candidate. |
| 7.5 Handoffs | QA and coordination formalize the transfer, finding and artifact manifest in the design. | A fresh recipient reconstructs a result using only task and repository references. Detect changed digest, expired artifact, missing listening evidence and old approval after a new commit. Route remediation and require independent closure. |
| 7.6 Persistent knowledge | Architecture and subsystem maintainers establish ADR and knowledge conventions and promotion review. | Trace an example hypothesis through corroboration to a bounded lesson and proposed regression. Reject unsupported causality, supersede an obsolete note and locate the original evidence after export recovery. |
| 7.7 Independent verification | An infrastructure reviewer uninvolved in authoring and a separate verifier inspect the integrated candidate. Owner decides readiness. | Repeat the exercises from clean source, inspect complete diff, validate permissions or record unavailable enforcement, restore a coordination snapshot and issue a signed-off or blocked report with findings, owners and retest evidence. |

The dependency chain is linear. Environment discovery needs only an isolated disposable session and the existing scripts. If no safe host is available, block the demonstration and provision a disposable host independently of 7.4. Use a provisional run description in 7.2 and plain reference fields in 7.3. Neither needs the final 7.5 format. Isolation consumes task identity and capability names. Handoffs consume isolation evidence. Knowledge promotion consumes reviewed handoffs. Retests produce new evidence revisions without making earlier design stages depend on later deliverables.

## Product compatibility checks for 7.7

1. **M0 / WS01.** Confirm the protocol requires V2-I-01 isolation and V2-I-02 provenance before V2-I-03 integration. Require V2-001 and V2-T-02 evidence including full PCM reads, 240,000 demo frames, channel energy, pitch, envelopes, spectra, silence, independent writer and supported rate/block combinations. Inventory V2-P-01 through V2-P-08. Missing M1 baselines prevent entry. Later work must capture every affected family including indirect consumers before edits and compare immediately and at its roadmap gate. Distinguish supported behavior, defects, superseded behavior and unknowns. V2-003 performance comparison against v0.44.1 is separate.
2. **M1.** Walk two parallel paths through the [roadmap](../planning/DEVELOPMENT_ROADMAP.md). Ownership and atomic admission precede patch delivery, new producers and capture. Decode validation precedes import and stable identities precede destructive changes. Join at in-memory V2-A-04 before durable V2-007 and V2-022. Reopen the shared fixture with V2-T-03 and V2-T-04 before M2 consumption. No V1 conversion prerequisite.
3. **M2.** Simulate passing separate Pattern and arp tests with a stale outgoing attack. Approval must remain blocked by [SPEC-REV2-001](../planning/SPECIFICATION_CORRECTIONS.md#spec-rev2-001). Timing and musical QA need owner-agreed OD-008 phase, release, tail, late-step and tolerance rules. Compare both directions near wrap with pending steps, repeated stalls, straight and swung timing, Classic and Waterfall, releases, incoming index, onset and subsequent phase against the beat grid and click. Inject the obsolete attack and require failure. Independent review records candidate, policy, expected and observed traces and negative control in the correction register and reassesses SPEC-REV-003 before WS04 timing approval. This walkthrough cannot close the finding.
4. **M3 to M6.** Check that simulated automated UX and clean signal metrics leave human device and listening gates pending. M4 permits direct M6 nomination after owner scope freeze if optional M5 is deferred. Selected M5 work needs revalidation. Exercise V2-I-04 artifact identity and V2-027 with a missing report, attempted critical waiver and incomplete noncritical exception. All three must block release.

## Exit and later phases

Phase 7 exits when a fresh independent participant can reconstruct source, task, isolation, review and evidence without chat history, demonstrate each required negative control, recover after interruption and identify one authority per fact. Require recorded owner choices for activated capabilities, verified safeguards, no unresolved blocking infrastructure finding and an owner disposition on the independent report. Record unavailable lanes with responsible operator and due gate. Missing mandatory Phase 7 demonstrations block exit. Passing a protocol exercise cannot confer M0 or release readiness.

| Later phase | Uses Phase 7 to deliver |
|---|---|
| 8 | Permanent roles, permissions and separation of duties |
| 9 | Development and quality standards, review criteria and rule promotion |
| 10 | Actual test expansion, reproducible runners, negative controls and CI checks |
| 11 | Supervised manual multi-agent pilot measuring conflicts, handoff gaps and owner workload |
| 12 | Pilot-informed dispatch, dependency scheduling, verification and review routing, bounded remediation and reporting behind human gates |
| 13 | Production changes under the roadmap, after applicable readiness and characterization gates |

Reassess the plan when service availability, binding revisions, approved scope or device access changes. Preserve past decisions and results with their original candidate identities.
