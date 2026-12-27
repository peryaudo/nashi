#!/usr/bin/env python3
# SPDX-License-Identifier: Apache-2.0
"""Tests that every oracle request of the workflows is followed by the goldens commit, run by `make check`.

Each workflow of harness/flows/ that runs `harness/oracle-request --area` runs in Python with
stand-ins for agent(), parallel(), phase() and workflow(), and the commands its runner steps get are
recorded. A request that ends with 0 or 1 must be followed, before any other agent starts, by
`../../harness/commit-goldens <milestone> <area>` in the worktree, the one definition of that step; a failed commit ends
the run stuck. The command is run as the runner runs it, in a worktree whose item branch predates
the script. harness/commit-goldens itself is run in a scratch repository.
"""
import hashlib
import importlib.machinery
import importlib.util
import json
import os
import re
import shutil
import subprocess
import tempfile
import unittest
from pathlib import Path

from flow_steps import Steps
from flow_common import oracle_probe_errors
import sys

sys.path.append(str(Path(__file__).resolve().parents[2] / "harness"))
from hang_limit import HANG_LIMIT

HARNESS = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
ROOT = os.path.dirname(HARNESS)
WORKFLOWS = os.path.join(ROOT, "harness", "flows")
COMMIT_GOLDENS = os.path.join(HARNESS, "commit-goldens")
ORACLE = "harness/oracle-request --area "
COMMIT = "../../harness/commit-goldens "
CHECK = "tools/conform --goldens"
SOURCES = "../../harness/repair-sources"
HEAD = "git rev-parse --verify HEAD"
DIFF = ("git diff --quiet --no-ext-diff BEFORE AFTER -- "
        "conformance/probes/Foundation/NSSet conformance/holdout/Foundation/NSSet")


def append(path, text):
    path.parent.mkdir(parents=True, exist_ok=True)
    with path.open("a") as f:
        f.write(text)


class OracleSteps(Steps):
    def __init__(self, path, root, scenario):
        super().__init__(path)
        self.root = root
        self.scenario = scenario
        self.requests = self.checks = self.authors = 0

    def git(self, *args):
        return subprocess.run(["git", "-c", "user.name=t", "-c", "user.email=t@example.invalid", *args],
                              cwd=self.root, capture_output=True, text=True, check=True, timeout=HANG_LIMIT).stdout

    def commit_repair(self):
        scenario = self.scenario
        if self.requests and scenario.get("noCommit"):
            return
        if not (self.root / ".git").exists():
            self.git("init", "-q", "-b", "main")
        changes = scenario.get("repairs", [])
        for tree in ("probes", "holdout"):
            if not self.requests or (self.requests <= len(changes) and changes[self.requests - 1] == tree):
                append(self.root / "conformance" / tree / "Foundation/NSSet" / (tree + ".swift"), tree)
        append(self.root / "memo", "unrelated")
        if scenario.get("otherArea"):
            append(self.root / "conformance/probes/Foundation/NSSetOther/other.swift", "changed")
        self.git("add", "--", "conformance", "memo")
        if self.requests and scenario.get("staged"):
            self.git("commit", "-q", "-m", "author", "--", "memo")
            append(self.root / "conformance/probes/Foundation/NSSet/probes.swift", "staged")
            self.git("add", "--", "conformance")
        else:
            self.git("commit", "-q", "-m", "author")

    def repair_sources(self):
        """Run the real step on a new commit even when no source changed."""
        if not (self.root / ".git").exists():
            self.git("init", "-q", "-b", "main")
        scenario = self.scenario
        missing = scenario["missing"][self.checks - 1]
        probes = {"demo": "original"} if missing is True else missing
        held = scenario.get("held", False)
        for tree in ("probes", "holdout"):
            directory = self.root / "conformance" / tree / "Foundation/NSSet"
            directory.mkdir(parents=True, exist_ok=True)
            for path in directory.iterdir():
                path.unlink()
            if (tree == "holdout") == held:
                for name, source in probes.items():
                    (directory / (name + ".swift")).write_text(source)
        if "companion" in scenario:
            other = scenario["companion"]
            directory = self.root / "conformance" / ("probes" if held else "holdout") / other["area"]
            directory.mkdir(parents=True, exist_ok=True)
            (directory / "companion.swift").write_text(other["sources"][self.checks - 1])
        self.git("add", "--", "conformance")
        self.git("commit", "-q", "--allow-empty", "-m", f"check {self.checks}")
        if scenario.get("dirty") and self.checks > 1:
            append(self.root / scenario["dirty"], "uncommitted")
        output = subprocess.run([os.path.join(HARNESS, "repair-sources")], cwd=self.root, check=True,
                                capture_output=True, text=True, timeout=HANG_LIMIT).stdout.rstrip()
        if any(name in output for name in (probes if held else ["companion"])):
            raise AssertionError("holdout name disclosed")
        return dict(exit=0, output=output, tail=output)

    def check(self):
        scenario = self.scenario
        reports = scenario.get("missing", [])
        missing = False
        if self.authors or scenario.get("parked"):
            if self.checks < len(reports):
                missing = reports[self.checks]
            self.checks += 1
        if self.checks > 10:
            raise AssertionError("unbounded repair loop")
        names = ""
        if scenario.get("held"):
            if "companion" in scenario:
                names = scenario["companion"]["area"] + "/companion\n"
        elif isinstance(missing, dict):
            names = "".join(f"Foundation/NSSet/{name}\n" for name in missing)
        tail = f"{names}missing golden in Foundation/NSSet\ncheck {self.checks}" if missing else "complete"
        return dict(exit=scenario.get("checkExit", 1) if missing else 0, tail=tail, output="first line of report\n" + tail)

    def command(self, directory, command):
        scenario = self.scenario
        if command.startswith("git diff "):
            if "diffReply" in scenario:
                return scenario["diffReply"]
            try:
                self.git(*command.split()[1:])
            except subprocess.CalledProcessError as error:
                if error.returncode != 1:
                    raise
                return dict(exit=1)
            return dict(exit=0)
        if command.startswith("git rev-parse "):
            if "treeReply" in scenario:
                return scenario["treeReply"]
            output = self.git(*command.split()[1:]).rstrip()
            return dict(exit=0, output=output, tail=output)
        if command.startswith("harness/oracle-request"):
            if self.requests >= 15:
                raise AssertionError("unbounded request loop")
            self.requests += 1
            job = f"job-{self.requests}"
            result = dict(id=job, probes=[], error=scenario.get("runError"))
            repeated = scenario.get("repeatedStops", {}).get(self.requests)
            if repeated:
                result.update(error=repeated, repeated_failure=True)
            if not scenario.get("publicOnly"):
                result["holdout_result"] = f"oracle/results/conformance/holdout/{job}.json"
                if result["error"] is not None:
                    result["error"] = "the job stopped; why is in the result " + result["holdout_result"]
            elif "probeErrors" in scenario:
                result["probes"] = scenario["probeErrors"][self.requests - 1]
            output = json.dumps(scenario.get("oracleReply", result), indent=1)
            exits = scenario.get("exits", [])
            code = exits[self.requests - 1] if self.requests <= len(exits) else scenario["oracleExit"]
            return dict(exit=code, output=output, tail=output)
        if "harness/commit-goldens" in command:
            return dict(exit=scenario["commitExit"], tail="commit")
        if command == CHECK:
            return self.check()
        if command == SOURCES:
            return scenario["sourceReply"] if "sourceReply" in scenario else self.repair_sources()
        if command.startswith("../../harness/findings-holdout "):
            expected = command.split()[1]
            return dict(exit=0, json=json.dumps(dict(count=int(expected != "09612b07b5ecb5a5"),
                                                     digest=expected, holdout=[])))
        if command == "../../harness/carrier-areas":
            return dict(exit=0, json='{"sources":false,"listed":[]}')
        return super().command(directory, command)

    def oracle_refusals(self, directory, ran):
        def load_sealed(path):
            job = f"job-{self.requests}"
            if path != f"oracle/results/conformance/holdout/{job}.json":
                raise AssertionError("unexpected sealed result path")
            reports = self.scenario.get("probeErrors")
            result = dict(id=job, exit=ran["exit"], error=self.scenario.get("runError"),
                          probes=reports[self.requests - 1] if reports else [])
            repeated = self.scenario.get("repeatedStops", {}).get(self.requests)
            if repeated:
                result.update(error=repeated, repeated_failure=True)
            return result

        return oracle_probe_errors(ran, load_sealed, lambda detail: "sealedExample" in detail)

    def answer(self, role, prompt):
        scenario = self.scenario
        if role == "nashi-probe-author":
            if "discardFailure" in scenario:
                return dict(unmet=scenario["discardFailure"])
            if "exits" in scenario or scenario["oracleExit"] == 2:
                self.commit_repair()
            replies = scenario.get("replies", [])
            areas = replies[self.authors] if self.authors < len(replies) else scenario["areas"]
            self.authors += 1
            return dict(summary="s", areas=areas)
        if role == "nashi-implementer" and scenario.get("cleanWork"):
            return dict(summary="s", probeFindings=[])
        if role == "nashi-reviewer" and scenario.get("review"):
            scenario["review"] = False  # The next reviewer sees the repair.
            return dict(findings=[dict(file="docs/spec/Foundation/NSSet.md", problem="add coverage",
                                       mustFix=True, where="probe")])
        return super().answer(role, prompt)

    def follow(self, name, args):
        if self.scenario.get("follow") or args.get("refused"):
            return super().follow(name, args)
        return dict(status="landed")


