# SPDX-License-Identifier: Apache-2.0
"""A failure that main has repaired since a landing, and the versions of the answer that says so
(harness/failure-origin.md)."""
import json
import os
import runpy
import subprocess
import sys
import unittest
from pathlib import Path
from types import SimpleNamespace

sys.dont_write_bytecode = True
import test_dispatch as dispatch
import dispatch_watch
from hang_limit import HANG_LIMIT

ITEM, ARGS, write, git = dispatch.ITEM, dispatch.ARGS, dispatch.write, dispatch.git

# The groups and the other fields of the answer of each version, as failure-origin.md names them.
GROUPS = {1: {"item", "main", "varying"},
          2: {"item", "main", "varying", "listed"},
          3: {"item", "main", "varying", "listed", "repaired"}}
FIELDS = {"version", "unavailable", "base_unavailable", "without_replay", "record_error", "replayed",
          "seen_alone", "repeated", "timed", "observations", "unobserved"}


def version_1_reader(answer, signature):
    """What a flow from before the versions takes of an answer, kept small: None where it refuses."""
    remaining = [tuple(unit) for unit in signature]
    for key in ("item", "main", "varying"):
        if not isinstance(answer.get(key), list):
            return None
        for unit in answer[key]:
            if tuple(unit) not in remaining:
                return None
            remaining.remove(tuple(unit))
    if "unavailable" in answer and len(answer["item"]) != len(signature):
        return None
    varying = [tuple(unit) for unit in answer["varying"]]
    for entry in answer.get("unobserved", []):
        if set(entry) != {"unit", "reason"} or tuple(entry["unit"]) not in varying:
            return None
        varying.remove(tuple(entry["unit"]))
    return None if remaining else answer


class Repaired(dispatch.FailureOriginFixture):
    """The stand-in commands also fail what the tree's `fails` file names, and its build fails where
    the tree has `nobuild`, so that the commits of main differ."""
    listed_command = "python3 harness/tests/test_long_run.py"
    case = "test_example (__main__.Runner)"

    def setUp(self):
        super().setUp()
        for command in (self.command, self.build):
            program = self.path / command.split()[0]
            text = program.read_text()
            text = text.replace('case "$0" in\n    tools/build) exit "$BUILD_STATUS" ;;',
                                'case "$0" in\n    tools/build) if [ -f nobuild ]; then echo "boom: error"; exit 3; fi\n'
                                '        exit "$BUILD_STATUS" ;;')
            text = text.replace('for name in $names', 'names=$(echo $names $(cat fails 2>/dev/null || true))\n'
                                'for name in $names')
            write(program, text, 0o755)
            git(self.root, "add", "--", command.split()[0])
        # Each check takes a report and then lets another item change main.
        write(self.path / "check.py", """# SPDX-License-Identifier: Apache-2.0
import json, os, subprocess, sys
from pathlib import Path
queue = Path(os.environ["REPORTS"])
reports = json.loads(queue.read_text())
if reports:
    report, fails = reports.pop(0)
    print(report, end="")
    queue.write_text(json.dumps(reports))
    if fails is not None:
        root = queue.parent.parent
        (root / "fails").write_text(fails)
        subprocess.run(["git", "-C", root, "add", "--", "fails"], check=True)
        subprocess.run(["git", "-C", root, "commit", "-qm", "repair main", "--", "fails"], check=True)
    sys.exit(1)
""")
        git(self.root, "add", "--", "check.py")
        git(self.root, "commit", "-qm", "stand-ins that read the tree")

    def commit_main(self, name, text):
        path = self.path / name
        if text is None:
            git(self.root, "rm", "-q", "--", name)
        else:
            write(path, text)
            git(self.root, "add", "--", name)
        git(self.root, "commit", "-qm", "change main", "--", name)

    def start_item(self):
        subprocess.run(["harness/item", "start", ITEM], cwd=self.root, check=True, capture_output=True)

    def unit(self, name, command=None):
        return [command or self.command, f"Foundation/Demo/{name}" if command is None else name]

    def origin(self, records, branch="", main="", version=3, status=1, run_dir=None):
        """harness/failure-origin on a report of these (command, output) records."""
        report = dispatch.CheckSignatureTest.check(records)
        if status != 1:
            report = report.replace("(status 1)", f"(status {status})")
        write(self.wt / ".build/check.out", report)
        self.log.unlink(missing_ok=True)
        env = dict(dispatch.scratch_env(), REPLAYS=str(self.log), BUILD_STATUS="0", ITEM_FAILURES=branch,
                   MAIN_FAILURES=main)
        if run_dir is not None:
            env["NASHI_RUN_DIR"] = str(run_dir)
        arguments = [] if version is None else ["--version", str(version)]
        return subprocess.run(["harness/failure-origin", *arguments, ITEM], cwd=self.root, capture_output=True,
                              text=True, env=env, timeout=HANG_LIMIT)

    def answer(self, *args, **kwargs):
        ran = self.origin(*args, **kwargs)
        self.assertEqual((ran.returncode, ran.stderr), (0, ""))
        return json.loads(ran.stdout)

    def probes(self, *names):
        return [(self.command, "\n".join("FAIL Foundation/Demo/" + name for name in names))]

    def replayed(self):
        """The tree of each run of the probe command: "item", or the commit of a checkout of main."""
        rows = [line.split("|") for line in self.log.read_text().splitlines()]
        return ["item" if row[0] == str(self.wt) else row[1] for row in rows if row[-1] == self.command]


