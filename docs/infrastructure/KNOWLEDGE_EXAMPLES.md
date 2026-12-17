# Knowledge examples and synthetic replay

All `EX-` records, actors, decisions, measurements and repaired behavior below belong to disposable exercises. The only executable artifact is a small Python fixture operating on invented integers. Its outputs say nothing about Chord Lover's implementation, audio quality or release readiness.

## Timing contract and indirect consumer

In this exercise a take starts at render frame 100. Its three markers occur at absolute frames 100, 125 and 180. A producer supplies a marker writer, which saves a list, which a reopened cursor reads. The third component is an indirect consumer of the producer. The oracle places the cursor at frames 0, 25 and 80 relative to take start. That convention illustrates a unit boundary. See the real [M1 capture contract](../planning/V2_PRODUCT_SPECIFICATION.md#m1-capture-contract) for product requirements.

### Original observation and first trace

**EX-OBS-1 / EX-F-1.** The cursor reported an offset on reopening a synthetic take. The reporter suspected a slow UI. The original `before` trace from [EX-REG-1](#executable-fixture) was:

```text
writer=[100, 125, 180] cursor=[100, 125, 180] expected=[0, 25, 80] FAIL
writer=[50, 75, 130] cursor=[50, 75, 130] expected=[0, 25, 80] FAIL
writer=[0, 25, 80] cursor=[0, 25, 80] expected=[0, 25, 80] PASS
```

In the fictional change history, EX-OBS-1 came from the initial writer. A later writer refactor (EX-OBS-1B) reintroduced absolute-frame storage after passing a start-at-zero test. The common fixture models both mistakes. At start 50 the error is 50 frames. With start zero it disappears. The shift is already present in the saved list before the cursor runs. In the exercise a separate reproducer checks the two nonzero starts and zero control, then the reviewer rejects UI latency as the demonstrated cause. Real independent reproduction of this exercise remains due.

### Superseded ADR and successor

| Illustrative ADR | Scope, alternative, rationale and disposition |
|---|---|
| EX-ADR-1 · superseded for stored cursors | Originally accepted for a diagnostic dump of absolute render frames. Reusing that interpretation as the stored cursor contract yielded [EX-F-1](#original-observation-and-first-trace). EX-ADR-2 replaces the stored-field clause. The diagnostic input stays absolute. |
| EX-ADR-2 · accepted in the scenario | Supersedes that clause of EX-ADR-1. The writer converts once at the boundary and the reader consumes take-relative frames. The fictional architecture reviewer selects this over subtracting the origin independently at each reader, which would duplicate conversions. The writer must know take start. Rollback requires coordinated writer/reader revision. Applies only to this fixture. |

The two ADRs cross-reference each other and the original trace. The lesson concerns a stored field's frame origin. It establishes no scheduling policy, musical tolerance, route latency or owner choice.

### Reopened cursor and consumer review

**EX-CURSOR-1.** To verify this entry starting from the cursor, follow the stored marker field to [EX-ADR-2 and EX-ADR-1](#superseded-adr-and-successor), then to [EX-OBS-1 and the first trace](#original-observation-and-first-trace). Reproduce it with [EX-REG-1](#executable-fixture). In the forward direction both ADRs lead through the writer to this cursor and its regression.

| Edge in the fixture | What review must catch |
|---|---|
| Producer → writer | Producer emits absolute frames. The writer owns conversion. Compare all three stored values under the new clause. |
| Writer → stored list → reopened cursor | An old cursor can still subtract the origin a second time. Inspect the consumer even when the writer's own test passes. Pin EX-ADR-2 at both ends and inject the obsolete consumer interpretation. |
| Reopened cursor → regression oracle | Assert the displayed list against independent expected values. A zero-origin-only test accepts both encodings. Keep the nonzero input. |

### Executable fixture

**EX-REG-1.** This is a documentation fixture for Phase 7.6. The independent assessor can extract and run these exact bytes using Python 3 from the repository root. `before` and `stale-reader` must exit 1 with their specific mismatch. `after` must exit 0. Compare stdout as well as exit status so a missing tool or syntax error cannot count as the expected failure.

```python
import json
import sys

mode = sys.argv[1]
if mode not in {"before", "after", "stale-reader"}:
    raise SystemExit("choose before, after or stale-reader")

all_passed = True
for origin in (100, 50, 0):
    absolute = [origin, origin + 25, origin + 80]
    written = absolute if mode == "before" else [n - origin for n in absolute]
    reopened = json.loads(json.dumps(written))
    cursor = [n - origin for n in reopened] if mode == "stale-reader" else reopened
    expected = [0, 25, 80]
    passed = written == expected and cursor == expected
    print(f"writer={written} cursor={cursor} expected={expected}", "PASS" if passed else "FAIL")
    all_passed = all_passed and passed
sys.exit(0 if all_passed else 1)
```

Run each mode as its own check. This Bash example prints the exit after each invocation, including intentional failures.

```bash
doc=docs/infrastructure/KNOWLEDGE_EXAMPLES.md
for mode in before after stale-reader; do
  awk '/^```python$/{emit=1; next} emit && /^```$/{exit} emit' "$doc" | python3 - "$mode"
  echo "$mode exit=$?"
done
```

For start 100 the repair yields writer and cursor `[0, 25, 80]`. The stale reader yields `[-100, -75, -20]` despite correct writer output. With start 50 the stale values are `[-50, -25, 30]`. With start zero all three modes pass, exposing the weak fixture. Reinstating `before` restores the original failure. Preserve full stdout, fixture digest and candidate identity per run. The [author run results](KNOWLEDGE_MANAGEMENT_IMPLEMENTATION_REPORT.md#synthetic-execution) give the observed digests for comparison.

### Bounded lesson, rule and regression

**EX-L-1.** The illustrative reviewer compares EX-OBS-1 and the recurrence EX-OBS-1B with the nonzero failures and the zero-origin counterexample. The bounded lesson is to document the origin on both sides of a persisted frame boundary and exercise a reopened reader with a nonzero start. The advice covers consumers of this field. Other clocks and real-time scheduling require separate evidence.

**EX-RULE-1.** In this scenario the responsible steward proposes the exact clause “Store take-relative frames once at the writer and read them directly in the reopened cursor.” The architecture reviewer checks it against EX-ADR-2. The fictional maintainer approves it for the fixture's format and records that scope. The lesson links back to the source decision. Wider adoption would need new evidence and review.

**EX-REG-1** separately requires the [executable comparison](#executable-fixture) on both sides of the boundary and an independent replay. A reviewer offered only a new paragraph, proposed test or passing writer check returns EX-F-1 with the missing indirect-reader result. The [acceptance exercise](KNOWLEDGE_LIFECYCLE.md#inf-rev-006-acceptance-exercise) also requires recovery of the original trace from a reviewed anchor. This walkthrough grants no finding disposition.

## DSP observation awaiting measurement

**EX-OBS-2.** A listener reports a click on one effect switch over headphones. No render or callback trace has been retained. A discontinuity, an underrun and a route transition are working hypotheses. The investigator records patch, wet/bypass setting, gain, sample rate, block, device/OS and route, then requests repeated identical attacks with aligned PCM, level steps and callback/underrun timestamps. Try a bypassed effect with matched levels and separate monitor from recorded output. If the click persists under bypass, the proposed effect-only explanation fails. Until the traces are available, retain the original human observation and leave cause unknown. [DSP evidence guidance](SUBSYSTEM_KNOWLEDGE.md#what-to-capture-for-audio-and-musical-work)

## Listening preference and creative authority

**EX-LISTEN-1.** On matched phrases A and B, one listener describes B's longer tail as “warmer on headphones.” Record the prompt, stimulus IDs, gain match, route, listening order and consent reference. DSP reports tail lengths separately. Sound Design takes the preference and alternative patch to the owner for this preset's intended character. A rule requiring long tails on every preset would exceed the evidence. No actual selection has been made. [OD-013 through OD-015](../planning/PRODUCT_DECISIONS.md)

## Correcting an outdated assumption

**EX-COR-1.** A fictional task brief mistakenly requires a V1 reader because an archived plan mentions migration. The reviewer quotes the old assumption and records the contradiction with OD-002 and V2-042. Correct the brief through its authority, refresh affected checklist pins and retain the prior revision. The storage reviewer checks the indirect QA consumer's upgrade fixture and the release brief for the same assumption. Preserve verification of untouched V1 originals and the historical recordings checks in AGENTS.md. The correction resolves the wording in the exercise. Real task and product status stay with their original authorities. [Owner decision](../planning/PRODUCT_DECISIONS.md#od-002--legacy-compatibility) · [Specification](../planning/V2_PRODUCT_SPECIFICATION.md) · [Repository checks](../../AGENTS.md)
