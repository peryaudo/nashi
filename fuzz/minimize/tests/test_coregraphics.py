#!/usr/bin/env python3
# SPDX-License-Identifier: Apache-2.0
"""A difference planted in a CoreGraphics path sequence is found and minimized, against stand-ins
for `tools/conform --fuzz` and `harness/oracle-request`. The real generator, that a seed gives the
same case twice, and that a changed path record differs are checked by
`tools/conform --fuzz CoreGraphics --check` (fuzz/CoreGraphics/check.py)."""
import json
import os
import sys
import unittest

sys.dont_write_bytecode = True
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
sys.path.insert(0, os.path.dirname(HERE))
import fuzzlib  # noqa: E402
import test_fuzz  # noqa: E402

# Records the operation names of a case. The planted defect: on Linux, a query after an arc
# records one entry more.
CONFORM = r'''#!/usr/bin/env python3
import json, sys
args = sys.argv[1:]
module, output = args[args.index("--fuzz") + 1], args[args.index("--output") + 1]
cases = json.load(open(args[args.index("--input") + 1]))["cases"]
outcomes = {}
for case in cases:
    names = [op["op"] for op in case["ops"]]
    planted = "pathArc" in names and "pathQuery" in names[names.index("pathArc"):]
    outcomes[case["id"]] = {"status": "ok", "record": {"kind": "value", "value": names + (["planted"] if planted else [])}}
with open(output, "w") as f:
    json.dump({"fuzz": 1, "module": module, "source_sha256": "a" * 64, "batch": {"fuzz": 1, "module": module, "cases": cases}, "cases": outcomes}, f)
'''


def path(name, *values):
    return {"op": name, "values": [str(value) for value in values]}


ARC = path("pathArc", 0, 0, 5, 0, 1, 0, 1, 0, 0, 1, 0, 0)
QUERY = path("pathQuery", *range(12))
SEQUENCE = [path("pathMove", 1, 2, 1, 0, 0, 1, 0, 0), path("pathClose"), ARC, path("pathClose"),
            path("pathLine", 3, 4, 1, 0, 0, 1, 0, 0), QUERY, path("pathTransform", 1, 0, 0, 1, 2, 3)]


class PlantedPathDifference(test_fuzz.SidesCase):
    def setUp(self):
        super().setUp()
        for relative, text in (("tools/conform", CONFORM), ("harness/oracle-request", test_fuzz.ORACLE)):
            target = os.path.join(self.root, relative)
            os.makedirs(os.path.dirname(target), exist_ok=True)
            with open(target, "w") as f:
                f.write(text)
            os.chmod(target, 0o755)

    def test_it_is_found_and_minimized_to_the_operations_that_make_it(self):
        sides = fuzzlib.Sides(self.root, "CoreGraphics", self.work)
        cases = [{"id": "s1", "ops": SEQUENCE}, {"id": "s2", "ops": [op for op in SEQUENCE if op is not ARC]}]
        findings = sides.both("found", cases=cases)
        self.assertEqual([finding["result"] for finding in findings], ["diff", "same"])
        diff = os.path.join(self.root, "s1.json")
        with open(diff, "w") as f:
            json.dump({"fuzz": 1, "module": "CoreGraphics", "case": cases[0], "differences": findings[0]["differences"]}, f)
        status, out, err = test_fuzz.FuzzRun.command(self, fuzzlib.main_minimize,
                                                       ["--module", "CoreGraphics", "--work", self.work, diff], self.root)
        self.assertEqual(status, 0, err)
        written = "conformance/regressions/CoreGraphics/s1.json"
        self.assertEqual(json.loads(out), {"module": "CoreGraphics", "regressions": [written], "not_differing": []})
        with open(os.path.join(self.root, written)) as f:
            regression = json.load(f)
        self.assertEqual(regression["case"], {"id": "s1", "ops": [ARC, QUERY]})
        self.assertEqual(regression["expected"]["value"], ["pathArc", "pathQuery"])


if __name__ == "__main__":
    unittest.main()