class ReplayOnTheBaseTest(Repaired):
    def broken_base(self):
        """Main breaks `shared`, the item starts there, and main repairs it."""
        self.commit_main("fails", "shared")
        base = git(self.root, "rev-parse", "main").strip()
        self.start_item()
        self.commit_main("fails", "")
        return base, git(self.root, "rev-parse", "main").strip()

    def test_a_failure_of_the_base_that_main_has_repaired_is_named_apart(self):
        base, tip = self.broken_base()
        answer = self.answer(self.probes("shared", "mine"), branch="mine")
        self.assertEqual({key: answer[key] for key in ("item", "main", "varying", "repaired")},
                         {"item": [self.unit("mine")], "main": [], "varying": [], "repaired": [self.unit("shared")]})
        self.assertNotIn("base_unavailable", answer)
        self.assertEqual(self.replayed(), ["item", tip, base])

    def test_failed_base_replay_keeps_its_case_output_and_filters_both_trees(self):
        program = self.command.split()[0]
        script = (self.path / program).read_text()
        self.commit_main(program, script.replace(
            '[ -z "$names" ]',
            'if [ -n "$names" ]; then\n'
            '    echo "case said: diagnostic from $branch"\n'
            '    echo "case said: BaseOnly"\n'
            '    echo "case said: ItemOnly"\n'
            'fi\n'
            '[ -z "$names" ]'))
        self.commit_main("conformance/holdout/Foundation/Demo/BaseOnly.swift", "")
        self.broken_base()
        (self.wt / "conformance/holdout/Foundation/Demo/BaseOnly.swift").unlink()
        write(self.wt / "conformance/holdout/Foundation/Demo/ItemOnly.swift", "")
        git(self.wt, "add", "--", "conformance/holdout/Foundation/Demo/BaseOnly.swift",
            "conformance/holdout/Foundation/Demo/ItemOnly.swift")
        git(self.wt, "commit", "-qm", "change the fixture holdout names")
        run = self.path / "replay-output"
        run.mkdir()
        answer = self.answer(self.probes("shared"), run_dir=run)
        self.assertEqual(answer["repaired"], [self.unit("shared")])
        landing = (self.wt / ".build/check.out").stat().st_mtime_ns
        self.assertEqual((run / f"replay-{landing}-base.txt").read_text().splitlines(),
                         ["$ " + self.command, "case said: diagnostic from HEAD"])

    def test_an_item_that_broke_the_unit_itself_keeps_the_blame(self):
        self.commit_main("fails", "")
        self.start_item()
        self.commit_main("notes", "moved\n")
        answer = self.answer(self.probes("mine"), branch="mine")
        self.assertEqual((answer["item"], "repaired" in answer), ([self.unit("mine")], False))
        self.assertEqual(len(self.replayed()), 3)

    def test_main_that_has_not_moved_gets_no_third_replay(self):
        self.commit_main("fails", "")
        self.start_item()
        tip = git(self.root, "rev-parse", "main").strip()
        answer = self.answer(self.probes("mine"), branch="mine")
        self.assertEqual(answer["item"], [self.unit("mine")])
        self.assertEqual(self.replayed(), ["item", tip])

    def test_a_base_that_cannot_be_replayed_leaves_the_unit_with_the_item_and_says_why(self):
        self.commit_main("nobuild", "")
        self.start_item()
        self.commit_main("nobuild", None)
        answer = self.answer(self.probes("mine"), branch="mine")
        self.assertEqual((answer["item"], answer["base_unavailable"], "repaired" in answer, "unavailable" in answer),
                         ([self.unit("mine")], "base build failed", False, False))

    def test_a_build_that_fails_on_the_base_is_a_repaired_unit(self):
        self.commit_main("nobuild", "")
        self.start_item()
        self.commit_main("nobuild", None)
        answer = self.answer([(self.build, "boom: error")], status=3)
        self.assertEqual((answer["item"], answer["repaired"]), ([], [[self.build, "boom: error"]]))


