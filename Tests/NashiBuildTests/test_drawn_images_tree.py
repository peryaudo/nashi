# SPDX-License-Identifier: Apache-2.0
import json
import os
from pathlib import Path
import subprocess
import tempfile
import unittest

from test_build import HANG_LIMIT, HERE, REPOSITORY


class DrawnImagesTreeTests(unittest.TestCase):
    def test_drawings_preserve_the_window_tree_and_picture(self):
        flags = json.loads((REPOSITORY / ".build/nashi-target/flags.json").read_bytes())
        with tempfile.TemporaryDirectory(prefix="nashi-drawn-images-") as directory:
            executable = Path(directory) / "drawn-images"
            compiled = subprocess.run(
                [flags["swiftc"], "-target", flags["triple"], "-swift-version", "6",
                 "-parse-as-library", *flags["swiftc_flags"], str(HERE / "SwiftUIDrawnImagesTree.swift"),
                 *flags["link_flags"], "-o", str(executable)],
                capture_output=True, text=True, timeout=HANG_LIMIT)
            self.assertEqual(compiled.returncode, 0, compiled.stderr)
            fonts = REPOSITORY / "conformance/fonts"
            environment = dict(os.environ, NASHI_SYSTEM_FONT_REGULAR=str(fonts / "LiberationSans-Regular.ttf"),
                               NASHI_SYSTEM_FONT_BOLD=str(fonts / "LiberationSans-Bold.ttf"))
            run = subprocess.run([executable], capture_output=True, text=True, timeout=HANG_LIMIT, env=environment)
            self.assertEqual(run.returncode, 0, run.stderr)


if __name__ == "__main__":
    unittest.main()