ARGS = {"id": "Foundation/NSSet", "kind": "fix", "goal": "g", "milestone": 4}


def workflows_with_oracle_requests():
    found = []
    for name in sorted(os.listdir(WORKFLOWS)):
        if name.endswith(".py"):
            with open(os.path.join(WORKFLOWS, name)) as f:
                if ORACLE in f.read():
                    found.append(os.path.join(WORKFLOWS, name))
    return found


def run_workflow(path, scenario, args=ARGS):
    with tempfile.TemporaryDirectory() as tmp:
        return OracleSteps(path, Path(tmp), scenario).run(args)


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
        self.assertEqual(names, ["area.py", "fix.py"])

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
        requests = self.check(os.path.join(WORKFLOWS, "fix.py"), 1)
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
                stripped = re.sub(r"committed = .*harness/commit-goldens.*", 'committed = {"exit": 0}', source)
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
    finish = [work, "nashi-reviewer", "../../harness/findings-holdout 09612b07b5ecb5a5",
              "harness/preland-lints " + area, "harness/land " + area]
    request = [ORACLE + area, COMMIT + "4 " + area, CHECK]
    warning = ("The previous repair changed nothing of this failure. Each named probe must be changed, "
               "discarded with `tools/conform --discard` when allowed below, or answered with the reason it cannot be.")

    def test_cache_discard_diagnostic_becomes_the_stuck_reason(self):
        diagnostic = ("conform: harness/oracle-daemon --forget ended with status 1 "
                      "(nothing was forgotten: the cache entry is not JSON)")
        for kind in ("area", "fix"):
            with self.subTest(kind=kind):
                result, _, prompts = self.run_item(kind, [], discardFailure=diagnostic)
                self.assertEqual((result["status"], result["reason"]), ("stuck", diagnostic))
                self.assertIn("If a cache failure blocks a discard, include the full diagnostic from tools/conform in unmet.",
                              prompts[0])

    def test_probe_errors_return_to_author_until_the_same_probe_is_refused(self):
        first = dict(id=self.area + "/example", holdout=False, status="error", detail="invalid recorded value")
        other = dict(first, id=self.area + "/another", detail="missing value")
        again = dict(first, detail="still invalid after repair")
        for kind in ("area", "fix"):
            with self.subTest(kind=kind):
                result, steps, prompts = self.run_item(kind, [], publicOnly=True, exits=[4, 4, 4],
                    probeErrors=[[first], [other], [again]], repairs=["probes", "probes"])
                self.assertEqual(steps, [self.author, ORACLE + self.area] * 3)
                self.assertIn(first["id"] + ": " + first["detail"], prompts[1])
                self.assertIn(other["id"] + ": " + other["detail"], prompts[2])
                self.assertEqual(result["status"], "stuck")
                self.assertIn(again["id"] + ": " + again["detail"], result["reason"])

    def test_mixed_probe_errors_expose_only_the_sealed_result_path_for_holdout(self):
        public = dict(id=self.area + "/example", holdout=False, status="error", detail="invalid recorded value")
        held = dict(id=self.area + "/sealedExample", holdout=True, status="error", detail="private diagnostic")
        another = dict(held, id=self.area + "/sealedOther")
        for kind in ("area", "fix"):
            with self.subTest(kind=kind):
                result, steps, prompts = self.run_item(kind, [], exits=[4, 4, 4],
                    probeErrors=[[public, held], [another], [held]])
                self.assertEqual(steps, [self.author, ORACLE + self.area] * 3)
                self.assertIn(public["id"] + ": " + public["detail"], prompts[1])
                self.assertIn("oracle/results/conformance/holdout/job-1.json", prompts[1].splitlines())
                self.assertIn("oracle/results/conformance/holdout/job-2.json", prompts[2].splitlines())
                self.assertEqual(result["status"], "stuck")
                self.assertIn("oracle/results/conformance/holdout/job-3.json", result["reason"])
                for output in (prompts[1], prompts[2], result["reason"]):
                    self.assertNotIn(held["id"], output)
                    self.assertNotIn(another["id"], output)
                    self.assertNotIn(held["detail"], output)

    def test_probe_error_repair_can_land_after_the_next_request_succeeds(self):
        for kind in ("area", "fix"):
            for held in (False, True):
                with self.subTest(kind=kind, held=held):
                    probe = dict(id=self.area + "/example", holdout=held, status="error", detail="invalid value")
                    result, steps, _ = self.run_item(kind, [False], publicOnly=not held, exits=[4, 0],
                        probeErrors=[[probe], []])
                    self.assertEqual(steps, [self.author, ORACLE + self.area, self.author] + self.request + self.finish)
                    self.assertEqual(result["status"], "landed")

    def test_oracle_failure_without_probe_errors_keeps_its_diagnostic(self):
        for kind in ("area", "fix"):
            with self.subTest(kind=kind):
                result, steps, _ = self.run_item(kind, [], publicOnly=True, exits=[4],
                    oracleReply=dict(id="job", probes=[], error="the run itself failed"))
                self.assertEqual(steps, [self.author, ORACLE + self.area])
                self.assertEqual(result["status"], "stuck")
                self.assertIn("oracle-refused (exit 4)", result["reason"])
                self.assertIn("the run itself failed", result["reason"])

    def test_stopped_run_with_undecided_probes_keeps_its_diagnostic(self):
        error = "the run itself failed"
        for kind in ("area", "fix"):
            for held in (False, True):
                with self.subTest(kind=kind, held=held):
                    probe = dict(id=self.area + "/example", holdout=held, status="error",
                                 detail="the run stopped before this probe was decided")
                    result, steps, prompts = self.run_item(kind, [], publicOnly=not held, exits=[4],
                        probeErrors=[[probe]], runError=error)
                    self.assertEqual(steps, [self.author, ORACLE + self.area])
                    self.assertEqual(len(prompts), 1)
                    self.assertEqual(result["status"], "stuck")
                    self.assertEqual(result["_end_kind"], "outside")
                    self.assertIn("oracle-refused (exit 4)", result["reason"])
                    if held:
                        self.assertIn("the job stopped; why is in the result oracle/results/conformance/holdout/job-1.json",
                                      result["reason"])
                        self.assertNotIn(probe["id"], result["reason"])
                        self.assertNotIn(probe["detail"], result["reason"])
                    else:
                        self.assertIn(error, result["reason"])

    def test_repeated_failure_stop_is_repaired_and_the_area_requested_again(self):
        for kind in ("area", "fix"):
            for held in (False, True):
                with self.subTest(kind=kind, held=held):
                    failure = "crash" if kind == "area" else "build_error"
                    message = ("20 consecutive probes ended the host with the same message:\nProbeKit: repeated failure"
                               if failure == "crash" else
                               "20 consecutive probes failed to build with the same message:\nerror: repeated failure")
                    probes = [dict(id=self.area + "/failure%02d" % n, holdout=held,
                                   status=failure, detail="repeated failure") for n in range(20)]
                    undecided = dict(id=self.area + "/later", holdout=held, status="error",
                                     detail="the run stopped before this probe was decided")
                    next_failures = [dict(probe, id=self.area + "/next%02d" % n) for n, probe in enumerate(probes[1:])]
                    next_failures.insert(0, dict(undecided, status=failure, detail="repeated failure"))
                    result, steps, prompts = self.run_item(kind, [False], publicOnly=not held, exits=[4, 4, 0],
                        repeatedStops={1: message, 2: message}, probeErrors=[[*probes, undecided], next_failures, []])
                    self.assertEqual(steps, [self.author, ORACLE + self.area, HEAD, self.author,
                                             ORACLE + self.area, HEAD, DIFF, self.author] + self.request + self.finish)
                    self.assertEqual(result["status"], "landed")
                    self.assertIn("The undecided probes still need to run", prompts[1])
                    self.assertIn("oracle/results/" + ("conformance/holdout/" if held else "") + "job-1.json", prompts[1])
                    if held:
                        self.assertNotIn(message, prompts[1])
                    else:
                        self.assertIn(message, prompts[1])
                    self.assertNotIn(undecided["id"], prompts[1])

    def test_repetition_stop_allows_same_ids_after_committed_probe_repair(self):
        build = "20 consecutive probes failed to build with the same message:\nerror: repeated failure"
        crash = "20 consecutive probes ended the host with the same message:\nProbeKit: new failure"
        for kind in ("area", "fix"):
            for held in (False, True):
                with self.subTest(kind=kind, held=held):
                    probes = [dict(id=self.area + "/failure%02d" % n, holdout=held, status="build_error",
                                   detail="repeated failure") for n in range(20)]
                    crashes = [dict(probe, status="crash", detail="new failure") for probe in probes]
                    result, steps, prompts = self.run_item(kind, [False], publicOnly=not held, exits=[4, 4, 0],
                        repeatedStops={1: build, 2: crash}, probeErrors=[probes, crashes, []],
                        repairs=["holdout" if held else "probes"] * 2)
                    self.assertEqual(steps, [self.author, ORACLE + self.area, HEAD, self.author,
                                             ORACLE + self.area, HEAD, DIFF, self.author] + self.request + self.finish)
                    self.assertEqual(result["status"], "landed")
                    self.assertNotIn(self.warning, prompts[2])
                    if not held:
                        self.assertIn(crash, prompts[2])

    def test_repetition_stop_warns_then_stops_after_two_unchanged_repairs(self):
        message = "20 consecutive probes failed to build with the same message:\nerror: repeated failure"
        for kind in ("area", "fix"):
            for held in (False, True):
                with self.subTest(kind=kind, held=held):
                    probes = [dict(id=self.area + "/failure%02d" % n, holdout=held, status="build_error",
                                   detail="repeated failure") for n in range(20)]
                    result, steps, prompts = self.run_item(kind, [], publicOnly=not held, exits=[4, 4, 4],
                        repeatedStops={1: message, 2: message, 3: message}, probeErrors=[probes] * 3)
                    self.assertEqual(steps, [self.author, ORACLE + self.area, HEAD, self.author,
                                             ORACLE + self.area, HEAD, DIFF, self.author,
                                             ORACLE + self.area, HEAD, DIFF])
                    self.assertEqual(result["status"], "stuck")
                    self.assertIn("committed probe trees unchanged", result["reason"])
                    self.assertNotIn(self.warning, prompts[1])
                    self.assertIn(self.warning, prompts[2])

    def test_stopped_sealed_result_with_null_printed_error_remains_a_run_failure(self):
        path = "oracle/results/conformance/holdout/job-1.json"
        probe = dict(id=self.area + "/example", holdout=True, status="error",
                     detail="the run stopped before this probe was decided")
        for kind in ("area", "fix"):
            with self.subTest(kind=kind):
                result, steps, prompts = self.run_item(kind, [], exits=[4], probeErrors=[[probe]],
                    runError="the run itself failed", oracleReply=dict(id="job-1", probes=[], error=None,
                                                                         holdout_result=path))
                self.assertEqual(steps, [self.author, ORACLE + self.area])
                self.assertEqual(len(prompts), 1)
                self.assertEqual(result["status"], "stuck")
                self.assertEqual(result["_end_kind"], "outside")
                self.assertIn("oracle-refused (exit 4)", result["reason"])
                self.assertIn(path, result["reason"])
                self.assertNotIn(probe["id"], result["reason"])
                self.assertNotIn(probe["detail"], result["reason"])

    def run_item(self, kind, missing, **options):
        scenario = dict(oracleExit=1, commitExit=0, areas=[self.area], follow=True,
                        cleanWork=kind == "area", missing=missing)
        scenario.update(options)
        out = run_workflow(os.path.join(WORKFLOWS, kind + ".py"), scenario, dict(ARGS, kind=kind))
        events = out["events"]
        for event in events:
            if event.get("command", "").startswith("git diff "):
                event["command"] = re.sub(r" [0-9a-f]{40,64} [0-9a-f]{40,64} ", " BEFORE AFTER ", event["command"])
            if event.get("command") in (CHECK, SOURCES, HEAD, DIFF):
                self.assertEqual(event["dir"], ".worktrees/Foundation_NSSet")
            if event["type"] != self.author:
                self.assertNotIn("oracle/results/", event.get("prompt", ""))
                self.assertNotIn("first line of report", event.get("prompt", ""))
        steps = [e.get("command", e["type"]) for e in events if e["type"] != "workflow"]
        prompts = [e["prompt"] for e in events if e["type"] == self.author]
        start = CHECK if scenario.get("parked") else self.author
        return out["result"], steps[steps.index(start):], prompts

    def test_refused_tree_repaired_until_accepted_then_committed_and_checked(self):
        for kind in ("area", "fix"):
            for public in (False, True):
                with self.subTest(kind=kind, public=public):
                    changes = ["probes", "holdout", "probes", "holdout"]
                    result, steps, prompts = self.run_item(kind, [False], publicOnly=public,
                                                           exits=[2] * 5 + [0], repairs=changes)
                    self.assertEqual(steps, [self.author, ORACLE + self.area, HEAD, self.author]
                                     + [ORACLE + self.area, HEAD, DIFF, self.author] * 4
                                     + self.request + self.finish)
                    self.assertEqual(result["status"], "landed")
                    self.assertEqual(len(prompts), 6)
                    for i, prompt in enumerate(prompts[1:], 1):
                        path = "oracle/results/" + ("" if public else "conformance/holdout/") + "job-%d.json" % i
                        self.assertEqual([line for line in prompt.splitlines() if line.startswith("oracle/results/")], [path])
                        self.assertIn("If the error points to a declaration report, read it in the item worktree.", prompt)
                        self.assertIn("Never delete a probe by hand", prompt)
                        self.assertIn("tools/conform --discard", prompt)

    def test_third_refusal_after_only_memo_commits_and_staged_probe_stops(self):
        for kind in ("area", "fix"):
            with self.subTest(kind=kind):
                result, steps, prompts = self.run_item(kind, [], exits=[2] * 3, staged=True)
                attempt = [self.author, ORACLE + self.area, HEAD]
                self.assertEqual(steps, attempt + (attempt + [DIFF]) * 2)
                self.assertEqual(len(prompts), 3)
                self.assertNotIn(self.warning, prompts[1])
                self.assertIn(self.warning, prompts[2].splitlines())
                self.assertIn("oracle/results/conformance/holdout/job-2.json", prompts[2].splitlines())
                self.assertEqual((result["status"], result["reason"]),
                                 ("stuck", "oracle refused Foundation/NSSet again, committed probe trees unchanged"))

    def test_no_commit_retries_refusals_and_respects_the_next_status(self):
        for kind in ("area", "fix"):
            for exit_code, status in ((2, "stuck"), (3, "stuck"), (4, "stuck"), (5, "stuck"), (6, "waiting-for-oracle")):
                with self.subTest(kind=kind, exit=exit_code):
                    result, steps, prompts = self.run_item(kind, [], exits=[2, exit_code, 2], noCommit=True)
                    attempt = [self.author, ORACLE + self.area]
                    extra = [HEAD, DIFF] + attempt + [HEAD, DIFF] if exit_code == 2 else []
                    self.assertEqual(steps, attempt + [HEAD] + attempt + extra)
                    self.assertEqual(len(prompts), 3 if exit_code == 2 else 2)
                    self.assertEqual(result["status"], status)

    def test_committed_change_after_warning_starts_a_new_refusal_streak(self):
        result, steps, prompts = self.run_item("fix", [False], exits=[2, 2, 2, 2, 0],
                                               repairs=[None, "probes", None, "holdout"])
        attempt = [self.author, ORACLE + self.area, HEAD]
        self.assertEqual(steps, attempt + (attempt + [DIFF]) * 3 + [self.author] + self.request + self.finish)
        self.assertEqual([self.warning in prompt for prompt in prompts], [False, False, True, False, True])
        self.assertEqual(result["status"], "landed")

    def test_commits_in_another_area_do_not_repair_a_refusal(self):
        result, steps, prompts = self.run_item("fix", [], exits=[2] * 3, otherArea=True)
        attempt = [self.author, ORACLE + self.area, HEAD]
        self.assertEqual(steps, attempt + (attempt + [DIFF]) * 2)
        self.assertEqual([self.warning in prompt for prompt in prompts], [False, False, True])
        self.assertEqual((result["status"], result["reason"]),
                         ("stuck", "oracle refused Foundation/NSSet again, committed probe trees unchanged"))

    def test_fix_retries_only_the_refused_area_and_keeps_the_accepted_results(self):
        other = "Foundation/NSArray"
        result, steps, prompts = self.run_item("fix", [True, False], exits=[0, 2, 1, 0],
                                               replies=[[self.area, other], [], [self.area]])
        self.assertEqual(steps, [self.author, ORACLE + self.area, COMMIT + "4 " + self.area,
                                 ORACLE + other, HEAD, self.author, ORACLE + other, COMMIT + "4 " + other,
                                 CHECK, SOURCES, self.author] + self.request + self.finish)
        self.assertEqual(result["status"], "landed")
        self.assertIn("oracle/results/conformance/holdout/job-2.json", prompts[1])
        self.assertEqual([line for line in prompts[2].splitlines() if line.startswith("oracle/results/")],
                         ["oracle/results/conformance/holdout/job-1.json", "oracle/results/conformance/holdout/job-3.json"])

    def test_no_repair_without_a_result_or_a_valid_tree_snapshot(self):
        for kind in ("area", "fix"):
            for reply in ({}, {"id": "job", "holdout_result": ""}):
                with self.subTest(kind=kind, reply=reply):
                    result, steps, _ = self.run_item(kind, [], exits=[2], oracleReply=reply)
                    self.assertEqual(steps, [self.author, ORACLE + self.area])
                    self.assertEqual(result["status"], "stuck")
                    self.assertIn("oracle-refused (exit 2)", result["reason"])
            for reply in ({"exit": 1}, {"exit": 0, "output": "invalid"}):
                with self.subTest(kind=kind, reply=reply):
                    result, steps, _ = self.run_item(kind, [], exits=[2], treeReply=reply)
                    self.assertEqual(steps, [self.author, ORACLE + self.area, HEAD])
                    self.assertEqual(result["status"], "stuck")
                    self.assertIn("git rev-parse", result["reason"])
            result, steps, _ = self.run_item(kind, [], exits=[2, 2], diffReply={"exit": 128})
            self.assertEqual(steps, [self.author, ORACLE + self.area, HEAD] * 2 + [DIFF])
            self.assertEqual(result["status"], "stuck")
            self.assertIn("git diff", result["reason"])

    def test_exit_one_repairs_then_rechecks_before_work_review_and_land(self):
        for kind in ("area", "fix"):
            for public in (False, True):
                with self.subTest(kind=kind, public=public):
                    result, steps, prompts = self.run_item(kind, [True, False], publicOnly=public)
                    self.assertEqual(steps, [self.author] + self.request + [SOURCES, self.author] + self.request + self.finish)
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

    def assert_repair(self, prompt, check, job, names=()):
        report = "first line of report\n" + "".join(self.area + "/" + name + "\n" for name in names)
        report += "missing golden in Foundation/NSSet\ncheck %d" % check
        self.assertIn("tools/conform --goldens:\n" + report + "\n", prompt)
        self.assertIn("Discard each quarantined probe from the request.", prompt)
        self.assertIn("tools/conform --discard", prompt)
        expected = ["oracle/results/conformance/holdout/job-%d.json" % job] if job else []
        self.assertEqual([line for line in prompt.splitlines() if line.startswith("oracle/results/")], expected)
        if not job:
            self.assertIn("No oracle request has run yet.", prompt)

    def test_four_sets_at_start_work_and_review_each_get_a_repair(self):
        batch = [self.author] + self.request
        repair = [SOURCES] + batch
        for kind in ("area", "fix"):
            with self.subTest(kind=kind):
                parked = kind == "fix"
                missing = [{"first": "a"}, {"second": "a"}, False, {"third": "a"}, False, {"fourth": "a"}, False]
                result, steps, prompts = self.run_item(kind, missing, parked=parked, cleanWork=False, review=True)
                start = [CHECK] if parked else batch
                reviews = [s for s in steps if s.startswith("../../harness/findings-holdout ")]
                self.assertEqual(len(reviews), 2, result)
                self.assertRegex(reviews[0], r"^\.\./\.\./harness/findings-holdout [0-9a-f]{16}$")
                routing = reviews[:1] + (["../../harness/carrier-areas"] if parked else [])
                self.assertEqual(steps, start + repair * 2 + [self.work] + batch + repair +
                                 [self.work, "nashi-reviewer"] + routing + batch + repair +
                                 self.finish)
                self.assertEqual((result["status"], result["reason"]), ("landed", "abc"))
                offset = 0 if parked else 1
                self.assertIn("a probe is wrong", prompts[offset + 2])
                self.assertIn("add coverage", prompts[offset + 4])
                for check, name in ((1, "first"), (2, "second"), (4, "third"), (6, "fourth")):
                    self.assert_repair(prompts[offset + check - 1], check, check - int(parked), [name])

    def test_three_committed_changes_of_one_probe_get_a_fourth_repair(self):
        for kind in ("area", "fix"):
            with self.subTest(kind=kind):
                result, steps, prompts = self.run_item(kind, [{"same": s} for s in ("a", "b", "c", "a")] + [False])
                batch = [self.author] + self.request
                self.assertEqual(steps, batch + ([SOURCES] + batch) * 4 + self.finish)
                for i in range(1, 5):
                    self.assert_repair(prompts[i], i, i, ["same"])
                self.assertEqual((result["status"], result["reason"]), ("landed", "abc"))

    def assert_unchanged(self, result, label):
        self.assertEqual(result["status"], "stuck")
        self.assertEqual(result["reason"], "golden still missing after repair, committed area trees unchanged for " + label)
        self.assertNotIn("oracle/results/", result["reason"])
        self.assertNotIn("first line of report", result["reason"])

    def test_changed_and_added_probes_let_an_unchanged_probe_get_another_repair(self):
        for kind in ("area", "fix"):
            with self.subTest(kind=kind):
                missing = [{"changed": "a", "same": "b"}, {"changed": "c", "same": "b", "added": "d"}, False]
                result, steps, prompts = self.run_item(kind, missing, dirty="conformance/probes/Foundation/NSSet/same.swift")
                batch = [self.author] + self.request
                self.assertEqual(steps, batch + ([SOURCES] + batch) * 2 + self.finish)
                self.assert_repair(prompts[1], 1, 1, ["changed", "same"])
                self.assert_repair(prompts[2], 2, 2, ["changed", "same", "added"])
                self.assertEqual((result["status"], result["reason"]), ("landed", "abc"))

    def test_only_another_probe_of_the_area_changes_each_repair(self):
        for kind in ("area", "fix"):
            for held in (False, True):
                with self.subTest(kind=kind, held=held):
                    companion = dict(area=self.area, sources=["a", "b", "c", "a"])
                    result, steps, prompts = self.run_item(kind, [{"same": "s"}] * 4 + [False],
                                                           held=held, companion=companion)
                    batch = [self.author] + self.request
                    self.assertEqual(steps, batch + ([SOURCES] + batch) * 4 + self.finish)
                    for i in range(1, 5):
                        self.assert_repair(prompts[i], i, i, ["companion" if held else "same"])
                    self.assertEqual((result["status"], result["reason"]), ("landed", "abc"))

    def test_only_a_probe_of_another_area_changes_and_the_run_stops(self):
        for kind in ("area", "fix"):
            with self.subTest(kind=kind):
                # After one productive repair only the other area's probe changes.
                companion = dict(area="Foundation/NSSetOther", sources=["a", "b", "c", "d"])
                missing = [{"same": "s"}] + [{"same": "s", "sibling": "new"}] * 3
                result, steps, prompts = self.run_item(kind, missing, companion=companion,
                                                       dirty="conformance/probes/Foundation/NSSet/same.swift")
                self.assertEqual(steps, ([self.author] + self.request + [SOURCES]) * 4)
                self.assert_repair(prompts[1], 1, 1, ["same"])
                self.assert_repair(prompts[2], 2, 2, ["same", "sibling"])
                self.assert_repair(prompts[3], 3, 3, ["same", "sibling"])
                self.assertNotIn(self.warning, prompts[2])
                self.assertIn(self.warning + " Repeated: Foundation/NSSet/same, Foundation/NSSet/sibling", prompts[3].splitlines())
                self.assert_unchanged(result, self.area + "/same")

    def test_distinct_holdout_probes_in_one_area_each_get_their_own_repair(self):
        missing = [{"scratch_one": "a"}] + [{"scratch_two": "a"}] * 3
        result, steps, prompts = self.run_item("area", missing, held=True)
        self.assertEqual(steps, ([self.author] + self.request + [SOURCES]) * 4)
        for i in (1, 2, 3):
            self.assert_repair(prompts[i], i, i)
        self.assertNotIn(self.warning, prompts[2])
        self.assertIn(self.warning + " Repeated: " + self.area, prompts[3].splitlines())
        self.assertNotIn("scratch_two", prompts[3])
        self.assert_unchanged(result, self.area)

    def test_no_repair_on_a_failed_empty_malformed_or_duplicate_source_report(self):
        line = "a" * 64 + " " + self.area + "/probe"
        for reply in ({"exit": 1, "output": line}, {"exit": 0}, {"exit": 0, "output": ""},
                      {"exit": 0, "output": line + "\ninvalid"}, {"exit": 0, "output": line + "\n" + line},
                      {"exit": 0, "output": line + "\n" + "b" * 64 + " " + self.area + "/probe"}):
            with self.subTest(reply=reply):
                result, steps, _ = self.run_item("area", [True], sourceReply=reply)
                self.assertEqual(steps, [self.author] + self.request + [SOURCES])
                self.assertEqual((result["status"], result["reason"]), ("stuck", "harness/repair-sources gave no valid answer"))

    def test_no_area_from_the_findings_author_or_repair_author_still_checks(self):
        for kind in ("area", "fix"):
            with self.subTest(kind=kind):
                # In area the first author always triggers the item's own oracle request.
                initial = kind == "area"
                result, steps, prompts = self.run_item(kind, [False] * initial + [{"same": "a"}] * 3, cleanWork=False,
                                                       replies=[[self.area]] * initial + [[]] * 3)
                before = [self.author] + self.request + [self.work] if initial else []
                self.assertEqual(steps, before + [self.author, CHECK, SOURCES] * 3)
                self.assert_repair(prompts[-2], 1 + initial, int(initial), ["same"])
                self.assert_repair(prompts[-1], 2 + initial, int(initial), ["same"])
                self.assertNotIn(self.warning, prompts[-2])
                self.assertIn(self.warning + " Repeated: " + self.area + "/same", prompts[-1].splitlines())
                self.assert_unchanged(result, self.area + "/same")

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
                                 ORACLE + other, COMMIT + "4 " + other, CHECK, SOURCES,
                                 self.author] + self.request + self.finish)
        for job in ("job-1", "job-2"):
            self.assertIn("oracle/results/conformance/holdout/" + job + ".json", prompts[1])
        self.assertEqual(result["status"], "landed")

    def test_exit_zero_cannot_override_a_missing_golden(self):
        for kind in ("area", "fix"):
            with self.subTest(kind=kind):
                result, steps, _ = self.run_item(kind, [True, False], oracleExit=0)
                self.assertEqual(steps, [self.author] + self.request + [SOURCES, self.author] + self.request + self.finish)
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


