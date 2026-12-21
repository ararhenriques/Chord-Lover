# Phase 7–10 owner integration plan

Agent 44 · 2026-12-21 UTC · Decision pending. Read the [verification](PHASE_7_10_CONSOLIDATED_VERIFICATION.md) and [operational holds](../infrastructure/FINAL_OPERATIONAL_ACCEPTANCE_CHECKLIST.md) separately. This report branch starts on main and contains no candidate content.

## Frozen inputs

Remote main `2dee288b38dbf66c1e2129bf1129f257f7979f57`, tree `953c0204a343eace52a5b6003078332e4d3f28c7`. Compared GitHub open PR metadata with advertised head branches and fetched pull refs. Each numbered base below resolves to that row's head. All open, all draft except #29. No tip or supplied tree drift.

| PR | Base | Head | Branch |
|---|---|---|---|
| #20 | main | `9ff529ab0373273c3f80bdbc69f19aebf35cb218` | `infra/agent-21-task-management` |
| #21 | main | `01d447a15ccf9f7a3a517b033700f29d7bf9898c` | `infra/agent-22-workspace-management` |
| #22 | main | `241728ca1219019dc542f529cde951fb9c3f1d35` | `infra/agent-23-handoff-evidence` |
| #23 | main | `201ab797c66e451acf6bcd9fc2b8f63362f37c3c` | `infra/agent-24-knowledge-management` |
| #29 | main | `531a972d839c8cc8f1033f211dcb7e36ecd8f5d7` | `review/agent-30-infrastructure-integration` |
| #30 | #29 | `e6ea3c3948a45beac94baae17e477a5f21a1d772` | `remediation/agent-31-infrastructure` |
| #31 | #30 | `9b4b2ef7d09a7b427e902a4557abc9a65ddaed13` | `review/agent-32-infrastructure-reverification` |
| #32 | #31 | `68399870bf6aa1c637e1b6088d595841e2a25dc2` | `planning/inf-002-supervised-manual` |
| #33 | #32 | `5233e1e58cc4bbdab328c0e15463b6e246786b02` | `infra/agent-33-operational-policy` |
| #34 | #33 | `81c01fc3c38638c77af94957874bab26add738ce` | `planning/inf-003-retention-recovery` |
| #35 | #34 | `8d821bb0b98a687b0857b1e9ee28b07940a14b5b` | `review/agent-34-operational-policy` |
| #38 | main | `5576dafd921e2ec15270e917f2faf1800534478a` | `planning/agent-36-roles-standards` |
| #39 | #38 | `920460bebe47d24bf5ceb2246d4fc37c25c61391` | `review/agent-37-phase-8-9` |
| #40 | #39 | `008361fee1438a8e5a60053dd0e993b695cd32ad` | `remediation/agent-38-roles-standards` |
| #41 | #40 | `145671a7072dde5d21a8e668723076d34e814b4b` | `review/agent-39-roles-standards-reverification` |
| #42 | main | `cc606d6e77a8192271a523ac440d42b0016c4b32` | `infra/agent-40-testing-ci` |
| #43 | #42 | `e69cbd4154eb1e723f0090669b6ae213ed2195e9` | `review/agent-41-testing-ci` |
| #44 | #43 | `a7b1e2349c918c842133bfb89e50b358c4fe160e` | `remediation/agent-42-testing-ci` |
| #45 | #44 | `c5f2e829af292c72f1a40c633c00ce66f32b94e4` | `review/agent-43-phase-10-reverification` |

#20–23 each share old base `2d90d580ac48637710ba57d6927226e60966b0d5` with today's main. All four exact heads pass ancestor checks against #30. The merge chain 9401ea6 → 01d447a → 28a310e → f722934 brings them into #29 before #30 remediation. Every other listed base is an ancestor of its head. Preserve the corrections above those drafts. Do not merge the original drafts separately.

#35 tree equals step 1 below. #41 tree `8f4661a9528d3dd7410f38dbec93c1b134d37c79`. #44 tree `7378a6161077d1154ed8c630e5520312f165d3b9`. #45 tree `3e2ffb71d880d1bdf9d57525728de80991a66f8d` adds only Agent 43's report.

