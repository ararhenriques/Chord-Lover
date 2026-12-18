"""Demonstrate both A32-01 false passes on disposable copies. Invoked by replay-proposals.sh."""
from importlib.util import module_from_spec, spec_from_file_location
from pathlib import Path
import sys
from unittest.mock import patch


def helper(root, name):
    spec = spec_from_file_location(name, root / "scripts/test_infrastructure_contracts.py")
    module = module_from_spec(spec)
    spec.loader.exec_module(module)
    return module


def compare(directory, *inputs):
    old = helper(directory / "original", "original")
    new = helper(directory / "a32", "proposal")
    if inputs:
        path, new.ORIGINAL_HEX = inputs
        new.RECORD = Path(path)
    verify = new.transfer
    demonstrated = set()

    def challenge(task, store, anchors, approval, **trusted):
        for check in task["checks"]:
            key = check["id"]
            if (key in ("smoke", "recordings") and check["status"] == "passed"
                    and new.read(store[check["evidenceRefs"][0]])["result"] == "pass"):
                observations = old.transfer(task, store, anchors, approval)
                if (check["runIds"][0], key) not in observations:
                    raise AssertionError("baseline did not reproduce")
                try:
                    verify(task, store, anchors, approval, **trusted)
                except ValueError as error:
                    barrier = "frozen checklist" if check["mandatory"] else "original observation"
                    if str(error) != barrier:
                        raise AssertionError("unexpected refusal") from error
                    print(key, "accepted by original, rejected by", barrier)
                    demonstrated.add((key, check["mandatory"]))
                    raise
                raise AssertionError("proposal accepted a promoted skip")
        return verify(task, store, anchors, approval, **trusted)

    with patch.object(new, "transfer", challenge):
        new.Contracts().test_suite()
    if demonstrated != {(key, flag) for key in ("smoke", "recordings") for flag in (False, True)}:
        raise AssertionError("missing paired substitution")


if __name__ == "__main__":
    compare(Path(sys.argv[1]), *sys.argv[2:])
