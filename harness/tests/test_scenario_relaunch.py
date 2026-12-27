# SPDX-License-Identifier: Apache-2.0
"""The `relaunch` step of an app scenario (oracle/README.md): its check, and the replay's handling of
the app's processes with a stand-in for nashi. Tests/NashiBuildTests/test_scenario_relaunch.py runs it
on the target."""
import contextlib
import hashlib
import io
import json
import os
from pathlib import Path
import runpy
import signal
import subprocess
import sys
import tempfile
import unittest
from unittest.mock import patch

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT / "oracle/OracleHost"))
sys.path.append(str(ROOT / "harness"))
import app_scenario  # noqa: E402
from hang_limit import HANG_LIMIT  # noqa: E402
import run  # noqa: E402

WAIT = {"snapshot": {"fixtures": [], "changed": False}}
LAUNCH = {"id": "launch", "action": "launch", "wait": WAIT}
# Seconds a stand-in app lasts when nothing ends it.
LASTS = HANG_LIMIT


def again(number=1, **fields):
    return {"id": f"again{number}", "action": "relaunch", "wait": WAIT, **fields}


def document(*steps):
    return {"version": 1, "project": "project.yml", "target": "Own", "fixtures": [], "logPrefix": "Own: ",
            "steps": list(steps)}


class ElementTests(unittest.TestCase):
    """Where the replay finds what an element query names (oracle/README.md)."""

    @staticmethod
    def view(name, frame, *children, label=None, listed=(), **fields):
        entry = {"class": name, "rootFrame": frame, "isHidden": False, "alpha": 1, "children": list(children)}
        if label is not None:
            entry["accessibility"] = {"label": label, "value": None, "traits": 0, "frame": frame}
        if listed:
            entry["accessibilityElements"] = [{"label": text, "value": None, "traits": traits, "frame": at}
                                             for text, traits, at in listed]
        return {**entry, **fields}

    def find(self, tree, **query):
        replay = runpy.run_path(str(ROOT / "tools/app-scenario"))
        # The replay reads what `nashi tree` prints, so numbers come as its reader gives them.
        return replay["element"](replay["compare"].loads(json.dumps(tree)), query)

    def test_an_element_that_a_view_lists_is_found_by_its_trait_and_label(self):
        tree = self.view("UIWindow", [0, 0, 400, 800], self.view(
            "<private>", [0, 100, 400, 700],
            listed=(("Close", 64, [0, 100, 100, 20]), ("Close", 1, [300, 110, 40, 30]),
                    ("Close it", 1 | 4, [10, 200, 20, 20]), ("Name", 1 << 18, [10, 300, 100, 40]))))
        self.assertEqual(self.find(tree, type="button", label="Close"), (320, 125))
        self.assertEqual(self.find(tree, type="staticText", label="Close"), (50, 110))
        self.assertEqual(self.find(tree, type="any", label="Close"), (50, 110))
        self.assertEqual(self.find(tree, type="image", labelPrefix="Close"), (20, 210))
        self.assertEqual(self.find(tree, type="textField"), (60, 320))
        self.assertIsNone(self.find(tree, type="searchField"))
        self.assertIsNone(self.find(tree, type="button", label="Name"))

    def test_a_view_of_no_public_class_is_found_by_its_own_trait(self):
        row = self.view("<private>", [80, 90, 250, 40], label="Copy")
        text = self.view("<private>", [90, 100, 40, 20], label="Copy")
        tree = self.view("UIWindow", [0, 0, 400, 800], text, row)
        self.assertIsNone(self.find(tree, type="button", label="Copy"))
        row["accessibility"]["traits"] = 1 | 8
        self.assertEqual(self.find(tree, type="button", label="Copy"), (205, 110))
        self.assertIsNone(self.find(tree, type="image", label="Copy"))
        self.assertIsNone(self.find(self.view("UIWindow", [0, 0, 400, 800], dict(row, isHidden=True)),
                                    type="button", label="Copy"))
        button = self.view("UIButton", [0, 700, 100, 50], label="Copy")
        self.assertEqual(self.find(self.view("UIWindow", [0, 0, 400, 800], row, button), type="button", label="Copy"), (50, 725))

    def test_a_view_goes_before_a_listed_element(self):
        tree = self.view("UIWindow", [0, 0, 400, 800], self.view("UIButton", [100, 500, 60, 40], label="Close"),
                         listed=(("Close", 1, [0, 0, 20, 20]),))
        self.assertEqual(self.find(tree, type="button", label="Close"), (130, 520))

    def test_a_listed_element_counts_only_where_it_can_be_seen(self):
        close = (("Close", 1, [0, 0, 20, 20]),)
        for name, fields in (("hidden", {"isHidden": True}), ("clear", {"alpha": 0})):
            with self.subTest(name):
                tree = self.view("UIWindow", [0, 0, 400, 800], self.view("UIView", [0, 0, 400, 800], listed=close, **fields))
                self.assertIsNone(self.find(tree, type="button", label="Close"))
        for name, frame, traits in (("empty", [0, 0, 0, 20], 1), ("no number", ["NaN", 0, 20, 20], 1),
                                    ("no trait", [0, 0, 20, 20], None)):
            with self.subTest(name):
                tree = self.view("UIWindow", [0, 0, 400, 800], listed=(("Close", traits, frame),))
                self.assertIsNone(self.find(tree, type="button", label="Close"))


