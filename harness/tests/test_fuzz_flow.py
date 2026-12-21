# SPDX-License-Identifier: Apache-2.0
import json
import shlex
import unittest
from pathlib import Path

from flow_steps import Steps
from phase_resume import valid_work_result

ITEM = "Foundation/fuzz-test"
RUN = "fuzz/Foundation/run --seeds 0 19"
RERUN = "export NASHI_FUZZ_RECHECK_DIFFS=1 && " + RUN
RECORD_RUN = RUN + " --record-only"
MINIMIZE = "fuzz/minimize/minimize --module Foundation --"
JUDGE = "tools/conform --regressions --modules Foundation"
LAND = f"harness/land {ITEM} --command '{RERUN}'"


def diff_file(index):
    return f".build/fuzz/Foundation/diffs/s{index}.json"


def regression(index, ordinal=1):
    suffix = "" if ordinal == 1 else f".{ordinal}"
    return f"conformance/regressions/Foundation/s{index}{suffix}.json"


def reply(report, *, code=0):
    # Both tools write diagnostics and then a pretty-printed JSON object.
    output = "diagnostic\n" + json.dumps(report, indent=1)
    return dict(exit=code, output=output, json="", tail=output)


class FuzzSteps(Steps):
    def __init__(self, diffs, stale=(), verdicts=(), *, summary=None, resume=None, reruns=((),), kept=False, changes=False, final_exit=0):
        super().__init__(Path(__file__).resolve().parents[1] / "flows/fix.py")
        self.diffs = diffs
        self.stale = stale
        self.verdicts = iter(verdicts)
        self.summary = summary if summary is not None else dict(
            module="Foundation", cases=20, diffs=diffs, diff_files=[diff_file(i) for i in range(diffs)])
        self.saved_work = None
        self.resume = resume
        self.reruns = iter(reruns)
        self.ran = False
        self.kept = kept
        self.changes = changes
        self.minimized = {}
        self.final_exit = final_exit

    def kept_branch(self, slug):
        return self.kept

    def behind_main(self, directory):
        return False

    def branch_changes(self, directory, paths):
        if not paths:
            return self.changes
        return super().branch_changes(directory, paths)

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
        if command in (RUN, RERUN, RECORD_RUN):
            if self.ran:
                if command != RERUN:
                    raise AssertionError("rerun must recheck cached batches with diffs")
                indexes = next(self.reruns)
                self.diffs = len(indexes)
                self.summary = dict(module="Foundation", cases=20, diffs=self.diffs,
                                    diff_files=[diff_file(i) for i in indexes])
            self.ran = True
            return reply(self.summary, code=int(bool(self.diffs)))
        if command.startswith(MINIMIZE):
            prefix, path = command.rsplit(" ", 1)
            if prefix != MINIMIZE:
                raise AssertionError(command)
            index = next(i for i in range(20) if diff_file(i) == shlex.split(path)[0])
            ordinal = self.minimized.get(index, 0) + 1
            self.minimized[index] = ordinal
            return reply(dict(module="Foundation", regressions=[] if index in self.stale else [regression(index, ordinal)],
                              not_differing=[f"s{index}"] if index in self.stale else []))
        if command == LAND:
            report = dict(module="Foundation", cases=20, diffs=0, diff_files=[])
            result = "final command still fails" if self.final_exit else reply(report)["tail"]
            return dict(exit=0, json=json.dumps(dict(status="merged", commit="abc",
                                                    command=dict(exit=self.final_exit, result=result))), tail="")
        if command == JUDGE:
            code = next(self.verdicts)
            return dict(exit=code, tail="FAIL regression Foundation/s0" if code else "conform: regression cases PASS")
        if command.startswith("git add -- "):
            self.changes = True
        return super().command(directory, command)

    def run_fuzz(self, *, record_only=False):
        command = RECORD_RUN if record_only else RUN
        return self.run(dict(id=ITEM, kind="fuzz", milestone=4, goal=f"Run `{command}`."))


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
            if command in (RUN, RERUN, JUDGE) or command.startswith((MINIMIZE, "git add -- ", "harness/land ")):
                if not command.startswith("harness/land "):
                    self.assertEqual(event["dir"], ".worktrees/Foundation_fuzz-test")
                actions.append(command)
        return actions

    def test_diffs_are_committed_repaired_checked_reviewed_and_landed(self):
        steps = FuzzSteps(3, stale=(1,), verdicts=(1, 0, 0), reruns=((4,), ()))
        run = steps.run_fuzz()
        self.assert_landed(run, 0, 0, None)
        actions = self.actions(run)
        commit = actions[4]
        self.assertEqual(actions, [RUN, *(f"{MINIMIZE} '{diff_file(i)}'" for i in range(3)), commit,
                                   "nashi-implementer", JUDGE, "nashi-implementer", JUDGE,
                                   RERUN, f"{MINIMIZE} '{diff_file(4)}'", actions[11],
                                   "nashi-implementer", JUDGE, RERUN, "nashi-reviewer", LAND])
        self.assertTrue(commit.startswith(f"git add -- '{regression(0)}' '{regression(2)}' && "), commit)
        self.assertIn(f" -- '{regression(0)}' '{regression(2)}';", commit)
        self.assertNotIn(regression(1), commit)
        self.assertIn(regression(4), actions[11])
        first, second, third = [event["prompt"] for event in run["events"] if event["type"] == "nashi-implementer"]
        for phrase in ("under Sources/", regression(0), regression(2), JUDGE):
            self.assertIn(phrase, first)
        self.assertIn("FAIL regression Foundation/s0", second)
        self.assertIn(regression(4), third)
        self.assertEqual(steps.saved_work, run["result"]["forPlanner"])

        resumed = FuzzSteps(3, resume=steps.saved_work).run_fuzz()
        self.assert_landed(resumed, 0, 0, None)
        self.assertEqual(self.actions(resumed), [LAND])

    def test_command_failure_on_landed_commit_leaves_item_stuck(self):
        run = FuzzSteps(1, verdicts=(0,), final_exit=1).run_fuzz()
        self.assertEqual(self.actions(run)[-1], LAND)
        result = run["result"]
        self.assertEqual(result["status"], "stuck")
        self.assertIn("final command still fails", result["reason"])
        self.assertEqual(result["forPlanner"], dict(item=ITEM, exit=1, commit="abc",
                                                    result="final command still fails"))

    def test_without_diffs_finishes_after_one_run(self):
        steps = FuzzSteps(0)
        run = steps.run_fuzz()
        self.assert_landed(run, 0, 0, None)
        self.assertEqual(self.actions(run), [RUN])
        self.assertEqual(run["events"][-1], dict(type="nashi-runner", dir=".",
                                                 command=f"harness/item abandon {ITEM}"))
        self.assertEqual(steps.saved_work, run["result"]["forPlanner"])
        self.assertEqual(run["result"]["forPlanner"]["result"], reply(steps.summary)["tail"])

    def test_different_assertions_from_the_same_seed_are_committed_and_repaired(self):
        run = FuzzSteps(1, verdicts=(0, 0), reruns=((0,), ())).run_fuzz()
        self.assert_landed(run, 0, 0, None)
        actions = self.actions(run)
        first_commit, second_commit = [action for action in actions if action.startswith("git add -- ")]
        self.assertEqual(actions, [RUN, f"{MINIMIZE} '{diff_file(0)}'", first_commit,
                                   "nashi-implementer", JUDGE, RERUN, f"{MINIMIZE} '{diff_file(0)}'", second_commit,
                                   "nashi-implementer", JUDGE, RERUN, "nashi-reviewer", LAND])
        self.assertTrue(first_commit.startswith(f"git add -- '{regression(0)}' && "))
        self.assertTrue(second_commit.startswith(f"git add -- '{regression(0, 2)}' && "))
        prompts = [event["prompt"] for event in run["events"] if event["type"] == "nashi-implementer"]
        self.assertIn(regression(0), prompts[0])
        self.assertIn(regression(0, 2), prompts[1])

    def test_clean_run_on_kept_repair_branch_is_landed(self):
        run = FuzzSteps(0, kept=True, changes=True).run_fuzz()
        self.assert_landed(run, 0, 0, None)
        self.assertEqual(self.actions(run), [RUN, RERUN, "nashi-reviewer", LAND])

    def test_clean_run_on_kept_branch_without_changes_is_abandoned(self):
        run = FuzzSteps(0, kept=True, changes=False).run_fuzz()
        self.assert_landed(run, 0, 0, None)
        self.assertEqual(self.actions(run), [RUN])
        self.assertEqual(run["events"][-1], dict(type="nashi-runner", dir=".",
                                                 command=f"harness/item abandon {ITEM}"))

    def test_record_only_command_is_refused(self):
        for diffs in (0, 3):
            with self.subTest(diffs=diffs):
                steps = FuzzSteps(diffs)
                run = steps.run_fuzz(record_only=True)
                self.assertEqual(run["result"]["status"], "stuck")
                self.assertIn("--record-only is no longer supported", run["result"]["reason"])
                self.assertFalse(steps.ran)
                self.assertIsNone(steps.saved_work)

    def test_nonclean_checkpoint_is_refused(self):
        stats = dict(module="Foundation", cases=20, diffs=1, minimized=1, passed=True)
        result = dict(item=ITEM, exit=1, result="diffs", fuzz=stats)
        self.assertFalse(valid_work_result(result, ITEM, "fix"))
        stats.update(minimized=0, passed=None, record_only=True, seeds=[0, 19], diff_seeds=[0])
        self.assertFalse(valid_work_result(result, ITEM, "fix"))

    def test_bound_counts_written_cases_and_leaves_later_diffs_unused(self):
        run = FuzzSteps(15, stale=(0, 4), verdicts=(0,)).run_fuzz()
        self.assert_landed(run, 0, 0, None)
        actions = self.actions(run)
        self.assertEqual([action for action in actions if action.startswith(MINIMIZE)],
                         [f"{MINIMIZE} '{diff_file(i)}'" for i in range(12)])
        commit, = [action for action in actions if action.startswith("git add -- ")]
        staged = shlex.split(commit.split(" && ", 1)[0])[3:]
        self.assertEqual(staged, [regression(i) for i in range(12) if i not in (0, 4)])

    def test_all_stale_diffs_leave_no_files_to_commit_or_repair(self):
        run = FuzzSteps(2, stale=(0, 1), verdicts=(0,)).run_fuzz()
        self.assert_landed(run, 0, 0, None)
        self.assertEqual(self.actions(run), [RUN, *(f"{MINIMIZE} '{diff_file(i)}'" for i in range(2)),
                                             JUDGE, RERUN])
        self.assertEqual(run["events"][-1], dict(type="nashi-runner", dir=".",
                                                 command=f"harness/item abandon {ITEM}"))

    def test_repeated_stale_diffs_cannot_land(self):
        run = FuzzSteps(1, stale=(0,), verdicts=(0, 0), reruns=((0,), (0,))).run_fuzz()
        self.assertEqual(run["result"]["status"], "stuck")
        self.assertIn("keeps reporting diffs", run["result"]["reason"])
        self.assertEqual(self.actions(run), [RUN, f"{MINIMIZE} '{diff_file(0)}'", JUDGE,
                                             RERUN, f"{MINIMIZE} '{diff_file(0)}'", JUDGE,
                                             RERUN, f"{MINIMIZE} '{diff_file(0)}'"])

    def test_repeated_stale_diffs_with_changes_land_but_stay_stuck(self):
        run = FuzzSteps(2, stale=(1,), verdicts=(0, 0, 0), reruns=((1,), (1,), (1,)),
                        final_exit=1).run_fuzz()
        self.assertEqual(self.actions(run)[-1], LAND)
        self.assertIn("nashi-implementer", self.actions(run))
        self.assertEqual(run["result"]["status"], "stuck")
        self.assertEqual(run["result"]["forPlanner"]["exit"], 1)
        self.assertEqual(run["result"]["forPlanner"]["commit"], "abc")

    def test_invalid_manifest_stops_before_minimizing(self):
        for paths in ([diff_file(0)], [diff_file(0)] * 2, ["../other.json", diff_file(0)]):
            with self.subTest(paths=paths):
                run = FuzzSteps(2, summary=dict(module="Foundation", cases=20, diffs=2, diff_files=paths)).run_fuzz()
                self.assertEqual(run["result"]["status"], "stuck")
                self.assertIn("inconsistent summary", run["result"]["reason"])
                self.assertEqual(self.actions(run), [RUN])


if __name__ == "__main__":
    unittest.main()