class RequestCaseTest(unittest.TestCase):
    """The real requester in an isolated repository. The stand-in daemon leaves evidence if started."""

    def setUp(self):
        tmp = tempfile.TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        self.root = Path(tmp.name)
        subprocess.run(["git", "init", "-q", "-b", "main"], cwd=self.root, check=True)
        for tool in ("harness/oracle-request", "tools/gen-registry", "toolchain/SWIFT_VERSION"):
            (self.root / tool).parent.mkdir()
            shutil.copy2(Path(ROOT) / tool, self.root / tool)
        (self.root / "harness/env.sh").touch()
        daemon = self.root / "harness/oracle-daemon"
        daemon.write_text("#!/bin/sh\ntouch started || exit 2\nexit 1\n")
        daemon.chmod(0o755)
        self.area = "Alpha/Beta"
        self.public = self.root / "conformance/probes" / self.area
        self.held = self.root / "conformance/holdout" / self.area
        for directory in (self.public, self.held):
            directory.mkdir(parents=True)
        (self.public / "Lookup.swift").touch()
        (self.root / "conformance/probes/Alpha/Gamma").mkdir()
        (self.root / "conformance/probes/Alpha/Gamma/other.swift").touch()

    def test_preflight_refuses_before_publication_even_outside_requested_area(self):
        for directory in (self.public, self.held):
            twin = directory / "LOOKUP.swift"
            twin.touch()
            for args in (["--area", self.area], ["--area", "Alpha/Gamma"], ["Alpha/Gamma/other"]):
                with self.subTest(held=directory == self.held, args=args):
                    ran = subprocess.run(["harness/oracle-request", "--timeout", "2", *args], cwd=self.root,  # limit: refused before it waits
                                         capture_output=True, text=True, timeout=HANG_LIMIT)
                    self.assertFalse((self.root / "started").exists())
                    self.assertEqual(list((self.root / "oracle/queue").iterdir()), [])
                    self.assertEqual((ran.returncode, ran.stderr), (2, ""))
                    result = json.loads(ran.stdout)
                    self.assertEqual((result["ok"], result["exit"], result["probes"]), (False, 2, []))
                    saved = self.root / "oracle/results" / (result["id"] + ".json")
                    self.assertEqual(json.loads(saved.read_text()), result)
                    self.assertIn(self.area, result["error"])
                    if directory == self.held:
                        self.assertIn("conformance/holdout", result["error"])
                        self.assertNotIn("lookup", (ran.stdout + ran.stderr).casefold())
                    else:
                        for name in ("Lookup", "LOOKUP"):
                            self.assertIn(self.area + "/" + name, result["error"].split())
            twin.unlink()

    def test_clashing_declarations_refused_before_queuing_with_a_saved_repair_result(self):
        (self.public / "Lookup.swift").write_text("final class SameHelper {}")
        (self.held / "Another.swift").write_text("struct SameHelper {}")
        ran = subprocess.run(["harness/oracle-request", "--area", self.area, "--timeout", "2"], cwd=self.root,  # limit: refused before it waits
                             capture_output=True, text=True, timeout=HANG_LIMIT)
        self.assertFalse((self.root / "started").exists())
        self.assertEqual(list((self.root / "oracle/queue").iterdir()), [])
        self.assertEqual((ran.returncode, ran.stderr), (2, ""))
        result = json.loads(ran.stdout)
        self.assertEqual((result["ok"], result["exit"], result["probes"]), (False, 2, []))
        saved = self.root / "oracle/results" / (result["id"] + ".json")
        self.assertEqual(json.loads(saved.read_text()), result)
        for secret in ("Lookup", "Another", "SameHelper"):
            self.assertNotIn(secret, ran.stdout + ran.stderr)
        self.assertRegex(result["error"], r"^gen-registry: Alpha/Beta: see conformance/holdout/\.[\w-]+\.txt\Z")
        report = self.root / result["error"].split()[-1]
        self.assertEqual(report.read_text(), "Alpha/Beta: conflicting top-level name 'SameHelper' "
                         "in Alpha/Beta/Another and Alpha/Beta/Lookup\n")

    def test_broken_registry_does_not_publish_or_start_a_repair(self):
        # tools/gen-registry, --check report version 1.
        for body in ("", "print('gen-registry: OK 1 probes')\nraise SystemExit(3)",
                     "import sys\nprint('bad refusal', file=sys.stderr)\nraise SystemExit(1)"):
            with self.subTest(body=body):
                (self.root / "tools/gen-registry").write_text(body)
                ran = subprocess.run(["harness/oracle-request", "--area", self.area], cwd=self.root,
                                     capture_output=True, text=True, timeout=HANG_LIMIT)
                self.assertEqual((ran.returncode, ran.stdout), (5, ""))
                self.assertIn("tools/gen-registry --check gave no valid answer", ran.stderr)
                self.assertFalse((self.root / "started").exists())
                self.assertEqual(list((self.root / "oracle/queue").iterdir()), [])
                self.assertEqual(list((self.root / "oracle/results").iterdir()), [])

    def test_empty_area_still_has_no_result(self):
        ran = subprocess.run(["harness/oracle-request", "--area", "Alpha/Empty"], cwd=self.root,
                             capture_output=True, text=True, timeout=HANG_LIMIT)
        self.assertEqual((ran.returncode, ran.stdout), (2, ""))
        self.assertIn("no probe of the area Alpha/Empty", ran.stderr)
        self.assertEqual(list((self.root / "oracle/results").iterdir()), [])


