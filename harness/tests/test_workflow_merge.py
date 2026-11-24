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

The helper relays the exit status of harness/merge-request and of harness/item revert beside what
they printed (RULEBOOK R54). WorkflowExitStatusTest covers what the workflows do with it: a result
that disagrees with the exit status its docstring gives is lost, and a unit whose revert is not known
to have succeeded says so in its result. The commands are taken from the prompts and run against the
real harness/merge-request and harness/item.

WorkflowCommitCheckTest covers what task-loop, area-loop, and burndown do before review: a unit whose
implementer committed nothing, or whose `harness/item diff` is empty or holds no commit of this
implementer, is lost before any reviewer is launched, and the fixer is told to report a must-fix
finding outside the unit. The workflows list the unit's commits before and after the implementer; the
command they give the helper is taken from the prompt and run against the real harness/item.

WorkflowBaselineTest covers what area-loop does with a baseline area (PROMPT_AMENDMENTS.md item 24):
no implementer, a reviewer that reads the spec and probe commits, probe findings that go to the spec
author and back to the oracle and never to the fixer, a golden with a must-fix finding that the
oracle writes again, a merge through the baseline gate, the failing
public probes in the result, and a retry that continues from the commits an earlier run left.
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
  calls.push({ prompt, label: options.label, phase: options.phase, schema: options.schema, model: options.model, agentType: options.agentType })
  for (const [prefix, answer, phase] of answers) {
    if (!options.label.startsWith(prefix)) continue
    if (phase !== undefined && options.phase !== phase) continue
    if (answer !== null && (prefix === 'merge ' || prefix === 'revert ')) {
      const problem = conforms(options.schema, answer)
      if (problem) throw new Error('the schema of ' + options.label + ' rejects the answer: ' + problem)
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

# The reviewer count each case's arguments give; rule-amend always has one.
REVIEWERS = {"task-loop": 2, "area-loop": 1, "burndown": 1, "compile-fix": 2, "rule-amend": 1}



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
# What the helper relays: the fields merge-request printed, that it printed them, and the exit status
# its docstring gives for the result (0 merged, 1 not merged, 2 usage).
MERGED = {"exitStatus": 0, "printedJson": True, "merged": True, "status": "merged", "judged": True, "reason": "merged"}
SENDBACK = dict(MERGE_REQUEST.sendback("make check failed on main plus this unit", "the output of make"), printedJson=True, exitStatus=1)
REFUSED = dict(MERGE_REQUEST.lost("the shard has uncommitted files on paths this unit's commits touch; commit them by explicit path first", "a.txt"),
               printedJson=True, exitStatus=1)
NO_COMMITS = dict(MERGE_REQUEST.lost('no commits with the trailer "Item: M1/unit" between main and the shard HEAD'), printedJson=True, exitStatus=1)
NO_JSON = {"exitStatus": 1, "printedJson": False, "merged": False, "status": "lost", "judged": False, "reason": "Traceback (most recent call last):"}
# What the helper relays of a `harness/item revert` that succeeded.
REVERTED = {"exitStatus": 0, "detail": "item: reverted 1 commits of M1/unit"}
# The merge-request command each case's arguments give, and the revert command.
MERGE_COMMANDS = {
    "task-loop": 'harness/merge-request --item M1/unit --reviewers 2 --json; echo "exit=$?"',
    "area-loop": 'harness/merge-request --item M1/unit --reviewers 1 --area M1/unit --json; echo "exit=$?"',
    "burndown": 'harness/merge-request --item M1/unit --reviewers 1 --area UIKit/Area --json; echo "exit=$?"',
    "compile-fix": 'harness/merge-request --item M1/unit --reviewers 2 --json; echo "exit=$?"',
    "rule-amend": 'harness/merge-request --item M1/unit --reviewers 1 --json; echo "exit=$?"',
}
REVERT_COMMAND = 'harness/item revert M1/unit; echo "exit=$?"'
MERGE_LOG_HINT = "the last line of harness/state/merge-log.jsonl for this item"
# Every status a workflow can return besides those of the merge stage.
OTHER_STATUSES = {"task-loop": set(), "burndown": set(), "compile-fix": set(), "area-loop": {"waiting-for-oracle"}, "rule-amend": {"no-change"}}
MERGE_STATUSES = {"merged", "sendback", "lost", "refused"}
# Commit names as `harness/item commits <unit>` prints them.
EARLIER = "a" * 40
NEW = "b" * 40


def listed(*names):
    """What the helper relays when harness/item commits exited with 0 and printed these names."""
    return {"exitStatus": 0, "commits": list(names)}


# The unit held no commit before its implementer ran and holds one after it.
HAS_DIFF = [["commits before ", listed()], ["commits after ", listed(NEW)]]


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
        answers = answers + [["merge ", merge], ["revert ", REVERTED]] + HAS_DIFF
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
        self.assertEqual(schema["properties"]["exitStatus"]["type"], "integer")
        self.assertEqual(sorted(schema["required"]), sorted(["exitStatus", "printedJson", "merged", "status", "judged", "reason"]))
        self.assertIn("detail", schema["properties"])
        # Apart from printedJson and exitStatus the helper reports only fields that merge-request itself prints.
        printed = set(MERGE_REQUEST.lost("r", "d")) | set(MERGE_REQUEST.sendback("r", "d"))
        self.assertEqual(set(schema["properties"]) - {"printedJson", "exitStatus"}, printed)
        self.assertNotIn("nothingToMerge", schema["properties"])
        self.assertIn("cd %s and run: harness/merge-request --item M1/unit --reviewers %d" % (SHARD, REVIEWERS[name]), merge["prompt"])
        # The whole command, with the area of the workflows that have one and the exit status after it.
        self.assertIn("cd %s and run: %s. Set exitStatus to the number after" % (SHARD, MERGE_COMMANDS[name]), merge["prompt"])
        self.assertEqual(merge["prompt"].count("harness/merge-request"), 1)
        for field in ("status,", "judged,", "printedJson to true", "printedJson to false", "exitStatus to the number"):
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
        self.assertIn("cd %s and run: %s. Set exitStatus to the number after" % (SHARD, REVERT_COMMAND), reverts[0]["prompt"])
        self.assertIn("do not retry", reverts[0]["prompt"])
        self.assertEqual(reverts[0]["schema"]["required"], ["exitStatus"])
        self.assertEqual(reverts[0]["schema"]["properties"]["exitStatus"]["type"], "integer")
        self.assertEqual(calls[-1], reverts[0], "the revert follows the merge request")
        self.assertIs(result["reverted"], True)
        self.assertNotIn("revertProblem", result)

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
        self.assertIn("the merge helper gave no answer", result["reason"])
        self.assertIn(MERGE_LOG_HINT, result["reason"])
        self.assertEqual(self.reverts(calls), [])

    @per_workflow
    def test_no_printed_result_is_lost_whatever_the_helper_fills_in(self, name):
        for answer in (NO_JSON, dict(SENDBACK, printedJson=False), dict(MERGED, printedJson=False), dict(REFUSED, printedJson=False)):
            with self.subTest(answer=answer):
                result, calls, _ = self.run_workflow(name, answer)
                self.assertEqual(result["status"], "lost")
                self.assertEqual(result["stage"], "merge")
                self.assertIn("printed no result (exit status %d): %s" % (answer["exitStatus"], answer["reason"]), result["reason"])
                self.assertIn(MERGE_LOG_HINT, result["reason"])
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
                self.assertIn(MERGE_LOG_HINT, result["reason"])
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
        sendback = [entry for entry in listed.group(1).split("; ") if entry.startswith("sendback ")]
        self.assertEqual(len(sendback), 1)
        unreverted = ("reverted false", "revertProblem", "must not run again until what revertProblem says has been done")
        for phrase in ("counts as a failure", "harness/item revert is not known to have succeeded", "may still be in the shard") + unreverted:
            self.assertIn(phrase, sendback[0])
        self.assertNotIn("did not succeed", usage[0], "reverted false also stands for a revert whose outcome is unknown")
        # Every status whose result can carry reverted false says so in its own entry.
        entries = {entry.split(" ", 1)[0]: entry for entry in listed.group(1).split("; ")}
        carrying = set(re.findall(r"status: '([a-z-]+)',[^}\n]*\.\.\.undone\b", source))
        self.assertEqual(carrying, {"sendback", "lost"} if name == "rule-amend" else {"sendback"})
        for status in sorted(entries):
            for phrase in unreverted:
                if status in carrying:
                    self.assertIn(phrase, entries[status], status)
                else:
                    self.assertNotIn(phrase, entries[status], status)

    def test_the_procedure_the_usage_text_cites_defines_refused(self):
        with open(os.path.join(ROOT, "harness", "CYCLE.md")) as f:
            cycle = f.read()
        step = re.search(r"(?ms)^7\. .*?(?=^8\. )", cycle).group(0)
        entry = re.search(r"(?ms)^   - `refused`.*?(?=^   - )", step).group(0)
        entry = " ".join(entry.split())
        for phrase in ("never recorded as merged", "not a failure", "last three merge-log lines", "harness/merge-request --json",
                       "run `harness/item revert <id>` in the shard yourself and treat any exit status other than 0 as `reverted: false`",
                       "docs/stuck/<id>.md"):
            self.assertIn(phrase, entry)
        # The reason the entry branches on is the one harness/merge-request writes, word for word.
        template = 'no commits with the trailer "Item: %s" between main and the shard HEAD'
        with open(os.path.join(ROOT, "harness", "merge-request")) as f:
            self.assertEqual(f.read().count("return lost('%s' %% item," % template), 1)
        self.assertEqual(NO_COMMITS["reason"], MERGE_REQUEST.lost(template % "M1/unit")["reason"])
        self.assertEqual(entry.count("- `%s`: the run left nothing to judge" % NO_COMMITS["reason"].replace("M1/unit", "<id>")), 1)
        self.assertNotIn("no commits tagged", " ".join(step.split()), "harness/merge-request never prints that reason")

    @staticmethod
    def statuses_carrying_reverted():
        """{status: [workflows]} for every status whose result a workflow gives the outcome of its revert."""
        carrying = {}
        for name in sorted(CASES):
            with open(os.path.join(WORKFLOWS, name + ".js")) as f:
                source = f.read()
            for status in set(re.findall(r"status: '([a-z-]+)',[^}\n]*\.\.\.undone\b", source)):
                carrying.setdefault(status, []).append(name)
        return carrying

    @staticmethod
    def unreverted_gaps(cycle, carrying):
        """What step 7 of the procedure fails to say about a result with reverted false; empty when nothing."""
        step = re.search(r"(?ms)^7\. .*?(?=^8\. )", cycle).group(0)
        entries = [" ".join(entry.split()) for entry in re.split(r"(?m)^   - ", step)[1:]]
        gaps = []
        for status, workflows in sorted(carrying.items()):
            naming = [entry for entry in entries if re.match(r"(?:`[a-z-]+` or )*`%s`[ :(]" % re.escape(status), entry)]
            if len(naming) != 1:
                gaps.append("%d entries for `%s`" % (len(naming), status))
                continue
            for phrase in ("`reverted: false`", "`revertProblem`",
                           "not launched again until `harness/item revert <id>` has exited with status 0 in the shard",
                           "`could not revert`", "first undo", "blocks the commit it names", "`PROGRESS.md`"):
                if phrase not in naming[0]:
                    gaps.append("the entry for `%s` lacks %s" % (status, phrase))
            if status != "sendback":
                gaps.extend("the entry for `%s` does not name `%s`" % (status, name) for name in workflows if "`%s`" % name not in naming[0])
        return gaps

    def test_the_procedure_says_what_a_result_with_reverted_false_needs(self):
        with open(os.path.join(ROOT, "harness", "CYCLE.md")) as f:
            cycle = f.read()
        carrying = self.statuses_carrying_reverted()
        self.assertEqual(carrying["lost"], ["rule-amend"])
        self.assertEqual(carrying["sendback"], ["area-loop", "burndown", "compile-fix", "rule-amend", "task-loop"])
        self.assertEqual(sorted(carrying), ["lost", "sendback"])
        self.assertEqual(self.unreverted_gaps(cycle, carrying), [])
        # The words of the procedure are those of the field, of revertProblem, and of harness/item.
        for name in carrying["sendback"]:
            with open(os.path.join(WORKFLOWS, name + ".js")) as f:
                source = f.read()
            self.assertIn("return { reverted: false, revertProblem: ", source, name)
            self.assertIn("do not run the item again until ${command}, run in the shard, has exited with status 0", source, name)
            self.assertIn('when it exits with status 1 and prints "could not revert", ${stuck}', source, name)
        with open(os.path.join(ROOT, "harness", "item")) as f:
            item = f.read()
        self.assertIn('echo "item: could not revert $sha cleanly; the shard needs attention" >&2\n        exit 1\n', item)
        # The check itself: it reports a status that has no entry, and each sentence taken out of either entry.
        self.assertEqual(self.unreverted_gaps(cycle, {"sendback": ["task-loop"], "gone": ["task-loop"]}), ["0 entries for `gone`"])
        self.assertEqual(self.unreverted_gaps(cycle, {"waiting-for-oracle": ["x-loop"]}), ["the entry for `waiting-for-oracle` does not name `x-loop`"])
        until = "until `harness/item revert <id>` has exited"
        flat = re.sub(r"\s+", " ", cycle).replace(" 8. ", "\n8. ").replace(" 7. ", "\n7. ").replace(" - `", "\n   - `")
        self.assertEqual(self.unreverted_gaps(flat, carrying), [])
        self.assertEqual(flat.count(until), 2)
        first, second = flat.replace(until, "until it has exited", 1), "until it has exited".join(flat.rsplit(until, 1))
        lacks = "the entry for `%s` lacks not launched again until `harness/item revert <id>` has exited with status 0 in the shard"
        self.assertEqual(self.unreverted_gaps(first, carrying), [lacks % "sendback"])
        self.assertEqual(self.unreverted_gaps(second, carrying), [lacks % "lost"])
        for phrase in ("`reverted: false`", "`revertProblem`", "`could not revert`", "first undo", "blocks the commit it names"):
            self.assertEqual(self.unreverted_gaps(flat.replace(phrase, "x"), carrying),
                             ["the entry for `%s` lacks %s" % (status, phrase) for status in ("lost", "sendback")])


# Answers that make each workflow send a unit back without asking the merge queue, if it can.
SENDBACK_BEFORE_MERGE = {
    "area-loop": ([["spec ", {"specMemo": "docs/spec/x.md", "publicProbeCount": 4, "holdoutProbeCount": 0, "committed": True}]],
                  "the area has no public probes or no holdout probes"),
    "compile-fix": ([["rebuild ", {"errorCount": 1, "files": [{"file": "Sources/A.swift", "errors": ["e"]}]}]],
                    "no progress for two consecutive rounds"),
}
# A `harness/item revert` that did not succeed, as the helper relays it, and what the result must name.
FAILED_REVERTS = [
    ({"exitStatus": 1, "detail": "item: could not revert abc cleanly; the shard needs attention"}, "did not exit with status 0 (relayed: 1)"),
    ({"exitStatus": -1}, "did not exit with status 0 (relayed: -1)"),
    ({"exitStatus": 2, "detail": "usage: harness/item commits|diff|revert <id>"}, "did not exit with status 0 (relayed: 2)"),
    (None, "the helper that runs harness/item revert M1/unit gave no answer"),
]


# What revertProblem says of a revert that harness/item could not make, and of running the command
# after a revert that had succeeded. test_what_revert_problem_advises_clears_the_shard_for_real does both.
STUCK = ("as things are it stops at the same commit every time, after first reverting the reverts it already made, so first undo "
         "in the shard what is in the way of the commit it names (a later commit of another unit on the same lines, RULEBOOK R40, "
         "or uncommitted changes to the same files) and then run it once more")
RERUN_IS_HARMLESS = "after a revert that had succeeded it reverts that revert and makes it again, which leaves the same files"


class WorkflowExitStatusTest(unittest.TestCase):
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

    def launch(self, name, extra):
        """Runs the workflow with the answers of extra first; returns (the unit's result, the calls)."""
        args, answers, is_list = CASES[name]
        proc = subprocess.run([self.node, self.runner, os.path.join(WORKFLOWS, name + ".js"), json.dumps(args),
                               json.dumps(extra + answers + HAS_DIFF)], text=True, capture_output=True, timeout=60)
        self.assertEqual(proc.returncode, 0, "%s: %s" % (name, proc.stderr))
        out = json.loads(proc.stdout)
        result = out["result"]
        if is_list:
            self.assertEqual(len(result), 1, name)
            result = result[0]
        self.assertEqual(result["id"], "M1/unit", name)
        return result, out["calls"]

    def labelled(self, calls, prefix):
        return [c for c in calls if c["label"].startswith(prefix)]

    def test_the_five_workflows_share_one_reading_of_the_merge_and_the_revert(self):
        blocks = set()
        for name in sorted(CASES):
            with open(os.path.join(WORKFLOWS, name + ".js")) as f:
                source = f.read()
            start = source.index("// What a helper relays of harness/merge-request --json")
            end = "  return { reverted: true }\n}\n"
            self.assertEqual(source.count(end), 1, name)
            blocks.add(source[start:source.index(end) + len(end)])
        self.assertEqual(len(blocks), 1, "the reading of the merge result differs between the workflows")
        block = blocks.pop()
        for name in ("const MERGE = {", "function outcomeOf(merge) {", "function unmerged(merge) {", "const REVERT = {", "function revertOutcome(unit, answer) {"):
            self.assertEqual(block.count(name), 1, name)

    def test_exit_statuses_of_the_fixtures_are_those_merge_request_documents(self):
        self.assertIn("Exit codes: 0 merged, 1 not merged (sendback or lost), 2 usage.", MERGE_REQUEST.__doc__)
        self.assertEqual([a["exitStatus"] for a in (MERGED, SENDBACK, REFUSED, NO_COMMITS)], [0, 1, 1, 1])

    @per_workflow
    def test_result_that_disagrees_with_the_exit_status_is_lost_and_keeps_the_unit(self, name):
        for answer, wrong in ((MERGED, (1, 2, -1, 137)), (SENDBACK, (0, 2, -1, 137)), (REFUSED, (0, 2, -1, 137)), (NO_COMMITS, (0, 2, -1))):
            for status in wrong:
                with self.subTest(answer=answer["status"], exitStatus=status):
                    result, calls = self.launch(name, [["merge ", dict(answer, exitStatus=status)], ["revert ", REVERTED]])
                    self.assertEqual((result["status"], result["stage"]), ("lost", "merge"))
                    self.assertIn("contradicts itself", result["reason"])
                    self.assertIn("exit status %d)" % status, result["reason"])
                    self.assertIn(answer["reason"], result["reason"])
                    self.assertIn(MERGE_LOG_HINT, result["reason"])
                    self.assertEqual(self.labelled(calls, "revert "), [], "a unit no judge failed is never reverted")
                    self.assertNotIn("reverted", result)

    @per_workflow
    def test_result_with_its_documented_exit_status_is_taken(self, name):
        for answer, status in ((MERGED, "merged"), (SENDBACK, "sendback"), (REFUSED, "refused"), (NO_COMMITS, "refused")):
            with self.subTest(answer=answer["reason"]):
                result, _ = self.launch(name, [["merge ", answer], ["revert ", REVERTED]])
                self.assertEqual(result["status"], status)

    @per_workflow
    def test_revert_that_is_not_known_to_have_succeeded_is_reported_in_the_sendback(self, name):
        for answer, phrase in FAILED_REVERTS:
            with self.subTest(revert=answer):
                result, calls = self.launch(name, [["merge ", SENDBACK], ["revert ", answer]])
                self.assertEqual(result["status"], "sendback", "the judges failed the unit whatever became of the revert")
                self.assertEqual(result["reason"], SENDBACK["reason"])
                self.assertEqual(result["detail"], SENDBACK["detail"])
                self.assertEqual(len(self.labelled(calls, "revert ")), 1, "the revert is not tried again")
                self.assertIs(result["reverted"], False)
                self.assertIn(phrase, result["revertProblem"])
                self.assertIn("the unit's commits may still be in the shard", result["revertProblem"])
                self.assert_says_what_clears_it(answer, result["revertProblem"])
                if answer and answer.get("detail"):
                    self.assertIn(answer["detail"], result["revertProblem"])

    def assert_says_what_clears_it(self, answer, problem):
        """The advice of a revert that failed is never the same command again, which fails the same way."""
        self.assertNotIn("before the item runs again", problem)
        self.assertIn("do not run the item again until harness/item revert M1/unit, run in the shard, has exited with status 0", problem)
        self.assertEqual(problem.count(STUCK), 1)
        if answer is not None and answer["exitStatus"] == 1:
            self.assertIn(". Do not simply run it again: " + STUCK, problem)
            self.assertNotIn("Run it once", problem)
        else:
            self.assertIn('. Run it once: %s; when it exits with status 1 and prints "could not revert", %s' % (RERUN_IS_HARMLESS, STUCK), problem)
            self.assertNotIn("Do not simply run it again", problem)

    def test_every_sendback_before_the_merge_is_covered(self):
        reverting = []
        for name in sorted(CASES):
            with open(os.path.join(WORKFLOWS, name + ".js")) as f:
                source = f.read()
            # One call inside finish(), or rule-amend's own after the merge; any further one is a sendback before it.
            if len(re.findall(r"status: 'sendback'", source)) > 1:
                reverting.append(name)
            self.assertEqual(len(re.findall(r"await revert(Unit)?\(", source)), len(re.findall(r"\.\.\.undone\b", source)),
                             "%s: every revert's outcome goes into a result" % name)
        self.assertEqual(reverting, sorted(SENDBACK_BEFORE_MERGE))

    def test_sendback_before_the_merge_reports_its_revert(self):
        for name in sorted(SENDBACK_BEFORE_MERGE):
            answers, reason = SENDBACK_BEFORE_MERGE[name]
            for answer, phrase in [(REVERTED, None)] + FAILED_REVERTS:
                with self.subTest(workflow=name, revert=answer):
                    result, calls = self.launch(name, answers + [["revert ", answer]])
                    self.assertEqual((result["status"], result["reason"]), ("sendback", reason))
                    self.assertEqual(self.labelled(calls, "merge "), [])
                    reverts = self.labelled(calls, "revert ")
                    self.assertEqual(len(reverts), 1)
                    self.assertEqual(calls[-1], reverts[0])
                    self.assertIn("cd %s and run: %s. Set exitStatus" % (SHARD, REVERT_COMMAND), reverts[0]["prompt"])
                    if phrase is None:
                        self.assertIs(result["reverted"], True)
                        self.assertNotIn("revertProblem", result)
                    else:
                        self.assertIs(result["reverted"], False)
                        self.assertIn(phrase, result["revertProblem"])
                        self.assert_says_what_clears_it(answer, result["revertProblem"])

    def test_rule_amend_reports_the_revert_of_a_run_lost_after_it_committed(self):
        finding = {"findings": [{"file": "RULEBOOK.md", "kind": "k", "mustFix": True, "problem": "p"}]}
        lost_at = {"review": [["review1 ", None]], "finalize": [["review", finding], ["finalize ", None]]}
        for stage in sorted(lost_at):
            for answer, phrase in [(REVERTED, None)] + FAILED_REVERTS:
                with self.subTest(stage=stage, revert=answer):
                    result, calls = self.launch("rule-amend", lost_at[stage] + [["revert ", answer]])
                    self.assertEqual((result["status"], result["stage"]), ("lost", stage))
                    self.assertEqual(len(self.labelled(calls, "revert ")), 1)
                    self.assertEqual(self.labelled(calls, "merge "), [])
                    if phrase is None:
                        self.assertIs(result["reverted"], True)
                        self.assertNotIn("revertProblem", result)
                    else:
                        self.assertIs(result["reverted"], False)
                        self.assertIn(phrase, result["revertProblem"])
                        self.assert_says_what_clears_it(answer, result["revertProblem"])

    def git(self, repo, *args):
        proc = subprocess.run(["git", "-c", "core.hooksPath=/dev/null"] + list(args), cwd=repo, env=GIT_ENV, text=True, capture_output=True, timeout=60)
        self.assertEqual(proc.returncode, 0, proc.stderr)
        return proc.stdout

    def commit(self, repo, name, content, message):
        with open(os.path.join(repo, name), "w") as f:
            f.write(content)
        self.git(repo, "add", "--", name)
        self.git(repo, "commit", "-q", "-m", message, "--", name)

    def repository(self, name):
        """A root worktree on main holding the real harness/item and harness/merge-request with the
        merge driver both register (tools/api-docs-merge), and its shard-9."""
        root = os.path.join(self.tmp.name, name)
        os.makedirs(os.path.join(root, "harness"))
        os.makedirs(os.path.join(root, "tools"))
        tools = ("harness/item", "harness/merge-request", "tools/api-docs-merge")
        for tool in tools:
            shutil.copy(os.path.join(ROOT, tool), os.path.join(root, tool))
        self.git(root, "init", "-q", "-b", "main")
        for key, value in (("user.name", "t"), ("user.email", "t@example.invalid"), ("commit.gpgsign", "false"), ("core.hooksPath", "/dev/null")):
            self.git(root, "config", key, value)
        self.git(root, "add", "--", *tools)
        self.git(root, "commit", "-q", "-m", "[M1][harness] Start", "--", *tools)
        shard = os.path.join(root, ".worktrees", "shard-9")
        self.git(root, "worktree", "add", "-q", "-b", "shard-9", shard, "main")
        return root, shard

    def command_of(self, name, prefix):
        """The command the workflow's prompt gives the helper whose label starts with prefix."""
        _, calls = self.launch(name, [["merge ", SENDBACK], ["revert ", REVERTED]])
        helpers = self.labelled(calls, prefix)
        self.assertEqual(len(helpers), 1, name)
        return re.search(r"cd %s and run: (.*?)\. Set exitStatus" % re.escape(SHARD), helpers[0]["prompt"]).group(1)

    def run_command(self, command, cwd):
        proc = subprocess.run(["bash", "-c", command], cwd=cwd, env=dict(GIT_ENV, PYTHONDONTWRITEBYTECODE="1"), text=True, capture_output=True, timeout=120)
        lines = proc.stdout.splitlines()
        self.assertTrue(lines, proc.stderr)
        status = re.fullmatch(r"exit=(-?[0-9]+)", lines[-1])
        self.assertIsNotNone(status, "the command ends by printing its exit status")
        return int(status.group(1)), "\n".join(lines[:-1]), proc.stderr.strip()

    def relayed_merge(self, command, cwd):
        """What a helper that follows the prompt relays after running the merge command in cwd."""
        status, printed, errors = self.run_command(command, cwd)
        try:
            printed_json = json.loads(printed)
        except ValueError:
            return {"exitStatus": status, "printedJson": False, "merged": False, "status": "lost", "judged": False, "reason": printed or errors}
        answer = {key: printed_json[key] for key in ("merged", "status", "judged", "reason", "detail") if key in printed_json}
        return dict(answer, exitStatus=status, printedJson=True)

    def relayed_revert(self, command, cwd):
        status, printed, errors = self.run_command(command, cwd)
        answer = {"exitStatus": status}
        if printed or errors:
            answer["detail"] = "\n".join(part for part in (printed, errors) if part)
        return answer

    def test_the_merge_command_run_for_real_gives_the_status_and_exit_status_the_workflows_expect(self):
        commands = {name: self.command_of(name, "merge ") for name in sorted(CASES)}
        self.assertEqual(commands, MERGE_COMMANDS)
        root, shard = self.repository("merge")
        for name in sorted(CASES):
            with self.subTest(workflow=name, what="a unit without commits is refused"):
                refused = self.relayed_merge(commands[name], shard)
                self.assertEqual((refused["exitStatus"], refused["printedJson"], refused["status"]), (1, True, "lost"))
                self.assertEqual(refused["reason"], NO_COMMITS["reason"], "the fixture holds the reason merge-request prints")
                result, calls = self.launch(name, [["merge ", refused]])
                self.assertEqual((result["status"], result["stage"], result["reason"]), ("refused", "merge", refused["reason"]))
                self.assertEqual(self.labelled(calls, "revert "), [])
            with self.subTest(workflow=name, what="outside a shard merge-request prints no result"):
                usage = self.relayed_merge(commands[name], root)
                self.assertEqual((usage["exitStatus"], usage["printedJson"]), (2, False))
                result, calls = self.launch(name, [["merge ", usage]])
                self.assertEqual((result["status"], result["stage"]), ("lost", "merge"))
                self.assertIn("printed no result (exit status 2): merge-request: run inside a shard worktree", result["reason"])
                self.assertEqual(self.labelled(calls, "revert "), [])
        with open(os.path.join(root, "harness", "state", "merge-log.jsonl")) as f:
            logged = [json.loads(line) for line in f]
        self.assertEqual([(line["item"], line["status"]) for line in logged], [("M1/unit", "lost")] * len(CASES),
                         "the log the lost reason points to holds one line per decision and none for a usage error")

    def test_the_revert_command_run_for_real_tells_a_revert_that_failed_from_one_that_succeeded(self):
        commands = {name: self.command_of(name, "revert ") for name in sorted(CASES)}
        self.assertEqual(set(commands.values()), {REVERT_COMMAND})
        root, shard = self.repository("revert")
        self.commit(shard, "a.txt", "one\n", "[M1][x] This unit\n\nBody.\n\nItem: M1/unit")
        self.commit(shard, "a.txt", "two\n", "[M1][x] Another unit on the same line\n\nBody.\n\nItem: M1/unit-2")
        listing = lambda: self.git(shard, "log", "--format=%s", "main..HEAD").splitlines()
        before = listing()
        failed = self.relayed_revert(REVERT_COMMAND, shard)
        self.assertEqual(failed["exitStatus"], 1)
        self.assertIn("could not revert", failed["detail"])
        self.assertEqual(listing(), before, "a revert that failed leaves the unit's commit in the shard")
        self.assertEqual(self.git(shard, "status", "--porcelain", "--untracked-files=no"), "")
        self.git(shard, "revert", "--no-edit", "HEAD")
        succeeded = self.relayed_revert(REVERT_COMMAND, shard)
        self.assertEqual(succeeded["exitStatus"], 0)
        self.assertIn("item: reverted 1 commits of M1/unit", succeeded["detail"])
        self.assertTrue(listing()[0].startswith("Revert: "))
        for name in sorted(CASES):
            with self.subTest(workflow=name):
                result, _ = self.launch(name, [["merge ", SENDBACK], ["revert ", failed]])
                self.assertEqual((result["status"], result["reverted"]), ("sendback", False))
                self.assertIn("did not exit with status 0 (relayed: 1)", result["revertProblem"])
                self.assertIn("could not revert", result["revertProblem"])
                self.assert_says_what_clears_it(failed, result["revertProblem"])
                result, _ = self.launch(name, [["merge ", SENDBACK], ["revert ", succeeded]])
                self.assertEqual((result["status"], result["reverted"]), ("sendback", True))
                self.assertNotIn("revertProblem", result)

    def test_what_revert_problem_advises_clears_the_shard_for_real(self):
        root, shard = self.repository("advice")
        self.commit(shard, "a.txt", "one\n", "[M1][x] This unit, first\n\nBody.\n\nItem: M1/unit")
        self.commit(shard, "b.txt", "one\n", "[M1][x] This unit, second\n\nBody.\n\nItem: M1/unit")
        self.commit(shard, "a.txt", "two\n", "[M1][x] Another unit on the same line\n\nBody.\n\nItem: M1/unit-2")
        other = self.git(shard, "rev-parse", "HEAD").strip()
        first = self.git(shard, "rev-parse", "HEAD~2").strip()
        count = lambda: len(self.git(shard, "log", "--format=%H", "main..HEAD").splitlines())
        files = lambda: self.git(shard, "ls-tree", "-r", "--name-only", "HEAD").splitlines()
        stopped_at = "item: could not revert %s cleanly" % first

        failed = self.relayed_revert(REVERT_COMMAND, shard)
        self.assertEqual(failed["exitStatus"], 1)
        self.assertIn(stopped_at, failed["detail"])
        self.assertEqual((count(), "a.txt" in files(), "b.txt" in files()), (4, True, False), "the revert stopped half way")
        for name in sorted(CASES):
            with self.subTest(workflow=name):
                result, _ = self.launch(name, [["merge ", SENDBACK], ["revert ", failed]])
                self.assert_says_what_clears_it(failed, result["revertProblem"])
                self.assertIn(stopped_at, result["revertProblem"])

        # "as things are it stops at the same commit every time": and the revert it already made is
        # neither reverted nor made again (RULEBOOK R53, a retry never repeats finished work).
        again = self.relayed_revert(REVERT_COMMAND, shard)
        self.assertEqual(again["exitStatus"], 1)
        self.assertIn(stopped_at, again["detail"])
        self.assertEqual((count(), "a.txt" in files(), "b.txt" in files()), (4, True, False))
        self.assertEqual(self.git(shard, "status", "--porcelain", "--untracked-files=no"), "")

        # "first undo in the shard what is in the way of the commit it names ... and then run it once more"
        self.git(shard, "revert", "--no-edit", other)
        cleared = self.relayed_revert(REVERT_COMMAND, shard)
        self.assertEqual(cleared["exitStatus"], 0, cleared.get("detail"))
        self.assertEqual(self.git(shard, "diff", "--stat", "main", "HEAD"), "", "nothing of the unit is left in the shard")
        for name in sorted(CASES):
            with self.subTest(workflow=name):
                result, _ = self.launch(name, [["merge ", SENDBACK], ["revert ", cleared]])
                self.assertIs(result["reverted"], True)

        # After a revert that had succeeded, running it again "leaves the same files", and makes no commit.
        done = self.git(shard, "rev-parse", "HEAD")
        repeated = self.relayed_revert(REVERT_COMMAND, shard)
        self.assertEqual(repeated["exitStatus"], 0, repeated.get("detail"))
        self.assertEqual(self.git(shard, "rev-parse", "HEAD"), done)
        self.assertEqual(self.git(shard, "diff", "--stat", "main", "HEAD"), "")
        self.assertEqual(self.git(shard, "status", "--porcelain", "--untracked-files=no"), "")

    def test_step_7_clears_another_units_commit_in_the_way_without_leaving_a_stray_commit(self):
        with open(os.path.join(ROOT, "harness", "CYCLE.md")) as f:
            step = re.search(r"(?ms)^7\. .*?(?=^8\. )", f.read()).group(0)
        entry = " ".join(re.search(r"(?ms)^   - `sendback`.*?(?=^   - )", step).group(0).split())
        advised = ("A later commit of another unit on the same lines is undone with `harness/item revert <id of that unit>`, "
                   "once no run of that unit is in flight, and never with a plain `git revert`: such a commit carries no `Item:` trailer, "
                   "and `harness/merge-request` then refuses every unit whose commits touch its paths")
        self.assertEqual(entry.count(advised), 1)
        self.assertEqual(entry.count("its work is now out of the shard as well: it is not submitted, nothing is recorded for it, "
                                     "and its item stays queued like a `lost` one"), 1)
        self.assertEqual(" ".join(step.split()).count("`git revert`"), 1, "step 7 names a plain git revert only to rule it out")

        other_revert = REVERT_COMMAND.replace("M1/unit", "M1/unit-2")
        merge = 'harness/merge-request --item %s --reviewers 1 --json; echo "exit=$?"'
        stray = MERGE_REQUEST.lost("the shard has unmerged commits without a readable trailer \"Item: <id>\" on paths this unit's commits touch, "
                                   "and the unit would reach main without them; revert each with git revert and commit the change again "
                                   "with the trailer in the last paragraph of the message")["reason"]

        def blocked(name):
            root, shard = self.repository(name)
            self.commit(shard, "a.txt", "one\n", "[M1][x] This unit\n\nBody.\n\nItem: M1/unit")
            self.commit(shard, "a.txt", "two\n", "[M1][x] Another unit on the same line\n\nBody.\n\nItem: M1/unit-2")
            failed = self.relayed_revert(REVERT_COMMAND, shard)
            self.assertEqual(failed["exitStatus"], 1)
            self.assertIn("could not revert", failed["detail"])
            return shard

        # What the entry rules out: the plain revert clears the way, and then stands in the way of both units.
        shard = blocked("plain")
        self.git(shard, "revert", "--no-edit", "HEAD")
        plain = self.git(shard, "rev-parse", "HEAD").strip()
        self.assertEqual(self.relayed_revert(REVERT_COMMAND, shard)["exitStatus"], 0)
        for unit in ("M1/unit", "M1/unit-2"):
            with self.subTest(unit=unit):
                refused = self.relayed_merge(merge % unit, shard)
                self.assertEqual((refused["exitStatus"], refused["status"], refused["judged"]), (1, "lost", False))
                self.assertEqual(refused["reason"], stray)
                self.assertEqual(refused["detail"], '%s Revert "[M1][x] Another unit on the same line": a.txt' % plain[:12])

        # What the entry says: the revert of the other unit carries that unit's trailer, and no request is refused for it.
        shard = blocked("by-unit")
        undone = self.relayed_revert(other_revert, shard)
        self.assertEqual(undone["exitStatus"], 0, undone.get("detail"))
        self.assertIn("item: reverted 1 commits of M1/unit-2", undone["detail"])
        self.assertEqual(self.git(shard, "log", "-1", "--format=%(trailers:key=Item,valueonly)").strip(), "M1/unit-2")
        cleared = self.relayed_revert(REVERT_COMMAND, shard)
        self.assertEqual(cleared["exitStatus"], 0, cleared.get("detail"))
        self.assertEqual(self.git(shard, "diff", "--stat", "main", "HEAD"), "", "nothing of either unit is left in the shard")
        # The other unit was built on this unit's unmerged line, so it cannot be replayed and is not judged; no stray commit refuses it.
        judged = self.relayed_merge(merge % "M1/unit-2", shard)
        self.assertEqual((judged["exitStatus"], judged["status"], judged["judged"]), (1, "lost", False))
        self.assertIn("the unit's commits do not apply to main on their own", judged["reason"])

    def test_uncommitted_changes_in_the_way_of_the_revert_stop_it_until_they_are_gone(self):
        root, shard = self.repository("dirty")
        self.commit(shard, "a.txt", "one\n", "[M1][x] This unit\n\nBody.\n\nItem: M1/unit")
        with open(os.path.join(shard, "a.txt"), "w") as f:
            f.write("uncommitted\n")
        for _ in range(2):
            failed = self.relayed_revert(REVERT_COMMAND, shard)
            self.assertEqual(failed["exitStatus"], 1)
            self.assertIn("could not revert", failed["detail"])
        self.git(shard, "checkout", "HEAD", "--", "a.txt")
        cleared = self.relayed_revert(REVERT_COMMAND, shard)
        self.assertEqual(cleared["exitStatus"], 0, cleared.get("detail"))
        self.assertEqual(self.git(shard, "diff", "--stat", "main", "HEAD"), "")


# The workflows that stop a unit before review, and the label and phase of each one's implementer.
COMMIT_CHECKED = {"task-loop": "impl ", "area-loop": "impl ", "burndown": "fix "}
# Whether the commits a unit held before its implementer ran can only be an implementer's. In
# area-loop the spec and oracle stages commit under the same trailer, so there they cannot.
EARLIER_WORK_IS_AN_IMPLEMENTATION = {"task-loop": True, "area-loop": False, "burndown": True}
WORK_DONE = {"committed": True, "summary": "done"}
NOT_COMMITTED = {"committed": False, "summary": "wrote the files and left them uncommitted"}
COMMITS_COMMAND = 'harness/item commits M1/unit; echo "exit=$?"'
GIT = ["git", "-c", "user.name=t", "-c", "user.email=t@example.invalid", "-c", "commit.gpgsign=false", "-c", "core.hooksPath=/dev/null"]
# A test started from a git hook must act on its temporary repository, never on the one of the hook.
GIT_ENV = {k: v for k, v in os.environ.items() if not k.startswith("GIT_")}


def per_checked_workflow(test):
    def run(self):
        for name in sorted(COMMIT_CHECKED):
            with self.subTest(workflow=name):
                test(self, name)
    return run


class WorkflowCommitCheckTest(unittest.TestCase):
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

    def launch(self, name, extra, critical=None):
        """Runs the workflow with the answers of extra first; returns (the unit's result, the calls)."""
        args, answers, _ = CASES[name]
        if critical is not None:
            args = json.loads(json.dumps(args))
            for unit in args.get("items", args.get("groups")):
                unit["critical"] = critical
        answers = extra + answers + [["merge ", MERGED], ["revert ", REVERTED]]
        proc = subprocess.run([self.node, self.runner, os.path.join(WORKFLOWS, name + ".js"), json.dumps(args), json.dumps(answers)],
                              text=True, capture_output=True, timeout=60)
        self.assertEqual(proc.returncode, 0, "%s: %s" % (name, proc.stderr))
        out = json.loads(proc.stdout)
        self.assertEqual(len(out["result"]), 1, name)
        self.assertEqual(out["result"][0]["id"], "M1/unit", name)
        return out["result"][0], out["calls"]

    def implementer(self, name, answer):
        return [COMMIT_CHECKED[name], answer, "Implement"]

    def lists(self, before, after):
        return [["commits before ", before], ["commits after ", after]]

    def implementer_at(self, name, calls):
        at = [i for i, c in enumerate(calls) if c["phase"] == "Implement" and c["label"].startswith(COMMIT_CHECKED[name])]
        self.assertEqual(len(at), 1, "%s launches one implementer" % name)
        return at[0]

    def after_implementer(self, name, calls):
        """The agents launched after the implementer, in order."""
        return calls[self.implementer_at(name, calls) + 1:]

    def assert_stopped_before_review(self, name, result, calls, stage):
        self.assertEqual(result["status"], "lost")
        self.assertEqual(result["stage"], stage)
        self.assertTrue(result["reason"])
        self.assertEqual(result["reviewers"], REVIEWERS[name])
        for call in calls:
            if not call["label"].startswith("commits "):
                self.assertNotEqual(call["phase"], "Review", call["label"])
            self.assertNotIn(call["phase"], ("Fix", "Judge"), call["label"])
            self.assertNotIn("harness/merge-request", call["prompt"])
            self.assertNotIn("harness/item revert", call["prompt"])
            self.assertNotIn("harness/item diff", call["prompt"])

    def test_the_three_workflows_are_the_ones_named(self):
        for name in sorted(COMMIT_CHECKED):
            self.assertIn(name, CASES)
            with open(os.path.join(WORKFLOWS, name + ".js")) as f:
                self.assertIn("nothingToReview(", f.read())
        self.assertEqual(sorted(COMMIT_CHECKED), sorted(EARLIER_WORK_IS_AN_IMPLEMENTATION))

    def test_the_three_workflows_share_one_check(self):
        blocks = set()
        for name in sorted(COMMIT_CHECKED):
            with open(os.path.join(WORKFLOWS, name + ".js")) as f:
                source = f.read()
            blocks.add(source[source.index("const COMMITS = {"):source.index("// Adversarial review of the unit's own commits")])
        self.assertEqual(len(blocks), 1, "the commit check differs between the workflows")

    @per_checked_workflow
    def test_implementer_that_did_not_commit_is_lost_before_review(self, name):
        result, calls = self.launch(name, [self.implementer(name, NOT_COMMITTED)] + self.lists(listed(), listed(NEW)))
        self.assert_stopped_before_review(name, result, calls, "implement")
        self.assertIn("committed nothing", result["reason"])
        self.assertIn("no diff to review", result["reason"])
        self.assertIn("still uncommitted in the shard", result["reason"])
        self.assertEqual(result["detail"], NOT_COMMITTED["summary"])
        self.assertEqual(self.after_implementer(name, calls), [], "nothing runs after an implementer that did not commit")

    @per_checked_workflow
    def test_nothing_new_to_commit_on_a_retry_reviews_only_an_earlier_implementation(self, name):
        # An earlier run was lost or refused after its implementer: the unit's commits are still in the shard.
        result, calls = self.launch(name, [self.implementer(name, NOT_COMMITTED)] + self.lists(listed(EARLIER), listed(EARLIER)))
        after = self.after_implementer(name, calls)
        if EARLIER_WORK_IS_AN_IMPLEMENTATION[name]:
            self.assertEqual(result["status"], "merged")
            self.assertEqual(after[0]["label"], "commits after M1/unit")
            self.assertTrue(after[1]["label"].startswith("review1 "))
        else:
            self.assert_stopped_before_review(name, result, calls, "implement")
            self.assertIn("committed nothing", result["reason"])
            self.assertIn("spec and oracle stages", result["reason"])
            self.assertNotIn("no diff to review", result["reason"])
            self.assertEqual(result["detail"], NOT_COMMITTED["summary"])
            self.assertEqual(after, [])

    @per_checked_workflow
    def test_earlier_commits_that_are_gone_leave_nothing_to_review(self, name):
        result, calls = self.launch(name, [self.implementer(name, NOT_COMMITTED)] + self.lists(listed(EARLIER), listed()))
        self.assert_stopped_before_review(name, result, calls, "implement" if name == "area-loop" else "commit-check")

    @per_checked_workflow
    def test_reported_commit_that_is_not_in_the_list_is_lost_before_review(self, name):
        # The commits of the spec stage, of the oracle stage, or of an earlier run carry the same trailer.
        for before, after in ((listed(EARLIER), listed(EARLIER)), (listed(EARLIER, NEW), listed(NEW, EARLIER)), (listed(EARLIER, NEW), listed(NEW))):
            with self.subTest(before=before, after=after):
                result, calls = self.launch(name, [self.implementer(name, WORK_DONE)] + self.lists(before, after))
                self.assert_stopped_before_review(name, result, calls, "commit-check")
                self.assertIn("lists none that was not there before it ran", result["reason"])
                self.assertEqual([c["label"] for c in self.after_implementer(name, calls)], ["commits after M1/unit"])

    @per_checked_workflow
    def test_empty_item_diff_is_lost_before_review(self, name):
        empty = dict(listed(), detail="a warning of git")
        result, calls = self.launch(name, [self.implementer(name, WORK_DONE)] + self.lists(listed(), empty))
        self.assert_stopped_before_review(name, result, calls, "commit-check")
        self.assertIn("harness/item diff M1/unit is empty", result["reason"])
        self.assertEqual(result["detail"], "a warning of git")
        self.assertEqual([c["label"] for c in self.after_implementer(name, calls)], ["commits after M1/unit"])

    UNUSABLE = [None, {"exitStatus": 1, "commits": [NEW]}, {"exitStatus": -1, "commits": [NEW]}, {"exitStatus": "0", "commits": [NEW]},
                {"exitStatus": 0.5, "commits": [NEW]}, {"commits": [NEW]}, {"exitStatus": 0}, {"exitStatus": 0, "commits": NEW},
                {"exitStatus": 0, "commits": [NEW[:7]]}, {"exitStatus": 0, "commits": [NEW.upper()]}, {"exitStatus": 0, "commits": [NEW, NEW]},
                {"exitStatus": 0, "commits": [1]}, {"exitStatus": 0, "commits": ["item: no commits"]}, {"exitStatus": 0, "commits": [NEW + " "]}]

    @per_checked_workflow
    def test_only_a_list_the_command_printed_reaches_review(self, name):
        for answer in self.UNUSABLE:
            with self.subTest(answer=answer):
                result, calls = self.launch(name, [self.implementer(name, WORK_DONE)] + self.lists(listed(), answer))
                self.assert_stopped_before_review(name, result, calls, "commit-check")
                self.assertEqual([c["label"] for c in self.after_implementer(name, calls)], ["commits after M1/unit"])

    @per_checked_workflow
    def test_without_the_list_before_it_the_implementer_is_not_launched(self, name):
        for answer in self.UNUSABLE:
            with self.subTest(answer=answer):
                result, calls = self.launch(name, self.lists(answer, listed(NEW)))
                self.assert_stopped_before_review(name, result, calls, "commit-check")
                self.assertEqual(calls[-1]["label"], "commits before M1/unit")
                self.assertEqual([c for c in calls if c["phase"] == "Implement" and c["label"].startswith(COMMIT_CHECKED[name])], [])

    @per_checked_workflow
    def test_a_failure_of_the_command_is_reported_as_one_and_not_as_no_commits(self, name):
        failed = {"exitStatus": 128, "commits": [], "detail": "fatal: bad revision 'main'"}
        result, calls = self.launch(name, [self.implementer(name, WORK_DONE)] + self.lists(listed(), failed))
        self.assert_stopped_before_review(name, result, calls, "commit-check")
        self.assertIn("did not exit with status 0", result["reason"])
        self.assertIn("128", result["reason"])
        self.assertNotIn("is empty", result["reason"])
        self.assertEqual(result["detail"], failed["detail"])

    @per_checked_workflow
    def test_committed_work_with_a_diff_is_reviewed_after_the_check(self, name):
        for critical in (True, False):
            for before in (listed(), listed(EARLIER)):
                with self.subTest(critical=critical, before=before):
                    after_it = listed(*(before["commits"] + [NEW]))
                    result, calls = self.launch(name, [self.implementer(name, WORK_DONE)] + self.lists(before, after_it), critical)
                    self.assertEqual(result["status"], "merged")
                    at = self.implementer_at(name, calls)
                    first = calls[at - 1]
                    self.assertEqual(first["label"], "commits before M1/unit", "the list is taken just before the implementer, after every earlier stage")
                    after = calls[at + 1:]
                    self.assertEqual(after[0]["label"], "commits after M1/unit")
                    self.assertEqual(len([c for c in calls if c["label"].startswith("commits ")]), 2)
                    self.assertTrue(after[1]["label"].startswith("review1 "), "the reviewers follow the check")
                    for check in (first, after[0]):
                        self.assertIn("cd %s and run: %s." % (SHARD, COMMITS_COMMAND), check["prompt"])
                        self.assertIn("do not retry", check["prompt"])
                        self.assertIn("Do not edit anything", check["prompt"])
                        self.assertEqual(check["agentType"], "nashi-helper-critical" if critical else "nashi-helper")
                        self.assertEqual(check["model"], "claude-fable-5-2" if critical else "claude-opus-5-5")
                        self.assertEqual(check["schema"]["required"], ["exitStatus", "commits"])
                        self.assertEqual(check["schema"]["properties"]["exitStatus"]["type"], "integer")
                        self.assertEqual(check["schema"]["properties"]["commits"]["type"], "array")
                        self.assertEqual(check["schema"]["properties"]["commits"]["items"]["type"], "string")
                    # The reviewers read the diff of the commits the check listed.
                    self.assertIn("cd %s && harness/item diff M1/unit" % SHARD, after[1]["prompt"])

    def git(self, repo, *args):
        proc = subprocess.run(GIT + list(args), cwd=repo, env=GIT_ENV, text=True, capture_output=True, timeout=60)
        self.assertEqual(proc.returncode, 0, proc.stderr)
        return proc.stdout

    def commit(self, repo, name, message):
        with open(os.path.join(repo, name), "w") as f:
            f.write(name + "\n")
        self.git(repo, "add", "--", name)
        self.git(repo, "commit", "-q", "-m", message, "--", name)

    def command_of(self, name):
        """The command the workflow's prompt gives the helper."""
        _, calls = self.launch(name, HAS_DIFF)
        commands = set()
        for call in calls:
            if call["label"].startswith("commits "):
                commands.add(re.search(r"cd %s and run: (.*?)\. Set exitStatus" % re.escape(SHARD), call["prompt"]).group(1))
        self.assertEqual(len(commands), 1, name)
        return commands.pop()

    def relayed(self, command, repo):
        """What a helper that follows the prompt relays after running the command in repo with the real harness/item."""
        proc = subprocess.run(["bash", "-c", command], cwd=repo, env=GIT_ENV, text=True, capture_output=True, timeout=60)
        lines = proc.stdout.splitlines()
        status = re.fullmatch(r"exit=(-?[0-9]+)", lines[-1]) if lines else None
        answer = {"exitStatus": int(status.group(1)) if status else -1, "commits": [line for line in lines[:-1] if line]}
        if proc.stderr.strip():
            answer["detail"] = proc.stderr.strip()
        return answer

    def test_the_command_of_the_check_tells_a_unit_with_commits_from_one_without(self):
        commands = {name: self.command_of(name) for name in sorted(COMMIT_CHECKED)}
        self.assertEqual(set(commands.values()), {COMMITS_COMMAND})
        repo = os.path.join(self.tmp.name, "repo")
        os.makedirs(os.path.join(repo, "harness"))
        shutil.copy(os.path.join(ROOT, "harness", "item"), os.path.join(repo, "harness", "item"))
        self.git(repo, "init", "-q", "-b", "main")
        self.git(repo, "add", "--", "harness/item")
        self.git(repo, "commit", "-q", "-m", "[M1][harness] Start", "--", "harness/item")
        self.git(repo, "checkout", "-q", "-b", "shard-9")
        measure = lambda: self.relayed(COMMITS_COMMAND, repo)
        # (what happened, the list before the implementer, the list after it, whether a reviewer may be launched)
        cases = []
        start = measure()
        self.assertEqual(start, listed())
        cases.append(("no commit at all", start, measure(), False))
        with open(os.path.join(repo, "untracked.txt"), "w") as f:
            f.write("written and never committed\n")
        cases.append(("files left uncommitted", start, measure(), False))
        self.commit(repo, "other.txt", "[M1][x] Other unit\n\nBody.\n\nItem: M1/unit-2")
        cases.append(("only another unit's commit", start, measure(), False))
        self.commit(repo, "spec.txt", "[M1][x] Spec of this unit\n\nBody.\n\nItem: M1/unit")
        earlier = measure()
        self.assertEqual(len(earlier["commits"]), 1)
        cases.append(("only the commit of an earlier stage or run, made before the implementer", earlier, measure(), False))
        self.commit(repo, "mine.txt", "[M1][x] This unit\n\nBody.\n\nItem: M1/unit")
        both = measure()
        self.assertEqual(both["commits"][:1], earlier["commits"])
        self.assertEqual(len(both["commits"]), 2)
        cases.append(("a commit of the implementer after one of an earlier stage", earlier, both, True))
        cases.append(("a commit of the implementer in a unit that had none", start, both, True))
        self.git(repo, "branch", "-m", "main", "trunk")
        broken = measure()
        self.assertNotEqual(broken["exitStatus"], 0)
        self.assertEqual(broken["commits"], [])
        cases.append(("harness/item fails", start, broken, False))
        for what, before, after, reviewable in cases:
            for name in sorted(COMMIT_CHECKED):
                with self.subTest(what=what, workflow=name):
                    result, calls = self.launch(name, [self.implementer(name, WORK_DONE)] + self.lists(before, after))
                    if reviewable:
                        self.assertEqual(result["status"], "merged")
                    else:
                        self.assert_stopped_before_review(name, result, calls, "commit-check")
        result, _ = self.launch("task-loop", [self.implementer("task-loop", WORK_DONE)] + self.lists(start, broken))
        self.assertIn("did not exit with status 0", result["reason"])
        self.assertIn("main", result["detail"])

    def test_area_loop_stops_when_the_spec_author_did_not_commit(self):
        spec = dict(CASES["area-loop"][1][0][1], committed=False)
        result, calls = self.launch("area-loop", [["spec ", spec], ["commits spec ", listed()]] + HAS_DIFF)
        self.assertEqual((result["status"], result["stage"]), ("lost", "spec"))
        self.assertIn("committed nothing", result["reason"])
        self.assertEqual([c["label"] for c in calls], ["spec M1/unit", "commits spec M1/unit"])
        self.assertIn("cd %s and run: %s." % (SHARD, COMMITS_COMMAND), calls[1]["prompt"])

    def test_area_loop_goes_on_when_the_spec_of_an_earlier_run_is_committed(self):
        # After waiting-for-oracle or a lost later stage the spec author has nothing left to commit.
        spec = dict(CASES["area-loop"][1][0][1], committed=False)
        result, calls = self.launch("area-loop", [["spec ", spec], ["commits spec ", listed(EARLIER)]] + self.lists(listed(EARLIER), listed(EARLIER, NEW)))
        self.assertEqual(result["status"], "merged")
        labels = [c["label"] for c in calls]
        self.assertEqual(labels[:3], ["spec M1/unit", "commits spec M1/unit", "oracle M1/unit"])

    def test_area_loop_is_lost_at_the_spec_stage_when_the_commits_cannot_be_listed(self):
        spec = dict(CASES["area-loop"][1][0][1], committed=False)
        for answer in self.UNUSABLE:
            with self.subTest(answer=answer):
                result, calls = self.launch("area-loop", [["spec ", spec], ["commits spec ", answer]] + HAS_DIFF)
                self.assertEqual((result["status"], result["stage"]), ("lost", "spec"))
                self.assertTrue(result["reason"])
                self.assertEqual([c["label"] for c in calls], ["spec M1/unit", "commits spec M1/unit"])

    def test_area_loop_does_not_list_the_commits_of_a_spec_author_that_committed(self):
        _, calls = self.launch("area-loop", HAS_DIFF)
        self.assertEqual([c["label"] for c in calls][:2], ["spec M1/unit", "oracle M1/unit"])

    def fixer(self, calls):
        fixers = [c for c in calls if c["phase"] == "Fix"]
        self.assertEqual(len(fixers), 1)
        return fixers[0]

    @per_checked_workflow
    def test_fixer_is_told_to_report_a_must_fix_outside_the_unit(self, name):
        outside = [{"file": "harness/merge-request", "problem": "p", "needed": "n"}]
        verdict = {"fixed": 1, "declined": [], "secondReviewerNewDefects": 0, "outOfScope": outside}
        result, calls = self.launch(name, HAS_DIFF + [["fix ", verdict, "Fix"]])
        fixer = self.fixer(calls)
        prompt = fixer["prompt"]
        for phrase in ("When a must-fix finding names a file outside that, do not edit the file and do not skip the finding silently",
                       "list it under outOfScope", "does not count in fixed"):
            self.assertIn(phrase, prompt)
        scope = re.search(r"This unit covers ([^.]*(?:\.[^ ][^.]*)*)\. When", prompt)
        self.assertIsNotNone(scope)
        self.assertNotIn("undefined", scope.group(1))
        self.assertNotIn("null", scope.group(1))
        expected = {"task-loop": "the paths of the task (p)", "area-loop": "the module UIKit", "burndown": "the module UIKit"}[name]
        self.assertIn(expected, scope.group(1))
        # A defect in a file the unit's own commits changed (a Makefile line, a test list) is the unit's to fix.
        self.assertIn("files the commits of this unit already touch", scope.group(1))
        if name == "area-loop":
            self.assertIn("but never a probe or a golden", scope.group(1))
        schema = fixer["schema"]
        self.assertIn("outOfScope", schema["required"])
        self.assertEqual(schema["properties"]["outOfScope"]["type"], "array")
        self.assertEqual(schema["properties"]["outOfScope"]["items"]["required"], ["file", "problem"])
        for key in ("fixed", "declined", "secondReviewerNewDefects"):
            self.assertIn(key, schema["required"])
        self.assertEqual(result["status"], "merged")
        self.assertEqual(result["outOfScope"], outside, "the supervisor is handed what the fixer could not fix")

    def test_task_without_paths_names_the_unit_s_own_commits_as_its_scope(self):
        args, answers, _ = CASES["task-loop"]
        for paths in ([], None):
            with self.subTest(paths=paths):
                changed = json.loads(json.dumps(args))
                if paths is None:
                    del changed["items"][0]["paths"]
                else:
                    changed["items"][0]["paths"] = paths
                proc = subprocess.run([self.node, self.runner, os.path.join(WORKFLOWS, "task-loop.js"), json.dumps(changed),
                                       json.dumps(HAS_DIFF + [["merge ", MERGED]])], text=True, capture_output=True, timeout=60)
                self.assertEqual(proc.returncode, 0, proc.stderr)
                prompt = self.fixer(json.loads(proc.stdout)["calls"])["prompt"]
                self.assertIn("This unit covers the files the commits of this unit already touch. When", prompt)

    @per_checked_workflow
    def test_usage_text_says_what_lost_and_out_of_scope_mean(self, name):
        with open(os.path.join(WORKFLOWS, name + ".js")) as f:
            usage = [line for line in f.read().splitlines() if line.startswith("  whenToUse: ")]
        self.assertEqual(len(usage), 1)
        self.assertIn("or the implementer left no commit for the reviewers to read", usage[0])
        self.assertIn("carries outOfScope", usage[0])


# ---- Baseline areas (PROMPT_AMENDMENTS.md item 24) ----
AREA = "Foundation/IndexSet"
BASELINE_ITEM = {"id": AREA, "module": "Foundation", "critical": False, "reviewers": 1, "sampled": False, "baseline": True}
SPEC_DONE = {"specMemo": "docs/spec/Foundation/IndexSet.md", "publicProbeCount": 4, "holdoutProbeCount": 1, "committed": True}
ORACLE_DONE = {"goldens": 5, "quarantined": [], "rejected": [], "oracleReachable": True}
BASELINE_MERGE = 'harness/merge-request --item Foundation/IndexSet --reviewers 1 --area Foundation/IndexSet --baseline --json; echo "exit=$?"'
PLAIN_MERGE = 'harness/merge-request --item Foundation/IndexSet --reviewers 1 --area Foundation/IndexSet --json; echo "exit=$?"'
STATE_COMMAND = 'tools/conform --holdout --no-write --json --filter Foundation/IndexSet; echo "exit=$?"'
FAILING_COMMAND = 'tools/conform --no-write --filter Foundation/IndexSet; echo "exit=$?"'
FAILING_IDS = ["Foundation/IndexSet/shift_basic", "Foundation/IndexSet/filtered_empty"]
FAILING = {"exitStatus": 1, "failing": FAILING_IDS, "detail": "conform: 255/257 PASS (1 FAIL, 1 TRAP); not everything passes"}
ALL_PASS = {"exitStatus": 0, "failing": []}


def state(public=4, holdout=1, public_without=0, holdout_without=0, **changed):
    return dict({"exitStatus": 1, "printedJson": True, "publicProbes": public, "holdoutProbes": holdout,
                 "publicWithoutGolden": public_without, "holdoutWithoutGolden": holdout_without}, **changed)


def finding(file, problem, must_fix=True):
    return {"file": file, "kind": "spec-mismatch", "mustFix": must_fix, "problem": problem}


PUBLIC_PROBE = finding("conformance/probes/Foundation/IndexSet/shift_basic.swift", "PROBLEM-IN-A-PUBLIC-PROBE")
HELD_PROBE = finding("conformance/holdout/Foundation/IndexSet/held.swift", "PROBLEM-IN-A-HOLDOUT-PROBE")
GOLDEN = finding("conformance/goldens/Foundation/IndexSet/shift_basic.json", "PROBLEM-IN-A-GOLDEN")
MISSING_PROBE = finding("conformance/probes/Foundation/IndexSet/", "PROBLEM-OF-A-MISSING-PROBE")
MEMO = finding("docs/spec/Foundation/IndexSet.md", "PROBLEM-IN-THE-MEMO")
API_DOCS = finding("api-docs/Foundation.json", "PROBLEM-IN-API-DOCS", must_fix=False)
PROBE_FIXED = {"fixed": 2, "declined": [{"problem": "p", "why": "w"}], "changedProbes": ["Foundation/IndexSet/shift_basic", "Foundation/IndexSet/held"],
               "committed": True}
FIXED = {"fixed": 1, "declined": [], "secondReviewerNewDefects": 0, "outOfScope": [{"file": "harness/item", "problem": "p"}]}
IMPLEMENTERS = ("nashi-implementer", "nashi-implementer-critical")
FIXERS = ("nashi-fixer", "nashi-fixer-critical")


class WorkflowBaselineTest(unittest.TestCase):
    """What area-loop does with an item that tools/next-work returned with baseline true."""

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

    # A first run: the unit holds no commit before the spec author and two when the reviewer comes.
    FRESH = [["commits held ", listed()], ["commits review ", listed(EARLIER, NEW)], ["spec ", SPEC_DONE], ["oracle ", ORACLE_DONE],
             ["failing ", FAILING], ["merge ", MERGED], ["revert ", REVERTED]]
    # A retry: an earlier run left its spec and golden commits in the shard.
    RETRY = [["commits held ", listed(EARLIER, NEW)], ["state ", state()], ["commits review ", listed(EARLIER, NEW)],
             ["failing ", FAILING], ["merge ", MERGED], ["revert ", REVERTED]]

    def launch(self, extra, item=None, base=None):
        """Runs area-loop on one item with the answers of extra first; returns (its result, the calls)."""
        args = {"milestone": "M1", "shardDir": SHARD, "items": [dict(BASELINE_ITEM, **(item or {}))]}
        answers = extra + (self.FRESH if base is None else base)
        proc = subprocess.run([self.node, self.runner, os.path.join(WORKFLOWS, "area-loop.js"), json.dumps(args), json.dumps(answers)],
                              text=True, capture_output=True, timeout=60)
        self.assertEqual(proc.returncode, 0, proc.stderr)
        out = json.loads(proc.stdout)
        self.assertEqual(len(out["result"]), 1)
        self.assertEqual(out["result"][0]["id"], AREA)
        return out["result"][0], out["calls"]

    def labels(self, calls):
        return [c["label"] for c in calls]

    def one(self, calls, prefix):
        found = [c for c in calls if c["label"].startswith(prefix)]
        self.assertEqual(len(found), 1, "%s: %s" % (prefix, self.labels(calls)))
        return found[0]

    def assert_no_implementer(self, calls):
        for call in calls:
            self.assertNotIn(call["agentType"], IMPLEMENTERS, call["label"])
            self.assertNotEqual(call["phase"], "Implement", call["label"])
            self.assertFalse(call["label"].startswith("impl "), call["label"])
            self.assertNotIn("implement until every public probe passes", call["prompt"])

    def assert_not_merged(self, result, calls, status, stage=None):
        self.assertEqual(result["status"], status, result)
        if stage is not None:
            self.assertEqual(result["stage"], stage, result)
            self.assertTrue(result["reason"], result)
        self.assertEqual([c for c in calls if "harness/merge-request" in c["prompt"]], [], "the merge queue was asked")

    # The stages of a baseline area

    def test_a_baseline_area_runs_no_implementer_and_merges_through_the_baseline_gate(self):
        result, calls = self.launch([])
        self.assertEqual(self.labels(calls), ["commits held " + AREA, "spec " + AREA, "oracle " + AREA, "commits review " + AREA,
                                              "review1 " + AREA, "failing " + AREA, "merge " + AREA])
        self.assert_no_implementer(calls)
        self.assertEqual((result["status"], result["baseline"], result["module"], result["reviewers"]), ("merged", True, "Foundation", 1))
        merge = self.one(calls, "merge ")
        self.assertIn("cd %s and run: %s. Set exitStatus to the number after" % (SHARD, BASELINE_MERGE), merge["prompt"])
        self.assertEqual(merge["prompt"].count("harness/merge-request"), 1)
        self.assertEqual(merge["prompt"].count("--baseline"), 1)

    def test_an_area_that_is_not_a_baseline_area_is_judged_as_it_was(self):
        for item in ({"baseline": False}, None):
            with self.subTest(item=item):
                args_item = dict(BASELINE_ITEM, **(item or {}))
                if item is None:
                    del args_item["baseline"]
                args = {"milestone": "M1", "shardDir": SHARD, "items": [args_item]}
                answers = [["spec ", SPEC_DONE], ["merge ", MERGED]] + HAS_DIFF
                proc = subprocess.run([self.node, self.runner, os.path.join(WORKFLOWS, "area-loop.js"), json.dumps(args), json.dumps(answers)],
                                      text=True, capture_output=True, timeout=60)
                self.assertEqual(proc.returncode, 0, proc.stderr)
                out = json.loads(proc.stdout)
                result, calls = out["result"][0], out["calls"]
                self.assertEqual(self.labels(calls), ["spec " + AREA, "oracle " + AREA, "commits before " + AREA, "impl " + AREA, "commits after " + AREA,
                                                      "review1 " + AREA, "fix " + AREA, "merge " + AREA])
                self.assertEqual(result["status"], "merged")
                self.assertNotIn("baseline", result)
                self.assertNotIn("failingPublicProbes", result)
                merge = self.one(calls, "merge ")
                self.assertIn("cd %s and run: %s. Set exitStatus" % (SHARD, PLAIN_MERGE), merge["prompt"])
                self.assertNotIn("--baseline", merge["prompt"])
                self.assertIn(self.one(calls, "impl ")["agentType"], IMPLEMENTERS)
                self.assertIn('nashiUnimplemented("<Type.member>")', self.one(calls, "spec ")["prompt"])

    def test_a_baseline_flag_that_is_not_a_boolean_stops_the_item(self):
        for value in ("true", 1, None, "baseline"):
            with self.subTest(value=value):
                result, calls = self.launch([], item={"baseline": value})
                self.assertEqual((result["status"], result["stage"]), ("lost", "arguments"))
                self.assertIn("baseline must be true or false", result["reason"])
                self.assertEqual(calls, [])

    def test_the_spec_author_of_a_baseline_area_writes_no_declarations(self):
        _, calls = self.launch([])
        spec = self.one(calls, "spec ")
        self.assertEqual((spec["agentType"], spec["phase"]), ("nashi-spec-author", "Spec and probes"))
        for phrase in ("steps 2–4 of PROMPT.md §7.6 for the baseline API area Foundation/IndexSet (PROMPT_AMENDMENTS item 24)",
                       "The module Foundation has no target in Package.swift", "write no declarations and nothing under Sources/",
                       "conformance/holdout/", 'trailer "Item: Foundation/IndexSet"'):
            self.assertIn(phrase, spec["prompt"])
        self.assertNotIn("nashiUnimplemented", spec["prompt"])
        self.assertNotIn("harness/build-request", spec["prompt"])
        self.assertNotIn("An earlier run of this unit", spec["prompt"])

    def test_an_area_without_probes_in_both_sets_is_sendback_and_reverted(self):
        for counts in ({"publicProbeCount": 0}, {"holdoutProbeCount": 0}):
            with self.subTest(counts=counts):
                result, calls = self.launch([["spec ", dict(SPEC_DONE, **counts)]])
                self.assert_not_merged(result, calls, "sendback")
                self.assertIs(result["reverted"], True)
                self.assertEqual(self.labels(calls), ["commits held " + AREA, "spec " + AREA, "revert " + AREA])

    def test_a_spec_author_without_an_answer_or_a_commit_loses_the_unit(self):
        result, calls = self.launch([["spec ", None]])
        self.assert_not_merged(result, calls, "lost")
        self.assertEqual(result["stage"], "spec")
        result, calls = self.launch([["spec ", dict(SPEC_DONE, committed=False)]])
        self.assert_not_merged(result, calls, "lost", "spec")
        self.assertIn("committed nothing", result["reason"])
        self.assertEqual(self.labels(calls), ["commits held " + AREA, "spec " + AREA])

    def test_an_oracle_that_cannot_be_reached_leaves_the_item_waiting(self):
        result, calls = self.launch([["oracle ", dict(ORACLE_DONE, oracleReachable=False)]])
        self.assert_not_merged(result, calls, "waiting-for-oracle")
        self.assertEqual(self.labels(calls)[-1], "oracle " + AREA)
        self.assertIs(result["baseline"], True)

    def test_probes_the_oracle_rejects_go_to_the_spec_author(self):
        rejected = dict(ORACLE_DONE, rejected=[{"probe": "Foundation/IndexSet/x", "reason": "build error"}])
        result, calls = self.launch([["oracle ", rejected], ["probe-fix ", ORACLE_DONE]])
        self.assertEqual(result["status"], "merged")
        repair = self.one(calls, "probe-fix ")
        self.assertEqual(repair["agentType"], "nashi-spec-author")
        self.assertEqual(self.labels(calls)[2:4], ["oracle " + AREA, "probe-fix " + AREA])

    # The review

    def test_the_reviewer_is_given_the_spec_and_probe_commits(self):
        _, calls = self.launch([])
        at = self.labels(calls).index("review1 " + AREA)
        check, review = calls[at - 1], calls[at]
        self.assertEqual(check["label"], "commits review " + AREA)
        self.assertIn("cd %s and run: harness/item commits %s; echo \"exit=$?\"." % (SHARD, AREA), check["prompt"])
        self.assertEqual((review["agentType"], review["phase"]), ("nashi-reviewer", "Review"))
        for phrase in ("cd %s && harness/item diff %s" % (SHARD, AREA), "spec memo docs/spec/Foundation/IndexSet.md",
                       "the unit is the spec memo, the api-docs entries, the probes, and their goldens, and there is no implementation",
                       "PROMPT_AMENDMENTS item 24", "A golden that the oracle did not write", "anything written under Sources/",
                       "That a probe fails or traps on Linux is not a finding", "Do not fix anything."):
            self.assertIn(phrase, review["prompt"])

    def test_a_unit_without_commits_is_lost_before_the_review(self):
        for answer in [listed()] + WorkflowCommitCheckTest.UNUSABLE:
            with self.subTest(answer=answer):
                result, calls = self.launch([["commits review ", answer]])
                self.assert_not_merged(result, calls, "lost", "commit-check")
                self.assertEqual(self.labels(calls)[-1], "commits review " + AREA)
                self.assertEqual([c for c in calls if c["phase"] == "Review" and not c["label"].startswith("commits ")], [])

    def test_a_reviewer_without_an_answer_loses_the_unit(self):
        result, calls = self.launch([["review1 ", None]])
        self.assert_not_merged(result, calls, "lost", None)
        self.assertEqual(result["stage"], "review")
        self.assertEqual(self.labels(calls)[-1], "review1 " + AREA)

    def test_without_findings_nobody_fixes(self):
        _, calls = self.launch([])
        self.assertEqual([c["label"] for c in calls if c["phase"] == "Fix"], [])

    # Findings: probes are never the fixer's

    def test_probe_findings_go_to_the_spec_author_and_the_rest_to_the_fixer(self):
        found = [PUBLIC_PROBE, MEMO, HELD_PROBE, GOLDEN, API_DOCS, MISSING_PROBE]
        result, calls = self.launch([["review1 ", {"findings": found}], ["probe-review ", PROBE_FIXED], ["oracle-again ", ORACLE_DONE], ["fix ", FIXED, "Fix"]])
        self.assertEqual(self.labels(calls), ["commits held " + AREA, "spec " + AREA, "oracle " + AREA, "commits review " + AREA, "review1 " + AREA,
                                              "probe-review " + AREA, "oracle-again " + AREA, "fix " + AREA, "failing " + AREA, "merge " + AREA])
        author, fixer = self.one(calls, "probe-review "), self.one(calls, "fix ")
        self.assertEqual((author["agentType"], author["phase"]), ("nashi-spec-author", "Fix"))
        self.assertEqual((fixer["agentType"], fixer["phase"]), ("nashi-fixer", "Fix"))
        in_probes = ("PROBLEM-IN-A-PUBLIC-PROBE", "PROBLEM-IN-A-HOLDOUT-PROBE", "PROBLEM-IN-A-GOLDEN", "PROBLEM-OF-A-MISSING-PROBE")
        elsewhere = ("PROBLEM-IN-THE-MEMO", "PROBLEM-IN-API-DOCS")
        for problem in in_probes:
            self.assertIn(problem, author["prompt"])
            self.assertNotIn(problem, fixer["prompt"])
        for problem in elsewhere:
            self.assertIn(problem, fixer["prompt"])
            self.assertNotIn(problem, author["prompt"])
        for phrase in ("Do not edit, add, or delete a probe or a golden", "write nothing under Sources/", "but never a probe or a golden",
                       "list it under outOfScope", "Then run make check and commit."):
            self.assertIn(phrase, fixer["prompt"])
        for phrase in ("never so that it passes on Linux", "Never edit, add, or delete a golden, and delete no probe",
                       "List under changedProbes"):
            self.assertIn(phrase, author["prompt"])
        self.assertEqual(result["status"], "merged")
        self.assertEqual(result["findings"], found)
        self.assertEqual((result["fixed"], result["declined"], result["outOfScope"]), (3, PROBE_FIXED["declined"], FIXED["outOfScope"]))

    def test_no_agent_that_may_be_a_fixer_is_ever_given_a_probe_finding(self):
        for critical in (False, True):
            for found in ([PUBLIC_PROBE], [HELD_PROBE, GOLDEN], [MISSING_PROBE, PUBLIC_PROBE]):
                with self.subTest(critical=critical, found=found):
                    result, calls = self.launch([["review1 ", {"findings": found}], ["probe-review ", PROBE_FIXED], ["oracle-again ", ORACLE_DONE]],
                                                item={"critical": critical})
                    self.assertEqual(result["status"], "merged")
                    self.assertEqual([c["label"] for c in calls if c["agentType"] in FIXERS], [])
                    self.assertEqual([c["label"] for c in calls if c["phase"] == "Fix"], ["probe-review " + AREA])
                    self.assertEqual(result["outOfScope"], [])
        result, calls = self.launch([["review1 ", {"findings": [MEMO, PUBLIC_PROBE]}], ["probe-review ", PROBE_FIXED], ["oracle-again ", ORACLE_DONE],
                                     ["fix ", FIXED, "Fix"]], item={"critical": True})
        fixer = self.one(calls, "fix ")
        self.assertEqual(fixer["agentType"], "nashi-fixer-critical")
        self.assertNotIn("PROBLEM-IN-A-PUBLIC-PROBE", fixer["prompt"])

    def test_findings_outside_the_probes_alone_launch_no_spec_author_and_no_oracle(self):
        result, calls = self.launch([["review1 ", {"findings": [MEMO]}], ["fix ", FIXED, "Fix"]])
        self.assertEqual(result["status"], "merged")
        self.assertEqual([c["label"] for c in calls if c["phase"] == "Fix"], ["fix " + AREA])
        self.assertEqual([c for c in calls if c["label"].startswith(("probe-review ", "oracle-again "))], [])

    def test_the_changed_probes_go_to_the_oracle_again(self):
        _, calls = self.launch([["review1 ", {"findings": [PUBLIC_PROBE]}], ["probe-review ", PROBE_FIXED], ["oracle-again ", ORACLE_DONE]])
        labels = self.labels(calls)
        self.assertEqual(labels.index("oracle-again " + AREA), labels.index("probe-review " + AREA) + 1)
        again = self.one(calls, "oracle-again ")
        self.assertEqual((again["agentType"], again["phase"]), ("nashi-helper", "Oracle"))
        self.assertIn("harness/oracle-request", again["prompt"])
        self.assertIn(json.dumps(PROBE_FIXED["changedProbes"], separators=(",", ":")), again["prompt"])
        self.assertIn("Commit the goldens the oracle daemon wrote, without changing them", again["prompt"])

    def test_without_a_changed_probe_the_oracle_is_not_asked_again(self):
        result, calls = self.launch([["review1 ", {"findings": [PUBLIC_PROBE]}], ["probe-review ", dict(PROBE_FIXED, changedProbes=[], fixed=0)]])
        self.assertEqual(result["status"], "merged")
        self.assertEqual([c for c in calls if c["label"].startswith("oracle-again ")], [])

    # A must-fix finding in a golden: only the oracle can answer it

    HELD_GOLDEN = finding("conformance/goldens/_holdout/Foundation/IndexSet/held.json", "PROBLEM-IN-A-HOLDOUT-GOLDEN")
    NOTHING_DONE = {"fixed": 0, "declined": [], "changedProbes": [], "committed": False}

    def test_a_golden_with_a_must_fix_finding_is_written_again_by_the_oracle_whatever_the_spec_author_answers(self):
        declined = dict(self.NOTHING_DONE, declined=[{"problem": "PROBLEM-IN-A-GOLDEN", "why": "w"}])
        for answer in (self.NOTHING_DONE, declined):
            for found, ids in (([GOLDEN], ["Foundation/IndexSet/shift_basic"]),
                               ([dict(GOLDEN, file="/shards/shard-9/" + GOLDEN["file"])], ["Foundation/IndexSet/shift_basic"]),
                               ([self.HELD_GOLDEN, GOLDEN], ["Foundation/IndexSet/held", "Foundation/IndexSet/shift_basic"]),
                               ([GOLDEN, dict(GOLDEN, problem="ANOTHER")], ["Foundation/IndexSet/shift_basic"] * 2)):
                with self.subTest(answer=answer, found=found):
                    result, calls = self.launch([["review1 ", {"findings": found}], ["probe-review ", answer], ["oracle-again ", ORACLE_DONE]])
                    labels = self.labels(calls)
                    self.assertEqual(labels[-4:], ["probe-review " + AREA, "oracle-again " + AREA, "failing " + AREA, "merge " + AREA])
                    again = self.one(calls, "oracle-again ")
                    self.assertEqual((again["agentType"], again["phase"]), ("nashi-helper", "Oracle"))
                    self.assertIn("has a golden that the review found not to be the oracle's", again["prompt"])
                    self.assertIn("harness/oracle-request", again["prompt"])
                    self.assertIn("Commit the goldens the oracle daemon wrote, without changing them", again["prompt"])
                    listed_ids = json.loads(again["prompt"].split("writes every one of these goldens again: ")[1].split(" with harness/oracle-request")[0])
                    self.assertEqual(sorted(listed_ids), sorted(set(ids)))
                    self.assertEqual(result["status"], "merged")
                    self.assertEqual([c["label"] for c in calls if c["agentType"] in FIXERS], [])

    def test_the_golden_s_probe_joins_the_changed_probes_once(self):
        answer = dict(PROBE_FIXED, changedProbes=["Foundation/IndexSet/held", "Foundation/IndexSet/shift_basic"])
        _, calls = self.launch([["review1 ", {"findings": [PUBLIC_PROBE, HELD_PROBE, GOLDEN]}], ["probe-review ", answer], ["oracle-again ", ORACLE_DONE]])
        self.assertIn(json.dumps(answer["changedProbes"], separators=(",", ":")), self.one(calls, "oracle-again ")["prompt"])
        other = dict(PROBE_FIXED, changedProbes=["Foundation/IndexSet/held"])
        _, calls = self.launch([["review1 ", {"findings": [HELD_PROBE, GOLDEN]}], ["probe-review ", other], ["oracle-again ", ORACLE_DONE]])
        self.assertIn(json.dumps(["Foundation/IndexSet/held", "Foundation/IndexSet/shift_basic"], separators=(",", ":")),
                      self.one(calls, "oracle-again ")["prompt"])

    def test_an_oracle_that_does_not_write_the_golden_again_stops_the_unit(self):
        review = [["review1 ", {"findings": [GOLDEN]}], ["probe-review ", self.NOTHING_DONE]]
        result, calls = self.launch(review + [["oracle-again ", dict(ORACLE_DONE, oracleReachable=False)]])
        self.assert_not_merged(result, calls, "waiting-for-oracle")
        result, calls = self.launch(review + [["oracle-again ", None]])
        self.assert_not_merged(result, calls, "lost")
        self.assertEqual(result["stage"], "oracle-again")

    def test_a_golden_finding_that_need_not_be_fixed_asks_no_oracle(self):
        found = [dict(GOLDEN, mustFix=False)]
        result, calls = self.launch([["review1 ", {"findings": found}], ["probe-review ", self.NOTHING_DONE]])
        self.assertEqual(result["status"], "merged")
        self.assertEqual([c for c in calls if c["label"].startswith("oracle-again ")], [])

    def test_a_must_fix_finding_in_a_golden_the_oracle_cannot_be_asked_for_is_sendback_and_reverted(self):
        for file in ("conformance/goldens/Foundation/IndexSet/", "conformance/goldens/Foundation/IndexSet/shift_basic.txt",
                     "conformance/goldens/Foundation/IndexSet/sub/shift_basic.json", "conformance/goldens/Foundation/IndexSet/.json",
                     "conformance/goldens/Foundation/Data/count.json", "conformance/goldens/_holdout/Foundation/Data/count.json",
                     "conformance/goldens/Foundation/IndexSetX/a.json", "conformance/goldens/Foundation/IndexSet/a b.json"):
            with self.subTest(file=file):
                found = [GOLDEN, dict(GOLDEN, file=file), MEMO]
                result, calls = self.launch([["review1 ", {"findings": found}]])
                self.assert_not_merged(result, calls, "sendback")
                self.assertIn("must-fix finding in a golden that is not the golden of one probe of " + AREA, result["reason"])
                self.assertIn(json.dumps(file), result["reason"])
                self.assertNotIn("shift_basic.json\"]", result["reason"].replace(json.dumps(file), ""))
                self.assertIs(result["reverted"], True)
                self.assertEqual(result["findings"], found)
                self.assertEqual(self.labels(calls)[-2:], ["review1 " + AREA, "revert " + AREA])
                self.assertEqual([c["label"] for c in calls if c["phase"] in ("Fix", "Oracle") and c["label"].startswith(("probe-review ", "fix ", "oracle-again "))], [])

    # A must-fix finding in a probe is fixed or declined, never left out

    def test_a_spec_author_that_leaves_a_must_fix_probe_finding_unanswered_loses_the_unit(self):
        unanswered = [([PUBLIC_PROBE], self.NOTHING_DONE),
                      ([PUBLIC_PROBE, HELD_PROBE, MISSING_PROBE], dict(self.NOTHING_DONE, fixed=1, declined=[{"problem": "p", "why": "w"}])),
                      ([PUBLIC_PROBE, GOLDEN], self.NOTHING_DONE),
                      ([PUBLIC_PROBE], dict(self.NOTHING_DONE, fixed=-1, declined=[{"problem": "p", "why": "w"}] * 2)),
                      ([PUBLIC_PROBE], dict(self.NOTHING_DONE, fixed="1")), ([PUBLIC_PROBE], dict(self.NOTHING_DONE, fixed=1, declined="none"))]
        for found, answer in unanswered:
            with self.subTest(found=found, answer=answer):
                result, calls = self.launch([["review1 ", {"findings": found}], ["probe-review ", answer]])
                self.assert_not_merged(result, calls, "lost", "probe-review")
                self.assertIn("accounts for fewer than the 1 must-fix findings" if len(found) < 3 else "accounts for fewer than the 3 must-fix findings",
                              result["reason"])
                self.assertEqual(self.labels(calls)[-1], "probe-review " + AREA)

    def test_every_must_fix_probe_finding_fixed_or_declined_goes_on_to_the_merge(self):
        answered = [([PUBLIC_PROBE], dict(self.NOTHING_DONE, declined=[{"problem": "p", "why": "w"}])),
                    ([PUBLIC_PROBE, HELD_PROBE], dict(self.NOTHING_DONE, fixed=1, declined=[{"problem": "p", "why": "w"}])),
                    ([dict(PUBLIC_PROBE, mustFix=False)], self.NOTHING_DONE)]
        for found, answer in answered:
            with self.subTest(found=found, answer=answer):
                result, _ = self.launch([["review1 ", {"findings": found}], ["probe-review ", answer]])
                self.assertEqual(result["status"], "merged")

    def test_the_second_oracle_pass_can_stop_the_unit_like_the_first(self):
        review = [["review1 ", {"findings": [PUBLIC_PROBE]}], ["probe-review ", PROBE_FIXED]]
        result, calls = self.launch(review + [["oracle-again ", dict(ORACLE_DONE, oracleReachable=False)]])
        self.assert_not_merged(result, calls, "waiting-for-oracle")
        result, calls = self.launch(review + [["oracle-again ", None]])
        self.assert_not_merged(result, calls, "lost")
        self.assertEqual(result["stage"], "oracle-again")
        rejected = dict(ORACLE_DONE, rejected=[{"probe": "Foundation/IndexSet/shift_basic", "reason": "build error"}])
        result, calls = self.launch(review + [["oracle-again ", rejected], ["probe-refix ", ORACLE_DONE]])
        self.assertEqual(result["status"], "merged")
        self.assertEqual(self.one(calls, "probe-refix ")["agentType"], "nashi-spec-author")
        result, calls = self.launch(review + [["oracle-again ", rejected], ["probe-refix ", dict(ORACLE_DONE, oracleReachable=False)]])
        self.assert_not_merged(result, calls, "waiting-for-oracle")

    def test_a_spec_author_whose_answer_cannot_be_used_loses_the_unit(self):
        for answer in (None, dict(PROBE_FIXED, changedProbes="Foundation/IndexSet/a"), dict(PROBE_FIXED, changedProbes=["UIKit/UIView/a"]),
                       dict(PROBE_FIXED, changedProbes=[7])):
            with self.subTest(answer=answer):
                result, calls = self.launch([["review1 ", {"findings": [PUBLIC_PROBE, MEMO]}], ["probe-review ", answer]])
                self.assert_not_merged(result, calls, "lost")
                self.assertEqual(result["stage"], "probe-review")
                self.assertEqual(self.labels(calls)[-1], "probe-review " + AREA)

    def test_a_fixer_without_an_answer_loses_the_unit(self):
        result, calls = self.launch([["review1 ", {"findings": [MEMO]}], ["fix ", None, "Fix"]])
        self.assert_not_merged(result, calls, "lost")
        self.assertEqual(result["stage"], "fix")

    # The failing public probes

    def test_the_result_carries_the_failing_public_probes(self):
        result, calls = self.launch([])
        self.assertEqual(result["status"], "merged")
        self.assertEqual(result["failingPublicProbes"], FAILING_IDS)
        helper = self.one(calls, "failing ")
        self.assertEqual((helper["agentType"], helper["phase"]), ("nashi-helper", "Judge"))
        self.assertIn("cd %s and run: %s. Set exitStatus" % (SHARD, FAILING_COMMAND), helper["prompt"])
        self.assertNotIn("--holdout", helper["prompt"])
        for phrase in ('"FAIL " or "TRAP "', "Do not edit anything", "do not retry"):
            self.assertIn(phrase, helper["prompt"])
        self.assertEqual(self.labels(calls)[-2:], ["failing " + AREA, "merge " + AREA], "taken after every fix and just before the merge")

    def test_an_area_in_which_everything_passes_carries_an_empty_list(self):
        for answer in (ALL_PASS, {"exitStatus": 1, "failing": []}):
            with self.subTest(answer=answer):
                result, _ = self.launch([["failing ", answer]])
                self.assertEqual((result["status"], result["failingPublicProbes"]), ("merged", []))

    def test_failing_probes_that_are_not_known_lose_the_unit_before_the_merge(self):
        unusable = [None, dict(FAILING, exitStatus=2), dict(FAILING, exitStatus=3), dict(FAILING, exitStatus=-1), dict(FAILING, exitStatus="1"),
                    {"exitStatus": 1}, dict(FAILING, failing="Foundation/IndexSet/a"), dict(FAILING, failing=["UIKit/UIView/a"]),
                    dict(FAILING, failing=["Foundation/IndexSet"]), dict(FAILING, failing=["Foundation/IndexSet/"]),
                    dict(FAILING, failing=["Foundation/IndexSet/a b"]), dict(FAILING, failing=["Foundation/IndexSet/a/b"]),
                    dict(FAILING, failing=["FAIL Foundation/IndexSet/a"]), dict(FAILING, failing=["Foundation/IndexSet/a"] * 2),
                    dict(FAILING, failing=[3]), dict(FAILING, exitStatus=0)]
        for answer in unusable:
            with self.subTest(answer=answer):
                result, calls = self.launch([["failing ", answer]])
                self.assert_not_merged(result, calls, "lost", "baseline-results")
                self.assertNotIn("failingPublicProbes", result)
                self.assertEqual(self.labels(calls)[-1], "failing " + AREA)

    def test_every_outcome_of_the_merge_keeps_the_list(self):
        for merge, status in ((MERGED, "merged"), (SENDBACK, "sendback"), (REFUSED, "refused"), (NO_JSON, "lost"), (None, "lost")):
            with self.subTest(status=status):
                result, calls = self.launch([["merge ", merge]])
                self.assertEqual(result["status"], status)
                self.assertEqual(result["failingPublicProbes"], FAILING_IDS)
                self.assertIs(result["baseline"], True)
                reverts = [c for c in calls if "harness/item revert" in c["prompt"]]
                self.assertEqual(len(reverts), 1 if status == "sendback" else 0)
                if status == "sendback":
                    self.assertIs(result["reverted"], True)

    # A retry continues from the commits of the earlier run

    def test_a_retry_whose_spec_and_goldens_are_committed_writes_neither_again(self):
        result, calls = self.launch([], base=self.RETRY)
        self.assertEqual(self.labels(calls), ["commits held " + AREA, "state " + AREA, "commits review " + AREA, "review1 " + AREA,
                                              "failing " + AREA, "merge " + AREA])
        for call in calls:
            self.assertNotEqual(call["agentType"], "nashi-spec-author", call["label"])
            self.assertNotIn("harness/oracle-request", call["prompt"], call["label"])
        self.assert_no_implementer(calls)
        self.assertEqual((result["status"], result["failingPublicProbes"]), ("merged", FAILING_IDS))
        self.assertIn(BASELINE_MERGE, self.one(calls, "merge ")["prompt"])
        self.assertIn("the spec memo of the area under docs/spec/Foundation/", self.one(calls, "review1 ")["prompt"])

    def test_the_state_of_a_retry_is_read_with_the_comparator(self):
        _, calls = self.launch([], base=self.RETRY)
        helper = self.one(calls, "state ")
        self.assertEqual((helper["agentType"], helper["phase"]), ("nashi-helper", "Spec and probes"))
        self.assertIn("cd %s and run: %s. Set exitStatus" % (SHARD, STATE_COMMAND), helper["prompt"])
        for phrase in ('the member "Foundation/IndexSet" of its member "areas"', "publicProbes is public.total", "publicWithoutGolden is public.no_golden",
                       "holdoutProbes is holdout.total", "holdoutWithoutGolden is holdout.no_golden", "Report nothing else of the holdout",
                       "Do not edit anything", "do not retry"):
            self.assertIn(phrase, helper["prompt"])
        self.assertEqual(sorted(helper["schema"]["required"]),
                         sorted(["exitStatus", "printedJson", "publicProbes", "holdoutProbes", "publicWithoutGolden", "holdoutWithoutGolden"]))

    def test_a_first_run_does_not_ask_for_the_state(self):
        _, calls = self.launch([])
        self.assertEqual([c for c in calls if c["label"].startswith("state ")], [])

    def test_a_retry_whose_goldens_are_missing_asks_the_oracle_and_not_the_spec_author(self):
        for counts in (dict(public_without=2), dict(holdout_without=1), dict(public_without=4, holdout_without=1)):
            with self.subTest(counts=counts):
                result, calls = self.launch([["state ", state(**counts)], ["oracle ", ORACLE_DONE]], base=self.RETRY)
                self.assertEqual(self.labels(calls), ["commits held " + AREA, "state " + AREA, "oracle " + AREA, "commits review " + AREA,
                                                      "review1 " + AREA, "failing " + AREA, "merge " + AREA])
                self.assertEqual(result["status"], "merged")
                oracle = self.one(calls, "oracle ")
                self.assertIn("that has no golden of its present source", oracle["prompt"])
                self.assertIn("harness/oracle-request", oracle["prompt"])

    def test_a_retry_without_probes_in_both_sets_has_the_spec_author_continue(self):
        for counts in (dict(public=0, holdout=0), dict(public=3, holdout=0), dict(public=0, holdout=2)):
            with self.subTest(counts=counts):
                result, calls = self.launch([["state ", state(**counts)], ["spec ", SPEC_DONE], ["oracle ", ORACLE_DONE]], base=self.RETRY)
                self.assertEqual(self.labels(calls)[:4], ["commits held " + AREA, "state " + AREA, "spec " + AREA, "oracle " + AREA])
                self.assertEqual(result["status"], "merged")
                spec = self.one(calls, "spec ")
                for phrase in ("An earlier run of this unit left 2 commits in the shard under the same trailer", "write only what is missing",
                               "do not write again or rewrite a memo, an api-docs entry, or a probe that is already committed"):
                    self.assertIn(phrase, spec["prompt"])
        # Its spec author has nothing left to commit: the unit goes on with what it holds.
        result, calls = self.launch([["state ", state(public=0, holdout=0)], ["spec ", dict(SPEC_DONE, committed=False)], ["oracle ", ORACLE_DONE]],
                                    base=self.RETRY)
        self.assertEqual(result["status"], "merged")

    def test_a_retry_whose_state_is_not_known_is_lost_and_writes_nothing(self):
        unusable = [None, state(exitStatus=2), state(exitStatus=3), state(exitStatus=-1), state(exitStatus="0"), state(printedJson=False),
                    state(public=-1), state(holdout=1.5), state(public="4"), state(public_without=5), state(holdout_without=2),
                    {"exitStatus": 1, "printedJson": True, "publicProbes": 4, "holdoutProbes": 1}]
        for answer in unusable:
            with self.subTest(answer=answer):
                result, calls = self.launch([["state ", answer]], base=self.RETRY)
                self.assert_not_merged(result, calls, "lost", "state")
                self.assertEqual(self.labels(calls), ["commits held " + AREA, "state " + AREA])

    def test_a_list_of_held_commits_that_cannot_be_had_is_lost_before_anything_is_written(self):
        for answer in WorkflowCommitCheckTest.UNUSABLE:
            with self.subTest(answer=answer):
                result, calls = self.launch([["commits held ", answer]])
                self.assert_not_merged(result, calls, "lost", "commit-check")
                self.assertEqual(self.labels(calls), ["commits held " + AREA])

    # What the helpers are told to run exists

    def test_the_commands_of_the_helpers_use_flags_the_tools_take(self):
        proc = subprocess.run([sys.executable, "-B", os.path.join(ROOT, "tools", "conform"), "--help"], capture_output=True, text=True)
        self.assertEqual(proc.returncode, 0, proc.stderr)
        for command in (STATE_COMMAND, FAILING_COMMAND):
            flags = [word for word in command.split(";")[0].split() if word.startswith("--")]
            self.assertTrue(flags)
            for flag in flags:
                self.assertRegex(proc.stdout, r"(?m)(^|[\s\[])%s\b" % re.escape(flag))
        parser_flags = subprocess.run([sys.executable, "-B", os.path.join(ROOT, "harness", "merge-request"), "--help"], capture_output=True, text=True)
        self.assertEqual(parser_flags.returncode, 0, parser_flags.stderr)
        for flag in [word for word in BASELINE_MERGE.split(";")[0].split() if word.startswith("--")]:
            self.assertRegex(parser_flags.stdout, r"(?m)(^|[\s\[])%s\b" % re.escape(flag))

    def test_usage_text_says_what_a_baseline_item_is_and_what_its_result_carries(self):
        with open(os.path.join(WORKFLOWS, "area-loop.js")) as f:
            usage = [line for line in f.read().splitlines() if line.startswith("  whenToUse: ")]
        self.assertEqual(len(usage), 1)
        for phrase in ("items: [{id, module, critical, reviewers, sampled, baseline}]", "An item with baseline true is a baseline area",
                       "PROMPT_AMENDMENTS item 24", "no implementer runs", "failingPublicProbes"):
            self.assertIn(phrase, usage[0])


if __name__ == "__main__":
    unittest.main()
