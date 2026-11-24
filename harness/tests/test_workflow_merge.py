#!/usr/bin/env python3
# SPDX-License-Identifier: Apache-2.0
"""Tests of how the workflows end a unit after harness/merge-request, run by `make check`.

Each test runs a real script of .claude/workflows/ in node with stand-ins for the workflow runtime
(agent, parallel, pipeline, phase, workflow). Every agent answers with the smallest value its schema
allows, except the agents a test names by label; the merge helper answers what the test says
harness/merge-request printed. The test then reads the workflow's result and the agents it launched.

The statuses, the field "judged", and the prefix of a lost reason are those documented at the top of
harness/merge-request, and the refused and sendback answers are built by that script's own lost()
and sendback(), so a renamed field or a reworded prefix there fails these tests.
PROMPT_AMENDMENTS.md item 17 says that only a judged failure (sendback) counts as a failure;
ADR-0014 and harness/CYCLE.md step 7 say what the status refused means.
"""
import importlib.machinery
import importlib.util
import json
import re
import sys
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



def load_merge_request():
    """harness/merge-request as a module, without leaving bytecode beside it."""
    path = os.path.join(ROOT, "harness", "merge-request")
    loader = importlib.machinery.SourceFileLoader("nashi_merge_request", path)
    module = importlib.util.module_from_spec(importlib.util.spec_from_loader(loader.name, loader))
    before = sys.dont_write_bytecode
    sys.dont_write_bytecode = True
    try:
        loader.exec_module(module)
    finally:
        sys.dont_write_bytecode = before
    return module


MERGE_REQUEST = load_merge_request()
# The prefix the docstring of harness/merge-request gives for the reason of a result no judge decided.
LOST_PREFIX = "not judged (lost): "
# What the helper relays: the fields merge-request printed, and that it printed them.
MERGED = {"printedJson": True, "merged": True, "status": "merged", "judged": True, "reason": "merged"}
SENDBACK = dict(MERGE_REQUEST.sendback("make check failed on main plus this unit", "the output of make"), printedJson=True)
REFUSED = dict(MERGE_REQUEST.lost("the shard has uncommitted files on paths this unit's commits touch; commit them by explicit path first", "a.txt"),
               printedJson=True)
