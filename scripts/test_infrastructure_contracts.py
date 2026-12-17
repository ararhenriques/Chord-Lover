"""Offline Phase 7 contract examples. No live coordination, authentication or approvals.

Run with Python 3.10+ and jsonschema[format]. Optionally pass a published
run.json *after* standalone audit readback to exercise that execution.
"""
from copy import deepcopy
from graphlib import TopologicalSorter
from hashlib import sha256
from itertools import combinations
import json
from pathlib import Path
import re
import sys
import unittest

from jsonschema import Draft202012Validator, FormatChecker

ROOT = Path(__file__).resolve().parents[1]
DOC = ROOT / "docs/infrastructure"


def unique(pairs):
    if len(dict(pairs)) != len(pairs):
        raise ValueError("duplicate key")
    return dict(pairs)


def read(raw):
    return json.loads(raw, object_pairs_hook=unique)


def encode(obj):
    return (json.dumps(obj, indent=2, ensure_ascii=False) + "\n").encode()


def digest(raw):
    return "sha256:" + sha256(raw).hexdigest()


def blocks(path):
    return [read(raw) for raw in re.findall(rb"^```json\n(.*?\n)^```$", path.read_bytes(), re.M | re.S)]


def schema(name):
    obj = read((DOC / (name + "_SCHEMA.json")).read_bytes())
    Draft202012Validator.check_schema(obj)
    return Draft202012Validator(obj, format_checker=FormatChecker())


TASK, MANIFEST = schema("TASK"), schema("EVIDENCE")
EXAMPLES = blocks(DOC / "TASK_EXAMPLES.md")
PITCH, = blocks(DOC / "templates/EVIDENCE_MANIFEST.md")
RECORD = None


def confirm(task, previous, edits):
    """Model one turn. edits contains all origin payloads observed since the comparison."""
    TASK.validate(task)
    c = task["coordination"]
    op = c["operation"]
    if c["predecessor"] != previous or task["revision"] != (previous["revision"] if previous else 0) + 1:
        raise ValueError("stale predecessor")
    raw = encode(task)
    intent = dict(repository=task["repository"], node=c["issue"]["nodeId"], task=task["id"],
                  term=c["term"], operation=op, predecessor=previous, revision=task["revision"],
                  grant=c["grant"], at=task["latestTransition"]["at"], expectedDigest=digest(raw))
    if edits != [raw] or digest(edits[0]) != intent["expectedDigest"]:
        raise ValueError("pending, changed or intervening edit")
    receipt = dict(intent, readbackDigest=digest(edits[0]), edit=op["id"] + "-edit",
                   confirmedAt=task["latestTransition"]["at"])
    return dict(reference="synthetic://receipts/" + op["id"], revision=task["revision"],
                digest=digest(encode(receipt)), confirmedAt=receipt["confirmedAt"])


def advance(task, anchor, status):
    t = deepcopy(task)
    t.update(status=status, revision=anchor["revision"] + 1)
    op = t["id"] + "-" + str(t["revision"])
    t["coordination"].update(predecessor=anchor, operation=dict(
        id=op, intentRef="synthetic://intent/" + op, reason=status))
    t["coordination"]["term"]["historyTip"] = digest(encode(anchor))
    t["latestTransition"].update({"from": task["status"], "to": status, "reason": status,
                                  "documentationRefs": ["synthetic://transition/" + op]})
    return t


def active(t, receipt, tip, worker, pending, terms, go, reserved):
    c = t["coordination"]
    grant = c["grant"]
    return (not pending and go and terms == [c["term"]["sessionId"]] and receipt == tip
            and grant == reserved and receipt["revision"] == t["revision"] and t["status"] == grant["status"] == "active"
            and t["claimant"]["sessionId"] == grant["workerSession"] == worker
            and grant["carriedByRevision"] == t["revision"]
            and grant["issuedAt"] <= "2026-12-16T15:35:00Z" < grant["expiresAt"] <= c["term"]["endsAt"])


