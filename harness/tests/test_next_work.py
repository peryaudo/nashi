#!/usr/bin/env python3
# SPDX-License-Identifier: Apache-2.0
"""Tests of the flag baseline in tools/next-work (PROMPT_AMENDMENTS.md item 24), run by `make check`
through test_merge_request.py.

tools/next-work reads the files of the repository it lies in, so each test copies the real script
into a throwaway tree with its own BACKLOG.md and runs it there."""
import json
import os
import shutil
import subprocess
import sys
import tempfile
import unittest

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
SCRIPT = os.path.join(ROOT, "tools", "next-work")


class NextWorkBaselineTest(unittest.TestCase):
    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory()
        self.addCleanup(self.tmp.cleanup)
        self.root = self.tmp.name
        os.makedirs(os.path.join(self.root, "tools"))
        os.makedirs(os.path.join(self.root, "harness"))
        shutil.copy(SCRIPT, os.path.join(self.root, "tools", "next-work"))
        shutil.copy(os.path.join(ROOT, "harness", "critical-paths.txt"), os.path.join(self.root, "harness", "critical-paths.txt"))
        self.write("harness/concurrency.json", json.dumps({"agents": 8, "shards": 1}))
        self.write("PROGRESS.md", "# Progress\n\nCurrent milestone: M1\n")

    def write(self, name, text):
        with open(os.path.join(self.root, name), "w") as f:
            f.write(text)

    def listed(self, *lines):
        self.write("BACKLOG.md", "# Backlog\n\n## M1\n\n" + "".join(line + "\n" for line in lines))
        proc = subprocess.run([sys.executable, "-B", os.path.join(self.root, "tools", "next-work"), "--limit", "50"],
                              capture_output=True, text=True)
        self.assertEqual(proc.returncode, 0, proc.stderr)
        return json.loads(proc.stdout)

    def test_an_area_line_with_the_flag_is_returned_as_a_baseline_area(self):
        out = self.listed("- [ ] area Foundation/IndexSet baseline -- value type of the toolchain's Foundation")
        self.assertEqual(out["problems"], [])
        (item,) = out["items"]
        self.assertIs(item["baseline"], True)
        self.assertEqual((item["kind"], item["id"], item["module"], item["workflow"], item["reviewers"]),
                         ("area", "Foundation/IndexSet", "Foundation", "area-loop", 1))
        self.assertEqual(item["description"], "value type of the toolchain's Foundation")

    def test_every_item_says_whether_it_is_a_baseline_area(self):
        out = self.listed("- [ ] area Foundation/IndexSet trial baseline critical -- a",
                          "- [ ] area UIKit/UIStackView -- b",
                          "- [ ] area Foundation/URLComponents trial -- c",
                          "- [ ] task M1/x paths=tools/x -- d",
                          "- [ ] area Foundation/Measurement baseline")
        self.assertEqual(out["problems"], [])
        self.assertEqual([(i["id"], i["baseline"]) for i in out["items"]],
                         [("Foundation/IndexSet", True), ("UIKit/UIStackView", False), ("Foundation/URLComponents", False),
                          ("M1/x", False), ("Foundation/Measurement", True)])
        first = out["items"][0]
        self.assertEqual((first["trial"], first["critical"]), (True, True), "the flag stands beside the others")

    def test_only_the_flag_itself_makes_a_baseline_area(self):
        out = self.listed("- [ ] area Foundation/IndexSet -- baseline of the toolchain, not flagged",
                          "- [ ] area Foundation/Baseline -- an area of that name",
                          "- [ ] area Foundation/Data baselines -- another word",
                          "- [ ] area Foundation/URL paths=Sources/baseline/** -- a path of that name",
                          "- [ ] area Foundation/Date Baseline -- another letter case")
        self.assertEqual([i["baseline"] for i in out["items"]], [False] * 5)

    def test_the_flag_on_another_kind_is_reported_and_the_item_is_not_returned(self):
        out = self.listed("- [ ] task M1/x paths=tools/x baseline -- d",
                          "- [ ] burndown M1/y baseline -- e",
                          "- [ ] area Foundation/IndexSet baseline -- a")
        self.assertEqual([i["id"] for i in out["items"]], ["Foundation/IndexSet"])
        self.assertEqual(out["problems"], ["BACKLOG.md line 5: the flag baseline belongs to an area, not to kind 'task'",
                                           "BACKLOG.md line 6: the flag baseline belongs to an area, not to kind 'burndown'"])

    def test_a_ticked_baseline_area_is_not_returned(self):
        out = self.listed("- [x] area Foundation/IndexSet baseline -- a", "- [ ] area Foundation/Measurement baseline -- b")
        self.assertEqual([(i["id"], i["baseline"]) for i in out["items"]], [("Foundation/Measurement", True)])

    def test_recording_an_outcome_keeps_the_flag_on_the_line(self):
        self.listed("- [ ] area Foundation/IndexSet baseline -- a", "- [ ] area Foundation/Measurement baseline -- b")
        proc = subprocess.run([sys.executable, "-B", os.path.join(self.root, "tools", "next-work"), "--record", "Foundation/IndexSet", "fail"],
                              capture_output=True, text=True)
        self.assertEqual(proc.returncode, 0, proc.stderr)
        with open(os.path.join(self.root, "BACKLOG.md")) as f:
            self.assertIn("- [ ] area Foundation/IndexSet baseline -- a\n", f.read())
        proc = subprocess.run([sys.executable, "-B", os.path.join(self.root, "tools", "next-work"), "--limit", "50"], capture_output=True, text=True)
        items = json.loads(proc.stdout)["items"]
        self.assertEqual([(i["id"], i["baseline"], i["fails"]) for i in items],
                         [("Foundation/IndexSet", True, 1), ("Foundation/Measurement", True, 0)])


if __name__ == "__main__":
    unittest.main()