class CaptureTests(unittest.TestCase):
    """When the replay stops reading, with each reading taking 20 seconds."""

    def capture(self, *widths, wait=None, client=None):
        replay = runpy.run_path(str(ROOT / "tools/app-scenario"))
        clock, left = [0], iter(widths)

        def command(*_):
            clock[0] += 20
            box = [0, 0, next(left), 800]
            return json.dumps({"class": "UIWindow", "frame": box, "bounds": box, "rootFrame": box, "isHidden": False,
                               "alpha": 1, "backgroundColor": None, "tintColor": None, "children": [],
                               "layer": {"position": [0, 0], "bounds": box, "transform": [1, 0, 0, 0] * 4,
                                         "cornerRadius": 0, "opacity": 1}})

        with patch.object(replay["time"], "monotonic", lambda: clock[0]), patch.object(replay["time"], "sleep"):
            tree, settled = replay["capture"](command, wait or WAIT, None, client and replay["Client"](False))
        return tree["rootFrame"][2], settled, clock[0] // 20

    def test_a_screen_at_rest_gets_its_readings_after_the_limit(self):
        self.assertEqual(self.capture(400, 400, 400, 400, 1), (400, True, 4))
        self.assertEqual(self.capture(*[400] * 5, 1, client=True), (400, True, 5))

    def test_the_first_change_after_the_limit_fails_the_step(self):
        self.assertEqual(self.capture(400, 401, 401, 401, 401, 401), (401, False, 2))
        self.assertEqual(self.capture(400, 400, 400, 401, 401, 401, 401), (401, False, 4))

    def test_a_wait_that_does_not_hold_after_the_limit_fails_the_step(self):
        self.assertEqual(self.capture(*[400] * 9, wait={"type": "button", "label": "Add"}), (400, False, 2))


class CheckTests(unittest.TestCase):
    def manifest(self, *steps):
        with tempfile.TemporaryDirectory() as directory:
            (Path(directory) / "scenario.json").write_text(json.dumps(document(*steps)))
            return app_scenario.manifest(Path(directory))[0]

    def test_a_scenario_relaunches_up_to_three_times_with_a_wait_alone(self):
        steps = self.manifest(LAUNCH, again(1), again(2),
                              again(3, wait={"type": "button", "label": "Add"}))["steps"]
        self.assertEqual([step["action"] for step in steps], ["launch"] + ["relaunch"] * 3)

    def test_each_other_form_is_refused(self):
        changed = {"snapshot": {"fixtures": [], "changed": True}}
        for name, steps, said in (
                ("step 0", (again(),), "action"),
                ("a fourth", (LAUNCH, again(1), again(2), again(3), again(4)), "relaunch count: more than 3"),
                ("changed", (LAUNCH, again(wait=changed)), "wait"),
                ("no wait", (LAUNCH, {"id": "again", "action": "relaunch"}), "wait"),
                ("reactivate", (LAUNCH, again(reactivate=True)), "step fields"),
                ("element", (LAUNCH, again(element={"type": "any"})), "step fields"),
                ("point", (LAUNCH, again(point=[0.5, 0.5])), "step fields"),
                ("orientation", (LAUNCH, again(orientation="portrait")), "step fields"),
                ("arguments", (LAUNCH, again(arguments=["-x"])), "step fields")):
            with self.subTest(name), self.assertRaisesRegex(ValueError, "^invalid scenario " + said + "$"):
                self.manifest(*steps)

    def test_the_device_stays_on_its_side_through_a_relaunch(self):
        turn = {"id": "turn", "action": "rotate", "orientation": "landscape", "wait": WAIT}
        allow = {"id": "allow", "action": "permission", "service": "notifications", "answer": "grant",
                 "wait": WAIT}
        with self.assertRaisesRegex(ValueError, "permission step while the device is on its side"):
            self.manifest(LAUNCH, turn, again(), allow)

    def test_a_relaunch_records_its_first_reading_as_the_launch_does(self):
        for action in ("launch", "relaunch"):
            self.assertTrue(run.scenario_first_reading_valid({"waitHeldAtFirstReading": False}, action))
            self.assertFalse(run.scenario_first_reading_valid({}, action))
        self.assertFalse(run.scenario_first_reading_valid({"waitHeldAtFirstReading": False}, "tap"))

    def test_the_runner_ends_the_app_and_launches_it_again(self):
        sources = ROOT / "oracle/OracleHost/Sources/AppScenario"
        swift = (sources / "ScenarioTests.swift").read_text()
        branch = swift[swift.index('case "relaunch":'):swift.index('case "tap", "press", "swipe", "type":')]
        order = [branch.index(part) for part in
                 ("app.terminate()", "app.wait(for: .notRunning", "app.launch()")]
        self.assertEqual(order, sorted(order))
        self.assertNotIn("XCUIApplication(", branch)
        self.assertIn('step.action == "launch" || step.action == "relaunch"', swift)
        self.assertIn("captureRequests(exchange, next: next)", (sources / "Capture.swift").read_text())


