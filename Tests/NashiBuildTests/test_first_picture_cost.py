# SPDX-License-Identifier: Apache-2.0
"""Count the work of painting the first picture of an image-heavy app."""
import json
import os
from pathlib import Path
import re
import signal
import subprocess
import tempfile
import unittest

from test_build import HANG_LIMIT
from test_still_screen_cost import DESCRIPTION, picture

HERE = Path(__file__).resolve().parent
REPOSITORY = HERE.parent.parent


class FirstPictureCostTests(unittest.TestCase):
    def test_first_picture_work(self):
        self.check_picture(moving=False)

    def test_first_picture_with_a_moving_canvas(self):
        self.check_picture(moving=True)

    def test_first_picture_with_a_moving_canvas_and_animation(self):
        self.check_picture(moving=True, blinking=True)

    def test_first_picture_with_a_moving_canvas_and_solid_color_animation(self):
        self.check_picture(moving=True, changing_color=True)

    def test_due_timeline_runs_inside_an_animation_pass(self):
        self.check_picture(moving=True, coincident_timeline=True)

    def test_repeated_strokes_reuse_their_bitmap_trials(self):
        self.check_picture(moving=True, repeated_strokes=True)

    def test_repeated_text_reuses_its_bitmap_trials(self):
        self.check_picture(moving=True, repeated_text=True)

    def test_fixed_images_reuse_their_bitmap_trials(self):
        self.check_picture(moving=True, repeated_images=True)

    def test_trials_survive_repeated_draws_of_a_grid(self):
        self.check_picture(moving=True, repeated_grid=True)

    def check_picture(self, *, moving, blinking=False, repeated_strokes=False, repeated_text=False,
                      repeated_images=False, repeated_grid=False, changing_color=False,
                      coincident_timeline=False):
        with tempfile.TemporaryDirectory(prefix="nashi-first-picture-") as scratch:
            project = Path(scratch)
            sources = project / "Sources"
            sources.mkdir()
            (sources / "App.swift").write_bytes((HERE / "SwiftUIFirstPicture.swift").read_bytes())
            (project / "project.yml").write_text(DESCRIPTION)
            catalog = sources / "Art.xcassets"
            info = {"author": "xcode", "version": 1}
            poster_width, poster_height = (3600, 4200) if moving else (1600, 1800)
            tile_width, tile_height = (1600, 1200) if moving else (768, 640)
            entries = [("poster", poster_width, poster_height)]
            entries.extend((f"tile-{i}", tile_width + i, tile_height) for i in range(12))
            for name, width, height in entries:
                asset = catalog / f"{name}.imageset"
                asset.mkdir(parents=True)
                (asset / "art.png").write_bytes(picture(width, height))
                (asset / "Contents.json").write_text(json.dumps({
                    "info": info, "images": [{"idiom": "universal", "filename": "art.png"}],
                }))
            (catalog / "Contents.json").write_text(json.dumps({"info": info}))

            fonts = REPOSITORY / "conformance/fonts"
            env = dict(os.environ, NASHI_PAINT_COUNTS="1", NASHI_CANVAS_COUNTS="1",
                       NASHI_SYSTEM_FONT_REGULAR=str(fonts / "LiberationSans-Regular.ttf"),
                       NASHI_SYSTEM_FONT_BOLD=str(fonts / "LiberationSans-Bold.ttf"))

            def command(*args):
                result = subprocess.run([REPOSITORY / "nashi", *args, "--json"], cwd=project,
                                        env=env,
                                        capture_output=True, text=True, timeout=HANG_LIMIT)
                self.assertEqual(result.returncode, 0, result.stderr)
                return json.loads(result.stdout)

            command("build")
            arguments = ("--arg=--moving-title",) if moving else ()
            if blinking:
                arguments += ("--arg=--blinking-title",)
            if changing_color:
                arguments += ("--arg=--changing-color",)
            if coincident_timeline:
                arguments += ("--arg=--scale-mark", "--arg=--coincident-timeline")
            if repeated_strokes:
                arguments += ("--arg=--repeat-strokes",)
            if repeated_text:
                arguments += ("--arg=--repeat-text",)
            if repeated_images:
                arguments += ("--arg=--repeat-images",)
            if repeated_grid:
                arguments += ("--arg=--repeat-grid",)
            session = project / ".nashi/sessions" / command("run", *arguments)["session"]
            pid = int((session / "pid").read_text())
            try:
                frame = project / "first.png"
                command("screenshot", "-o", frame)
                self.assertTrue(frame.read_bytes().startswith(b"\x89PNG\r\n\x1a\n"))
                output = (session / "output.log").read_text().splitlines()
            finally:
                try:
                    os.kill(pid, signal.SIGKILL)
                except ProcessLookupError:
                    pass

            callbacks = [line for line in output if line.startswith("FirstPicture ")]
            if coincident_timeline:
                prefix = "FirstPicture timeline "
                dates = [float(line.removeprefix(prefix)) for line in callbacks if line.startswith(prefix)]
                callbacks = [line for line in callbacks if not line.startswith(prefix)]
                expected_dates = [788_961_600.0, 788_961_600.0]
                date = expected_dates[-1]
                for _ in range(300):
                    date += 1.0 / 120
                    date += 1.0 / 120
                    expected_dates.append(date)
                self.assertEqual(dates, expected_dates)
            renderer_runs = 151 if blinking or changing_color else 150 if moving else 0
            if coincident_timeline:
                renderer_runs = 302
            self.assertEqual(callbacks.count("FirstPicture canvas"), renderer_runs)
            callbacks = [line for line in callbacks if line != "FirstPicture canvas"]
            canvas = [tuple(map(int, match.groups())) for line in output if (
                match := re.fullmatch(r"nashi: canvas pass=(\d+) bitmapTrials=(\d+)", line))]
            trials = [0] * renderer_runs
            if repeated_strokes or repeated_text or repeated_images:
                trials[0] = 2
            if repeated_grid:
                trials[0] = 65 + 33 + 17
            self.assertEqual([count for _, count in canvas], trials)
            canvas_passes = [index for index, _ in canvas]
            self.assertEqual(canvas_passes, sorted(set(canvas_passes)))
            if moving:
                view_passes = [int(match[1]) for line in output if (
                    match := re.fullmatch(r"nashi: view pass=(\d+)", line))]
                expected_passes = 152 if blinking or changing_color else 150
                if coincident_timeline:
                    expected_passes = 598
                self.assertEqual(len(view_passes), expected_passes)
                self.assertEqual(view_passes, list(range(1, expected_passes + 1)))
            counts = [tuple(map(int, match.groups())) for line in output if (
                match := re.fullmatch(r"nashi: painted shapes=(\d+) texts=(\d+) shadows=(\d+) images=(\d+)", line))]
            self.assertEqual(callbacks, ["FirstPicture init", "FirstPicture body", "FirstPicture appear"])
            self.assertEqual(counts, [(0, 2, 1, 2)])


if __name__ == "__main__":
    unittest.main()
