# SPDX-License-Identifier: Apache-2.0
"""Rotation observations and old recordings in the version 1 scenario format."""
import json
from pathlib import Path
import runpy
import sys
import tempfile
import unittest

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT / "oracle/OracleHost"))
import app_scenario

APP = ROOT / "Tests/XcodeGenRecordingApp"
OBSERVATION = {"deviceOrientation": "landscapeLeft", "windowBefore": [402, 874],
               "windowAfter": [402, 874], "changedAfterSeconds": None}


class RotationTests(unittest.TestCase):
    def test_replay_reads_an_old_rotate_recording(self):
        manifest, data = app_scenario.manifest(APP)
        reader = runpy.run_path(str(ROOT / "tools/app-scenario"))["recording"]
        pin = (ROOT / "oracle/ORACLE_ENV.json").read_bytes()
        steps = reader(APP / "recorded-trees.json", manifest, data, pin, len(manifest["steps"]))
        self.assertEqual([step["id"] for step in steps], ["launch", "allow", "turn", "turn-back"])
        self.assertNotIn("rotation", steps[2])

    def test_manifest_accepts_only_a_boolean_on_rotate(self):
        manifest, _ = app_scenario.manifest(APP)
        with tempfile.TemporaryDirectory() as temp:
            directory = Path(temp)
            path = directory / "scenario.json"
            for flag in (True, False):
                manifest["steps"][2]["windowMustFollow"] = flag
                path.write_text(json.dumps(manifest))
                self.assertIs(app_scenario.manifest(directory)[0]["steps"][2]["windowMustFollow"], flag)
            for flag in (1, "true", None):
                manifest["steps"][2]["windowMustFollow"] = flag
                path.write_text(json.dumps(manifest))
                with self.assertRaisesRegex(ValueError, "rotate windowMustFollow"):
                    app_scenario.manifest(directory)
            del manifest["steps"][2]["windowMustFollow"]
            manifest["steps"][0]["windowMustFollow"] = True
            path.write_text(json.dumps(manifest))
            with self.assertRaisesRegex(ValueError, "fields"):
                app_scenario.manifest(directory)

    def test_new_observations_are_checked_against_the_step(self):
        check = app_scenario.run.scenario_rotation_valid
        step = {"action": "rotate", "orientation": "landscape"}
        self.assertTrue(check({"rotation": OBSERVATION}, step))
        self.assertFalse(check({"rotation": OBSERVATION}, dict(step, windowMustFollow=True)))
        self.assertFalse(check({}, dict(step, windowMustFollow=True)))
        turned = dict(OBSERVATION, windowAfter=[874, 402], changedAfterSeconds=0.5)
        self.assertTrue(check({"rotation": turned}, dict(step, windowMustFollow=True)))
        for invalid in (True, -1, 6, float("nan"), float("inf")):
            self.assertFalse(check({"rotation": dict(turned, changedAfterSeconds=invalid)}, step))
        for invalid in ([True, 874], [0, 874], [float("inf"), 874], [402]):
            self.assertFalse(check({"rotation": dict(turned, windowBefore=invalid)}, step))
        self.assertFalse(check({"rotation": turned}, {"action": "launch"}))

    def test_window_failure_includes_the_size_and_geometry_request_advice(self):
        step = {"id": "turn", "action": "rotate", "orientation": "landscape", "windowMustFollow": True}
        with tempfile.TemporaryDirectory() as temp:
            exchange = Path(temp)
            (exchange / "app-state.txt").write_text("turn: runningForeground (4)\n")
            (exchange / "rotation-turn.json").write_text(json.dumps(OBSERVATION))
            (exchange / "window-did-not-turn.txt").write_text("turn")
            failure = app_scenario.window_failure(exchange, [step])
            self.assertIsInstance(failure, app_scenario.WindowDidNotTurn)
            self.assertEqual(failure.observation, OBSERVATION)
            self.assertEqual(failure.message.split("\n\n")[1],
                             "turn: The simulator's window did not turn to landscape. Window size: "
                             "402 by 874 points. Tap an app button that sets the supported orientations "
                             "and calls requestGeometryUpdate on its window scene, then wait for a UIWindow "
                             "of the turned size.")


if __name__ == "__main__":
    unittest.main()
