#!/usr/bin/env python3
# SPDX-License-Identifier: Apache-2.0
"""Tests that a quarantined probe is discarded and asked again under a new name, never edited in place, run by `make check`.

ADR-0059 and ADR-0075: the oracle refuses a golden for an id conformance/quarantine.txt lists, so a
probe repaired in place stops the area's oracle run. The texts that tell the probe author so are
held to the rule here: the probe author's definition, every prompt the workflows give the probe
author (each workflow is run under node with stand-ins for agent(), parallel(), phase() and
workflow(), as test_oracle_goldens.py does), and the refusal of a golden that the oracle daemon
passes on from oracle/OracleHost/run.py, both where the daemon writes a golden (write_golden) and
where a run on the Mac agrees for a listed probe. The daemon's quarantine line of a holdout probe
goes to the holdout's own list and never to conformance/quarantine.txt.
"""
import importlib.machinery
import importlib.util
import json
import os
import re
import subprocess
import sys
import tempfile
import unittest

sys.dont_write_bytecode = True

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

# Runs one workflow script with stand-ins and prints {prompts, result} as one JSON line: the prompt of
# every probe author it starts. The first implementer reports a probe finding, so fix.js reaches its
# probe author; area.js starts its own before the oracle step.
DRIVER = r"""
const fs = require('fs')
const [path, argsText] = process.argv.slice(2)
const source = fs.readFileSync(path, 'utf8').replace(/^export const meta\b/m, 'const meta')
const body = new (Object.getPrototypeOf(async function () {}).constructor)('args', 'agent', 'parallel', 'phase', 'workflow', 'shell', 'log', source)
const prompts = []
let implementers = 0
async function agent(prompt, opts) {
  const type = (opts && opts.agentType) || 'default'
  if (type === 'nashi-runner') {
    const command = (prompt.match(/^RUN: (.*)$/m) || [])[1]
    if (command.startsWith('harness/preland-lints ')) {
      const json = '{"status":"passed","output":"lints.out"}'
      return { exit: 0, json, output: json, tail: json }
    }
    if (command.startsWith('harness/land')) return { exit: 0, json: '{"status":"merged","commit":"abc"}', tail: '' }
    return { exit: 0, json: '', tail: '' }
  }
  if (type === 'nashi-probe-author') { prompts.push(prompt); return { summary: 's', areas: ['Foundation/NSSet'] } }
  if (type === 'nashi-implementer') return { summary: 's', probeFindings: ++implementers === 1 ? ['a probe is wrong'] : [] }
  if (type === 'nashi-reviewer') return { findings: [] }
  return 'done'
}
// A command step of a flow: the stand-in answers it as the branch of agent() above does.
const shell = ({ dir, command }) => agent(`RUN: ${command}\nDIR: ${dir}`, { agentType: 'nashi-runner' })
const parallel = thunks => Promise.all(thunks.map(t => t()))
const workflow = async () => ({ status: 'landed' })
body(JSON.parse(argsText), agent, parallel, () => {}, workflow, shell, () => {})
  .then(result => console.log(JSON.stringify({ prompts, result })))
  .catch(error => { console.error(String(error && error.stack || error)); process.exit(3) })
"""

ARGS = {"id": "Foundation/NSSet", "kind": "fix", "goal": "g", "milestone": 4}
PROBE = "Foundation/NSSet/w1_count"


def run_workflow(name):
    with tempfile.TemporaryDirectory() as tmp:
        driver = os.path.join(tmp, "driver.js")
        with open(driver, "w") as f:
            f.write(DRIVER)
        ran = subprocess.run(["node", driver, os.path.join(WORKFLOWS, name), json.dumps(ARGS)],
                             capture_output=True, text=True, timeout=60)
    if ran.returncode != 0:
        raise AssertionError("node could not run %s (exit %d): %s" % (name, ran.returncode, ran.stderr[-2000:]))
    return json.loads(ran.stdout.strip().splitlines()[-1])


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
        ran = subprocess.run([os.path.join(ROOT, "tools", "conform"), "--help"], capture_output=True, text=True, timeout=60)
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
        for name in ("area.js", "fix.js"):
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
        for name, expected in (("area.js", 1), ("fix.js", 1)):
            with open(os.path.join(WORKFLOWS, name)) as f:
                calls = len(re.findall(r"'nashi-probe-author'", f.read()))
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
