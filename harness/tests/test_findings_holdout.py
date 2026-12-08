#!/usr/bin/env python3
# SPDX-License-Identifier: Apache-2.0
"""Tests that no review finding naming a holdout probe reaches the implementer, run by `make check` (§7.4).

fix.js and area.js are run under node with stand-ins for agent(), parallel(), phase() and
workflow() (which runs the named workflow of the same directory). The reviewer's stand-in returns
the scenario's findings; the runner's stand-in runs harness/findings-holdout for real, as the
runner runs it (in DIR, through bash), in a scratch root whose item worktree has a holdout probe.
Every prompt an implementer gets is checked for that probe's name. harness/findings-holdout itself
is run on scratch worktrees, where a holdout file shares its name with a public probe.
"""
import json
import os
import shutil
import subprocess
import tempfile
import unittest

HARNESS = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
ROOT = os.path.dirname(HARNESS)
WORKFLOWS = os.path.join(ROOT, ".claude", "workflows")
SCRIPT = os.path.join(HARNESS, "findings-holdout")
SECRET = "zq_hidden_probe_7"
HOLDOUT_PROBE = "conformance/holdout/Foundation/NSSet/%s.swift" % SECRET
TWIN = "p_twin_count"

DRIVER = r"""
const fs = require('fs')
const path = require('path')
const { spawnSync } = require('child_process')
const [file, scenarioText, argsText] = process.argv.slice(2)
const scenario = JSON.parse(scenarioText)
const events = []
let reviews = 0
async function agent(prompt, opts) {
  const type = (opts && opts.agentType) || 'default'
  if (type === 'nashi-runner') {
    const command = (prompt.match(/^RUN: (.*)$/m) || [])[1]
    const dir = (prompt.match(/^DIR: (.*)$/m) || [])[1]
    events.push({ type, command, dir })
    if (command.includes('harness/findings-holdout')) {
      const ran = spawnSync('bash', ['-c', 'cd "$0" && ' + command, path.join(scenario.root, dir)], { encoding: 'utf8' })
      const lines = (ran.stdout + ran.stderr).trim().split('\n')
      const json = [...ran.stdout.trim().split('\n')].reverse().find(l => l.startsWith('{')) || ''
      return { exit: ran.status, json, tail: lines.slice(-20).join('\n') }
    }
    if (command.startsWith('harness/oracle-request')) return { exit: 0, tail: 'oracle' }
    if (command.startsWith('harness/land')) return { exit: 0, json: '{"status":"merged","commit":"abc"}', tail: '' }
    return { exit: 0, json: '', tail: '' }
  }
  events.push({ type, prompt })
  if (type === 'nashi-reviewer') return { findings: ++reviews === 1 ? scenario.findings : [] }
  if (type === 'nashi-probe-author') return { summary: 's', areas: [] }
  if (type === 'nashi-implementer') return { summary: 's', probeFindings: [] }
  return 'done'
}
function load(file) {
  const source = fs.readFileSync(file, 'utf8').replace(/^export const meta\b/m, 'const meta')
  return new (Object.getPrototypeOf(async function () {}).constructor)('args', 'agent', 'parallel', 'phase', 'workflow', 'log', source)
}
const parallel = thunks => Promise.all(thunks.map(t => t()))
const workflow = (name, args) => { events.push({ type: 'workflow', name }); return load(path.join(path.dirname(file), name + '.js'))(args, agent, parallel, () => {}, workflow, () => {}) }
load(file)(JSON.parse(argsText), agent, parallel, () => {}, workflow, () => {})
  .then(result => console.log(JSON.stringify({ events, result })))
  .catch(error => { console.error(String(error && error.stack || error)); process.exit(3) })
"""