## Reproduction and predictions

From clean detached main, merge the three exact heads in order with `git merge --no-ff --no-edit <sha>`. Each merge was clean. For each alternative start separately at step 3, use `git apply --index --whitespace=error tools/phase10/proposals/<name>.patch` and commit locally. For the combined alternative apply schema then a32 in one commit. These are local commit identities. Rebuilding with new metadata changes commits. Compare trees and parentage independently.

| Step or alternative | Disposable commit | Expected tree |
|---|---|---|
| 1 · #35 | `2f96c0dc4a7f682e928c188cc03b566deeec68de` | `d07d2c1fcb699da7aa5c95e40d3a4d97a1115fec` |
| 2 · add #41 | `ee67d5378d3458a05ee08aba5127d332a36ea9cb` | `f83f190418d9632c15e31e1678f261ee4578069c` |
| 3 · add #45 | `1f7e53580bb909d362661f56aa1b867b2a8893d8` | `b237be78f0c311f9bd1f340815ede8a3f19c3af4` |
| schema only | `c431bd0f96880226e90ffa677ef3b798b5dc276d` | `837f3e124f9bc86b048e1dad89bd771cb352d2c7` |
| a32 only | `c1fe0d81a3e4455a0c3652fafa354e5afde3b0e1` | `8c09e80686101baa58fcd4b173671b08072fa075` |
| both | `30d47a1a16ee75b3c9b756cf93cf38dc1a2ce413` | `269d0a595f6d81145c0f00270ac6182cc5245eac` |

## Preferred path

1. **Before reliance or operational writes**, administrator, reviewer and owner resolve the relevant [acceptance gates](../infrastructure/FINAL_OPERATIONAL_ACCEPTANCE_CHECKLIST.md). Owner records distinct decisions on foundation, roles, standards, testing, each correction and permitted use. Keep draft status until ready. Review reports supply history only. No unattended dispatch or CI activation.
2. **Before integration**, coordinator re-fetches main, all refs and PR metadata, confirms every pin above, open dependencies, author acknowledgements, outstanding review threads, immutable checklist, roster, custody and rollback point. Stop on drift. An authorized integrator builds one fresh branch from main using steps 1–3, preserving merge parents. Link every predecessor in a single PR to main. Keep both patches dormant unless individually approved. Prefer separate follow-up PRs for the selected corrections with schema first if both. Preserve the patch files as historical inputs.
3. **For each PR**, independent reviewer checks full target diff, ancestry, proposed tree, grants, original evidence and all dependent acknowledgements. Separate QA repeats affected checks on the exact proposed merge result. Coordinator records both reports and receipt tips. Owner personally approves the exact target, head, tree and scope once, then uses a merge commit. No squash, rebase or automatic stack deletion. Missing proof, unexplained drift or a critical waiver blocks merge.
4. **After each merge**, QA fetches the actual integrated SHA, checks parents, tree and ancestor inclusion, clean provenance, audit and standalone reader, native lanes, contracts, applicable correction and mutation tests, links and inert workflows. Reconcile logs and negatives against originals. Repeat affected platform gates for any expanded scope. Owner and coordinator close only after independent final disposition. Cross-link and retire incorporated PRs after checking reachability and preserving reviews. Keep this three-document PR independent. Its inclusion or any other main movement requires new tree predictions and refreshed approval.
5. **On failure**, freeze turns, quarantine outputs, preserve failures, trace current and historical consumers and obtain every acknowledgement. Rebuild from fresh pins, re-review and reverify. If rollback is required, owner uses a separately reviewed revert PR against current main, reversing dependent merges newest first using the verified mainline parent. QA checks restored tree and provenance, preserving intervening authorized changes. Never reset shared history.

Sequential alternative if the owner needs separate stack approvals on main: create fresh merge-preserving PRs for #35, then #41, then #45 against each verified new main, retaining the original stacked review bases. The same tree predictions apply absent other changes. Each intermediate state needs a separate complete handoff, owner action and final check. Merging a child into its current base changes a reviewed parent and invalidates the frozen chain. The consolidated route minimizes these extra approvals and intermediate states.
