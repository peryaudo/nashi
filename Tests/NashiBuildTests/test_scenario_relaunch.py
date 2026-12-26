# SPDX-License-Identifier: Apache-2.0
"""A `relaunch` step of tools/app-scenario on the target: the app keeps its data (oracle/README.md)."""
import contextlib
import hashlib
import io
import json
from pathlib import Path
import runpy
import shutil
import tempfile
import unittest
from unittest.mock import patch

REPOSITORY = Path(__file__).resolve().parents[2]
APP = REPOSITORY / "Tests/RelaunchApp"


def window(width, height):
    frame = [0, 0, width, height]
    return {"class": "UIWindow", "frame": frame, "bounds": frame, "rootFrame": frame, "isHidden": False,
            "alpha": 1, "backgroundColor": None, "tintColor": None, "children": [],
            "layer": {"position": [width / 2, height / 2], "bounds": frame, "cornerRadius": 0, "opacity": 1,
                      "transform": [1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1]}}


def expected_logs():
    """What the app says by the end of each step: the stored values go on, the view's count starts again."""
    lines = ["start", "shows defaults 0 file 0 state 0"]
    steps = [list(lines)]
    for added in (["added defaults 1 file 1 state 1"], ["start", "shows defaults 1 file 1 state 0"], [],
                  ["added defaults 2 file 2 state 1"], ["start", "shows defaults 2 file 2 state 0"]):
        lines += added
        steps.append(list(lines))
    return [["Relaunch: " + line for line in step] for step in steps]


class RelaunchOnTargetTests(unittest.TestCase):
    def test_a_relaunched_app_keeps_what_it_stored_upright_and_turned(self):
        runner = runpy.run_path(str(REPOSITORY / "tools/app-scenario"))
        with tempfile.TemporaryDirectory() as temporary:
            app = Path(temporary)
            shutil.copytree(APP / "src", app / "src", ignore=shutil.ignore_patterns(".build", "Generated"))
            shutil.copytree(APP / "fixtures", app / "fixtures")
            # The test app stays upright; this one follows the device, so that the turn reaches the window.
            source = app / "src/Sources/main.swift"
            upright = source.read_text()
            self.assertEqual(upright.count("        .portrait\n"), 1)
            source.write_text(upright.replace("        .portrait\n", "        .all\n"))
            data = (APP / "scenario.json").read_bytes()
            (app / "scenario.json").write_bytes(data)
            manifest = json.loads(data)
            steps = []
            for step, logs in zip(manifest["steps"], expected_logs(), strict=True):
                turned = step["id"] in ("turn", "add-turned", "again-turned")
                record = {"id": step["id"], "tree": window(874, 402) if turned else window(402, 874), "logs": logs}
                if step["action"] in ("launch", "relaunch"):
                    record["waitHeldAtFirstReading"] = False
                steps.append(record)
            pin = (REPOSITORY / "oracle/ORACLE_ENV.json").read_bytes()
            (app / "recorded-trees.json").write_text(json.dumps({
                "result": 1, "ok": True, "exit": 0, "schema": runner["compare"].SCHEMA,
                "scenario_sha256": hashlib.sha256(data).hexdigest(),
                "oracle_env_sha256": hashlib.sha256(pin).hexdigest(), "unmatched_requests": [], "steps": steps}))
            seen = []
            # The trees are the oracle's to judge; here the log lines and the turn of the window are.
            with patch.object(runner["compare"], "compare_snapshot",
                              side_effect=lambda expected, actual, *args, **kwargs: seen.append(actual)), \
                    contextlib.redirect_stdout(io.StringIO()) as output:
                status = runner["replay"](app, None, nashi=REPOSITORY / "nashi")
        ids = [step["id"] for step in manifest["steps"]]
        self.assertEqual((status, output.getvalue()), (0, "".join(f"{name}: PASS\n" for name in ids)))
        sideways = [tree["rootFrame"][2] > tree["rootFrame"][3] for tree in seen]
        self.assertEqual(sideways, [False, False, False, True, True, True])

    def test_the_replay_matches_the_simulators_recording_at_every_step(self):
        runner = runpy.run_path(str(REPOSITORY / "tools/app-scenario"))
        with tempfile.TemporaryDirectory() as temporary:
            app = Path(temporary)
            shutil.copytree(APP / "src", app / "src", ignore=shutil.ignore_patterns(".build", "Generated"))
            shutil.copytree(APP / "fixtures", app / "fixtures")
            for name in ("scenario.json", "recorded-trees.json"):
                shutil.copyfile(APP / name, app / name)
            with contextlib.redirect_stdout(io.StringIO()) as output:
                status = runner["replay"](app, None, nashi=REPOSITORY / "nashi")
        ids = [step["id"] for step in json.loads((APP / "scenario.json").read_bytes())["steps"]]
        self.assertEqual((status, output.getvalue()), (0, "".join(f"{name}: PASS\n" for name in ids)))


if __name__ == "__main__":
    unittest.main()
