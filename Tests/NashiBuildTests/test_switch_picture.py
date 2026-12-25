# SPDX-License-Identifier: Apache-2.0
"""The track of a switch that is tapped on and off, in a session's picture."""
import json
import os
from pathlib import Path
import signal
import subprocess
import tempfile
import time
import unittest

from test_live_session import Client

HERE = Path(__file__).resolve().parent
REPOSITORY = HERE.parent.parent
HANG_LIMIT = 300

GREEN, RED, OFF = (52, 199, 89), (255, 0, 0), (197, 197, 199)


def close(color, expected, tolerance=3):
    return all(abs(a - b) <= tolerance for a, b in zip(color, expected))


class SwitchPictureTests(unittest.TestCase):
    def test_a_tapped_switch_has_its_track_painted(self):
        with tempfile.TemporaryDirectory(prefix="nashi-switch-picture-") as scratch:
            executable = Path(scratch) / "switch-picture"
            flags = json.loads((REPOSITORY / ".build/nashi-target/flags.json").read_bytes())
            compiled = subprocess.run(
                [flags["swiftc"], "-target", flags["triple"], "-swift-version", "6",
                 "-parse-as-library", *flags["swiftc_flags"], str(HERE / "SwiftUISwitchPicture.swift"),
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

            command("install", "switch-picture", executable)
            identifier = command("run", "switch-picture").strip()
            session = Path(scratch) / ".nashi/sessions" / identifier
            self.addCleanup(os.kill, int((session / "pid").read_text()), signal.SIGKILL)

            deadline = time.monotonic() + HANG_LIMIT
            while len(lines := [line.split() for line in (session / "output.log").read_text().splitlines()
                                if line.startswith("frame ")]) < 2:
                self.assertLess(time.monotonic(), deadline, lines)
                time.sleep(0.05)
            frames = {line[1]: [float(value) for value in line[2:]] for line in lines}
            client = Client(session)
            self.addCleanup(client.close)
            client.settle()

            for title, on in (("Plain", GREEN), ("Tinted", RED)):
                x, y, width, height = frames[title]
                # The switch of 61 by 28 points stands at the row's trailing edge; the thumb of 37
                # covers one end of its track of 63.
                left, middle = x + width - 61, y + height / 2
                ends = (left + 10, middle), (left + 52, middle)

                def tap():
                    client.touch(Client.BEGAN, 0, left + 30, middle)
                    client.touch(Client.ENDED, 0, left + 30, middle)

                self.assertTrue(close(client.pixel(*ends[1])[:3], OFF), (title, client.pixel(*ends[1])))
                tap()
                client.until(lambda: client.pixel(*ends[1])[:3] == (255, 255, 255))
                self.assertTrue(close(client.pixel(*ends[0])[:3], on), (title, client.pixel(*ends[0])))
                tap()
                client.until(lambda: client.pixel(*ends[0])[:3] == (255, 255, 255))
                self.assertTrue(close(client.pixel(*ends[1])[:3], OFF), (title, client.pixel(*ends[1])))


if __name__ == "__main__":
    unittest.main()
