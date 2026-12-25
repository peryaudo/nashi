#!/usr/bin/env python3
# SPDX-License-Identifier: Apache-2.0
"""Tests that a quarantined probe is discarded and asked again under a new name, never edited in place, run by `make check`.

ADR-0059 and ADR-0075: the oracle refuses a golden for an id conformance/quarantine.txt lists, so a
probe repaired in place stops the area's oracle run. The texts that tell the probe author so are
held to the rule here: the probe author's definition, every prompt the workflows give the probe
author (each workflow runs in Python with stand-ins for agent(), parallel(), phase() and
workflow(), as test_oracle_goldens.py does), and the refusal of a golden that the oracle daemon
passes on from oracle/OracleHost/run.py, both where the daemon writes a golden (write_golden) and
where a run on the Mac agrees for a listed probe. The daemon's quarantine line of a holdout probe
goes to the holdout's own list and never to conformance/quarantine.txt.
"""
import importlib.machinery
import importlib.util
import ast
import os
import subprocess
import sys
import tempfile
import unittest

from flow_steps import Steps
from test_role_handoffs import OverfitSteps

sys.path.append(os.path.dirname(os.path.dirname(os.path.realpath(__file__))))
from hang_limit import HANG_LIMIT

HARNESS = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
ROOT = os.path.dirname(HARNESS)
WORKFLOWS = os.path.join(ROOT, "harness", "flows")
PROBE_AUTHOR = os.path.join(ROOT, ".claude", "agents", "nashi-probe-author.md")
RUN_PY = os.path.join(ROOT, "oracle", "OracleHost", "run.py")
DECISIONS = os.path.join(ROOT, "DECISIONS.md")

DISCARD = "tools/conform --discard"
# The parts every text must hold: what is listed, what is never done, the tool, the way on, the ADRs.
PARTS = ("quarantine", "never edited in place", DISCARD, "under a new name", "ADR-0059", "ADR-0075")

EXCEPTION = ("crashed or timed out, repair it in place or discard it", "last cached answer for the current source was a crash or timeout",
             "no request for the probe or its area is outstanding", "neither set has ever held a golden or a passing line for the id",
             "history of the branch and main", "Repair in place a probe that did not build", "ADR-0108", "ADR-0109")

class QuarantineSteps(Steps):
    def follow(self, name, args):
        return {"status": "landed"}


ARGS = {"id": "Foundation/NSSet", "kind": "fix", "goal": "g", "milestone": 4}
PROBE = "Foundation/NSSet/w1_count"


def run_workflow(name):
    out = QuarantineSteps(os.path.join(WORKFLOWS, name)).run(ARGS)
    if name == "fix.py":
        # The call for an overfit landing is on a path of its own.
        overfit = OverfitSteps([["Foundation/Demo/added"]]).run(dict(ARGS, id="Foundation/Demo"))
        assert overfit["result"]["status"] == "landed", overfit["result"]
        authors = [e for e in overfit["events"] if e["type"] == "nashi-probe-author"]
        assert len(authors) == 1 and "failed the overfit rule" in authors[0]["prompt"], authors
        out["events"] += authors
    out["prompts"] = [e["prompt"] for e in out["events"] if e["type"] == "nashi-probe-author"]
    return out


def load_run():
    spec = importlib.util.spec_from_file_location("nashi_oracle_run_repair_test", RUN_PY)
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    return module


def load_daemon():
    loader = importlib.machinery.SourceFileLoader("nashi_oracle_daemon_repair_test", os.path.join(HARNESS, "oracle-daemon"))
    spec = importlib.util.spec_from_loader(loader.name, loader)
    module = importlib.util.module_from_spec(spec)
    loader.exec_module(module)
    return module


class QuarantineListsTest(unittest.TestCase):
    """PROMPT.md §7.4: every role reads conformance/quarantine.txt, so no holdout id is written there."""

    def test_the_daemon_writes_each_line_to_the_list_of_the_probes_set(self):
        daemon, run = load_daemon(), load_run()
        with tempfile.TemporaryDirectory() as out:
            os.makedirs(os.path.join(out, "conformance"))
            probes = [daemon.Probe("Foundation/NSSet/w1_open", False, "a" * 64), daemon.Probe("Foundation/NSSet/w2_apart", True, "b" * 64)]
            for probe in probes:
                probe.status = "quarantined"
            self.assertIsNone(daemon.quarantine_into(run, out, probes, {"holdout": True}))
            self.assertEqual([probe.status for probe in probes], ["quarantined", "quarantined"])
            for probe, parts in zip(probes, (("quarantine.txt",), ("goldens", "_holdout", "quarantine.txt"))):
                with open(os.path.join(out, "conformance", *parts)) as f:
                    self.assertEqual(f.read(), "%s %s\n" % (probe.id, run.QUARANTINE_NOTE))