class AnswerVersionTest(Repaired):
    def all_groups(self):
        """A landing whose units make one of each group."""
        self.commit_main("harness/flaky-tests.txt",
                         f"{self.listed_command}\t{self.case}\tharness/flaky-test_long_run\n")
        self.commit_main("fails", "shared")
        self.start_item()
        self.commit_main("fails", "")
        records = [*self.probes("shared", "mine", "both", "flaky"), (self.listed_command, "FAIL: " + self.case)]
        signature = [self.unit(name) for name in ("shared", "mine", "both", "flaky")]
        return records, [*signature, self.unit(self.case, self.listed_command)]

    def ask(self, records, version):
        # The record of an earlier reading would make the next one run whole commands.
        (self.path / "harness/state/failure-origin" / (self.wt.name + ".json")).unlink(missing_ok=True)
        return self.answer(records, branch="mine both", main="both", version=version)

    def test_each_version_holds_only_the_groups_of_its_form(self):
        records, signature = self.all_groups()
        for version, named in ((None, 1), (1, 1), (2, 2), (3, 3)):
            with self.subTest(version=version):
                answer = self.ask(records, version)
                self.assertLessEqual(set(answer), GROUPS[named] | FIELDS)
                self.assertEqual(set(answer) & set().union(*GROUPS.values()), GROUPS[named])
                self.assertEqual(answer.get("version"), None if named == 1 else named)
                self.assertEqual(sorted(unit for group in GROUPS[named] for unit in answer[group]), sorted(signature))
                self.assertEqual(answer["item"], [self.unit("mine")])
                self.assertEqual(answer["main"], [self.unit("both")])
                moved = {entry["unit"][1]: entry["reason"] for entry in answer.get("unobserved", [])}
                expected = {1: {self.case, "Foundation/Demo/shared"}, 2: {"Foundation/Demo/shared"}, 3: set()}[named]
                self.assertEqual(set(moved), expected)
                self.assertTrue(all(unit in [u[1] for u in answer["varying"]] for unit in moved))
                if "Foundation/Demo/shared" in moved:
                    self.assertIn("already repaired", moved["Foundation/Demo/shared"])

    def test_a_reader_of_version_1_reads_answers_with_and_without_listed_units(self):
        records, signature = self.all_groups()
        self.assertIsNotNone(version_1_reader(self.ask(records, None), signature))
        self.assertIsNotNone(version_1_reader(self.ask(records[:1], None), signature[:-1]))
        # The check of the copy itself: it refuses what has a unit outside its three groups.
        self.assertIsNone(version_1_reader(self.ask(records, 3), signature))

    def test_an_unknown_version_ends_the_script_before_any_replay(self):
        self.start_item()
        for version in ("4", "0", "one", ""):
            with self.subTest(version=version):
                ran = self.origin(self.probes("mine"), version=version)
                self.assertEqual((ran.returncode, ran.stdout), (2, ""))
                self.assertIn("unknown answer version", ran.stderr)
                self.assertFalse(self.log.exists())


