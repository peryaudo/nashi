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
In area-loop the commits of the earlier stages (memo, probes, goldens) are a diff to review: an
implementer with nothing to commit, because the code already does what the goldens show, does not end
the run, which goes on to the review and to harness/merge-request, and so does a run whose spec
author found its memo committed by an earlier run (cycle 43, Combine/Sink). Only a unit without any
commit is lost there.

WorkflowBaselineTest covers what area-loop does with a baseline area (PROMPT_AMENDMENTS.md item 24):
no implementer, a reviewer that reads the spec and probe commits, probe findings that go to the probe
author and back to the oracle and never to the fixer, a golden with a must-fix finding that the
oracle writes again, a merge through the baseline gate, the failing
public probes in the result, and a retry that continues from the commits an earlier run left.

HoldoutGapTest covers the measure area-loop takes of a baseline area right after the oracle stage
(ADR-0043): a helper runs the comparator on the area with its holdout, a gap under the limit of the
gate changes nothing, a gap over it hands the holdout back to the probe author, who is told only
that it is no sample, the changed probes go to the oracle and the measure is taken again, and a gap
still over the limit at the bound stops the unit as holdout-gap before any reviewer.

ProbeReturnTest covers the way back from the review to the probe author in an implementing area
(ADR-0049, cycle 53: Foundation/NSError was sent back three times with a finding only a probe could
answer). The must-fix findings in probes, goldens, and the memo, and the points the fixer lists under
outOfScope with a probe as their file, go to the probe author, the changed probes to the oracle, and
the implementer, told nothing of them, and the fixer run again, at most twice in one run. A unit whose
fixer relays that its own judge did not exit with status 0 ends as judge-failing: not submitted, not
reverted, and not a failure.

WorkflowLongCommandTest covers the helpers that run a judge (harness/merge-request, tools/conform):
their prompts hold three commands that start the judge in the background, wait for its exit, and read
what it printed, and the commands are taken from the prompts and run against a judge that does not end
until the test lets it, against one that is killed, and against the real harness/merge-request. A
merge that went on after its helper was lost is read by the next helper and not made again, and the
workflows ask a second helper once when the first gave no answer (RULEBOOK R53).
WorkflowGoldenCheckTest covers the check that no golden of the area is uncommitted before the review,
with its `git status` command run in a real repository. SpecAuthorRulesTest covers RULEBOOK R59 to
R61 in the probe author's prompts.

WorkflowQuarantineListTest covers conformance/quarantine.txt, which the oracle daemon appends to in
the shard (PROMPT.md §7.2 item 4). In cycle 51 a run answered from the oracle's cache wrote no golden,
its helper committed goldens only, and the gate on main judged the quarantined probes NO_GOLDEN
(ADR-0046). The agents of the oracle stage are told to commit the list whenever the daemon changed
lines of their area to it, a helper counts its uncommitted lines after every oracle stage and at the
start of every run, and a list whose uncommitted lines are all of the area is committed under the
unit's trailer before anything is reviewed or submitted. The list is one file for all areas and
several items run in one shard: lines of another area are left to their own unit, which is replayed
and reverted by its own commits alone, and a list that holds uncommitted lines of both loses the
unit with nothing committed. A commit of the list alone is not an earlier run's memo, whichever run
made it. The commands run in a real repository, and OracleStageForRealTest runs the count after the
real request and daemon have answered a quarantined probe from the cache.

WorkflowOracleStageTest and OracleStageForRealTest cover the oracle stage of area-loop. In cycles 25
to 27 its helper ran harness/oracle-request as a background task of its own session and answered,
before the request had ended, that the oracle could not be reached; the task ended with that answer,
and the item was left waiting for an oracle that was working. The agents of the stage are given the
three commands for the request of the whole area, and only the exit status of the request decides:
6 leaves the item waiting, 0 and 1 go on, and anything else loses the unit. The commands are taken
from the prompt and run against the real harness/oracle-request and harness/oracle-daemon of a
repository of its own with the stand-in Mac of oracle/OracleHost/pytests/test_daemon.py: no daemon
runs before, the shell that started the request is killed, and the daemon is killed while the
request waits.

FuzzLoopTest covers fuzz-loop after its trial of cycle 40: each group of differing cases goes to
burndown with the <Module>/<Area> whose gate judges its fix, the unit of the run (the regression
cases) is submitted once every group has merged, and the helpers of the fuzz run and the minimizer
are given the commands that exist, run through the real harness/long-run.

HelperModelTest and UsageLogVerifyTest cover PROMPT_AMENDMENTS.md item 29 (b): the helper of critical
paths (nashi-helper-critical) runs on Opus 5.5 in its agent definition, in the ROLES of every workflow,
and in the agents a critical unit launches, no other role changed model, and tools/usage-log --verify
checks that role by the cycle of the record: Fable 5.2 before cycle 43, in which the change merged,
either model in cycle 43, Opus 5.5 after it, over a log it does not rewrite.

