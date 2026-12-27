# SPDX-License-Identifier: Apache-2.0
"""The flow's inline task budget and its accompanying input files."""
import json
import os
import re
import runpy
import shlex
import subprocess
import tempfile
import unittest
from pathlib import Path

import sys

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
sys.dont_write_bytecode = True

import flow_common
from flow_steps import Steps
from hang_limit import HANG_LIMIT

HARNESS = Path(__file__).resolve().parents[1]
FLOW = runpy.run_path(str(HARNESS / "run-flow"))
Driver, HarnessDefect = (FLOW[name] for name in ("Driver", "HarnessDefect"))
ITEM = "UIKit/Demo"
REFUSAL = ('Failed step: allow\nLabels of the last tree the app showed:\n  "Allow"\n\n'
           "the oracle daemon refused the app-scenario request (exit 4): The app failed\n")


class TaskInputs(unittest.TestCase):
    def setUp(self):
        scratch = tempfile.TemporaryDirectory()
        self.addCleanup(scratch.cleanup)
        self.driver = Driver("fix", ITEM)
        self.driver.common = flow_common
        self.driver.state_dir = Path(scratch.name)
        self.driver.protected_state = lambda: None
        self.driver.log = lambda message: None
        self.driver.kept_clashes = lambda: ""
        self.sent = []

        def session(argv, payload, env):
            self.sent.extend(json.loads(payload))
            answer = {"session_mode": "continued", "answer": "done"}
            return 0, json.dumps(answer).encode(), b""

        self.driver.session = session

    def inputs_in(self, prompt):
        paths = re.findall(r" at ([^\n]+?) using cat or sed -n\.", prompt)
        return [Path(path).read_text(encoding="utf-8") for path in paths]

    def send(self, task, fresh):
        self.driver.agent("nashi-implementer", task, "Repair", ITEM, fresh_task=fresh)
        self.assertEqual(len(self.sent), 2)
        for prompt in self.sent:
            self.assertLessEqual(len(prompt.encode("utf-8")), flow_common.TASK_LIMIT_BYTES)

    def test_refusal_and_long_exchanges_survive_in_both_task_variants(self):
        error = REFUSAL + "報" * (24000 - len(REFUSAL))
        self.assertEqual(len(error), 24000)
        item_type = runpy.run_path(str(HARNESS / "flows/fix.py"))["Item"]
        item = item_type.__new__(item_type)
        item.steps = self.driver
        item.slug = "UIKit_Demo"
        item.records_private = lambda: False
        item.records_apps = lambda: True
        item.wt = "wt"
        self.driver.app_recording_requested = lambda *args: True
        item.milestone, item.item, item.goal = 14, ITEM, "Fix the alert."
        item.run = lambda *args: {"exit": 1, "json": json.dumps(
            {"status": "refused", "error": error, "final": False})}
        task = item.record_apps()
        exchanges = [f"Probe finding {n}: \n" + "交換" * 2500 for n in range(10)]
        item.last_judge = task
        item.last_review = "Review finding\n" + "é" * 12000
        item.open_points = ["Open point\n" + "✓" * 12000]
        delta = self.driver.task_history(task, "New probe findings and answers:", exchanges)
        fresh = item.worker_handoff(task, exchanges, flow_common.IMPLEMENTER_GOAL)
        self.send(delta, fresh)
        for prompt in self.sent:
            self.assertIn(REFUSAL.strip(), prompt)
            inputs = self.inputs_in(prompt)
            self.assertIn(error, inputs)
            for exchange in exchanges:
                self.assertTrue(any(exchange in saved for saved in inputs), exchange[:25])
        self.assertIn(item.last_review, self.inputs_in(self.sent[1]))
        self.assertIn(item.open_points[0], self.inputs_in(self.sent[1]))
        self.assertIn("Goal of the item: Fix the alert.", self.sent[1])

    def test_one_hundred_short_exchanges_keep_the_newest_and_archive_the_oldest(self):
        exchanges = [f"Exchange {n:03} " + "a" * 750 for n in range(100)]
        task = self.driver.task_history("Newest directions", "Probe findings and answers:", exchanges)
        self.send(task, task + "\nGoal of the item: Check the history.\nITEM: " + ITEM)
        for prompt in self.sent:
            self.assertIn(exchanges[-1], prompt)
            self.assertNotIn(exchanges[0], prompt)
            self.assertEqual(len(self.inputs_in(prompt)), 1)
            saved, = self.inputs_in(prompt)
            kept = sum(exchange in prompt for exchange in exchanges)
            self.assertEqual(saved, "\n\n".join(exchanges[:-kept]))
            self.assertTrue(all(exchange in prompt for exchange in exchanges[-kept:]))

    def test_short_task_stays_identical(self):
        task = "Newest directions\nITEM: " + ITEM
        self.send(task, task)
        self.assertEqual(self.sent, [task, task])
        self.assertFalse((self.driver.state_dir / "task-inputs").exists())

    def test_first_implementer_of_a_new_run_gets_the_previous_refusal(self):
        saved = self.driver.state_dir / "app-recording-refusals" / "UIKit_Demo.error.txt"
        saved.parent.mkdir()
        saved.write_text(REFUSAL, encoding="utf-8")
        task = "Newest directions\nITEM: " + ITEM
        self.send(task, task)
        self.assertEqual([self.inputs_in(prompt) for prompt in self.sent], [[REFUSAL], [REFUSAL]])
        self.sent.clear()
        self.send(task, task)
        self.assertEqual(self.sent, [task, task])

    def test_new_run_keeps_goal_and_directions_with_a_long_previous_failure(self):
        failure = "Third refusal. " + "報" * 24000
        self.driver.previous_failure = failure
        short = "Continue the repair."
        fresh = "Fix the failed recording.\nGoal of the item: Preserve recordings.\nITEM: " + ITEM
        self.send(short, fresh)
        self.assertEqual(self.sent[0], short)
        prompt = self.sent[1]
        self.assertTrue(prompt.startswith("Fix the failed recording.\nGoal of the item: Preserve recordings.\n"))
        self.assertIn("it is a hint to be checked and no open finding", prompt)
        self.assertTrue(prompt.endswith("\nITEM: " + ITEM))
        self.assertEqual(self.inputs_in(prompt), [failure])

    def test_sealed_inputs_cannot_be_reached_by_recursive_search(self):
        sealed = Path(self.driver.save_task_input("Restricted sample", "sealed-", sealed=True))
        public = self.driver.save_task_input("Public sample", "public-")
        repo = HARNESS.parent
        hook = repo / ".claude/hooks/pretool.py"

        def check(tool, args, role, *, permitted):
            env = {key: value for key, value in os.environ.items() if not key.startswith("NASHI_")}
            env.update(NASHI_STATE_DIR=str(self.driver.state_dir), NASHI_ROLE=role)
            event = dict(cwd=str(repo), tool_name=tool, tool_input=args, agent_type=f"nashi-{role}")
            result = subprocess.run([sys.executable, str(hook)], text=True, input=json.dumps(event),
                                    capture_output=True, env=env, timeout=HANG_LIMIT)
            self.assertEqual(result.returncode, 0 if permitted else 2, result.stderr)
            if not permitted:
                self.assertIn("sealed task inputs", result.stderr)

        for parent in (sealed.parent, sealed.parent.parent, sealed.parent.parent.parent, self.driver.state_dir):
            with self.subTest(parent=parent):
                check("Bash", {"command": f"grep -r Restricted {shlex.quote(str(parent))}"},
                      "implementer", permitted=False)
                check("Grep", {"pattern": "Restricted", "path": str(parent)}, "implementer", permitted=False)
        check("Bash", {"command": f"grep --directories=recurse Restricted {shlex.quote(str(self.driver.state_dir))}"},
              "implementer", permitted=False)
        check("Bash", {"command": f"grep Public {shlex.quote(public)}"}, "implementer", permitted=True)
        check("Read", {"file_path": public}, "implementer", permitted=True)
        check("Read", {"file_path": str(sealed)}, "probe-author", permitted=True)

    def test_reviewer_tasks_keep_rules_inline_with_long_findings(self):
        path = HARNESS / "flows/fix.py"
        item_type = runpy.run_path(str(path))["Item"]
        steps = Steps(path)
        steps.disputes = {}
        steps.save_task_input = self.driver.save_task_input
        item = item_type(dict(id=ITEM, kind="fix", milestone=14, goal="Preserve recordings."), steps)
        dispute = "Earlier recording disagreed. " + "報" * 24000
        steps.answer = lambda role, prompt: {"disputes": [{"number": 1, "class": "wrong-result"}]}
        self.assertEqual(item.classify_disputes({1: dispute}), {})
        classified = steps.events[-1]["prompt"]
        self.assertIn("Give each dispute by its number one class.", classified)
        self.assertEqual(self.inputs_in(classified), ["Dispute 1:\n" + dispute])

        item.reviews = 0
        item.landing_summaries = []
        item.gapped = set()
        item.declined = {1: None}
        item.changed_texts = lambda number: "the goal changed"
        item.probe_answers[1] = flow_common.ProbeExchange(dispute, "Declined", "Declined")
        item.naming_holdout = lambda findings, recovery: set()
        steps.answer = lambda role, prompt: {"findings": []}
        self.assertEqual(item.review(), (None, []))
        review = steps.events[-1]["prompt"]
        self.assertIn("again holds its number in `declined`", review)
        self.assertEqual(self.inputs_in(review), ["Probe finding 1: " + dispute])
        for prompt in (classified, review):
            self.assertTrue(prompt.endswith("\nGoal of the item: Preserve recordings.\nITEM: " + ITEM))
            self.assertLessEqual(len(prompt.encode("utf-8")), flow_common.TASK_LIMIT_BYTES)

    def test_an_input_directory_must_be_a_real_directory(self):
        directory = self.driver.state_dir / "task-inputs"
        for create in (directory.touch, lambda: directory.symlink_to(self.driver.state_dir),
                       lambda: os.mkfifo(directory)):
            with self.subTest(create=create):
                create()
                with self.assertRaisesRegex(HarnessDefect, "task-inputs directory"):
                    self.driver.task_input("long " * 1000, "diagnostic")
                directory.unlink()
        directory.mkdir()
        directory.joinpath("hidden.txt").write_text("keep this", encoding="utf-8")
        prompt = self.driver.task_input("long " * 1000, "diagnostic")
        self.assertEqual(self.inputs_in(prompt), ["long " * 1000])

    def test_last_resort_bounds_an_unsectioned_message(self):
        body = "Newest directions\n" + "文" * 24000 + "\nRetry instructions"
        ending = "\nGoal of the item: Check the limit.\nITEM: " + ITEM
        self.send(body + ending, body + ending)
        for prompt in self.sent:
            self.assertTrue(prompt.startswith("Newest directions\n"))
            self.assertTrue(prompt.endswith("Retry instructions" + ending))
            self.assertEqual(self.inputs_in(prompt), [body])


if __name__ == "__main__":
    unittest.main()
