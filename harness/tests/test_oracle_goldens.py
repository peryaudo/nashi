#!/usr/bin/env python3
# SPDX-License-Identifier: Apache-2.0
"""Tests that every oracle request of the workflows is followed by the goldens commit, run by `make check`.

Each workflow of harness/flows/ that runs `harness/oracle-request --area` is run under node with
stand-ins for agent(), parallel(), phase() and workflow(), and the commands its runner steps get are
recorded. A request that ends with 0 or 1 must be followed, before any other agent starts, by
`../../harness/commit-goldens <milestone> <area>` in the worktree, the one definition of that step; a failed commit ends
the run stuck. The command is run as the runner runs it, in a worktree whose item branch predates
the script. harness/commit-goldens itself is run in a scratch repository.
"""
import json
import os
import re
import shutil
import subprocess
import tempfile
import unittest

HARNESS = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
ROOT = os.path.dirname(HARNESS)
WORKFLOWS = os.path.join(ROOT, "harness", "flows")
COMMIT_GOLDENS = os.path.join(HARNESS, "commit-goldens")
ORACLE = "harness/oracle-request --area "
COMMIT = "../../harness/commit-goldens "
CHECK = "tools/conform --goldens"

# Runs one workflow script with stand-ins and prints {events, result} as one JSON line.
# SCENARIO: {oracleExit, commitExit, areas}. Every agent call is an event; a runner's event is its command and DIR.
DRIVER = r"""
const fs = require('fs')
const path = require('path')
const [file, scenarioText, argsText] = process.argv.slice(2)
const scenario = JSON.parse(scenarioText)
function load(file) {
  const source = fs.readFileSync(file, 'utf8').replace(/^export const meta\b/m, 'const meta')
  return new (Object.getPrototypeOf(async function () {}).constructor)('args', 'agent', 'parallel', 'phase', 'workflow', 'shell', 'log', source)
}
const events = []
let implementers = 0, authors = 0, requests = 0, checks = 0
async function agent(prompt, opts) {
  const type = (opts && opts.agentType) || 'default'
  if (type === 'nashi-runner') {
    const command = (prompt.match(/^RUN: (.*)$/m) || [])[1]
    const dir = (prompt.match(/^DIR: (.*)$/m) || [])[1]
    events.push({ type, command, dir })
    if (command.startsWith('harness/oracle-request')) {
      const id = 'job-' + ++requests
      const result = { id, probes: [] }
      if (!scenario.publicOnly) result.holdout_result = 'oracle/results/conformance/holdout/' + id + '.json'
      const output = JSON.stringify(scenario.oracleReply || result, null, 1)
      return { exit: scenario.oracleExit, output, tail: output }
    }
    if (command.includes('harness/commit-goldens')) return { exit: scenario.commitExit, tail: 'commit' }
    if (command === 'tools/conform --goldens') {
      const missing = authors && (scenario.missing || [])[checks++]
      if (checks > 10) throw new Error('unbounded repair loop')
      const tail = missing ? 'missing golden in Foundation/NSSet\ncheck ' + checks : 'complete'
      return { exit: missing ? scenario.checkExit || 1 : 0, tail, output: 'first line of report\n' + tail }
    }
    if (command.startsWith('harness/land')) return { exit: 0, json: '{"status":"merged","commit":"abc"}', tail: '' }
    return { exit: 0, json: '', tail: '' }
  }
  events.push({ type, prompt })
  if (type === 'nashi-probe-author') {
    const areas = (scenario.replies || [])[authors++] || scenario.areas
    return { summary: 's', areas }
  }
  if (type === 'nashi-implementer') return { summary: 's', probeFindings: ++implementers === 1 && !scenario.cleanWork ? ['a probe is wrong'] : [] }
  if (type === 'nashi-reviewer') return { findings: [] }
  return 'done'
}
// A command step of a flow: the stand-in answers it as the branch of agent() above does.
const shell = ({ dir, command }) => agent(`RUN: ${command}\nDIR: ${dir}`, { agentType: 'nashi-runner' })
const parallel = thunks => Promise.all(thunks.map(t => t()))
const workflow = async (name, args) => {
  events.push({ type: 'workflow', name })
  if (!scenario.follow) return { status: 'landed' }
  return load(path.join(path.dirname(file), name + '.js'))(args, agent, parallel, () => {}, workflow, shell, () => {})
}
load(file)(JSON.parse(argsText), agent, parallel, () => {}, workflow, shell, () => {})
  .then(result => console.log(JSON.stringify({ events, result })))
  .catch(error => { console.error(String(error && error.stack || error)); process.exit(3) })
"""