FINDINGS = [
    {"file": "Sources/Foundation/NSSet.swift", "line": 3, "problem": "fails the holdout probe %s" % SECRET, "mustFix": True, "where": "code"},
    {"file": "Sources/Foundation/NSSet.swift", "line": 9, "problem": "count is off by one", "mustFix": True, "where": "code"},
    {"file": HOLDOUT_PROBE, "line": 1, "problem": "expects the wrong count", "mustFix": True, "where": "other"},
    {"file": "Sources/Foundation/NSSet.swift", "line": 12, "problem": "see %s" % SECRET.upper(), "mustFix": True, "where": "code"},
    {"file": "Sources/Foundation/NSSet.swift", "line": 20, "problem": "a public probe is missing", "mustFix": True, "where": "probe"},
]
CLEAN = "count is off by one"
FIX_ARGS = {"id": "Foundation/NSSet", "kind": "fix", "goal": "g", "milestone": 4}
AREA_ARGS = {"id": "Foundation/NSSet", "kind": "area", "goal": "g", "milestone": 4}


def git(where, *argv):
    return subprocess.run(["git", "-C", where, *argv], check=True, capture_output=True, text=True).stdout


def write(path, text):
    os.makedirs(os.path.dirname(path), exist_ok=True)
    with open(path, "w") as f:
        f.write(text)


def fnv1a(data):
    h = 0x811C9DC5
    for byte in data:
        h = ((h ^ byte) * 0x01000193) & 0xFFFFFFFF
    return "%08x" % h


def encode(findings):
    """As fix.js encodes: encodeURIComponent with !'()* escaped too."""
    from urllib.parse import quote
    return quote(json.dumps(findings), safe="-_.~")


class Scratch(unittest.TestCase):
    """A scratch root with harness/findings-holdout and the item worktree .worktrees/Foundation_NSSet."""

    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory()
        self.addCleanup(self.tmp.cleanup)
        self.root = os.path.realpath(self.tmp.name)
        os.makedirs(os.path.join(self.root, "harness"))
        shutil.copy2(SCRIPT, os.path.join(self.root, "harness", "findings-holdout"))
        self.wt = os.path.join(self.root, ".worktrees", "Foundation_NSSet")
        os.makedirs(self.wt)
        git(self.wt, "init", "-q", "-b", "item/Foundation_NSSet")
        write(os.path.join(self.wt, HOLDOUT_PROBE), "// probe\n")
        write(os.path.join(self.wt, "conformance/holdout/Foundation/NSSet/README.md"), "notes\n")
        write(os.path.join(self.wt, "conformance/probes/Foundation/NSSet/public_one.swift"), "// probe\n")
        write(os.path.join(self.wt, "conformance/holdout/Foundation/NSSet/%s.swift" % TWIN), "// probe\n")
        write(os.path.join(self.wt, "conformance/probes/Foundation/NSArray/%s.swift" % TWIN.upper()), "// probe\n")

    def check(self, findings, cwd=None, checksum=None):
        encoded = encode(findings)
        return subprocess.run([SCRIPT, checksum or fnv1a(encoded.encode()), encoded], cwd=cwd or self.wt,
                              capture_output=True, text=True, timeout=60)

    def run_workflow(self, path, args, findings=FINDINGS):
        driver = os.path.join(self.root, "driver.js")
        write(driver, DRIVER)
        ran = subprocess.run(["node", driver, path, json.dumps({"root": self.root, "findings": findings}), json.dumps(args)],
                             capture_output=True, text=True, timeout=60)
        if ran.returncode != 0:
            raise AssertionError("node could not run %s (exit %d): %s" % (path, ran.returncode, ran.stderr[-2000:]))
        return json.loads(ran.stdout.strip().splitlines()[-1])


def prompts(out, type):
    return [e["prompt"] for e in out["events"] if e["type"] == type]