class RepairSourcesTest(unittest.TestCase):
    """harness/repair-sources.md, version 2."""

    def setUp(self):
        tmp = tempfile.TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        self.root = Path(tmp.name)
        self.git("init", "-q", "-b", "main")
        self.public = self.root / "conformance/probes" / ARGS["id"]
        self.held = self.root / "conformance/holdout" / ARGS["id"]
        for directory in (self.public, self.held):
            directory.mkdir(parents=True)
        (self.public / "sample.swift").write_text("original")
        self.git("add", "--", "conformance")
        self.git("commit", "-q", "-m", "probe")

    def git(self, *args):
        return subprocess.run(["git", "-c", "user.name=t", "-c", "user.email=t@example.invalid", *args],
                              cwd=self.root, check=True, capture_output=True, text=True).stdout.strip()

    def sources(self):
        return subprocess.run([os.path.join(HARNESS, "repair-sources")], cwd=self.root,
                              capture_output=True, text=True, timeout=HANG_LIMIT)

    def test_key_uses_head_even_with_a_staged_change_and_ignores_hidden_entries(self):
        (self.public / "sample.swift").write_text("staged")
        self.git("add", "--", "conformance")
        (self.held / ".hidden.swift").touch()
        probe = ARGS["id"] + "/sample"
        tree = self.git("rev-parse", "HEAD:conformance/probes/" + ARGS["id"])
        key = hashlib.sha256((probe + "\0" + tree + "\0").encode()).hexdigest()
        ran = self.sources()
        self.assertEqual((ran.returncode, ran.stderr, ran.stdout), (0, "", key + " " + probe + "\n"))

    def test_both_area_trees_cover_every_committed_file_and_keep_distinct_probe_keys(self):
        for name in ("scratch_one", "scratch_two"):
            (self.held / (name + ".swift")).write_text("same")
        for contents in ("first", "second"):
            (self.held / "support.txt").write_text(contents)
            self.git("add", "--", "conformance")
            self.git("commit", "-q", "-m", "area files")
            area = ARGS["id"]
            public = self.git("rev-parse", "HEAD:conformance/probes/" + area)
            held = self.git("rev-parse", "HEAD:conformance/holdout/" + area)
            expected = []
            for name in ("sample", "scratch_one", "scratch_two"):
                probe = area + "/" + name
                key = hashlib.sha256("\0".join((probe, public, held)).encode()).hexdigest()
                expected.append(key + " " + (probe if name == "sample" else area))
            ran = self.sources()
            self.assertEqual((ran.returncode, ran.stderr, ran.stdout), (0, "", "\n".join(expected) + "\n"))

    def test_no_partial_answer_or_name_on_invalid_or_uncommitted_holdout_source(self):
        path = self.held / "scratch_unusable.swift"
        for kind in ("symlink", "fifo", "directory", "uncommitted", "case"):
            with self.subTest(kind=kind):
                if kind == "symlink":
                    path.symlink_to(self.public / "sample.swift")
                elif kind == "fifo":
                    os.mkfifo(path)
                elif kind == "directory":
                    path.mkdir()
                else:
                    path.touch()
                    if kind == "case":
                        (self.held / "SCRATCH_UNUSABLE.swift").touch()
                        self.git("add", "--", "conformance")
                        self.git("commit", "-q", "-m", "duplicate")
                ran = self.sources()
                self.assertEqual((ran.returncode, ran.stdout), (1, ""))
                self.assertEqual(ran.stderr, "repair-sources: cannot identify the committed probes without goldens\n")
                if kind == "directory":
                    path.rmdir()
                else:
                    path.unlink()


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
                                     cwd=self.root, capture_output=True, text=True, timeout=HANG_LIMIT)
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
        return subprocess.run([COMMIT_GOLDENS, *argv], cwd=self.repo, capture_output=True, text=True, timeout=HANG_LIMIT)

    def head(self):
        return self.git("rev-parse", "HEAD").strip()

    def test_commit_subject_fits_with_the_real_hook(self):
        self.git("config", "core.hooksPath", ".git/hooks")
        shutil.copy2(os.path.join(HARNESS, "git-hooks", "commit-msg"),
                     os.path.join(self.repo, ".git", "hooks", "commit-msg"))
        long_number = "9" * 80
        for number, area, subject in (
            ("4", "Foundation/NSSet", "[M4][conformance] Record the goldens of Foundation/NSSet"),
            ("4", "Foundation/DateComponentsFormatter", "[M4][conformance] Record the goldens"),
            ("4", "Foundation/" + "A" * 189, "[M4][conformance] Record the goldens"),
            (long_number, "Foundation/NSSet", "[M0][conformance] Record the goldens"),
        ):
            with self.subTest(number=number, area=area):
                self.write(f"conformance/goldens/{area}/a.json", number + "\n")
                before = self.head()
                ran = self.commit_goldens(number, area)
                self.assertEqual(ran.returncode, 0, ran.stderr)
                self.assertNotEqual(self.head(), before)
                actual = self.git("log", "-1", "--format=%s").rstrip("\n")
                self.assertEqual(actual, subject)
                self.assertLessEqual(len(actual), 72)
                body = self.git("log", "-1", "--format=%b").splitlines()
                self.assertIn(f"Area: {area}", body)
                self.assertIn(f"Milestone: M{number}", body)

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


class RequestWaitTest(unittest.TestCase):
    """A busy Mac is waited for longer than its longest runs take, and an absent one is not."""

    def test_probes_wait_for_a_busy_mac_for_two_hours(self):
        loader = importlib.machinery.SourceFileLoader("oracle_request_waits", os.path.join(ROOT, "harness", "oracle-request"))
        request = importlib.util.module_from_spec(importlib.util.spec_from_loader(loader.name, loader))
        loader.exec_module(request)
        for argv, timeout in ((["--area", "Foundation/Demo"], 7200), (["Foundation/Demo/a"], 7200), (["--kind", "ping"], 1800),
                              (["--kind", "env"], 1800), (["--area", "Foundation/Demo", "--timeout", "2"], 2)):  # limit: parsed input, nothing waits
            with self.subTest(argv=argv):
                args = request.arguments(argv)
                self.assertEqual((args.timeout, args.unreachable), (timeout, 300))


if __name__ == "__main__":
    unittest.main()