class FlowTest(Repaired):
    """The fix flow over the real landing and failure-origin."""

    def checks(self, names, fails):
        return [self.report(names), fails]

    def implementers(self):
        return [call["task"] for call in self.calls() if call["role"] == "implementer"]

    def test_a_refused_answer_is_explained_in_the_log_of_the_run(self):
        write(self.path / "harness/failure-origin", """#!/bin/sh
echo '{"version":4,"item":[],"main":[],"varying":[]}'
""", 0o755)
        git(self.root, "commit", "-qm", "answer in an unknown version", "--", "harness/failure-origin")
        result = self.run_reports([self.checks(["mine"], None)])
        self.assertEqual(result["status"], "stuck", result)
        self.assertEqual(sum(line.endswith(" harness/failure-origin answer refused: unknown answer version")
                             for line in (self.run_dir / "log").read_text().splitlines()), 1)

    def test_the_watch_times_the_replay_that_the_flow_logs(self):
        self.commit_main("fails", "shared")
        result = self.run_reports([self.checks(["shared"], "")])
        self.assertEqual(result["status"], "landed", result)
        log = self.run_dir / "log"
        called = [line for line in log.read_text().splitlines()
                  if " shell start " in line and "harness/failure-origin " in line]
        self.assertEqual(len(called), 1, called)
        _, last, intervals, *_ = dispatch_watch.read_timing(log, 0, False)
        replays = [row for row in intervals if row[0] == "failure-origin"]
        self.assertEqual([row[3] for row in replays], ["0"])
        self.assertTrue(0 < replays[0][1] < replays[0][2] <= last, replays)
        # The question which units are listed replays nothing.
        for asked in ("--listed " + ITEM, "--version 3 --listed " + ITEM):
            self.assertIsNone(dispatch_watch.ORIGIN.search("shell start [.] harness/failure-origin " + asked))

    def test_only_repaired_failures_land_again_without_a_worker(self):
        self.commit_main("fails", "shared")
        result = self.run_reports([self.checks(["shared"], "")])
        self.assertEqual(result["status"], "landed", result)
        self.assertEqual([call["role"] for call in self.calls()], ["implementer", "reviewer"])
        self.assertEqual(len(self.replayed()), 3)

    def test_a_repair_task_names_the_repaired_units_as_not_the_workers(self):
        self.commit_main("fails", "shared")
        result = self.run_reports([self.checks(["shared", "mine"], "")], "mine")
        self.assertEqual(result["status"], "landed", result)
        _, repair = self.implementers()
        lines = repair.splitlines()
        self.assertEqual(json.loads(lines[1]), [self.unit("mine")])
        ignored = lines.index("These failures are not yours. Leave them alone.")
        self.assertEqual(json.loads(lines[ignored + 1])["repaired"], [self.unit("shared")])

    def test_a_unit_that_fails_on_after_the_new_landing_is_the_items(self):
        self.commit_main("fails", "shared")
        result = self.run_reports([self.checks(["shared"], ""), self.checks(["shared"], None)], "shared")
        self.assertEqual(result["status"], "landed", result)
        _, repair = self.implementers()
        self.assertEqual(json.loads(repair.splitlines()[1]), [self.unit("shared")])
        # The first landing replays three trees; the second, with main unmoved, two.
        self.assertEqual(len(self.replayed()), 5)

    def test_a_third_landing_with_only_repaired_failures_ends_blocked(self):
        self.commit_main("fails", "first")
        result = self.run_reports([self.checks(["first"], "second"), self.checks(["second"], "third"),
                                   self.checks(["third"], "")])
        self.assertEqual((result["status"], result["reason"]),
                         ("blocked", "only failures that main has repaired since still fail after 2 more landings"),
                         result)
        self.assertEqual(result["forPlanner"]["failures"],
                         {"main": [], "varying": [], "repaired": [self.unit("third")]})
        self.assertEqual([call["role"] for call in self.calls()], ["implementer", "reviewer"])


