# SPDX-License-Identifier: Apache-2.0
"""A picture of a screen that was pictured before paints little anew, and never shows a kept picture of
what has changed (docs/spec/SwiftUI/PictureCost.md)."""
import json
import os
from pathlib import Path
import re
import shutil
import signal
import subprocess
import tempfile
import unittest

from test_build import HANG_LIMIT
from test_canvas import DESCRIPTION


HERE = Path(__file__).resolve().parent
REPOSITORY = HERE.parent.parent
KINDS = ("shapes", "texts", "shadows", "images")
# The buttons of the app, by the change each makes.
CHANGES = {1: "color", 2: "image", 3: "size", 4: "appearance", 5: "scale"}


class UnchangedPictureTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        scratch = tempfile.TemporaryDirectory(prefix="nashi-unchanged-")
        cls.addClassCleanup(scratch.cleanup)
        cls.package = Path(scratch.name) / "app"
        (cls.package / "Sources").mkdir(parents=True)
        (cls.package / "project.yml").write_text(DESCRIPTION)
        shutil.copy(HERE / "SwiftUIUnchangedPicture.swift", cls.package / "Sources/App.swift")
        cls.command("build")

    @classmethod
    def command(cls, *arguments):
        result = subprocess.run([REPOSITORY / "nashi", *arguments, "--json"], cwd=cls.package,
                                capture_output=True, text=True, timeout=HANG_LIMIT,
                                env=dict(os.environ, NASHI_PAINT_COUNTS="1"))
        if result.returncode != 0:
            raise AssertionError(result.stderr)
        return json.loads(result.stdout)

    def run_app(self, *arguments):
        session = self.package / ".nashi/sessions" / self.command(
            "run", *(word for argument in arguments for word in ("--arg", argument)))["session"]
        pid = int((session / "pid").read_text())
        self.addCleanup(os.kill, pid, signal.SIGKILL)
        return session

    def picture(self, session, name):
        """The screenshot, and what had been painted of each kind when it was taken. Equal pictures are
        equal bytes: one encoder writes both."""
        path = self.package.parent / f"{name}.png"
        self.command("screenshot", "-o", path, "--session", session.name)
        counts = re.findall(r"nashi: painted shapes=(\d+) texts=(\d+) shadows=(\d+) images=(\d+)",
                            (session / "output.log").read_text())[-1]
        return path.read_bytes(), dict(zip(KINDS, map(int, counts)))

    def tap(self, session, button):
        self.command("tap", f"{51 + 60 * (button - 1)},820", "--session", session.name)

    def painted(self, before, after):
        return {kind: after[kind] - before[kind] for kind in KINDS}

    def test_what_a_picture_paints_anew(self):
        session = self.run_app()
        first, counts = self.picture(session, "first")
        # Twelve rows of a fill, an outline and a circle, of which those on the screen are painted.
        for kind, least in (("shapes", 24), ("texts", 16), ("shadows", 8), ("images", 1)):
            self.assertGreaterEqual(counts[kind], least, kind)
        again, unchanged = self.picture(session, "again")
        self.assertEqual(self.painted(counts, unchanged), dict.fromkeys(KINDS, 0))
        self.assertEqual(again, first)

        self.tap(session, 1)
        _, changed = self.picture(session, "changed")
        print(f"one row changed: {self.painted(unchanged, changed)}")
        self.assertEqual(self.painted(unchanged, changed), AFTER_ONE_ROW)

        self.tap(session, 1)
        _, back = self.picture(session, "back")
        self.tap(session, 6)
        _, scrolled = self.picture(session, "scrolled")
        print(f"scrolled by one row: {self.painted(back, scrolled)}")
        self.assertEqual(self.painted(back, scrolled), AFTER_ONE_SCROLL)

    def test_no_change_is_answered_by_a_kept_picture(self):
        session = self.run_app()
        before, counts = self.picture(session, "unchanged")
        for change, name in CHANGES.items():
            with self.subTest(changed=name):
                fresh, _ = self.picture(self.run_app(str(change)), f"fresh-{name}")
                self.assertNotEqual(fresh, before, "the change does not show")
                self.tap(session, change)
                changed, changed_counts = self.picture(session, f"changed-{name}")
                self.assertEqual(changed, fresh)
                if name == "image":
                    self.assertGreater(self.painted(counts, changed_counts)["images"], 0)
                    again, unchanged = self.picture(session, "changed-image-again")
                    self.assertEqual(again, changed)
                    self.assertEqual(self.painted(changed_counts, unchanged), dict.fromkeys(KINDS, 0))
                self.tap(session, change)
                restored, counts = self.picture(session, f"restored-{name}")
                self.assertEqual(restored, before)


# The row's background alone: its texts, its outline and its circle are kept, and its shadow, whose alpha
# is what it was.
AFTER_ONE_ROW = {"shapes": 1, "texts": 0, "shadows": 0, "images": 0}
# Every row is painted whether or not the scroll view shows it, so no shape. The texts of the row that
# comes into view and the shadows of what was clipped away, which casts its shadow only now that it shows.
# The texts' pictures lie off the pixels of the screen and have moved, so they are sampled at their new places.
AFTER_ONE_SCROLL = {"shapes": 0, "texts": 4, "shadows": 12, "images": 24}

if __name__ == "__main__":
    unittest.main()