def closure(edges, start):
    if any(parent not in edges for parent in edges.values() if parent):
        raise ValueError("unknown prerequisite")
    list(TopologicalSorter({k: [v] if v else [] for k, v in edges.items()}).static_order())
    affected = {start}
    while more := {k for k, v in edges.items() if v in affected} - affected:
        affected.update(more)
    return affected


def project(m, raw):
    row = {k: m[k] for k in ("runId", "runRef", "evidenceId", "kind", "result", "observedAt",
                              "operator", "artifacts", "limitations")}
    return dict(row, manifestDigest=digest(raw), candidateId=m["candidate"]["id"],
                checkIds=[m["check"]["id"]], sourceSha=m["candidate"]["sourceSha"],
                references=[m["manifestRef"]])


def transfer(t, store, anchors, approval):
    TASK.validate(t)
    actors = [t[k] for k in ("claimant", "reviewer", "verifier")]
    if any(len({a[k] for a in actors}) != 3 for k in ("id", "sessionId")):
        raise ValueError("self-review")
    if approval != t["candidate"]:
        raise ValueError("obsolete approval")
    runs, refs, seen, observations = {}, {}, set(), set()
    checks = {c["id"]: c for c in t["checks"]}
    for row in t["evidence"]:
        ref, = row["references"]
        raw = store[ref]
        m = read(raw)
        MANIFEST.validate(m)
        if digest(raw) != anchors[ref] or row != project(m, raw):
            raise ValueError("altered manifest or projection")
        rid, eid, cid = m["runId"], m["evidenceId"], m["check"]["id"]
        binding = [m[k] for k in ("runRef", "task", "candidate", "operator", "environment")]
        if runs.setdefault(rid, binding) != binding or refs.setdefault(m["runRef"], rid) != rid:
            raise ValueError("inconsistent execution")
        if eid in seen or (rid, cid) in observations:
            raise ValueError("duplicate observation")
        seen.add(eid)
        observations.add((rid, cid))
        check = checks[cid]
        status = {"pass": "passed", "fail": "failed"}.get(m["result"], m["result"])
        if (m["task"]["id"] != t["id"] or m["candidate"]["sourceSha"] != approval["sourceCommit"]
                or m["candidate"]["treeSha"] != approval["treeCommit"] or m["candidate"]["id"] != approval["id"]
                or check["criterionIds"] != m["check"]["criterionIds"] or check["expected"] != m["check"]["expected"]
                or check["status"] != status or (check["mandatory"] and status != "passed")
                or check["reason"] != m.get("gapReason") or check["lane"] != m["check"]["lane"]
                or check["runIds"] != [rid] or check["evidenceRefs"] != [ref]):
            raise ValueError("unacceptable result")
    if {cid for _, cid in observations} != checks.keys():
        raise ValueError("missing check")
    return observations