class TimedOnTheBaseTest(dispatch.FailureOriginFixture):
    """A probe at its limit is replayed on the base by the rule that lays it to main."""
    probe = "Foundation/Demo/p"
    narrow_report = dispatch.FailureOriginTest.narrow_report

    def setUp(self):
        super().setUp()
        dispatch.FailureOriginTest.narrow_fixture(self, dispatch.TIMED_JUDGE)
        write(self.path / "notes", "moved\n")
        git(self.root, "add", "--", "notes")
        git(self.root, "commit", "-qm", "move main")

    def timed(self, base):
        counts = self.path / ".git/counts"
        counts.mkdir(exist_ok=True)
        for old in counts.iterdir():
            old.unlink()
        (self.path / "harness/state/failure-origin" / (self.wt.name + ".json")).unlink(missing_ok=True)
        self.narrow_report([dispatch.FailureOriginTest.ratchet(self.probe)])
        self.ran.write_text("")
        # The first three runs of a checkout of main are its tip's, the next three the base's.
        env = dict(dispatch.scratch_env(), REPLAYS=str(self.log), RAN=str(self.ran), BUILD_STATUS="0",
                   COUNTS=str(counts), TIMES=json.dumps({"item": {self.probe: ["timeout"]},
                                                         "main": {self.probe: [3000, 3000, 3000, *base]}}))
        ran = subprocess.run(["harness/failure-origin", "--version", "3", ITEM], cwd=self.root,
                             capture_output=True, text=True, env=env, timeout=HANG_LIMIT)
        self.assertEqual((ran.returncode, ran.stderr), (0, ""))
        return json.loads(ran.stdout)

    def test_a_probe_at_its_limit_on_the_base_is_repaired_and_one_far_below_it_is_the_items(self):
        unit = [self.command, self.probe]
        answer = self.timed([3000, 3000, 8000])
        self.assertEqual((answer["item"], answer.get("repaired")), ([], [unit]))
        answer = self.timed([3000, 3000, 7999])
        self.assertEqual((answer["item"], answer.get("repaired")), ([unit], None))


class ReaderTest(unittest.TestCase):
    """The flow's reader of the answer."""
    signature = {("c", "a"), ("c", "b")}

    def setUp(self):
        self.flow = runpy.run_path(str(Path(__file__).resolve().parents[1] / "flows/fix.py"))
        self.item = self.flow["Item"]

    def broken(self, **answer):
        return self.item.broken_origin(dict(dict(item=[["c", "a"]], main=[["c", "b"]], varying=[]), **answer),
                                       self.signature)

    def test_every_version_and_a_missing_one_are_read(self):
        self.assertIsNone(self.broken())
        self.assertIsNone(self.broken(version=2, item=[], listed=[["c", "a"]]))
        self.assertIsNone(self.broken(version=3, item=[], repaired=[["c", "a"]]))
        self.assertIsNone(self.broken(version=3))

    def test_an_unknown_version_and_a_group_outside_a_form_are_refused(self):
        for version in (4, 0, "3", True, None):
            with self.subTest(version=version):
                self.assertEqual(self.broken(version=version), "unknown answer version")
        self.assertEqual(self.broken(item=[], listed=[["c", "a"]]), "version 1 has no group listed")
        self.assertEqual(self.broken(version=2, item=[], repaired=[["c", "a"]]), "version 2 has no group repaired")

    def test_the_log_names_the_broken_condition_and_no_unit(self):
        said = []
        stand_in = SimpleNamespace(
            steps=SimpleNamespace(note_refusal=lambda *note: said.append(note)), item="x", broken_origin=self.item.broken_origin,
            land_answer=lambda *_: dict(item=[["c", "sealed-name"]], main=[], varying=[], version=3))
        self.assertIsNone(self.item.failure_origin(stand_in, "report", self.signature))
        self.assertEqual(said, [("harness/failure-origin",
                                 "a unit of item is not of the signature or stands twice")])


if __name__ == "__main__":
    unittest.main()
