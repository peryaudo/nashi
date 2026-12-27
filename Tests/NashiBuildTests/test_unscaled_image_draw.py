# SPDX-License-Identifier: Apache-2.0
import json
from pathlib import Path
import subprocess
import tempfile
import unittest

from test_build import HANG_LIMIT, HERE, REPOSITORY


class UnscaledImageDrawTests(unittest.TestCase):
    def run_draws(self, *arguments):
        flags = json.loads((REPOSITORY / ".build/nashi-target/flags.json").read_bytes())
        with tempfile.TemporaryDirectory(prefix="nashi-image-draw-") as directory:
            executable = Path(directory) / "draw"
            compiled = subprocess.run(
                [flags["swiftc"], "-target", flags["triple"], "-swift-version", "6", "-O",
                 "-parse-as-library", "-package-name", "NashiUI", *flags["swiftc_flags"],
                 str(HERE / "UnscaledImageDraw.swift"), *flags["link_flags"], "-o", str(executable)],
                capture_output=True, text=True, timeout=HANG_LIMIT)
            self.assertEqual(compiled.returncode, 0, compiled.stderr)
            result = subprocess.run([executable, *arguments], capture_output=True, text=True, timeout=HANG_LIMIT)
            self.assertEqual(result.returncode, 0, result.stdout + result.stderr)
            print(result.stdout, end="")

    def test_rows_match_sampled_pixels(self):
        self.run_draws()

    def test_full_screen_draw_processor_cost(self):
        kind = REPOSITORY / ".build/nashi-target/kind"
        if kind.exists() and kind.read_text().strip() == "work":
            self.skipTest("the processor time bound applies to the full build")
        print("Load before the draw benchmark:", Path("/proc/loadavg").read_text().strip())
        self.run_draws("time")


if __name__ == "__main__":
    unittest.main()
