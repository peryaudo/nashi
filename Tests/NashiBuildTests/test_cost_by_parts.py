# SPDX-License-Identifier: Apache-2.0
"""Check exclusive CPU accounting and the title fixture's drawing work."""
from decimal import Decimal
import json
import os
from pathlib import Path
import signal
import subprocess
import tempfile
import unittest

from test_build import HANG_LIMIT
from test_still_screen_cost import DESCRIPTION, picture

HERE = Path(__file__).resolve().parent
REPOSITORY = HERE.parent.parent
PARTS = set("""
    startup bodies canvas timeline
    passInitial passState passTimeline passOpacity passColor passOffset passScale passOther passLayout
    animationSteps layout textMeasure textLayout
    graphicsFill graphicsStroke graphicsText graphicsImage graphicsLayer
    trialFill trialStroke trialText trialImage trialLayer
    imageDecode imageScale paintShapes paintTexts paintImages paintShadows paintGroups statusBar png rest
""".split())


class CostByPartsTests(unittest.TestCase):
    def test_modifier_and_layer_closures_are_charged_to_app_callbacks(self):
        with tempfile.TemporaryDirectory(prefix="nashi-cost-callbacks-") as scratch:
            project = Path(scratch)
            sources = project / "Sources"
            sources.mkdir()
            (sources / "App.swift").write_bytes((HERE / "SwiftUICostCallbacks.swift").read_bytes())
            (project / "project.yml").write_text(DESCRIPTION)
            env = dict(os.environ, NASHI_COST_PARTS="1")

            def command(*arguments):
                result = subprocess.run([REPOSITORY / "nashi", *arguments, "--json"], cwd=project,
                                        env=env, capture_output=True, text=True, timeout=HANG_LIMIT)
                self.assertEqual(result.returncode, 0, result.stderr + result.stdout)
                return json.loads(result.stdout)

            command("build")
            for arguments in ((), ("--arg=--clip",)):
                with self.subTest(arguments=arguments):
                    session = project / ".nashi/sessions" / command("run", *arguments)["session"]
                    pid = int((session / "pid").read_text())
                    try:
                        command("clock")
                        output = (session / "output.log").read_text().splitlines()
                    finally:
                        try:
                            os.kill(pid, signal.SIGKILL)
                        except ProcessLookupError:
                            pass
                    app_bodies = output.count("Cost callback app body")
                    renderers = output.count("Cost callback renderer")
                    modifier_prefix = "Cost callback modifier body "
                    layer_prefix = "Cost callback layer "
                    modifier_work = [int(line.removeprefix(modifier_prefix)) for line in output
                                     if line.startswith(modifier_prefix)]
                    layer_work = [int(line.removeprefix(layer_prefix)) for line in output
                                  if line.startswith(layer_prefix)]
                    self.assertGreater(app_bodies, 0)
                    self.assertTrue(modifier_work)
                    self.assertGreater(renderers, 0)
                    self.assertEqual(len(layer_work), renderers)
                    rows = [line.split() for line in output if line.startswith("nashi-cost ")]
                    self.assertEqual(len(rows), 2 * len(PARTS))
                    totals = {row[1]: (Decimal(row[2]), int(row[3])) for row in rows[-len(PARTS):]}
                    self.assertEqual(totals["bodies"][1], app_bodies + len(modifier_work))
                    self.assertEqual(totals["canvas"][1], renderers)
                    self.assertEqual(totals["graphicsLayer"][1], renderers)
                    self.assertGreaterEqual(totals["bodies"][0], Decimal(sum(modifier_work)) / 1_000_000)
                    self.assertGreaterEqual(totals["canvas"][0], Decimal(sum(layer_work)) / 1_000_000)

    def test_title_reports_exclusive_costs_without_changing_the_session(self):
        with tempfile.TemporaryDirectory(prefix="nashi-cost-parts-") as scratch:
            project = Path(scratch)
            catalog = project / "Sources/Art.xcassets"
            info = {"author": "xcode", "version": 1}
            for name, size in (("sky", (500, 900)), ("lantern", (250, 330))):
                asset = catalog / f"{name}.imageset"
                asset.mkdir(parents=True)
                (asset / "art.png").write_bytes(picture(*size))
                (asset / "Contents.json").write_text(json.dumps({
                    "info": info, "images": [{"idiom": "universal", "filename": "art.png"}],
                }))
            (catalog / "Contents.json").write_text(json.dumps({"info": info}))
            (project / "Sources/App.swift").write_bytes((HERE / "SwiftUICostByParts.swift").read_bytes())
            (project / "project.yml").write_text(DESCRIPTION)
            fonts = REPOSITORY / "conformance/fonts"
            environment = dict(os.environ, NASHI_CANVAS_COUNTS="1",
                               NASHI_SYSTEM_FONT_REGULAR=str(fonts / "LiberationSans-Regular.ttf"),
                               NASHI_SYSTEM_FONT_BOLD=str(fonts / "LiberationSans-Bold.ttf"))
            environment.pop("NASHI_COST_PARTS", None)

            def command(*arguments, env=environment):
                result = subprocess.run([REPOSITORY / "nashi", *arguments, "--json"], cwd=project,
                                        env=env, capture_output=True, text=True, timeout=HANG_LIMIT)
                self.assertEqual(result.returncode, 0, result.stderr + result.stdout)
                return json.loads(result.stdout)

            command("build")
            baseline = self.session(project, command, environment, enabled=False)
            repeats = 3 if os.getenv("NASHI_MEASURE_COST_FIXTURE") else 1
            for _ in range(repeats):
                self.assertEqual(self.session(project, command, environment, enabled=True), baseline)

    def session(self, project, command, environment, *, enabled):
        env = dict(environment, NASHI_COST_PARTS="1") if enabled else environment
        launch_load = os.getloadavg()[0]
        session = project / ".nashi/sessions" / command("run", env=env)["session"]
        pid = int((session / "pid").read_text())
        log = session / "output.log"

        def reports_so_far():
            return sum(line.startswith("nashi-cost ") for line in log.read_text().splitlines()) // len(PARTS)

        try:
            frame = project / "screen.png"
            command("clock", env=env)
            launch_end = reports_so_far()
            tap_load = os.getloadavg()[0]
            command("tap", "160,250", env=env)
            tap_end = reports_so_far()
            picture_load = os.getloadavg()[0]
            command("screenshot", "-o", frame, env=env)
            picture_end = reports_so_far()
            clock = command("clock", env=env)
            output = log.read_text().splitlines()
            callbacks = [line for line in output if line.startswith("Title fixture ")]
            self.assertEqual(callbacks.count("Title fixture tap"), 1, output[-len(PARTS):])
            lines = [line for line in output if line.startswith("nashi-cost ")]
            if enabled:
                stat = Path(f"/proc/{pid}/stat").read_text().rpartition(")")[2].split()
                ticks_per_second = os.sysconf("SC_CLK_TCK")
                cpu = Decimal(sum(map(int, stat[11:13]))) * 1000 / ticks_per_second
                reports = self.check_reports(lines, cpu, ticks_per_second)
                last = reports[-1]
                # Clock and screenshot issue one clock-rest request. A tap issues one on each side.
                self.assertEqual((launch_end, tap_end - launch_end, picture_end - tap_end,
                                  len(reports) - picture_end), (2, 3, 2, 2))
                self.check_fixture_counts(reports[launch_end - 1], reports[tap_end - 1])
                if os.getenv("NASHI_MEASURE_COST_FIXTURE"):
                    start = 0
                    stages = (("launch", launch_end, launch_load), ("tap", tap_end, tap_load),
                              ("picture", picture_end, picture_load))
                    for stage, end, load in stages:
                        parts = []
                        for name, (ms, calls, _, _) in reports[end - 1].items():
                            if start:
                                old_ms, old_calls, _, _ = reports[start - 1][name]
                                ms, calls = ms - old_ms, calls - old_calls
                            if ms or calls:
                                parts.append(f"{name}={ms}/{calls}")
                        print(f"Fixture {stage} load={load:.2f} {' '.join(parts)}")
                        start = end
                renders = sum(line.startswith("Title fixture canvas ") for line in callbacks)
                timelines = sum(line.startswith("Title fixture timeline ") for line in callbacks)
                passes = sum(line.startswith("nashi: view pass=") for line in output)
                self.assertEqual(last["canvas"][1], renders)
                self.assertEqual(last["timeline"][1], timelines)
                self.assertEqual(sum(entry[1] for name, entry in last.items() if name.startswith("pass")), passes)
                self.assertEqual(last["graphicsFill"][1], 52 * renders)
                self.assertEqual(last["graphicsStroke"][1], 26 * renders)
                self.assertEqual(last["trialStroke"][1], 26 * renders)
                self.assertEqual(last["trialFill"][1], 0)
            else:
                self.assertEqual(lines, [])
            return callbacks, frame.read_bytes(), clock
        finally:
            try:
                os.kill(pid, signal.SIGKILL)
            except ProcessLookupError:
                pass

    def check_reports(self, lines, cpu, ticks_per_second):
        width = len(PARTS)
        self.assertEqual(len(lines) % width, 0)
        reports = []
        previous = {}
        for index in range(0, len(lines), width):
            report = {}
            for line in lines[index:index + width]:
                _, part, total, calls, delta, new_calls = line.split()
                self.assertNotIn(part, report)
                entry = Decimal(total), int(calls), Decimal(delta), int(new_calls)
                old_total, old_calls, _, _ = previous.get(part, (0, 0, 0, 0))
                self.assertEqual(entry[:2], (old_total + entry[2], old_calls + entry[3]))
                self.assertGreaterEqual(entry[2], 0)
                self.assertGreaterEqual(entry[3], 0)
                report[part] = entry
            self.assertEqual(set(report), PARTS)
            previous = report
            reports.append(report)
        self.assertTrue(reports, "no cost reports")
        measured = sum(entry[0] for entry in previous.values())
        # /proc reports user and system CPU separately, rounded down to a tick each.
        tolerance = Decimal(2 * 1000) / ticks_per_second
        self.assertGreater(measured, 0)
        self.assertAlmostEqual(measured, cpu, delta=tolerance)
        self.assertEqual(previous["startup"][1], 1)
        self.assertEqual(previous["png"][1], 1)
        return reports

    def check_fixture_counts(self, launch, through_tap):
        causes = {
            "passInitial": (1, 0), "passState": (1, 1), "passTimeline": (149, 150),
            "passOpacity": (0, 0), "passColor": (0, 0), "passOffset": (300, 300),
            "passScale": (0, 0), "passOther": (0, 0), "passLayout": (1, 0),
            "animationSteps": (300, 300), "timeline": (151, 151), "canvas": (152, 151),
        }
        for part, counts in causes.items():
            self.assertEqual((launch[part][1], through_tap[part][1] - launch[part][1]), counts, part)


if __name__ == "__main__":
    unittest.main()