ARGS = {"id": "Foundation/NSSet", "kind": "fix", "goal": "g", "milestone": 4}


def workflows_with_oracle_requests():
    found = []
    for name in sorted(os.listdir(WORKFLOWS)):
        if name.endswith(".js"):
            with open(os.path.join(WORKFLOWS, name)) as f:
                if ORACLE in f.read():
                    found.append(os.path.join(WORKFLOWS, name))
    return found


def run_workflow(path, scenario, args=ARGS):
    with tempfile.TemporaryDirectory() as tmp:
        driver = os.path.join(tmp, "driver.js")
        with open(driver, "w") as f:
            f.write(DRIVER)
        ran = subprocess.run(["node", driver, path, json.dumps(scenario), json.dumps(args)],
                             capture_output=True, text=True, timeout=60)
    if ran.returncode != 0:
        raise AssertionError("node could not run %s (exit %d): %s" % (path, ran.returncode, ran.stderr[-2000:]))
    return json.loads(ran.stdout.strip().splitlines()[-1])


def missing_commits(events, milestone):
    """The oracle requests of the events not followed at once by the commit of their area."""
    missing = []
    for i, event in enumerate(events):
        command = event.get("command") or ""
        if command.startswith(ORACLE):
            area = command[len(ORACLE):].split()[0]
            following = events[i + 1].get("command") if i + 1 < len(events) else None
            if following != "%s%d %s" % (COMMIT, milestone, area):
                missing.append(command)
    return missing


class WorkflowsCommitGoldensTest(unittest.TestCase):
    def test_both_workflows_request_the_oracle(self):
        names = [os.path.basename(p) for p in workflows_with_oracle_requests()]
        self.assertEqual(names, ["area.js", "fix.js"])

    def check(self, path, oracle_exit):
        scenario = {"oracleExit": oracle_exit, "commitExit": 0, "areas": ["Foundation/NSSet", "Foundation/NSArray"]}
        out = run_workflow(path, scenario)
        requests = [e for e in out["events"] if (e.get("command") or "").startswith(ORACLE)]
        self.assertGreaterEqual(len(requests), 1, path)
        self.assertEqual(missing_commits(out["events"], 4), [], path)
        self.assertEqual(out["result"]["status"], "landed", path)
        return requests

    def test_every_request_ending_with_0_or_1_is_followed_by_the_commit(self):
        for path in workflows_with_oracle_requests():
            for oracle_exit in (0, 1):
                with self.subTest(workflow=os.path.basename(path), exit=oracle_exit):
                    self.check(path, oracle_exit)

    def test_fix_commits_every_area_the_probe_author_names(self):
        requests = self.check(os.path.join(WORKFLOWS, "fix.js"), 1)
        self.assertEqual([e["command"] for e in requests], [ORACLE + "Foundation/NSSet", ORACLE + "Foundation/NSArray"])

    def test_a_failed_commit_ends_the_run_stuck_before_another_agent(self):
        for path in workflows_with_oracle_requests():
            with self.subTest(workflow=os.path.basename(path)):
                out = run_workflow(path, {"oracleExit": 0, "commitExit": 1, "areas": ["Foundation/NSSet"]})
                self.assertEqual(out["result"]["status"], "stuck")
                self.assertTrue(out["events"][-1]["command"].startswith(COMMIT), out["events"][-1])

    def test_a_refused_or_queued_request_is_not_committed(self):
        for path in workflows_with_oracle_requests():
            for oracle_exit, status in ((2, "stuck"), (4, "stuck"), (6, "waiting-for-oracle")):
                with self.subTest(workflow=os.path.basename(path), exit=oracle_exit):
                    out = run_workflow(path, {"oracleExit": oracle_exit, "commitExit": 0, "areas": ["Foundation/NSSet"]})
                    self.assertEqual(out["result"]["status"], status)
                    self.assertFalse(any((e.get("command") or "").startswith(COMMIT) for e in out["events"]))

    def test_a_workflow_without_the_commit_step_is_caught(self):
        for path in workflows_with_oracle_requests():
            with self.subTest(workflow=os.path.basename(path)):
                with open(path) as f:
                    source = f.read()
                stripped = re.sub(r"^.*(harness/commit-goldens|!committed).*\n", "", source, flags=re.M)
                self.assertNotEqual(stripped, source)
                with tempfile.TemporaryDirectory() as tmp:
                    copy = os.path.join(tmp, os.path.basename(path))
                    with open(copy, "w") as f:
                        f.write(stripped)
                    out = run_workflow(copy, {"oracleExit": 0, "commitExit": 0, "areas": ["Foundation/NSSet"]})
                self.assertNotEqual(missing_commits(out["events"], 4), [])