class WorkflowsKeepHoldoutNamesFromTheImplementerTest(Scratch):
    def cases(self):
        return [(os.path.join(WORKFLOWS, "fix.js"), FIX_ARGS), (os.path.join(WORKFLOWS, "area.js"), AREA_ARGS)]

    def assert_no_leak(self, out):
        implementers = prompts(out, "nashi-implementer")
        self.assertGreaterEqual(len(implementers), 1)
        for prompt in implementers:
            self.assertNotIn(SECRET.lower(), prompt.lower())
            self.assertNotIn("conformance/holdout", prompt)

    def test_a_finding_naming_a_holdout_probe_goes_to_the_probe_author_alone(self):
        for path, args in self.cases():
            with self.subTest(workflow=os.path.basename(path)):
                out = self.run_workflow(path, args)
                self.assertEqual(out["result"]["status"], "landed", out["result"])
                self.assert_no_leak(out)
                self.assertTrue(any(CLEAN in p for p in prompts(out, "nashi-implementer")))
                authors = [p for p in prompts(out, "nashi-probe-author") if "Answer these findings" in p]
                self.assertEqual(len(authors), 1)
                handed = json.loads(authors[0].split("\n")[1])
                self.assertEqual(handed, [FINDINGS[0], FINDINGS[2], FINDINGS[3], FINDINGS[4]])
                checks = [e for e in out["events"] if "findings-holdout" in (e.get("command") or "")]
                self.assertEqual([e["dir"] for e in checks], [".worktrees/Foundation_NSSet"])
                self.assertTrue(checks[0]["command"].startswith("../../harness/findings-holdout "))

    def test_findings_without_a_holdout_name_reach_the_implementer(self):
        clean = [FINDINGS[1], FINDINGS[4]]
        for path, args in self.cases():
            with self.subTest(workflow=os.path.basename(path)):
                out = self.run_workflow(path, args, clean)
                self.assertEqual(out["result"]["status"], "landed")
                review = [p for p in prompts(out, "nashi-implementer") if "must-fix review findings" in p]
                self.assertEqual(len(review), 1)
                self.assertEqual(json.loads(review[0].split("\n")[1]), [FINDINGS[1]])

    def test_a_code_finding_naming_a_public_probe_a_holdout_file_shares_its_name_with_reaches_the_implementer(self):
        twin = {"file": "Sources/Foundation/NSSet.swift", "line": 4, "problem": "fails the public probe %s" % TWIN, "mustFix": True, "where": "code"}
        for path, args in self.cases():
            with self.subTest(workflow=os.path.basename(path)):
                out = self.run_workflow(path, args, [FINDINGS[1], twin])
                self.assertEqual(out["result"]["status"], "landed")
                review = [p for p in prompts(out, "nashi-implementer") if "must-fix review findings" in p]
                self.assertEqual(len(review), 1)
                self.assertEqual(json.loads(review[0].split("\n")[1]), [FINDINGS[1], twin])
                self.assertFalse(any("Answer these findings" in p for p in prompts(out, "nashi-probe-author")))

    def test_a_code_finding_naming_only_the_holdout_directories_reaches_the_implementer(self):
        bare = {"file": "harness/findings-holdout", "line": 30, "mustFix": True, "where": "code",
                "problem": "the walk of conformance/holdout/ and conformance/goldens/_holdout skips a symlink"}
        for path, args in self.cases():
            with self.subTest(workflow=os.path.basename(path)):
                out = self.run_workflow(path, args, [FINDINGS[1], bare])
                self.assertEqual(out["result"]["status"], "landed")
                review = [p for p in prompts(out, "nashi-implementer") if "must-fix review findings" in p]
                self.assertEqual(len(review), 1)
                self.assertEqual(json.loads(review[0].split("\n")[1]), [FINDINGS[1], bare])
                self.assertFalse(any("Answer these findings" in p for p in prompts(out, "nashi-probe-author")))

    def test_a_failed_check_ends_the_run_stuck_before_any_finding_is_handed_on(self):
        shutil.rmtree(os.path.join(self.wt, "conformance", "holdout"))
        for path, args in self.cases():
            with self.subTest(workflow=os.path.basename(path)):
                out = self.run_workflow(path, args)
                self.assertEqual(out["result"]["status"], "stuck")
                self.assertFalse(any("must-fix review findings" in p for p in prompts(out, "nashi-implementer")))
                self.assertFalse(any("Answer these findings" in p for p in prompts(out, "nashi-probe-author")))

    def test_a_workflow_that_hands_every_code_finding_to_the_implementer_is_caught(self):
        path = os.path.join(WORKFLOWS, "fix.js")
        with open(path) as f:
            source = f.read()
        mutated = source.replace("f.where !== 'probe' && !named.includes(i)", "f.where !== 'probe'")
        self.assertNotEqual(mutated, source)
        copy = os.path.join(self.root, "fix.js")
        write(copy, mutated)
        out = self.run_workflow(copy, FIX_ARGS)
        with self.assertRaises(AssertionError):
            self.assert_no_leak(out)