class ServedFixtureTests(unittest.TestCase):
    def test_a_relaunch_sets_the_served_marks_aside_and_the_run_still_counts_them(self):
        with tempfile.TemporaryDirectory() as temporary:
            exchange = Path(temporary) / "exchange"
            exchange.mkdir()
            (Path(temporary) / "main.swift").write_text(
                "import Foundation\n"
                "try setAsideServedFixtures(in: URL(fileURLWithPath: CommandLine.arguments[1]))\n")
            program = Path(temporary) / "aside"
            subprocess.run(["swiftc", str(ROOT / "oracle/OracleHost/Sources/AppScenario/SnapshotSelection.swift"),
                            str(Path(temporary) / "main.swift"), "-o", str(program)], check=True, timeout=HANG_LIMIT)
            for launch in range(2):
                for name in ("served-0", "served-12"):
                    (exchange / name).touch()
                (exchange / "sample-tree-0.json").touch()
                subprocess.run([str(program), str(exchange)], check=True, timeout=HANG_LIMIT)
                # What a wait of the new process looks for is gone; other files stay.
                self.assertEqual(sorted(path.name for path in exchange.iterdir()),
                                 ["earlier-served-0", "earlier-served-12", "sample-tree-0.json"], launch)
            for index in (0, 12):
                self.assertTrue(app_scenario.served_mark(exchange, index).is_file())
            self.assertFalse(app_scenario.served_mark(exchange, 1).exists())
            (exchange / "served-1").touch()
            self.assertEqual(app_scenario.served_mark(exchange, 1).name, "served-1")
        swift = (ROOT / "oracle/OracleHost/Sources/AppScenario/ScenarioTests.swift").read_text()
        branch = swift[swift.index('case "relaunch":'):swift.index('case "tap", "press", "swipe", "type":')]
        order = [branch.index(part) for part in
                 ("app.wait(for: .notRunning", "setAsideServedFixtures(in: directory)", "app.launch()")]
        self.assertEqual(order, sorted(order))


def window():
    frame = [0, 0, 402, 874]
    return {"class": "UIWindow", "frame": frame, "bounds": frame, "rootFrame": frame, "isHidden": False,
            "alpha": 1, "backgroundColor": None, "tintColor": None, "children": [],
            "layer": {"position": [201, 437], "bounds": frame, "cornerRadius": 0, "opacity": 1,
                      "transform": [1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1]}}