class Contracts(unittest.TestCase):
    def test_records(self):
        self.assertEqual(len(EXAMPLES), 7)
        self.assertEqual(TASK.schema["$defs"]["evidenceRecord"]["properties"]["kind"],
                         MANIFEST.schema["properties"]["kind"])
        self.assertEqual(len({t["id"] for t in EXAMPLES}), 7)
        for t in EXAMPLES:
            TASK.validate(read(encode(t)))
            self.assertEqual(t["status"], t["latestTransition"]["to"])
            self.assertEqual(t["coordination"]["predecessor"]["revision"], t["revision"] - 1)
            self.assertEqual(t["id"], "CL-" + str(t["coordination"]["issue"]["number"]))
        templates = list((ROOT / ".github/ISSUE_TEMPLATE").glob("*.md"))
        self.assertEqual(len(templates), 7)
        kinds = set()
        for path in templates:
            t, = blocks(path)
            kinds.add(t["taskType"])
            self.assertFalse(TASK.is_valid(t))
            self.assertEqual((t["schema"], t["revision"], t["status"]), (2, 1, "intake"))
            self.assertIsNone(t["coordination"]["predecessor"])
            self.assertIsNone(t["coordination"]["grant"])
        self.assertEqual(kinds, set(TASK.schema["properties"]["taskType"]["enum"]))
        with self.assertRaises(ValueError):
            read('{"id":1,"id":2}')

    def test_receipts(self):
        t, _, sample = deepcopy(EXAMPLES[:3])
        t.update(status="intake", revision=1)
        c = t["coordination"]
        c.update(predecessor=None, operation=dict(id="create", intentRef="synthetic://create", reason="intake"))
        t["latestTransition"].update({"from": None, "to": "intake", "reason": "intake",
                                      "at": "2026-12-16T15:05:00Z", "documentationRefs": ["synthetic://intake"]})
        raw = encode(t)
        for edits in ([], [raw[:-1]], [raw + b" "], [b"other", raw]):
            with self.assertRaises(ValueError):
                confirm(t, None, edits)
        first = confirm(t, None, [raw])
        self.assertEqual(encode(t), raw)
        c["operation"]["expectedDigest"] = digest(raw)
        self.assertFalse(TASK.is_valid(t))
        ready = advance(EXAMPLES[0], first, "ready")
        ready["latestTransition"] = EXAMPLES[0]["latestTransition"]
        second = confirm(ready, first, [encode(ready)])
        print("CL-9001 payloads", digest(raw), digest(encode(ready)), "receipts", first["digest"], second["digest"])
        claimed = advance(ready, second, "claimed")
        claimed["claimant"] = sample["claimant"]
        claimed["responsibilities"]["implementation"]["actor"] = sample["claimant"]
        claimed["candidate"] = dict(sample["candidate"], id="SYN-CL-9001-C1")
        claimed["latestTransition"]["at"] = "2026-12-16T15:20:00Z"
        claimed["coordination"]["grant"] = dict(sample["coordination"]["grant"], id="G1",
                                                 status="proposed", carriedByRevision=3)
        third = confirm(claimed, second, [encode(claimed)])
        work = advance(claimed, third, "active")
        work["latestTransition"]["at"] = "2026-12-16T15:30:00Z"
        work["coordination"]["grant"].update(status="active", carriedByRevision=4)
        tip = confirm(work, third, [encode(work)])
        terms = [c["term"]["sessionId"]]
        worker = work["claimant"]["sessionId"]
        reserved = deepcopy(work["coordination"]["grant"])
        self.assertTrue(active(work, tip, tip, worker, None, terms, True, reserved))
        self.assertFalse(active(work, tip, tip, worker, None, terms, True, dict(reserved, id="spent")))
        self.assertFalse(active(work, tip, tip, worker, None, terms, False, reserved))
        for old, actor, pending, sessions in [(third, worker, None, terms), (tip, "other", None, terms),
                                              (tip, worker, "withdraw-r5", terms), (tip, worker, None, terms + ["B"])]:
            self.assertFalse(active(work, old, tip, actor, pending, sessions, True, reserved))

        # A timed-out withdrawal at r5 keeps r4 frozen. No timeout releases its slot.
        recovery = advance(work, tip, "blocked")
        recovery["block"] = dict(EXAMPLES[6]["block"], reason="Interrupted withdrawal",
                                 affectedTaskIds=[work["id"]], restartCondition="Drain and redispatch",
                                 evidenceRefs=["synthetic://withdraw-r5"])
        recovery["coordination"]["grant"].update(status="withdrawn", carriedByRevision=6)
        recovery["revision"] = 6
        recovery["latestTransition"]["documentationRefs"] = ["synthetic://rejected-r5"]
        TASK.validate(recovery)
        with self.assertRaises(ValueError):  # the ordinary successor rule cannot authorize this jump
            confirm(recovery, tip, [encode(recovery)])
        self.assertGreater(recovery["revision"], 5)
        self.assertFalse(active(recovery, tip, tip, worker, None, terms, True, reserved))

    def test_races(self):
        # Two unsynchronized read/write/readback sequences can both appear successful.
        unsafe = set()
        for slots in combinations(range(6), 3):
            schedule = "".join("A" if i in slots else "B" for i in range(6))
            origin, verified, saw_ready = [], set(), set()
            for i, actor in enumerate(schedule):
                operation = schedule[:i].count(actor)
                if operation == 0 and not origin:
                    saw_ready.add(actor)
                if operation == 1 and actor in saw_ready:
                    origin.append(actor)
                elif operation == 2 and actor in saw_ready and origin[-1] == actor:
                    verified.add(actor)
            if len(verified) == 2:
                unsafe.add(schedule)
                self.assertEqual(len(origin), 2)  # intervening history must freeze both
        self.assertEqual(unsafe, {"ABAABB", "ABBBAA", "BAAABB", "BABBAA"})

    def test_reassessment(self):
        edges = {"A": None, "B": "A", "C": "B"}
        for invalid in ({"A": "X"}, {"A": "A"}, {"A": "B", "B": "A"}):
            with self.assertRaises(ValueError):
                closure(invalid, "A")
        affected = closure(edges, "A")
        self.assertEqual(affected, {"A", "B", "C"})
        # A bundle includes the approval of the full parent pin, recursively.
        def bundle(key, revision, parent):
            proof = digest(encode([key, revision, "replacement device pass", parent]))
            pin = dict(repository=EXAMPLES[0]["repository"], taskId=f"CL-{ord(key)}",
                       doneRevision=revision, integratedCommit=key.lower() * 40,
                       checklistDigest=digest(encode(parent)), manifestDigests=[proof],
                       disposition=dict(id=key, version=revision, digest=proof, reference=f"gate/{key}/{revision}"),
                       approvalReferences=[role + "/" + proof for role in ("review", "verify")])
            TASK.evolve(schema=TASK.schema["$defs"]["dependencyPin"]).validate(pin)
            return dict(pin=pin, tree="d" * 40, parent=parent)

        current = {}
        for key, rev in zip(edges, (8, 13, 18)):
            current[key] = bundle(key, rev, current.get(edges[key]))
        history = deepcopy(current)
        quarantine = affected.copy()
        acknowledged = {"A", "B"}
        events = []

        def eligible(key, pin):
            return (acknowledged == affected and key not in quarantine and pin == current[key]
                    and (not edges[key] or eligible(edges[key], pin["parent"])))

        def reverify(key, parent, passed=True):
            old = history[key]
            if (acknowledged != affected or not passed or key not in quarantine
                    or (edges[key] and not eligible(edges[key], parent))):
                raise ValueError("incomplete propagation, stale pin or missing evidence")
            events.extend([(key, "reopened"), (key, "verification")])
            current[key] = bundle(key, old["pin"]["doneRevision"] + 3, parent)
            events.append((key, "done"))
            quarantine.remove(key)

        with self.assertRaises(ValueError):
            reverify("A", None)
        acknowledged.add("C")
        with self.assertRaises(ValueError):
            reverify("A", None, False)
        for key, parent in edges.items():
            self.assertFalse(eligible("C", history["C"]))
            if parent:
                with self.assertRaises(ValueError):
                    reverify(key, history[parent])
            reverify(key, current.get(parent))
            self.assertTrue(eligible(key, current[key]))
            self.assertFalse(eligible(key, history[key]))
            self.assertEqual(current[key]["pin"]["integratedCommit"], history[key]["pin"]["integratedCommit"])
            self.assertEqual(current[key]["tree"], history[key]["tree"])
        self.assertEqual([s for _, s in events], ["reopened", "verification", "done"] * 3)
        done = deepcopy(EXAMPLES[4])
        for status in ("blocked", "skipped", "failed"):
            invalid = deepcopy(done)
            invalid["checks"][0]["status"] = status
            self.assertFalse(TASK.is_valid(invalid))
        done["latestTransition"]["from"] = "verification"
        self.assertFalse(TASK.is_valid(done))
        done["reopen"] = dict(EXAMPLES[5]["reopen"], invalidatedBundleRefs=["synthetic://CL-9005/8"],
                              directImpacts=[], indirectImpacts=[], descendantAcknowledgements=[])
        TASK.validate(done)

    def test_handoff(self):
        MANIFEST.validate(PITCH)
        fragment, = blocks(DOC / "HANDOFF_EXAMPLES.md")
        for name, obj in fragment.items():
            TASK.evolve(schema=TASK.schema["$defs"][name]).validate(obj)
        self.assertEqual(fragment["check"]["id"], PITCH["check"]["id"])
        self.assertEqual(digest(b"C major, root C4\n"), PITCH["fixtures"][0]["digest"])
        self.assertEqual(digest(b"60 64 67\n"), PITCH["artifacts"][0]["digest"])
        self.assertNotEqual(digest(b"60 63 67\n"), PITCH["artifacts"][0]["digest"])

    def test_suite(self):
        # Only the two named rows are in this synthetic transfer. The full audit stays intact.
        if RECORD:
            raw = RECORD.read_bytes()
            self.assertEqual(sha256(raw).hexdigest() + "\n", RECORD.with_name("run.sha256").read_text())
            run = read(raw)
            self.assertEqual(run["state"], "complete")
        else:
            run = dict(id="SYN-R01", utc=PITCH["observedAt"],
                       environment=dict(head="b"*40, tree="c"*40, fetched="a"*40,
                                        target="refs/heads/main", system="synthetic Linux", tools={}),
                       checks=dict(native=dict(status="PASS", exit=0, expected="core passes", reason="matched"),
                                   smoke=dict(status="SKIPPED", expected="Windows integration", reason="no Linux mapping")))
        env, rid = run["environment"], run["id"]
        t = deepcopy(EXAMPLES[2])
        t.update(base=env["fetched"], evidence=[], checks=[], objective="Transfer two Linux audit checks.",
                 scope="Inspect the native result and Linux mapping gap.", paths=["scripts/"])
        t["criteria"][0].update(requiredLanes=["Linux"], negativeControls=["Reject a changed observation."],
                                expected="Native passes and smoke remains skipped for absent Linux mapping.",
                                statement=t["objective"])
        t["candidate"].update(sourceCommit=env["head"], treeCommit=env["tree"], target=env["target"])
        t["implementation"][0].update(sourceCommit=env["head"], treeCommit=env["tree"], commits=[env["head"]])
        t["description"] = t["objective"]
        store, anchors = {}, {}
        for cid, expected in (("native", "PASS"), ("smoke", "SKIPPED")):
            actual = run["checks"][cid]
            self.assertEqual(actual["status"], expected)
            m = deepcopy(PITCH)
            candidate = t["candidate"]
            locator = "synthetic://audit/" + rid
            ref = locator + "/" + cid
            m.update(runId=rid, runRef=locator + "/run.json", evidenceId=rid + "-" + cid, manifestRef=ref,
                     kind="automated-test", observedAt=run["utc"].replace("+00:00", "Z"), operator=t["claimant"],
                     result=expected.lower(), outcome=actual["reason"], exitCode=actual.get("exit"),
                     fixtures=[], artifacts=[], limitations=["Synthetic transfer of Linux subset only."],
                     applicability="Only the named check in the Linux audit.")
            m["task"].update(id=t["id"], revision=t["revision"]-1, phaseAuthorityIds=["INFRA-PLAN-7.3"],
                             requirementIds=[], decisionIds=["INF-001"])
            m["candidate"].update(id=candidate["id"], sourceSha=env["head"], treeSha=env["tree"],
                                  target=env["target"], targetTip=env["fetched"])
            m["environment"].update(platform=env["system"], configuration="Linux audit",
                                    versions=[env["tools"][k]["version"] for k in ("g++", "godot")]
                                    if RECORD else ["synthetic"], workspaceRef=locator)
            m["custody"].update(recordRef=locator + "/custody")
            m["check"].update(id=cid, lane="Linux", criterionIds=["AC-1"], expected=actual["expected"],
                              procedure=["bash scripts/cloud-setup.sh --audit", "Inspect " + cid],
                              controls=[dict(challenge="Reject a changed observation.", expected="Digest differs.",
                                             observed="Changing issued bytes changes SHA-256.", result="pass")])
            if RECORD:
                m["artifacts"].append(dict(id=rid, reference=m["runRef"], digest=digest(raw),
                                           custodian="synthetic:operator", retention="Hold for review"))
            if cid == "smoke":
                m.update(basis="untested", gapReason=actual["reason"])
            store[ref] = encode(m)
            anchors[ref] = digest(store[ref])
            t["evidence"].append(project(m, store[ref]))
            t["checks"].append(dict(id=cid, criterionIds=["AC-1"], lane="Linux", mandatory=cid == "native",
                                    procedure=m["check"]["procedure"][0], expected=actual["expected"],
                                    status="passed" if cid == "native" else "skipped", reason=m.get("gapReason"),
                                    runIds=[rid], evidenceRefs=[ref]))
        # Reconstruct the pre-run snapshot. Simulate one supervised action and spent grant.
        work = deepcopy(t)
        work.update(revision=4, status="active", implementation=[], evidence=[])
        work["latestTransition"].update({"from": "claimed", "to": "active", "at": "2026-12-16T15:30:00Z"})
        work["coordination"]["predecessor"]["revision"] = 3
        work["coordination"]["predecessor"]["reference"] = "synthetic://receipts/CL-9003/3"
        work["coordination"]["operation"].update(id="active-4", intentRef="synthetic://intent/active-4")
        grant = work["coordination"]["grant"]
        grant.update(status="active", carriedByRevision=4)
        work["deliverables"][0].update(status="planned", pathOrReference="synthetic://audit/packet")
        for check in work["checks"]:
            check.update(status="planned", runIds=[], evidenceRefs=[], reason=None)
        anchor = confirm(work, work["coordination"]["predecessor"], [encode(work)])
        self.assertTrue(active(work, anchor, anchor, work["claimant"]["sessionId"], None,
                               [work["coordination"]["term"]["sessionId"]], True, grant))
        review = advance(work, anchor, "review")
        review.update(checks=t["checks"], evidence=t["evidence"], implementation=t["implementation"])
        review["latestTransition"]["at"] = "2026-12-16T15:40:00Z"
        review["coordination"]["grant"].update(status="spent", carriedByRevision=5)
        review["deliverables"][0]["status"] = "delivered"
        confirm(review, anchor, [encode(review)])
        t = review
        approved = deepcopy(t["candidate"])
        self.assertEqual(transfer(read(encode(t)), store, anchors, approved), {(rid, "native"), (rid, "smoke")})
        print("Transfer", rid, anchors)
        with self.assertRaises(ValueError):
            transfer(dict(t, reviewer=t["claimant"]), store, anchors, approved)
        with self.assertRaises(ValueError):
            transfer(dict(t, evidence=t["evidence"][:1]), store, anchors, approved)
        with self.assertRaises(ValueError):
            transfer(t, store, anchors, dict(approved, sourceCommit="0"*40))
        for change in (dict(mandatory=True), dict(status="passed")):
            bad = deepcopy(t)
            bad["checks"][1].update(change)
            with self.assertRaises(ValueError):
                transfer(bad, store, anchors, approved)
        for change in (dict(operator=t["verifier"]), dict(runRef="different"),
                       dict(evidenceId=t["evidence"][0]["evidenceId"])):
            bad = deepcopy(t)
            other = dict(m, **change)
            changed = encode(other)
            bad["evidence"][1] = project(other, changed)
            with self.assertRaises(ValueError):
                transfer(bad, {**store, ref: changed}, {**anchors, ref: digest(changed)}, approved)
        with self.assertRaises(ValueError):
            transfer(t, {**store, ref: store[ref] + b" "}, anchors, approved)
        self.assertFalse(MANIFEST.is_valid(dict(m, result="pass")))
        self.assertFalse(MANIFEST.is_valid(dict(m, result="unsupported")))
        self.assertFalse(MANIFEST.is_valid(dict(m, exitCode=0)))
        original = read(next(iter(store.values())))
        for suffix, actor in (("retry", t["claimant"]), ("independent", t["verifier"])):
            repeat = dict(original, runId=rid + "-" + suffix, runRef=locator + "-" + suffix,
                          evidenceId=original["evidenceId"] + "-" + suffix, manifestRef=locator + "/" + suffix,
                          priorEvidence=[original["evidenceId"]], operator=actor, artifacts=[],
                          provenance="first-hand" if suffix == "retry" else "independently-reproduced")
            MANIFEST.validate(repeat)
            self.assertNotEqual(repeat["runId"], rid)


if __name__ == "__main__":
    if len(sys.argv) > 1:
        RECORD = Path(sys.argv.pop(1))
    unittest.main(verbosity=2)