class FindingsHoldoutScriptTest(Scratch):
    def answer(self, ran):
        self.assertEqual(ran.returncode, 0, ran.stderr)
        self.assertEqual(ran.stderr, "")
        return json.loads(ran.stdout)

    def test_the_indexes_of_findings_that_name_a_holdout_probe(self):
        findings = FINDINGS + [
            {"problem": "%sx is not it" % SECRET}, {"problem": "nor is x%s" % SECRET}, {"problem": "public_one fails"},
            {"problem": "Foundation/NSSet/%s fails" % SECRET}, {"problem": "line one\n%s" % SECRET},
            {"problem": "goldens/_holdout/Foundation/NSSet/a.json"}, {"notes": ["x", {"deep": SECRET}]}, {SECRET: 1},
            {"problem": "%s fails" % TWIN}, {"problem": "%s fails" % TWIN.upper()},
            {"problem": "conformance/holdout/Foundation/NSSet/%s.swift" % TWIN},
            {"problem": "conformance/holdout"}, {"problem": "conformance/holdout/ and conformance/goldens/_holdout/"},
            {"problem": "conformance/holdout/Foundation/NSSet/"}, {"problem": "goldens/_holdout/<Module>/<Area>/<name>.json"},
            {"problem": "conformance/holdout/*/*/*.swift"}, {"problem": "CONFORMANCE/HOLDOUT/Foundation/NSSet/b.swift"},
        ]
        out = self.answer(self.check(findings))
        self.assertEqual(out, {"count": len(findings), "holdout": [0, 2, 3, 8, 9, 10, 11, 12, 15, 21]})

    def test_the_output_names_no_probe(self):
        ran = self.check(FINDINGS)
        self.assertNotIn(SECRET.lower(), (ran.stdout + ran.stderr).lower())
        os.remove(os.path.join(self.wt, HOLDOUT_PROBE))
        os.mkfifo(os.path.join(self.wt, HOLDOUT_PROBE))
        ran = self.check(FINDINGS)
        self.assertEqual(ran.returncode, 2)
        self.assertNotIn(SECRET.lower(), (ran.stdout + ran.stderr).lower())

    def test_no_findings_and_an_empty_holdout(self):
        self.assertEqual(self.answer(self.check([])), {"count": 0, "holdout": []})
        os.remove(os.path.join(self.wt, HOLDOUT_PROBE))
        self.assertEqual(self.answer(self.check(FINDINGS)), {"count": len(FINDINGS), "holdout": [2]})

    def test_the_holdout_of_the_current_worktree_is_read(self):
        other = os.path.join(self.root, "other")
        os.makedirs(os.path.join(other, "conformance", "holdout"))
        os.makedirs(os.path.join(other, "conformance", "probes"))
        git(other, "init", "-q")
        self.assertEqual(self.answer(self.check(FINDINGS[:2], cwd=other)), {"count": 2, "holdout": []})
        self.assertEqual(self.answer(self.check(FINDINGS[:2], cwd=os.path.join(self.wt, "conformance"))), {"count": 2, "holdout": [0]})

    def refused(self, ran, words):
        self.assertEqual(ran.returncode, 2, ran.stdout + ran.stderr)
        self.assertEqual(ran.stdout, "")
        self.assertIn(words, ran.stderr)

    def test_a_wrong_checksum_is_refused(self):
        encoded = encode(FINDINGS)
        good = fnv1a(encoded.encode())
        self.refused(self.check(FINDINGS, checksum="%08x" % (int(good, 16) ^ 1)), "checksum")
        garbled = encoded[:-1] + ("A" if encoded[-1] != "A" else "B")
        ran = subprocess.run([SCRIPT, good, garbled], cwd=self.wt, capture_output=True, text=True, timeout=60)
        self.refused(ran, "checksum")

    def test_bad_command_lines_are_refused(self):
        for argv in ([], ["00000000"], ["0000000", "%5B%5D"], ["0000000G", "%5B%5D"], ["00000000", "[]"],
                     ["00000000", ""], ["00000000", "%5B%5D", "more"], ["ABCDEF01", "%5B%5D"]):
            with self.subTest(argv=argv):
                ran = subprocess.run([SCRIPT, *argv], cwd=self.wt, capture_output=True, text=True, timeout=60)
                self.refused(ran, "usage")

    def test_malformed_findings_are_refused(self):
        for text, words in (("[", "not JSON"), ("{}", "array of objects"), ('["a"]', "array of objects"),
                            ("[1]", "array of objects"), ("null", "array of objects")):
            with self.subTest(text=text):
                from urllib.parse import quote
                encoded = quote(text, safe="-_.~")
                ran = subprocess.run([SCRIPT, fnv1a(encoded.encode()), encoded], cwd=self.wt, capture_output=True, text=True, timeout=60)
                self.refused(ran, words)
        encoded = "%FF%5B%5D"
        ran = subprocess.run([SCRIPT, fnv1a(encoded.encode()), encoded], cwd=self.wt, capture_output=True, text=True, timeout=60)
        self.refused(ran, "not JSON")

    def test_a_missing_or_odd_holdout_directory_is_refused(self):
        holdout = os.path.join(self.wt, "conformance", "holdout")
        shutil.rmtree(holdout)
        self.refused(self.check(FINDINGS), "cannot read conformance/holdout")
        write(holdout, "a file\n")
        self.refused(self.check(FINDINGS), "is not a directory")
        os.remove(holdout)
        os.makedirs(os.path.join(self.root, "elsewhere"))
        os.symlink(os.path.join(self.root, "elsewhere"), holdout)
        self.refused(self.check(FINDINGS), "is not a directory")
        outside = os.path.join(self.root, "outside")
        os.makedirs(outside)
        self.refused(self.check(FINDINGS, cwd=outside), "not in a worktree")

    def test_a_missing_or_odd_public_probe_directory_is_refused(self):
        probes = os.path.join(self.wt, "conformance", "probes")
        moved = os.path.join(self.root, "probes-moved")
        os.rename(probes, moved)
        self.refused(self.check(FINDINGS), "cannot read conformance/probes")
        write(probes, "a file\n")
        self.refused(self.check(FINDINGS), "conformance/probes is not a directory")
        os.remove(probes)
        os.symlink(moved, probes)
        self.refused(self.check(FINDINGS), "conformance/probes is not a directory")

    def test_odd_entries_with_the_swift_suffix_are_refused(self):
        for below in ("holdout", "probes"):
            area = os.path.join(self.wt, "conformance", below, "Foundation", "NSSet")
            makers = {
                "symlink": lambda p: os.symlink(os.path.join(self.wt, HOLDOUT_PROBE), p),
                "directory": lambda p: os.makedirs(p),
                "fifo": lambda p: os.mkfifo(p),
            }
            for kind, make in makers.items():
                with self.subTest(below=below, kind=kind):
                    entry = os.path.join(area, "odd.swift")
                    make(entry)
                    self.refused(self.check(FINDINGS), "below conformance/%s is not a regular file" % below)
                    (shutil.rmtree if kind == "directory" else os.remove)(entry)
            hidden = os.path.join(area, ".odd.swift")
            write(hidden, "// probe\n")
            self.refused(self.check(FINDINGS), "hidden name with the .swift suffix is below conformance/%s" % below)
            os.remove(hidden)
        area = os.path.join(self.wt, "conformance", "holdout", "Foundation", "NSSet")
        write(os.path.join(area, "Upper.SWIFT"), "// probe\n")
        self.assertEqual(self.answer(self.check([{"problem": "upper fails"}])), {"count": 1, "holdout": [0]})

    def test_names_differing_only_in_case_are_both_held(self):
        area = os.path.join(self.wt, "conformance", "holdout", "Foundation", "NSSet")
        write(os.path.join(area, "p_real_1E3.swift"), "// probe\n")
        write(os.path.join(area, "p_real_1e3.swift"), "// probe\n")
        self.assertEqual(self.answer(self.check([{"problem": "p_real_1E3"}, {"problem": "P_REAL_1E3"}, {"problem": "p_real_1e"}])),
                         {"count": 3, "holdout": [0, 1]})


if __name__ == "__main__":
    if shutil.which("node") is None:
        raise SystemExit("test_findings_holdout: node is needed to run the workflows and was not found")
    unittest.main()