class ReplayTests(unittest.TestCase):
    def setUp(self):
        temporary = tempfile.TemporaryDirectory()
        self.addCleanup(temporary.cleanup)
        self.root = Path(temporary.name)
        self.runner = runpy.run_path(str(ROOT / "tools/app-scenario"))
        self.pids = self.root / "pids"
        self.addCleanup(self.end_stand_ins)

    def end_stand_ins(self):
        for pid in self.started():
            with contextlib.suppress(ProcessLookupError):
                os.kill(pid, signal.SIGKILL)

    def started(self):
        return [int(line) for line in self.pids.read_text().split()] if self.pids.exists() else []

    def running(self, pid):
        try:
            return (Path(f"/proc/{pid}/stat").read_text().rpartition(")")[2].split()[0]) != "Z"
        except FileNotFoundError:
            return False

    def replay(self, *, app=f"exec sleep {LASTS}", second=None, tree="cat \"$TREE\"", logs=None):
        """tools/app-scenario on a scenario of a launch and a relaunch. `app` is the shell command of
        each session's process, `second` that of the second one; a session says which one it is."""
        directory = self.root / "app"
        (directory / "src").mkdir(parents=True, exist_ok=True)
        data = json.dumps(document(LAUNCH, again())).encode()
        (directory / "scenario.json").write_bytes(data)
        logs = logs or [["Own: run 1"], ["Own: run 1", "Own: run 2"]]
        pin = (ROOT / "oracle/ORACLE_ENV.json").read_bytes()
        (directory / "recorded-trees.json").write_text(json.dumps({
            "result": 1, "ok": True, "exit": 0, "schema": self.runner["compare"].SCHEMA,
            "scenario_sha256": hashlib.sha256(data).hexdigest(),
            "oracle_env_sha256": hashlib.sha256(pin).hexdigest(), "unmatched_requests": [],
            "steps": [{"id": step, "tree": window(), "logs": lines, "waitHeldAtFirstReading": False}
                      for step, lines in zip(("launch", "again1"), logs)]}))
        (self.root / "tree.json").write_text(json.dumps(window()))
        calls = self.root / "calls"
        calls.unlink(missing_ok=True)
        nashi = self.root / "nashi"
        nashi.write_text(f"""#!/bin/sh
TREE='{self.root / "tree.json"}'
echo "$*" >> '{calls}'
if [ $1 = tree ]; then
  {tree}
fi
if [ $1 = run ]; then
  number=$(grep -c '^run ' '{calls}')
  id=$(printf '%032d' $number)
  mkdir -p .nashi/sessions/$id
  printf 'Own: run %d\\nOwn: cut' $number > .nashi/sessions/$id/output.log
  if [ $number = 2 ]; then
    ( {second or app} ) >/dev/null 2>&1 &
  else
    ( {app} ) >/dev/null 2>&1 &
  fi
  echo $! > .nashi/sessions/$id/pid
  echo $! >> '{self.pids}'
  echo "{{\\"session\\": \\"$id\\"}}"
fi
""")
        nashi.chmod(0o755)
        with contextlib.redirect_stdout(io.StringIO()) as out, contextlib.redirect_stderr(io.StringIO()):
            try:
                status, error = self.runner["replay"](directory, None, nashi=nashi), ""
            except ValueError as raised:
                status, error = None, str(raised)
        commands = [line.split()[0] for line in calls.read_text().splitlines()]
        return status, out.getvalue(), error, commands

    def test_the_log_goes_over_both_processes_and_neither_is_left(self):
        status, out, error, commands = self.replay()
        self.assertEqual((status, out, error), (0, "launch: PASS\nagain1: PASS\n", ""))
        self.assertEqual((commands.count("build"), commands.count("run")), (1, 2))
        self.assertEqual(len(self.started()), 2)
        self.assertEqual([pid for pid in self.started() if self.running(pid)], [])

    def test_lines_of_the_first_process_alone_do_not_pass_the_relaunch(self):
        status, out, _, _ = self.replay(logs=[["Own: run 1"], ["Own: run 1"]])
        self.assertEqual(status, 1)
        self.assertIn("again1: FAIL: logs:", out)

    def test_an_app_that_ignores_the_request_to_end_is_killed_before_the_next(self):
        # The second process says whether the first is still there when it starts.
        first = f"trap '' TERM; exec sleep {LASTS}"
        with patch.dict(self.runner["Running"].end.__globals__, {"END_WAIT": 0.2}):
            status, out, error, commands = self.replay(app=first, second=f"exec sleep {LASTS}")
        self.assertEqual((status, error), (0, ""), out)
        self.assertEqual([pid for pid in self.started() if self.running(pid)], [])

    def test_an_app_that_does_not_end_fails_the_relaunch_and_starts_no_other(self):
        with patch.dict(self.runner["Running"].end.__globals__, {"END_WAIT": 0, "KILL_WAIT": 0}), \
                patch.object(signal, "pidfd_send_signal"):
            status, _, error, commands = self.replay()
        # The end of the replay reaches the same process and says so too.
        self.assertEqual((status, error), (None, "the app did not end"))
        self.assertEqual(commands.count("run"), 1)

    def test_an_app_that_ended_before_the_relaunch_fails_it(self):
        # It ends once the launch step has been read.
        status, _, error, commands = self.replay(
            app=f"exec sleep {LASTS}",
            tree=f"cat \"$TREE\"; if [ \"$2\" = --no-client ]; then kill $(cat '{self.pids}'); fi")
        self.assertEqual((status, error), (None, "again1: the app had ended before the relaunch"))
        self.assertEqual(commands.count("run"), 1)

    def test_an_app_that_ends_by_itself_while_it_starts_again_fails_the_relaunch(self):
        status, _, error, commands = self.replay(
            second="exec sleep 0.2",
            tree="if [ $(grep -c '^run ' \"$(dirname \"$TREE\")/calls\") = 2 ]; then sleep 0.5; exit 1; fi; cat \"$TREE\"")
        self.assertEqual((status, error), (None, "again1: the app ended while it started again"))
        self.assertEqual(commands.count("run"), 2)

    def test_a_turn_is_made_as_the_step_says_whatever_the_recording_shows(self):
        runner = runpy.run_path(str(ROOT / "tools/app-scenario"))
        upright = runner["compare"].loads(json.dumps(window()))
        turn = {"id": "turn", "action": "rotate", "orientation": "landscape", "wait": WAIT}
        steps = [LAUNCH, turn, again(), {**turn, "id": "turn2", "orientation": "portrait"}]
        records = [{"tree": upright, "waitHeldAtFirstReading": False}] * 4
        commands = []
        with patch.dict(runner["replay_steps"].__globals__, {"capture": lambda *args: (upright, True)}), \
                patch.object(runner["compare"], "compare_snapshot"), contextlib.redirect_stdout(io.StringIO()):
            runner["replay_steps"](lambda *args: commands.append(args), steps, records, relaunch=lambda: None)
        self.assertEqual(commands, [("set", "orientation", "landscape"), ("tree", "--no-client"),
                                    ("set", "orientation", "landscape"), ("set", "orientation", "portrait")])

    def relaunch_commands(self, recorded, *steps):
        """What the replay asks of nashi for `steps` after the launch, where every window is `recorded`."""
        runner = runpy.run_path(str(ROOT / "tools/app-scenario"))
        tree = runner["compare"].loads(json.dumps(recorded))
        steps = [LAUNCH, *steps]
        records = [{"tree": tree, "waitHeldAtFirstReading": False}] * len(steps)
        commands = []
        with patch.dict(runner["replay_steps"].__globals__, {"capture": lambda *args: (tree, True)}), \
                patch.object(runner["compare"], "compare_snapshot"), contextlib.redirect_stdout(io.StringIO()):
            runner["replay_steps"](lambda *args: commands.append(args), steps, records,
                                   relaunch=lambda: commands.append(("relaunch",)))
        return commands

    def test_a_new_session_is_turned_to_where_the_last_rotate_step_left_the_device(self):
        turn = {"id": "turn", "action": "rotate", "orientation": "landscape", "wait": WAIT}
        back = {"id": "back", "action": "rotate", "orientation": "portrait", "wait": WAIT}
        sideways = [("tree", "--no-client"), ("set", "orientation", "landscape")]
        # The recorded window stays upright, as of an app that does not follow the device.
        self.assertEqual(self.relaunch_commands(window(), turn, again(1), again(2)),
                         [("set", "orientation", "landscape")] + [("relaunch",), *sideways] * 2)
        self.assertEqual(self.relaunch_commands(window(), turn, back, again()),
                         [("set", "orientation", "landscape"), ("set", "orientation", "portrait"), ("relaunch",)])

    def test_a_wide_window_without_a_rotate_step_turns_no_session(self):
        wide = dict(window(), rootFrame=[0, 0, 874, 402])
        self.assertEqual(self.relaunch_commands(wide, again()), [("relaunch",)])

    def test_a_private_app_hears_what_became_of_its_process_and_no_text_of_its_own(self):
        private = runpy.run_path(str(ROOT / "tools/app-scenario"))
        said = []

        class Kept:
            where = "apps/own/private/replay.log"
            keep = staticmethod(said.append)

        steps = [{**LAUNCH}, {**again()}]
        records = [{"tree": private["compare"].loads(json.dumps(window())), "waitHeldAtFirstReading": False}] * 2
        ended = private["Ending"]("the app did not end")
        with patch.dict(private["replay_steps"].__globals__,
                        {"capture": lambda *args: (records[0]["tree"], True)}), \
                patch.object(private["compare"], "compare_snapshot"), \
                contextlib.redirect_stdout(io.StringIO()), \
                self.assertRaises(private["Plain"]) as raised:
            def relaunch():
                raise ended
            kept = Kept()
            kept.mask = lambda value: value
            private["replay_steps"](None, steps, records, private=kept, relaunch=relaunch)
        self.assertEqual(str(raised.exception),
                         "step 1: the app did not end (Ending); see apps/own/private/replay.log")
        self.assertEqual(said, ["step 1: the app did not end"])


if __name__ == "__main__":
    unittest.main()
