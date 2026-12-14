# SPDX-License-Identifier: Apache-2.0
import json
import shlex
import unittest
from pathlib import Path

from flow_steps import Steps
from phase_resume import valid_work_result

ITEM = "Foundation/fuzz-test"
RUN = "fuzz/Foundation/run --seeds 0 19"
MINIMIZE = "fuzz/minimize/minimize --module Foundation --"
JUDGE = "tools/conform --regressions --modules Foundation"


def diff_file(index):
    return f".build/fuzz/Foundation/diffs/s{index}.json"


def regression(index):
    return f"conformance/regressions/Foundation/s{index}.json"


def reply(report, *, code=0):
    # Both tools write diagnostics and then a pretty-printed JSON object.
    output = "diagnostic\n" + json.dumps(report, indent=1)
    return dict(exit=code, output=output, json="", tail=output)


class FuzzSteps(Steps):
    def __init__(self, diffs, stale=(), verdicts=(), *, summary=None, resume=None):
        super().__init__(Path(__file__).resolve().parents[1] / "flows/fix.py")
        self.diffs = diffs
        self.stale = stale
        self.verdicts = iter(verdicts)
        self.summary = summary if summary is not None else dict(
            module="Foundation", cases=20, diffs=diffs, diff_files=[diff_file(i) for i in range(diffs)])
        self.saved_work = None
        self.resume = resume

    def resume_from(self, directory, kept):
        if self.resume is not None:
            return "Land", {"work_result": self.resume}
        return super().resume_from(directory, kept)

    def completed(self, phase, directory, points, work_result):
        if phase == "Work":
            if not valid_work_result(work_result, ITEM, "fix"):
                raise AssertionError(work_result)
            self.saved_work = work_result

    def answer(self, role, prompt):
        if role == "nashi-implementer":
            return dict(summary="Committed a source repair.")
        return super().answer(role, prompt)

    def command(self, directory, command):
        if command == RUN:
            return reply(self.summary, code=int(bool(self.diffs)))
        if command.startswith(MINIMIZE):
            prefix, path = command.rsplit(" ", 1)
            if prefix != MINIMIZE:
                raise AssertionError(command)
            index = next(i for i in range(self.diffs) if diff_file(i) == shlex.split(path)[0])
            return reply(dict(module="Foundation", regressions=[] if index in self.stale else [regression(index)],
                              not_differing=[f"s{index}"] if index in self.stale else []))
        if command == JUDGE:
            code = next(self.verdicts)
            return dict(exit=code, tail="FAIL regression Foundation/s0" if code else "conform: regression cases PASS")
        return super().command(directory, command)

    def run_fuzz(self):
        return self.run(dict(id=ITEM, kind="fuzz", milestone=4, goal=f"Run `{RUN}`."))


class FuzzFlowTests(unittest.TestCase):
    def assert_landed(self, run, diffs, minimized, passed):
        result = run["result"]
        self.assertEqual(result["status"], "landed", result)
        self.assertEqual(result["forPlanner"]["exit"], int(bool(diffs)))
        self.assertEqual(result["forPlanner"]["fuzz"],
                         dict(module="Foundation", cases=20, diffs=diffs, minimized=minimized, passed=passed))

    def actions(self, run):
        actions = []
        for event in run["events"]:
            if event["type"] != "nashi-runner":
                actions.append(event["type"])
                continue
            command = event["command"]
            if command in (RUN, JUDGE) or command.startswith((MINIMIZE, "git add -- ", "harness/land ")):
                if not command.startswith("harness/land "):
                    self.assertEqual(event["dir"], ".worktrees/Foundation_fuzz-test")
                actions.append(command)
        return actions

    def test_diffs_are_committed_repaired_checked_reviewed_and_landed(self):
        steps = FuzzSteps(3, stale=(1,), verdicts=(1, 0))
        run = steps.run_fuzz()
        self.assert_landed(run, 3, 2, True)
        actions = self.actions(run)
        commit = actions[4]
        self.assertEqual(actions, [RUN, *(f"{MINIMIZE} '{diff_file(i)}'" for i in range(3)), commit,
                                   "nashi-implementer", JUDGE, "nashi-implementer", JUDGE,
                                   "nashi-reviewer", f"harness/land {ITEM}"])
        self.assertTrue(commit.startswith(f"git add -- '{regression(0)}' '{regression(2)}' && "), commit)
        self.assertIn(f" -- '{regression(0)}' '{regression(2)}';", commit)
        self.assertNotIn(regression(1), commit)
        first, second = [event["prompt"] for event in run["events"] if event["type"] == "nashi-implementer"]
        for phrase in ("under Sources/", regression(0), regression(2), JUDGE):
            self.assertIn(phrase, first)
        self.assertIn("FAIL regression Foundation/s0", second)
        self.assertEqual(steps.saved_work, run["result"]["forPlanner"])

        resumed = FuzzSteps(3, resume=steps.saved_work).run_fuzz()
        self.assert_landed(resumed, 3, 2, True)
        self.assertEqual(self.actions(resumed), [f"harness/land {ITEM}"])

    def test_without_diffs_finishes_after_one_run(self):
        steps = FuzzSteps(0)
        run = steps.run_fuzz()
        self.assert_landed(run, 0, 0, None)
        self.assertEqual(self.actions(run), [RUN])
        self.assertEqual(run["events"][-1], dict(type="nashi-runner", dir=".",
                                                 command=f"harness/item abandon {ITEM}"))
        self.assertEqual(steps.saved_work, run["result"]["forPlanner"])
        self.assertEqual(run["result"]["forPlanner"]["result"], reply(steps.summary)["tail"])

    def test_bound_counts_written_cases_and_leaves_later_diffs_unused(self):
        run = FuzzSteps(15, stale=(0, 4), verdicts=(0,)).run_fuzz()
        self.assert_landed(run, 15, 10, True)
        actions = self.actions(run)
        self.assertEqual([action for action in actions if action.startswith(MINIMIZE)],
                         [f"{MINIMIZE} '{diff_file(i)}'" for i in range(12)])
        commit, = [action for action in actions if action.startswith("git add -- ")]
        staged = shlex.split(commit.split(" && ", 1)[0])[3:]
        self.assertEqual(staged, [regression(i) for i in range(12) if i not in (0, 4)])

    def test_all_stale_diffs_leave_no_files_to_commit_or_repair(self):
        run = FuzzSteps(2, stale=(0, 1), verdicts=(0,)).run_fuzz()
        self.assert_landed(run, 2, 0, True)
        self.assertEqual(self.actions(run), [RUN, *(f"{MINIMIZE} '{diff_file(i)}'" for i in range(2)),
                                             JUDGE, "nashi-reviewer", f"harness/land {ITEM}"])

    def test_invalid_manifest_stops_before_minimizing(self):
        for paths in ([diff_file(0)], [diff_file(0)] * 2, ["../other.json", diff_file(0)]):
            with self.subTest(paths=paths):
                run = FuzzSteps(2, summary=dict(module="Foundation", cases=20, diffs=2, diff_files=paths)).run_fuzz()
                self.assertEqual(run["result"]["status"], "stuck")
                self.assertIn("inconsistent summary", run["result"]["reason"])
                self.assertEqual(self.actions(run), [RUN])


if __name__ == "__main__":
    unittest.main()