class QuarantinedProbeRepairTest(unittest.TestCase):
    def assert_rule(self, text, where):
        for part in PARTS:
            self.assertIn(part, text, "%s does not say %r" % (where, part))

    def test_the_adrs_it_cites_exist(self):
        with open(DECISIONS) as f:
            headings = [line for line in f if line.startswith("## ADR-")]
        for adr in ("ADR-0059", "ADR-0075", "ADR-0108", "ADR-0109"):
            self.assertEqual(len([h for h in headings if h.startswith("## %s " % adr)]), 1, adr)

    def test_the_discard_command_exists(self):
        ran = subprocess.run([os.path.join(ROOT, "tools", "conform"), "--help"], capture_output=True, text=True, timeout=HANG_LIMIT)
        self.assertEqual(ran.returncode, 0, ran.stderr[-2000:])
        self.assertRegex(ran.stdout, r"(^|\s)--discard PROBE\b")

    def test_the_probe_author_definition_holds_the_rule_in_one_paragraph(self):
        with open(PROBE_AUTHOR) as f:
            paragraphs = f.read().split("\n\n")
        holding = [p for p in paragraphs if all(part in p for part in PARTS)]
        self.assertEqual(len(holding), 1, "nashi-probe-author.md needs one paragraph with %r" % (PARTS,))
        self.assertIn("%s <Module>/<Area>/<name>" % DISCARD, holding[0])
        self.assertEqual(sum(all(part in paragraph for part in EXCEPTION) for paragraph in paragraphs), 1)

    def test_every_probe_author_prompt_of_the_workflows_holds_the_rule(self):
        for name in ("area.py", "fix.py"):
            with self.subTest(workflow=name):
                out = run_workflow(name)
                self.assertEqual(out["result"]["status"], "landed", out["result"])
                self.assertGreaterEqual(len(out["prompts"]), 1, "%s started no probe author" % name)
                for prompt in out["prompts"]:
                    self.assert_rule(prompt, "a probe author prompt of %s" % name)
                    for part in EXCEPTION:
                        self.assertIn(part, prompt)
                    self.assertIn("%s <Module>/<Area>/<name>" % DISCARD, prompt)

    def test_every_probe_author_call_of_the_workflows_is_driven(self):
        # A probe author started on a path the driver does not reach would escape the test above.
        for name, expected in (("area.py", 1), ("fix.py", 2)):
            with open(os.path.join(WORKFLOWS, name)) as f:
                calls = sum(isinstance(expr, ast.Constant) and expr.value == "nashi-probe-author"
                            for expr in ast.walk(ast.parse(f.read())))
            self.assertEqual(calls, expected, "%s: %d probe author calls; drive each in this test" % (name, calls))

    def test_the_refused_golden_of_a_quarantined_probe_says_discard_and_a_new_name(self):
        run = load_run()
        with tempfile.TemporaryDirectory() as out:
            os.makedirs(os.path.join(out, "conformance"))
            listing = os.path.join(out, "conformance", "quarantine.txt")
            with open(listing, "w") as f:
                f.write("%s %s\n" % (PROBE, run.QUARANTINE_NOTE))
            for held in (False, True):
                with self.subTest(holdout=held):
                    with self.assertRaises(ValueError) as caught:
                        run.write_golden(out, run.Probe(PROBE, held, b"repaired source"), b"{}\n")
                    message = str(caught.exception)
                    self.assert_rule(message, "the refusal")
                    self.assertIn("%s %s," % (DISCARD, PROBE), message)
                    self.assertEqual(sorted(os.listdir(os.path.join(out, "conformance"))), ["quarantine.txt"])

    def test_the_refusal_of_a_run_that_agrees_for_a_listed_probe_uses_the_same_text(self):
        run = load_run()
        self.assert_rule(run.REPAIR_UNDER_NEW_NAME % PROBE, "REPAIR_UNDER_NEW_NAME")
        with open(RUN_PY) as f:
            source = f.read()
        # write_golden's refusal and the agreed-and-listed outcome of a run on the Mac.
        self.assertEqual(source.count("REPAIR_UNDER_NEW_NAME % probe.id"), 2)


if __name__ == "__main__":
    unittest.main()
