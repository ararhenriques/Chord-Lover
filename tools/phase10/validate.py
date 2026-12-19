"""Offline Phase 10 inventory, reference and inactive workflow checks. Run from any directory."""
from collections import Counter, defaultdict
from pathlib import Path
import re
import subprocess

import yaml

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
DOC = ROOT / "docs/engineering"
PLAN = ROOT / "docs/planning"
INFRA = "8d821bb0b98a687b0857b1e9ee28b07940a14b5b"
ROLES = "008361fee1438a8e5a60053dd0e993b695cd32ad"
REVIEW = "145671a7072dde5d21a8e668723076d34e814b4b"
BASELINE = "cc606d6e77a8192271a523ac440d42b0016c4b32"
REQ = r"V2-(?:[A-Z]-\d{2}|\d{3})"
SOURCE = r"(?:UF|HE|OD)-\d{3}"
ROUTES = set("Build Core UI Bridge Signal Pitch Time Take Store MIDI Library Touch Load Device Ear Release".split())
FILES = ("TESTING_ARCHITECTURE TEST_COVERAGE_MATRIX DSP_AND_MUSICAL_VERIFICATION PLATFORM_VERIFICATION "
         "CI_ARCHITECTURE QUALITY_GATE_CHECKLISTS PHASE_10_IMPLEMENTATION_REPORT").split()


def require(condition, error):
    if not condition:
        raise ValueError(error)


def rows(text, key):
    result = {}
    for line in text.splitlines():
        if line.startswith("| "):
            ident, *data = [x.strip() for x in line.strip("|").split("|")]
            if re.fullmatch(key, ident):
                require(ident not in result, "duplicate " + ident)
                result[ident] = data
    return result


def authorities():
    spec = rows((PLAN / "V2_PRODUCT_SPECIFICATION.md").read_text(), REQ)
    trace = rows((PLAN / "REQUIREMENTS_TRACEABILITY.md").read_text(), SOURCE)
    require(len(spec) == 92 and Counter(k[:2] for k in trace) == {"OD": 27, "UF": 42, "HE": 28},
            "reconcile authority inventory")
    links = defaultdict(set)
    for ident, (_, source, *_) in spec.items():
        links[ident].update(re.findall(SOURCE, source))
    for name, data in trace.items():
        for ident in re.findall(REQ, data[-1]):
            require(ident in spec, "unknown target " + ident)
            links[ident].add(name)
    require(set.union(*links.values()) == trace.keys(), "unmapped finding or decision")
    roadmap = (PLAN / "DEVELOPMENT_ROADMAP.md").read_text()
    gates = {}
    for gate, line in re.findall(r"^- (M\d) · (V2-.*)$", roadmap, re.M):
        for ident in re.findall(REQ, line):
            require(ident not in gates, "repeated allocation " + ident)
            gates[ident] = gate
    require(len(gates) == 83, "reconcile allocation")
    for ident, (_, _, lead, _) in spec.items():
        if ident not in gates:
            gates[ident] = lead.split(" · ")[1] if ident <= "V2-041" else "Retired"
    return spec, links, gates


def finding_index(text):
    technical = r"(?:ARCH|FEAT|DSP|UX|CODE|QA)-\d{2}"
    trace = (PLAN / "REQUIREMENTS_TRACEABILITY.md").read_text()
    index = rows(text, r"UF-\d{3}")
    expected = {k: v[0] for k, v in rows(trace, technical).items()}
    require(len(expected) == 69 and index.keys() == rows(trace, r"UF-\d{3}").keys(), "finding inventory")
    expected.update({k: v[1] for k, v in rows(trace, r"HE-\d{3}").items()})
    expected.update(N1="UF-040", N2="UF-041")
    actual = [(name, uf) for uf, (cell,) in index.items()
              for name in re.findall(technical + r"|HE-\d{3}|N[12]", cell)]
    require(sorted(actual) == sorted(expected.items()), "audit to finding mismatch")


def baseline(name):
    """Read the immutable #42 inputs independently of the working files."""
    return subprocess.check_output(["git", "--no-replace-objects", "cat-file", "blob",
                                    BASELINE + ":" + name], cwd=ROOT)


def coverage_plan():
    # Freeze #42's routes, assertion sources and human prompts with the review deltas.
    original = rows(baseline("docs/engineering/TEST_COVERAGE_MATRIX.md").decode(), REQ)
    plan = {key: columns[3:6] for key, columns in original.items()}
    plan["V2-025"][1] = "Partial NG"
    plan["V2-F-10"][0] = "Bridge Device UI Time"
    for key in ("V2-P-03", "V2-A-04", "V2-T-04"):
        plan[key][2] = "Yes"
    return plan