class MissingGoldensTest(unittest.TestCase):
    area = ARGS["id"]
    author = "nashi-probe-author"
    work = "nashi-implementer"
    finish = [work, "nashi-reviewer", "harness/land " + area]
    request = [ORACLE + area, COMMIT + "4 " + area, CHECK]

    def run_item(self, kind, missing, **options):
        scenario = dict(oracleExit=1, commitExit=0, areas=[self.area], follow=True,
                        cleanWork=kind == "area", missing=missing)
        scenario.update(options)
        out = run_workflow(os.path.join(WORKFLOWS, kind + ".js"), scenario, dict(ARGS, kind=kind))
        events = out["events"]
        for event in events:
            if event.get("command") == CHECK:
                self.assertEqual(event["dir"], ".worktrees/Foundation_NSSet")
            if event["type"] != self.author:
                self.assertNotIn("oracle/results/", event.get("prompt", ""))
                self.assertNotIn("first line of report", event.get("prompt", ""))
        steps = [e.get("command", e["type"]) for e in events if e["type"] != "workflow"]
        prompts = [e["prompt"] for e in events if e["type"] == self.author]
        return out["result"], steps[steps.index(self.author):], prompts

    def test_exit_one_repairs_then_rechecks_before_work_review_and_land(self):
        for kind in ("area", "fix"):
            for public in (False, True):
                with self.subTest(kind=kind, public=public):
                    result, steps, prompts = self.run_item(kind, [True, False], publicOnly=public)
                    self.assertEqual(steps, ([self.author] + self.request) * 2 + self.finish)
                    self.assertEqual(result["status"], "landed")
                    path = "oracle/results/" + ("" if public else "conformance/holdout/") + "job-1.json"
                    self.assertIn("Discard each quarantined probe from the request. For the others, repair in place any probe that did not build. "
                                  "Repair or discard a probe that crashed or timed out under the conditions below.", prompts[1])
                    for part in ("last cached answer for the current source was a crash or timeout",
                                 "no request for the probe or its area is outstanding",
                                 "neither set has ever held a golden or a passing line for the id",
                                 "history of the branch and main", "never edited in place"):
                        self.assertIn(part, prompts[1])
                    for part in (path, "first line of report", "missing golden in Foundation/NSSet\ncheck 1",
                                 "in place", "crashed", "timed out", "did not build", "tools/conform --discard"):
                        self.assertIn(part, prompts[1])

    def test_exit_one_can_go_on_if_the_check_passes(self):
        for kind in ("area", "fix"):
            with self.subTest(kind=kind):
                result, steps, _ = self.run_item(kind, [False])
                self.assertEqual(steps, [self.author] + self.request + self.finish)
                self.assertEqual(result["status"], "landed")

    def test_still_missing_after_two_repairs_stops_with_the_last_check_only(self):
        for kind in ("area", "fix"):
            with self.subTest(kind=kind):
                result, steps, prompts = self.run_item(kind, [True] * 4)
                self.assertEqual(steps, ([self.author] + self.request) * 3)
                self.assertIn("oracle/results/conformance/holdout/job-2.json", prompts[2])
                self.assertEqual(result["status"], "stuck")
                self.assertIn("missing golden in Foundation/NSSet\ncheck 3", result["reason"])
                self.assertNotIn("oracle/results/", result["reason"])
                self.assertNotIn("first line of report", result["reason"])

    def test_no_area_from_the_findings_author_or_repair_author_still_checks(self):
        for kind in ("area", "fix"):
            with self.subTest(kind=kind):
                # In area the first author always triggers the item's own oracle request.
                initial = kind == "area"
                result, steps, _ = self.run_item(kind, [False] * initial + [True] * 3, cleanWork=False,
                                                 replies=[[self.area]] * initial + [[], [], []])
                before = [self.author] + self.request + [self.work] if initial else []
                self.assertEqual(steps, before + [self.author, CHECK] * 3)
                self.assertEqual(result["status"], "stuck")

    def test_two_repairs_are_shared_across_the_area_and_its_fix_flow(self):
        result, steps, _ = self.run_item("area", [True, False, True, True, False], cleanWork=False)
        pair = ([self.author] + self.request) * 2
        self.assertEqual(steps, pair + [self.work] + pair)
        self.assertEqual(result["status"], "stuck")
        self.assertIn("check 4", result["reason"])

    def test_complete_batch_is_checked_once_after_all_commits_without_repair(self):
        areas = [self.area, "Foundation/NSArray", "Foundation/NSDictionary"]
        result, steps, _ = self.run_item("fix", [False], areas=areas)
        batch = [step for area in areas for step in (ORACLE + area, COMMIT + "4 " + area)]
        self.assertEqual(steps, [self.author] + batch + [CHECK] + self.finish)
        self.assertEqual(result["status"], "landed")

    def test_missing_golden_after_batch_repairs_only_the_requested_area(self):
        other = "Foundation/NSArray"
        result, steps, prompts = self.run_item("fix", [True, False], replies=[[self.area, other], [self.area]])
        self.assertEqual(steps, [self.author, ORACLE + self.area, COMMIT + "4 " + self.area,
                                 ORACLE + other, COMMIT + "4 " + other, CHECK,
                                 self.author] + self.request + self.finish)
        for job in ("job-1", "job-2"):
            self.assertIn("oracle/results/conformance/holdout/" + job + ".json", prompts[1])
        self.assertEqual(result["status"], "landed")

    def test_exit_zero_cannot_override_a_missing_golden(self):
        for kind in ("area", "fix"):
            with self.subTest(kind=kind):
                result, steps, _ = self.run_item(kind, [True, False], oracleExit=0)
                self.assertEqual(steps, ([self.author] + self.request) * 2 + self.finish)
                self.assertEqual(result["status"], "landed")

    def test_unusable_tree_or_missing_result_path_stops_before_repair(self):
        for options, diagnostic in (({"checkExit": 2}, "exit 2"),
                                    ({"oracleReply": {}}, "missing oracle result path"),
                                    ({"oracleReply": {"id": "job", "holdout_result": ""}}, "missing oracle result path")):
            with self.subTest(options=options):
                result, steps, _ = self.run_item("area", [True], **options)
                self.assertEqual(steps, [self.author] + self.request)
                self.assertEqual(result["status"], "stuck")
                self.assertIn(diagnostic, result["reason"])
                self.assertIn("check 1", result["reason"])

    def test_malformed_or_duplicate_areas_never_reach_the_shell(self):
        for areas in (self.area, [self.area, "invalid area"], [self.area, self.area]):
            with self.subTest(areas=areas):
                result, steps, _ = self.run_item("fix", [], areas=areas)
                self.assertEqual(steps, [self.author])
                self.assertEqual(result["status"], "stuck")
                self.assertIn("invalid or duplicate oracle area", result["reason"])


