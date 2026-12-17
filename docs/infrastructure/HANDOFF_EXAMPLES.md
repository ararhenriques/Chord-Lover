# Illustrative handoffs

**All eight cases are synthetic.** Names, task numbers, revisions, candidates, outcomes and dispositions below describe possible transfers. The [implementation report](HANDOFF_EVIDENCE_IMPLEMENTATION_REPORT.md) lists the checks actually performed on these documents.

## Synthetic candidate packet

An invented task CL-9023 at revision 8 asks Dev to prepare a pitch-list fixture for Reviewer. Proposed candidate SYN-C1 is on branch `synthetic/CL-9023-triad`, starting at forty `a` digits and ending at forty `b` digits. The [manifest template](templates/EVIDENCE_MANIFEST.md) gives its full bindings. The simulated PR is `synthetic://CL-9023/pr/1`. Reviewer and QA are distinct from Dev and each other. AC-PITCH concerns one native pitch list. Any additional criterion in a branch of the walkthrough has its own frozen check. Cases below are independent variations.

For the paper reconstruction, use ASCII text `C major, root C4` followed by one LF as the entire input. Output is `60 64 67` and one LF. Compute SHA-256 on those bytes and compare with the fixture and output hashes in E01. The negative-control output is `60 63 67` and one LF. Compare the pitches with the independent expected triad. This lets a reader reconstruct the example without a previous conversation. A reviewed anchor, separate backup and independent operator would still be required for operational reliance.

This proposed task excerpt defines the join keys used in the manifest. It is a fragment of an illustrative frozen checklist.

```json
{
  "criterion": {
    "id": "AC-PITCH",
    "statement": "The root-position C4 major triad matches the oracle.",
    "expected": "The ordered pitches are 60 64 67.",
    "authorityRefs": ["V2-P-01", "OD-009"],
    "requiredLanes": ["native"],
    "negativeControls": ["Substitute minor third 63 for major third 64."]
  },
  "check": {
    "id": "CHK-PITCH",
    "criterionIds": ["AC-PITCH"],
    "lane": "native",
    "procedure": "Compare the ordered MIDI pitch list with the fixture.",
    "expected": "The ordered pitches are 60 64 67.",
    "mandatory": true,
    "status": "passed",
    "runIds": ["SYN-CL-9023-R01"],
    "evidenceRefs": ["synthetic://CL-9023/E01"],
    "reason": null
  }
}
```

For a Linux suite, take the original UUID and safe run locator from one published Phase 7.2 execution. The native row uses `checkIds=["native"]`, observation E-native, manifest M-native and result pass. The smoke row uses `checkIds=["smoke"]`, E-smoke, M-smoke and result skipped with reason “no Linux mapping”. Both cite the same run. Retrieve each manifest by its own reference, check its anchored digest and compare the original check separately. The unsupported smoke skip is permitted only for this Linux subset. Windows remains due. A retry or independent verification uses a new execution linked to the applicable original observation.

## 1. Developer transfers completed work

**Dev → Reviewer · accept the proposed diff for review.** CL-9023 r8, SYN-C1. Dev reports the fixture and pitch-list interface implemented, cites AC-PITCH, CHK-PITCH, R01/E01 and holds the input and first output. One triad and its wrong-third control were compared. Coverage of other voicings is outside this check. Reviewer fetches the exact diff, retrieves the bytes, verifies the anchor and acknowledges receipt. Coordinator spends the worker grant on review submission. Independent review and QA dispositions are pending.

## 2. Reviewer returns the candidate

**Reviewer → Dev via coordinator · correct the discrepant output.** In the failure variant, R02 returns 60 63 67. Reviewer files CL-9023-F01 against AC-PITCH, cites the mismatched third, saves R02 and returns the packet with the expected list. Coordinator blocks progression and retains source/fixture holds. Repair needs fresh dispatch, SYN-C2 and a new run that rejects the injected minor third. Reviewer records independent closure after retest. R02 remains discoverable from C2.

## 3. QA receives a candidate for verification

**Reviewer → QA · verify SYN-C1 on its frozen matrix.** An independent pass references the exact C1 tree, checklist, dependencies and review record showing which findings, if any, remain open. QA validates the incoming bindings and expected negative control, then accepts the verification duty. QA's independent R03 links E01 and repeats the native comparison. If integration occurs, QA records new evidence on the actual integrated commit/tree. Its proposed-candidate approval alone cannot supply final verification.

## 4. DSP requests human listening

**DSP → Listener · compare the transition tail before the preset decision.** In this variant an additional listening criterion requires two matched renders. DSP supplies hashed reference/candidate WAVs, the same phrase, gain adjustment, tail measurements and trial order. Listener receives restricted consented stimuli and records route, passage and whether the tail obscures the next attack. When only the measured envelope is available, QA leaves the listening check blocked and names Listener and the M4 review. Owner selection follows the attributable personal response.

## 5. Android testing awaits a device

**QA → Device operator · reserve a suitable device for the route test.** A build record identifies the example APK but the required supervised device is busy. QA records the device check as blocked, reason “no reserved device,” and holds its gate. Operator confirms the slot and APK digest before installation, exercises focus loss, route change and subsequent playback, and returns a new run plus device/OS/route. The existing reservation holder retains the device until an explicit release.

## 6. Unfinished assignment changes hands

**Dev A → coordinator → Dev B · reconstruct before resuming.** Dev A's checkpoint contains source, while the local untracked oracle and ignored failure log are still in the private root. Dev A inventories staged/unstaged changes, unpushed commits, processes, hashes and the unresolved finding, then stops and acknowledges withdrawal. Coordinator keeps the root and branch hold. Dev B verifies recovered contents, current base and reservations. After quiescence, fresh dispatch and receipted activation, Dev B resumes. Missing access to the only failure log leaves retirement blocked.

## 7. Previously accepted evidence becomes outdated

**QA → coordinator and consumers · withdraw the old disposition.** A historical accepted bundle refers to integrated C1. A new commit changes the voicing rule, or the required device artifact expires while source stays fixed. QA records which checks and approvals lost applicability and links the successor entry to the original pass. Coordinator freezes and walks reverse dependencies including completed descendants. Reject a copied C1 approval on C2. Resolve policy or custody, repeat affected checks on the bound candidate, obtain independent decisions and refresh consumer pins in prerequisite order. Keep the old pass and invalid interval visible.

## 8. Implementation finished, retention confirmation pending

**Custodian → integration QA · hold retirement and completion.** The edits and verification reports are ready. One consumer has acknowledged its copy. Another still needs the first failed render. The primary bundle exists, but restoration from a separate backup against the original reviewed anchor is unconfirmed. Record the missing consumer, restore operator and next review time, hold source/fixtures/logs and withhold completion. A paired replacement of manifest and render must fail the original anchor comparison. After restore and all consumer acknowledgements or explicit releases, integration QA checks mandatory retention through follow-up before authorizing any scoped cleanup.
