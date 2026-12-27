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
        with tempfile.TemporaryDirectory(prefix="nashi-first-picture-") as scratch:
            project = Path(scratch)
            sources = project / "Sources"
            sources.mkdir()
            (sources / "App.swift").write_bytes((HERE / "SwiftUIFirstPicture.swift").read_bytes())
            (project / "project.yml").write_text(DESCRIPTION)
            catalog = sources / "Art.xcassets"
            info = {"author": "xcode", "version": 1}
            entries = [("poster", 1600, 1800)]
            entries.extend((f"tile-{i}", 768 + i, 640) for i in range(12))
            for name, width, height in entries:
                asset = catalog / f"{name}.imageset"
                asset.mkdir(parents=True)
                (asset / "art.png").write_bytes(picture(width, height))
                (asset / "Contents.json").write_text(json.dumps({
                    "info": info, "images": [{"idiom": "universal", "filename": "art.png"}],
                }))
            (catalog / "Contents.json").write_text(json.dumps({"info": info}))

            fonts = REPOSITORY / "conformance/fonts"
            env = dict(os.environ, NASHI_PAINT_COUNTS="1",
                       NASHI_SYSTEM_FONT_REGULAR=str(fonts / "LiberationSans-Regular.ttf"),
                       NASHI_SYSTEM_FONT_BOLD=str(fonts / "LiberationSans-Bold.ttf"))

            def command(*args):
                result = subprocess.run([REPOSITORY / "nashi", *args, "--json"], cwd=project,
                                        env=env,
                                        capture_output=True, text=True, timeout=HANG_LIMIT)
                self.assertEqual(result.returncode, 0, result.stderr)
                return json.loads(result.stdout)

            command("build")
            session = project / ".nashi/sessions" / command("run")["session"]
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
            counts = [tuple(map(int, match.groups())) for line in output if (
                match := re.fullmatch(r"nashi: painted shapes=(\d+) texts=(\d+) shadows=(\d+) images=(\d+)", line))]
            self.assertEqual(callbacks, ["FirstPicture init", "FirstPicture body", "FirstPicture appear"])
            self.assertEqual(counts, [(0, 2, 1, 2)])


if __name__ == "__main__":
    unittest.main()