class CommitStepInAnOldWorktreeTest(unittest.TestCase):
    """The commit command of each workflow, run in its DIR as the runner runs it, where the item branch
    was made before main had harness/commit-goldens."""

    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory()
        self.addCleanup(self.tmp.cleanup)
        self.root = os.path.realpath(self.tmp.name)
        self.git(self.root, "init", "-q", "-b", "main")
        self.git(self.root, "config", "user.email", "t@example.invalid")
        self.git(self.root, "config", "user.name", "t")
        with open(os.path.join(self.root, "README"), "w") as f:
            f.write("r\n")
        self.git(self.root, "add", "README")
        self.git(self.root, "commit", "-q", "-m", "first")
        self.git(self.root, "branch", "item/Foundation_NSSet")
        os.makedirs(os.path.join(self.root, "harness"))
        shutil.copy2(COMMIT_GOLDENS, os.path.join(self.root, "harness", "commit-goldens"))
        self.git(self.root, "add", "harness/commit-goldens")
        self.git(self.root, "commit", "-q", "-m", "add the script")
        self.wt = os.path.join(self.root, ".worktrees", "Foundation_NSSet")
        self.git(self.root, "worktree", "add", "-q", self.wt, "item/Foundation_NSSet")

    def git(self, where, *argv):
        return subprocess.run(["git", "-C", where, *argv], check=True, capture_output=True, text=True).stdout

    def test_the_commit_step_commits_in_a_worktree_whose_branch_lacks_the_script(self):
        self.assertEqual(self.git(self.wt, "ls-tree", "HEAD", "harness/"), "")
        for path in workflows_with_oracle_requests():
            name = os.path.basename(path)
            with self.subTest(workflow=name):
                out = run_workflow(path, {"oracleExit": 0, "commitExit": 0, "areas": ["Foundation/NSSet"]})
                steps = [e for e in out["events"] if (e.get("command") or "").startswith(COMMIT)]
                self.assertEqual(len(steps), 1, out["events"])
                self.assertEqual(steps[0]["dir"], ".worktrees/Foundation_NSSet")
                golden = os.path.join(self.wt, "conformance", "goldens", "Foundation", "NSSet", name + ".json")
                os.makedirs(os.path.dirname(golden), exist_ok=True)
                with open(golden, "w") as f:
                    f.write("{}\n")
                ran = subprocess.run(["bash", "-c", 'cd "$0" && $1', steps[0]["dir"], steps[0]["command"]],
                                     cwd=self.root, capture_output=True, text=True, timeout=60)
                self.assertEqual(ran.returncode, 0, ran.stderr)
                self.assertEqual(self.git(self.wt, "show", "--name-only", "--format=", "HEAD"),
                                 "conformance/goldens/Foundation/NSSet/%s.json\n" % name)
                self.assertEqual(self.git(self.wt, "status", "--porcelain"), "")


