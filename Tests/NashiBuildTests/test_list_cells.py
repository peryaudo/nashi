#!/usr/bin/env python3
# SPDX-License-Identifier: Apache-2.0
"""A form has cells for the rows it has had in sight, and hides those a drag takes out of sight."""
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
WINDOW = 874


def cells(node, top=0, hidden=False):
    """The top in the window and the hidden state of each row's backing view."""
    y = top + node["frame"][1]
    hidden = hidden or node["isHidden"]
    if node["class"] == "UIView" and node["frame"][2:] == [370, 52]:
        yield y, hidden
    for child in node["children"]:
        yield from cells(child, y - node["bounds"][1], hidden)


class ListCellTests(unittest.TestCase):
    def test_swiftui_form_cells_at_rest_and_after_a_drag(self):
        with tempfile.TemporaryDirectory(prefix="nashi-list-cells-") as scratch:
            executable = Path(scratch) / "list-cells"
            flags = json.loads((REPOSITORY / ".build/nashi-target/flags.json").read_bytes())
            compiled = subprocess.run(
                [flags["swiftc"], "-target", flags["triple"], "-swift-version", "6",
                 "-parse-as-library", *flags["swiftc_flags"], str(HERE / "SwiftUIListCells.swift"),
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

            command("install", "list-cells", executable)
            identifier = command("run", "list-cells").strip()
            session = Path(scratch) / ".nashi/sessions" / identifier
            process = int((session / "pid").read_text())
            client = None
            try:
                client = Client(session)
                client.settle()
                resting = list(cells(json.loads(command("tree", "--session", session.name))))
                # Rows stand 52 apart from 97 down, and fifteen of the forty begin inside the window.
                self.assertEqual(sorted(resting), [(97 + 52 * row, False) for row in range(15)])

                client.touch(Client.BEGAN, 0, 201, 600)
                for step in range(1, 11):
                    client.touch(Client.MOVED, 0, 201, 600 - 40 * step)
                    time.sleep(0.05)
                # At rest under the finger, the lift flings nothing.
                time.sleep(0.5)
                client.touch(Client.ENDED, 0, 201, 200)
                client.settle()
                dragged = sorted(cells(json.loads(command("tree", "--session", session.name))))
                # The finger carried the form to 338, where it shows up to 1212. Cells are made ahead of it for
                # three quarters of its 874 points, so for the rows that begin above 1867.5: 36 of the forty.
                self.assertEqual([top for top, _ in dragged], [97 - 400 + 52 * row for row in range(36)])
                for top, hidden in dragged:
                    self.assertEqual(hidden, not (top < WINDOW and top + 52 > 0), (top, dragged))
                self.assertTrue(any(hidden for _, hidden in dragged), dragged)
            finally:
                if client:
                    client.close()
                os.kill(process, signal.SIGKILL)

            # A list in a stack builds its rows as they come into sight, as a list alone does.
            identifier = command("run", "list-cells", "--arg", "stacked").strip()
            session = Path(scratch) / ".nashi/sessions" / identifier
            process = int((session / "pid").read_text())
            client = None
            try:
                client = Client(session)
                client.settle()
                shown = list(cells(json.loads(command("tree", "--session", session.name))))
                appeared = sorted(int(line.split()[1]) for line in (session / "output.log").read_text().splitlines()
                                  if line.startswith("appear "))
                self.assertGreater(len(shown), 0)
                self.assertLess(len(shown), 40)
                self.assertEqual(appeared, list(range(len(shown))))
            finally:
                if client:
                    client.close()
                os.kill(process, signal.SIGKILL)


if __name__ == "__main__":
    unittest.main()