def coverage(text):
    finding_index(text)
    spec, links, gates = authorities()
    matrix = rows(text, REQ)
    require(matrix.keys() == spec.keys(), f"requirement delta {matrix.keys() ^ spec.keys()}")
    plan = coverage_plan()
    require(plan.keys() == spec.keys(), "review coverage plan against changed requirements")
    counts = Counter()
    for ident, row in matrix.items():
        status, gate, sources, routes, current, judgment, trial = row
        require(status == spec[ident][0] and gate == gates[ident], "scope or gate " + ident)
        require(sources == (", ".join(sorted(links[ident])) or "—"), "trace " + ident)
        expected_routes, evidence, human = plan[ident]
        require(sorted(routes.split()) == sorted(expected_routes.split()) and set(routes.split()) <= ROUTES,
                "route " + ident)
        require(judgment == human, "human judgment " + ident)
        require(len(trial) >= 20, "missing trial " + ident)
        if status.startswith("Superseded"):
            require(current == "Retired", "retirement " + ident)
        elif gate not in {"M0", "M1", "M2", "M3", "M4", "M6"}:
            require(current == "Deferred", "deferral " + ident)
        else:
            require(current == "Gap" or re.fullmatch(r"Partial [BNGDIWR]+", current), "allocation " + ident)
        require(current == evidence, "assertion sources " + ident)
        counts[current.split()[0]] += 1
    return counts


def references(path):
    text = path.read_text()
    require(text.count("```") % 2 == 0, "fences " + str(path))
    links = re.findall(r"\]\(([^)]+)\)", text)
    for link in links:
        if link.startswith("https://"):
            prefix = "https://github.com/ararhenriques/Chord-Lover/blob/"
            require(link.startswith(prefix), "unrecognized link " + link)
            ref, name = link[len(prefix):].split("/", 1)
            require(ref in {INFRA, ROLES, REVIEW}, "unrecognized pin " + ref)
            subprocess.run(["git", "--no-replace-objects", "cat-file", "-e", ref + ":" + name],
                           cwd=ROOT, check=True)
        else:
            target = (path.parent / link).resolve()
            require(ROOT in target.parents and target.is_file(), "broken link " + link)
    return len(links)


def workflow(path):
    require(path.name in {"native.yml", "audit.yml"}, "unknown template")
    raw = path.read_bytes()
    # No unreviewed overrides, duplicate keys, shell substitutions or new steps.
    expected = baseline("tools/phase10/workflows/" + path.name)
    require(raw == expected, "template differs from reviewed payload " + path.name)
    document = yaml.safe_load(raw)
    require(set(document["on"]) == {"workflow_dispatch"} and document["permissions"] == {}, "trigger/access")
    job, = document["jobs"].values()
    require(job.get("permissions", document["permissions"]) == {} and job["runs-on"] == "ubuntu-24.04",
            "job access or runner")
    require(job["if"] == "${{ false }}" and not job.get("continue-on-error"), "inactive guard or failure policy")
    if path.stem == "native":
        require(job["strategy"]["fail-fast"] is False, "fail-fast")
        require(job["strategy"]["matrix"]["lane"] == ["Debug", "Release", "ASan", "TSan"], "native matrix")
    for step in job["steps"]:
        require(step["shell"] == "bash" and "uses" not in step and not step.get("continue-on-error"),
                "unexpected step")
        subprocess.run(["bash", "-n"], input=step["run"], text=True, check=True)


if __name__ == "__main__":
    matrix = (DOC / "TEST_COVERAGE_MATRIX.md").read_text()
    print("92 requirements, 27 OD, 42 UF, 28 HE", dict(coverage(matrix)))
    print("References", sum(references(DOC / (name + ".md")) for name in FILES))
    require({p.name for p in (HERE / "workflows").iterdir()} == {"native.yml", "audit.yml"}, "templates")
    require(not (ROOT / ".github/workflows").exists(), "unexpected workflow discovery directory")
    for name in ("native", "audit"):
        workflow(HERE / "workflows" / (name + ".yml"))
    for name in ("run-linux", "replay-proposals"):
        subprocess.run(["bash", "-n", HERE / (name + ".sh")], check=True)
    print("Inactive workflow settings, exact payloads and shell syntax checked. Run actionlint separately.")