NO_COMMITS = dict(MERGE_REQUEST.lost("no commits tagged (item: M1/unit) between main and the shard HEAD"), printedJson=True)
NO_JSON = {"printedJson": False, "merged": False, "status": "lost", "judged": False, "reason": "Traceback (most recent call last):"}
# Every status a workflow can return besides those of the merge stage.
OTHER_STATUSES = {"task-loop": set(), "burndown": set(), "compile-fix": set(), "area-loop": {"waiting-for-oracle"}, "rule-amend": {"no-change"}}
MERGE_STATUSES = {"merged", "sendback", "lost", "refused"}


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
        self.assertEqual(schema["properties"]["printedJson"]["type"], "boolean")
        for key in ("printedJson", "merged", "status", "judged", "reason"):
            self.assertIn(key, schema["required"])
        self.assertIn("detail", schema["properties"])
        # Apart from printedJson the helper reports only fields that merge-request itself prints.
        printed = set(MERGE_REQUEST.lost("r", "d")) | set(MERGE_REQUEST.sendback("r", "d"))
        self.assertEqual(set(schema["properties"]) - {"printedJson"}, printed)
        self.assertNotIn("nothingToMerge", schema["properties"])
        self.assertIn("cd %s and run: harness/merge-request --item M1/unit --reviewers %d" % (SHARD, REVIEWERS[name]), merge["prompt"])
        self.assertIn("--json", merge["prompt"])
        for field in ("status", "judged", "printedJson"):
            self.assertIn(field, merge["prompt"])
        self.assertNotIn("nothingToMerge", merge["prompt"])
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

    def test_fixtures_have_the_form_merge_request_documents(self):
        doc = MERGE_REQUEST.__doc__
        self.assertIn('A lost reason starts with "%s"' % LOST_PREFIX, doc)
        for answer in (REFUSED, NO_COMMITS):
            self.assertEqual((answer["merged"], answer["status"], answer["judged"]), (False, "lost", False))
            self.assertTrue(answer["reason"].startswith(LOST_PREFIX))
        self.assertEqual((SENDBACK["merged"], SENDBACK["status"], SENDBACK["judged"]), (False, "sendback", True))
        for status in ("merged", "sendback", "lost"):
            self.assertRegex(doc, r"(?m)^  %s +\S" % status)

    @per_workflow
    def test_refusal_keeps_the_unit_and_is_refused_not_lost_and_not_a_failure(self, name):
        result, calls, _ = self.run_workflow(name, REFUSED)
        self.assertEqual(result["status"], "refused")
        self.assertEqual(result["stage"], "merge")
        self.assertEqual(result["reason"], REFUSED["reason"])
        self.assertEqual(result["detail"], REFUSED["detail"])
        self.assertEqual(result["reviewers"], REVIEWERS[name], "the supervisor submits the unit again with this count")
        self.assertEqual(self.reverts(calls), [])

    @per_workflow
    def test_no_unmerged_commits_is_refused_and_never_merged(self, name):
        result, calls, _ = self.run_workflow(name, NO_COMMITS)
        self.assertEqual(result["status"], "refused")
        self.assertEqual(result["stage"], "merge")
        self.assertEqual(result["reason"], NO_COMMITS["reason"])
        self.assertEqual(self.reverts(calls), [])

    @per_workflow
    def test_merge_helper_without_an_answer_is_lost_and_keeps_the_unit(self, name):
        result, calls, _ = self.run_workflow(name, None)
        self.assertEqual(result["status"], "lost")
        self.assertEqual(result["stage"], "merge")
        self.assertTrue(result["reason"])
        self.assertEqual(self.reverts(calls), [])

    @per_workflow
    def test_no_printed_result_is_lost_whatever_the_helper_fills_in(self, name):
        for answer in (NO_JSON, dict(SENDBACK, printedJson=False), dict(MERGED, printedJson=False), dict(REFUSED, printedJson=False)):
            with self.subTest(answer=answer):
                result, calls, _ = self.run_workflow(name, answer)
                self.assertEqual(result["status"], "lost")
                self.assertEqual(result["stage"], "merge")
                self.assertIn("printed no result", result["reason"])
                self.assertIn(answer["reason"], result["reason"])
                self.assertEqual(self.reverts(calls), [])

    @per_workflow
    def test_report_that_contradicts_itself_is_lost(self, name):
        contradictions = [
            dict(MERGED, status="lost"),
            dict(MERGED, status="sendback"),
            dict(MERGED, judged=False),
            dict(MERGED, merged=False),
            dict(SENDBACK, merged=True),
            dict(SENDBACK, judged=False),
            dict(REFUSED, merged=True),
            dict(REFUSED, judged=True),
            dict(NO_COMMITS, judged=True),
            dict(NO_COMMITS, merged=True),
            dict(REFUSED, reason=REFUSED["reason"][len(LOST_PREFIX):]),
        ]
        for answer in contradictions:
            with self.subTest(answer=answer):
                result, calls, _ = self.run_workflow(name, answer)
                self.assertEqual(result["status"], "lost")
                self.assertEqual(result["stage"], "merge")
                self.assertIn("contradicts itself", result["reason"])
                self.assertIn(answer["reason"], result["reason"])
                self.assertEqual(self.reverts(calls), [])

    def test_rule_amend_keeps_its_report_when_the_unit_is_not_merged(self):
        amended = CASES["rule-amend"][1][0][1]
        for answer in (REFUSED, NO_COMMITS, None):
            with self.subTest(answer=answer):
                result, _, _ = self.run_workflow("rule-amend", answer)
                self.assertEqual(result["regenerate"], amended["regenerate"])
                self.assertEqual(result["rules"], amended["rules"])
                self.assertEqual(result["promotedToClaudeMd"], amended["promotedToClaudeMd"])

    @per_workflow
    def test_usage_text_lists_exactly_the_statuses_the_script_returns(self, name):
        with open(os.path.join(WORKFLOWS, name + ".js")) as f:
            source = f.read()
        usage = [line for line in source.splitlines() if line.startswith("  whenToUse: ")]
        self.assertEqual(len(usage), 1)
        listed = re.search(r"Result statuses: (.*)\.',$", usage[0])
        self.assertIsNotNone(listed)
        names = [entry.split(" ", 1)[0] for entry in listed.group(1).split("; ")]
        self.assertEqual(len(names), len(set(names)))
        returned = set(re.findall(r"\bstatus: '([a-z-]+)'", source))
        self.assertEqual(returned, MERGE_STATUSES | OTHER_STATUSES[name])
        self.assertEqual(set(names), returned)
        self.assertNotIn("nothing-to-merge", source)
        self.assertNotIn("record it as merged", source)
        self.assertIn("never recorded as merged", usage[0])
        self.assertIn("harness/CYCLE.md step 7", usage[0])

    def test_the_procedure_the_usage_text_cites_defines_refused(self):
        with open(os.path.join(ROOT, "harness", "CYCLE.md")) as f:
            cycle = f.read()
        step = re.search(r"(?ms)^7\. .*?(?=^8\. )", cycle).group(0)
        entry = re.search(r"(?ms)^   - `refused`.*?(?=^   - )", step).group(0)
        for phrase in ("never recorded as merged", "not a failure", "last three merge-log lines", "harness/merge-request --json",
                       "harness/item revert", "no commits tagged", "docs/stuck/<id>.md"):
            self.assertIn(phrase, " ".join(entry.split()))


if __name__ == "__main__":
    unittest.main()
