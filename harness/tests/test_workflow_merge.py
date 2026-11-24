#!/usr/bin/env python3
# SPDX-License-Identifier: Apache-2.0
"""Tests of how the workflows end a unit after harness/merge-request, run by `make check`.

Each test runs a real script of .claude/workflows/ in node with stand-ins for the workflow runtime
(agent, parallel, pipeline, phase, workflow). Every agent answers with the smallest value its schema
allows, except the agents a test names by label; the merge helper answers what the test says
harness/merge-request printed. The test then reads the workflow's result and the agents it launched.

The statuses and the field "judged" are those documented at the top of harness/merge-request;
PROMPT_AMENDMENTS.md item 17 says that only a judged failure (sendback) counts as a failure.
"""
import json
import os
import shutil
import subprocess
import tempfile
import unittest

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
WORKFLOWS = os.path.join(ROOT, ".claude", "workflows")
SHARD = "/shards/shard-9"

RUNNER = r"""
'use strict'
const fs = require('fs')
const [path, argsJson, answersJson] = process.argv.slice(2)
const answers = JSON.parse(answersJson)
let source = fs.readFileSync(path, 'utf8')
if (!source.startsWith('export const meta = ')) throw new Error('the script does not start with its meta export')
source = source.replace('export const meta = ', 'const meta = ')

function sample(schema) {
  if (schema.type === 'boolean') return true
  if (schema.type === 'integer') return 0
  if (schema.type === 'string') return schema.enum ? schema.enum[0] : 'x'
  if (schema.type === 'array') return []
  if (schema.type === 'object') return Object.fromEntries((schema.required || []).map(k => [k, sample(schema.properties[k])]))
  throw new Error('schema type not handled: ' + JSON.stringify(schema))
}
const TYPES = { boolean: v => typeof v === 'boolean', integer: Number.isInteger, string: v => typeof v === 'string' }
function conforms(schema, value) {
  for (const key of schema.required) if (!(key in value)) return 'missing ' + key
  for (const [key, v] of Object.entries(value)) {
    const property = schema.properties[key]
    if (!property) return 'unknown field ' + key
    if (!TYPES[property.type](v)) return 'wrong type for ' + key
    if (property.enum && !property.enum.includes(v)) return key + ' is outside the enum'
  }
  return null
}

const calls = []
async function agent(prompt, options) {
  calls.push({ prompt, label: options.label, schema: options.schema, model: options.model, agentType: options.agentType })
  for (const [prefix, answer] of answers) {
    if (!options.label.startsWith(prefix)) continue
    if (answer !== null && prefix === 'merge ') {
      const problem = conforms(options.schema, answer)
      if (problem) throw new Error('the merge schema rejects the answer: ' + problem)
    }
    return answer
  }
  return sample(options.schema)
}
const parallel = thunks => Promise.all(thunks.map(thunk => thunk()))
const pipeline = (items, each) => Promise.all(items.map(each))
const phase = () => {}
const workflow = () => { throw new Error('no nested workflow is expected') }

const AsyncFunction = Object.getPrototypeOf(async function () {}).constructor
new AsyncFunction('args', 'agent', 'parallel', 'pipeline', 'phase', 'workflow', source)(
  JSON.parse(argsJson), agent, parallel, pipeline, phase, workflow,
).then(result => process.stdout.write(JSON.stringify({ result, calls })))
  .catch(error => { process.stderr.write(String(error && error.stack || error)); process.exit(1) })
"""

# name -> (args, answers for agents that must not get the smallest value, whether the result is a list)
CASES = {
    "task-loop": (
        {"milestone": "M1", "shardDir": SHARD,
         "items": [{"id": "M1/unit", "module": "harness", "description": "d", "paths": ["p"], "critical": True, "reviewers": 2}]},
        [], True),
    "area-loop": (
        {"milestone": "M1", "shardDir": SHARD,
         "items": [{"id": "M1/unit", "module": "UIKit", "critical": False, "reviewers": 1, "sampled": False}]},
        [["spec ", {"specMemo": "docs/spec/x.md", "publicProbeCount": 4, "holdoutProbeCount": 1, "committed": True}]], True),
    "burndown": (
        {"milestone": "M1", "shardDir": SHARD,
         "groups": [{"id": "M1/unit", "module": "UIKit", "area": "UIKit/Area", "probes": ["p"], "hint": "h", "critical": False, "reviewers": 1}]},
        [], True),
    "compile-fix": (
        {"milestone": "M1", "shardDir": SHARD, "id": "M1/unit", "critical": True, "reviewers": 2,
         "files": [{"file": "Sources/A.swift", "errors": ["e"]}]},
        [], False),
    "rule-amend": (
        {"milestone": "M1", "shardDir": SHARD, "id": "M1/unit", "findingsLog": "/log.jsonl"},
        [["amend ", {"rules": [{"rule": "R", "kind": "k", "occurrences": 5}], "regenerate": ["M1/x"],
                     "promotedToClaudeMd": [], "committed": True}]], False),
}