class CommitGoldensScriptTest(unittest.TestCase):
    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory()
        self.addCleanup(self.tmp.cleanup)
        self.repo = os.path.realpath(self.tmp.name)
        self.git("init", "-q", "-b", "main")
        self.git("config", "user.email", "t@example.invalid")
        self.git("config", "user.name", "t")
        self.write("README", "r\n")
        self.git("add", "README")
        self.git("commit", "-q", "-m", "first")
        self.git("checkout", "-q", "-b", "item/Foundation_NSSet")

    def git(self, *argv):
        return subprocess.run(["git", "-C", self.repo, *argv], check=True, capture_output=True, text=True).stdout

    def write(self, rel, text):
        path = os.path.join(self.repo, rel)
        os.makedirs(os.path.dirname(path), exist_ok=True)
        with open(path, "w") as f:
            f.write(text)

    def commit_goldens(self, *argv):
        return subprocess.run([COMMIT_GOLDENS, *argv], cwd=self.repo, capture_output=True, text=True, timeout=60)

    def head(self):
        return self.git("rev-parse", "HEAD").strip()

    def test_goldens_and_quarantine_are_committed_and_nothing_else(self):
        self.write("conformance/goldens/Foundation/NSSet/a.json", "{}\n")
        self.write("conformance/quarantine.txt", "x\n")
        self.write("other.txt", "o\n")
        self.git("add", "other.txt")
        ran = self.commit_goldens("4", "Foundation/NSSet")
        self.assertEqual(ran.returncode, 0, ran.stderr)
        self.assertEqual(self.git("show", "--name-only", "--format=%s", "HEAD").split("\n"),
                         ["[M4][conformance] Record the goldens of Foundation/NSSet", "", "conformance/goldens/Foundation/NSSet/a.json", "conformance/quarantine.txt", ""])
        self.assertEqual(self.git("diff", "--cached", "--name-only"), "other.txt\n")

    def test_a_removed_golden_is_committed(self):
        self.write("conformance/goldens/Foundation/NSSet/a.json", "{}\n")
        self.assertEqual(self.commit_goldens("4", "Foundation/NSSet").returncode, 0)
        os.remove(os.path.join(self.repo, "conformance/goldens/Foundation/NSSet/a.json"))
        before = self.head()
        self.assertEqual(self.commit_goldens("4", "Foundation/NSSet").returncode, 0)
        self.assertNotEqual(self.head(), before)
        self.assertEqual(self.git("ls-files", "conformance"), "")

    def test_nothing_changed_commits_nothing(self):
        before = self.head()
        self.assertEqual(self.commit_goldens("4", "Foundation/NSSet").returncode, 0)
        self.write("conformance/goldens/Foundation/NSSet/a.json", "{}\n")
        self.assertEqual(self.commit_goldens("4", "Foundation/NSSet").returncode, 0)
        after = self.head()
        self.assertNotEqual(after, before)
        self.assertEqual(self.commit_goldens("4", "Foundation/NSSet").returncode, 0)
        self.assertEqual(self.head(), after)

    def test_a_branch_other_than_an_item_branch_is_refused(self):
        self.git("checkout", "-q", "main")
        self.write("conformance/quarantine.txt", "x\n")
        before = self.head()
        ran = self.commit_goldens("4", "Foundation/NSSet")
        self.assertEqual(ran.returncode, 1)
        self.assertIn("not an item branch", ran.stderr)
        self.assertEqual(self.head(), before)

    def test_a_failed_commit_fails(self):
        hooks = os.path.join(self.repo, ".git", "hooks")
        with open(os.path.join(hooks, "pre-commit"), "w") as f:
            f.write("#!/bin/sh\nexit 1\n")
        os.chmod(os.path.join(hooks, "pre-commit"), 0o755)
        self.write("conformance/quarantine.txt", "x\n")
        self.assertEqual(self.commit_goldens("4", "Foundation/NSSet").returncode, 1)

    def test_bad_command_lines_are_refused(self):
        self.write("conformance/quarantine.txt", "x\n")
        before = self.head()
        for argv in ([], ["4"], ["M4", "Foundation/NSSet"], ["4", "Foundation"], ["4", "Foundation/NSSet;true"],
                     ["4", "Foundation/NSSet", "more"], ["", "Foundation/NSSet"]):
            with self.subTest(argv=argv):
                self.assertEqual(self.commit_goldens(*argv).returncode, 2)
        self.assertEqual(self.head(), before)


if __name__ == "__main__":
    if shutil.which("node") is None:
        raise SystemExit("test_oracle_goldens: node is needed to run the workflows and was not found")
    unittest.main()