PlannerRoleTest covers PROMPT_AMENDMENTS.md item 35: the planner (nashi-planner) is on Fable 5.2 in its
definition and in the table of tools/usage-log in every cycle, no workflow launches it, harness/CYCLE.md
step 9 has the supervisor launch it and record what it wrote, and the planner is asked before a question
of §2 or a rule-changing row of §3 goes to NOTES_FOR_HUMAN.md. tools/hook-test covers what it may write.
"""
import contextlib
import importlib.machinery
import importlib.util
import io
import json
import re
import sys
import os
import shutil
import subprocess
import signal
import tempfile
import time
import unittest

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
# The stand-in Mac and the repository of its own that the tests of the oracle daemon use.
sys.path.insert(0, os.path.join(ROOT, "oracle", "OracleHost", "pytests"))
import test_daemon  # noqa: E402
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
// A nested workflow answers what the test gives under 'workflow <name>': a status, which every group
// of its arguments then has, or the value itself. Without such an answer none is expected.
const workflows = []
async function workflow(name, nested) {
  const given = answers.find(([prefix]) => prefix === 'workflow ' + name)
  if (!given) throw new Error('no nested workflow is expected')
  workflows.push({ name, args: nested, after: calls.length })
  if (typeof given[1] === 'string') return nested.groups.map(group => ({ id: group.id, module: group.module, status: given[1] }))
  return given[1]
}

const AsyncFunction = Object.getPrototypeOf(async function () {}).constructor
new AsyncFunction('args', 'agent', 'parallel', 'pipeline', 'phase', 'workflow', source)(
  JSON.parse(argsJson), agent, parallel, pipeline, phase, workflow,
).then(result => process.stdout.write(JSON.stringify({ result, calls, workflows })))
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
        [["spec ", {"specMemo": "docs/spec/x.md", "committed": True}],
         ["probes ", {"publicProbeCount": 4, "holdoutProbeCount": 1, "committed": True}]], True),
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
    # One case differs, its group's fix merges, and the unit of the run, the regression case, is submitted.
    "fuzz-loop": (
        {"milestone": "M1", "shardDir": SHARD, "id": "M1/unit", "module": "UIKit", "seedStart": 0, "seedEnd": 999, "critical": False, "reviewers": 1},
        [["fuzz ", {"exitStatus": 1, "printedSummary": True, "cases": 1000, "diffs": 1, "diffFiles": [".build/fuzz/UIKit/seeds-0-999/diffs/s17.json"],
                    "simulatorCrashes": ["s4"], "unstable": []}],
         ["minimize ", {"exitStatus": 0, "printedResult": True, "regressionCases": ["conformance/regressions/UIKit/s17.json"], "notDiffering": [],
                        "committed": True, "uncommitted": 0}],
         ["group ", {"groups": [{"slug": "order", "area": "UIKit/Area", "hint": "h", "cases": ["conformance/regressions/UIKit/s17.json"]}]}],
         ["workflow burndown", "merged"],
         ["regressions ", {"exitStatus": 0, "failing": [], "printedCount": True, "passed": 1, "total": 1}]], False),
}

# The reviewer count each case's arguments give; rule-amend always has one.
REVIEWERS = {"task-loop": 2, "area-loop": 1, "burndown": 1, "compile-fix": 2, "rule-amend": 1, "fuzz-loop": 1}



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
    "fuzz-loop": 'harness/merge-request --item M1/unit --reviewers 1 --json; echo "exit=$?"',
}
REVERT_COMMAND = 'harness/item revert M1/unit; echo "exit=$?"'
MERGE_LOG_HINT = "the last line of harness/state/merge-log.jsonl for this item"
# Every status a workflow can return besides those of the merge stage.
OTHER_STATUSES = {"task-loop": set(), "burndown": set(), "compile-fix": set(), "area-loop": {"waiting-for-oracle", "oracle-refused", "holdout-gap", "judge-failing"}, "rule-amend": {"no-change"},
                  "fuzz-loop": {"clean", "groups-unmerged", "cases-differ", "cases-unmerged", "waiting-for-oracle", "fuzz-failed", "not-reproduced"}}
MERGE_STATUSES = {"merged", "sendback", "lost", "refused"}
# Commit names as `harness/item commits <unit>` prints them.
EARLIER = "a" * 40
NEW = "b" * 40


def listed(*names):
    """What the helper relays when harness/item commits exited with 0 and printed these names."""
    return {"exitStatus": 0, "commits": list(names)}


# The unit held no commit before its implementer ran and holds one after it.
HAS_DIFF = [["commits before ", listed()], ["commits after ", listed(NEW)]]
# The same around an implementer that area-loop runs again after probes changed: one more commit.
AGAIN_HAS_DIFF = [["commits before-again", listed(NEW)], ["commits after-again", listed(NEW, "c" * 40)]]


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

    def run_workflow(self, name, merge, again=None):
        """Returns (the unit's result, the labels and prompts of the agents launched, the merge schema).
        again is what the second merge helper answers, which is asked only when the first gave no answer."""
        args, answers, is_list = CASES[name]
        answers = answers + [["merge ", merge], ["merge-again ", again], ["revert ", REVERTED]] + HAS_DIFF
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
        second = [c for c in out["calls"] if c["label"].startswith("merge-again ")]
        self.assertEqual(len(second), 1 if merge is None else 0, "%s: a second helper is asked once, and only after a first without an answer" % name)
        for call in second:
            self.assertEqual({key: call[key] for key in call if key != "label"}, {key: merges[0][key] for key in merges[0] if key != "label"},
                             "%s: the second helper is not given what the first was" % name)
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
        # Once where the prompt says what to run and once in the step that starts it in the background.
        self.assertEqual(merge["prompt"].count("harness/merge-request"), 2)
        self.assertEqual(merge["prompt"].count(MERGE_COMMANDS[name]), 2)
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
    def test_a_second_helper_reads_the_merge_a_first_without_an_answer_left(self, name):
        # The first helper is gone and harness/merge-request goes on without it; what the second relays decides the unit.
        result, calls, _ = self.run_workflow(name, None, again=MERGED)
        self.assertEqual(result["status"], "merged")
        self.assertEqual(self.reverts(calls), [])
        result, calls, _ = self.run_workflow(name, None, again=SENDBACK)
        self.assertEqual((result["status"], result["reason"]), ("sendback", SENDBACK["reason"]))
        self.assertEqual(len(self.reverts(calls)), 1)
        result, calls, _ = self.run_workflow(name, None, again=REFUSED)
        self.assertEqual((result["status"], result["stage"]), ("refused", "merge"))
        result, calls, _ = self.run_workflow(name, None, again=NO_JSON)
        self.assertEqual((result["status"], result["stage"]), ("lost", "merge"))
        self.assertIn("printed no result", result["reason"])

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
        self.assertEqual(carrying["sendback"], ["area-loop", "burndown", "compile-fix", "fuzz-loop", "rule-amend", "task-loop"])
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
    "area-loop": ([["probes ", {"publicProbeCount": 4, "holdoutProbeCount": 0, "committed": True}]],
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

    def test_the_six_workflows_share_one_reading_of_the_merge_and_the_revert(self):
        self.assertEqual(len(CASES), 6)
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
# Whether the commits a unit held before its implementer ran are a diff to review when the implementer
# commits nothing. In task-loop and burndown they can only be an earlier implementer's. In area-loop
# they are also the memo, the probes, and the goldens of the earlier stages, which are the whole unit
# when the code already does what the goldens show (cycle 43, Combine/Sink).
EARLIER_WORK_IS_AN_IMPLEMENTATION = {"task-loop": True, "area-loop": True, "burndown": True}
# The usage text of each workflow on an implementer without a commit.
NO_COMMIT_USAGE = {"task-loop": "or the implementer left no commit for the reviewers to read",
                   "burndown": "or the implementer left no commit for the reviewers to read",
                   "area-loop": "or the implementer committed nothing and the unit holds no commit of an earlier stage or run for the reviewers to read"}
WORK_DONE = {"committed": True, "summary": "done"}
NOT_COMMITTED = {"committed": False, "summary": "wrote the files and left them uncommitted"}
COMMITS_COMMAND = 'harness/item commits M1/unit; echo "exit=$?"'
# The same list without the commits that change conformance/quarantine.txt and nothing else.
WORK_COMMITS = ('names=$(harness/item commits %s); status=$?; for name in $names; do git diff-tree --root --no-commit-id --name-only -r "$name" '
                '| grep -q -v -x -F conformance/quarantine.txt && echo "$name"; done; echo "exit=$status"')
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
        self.assert_stopped_before_review(name, result, calls, "commit-check")
        self.assertIn("harness/item diff M1/unit is empty", result["reason"])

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
                        self.assertEqual(check["model"], "claude-opus-5-5")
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
        self.assertEqual([c["label"] for c in calls], ["quarantine start M1/unit", "spec M1/unit", "commits spec M1/unit"])
        self.assertIn("cd %s and run: %s. Set exitStatus" % (SHARD, WORK_COMMITS % "M1/unit"), calls[2]["prompt"])

    def test_area_loop_goes_on_when_the_spec_of_an_earlier_run_is_committed(self):
        # After waiting-for-oracle or a lost later stage the spec author has nothing left to commit.
        spec = dict(CASES["area-loop"][1][0][1], committed=False)
        result, calls = self.launch("area-loop", [["spec ", spec], ["commits spec ", listed(EARLIER)]] + self.lists(listed(EARLIER), listed(EARLIER, NEW)))
        self.assertEqual(result["status"], "merged")
        labels = [c["label"] for c in calls]
        self.assertEqual(labels[:6], ["quarantine start M1/unit", "spec M1/unit", "commits spec M1/unit", "probes M1/unit", "oracle M1/unit",
                                      "quarantine oracle M1/unit"])

    def test_area_loop_is_lost_at_the_spec_stage_when_the_commits_cannot_be_listed(self):
        spec = dict(CASES["area-loop"][1][0][1], committed=False)
        for answer in self.UNUSABLE:
            with self.subTest(answer=answer):
                result, calls = self.launch("area-loop", [["spec ", spec], ["commits spec ", answer]] + HAS_DIFF)
                self.assertEqual((result["status"], result["stage"]), ("lost", "spec"))
                self.assertTrue(result["reason"])
                self.assertEqual([c["label"] for c in calls], ["quarantine start M1/unit", "spec M1/unit", "commits spec M1/unit"])

    # ---- A unit of area-loop whose implementer has nothing to commit (cycle 43, Combine/Sink) ----
    # The simulator ended the process in every state the probes observe and the code already trapped
    # there, so the unit was a memo, probes, and goldens, and the run ended lost with them unreviewed.

    FIVE = ["%x" % n * 40 for n in range(1, 6)]
    STAGES = ["quarantine start M1/unit", "spec M1/unit", "probes M1/unit", "oracle M1/unit", "quarantine oracle M1/unit", "goldens implement M1/unit", "commits before M1/unit", "impl M1/unit",
              "commits after M1/unit", "review1 M1/unit", "fix M1/unit", "merge M1/unit"]

    def test_area_loop_reviews_and_submits_the_earlier_stages_when_the_implementer_has_nothing_to_commit(self):
        held = listed(*self.FIVE)
        result, calls = self.launch("area-loop", [self.implementer("area-loop", NOT_COMMITTED)] + self.lists(held, held))
        self.assertEqual(result["status"], "merged")
        self.assertNotIn("stage", result)
        self.assertEqual([c["label"] for c in calls], self.STAGES)
        review = calls[self.STAGES.index("review1 M1/unit")]
        self.assertIn("cd %s && harness/item diff M1/unit" % SHARD, review["prompt"])
        self.assertEqual(review["agentType"], "nashi-reviewer")
        merge = calls[-1]
        self.assertIn(MERGE_COMMANDS["area-loop"], merge["prompt"])

    def test_area_loop_gives_such_a_unit_the_reviewers_its_item_asks_for(self):
        args = json.loads(json.dumps(CASES["area-loop"][0]))
        args["items"][0]["reviewers"] = 2
        held = listed(*self.FIVE)
        answers = [self.implementer("area-loop", NOT_COMMITTED)] + self.lists(held, held) + CASES["area-loop"][1] + [["merge ", MERGED]]
        proc = subprocess.run([self.node, self.runner, os.path.join(WORKFLOWS, "area-loop.js"), json.dumps(args), json.dumps(answers)],
                              text=True, capture_output=True, timeout=60)
        self.assertEqual(proc.returncode, 0, proc.stderr)
        out = json.loads(proc.stdout)
        labels = [c["label"] for c in out["calls"]]
        self.assertIn("review1 M1/unit", labels)
        self.assertIn("review2 M1/unit", labels)
        self.assertIn("--reviewers 2 ", out["calls"][-1]["prompt"])
        self.assertEqual(out["result"][0]["status"], "merged")

    def test_the_gate_judges_such_a_unit_as_any_other(self):
        # The implementer's report decides nothing: what harness/merge-request printed is the outcome.
        held = listed(*self.FIVE)
        for merge, status in ((SENDBACK, "sendback"), (REFUSED, "refused"), (NO_JSON, "lost"), (MERGED, "merged")):
            with self.subTest(status=status):
                result, calls = self.launch("area-loop", [["merge ", merge], self.implementer("area-loop", NOT_COMMITTED)] + self.lists(held, held))
                self.assertEqual(result["status"], status)
                labels = [c["label"] for c in calls]
                self.assertEqual(labels[:len(self.STAGES)], self.STAGES)
                # Only a judged failure is reverted; a unit that was refused or lost keeps its commits.
                self.assertEqual(labels[len(self.STAGES):], ["revert M1/unit"] if status == "sendback" else [])
                if status == "sendback":
                    self.assertEqual(result["reason"], SENDBACK["reason"])
                    self.assertIs(result["reverted"], True)
                if status in ("refused", "lost"):
                    self.assertEqual(result["stage"], "merge")

    def test_area_loop_stays_lost_when_the_unit_holds_no_commit_at_all(self):
        result, calls = self.launch("area-loop", [self.implementer("area-loop", NOT_COMMITTED)] + self.lists(listed(), listed()))
        self.assert_stopped_before_review("area-loop", result, calls, "implement")
        self.assertIn("the unit held no commit before it ran", result["reason"])
        self.assertEqual(result["detail"], NOT_COMMITTED["summary"])
        self.assertEqual(self.after_implementer("area-loop", calls), [])

    def test_area_loop_does_not_take_an_implementer_s_word_for_a_commit_the_unit_lacks(self):
        # A reported commit is still checked against the list: the earlier stages do not stand in for it.
        held = listed(*self.FIVE)
        result, calls = self.launch("area-loop", [self.implementer("area-loop", WORK_DONE)] + self.lists(held, held))
        self.assert_stopped_before_review("area-loop", result, calls, "commit-check")
        self.assertIn("lists none that was not there before it ran", result["reason"])

    def test_area_loop_reviews_only_commits_the_command_listed_after_the_implementer(self):
        held = listed(*self.FIVE)
        for answer in self.UNUSABLE:
            with self.subTest(answer=answer):
                result, calls = self.launch("area-loop", [self.implementer("area-loop", NOT_COMMITTED)] + self.lists(held, answer))
                self.assert_stopped_before_review("area-loop", result, calls, "commit-check")

    def test_a_run_in_which_neither_the_spec_author_nor_the_implementer_commits_reaches_the_gate(self):
        # The retry of such a unit: the memo of the earlier run is committed, and so is everything else.
        spec = dict(CASES["area-loop"][1][0][1], committed=False)
        held = listed(*self.FIVE)
        for merge, status in ((MERGED, "merged"), (SENDBACK, "sendback")):
            with self.subTest(status=status):
                result, calls = self.launch("area-loop", [["merge ", merge], ["spec ", spec], ["commits spec ", held],
                                                          self.implementer("area-loop", NOT_COMMITTED)] + self.lists(held, held))
                self.assertEqual(result["status"], status)
                labels = [c["label"] for c in calls]
                expected = self.STAGES[:2] + ["commits spec M1/unit"] + self.STAGES[2:]
                self.assertEqual(labels[:len(expected)], expected)
                self.assertIn("from the spec memo docs/spec/x.md", calls[3]["prompt"])

    def test_a_spec_author_without_a_commit_in_a_unit_without_one_ends_the_run_before_the_probes(self):
        spec = dict(CASES["area-loop"][1][0][1], committed=False)
        result, calls = self.launch("area-loop", [["spec ", spec], ["commits spec ", listed()],
                                                  self.implementer("area-loop", NOT_COMMITTED)] + self.lists(listed(*self.FIVE), listed(*self.FIVE)))
        self.assertEqual((result["status"], result["stage"]), ("lost", "spec"))
        self.assertIn("the unit holds no commit", result["reason"])
        self.assertEqual([c["label"] for c in calls], ["quarantine start M1/unit", "spec M1/unit", "commits spec M1/unit"])

    def test_area_loop_does_not_list_the_commits_of_a_spec_author_that_committed(self):
        _, calls = self.launch("area-loop", HAS_DIFF)
        self.assertEqual([c["label"] for c in calls][:4], ["quarantine start M1/unit", "spec M1/unit", "probes M1/unit", "oracle M1/unit"])

    def fixer(self, calls):
        fixers = [c for c in calls if c["phase"] == "Fix"]
        self.assertEqual(len(fixers), 1)
        return fixers[0]

    @per_checked_workflow
    def test_fixer_is_told_to_report_a_must_fix_outside_the_unit(self, name):
        outside = [{"file": "harness/merge-request", "problem": "p", "needed": "n"}]
        verdict = {"fixed": 1, "declined": [], "secondReviewerNewDefects": 0, "outOfScope": outside}
        if name == "area-loop":
            # The fixer of an area also relays the exit status of its judge (ADR-0049).
            verdict["judgeExitStatus"] = 0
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
        self.assertIn(NO_COMMIT_USAGE[name], usage[0])
        if name == "area-loop":
            self.assertNotIn("or the implementer left no commit for the reviewers to read", usage[0])
            self.assertIn("does not end the run, which goes on to the review and to the gate", usage[0])
        self.assertIn("carries outOfScope", usage[0])


# ---- Baseline areas (PROMPT_AMENDMENTS.md item 24) ----
AREA = "Foundation/IndexSet"
BASELINE_ITEM = {"id": AREA, "module": "Foundation", "critical": False, "reviewers": 1, "sampled": False, "baseline": True}
SPEC_DONE = {"specMemo": "docs/spec/Foundation/IndexSet.md", "committed": True}
PROBES_DONE = {"publicProbeCount": 4, "holdoutProbeCount": 1, "committed": True}
# What the agent of the oracle stage relays: the exit status of harness/oracle-request beside its counts.
ORACLE_DONE = {"exitStatus": 0, "goldens": 5, "quarantined": [], "rejected": [], "oracleReachable": True}
# Status 6 of harness/oracle-request: the Mac cannot be reached and the job stays queued.
ORACLE_UNREACHABLE = dict(ORACLE_DONE, exitStatus=6, goldens=0, oracleReachable=False)
ORACLE_COMMAND = 'harness/oracle-request --timeout 86400 --area Foundation/IndexSet; echo "exit=$?"'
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


def gap(public=(40, 0, 30), holdout=(10, 0, 7), over=False, **changed):
    """What the helper relays of the comparator's run over the area with its holdout: for each set
    its probes, the quarantined ones, and the passing ones, and whether the comparator lists the
    area under "overfit"."""
    return dict({"exitStatus": 1, "printedJson": True, "publicProbes": public[0], "publicQuarantined": public[1], "publicPassing": public[2],
                 "holdoutProbes": holdout[0], "holdoutQuarantined": holdout[1], "holdoutPassing": holdout[2], "overLimit": over}, **changed)


# 75% and 70%: within the limit. 76% of 559 against 60% of 141, about the rates of cycle 47: over it.
GAP_UNDER = gap()
GAP_OVER = gap(public=(559, 0, 425), holdout=(141, 0, 85), over=True)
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
    FRESH = [["commits held ", listed()], ["commits review ", listed(EARLIER, NEW)], ["spec ", SPEC_DONE], ["probes ", PROBES_DONE], ["oracle ", ORACLE_DONE],
             ["gap", GAP_UNDER], ["failing ", FAILING], ["merge ", MERGED], ["revert ", REVERTED]]
    # A retry: an earlier run left its spec and golden commits in the shard.
    RETRY = [["commits held ", listed(EARLIER, NEW)], ["state ", state()], ["commits review ", listed(EARLIER, NEW)],
             ["gap", GAP_UNDER], ["failing ", FAILING], ["merge ", MERGED], ["revert ", REVERTED]]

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
        self.assertEqual(self.labels(calls), ["commits held " + AREA, "quarantine start " + AREA, "spec " + AREA, "probes " + AREA, "oracle " + AREA, "quarantine oracle " + AREA,
                                              "gap1 " + AREA, "goldens review " + AREA,
                                              "commits review " + AREA, "review1 " + AREA, "failing " + AREA, "merge " + AREA])
        self.assert_no_implementer(calls)
        self.assertEqual((result["status"], result["baseline"], result["module"], result["reviewers"]), ("merged", True, "Foundation", 1))
        merge = self.one(calls, "merge ")
        self.assertIn("cd %s and run: %s. Set exitStatus to the number after" % (SHARD, BASELINE_MERGE), merge["prompt"])
        # Once where the prompt says what to run and once in the step that starts it in the background.
        self.assertEqual(merge["prompt"].count("harness/merge-request"), 2)
        self.assertEqual(merge["prompt"].count(BASELINE_MERGE), 2)
        self.assertEqual(merge["prompt"].count("--baseline"), 2)

    def test_an_area_that_is_not_a_baseline_area_is_judged_as_it_was(self):
        for item in ({"baseline": False}, None):
            with self.subTest(item=item):
                args_item = dict(BASELINE_ITEM, **(item or {}))
                if item is None:
                    del args_item["baseline"]
                args = {"milestone": "M1", "shardDir": SHARD, "items": [args_item]}
                answers = [["spec ", SPEC_DONE], ["probes ", PROBES_DONE], ["merge ", MERGED]] + HAS_DIFF
                proc = subprocess.run([self.node, self.runner, os.path.join(WORKFLOWS, "area-loop.js"), json.dumps(args), json.dumps(answers)],
                                      text=True, capture_output=True, timeout=60)
                self.assertEqual(proc.returncode, 0, proc.stderr)
                out = json.loads(proc.stdout)
                result, calls = out["result"][0], out["calls"]
                self.assertEqual(self.labels(calls), ["quarantine start " + AREA, "spec " + AREA, "probes " + AREA, "oracle " + AREA, "quarantine oracle " + AREA,
                                                      "goldens implement " + AREA, "commits before " + AREA, "impl " + AREA,
                                                      "commits after " + AREA,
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
        self.assertEqual(spec["model"], "claude-fable-5-2")
        for phrase in ("steps 2–3 of PROMPT.md §7.6 for the baseline API area Foundation/IndexSet (PROMPT_AMENDMENTS item 24)",
                       "The module Foundation has no target in Package.swift", "write no declarations and nothing under Sources/",
                       "Write no probe and no compile probe", 'trailer "Item: Foundation/IndexSet"'):
            self.assertIn(phrase, spec["prompt"])
        self.assertNotIn("conformance/holdout/", spec["prompt"])
        probes = self.one(calls, "probes ")
        self.assertEqual((probes["agentType"], probes["model"], probes["phase"]), ("nashi-probe-author", "claude-opus-5-5", "Spec and probes"))
        for phrase in ("step 4 of PROMPT.md §7.6 for the baseline API area Foundation/IndexSet (PROMPT_AMENDMENTS item 24)",
                       "from the spec memo docs/spec/Foundation/IndexSet.md", "The module Foundation has no target in Package.swift",
                       "write no declarations and nothing under Sources/", "conformance/holdout/", "do not change what it says of a behavior",
                       'trailer "Item: Foundation/IndexSet"'):
            self.assertIn(phrase, probes["prompt"])
        for call in (spec, probes):
            self.assertNotIn("nashiUnimplemented", call["prompt"])
            self.assertNotIn("harness/build-request", call["prompt"])
            self.assertNotIn("An earlier run of this unit", call["prompt"])

    def test_a_probe_author_without_an_answer_or_with_probes_uncommitted_loses_the_unit(self):
        result, calls = self.launch([["probes ", None]])
        self.assert_not_merged(result, calls, "lost")
        self.assertEqual(result["stage"], "probes")
        result, calls = self.launch([["probes ", dict(PROBES_DONE, committed=False)]])
        self.assert_not_merged(result, calls, "lost", "probes")
        self.assertIn("every probe of the area is committed", result["reason"])
        self.assertEqual(self.labels(calls), ["commits held " + AREA, "quarantine start " + AREA, "spec " + AREA, "probes " + AREA])

    def test_an_area_without_probes_in_both_sets_is_sendback_and_reverted(self):
        for counts in ({"publicProbeCount": 0}, {"holdoutProbeCount": 0}):
            with self.subTest(counts=counts):
                result, calls = self.launch([["probes ", dict(PROBES_DONE, **counts)]])
                self.assert_not_merged(result, calls, "sendback")
                self.assertIs(result["reverted"], True)
                self.assertEqual(self.labels(calls), ["commits held " + AREA, "quarantine start " + AREA, "spec " + AREA, "probes " + AREA, "revert " + AREA])

    def test_a_spec_author_without_an_answer_or_a_commit_loses_the_unit(self):
        result, calls = self.launch([["spec ", None]])
        self.assert_not_merged(result, calls, "lost")
        self.assertEqual(result["stage"], "spec")
        result, calls = self.launch([["spec ", dict(SPEC_DONE, committed=False)]])
        self.assert_not_merged(result, calls, "lost", "spec")
        self.assertIn("committed nothing", result["reason"])
        self.assertEqual(self.labels(calls), ["commits held " + AREA, "quarantine start " + AREA, "spec " + AREA])

    def test_an_oracle_that_cannot_be_reached_leaves_the_item_waiting(self):
        result, calls = self.launch([["oracle ", ORACLE_UNREACHABLE]])
        self.assert_not_merged(result, calls, "waiting-for-oracle")
        self.assertEqual(self.labels(calls)[-1], "oracle " + AREA)
        self.assertIs(result["baseline"], True)

    def test_probes_the_oracle_rejects_go_to_the_probe_author(self):
        rejected = dict(ORACLE_DONE, rejected=[{"probe": "Foundation/IndexSet/x", "reason": "build error"}])
        result, calls = self.launch([["oracle ", rejected], ["probe-fix ", ORACLE_DONE]])
        self.assertEqual(result["status"], "merged")
        repair = self.one(calls, "probe-fix ")
        self.assertEqual((repair["agentType"], repair["model"]), ("nashi-probe-author", "claude-opus-5-5"))
        self.assertEqual(self.labels(calls)[4:7], ["oracle " + AREA, "probe-fix " + AREA, "quarantine oracle " + AREA])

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

    def test_probe_findings_go_to_the_probe_author_and_the_rest_to_the_fixer(self):
        found = [PUBLIC_PROBE, MEMO, HELD_PROBE, GOLDEN, API_DOCS, MISSING_PROBE]
        result, calls = self.launch([["review1 ", {"findings": found}], ["probe-review ", PROBE_FIXED], ["oracle-again ", ORACLE_DONE], ["fix ", FIXED, "Fix"]])
        self.assertEqual(self.labels(calls), ["commits held " + AREA, "quarantine start " + AREA, "spec " + AREA, "probes " + AREA, "oracle " + AREA, "quarantine oracle " + AREA,
                                              "gap1 " + AREA, "goldens review " + AREA,
                                              "commits review " + AREA, "review1 " + AREA, "probe-review " + AREA, "oracle-again " + AREA,
                                              "quarantine oracle-again " + AREA, "goldens merge " + AREA, "fix " + AREA, "failing " + AREA, "merge " + AREA])
        author, fixer = self.one(calls, "probe-review "), self.one(calls, "fix ")
        self.assertEqual((author["agentType"], author["phase"]), ("nashi-probe-author", "Fix"))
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
                    self.assertEqual(labels[-6:], ["probe-review " + AREA, "oracle-again " + AREA, "quarantine oracle-again " + AREA, "goldens merge " + AREA, "failing " + AREA,
                                                   "merge " + AREA])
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
        result, calls = self.launch(review + [["oracle-again ", ORACLE_UNREACHABLE]])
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
        result, calls = self.launch(review + [["oracle-again ", ORACLE_UNREACHABLE]])
        self.assert_not_merged(result, calls, "waiting-for-oracle")
        result, calls = self.launch(review + [["oracle-again ", None]])
        self.assert_not_merged(result, calls, "lost")
        self.assertEqual(result["stage"], "oracle-again")
        rejected = dict(ORACLE_DONE, rejected=[{"probe": "Foundation/IndexSet/shift_basic", "reason": "build error"}])
        result, calls = self.launch(review + [["oracle-again ", rejected], ["probe-refix ", ORACLE_DONE]])
        self.assertEqual(result["status"], "merged")
        self.assertEqual(self.one(calls, "probe-refix ")["agentType"], "nashi-probe-author")
        result, calls = self.launch(review + [["oracle-again ", rejected], ["probe-refix ", ORACLE_UNREACHABLE]])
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
                result, calls = self.launch([["merge ", merge], ["merge-again ", None]])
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
        self.assertEqual(self.labels(calls), ["commits held " + AREA, "state " + AREA, "quarantine start " + AREA, "gap1 " + AREA, "goldens review " + AREA,
                                              "commits review " + AREA,
                                              "review1 " + AREA, "failing " + AREA, "merge " + AREA])
        for call in calls:
            self.assertNotIn(call["agentType"], ("nashi-spec-author", "nashi-probe-author"), call["label"])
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
                self.assertEqual(self.labels(calls), ["commits held " + AREA, "state " + AREA, "quarantine start " + AREA, "oracle " + AREA, "quarantine oracle " + AREA,
                                                      "gap1 " + AREA, "goldens review " + AREA,
                                                      "commits review " + AREA, "review1 " + AREA, "failing " + AREA, "merge " + AREA])
                self.assertEqual(result["status"], "merged")
                oracle = self.one(calls, "oracle ")
                self.assertIn("that has no golden of its present source", oracle["prompt"])
                self.assertIn("harness/oracle-request", oracle["prompt"])

    def test_a_retry_without_probes_in_both_sets_has_the_spec_author_continue(self):
        for counts in (dict(public=0, holdout=0), dict(public=3, holdout=0), dict(public=0, holdout=2)):
            with self.subTest(counts=counts):
                result, calls = self.launch([["state ", state(**counts)], ["spec ", SPEC_DONE], ["probes ", PROBES_DONE], ["oracle ", ORACLE_DONE]], base=self.RETRY)
                self.assertEqual(self.labels(calls)[:7], ["commits held " + AREA, "state " + AREA, "quarantine start " + AREA, "spec " + AREA, "probes " + AREA,
                                                          "oracle " + AREA, "quarantine oracle " + AREA])
                self.assertEqual(result["status"], "merged")
                for prefix in ("spec ", "probes "):
                    for phrase in ("An earlier run of this unit left 2 commits in the shard under the same trailer", "write only what is missing",
                                   "do not write again or rewrite a memo, an api-docs entry, or a probe that is already committed"):
                        self.assertIn(phrase, self.one(calls, prefix)["prompt"])
        # Its spec author has nothing left to commit: the unit goes on with what it holds.
        result, calls = self.launch([["state ", state(public=0, holdout=0)], ["spec ", dict(SPEC_DONE, committed=False)], ["probes ", PROBES_DONE],
                                     ["oracle ", ORACLE_DONE]], base=self.RETRY)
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


# ---- Judges that outlast a foreground command, goldens left uncommitted, the spec author's rules ----
STEP_HEADS = ("Step 1, start it in the background:", "Step 2, wait for its exit:",
              'Step 3, once step 2 has printed "state=exited", read what the command printed:')
LONG_COMMAND = re.compile(r"and run: ((?:harness/merge-request|harness/oracle-request|tools/conform|make) [^\n]*?; echo \"exit=\$\?\")\. Set (?:exitStatus|judgeExitStatus)")
HOOK = os.path.join(ROOT, ".claude", "hooks", "pretool.py")


def steps_of(prompt):
    """The three commands a prompt gives for a command that must not run in the foreground, or None."""
    lines = prompt.split("\n")
    if not any(head in lines for head in STEP_HEADS):
        return None
    found = []
    for head in STEP_HEADS:
        if lines.count(head) != 1:
            raise AssertionError("the prompt does not hold %r exactly once" % head)
        found.append(lines[lines.index(head) + 1])
    return tuple(found)


def hook_allows(command, role, cwd):
    event = {"tool_name": "Bash", "tool_input": {"command": command}, "agent_type": role, "cwd": cwd}
    proc = subprocess.run([sys.executable, "-B", HOOK], input=json.dumps(event), text=True, capture_output=True, timeout=60)
    return proc.returncode == 0, proc.stderr


class NodeTest(unittest.TestCase):
    """Runs a workflow in node with the stand-ins of RUNNER."""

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

    def workflow(self, name, args, answers):
        """Returns (the workflow's result, the calls)."""
        proc = subprocess.run([self.node, self.runner, os.path.join(WORKFLOWS, name + ".js"), json.dumps(args), json.dumps(answers)],
                              text=True, capture_output=True, timeout=60)
        self.assertEqual(proc.returncode, 0, "%s: %s" % (name, proc.stderr))
        out = json.loads(proc.stdout)
        return out["result"], out["calls"]

    def baseline(self, extra, base=None, shard=SHARD, item=None):
        """area-loop on the baseline area; returns (its result, the calls)."""
        args = {"milestone": "M1", "shardDir": shard, "items": [dict(BASELINE_ITEM, **(item or {}))]}
        result, calls = self.workflow("area-loop", args, extra + (WorkflowBaselineTest.FRESH if base is None else base))
        self.assertEqual(len(result), 1)
        return result[0], calls

    def plain(self, extra, shard=SHARD):
        """area-loop on the same area as an ordinary one; returns (its result, the calls)."""
        item = {key: value for key, value in BASELINE_ITEM.items() if key != "baseline"}
        answers = extra + [["spec ", SPEC_DONE], ["probes ", PROBES_DONE], ["oracle ", ORACLE_DONE], ["merge ", MERGED], ["revert ", REVERTED]] + AGAIN_HAS_DIFF + HAS_DIFF
        result, calls = self.workflow("area-loop", {"milestone": "M1", "shardDir": shard, "items": [item]}, answers)
        self.assertEqual(len(result), 1)
        return result[0], calls

    def one(self, calls, prefix):
        found = [c for c in calls if c["label"].startswith(prefix)]
        self.assertEqual(len(found), 1, "%s: %s" % (prefix, [c["label"] for c in calls]))
        return found[0]


class WorkflowLongCommandTest(NodeTest):
    """A helper that runs harness/merge-request or tools/conform starts it in the background and
    answers only after its exit line (cycle 14: three units lost at the 600 s foreground limit).
    The three commands are taken from the prompts and run for real."""

    def all_calls(self, shard=SHARD):
        """Every agent of every workflow that merges, and of area-loop on a retried baseline area."""
        calls = []
        for name in sorted(CASES):
            args, answers, _ = CASES[name]
            calls += [(name, c) for c in self.workflow(name, dict(args, shardDir=shard), answers + [["merge ", MERGED], ["revert ", REVERTED]] + HAS_DIFF)[1]]
        calls += [("area-loop", c) for c in self.baseline([], base=WorkflowBaselineTest.RETRY, shard=shard)[1]]
        return calls

    def test_every_helper_that_runs_a_judge_is_given_the_steps_and_no_other_agent_is(self):
        judges = {}
        for name, call in self.all_calls():
            commands = LONG_COMMAND.findall(call["prompt"])
            steps = steps_of(call["prompt"])
            if not commands:
                self.assertIsNone(steps, call["label"])
                self.assertNotRegex(call["prompt"], r"and run: (harness/merge-request|tools/conform)", call["label"])
                continue
            self.assertEqual(len(commands), 1, call["label"])
            self.assertIsNotNone(steps, "%s of %s runs %s in the foreground" % (call["label"], name, commands[0]))
            start, wait, show = steps
            self.assertEqual(start.count("bash -c '"), 2, start)
            self.assertIn("; %s' > " % commands[0], start, "the step starts another command than the prompt names")
            self.assertTrue(start.startswith("cd %s && " % SHARD), start)
            self.assertIn("setsid ", start)
            # Claude Code refuses, in an unattended session, a command that removes files next to a
            # shell -c script, so a helper could never start the judge (cycle 15).
            self.assertNotRegex(start, r"\brm\b", call["label"])
            self.assertIn("< /dev/null &", start)
            self.assertRegex(wait, r"^timeout 100 tail --pid=")
            for phrase in ("Never run it in the foreground", "600 seconds", 'for as long as it prints "state=running"', "do not answer, start the command again, or stop it",
                           'is "exit=<status>" only when the command ran to its end', "you do not start it again", 'or "start=busy"'):
                self.assertIn(phrase, call["prompt"], call["label"])
            self.assertLess(call["prompt"].index(STEP_HEADS[0]), call["prompt"].index("and run: " + commands[0]))
            # Only a merge is read from a run an earlier helper left; a comparator run is started anew.
            is_merge = commands[0].startswith("harness/merge-request ")
            self.assertEqual(call["label"].startswith("merge "), is_merge, call["label"])
            self.assertEqual(start.count('echo "start=merged"'), 1 if is_merge else 0, call["label"])
            self.assertEqual(call["prompt"].count('It prints "start=merged" when a run of this command that an earlier helper started has merged the unit'),
                             1 if is_merge else 0, call["label"])
            self.assertIn("If step 1 prints none of these lines, answer as for a command that printed nothing.", call["prompt"], call["label"])
            # The one agent besides the helpers that is given a judge is the fixer of an implementing
            # area, which runs the comparator with the holdout and relays its exit status (ADR-0049).
            is_fixer = name == "area-loop" and call["label"].startswith("fix ")
            self.assertEqual(commands[0].startswith("tools/conform --filter ") and commands[0].endswith(' --holdout; echo "exit=$?"'), is_fixer, call["label"])
            self.assertIn(call["agentType"], FIXERS if is_fixer else ("nashi-helper", "nashi-helper-critical"), call["label"])
            judges.setdefault(call["label"].split(" ")[0], set()).add(name)
        self.assertEqual(judges, {"merge": set(CASES), "state": {"area-loop"}, "gap1": {"area-loop"}, "failing": {"area-loop"}, "oracle": {"area-loop"},
                                  "fix": {"area-loop"}, "regressions": {"fuzz-loop"}})

    def test_the_runs_of_one_shard_do_not_share_their_files(self):
        # The state, the holdout gap, the failing probes, and the merge of one area each have a directory of their own under .harness/long/.
        _, calls = self.baseline([], base=WorkflowBaselineTest.RETRY)
        directories = {}
        for prefix in ("state ", "gap1 ", "failing ", "merge "):
            steps = " ".join(steps_of(self.one(calls, prefix)["prompt"]))
            files = set(re.findall(r"%s/\.harness/long/[^/\s\"')]+/[a-z]+" % re.escape(SHARD), steps))
            found = {os.path.dirname(file) for file in files}
            self.assertEqual(len(found), 1, prefix)
            directory = found.pop()
            self.assertEqual(files, {directory + "/" + name for name in ("pid", "out", "err")}, prefix)
            self.assertEqual(steps.count(".harness"), len(re.findall(re.escape(directory) + r"(?=[/ ])", steps)), "%sa file outside its directory" % prefix)
            self.assertRegex(os.path.basename(directory), r"^[a-z]+-Foundation_IndexSet$")
            directories[prefix] = directory
        self.assertEqual(len(set(directories.values())), 4, directories)
        # git ignores the directory in a shard, so the files are in the way of no unit (harness/merge-request refuses
        # a unit whose paths hold untracked files that are not ignored).
        ignored = subprocess.run(["git", "-C", ROOT, "check-ignore", "-q", "--no-index", ".harness/long/merge-M1_unit/out"], env=GIT_ENV)
        self.assertEqual(ignored.returncode, 0)

    def test_the_hooks_let_a_helper_run_the_steps(self):
        shard = os.path.join(ROOT, ".worktrees", "shard-9")
        checked = 0
        for name, call in self.all_calls(shard):
            steps = steps_of(call["prompt"])
            for command in steps or ():
                allowed, why = hook_allows(command, call["agentType"], shard)
                self.assertTrue(allowed, "%s: %s: %s" % (call["label"], command, why))
                checked += 1
        # Besides the merges: the oracle and the fixer's judge of the ordinary area, the state, the holdout gap, the
        # failing probes, and the merge of the retry, and the regression cases of the fuzz run.
        self.assertEqual(checked, 3 * (len(CASES) + 7))
        allowed, why = hook_allows("git push", "nashi-helper", shard)
        self.assertFalse(allowed, "the hook was not asked: it lets everything through")

    # The steps run for real

    def shell(self, command, cwd, timeout=60):
        return subprocess.run(["bash", "-c", command], cwd=cwd, env=dict(GIT_ENV, PYTHONDONTWRITEBYTECODE="1"), text=True, capture_output=True, timeout=timeout)

    def stop(self, pid_file):
        try:
            with open(pid_file) as f:
                os.killpg(int(f.read()), 9)
        except (OSError, ValueError):
            pass

    def gated_judge(self, name):
        """A shard whose tools/conform prints a result and exits with 1 only once the file `release` is there,
        and the steps area-loop gives the helper that reads the state of a retry in it."""
        shard = os.path.join(self.tmp.name, name)
        os.makedirs(os.path.join(shard, "tools"))
        with open(os.path.join(shard, "tools", "conform"), "w") as f:
            f.write('#!/bin/bash\necho "$*" >> "%s/ran"\nuntil [ -e "%s/release" ]; do sleep 0.05; done\n'
                    'echo \'{"areas": {}}\'\necho "a diagnostic" >&2\nexit 1\n' % (shard, shard))
        os.chmod(os.path.join(shard, "tools", "conform"), 0o755)
        _, calls = self.baseline([], base=WorkflowBaselineTest.RETRY, shard=shard)
        steps = steps_of(self.one(calls, "state ")["prompt"])
        directory = os.path.join(shard, ".harness", "long", "state-Foundation_IndexSet")
        self.addCleanup(self.stop, os.path.join(directory, "pid"))
        return shard, steps, directory

    def test_the_command_goes_on_after_the_call_that_started_it_and_its_exit_line_is_read_only_at_its_end(self):
        shard, (start, wait, show), directory = self.gated_judge("gated")
        elsewhere = self.tmp.name
        # Step 1 returns although the judge has not finished; a foreground run would not return at all.
        started = self.shell(start, elsewhere, timeout=30)
        self.assertEqual((started.stdout, started.returncode), ("start=ok\n", 0), started.stderr)
        with open(os.path.join(directory, "pid")) as f:
            pid = f.read()
        # Step 2 returns while the judge runs and says so; here after one second instead of 100.
        self.assertEqual(wait.count("timeout 100 "), 1)
        waited = self.shell(wait.replace("timeout 100 ", "timeout 1 "), elsewhere)
        self.assertEqual(waited.stdout, "state=running\n")
        self.assertNotIn("exit=", self.shell(show, elsewhere).stdout, "the exit line is there before the command ended")
        # A second start does not disturb the run that is going.
        again = self.shell(start, elsewhere, timeout=30)
        self.assertEqual(again.stdout, "start=busy\n")
        with open(os.path.join(directory, "pid")) as f:
            self.assertEqual(f.read(), pid)
        with open(os.path.join(shard, "ran")) as f:
            self.assertEqual(f.read(), "--holdout --no-write --json --filter Foundation/IndexSet\n", "the judge was started twice, or with other arguments")
        # Once the judge ends, step 2 says so and step 3 prints what a foreground run would have printed.
        open(os.path.join(shard, "release"), "w").close()
        waited = self.shell(wait, elsewhere)
        self.assertEqual(waited.stdout, "state=exited\n")
        shown = self.shell(show, elsewhere)
        self.assertEqual((shown.stdout, shown.stderr), ('{"areas": {}}\nexit=1\n', "a diagnostic\n"))
        foreground = self.shell(STATE_COMMAND, shard)
        self.assertEqual((shown.stdout, shown.stderr), (foreground.stdout, foreground.stderr))
        # After the run that an earlier helper left has ended, the command is started anew and its old output is gone.
        os.remove(os.path.join(shard, "release"))
        anew = self.shell(start, elsewhere, timeout=30)
        self.assertEqual(anew.stdout, "start=ok\n")
        self.assertEqual(self.shell(show, elsewhere).stdout, "")
        with open(os.path.join(directory, "pid")) as f:
            self.assertNotEqual(f.read(), pid)

    def test_a_command_that_was_killed_has_no_exit_line_and_the_unit_is_lost(self):
        shard, (start, wait, show), directory = self.gated_judge("killed")
        self.assertEqual(self.shell(start, shard, timeout=30).stdout, "start=ok\n")
        self.stop(os.path.join(directory, "pid"))
        self.assertEqual(self.shell(wait, shard).stdout, "state=exited\n")
        shown = self.shell(show, shard)
        self.assertEqual(shown.stdout, "")
        # What a helper that follows the prompt relays of it: no exit line, no JSON object.
        relayed = state(exitStatus=-1, printedJson=False, public=0, holdout=0)
        result, calls = self.baseline([["state ", relayed]], base=WorkflowBaselineTest.RETRY)
        self.assertEqual((result["status"], result["stage"]), ("lost", "state"))
        self.assertEqual([c for c in calls if "harness/oracle-request" in c["prompt"] or c["label"].startswith("merge ")], [])

    def test_waiting_before_anything_was_started_does_not_hang_or_invent_a_result(self):
        shard, (start, wait, show), directory = self.gated_judge("unstarted")
        waited = self.shell(wait, shard)
        self.assertEqual(waited.stdout, "state=exited\n")
        self.assertEqual(self.shell(show, shard).stdout, "")

    def test_the_real_merge_request_run_through_the_steps_prints_what_it_prints_in_the_foreground(self):
        git = lambda repo, *args: WorkflowExitStatusTest.git(self, repo, *args)
        self.git = git
        root, shard = WorkflowExitStatusTest.repository(self, "long-merge")
        for name in sorted(CASES):
            with self.subTest(workflow=name):
                args, answers, _ = CASES[name]
                _, calls = self.workflow(name, dict(args, shardDir=shard), answers + [["merge ", MERGED], ["revert ", REVERTED]] + HAS_DIFF)
                start, wait, show = steps_of(self.one(calls, "merge ")["prompt"])
                self.addCleanup(self.stop, os.path.join(shard, ".harness", "long", "merge-M1_unit", "pid"))
                self.assertEqual(self.shell(start, root, timeout=30).stdout, "start=ok\n")
                self.assertEqual(self.shell(wait, root, timeout=120).stdout, "state=exited\n")
                shown = self.shell(show, root)
                lines = shown.stdout.splitlines()
                self.assertEqual(lines[-1], "exit=1", shown.stderr)
                printed = json.loads("\n".join(lines[:-1]))
                self.assertEqual((printed["status"], printed["judged"], printed["reason"]), ("lost", False, NO_COMMITS["reason"]))
                foreground = self.shell(MERGE_COMMANDS[name], shard)
                self.assertEqual(json.loads("\n".join(foreground.stdout.splitlines()[:-1])), printed)
                self.assertEqual(foreground.stdout.splitlines()[-1], lines[-1])

    # A merge that an earlier helper left (RULEBOOK R53)

    def merge_steps(self, name, shard):
        args, answers, _ = CASES[name]
        _, calls = self.workflow(name, dict(args, shardDir=shard), answers + [["merge ", MERGED], ["revert ", REVERTED]] + HAS_DIFF)
        self.addCleanup(self.stop, os.path.join(shard, ".harness", "long", "merge-M1_unit", "pid"))
        return steps_of(self.one(calls, "merge ")["prompt"])

    def stand_in_shard(self, name):
        """A shard whose harness/merge-request prints the file `answer` and exits with the status in the file
        `status` once the file `release` is there, and whose harness/item prints the file `commits` and exits
        with the status in the file `item-status`."""
        shard = os.path.join(self.tmp.name, name)
        os.makedirs(os.path.join(shard, "harness"))
        scripts = {"merge-request": 'echo "$*" >> ran\nuntil [ -e release ]; do sleep 0.05; done\ncat answer\nexit "$(cat status)"\n',
                   "item": 'echo "$*" >> item-ran\ncat commits\nexit "$(cat item-status)"\n'}
        for tool, body in scripts.items():
            with open(os.path.join(shard, "harness", tool), "w") as f:
                f.write("#!/bin/bash\n" + body)
            os.chmod(os.path.join(shard, "harness", tool), 0o755)
        self.put(shard, release="", answer='{"merged": true}\n', status="0", commits="", **{"item-status": "0"})
        return shard

    def put(self, shard, **files):
        for name, content in files.items():
            with open(os.path.join(shard, name), "w") as f:
                f.write(content)

    def runs(self, shard):
        with open(os.path.join(shard, "ran")) as f:
            return len(f.read().splitlines())

    def test_a_merge_that_went_on_without_its_helper_is_read_and_not_made_again(self):
        for name in sorted(CASES):
            with self.subTest(workflow=name):
                shard = self.stand_in_shard("left-" + name)
                start, wait, show = self.merge_steps(name, shard)
                elsewhere = self.tmp.name
                os.remove(os.path.join(shard, "release"))
                self.assertEqual(self.shell(start, elsewhere, timeout=30).stdout, "start=ok\n")
                # The helper that started it is gone. The next one finds the run going and waits for it.
                self.assertEqual(self.shell(start, elsewhere, timeout=30).stdout, "start=busy\n")
                self.put(shard, release="")
                self.assertEqual(self.shell(wait, elsewhere).stdout, "state=exited\n")
                # It merged, and the unit has no unmerged commit: step 1 starts nothing, and step 3 reads that run.
                for _ in range(2):
                    self.assertEqual(self.shell(start, elsewhere, timeout=30).stdout, "start=merged\n")
                    self.assertEqual(self.shell(wait, elsewhere).stdout, "state=exited\n")
                    self.assertEqual(self.shell(show, elsewhere).stdout, '{"merged": true}\nexit=0\n')
                self.assertEqual(self.runs(shard), 1, "harness/merge-request was run again on a merged unit")
                with open(os.path.join(shard, "item-ran")) as f:
                    self.assertEqual(set(f.read().splitlines()), {"commits M1/unit"})

    def test_a_merged_run_is_not_taken_for_commits_made_after_it(self):
        shard = self.stand_in_shard("later-work")
        start, wait, show = self.merge_steps("task-loop", shard)
        self.assertEqual(self.shell(start, shard, timeout=30).stdout, "start=ok\n")
        self.assertEqual(self.shell(wait, shard).stdout, "state=exited\n")
        self.put(shard, commits="b" * 40 + "\n", answer='{"merged": true, "second": true}\n')
        self.assertEqual(self.shell(start, shard, timeout=30).stdout, "start=ok\n")
        self.assertEqual(self.shell(wait, shard).stdout, "state=exited\n")
        self.assertEqual(self.shell(show, shard).stdout, '{"merged": true, "second": true}\nexit=0\n')
        self.assertEqual(self.runs(shard), 2)

    def test_a_run_that_did_not_merge_is_never_read_in_place_of_a_new_one(self):
        # A sendback or a refusal exits with 1, and a killed run has no exit line: the command is started anew.
        for what, answer, status in (("not merged", '{"merged": false}\n', "1"), ("no exit line", "exit=0 was not the last line\n", None)):
            with self.subTest(what=what):
                shard = self.stand_in_shard("anew-" + (status or "killed"))
                start, wait, show = self.merge_steps("task-loop", shard)
                self.put(shard, answer=answer, status=status or "0")
                if status is None:
                    os.remove(os.path.join(shard, "release"))
                self.assertEqual(self.shell(start, shard, timeout=30).stdout, "start=ok\n")
                if status is None:
                    self.shell("until [ -s ran ]; do sleep 0.05; done", shard, timeout=30)
                    self.stop(os.path.join(shard, ".harness", "long", "merge-M1_unit", "pid"))
                    self.put(shard, release="")
                self.assertEqual(self.shell(wait, shard).stdout, "state=exited\n")
                self.assertEqual(self.shell(start, shard, timeout=30).stdout, "start=ok\n")
                self.assertEqual(self.shell(wait, shard).stdout, "state=exited\n")
                self.assertEqual(self.runs(shard), 2)
                self.assertFalse(os.path.exists(os.path.join(shard, "item-ran")), "nothing merged, so the commits need not be listed")

    def test_commits_that_cannot_be_listed_start_nothing_and_keep_the_merged_run(self):
        shard = self.stand_in_shard("unlisted")
        start, wait, show = self.merge_steps("task-loop", shard)
        self.assertEqual(self.shell(start, shard, timeout=30).stdout, "start=ok\n")
        self.assertEqual(self.shell(wait, shard).stdout, "state=exited\n")
        self.put(shard, **{"item-status": "3"})
        failed = self.shell(start, shard, timeout=30)
        self.assertEqual(failed.stdout, "", "neither line: the helper answers as for a command that printed nothing")
        self.assertNotEqual(failed.returncode, 0)
        self.assertEqual(self.runs(shard), 1)
        self.assertEqual(self.shell(show, shard).stdout, '{"merged": true}\nexit=0\n', "the result of the merge was removed unread")

    def test_the_real_merge_request_that_merged_without_its_helper_is_read_by_the_next(self):
        git = lambda repo, *args: WorkflowExitStatusTest.git(self, repo, *args)
        self.git = git
        root, shard = WorkflowExitStatusTest.repository(self, "left-merge")
        with open(os.path.join(root, "Makefile"), "w") as f:
            f.write("check:\n\t@true\n")
        with open(os.path.join(root, "harness", "push-main"), "w") as f:
            f.write("#!/bin/bash\nexit 1\n")
        os.chmod(os.path.join(root, "harness", "push-main"), 0o755)
        shutil.copy(os.path.join(ROOT, "harness", "critical-paths.txt"), os.path.join(root, "harness", "critical-paths.txt"))
        stand_ins = ("Makefile", "harness/push-main", "harness/critical-paths.txt")
        git(root, "add", "--", *stand_ins)
        git(root, "commit", "-q", "-m", "[M1][harness] Judge and push stand-ins", "--", *stand_ins)
        git(shard, "merge", "-q", "main")
        log = os.path.join(root, "harness", "state", "merge-log.jsonl")

        def logged():
            with open(log) as f:
                return [(line["item"], line["status"]) for line in map(json.loads, f)]

        def work(name):
            with open(os.path.join(shard, name), "w") as f:
                f.write(name + "\n")
            git(shard, "add", "--", name)
            git(shard, "commit", "-q", "-m", "[M1][harness] Add %s\n\nItem: M1/unit" % name, "--", name)

        start, wait, show = self.merge_steps("task-loop", shard)
        work("first.txt")
        # The helper starts the merge and is lost before it reads anything; the merge goes on and reaches main.
        self.assertEqual(self.shell(start, root, timeout=30).stdout, "start=ok\n")
        self.assertEqual(self.shell(wait, root, timeout=120).stdout, "state=exited\n")
        self.assertEqual(git(root, "show", "main:first.txt"), "first.txt\n", self.shell(show, root).stderr)
        self.assertEqual(logged(), [("M1/unit", "merged")])
        # The second helper of the same workflow run starts nothing and relays that merge: the unit is merged.
        self.assertEqual(self.shell(start, root, timeout=30).stdout, "start=merged\n")
        self.assertEqual(self.shell(wait, root, timeout=120).stdout, "state=exited\n")
        lines = self.shell(show, root).stdout.splitlines()
        self.assertEqual(lines[-1], "exit=0")
        printed = json.loads("\n".join(lines[:-1]))
        relayed = dict({key: printed[key] for key in ("merged", "status", "judged", "reason")}, exitStatus=0, printedJson=True)
        self.assertEqual(relayed, MERGED)
        self.assertEqual(logged(), [("M1/unit", "merged")], "harness/merge-request ran again on the merged unit")
        args, answers, _ = CASES["task-loop"]
        result, _ = self.workflow("task-loop", args, answers + [["merge ", None], ["merge-again ", relayed], ["revert ", REVERTED]] + HAS_DIFF)
        self.assertEqual(result[0]["status"], "merged")
        # Work committed under the same id afterwards is not covered by that merge: it gets a merge of its own.
        work("second.txt")
        self.assertEqual(self.shell(start, root, timeout=30).stdout, "start=ok\n")
        self.assertEqual(self.shell(wait, root, timeout=120).stdout, "state=exited\n")
        self.assertEqual(self.shell(show, root).stdout.splitlines()[-1], "exit=0")
        self.assertEqual(git(root, "show", "main:second.txt"), "second.txt\n")
        self.assertEqual(logged(), [("M1/unit", "merged")] * 2)

    def test_the_helpers_are_told_to_wait(self):
        for name in ("nashi-helper", "nashi-helper-critical"):
            with open(os.path.join(ROOT, ".claude", "agents", name + ".md")) as f:
                text = f.read()
            for phrase in ("600 seconds", "start a command in the background", "keep waiting however long it takes",
                           "never answer, start the command a second time, or run it in the foreground before it has exited"):
                self.assertIn(phrase, text, name)


UNCOMMITTED = {"exitStatus": 0, "uncommitted": 2}
CLEAN = {"exitStatus": 0, "uncommitted": 0}
COMMITTED = {"committed": True, "summary": 'exit=0'}
GOLDEN_STATUS = ('git status --porcelain --no-renames --untracked-files=all -- conformance/goldens/Foundation/IndexSet '
                 'conformance/goldens/_holdout/Foundation/IndexSet; echo "exit=$?"')
# The paths a helper commits: every golden of the area that is new or changed, and a deleted golden
# only when it is a holdout golden whose public golden of the same id the daemon wrote beside it, new
# or changed, or committed and unchanged while the probe of the id is public (oracle/OracleHost/README.md,
# "What is written"); any other deletion is counted under kept. Renames are not detected.
GOLDEN_COMMITS = ('status=0; listed=$(git status --porcelain --no-renames --untracked-files=all -- conformance/goldens/Foundation/IndexSet '
                  'conformance/goldens/_holdout/Foundation/IndexSet) || status=$?; kept=0; while IFS= read -r line; do '
                  'test -n "$line" || continue; code=${line:0:2}; path=${line:3}; case "$code" in *D*) public=; probe=; held=; case "$path" in '
                  'conformance/goldens/_holdout/Foundation/IndexSet/*.json) rel=${path#conformance/goldens/_holdout/}; '
                  'public=conformance/goldens/$rel; probe=conformance/probes/${rel%.json}.swift; held=conformance/holdout/${rel%.json}.swift;; esac; '
                  'if test -n "$public" && test -f "$public" && ! test -L "$public" && { printf \'%s\\n\' "$listed" | grep -q -x -F '
                  '-e "?? $public" -e "A  $public" -e "AM $public" -e " M $public" -e "M  $public" -e "MM $public" || '
                  '{ test -f "$probe" && ! test -L "$probe" && ! test -e "$held" && ! test -L "$held" && git cat-file -e "HEAD:$public" 2>/dev/null '
                  '&& ! printf \'%s\\n\' "$listed" | cut -c4- | grep -q -x -F -e "$public"; }; }; then echo "$path"; '
                  'else kept=$((kept + 1)); fi;; *) echo "$path";; esac; done <<< "$listed"; echo "kept=$kept"; echo "exit=$status"')
COMMIT_RULE = ("It prints the paths of the goldens to commit, one per line, then a line kept= and a line exit=. When the number after exit= "
               "is not 0, commit nothing of it. Otherwise commit every path it prints before the line kept=, and no other, in one commit, "
               "by explicit path and exactly as it is in the shard")
KEPT_RULE = "a golden it counts under kept is deleted, and not by the daemon, so never commit it and never restore, edit, move, or delete it"


class WorkflowGoldenCheckTest(NodeTest):
    """area-loop checks with git status that no golden of the area is uncommitted before the review
    (cycle 14: the reviewer read a unit without goldens and the gate answered NO_GOLDEN)."""

    def labels(self, calls):
        return [c["label"] for c in calls]

    def reviewers(self, calls):
        return [c for c in calls if c["agentType"] == "nashi-reviewer"]

    def test_the_check_runs_git_status_over_both_golden_directories_and_relays_only_a_count(self):
        _, calls = self.baseline([])
        helper = self.one(calls, "goldens review ")
        self.assertEqual((helper["agentType"], helper["phase"]), ("nashi-helper", "Oracle"))
        self.assertIn("cd %s and run: %s. Set exitStatus" % (SHARD, GOLDEN_STATUS), helper["prompt"])
        for phrase in ("Set uncommitted to the number of lines it printed before that line", "Report no path and no name of a file",
                       "Do not edit anything, do not commit, and do not retry"):
            self.assertIn(phrase, helper["prompt"])
        self.assertEqual(sorted(helper["schema"]["properties"]), ["detail", "exitStatus", "uncommitted"])
        self.assertEqual(sorted(helper["schema"]["required"]), ["exitStatus", "uncommitted"])
        _, critical = self.baseline([], item={"critical": True})
        self.assertEqual(self.one(critical, "goldens review ")["agentType"], "nashi-helper-critical")

    def test_it_comes_after_the_oracle_and_before_the_reviewer_also_on_a_retry_that_asks_no_oracle(self):
        for base, before, list_check in ((None, "oracle ", "quarantine oracle "), (WorkflowBaselineTest.RETRY, "state ", "quarantine start ")):
            with self.subTest(retry=base is not None):
                result, calls = self.baseline([], base=base)
                labels = self.labels(calls)
                at = labels.index("goldens review " + AREA)
                # Between them only the check of the quarantine list and the measure of the holdout gap, which changes no file.
                self.assertEqual(labels[at - 3:at], [before + AREA, list_check + AREA, "gap1 " + AREA])
                self.assertEqual(labels[at + 1:at + 3], ["commits review " + AREA, "review1 " + AREA])
                self.assertEqual(result["status"], "merged")
                self.assertEqual([l for l in labels if l.startswith("golden-commit ")], [])

    def test_an_ordinary_area_is_checked_before_its_implementer(self):
        result, calls = self.plain([])
        labels = self.labels(calls)
        at = labels.index("goldens implement " + AREA)
        self.assertEqual((labels[at - 2], labels[at - 1], labels[at + 1], labels[at + 2]),
                         ("oracle " + AREA, "quarantine oracle " + AREA, "commits before " + AREA, "impl " + AREA))
        self.assertIn("cd %s and run: %s. Set exitStatus" % (SHARD, GOLDEN_STATUS), calls[at]["prompt"])
        self.assertEqual(result["status"], "merged")
        result, calls = self.plain([["goldens implement again ", UNCOMMITTED], ["goldens implement ", UNCOMMITTED], ["golden-commit ", COMMITTED]])
        self.assertEqual((result["status"], result["stage"]), ("lost", "golden-check"))
        self.assertEqual(self.labels(calls)[-1], "goldens implement again " + AREA)
        self.assertEqual([c for c in calls if c["label"].startswith(("impl ", "review", "merge "))], [])

    def test_the_goldens_the_second_oracle_pass_wrote_are_checked_before_the_merge(self):
        review = [["review1 ", {"findings": [PUBLIC_PROBE]}], ["probe-review ", PROBE_FIXED], ["oracle-again ", ORACLE_DONE]]
        result, calls = self.baseline(review)
        labels = self.labels(calls)
        at = labels.index("oracle-again " + AREA)
        self.assertEqual(labels[at + 1:at + 3], ["quarantine oracle-again " + AREA, "goldens merge " + AREA])
        self.assertEqual(result["status"], "merged")
        result, calls = self.baseline(review + [["goldens merge again ", UNCOMMITTED], ["goldens merge ", UNCOMMITTED], ["golden-commit ", COMMITTED]])
        self.assertEqual((result["status"], result["stage"]), ("lost", "golden-check"))
        self.assertEqual([c for c in calls if c["label"].startswith(("merge ", "failing "))], [])
        # Without a second oracle pass nothing new was written, and the check is not repeated.
        _, calls = self.baseline([["review1 ", {"findings": [MEMO]}], ["fix ", FIXED, "Fix"]])
        self.assertEqual([l for l in self.labels(calls) if l.startswith("goldens merge")], [])

    def test_uncommitted_goldens_are_committed_by_a_helper_and_checked_again(self):
        result, calls = self.baseline([["goldens review again ", CLEAN], ["goldens review ", UNCOMMITTED], ["golden-commit ", COMMITTED]])
        labels = self.labels(calls)
        at = labels.index("goldens review " + AREA)
        self.assertEqual(labels[at:at + 5], ["goldens review " + AREA, "golden-commit review " + AREA, "goldens review again " + AREA,
                                             "commits review " + AREA, "review1 " + AREA])
        self.assertEqual(result["status"], "merged")
        helper = self.one(calls, "golden-commit ")
        self.assertEqual((helper["agentType"], helper["phase"]), ("nashi-helper", "Oracle"))
        for phrase in ("Then run: %s. %s" % (GOLDEN_COMMITS, COMMIT_RULE), KEPT_RULE, "the two go in the same commit",
                       "Never edit, move, or delete a golden yourself, and commit nothing else",
                       "Then run %s again and say in summary only how many lines" % GOLDEN_STATUS, 'the trailer "Item: %s"' % AREA,
                       "Work only inside the shard worktree %s" % SHARD):
            self.assertIn(phrase, helper["prompt"])
        again = self.one(calls, "goldens review again ")
        self.assertIn("cd %s and run: %s. Set exitStatus" % (SHARD, GOLDEN_STATUS), again["prompt"])

    def test_goldens_still_uncommitted_lose_the_unit_before_any_reviewer(self):
        cases = [
            ("still there", [["goldens review again ", {"exitStatus": 0, "uncommitted": 1}], ["goldens review ", UNCOMMITTED], ["golden-commit ", COMMITTED]],
             "1 goldens of Foundation/IndexSet are still uncommitted"),
            ("nobody committed", [["goldens review ", UNCOMMITTED], ["golden-commit ", None]], "the helper that commits them gave no answer"),
            ("second check unknown", [["goldens review again ", None], ["goldens review ", UNCOMMITTED], ["golden-commit ", COMMITTED]], "gave no answer"),
        ]
        for what, answers, reason in cases:
            with self.subTest(what=what):
                result, calls = self.baseline(answers)
                self.assertEqual((result["status"], result["stage"]), ("lost", "golden-check"), result)
                self.assertIn(reason, result["reason"])
                self.assertEqual(self.reviewers(calls), [])
                self.assertEqual([c for c in calls if "harness/merge-request" in c["prompt"] or "harness/item revert" in c["prompt"]], [])

    def test_a_check_that_gave_no_usable_count_loses_the_unit_and_commits_nothing(self):
        unusable = [None, {"exitStatus": 128, "uncommitted": 0}, {"exitStatus": -1, "uncommitted": 0}, {"exitStatus": "0", "uncommitted": 0},
                    {"exitStatus": 0, "uncommitted": -1}, {"exitStatus": 0, "uncommitted": 1.5}, {"exitStatus": 0, "uncommitted": "0"}, {"exitStatus": 0}]
        for answer in unusable:
            with self.subTest(answer=answer):
                result, calls = self.baseline([["goldens review ", answer]])
                self.assertEqual((result["status"], result["stage"]), ("lost", "golden-check"), result)
                self.assertTrue(result["reason"])
                self.assertEqual(self.labels(calls)[-1], "goldens review " + AREA)
                self.assertEqual(self.reviewers(calls), [])

    def test_the_result_of_a_lost_unit_names_no_golden(self):
        # What git status prints names the goldens, the holdout's among them; a helper that relays it must not reach the result.
        printed = ("?? conformance/goldens/_holdout/Foundation/IndexSet/held_shift_basic.json\n"
                   " M conformance/goldens/Foundation/IndexSet/shift_basic.json\nexit=0")
        for committed in (True, False):
            with self.subTest(committed=committed):
                result, calls = self.baseline([["goldens review again ", UNCOMMITTED], ["goldens review ", UNCOMMITTED],
                                               ["golden-commit ", {"committed": committed, "summary": printed, "rootCause": printed}]])
                self.assertEqual((result["status"], result["stage"]), ("lost", "golden-check"))
                self.assertIn("2 goldens of Foundation/IndexSet are still uncommitted", result["reason"])
                self.assertNotRegex(json.dumps(result), r"\.json|held|shift_basic")
                self.assertIn("say in summary only how many lines it printed before its last line: no path and no name of a file",
                              self.one(calls, "golden-commit ")["prompt"])

    def test_the_oracle_and_the_author_of_rejected_probes_are_told_to_leave_no_golden_uncommitted(self):
        rejected = dict(ORACLE_DONE, rejected=[{"probe": "Foundation/IndexSet/x", "reason": "build error"}])
        _, calls = self.baseline([["oracle ", rejected], ["probe-fix ", ORACLE_DONE]])
        for prefix in ("oracle ", "probe-fix "):
            prompt = self.one(calls, prefix)["prompt"]
            self.assertIn("Before you answer, run in the shard: %s. It must print nothing before its last line: when it prints anything, run: %s. %s"
                          % (GOLDEN_STATUS, GOLDEN_COMMITS, COMMIT_RULE), prompt, prefix)
            self.assertIn(KEPT_RULE, prompt, prefix)
            self.assertIn("Then run that first command again: it must now print nothing before its last line.", prompt, prefix)

    def test_the_hooks_let_a_helper_run_the_check(self):
        shard = os.path.join(ROOT, ".worktrees", "shard-9")
        for role in ("nashi-helper", "nashi-helper-critical"):
            for command in (GOLDEN_STATUS, GOLDEN_COMMITS):
                allowed, why = hook_allows("cd %s && %s" % (shard, command), role, shard)
                self.assertTrue(allowed, why)

    # The command run for real

    def git(self, repo, *args):
        proc = subprocess.run(GIT + list(args), cwd=repo, env=GIT_ENV, text=True, capture_output=True, timeout=60)
        self.assertEqual(proc.returncode, 0, proc.stderr)
        return proc.stdout

    def write(self, repo, path, content):
        os.makedirs(os.path.dirname(os.path.join(repo, path)), exist_ok=True)
        with open(os.path.join(repo, path), "w") as f:
            f.write(content)

    def relayed(self, repo):
        """What a helper that follows the prompt relays after running the command in repo."""
        return relayed_status(GOLDEN_STATUS, repo, GIT_ENV)

    def test_the_command_counts_every_golden_of_the_area_that_is_not_committed_and_no_other_file(self):
        repo = os.path.join(self.tmp.name, "goldens")
        os.makedirs(repo)
        self.git(repo, "init", "-q", "-b", "main")
        public, held = "conformance/goldens/Foundation/IndexSet/", "conformance/goldens/_holdout/Foundation/IndexSet/"
        self.write(repo, "README.md", "x\n")
        self.git(repo, "add", "--", "README.md")
        self.git(repo, "commit", "-q", "-m", "[M1][harness] Start", "--", "README.md")
        self.assertEqual(self.relayed(repo), CLEAN, "an area without goldens has none uncommitted")
        # What belongs to other areas and other kinds of file is not counted.
        self.write(repo, "conformance/goldens/Foundation/IndexSetOther/a.json", "{}\n")
        self.write(repo, "conformance/goldens/_holdout/Foundation/Data/a.json", "{}\n")
        self.write(repo, "conformance/probes/Foundation/IndexSet/a.swift", "\n")
        self.assertEqual(self.relayed(repo), CLEAN)
        # Untracked goldens, each file counted, in both sets.
        self.write(repo, public + "a.json", "{}\n")
        self.write(repo, public + "b.json", "{}\n")
        self.assertEqual(self.relayed(repo), {"exitStatus": 0, "uncommitted": 2})
        self.write(repo, held + "h.json", "{}\n")
        self.assertEqual(self.relayed(repo), {"exitStatus": 0, "uncommitted": 3})
        # Staged is not committed.
        self.git(repo, "add", "--", public + "a.json")
        self.assertEqual(self.relayed(repo), {"exitStatus": 0, "uncommitted": 3})
        # What the helper is told to do clears it: each listed path added and committed.
        paths = [public + "a.json", public + "b.json", held + "h.json"]
        self.git(repo, "add", "--", *paths)
        self.git(repo, "commit", "-q", "-m", "[M1][Foundation] Goldens", "--", *paths)
        self.assertEqual(self.relayed(repo), CLEAN)
        # A golden the oracle wrote again, and one that is gone, are uncommitted too.
        self.write(repo, public + "a.json", '{"v": 2}\n')
        os.remove(os.path.join(repo, held + "h.json"))
        self.assertEqual(self.relayed(repo), {"exitStatus": 0, "uncommitted": 2})
        # Outside a repository git fails, which is not a count of 0.
        proc = subprocess.run(["bash", "-c", GOLDEN_STATUS], cwd=repo, env=dict(GIT_ENV, GIT_DIR=os.path.join(repo, "no-such-git-dir")), text=True, capture_output=True)
        self.assertRegex(proc.stdout.splitlines()[-1], r"^exit=[1-9][0-9]*$")
        result, _ = self.baseline([["goldens review ", {"exitStatus": int(proc.stdout.splitlines()[-1][5:]), "uncommitted": 0}]])
        self.assertEqual((result["status"], result["stage"]), ("lost", "golden-check"))

    def commits(self, repo, env=None):
        """What the command of the paths to commit prints in repo: the paths, kept, and the exit status."""
        proc = subprocess.run(["bash", "-c", GOLDEN_COMMITS], cwd=repo, env=env or GIT_ENV, text=True, capture_output=True, timeout=60)
        lines = proc.stdout.splitlines()
        self.assertGreaterEqual(len(lines), 2, proc.stdout + proc.stderr)
        self.assertRegex(lines[-2], r"^kept=[0-9]+$")
        self.assertRegex(lines[-1], r"^exit=[0-9]+$")
        return sorted(lines[:-2]), int(lines[-2][5:]), int(lines[-1][5:])

    def test_a_deleted_golden_is_committed_only_as_the_holdout_golden_the_daemon_replaced(self):
        repo = os.path.join(self.tmp.name, "replaced")
        os.makedirs(repo)
        self.git(repo, "init", "-q", "-b", "main")
        public, held = "conformance/goldens/Foundation/IndexSet/", "conformance/goldens/_holdout/Foundation/IndexSet/"
        committed = [held + "moved.json", held + "gone.json", held + "kept.json", public + "steady.json", held + "linked.json",
                     held + "dir.json", "conformance/goldens/_holdout/Foundation/Data/elsewhere.json"]
        for path in committed:
            self.write(repo, path, "{}\n")
        self.git(repo, "add", "--", *committed)
        self.git(repo, "commit", "-q", "-m", "[M1][Foundation] Goldens", "--", *committed)
        self.assertEqual(self.commits(repo), ([], 0, 0))
        # The daemon wrote the public golden of a moved probe and removed its holdout golden: both are listed.
        self.write(repo, public + "moved.json", '{"v": 1}\n')
        os.remove(os.path.join(repo, held + "moved.json"))
        self.assertEqual(self.commits(repo), (sorted([public + "moved.json", held + "moved.json"]), 0, 0))
        # Staged, the public golden still counts as written beside the removal.
        self.git(repo, "add", "--", public + "moved.json")
        self.assertEqual(self.commits(repo), (sorted([public + "moved.json", held + "moved.json"]), 0, 0))
        # A holdout golden deleted without a public golden of its id beside it is kept.
        os.remove(os.path.join(repo, held + "gone.json"))
        self.assertEqual(self.commits(repo), (sorted([public + "moved.json", held + "moved.json"]), 1, 0))
        # So is one whose public golden is committed and unchanged, and a deleted public golden.
        os.remove(os.path.join(repo, public + "steady.json"))
        self.write(repo, public + "kept.json", "{}\n")
        self.git(repo, "add", "--", public + "kept.json")
        self.git(repo, "commit", "-q", "-m", "[M1][Foundation] Kept", "--", public + "kept.json")
        os.remove(os.path.join(repo, held + "kept.json"))
        self.assertEqual(self.commits(repo), (sorted([public + "moved.json", held + "moved.json"]), 3, 0))
        # A public name that is a link or a directory is no golden the daemon wrote.
        os.symlink(os.path.join(repo, "README"), os.path.join(repo, public + "linked.json"))
        os.remove(os.path.join(repo, held + "linked.json"))
        os.makedirs(os.path.join(repo, public + "dir.json"))
        self.write(repo, public + "dir.json/inner.json", "{}\n")
        os.remove(os.path.join(repo, held + "dir.json"))
        paths, kept, status = self.commits(repo)
        self.assertEqual((kept, status), (5, 0))
        self.assertNotIn(held + "linked.json", paths)
        self.assertNotIn(held + "dir.json", paths)
        # A deletion of another area is not this area's to list or count.
        os.remove(os.path.join(repo, "conformance/goldens/_holdout/Foundation/Data/elsewhere.json"))
        self.write(repo, "conformance/goldens/Foundation/Data/elsewhere.json", "{}\n")
        self.assertEqual(self.commits(repo)[1], 5)
        # What the helper is told to do commits the replacement in one commit and leaves the rest.
        for path in (public + "linked.json", public + "dir.json/inner.json"):
            os.remove(os.path.join(repo, path))
        os.rmdir(os.path.join(repo, public + "dir.json"))
        paths, kept, _ = self.commits(repo)
        self.assertEqual(paths, sorted([public + "moved.json", held + "moved.json"]))
        self.git(repo, "add", "--", *paths)
        self.git(repo, "commit", "-q", "-m", "[M1][Foundation] Replace", "--", *paths)
        self.assertEqual(sorted(line for line in self.git(repo, "show", "--name-status", "--format=", "HEAD").split("\n") if line),
                         ["A\t" + public + "moved.json", "D\t" + held + "moved.json"])
        self.assertEqual(self.commits(repo), ([], 5, 0))
        self.assertEqual(self.relayed(repo)["uncommitted"], 5)
        # Outside a repository git fails, which is not an empty list.
        self.assertNotEqual(self.commits(repo, dict(GIT_ENV, GIT_DIR=os.path.join(repo, "no-such-git-dir")))[2], 0)

    def test_a_removal_beside_a_public_golden_written_again_with_the_same_bytes_is_committed(self):
        # A first request wrote the public golden and could not remove the holdout golden, so both
        # were committed; a later request writes the same bytes and removes it: git sees only the removal.
        repo = os.path.join(self.tmp.name, "same")
        os.makedirs(repo)
        self.git(repo, "init", "-q", "-b", "main")
        public, held = "conformance/goldens/Foundation/IndexSet/", "conformance/goldens/_holdout/Foundation/IndexSet/"
        probes, holdout = "conformance/probes/Foundation/IndexSet/", "conformance/holdout/Foundation/IndexSet/"
        committed = [public + "moved.json", held + "moved.json", probes + "moved.swift",
                     public + "back.json", held + "back.json", holdout + "back.swift",
                     public + "orphan.json", held + "orphan.json"]
        for path in committed:
            self.write(repo, path, "{}\n")
        self.git(repo, "add", "--", *committed)
        self.git(repo, "commit", "-q", "-m", "[M1][Foundation] Both", "--", *committed)
        os.remove(os.path.join(repo, held + "moved.json"))
        self.assertEqual(self.commits(repo), ([held + "moved.json"], 0, 0))
        # Not when the probe of the id is in the holdout, or when no public probe of the id is there.
        os.remove(os.path.join(repo, held + "back.json"))
        os.remove(os.path.join(repo, held + "orphan.json"))
        self.assertEqual(self.commits(repo), ([held + "moved.json"], 2, 0))
        # Not when the public probe is a link.
        os.remove(os.path.join(repo, probes + "moved.swift"))
        os.symlink(os.path.join(repo, holdout + "back.swift"), os.path.join(repo, probes + "moved.swift"))
        self.assertEqual(self.commits(repo)[:2], ([], 3))
        os.remove(os.path.join(repo, probes + "moved.swift"))
        self.write(repo, probes + "moved.swift", "{}\n")
        paths, kept, _ = self.commits(repo)
        self.assertEqual((paths, kept), ([held + "moved.json"], 2))
        self.git(repo, "add", "--", *paths)
        self.git(repo, "commit", "-q", "-m", "[M1][Foundation] Replace", "--", *paths)
        self.assertEqual(self.commits(repo), ([], 2, 0))

    def test_a_staged_replacement_is_two_paths_and_not_a_rename(self):
        repo = os.path.join(self.tmp.name, "renamed")
        os.makedirs(repo)
        self.git(repo, "init", "-q", "-b", "main")
        public, held = "conformance/goldens/Foundation/IndexSet/", "conformance/goldens/_holdout/Foundation/IndexSet/"
        content = '{"probe": "x", "values": [1, 2, 3, 4, 5, 6, 7, 8, 9, 10]}\n'
        self.write(repo, held + "x.json", content)
        self.git(repo, "add", "--", held + "x.json")
        self.git(repo, "commit", "-q", "-m", "[M1][Foundation] Held", "--", held + "x.json")
        self.write(repo, public + "x.json", content)
        os.remove(os.path.join(repo, held + "x.json"))
        # Both staged, as after a commit that was refused: git would report one rename line.
        self.git(repo, "add", "--", public + "x.json", held + "x.json")
        self.assertIn("R  ", self.git(repo, "status", "--porcelain", "--", "conformance"))
        self.assertEqual(self.commits(repo), (sorted([public + "x.json", held + "x.json"]), 0, 0))
        self.assertEqual(self.relayed(repo), {"exitStatus": 0, "uncommitted": 2})

    def test_goldens_still_uncommitted_because_one_is_deleted_name_the_rule(self):
        result, _ = self.baseline([["goldens review again ", {"exitStatus": 0, "uncommitted": 1}], ["goldens review ", UNCOMMITTED], ["golden-commit ", COMMITTED]])
        self.assertEqual((result["status"], result["stage"]), ("lost", "golden-check"))
        self.assertIn("except a deleted golden, which is committed only as the holdout golden that the oracle daemon removed together with "
                      "the public golden of the same id that it wrote", result["reason"])


QUARANTINE_STATUS = ('status=0; tracked=$(git ls-tree --name-only HEAD -- conformance/quarantine.txt) || status=$?; missing=0; '
                     'if test -n "$tracked" && ! test -f conformance/quarantine.txt; then missing=1; fi; '
                     'changed=$({ test -z "$tracked" || git show HEAD:conformance/quarantine.txt; } | diff - conformance/quarantine.txt 2>/dev/null '
                     "| grep '^[<>] '); "
                     """echo "own=$(printf '%s\\n' "$changed" | grep -c '^[<>] Foundation/IndexSet/')"; """
                     """echo "other=$(printf '%s\\n' "$changed" | grep '^[<>] ' | grep -c -v '^[<>] Foundation/IndexSet/')"; """
                     'echo "missing=$missing"; echo "exit=$status"')


def lines(own=0, other=0, missing=0, status=0):
    """What a helper relays of the uncommitted lines of the quarantine list."""
    return {"exitStatus": status, "own": own, "other": other, "missing": missing}


LIST_CLEAN = lines()
LIST_CHANGED = lines(own=1)
# Lines the daemon wrote for another area: another item of the same shard, or a run of one that stopped.
LIST_OF_OTHERS = lines(other=2)
LIST_OF_BOTH = lines(own=1, other=2)
# A request answered from the oracle's cache: no golden is new, and one probe has none because it is quarantined.
ORACLE_CACHED = dict(ORACLE_DONE, exitStatus=1, goldens=0, quarantined=["Foundation/IndexSet/unstable"])


def relayed_status(command, repo, env):
    """What a helper that follows the prompt of a git status check relays after running the command in repo."""
    proc = subprocess.run(["bash", "-c", command], cwd=repo, env=env, text=True, capture_output=True, timeout=60)
    lines = proc.stdout.splitlines()
    status = re.fullmatch(r"exit=(-?[0-9]+)", lines[-1]) if lines else None
    return {"exitStatus": int(status.group(1)) if status else -1, "uncommitted": len(lines) - 1}


def relayed_lines(command, repo, env):
    """What a helper that follows the prompt of the check of the quarantine list relays after running the command in repo."""
    proc = subprocess.run(["bash", "-c", command], cwd=repo, env=env, text=True, capture_output=True, timeout=60)
    printed = dict(line.split("=", 1) for line in proc.stdout.splitlines() if "=" in line)
    number = lambda name: int(printed[name]) if re.fullmatch(r"-?[0-9]+", printed.get(name, "")) else -1
    return {"exitStatus": number("exit"), "own": number("own"), "other": number("other"), "missing": number("missing")}


class WorkflowQuarantineListTest(NodeTest):
    """area-loop commits conformance/quarantine.txt as the oracle daemon left it, with or without new
    goldens (cycle 51, ADR-0046: the gate on main judged the probes of an uncommitted list NO_GOLDEN)."""

    COMMITS_IT = [["quarantine-commit ", COMMITTED]]

    def labels(self, calls):
        return [c["label"] for c in calls]

    def changed(self, when, after=LIST_CLEAN):
        """The answers of a list that is changed at that check and, after the helper's commit, as after says."""
        return [["quarantine %s again " % when, after], ["quarantine %s " % when, LIST_CHANGED]] + self.COMMITS_IT

    def assert_not_submitted(self, calls):
        self.assertEqual([c for c in calls if c["agentType"] == "nashi-reviewer"], [])
        self.assertEqual([c for c in calls if "harness/merge-request" in c["prompt"] or "harness/item revert" in c["prompt"]], [])

    # What the agents of the oracle stage are told

    def test_every_agent_that_asks_the_oracle_is_told_to_commit_the_list_with_or_without_goldens(self):
        for prefix, before in ORACLE_AGENTS:
            with self.subTest(agent=prefix):
                _, calls = self.baseline(before + [[prefix, ORACLE_DONE]])
                prompt = self.one(calls, prefix)["prompt"]
                for phrase in ("and conformance/quarantine.txt when the daemon appended lines of this area to it, as told below.",
                               "Then run: %s. It counts the lines of conformance/quarantine.txt that are not committed" % QUARANTINE_STATUS,
                               "When own is above 0 and other and missing are 0, the oracle daemon appended lines for probes of this area, so commit that file by "
                               "explicit path, exactly as the daemon left it and under the same trailer, whether or not there was a golden to commit",
                               "When other is above 0, the list holds uncommitted lines of another area, which are another unit's: do not commit the list",
                               "When missing is 1, the list is gone, which is not the daemon's doing: commit nothing of it.",
                               "Never edit the list.", 'the trailer "Item: %s"' % AREA):
                    self.assertIn(phrase, prompt)
                # The goldens come first and are still asked for.
                self.assertLess(prompt.index(GOLDEN_STATUS), prompt.index(QUARANTINE_STATUS))
        _, calls = self.plain([])
        self.assertIn("Then run: %s." % QUARANTINE_STATUS, self.one(calls, "oracle ")["prompt"])

    # The check after every oracle stage

    def test_a_helper_checks_the_list_after_every_oracle_stage_whatever_its_agent_answered(self):
        for prefix, before in ORACLE_AGENTS:
            stage = "oracle-again" if "again" in prefix or "refix" in prefix else "oracle"
            with self.subTest(agent=prefix):
                result, calls = self.baseline(before + [[prefix, ORACLE_DONE]])
                labels = self.labels(calls)
                self.assertEqual(labels[labels.index(prefix + AREA) + 1], "quarantine %s %s" % (stage, AREA))
                self.assertEqual(len([l for l in labels if l.startswith("quarantine %s " % stage)]), 1)
                self.assertEqual(result["status"], "merged")
                helper = calls[labels.index("quarantine %s %s" % (stage, AREA))]
                self.assertEqual((helper["agentType"], helper["phase"]), ("nashi-helper", "Oracle"))
                self.assertIn("cd %s and run: %s. It prints four lines" % (SHARD, QUARANTINE_STATUS), helper["prompt"])
                for phrase in ('own to the number after "own=", other to the number after "other=", and missing to the number after "missing="',
                               "Report no line of the list and no name of a probe", "Do not edit anything, do not commit, and do not retry"):
                    self.assertIn(phrase, helper["prompt"])
                self.assertEqual(sorted(helper["schema"]["required"]), ["exitStatus", "missing", "other", "own"])
                self.assertEqual([l for l in labels if l.startswith("quarantine-commit ")], [], "a list that is committed was committed again")
        _, calls = self.baseline([], item={"critical": True})
        for check in [c for c in calls if c["label"].startswith("quarantine ")]:
            self.assertEqual(check["agentType"], "nashi-helper-critical", check["label"])

    def test_the_passes_of_a_redraw_are_checked_too(self):
        result, calls = self.baseline([["gap1 ", GAP_OVER], ["redraw1 ", REDRAWN], ["oracle-redraw1 ", ORACLE_DONE], ["gap2 ", GAP_UNDER]]
                                      + self.changed("oracle-redraw1"))
        labels = self.labels(calls)
        at = labels.index("oracle-redraw1 " + AREA)
        self.assertEqual(labels[at + 1:at + 5], ["quarantine oracle-redraw1 " + AREA, "quarantine-commit oracle-redraw1 " + AREA,
                                                 "quarantine oracle-redraw1 again " + AREA, "gap2 " + AREA])
        self.assertEqual(result["status"], "merged")

    def test_a_list_the_daemon_changed_is_committed_although_the_run_produced_no_golden(self):
        # Cycle 51: every probe was answered from the cache, so the helper had no golden to commit and committed nothing.
        for launch, after in ((self.baseline, "gap1 "), (self.plain, "goldens implement ")):
            with self.subTest(after=after):
                result, calls = launch([["oracle ", ORACLE_CACHED]] + self.changed("oracle"))
                labels = self.labels(calls)
                at = labels.index("oracle " + AREA)
                self.assertEqual(labels[at + 1:at + 5], ["quarantine oracle " + AREA, "quarantine-commit oracle " + AREA, "quarantine oracle again " + AREA,
                                                         after + AREA])
                self.assertEqual(result["status"], "merged")
                helper = self.one(calls, "quarantine-commit ")
                self.assertEqual((helper["agentType"], helper["phase"]), ("nashi-helper", "Oracle"))
                for phrase in ('Run: %s. Only when it prints "missing=0", "other=0", and a number above 0 after "own=", commit the file by explicit path and '
                               "exactly as it is in the shard" % QUARANTINE_STATUS, "`git add -- conformance/quarantine.txt` and commit that one path",
                               "Never edit the list (PROMPT_AMENDMENTS item 15), and commit nothing else",
                               'When it prints a number above 0 after "other=", the list also holds uncommitted lines that are not of this area, which belong '
                               "to another unit: commit nothing",
                               'When it prints "missing=1", the list is gone, which is not the daemon\'s doing: commit nothing',
                               'the trailer "Item: %s"' % AREA, "Work only inside the shard worktree %s" % SHARD,
                               "no line of the list and no name of a probe"):
                    self.assertIn(phrase, helper["prompt"])
                self.assertIn("cd %s and run: %s. It prints four lines" % (SHARD, QUARANTINE_STATUS), self.one(calls, "quarantine oracle again ")["prompt"])
                # The commit comes before the unit's commits are listed for the reviewers and before the merge.
                self.assertLess(labels.index("quarantine-commit oracle " + AREA), labels.index("review1 " + AREA))
                self.assertLess(labels.index("quarantine-commit oracle " + AREA), labels.index("merge " + AREA))

    def test_an_oracle_stage_that_stops_is_followed_by_no_check_and_the_next_run_commits_at_its_start(self):
        result, calls = self.baseline([["oracle ", ORACLE_UNREACHABLE]])
        self.assertEqual(result["status"], "waiting-for-oracle")
        self.assertEqual([l for l in self.labels(calls) if l.startswith("quarantine")], ["quarantine start " + AREA])
        result, calls = self.baseline(self.changed("start"), base=WorkflowBaselineTest.RETRY)
        self.assertEqual(result["status"], "merged")
        self.assertEqual(len([l for l in self.labels(calls) if l.startswith("quarantine-commit start ")]), 1)

    # The check at the start of a run

    def test_a_run_checks_the_list_at_its_start_before_any_author_and_commits_what_it_finds(self):
        runs = (("baseline", lambda extra: self.baseline(extra), ["commits held "], "spec "),
                ("baseline retry without an oracle", lambda extra: self.baseline(extra, base=WorkflowBaselineTest.RETRY), ["commits held ", "state "], "gap1 "),
                ("ordinary", self.plain, [], "spec "))
        for what, launch, before, after in runs:
            with self.subTest(run=what):
                result, calls = launch([])
                labels = self.labels(calls)
                at = len(before)
                self.assertEqual(labels[:at + 2], [b + AREA for b in before] + ["quarantine start " + AREA, after + AREA])
                self.assertIn("cd %s and run: %s. It prints four lines" % (SHARD, QUARANTINE_STATUS), calls[at]["prompt"])
                self.assertEqual(result["status"], "merged")
                result, calls = launch(self.changed("start"))
                labels = self.labels(calls)
                self.assertEqual(labels[:at + 4], [b + AREA for b in before] + ["quarantine start " + AREA, "quarantine-commit start " + AREA,
                                                                                 "quarantine start again " + AREA, after + AREA])
                self.assertEqual(result["status"], "merged")
                self.assertIn('the trailer "Item: %s"' % AREA, self.one(calls, "quarantine-commit ")["prompt"])
                self.assertLess(labels.index("quarantine-commit start " + AREA), labels.index("review1 " + AREA))

    def test_a_commit_of_the_list_alone_is_not_taken_for_a_memo_whichever_run_made_it(self):
        uncommitted_spec = [["spec ", dict(SPEC_DONE, committed=False)]]
        work = WORK_COMMITS % AREA
        # The unit holds commits of the list alone, this run's or an earlier run's: the command lists none of them.
        for start in (self.changed("start"), []):
            with self.subTest(committed_in_this_run=bool(start)):
                result, calls = self.plain(start + uncommitted_spec + [["commits spec ", listed()]])
                self.assertEqual((result["status"], result["stage"]), ("lost", "spec"))
                self.assertIn("the unit holds no commit but those of conformance/quarantine.txt alone", result["reason"])
                self.assertEqual(self.labels(calls)[-1], "commits spec " + AREA)
                self.assertIn("cd %s and run: %s. Set exitStatus" % (SHARD, work), calls[-1]["prompt"])
                # A commit of an author is an earlier run's work.
                result, calls = self.plain(start + uncommitted_spec + [["commits spec ", listed(EARLIER)]])
                self.assertEqual(result["status"], "merged")
        # In a baseline area the same list decides whether the run is a retry, what the authors are told, and whether there is a memo.
        result, calls = self.baseline(uncommitted_spec)
        self.assertEqual((result["status"], result["stage"]), ("lost", "spec"))
        self.assertIn("the unit holds no commit but those of conformance/quarantine.txt alone", result["reason"])
        self.assertIn("cd %s and run: %s. Set exitStatus" % (SHARD, work), self.one(calls, "commits held ")["prompt"])
        self.assertEqual([l for l in self.labels(calls) if l.startswith("state ")], [], "a unit without an author's commit was taken for a retry")
        self.assertNotIn("An earlier run of this unit left", self.one(calls, "spec ")["prompt"])
        self.assertEqual(self.labels(calls)[-1], "spec " + AREA)
        # The reviewers and the implementer's check still read every commit of the unit, that of the list among them.
        _, calls = self.baseline([])
        self.assertIn('run: harness/item commits %s; echo "exit=$?". Set exitStatus' % AREA, self.one(calls, "commits review ")["prompt"])
        _, calls = self.plain([])
        for label in ("commits before ", "commits after "):
            self.assertIn('run: harness/item commits %s; echo "exit=$?". Set exitStatus' % AREA, self.one(calls, label)["prompt"])

    def test_the_command_of_an_authors_commits_leaves_out_the_commits_of_the_list_alone(self):
        repo = os.path.join(self.tmp.name, "work")
        os.makedirs(os.path.join(repo, "harness"))
        shutil.copy(os.path.join(ROOT, "harness", "item"), os.path.join(repo, "harness", "item"))
        self.git(repo, "init", "-q", "-b", "main")
        path = "conformance/quarantine.txt"
        self.write(repo, path, "# header\n")
        self.git(repo, "add", "--", "harness/item", path)
        self.git(repo, "commit", "-q", "-m", "[M1][harness] Start", "--", "harness/item", path)
        self.git(repo, "checkout", "-q", "-b", "shard-9")

        def commit(paths, unit):
            self.git(repo, "add", "--", *paths)
            self.git(repo, "commit", "-q", "-m", "[M1][x] Commit\n\nBody.\n\nItem: %s" % unit, "--", *paths)
            return self.git(repo, "rev-parse", "HEAD").strip()

        def relayed(command):
            proc = subprocess.run(["bash", "-c", command], cwd=repo, env=GIT_ENV, text=True, capture_output=True, timeout=60)
            printed = proc.stdout.splitlines()
            status = re.fullmatch(r"exit=(-?[0-9]+)", printed[-1]) if printed else None
            return {"exitStatus": int(status.group(1)) if status else -1, "commits": [line for line in printed[:-1] if line]}

        work, every = WORK_COMMITS % AREA, 'harness/item commits %s; echo "exit=$?"' % AREA
        self.assertEqual(relayed(work), listed())
        # The list alone, as a helper of an earlier run committed it.
        self.write(repo, path, "# header\n%s/a oracle: 3 runs did not agree\n" % AREA)
        only_list = commit([path], AREA)
        self.assertEqual((relayed(every), relayed(work)), (listed(only_list), listed()))
        # With that answer a spec author without a commit ends the run, where the list of every commit let it go on.
        spec = [["spec ", dict(SPEC_DONE, committed=False)]]
        result, _ = self.plain(spec + [["commits spec ", relayed(work)]])
        self.assertEqual((result["status"], result["stage"]), ("lost", "spec"))
        result, _ = self.baseline(spec, base=[["commits held ", relayed(work)]] + WorkflowBaselineTest.FRESH)
        self.assertEqual((result["status"], result["stage"]), ("lost", "spec"))
        # A memo is work, a commit of the list beside another file is, and another unit's commit is not this unit's.
        self.write(repo, "docs/spec/memo.md", "memo\n")
        memo = commit(["docs/spec/memo.md"], AREA)
        self.write(repo, "other.txt", "x\n")
        commit(["other.txt"], "Foundation/Data")
        self.write(repo, path, "# header\n%s/a oracle: 3 runs did not agree\n%s/b oracle: 3 runs did not agree\n" % (AREA, AREA))
        self.write(repo, "conformance/goldens/a.json", "{}\n")
        beside = commit([path, "conformance/goldens/a.json"], AREA)
        self.assertEqual(relayed(every), listed(only_list, memo, beside))
        self.assertEqual(relayed(work), listed(memo, beside))
        result, _ = self.plain(spec + [["commits spec ", relayed(work)]])
        self.assertEqual(result["status"], "merged")
        # A failure of harness/item is not a unit without work.
        self.git(repo, "branch", "-m", "main", "trunk")
        broken = relayed(work)
        self.assertNotEqual(broken["exitStatus"], 0)
        result, _ = self.plain(spec + [["commits spec ", broken]])
        self.assertEqual((result["status"], result["stage"]), ("lost", "spec"))
        self.assertIn("did not exit with status 0", result["reason"])

    # Lines of another area: the list is one file for every item of the shard

    def test_lines_of_another_area_alone_are_left_to_their_unit_and_the_run_goes_on(self):
        for when in ("start", "oracle"):
            for launch in (self.baseline, self.plain):
                with self.subTest(when=when, launch=launch.__name__):
                    result, calls = launch([["quarantine %s " % when, LIST_OF_OTHERS]])
                    labels = self.labels(calls)
                    self.assertEqual([l for l in labels if l.startswith("quarantine-commit")], [], "another unit's lines were committed under this unit's trailer")
                    self.assertEqual([l for l in labels if l.startswith("quarantine %s again" % when)], [])
                    self.assertEqual(result["status"], "merged")

    def test_lines_of_this_area_beside_lines_of_another_lose_the_unit_and_nothing_is_committed(self):
        for when in ("start", "oracle"):
            for launch in (self.baseline, self.plain):
                with self.subTest(when=when, launch=launch.__name__):
                    result, calls = launch([["quarantine %s " % when, LIST_OF_BOTH]])
                    self.assertEqual((result["status"], result["stage"]), ("lost", "quarantine-check"), result)
                    for phrase in ("holds 1 uncommitted lines of %s and 2 uncommitted lines that are not of %s in the shard (%s)" % (AREA, AREA, when),
                                   "nothing was committed", "NO_GOLDEN", "each area's under its own unit's trailer"):
                        self.assertIn(phrase, result["reason"])
                    self.assertEqual(self.labels(calls)[-1], "quarantine %s %s" % (when, AREA))
                    self.assert_not_submitted(calls)
        # Lines of another area that arrive between the count and the commit: the helper is told to commit nothing, and the unit is lost.
        result, calls = self.baseline(self.changed("oracle", after=LIST_OF_BOTH))
        self.assertEqual((result["status"], result["stage"]), ("lost", "quarantine-check"))
        self.assertIn("2 uncommitted lines that are not of %s" % AREA, result["reason"])
        self.assert_not_submitted(calls)

    def test_two_items_of_one_shard_each_commit_the_lines_of_their_own_area_only(self):
        # Foundation/Data's oracle stage has left its lines; Foundation/IndexSet's daemon lines come while they are there, then alone.
        other = "Foundation/Data"
        items = [dict(BASELINE_ITEM), dict(BASELINE_ITEM, id=other)]
        answers = [["failing " + other, ALL_PASS], ["quarantine start " + AREA, LIST_OF_OTHERS], ["quarantine oracle " + other, LIST_CHANGED], ["quarantine oracle again " + other, LIST_CLEAN],
                   ["quarantine-commit ", COMMITTED]] + WorkflowBaselineTest.FRESH
        result, calls = self.workflow("area-loop", {"milestone": "M1", "shardDir": SHARD, "items": items}, answers)
        self.assertEqual([(r["id"], r["status"]) for r in result], [(AREA, "merged"), (other, "merged")], result)
        commits = [c for c in calls if c["label"].startswith("quarantine-commit")]
        self.assertEqual([c["label"] for c in commits], ["quarantine-commit oracle " + other])
        self.assertIn('the trailer "Item: %s"' % other, commits[0]["prompt"])
        self.assertNotIn('"Item: %s"' % AREA, commits[0]["prompt"])
        # Each check counts the lines of its own area.
        for area in (AREA, other):
            for check in [c for c in calls if c["label"].startswith("quarantine ") and c["label"].endswith(" " + area)]:
                self.assertIn("grep -c '^[<>] %s/'" % area, check["prompt"], check["label"])
                self.assertIn("grep -c -v '^[<>] %s/'" % area, check["prompt"], check["label"])

    def test_a_list_that_is_gone_loses_the_unit_and_nobody_is_told_to_commit_it(self):
        for when in ("start", "oracle"):
            for answer in (lines(missing=1), lines(own=3, missing=1)):
                with self.subTest(when=when, answer=answer):
                    result, calls = self.baseline([["quarantine %s " % when, answer]])
                    self.assertEqual((result["status"], result["stage"]), ("lost", "quarantine-check"), result)
                    self.assertIn("is committed and missing in the shard (%s), which is not the oracle daemon's doing" % when, result["reason"])
                    self.assertEqual([l for l in self.labels(calls) if l.startswith("quarantine-commit")], [])
                    self.assert_not_submitted(calls)

    # A list that stays uncommitted, and a check without an answer

    def test_a_list_still_uncommitted_loses_the_unit_before_any_reviewer_and_any_merge(self):
        cases = [
            ("still changed", lambda when: self.changed(when, after=LIST_CHANGED),
             "conformance/quarantine.txt still holds 1 uncommitted lines of %s in the shard (%%s)" % AREA),
            ("nobody committed", lambda when: [["quarantine %s " % when, LIST_CHANGED], ["quarantine-commit ", None]],
             "conformance/quarantine.txt holds 1 uncommitted lines of %s in the shard (%%s) and the helper that commits it gave no answer" % AREA),
            ("second check unknown", lambda when: self.changed(when, after=None),
             "gave no answer, so it is not known whether the lines of %s in conformance/quarantine.txt are committed" % AREA),
        ]
        for when in ("start", "oracle"):
            for launch in (self.baseline, self.plain):
                for what, answers, reason in cases:
                    with self.subTest(when=when, launch=launch.__name__, what=what):
                        result, calls = launch(answers(when))
                        self.assertEqual((result["status"], result["stage"]), ("lost", "quarantine-check"), result)
                        self.assertIn(reason % when if "%s" in reason else reason, result["reason"])
                        self.assert_not_submitted(calls)
                        self.assertEqual([c for c in calls if c["agentType"] in IMPLEMENTERS], [])
                        self.assertTrue(self.labels(calls)[-1].startswith("quarantine"), self.labels(calls)[-1])
        result, _ = self.baseline(self.changed("oracle", after=LIST_CHANGED))
        for phrase in ("NO_GOLDEN", 'under the trailer "Item: %s"' % AREA, "before the item runs again"):
            self.assertIn(phrase, result["reason"])

    def test_a_check_that_gave_no_usable_count_loses_the_unit_and_commits_nothing(self):
        unusable = [None, lines(status=128), lines(status=-1), dict(LIST_CLEAN, exitStatus="0"), lines(own=-1), lines(other=-1), lines(missing=-1),
                    lines(missing=2), lines(own=1.5), dict(LIST_CLEAN, other="0"), {"exitStatus": 0}, {"exitStatus": 0, "own": 0, "other": 0},
                    {"exitStatus": 0, "own": 0, "missing": 0}, {"exitStatus": 0, "uncommitted": 0}]
        for when in ("start", "oracle"):
            for answer in unusable:
                with self.subTest(when=when, answer=answer):
                    result, calls = self.baseline([["quarantine %s " % when, answer]])
                    self.assertEqual((result["status"], result["stage"]), ("lost", "quarantine-check"), result)
                    self.assertTrue(result["reason"])
                    self.assertEqual(self.labels(calls)[-1], "quarantine %s %s" % (when, AREA))
                    self.assert_not_submitted(calls)

    def test_the_result_of_a_lost_unit_holds_no_line_of_the_list(self):
        # The list names probes, a holdout probe among them; what the helper says of it must not reach the result (RULEBOOK R56).
        printed = " M conformance/quarantine.txt\nFoundation/IndexSet/held_shift_basic oracle: 3 runs did not agree\nexit=0"
        for committed in (True, False):
            with self.subTest(committed=committed):
                result, _ = self.baseline([["quarantine oracle again ", LIST_CHANGED], ["quarantine oracle ", LIST_CHANGED],
                                           ["quarantine-commit ", {"committed": committed, "summary": printed, "rootCause": printed}]])
                self.assertEqual((result["status"], result["stage"]), ("lost", "quarantine-check"))
                self.assertNotRegex(json.dumps(result), r"held|shift_basic|did not agree")

    def test_the_hooks_let_a_helper_run_the_check_and_commit_the_list_in_its_shard(self):
        shard = os.path.join(ROOT, ".worktrees", "shard-9")
        commit = ("git commit -F - -- conformance/quarantine.txt <<'EOF'\n[M1][conformance] Commit the quarantine list of the oracle daemon\n\n"
                  "The daemon appended lines that nobody had committed.\n\nItem: %s\nEOF" % AREA)
        for role in ("nashi-helper", "nashi-helper-critical"):
            for command in (QUARANTINE_STATUS, WORK_COMMITS % AREA, "git add -- conformance/quarantine.txt", commit):
                allowed, why = hook_allows("cd %s && %s" % (shard, command), role, shard)
                self.assertTrue(allowed, "%s: %s: %s" % (role, command, why))
        self.assertFalse(hook_allows("cd %s && git add -A" % shard, "nashi-helper", shard)[0], "the hook was not asked: it lets everything through")

    # The command run for real

    def git(self, repo, *args):
        proc = subprocess.run(GIT + list(args), cwd=repo, env=GIT_ENV, text=True, capture_output=True, timeout=60)
        self.assertEqual(proc.returncode, 0, proc.stderr)
        return proc.stdout

    def write(self, repo, path, content):
        os.makedirs(os.path.dirname(os.path.join(repo, path)), exist_ok=True)
        with open(os.path.join(repo, path), "w") as f:
            f.write(content)

    def test_the_command_counts_the_uncommitted_lines_of_the_area_and_those_of_others_apart(self):
        repo = os.path.join(self.tmp.name, "quarantine")
        os.makedirs(repo)
        self.git(repo, "init", "-q", "-b", "main")
        path = "conformance/quarantine.txt"
        line = lambda area, name: "%s/%s oracle: 3 runs did not agree\n" % (area, name)
        self.write(repo, "README", "x\n")
        self.git(repo, "add", "--", "README")
        self.git(repo, "commit", "-q", "-m", "[M1][harness] Start", "--", "README")
        relayed = lambda: relayed_lines(QUARANTINE_STATUS, repo, GIT_ENV)
        printed = subprocess.run(["bash", "-c", QUARANTINE_STATUS], cwd=repo, env=GIT_ENV, text=True, capture_output=True, timeout=60).stdout
        self.assertEqual(printed, "own=0\nother=0\nmissing=0\nexit=0\n", "a shard that never had a list is clean")
        # A shard that never had a list and gets one from the daemon.
        self.write(repo, path, line(AREA, "a"))
        self.assertEqual(relayed(), lines(own=1))
        # Staged is not committed.
        self.git(repo, "add", "--", path)
        self.assertEqual(relayed(), lines(own=1))
        # What the helper is told to do clears it, and the commit holds the list as it was in the shard.
        self.git(repo, "commit", "-q", "-m", "[M1][conformance] List", "--", path)
        self.assertEqual(relayed(), LIST_CLEAN)
        self.assertEqual(self.git(repo, "show", "--name-only", "--format=", "HEAD").split(), [path])
        # A golden, a probe, and a file beside the list are not the list, and the check of the goldens does not see the list.
        self.write(repo, "conformance/goldens/Foundation/IndexSet/a.json", "{}\n")
        self.write(repo, "conformance/quarantine.txt.bak", line(AREA, "z"))
        self.write(repo, "conformance/PASSING.txt", "x\n")
        self.assertEqual(relayed(), LIST_CLEAN)
        self.assertEqual(relayed_status(GOLDEN_STATUS, repo, GIT_ENV), {"exitStatus": 0, "uncommitted": 1}, "the check of the goldens sees the golden")
        self.git(repo, "add", "--", "conformance/goldens/Foundation/IndexSet/a.json")
        self.git(repo, "commit", "-q", "-m", "[M1][Foundation] Goldens", "--", "conformance/goldens/Foundation/IndexSet/a.json")
        # Lines of another area alone: none of this area's, however like its name theirs is.
        committed = line(AREA, "a")
        others = line("Foundation/Data", "b") + line("Foundation/IndexSetView", "c") + line("UIKit/IndexSet", "d") + "# " + line(AREA, "e")
        self.write(repo, path, committed + others)
        self.assertEqual(relayed(), lines(other=4))
        self.assertEqual(relayed_status(GOLDEN_STATUS, repo, GIT_ENV), CLEAN)
        # Lines of both, in the order the daemon appended them; the command prints numbers and no line.
        self.write(repo, path, committed + line(AREA, "held_b") + others + line(AREA, "c"))
        self.assertEqual(relayed(), lines(own=2, other=4))
        printed = subprocess.run(["bash", "-c", QUARANTINE_STATUS], cwd=repo, env=GIT_ENV, text=True, capture_output=True, timeout=60)
        self.assertEqual((printed.stdout, printed.stderr), ("own=2\nother=4\nmissing=0\nexit=0\n", ""))
        # With these counts the workflow commits nothing and the unit is lost.
        result, calls = self.baseline([["quarantine oracle ", relayed()]])
        self.assertEqual((result["status"], result["stage"]), ("lost", "quarantine-check"))
        self.assertEqual([c for c in calls if c["label"].startswith("quarantine-commit")], [])
        # Once the other unit has committed its lines, this unit's are alone and its commit holds them.
        self.write(repo, path, committed + others)
        self.git(repo, "add", "--", path)
        self.git(repo, "commit", "-q", "-m", "[M1][conformance] Lines of others", "--", path)
        self.write(repo, path, committed + others + line(AREA, "held_b") + line(AREA, "c"))
        self.assertEqual(relayed(), lines(own=2))
        self.git(repo, "add", "--", path)
        self.git(repo, "commit", "-q", "-m", "[M1][conformance] List", "--", path)
        self.assertEqual(relayed(), LIST_CLEAN)
        self.assertEqual(self.git(repo, "show", "HEAD:" + path).count("did not agree"), 7)
        # A line of the area that is taken out is a change of the list too.
        self.write(repo, path, others + line(AREA, "held_b") + line(AREA, "c"))
        self.assertEqual(relayed(), lines(own=1))
        # A list that is gone is told apart, so that the unit is lost and nobody commits its removal.
        os.remove(os.path.join(repo, path))
        self.assertEqual(relayed(), lines(missing=1))
        result, calls = self.baseline([["quarantine start ", relayed()]])
        self.assertEqual((result["status"], result["stage"]), ("lost", "quarantine-check"))
        self.assertEqual([c for c in calls if c["label"].startswith("quarantine-commit")], [])
        # Outside a repository git fails, which is not a count of 0.
        broken = dict(GIT_ENV, GIT_DIR=os.path.join(repo, "no-such-git-dir"))
        answer = relayed_lines(QUARANTINE_STATUS, repo, broken)
        self.assertGreater(answer["exitStatus"], 0)
        result, _ = self.baseline([["quarantine start ", answer]])
        self.assertEqual((result["status"], result["stage"]), ("lost", "quarantine-check"))


class SpecAuthorRulesTest(NodeTest):
    """R59 to R61 stand in the probe author's prompt (holdout-only behaviors were found again in all
    five areas of cycle 14)."""

    # (rule, what RULEBOOK.md says under that number, what the prompt says of it)
    RULES = (("R59", 'For every "Unspecified" item of the spec memo, write a public probe', 'whose inputs make the answers the memo leaves open come out differently'),
             ("R60", "Give every behavior a holdout probe observes a public probe", "name the public probe of each"),
             ("R61", "In a baseline area write only the spec memo", "nothing under Sources/"))

    def test_the_numbers_still_name_these_rules(self):
        with open(os.path.join(ROOT, "RULEBOOK.md"), encoding="utf-8") as f:
            rulebook = f.read()
        for number, text, _ in self.RULES:
            self.assertEqual(len(re.findall(r"(?m)^- %s\. %s" % (number, re.escape(text)), rulebook)), 1, number)

    def test_the_agent_definition_states_the_three_rules(self):
        with open(os.path.join(ROOT, ".claude", "agents", "nashi-probe-author.md"), encoding="utf-8") as f:
            text = f.read()
        for number, _, said in self.RULES:
            lines = [line for line in text.splitlines() if line.startswith("- %s: " % number)]
            self.assertEqual(len(lines), 1, number)
            self.assertIn(said.replace("Sources/", "`Sources/`"), lines[0])
        self.assertIn("a behavior only the holdout observes is a defect of the unit", text)

    def assert_rules(self, prompt, numbers, label):
        for number, _, said in self.RULES:
            if number in numbers:
                self.assertEqual(prompt.count(" %s: " % number), 1, label)
                self.assertIn(said, prompt, label)
            else:
                self.assertNotIn(number, prompt, label)

    def test_every_prompt_in_which_the_spec_author_writes_probes_states_them(self):
        review = [["review1 ", {"findings": [PUBLIC_PROBE]}], ["probe-review ", PROBE_FIXED], ["oracle-again ", ORACLE_DONE]]
        _, calls = self.baseline(review)
        for prefix in ("probes ", "probe-review "):
            call = self.one(calls, prefix)
            self.assertEqual(call["agentType"], "nashi-probe-author")
            self.assert_rules(call["prompt"], ("R59", "R60", "R61"), prefix)
        _, calls = self.plain([])
        # An ordinary area has declarations under Sources/, so R61 is not said of it.
        self.assert_rules(self.one(calls, "probes ")["prompt"], ("R59", "R60"), "probes of an ordinary area")
        # The spec author writes no probes, so the two rules of probes are not said to it.
        for calls in (self.baseline(review)[1], self.plain([])[1]):
            memo = self.one(calls, "spec ")
            self.assertEqual((memo["agentType"], memo["model"]), ("nashi-spec-author", "claude-fable-5-2"))
            self.assertNotIn("R59", memo["prompt"])
            self.assertNotIn("R60", memo["prompt"])
            self.assertIn("Write no probe and no compile probe", memo["prompt"])
        # The rules come before the instruction to commit.
        for calls in (self.baseline(review)[1], self.plain([])[1]):
            prompt = self.one(calls, "probes ")["prompt"]
            self.assertLess(prompt.index(" R60: "), prompt.rindex("Commit."))


# ---- The holdout gap of a baseline area (ADR-0043) ----
def load_judge():
    """tools/comparator/judge.py, whose gate is the one the measure runs ahead of."""
    sys.path.insert(0, os.path.join(ROOT, "tools", "comparator"))
    before = sys.dont_write_bytecode
    sys.dont_write_bytecode = True
    try:
        import judge
    finally:
        sys.dont_write_bytecode = before
    return judge


JUDGE = load_judge()
# Counts no prompt and no result holds by chance: 733 of 964 judged public probes pass (76%) and
# 139 of 230 judged holdout probes (60%).
GAP_TELLING = gap(public=(977, 13, 733), holdout=(241, 11, 139), over=True)
TELLING = ("977", "733", "241", "139", "964", "230")
REDRAWN_IDS = ["Foundation/IndexSet/held_again", "Foundation/IndexSet/held"]
REDRAWN = {"changedProbes": REDRAWN_IDS, "committed": True}
GAP_STAGE = "holdout-measure"


class HoldoutGapTest(NodeTest):
    """area-loop measures the gap between the public and holdout pass rates of a baseline area
    right after the oracle stage and has the probe author draw the holdout again, a bounded number
    of times, before any reviewer reads the unit (cycles 47 and 48: two areas reverted at the gate
    for the gap alone)."""

    def labels(self, calls):
        return [c["label"] for c in calls]

    def source(self):
        with open(os.path.join(WORKFLOWS, "area-loop.js"), encoding="utf-8") as f:
            return f.read()

    def bound(self):
        found = re.findall(r"(?m)^const GAP_REDRAWS = (\d+)$", self.source())
        self.assertEqual(len(found), 1)
        return int(found[0])

    def assert_stopped(self, result, calls, status, stage):
        self.assertEqual((result["status"], result["stage"]), (status, stage), result)
        self.assertTrue(result["reason"], result)
        for call in calls:
            self.assertNotIn("harness/merge-request", call["prompt"], call["label"])
            self.assertNotIn("harness/item revert", call["prompt"], call["label"])
            self.assertNotEqual(call["agentType"], "nashi-reviewer", call["label"])

    # Under the limit

    def test_a_gap_under_the_limit_is_measured_once_and_changes_nothing_else(self):
        result, calls = self.baseline([])
        labels = self.labels(calls)
        self.assertEqual(labels, ["commits held " + AREA, "quarantine start " + AREA, "spec " + AREA, "probes " + AREA, "oracle " + AREA, "quarantine oracle " + AREA,
                                              "gap1 " + AREA, "goldens review " + AREA,
                                  "commits review " + AREA, "review1 " + AREA, "failing " + AREA, "merge " + AREA])
        self.assertEqual((result["status"], result["holdoutRedraws"]), ("merged", 0))

    def test_the_measure_is_the_comparator_run_on_the_area_with_its_holdout_by_a_helper(self):
        for critical, agent_type in ((False, "nashi-helper"), (True, "nashi-helper-critical")):
            with self.subTest(critical=critical):
                _, calls = self.baseline([], item={"critical": critical})
                helper = self.one(calls, "gap1 ")
                self.assertEqual((helper["agentType"], helper["phase"]), (agent_type, "Oracle"))
                prompt = helper["prompt"]
                self.assertIn("cd %s and run: %s. Set exitStatus" % (SHARD, STATE_COMMAND), prompt)
                self.assertEqual(LONG_COMMAND.findall(prompt), [STATE_COMMAND])
                start = steps_of(prompt)[0]
                self.assertIn("; %s' > " % STATE_COMMAND, start)
                self.assertIn(".harness/long/gap-Foundation_IndexSet/", start)
                for phrase in ('the member "Foundation/IndexSet" of its member "areas", exactly as printed', "publicProbes is public.total",
                               "publicQuarantined is public.quarantined", "publicPassing is public.pass", "holdoutProbes is holdout.total",
                               "holdoutQuarantined is holdout.quarantined", "holdoutPassing is holdout.pass",
                               'Set overLimit to true when the list that is its member "overfit" holds "Foundation/IndexSet"',
                               "Compute nothing yourself and report nothing else of the holdout", "Do not edit anything, do not commit, and do not retry"):
                    self.assertIn(phrase, prompt)
                self.assertEqual(sorted(helper["schema"]["required"]),
                                 sorted(["exitStatus", "printedJson", "publicProbes", "publicQuarantined", "publicPassing", "holdoutProbes",
                                         "holdoutQuarantined", "holdoutPassing", "overLimit"]))

    def test_the_members_the_helper_reads_are_the_ones_the_comparator_prints(self):
        counts = JUDGE.empty_counts()
        for member in ("total", "quarantined", "pass"):
            self.assertIn(member, counts)
        self.assertEqual((JUDGE.PUBLIC, JUDGE.HOLDOUT), ("public", "holdout"))
        with open(os.path.join(ROOT, "tools", "conform"), encoding="utf-8") as f:
            conform = f.read()
        for line in ('        "areas": report.areas,\n', '        "overfit": report.overfit,\n'):
            self.assertEqual(conform.count(line), 1, line)
        report = JUDGE.Report()
        report.overfit.append(AREA)
        self.assertFalse(report.ok(), "a plain run that lists an area under overfit exits with 0")

    def test_an_ordinary_area_is_not_measured(self):
        _, calls = self.plain([])
        self.assertEqual([l for l in self.labels(calls) if l.startswith(("gap", "redraw", "oracle-redraw"))], [])

    # Over the limit and repaired

    def test_a_gap_over_the_limit_hands_the_holdout_back_and_measures_again_before_the_review(self):
        result, calls = self.baseline([["gap1 ", GAP_OVER], ["redraw1 ", REDRAWN], ["oracle-redraw1 ", ORACLE_DONE], ["gap2 ", GAP_UNDER]])
        self.assertEqual(self.labels(calls), ["commits held " + AREA, "quarantine start " + AREA, "spec " + AREA, "probes " + AREA, "oracle " + AREA, "quarantine oracle " + AREA,
                                              "gap1 " + AREA, "redraw1 " + AREA,
                                              "oracle-redraw1 " + AREA, "quarantine oracle-redraw1 " + AREA, "gap2 " + AREA, "goldens review " + AREA, "commits review " + AREA, "review1 " + AREA,
                                              "failing " + AREA, "merge " + AREA])
        self.assertEqual((result["status"], result["holdoutRedraws"], result["failingPublicProbes"]), ("merged", 1, FAILING_IDS))
        author = self.one(calls, "redraw1 ")
        self.assertEqual((author["agentType"], author["model"], author["phase"]), ("nashi-probe-author", "claude-opus-5-5", "Oracle"))
        self.assertEqual(sorted(author["schema"]["required"]), ["changedProbes", "committed"])
        self.assertIn('the trailer "Item: %s"' % AREA, author["prompt"])
        self.assertTrue(author["prompt"].rstrip().endswith("Commit."))
        # The changed probes go to the oracle again, by the request of the whole area.
        oracle = self.one(calls, "oracle-redraw1 ")
        self.assertIn(json.dumps(REDRAWN_IDS, separators=(",", ":")), oracle["prompt"])
        self.assertIn("cd %s and run: %s. Set exitStatus" % (SHARD, ORACLE_COMMAND), oracle["prompt"])
        self.assertIn(oracle["agentType"], ("nashi-helper",))
        # The second measure is the first one again.
        first, second = self.one(calls, "gap1 "), self.one(calls, "gap2 ")
        self.assertEqual({k: v for k, v in first.items() if k != "label"}, {k: v for k, v in second.items() if k != "label"})

    def test_the_gate_of_a_repaired_unit_is_the_baseline_gate_unchanged(self):
        under = self.one(self.baseline([])[1], "merge ")
        repaired = self.one(self.baseline([["gap1 ", GAP_OVER], ["redraw1 ", REDRAWN], ["gap2 ", GAP_UNDER]])[1], "merge ")
        self.assertEqual(repaired, under)
        self.assertEqual(repaired["prompt"].count(BASELINE_MERGE), 2)
        # A unit the measure let through is still sent back when the gate refuses it.
        result, calls = self.baseline([["merge ", dict(SENDBACK, reason="GATE Foundation/IndexSet: the public and holdout pass rates differ by more than 10 points")]])
        self.assertEqual((result["status"], result["reverted"]), ("sendback", True))
        self.assertEqual(len([c for c in calls if "harness/item revert" in c["prompt"]]), 1)

    def test_a_retry_that_asks_no_oracle_is_measured_and_repaired_too(self):
        result, calls = self.baseline([["gap1 ", GAP_OVER], ["redraw1 ", REDRAWN], ["oracle-redraw1 ", ORACLE_DONE], ["gap2 ", GAP_UNDER]],
                                      base=WorkflowBaselineTest.RETRY)
        self.assertEqual(self.labels(calls)[:9], ["commits held " + AREA, "state " + AREA, "quarantine start " + AREA, "gap1 " + AREA, "redraw1 " + AREA,
                                                  "oracle-redraw1 " + AREA, "quarantine oracle-redraw1 " + AREA, "gap2 " + AREA, "goldens review " + AREA])
        self.assertEqual((result["status"], result["holdoutRedraws"]), ("merged", 1))

    # What the probe author is told

    def test_the_author_is_told_that_the_holdout_is_no_sample_and_nothing_of_the_measure(self):
        prompts = []
        for measured in (GAP_OVER, GAP_TELLING, gap(public=(50, 0, 10), holdout=(10, 0, 9), over=True)):
            _, calls = self.baseline([["gap1 ", measured], ["redraw1 ", REDRAWN], ["gap2 ", GAP_UNDER], ["failing ", FAILING]])
            prompts.append(self.one(calls, "redraw1 ")["prompt"])
        # Whatever was measured, and whichever set passes more, the author reads the same words.
        self.assertEqual(len(set(prompts)), 1)
        prompt = prompts[0]
        for phrase in ("is not a sample of the behaviors its public probes observe", "That is all you are told, and it is all you may use",
                       "Draw the holdout again", "about one probe in five", "without knowing which probes pass",
                       "do not run tools/conform, make conform, or a build of the probes",
                       "do not read conformance/STATUS.json, a list of passing probes, or the output of an earlier run",
                       "by whether you expect it to build, pass, fail, or trap on Linux",
                       "Never move a probe that is or was public into the holdout", "delete no probe", "Never edit, add, or delete a golden"):
            self.assertIn(phrase, prompt)
        for told in TELLING + ("425", "559", "141", "85", "%", "overfit", "OVERFIT", "points", "rate", "more public", "fewer", "FAIL ", "TRAP ") + tuple(FAILING_IDS):
            self.assertNotIn(told, prompt)
        self.assertNotRegex(prompt, r"\b\d+ (of|out of) \d+\b")

    def test_a_second_redraw_is_told_only_that_the_holdout_is_still_no_sample(self):
        _, calls = self.baseline([["gap1 ", GAP_OVER], ["gap2 ", GAP_TELLING], ["redraw", REDRAWN], ["gap3 ", GAP_UNDER]])
        first, second = self.one(calls, "redraw1 ")["prompt"], self.one(calls, "redraw2 ")["prompt"]
        self.assertIn("is still not a sample of the behaviors its public probes observe, after you drew it again, and it has to be one", second)
        self.assertEqual(second.replace("is still not a sample", "is not a sample").replace(", after you drew it again", ""), first)
        for told in TELLING:
            self.assertNotIn(told, second)

    def test_the_redraw_states_the_rules_of_the_probe_author(self):
        _, calls = self.baseline([["gap1 ", GAP_OVER], ["redraw1 ", REDRAWN], ["gap2 ", GAP_UNDER]])
        prompt = self.one(calls, "redraw1 ")["prompt"]
        for number in ("R59", "R60", "R61"):
            self.assertEqual(prompt.count(" %s: " % number), 1, number)
        self.assertIn("RULEBOOK R27 and R60", prompt)
        with open(os.path.join(ROOT, "RULEBOOK.md"), encoding="utf-8") as f:
            self.assertEqual(len(re.findall(r"(?m)^- R27\. Put about one probe in five into `conformance/holdout/`", f.read())), 1)

    def test_the_agent_definition_says_how_a_holdout_is_drawn_again(self):
        with open(os.path.join(ROOT, ".claude", "agents", "nashi-probe-author.md"), encoding="utf-8") as f:
            text = " ".join(f.read().split())
        for phrase in ("draw the holdout again", "told only that it is not such a sample", "without knowing which probes pass",
                       "never move a probe that is or was public into the holdout", "ADR-0043"):
            self.assertIn(phrase, text)

    # Over the limit at the bound

    def test_a_gap_that_stays_over_the_limit_stops_the_unit_at_the_bound_before_any_review(self):
        bound = self.bound()
        self.assertEqual(bound, 2)
        result, calls = self.baseline([["gap", GAP_TELLING], ["redraw", REDRAWN]])
        self.assertEqual(self.labels(calls), ["commits held " + AREA, "quarantine start " + AREA, "spec " + AREA, "probes " + AREA, "oracle " + AREA, "quarantine oracle " + AREA,
                                              "gap1 " + AREA, "redraw1 " + AREA,
                                              "oracle-redraw1 " + AREA, "quarantine oracle-redraw1 " + AREA, "gap2 " + AREA, "redraw2 " + AREA, "oracle-redraw2 " + AREA,
                                              "quarantine oracle-redraw2 " + AREA, "gap3 " + AREA])
        self.assertEqual(len([l for l in self.labels(calls) if l.startswith("redraw")]), bound)
        self.assert_stopped(result, calls, "holdout-gap", GAP_STAGE)
        self.assertEqual((result["holdoutRedraws"], result["baseline"], result["id"]), (bound, True, AREA))
        self.assertNotIn("reverted", result)
        self.assertIn("more than 10 points apart", result["reason"])
        self.assertIn("after the probe author drew the holdout again 2 times in this run", result["reason"])
        self.assertIn("its commits stay in the shard (harness/CYCLE.md step 7)", result["reason"])
        # The result holds no count of the measure (RULEBOOK R56).
        for told in TELLING:
            self.assertNotIn(told, json.dumps(result))

    def test_an_author_that_changes_no_probe_stops_the_unit_without_another_oracle_run(self):
        result, calls = self.baseline([["gap", GAP_OVER], ["redraw1 ", dict(REDRAWN, changedProbes=[])]])
        self.assertEqual(self.labels(calls)[6:], ["gap1 " + AREA, "redraw1 " + AREA])
        self.assert_stopped(result, calls, "holdout-gap", GAP_STAGE)
        self.assertEqual(result["holdoutRedraws"], 1)
        self.assertIn("changed no probe", result["reason"])

    # The limit is the gate's

    def counts(self, numbers):
        made = JUDGE.empty_counts()
        made.update(total=numbers[0], quarantined=numbers[1])
        made["pass"] = numbers[2]
        return made

    def test_the_limit_and_the_rates_are_those_of_the_gate(self):
        points = re.findall(r"(?m)^const GAP_POINTS = (\d+)$", self.source())
        self.assertEqual(points, [str(JUDGE.OVERFIT_POINTS)])
        cases = [((10, 0, 8), (10, 0, 7)),      # exactly 10 points apart: within the limit
                 ((100, 0, 80), (100, 0, 69)),  # 11 points
                 ((10, 0, 7), (10, 0, 8)), ((100, 0, 69), (100, 0, 80)),  # the holdout passes more
                 ((559, 0, 351), (141, 0, 105)),  # cycle 48
                 ((12, 2, 8), (10, 0, 7)), ((20, 10, 8), (10, 0, 6)),  # the rate is taken over the probes that are not quarantined
                 ((10, 10, 0), (10, 0, 10)), ((10, 0, 10), (4, 4, 0)), ((0, 0, 0), (5, 0, 5)),  # a set without a rate has no gap
                 ((1000, 0, 1000), (3, 0, 2)), ((7, 0, 0), (3, 0, 0)), ((7, 0, 7), (3, 0, 3))]
        seen = set()
        for public, holdout in cases:
            over = JUDGE.rates_diverge(self.counts(public), self.counts(holdout))
            seen.add(over)
            with self.subTest(public=public, holdout=holdout, over=over):
                result, calls = self.baseline([["gap1 ", gap(public, holdout, over)], ["redraw1 ", REDRAWN], ["gap2 ", GAP_UNDER]])
                self.assertEqual(result["status"], "merged", result)
                self.assertEqual(result["holdoutRedraws"], 1 if over else 0)
                self.assertEqual(len([l for l in self.labels(calls) if l.startswith("redraw")]), 1 if over else 0)
                # A helper whose answer disagrees with its own counts has measured nothing.
                result, calls = self.baseline([["gap1 ", gap(public, holdout, not over)], ["redraw1 ", REDRAWN], ["gap2 ", GAP_UNDER]])
                self.assert_stopped(result, calls, "lost", GAP_STAGE)
                self.assertEqual(self.labels(calls)[-1], "gap1 " + AREA)
                self.assertIn("contradict each other", result["reason"])
        self.assertEqual(seen, {True, False})

    # A measure or a redraw that cannot be used

    def test_a_measure_that_cannot_be_used_loses_the_unit_before_the_review_and_asks_no_author(self):
        missing = {key: value for key, value in GAP_OVER.items() if key != "overLimit"}
        unusable = [None, gap(exitStatus=2), gap(exitStatus=3), gap(exitStatus=-1), gap(exitStatus="1"), gap(printedJson=False), gap(printedJson="true"),
                    gap(public=(-1, 0, 0)), gap(public=(40, 0, 41)), gap(public=(40, 20, 21)), gap(holdout=(10, 0, 11)), gap(holdout=(10, 11, 0)),
                    gap(holdout=(10, 0, 7.5)), gap(public=("40", 0, 30)), gap(over="false"), gap(over=None), gap(over=0), missing,
                    dict(GAP_OVER, exitStatus=0), dict(GAP_OVER, exitStatus=2), dict(GAP_OVER, printedJson=False)]
        for answer in unusable:
            with self.subTest(answer=answer):
                result, calls = self.baseline([["gap1 ", answer]])
                self.assert_stopped(result, calls, "lost", GAP_STAGE)
                self.assertEqual(self.labels(calls)[-1], "gap1 " + AREA)
                self.assertNotIn("holdoutRedraws", result)
        # The second measure is held to the same.
        result, calls = self.baseline([["gap1 ", GAP_OVER], ["redraw1 ", REDRAWN], ["gap2 ", None]])
        self.assert_stopped(result, calls, "lost", GAP_STAGE)
        self.assertEqual(result["holdoutRedraws"], 1)

    def test_the_reason_of_a_measure_that_cannot_be_used_holds_none_of_its_counts(self):
        for answer in (dict(GAP_TELLING, exitStatus=0), dict(GAP_TELLING, overLimit=False), dict(GAP_TELLING, publicPassing=978)):
            with self.subTest(answer=answer):
                result, _ = self.baseline([["gap1 ", answer]])
                self.assertEqual(result["status"], "lost")
                for told in TELLING:
                    self.assertNotIn(told, json.dumps(result))

    def test_an_author_whose_answer_cannot_be_used_loses_the_unit(self):
        unusable = [None, dict(REDRAWN, committed=False), dict(REDRAWN, committed="true"), {"changedProbes": REDRAWN_IDS}, {"committed": True},
                    dict(REDRAWN, changedProbes="Foundation/IndexSet/held"), dict(REDRAWN, changedProbes=["Foundation/Data/held"]),
                    dict(REDRAWN, changedProbes=["Foundation/IndexSet/"]), dict(REDRAWN, changedProbes=["Foundation/IndexSet/a/b"]),
                    dict(REDRAWN, changedProbes=["conformance/holdout/Foundation/IndexSet/held.swift"]), dict(REDRAWN, changedProbes=[7])]
        for answer in unusable:
            with self.subTest(answer=answer):
                result, calls = self.baseline([["gap", GAP_OVER], ["redraw1 ", answer]])
                self.assertEqual((result["status"], result["stage"]), ("lost", "holdout-redraw"), result)
                self.assertEqual(self.labels(calls)[-1], "redraw1 " + AREA)
                for call in calls:
                    self.assertNotIn("harness/merge-request", call["prompt"], call["label"])

    def test_the_oracle_pass_of_a_redraw_can_stop_the_unit_like_the_first(self):
        over = [["gap1 ", GAP_OVER], ["redraw1 ", REDRAWN]]
        result, calls = self.baseline(over + [["oracle-redraw1 ", ORACLE_UNREACHABLE]])
        self.assertEqual(result["status"], "waiting-for-oracle")
        self.assertEqual(self.labels(calls)[-1], "oracle-redraw1 " + AREA)
        result, calls = self.baseline(over + [["oracle-redraw1 ", None]])
        self.assertEqual((result["status"], result["stage"]), ("lost", "oracle-redraw1"))
        result, calls = self.baseline(over + [["oracle-redraw1 ", dict(ORACLE_DONE, exitStatus=3)]])
        self.assertEqual((result["status"], result["stage"]), ("oracle-refused", "oracle-redraw1"))
        # Probes the oracle rejects go back to their author, and the measure follows.
        result, calls = self.baseline(over + [["oracle-redraw1 ", REJECTED], ["probe-redraw-fix1 ", ORACLE_DONE], ["gap2 ", GAP_UNDER]])
        labels = self.labels(calls)
        at = labels.index("oracle-redraw1 " + AREA)
        self.assertEqual(labels[at:at + 4], ["oracle-redraw1 " + AREA, "probe-redraw-fix1 " + AREA, "quarantine oracle-redraw1 " + AREA, "gap2 " + AREA])
        self.assertEqual(self.one(calls, "probe-redraw-fix1 ")["agentType"], "nashi-probe-author")
        self.assertEqual(result["status"], "merged")

    # The documents

    def test_the_usage_text_says_what_the_measure_does_and_what_a_holdout_gap_result_is(self):
        usage = [line for line in self.source().splitlines() if line.startswith("  whenToUse: ")]
        self.assertEqual(len(usage), 1)
        for phrase in ("right after the oracle stage and before the review a helper runs the comparator on the area with its holdout",
                       "told only that it is not one", "at most twice in one run", "holdoutRedraws"):
            self.assertIn(phrase, usage[0])
        entry = [e for e in re.search(r"Result statuses: (.*)\.',$", usage[0]).group(1).split("; ") if e.startswith("holdout-gap ")]
        self.assertEqual(len(entry), 1)
        for phrase in ("a baseline area only", "ADR-0043", "more than 10 points apart", "no reviewer was launched", "Not judged, not a failure, and nothing is recorded",
                       "the commits of the unit stay in the shard", "harness/CYCLE.md step 7"):
            self.assertIn(phrase, entry[0])

    def test_the_procedure_says_what_the_supervisor_does_with_a_holdout_gap_result(self):
        with open(os.path.join(ROOT, "harness", "CYCLE.md"), encoding="utf-8") as f:
            cycle = f.read()
        step = re.search(r"(?ms)^7\. .*?(?=^8\. )", cycle).group(0)
        entries = [" ".join(entry.split()) for entry in re.split(r"(?m)^   - ", step)[1:] if entry.startswith("`holdout-gap`")]
        self.assertEqual(len(entries), 1)
        for phrase in ("`area-loop` only", "ADR-0043", "record nothing with `tools/next-work`", "not a failure and never recorded as merged",
                       "the unit's commits stay in the shard", "Do not run `harness/merge-request` for it", "never a rate, a result or a probe name",
                       "two such results in a row", "`docs/stuck/<id>.md`", "`NOTES_FOR_HUMAN.md`", "PROMPT_AMENDMENTS item 24"):
            self.assertIn(phrase, entries[0])
        launch = " ".join(re.search(r"(?ms)^6\. .*?(?=^7\. )", cycle).group(0).split())
        self.assertIn("`holdoutRedraws`", launch)


# ---- The oracle stage: a request that outlasts the call that started it ----
# What the helpers of cycles 25 to 27 answered seconds after they had started the request.
ANSWERED_TOO_EARLY = {"exitStatus": -1, "goldens": 0, "quarantined": [], "rejected": [], "oracleReachable": False}
REJECTED = dict(ORACLE_DONE, exitStatus=1, rejected=[{"probe": "Foundation/IndexSet/x", "reason": "build error"}])
REVIEWED = [["review1 ", {"findings": [PUBLIC_PROBE]}], ["probe-review ", PROBE_FIXED]]
# The four agents that ask the oracle, each with the answers that bring area-loop to it.
ORACLE_AGENTS = (("oracle ", []), ("probe-fix ", [["oracle ", REJECTED]]), ("oracle-again ", REVIEWED),
                 ("probe-refix ", REVIEWED + [["oracle-again ", REJECTED]]))
ORACLE_DIRECTORY = ".harness/long/oracle-Foundation_IndexSet"


class WorkflowOracleStageTest(NodeTest):
    def asked(self, prefix, before, answer):
        """The baseline area with this answer of the agent of that label; returns (result, calls, its call)."""
        result, calls = self.baseline(before + [[prefix, answer]])
        return result, calls, self.one(calls, prefix)

    def assert_stopped(self, result, calls, prefix):
        self.assertEqual(calls[-1]["label"], prefix + AREA, "an agent was launched after the oracle stage had stopped")
        self.assertEqual([c for c in calls if "harness/merge-request" in c["prompt"]], [])

    def test_every_agent_that_asks_the_oracle_is_given_the_steps_for_the_request_of_the_whole_area(self):
        for prefix, before in ORACLE_AGENTS:
            with self.subTest(agent=prefix):
                _, _, call = self.asked(prefix, before, ORACLE_DONE)
                prompt = call["prompt"]
                self.assertEqual(LONG_COMMAND.findall(prompt), [ORACLE_COMMAND])
                steps = steps_of(prompt)
                self.assertIsNotNone(steps, "%sruns harness/oracle-request without the steps" % prefix)
                start, wait, show = steps
                self.assertTrue(start.startswith("cd %s && " % SHARD), start)
                self.assertIn("setsid bash -c 'echo $$ > %s/%s/pid; %s' > %s/%s/out 2> " % (SHARD, ORACLE_DIRECTORY, ORACLE_COMMAND, SHARD, ORACLE_DIRECTORY), start)
                self.assertIn("< /dev/null &", start)
                self.assertRegex(wait, r"^timeout 100 tail --pid=")
                self.assertEqual(show, "cat %s/%s/out; cat %s/%s/err >&2" % (SHARD, ORACLE_DIRECTORY, SHARD, ORACLE_DIRECTORY))
                self.assertLess(prompt.index(STEP_HEADS[0]), prompt.index("and run: " + ORACLE_COMMAND))
                for phrase in ("Never run it in the foreground", 'for as long as it prints "state=running"', "do not answer, start the command again, or stop it",
                               "While the command waits it keeps the oracle daemon running, so start no daemon, send no ping",
                               'Set exitStatus to the number after "exit=" on the last line it printed, or to -1 when there is no such line',
                               "Exit status 6 means the Mac cannot be reached and the job stays queued: set oracleReachable to false then, and only then",
                               'a member "holdout_result"'):
                    self.assertIn(phrase, prompt)
                self.assertNotIn("If the oracle cannot be reached, say so", prompt, "the agent is left to judge by itself whether the oracle is reached")
                self.assertEqual(call["phase"], "Oracle")
                self.assertIn("exitStatus", call["schema"]["required"])
                self.assertEqual(call["schema"]["properties"]["exitStatus"]["type"], "integer")

    def test_the_request_of_an_area_has_a_directory_of_its_own(self):
        _, calls = self.baseline([["state ", state(public_without=1)], ["oracle ", ORACLE_DONE]], base=WorkflowBaselineTest.RETRY)
        directories = set()
        for prefix in ("state ", "oracle ", "failing ", "merge "):
            found = set(re.findall(r"%s/\.harness/long/([^/\s\"')]+)/pid" % re.escape(SHARD), steps_of(self.one(calls, prefix)["prompt"])[0]))
            self.assertEqual(len(found), 1, prefix)
            directories |= found
        self.assertEqual(len(directories), 4, directories)
        self.assertIn("oracle-Foundation_IndexSet", directories)

    def test_the_hooks_let_the_helper_and_the_probe_author_run_the_steps(self):
        shard = os.path.join(ROOT, ".worktrees", "shard-9")
        for prefix, before in ORACLE_AGENTS:
            result, calls = self.baseline(before + [[prefix, ORACLE_DONE]], shard=shard)
            call = self.one(calls, prefix)
            self.assertEqual(call["agentType"], "nashi-probe-author" if "fix" in prefix else "nashi-helper")
            for command in steps_of(call["prompt"]):
                allowed, why = hook_allows(command, call["agentType"], shard)
                self.assertTrue(allowed, "%s: %s: %s" % (prefix, command, why))
        _, calls = self.baseline([["oracle ", ORACLE_DONE]], shard=shard, item={"critical": True})
        call = self.one(calls, "oracle ")
        self.assertEqual(call["agentType"], "nashi-helper-critical")
        for command in steps_of(call["prompt"]):
            self.assertTrue(hook_allows(command, call["agentType"], shard)[0], command)
        self.assertFalse(hook_allows("ssh mac true", "nashi-helper", shard)[0], "the hook was not asked: it lets everything through")

    def test_an_answer_given_before_the_request_ended_loses_the_unit_and_does_not_leave_it_waiting(self):
        for prefix, before in ORACLE_AGENTS:
            with self.subTest(agent=prefix):
                result, calls, _ = self.asked(prefix, before, ANSWERED_TOO_EARLY)
                self.assertEqual((result["status"], result["stage"]), ("lost", prefix.strip()), result)
                self.assertIn("harness/oracle-request did not answer for the probes of the area (relayed exit status -1;", result["reason"])
                self.assertIn("a request that is still going under .harness/long/ in the shard is waited for by the next run of the item", result["reason"])
                self.assert_stopped(result, calls, prefix)

    def test_only_status_6_leaves_the_item_waiting(self):
        for prefix, before in ORACLE_AGENTS:
            for answer in (ORACLE_UNREACHABLE, dict(ORACLE_UNREACHABLE, oracleReachable=True)):
                with self.subTest(agent=prefix, answer=answer):
                    result, calls, _ = self.asked(prefix, before, answer)
                    self.assertEqual(result["status"], "waiting-for-oracle", result)
                    self.assertNotIn("stage", result)
                    self.assert_stopped(result, calls, prefix)
            for status in (0, 1):
                with self.subTest(agent=prefix, status=status, what="an oracle that answered was not out of reach"):
                    result, calls, _ = self.asked(prefix, before, dict(ORACLE_DONE, exitStatus=status, oracleReachable=False, detail="THE-OUTPUT"))
                    self.assertEqual((result["status"], result["stage"], result["detail"]), ("lost", prefix.strip(), "THE-OUTPUT"), result)
                    self.assertIn("reported that the oracle cannot be reached although harness/oracle-request exited with status %d" % status, result["reason"])
                    self.assert_stopped(result, calls, prefix)

    def test_a_request_that_was_not_answered_loses_the_unit_with_its_status(self):
        for status in (5, 7, -1, 124, "0", "2", "3", None, 0.5, 2.5):
            for reachable in (True, False):
                with self.subTest(status=status, reachable=reachable):
                    answer = dict(ORACLE_DONE, exitStatus=status, oracleReachable=reachable, detail="THE-OUTPUT")
                    result, calls, _ = self.asked("oracle ", [], answer)
                    self.assertEqual((result["status"], result["stage"], result["detail"]), ("lost", "oracle", "THE-OUTPUT"), result)
                    self.assertIn("(relayed exit status %s;" % json.dumps(status), result["reason"])
                    self.assert_stopped(result, calls, "oracle ")

    # Statuses 2, 3, and 4 are answers of the run job that asking again does not change, and `lost`
    # is retried without a limit (RULEBOOK R53, PROMPT_AMENDMENTS item 17).

    def assert_refused(self, result, calls, prefix, status, said):
        self.assertEqual((result["status"], result["stage"], result["exitStatus"], result["detail"]), ("oracle-refused", prefix.strip(), status, "THE-OUTPUT"), result)
        self.assertIn("harness/oracle-request exited with status %d for the probes of the area: %s" % (status, said), result["reason"])
        self.assert_stopped(result, calls, prefix)

    def test_a_run_job_that_stopped_for_the_environment_or_failed_stops_the_unit_under_a_status_of_its_own(self):
        said = {3: "oracle/ORACLE_ENV.json of the shard and the Mac disagree, so the run stopped (PROMPT.md §7.2 item 6). Decide by the rules of PROMPT.md §3",
                4: "the run itself failed, a probe is `error`, or a screenshot could not be uploaded"}
        cleared = {3: "the item must not run again before that", 4: "must not run again while it stands"}
        for prefix, before in ORACLE_AGENTS:
            for status in (3, 4):
                for reachable in (True, False):
                    with self.subTest(agent=prefix, status=status, reachable=reachable):
                        answer = dict(ORACLE_DONE, exitStatus=status, goldens=0, oracleReachable=reachable, detail="THE-OUTPUT")
                        result, calls, _ = self.asked(prefix, before, answer)
                        self.assert_refused(result, calls, prefix, status, said[status])
                        self.assertIn(cleared[status], result["reason"])
                        self.assertNotIn("reverted", result)

    def test_a_request_that_cannot_be_used_goes_to_the_probe_author_before_it_stops_the_unit(self):
        unusable = dict(ORACLE_DONE, exitStatus=2, goldens=0, detail="THE-OUTPUT")
        said = "the request or the worktree cannot be used, and nothing was run"
        for first, fix, before in (("oracle ", "probe-fix ", []), ("oracle-again ", "probe-refix ", REVIEWED)):
            for reachable in (True, False):
                with self.subTest(agent=first, reachable=reachable, what="the probe author repaired the entry"):
                    result, calls = self.baseline(before + [[first, dict(unusable, oracleReachable=reachable)], [fix, ORACLE_DONE]])
                    self.assertEqual(result["status"], "merged", result)
                    call = self.one(calls, fix)
                    self.assertEqual(call["agentType"], "nashi-probe-author")
                    prompt = call["prompt"]
                    for phrase in ("refused the request for the probes of the area %s with exit status 2" % AREA,
                                   'as the helper relayed it: "THE-OUTPUT".',
                                   "lies in conformance/probes/%s or conformance/holdout/%s" % (AREA, AREA),
                                   "when it lies anywhere else, change nothing",
                                   "after status 2 run it again once you have repaired an entry of the area that it named, and otherwise do not run it again."):
                        self.assertIn(phrase, prompt)
                    self.assertNotIn("The oracle rejected these probes", prompt)
                    self.assertEqual(LONG_COMMAND.findall(prompt), [ORACLE_COMMAND])
                    self.assertIsNotNone(steps_of(prompt))
            with self.subTest(agent=first, what="the entry is not the probe author's, or was not repaired"):
                result, calls = self.baseline(before + [[first, unusable], [fix, unusable]])
                self.assert_refused(result, calls, fix, 2, said)
                self.assertIn("anything else the detail names must be put right in the shard before the item runs again", result["reason"])
            for answer, status in ((ORACLE_UNREACHABLE, "waiting-for-oracle"), (ANSWERED_TOO_EARLY, "lost"), (None, "lost"),
                                   (dict(unusable, exitStatus=4), "oracle-refused")):
                with self.subTest(agent=first, answer=answer):
                    result, calls = self.baseline(before + [[first, unusable], [fix, answer]])
                    self.assertEqual(result["status"], status, result)
                    self.assert_stopped(result, calls, fix)
        # The probe author that repairs rejected probes and is then refused has had its one round.
        for prefix, before in (ORACLE_AGENTS[1], ORACLE_AGENTS[3]):
            with self.subTest(agent=prefix):
                result, calls, call = self.asked(prefix, before, unusable)
                self.assert_refused(result, calls, prefix, 2, said)
                self.assertIn("The oracle rejected these probes", call["prompt"])
                self.assertIn("report 0 goldens; do not run it again.", call["prompt"])
        # An ordinary area takes the same way.
        result, calls = self.plain([["oracle ", unusable], ["probe-fix ", unusable]])
        self.assert_refused(result, calls, "probe-fix ", 2, said)
        result, calls = self.plain([["oracle ", dict(unusable, exitStatus=3)]])
        self.assert_refused(result, calls, "oracle ", 3, "oracle/ORACLE_ENV.json of the shard and the Mac disagree")

    def test_the_helper_is_told_not_to_ask_again_after_a_refusal(self):
        for prefix in ("oracle ", "oracle-again "):
            _, _, call = self.asked(prefix, dict(ORACLE_AGENTS)[prefix], ORACLE_DONE)
            self.assertIn("put what the command printed, standard error included, in detail and report 0 goldens; do not run it again.", call["prompt"])

    def test_the_usage_text_says_what_a_refusal_of_the_oracle_is_and_that_the_item_waits_for_its_cause(self):
        with open(os.path.join(WORKFLOWS, "area-loop.js")) as f:
            usage = [line for line in f.read().splitlines() if line.startswith("  whenToUse: ")]
        self.assertEqual(len(usage), 1)
        entries = [entry for entry in re.search(r"Result statuses: (.*)\.',$", usage[0]).group(1).split("; ") if entry.startswith("oracle-refused ")]
        self.assertEqual(len(entries), 1)
        for phrase in ("harness/oracle-request exited with status 2, 3, or 4", "not a failure", "nothing is recorded", "the commits of the unit stay in the shard",
                       "a reason that says what clears it", "the item must not run again until that has been done"):
            self.assertIn(phrase, entries[0])

    def test_an_oracle_that_answered_goes_on_whether_or_not_every_probe_has_a_golden(self):
        for answer in (ORACLE_DONE, dict(ORACLE_DONE, exitStatus=1, quarantined=["Foundation/IndexSet/q"])):
            with self.subTest(answer=answer):
                result, calls, _ = self.asked("oracle ", [], answer)
                self.assertEqual(result["status"], "merged", result)
                self.assertEqual([c for c in calls if c["label"].startswith("probe-fix ")], [])
        result, calls, _ = self.asked("probe-fix ", [["oracle ", REJECTED]], ORACLE_DONE)
        self.assertEqual(result["status"], "merged", result)
        self.assertIn(json.dumps(REJECTED["rejected"], separators=(",", ":")), self.one(calls, "probe-fix ")["prompt"])

    def test_an_ordinary_area_asks_the_oracle_the_same_way(self):
        result, calls = self.plain([["oracle ", ANSWERED_TOO_EARLY]])
        self.assertEqual((result["status"], result["stage"]), ("lost", "oracle"))
        self.assertEqual(calls[-1]["label"], "oracle " + AREA)
        self.assertEqual(LONG_COMMAND.findall(calls[-1]["prompt"]), [ORACLE_COMMAND])
        self.assertIsNotNone(steps_of(calls[-1]["prompt"]))
        result, calls = self.plain([["oracle ", ORACLE_UNREACHABLE]])
        self.assertEqual(result["status"], "waiting-for-oracle")
        self.assertEqual(calls[-1]["label"], "oracle " + AREA)


class OracleStageForRealTest(test_daemon.DaemonCase, NodeTest):
    """The commands of the oracle helper's prompt, run in a repository with the real request and
    daemon, a queue of its own, and a directory for a Mac."""

    def setUp(self):
        super().setUp()
        self.visible = self.probe(AREA + "/shift_basic")
        self.held = self.probe(AREA + "/kept_back", held=True)
        self.other = self.probe("Foundation/Data/not_asked")
        with open(os.path.join(self.state, "machine.json"), "w") as f:
            json.dump(self.machine, f)
        self.marker = os.path.join(self.main, "harness", "state", "oracle-unreachable-since")
        self.addCleanup(self.stop_request)

    def steps(self):
        _, calls = self.baseline([], shard=self.root)
        prompt = self.one(calls, "oracle ")["prompt"]
        self.assertEqual(LONG_COMMAND.findall(prompt), [ORACLE_COMMAND])
        return steps_of(prompt)

    def shell(self, command, timeout=150):
        """One call of an agent: when it returns, everything left in its process group is killed."""
        process = subprocess.Popen(["bash", "-c", command], cwd=self.tmp, env=self.environment, stdin=subprocess.DEVNULL, stdout=subprocess.PIPE,
                                   stderr=subprocess.PIPE, text=True, start_new_session=True)
        try:
            out, err = process.communicate(timeout=timeout)
        finally:
            try:
                os.killpg(process.pid, signal.SIGKILL)
            except ProcessLookupError:
                pass
        return out, err

    def stop_request(self):
        try:
            with open(os.path.join(self.root, ORACLE_DIRECTORY, "pid")) as f:
                os.killpg(int(f.read()), signal.SIGKILL)
        except (OSError, ValueError):
            pass

    def daemon_pid(self):
        """The process id of the daemon that holds the lock, or None when no daemon runs."""
        import fcntl
        try:
            with open(os.path.join(self.main, "harness", "state", "oracle.lock")) as lock:
                try:
                    fcntl.flock(lock, fcntl.LOCK_EX | fcntl.LOCK_NB)
                except BlockingIOError:
                    return int(lock.read())
        except (FileNotFoundError, ValueError):
            pass
        return None

    def busy_mac(self):
        """A Mac on which an earlier run is going until the returned process is killed."""
        os.makedirs(self.mac, exist_ok=True)
        earlier = subprocess.Popen([sys.executable, "-c", "import time; time.sleep(300)", "tree/oracle/OracleHost/run.py"])
        self.addCleanup(self.end, earlier)
        with open(os.path.join(self.mac, "run.pid"), "w") as f:
            f.write("%d\n" % earlier.pid)
        return earlier

    def relayed(self, shown):
        """(the exit status, the result the request printed) as an agent reads them from step 3."""
        lines = shown.splitlines()
        status = re.fullmatch(r"exit=(-?[0-9]+)", lines[-1] if lines else "")
        self.assertIsNotNone(status, "no exit line: %r\n%s" % (shown, self.daemon_log()))
        return int(status.group(1)), json.loads("\n".join(lines[:-1]))

    def assert_goldens_of_the_area(self):
        for identifier, held in ((self.visible, False), (self.held, True)):
            self.assertEqual(self.read(self.golden_file(identifier, held)), test_daemon.document(identifier, self.sources[identifier], 1))
        self.assertFalse(os.path.lexists(self.golden_file(self.other)))

    def test_the_request_gets_a_daemon_and_keeps_one_after_its_starter_is_gone_until_the_goldens_are_there(self):
        start, wait, show = self.steps()
        earlier = self.busy_mac()
        # The daemon leaves after one second without a finished job, in place of 30 minutes.
        self.environment["NASHI_ORACLE_IDLE_SECONDS"] = "1"
        self.assertIsNone(self.daemon_pid(), "a daemon runs before anything asked for one")
        # Step 1 starts a daemon without a ping by anyone, and the call that ran it ends with its process group.
        self.assertEqual(self.shell(start)[0], "start=ok\n")
        daemons = set()

        def another_daemon():
            daemons.add(self.daemon_pid())
            return len(daemons - {None}) >= 3

        # Each daemon leaves while the job waits for the Mac, and the request, whose starter is gone, starts the next.
        self.wait_for(another_daemon, "a third daemon started by the request that still waits", seconds=60)
        self.assertEqual(self.shell(wait.replace("timeout 100 ", "timeout 1 "))[0], "state=running\n")
        self.assertEqual(len(self.queued()), 1)
        self.assertNotIn("exit=", self.shell(show)[0])
        # A helper that comes later finds the request going and starts no second one.
        self.assertEqual(self.shell(start)[0], "start=busy\n")
        self.assertEqual(len(self.queued()), 1)
        self.end(earlier)
        self.assertEqual(self.shell(wait)[0], "state=exited\n", self.daemon_log())
        out, err = self.shell(show)
        status, result = self.relayed(out)
        self.assertEqual((status, result["ok"], result["exit"], result["probes"], err), (0, True, 0, [], ""), self.daemon_log())
        with open(os.path.join(self.main, result["holdout_result"])) as f:
            self.assertEqual([probe["id"] for probe in json.load(f)["probes"]], sorted([self.visible, self.held]))
        self.assertNotIn("kept_back", out + err, "what the request printed names a holdout probe")
        self.assert_goldens_of_the_area()
        self.assertEqual(self.queued(), [])
        # What the helper relays of it takes the unit past the oracle stage.
        result, calls = self.baseline([["oracle ", dict(ORACLE_DONE, exitStatus=status, goldens=2)]])
        self.assertEqual(result["status"], "merged")

    def test_a_quarantined_probe_answered_from_the_cache_leaves_the_list_changed_and_no_golden_to_commit(self):
        unstable = self.probe(AREA + "/unstable")
        self.machine["probes"] = {unstable: {"values": [1, 2, 1]}}
        environment = {k: v for k, v in self.environment.items() if not k.startswith("GIT_")}
        commit = ["-c", "user.name=t", "-c", "user.email=t@example.invalid", "-c", "core.hooksPath=/dev/null", "commit", "-q", "-m"]
        relayed = lambda command: (relayed_lines if command == QUARANTINE_STATUS else relayed_status)(command, self.root, environment)
        self.assertEqual(relayed(QUARANTINE_STATUS), LIST_CLEAN)
        # The first run: the Mac runs the probes, and the daemon writes two goldens and one line of the list.
        self.assertEqual(self.ask("--area", AREA), 1, self.stderr + self.daemon_log())
        self.assertEqual(self.probe_entry(unstable)["status"], "quarantined")
        self.assertEqual((relayed(GOLDEN_STATUS), relayed(QUARANTINE_STATUS)), ({"exitStatus": 0, "uncommitted": 2}, LIST_CHANGED))
        # Its helper commits the goldens, as the helper of cycle 51 did, and nothing lists the quarantine list.
        goldens = [self.golden(self.visible, False), self.golden(self.held, True)]
        self.git(self.root, "add", "--", *goldens)
        self.git(self.root, *commit, "goldens", "--", *goldens)
        self.assertEqual((relayed(GOLDEN_STATUS), relayed(QUARANTINE_STATUS)), (CLEAN, LIST_CHANGED))
        # The next run is answered from the cache: nothing runs on the Mac, no golden is new, and the list is still uncommitted.
        sent = self.sent()
        self.assertEqual(self.ask("--area", AREA), 1, self.stderr + self.daemon_log())
        self.assertEqual({p["id"]: (p["status"], p["cached"]) for p in self.result["probes"]},
                         {self.visible: ("golden", True), self.held: ("golden", True), unstable: ("quarantined", True)})
        self.assertEqual(self.sent(), sent)
        before = (relayed(GOLDEN_STATUS), relayed(QUARANTINE_STATUS))
        self.assertEqual(before, (CLEAN, LIST_CHANGED))
        # What the helper of the workflow is told to do commits it as the daemon left it.
        path = "conformance/quarantine.txt"
        written = self.read(os.path.join(self.root, path))
        self.assertIn(unstable.encode(), written)
        self.git(self.root, "add", "--", path)
        self.git(self.root, *commit, "list", "--", path)
        after = relayed(QUARANTINE_STATUS)
        self.assertEqual(after, LIST_CLEAN)
        shown = subprocess.run(["git", "-C", self.root, "show", "HEAD:" + path], env=environment, capture_output=True)
        self.assertEqual((shown.returncode, shown.stdout), (0, written))
        # With what was relayed of that run, the workflow has the list committed after its oracle stage and goes on.
        result, calls = self.baseline([["oracle ", dict(ORACLE_DONE, exitStatus=1, goldens=0, quarantined=[unstable])],
                                       ["quarantine oracle again ", after], ["quarantine oracle ", before[1]], ["quarantine-commit ", COMMITTED]],
                                      shard=self.root)
        labels = [c["label"] for c in calls]
        at = labels.index("oracle " + AREA)
        self.assertEqual(labels[at + 1:at + 4], ["quarantine oracle " + AREA, "quarantine-commit oracle " + AREA, "quarantine oracle again " + AREA])
        self.assertIn("Run: %s." % QUARANTINE_STATUS, calls[at + 2]["prompt"])
        self.assertEqual(result["status"], "merged")

    def test_a_daemon_that_is_killed_fails_the_request_with_its_own_status_and_the_unit_is_lost(self):
        start, wait, show = self.steps()
        self.busy_mac()
        self.assertEqual(self.shell(start)[0], "start=ok\n")
        self.wait_for(lambda: self.daemon_pid() is not None, "a daemon started by the request")
        os.killpg(self.daemon_pid(), signal.SIGKILL)
        self.assertEqual(self.shell(wait)[0], "state=exited\n")
        out, err = self.shell(show)
        self.assertEqual(out, "exit=5\n")
        self.assertIn("the oracle daemon ended with status -9 and none is running; the job was taken off the queue", err)
        self.assertEqual(self.queued(), [])
        result, calls = self.baseline([["oracle ", dict(ANSWERED_TOO_EARLY, exitStatus=5, oracleReachable=True, detail=err)]])
        self.assertEqual((result["status"], result["stage"], result["detail"]), ("lost", "oracle", err))

    def test_the_idle_time_of_the_daemon_must_be_a_time(self):
        for value in ("nan", "inf", "0", "-3", "1e9", "soon"):
            with self.subTest(value=value):
                done = self.request("--kind", "ping", NASHI_ORACLE_IDLE_SECONDS=value)
                self.assertEqual((done.returncode, done.stdout), (5, b""), done.stderr.decode())
                self.assertIn("NASHI_ORACLE_IDLE_SECONDS must be a number of seconds above 0 and at most 86400", done.stderr.decode())
        with open(os.path.join(ROOT, "harness", "oracle-daemon")) as f:
            self.assertRegex(f.read(), r"(?m)^IDLE_LIMIT = 30 \* 60$")

    def test_a_mac_that_stays_out_of_reach_ends_the_request_with_status_6_and_the_job_runs_when_it_returns(self):
        with open(os.path.join(self.state, "ssh.json"), "w") as f:
            json.dump({"unreachable": True}, f)
        self.assertEqual(ORACLE_COMMAND.count("--timeout 86400 "), 1)
        with open(os.path.join(ROOT, "harness", "oracle-request")) as f:
            self.assertRegex(f.read(), r"(?m)^UNREACHABLE_SECONDS = 300$")
        # The command of the prompt with two seconds of outage in place of five minutes; its time limit of a day stays.
        command = "cd %s && %s" % (self.root, ORACLE_COMMAND.replace("--timeout 86400 ", "--timeout 86400 --unreachable 2 "))
        began = time.monotonic()
        out, err = self.shell(command, timeout=60)
        self.assertLess(time.monotonic() - began, 30)
        status, result = self.relayed(out)
        self.assertEqual((status, result["ok"], result["queued"]), (6, False, True), err + self.daemon_log())
        self.assertEqual(result["error"], "the Mac has been unreachable for 2s (harness/state/oracle-unreachable-since)")
        self.assertEqual(self.queued(), [result["id"] + ".json"])
        self.assertIn("Connection refused", self.read(self.marker).decode())
        result_of_unit, calls = self.baseline([["oracle ", dict(ORACLE_UNREACHABLE, exitStatus=status)]])
        self.assertEqual(result_of_unit["status"], "waiting-for-oracle")
        # The daemon outlives the request that started it, so the queued job runs once the Mac is back.
        os.remove(os.path.join(self.state, "ssh.json"))
        self.wait_for(lambda: not self.queued(), "the queued job")
        self.assert_goldens_of_the_area()
        self.assertFalse(os.path.exists(self.marker))

    def test_the_record_of_an_outage_that_is_over_does_not_end_a_request_the_mac_answers(self):
        os.makedirs(os.path.dirname(self.marker), exist_ok=True)
        with open(self.marker, "w") as f:
            f.write("1 an outage of last week\n")
        earlier = self.busy_mac()
        request = subprocess.Popen([os.path.join(self.root, "harness", "oracle-request"), "--timeout", "120", "--unreachable", "1", "--area", AREA],
                                   cwd=self.root, env=self.environment, stdin=subprocess.DEVNULL, stdout=subprocess.PIPE, stderr=subprocess.PIPE)
        self.addCleanup(self.end, request)
        # The Mac answers that it is busy: the record goes at once, hours before the job could end.
        self.wait_for(lambda: not os.path.exists(self.marker), "the end of the outage on record", seconds=20)
        time.sleep(3)
        self.assertIsNone(request.poll(), "the request gave up on a Mac that answers")
        self.assertEqual(len(self.queued()), 1)
        self.assertFalse(os.path.exists(self.marker))
        self.end(earlier)
        out, err = request.communicate(timeout=90)
        self.assertEqual(request.returncode, 0, err.decode() + self.daemon_log())
        self.assert_goldens_of_the_area()

    def test_an_outage_time_that_is_no_time_is_a_usage_error(self):
        for value in ("nan", "inf", "0", "-1", "soon"):
            with self.subTest(value=value):
                done = self.request("--unreachable", value, "--area", AREA)
                self.assertEqual((done.returncode, done.stdout), (2, b""), done.stderr.decode())
                self.assertIn("is not a number of seconds above 0", done.stderr.decode())
                self.assertEqual(self.queued() if os.path.isdir(os.path.join(self.main, "oracle", "queue")) else [], [])

    # --area

    def test_the_area_is_every_probe_of_both_sets_and_what_has_run_is_not_run_again(self):
        self.write("conformance/probes/%s/notes.txt" % AREA, b"not a probe\n")
        self.write("conformance/probes/%s/.hidden.swift" % AREA, b"not a probe\n")
        self.assertEqual(self.ask("--area", AREA), 0, self.stderr + self.daemon_log())
        self.assertEqual(self.public["probes"], [], "the result every role reads names the probes of a job with a holdout probe")
        self.assertEqual([(probe["id"], probe["cached"]) for probe in self.result["probes"]], [(self.held, False), (self.visible, False)])
        self.assert_goldens_of_the_area()
        sent = self.sent()
        self.assertEqual(sent, 1)
        # Asked again: nothing runs, and every golden of the area is written again.
        with open(self.golden_file(self.visible), "w") as f:
            f.write("{}\n")
        os.remove(self.golden_file(self.held, True))
        self.assertEqual(self.ask("--area", AREA), 0, self.stderr + self.daemon_log())
        self.assertEqual([(probe["id"], probe["cached"]) for probe in self.result["probes"]], [(self.held, True), (self.visible, True)])
        self.assertEqual(self.sent(), sent)
        self.assert_goldens_of_the_area()
        # A probe that was changed and one that is new run; the one that is as it was does not.
        source = b"import ProbeKit\nfunc probe_Foundation_IndexSet_shift_basic(_ r: Recorder) { r.record(\"v\", 1) }\n// changed\n"
        self.write("conformance/probes/%s.swift" % self.visible, source)
        added = self.probe(AREA + "/added")
        self.assertEqual(self.ask("--area", AREA), 0, self.stderr + self.daemon_log())
        self.assertEqual([(probe["id"], probe["cached"]) for probe in self.result["probes"]], [(added, False), (self.held, True), (self.visible, False)])
        self.assertEqual(self.sent(), sent + 1)
        with open(os.path.join(self.mac, "tree", "oracle", "job-ids.txt")) as f:
            self.assertEqual(f.read().split(), [added, self.visible])

    def test_an_area_that_cannot_be_asked_for_queues_nothing(self):
        def refused(arguments, said, unsaid=()):
            done = self.request(*arguments)
            self.assertEqual((done.returncode, done.stdout), (2, b""), "%r: %s" % (arguments, done.stderr.decode()))
            self.assertIn(said, done.stderr.decode())
            for word in unsaid:
                self.assertNotIn(word, done.stderr.decode())
            queue = os.path.join(self.main, "oracle", "queue")
            self.assertEqual(os.listdir(queue) if os.path.isdir(queue) else [], [])
            self.assertIsNone(self.daemon_pid(), "a daemon was started for a request that asks for nothing")

        for area in ("Foundation", AREA + "/shift_basic", "../IndexSet", "Foundation/Index Set", "Foundation/", "/IndexSet", "", "Foundation/IndexSet\n"):
            with self.subTest(area=area):
                refused(["--area", area], "is not an area <Module>/<Area>")
        refused(["--area", AREA, self.other], "--area stands in place of probe ids")
        refused(["--area", AREA, "--kind", "ping"], "--area stands in place of probe ids")
        refused(["--area", "Foundation/Nothing"], "has no probe of the area Foundation/Nothing")
        os.makedirs(os.path.join(self.root, "conformance", "probes", "Foundation", "Empty"))
        self.write("conformance/probes/Foundation/Empty/notes.txt", b"")
        refused(["--area", "Foundation/Empty"], "has no probe of the area Foundation/Empty")
        self.write("conformance/probes/%s/shift-basic.swift" % AREA, b"")
        refused(["--area", AREA], "'shift-basic.swift' of conformance/probes/Foundation/IndexSet is not <name>.swift")
        os.remove(os.path.join(self.root, "conformance", "probes", AREA, "shift-basic.swift"))
        self.write("conformance/%s/%s/kept-back.swift" % (test_daemon.HELD, AREA), b"")
        refused(["--area", AREA], "a file of conformance/%s/Foundation/IndexSet is not <name>.swift" % test_daemon.HELD, unsaid=("kept-back", "kept_back"))

    def test_an_entry_of_the_area_that_is_no_file_is_refused_by_the_job_and_makes_no_golden(self):
        os.makedirs(os.path.join(self.root, "conformance", "probes", AREA, "directory.swift"))
        self.assertEqual(self.ask("--area", AREA), 2, self.stderr + self.daemon_log())
        self.assertEqual((self.result["ok"], self.result["probes"]), (False, []))
        self.assertTrue(self.result["error"])
        self.assertEqual(self.files(os.path.join(self.root, "conformance", "goldens"), ".json"), [])
        self.assertEqual((self.queued(), self.sent()), ([], 0))
        # What the helper relays of it brings the probe author in, and the unit is not lost when the entry stays.
        relayed = dict(ORACLE_DONE, exitStatus=2, goldens=0, detail=self.result["error"])
        result, calls = self.baseline([["oracle ", relayed], ["probe-fix ", relayed]])
        self.assertEqual((result["status"], result["stage"], result["exitStatus"], result["detail"]), ("oracle-refused", "probe-fix", 2, self.result["error"]))
        self.assertIn(json.dumps(self.result["error"]), self.one(calls, "probe-fix ")["prompt"])
        # With the entry gone the same request is answered, so the next run of the item goes on.
        os.rmdir(os.path.join(self.root, "conformance", "probes", AREA, "directory.swift"))
        self.assertEqual(self.ask("--area", AREA), 0, self.stderr + self.daemon_log())
        self.assert_goldens_of_the_area()


FUZZ_ARGS = {"milestone": "M3", "shardDir": SHARD, "id": "Combine/fuzz-1", "module": "Combine", "seedStart": 0, "seedEnd": 9999, "critical": False, "reviewers": 1}
FUZZ_UNIT = "Combine/fuzz-1"
DIFF_FILES = [".build/fuzz/Combine/seeds-0-9999/diffs/s%d.json" % seed for seed in (17, 234, 5000)]
CASE_FILES = ["conformance/regressions/Combine/s%d.json" % seed for seed in (17, 234, 5000)]
FUZZ_CLEAN = {"exitStatus": 0, "printedSummary": True, "cases": 10000, "diffs": 0, "diffFiles": [], "simulatorCrashes": ["s54", "s134"], "unstable": ["s9"]}
FUZZ_DIFFS = dict(FUZZ_CLEAN, exitStatus=1, diffs=3, diffFiles=DIFF_FILES)
MINIMIZED = {"exitStatus": 0, "printedResult": True, "regressionCases": CASE_FILES, "notDiffering": [], "committed": True, "uncommitted": 0}
FUZZ_GROUPS = [{"slug": "flatmap-order", "area": "Combine/Flattening", "hint": "HINT-ONE.", "cases": CASE_FILES[:2]},
               {"slug": "buffer", "area": "Combine/Buffering", "hint": "HINT-TWO.", "cases": CASE_FILES[2:]}]
# What the helper relays of the plain tools/conform run when every regression case of the module passes.
CASES_PASS = {"exitStatus": 0, "failing": [], "printedCount": True, "passed": 3, "total": 3}
FUZZ_FOUND = [["fuzz ", FUZZ_DIFFS], ["minimize ", MINIMIZED], ["group ", {"groups": FUZZ_GROUPS}], ["regressions ", CASES_PASS]]
CALL_HEADS = ("Call 1, start it:", "Call 2, wait for its exit:", "Call 3, read what it printed:")


def calls_of(prompt):
    """The three commands a prompt gives for a command run through harness/long-run."""
    lines = prompt.split("\n")
    found = []
    for head in CALL_HEADS:
        if lines.count(head) != 1:
            raise AssertionError("the prompt does not hold %r exactly once" % head)
        found.append(lines[lines.index(head) + 1])
    return tuple(found)


class FuzzLoopTest(NodeTest):
    """fuzz-loop (PROMPT.md §4.3, §7.7) after its trial of cycle 40: every group goes to the fix loop with
    the <Module>/<Area> whose gate judges it, the unit of the run (the regression cases) is submitted
    after the groups' fixes, and the helpers are given the commands that exist, run through
    harness/long-run, whose exit statuses alone decide what the run found."""

    def fuzz(self, answers, args=None):
        """Returns (the result, the calls, the nested workflows launched)."""
        proc = subprocess.run([self.node, self.runner, os.path.join(WORKFLOWS, "fuzz-loop.js"), json.dumps(args or FUZZ_ARGS), json.dumps(answers)],
                              text=True, capture_output=True, timeout=60)
        self.assertEqual(proc.returncode, 0, proc.stderr)
        out = json.loads(proc.stdout)
        return out["result"], out["calls"], out["workflows"]

    def labels(self, calls):
        return [c["label"] for c in calls]

    def assert_stops(self, answers, status, stage, labels):
        """The run ends with the status at the stage after exactly the agents labelled, and nothing is fixed or merged."""
        result, calls, nested = self.fuzz(answers)
        self.assertEqual((result["status"], result.get("stage")), (status, stage), result)
        self.assertEqual(self.labels(calls), [label + " " + FUZZ_UNIT for label in labels])
        self.assertEqual(nested, [])
        self.assertEqual(result["id"], FUZZ_UNIT)
        return result

    # The area of a group (the trial's refusal)

    def test_each_group_goes_to_the_fix_loop_with_its_own_area_and_never_with_the_module(self):
        result, calls, nested = self.fuzz(FUZZ_FOUND + [["workflow burndown", "merged"], ["merge ", MERGED]])
        self.assertEqual(len(nested), 1)
        self.assertEqual(nested[0]["name"], "burndown")
        args = nested[0]["args"]
        self.assertEqual((args["milestone"], args["shardDir"]), ("M3", SHARD))
        self.assertEqual(sorted(args), ["groups", "milestone", "shardDir"])
        groups = args["groups"]
        self.assertEqual([g["id"] for g in groups], ["Combine/fuzz-1-flatmap-order", "Combine/fuzz-1-buffer"])
        self.assertEqual([g["area"] for g in groups], ["Combine/Flattening", "Combine/Buffering"])
        self.assertEqual([g["probes"] for g in groups], [CASE_FILES[:2], CASE_FILES[2:]])
        for group, given in zip(groups, FUZZ_GROUPS):
            self.assertEqual(sorted(group), ["area", "critical", "hint", "id", "module", "probes", "reviewers"])
            self.assertEqual((group["module"], group["critical"], group["reviewers"]), ("Combine", False, 1))
            self.assertNotEqual(group["area"], group["module"])
            self.assertTrue(group["hint"].startswith(given["hint"] + " "))
            self.assertIn("make conform FILTER=%s runs the cases of the module" % given["area"], group["hint"])
            self.assertIn("FAIL regression Combine/<case id>", group["hint"])
        self.assertEqual(result["status"], "merged")

    def test_the_area_a_group_is_given_is_the_one_burndown_hands_the_merge_queue(self):
        # The group as fuzz-loop passes it, run through the real burndown: the gate is asked for the area.
        _, _, nested = self.fuzz(FUZZ_FOUND + [["workflow burndown", "merged"], ["merge ", MERGED]])
        _, calls = self.workflow("burndown", nested[0]["args"], [["merge ", MERGED], ["revert ", REVERTED]] + HAS_DIFF)
        merges = [c["prompt"] for c in calls if c["label"].startswith("merge ")]
        self.assertEqual(len(merges), 2)
        for prompt, group in zip(merges, nested[0]["args"]["groups"]):
            self.assertIn("harness/merge-request --item %s --reviewers 1 --area %s --json; echo" % (group["id"], group["area"]), prompt)
            self.assertNotIn("--area Combine --json", prompt)
        self.assertIn("--area Combine/Flattening --json", merges[0])
        self.assertIn("--area Combine/Buffering --json", merges[1])

    def test_the_grouping_stage_is_asked_for_the_area_of_each_group(self):
        _, calls, _ = self.fuzz(FUZZ_FOUND + [["workflow burndown", "merged"], ["merge ", MERGED]])
        group = self.one(calls, "group ")
        self.assertEqual((group["agentType"], group["model"], group["phase"]), ("nashi-spec-author", "claude-fable-5-2", "Group"))
        item = group["schema"]["properties"]["groups"]["items"]
        self.assertEqual(sorted(item["required"]), ["area", "cases", "hint", "slug"])
        self.assertEqual(sorted(item["properties"]), ["area", "cases", "hint", "slug"])
        for phrase in (json.dumps(CASE_FILES, separators=(",", ":")), 'Name for each group its area, "Combine/<Area>"', "conformance/probes/Combine/", "docs/spec/Combine/<Area>.md",
                       "tools/conform --gate --holdout --filter <Module>/<Area>", "the module's name alone is no area",
                       "cases whose differing behavior belongs to two areas are two groups", "every case is in exactly one group",
                       "not the implementation", "Do not edit anything"):
            self.assertIn(phrase, group["prompt"])

    def test_a_grouping_the_fix_loop_could_not_judge_or_that_loses_a_case_stops_before_any_fix(self):
        def groups(*changes):
            made = [dict(group) for group in FUZZ_GROUPS]
            for index, key, value in changes:
                made[index][key] = value
            return made
        unusable = [
            (groups((0, "area", "Combine")), 'the area "Combine" of the group flatmap-order is not Combine/<Area>'),
            (groups((1, "area", "Foundation/Buffering")), 'the area "Foundation/Buffering" of the group buffer is not Combine/<Area>'),
            (groups((0, "area", "Combine/Flattening/flatMap")), "is not Combine/<Area>"),
            (groups((0, "area", "Combine/")), "is not Combine/<Area>"),
            (groups((0, "area", "Combine/Flat tening")), "is not Combine/<Area>"),
            (groups((0, "area", "CombineX/Flattening")), "is not Combine/<Area>"),
            (groups((0, "area", "Combine/Flattening\n")), "is not Combine/<Area>"),
            (groups((1, "slug", "flatmap-order")), "two groups have the slug flatmap-order"),
            (groups((0, "slug", "Flat Map")), 'the slug "Flat Map" is not'),
            (groups((0, "slug", "a/b")), 'the slug "a/b" is not'),
            (groups((0, "slug", "")), 'the slug "" is not'),
            (groups((0, "slug", "a--b")), 'the slug "a--b" is not'),
            (groups((0, "slug", "a\n")), "is not lower-case letters"),
            (groups((0, "cases", CASE_FILES[:1])), "no group holds " + CASE_FILES[1]),
            (groups((1, "cases", CASE_FILES[1:])), "a case is in two groups or twice in one"),
            (groups((1, "cases", [CASE_FILES[2], CASE_FILES[2]])), "a case is in two groups or twice in one"),
            (groups((1, "cases", [CASE_FILES[2], "conformance/regressions/Combine/s1.json"])), '"conformance/regressions/Combine/s1.json" is none of the regression cases'),
            (groups((1, "cases", [])), "the group buffer holds no case"),
            (FUZZ_GROUPS[:1], "no group holds " + CASE_FILES[2]),
            ([], "it names no group"),
        ]
        for made, phrase in unusable:
            with self.subTest(phrase=phrase):
                result = self.assert_stops(FUZZ_FOUND[:2] + [["group ", {"groups": made}]], "lost", "group", ["fuzz", "minimize", "group"])
                self.assertIn("the grouping cannot be used: ", result["reason"])
                self.assertIn(phrase, result["reason"])
                self.assertEqual(result["regressionCases"], CASE_FILES)
        result = self.assert_stops(FUZZ_FOUND[:2] + [["group ", None]], "lost", "group", ["fuzz", "minimize", "group"])
        self.assertIn("gave no answer", result["reason"])

    # The unit of the run

    def test_the_regression_cases_are_submitted_after_the_fixes_and_without_an_area(self):
        result, calls, nested = self.fuzz(FUZZ_FOUND + [["workflow burndown", "merged"], ["merge ", MERGED]])
        labels = self.labels(calls)
        self.assertEqual(labels, [label + " " + FUZZ_UNIT for label in ("fuzz", "minimize", "group", "regressions", "merge")])
        self.assertEqual(nested[0]["after"], 3, "the fix loop runs after the grouping and before the judge and the merge of the unit")
        merge = calls[-1]
        command = 'harness/merge-request --item Combine/fuzz-1 --reviewers 1 --json; echo "exit=$?"'
        self.assertIn("cd %s and run: %s. Set exitStatus" % (SHARD, command), merge["prompt"])
        self.assertNotIn("--area", merge["prompt"])
        self.assertEqual((merge["agentType"], merge["phase"]), ("nashi-helper", "Judge"))
        self.assertEqual(result["status"], "merged")
        self.assertEqual(result["groups"], [{"id": "Combine/fuzz-1-flatmap-order", "module": "Combine", "status": "merged"},
                                            {"id": "Combine/fuzz-1-buffer", "module": "Combine", "status": "merged"}])
        self.assertEqual((result["id"], result["module"], result["reviewers"]), (FUZZ_UNIT, "Combine", 1))
        self.assertEqual((result["cases"], result["diffs"], result["simulatorCrashes"], result["unstable"]), (10000, 3, ["s54", "s134"], ["s9"]))
        self.assertEqual((result["regressionCases"], result["notDiffering"]), (CASE_FILES, []))
        self.assertEqual(result["runOutput"], SHARD + "/.harness/long-run/fuzz-Combine_fuzz-1/out")

    def test_the_real_merge_request_takes_the_command_of_the_unit(self):
        _, calls, _ = self.fuzz(FUZZ_FOUND + [["workflow burndown", "merged"], ["merge ", MERGED]])
        command = re.search(r"and run: (harness/merge-request .*?); echo", calls[-1]["prompt"]).group(1)
        self.git = lambda repo, *args: WorkflowExitStatusTest.git(self, repo, *args)
        root, shard = WorkflowExitStatusTest.repository(self, "fuzz-unit")
        proc = subprocess.run(["bash", "-c", command], cwd=shard, env=dict(GIT_ENV, PYTHONDONTWRITEBYTECODE="1"), text=True, capture_output=True, timeout=120)
        printed = json.loads(proc.stdout)
        self.assertEqual((proc.returncode, printed["status"], printed["item"], printed["area"]), (1, "lost", FUZZ_UNIT, None))
        self.assertEqual(printed["reason"], NO_COMMITS["reason"].replace("M1/unit", FUZZ_UNIT))

    def test_the_outcome_of_the_merge_of_the_unit_is_the_status_and_keeps_the_groups(self):
        for merge, status in ((SENDBACK, "sendback"), (REFUSED, "refused"), (None, "lost")):
            with self.subTest(status=status):
                result, calls, _ = self.fuzz(FUZZ_FOUND + [["workflow burndown", "merged"], ["merge ", merge], ["merge-again ", None], ["revert ", REVERTED]])
                self.assertEqual(result["status"], status)
                self.assertEqual([g["status"] for g in result["groups"]], ["merged", "merged"])
                self.assertEqual(result["regressionCases"], CASE_FILES)
                reverts = [c for c in calls if c["label"].startswith("revert ")]
                self.assertEqual(len(reverts), 1 if status == "sendback" else 0)
                for call in reverts:
                    self.assertIn('harness/item revert Combine/fuzz-1; echo "exit=$?"', call["prompt"])

    def test_the_unit_is_not_submitted_while_a_group_has_not_merged(self):
        for status in ("sendback", "lost", "refused", "waiting-for-oracle", "Merged", ""):
            with self.subTest(status=status):
                fixes = [{"id": "Combine/fuzz-1-flatmap-order", "status": "merged"}, {"id": "Combine/fuzz-1-buffer", "status": status, "reason": "r"}]
                for order in (fixes, [dict(fixes[0], status=status), dict(fixes[1], status="merged")]):
                    result, calls, nested = self.fuzz(FUZZ_FOUND + [["workflow burndown", order]])
                    self.assertEqual(result["status"], "groups-unmerged")
                    self.assertEqual(result["groups"], order)
                    self.assertEqual(len(nested), 1)
                    self.assertEqual(self.labels(calls), [label + " " + FUZZ_UNIT for label in ("fuzz", "minimize", "group")], "the unit was submitted or its cases run")
                    self.assertEqual(result["regressionCases"], CASE_FILES)
                    self.assertNotIn("reverted", result)

    def test_a_fix_loop_that_does_not_answer_for_every_group_loses_the_run_before_the_merge(self):
        one = {"id": "Combine/fuzz-1-flatmap-order", "status": "merged"}
        two = {"id": "Combine/fuzz-1-buffer", "status": "merged"}
        for answer in (None, {}, [], [one], [two, one], [one, two, two], [one, None], [one, {"id": "Combine/fuzz-1-buffer"}], [one, dict(two, id="Combine/fuzz-1-other")]):
            with self.subTest(answer=answer):
                result, calls, _ = self.fuzz(FUZZ_FOUND + [["workflow burndown", answer]])
                self.assertEqual((result["status"], result["stage"]), ("lost", "groups"))
                self.assertIn('["Combine/fuzz-1-flatmap-order","Combine/fuzz-1-buffer"]', result["reason"])
                self.assertEqual([l for l in self.labels(calls) if l.startswith(("merge", "regressions"))], [])

    # The judge of the regression cases (PROMPT.md §4.1: no gate runs them)

    def test_the_regression_cases_are_run_by_tools_conform_after_the_fixes_and_before_the_merge(self):
        _, calls, nested = self.fuzz(FUZZ_FOUND + [["workflow burndown", "merged"], ["merge ", MERGED]])
        judge = self.one(calls, "regressions ")
        self.assertEqual((judge["label"], judge["phase"], judge["agentType"]), ("regressions " + FUZZ_UNIT, "Judge", "nashi-helper"))
        self.assertEqual(nested[0]["after"], self.labels(calls).index(judge["label"]), "the cases are run once the fix loop has returned")
        command = 'tools/conform --no-write --filter Combine/Flattening; echo "exit=$?"'
        self.assertEqual(LONG_COMMAND.findall(judge["prompt"]), [command])
        start, _, _ = steps_of(judge["prompt"])
        self.assertIn("; %s' > %s/.harness/long/regressions-Combine_fuzz-1/out" % (command, SHARD), start)
        for phrase in ('start, at the first column, with "FAIL regression "', 'starts with "conform: regression cases: "', '"<passed>/<total> PASS"',
                       "of the last such line", "Do not edit anything, do not commit, and do not retry."):
            self.assertIn(phrase, judge["prompt"])
        self.assertEqual(sorted(judge["schema"]["required"]), ["exitStatus", "failing", "passed", "printedCount", "total"])
        _, critical, _ = self.fuzz(FUZZ_FOUND + [["workflow burndown", "merged"], ["merge ", MERGED]], dict(FUZZ_ARGS, critical=True))
        self.assertEqual(self.one(critical, "regressions ")["agentType"], "nashi-helper-critical")

    def test_the_lines_the_judge_of_the_cases_is_read_by_are_the_ones_tools_conform_prints(self):
        loader = importlib.machinery.SourceFileLoader("conform_for_fuzz_loop", os.path.join(ROOT, "tools", "conform"))
        conform = importlib.util.module_from_spec(importlib.util.spec_from_loader(loader.name, loader))
        loader.exec_module(conform)
        entries = [{"id": "Combine/s17", "result": "FAIL", "details": ["a", "b"]}, {"id": "Combine/s234", "result": "PASS", "details": []}]
        printed = io.StringIO()
        with contextlib.redirect_stdout(printed):
            conform.print_regressions(entries)
        lines = printed.getvalue().splitlines()
        self.assertEqual([line[len("FAIL regression "):] for line in lines if line.startswith("FAIL regression ")], ["Combine/s17"])
        self.assertEqual([line for line in lines if line.startswith("conform: regression cases: ")], ["conform: regression cases: 1/2 PASS; not everything passes"])
        printed = io.StringIO()
        with contextlib.redirect_stdout(printed):
            conform.print_regressions(entries[1:])
        self.assertEqual(printed.getvalue(), "conform: regression cases: 1/1 PASS\n")
        with open(os.path.join(ROOT, "fuzz", "minimize", "README.md")) as f:
            readme = f.read()
        for line in ("`tools/conform --ratchet` and `--gate` do not run the regression cases", "or of\nthe filter's module",
                     "is printed as `FAIL regression <Module>/<case id>` and makes the exit status 1"):
            self.assertIn(line, readme)

    def test_a_case_that_still_differs_after_every_group_merged_keeps_the_unit_from_the_merge(self):
        # The fix of a group passed the gate of its area and did not change what s17 records.
        differs = {"exitStatus": 1, "failing": ["Combine/s17"], "printedCount": True, "passed": 2, "total": 3}
        result, calls, nested = self.fuzz(FUZZ_FOUND[:3] + [["workflow burndown", "merged"], ["regressions ", differs], ["merge ", MERGED]])
        self.assertEqual((result["status"], result["failing"]), ("cases-differ", ["Combine/s17"]))
        self.assertEqual(self.labels(calls), [label + " " + FUZZ_UNIT for label in ("fuzz", "minimize", "group", "regressions")], "the unit was submitted")
        self.assertEqual([g["status"] for g in result["groups"]], ["merged", "merged"])
        self.assertEqual(result["regressionCases"], CASE_FILES)
        self.assertIn("FAIL regression for Combine/s17 in the shard", result["reason"])
        self.assertNotIn("reverted", result)
        # A case of another run of the module that fails is run too, and holds the unit back as well.
        other = {"exitStatus": 1, "failing": ["Combine/s9", "Combine/s17"], "printedCount": True, "passed": 3, "total": 5}
        result, calls, _ = self.fuzz(FUZZ_FOUND[:3] + [["workflow burndown", "merged"], ["regressions ", other], ["merge ", MERGED]])
        self.assertEqual((result["status"], result["failing"]), ("cases-differ", ["Combine/s9", "Combine/s17"]))
        self.assertEqual([l for l in self.labels(calls) if l.startswith("merge")], [])

    def test_probes_of_the_area_that_fail_do_not_stand_for_the_cases(self):
        # Exit status 1 with every case passing: a probe of the area fails in the shard, which the gate judged.
        passing = dict(CASES_PASS, exitStatus=1, passed=4, total=4)
        result, calls, _ = self.fuzz(FUZZ_FOUND[:3] + [["workflow burndown", "merged"], ["regressions ", passing], ["merge ", MERGED]])
        self.assertEqual(result["status"], "merged")
        self.assertEqual(self.labels(calls)[-2:], ["regressions " + FUZZ_UNIT, "merge " + FUZZ_UNIT])

    def test_a_run_of_the_cases_that_gave_no_verdict_or_a_report_that_cannot_be_is_lost_before_the_merge(self):
        for answer, phrase in (
                (None, "gave no answer"),
                (dict(CASES_PASS, exitStatus=2), "did not judge the regression cases of Combine (relayed exit status 2"),
                (dict(CASES_PASS, exitStatus=3), "relayed exit status 3"),
                (dict(CASES_PASS, exitStatus=6), "relayed exit status 6"),
                (dict(CASES_PASS, exitStatus=-1), "relayed exit status -1"),
                (dict(CASES_PASS, printedCount=False, passed=0, total=0), "contradicts itself"),
                (dict(CASES_PASS, passed=2, total=2), "the 3 cases of the unit"),
                (dict(CASES_PASS, passed=0, total=0), "contradicts itself"),
                (dict(CASES_PASS, passed=2), "contradicts itself"),
                (dict(CASES_PASS, passed=4), "contradicts itself"),
                (dict(CASES_PASS, passed=-1, total=3), "contradicts itself"),
                (dict(CASES_PASS, failing=["Combine/s17"]), "contradicts itself"),
                (dict(CASES_PASS, failing=["Combine/s17"], passed=2), "the exit status 0"),
                (dict(CASES_PASS, exitStatus=1, failing=["Combine/s17", "Combine/s17"], passed=1), "contradicts itself"),
                (dict(CASES_PASS, exitStatus=1, failing=["UIKit/s17"], passed=2), "contradicts itself"),
                (dict(CASES_PASS, exitStatus=1, failing=["Combine/Flattening/x"], passed=2), "contradicts itself"),
                (dict(CASES_PASS, exitStatus=1, failing=["s17"], passed=2), "contradicts itself"),
                (dict(CASES_PASS, exitStatus=1, failing=[17], passed=2), "contradicts itself"),
                (dict(CASES_PASS, exitStatus=1, failing="Combine/s17", passed=2), "contradicts itself"),
                (dict(CASES_PASS, passed="3"), "contradicts itself")):
            with self.subTest(answer=answer):
                result, calls, _ = self.fuzz(FUZZ_FOUND[:3] + [["workflow burndown", "merged"], ["regressions ", answer], ["merge ", MERGED]])
                self.assertEqual((result["status"], result["stage"]), ("lost", "regressions"), result)
                self.assertIn(phrase, result["reason"])
                self.assertEqual([g["status"] for g in result["groups"]], ["merged", "merged"])
                self.assertEqual(self.labels(calls)[-1], "regressions " + FUZZ_UNIT, "the unit was submitted")

    # A run after an earlier one (RULEBOOK R53)

    def test_a_run_without_diffs_is_clean_only_when_the_unit_holds_no_commit(self):
        result, calls, nested = self.fuzz([["fuzz ", FUZZ_CLEAN], ["commits left ", listed()]])
        self.assertEqual(result["status"], "clean")
        self.assertEqual(self.labels(calls), ["fuzz " + FUZZ_UNIT, "commits left " + FUZZ_UNIT])
        self.assertEqual(nested, [])
        self.assertEqual((result["cases"], result["diffs"], result["simulatorCrashes"], result["unstable"]), (10000, 0, ["s54", "s134"], ["s9"]))
        self.assertIn('cd %s and run: harness/item commits Combine/fuzz-1; echo "exit=$?". Set exitStatus' % SHARD, calls[1]["prompt"])

    def test_regression_cases_an_earlier_run_left_unmerged_are_not_submitted_by_a_run_without_diffs(self):
        # The earlier run ended groups-unmerged: the fix of a refused group is in the shard, where the
        # fuzzer ran, and not on main. That no case differs here does not say that main holds the fix.
        result, calls, nested = self.fuzz([["fuzz ", FUZZ_CLEAN], ["commits left ", listed(EARLIER, NEW)], ["regressions ", CASES_PASS], ["merge ", MERGED]])
        self.assertEqual(self.labels(calls), [label + " " + FUZZ_UNIT for label in ("fuzz", "commits left")], "the unit was submitted")
        self.assertEqual((result["status"], result["commits"], nested), ("cases-unmerged", [EARLIER, NEW], []))
        self.assertNotIn("groups", result)
        self.assertNotIn("stage", result)
        for phrase in ("2 commits of the unit Combine/fuzz-1 are not on main", "the shard holds the fixes of groups that have not merged",
                       "every group Combine/fuzz-1-<slug> of the earlier results merged", "harness/merge-request --item Combine/fuzz-1 --reviewers 1"):
            self.assertIn(phrase, result["reason"])
        self.assertEqual((result["cases"], result["diffs"], result["simulatorCrashes"]), (10000, 0, ["s54", "s134"]))

    def test_a_list_of_commits_that_cannot_be_had_is_neither_clean_nor_submitted(self):
        for answer, phrase in ((None, "gave no answer"), ({"exitStatus": 1, "commits": []}, "did not exit with status 0 (relayed: 1)"),
                               ({"exitStatus": 0, "commits": ["x"]}, "something other than a list of distinct commit names")):
            with self.subTest(answer=answer):
                result, calls, _ = self.fuzz([["fuzz ", FUZZ_CLEAN], ["commits left ", answer]])
                self.assertEqual((result["status"], result["stage"]), ("lost", "commit-check"))
                self.assertIn(phrase, result["reason"])
                self.assertEqual(len(calls), 2)

    # The fuzz run

    def test_the_fuzz_stage_names_the_command_that_exists_and_starts_it_with_long_run(self):
        _, calls, _ = self.fuzz([["fuzz ", FUZZ_CLEAN]])
        fuzz = calls[0]
        self.assertEqual((fuzz["label"], fuzz["phase"], fuzz["agentType"], fuzz["model"]), ("fuzz " + FUZZ_UNIT, "Fuzz", "nashi-helper", "claude-opus-5-5"))
        start, wait, show = calls_of(fuzz["prompt"])
        at = "cd %s && harness/long-run " % SHARD
        self.assertEqual(start, at + "start fuzz-Combine_fuzz-1 fuzz/Combine/run --seeds 0 9999")
        self.assertEqual(wait, at + "wait fuzz-Combine_fuzz-1")
        self.assertEqual(show, at + "show fuzz-Combine_fuzz-1")
        self.assertEqual(fuzz["prompt"].count("harness/oracle-request"), 1)
        self.assertIn("and through harness/oracle-request in the simulator", fuzz["prompt"], "the run asks the oracle; the helper does not")
        for phrase in ("Never run it in the foreground", 'for as long as it prints "state=running"', '"start=busy"', '"exit=killed"',
                       "Do not run the minimizer", "do not write, edit, or commit anything", "do not start the run a second time after it has exited",
                       'simulatorCrashes as the "id" of every entry of "simulator_crashes"', "fuzz/minimize/README.md", "PROMPT.md §7.3 and §7.7"):
            self.assertIn(phrase, fuzz["prompt"])
        self.assertIsNone(steps_of(fuzz["prompt"]))
        self.assertEqual(sorted(fuzz["schema"]["required"]), ["cases", "diffFiles", "diffs", "exitStatus", "printedSummary", "simulatorCrashes", "unstable"])
        # The commands are in the tree, and the run takes the flag with its two seeds.
        for tool in ("fuzz/Combine/run", "fuzz/minimize/minimize", "harness/long-run"):
            self.assertTrue(os.access(os.path.join(ROOT, tool), os.X_OK), tool)
        usage = subprocess.run([os.path.join(ROOT, "fuzz", "Combine", "run"), "--help"], text=True, capture_output=True, timeout=60,
                               env=dict(GIT_ENV, PYTHONDONTWRITEBYTECODE="1"))
        self.assertEqual(usage.returncode, 0, usage.stderr)
        self.assertIn("--seeds FIRST LAST", usage.stdout)
        _, critical, _ = self.fuzz([["fuzz ", FUZZ_CLEAN]], dict(FUZZ_ARGS, critical=True))
        self.assertEqual([(c["agentType"], c["model"]) for c in critical], [("nashi-helper-critical", "claude-opus-5-5")] * 2)

    def test_the_documents_state_the_commands_and_the_statuses_the_workflow_reads(self):
        with open(os.path.join(ROOT, "fuzz", "minimize", "README.md")) as f:
            readme = f.read()
        for line in ("fuzz/<Module>/run --seeds <first> <last> [--batch <cases>] [--work <dir>]", "fuzz/minimize/minimize --module <Module> [--work <dir>] <diff file>...",
                     "| 0 | every case is the same on both sides, or ended the simulator's host | done |", "| 1 | at least one case differs | |",
                     "| 6 | the oracle gave no result in time; the batch stays queued with its file, and the same command later goes on from it | the same |",
                     "(default `.build/fuzz/<Module>/seeds-<first>-<last>`)", "so the directory may be the one of\na fuzz run",
                     "`conformance/regressions/<Module>/<case id>.json`"):
            self.assertIn(line, readme)
        for member in ('"diff_files"', '"simulator_crashes"', '"unstable"', '"cases"', '"diffs"', '"regressions": [paths]', '"not_differing": [case ids]'):
            self.assertIn(member, readme)

    def long_run_shard(self, name, script):
        """A repository that holds the real harness/long-run and the script as fuzz/Combine/run and fuzz/minimize/minimize."""
        shard = os.path.join(os.path.realpath(self.tmp.name), name)
        for tool in ("harness/long-run", "fuzz/Combine/run", "fuzz/minimize/minimize"):
            os.makedirs(os.path.dirname(os.path.join(shard, tool)), exist_ok=True)
            if tool == "harness/long-run":
                shutil.copy(os.path.join(ROOT, tool), os.path.join(shard, tool))
            else:
                with open(os.path.join(shard, tool), "w") as f:
                    f.write(script)
                os.chmod(os.path.join(shard, tool), 0o755)
        subprocess.run(["git", "init", "-q", shard], check=True, env=GIT_ENV)
        return shard

    def shell(self, command, cwd):
        return subprocess.run(["bash", "-c", command], cwd=cwd, env=dict(GIT_ENV, PYTHONDONTWRITEBYTECODE="1"), text=True, capture_output=True, timeout=60)

    def test_the_calls_run_for_real_give_the_exit_status_and_the_summary_of_the_run(self):
        script = ('#!/bin/bash\necho "$0 $*" >> "$(dirname "$0")/ran"\necho "progress" >&2\nuntil [ -e "$(dirname "$0")/release" ]; do sleep 0.05; done\n'
                  'echo \'{"cases": 10000, "diffs": 3}\'\nexit 1\n')
        shard = self.long_run_shard("calls", script)
        elsewhere = self.tmp.name
        for stage, answers, directory, argv in (
                ("fuzz ", [["fuzz ", FUZZ_CLEAN]], "fuzz/Combine", "fuzz/Combine/run --seeds 0 9999"),
                ("minimize ", FUZZ_FOUND + [["workflow burndown", "merged"]], "fuzz/minimize",
                 "fuzz/minimize/minimize --module Combine --work .build/fuzz/Combine/seeds-0-9999 " + " ".join(DIFF_FILES))):
            with self.subTest(stage=stage):
                _, calls, _ = self.fuzz(answers, dict(FUZZ_ARGS, shardDir=shard))
                start, wait, show = calls_of(self.one(calls, stage)["prompt"])
                name = start.split(" start ")[1].split(" ")[0]
                self.addCleanup(self.stop, os.path.join(shard, ".harness", "long-run", name, "pid"))
                self.assertEqual(self.shell(start, elsewhere).stdout, "start=ok\n")
                self.assertEqual(self.shell(wait + " 1", elsewhere).stdout, "state=running\n")
                # A second helper finds the run going and starts no other.
                again = self.shell(start, elsewhere)
                self.assertEqual(again.stdout, "start=busy\n")
                with open(os.path.join(shard, directory, "release"), "w"):
                    pass
                done = self.shell(wait, elsewhere)
                self.assertEqual(done.stdout.splitlines()[:2], ["state=exited", "exit=1"])
                self.assertEqual(self.shell(show, elsewhere).stdout, 'progress\n{"cases": 10000, "diffs": 3}\n')
                with open(os.path.join(shard, directory, "ran")) as f:
                    self.assertEqual(f.read(), "%s\n" % argv, "the command ran once, in the shard, with the arguments of the prompt")
        ignored = subprocess.run(["git", "-C", ROOT, "check-ignore", "-q", "--no-index", ".harness/long-run/fuzz-Combine_fuzz-1/out"], env=GIT_ENV)
        self.assertEqual(ignored.returncode, 0, "the files of a run would be in the way of a unit")

    def stop(self, pid_file):
        try:
            with open(pid_file) as f:
                os.killpg(int(f.read()), 9)
        except (OSError, ValueError):
            pass

    def test_a_run_that_was_killed_is_told_from_one_that_ended(self):
        shard = self.long_run_shard("killed", "#!/bin/bash\nsleep 60\n")
        _, calls, _ = self.fuzz([["fuzz ", FUZZ_CLEAN]], dict(FUZZ_ARGS, shardDir=shard))
        start, wait, _ = calls_of(calls[0]["prompt"])
        pid = os.path.join(shard, ".harness", "long-run", "fuzz-Combine_fuzz-1", "pid")
        self.addCleanup(self.stop, pid)
        self.assertEqual(self.shell(start, shard).stdout, "start=ok\n")
        self.stop(pid)
        self.assertEqual(self.shell(wait, shard).stdout, "state=exited\nexit=killed\n")
        result = self.assert_stops([["fuzz ", dict(FUZZ_CLEAN, exitStatus=-1, printedSummary=False, cases=0, simulatorCrashes=[], unstable=[])]], "fuzz-failed", "fuzz", ["fuzz"])
        self.assertEqual(result["exitStatus"], -1)

    def test_the_hooks_let_a_helper_make_the_calls_and_the_commit(self):
        shard = os.path.join(ROOT, ".worktrees", "shard-9")
        for critical, role in ((False, "nashi-helper"), (True, "nashi-helper-critical")):
            _, calls, _ = self.fuzz(FUZZ_FOUND + [["workflow burndown", "merged"], ["merge ", MERGED]], dict(FUZZ_ARGS, shardDir=shard, critical=critical))
            minimize = self.one(calls, "minimize ")
            commands = list(calls_of(self.one(calls, "fuzz ")["prompt"]) + calls_of(minimize["prompt"]))
            status = 'cd %s && git status --porcelain --untracked-files=all -- conformance/regressions/Combine; echo "exit=$?"' % shard
            self.assertIn("\n%s\n" % status, minimize["prompt"])
            self.assertIn("`cd %s && git add -- <paths>` and then `git commit -F - -- <paths> <<'EOF'`" % shard, minimize["prompt"])
            commands += [status, "cd %s && git add -- %s" % (shard, " ".join(CASE_FILES)),
                         "cd %s && git commit -F - -- %s <<'EOF'\n[M3][Combine] Add the regression cases\n\nWhat.\n\nItem: Combine/fuzz-1\nEOF" % (shard, " ".join(CASE_FILES))]
            self.assertEqual(len(commands), 9)
            for command in commands:
                self.assertEqual(minimize["agentType"], role)
                allowed, why = hook_allows(command, role, shard)
                self.assertTrue(allowed, "%s: %s" % (command, why))
        allowed, _ = hook_allows("cd %s && git add -A" % shard, "nashi-helper", shard)
        self.assertFalse(allowed, "the hook was not asked: it lets everything through")

    def test_only_the_exit_status_of_the_run_decides_what_it_found(self):
        waiting = self.assert_stops([["fuzz ", dict(FUZZ_CLEAN, exitStatus=6, printedSummary=False, cases=0, detail="no result in time")]], "waiting-for-oracle", "fuzz", ["fuzz"])
        self.assertEqual(waiting["detail"], "no result in time")
        for status in (2, 3, 4, 5, 7, -1, 137):
            for answer in (FUZZ_CLEAN, FUZZ_DIFFS):
                with self.subTest(status=status, diffs=answer["diffs"]):
                    result = self.assert_stops([["fuzz ", dict(answer, exitStatus=status, detail="DETAIL")]], "fuzz-failed", "fuzz", ["fuzz"])
                    self.assertEqual((result["exitStatus"], result["detail"]), (status, "DETAIL"))
                    self.assertIn("fuzz/Combine/run --seeds 0 9999 exited with status %d, which is no verdict" % status, result["reason"])
                    self.assertEqual(result["runOutput"], SHARD + "/.harness/long-run/fuzz-Combine_fuzz-1/out")
                    self.assertNotIn("cases", result)
        result = self.assert_stops([["fuzz ", None]], "lost", "fuzz", ["fuzz"])
        self.assertIn("gave no answer", result["reason"])

    def test_a_report_of_the_run_that_contradicts_its_exit_status_is_lost(self):
        contradictions = [
            dict(FUZZ_CLEAN, diffs=1, diffFiles=DIFF_FILES[:1]),
            dict(FUZZ_CLEAN, diffFiles=DIFF_FILES[:1]),
            dict(FUZZ_CLEAN, printedSummary=False),
            dict(FUZZ_DIFFS, printedSummary=False),
            dict(FUZZ_DIFFS, diffs=0, diffFiles=[]),
            dict(FUZZ_DIFFS, diffs=2),
            dict(FUZZ_DIFFS, diffs=4),
            dict(FUZZ_DIFFS, diffs=-3),
            dict(FUZZ_DIFFS, diffFiles=DIFF_FILES[:2] + DIFF_FILES[:1]),
            dict(FUZZ_DIFFS, diffFiles=DIFF_FILES[:2] + ["a b.json"]),
            dict(FUZZ_DIFFS, diffFiles=DIFF_FILES[:2] + ["x.json; true"]),
            dict(FUZZ_DIFFS, diffFiles=DIFF_FILES[:2] + ["$(x).json"]),
            dict(FUZZ_DIFFS, diffFiles=DIFF_FILES[:2] + ["--work.json"]),
            dict(FUZZ_DIFFS, diffFiles=DIFF_FILES[:2] + ["s1.json\n"]),
            dict(FUZZ_DIFFS, diffFiles=DIFF_FILES[:2] + ["s1.txt"]),
        ]
        for answer in contradictions:
            with self.subTest(answer=answer):
                result = self.assert_stops([["fuzz ", answer]], "lost", "fuzz", ["fuzz"])
                self.assertIn("contradicts itself or the exit status %d of the run" % answer["exitStatus"], result["reason"])
                self.assertIn(SHARD + "/.harness/long-run/fuzz-Combine_fuzz-1/out", result["reason"])

    # The minimizer

    def test_the_minimize_stage_names_the_command_that_exists_and_commits_under_the_runs_id(self):
        _, calls, _ = self.fuzz(FUZZ_FOUND + [["workflow burndown", "merged"], ["merge ", MERGED]])
        minimize = self.one(calls, "minimize ")
        self.assertEqual((minimize["label"], minimize["phase"], minimize["agentType"], minimize["model"]), ("minimize " + FUZZ_UNIT, "Minimize", "nashi-helper", "claude-opus-5-5"))
        start, wait, show = calls_of(minimize["prompt"])
        at = "cd %s && harness/long-run " % SHARD
        command = "fuzz/minimize/minimize --module Combine --work .build/fuzz/Combine/seeds-0-9999 " + " ".join(DIFF_FILES)
        self.assertEqual(start, at + "start minimize-Combine_fuzz-1 " + command)
        self.assertEqual((wait, show), (at + "wait minimize-Combine_fuzz-1", at + "show minimize-Combine_fuzz-1"))
        for phrase in ('the trailer "Item: Combine/fuzz-1"', 'a subject "[M3][Combine] <summary>" of at most 72 characters', "exactly as the minimizer wrote them, by explicit path",
                       "Call 4, only when exitStatus is 0", "Call 5, only when exitStatus is 0:", "Do not write or edit any file yourself, do not change what the minimizer wrote",
                       "conformance/regressions/Combine/<case id>.json", "Never run it in the foreground"):
            self.assertIn(phrase, minimize["prompt"])
        self.assertIsNone(steps_of(minimize["prompt"]))
        self.assertNotIn("harness/oracle-request", minimize["prompt"])
        # The real minimizer takes the command line: it gets as far as the first diff file, which is not there.
        with tempfile.TemporaryDirectory() as empty:
            proc = subprocess.run(["bash", "-c", os.path.join(ROOT, command)], cwd=empty, env=dict(GIT_ENV, PYTHONDONTWRITEBYTECODE="1"), text=True, capture_output=True, timeout=60)
            self.assertEqual(proc.returncode, 2, proc.stderr)
            self.assertIn("the diff file %s cannot be examined" % DIFF_FILES[0], proc.stderr)
            self.assertEqual(os.listdir(empty), [])

    def test_only_the_exit_status_of_the_minimizer_decides_whether_there_are_cases(self):
        found = FUZZ_FOUND[:1]
        waiting = self.assert_stops(found + [["minimize ", dict(MINIMIZED, exitStatus=6, printedResult=False, regressionCases=[], uncommitted=-1)]],
                                    "waiting-for-oracle", "minimize", ["fuzz", "minimize"])
        self.assertEqual(waiting["diffs"], 3)
        for status in (1, 2, 4, -1, 137):
            with self.subTest(status=status):
                result = self.assert_stops(found + [["minimize ", dict(MINIMIZED, exitStatus=status, detail="DETAIL")]], "fuzz-failed", "minimize", ["fuzz", "minimize"])
                self.assertEqual((result["exitStatus"], result["detail"]), (status, "DETAIL"))
                self.assertIn("fuzz/minimize/minimize exited with status %d" % status, result["reason"])
        result = self.assert_stops(found + [["minimize ", None]], "lost", "minimize", ["fuzz", "minimize"])
        self.assertIn("gave no answer", result["reason"])

    def test_a_report_of_the_minimizer_that_cannot_be_used_is_lost(self):
        outside = ["conformance/regressions/Foundation/s17.json", "conformance/regressions/Combine/sub/s17.json", "conformance/regressions/Combine/../s17.json",
                   "conformance/regressions/Combine/.s17.json", "conformance/regressions/Combine/s17.txt", "/conformance/regressions/Combine/s17.json",
                   "conformance/regressions/Combine/s17.json\n", "conformance/regressions/CombineX/s17.json", "Sources/Combine/s17.json"]
        answers = [dict(MINIMIZED, printedResult=False), dict(MINIMIZED, regressionCases=CASE_FILES[:2]), dict(MINIMIZED, notDiffering=["s1"]),
                   dict(MINIMIZED, regressionCases=CASE_FILES[:2] + CASE_FILES[:1]), dict(MINIMIZED, regressionCases=[], notDiffering=["s17"])]
        answers += [dict(MINIMIZED, regressionCases=CASE_FILES[1:] + [path]) for path in outside]
        for answer in answers:
            with self.subTest(answer=answer):
                result = self.assert_stops(FUZZ_FOUND[:1] + [["minimize ", answer]], "lost", "minimize", ["fuzz", "minimize"])
                self.assertIn("contradicts itself or the run: it must name 3 cases in all", result["reason"])

    def test_regression_cases_that_are_not_committed_stop_the_run_before_any_fix(self):
        for count in (1, 3, -1):
            with self.subTest(uncommitted=count):
                result = self.assert_stops(FUZZ_FOUND[:1] + [["minimize ", dict(MINIMIZED, uncommitted=count)]], "lost", "minimize", ["fuzz", "minimize"])
                self.assertIn("git status over conformance/regressions/Combine was relayed as %d" % count, result["reason"])
        # Files an earlier run committed and this one found unchanged are no obstacle.
        result, _, nested = self.fuzz(FUZZ_FOUND[:1] + [["minimize ", dict(MINIMIZED, committed=False)]] + FUZZ_FOUND[2:] + [["workflow burndown", "merged"], ["merge ", MERGED]])
        self.assertEqual((result["status"], len(nested)), ("merged", 1))

    def test_cases_that_no_longer_differ_are_not_grouped_and_one_that_does_is(self):
        gone = dict(MINIMIZED, regressionCases=[], notDiffering=["s17", "s234", "s5000"], committed=False)
        result = self.assert_stops(FUZZ_FOUND[:1] + [["minimize ", gone]], "not-reproduced", None, ["fuzz", "minimize"])
        self.assertEqual((result["notDiffering"], result["diffs"]), (["s17", "s234", "s5000"], 3))
        some = dict(MINIMIZED, regressionCases=CASE_FILES[:2], notDiffering=["s5000"])
        result, calls, nested = self.fuzz(FUZZ_FOUND[:1] + [["minimize ", some], ["group ", {"groups": FUZZ_GROUPS[:1]}], ["workflow burndown", "merged"],
                                           ["regressions ", dict(CASES_PASS, passed=2, total=2)], ["merge ", MERGED]])
        self.assertEqual((result["status"], result["regressionCases"], result["notDiffering"]), ("merged", CASE_FILES[:2], ["s5000"]))
        self.assertIn(json.dumps(CASE_FILES[:2], separators=(",", ":")), self.one(calls, "group ")["prompt"])
        self.assertEqual([g["probes"] for g in nested[0]["args"]["groups"]], [CASE_FILES[:2]])

    # The arguments

    def test_arguments_that_cannot_be_part_of_a_command_start_nothing(self):
        bad = [{"module": "Combine; true"}, {"module": ""}, {"module": "../x"}, {"module": 3}, {"seedStart": -1}, {"seedStart": "0"}, {"seedEnd": 1.5}, {"seedStart": 10000},
               {"seedEnd": None}, {"id": "a b"}, {"id": "$(x)"}, {"id": ""}, {"shardDir": "/a b"}, {"shardDir": "/a'b"}]
        for change in bad:
            with self.subTest(change=change):
                proc = subprocess.run([self.node, self.runner, os.path.join(WORKFLOWS, "fuzz-loop.js"), json.dumps(dict(FUZZ_ARGS, **change)), "[]"],
                                      text=True, capture_output=True, timeout=60)
                self.assertNotEqual(proc.returncode, 0)
                self.assertIn("fuzz-loop cannot use its arguments", proc.stderr)
        result, _, _ = self.fuzz([["fuzz ", dict(FUZZ_CLEAN, cases=1)]], dict(FUZZ_ARGS, seedStart=7, seedEnd=7))
        self.assertEqual(result["status"], "clean")

    def test_the_usage_text_says_what_the_supervisor_does_with_each_result(self):
        with open(os.path.join(WORKFLOWS, "fuzz-loop.js")) as f:
            usage = [line for line in f.read().splitlines() if line.startswith("  whenToUse: ")][0]
        for phrase in ("args: {milestone, shardDir, id, module, seedStart, seedEnd, critical, reviewers}", "burndown units <id>-<slug>",
                       "each judged by the gate of the <Module>/<Area> its cases belong to", "submitted only once every group has merged",
                       "groups-unmerged (at least one group did not merge, so the unit was not submitted and its commits stay in the shard",
                       "and tools/conform, run in the shard after those merges, has printed that every regression case of the module passes",
                       "cases-differ (every group merged and the cases listed in failing still differ in the shard", "it counts as a failure of the item",
                       "cases-unmerged (no case differs in the shard, and the commits listed in commits", "running the workflow again does not clear it",
                       "harness/merge-request --item <id> --reviewers 1, as harness/CYCLE.md step 7 does for a refused unit",
                       "or tools/conform gave no verdict on the regression cases",
                       "queue a generator-exclusion task", "waiting-for-oracle (the run or the minimizer exited with status 6",
                       "fuzz-failed (the run or the minimizer, named by stage, exited with a status that is no verdict", "not-reproduced (", "clean (no case differs"):
            self.assertIn(phrase, usage)


FABLE, OPUS = "claude-fable-5-2", "claude-opus-5-5"
# PROMPT.md §4.4.1 as PROMPT_AMENDMENTS items 8, 27, 29 (b), 34, 35 (a), and 36 read it: the model of
# every agent type. Review, adjudication, the spec author, and the planner are on Fable 5.2; every other
# role runs on Opus 5.5, critical or not.
MODEL_OF = {
    "nashi-spec-author": FABLE, "nashi-probe-author": OPUS, "nashi-reviewer": FABLE, "nashi-adjudicator": FABLE, "nashi-rule-amend": OPUS,
    "nashi-planner": FABLE,
    "nashi-implementer": OPUS, "nashi-implementer-critical": OPUS, "nashi-fixer": OPUS, "nashi-fixer-critical": OPUS,
    "nashi-helper": OPUS, "nashi-helper-critical": OPUS,
}
# The roles on Fable 5.2: review and adjudication (PROMPT_AMENDMENTS item 34), the spec author (item 36),
# and the planner, added there (item 35 (a)).
ON_FABLE = {"nashi-reviewer", "nashi-adjudicator", "nashi-spec-author", "nashi-planner"}
# The planner: launched by the supervisor at a milestone completion, never by a workflow (item 35 (b)).
PLANNER = "nashi-planner"
# The workflows whose ROLES hold the helper of critical paths.
WITH_CRITICAL_HELPER = ["area-loop", "burndown", "compile-fix", "fuzz-loop", "rule-amend", "task-loop"]
# The cycle in which the helper's row changed (item 29 (b) merged), and the role.
CHANGED_IN = 43
CHANGED = "nashi-helper-critical"
# PROMPT_AMENDMENTS item 34: the rows it changed from Fable 5.2 to Opus 5.5, and the cycles that accept
# either model (launched in cycle 54, with leave to be the first launch of cycle 55); the supervisor
# changes from the cycle after the merge.
CHANGED_34 = ["nashi-fixer-critical", "nashi-implementer-critical", "nashi-rule-amend", "nashi-spec-author"]
FIRST_34, LAST_34 = 54, 55
SUPERVISOR_34 = 55
# PROMPT_AMENDMENTS item 36: the spec author back from Opus 5.5 to Fable 5.2; the cycles that accept
# either model (launched in cycle 59; spec-author runs in flight at its merge finish as launched).
CHANGED_36 = "nashi-spec-author"
FIRST_36, LAST_36 = 59, 60
USAGE_LOG = os.path.join(ROOT, "tools", "usage-log")


def accepted_in(role, cycle):
    """The models a record of that cycle may show for the role, written out from items 29 (b), 34
    and 36 apart from the tool: the table before item 34 (the supervisor and the -critical implementer and
    fixer, the spec author, and rule-amend on Fable), its changed rows by their cycles, the
    helper of critical paths by the cycle of item 29 (b), and the spec author back on Fable by the
    cycles of item 36."""
    if role == CHANGED_36 and cycle >= FIRST_36:
        return {OPUS, FABLE} if cycle <= LAST_36 else {FABLE}
    if role == CHANGED:
        return {FABLE} if cycle < CHANGED_IN else {FABLE, OPUS} if cycle == CHANGED_IN else {OPUS}
    if role in CHANGED_34:
        return {FABLE} if cycle < FIRST_34 else {FABLE, OPUS} if cycle <= LAST_34 else {OPUS}
    if role == "supervisor":
        return {FABLE} if cycle < SUPERVISOR_34 else {FABLE, OPUS} if cycle == SUPERVISOR_34 else {OPUS}
    return {MODEL_OF[role]}


def load_usage_log():
    """tools/usage-log as a module, without leaving bytecode beside it."""
    loader = importlib.machinery.SourceFileLoader("nashi_usage_log", USAGE_LOG)
    module = importlib.util.module_from_spec(importlib.util.spec_from_loader(loader.name, loader))
    before = sys.dont_write_bytecode
    sys.dont_write_bytecode = True
    try:
        loader.exec_module(module)
    finally:
        sys.dont_write_bytecode = before
    return module


class HelperModelTest(NodeTest):
    """PROMPT_AMENDMENTS items 29 (b) and 34: the helper of critical paths, and every other role but
    review and adjudication, runs on Opus 5.5 in its agent definition and in every workflow that
    launches it; review and adjudication stay on Fable 5.2."""

    def roles_of(self, name):
        """The ROLES of a workflow as {key: (model, agent type)}, read from the constants the script itself declares."""
        with open(os.path.join(WORKFLOWS, name + ".js")) as f:
            source = f.read()
        constants = dict(re.findall(r"^const (FABLE|OPUS) = '([^']+)'$", source, re.M))
        block = re.search(r"^const ROLES = \{\n(.*?)^\}$", source, re.M | re.S)
        self.assertIsNotNone(block, name)
        lines = block.group(1).splitlines()
        roles = {}
        for line in lines:
            entry = re.fullmatch(r"  (\w+): \{ model: (FABLE|OPUS), agentType: '([^']+)' \},", line)
            self.assertIsNotNone(entry, "%s: a line of ROLES that is not a role: %r" % (name, line))
            self.assertNotIn(entry.group(1), roles, name)
            roles[entry.group(1)] = (constants[entry.group(2)], entry.group(3))
        # No agent is launched with a model written anywhere but in ROLES.
        self.assertEqual(len(re.findall(r"\bmodel:", source)), len(roles), name)
        return roles

    def test_the_agent_definitions_name_the_model_of_the_table(self):
        agents = os.path.join(ROOT, ".claude", "agents")
        self.assertEqual(sorted(os.listdir(agents)), sorted(name + ".md" for name in MODEL_OF))
        for name, model in sorted(MODEL_OF.items()):
            with open(os.path.join(agents, name + ".md")) as f:
                front = f.read().split("---\n")[1].splitlines()
            self.assertEqual([line for line in front if line.startswith("model:")], ["model: " + model], name)
            self.assertIn("name: " + name, front)

    def test_every_workflow_gives_each_role_the_model_of_the_table(self):
        names = sorted(name[:-len(".js")] for name in os.listdir(WORKFLOWS))
        with_helper = []
        for name in names:
            roles = self.roles_of(name)
            self.assertTrue(roles, name)
            for key, (model, agent_type) in sorted(roles.items()):
                self.assertEqual(model, MODEL_OF[agent_type], "%s: %s" % (name, key))
            if "helperCritical" in roles:
                with_helper.append(name)
                self.assertEqual(roles["helperCritical"], (OPUS, CHANGED), name)
            self.assertEqual([key for key, (_, agent_type) in roles.items() if agent_type == CHANGED],
                             ["helperCritical"] if "helperCritical" in roles else [], name)
        self.assertEqual(with_helper, WITH_CRITICAL_HELPER)

    def test_the_table_itself(self):
        """Items 34, 35 (a), and 36 in the table the other tests read: only review, adjudication, the
        spec author, and the planner are on Fable."""
        self.assertEqual({role for role, model in MODEL_OF.items() if model == FABLE}, ON_FABLE)
        self.assertEqual({role for role, model in MODEL_OF.items() if model != OPUS}, ON_FABLE)

    def test_the_helper_of_a_critical_unit_is_launched_on_opus(self):
        """Each workflow run on a critical unit: the helpers it launches are those of critical paths, on
        Opus, the reviewers and adjudicators beside them are on Fable, and every other agent, the
        implementer and the fixer of critical paths among them, is on Opus (item 34)."""
        self.assertEqual(sorted(CASES), WITH_CRITICAL_HELPER)
        for name in WITH_CRITICAL_HELPER:
            with self.subTest(workflow=name):
                args, answers, _ = CASES[name]
                args = json.loads(json.dumps(args))
                for unit in args.get("items", []) + args.get("groups", []) + ([args] if "id" in args else []):
                    unit["critical"] = True
                _, calls = self.workflow(name, args, answers + [["merge ", MERGED], ["revert ", REVERTED]] + HAS_DIFF)
                helpers = [c for c in calls if c["agentType"].startswith("nashi-helper")]
                self.assertTrue(helpers, name)
                self.assertEqual({(c["agentType"], c["model"]) for c in helpers}, {(CHANGED, OPUS)}, name)
                self.assertTrue(any(c["label"].startswith("merge ") for c in helpers), name)
                others = [c for c in calls if not c["agentType"].startswith("nashi-helper")]
                self.assertTrue(others, name)
                for call in calls:
                    self.assertEqual(call["model"], MODEL_OF[call["agentType"]], "%s: %s" % (name, call["label"]))
                for call in others:
                    self.assertEqual(call["model"], FABLE if call["agentType"] in ON_FABLE else OPUS, "%s: %s" % (name, call["label"]))
                roles = self.roles_of(name)
                self.assertEqual(any(c["agentType"] == "nashi-reviewer" and c["model"] == FABLE for c in calls), "reviewer" in roles, name)
                for plain, critical in (("implementer", "implementerCritical"), ("fixer", "fixerCritical")):
                    if critical not in roles:
                        continue
                    # The -critical roles stay roles of their own: a critical unit launches them, never the ordinary ones.
                    self.assertNotIn(roles[plain][1], {c["agentType"] for c in calls}, name)
                    if plain == "implementer":
                        self.assertIn((roles[critical][1], OPUS), {(c["agentType"], c["model"]) for c in calls}, name)

    def test_the_table_of_usage_log_is_the_same_table(self):
        usage_log = load_usage_log()
        self.assertEqual(usage_log.ROLE_MODEL, dict(MODEL_OF, supervisor=OPUS))
        expected = dict({CHANGED: ((CHANGED_IN, CHANGED_IN, FABLE),), "supervisor": ((SUPERVISOR_34, SUPERVISOR_34, FABLE),)},
                        **{role: ((FIRST_34, LAST_34, FABLE),) for role in CHANGED_34})
        expected[CHANGED_36] += ((FIRST_36, LAST_36, OPUS),)
        self.assertEqual(usage_log.ROLE_MODEL_BEFORE, expected)

    def test_the_changes_of_each_row_follow_one_another(self):
        """Each changed row of tools/usage-log is a run of changes, oldest first, that do not overlap,
        each of which moves the row to the other model: the model before the next change, or the row of
        ROLE_MODEL after the last one, differs from the model before it."""
        usage_log = load_usage_log()
        for role, changes in sorted(usage_log.ROLE_MODEL_BEFORE.items()):
            with self.subTest(role=role):
                self.assertIn(role, usage_log.ROLE_MODEL)
                self.assertIsInstance(changes, tuple)
                self.assertTrue(changes)
                afters = [change[2] for change in changes[1:]] + [usage_log.ROLE_MODEL[role]]
                for (first, last, before), after in zip(changes, afters):
                    self.assertLessEqual(first, last)
                    self.assertIn(before, (FABLE, OPUS))
                    self.assertNotEqual(before, after)
                for earlier, later in zip(changes, changes[1:]):
                    self.assertLess(earlier[1], later[0])

    def test_the_supervisor_session_is_launched_on_opus(self):
        """harness/supervisor launches each cycle's session with --model on Opus 5.5 (item 34 (b))."""
        with open(os.path.join(ROOT, "harness", "supervisor")) as f:
            source = f.read()
        self.assertEqual(re.findall(r"^MODEL=(.*)$", source, re.M), [OPUS])
        launches = re.findall(r"(?<=\s)claude\s[^\n]*", source)
        self.assertEqual(len(launches), 2, launches)
        for launch in launches:
            self.assertIn('--model "$MODEL"' if launch.startswith("claude -p") else "--model $MODEL", launch)
        self.assertNotIn(FABLE, source)

    def test_the_supervisor_loop_starts_again_from_a_changed_script_before_each_cycle(self):
        """A running loop does not keep launching on the model it started with (item 34 (b)): before
        each cycle it compares harness/supervisor with the file it started from and execs the new one."""
        with open(os.path.join(ROOT, "harness", "supervisor")) as f:
            source = f.read()
        loop = source[source.index("\nwhile true; do"):]
        check = loop.index('!= "$self_sum" ]')
        self.assertIn("self_sum=$(sha256sum harness/supervisor", source[:source.index("\nwhile true; do")])
        self.assertLess(check, loop.index("exec harness/supervisor"))
        self.assertLess(loop.index("exec harness/supervisor"), loop.index('echo "$n" > "$NASHI_STATE/cycle"'))
        self.assertLess(loop.index("exec 9>&-"), loop.index("exec harness/supervisor"))


class UsageLogCase(unittest.TestCase):
    """Runs a copy of tools/usage-log --verify over a harness/usage.jsonl of each test's own."""

    def setUp(self):
        tmp = tempfile.TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        self.root = tmp.name
        os.makedirs(os.path.join(self.root, "tools"))
        os.makedirs(os.path.join(self.root, "harness"))
        self.tool = shutil.copy(USAGE_LOG, os.path.join(self.root, "tools", "usage-log"))
        self.log = os.path.join(self.root, "harness", "usage.jsonl")

    def verify_text(self, text):
        """Returns (the exit status, the lines printed) of --verify over a log with this text."""
        with open(self.log, "w") as f:
            f.write(text)
        proc = subprocess.run([sys.executable, "-B", self.tool, "--verify"], text=True, capture_output=True, timeout=60)
        self.assertEqual(proc.stderr, "")
        with open(self.log) as f:
            self.assertEqual(f.read(), text, "--verify rewrote the log")
        return proc.returncode, proc.stdout.splitlines()

    def verify(self, *records):
        return self.verify_text("".join(json.dumps(record) + "\n" for record in records))

    def record(self, cycle, roles, **more):
        return dict({"cycle": cycle, "complete": True, "roles": roles, "tokens": {}}, **more)

    def assert_accepted(self, *records):
        self.assertEqual(self.verify(*records), (0, []))

    def assert_rejected(self, record, *lines):
        self.assertEqual(self.verify(record), (1, ["usage-log: " + line for line in lines]))


class UsageLogVerifyTest(UsageLogCase):
    """tools/usage-log --verify (PROMPT.md §4.4.1) after PROMPT_AMENDMENTS item 29 (b): the helper of
    critical paths is checked by the cycle of the record (Fable 5.2 before the cycle of the merge,
    either model in it, Opus 5.5 after it), and every other mismatch fails as before."""

    def test_before_the_cycle_of_the_merge_the_helper_is_checked_by_the_old_row(self):
        for cycle in (0, 2, CHANGED_IN - 1):
            with self.subTest(cycle=cycle):
                self.assert_accepted(self.record(cycle, {CHANGED: [FABLE]}))
                wrong = "cycle %d: role %s ran on %s; §4.4.1 fixes it to %s in that cycle" % (cycle, CHANGED, OPUS, FABLE)
                self.assert_rejected(self.record(cycle, {CHANGED: [OPUS]}), wrong)
                self.assert_rejected(self.record(cycle, {CHANGED: [FABLE, OPUS]}), wrong)

    def test_the_cycle_of_the_merge_accepts_either_model(self):
        for models in ([FABLE], [OPUS], [FABLE, OPUS], [OPUS, FABLE]):
            with self.subTest(models=models):
                self.assert_accepted(self.record(CHANGED_IN, {CHANGED: models}))

    def test_after_the_cycle_of_the_merge_the_helper_is_checked_by_the_new_row(self):
        for cycle in (CHANGED_IN + 1, CHANGED_IN + 2, 1000):
            with self.subTest(cycle=cycle):
                self.assert_accepted(self.record(cycle, {CHANGED: [OPUS]}))
                wrong = "cycle %d: role %s ran on %s; §4.4.1 fixes it to %s in that cycle" % (cycle, CHANGED, FABLE, OPUS)
                self.assert_rejected(self.record(cycle, {CHANGED: [FABLE]}), wrong)
                self.assert_rejected(self.record(cycle, {CHANGED: [OPUS, FABLE]}), wrong)

    def test_no_other_role_is_accepted_on_the_other_model_in_any_cycle(self):
        for cycle in (CHANGED_IN - 1, CHANGED_IN, CHANGED_IN + 1):
            others = {role: next(iter(accepted_in(role, cycle))) for role in list(MODEL_OF) + ["supervisor"] if role != CHANGED}
            self.assertEqual(len(others), 12)
            self.assert_accepted(self.record(cycle, {role: [model] for role, model in others.items()}))
            for role, model in sorted(others.items()):
                with self.subTest(cycle=cycle, role=role):
                    other = OPUS if model == FABLE else FABLE
                    wrong = "cycle %d: role %s ran on %s; §4.4.1 fixes it to %s in that cycle" % (cycle, role, other, model)
                    self.assert_rejected(self.record(cycle, {role: [other]}), wrong)
                    self.assert_rejected(self.record(cycle, {role: [model, other]}), wrong)

    def test_a_third_model_fails_for_every_role_in_every_cycle(self):
        third = "claude-sonnet-9"
        for cycle in (CHANGED_IN - 1, CHANGED_IN, CHANGED_IN + 1):
            for role in (CHANGED, "nashi-helper", "nashi-reviewer", "supervisor", "unknown-subagent"):
                with self.subTest(cycle=cycle, role=role):
                    self.assert_rejected(self.record(cycle, {role: [third]}),
                                         "cycle %d: role %s ran on %s, which is not one of the two permitted models" % (cycle, role, third))

    def test_a_record_whose_cycle_is_no_whole_number_fails_for_the_helper(self):
        for text, shown in (('"43"', "'43'"), ("43.0", "43.0"), ("true", "True"), ("null", "None"), ("[43]", "[43]")):
            for model in (FABLE, OPUS):
                with self.subTest(cycle=text, model=model):
                    line = '{"cycle": %s, "roles": {"%s": ["%s"]}}\n' % (text, CHANGED, model)
                    self.assertEqual(self.verify_text(line), (1, [
                        "usage-log: cycle %s: role %s is fixed to a model by the cycle, and the record's cycle is not a whole number" % (shown, CHANGED)]))
        for model in (FABLE, OPUS):
            with self.subTest(cycle="missing", model=model):
                self.assertEqual(self.verify_text('{"roles": {"%s": ["%s"]}}\n' % (CHANGED, model)), (1, [
                    "usage-log: cycle None: role %s is fixed to a model by the cycle, and the record's cycle is not a whole number" % CHANGED]))

    def test_one_wrong_record_among_right_ones_fails_and_is_the_one_named(self):
        right = [self.record(CHANGED_IN - 1, {CHANGED: [FABLE], "nashi-helper": [OPUS]}), self.record(CHANGED_IN, {CHANGED: [FABLE, OPUS]}),
                 self.record(CHANGED_IN + 1, {CHANGED: [OPUS], "nashi-reviewer": [FABLE]})]
        self.assert_accepted(*right)
        wrong = self.record(CHANGED_IN + 2, {CHANGED: [FABLE], "nashi-helper": [FABLE]})
        self.assertEqual(self.verify(*(right + [wrong])), (1, [
            "usage-log: cycle %d: role %s ran on %s; §4.4.1 fixes it to %s in that cycle" % (CHANGED_IN + 2, CHANGED, FABLE, OPUS),
            "usage-log: cycle %d: role nashi-helper ran on %s; §4.4.1 fixes it to %s in that cycle" % (CHANGED_IN + 2, FABLE, OPUS)]))

    def test_only_a_discarded_record_is_let_through(self):
        wrong = self.record(CHANGED_IN + 1, {CHANGED: [FABLE]})
        self.assertEqual(self.verify(wrong)[0], 1)
        self.assert_accepted(dict(wrong, output_discarded="ADR-0099"))
        self.assertEqual(self.verify(dict(wrong, output_discarded=""))[0], 1)

    def test_the_lines_already_in_the_log_pass_as_they_are(self):
        """The log of the repository holds the helper on Fable 5.2 in the cycles before the merge; it is
        verified byte for byte as it is, and the same lines one cycle after the merge would fail."""
        with open(os.path.join(ROOT, "harness", "usage.jsonl")) as f:
            text = f.read()
        records = [json.loads(line) for line in text.splitlines()]
        old = [r for r in records if r["cycle"] < CHANGED_IN and r.get("roles", {}).get(CHANGED) == [FABLE] and not r.get("output_discarded")]
        self.assertTrue(old)
        self.assertEqual(self.verify_text(text), (0, []))
        status, lines = self.verify(*[dict(r, cycle=CHANGED_IN + 1) for r in old])
        self.assertEqual((status, len(lines)), (1, len(old)))
        proc = subprocess.run([sys.executable, "-B", USAGE_LOG, "--verify"], text=True, capture_output=True, timeout=60)
        self.assertEqual((proc.returncode, proc.stdout, proc.stderr), (0, "", ""))


class RolesOnOpusVerifyTest(UsageLogCase):
    """tools/usage-log --verify after PROMPT_AMENDMENTS item 34: the spec author, rule-amend, and the
    implementer and fixer of critical paths are on Fable 5.2 before cycle 54, on either model in
    cycles 54 and 55, and on Opus 5.5 after them; the supervisor is on Fable 5.2 through cycle 54,
    on either in cycle 55, and on Opus 5.5 after it; review and adjudication stay on Fable 5.2.
    From item 36 the spec author is on either model in cycles 59 and 60 and on Fable 5.2 after them."""
    CYCLES = (0, CHANGED_IN - 1, CHANGED_IN, CHANGED_IN + 1, FIRST_34 - 1, FIRST_34, LAST_34, LAST_34 + 1, LAST_34 + 2,
              FIRST_36 - 1, FIRST_36, LAST_36, LAST_36 + 1, LAST_36 + 2, 1000)
    ROLES = sorted(list(MODEL_OF) + ["supervisor"])

    def wrong(self, cycle, role, model, fixed):
        return "cycle %d: role %s ran on %s; §4.4.1 fixes it to %s in that cycle" % (cycle, role, model, fixed)

    def test_every_role_in_every_cycle_is_checked_by_the_table_of_its_cycle(self):
        self.assertEqual(len(self.ROLES), 13)
        for cycle in self.CYCLES:
            self.assert_accepted(self.record(cycle, {role: sorted(accepted_in(role, cycle)) for role in self.ROLES}))
            for role in self.ROLES:
                accepted = accepted_in(role, cycle)
                for model in (FABLE, OPUS):
                    with self.subTest(cycle=cycle, role=role, model=model):
                        if model in accepted:
                            self.assert_accepted(self.record(cycle, {role: [model]}))
                        else:
                            self.assert_rejected(self.record(cycle, {role: [model]}), self.wrong(cycle, role, model, next(iter(accepted))))
                            self.assert_rejected(self.record(cycle, {role: [OPUS, FABLE]}), self.wrong(cycle, role, model, next(iter(accepted))))

    def test_the_rows_item_34_changed(self):
        for role in CHANGED_34:
            with self.subTest(role=role):
                self.assert_rejected(self.record(FIRST_34 - 1, {role: [OPUS]}), self.wrong(FIRST_34 - 1, role, OPUS, FABLE))
                self.assert_accepted(self.record(FIRST_34, {role: [FABLE, OPUS]}), self.record(LAST_34, {role: [OPUS, FABLE]}))
                self.assert_rejected(self.record(LAST_34 + 1, {role: [FABLE]}), self.wrong(LAST_34 + 1, role, FABLE, OPUS))
                self.assert_accepted(self.record(LAST_34 + 1, {role: [OPUS]}))
        self.assert_accepted(self.record(FIRST_34, {"supervisor": [FABLE]}))
        self.assert_rejected(self.record(FIRST_34, {"supervisor": [OPUS]}), self.wrong(FIRST_34, "supervisor", OPUS, FABLE))
        self.assert_accepted(self.record(SUPERVISOR_34, {"supervisor": [FABLE, OPUS]}))
        self.assert_rejected(self.record(SUPERVISOR_34 + 1, {"supervisor": [FABLE]}), self.wrong(SUPERVISOR_34 + 1, "supervisor", FABLE, OPUS))
        self.assert_accepted(self.record(SUPERVISOR_34 + 1, {"supervisor": [OPUS]}))
        for role in sorted(ON_FABLE - {CHANGED_36}):
            for cycle in self.CYCLES:
                with self.subTest(role=role, cycle=cycle):
                    self.assert_rejected(self.record(cycle, {role: [OPUS]}), self.wrong(cycle, role, OPUS, FABLE))
        for role in ("nashi-implementer", "nashi-fixer", "nashi-helper", "nashi-probe-author"):
            for cycle in self.CYCLES:
                with self.subTest(role=role, cycle=cycle):
                    self.assert_rejected(self.record(cycle, {role: [FABLE]}), self.wrong(cycle, role, FABLE, OPUS))

    def test_a_record_whose_cycle_is_no_whole_number_fails_for_every_changed_row(self):
        for role in CHANGED_34 + ["supervisor"]:
            for text, shown in (('"55"', "'55'"), ("55.0", "55.0"), ("true", "True"), ("null", "None")):
                with self.subTest(role=role, cycle=text):
                    self.assertEqual(self.verify_text('{"cycle": %s, "roles": {"%s": ["%s"]}}\n' % (text, role, OPUS)), (1, [
                        "usage-log: cycle %s: role %s is fixed to a model by the cycle, and the record's cycle is not a whole number" % (shown, role)]))

    def test_the_records_of_cycles_50_to_53_pass_and_would_fail_after_the_change(self):
        with open(os.path.join(ROOT, "harness", "usage.jsonl")) as f:
            text = f.read()
        self.assertEqual(self.verify_text(text), (0, []))
        old = [json.loads(line) for line in text.splitlines()]
        old = [r for r in old if 50 <= r["cycle"] <= 53]
        self.assertEqual(sorted(r["cycle"] for r in old), [50, 51, 52, 53])
        # Into the cycles between item 34 and item 36, where every row item 34 changed is on Opus alone.
        moved = [dict(r, cycle=LAST_34 + 1 + i % (FIRST_36 - LAST_34 - 1)) for i, r in enumerate(old)]
        self.assertTrue(all(LAST_34 < r["cycle"] < FIRST_36 for r in moved))
        expected = ["usage-log: " + self.wrong(r["cycle"], role, model, OPUS)
                    for r in moved for role, models in r["roles"].items() for model in models if model not in accepted_in(role, r["cycle"])]
        self.assertGreaterEqual(len(expected), 4 * 4)
        self.assertEqual(self.verify(*moved), (1, expected))


class SpecAuthorOnFableVerifyTest(UsageLogCase):
    """tools/usage-log --verify after PROMPT_AMENDMENTS item 36: the spec author, on Opus 5.5 since
    item 34, is on either model in cycles 59 and 60 and on Fable 5.2 after them, while its earlier
    cycles are checked as before and every other row keeps its model."""

    def wrong(self, cycle, role, model, fixed):
        return "cycle %d: role %s ran on %s; §4.4.1 fixes it to %s in that cycle" % (cycle, role, model, fixed)

    def test_the_spec_author_by_the_cycle_of_its_record(self):
        role = CHANGED_36
        for cycle, accepted in ((0, {FABLE}), (FIRST_34 - 1, {FABLE}), (FIRST_34, {FABLE, OPUS}), (LAST_34, {FABLE, OPUS}),
                                (LAST_34 + 1, {OPUS}), (FIRST_36 - 1, {OPUS}), (FIRST_36, {FABLE, OPUS}), (LAST_36, {FABLE, OPUS}),
                                (LAST_36 + 1, {FABLE}), (LAST_36 + 2, {FABLE}), (1000, {FABLE})):
            self.assertEqual(accepted_in(role, cycle), accepted)
            for model in (FABLE, OPUS):
                with self.subTest(cycle=cycle, model=model):
                    if model in accepted:
                        self.assert_accepted(self.record(cycle, {role: [model]}))
                    else:
                        fixed = (accepted - {model}).pop()
                        self.assert_rejected(self.record(cycle, {role: [model]}), self.wrong(cycle, role, model, fixed))
                        self.assert_rejected(self.record(cycle, {role: [fixed, model]}), self.wrong(cycle, role, model, fixed))
            if len(accepted) == 2:
                self.assert_accepted(self.record(cycle, {role: [OPUS, FABLE]}))

    def test_after_the_change_opus_fails_for_the_spec_author_and_fable_for_every_role_on_opus(self):
        cycle = LAST_36 + 1
        self.assert_rejected(self.record(cycle, {CHANGED_36: [OPUS]}), self.wrong(cycle, CHANGED_36, OPUS, FABLE))
        on_opus = sorted(role for role in list(MODEL_OF) + ["supervisor"] if accepted_in(role, cycle) == {OPUS})
        self.assertEqual(on_opus, ["nashi-fixer", "nashi-fixer-critical", "nashi-helper", "nashi-helper-critical", "nashi-implementer",
                                   "nashi-implementer-critical", "nashi-probe-author", "nashi-rule-amend", "supervisor"])
        for check in (FIRST_36, LAST_36, cycle):
            for role in on_opus:
                with self.subTest(cycle=check, role=role):
                    self.assert_rejected(self.record(check, {role: [FABLE]}), self.wrong(check, role, FABLE, OPUS))
            for role in ("nashi-reviewer", "nashi-adjudicator"):
                with self.subTest(cycle=check, role=role):
                    self.assert_rejected(self.record(check, {role: [OPUS]}), self.wrong(check, role, OPUS, FABLE))
            with self.subTest(cycle=check, role="third"):
                self.assert_rejected(self.record(check, {CHANGED_36: ["claude-sonnet-9"]}),
                                     "cycle %d: role %s ran on claude-sonnet-9, which is not one of the two permitted models" % (check, CHANGED_36))

    def test_a_record_of_the_change_whose_cycle_is_no_whole_number_fails(self):
        for text, shown in (('"59"', "'59'"), ("59.0", "59.0"), ("null", "None")):
            for model in (FABLE, OPUS):
                with self.subTest(cycle=text, model=model):
                    self.assertEqual(self.verify_text('{"cycle": %s, "roles": {"%s": ["%s"]}}\n' % (text, CHANGED_36, model)), (1, [
                        "usage-log: cycle %s: role %s is fixed to a model by the cycle, and the record's cycle is not a whole number" % (shown, CHANGED_36)]))

    def test_the_records_of_the_spec_author_on_opus_pass_and_would_fail_after_the_change(self):
        with open(os.path.join(ROOT, "harness", "usage.jsonl")) as f:
            text = f.read()
        self.assertEqual(self.verify_text(text), (0, []))
        records = [json.loads(line) for line in text.splitlines()]
        # Only the cycles between item 34 and item 36, where the spec author is on Opus alone; records
        # of the cycles of item 36 and later may show either model and are checked by the table above.
        on_opus = [r for r in records if isinstance(r.get("cycle"), int) and LAST_34 < r["cycle"] < FIRST_36
                   and (r.get("roles") or {}).get(CHANGED_36) == [OPUS] and not r.get("output_discarded")]
        self.assertTrue(on_opus)
        moved = [{"cycle": LAST_36 + 1 + i, "roles": {CHANGED_36: [OPUS]}} for i in range(len(on_opus))]
        self.assertEqual(self.verify(*moved), (1, ["usage-log: " + self.wrong(r["cycle"], CHANGED_36, OPUS, FABLE) for r in moved]))


class PlannerRoleTest(UsageLogCase):
    """PROMPT_AMENDMENTS item 35: the planner (nashi-planner) runs on Fable 5.2, writes only BACKLOG.md
    and DECISIONS.md, is launched by the supervisor at a milestone completion (harness/CYCLE.md step
    9), and is asked before a question of §2 or a rule-changing row of §3 goes to the human."""
    CYCLES = (0, CHANGED_IN, FIRST_34, LAST_34, LAST_34 + 1, 1000)

    def wrong(self, cycle, model):
        return "cycle %d: role %s ran on %s; §4.4.1 fixes it to %s in that cycle" % (cycle, PLANNER, model, FABLE)

    def test_the_definition_runs_on_fable_and_may_write(self):
        with open(os.path.join(ROOT, ".claude", "agents", PLANNER + ".md")) as f:
            _, front, body = f.read().split("---\n", 2)
        front = front.splitlines()
        self.assertEqual(front[0], "name: " + PLANNER)
        self.assertEqual([line for line in front if line.startswith("model:")], ["model: " + FABLE])
        disallowed = [line for line in front if line.startswith("disallowedTools:")]
        self.assertEqual(disallowed, ["disallowedTools: NotebookEdit"], "it writes its two files with Write and Edit")
        for phrase in ("You write only `BACKLOG.md` and `DECISIONS.md`", "`PROMPT.md` §9.1", "the three trial lines",
                       "it stays with `nashi-adjudicator`", "`NOTES_FOR_HUMAN.md`"):
            self.assertIn(phrase, " ".join(body.split()))

    def test_the_table_of_usage_log_holds_the_planner_on_fable_in_every_cycle(self):
        usage_log = load_usage_log()
        self.assertEqual(usage_log.ROLE_MODEL[PLANNER], FABLE)
        self.assertNotIn(PLANNER, usage_log.ROLE_MODEL_BEFORE, "a new row: no cycle ran the planner on another model")
        for cycle in self.CYCLES:
            with self.subTest(cycle=cycle):
                self.assertEqual(usage_log.accepted_models(PLANNER, cycle), (FABLE,))
                self.assert_accepted(self.record(cycle, {PLANNER: [FABLE]}))
                self.assert_rejected(self.record(cycle, {PLANNER: [OPUS]}), self.wrong(cycle, OPUS))
                self.assert_rejected(self.record(cycle, {PLANNER: [FABLE, OPUS]}), self.wrong(cycle, OPUS))
                self.assert_rejected(self.record(cycle, {PLANNER: ["claude-sonnet-9"]}),
                                     "cycle %d: role %s ran on claude-sonnet-9, which is not one of the two permitted models" % (cycle, PLANNER))
        # Without a cycle the row still holds: it does not depend on one.
        self.assertEqual(self.verify_text('{"roles": {"%s": ["%s"]}}\n' % (PLANNER, FABLE)), (0, []))
        self.assertEqual(self.verify_text('{"roles": {"%s": ["%s"]}}\n' % (PLANNER, OPUS)), (1, [
            "usage-log: cycle None: role %s ran on %s; §4.4.1 fixes it to %s in that cycle" % (PLANNER, OPUS, FABLE)]))

    def test_no_workflow_launches_the_planner(self):
        for name in sorted(os.listdir(WORKFLOWS)):
            with open(os.path.join(WORKFLOWS, name)) as f:
                self.assertNotIn(PLANNER, f.read(), name)

    def test_step_9_has_the_supervisor_launch_the_planner_and_record_what_it_wrote(self):
        with open(os.path.join(ROOT, "harness", "CYCLE.md")) as f:
            cycle = f.read()
        step = " ".join(re.search(r"(?ms)^9\. .*?(?=^10\. )", cycle).group(0).split())
        for phrase in ("launch the planner (`nashi-planner`, Fable 5.2)", "against PROMPT.md §9.1",
                       "in which case the milestone is not complete and nothing below is done",
                       "the three trial lines", "writes an ADR that explains the decomposition", "after the trial run",
                       "Record in `PROGRESS.md` what the planner wrote", "do not rewrite it",
                       "only by launching the planner again"):
            self.assertIn(phrase, step)
        # The supervisor no longer writes the completion record or decomposes the milestone itself.
        self.assertNotIn("write the completion record", step)
        self.assertNotIn("decompose the next milestone", step)

    def test_the_planner_is_asked_before_the_human_and_adjudication_stays(self):
        with open(os.path.join(ROOT, "harness", "CYCLE.md")) as f:
            cycle = f.read()
        head = " ".join(cycle[:cycle.index("\n1. ")].split())
        for phrase in ("PROMPT_AMENDMENTS item 35 (c), which amends item 34 (c)",
                       "a question of PROMPT.md §2, or a row of PROMPT.md §3 that would change a rule",
                       "never written to `NOTES_FOR_HUMAN.md` before the planner has been launched with it",
                       "only when the planner answers that it is the human's to decide or that it cannot settle it",
                       "Adjudication between two reviewers who disagree stays with `nashi-adjudicator`",
                       "the agent type `nashi-planner`, whose definition fixes it on Fable 5.2"):
            self.assertIn(phrase, head)
        self.assertNotIn("decide alone", cycle)

# ---- The way back from the review to the probe author in an implementing area (ADR-0049) ----
SOURCE = finding("Sources/Foundation/IndexSet.swift", "PROBLEM-IN-THE-IMPLEMENTATION")
TABLE = finding("Sources/Foundation/IndexSet.swift", "PROBLEM-OF-A-TABLE-OF-PROBE-INPUTS")
PROBE_REQUEST = {"file": "conformance/probes/Foundation/IndexSet/", "problem": "REQUEST-FOR-A-PUBLIC-PROBE", "needed": "NEEDED-OBSERVATION"}
HELD_REQUEST = {"file": "conformance/holdout/Foundation/IndexSet/held.swift", "problem": "REQUEST-ABOUT-A-HELD-PROBE"}
GOLDEN_REQUEST = {"file": "conformance/goldens/Foundation/IndexSet/shift_basic.json", "problem": "REQUEST-ABOUT-A-GOLDEN"}
OTHER_REQUEST = {"file": "harness/item", "problem": "POINT-OUTSIDE-THE-UNIT"}
# Points in probes and goldens that are not of the area: another area, an area whose name only starts
# the same, and a file below the area's goldens that is the golden of no probe.
ELSEWHERE = [{"file": "conformance/probes/Foundation/Other/x.swift", "problem": "POINT-IN-ANOTHER-AREA"},
             {"file": "conformance/holdout/Foundation/IndexSetAlgebra/y.swift", "problem": "POINT-IN-A-LONGER-NAME"},
             {"file": "conformance/goldens/Foundation/Other/x.json", "problem": "POINT-IN-ANOTHER-GOLDEN"},
             {"file": "conformance/goldens/Foundation/IndexSet/sub/x.json", "problem": "POINT-IN-NO-GOLDEN-OF-A-PROBE"}]
# What make conform HOLDOUT=1 FILTER=<area> runs, without make, whose exit status is 2 for every failure.
JUDGE_COMMAND = 'tools/conform --filter Foundation/IndexSet --holdout; echo "exit=$?"'
JUDGE_NAME = "tools/conform --filter Foundation/IndexSet --holdout"
RETURN_STAGE = ["probe-return%d " + AREA, "oracle-return%d " + AREA, "quarantine oracle-return%d " + AREA, "goldens return%d " + AREA,
                "commits before-again%d " + AREA, "impl-again%d " + AREA, "commits after-again%d " + AREA, "review1-again%d " + AREA]


def verdict(judge=0, out_of_scope=(), **changed):
    """What the fixer of an implementing area reports, with the exit status of its judge."""
    return dict({"fixed": 1, "declined": [], "secondReviewerNewDefects": 0, "outOfScope": list(out_of_scope), "judgeExitStatus": judge}, **changed)


def changed_probes(*names, **changed):
    """What the probe author reports after it changed these probes of the area."""
    return dict({"fixed": 4, "declined": [], "changedProbes": [AREA + "/" + name for name in names], "committed": True}, **changed)


def usage_entries():
    """The whenToUse text of area-loop and its entry of every result status, by the name of the status."""
    with open(os.path.join(WORKFLOWS, "area-loop.js")) as f:
        usage = [line for line in f.read().splitlines() if line.startswith("  whenToUse: ")][0]
    entries = re.search(r"Result statuses: (.*)\.',$", usage).group(1).split("; ")
    return usage, {re.match(r"[a-z-]+", entry).group(0): entry for entry in entries}


class ProbeReturnTest(NodeTest):
    """In an implementing area the findings that only a probe can answer go to the probe author, the
    changed probes to the oracle, the implementer runs again, the unit is reviewed again, and the fixer
    judges, at most twice in one run. A unit whose fixer relays a judge that judged and failed is not
    submitted (cycle 53, Foundation/NSError)."""

    def after_review(self, calls):
        labels = [c["label"] for c in calls]
        return labels[labels.index("review1 " + AREA) + 1:]

    def stage(self, n):
        return [label % n for label in RETURN_STAGE]

    def assert_not_submitted(self, calls):
        self.assertEqual([c["label"] for c in calls if "harness/merge-request" in c["prompt"]], [], "the merge queue was asked")
        self.assertEqual([c["label"] for c in calls if "harness/item revert" in c["prompt"]], [], "the unit was reverted")

    def assert_judge_failing(self, result, calls, returns):
        self.assertEqual(result["status"], "judge-failing", result)
        self.assertEqual((result["stage"], result["probeReturns"]), ("fix", returns), result)
        self.assertNotIn("reverted", result)
        self.assertIn("harness/merge-request could only send the unit back and was not run", result["reason"])
        self.assertIn("the commits of the unit stay in the shard", result["reason"])
        self.assert_not_submitted(calls)

    # Nothing for the probe author

    def test_a_review_without_a_point_for_the_probe_author_goes_to_the_fixer_and_the_gate_as_before(self):
        found = [SOURCE, API_DOCS, dict(PUBLIC_PROBE, mustFix=False), dict(MEMO, mustFix=False)]
        result, calls = self.plain([["review1 ", {"findings": found}], ["fix ", verdict(out_of_scope=[OTHER_REQUEST]), "Fix"]])
        self.assertEqual(self.after_review(calls), ["fix " + AREA, "merge " + AREA])
        self.assertEqual((result["status"], result["probeReturns"], result["probeDeclined"]), ("merged", 0, []))
        self.assertEqual(result["outOfScope"], [OTHER_REQUEST])
        self.assertEqual(result["findings"], found)
        fixer = self.one(calls, "fix ")
        # The fixer may not edit a probe, so a finding in one is not handed to it as its own to fix.
        self.assertNotIn("PROBLEM-IN-A-PUBLIC-PROBE", fixer["prompt"])
        for problem in ("PROBLEM-IN-THE-IMPLEMENTATION", "PROBLEM-IN-API-DOCS", "PROBLEM-IN-THE-MEMO"):
            self.assertIn(problem, fixer["prompt"])

    def test_a_must_fix_finding_in_the_memo_alone_is_the_fixer_s_and_uses_no_return(self):
        result, calls = self.plain([["review1 ", {"findings": [MEMO, SOURCE]}], ["fix ", verdict(), "Fix"]])
        self.assertEqual(self.after_review(calls), ["fix " + AREA, "merge " + AREA])
        self.assertEqual((result["status"], result["probeReturns"]), ("merged", 0))
        self.assertIn("PROBLEM-IN-THE-MEMO", self.one(calls, "fix ")["prompt"])

    def test_a_finding_in_a_probe_of_another_area_goes_to_the_fixer_and_to_no_probe_author(self):
        found = [finding(point["file"], point["problem"]) for point in ELSEWHERE[:2]]
        result, calls = self.plain([["review1 ", {"findings": found}], ["fix ", verdict(0, ELSEWHERE[:2]), "Fix"]])
        self.assertEqual(self.after_review(calls), ["fix " + AREA, "merge " + AREA])
        self.assertEqual((result["status"], result["probeReturns"], result["outOfScope"]), ("merged", 0, ELSEWHERE[:2]))
        for point in ELSEWHERE[:2]:
            self.assertIn(point["problem"], self.one(calls, "fix ")["prompt"])

    # The judge of the fixer

    def test_the_fixer_is_given_the_judge_with_its_exit_status_and_reports_it(self):
        _, calls = self.plain([])
        fixer = self.one(calls, "fix ")
        prompt = fixer["prompt"]
        self.assertIn("and run: %s. Set judgeExitStatus to the number after" % JUDGE_COMMAND, prompt)
        self.assertIn("a unit whose judge does not exit with status 0 is not submitted", prompt)
        self.assertIn("never through make", prompt)
        self.assertIn("judgeExitStatus", fixer["schema"]["required"])
        self.assertEqual(fixer["schema"]["properties"]["judgeExitStatus"]["type"], "integer")
        self.assertIn("conformance/probes/%s/ for a probe that is missing" % AREA, prompt)
        self.assertIn("you may not edit a probe", prompt)
        self.assertIn(fixer["agentType"], FIXERS)
        # The status is of the tree the fixer leaves: the fuzz cases and the commit come first.
        order = [prompt.index(text) for text in ("10,000 fuzz cases", "Commit. Then, after your last commit, run the judge", STEP_HEADS[0],
                                                 "and run: " + JUDGE_COMMAND, "which must be of the tree as you leave it")]
        self.assertEqual(order, sorted(order))
        # A judge that is cut off at the limit of a foreground command prints no exit line, so it runs detached.
        start, wait, show = steps_of(prompt)
        self.assertIn("; %s' > %s/.harness/long/judge-Foundation_IndexSet/out" % (JUDGE_COMMAND, SHARD), start)
        self.assertRegex(wait, r"^timeout 100 tail --pid=")

    def test_the_hooks_let_a_fixer_run_the_steps_of_its_judge(self):
        shard = os.path.join(ROOT, ".worktrees", "shard-9")
        for critical, role in ((False, "nashi-fixer"), (True, "nashi-fixer-critical")):
            item = dict({key: value for key, value in BASELINE_ITEM.items() if key != "baseline"}, critical=critical)
            answers = [["spec ", SPEC_DONE], ["probes ", PROBES_DONE], ["oracle ", ORACLE_DONE], ["merge ", MERGED]] + HAS_DIFF
            _, calls = self.workflow("area-loop", {"milestone": "M1", "shardDir": shard, "items": [item]}, answers)
            fixer = self.one(calls, "fix ")
            self.assertEqual(fixer["agentType"], role)
            for command in steps_of(fixer["prompt"]):
                allowed, why = hook_allows(command, role, shard)
                self.assertTrue(allowed, "%s: %s: %s" % (role, command, why))

    def test_the_steps_of_the_judge_relay_the_exit_status_of_the_comparator_itself(self):
        """Through make every failure is exit status 2: the steps run the comparator, whose 1 is a verdict."""
        for status in (0, 1, 3):
            with self.subTest(status=status):
                shard = os.path.join(self.tmp.name, "judge-%d" % status)
                os.makedirs(os.path.join(shard, "tools"))
                with open(os.path.join(shard, "tools", "conform"), "w") as f:
                    f.write('#!/bin/bash\necho "$*" > "%s/ran"\nexit %d\n' % (shard, status))
                os.chmod(os.path.join(shard, "tools", "conform"), 0o755)
                _, calls = self.plain([], shard=shard)
                start, wait, show = steps_of(self.one(calls, "fix ")["prompt"])
                env = dict(GIT_ENV, PYTHONDONTWRITEBYTECODE="1")
                run = lambda command: subprocess.run(["bash", "-c", command], cwd=self.tmp.name, env=env, text=True, capture_output=True, timeout=60)
                self.assertEqual(run(start).stdout, "start=ok\n")
                self.assertEqual(run(wait).stdout, "state=exited\n")
                self.assertEqual(run(show).stdout.splitlines()[-1], "exit=%d" % status)
                with open(os.path.join(shard, "ran")) as f:
                    self.assertEqual(f.read(), "--filter Foundation/IndexSet --holdout\n")

    def test_a_unit_whose_fixer_relays_a_judge_that_judged_and_failed_is_not_submitted_and_not_reverted(self):
        result, calls = self.plain([["review1 ", {"findings": [SOURCE]}], ["fix ", verdict(1, [OTHER_REQUEST]), "Fix"]])
        self.assertEqual(self.after_review(calls), ["fix " + AREA])
        self.assert_judge_failing(result, calls, 0)
        self.assertEqual((result["judgeExitStatus"], result["findings"], result["outOfScope"]), (1, [SOURCE], [OTHER_REQUEST]))
        self.assertIn("exit status 1 of %s," % JUDGE_NAME, result["reason"])
        result, calls = self.plain([["fix ", verdict(0), "Fix"]])
        self.assertEqual(result["status"], "merged")
        self.assertNotIn("judgeExitStatus", result)

    def test_a_judge_that_did_not_judge_is_lost_and_never_the_status_of_a_failed_judge(self):
        """Only 0 and 1 are the comparator's verdicts; anything else is the machinery (RULEBOOK R54)."""
        silent = verdict()
        del silent["judgeExitStatus"]
        cases = {"no exit line": verdict(-1), "the request failed": verdict(2), "the run failed": verdict(3), "killed": verdict(130), "not reported": silent,
                 "a string": verdict("1"), "a fraction": verdict(0.5), "null": verdict(None), "true": verdict(True)}
        for name, answer in cases.items():
            with self.subTest(judge=name):
                result, calls = self.plain([["review1 ", {"findings": [SOURCE]}], ["fix ", answer, "Fix"]])
                self.assertEqual((result["status"], result["stage"]), ("lost", "fix"), result)
                self.assertIn("it is not known whether the area passes with its holdout", result["reason"])
                self.assertIn("no exit status" if name == "not reported" else "exit status %s;" % json.dumps(answer["judgeExitStatus"]), result["reason"])
                self.assertNotIn("could only send the unit back", result["reason"])
                self.assertNotIn("judgeExitStatus", result)
                self.assertNotIn("reverted", result)
                self.assertEqual(self.after_review(calls), ["fix " + AREA])
                self.assert_not_submitted(calls)

    def test_a_failing_judge_is_not_a_judged_failure(self):
        """Only a sendback counts as a failure (PROMPT_AMENDMENTS item 17), and a sendback is reverted."""
        result, _ = self.plain([["fix ", verdict(1), "Fix"]])
        self.assertNotIn(result["status"], ("sendback", "merged", "lost", "refused"))
        usage, entries = usage_entries()
        self.assertEqual(usage.count("; judge-failing ("), 1)
        for phrase in ("an implementing area only", "Not judged, not a failure, and nothing is recorded", "the commits of the unit stay in the shard and are not reverted",
                       "harness/merge-request could only send the unit back and was not run", "judgeExitStatus", "probeReturns",
                       "judged the area and exited with status 1", "is lost at the stage fix and not this status"):
            self.assertIn(phrase, entries["judge-failing"])
        for phrase in ("go to the probe author", "the implementer runs once more on the new goldens, told nothing but that probes of the area changed",
                       "the reviewer reads the unit again", "at most twice in one run (every result from then on carries probeReturns",
                       "still open when one run has handed the unit back twice is listed in outOfScope and the gate judges the unit",
                       "a point of the fixer in a probe or a golden that is not of the area is listed there and goes to no probe author"):
            self.assertIn(phrase, usage)

    def test_the_usage_text_cites_the_cycle_procedure_only_for_a_status_that_procedure_names(self):
        """A status that is not a failure and not counted needs its procedure and its bound where the
        supervisor reads them: in harness/CYCLE.md step 7 when the entry cites it, in the entry otherwise."""
        with open(os.path.join(ROOT, "harness", "CYCLE.md")) as f:
            step = re.search(r"^7\. .*?(?=^8\. )", f.read(), re.M | re.S).group(0)
        usage, entries = usage_entries()
        citing = {name for name, entry in entries.items() if "harness/CYCLE.md" in entry}
        named = {name for name in entries if "`%s`" % name in step}
        self.assertLessEqual({"holdout-gap", "refused"}, citing)
        self.assertEqual(citing - named, set(), "the entry cites a procedure that harness/CYCLE.md step 7 does not hold")
        entry = entries["judge-failing"]
        for phrase in ("harness/merge-request is not run for the unit by hand", "The item is launched again in a later cycle, each run continuing from those commits",
                       "Bound: two such results in a row for one item are not followed by a third run", "docs/stuck/<id>.md", "NOTES_FOR_HUMAN.md",
                       "decided by PROMPT.md §3 with an ADR", "harness/item revert <id> is run in the shard"):
            self.assertIn(phrase, entry)
        # The reason of the result sends the supervisor nowhere the procedure is not written either.
        result, _ = self.plain([["fix ", verdict(1), "Fix"]])
        self.assertEqual("harness/CYCLE.md" in result["reason"], "judge-failing" in named)
        self.assertIn("after two such results in a row for one item it is not launched a third time", result["reason"])

    def test_a_run_on_what_a_judge_failing_run_left_continues_from_its_commits(self):
        """RULEBOOK R53: the unit's commits are in the shard, the authors and the implementer have
        nothing to add, and the run goes on to the review, the fixer, and the judge."""
        left = [["spec ", dict(SPEC_DONE, committed=False)], ["commits spec ", listed(EARLIER, NEW)], ["commits before ", listed(EARLIER, NEW)],
                ["impl ", NOT_COMMITTED], ["commits after ", listed(EARLIER, NEW)]]
        for judge in (1, 0):
            with self.subTest(judge=judge):
                result, calls = self.plain(left + [["review1 ", {"findings": [SOURCE]}], ["fix ", verdict(judge), "Fix"]])
                labels = [c["label"] for c in calls]
                self.assertEqual(labels[labels.index("commits before " + AREA):],
                                 ["commits before " + AREA, "impl " + AREA, "commits after " + AREA, "review1 " + AREA, "fix " + AREA] + (["merge " + AREA] if judge == 0 else []))
                self.assertEqual([c["label"] for c in calls if "harness/item revert" in c["prompt"]], [], "the earlier run's commits were reverted")
                if judge == 0:
                    self.assertEqual(result["status"], "merged")
                else:
                    self.assert_judge_failing(result, calls, 0)
                implementer = self.one(calls, "impl ")
                for told in ("judge-failing", "judgeExitStatus", "exit status", "PROBLEM", "--holdout", "HOLDOUT=1"):
                    self.assertNotIn(told, implementer["prompt"])

    # Findings of the review

    def test_must_fix_findings_in_probes_and_the_memo_go_to_the_probe_author_then_oracle_and_implementer(self):
        found = [PUBLIC_PROBE, HELD_PROBE, MISSING_PROBE, MEMO, SOURCE, API_DOCS]
        declined = [{"problem": "p", "why": "w"}]
        result, calls = self.plain([["review1 ", {"findings": found}],
                                    ["probe-return1 ", changed_probes("shift_basic", "held", fixed=3, declined=declined)],
                                    ["fix ", verdict(), "Fix"]])
        self.assertEqual(self.after_review(calls), self.stage(1) + ["fix " + AREA, "merge " + AREA])
        self.assertEqual((result["status"], result["probeReturns"], result["probeDeclined"]), ("merged", 1, declined))
        self.assertEqual(result["findings"], found)

        author = self.one(calls, "probe-return1 ")
        self.assertEqual((author["agentType"], author["model"], author["phase"]), ("nashi-probe-author", "claude-opus-5-5", "Fix"))
        for problem in ("PROBLEM-IN-A-PUBLIC-PROBE", "PROBLEM-IN-A-HOLDOUT-PROBE", "PROBLEM-OF-A-MISSING-PROBE", "PROBLEM-IN-THE-MEMO"):
            self.assertIn(problem, author["prompt"])
        for problem in ("PROBLEM-IN-THE-IMPLEMENTATION", "PROBLEM-IN-API-DOCS"):
            self.assertNotIn(problem, author["prompt"])
        for phrase in ("delete no probe", "Never edit, add, or delete a golden", "never so that the implementation passes it", "RULEBOOK R60",
                       "Do not read implementation bodies", "a finding in the memo like one in a probe"):
            self.assertIn(phrase, author["prompt"])

        oracle = self.one(calls, "oracle-return1 ")
        self.assertEqual(oracle["phase"], "Oracle")
        self.assertIn(json.dumps([AREA + "/shift_basic", AREA + "/held"], separators=(",", ":")), oracle["prompt"])
        self.assertIn(ORACLE_COMMAND, oracle["prompt"])

        fixer = self.one(calls, "fix ")
        for problem in ("PROBLEM-IN-THE-IMPLEMENTATION", "PROBLEM-IN-API-DOCS", "PROBLEM-IN-THE-MEMO"):
            self.assertIn(problem, fixer["prompt"])
        for problem in ("PROBLEM-IN-A-PUBLIC-PROBE", "PROBLEM-IN-A-HOLDOUT-PROBE", "PROBLEM-OF-A-MISSING-PROBE"):
            self.assertNotIn(problem, fixer["prompt"])
        self.assertIn("the probe author answered them", fixer["prompt"])

    def test_a_finding_of_less_weight_in_a_probe_of_the_area_goes_along_to_the_probe_author(self):
        minor = dict(HELD_PROBE, mustFix=False)
        _, calls = self.plain([["review1 ", {"findings": [PUBLIC_PROBE, minor]}], ["probe-return1 ", changed_probes(fixed=1)]])
        self.assertIn("PROBLEM-IN-A-HOLDOUT-PROBE", self.one(calls, "probe-return1 ")["prompt"])
        self.assertNotIn("PROBLEM-IN-A-HOLDOUT-PROBE", self.one(calls, "fix ")["prompt"])

    # The review after the implementer ran again

    def test_what_is_committed_after_the_review_is_reviewed_before_the_fixer_and_the_merge(self):
        """PROMPT.md 4.4: the probes the author changed and what the implementer wrote for them reach
        the merge queue only after a reviewer has read them."""
        result, calls = self.plain([["review1 ", {"findings": [PUBLIC_PROBE]}], ["probe-return1 ", changed_probes("shift_basic", fixed=1)],
                                    ["review1-again1 ", {"findings": [TABLE]}], ["fix ", verdict(), "Fix"]])
        after = self.after_review(calls)
        self.assertEqual(after, self.stage(1) + ["fix " + AREA, "merge " + AREA])
        self.assertLess(after.index("impl-again1 " + AREA), after.index("review1-again1 " + AREA))
        self.assertLess(after.index("review1-again1 " + AREA), after.index("fix " + AREA))
        self.assertEqual((result["status"], result["findings"]), ("merged", [PUBLIC_PROBE, TABLE]))
        reviewer = self.one(calls, "review1-again1 ")
        self.assertEqual((reviewer["agentType"], reviewer["model"], reviewer["phase"]), ("nashi-reviewer", "claude-fable-5-2", "Review"))
        self.assertEqual(reviewer["schema"], self.one(calls, "review1 ")["schema"])
        for phrase in ("harness/item diff " + AREA, "nobody has reviewed those commits", "Review the whole diff as it is now",
                       "a table of their inputs or a branch on them is a must-fix finding", "Do not fix anything"):
            self.assertIn(phrase, reviewer["prompt"])
        self.assertNotIn("nobody has reviewed those commits", self.one(calls, "review1 ")["prompt"])
        # The fixer is given what that review found.
        self.assertIn("PROBLEM-OF-A-TABLE-OF-PROBE-INPUTS", self.one(calls, "fix ")["prompt"])

    def test_the_review_after_a_request_of_the_fixer_is_read_by_the_fixer_that_judges_again(self):
        result, calls = self.plain([["review1 ", {"findings": [SOURCE]}], ["fix ", verdict(1, [PROBE_REQUEST]), "Fix"],
                                    ["probe-return1 ", changed_probes("new_public", fixed=1)], ["review1-again1 ", {"findings": [TABLE]}],
                                    ["fix-again1 ", verdict(), "Fix"]])
        self.assertEqual(self.after_review(calls), ["fix " + AREA] + self.stage(1) + ["fix-again1 " + AREA, "merge " + AREA])
        self.assertEqual((result["status"], result["findings"]), ("merged", [SOURCE, TABLE]))
        self.assertNotIn("PROBLEM-OF-A-TABLE-OF-PROBE-INPUTS", self.one(calls, "fix ")["prompt"])
        again = self.one(calls, "fix-again1 ")
        for text in ("PROBLEM-OF-A-TABLE-OF-PROBE-INPUTS", "PROBLEM-IN-THE-IMPLEMENTATION", "the unit was reviewed again"):
            self.assertIn(text, again["prompt"])

    def test_the_findings_of_the_review_that_ran_again_go_the_same_ways_within_the_same_bound(self):
        open_request = dict(MISSING_PROBE)
        result, calls = self.plain([["review1 ", {"findings": [PUBLIC_PROBE]}], ["probe-return", changed_probes("shift_basic", fixed=1)],
                                    ["review1-again1 ", {"findings": [HELD_PROBE, TABLE]}], ["review1-again2 ", {"findings": [MISSING_PROBE]}],
                                    ["fix ", verdict(0, [open_request]), "Fix"]])
        self.assertEqual(self.after_review(calls), self.stage(1) + self.stage(2) + ["fix " + AREA, "merge " + AREA])
        self.assertEqual(result["findings"], [PUBLIC_PROBE, HELD_PROBE, TABLE, MISSING_PROBE])
        second = self.one(calls, "probe-return2 ")
        self.assertIn("PROBLEM-IN-A-HOLDOUT-PROBE", second["prompt"])
        for problem in ("PROBLEM-IN-A-PUBLIC-PROBE", "PROBLEM-OF-A-TABLE-OF-PROBE-INPUTS"):
            self.assertNotIn(problem, second["prompt"])
        # The run hands the unit back twice. What the last review found in a probe is not dropped: the
        # fixer is given it to report, and the result lists it for the supervisor to queue.
        fixer = self.one(calls, "fix ")
        for text in ("PROBLEM-OF-A-MISSING-PROBE", "PROBLEM-OF-A-TABLE-OF-PROBE-INPUTS", "is one the probe author could not be given", "at most 2 times"):
            self.assertIn(text, fixer["prompt"])
        for problem in ("PROBLEM-IN-A-PUBLIC-PROBE", "PROBLEM-IN-A-HOLDOUT-PROBE"):
            self.assertNotIn(problem, fixer["prompt"])
        self.assertEqual((result["status"], result["probeReturns"], result["outOfScope"]), ("merged", 2, [open_request]))
        # Without such a finding the fixer is told of none.
        _, calls = self.plain([["review1 ", {"findings": [PUBLIC_PROBE]}], ["probe-return1 ", changed_probes("shift_basic", fixed=1)]])
        self.assertNotIn("could not be given", self.one(calls, "fix ")["prompt"])

    def test_a_review_that_ran_again_and_was_lost_or_found_a_stray_golden_ends_the_run(self):
        found = [["review1 ", {"findings": [PUBLIC_PROBE]}], ["probe-return1 ", changed_probes("shift_basic", fixed=1)]]
        result, calls = self.plain(found + [["review1-again1 ", None]])
        self.assertEqual((result["status"], result["stage"]), ("lost", "review"), result)
        self.assertEqual(self.after_review(calls), self.stage(1))
        self.assert_not_submitted(calls)
        other = finding("conformance/goldens/Foundation/Other/x.json", "PROBLEM-IN-ANOTHER-GOLDEN")
        result, calls = self.plain(found + [["review1-again1 ", {"findings": [other]}]])
        self.assertEqual((result["status"], result["reverted"], result["findings"]), ("sendback", True, [PUBLIC_PROBE, other]))
        self.assertEqual(self.after_review(calls), self.stage(1) + ["revert " + AREA])

    def test_a_commit_the_implementer_that_ran_again_reports_is_checked(self):
        found = [["review1 ", {"findings": [PUBLIC_PROBE]}], ["probe-return1 ", changed_probes("shift_basic", fixed=1)]]
        with self.subTest(case="nothing to commit"):
            result, calls = self.plain(found + [["impl-again1 ", NOT_COMMITTED]])
            # Every public probe may pass already: the changed probes are still reviewed.
            self.assertEqual(self.after_review(calls), [label for label in self.stage(1) if not label.startswith("commits after-again")] + ["fix " + AREA, "merge " + AREA])
            self.assertEqual(result["status"], "merged")
        with self.subTest(case="a reported commit that is not listed"):
            result, calls = self.plain(found + [["commits after-again1 ", listed(NEW)]])
            self.assertEqual((result["status"], result["stage"]), ("lost", "commit-check"), result)
            self.assertIn("lists none that was not there before it ran", result["reason"])
            self.assertEqual(self.after_review(calls), self.stage(1)[:-1])
            self.assert_not_submitted(calls)
        for when, launched in (("before", 5), ("after", 7)):
            with self.subTest(case="harness/item failed " + when):
                result, calls = self.plain(found + [["commits %s-again1 " % when, {"exitStatus": 1, "commits": []}]])
                self.assertEqual((result["status"], result["stage"]), ("lost", "commit-check"), result)
                self.assertEqual(self.after_review(calls), self.stage(1)[:launched])
                self.assert_not_submitted(calls)

    def test_the_implementer_that_runs_again_is_told_nothing_of_a_finding_or_a_probe(self):
        found = [PUBLIC_PROBE, HELD_PROBE, MISSING_PROBE, MEMO, SOURCE, WorkflowBaselineTest.HELD_GOLDEN]
        _, calls = self.plain([["review1 ", {"findings": found}], ["probe-return1 ", changed_probes("shift_basic", "held_SECRET_NAME")],
                               ["fix ", verdict(1, [PROBE_REQUEST, HELD_REQUEST]), "Fix"],
                               ["probe-return2 ", changed_probes("other_SECRET_NAME")], ["fix-again", verdict(), "Fix"]])
        again = [c for c in calls if c["label"].startswith("impl-again")]
        self.assertEqual([c["label"] for c in again], ["impl-again1 " + AREA, "impl-again2 " + AREA])
        for call in again:
            prompt = call["prompt"]
            self.assertIn(call["agentType"], IMPLEMENTERS)
            self.assertEqual(call["phase"], "Implement")
            for secret in ("PROBLEM", "REQUEST", "NEEDED", "SECRET_NAME", "held", "shift_basic", "/IndexSet/", "judgeExitStatus", "exit status"):
                self.assertNotIn(secret, prompt)
            # The one mention of the set it does not read is the instruction not to read it.
            self.assertEqual(prompt.count("holdout"), 2)
            self.assertIn("Do not read conformance/holdout/ or conformance/goldens/_holdout/, and do not change probes or goldens", prompt)
            self.assertIn("implement until every public probe passes (make conform FILTER=%s)" % AREA, prompt.replace("Implement until", "implement until"))
            self.assertIn("continue from it", prompt)
            self.assertIn('trailer "Item: %s"' % AREA, prompt)
        # The first implementer of the run is told no more than before.
        first = self.one(calls, "impl ")
        for secret in ("PROBLEM", "REQUEST", "SECRET_NAME"):
            self.assertNotIn(secret, first["prompt"])

    def test_a_probe_author_that_changed_nothing_starts_no_oracle_and_no_implementer(self):
        declined = [{"problem": "PROBLEM-IN-A-PUBLIC-PROBE", "why": "w"}]
        result, calls = self.plain([["review1 ", {"findings": [PUBLIC_PROBE]}], ["probe-return1 ", changed_probes(fixed=0, declined=declined)],
                                    ["fix ", verdict(), "Fix"]])
        self.assertEqual(self.after_review(calls), ["probe-return1 " + AREA, "fix " + AREA, "merge " + AREA])
        self.assertEqual((result["status"], result["probeReturns"], result["probeDeclined"]), ("merged", 1, declined))

    def test_a_golden_with_a_must_fix_finding_is_written_again_by_the_oracle_whatever_the_author_answers(self):
        result, calls = self.plain([["review1 ", {"findings": [GOLDEN, WorkflowBaselineTest.HELD_GOLDEN]}], ["probe-return1 ", changed_probes(fixed=0)],
                                    ["fix ", verdict(), "Fix"]])
        self.assertEqual(self.after_review(calls), self.stage(1) + ["fix " + AREA, "merge " + AREA])
        self.assertIn(json.dumps([AREA + "/shift_basic", AREA + "/held"], separators=(",", ":")), self.one(calls, "oracle-return1 ")["prompt"])
        self.assertEqual(result["status"], "merged")

    def test_a_must_fix_finding_in_a_golden_of_no_probe_of_the_area_is_a_sendback(self):
        other = finding("conformance/goldens/Foundation/Other/x.json", "PROBLEM-IN-ANOTHER-GOLDEN")
        result, calls = self.plain([["review1 ", {"findings": [other]}]])
        self.assertEqual((result["status"], result["reverted"]), ("sendback", True))
        self.assertEqual(self.after_review(calls), ["revert " + AREA])

    # Requests of the fixer

    def test_a_request_of_the_fixer_for_probes_goes_to_the_probe_author_and_the_fixer_judges_again(self):
        second = verdict(0, [OTHER_REQUEST], secondReviewerNewDefects=0, fixed=3)
        result, calls = self.plain([["review1 ", {"findings": [SOURCE]}], ["fix ", verdict(1, [PROBE_REQUEST, OTHER_REQUEST, HELD_REQUEST]), "Fix"],
                                    ["probe-return1 ", changed_probes("new_public", fixed=2)], ["fix-again1 ", second, "Fix"]])
        self.assertEqual(self.after_review(calls), ["fix " + AREA] + self.stage(1) + ["fix-again1 " + AREA, "merge " + AREA])
        self.assertEqual((result["status"], result["probeReturns"]), ("merged", 1))
        self.assertEqual(result["outOfScope"], [OTHER_REQUEST], "the result holds what the last fixer left")

        author = self.one(calls, "probe-return1 ")
        self.assertEqual(author["agentType"], "nashi-probe-author")
        for text in ("REQUEST-FOR-A-PUBLIC-PROBE", "NEEDED-OBSERVATION", "REQUEST-ABOUT-A-HELD-PROBE", "who may not edit probes"):
            self.assertIn(text, author["prompt"])
        self.assertNotIn("POINT-OUTSIDE-THE-UNIT", author["prompt"])
        self.assertNotIn("PROBLEM-IN-THE-IMPLEMENTATION", author["prompt"])

        again = self.one(calls, "fix-again1 ")
        self.assertIn(again["agentType"], FIXERS)
        self.assertEqual(again["schema"], self.one(calls, "fix ")["schema"])
        self.assertIn("PROBLEM-IN-THE-IMPLEMENTATION", again["prompt"])
        self.assertIn("Go through the findings again in the tree as it is now", again["prompt"])
        self.assertIn("and run: %s. Set judgeExitStatus" % JUDGE_COMMAND, again["prompt"])
        self.assertIsNotNone(steps_of(again["prompt"]))

    def test_a_request_of_the_fixer_about_a_golden_of_the_area_is_answered_by_the_oracle(self):
        """The author may not touch a golden and owes no answer for one: the oracle writes it again."""
        nothing = {"fixed": 0, "declined": [], "changedProbes": [], "committed": True}
        held = {"file": WorkflowBaselineTest.HELD_GOLDEN["file"], "problem": "REQUEST-ABOUT-A-HELD-GOLDEN"}
        result, calls = self.plain([["fix ", verdict(1, [GOLDEN_REQUEST, held, GOLDEN_REQUEST]), "Fix"], ["probe-return1 ", nothing], ["fix-again1 ", verdict(), "Fix"]])
        self.assertEqual(self.after_review(calls), ["fix " + AREA] + self.stage(1) + ["fix-again1 " + AREA, "merge " + AREA])
        self.assertEqual((result["status"], result["probeReturns"]), ("merged", 1))
        self.assertIn(json.dumps([AREA + "/shift_basic", AREA + "/held"], separators=(",", ":")), self.one(calls, "oracle-return1 ")["prompt"])
        self.assertIn("neither counted under fixed nor listed under declined", self.one(calls, "probe-return1 ")["prompt"])
        # Beside a request for a probe the golden is not owed, and the probe is.
        answers = [["fix ", verdict(1, [GOLDEN_REQUEST, PROBE_REQUEST]), "Fix"], ["fix-again1 ", verdict(), "Fix"]]
        result, _ = self.plain(answers + [["probe-return1 ", changed_probes("new_public", fixed=1)]])
        self.assertEqual(result["status"], "merged")
        result, calls = self.plain(answers + [["probe-return1 ", nothing]])
        self.assertEqual((result["status"], result["stage"]), ("lost", "probe-return"), result)
        self.assert_not_submitted(calls)

    def test_a_point_of_the_fixer_in_a_probe_or_golden_that_is_not_of_the_area_goes_to_no_probe_author(self):
        for judge, status in ((0, "merged"), (1, "judge-failing")):
            with self.subTest(judge=judge):
                result, calls = self.plain([["fix ", verdict(judge, ELSEWHERE), "Fix"]])
                self.assertEqual(self.after_review(calls), ["fix " + AREA] + (["merge " + AREA] if judge == 0 else []))
                self.assertEqual((result["status"], result["probeReturns"], result["outOfScope"]), (status, 0, ELSEWHERE))
                self.assertEqual([c["label"] for c in calls if c["label"].startswith(("probe-return", "oracle-return"))], [])
        # Beside a request of the area they are not handed to its author.
        _, calls = self.plain([["fix ", verdict(1, ELSEWHERE + [PROBE_REQUEST, None, "a string"]), "Fix"], ["probe-return1 ", changed_probes(fixed=1)]])
        author = self.one(calls, "probe-return1 ")
        self.assertIn("REQUEST-FOR-A-PUBLIC-PROBE", author["prompt"])
        for point in ELSEWHERE:
            self.assertNotIn(point["problem"], author["prompt"])

    def test_a_request_the_probe_author_answers_without_a_change_ends_the_returns_and_the_judge_decides(self):
        declined = [{"problem": "REQUEST-FOR-A-PUBLIC-PROBE", "why": "w"}]
        for judge, status in ((0, "merged"), (1, "judge-failing")):
            with self.subTest(judge=judge):
                result, calls = self.plain([["fix ", verdict(judge, [PROBE_REQUEST]), "Fix"], ["probe-return1 ", changed_probes(fixed=0, declined=declined)]])
                expected = ["fix " + AREA, "probe-return1 " + AREA] + (["merge " + AREA] if judge == 0 else [])
                self.assertEqual(self.after_review(calls), expected)
                self.assertEqual((result["status"], result["probeReturns"], result["probeDeclined"]), (status, 1, declined))
                self.assertEqual(result["outOfScope"], [PROBE_REQUEST])

    # The bound

    def test_the_probe_author_is_asked_at_most_twice_in_one_run(self):
        answers = [["fix ", verdict(1, [PROBE_REQUEST]), "Fix"], ["probe-return", changed_probes("new_public", fixed=1)],
                   ["fix-again", verdict(1, [PROBE_REQUEST]), "Fix"]]
        with self.subTest(first="fixer"):
            result, calls = self.plain(answers)
            self.assertEqual(self.after_review(calls), ["fix " + AREA] + self.stage(1) + ["fix-again1 " + AREA] + self.stage(2) + ["fix-again2 " + AREA])
            self.assert_judge_failing(result, calls, 2)
            self.assertEqual((result["judgeExitStatus"], result["outOfScope"]), (1, [PROBE_REQUEST]))
            self.assertIn("2 times in this run, of the 2 one run allows", result["reason"])
        with self.subTest(first="review"):
            result, calls = self.plain([["review1 ", {"findings": [PUBLIC_PROBE]}]] + answers)
            self.assertEqual(self.after_review(calls), self.stage(1) + ["fix " + AREA] + self.stage(2) + ["fix-again2 " + AREA])
            self.assert_judge_failing(result, calls, 2)
        with self.subTest(judge="passes at the bound"):
            result, calls = self.plain([["review1 ", {"findings": [PUBLIC_PROBE]}], answers[0], answers[1], ["fix-again", verdict(0, [PROBE_REQUEST]), "Fix"]])
            self.assertEqual(self.after_review(calls), self.stage(1) + ["fix " + AREA] + self.stage(2) + ["fix-again2 " + AREA, "merge " + AREA])
            # The gate judges the unit, and the request that is still open is in the result (the usage text says so).
            self.assertEqual((result["status"], result["probeReturns"], result["outOfScope"]), ("merged", 2, [PROBE_REQUEST]))

    # Agents that give no usable answer

    def test_a_probe_author_without_a_usable_answer_loses_the_unit_before_the_oracle(self):
        cases = {"no answer": None,
                 "ids of another area": changed_probes(changedProbes=["Foundation/Other/x"]),
                 "an id that is a path": changed_probes(changedProbes=[AREA + "/../x"]),
                 "ids that are no list": changed_probes(changedProbes="Foundation/IndexSet/x"),
                 "fewer answers than findings": changed_probes("shift_basic", fixed=1),
                 "changed and not committed": changed_probes("shift_basic", committed=False)}
        for name, answer in cases.items():
            with self.subTest(case=name):
                result, calls = self.plain([["review1 ", {"findings": [PUBLIC_PROBE, MISSING_PROBE]}], ["probe-return1 ", answer]])
                self.assertEqual((result["status"], result["stage"]), ("lost", "probe-return"), result)
                self.assertEqual(self.after_review(calls), ["probe-return1 " + AREA])
                self.assert_not_submitted(calls)
        # Both findings accounted for: one fixed and one declined.
        result, _ = self.plain([["review1 ", {"findings": [PUBLIC_PROBE, MISSING_PROBE]}],
                                ["probe-return1 ", changed_probes("shift_basic", fixed=1, declined=[{"problem": "p", "why": "w"}])]])
        self.assertEqual(result["status"], "merged")

    def test_a_finding_in_the_memo_is_owed_an_answer_of_its_own(self):
        """A correction of the memo counted under fixed does not stand for a probe finding left unanswered."""
        found = [["review1 ", {"findings": [PUBLIC_PROBE, MISSING_PROBE, MEMO]}]]
        result, calls = self.plain(found + [["probe-return1 ", changed_probes("shift_basic", fixed=2)]])
        self.assertEqual((result["status"], result["stage"]), ("lost", "probe-return"), result)
        self.assertIn("fewer than the 3 points", result["reason"])
        self.assert_not_submitted(calls)
        result, _ = self.plain(found + [["probe-return1 ", changed_probes("shift_basic", fixed=3)]])
        self.assertEqual(result["status"], "merged")

    def test_the_oracle_and_the_agents_after_it_end_the_run_with_their_own_status(self):
        found = [["review1 ", {"findings": [PUBLIC_PROBE]}], ["probe-return1 ", changed_probes("shift_basic", fixed=1)]]
        cases = [("oracle-return1 ", ORACLE_UNREACHABLE, "waiting-for-oracle", None, 1),
                 ("oracle-return1 ", None, "lost", "oracle-return1", 1),
                 ("goldens return1 ", None, "lost", "golden-check", 3),
                 ("commits before-again1 ", None, "lost", "commit-check", 4),
                 ("impl-again1 ", None, "lost", "implement", 5),
                 ("commits after-again1 ", None, "lost", "commit-check", 6),
                 ("review1-again1 ", None, "lost", "review", 7),
                 ("fix ", None, "lost", "fix", 8)]
        for prefix, answer, status, stage, launched in cases:
            with self.subTest(agent=prefix):
                result, calls = self.plain(found + [[prefix, answer]])
                self.assertEqual(result["status"], status, result)
                if stage is not None:
                    self.assertEqual(result["stage"], stage, result)
                self.assertEqual(self.after_review(calls), (self.stage(1) + ["fix " + AREA])[:launched + 1])
                self.assert_not_submitted(calls)
        with self.subTest(agent="fix-again1 "):
            result, calls = self.plain([["fix ", verdict(1, [PROBE_REQUEST]), "Fix"], ["probe-return1 ", changed_probes("x", fixed=1)], ["fix-again1 ", None]])
            self.assertEqual((result["status"], result["stage"]), ("lost", "fix"))
            self.assert_not_submitted(calls)
        with self.subTest(agent="a fixer whose points are no list"):
            result, calls = self.plain([["fix ", verdict(0, outOfScope="none"), "Fix"]])
            self.assertEqual((result["status"], result["stage"]), ("lost", "fix"))
            self.assert_not_submitted(calls)

    def test_on_a_critical_path_the_implementer_and_the_fixer_that_run_again_are_the_critical_roles(self):
        item = {key: value for key, value in BASELINE_ITEM.items() if key != "baseline"}
        answers = [["spec ", SPEC_DONE], ["probes ", PROBES_DONE], ["oracle ", ORACLE_DONE], ["merge ", MERGED],
                   ["fix ", verdict(1, [PROBE_REQUEST]), "Fix"], ["probe-return1 ", changed_probes("x", fixed=1)]] + AGAIN_HAS_DIFF + HAS_DIFF
        result, calls = self.workflow("area-loop", {"milestone": "M1", "shardDir": SHARD, "items": [dict(item, critical=True)]}, answers)
        self.assertEqual(result[0]["status"], "merged")
        self.assertEqual((self.one(calls, "impl-again1 ")["agentType"], self.one(calls, "impl-again1 ")["model"]), ("nashi-implementer-critical", "claude-opus-5-5"))
        self.assertEqual((self.one(calls, "fix-again1 ")["agentType"], self.one(calls, "fix-again1 ")["model"]), ("nashi-fixer-critical", "claude-opus-5-5"))
        self.assertEqual((self.one(calls, "probe-return1 ")["agentType"], self.one(calls, "probe-return1 ")["model"]), ("nashi-probe-author", "claude-opus-5-5"))
        self.assertEqual((self.one(calls, "review1-again1 ")["agentType"], self.one(calls, "review1-again1 ")["model"]), ("nashi-reviewer", "claude-fable-5-2"))
        self.assertEqual(self.one(calls, "oracle-return1 ")["agentType"], "nashi-helper-critical")
        for prefix in ("commits before-again1 ", "commits after-again1 "):
            self.assertEqual(self.one(calls, prefix)["agentType"], "nashi-helper-critical")

    def test_a_baseline_area_has_no_status_of_the_fixer_s_judge(self):
        result, calls = self.baseline([["review1 ", {"findings": [MEMO]}], ["fix ", FIXED, "Fix"]])
        self.assertEqual(result["status"], "merged")
        self.assertNotIn("probeReturns", result)
        self.assertNotIn("judgeExitStatus", self.one(calls, "fix ")["schema"]["properties"])
        self.assertIsNone(steps_of(self.one(calls, "fix ")["prompt"]))


if __name__ == "__main__":
    unittest.main()