# The reviewer count each case's arguments give; rule-amend always has two.
REVIEWERS = {"task-loop": 2, "area-loop": 1, "burndown": 1, "compile-fix": 2, "rule-amend": 2}

LOST_PREFIX = "not judged (lost): "
MERGED = {"merged": True, "status": "merged", "judged": True, "reason": "merged", "nothingToMerge": False}
SENDBACK = {"merged": False, "status": "sendback", "judged": True, "reason": "make check failed on main plus this unit",
            "detail": "the output of make", "nothingToMerge": False}
LOST = {"merged": False, "status": "lost", "judged": False, "detail": "a.txt", "nothingToMerge": False,
        "reason": LOST_PREFIX + "the shard has uncommitted files on paths this unit's commits touch; commit them by explicit path first"}
NOTHING = {"merged": False, "status": "lost", "judged": False, "nothingToMerge": True,
           "reason": LOST_PREFIX + "no commits tagged (item: M1/unit) between main and the shard HEAD"}


def per_workflow(test):
    """Runs the test once for every workflow of CASES, each as its own subtest."""
    def run(self):
        for name in sorted(CASES):
            with self.subTest(workflow=name):
                test(self, name)
    return run


class WorkflowMergeTest(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.node = shutil.which("node")
        if not cls.node:
            raise AssertionError("node is not installed; the workflow scripts cannot be tested")
        cls.tmp = tempfile.TemporaryDirectory()
        cls.addClassCleanup(cls.tmp.cleanup)
        cls.runner = os.path.join(cls.tmp.name, "runner.js")
        with open(cls.runner, "w") as f:
            f.write(RUNNER)

    def run_workflow(self, name, merge):
        """Returns (the unit's result, the labels and prompts of the agents launched, the merge schema)."""
        args, answers, is_list = CASES[name]
        answers = answers + [["merge ", merge], ["revert ", {"ok": True}]]
        proc = subprocess.run([self.node, self.runner, os.path.join(WORKFLOWS, name + ".js"), json.dumps(args), json.dumps(answers)],
                              text=True, capture_output=True, timeout=60)
        self.assertEqual(proc.returncode, 0, "%s: %s" % (name, proc.stderr))
        out = json.loads(proc.stdout)
        result = out["result"]
        if is_list:
            self.assertEqual(len(result), 1, name)
            result = result[0]
        self.assertEqual(result["id"], "M1/unit", name)
        merges = [c for c in out["calls"] if c["label"].startswith("merge ")]
        self.assertEqual(len(merges), 1, "%s must ask the merge queue exactly once" % name)
        return result, out["calls"], merges[0]

    def reverts(self, calls):
        return [c for c in calls if "harness/item revert" in c["prompt"]]

    def test_every_workflow_that_merges_is_covered(self):
        merging = []
        for name in sorted(os.listdir(WORKFLOWS)):
            with open(os.path.join(WORKFLOWS, name)) as f:
                if "harness/merge-request" in f.read():
                    merging.append(name[:-len(".js")])
        self.assertEqual(merging, sorted(CASES))

    @per_workflow
    def test_schema_carries_what_merge_request_prints(self, name):
        _, _, merge = self.run_workflow(name, MERGED)
        schema = merge["schema"]
        self.assertEqual(sorted(schema["properties"]["status"]["enum"]), ["lost", "merged", "sendback"])
        self.assertEqual(schema["properties"]["status"]["type"], "string")
        self.assertEqual(schema["properties"]["merged"]["type"], "boolean")
        self.assertEqual(schema["properties"]["judged"]["type"], "boolean")
        self.assertEqual(schema["properties"]["nothingToMerge"]["type"], "boolean")
        for key in ("merged", "status", "judged", "reason", "nothingToMerge"):
            self.assertIn(key, schema["required"])
        self.assertIn("detail", schema["properties"])
        self.assertIn("cd %s and run: harness/merge-request --item M1/unit --reviewers %d" % (SHARD, REVIEWERS[name]), merge["prompt"])
        self.assertIn("--json", merge["prompt"])
        for field in ("status", "judged", "nothingToMerge"):
            self.assertIn(field, merge["prompt"])
        self.assertIn("do not retry", merge["prompt"])

    @per_workflow
    def test_merged(self, name):
        result, calls, _ = self.run_workflow(name, MERGED)
        self.assertEqual(result["status"], "merged")
        self.assertEqual(self.reverts(calls), [])

    @per_workflow
    def test_sendback_reverts_the_unit_and_is_a_judged_failure(self, name):
        result, calls, _ = self.run_workflow(name, SENDBACK)
        self.assertEqual(result["status"], "sendback")
        self.assertEqual(result["reason"], SENDBACK["reason"])
        self.assertEqual(result["detail"], SENDBACK["detail"])
        reverts = self.reverts(calls)
        self.assertEqual(len(reverts), 1)
        self.assertIn("cd %s and run: harness/item revert M1/unit." % SHARD, reverts[0]["prompt"])
        self.assertEqual(calls[-1], reverts[0], "the revert follows the merge request")

    @per_workflow
    def test_lost_keeps_the_unit_and_is_not_a_failure(self, name):
        result, calls, _ = self.run_workflow(name, LOST)
        self.assertEqual(result["status"], "lost")
        self.assertEqual(result["stage"], "merge")
        self.assertEqual(result["reason"], LOST["reason"])
        self.assertEqual(result["detail"], LOST["detail"])
        self.assertEqual(self.reverts(calls), [])

    @per_workflow
    def test_no_unmerged_commits_is_its_own_outcome(self, name):
        result, calls, _ = self.run_workflow(name, NOTHING)
        self.assertEqual(result["status"], "nothing-to-merge")
        self.assertEqual(result["stage"], "merge")
        self.assertEqual(result["reason"], NOTHING["reason"])
        self.assertEqual(self.reverts(calls), [])

    @per_workflow
    def test_merge_helper_without_an_answer_is_lost_and_keeps_the_unit(self, name):
        result, calls, _ = self.run_workflow(name, None)
        self.assertEqual(result["status"], "lost")
        self.assertEqual(result["stage"], "merge")
        self.assertTrue(result["reason"])
        self.assertEqual(self.reverts(calls), [])

    @per_workflow
    def test_nothing_to_merge_never_overrides_a_verdict(self, name):
        result, calls, _ = self.run_workflow(name, dict(SENDBACK, nothingToMerge=True))
        self.assertEqual(result["status"], "sendback")
        self.assertEqual(len(self.reverts(calls)), 1)
        result, calls, _ = self.run_workflow(name, dict(MERGED, nothingToMerge=True))
        self.assertEqual(result["status"], "merged")

    @per_workflow
    def test_report_that_contradicts_itself_is_lost(self, name):
        contradictions = [
            dict(MERGED, status="lost"),
            dict(MERGED, status="sendback"),
            dict(MERGED, judged=False),
            dict(MERGED, merged=False),
            dict(SENDBACK, merged=True),
            dict(SENDBACK, judged=False),
            dict(LOST, merged=True),
            dict(LOST, judged=True),
            dict(NOTHING, judged=True),
            dict(NOTHING, merged=True),
        ]
        for answer in contradictions:
            with self.subTest(answer=answer):
                result, calls, _ = self.run_workflow(name, answer)
                self.assertEqual(result["status"], "lost")
                self.assertEqual(result["stage"], "merge")
                self.assertIn("contradicts itself", result["reason"])
                self.assertIn(answer["reason"], result["reason"])
                self.assertEqual(self.reverts(calls), [])

    @per_workflow
    def test_usage_text_names_every_status(self, name):
        with open(os.path.join(WORKFLOWS, name + ".js")) as f:
            usage = [line for line in f if line.startswith("  whenToUse: ")]
        self.assertEqual(len(usage), 1)
        for status in ("merged", "sendback", "lost", "nothing-to-merge"):
            self.assertIn(status, usage[0])


if __name__ == "__main__":
    unittest.main()
