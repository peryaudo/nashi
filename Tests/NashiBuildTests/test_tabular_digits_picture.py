# SPDX-License-Identifier: Apache-2.0
"""The digits of one width in the picture of a session."""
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


class TabularDigitsPictureTests(unittest.TestCase):
    def test_monospaced_digits_are_the_system_fonts_in_the_picture_of_a_session(self):
        with tempfile.TemporaryDirectory(prefix="nashi-tabular-digits-") as scratch:
            executable = Path(scratch) / "tabular-digits"
            flags = json.loads((REPOSITORY / ".build/nashi-target/flags.json").read_bytes())
            compiled = subprocess.run(
                [flags["swiftc"], "-target", flags["triple"], "-swift-version", "6",
                 "-parse-as-library", *flags["swiftc_flags"], str(HERE / "SwiftUITabularDigitsPicture.swift"),
                 *flags["link_flags"], "-o", str(executable)],
                capture_output=True, text=True, timeout=HANG_LIMIT)
            self.assertEqual(compiled.returncode, 0, compiled.stderr)
            fonts = REPOSITORY / "ThirdParty/liberation-fonts"
            environment = dict(os.environ,
                               NASHI_SYSTEM_FONT_REGULAR=str(fonts / "LiberationSans-Regular.ttf"),
                               NASHI_SYSTEM_FONT_BOLD=str(fonts / "LiberationSans-Bold.ttf"),
                               NASHI_SYSTEM_FONT_ITALIC=str(fonts / "LiberationSans-Italic.ttf"))

            def command(*args):
                result = subprocess.run([REPOSITORY / "nashi", *args], cwd=scratch, env=environment,
                                        capture_output=True, text=True, timeout=HANG_LIMIT)
                self.assertEqual(result.returncode, 0, result.stderr)
                return result.stdout

            command("install", "tabular-digits", executable)
            identifier = command("run", "tabular-digits").strip()
            session = Path(scratch) / ".nashi/sessions" / identifier
            self.addCleanup(os.kill, int((session / "pid").read_text()), signal.SIGKILL)

            deadline = time.monotonic() + HANG_LIMIT
            while len(lines := [line.split() for line in (session / "output.log").read_text().splitlines()
                                if line.startswith("frame ")]) < 4:
                self.assertLess(time.monotonic(), deadline, lines)
                time.sleep(0.05)
            frames = {line[1]: [float(value) for value in line[2:]] for line in lines}
            self.assertEqual(sorted(frames), ["Font", "Plain", "Text", "Zero"])
            client = Client(session)
            self.addCleanup(client.close)
            client.settle()
            scale = client.picture[2]

            def picture(name, width):
                x, y, _, height = frames[name]
                return [[sum(client.pixel((column + 0.5) / scale, (row + 0.5) / scale)[:3]) < 384
                         for column in range(round(x * scale), round((x + width) * scale))]
                        for row in range(round(y * scale), round((y + height) * scale))]

            # The zero of the system face is a plain ring, in the middle of its cell of 1229 units:
            # a line across it meets ink twice. The monospaced face's zero has a mark inside.
            cell = frames["Zero"][2]
            self.assertAlmostEqual(cell, 1229 * 200 / 2048, delta=0.5)
            zero = picture("Zero", cell)
            inked = [(column, row) for row, line in enumerate(zero) for column, dark in enumerate(line) if dark]
            self.assertTrue(inked)
            columns, rows = [column for column, _ in inked], [row for _, row in inked]
            middle = zero[(min(rows) + max(rows)) // 2]
            runs = sum(1 for before, dark in zip([False] + middle, middle) if dark and not before)
            self.assertEqual(runs, 2, middle)
            self.assertAlmostEqual((min(columns) + max(columns) + 1) / 2 / scale, cell / 2, delta=1)

            # Each digit takes 90 units more than in the plain text, and the rest stays.
            width = frames["Text"][2]
            self.assertAlmostEqual(width - frames["Plain"][2], 4 * 90 * 30 / 2048, delta=0.5)
            self.assertEqual(frames["Font"][2], width)
            text = picture("Text", width)
            self.assertTrue(any(map(any, text)))
            self.assertEqual(text, picture("Font", width))
            plain = picture("Plain", width)
            # "order number " is 13 characters of the 17; its last one ends well before 70% of the line.
            prefix = int(len(text[0]) * 0.65)
            self.assertEqual([line[:prefix] for line in text], [line[:prefix] for line in plain])
            self.assertNotEqual(text, plain)


if __name__ == "__main__":
    unittest.main()
