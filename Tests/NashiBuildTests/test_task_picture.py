# SPDX-License-Identifier: Apache-2.0
"""A screen that loads by `task` is at rest, with its loaded texts, when a command of a session returns."""
import json
import os
from pathlib import Path
import signal
import subprocess
import tempfile
import unittest

from test_build import png_pixels

HERE = Path(__file__).resolve().parent
REPOSITORY = HERE.parent.parent
HANG_LIMIT = 300


class TaskPictureTests(unittest.TestCase):
    def test_swiftui_tasks_in_the_picture_of_a_session(self):
        with tempfile.TemporaryDirectory(prefix="nashi-task-picture-") as scratch:
            executable = Path(scratch) / "task-picture"
            flags = json.loads((REPOSITORY / ".build/nashi-target/flags.json").read_bytes())
            compiled = subprocess.run(
                [flags["swiftc"], "-target", flags["triple"], "-swift-version", "6",
                 "-parse-as-library", *flags["swiftc_flags"], str(HERE / "SwiftUITaskPicture.swift"),
                 *flags["link_flags"], "-o", str(executable)],
                capture_output=True, text=True, timeout=HANG_LIMIT)
            self.assertEqual(compiled.returncode, 0, compiled.stderr)
            environment = dict(os.environ,
                               NASHI_SYSTEM_FONT_REGULAR=str(REPOSITORY / "conformance/fonts/LiberationSans-Regular.ttf"),
                               NASHI_SYSTEM_FONT_BOLD=str(REPOSITORY / "conformance/fonts/LiberationSans-Bold.ttf"))

            def command(*args):
                result = subprocess.run([REPOSITORY / "nashi", *args], cwd=scratch, env=environment,
                                        capture_output=True, text=True, timeout=HANG_LIMIT)
                self.assertEqual(result.returncode, 0, result.stderr)
                return result.stdout

            command("install", "task-picture", executable)

            def launch(*arguments):
                options = [option for argument in arguments for option in ("--arg", argument)]
                identifier = command("run", "task-picture", *options).strip()
                session = Path(scratch) / ".nashi/sessions" / identifier
                self.addCleanup(os.kill, int((session / "pid").read_text()), signal.SIGKILL)
                return identifier

            def picture(session):
                image = Path(scratch) / "picture.png"
                command("screenshot", "-o", str(image), "--session", session)
                pixel = png_pixels(image.read_bytes())
                # The middle of the screen, which holds the three texts and not the status bar.
                return [bytes(pixel(x, y)) for y in range(1000, 1600, 2) for x in range(300, 900, 2)]

            def static(*arguments):
                return picture(launch("loaded", *arguments))

            loaded, second, late = static(), static("second"), static("second", "late")
            unloaded, sixth = picture(launch("unloaded")), static("sixth", "late")
            self.assertEqual(len({tuple(shown) for shown in (unloaded, loaded, second, late, sixth)}), 5)

            session = launch()
            self.assertEqual(picture(session), loaded)

            # A new `id` cancels the finished load and starts one, which has ended when the tap returns.
            command("tap", "200,437", "--session", session)
            self.assertEqual(picture(session), second)

            # The load that outlasts the window of an input stays pending until the clock reaches it.
            command("clock", "advance", "60", "--session", session)
            self.assertEqual(picture(session), late)

            # With no frame passing, each further change of `id` from outside still starts its load.
            command("clock", "mode", "manual", "--session", session)
            for _ in range(4):
                command("tap", "200,437", "--session", session)
            command("clock", "advance", "2", "--session", session)
            self.assertEqual(picture(session), sixth)

if __name__ == "__main__":
    unittest.main()
