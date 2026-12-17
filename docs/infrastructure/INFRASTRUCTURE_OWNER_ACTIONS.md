# Owner actions before infrastructure acceptance

**Hold operational use and Phase 7.7.** The [selected approach](INFRASTRUCTURE_OPEN_DECISIONS.md) still needs independent testing. These steps grant no new access.

## Owner checklist

- [ ] Confirm the [manual procedure](OPERATIONAL_POLICY.md). Name one coordinator and three separate sessions for implementation, review and verification. Test Issue visibility, complete edit history, clock, receipt journal, owner-only confirmation of latest tips and stop/drain recovery. Decide separately when the seven Issue templates may appear on the default branch.
- [ ] Ask the administrator to complete the inventory below. Review every bypass and missing protection. Decide whether to authorize G2 on disposable targets. Keep approval and merge with yourself.
- [ ] Check the reported Windows and private Drive directories, readers, capacity, account and key recovery, consent and [retention proposal](EVIDENCE_STORAGE_SETUP.md#retention-proposal-for-owner-approval). Name the custodian, independent anchor reviewer, restore operator and verifier. Record reader expiry and deadlines. No automatic deletion.
- [ ] If satisfied, separately authorize **only** the synthetic backup, denial and restore exercise. Use the [six-step walkthrough](EVIDENCE_STORAGE_SETUP.md#owner-walkthrough-for-ex-reg-1). Require the reviewer to keep both original hashes outside the two stores. Obtain a separate verifier's restored replay and every consumer's acknowledgement.
- [ ] Ask an uninvolved reviewer to assess the [exercise records](OPERATIONAL_ACCEPTANCE_CHECKLIST.md) and return INF-REV-003/004/006 to their assessors. Record accepted risks, refused uses, missing evidence, responsible person and retest date. Recheck the exact candidate before deciding on integration. Keep live activation a separate decision.

## Administrator checklist

Inspect settings read-only with an independent reviewer. Agent 30's inventory is historical. Record UTC, repository, principal, plan, visibility and evidence reference. Never copy tokens.

- [ ] List `main`, the actual PR destination, every intermediate stack branch, integration and release target. Match exact patterns, branch protection, effective rulesets, organization inheritance and plan limitations.
- [ ] List effective read, push, merge, delete, rules administration and bypass rights for owner, collaborators, teams, administrators, apps, workflows, bots, deploy keys and token scopes. Map sessions sharing one login. Check who can alter or erase history.
- [ ] Inspect required PRs, eligible independent reviews, stale dismissal and last-push review, trusted required checks, update restrictions, force pushes, deletion and administrator exceptions. Record conflicts preventing owner-only reviewed merges.
- [ ] For each rule record scope, observed configuration, tested effect or unknown, manual safeguard and remaining exposure. Return costs and changes to the owner. Preserve stronger protections. No settings changes or live probes.
- [ ] After separate authorization use G2 to verify actual restrictions and rehearse owner merge and revert. Distinguish a supervised refusal from a GitHub denial. Require independent review and explicit owner risk disposition before reliance.
